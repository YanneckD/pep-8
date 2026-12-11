class_name MissionScreen
extends Control
## Bildschirm einer Mission. Zeigt je nach Aufgabentyp Editor, Vorhersage,
## Zeilenauswahl oder Parsons-Board, dazu Visualisierung (Variablen, Maschine,
## Kontrollmonitor), Rückmeldungen und Hinweise.
##
## Breit: zwei Spalten. Schmal (Smartphone): Reiter Auftrag / Anzeige / Rückmeldung.
## Die Lernlogik steckt in MissionSession, nicht hier.

signal back_requested
signal mission_finished(mission_id: String)

const WAVE_DELAY := 0.9
## Ab diesem Versuch nennt „Zeile anklicken“ die falsch gewählten Zeilen.
const ZEILEN_NENNEN_AB := 3

## Letzte Ansicht einer verlorenen Welle (nur für die E2E-Tests)
var _last_view: Dictionary = {}
var _assessment: OptionButton

var mission: Mission
var session: MissionSession
var player: TracePlayer
var editor: CodeEditorPanel
var board: VariableBoard
var console: OutputConsole
var feedback: FeedbackPanel
var controls: TraceControls
var machine: Machine
var _trace_result: Dictionary = {}
var parsons: ParsonsBoard

var _task_panel: PanelContainer
var _task_text: RichTextLabel
var _interaction: VBoxContainer
var _actions: HFlowContainer
var _vis_panel: VBoxContainer
var _feedback_wrap: VBoxContainer
var _body: Control
var _task_scroll: ScrollContainer
var _right_split: VSplitContainer
var _tabs: TabContainer
var _hint_button: Button
var _run_button: Button
var _step_button: Button
var _probe_button: Button
var _check_button: Button
var _answer_edit: LineEdit
var _option_group: ButtonGroup
var _option_buttons: Array[Button] = []
var _status: Label
var _last_index: int = -1
var _busy: bool = false
var _executed_code: String = ""
var _solved_shown: bool = false


func setup(m: Mission) -> void:
	mission = m
	session = MissionSession.new(m)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	player = TracePlayer.new()
	add_child(player)
	player.step_changed.connect(_on_step)
	_build()
	Ui.layout_changed.connect(func(_n: bool) -> void: _arrange())
	_arrange()
	await session.start()
	_configure_for_type()
	_update_hint_button()


# ----------------------------------------------------------------- Aufbau
func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Ui.c_bg
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 8)
	var margin := Ui.margin(root, 10)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(margin)

	# Kopfzeile
	var head := HFlowContainer.new()
	head.add_theme_constant_override("h_separation", 8)
	root.add_child(head)
	var back := Ui.button(Ui.t("mission.zurueck", "◀ Zurück"), func() -> void: back_requested.emit())
	head.add_child(back)
	var chapter := Content.chapter_of(mission)
	var title := Ui.label("%s · %s" % [chapter.title, mission.title] if chapter != null else mission.title, 20, Ui.c_text, true)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_child(title)
	head.add_child(_badge(Ui.t("primm." + mission.primm_phase, mission.primm_phase), Ui.c_accent))
	if mission.is_live():
		head.add_child(_badge(Ui.t("modus.live", "LIVE-EINSATZ"), Ui.c_enemy))
	else:
		head.add_child(_badge(Ui.t("modus.simulator", "Simulator"), Ui.c_ok))
	_hint_button = Ui.button(Ui.t("hinweis.knopf", "Hinweis"), _on_hint_pressed)
	head.add_child(_hint_button)

	_body = Control.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.clip_contents = true
	_body.resized.connect(_cap_heights)
	root.add_child(_body)

	# Auftrag
	_task_panel = Ui.panel(Ui.c_panel, Ui.c_border)
	var task_box := VBoxContainer.new()
	_task_panel.add_child(task_box)
	_task_text = Ui.rich(_task_bbcode())
	task_box.add_child(_task_text)
	_task_panel.minimum_size_changed.connect(func() -> void: _cap_heights.call_deferred())

	# Interaktionsbereich (typabhängig) + Aktionen
	_interaction = VBoxContainer.new()
	_interaction.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_interaction.add_theme_constant_override("separation", 8)
	editor = CodeEditorPanel.new()
	editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	editor.set_font_size(int(Game.settings.get("code_schrift", 18)))
	editor.font_size_changed.connect(func(s: int) -> void:
		Game.settings["code_schrift"] = s
		Game.save_game())
	editor.restore_requested.connect(_on_restore)
	editor.code_changed.connect(func(c: String) -> void: session.save_code(c))
	_interaction.add_child(editor)
	_actions = HFlowContainer.new()
	_actions.add_theme_constant_override("h_separation", 8)
	_actions.add_theme_constant_override("v_separation", 6)
	_status = Ui.label("", 0, Ui.c_text_dim)

	# Visualisierung
	_vis_panel = VBoxContainer.new()
	_vis_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_vis_panel.add_theme_constant_override("separation", 6)
	var vis_cfg := mission.visualization
	var machine_kind := str(vis_cfg.get("maschine", ""))
	if machine_kind == "energieverteiler":
		machine = EnergyDistributor.new()
		machine.custom_minimum_size = Vector2(280, 200)
	elif machine_kind in ["radar", "anzeige", "band"]:
		machine = StationMachine.new()
		machine.custom_minimum_size = Vector2(280, 170)
	if machine != null:
		machine.configure(vis_cfg)
		if machine is StationMachine:
			machine.custom_minimum_size.y = (machine as StationMachine).wanted_height(170)
		_vis_panel.add_child(machine)
	_vis_panel.add_child(Ui.label(Ui.t("vis.variablen", "Variablen"), 14, Ui.c_text_dim))
	board = VariableBoard.new()
	# Mit Funktionen braucht die Anzeige Platz für den Arbeitsbereich
	var uses_functions := not mission.station_call.is_empty() or mission.start_code.contains("def ") or mission.solution.contains("def ")
	board.custom_minimum_size = Vector2(0, 200 if uses_functions else 140)
	_vis_panel.add_child(board)
	console = OutputConsole.new()
	console.custom_minimum_size = Vector2(0, 90 if uses_functions else 110)
	_vis_panel.add_child(console)
	controls = TraceControls.new(player)
	_vis_panel.add_child(controls)

	_feedback_wrap = VBoxContainer.new()
	_feedback_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	feedback = FeedbackPanel.new()
	feedback.line_requested.connect(func(l: int) -> void:
		editor.mark_error_line(l)
		editor.code_edit.set_caret_line(l - 1)
		_focus_tab(0))
	feedback.step_requested.connect(func(i: int) -> void:
		player.go(i)
		_focus_tab(1))
	feedback.continue_requested.connect(func() -> void: mission_finished.emit(mission.id))
	feedback.case_requested.connect(_on_view_case)
	_feedback_wrap.add_child(feedback)


func _badge(text: String, color: Color) -> Label:
	var l := Ui.label(text, 14, color, true)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	var sb := Ui.box(Color(color, 0.12), color, 10, 1)
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	l.add_theme_stylebox_override("normal", sb)
	return l


func _task_bbcode() -> String:
	var text := FeedbackPanel._escape(mission.task_text)
	text = text.replace("`", "")
	var parts := PackedStringArray([text])
	if not mission.learning_goal.is_empty():
		parts.append("[color=#%s]%s %s[/color]" % [Ui.c_text_dim.to_html(false), Ui.t("mission.lernziel", "Lernziel:"), FeedbackPanel._escape(mission.learning_goal)])
	if mission.is_live():
		parts.append("[color=#%s]%s[/color]" % [Ui.c_enemy.to_html(false), Ui.t("mission.live_info", "Live-Einsatz: Zufällige Wellen und Randfälle prüfen dein Programm. Ausprobieren kostet nichts, der erste Hinweis auch nicht.")])
	return "\n".join(parts)


## Ordnet die Bausteine je nach Bildschirmbreite an.
## Breit: links Auftrag (begrenzte Höhe, scrollbar) + Editor + Aktionen,
## rechts Visualisierung (scrollbar) über der Rückmeldung (verschiebbar).
## Schmal: drei Reiter.
func _arrange() -> void:
	for c in [_task_panel, _interaction, _actions, _status, _vis_panel, _feedback_wrap]:
		if c.get_parent() != null:
			c.get_parent().remove_child(c)
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()
	_tabs = null
	_task_scroll = _scroll_for(_task_panel)
	var vis_scroll := _scroll_for(_vis_panel)
	vis_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vis_scroll.size_flags_stretch_ratio = 1.5
	if Ui.narrow:
		_tabs = TabContainer.new()
		_tabs.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_body.add_child(_tabs)
		var t1 := VBoxContainer.new()
		t1.add_child(_task_scroll)
		t1.add_child(_interaction)
		t1.add_child(_actions)
		t1.add_child(_status)
		var t1_scroll := _column_scroll(t1)
		t1_scroll.name = Ui.t("mission.reiter_auftrag", "Auftrag")
		_tabs.add_child(t1_scroll)
		vis_scroll.name = Ui.t("mission.reiter_anzeige", "Anzeige")
		_tabs.add_child(vis_scroll)
		_feedback_wrap.name = Ui.t("mission.reiter_rueckmeldung", "Rückmeldung")
		_tabs.add_child(_feedback_wrap)
	else:
		var split := HSplitContainer.new()
		split.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_body.add_child(split)
		var left := VBoxContainer.new()
		left.add_theme_constant_override("separation", 8)
		left.add_child(_task_scroll)
		left.add_child(_interaction)
		left.add_child(_actions)
		left.add_child(_status)
		var left_scroll := _column_scroll(left)
		# Parsons braucht Breite für zwei Spalten mit ganzen Code-Zeilen;
		# die Anzeige ist dort vor dem Prüfen ohnehin leer.
		left_scroll.size_flags_stretch_ratio = 1.6 if mission.type == "parsons" else 1.15
		split.add_child(left_scroll)
		_right_split = VSplitContainer.new()
		_right_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_right_split.add_child(vis_scroll)
		_right_split.add_child(_feedback_wrap)
		split.add_child(_right_split)
	_cap_heights.call_deferred()


## Senkrecht scrollbare Spalte: Wird der Platz knapp (kleine Fenster,
## Bildschirmtastatur), bleiben alle Knöpfe erreichbar statt abgeschnitten.
func _column_scroll(column: VBoxContainer) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.add_child(column)
	return sc


func _scroll_for(content: Control) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(content)
	return sc


## Auftrag höchstens ein knappes Drittel der Höhe, danach scrollbar.
func _cap_heights() -> void:
	if _task_scroll == null or not is_instance_valid(_task_scroll):
		return
	var avail := _body.size.y
	if avail <= 0:
		return
	var want := _task_panel.get_combined_minimum_size().y
	_task_scroll.custom_minimum_size.y = minf(want, maxf(70.0, avail * (0.22 if Ui.narrow else 0.3)))


func _focus_tab(index: int) -> void:
	if _tabs != null:
		_tabs.current_tab = index


# ------------------------------------------------------- Aufgabentypen
func _configure_for_type() -> void:
	editor.set_snippets(mission.snippets)
	editor.set_provided(mission.provided, {}, mission.station_call)
	board.set_provided(mission.provided_names())
	match mission.type:
		Mission.TYPE_PREDICT:
			_setup_prediction()
		Mission.TYPE_CLICK_LINE:
			_setup_click_line()
		Mission.TYPE_PARSONS:
			_setup_parsons()
		_:
			_setup_code_task()
	if Game.is_solved(mission.id):
		_status.text = Ui.t("mission.bereits_geloest", "Diese Mission hast du bereits gelöst. Du kannst sie beliebig wiederholen.")


func _setup_code_task() -> void:
	editor.set_code(session.initial_code())
	editor.set_read_only(false)
	if mission.is_live():
		_probe_button = Ui.button(Ui.t("live.probelauf", "Probelauf (nur Beispiel, kostenlos)"), _on_probe)
		_actions.add_child(_probe_button)
		_run_button = Ui.primary_button(Ui.t("live.starten", "▶ Einsatz starten"), _on_run.bind(false))
		_actions.add_child(_run_button)
		# Hinter dem Startknopf, damit er beim Umbrechen in der ersten Zeile bleibt
		_actions.add_child(_build_assessment())
	else:
		_run_button = Ui.primary_button(Ui.t("mission.ausfuehren", "▶ Ausführen und prüfen"), _on_run.bind(false))
		_run_button.tooltip_text = Ui.t("mission.ausfuehren_tipp", "Strg+Enter")
		_actions.add_child(_run_button)
		_step_button = Ui.button(Ui.t("mission.schritt", "Schritt für Schritt"), _on_run.bind(true))
		_actions.add_child(_step_button)


## Lagebeurteilung vor dem Einsatz: Wie viele Wellen hält das Programm?
## Freiwillig; eine zutreffende Einschätzung bringt ◆ (kein vierter Stern).
## Ein Auswahlfeld in der Knopfleiste, damit kein Platz verloren geht.
func _build_assessment() -> OptionButton:
	var opt := OptionButton.new()
	opt.add_item(Ui.t("lage.keine", "Lagebeurteilung: –"), 0)
	opt.add_item(Ui.t("lage.tipp_alle", "Tipp: Alle Wellen halten"), 1)
	opt.add_item(Ui.t("lage.tipp_fast_alle", "Tipp: 1–2 Ausfälle"), 2)
	opt.add_item(Ui.t("lage.tipp_mehr", "Tipp: mehr Ausfälle"), 3)
	opt.tooltip_text = Ui.t("lage.tipp", "Freiwillig: Schätze vor dem Einsatz, wie dein Programm abschneidet. Eine zutreffende Einschätzung bringt ◆.")
	opt.custom_minimum_size.y = 44
	opt.item_selected.connect(func(i: int) -> void: session.assessment = i - 1)
	_assessment = opt
	return opt


func _reset_assessment() -> void:
	if _assessment != null:
		_assessment.select(0)
	if session != null:
		session.assessment = -1


func _setup_prediction() -> void:
	var block := mission.prediction
	editor.set_code(mission.start_code)
	editor.set_read_only(true)
	var q := Ui.panel(Color(Ui.c_accent, 0.08), Ui.c_accent)
	var v := VBoxContainer.new()
	q.add_child(v)
	v.add_child(Ui.label("◆ " + str(block.get("frage", "")), 0, Ui.c_text, true))
	var options: Array = block.get("optionen", [])
	if str(block.get("art", "auswahl")) == "auswahl" and not options.is_empty():
		_option_group = ButtonGroup.new()
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 6)
		flow.add_theme_constant_override("v_separation", 6)
		v.add_child(flow)
		for i in options.size():
			var opt: Variant = options[i]
			var text := str(opt.get("text", "")) if opt is Dictionary else str(opt)
			var b := Button.new()
			b.text = text
			b.toggle_mode = true
			b.button_group = _option_group
			b.add_theme_font_override("font", Ui.font_mono)
			b.custom_minimum_size = Vector2(70, 44)
			flow.add_child(b)
			_option_buttons.append(b)
	else:
		_answer_edit = LineEdit.new()
		_answer_edit.placeholder_text = Ui.t("vorhersage.eingabe", "Deine Vorhersage")
		_answer_edit.add_theme_font_override("font", Ui.font_mono)
		_answer_edit.text_submitted.connect(func(_t: String) -> void: _on_submit_prediction())
		v.add_child(_answer_edit)
	_interaction.add_child(q)
	_interaction.move_child(q, 0)
	_check_button = Ui.primary_button(Ui.t("vorhersage.abgeben", "Vorhersage abgeben"), _on_submit_prediction)
	_actions.add_child(_check_button)


func _setup_click_line() -> void:
	editor.set_code(mission.start_code)
	editor.set_read_only(true)
	editor.set_line_select_mode(true)
	var q := Ui.panel(Color(Ui.c_accent, 0.08), Ui.c_accent)
	q.add_child(Ui.label("◆ " + str(mission.click_line.get("frage", "")), 0, Ui.c_text, true))
	_interaction.add_child(q)
	_interaction.move_child(q, 0)
	_status.text = Ui.t("zeile.anleitung", "Klicke die Zeile(n) im Code an. Nochmal klicken hebt die Auswahl auf.")
	_check_button = Ui.primary_button(Ui.t("zeile.pruefen", "Auswahl prüfen"), _on_check_lines)
	_actions.add_child(_check_button)
	_run_button = Ui.button(Ui.t("zeile.beobachten", "Ausführen und beobachten"), _on_observe)
	_actions.add_child(_run_button)


func _setup_parsons() -> void:
	var block := mission.parsons
	parsons = ParsonsBoard.new()
	parsons.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parsons.setup(block.get("zeilen", []), block.get("ablenker", []), bool(block.get("einrueckung", false)), hash(mission.id))
	_interaction.add_child(parsons)
	_interaction.move_child(parsons, 0)
	editor.set_read_only(true)
	editor.set_title(Ui.t("parsons.vorschau", "Zusammengesetztes Programm"))
	editor.custom_minimum_size = Vector2(0, 120)
	editor.code_edit.custom_minimum_size.y = 90
	editor.size_flags_vertical = Control.SIZE_FILL
	editor.set_code("")
	parsons.changed.connect(func() -> void: editor.set_code(MissionSession.parsons_code(parsons.program_blocks())))
	_check_button = Ui.primary_button(Ui.t("parsons.pruefen", "▶ Programm prüfen"), _on_check_parsons)
	# Direkt unter den Bausteinen, damit der Knopf ohne Scrollen sichtbar ist
	parsons.add_action(_check_button)


# ---------------------------------------------------------------- Aktionen
func _set_busy(value: bool) -> void:
	_busy = value
	for b: Button in [_run_button, _step_button, _check_button, _probe_button, _hint_button, _assessment]:
		if b != null:
			b.disabled = value
	if value:
		_status.text = Ui.t("mission.laeuft", "Bordcomputer rechnet …")
		if not Python.is_ready():
			_status.text = Ui.t("mission.python_laedt", "Python-Kern startet noch, einen Moment …")
	else:
		_update_hint_button()


func _on_run(step_mode: bool) -> void:
	if _busy:
		return
	_set_busy(true)
	var code := editor.get_code()
	var outcome: Dictionary = await session.run(code, true)
	_executed_code = code
	_set_busy(false)
	await _show_outcome(outcome, step_mode)


func _on_probe() -> void:
	if _busy:
		return
	_set_busy(true)
	var code := editor.get_code()
	var request := mission.build_request(code, session.new_seed(), Content.test_texts, {"nur_beispiel": true})
	var result: Dictionary = await Python.run(request, session.hard_limit_ms())
	_set_busy(false)
	var outcome := {"ergebnis": result, "tests": result.get("tests", {}), "probelauf": true}
	if result.get("fehler") is Dictionary:
		outcome["erklaerung"] = ErrorExplainer.explain(result["fehler"], Content.error_texts)
	_executed_code = code
	await _show_outcome(outcome, false)


## „Verlorene Welle ansehen“: den Fall mit demselben Code und Seed wie im
## letzten Lauf erneut ausführen, diesmal mit Spur. Zählt nicht als Versuch
## und nicht als Einsatz.
func _on_view_case(index: int) -> void:
	if _busy or _executed_code.is_empty():
		return
	_set_busy(true)
	var request := mission.build_request(_executed_code, session.current_seed, Content.test_texts, {"fall_index": index})
	var result: Dictionary = await Python.run(request, session.hard_limit_ms())
	_set_busy(false)
	if editor.get_code() != _executed_code:
		editor.set_code(_executed_code)
	var outcome := {"ergebnis": result, "tests": result.get("tests", {}), "fall_ansicht": true}
	_last_view = outcome
	if result.get("fehler") is Dictionary:
		outcome["erklaerung"] = ErrorExplainer.explain(result["fehler"], Content.error_texts)
	await _show_outcome(outcome, true)
	_focus_tab(1)


func _on_observe() -> void:
	if _busy:
		return
	_set_busy(true)
	var request := mission.build_request(mission.start_code, session.new_seed(), Content.test_texts)
	request.erase("tests")
	var result: Dictionary = await Python.run(request, session.hard_limit_ms())
	_set_busy(false)
	_executed_code = mission.start_code
	_load_trace(result, true)
	_focus_tab(1)


func _on_submit_prediction() -> void:
	if _busy:
		return
	var answer := ""
	var index := -1
	if _answer_edit != null:
		answer = _answer_edit.text.strip_edges()
	else:
		for i in _option_buttons.size():
			if _option_buttons[i].button_pressed:
				index = i
				answer = _option_buttons[i].text
	if answer.is_empty():
		_status.text = Ui.t("vorhersage.erst_waehlen", "Wähle oder schreibe zuerst deine Vorhersage.")
		return
	_set_busy(true)
	if machine is StationMachine:
		(machine as StationMachine).set_prediction(answer)
	var outcome: Dictionary = await session.evaluate_prediction(answer, index)
	_set_busy(false)
	var executed := str(mission.prediction.get("code", mission.start_code))
	if executed != mission.start_code:
		editor.set_title(Ui.t("vorhersage.ausgefuehrt_variante", "Ausgeführt wurde die veränderte Fassung:"))
		editor.set_code(executed)
	_executed_code = executed
	feedback.clear()
	feedback.add_prediction(outcome)
	if outcome.has("erklaerung"):
		feedback.add_error(outcome["erklaerung"])
	_load_trace(outcome.get("ergebnis", {}), false)
	if bool(mission.prediction.get("schrittmodus", false)) or not outcome.get("richtig", false):
		player.go(int(outcome.get("abweichung_schritt", 0)) if not outcome.get("richtig", false) else 0)
		if outcome.get("richtig", false):
			player.set_playing(true)
	_show_solved_once()
	_status.text = ""
	_focus_tab(2)


func _on_check_lines() -> void:
	var lines := editor.selected_lines()
	if lines.is_empty():
		_status.text = Ui.t("zeile.erst_waehlen", "Wähle zuerst mindestens eine Zeile aus.")
		return
	var outcome := session.check_lines(lines)
	feedback.clear()
	if outcome["richtig"]:
		feedback.add_info("[b]✓ %s[/b]\n%s" % [Ui.t("zeile.richtig", "Genau richtig!"), FeedbackPanel._escape(str(mission.click_line.get("erklaerung", "")))], Ui.c_ok)
		_show_solved_once()
	else:
		var msg := str(mission.click_line.get("rueckmeldung_falsch", Ui.t("zeile.falsch", "Noch nicht ganz. Schau dir genau an, wo ein Wert zugewiesen wird.")))
		var details := ""
		var wrong: Array = outcome["falsch"]
		if not wrong.is_empty():
			# Die Zeilennummern erst ab dem dritten Versuch nennen, sonst lässt
			# sich die Lösung durch Ausschluss erraten (Balance-Prüfung, Änderung 1).
			if int(outcome.get("versuch", 0)) >= ZEILEN_NENNEN_AB:
				details += "\n" + Ui.tf("zeile.falsche", {"zeilen": ", ".join(PackedStringArray(wrong.map(func(x: int) -> String: return str(x))))}, "Diese Auswahl passt nicht: Zeile {zeilen}")
			elif wrong.size() == 1:
				details += "\n" + Ui.t("zeile.falsche_eine", "Eine der gewählten Zeilen stimmt noch nicht.")
			else:
				details += "\n" + Ui.tf("zeile.falsche_anzahl", {"anzahl": wrong.size()}, "{anzahl} der gewählten Zeilen stimmen noch nicht.")
		if not (outcome["fehlend"] as Array).is_empty():
			details += "\n" + Ui.t("zeile.fehlen", "Es fehlt noch mindestens eine Zeile.")
		feedback.add_info("[b]▲ %s[/b]%s" % [FeedbackPanel._escape(msg), details], Ui.c_warn)
	_update_hint_button()
	_focus_tab(2)


func _on_check_parsons() -> void:
	if _busy:
		return
	var blocks := parsons.program_blocks()
	if blocks.is_empty():
		_status.text = Ui.t("parsons.leer", "Lege zuerst Bausteine in dein Programm.")
		return
	var code := MissionSession.parsons_code(blocks)
	editor.set_code(code)
	_set_busy(true)
	var outcome: Dictionary = await session.run(code, true)
	_set_busy(false)
	_executed_code = code
	await _show_outcome(outcome, false)


func _on_restore() -> void:
	editor.set_code(mission.start_code)
	session.save_code(mission.start_code)
	_status.text = Ui.t("editor.wiederhergestellt", "Ursprungscode wiederhergestellt.")


# ------------------------------------------------------------ Auswertung
func _show_outcome(outcome: Dictionary, step_mode: bool) -> void:
	feedback.clear()
	_status.text = ""
	if outcome.has("interner_fehler"):
		feedback.add_info("[b]%s[/b]\n%s" % [Ui.t("mission.interner_fehler", "Der Bordcomputer hat ein Problem."), FeedbackPanel._escape(str(outcome["interner_fehler"]))], Ui.c_error)
		return
	var result: Dictionary = outcome.get("ergebnis", {})
	if result.has("testfehler"):
		feedback.add_info("[b]%s[/b]\n[code]%s[/code]" % [str(result["testfehler"]), FeedbackPanel._escape(str(result.get("testfehler_details", "")).right(600))], Ui.c_error)
	var explanation: Dictionary = outcome.get("erklaerung", {})
	if not explanation.is_empty():
		feedback.add_error(explanation)
		if int(explanation.get("zeile", 0)) > 0:
			editor.mark_error_line(int(explanation["zeile"]))
	_load_trace(result, not step_mode)
	if step_mode:
		player.first()
	var beispiel: Dictionary = result.get("beispiel", {})
	if not beispiel.is_empty():
		var station := mission.station_call.duplicate()
		if not station.is_empty() and beispiel.has("aufruf"):
			station["aufruf"] = str(beispiel["aufruf"])
			var info: Dictionary = result.get("station", {}) if result.get("station") is Dictionary else {}
			if bool(info.get("aufgerufen", false)):
				station["rueckgabe"] = str((info.get("rueckgabe", {}) as Dictionary).get("r", ""))
		editor.set_provided(mission.provided, beispiel.get("werte", {}), station)
	var tests: Dictionary = outcome.get("tests", {})
	if mission.is_live() and outcome.has("live"):
		await _animate_waves(tests)
		feedback.add_live_result(outcome["live"])
		if outcome.has("lage"):
			feedback.add_assessment(outcome["lage"])
		_reset_assessment()
	if outcome.get("fall_ansicht", false):
		var title := str((result.get("beispiel", {}) as Dictionary).get("titel", ""))
		feedback.add_info(Ui.tf("tests.ansicht_info", {"titel": title},
			"Du siehst „{titel}“ mit deinem letzten Code, Schritt für Schritt. Das zählt nicht als Versuch."), Ui.c_accent)
	feedback.add_tests(tests, mission.is_live(), not outcome.get("probelauf", false) and not outcome.get("fall_ansicht", false))
	if outcome.get("probelauf", false):
		feedback.add_info(Ui.t("live.probelauf_info", "Probelauf: Nur der Beispielfall wurde geprüft. Im Einsatz kommen zufällige Wellen und Randfälle dazu."))
	if outcome.get("geloest", false):
		_show_solved_once()
	if outcome.has("werkzeug") and outcome.get("geloest", false):
		feedback.add_info(Ui.tf("werkzeug.gespeichert", {"name": outcome["werkzeug"]},
			"◆ Deine Funktion {name}() liegt jetzt im Werkzeugkasten. Du brauchst sie später wieder."), Ui.c_accent)
	if outcome.has("referenz_schritte"):
		feedback.add_efficiency(int(outcome["schritte"]), int(outcome["referenz_schritte"]), bool(outcome.get("effizient", false)))
	_update_hint_button()
	feedback.scroll_top()
	if Ui.narrow:
		_focus_tab(2 if not explanation.is_empty() or not tests.is_empty() else 1)


func _show_solved_once() -> void:
	if _solved_shown:
		return
	_solved_shown = true
	var text := Ui.t("mission.geloest", "Mission erfüllt!")
	var outcome: Dictionary = session.last_outcome
	if mission.type == "vorhersage" and not outcome.get("richtig", true):
		# Ehrlich bleiben: Eine falsche Vorhersage ist abgeglichen, nicht gelöst.
		text = Ui.t("vorhersage.abgeglichen", "Vorhersage abgeglichen. Merke dir, wo die Ausführung anders lief, dann geht es weiter.")
		feedback.add_success(text)
		return
	if session.progress.get("eigenstaendig", false):
		text += " " + Ui.t("mission.eigenstaendig", "Abzeichen „Eigenständig gelöst“.")
	feedback.add_success(text)
	Sfx.play("erfolg")


func _load_trace(result: Dictionary, jump_to_end: bool) -> void:
	_last_index = -1
	_trace_result = result
	if machine != null:
		machine.reset()
	board.clear()
	board.set_provided(PackedStringArray(result.get("bereitgestellt", [])))
	console.clear()
	editor.clear_marks()
	var trace: Array = result.get("spur", [])
	player.load_trace(trace)
	if jump_to_end and not trace.is_empty():
		player.last()
	var err: Variant = result.get("fehler")
	if err is Dictionary and err.get("zeile") != null:
		editor.mark_error_line(int(err["zeile"]))
	if trace.is_empty():
		console.show_output(str(result.get("ausgabe", "")), -1, PackedStringArray(), bool(result.get("ausgabe_gekuerzt", false)))
	if result.get("spur_gekuerzt", false):
		_status.text = Ui.t("vis.spur_gekuerzt", "Hinweis: Die Spur zeigt nur die ersten Schritte, das Programm lief länger.")


func _on_step(index: int, step: Dictionary) -> void:
	var animate := index == _last_index + 1
	_last_index = index
	board.show_step(step, animate)
	var kind := str(step.get("e", ""))
	if kind == "ende" or kind == "fehler":
		editor.mark_current_line(0)
	else:
		editor.mark_current_line(int(step.get("z", 0)))
	var result := session.last_result
	var inputs := PackedStringArray()
	for i in range(0, index + 1):
		var s: Dictionary = player.steps[i]
		if s.has("in"):
			inputs.append(str(s["in"]))
	console.show_output(str(result.get("ausgabe", "")), int(step.get("o", 0)), inputs, bool(result.get("ausgabe_gekuerzt", false)))
	if machine != null:
		machine.show_values(_machine_values(step), animate)


## Werte für die Maschine: alle Rahmen (Hauptprogramm, dann Arbeitsbereiche)
## und der Rückgabewert, den die Station bekommt (ab Kapitel 5).
func _machine_values(step: Dictionary) -> Dictionary:
	var vars := {}
	var frames: Array = step.get("st", [])
	for f: Dictionary in frames:
		vars.merge(f.get("v", {}), true)
	var kind := str(step.get("e", ""))
	if kind == "rueckgabe" and frames.size() == 2 and not mission.station_call.is_empty():
		vars["rueckgabe"] = step.get("rw", {})
	elif kind == "ende" or kind == "fehler":
		var info: Variant = _trace_result.get("station")
		if info is Dictionary:
			if info.get("argumente") is Dictionary:
				vars.merge(info["argumente"], false)
			if bool(info.get("aufgerufen", false)):
				vars["rueckgabe"] = info.get("rueckgabe", {})
	return vars


func _animate_waves(tests: Dictionary) -> void:
	if machine == null:
		return
	_set_busy(true)
	_focus_tab(1)
	for c: Dictionary in tests.get("faelle", []):
		var shown: Dictionary = (c.get("anzeige", {}) as Dictionary).duplicate() if c.get("anzeige") is Dictionary else {}
		if c.has("rueckgabe"):
			shown["rueckgabe"] = c["rueckgabe"]
		machine.reset()
		machine.show_values(shown, true)
		var title := str(c.get("titel", ""))
		var ok: bool = c.get("bestanden", false)
		machine.show_wave_result(ok, title + ("" if ok else " – " + Ui.t("live.ausfall", "Ausfall!")))
		Sfx.play("welle_ok" if ok else "welle_aus")
		await get_tree().create_timer(WAVE_DELAY / maxf(0.5, player.speed)).timeout
	machine.clear_status()
	_set_busy(false)


# ---------------------------------------------------------------- Hinweise
func _update_hint_button() -> void:
	if _hint_button == null or session == null:
		return
	var total := mission.hints.size()
	var shown := session.hints_revealed()
	if total == 0 or shown >= total:
		_hint_button.disabled = true
		_hint_button.text = Ui.t("hinweis.alle", "Keine weiteren Hinweise")
		return
	var next := shown + 1
	var label := Ui.tf("hinweis.knopf_stufe", {"stufe": next, "gesamt": total}, "Hinweis {stufe}/{gesamt}")
	if next == total:
		label = Ui.t("hinweis.knopf_loesung", "Lösung zeigen")
	if mission.is_live() and session.next_hint_costs_independence():
		label += " (−★)"
	elif mission.is_live() and next <= Scoring.free_hint_stages(Content.rules, mission.mode):
		label += " (" + Ui.t("hinweis.frei", "frei") + ")"
	_hint_button.text = label
	var reason := session.next_hint_block_reason()
	_hint_button.disabled = _busy
	_hint_button.tooltip_text = _hint_reason_text(reason) if not reason.is_empty() else ""


func _hint_reason_text(reason: String) -> String:
	match reason:
		"erst_versuchen":
			return Ui.tf("hinweis.erst_versuchen", {"n": Scoring.required_attempts_for_solution(Content.rules, mission.mode) - session.attempts()},
				"Die Lösung gibt es erst nach eigenen Versuchen. Probiere es noch {n}-mal selbst.")
		"keine_weiteren":
			return Ui.t("hinweis.alle", "Keine weiteren Hinweise")
	return ""


func _on_hint_pressed() -> void:
	var reason := session.next_hint_block_reason()
	if not reason.is_empty():
		_status.text = _hint_reason_text(reason)
		return
	if mission.is_live() and session.next_hint_costs_independence():
		var dialog := ConfirmationDialog.new()
		dialog.dialog_text = Ui.t("hinweis.bestaetigen", "Ab diesem Hinweis gibt es keinen Stern für Eigenständigkeit mehr. Anzeigen?")
		dialog.ok_button_text = Ui.t("hinweis.ja", "Hinweis anzeigen")
		dialog.cancel_button_text = Ui.t("allgemein.abbrechen", "Abbrechen")
		add_child(dialog)
		dialog.confirmed.connect(_reveal_hint)
		dialog.popup_centered()
		return
	_reveal_hint()


func _reveal_hint() -> void:
	var r := session.reveal_next_hint()
	if r.get("ok", false):
		feedback.add_hint(int(r["stufe"]), mission.hints.size(), str(r["text"]), bool(r["kostet_eigenstaendigkeit"]) and mission.is_live())
		Sfx.play("hinweis")
		await get_tree().process_frame
		feedback.scroll_vertical = int(feedback.get_v_scroll_bar().max_value)
		_focus_tab(2)
	_update_hint_button()


# ---------------------------------------------------------------- Tastatur
func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed:
		return
	var key := event as InputEventKey
	if controls.handle_key(key):
		accept_event()
		return
	if key.ctrl_pressed and (key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER):
		if _run_button != null and mission.is_code_task():
			_on_run(false)
		elif _check_button != null:
			_check_button.pressed.emit()
		accept_event()
	elif key.alt_pressed and key.keycode == KEY_H:
		_on_hint_pressed()
		accept_event()
	elif key.keycode == KEY_ESCAPE:
		back_requested.emit()
		accept_event()


# ---------------------------------------------------------- Für E2E-Tests
func e2e_state() -> Dictionary:
	var step := player.current()
	var vars := {}
	if not step.is_empty() and not (step.get("st", []) as Array).is_empty():
		for k: String in step["st"][0].get("v", {}):
			vars[k] = step["st"][0]["v"][k].get("r")
	return {
		"mission": mission.id,
		"typ": mission.type,
		"code": editor.get_code(),
		"schritt": player.index,
		"schritte": player.steps.size(),
		"zeile": int(step.get("z", 0)),
		"variablen": vars,
		"geloest": Game.is_solved(mission.id),
		"hinweise": session.hints_revealed(),
		"hinweis_knopf": _hint_button.text,
		"versuche": session.attempts(),
		"beschaeftigt": _busy,
		"letztes": _summarize(session.last_outcome),
		"ansicht": _summarize(_last_view),
		# Anteil der Anzeige-Spalte an der Breite (nur breites Layout sinnvoll)
		"anzeige_anteil": _vis_panel.size.x / maxf(1.0, _body.size.x),
		"parsons_untereinander": parsons != null and parsons.columns_stacked(),
		"station": session.last_result.get("station", {}),
		"maschine": (machine as StationMachine).values if machine is StationMachine else {},
		"rahmen": (step.get("st", []) as Array).map(func(f: Dictionary) -> String: return str(f.get("name", ""))),
		"ereignis": str(step.get("e", "")),
		"station_anzeige": editor.provided_text(),
	}


func _summarize(outcome: Dictionary) -> Dictionary:
	var result: Dictionary = outcome.get("ergebnis", {})
	var tests: Dictionary = outcome.get("tests", {})
	return {
		"geloest": outcome.get("geloest", false),
		"richtig": outcome.get("richtig", null),
		"fehler": (outcome.get("erklaerung", {}) as Dictionary).get("schluessel"),
		"fehler_titel": (outcome.get("erklaerung", {}) as Dictionary).get("titel"),
		"fehler_zeile": (outcome.get("erklaerung", {}) as Dictionary).get("zeile"),
		"tests_bestanden": tests.get("bestanden", null),
		"zaehler": tests.get("zaehler", {}),
		"live": outcome.get("live", {}),
		"ausgabe": result.get("ausgabe", ""),
		"schritte": outcome.get("schritte", result.get("schritte", 0)),
		"referenz_schritte": outcome.get("referenz_schritte", 0),
		"effizient": outcome.get("effizient", false),
		"faelle": (tests.get("faelle", []) as Array).map(func(c: Dictionary) -> Dictionary:
			return {"index": c.get("index", -1), "bestanden": c.get("bestanden", false), "titel": c.get("titel", ""), "meldung": c.get("meldung")}),
		"beispiel_index": (result.get("beispiel", {}) as Dictionary).get("index", -1),
		"fall_ansicht": outcome.get("fall_ansicht", false),
		"lage": outcome.get("lage", {}),
	}


func e2e_set_code(code: String) -> void:
	editor.set_code(code)
	session.save_code(code)


func e2e_run(step_mode: bool = false) -> void:
	if mission.type == Mission.TYPE_PARSONS:
		await _on_check_parsons()
	else:
		await _on_run(step_mode)


func e2e_probe() -> void:
	await _on_probe()


func e2e_view_case(index: int) -> void:
	await _on_view_case(index)


func e2e_predict(answer: String) -> void:
	if _answer_edit != null:
		_answer_edit.text = answer
	else:
		for b in _option_buttons:
			b.button_pressed = b.text == answer
	await _on_submit_prediction()


func e2e_click_lines(lines: Array) -> void:
	editor.set_line_select_mode(true)
	for l: Variant in lines:
		editor.toggle_line(int(l))
	_on_check_lines()


func e2e_parsons(blocks: Array) -> void:
	parsons.set_program(blocks)


func e2e_hint() -> Dictionary:
	var reason := session.next_hint_block_reason()
	if not reason.is_empty():
		return {"ok": false, "grund": reason}
	var r := session.reveal_next_hint()
	if r.get("ok", false):
		feedback.add_hint(int(r["stufe"]), mission.hints.size(), str(r["text"]), bool(r["kostet_eigenstaendigkeit"]) and mission.is_live())
	_update_hint_button()
	return r
