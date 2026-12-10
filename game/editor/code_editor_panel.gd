class_name CodeEditorPanel
extends VBoxContainer
## Code-Editor einer Mission: CodeEdit mit Python-Hervorhebung,
## Zeilennummern, Einrückung (4 Leerzeichen), Klammerergänzung, Leiste mit
## Code-Bausteinen, einstellbarer Schriftgröße und „Ursprungscode wiederherstellen“.
##
## Auf Touch-Geräten öffnet Antippen ein HTML-Eingabefeld über dem Spiel
## (web/mobile_editor.js), weil die Godot-Bildschirmtastatur unzuverlässig ist.

signal code_changed(code: String)
signal line_clicked(line: int)
signal font_size_changed(size: int)
signal restore_requested

const DEFAULT_SNIPPETS: PackedStringArray = [":", "()", "[]", "\"\"", "=", "+", "-", "*", "/"]

var code_edit: CodeEdit
var _provided_label: RichTextLabel
var _snippet_bar: HFlowContainer
var _touch_button: Button
var _restore_button: Button
var _title_label: Label
var _read_only: bool = false
var _line_select_mode: bool = false
var _selected_lines: Dictionary = {}
var _error_line: int = 0
var _current_line: int = 0
var _font_size: int = 18
var _editor_callback: JavaScriptObject
var _mobile_editor: JavaScriptObject
var _snippets: PackedStringArray = []
var _ignore_change: bool = false


func _init() -> void:
	add_theme_constant_override("separation", 6)
	_build()


func _build() -> void:
	var head := HBoxContainer.new()
	add_child(head)
	_title_label = Ui.label(Ui.t("editor.titel", "Bordterminal"), 0, Ui.c_text_dim)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title_label)
	var smaller := Ui.button("A−", _change_font.bind(-2), Ui.t("editor.schrift_kleiner", "Schrift kleiner"))
	var larger := Ui.button("A+", _change_font.bind(2), Ui.t("editor.schrift_groesser", "Schrift größer"))
	head.add_child(smaller)
	head.add_child(larger)
	_restore_button = Ui.button(Ui.t("editor.ursprung", "Ursprungscode"), func() -> void: restore_requested.emit(),
		Ui.t("editor.ursprung_tipp", "Den Code der Aufgabe wiederherstellen"))
	head.add_child(_restore_button)

	_provided_label = Ui.rich()
	_provided_label.visible = false
	add_child(_provided_label)

	code_edit = CodeEdit.new()
	code_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	code_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	code_edit.custom_minimum_size = Vector2(260, 160)
	code_edit.gutters_draw_line_numbers = true
	code_edit.gutters_draw_executing_lines = true
	code_edit.gutters_draw_breakpoints_gutter = true
	code_edit.gutters_draw_bookmarks = true
	code_edit.indent_use_spaces = true
	code_edit.indent_size = 4
	code_edit.indent_automatic = true
	code_edit.auto_brace_completion_enabled = true
	code_edit.auto_brace_completion_highlight_matching = true
	code_edit.highlight_current_line = true
	code_edit.draw_tabs = false
	code_edit.scroll_past_end_of_file = false
	code_edit.syntax_highlighter = PythonHighlighter.create()
	code_edit.accessibility_name = Ui.t("editor.titel", "Bordterminal")
	code_edit.text_changed.connect(_on_text_changed)
	code_edit.gui_input.connect(_on_code_input)
	add_child(code_edit)

	_touch_button = Ui.primary_button(Ui.t("editor.bearbeiten", "Code bearbeiten"), open_mobile_editor)
	_touch_button.visible = false
	add_child(_touch_button)

	_snippet_bar = HFlowContainer.new()
	_snippet_bar.add_theme_constant_override("h_separation", 4)
	_snippet_bar.add_theme_constant_override("v_separation", 4)
	add_child(_snippet_bar)
	set_snippets([])
	set_font_size(_font_size)


func set_title(text: String) -> void:
	_title_label.text = text


func set_code(code: String) -> void:
	_ignore_change = true
	code_edit.text = code
	_ignore_change = false
	clear_marks()


func get_code() -> String:
	return code_edit.text


func set_read_only(value: bool) -> void:
	_read_only = value
	code_edit.editable = not value and not Ui.touch
	_snippet_bar.visible = not value
	_restore_button.visible = not value
	_touch_button.visible = not value and Ui.touch and OS.has_feature("web")


## Zeilen-Auswahlmodus für „Klicke die Zeile an, in der …“.
func set_line_select_mode(value: bool) -> void:
	_line_select_mode = value
	_selected_lines.clear()
	_refresh_backgrounds()


func selected_lines() -> Array[int]:
	var lines: Array[int] = []
	for l: int in _selected_lines:
		lines.append(l)
	lines.sort()
	return lines


func toggle_line(line: int) -> void:
	if _selected_lines.has(line):
		_selected_lines.erase(line)
	else:
		_selected_lines[line] = true
	_refresh_backgrounds()


func set_snippets(extra: PackedStringArray) -> void:
	_snippets = DEFAULT_SNIPPETS.duplicate()
	for s in extra:
		if not _snippets.has(s):
			_snippets.append(s)
	for child in _snippet_bar.get_children():
		child.queue_free()
	for s in _snippets:
		var b := Ui.button(s, insert_snippet.bind(s))
		b.add_theme_font_override("font", Ui.font_mono)
		b.focus_mode = Control.FOCUS_NONE
		_snippet_bar.add_child(b)
	var indent := Ui.button(Ui.t("editor.einruecken", "Einrücken"), _indent.bind(false))
	indent.focus_mode = Control.FOCUS_NONE
	_snippet_bar.add_child(indent)
	var dedent := Ui.button(Ui.t("editor.ausruecken", "Ausrücken"), _indent.bind(true))
	dedent.focus_mode = Control.FOCUS_NONE
	_snippet_bar.add_child(dedent)


## Bereitgestellte Variablen anzeigen ("Vom Bordcomputer bereitgestellt").
## values: name -> Schnappschuss (aus der Laufzeit) oder leer
## station: Funktion, die die Station aufruft (ab Kapitel 5):
##   {signatur, beschreibung} aus der Mission, nach einem Lauf zusätzlich
##   {aufruf, rueckgabe} des Beispielfalls
func set_provided(descriptions: Array, values: Dictionary, station: Dictionary = {}) -> void:
	if descriptions.is_empty() and station.is_empty():
		_provided_label.visible = false
		return
	var lines := PackedStringArray()
	if not station.is_empty():
		lines.append("[color=#%s]%s[/color]" % [Ui.c_warn.to_html(false), Ui.t("editor.station_ruft", "Die Station ruft deine Funktion auf:")])
		var shown := str(station.get("aufruf", station.get("signatur", "")))
		var line := "  [code]%s[/code]" % shown.replace("[", "[lb]")
		if station.has("rueckgabe"):
			line += "  %s [code]%s[/code]" % [Ui.t("editor.station_rueckgabe", "Rückgabe:"), str(station["rueckgabe"]).replace("[", "[lb]")]
		else:
			line += "  [color=#%s]%s[/color]" % [Ui.c_text_dim.to_html(false), str(station.get("beschreibung", ""))]
		lines.append(line)
	if not descriptions.is_empty():
		lines.append("[color=#%s]%s[/color]" % [Ui.c_warn.to_html(false), Ui.t("editor.bereitgestellt", "Vom Bordcomputer bereitgestellt:")])
	for d: Variant in descriptions:
		var var_name := str(d.get("name", "")) if d is Dictionary else str(d)
		var desc := str(d.get("beschreibung", "")) if d is Dictionary else ""
		var value := ""
		if values.has(var_name):
			value = " = [code]%s[/code]" % str(values[var_name].get("r", "")).replace("[", "[lb]")
		lines.append("  [code]%s[/code]%s  [color=#%s]%s[/color]" % [var_name, value, Ui.c_text_dim.to_html(false), desc])
	_provided_label.text = "\n".join(lines)
	_provided_label.visible = true


## Für E2E-Tests: Text der Anzeige "bereitgestellt / Station ruft auf"
func provided_text() -> String:
	return _provided_label.get_parsed_text() if _provided_label.visible else ""


func set_font_size(size: int) -> void:
	_font_size = clampi(size, 12, 36)
	code_edit.add_theme_font_size_override("font_size", _font_size)


func _change_font(delta: int) -> void:
	set_font_size(_font_size + delta)
	font_size_changed.emit(_font_size)


func insert_snippet(snippet: String) -> void:
	if _read_only:
		return
	if Ui.touch and OS.has_feature("web"):
		open_mobile_editor()
		return
	var pairs := {"()": true, "[]": true, "\"\"": true, "''": true, "{}": true}
	code_edit.grab_focus()
	if pairs.has(snippet):
		var selected := code_edit.get_selected_text()
		code_edit.insert_text_at_caret(snippet[0] + selected + snippet[1])
		code_edit.set_caret_column(code_edit.get_caret_column() - 1)
	elif snippet.ends_with("()") and snippet.length() > 2:
		code_edit.insert_text_at_caret(snippet)
		code_edit.set_caret_column(code_edit.get_caret_column() - 1)
	else:
		var text := snippet
		if snippet in ["=", "+", "-", "*", "/"]:
			text = " %s " % snippet
		code_edit.insert_text_at_caret(text)


func _indent(dedent: bool) -> void:
	if _read_only:
		return
	code_edit.grab_focus()
	if dedent:
		code_edit.unindent_lines()
	else:
		code_edit.indent_lines()


# ------------------------------------------------------------ Markierungen
## Zeile der aktuellen Wiedergabe (Pfeil im Rand + blauer Hintergrund).
func mark_current_line(line: int) -> void:
	if _current_line > 0 and _current_line <= code_edit.get_line_count():
		code_edit.set_line_as_executing(_current_line - 1, false)
	_current_line = line
	if line > 0 and line <= code_edit.get_line_count():
		code_edit.set_line_as_executing(line - 1, true)
		code_edit.set_caret_line(line - 1, false)
		code_edit.adjust_viewport_to_caret()
	_refresh_backgrounds()


## Fehlerhafte Zeile (roter Punkt im Rand + roter Hintergrund).
func mark_error_line(line: int) -> void:
	if _error_line > 0 and _error_line <= code_edit.get_line_count():
		code_edit.set_line_as_breakpointed(_error_line - 1, false)
	_error_line = line
	if line > 0 and line <= code_edit.get_line_count():
		code_edit.set_line_as_breakpointed(line - 1, true)
	_refresh_backgrounds()


func clear_marks() -> void:
	mark_current_line(0)
	mark_error_line(0)
	_selected_lines.clear()
	_refresh_backgrounds()


func _refresh_backgrounds() -> void:
	for i in code_edit.get_line_count():
		code_edit.set_line_background_color(i, Color(0, 0, 0, 0))
		code_edit.set_line_as_bookmarked(i, false)
	for l: int in _selected_lines:
		if l > 0 and l <= code_edit.get_line_count():
			code_edit.set_line_background_color(l - 1, Color(Ui.c_warn, 0.25))
			code_edit.set_line_as_bookmarked(l - 1, true)
	if _current_line > 0 and _current_line <= code_edit.get_line_count():
		code_edit.set_line_background_color(_current_line - 1, Color(Ui.c_accent, 0.22))
	if _error_line > 0 and _error_line <= code_edit.get_line_count():
		code_edit.set_line_background_color(_error_line - 1, Color(Ui.c_error, 0.28))


# ------------------------------------------------------------ Eingabe
func _on_text_changed() -> void:
	if _ignore_change:
		return
	if _error_line > 0:
		mark_error_line(0)
	code_changed.emit(code_edit.text)


func _on_code_input(event: InputEvent) -> void:
	var pressed_at := Vector2(-1, -1)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed_at = event.position
	elif event is InputEventScreenTouch and event.pressed:
		pressed_at = event.position
	if pressed_at.x < 0:
		return
	if _line_select_mode:
		var pos := code_edit.get_line_column_at_pos(Vector2i(pressed_at), false)
		if pos.y >= 0:
			var line := pos.y + 1
			toggle_line(line)
			line_clicked.emit(line)
			code_edit.accept_event()
		return
	if not _read_only and Ui.touch and OS.has_feature("web"):
		open_mobile_editor()
		code_edit.accept_event()


func _unhandled_key_input(event: InputEvent) -> void:
	# Tastaturbedienung im Zeilen-Auswahlmodus: Leertaste markiert die Zeile mit dem Cursor
	if _line_select_mode and code_edit.has_focus() and event is InputEventKey and event.pressed \
			and event.keycode == KEY_SPACE:
		var line := code_edit.get_caret_line() + 1
		toggle_line(line)
		line_clicked.emit(line)
		get_viewport().set_input_as_handled()


func open_mobile_editor() -> void:
	if _read_only or not OS.has_feature("web"):
		return
	_mobile_editor = JavaScriptBridge.get_interface("PEP8Editor")
	if _mobile_editor == null:
		return
	_editor_callback = JavaScriptBridge.create_callback(_on_mobile_editor_closed)
	_mobile_editor.oeffnen(code_edit.text, JSON.stringify(_snippets), _title_label.text, _editor_callback)


func _on_mobile_editor_closed(args: Array) -> void:
	if args.is_empty() or args[0] == null:
		return
	var new_text := str(args[0])
	if new_text != code_edit.text:
		code_edit.text = new_text
		code_changed.emit(new_text)
