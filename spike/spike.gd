extends Control
## Technischer Durchstich (Spike) und zugleich Systemcheck-Seite.
## Aufruf im Web-Build:  index.html?szene=systemcheck
##
## Prüft: Godot -> JavaScript -> Worker -> Python -> zurück, Ausführungsspur mit
## Zeilennummern und Variablen, Endlosschleifen ohne Einfrieren.

const EXAMPLES := {
	"Variablen": "energie = 10\nreserve = 5\nenergie = energie + reserve\nreserve = reserve - 1\nprint(f\"Energie: {energie}, Reserve: {reserve}\")\n",
	"Endlosschleife": "zaehler = 0\nwhile True:\n    zaehler = zaehler + 1\n",
	"Harte Schleife": "x = sum(range(10**12))\n",
	"Typfehler": "reserve = \"50\"\nzufuhr = 25\ngesamt = reserve + zufuhr\nprint(gesamt)\n",
	"Funktion": "def doppelt(wert):\n    ergebnis = wert * 2\n    return ergebnis\n\nschild = doppelt(21)\nprint(schild)\n",
}

var _code: CodeEdit
var _status: Label
var _info: Label
var _vars: RichTextLabel
var _output: RichTextLabel
var _slider: HSlider
var _step_label: Label
var _spinner: Label
var _result: Dictionary = {}
var _frames: int = 0
var _running: bool = false
var _e2e_run_cb: JavaScriptObject
var _window: JavaScriptObject


func _ready() -> void:
	_build_ui()
	Python.status_changed.connect(_on_python_status)
	_on_python_status(Python.status(), Python.status_text())
	if OS.has_feature("web"):
		_window = JavaScriptBridge.get_interface("window")
		_e2e_run_cb = JavaScriptBridge.create_callback(_on_e2e_run)
		_window.pep8_spike_run = _e2e_run_cb
		_window.pep8_spike_ready = true
		_code.text_changed.connect(func() -> void: _window.pep8_spike_code = _code.text)
		_code.focus_entered.connect(func() -> void: _window.pep8_spike_focus = true)


func _process(_delta: float) -> void:
	_frames += 1
	_spinner.text = ["◐", "◓", "◑", "◒"][(_frames / 8) % 4] + " Frame %d" % _frames
	if _window != null:
		_window.pep8_frames = _frames


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0b1220")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 12
	root.offset_top = 12
	root.offset_right = -12
	root.offset_bottom = -12
	add_child(root)

	var top := HBoxContainer.new()
	root.add_child(top)
	var title := Label.new()
	title.text = "PEP-8 Systemcheck"
	title.add_theme_font_size_override("font_size", 22)
	top.add_child(title)
	_status = Label.new()
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(_status)
	_spinner = Label.new()
	_spinner.custom_minimum_size = Vector2(150, 0)
	_spinner.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(_spinner)

	var buttons := HFlowContainer.new()
	root.add_child(buttons)
	var run_button := Button.new()
	run_button.text = "▶ Ausführen"
	run_button.pressed.connect(_run_current)
	buttons.add_child(run_button)
	for example_name: String in EXAMPLES:
		var b := Button.new()
		b.text = example_name
		b.pressed.connect(_load_example.bind(example_name))
		buttons.add_child(b)

	var split := HSplitContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(split)

	_code = CodeEdit.new()
	_code.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_code.custom_minimum_size = Vector2(380, 200)
	_code.gutters_draw_line_numbers = true
	_code.indent_use_spaces = true
	_code.indent_size = 4
	_code.indent_automatic = true
	_code.auto_brace_completion_enabled = true
	_code.syntax_highlighter = PythonHighlighter.create()
	_code.text = EXAMPLES["Variablen"]
	split.add_child(_code)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(right)
	_info = Label.new()
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_info)
	var step_row := HBoxContainer.new()
	right.add_child(step_row)
	var back := Button.new()
	back.text = "◀"
	back.pressed.connect(func() -> void: _slider.value -= 1)
	step_row.add_child(back)
	_slider = HSlider.new()
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slider.step = 1
	_slider.value_changed.connect(_show_step)
	step_row.add_child(_slider)
	var fwd := Button.new()
	fwd.text = "▶"
	fwd.pressed.connect(func() -> void: _slider.value += 1)
	step_row.add_child(fwd)
	_step_label = Label.new()
	right.add_child(_step_label)
	_vars = RichTextLabel.new()
	_vars.bbcode_enabled = true
	_vars.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_vars)
	_output = RichTextLabel.new()
	_output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_output)


func _load_example(example_name: String) -> void:
	_code.text = EXAMPLES[example_name]


func _run_current() -> void:
	await _run(_code.text)


func _run(source: String) -> Dictionary:
	_running = true
	_info.text = "Läuft …"
	var started := Time.get_ticks_msec()
	var result: Dictionary = await Python.run({"code": source, "schrittlimit": 3000, "zeitlimit_s": 3.0}, 6000)
	var elapsed := Time.get_ticks_msec() - started
	_running = false
	_result = result
	var trace: Array = result.get("spur", [])
	_slider.max_value = maxi(trace.size() - 1, 0)
	_slider.value = 0
	_show_step(0)
	var err: Variant = result.get("fehler")
	var err_text := "kein Fehler"
	if err is Dictionary:
		err_text = "Fehler: %s (Zeile %s)" % [err.get("schluessel"), str(err.get("zeile"))]
	if result.has("interner_fehler"):
		err_text = "Interner Fehler: " + str(result["interner_fehler"])
	_info.text = "%s · %d Schritte · Python %s ms · Gesamt %d ms" % [
		err_text, int(result.get("schritte", 0)), str(result.get("laufzeit_ms", "-")), elapsed]
	return result


func _show_step(value: float) -> void:
	var trace: Array = _result.get("spur", [])
	if trace.is_empty():
		_vars.text = ""
		_output.text = str(_result.get("ausgabe", ""))
		return
	var index := clampi(int(value), 0, trace.size() - 1)
	var step: Dictionary = trace[index]
	var line := int(step.get("z", 0))
	_step_label.text = "Schritt %d/%d · %s · Zeile %d" % [index + 1, trace.size(), step.get("e", ""), line]
	for i in _code.get_line_count():
		_code.set_line_background_color(i, Color(0, 0, 0, 0))
	if line > 0 and line <= _code.get_line_count():
		_code.set_line_background_color(line - 1, Color(0.2, 0.45, 0.8, 0.35))
	var lines := PackedStringArray()
	for frame: Dictionary in step.get("st", []):
		lines.append("[b]%s[/b]" % frame.get("name", ""))
		var vars: Dictionary = frame.get("v", {})
		for var_name: String in vars:
			var snap: Dictionary = vars[var_name]
			lines.append("  %s = %s   [i](%s)[/i]" % [var_name, str(snap.get("r", "")), snap.get("t", "")])
	_vars.text = "\n".join(lines)
	var full_output: String = str(_result.get("ausgabe", ""))
	_output.text = full_output.left(int(step.get("o", full_output.length())))


func _on_python_status(new_status: String, text: String) -> void:
	_status.text = "Python: %s – %s" % [new_status, text]
	if _window != null:
		_window.pep8_spike_status = new_status


## E2E: window.pep8_spike_run(code) startet einen Lauf; das Ergebnis landet
## als JSON-Text in window.pep8_spike_last (von Godot geschrieben, damit der
## komplette Rundweg bis zurück in Godot geprüft wird).
func _on_e2e_run(args: Array) -> void:
	var source := str(args[0])
	_code.text = source
	var result: Dictionary = await _run(source)
	var err: Variant = result.get("fehler")
	var summary := {
		"fehler": err.get("schluessel") if err is Dictionary else null,
		"zeile": err.get("zeile") if err is Dictionary else null,
		"schritte": result.get("schritte", 0),
		"spur": (result.get("spur", []) as Array).size(),
		"ausgabe": result.get("ausgabe", ""),
		"variablen": (result.get("variablen", {}) as Dictionary).keys(),
		"hart": result.get("hart_abgebrochen", false),
		"interner_fehler": result.get("interner_fehler"),
		"godot_frames": _frames,
		"angezeigt": _step_label.text,
	}
	_window.pep8_spike_last = JSON.stringify(summary)
