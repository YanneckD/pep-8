class_name ChallengeScreen
extends Control
## Herausforderungen unter Mitschülerinnen und Mitschülern (Balance-Prüfung):
## eine eigene Abwehr-Herausforderung entwerfen, prüfen und als Datei
## weitergeben, fremde Herausforderungen laden und spielen.
## Kein Vergleich und keine Rangliste: Es zählt nur „gelöst“.

var main: Node
var _list: VBoxContainer
var _status: Label
var _title_edit: LineEdit
var _desc_edit: TextEdit
var _ref_edit: CodeEdit
var _cases_edit: TextEdit
var _check_button: Button
var _save_button: Button
var _result: RichTextLabel
var _checked_payload: Dictionary = {}
var _file_cb: JavaScriptObject

const DEFAULT_REFERENCE := "def abwehr(angriffe):\n    plan = []\n    for angriff in angriffe:\n        plan.append(\"Schild\")\n    return plan\n"
const DEFAULT_CASES := "[\"Laser\", \"EMP\"]\n[]\n[\"Rakete\", \"Rakete\", \"Laser\"]\n"


func _init(main_node: Node) -> void:
	main = main_node


func _ready() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	var framed := Ui.margin(v, 16)
	framed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(framed)

	var head := HBoxContainer.new()
	v.add_child(head)
	var back := Ui.button(Ui.t("mission.zurueck", "◀ Zurück"), func() -> void: main.open_station())
	head.add_child(back)
	var heading := Ui.label(Ui.t("herausforderung.titel", "Herausforderungen"), 24, Ui.c_text, true)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(heading)
	v.add_child(Ui.label(Ui.t("herausforderung.erklaerung", "Entwirf eine Angriffsfolge mit eigener Regel und fordere deine Mitschülerinnen und Mitschüler heraus. Wer gute Fälle auswählt, muss die eigene Regel genau durchdacht haben: Denk an leere Listen und Sonderfälle."), 0, Ui.c_text_dim))

	# ---------------------------------------------------- Empfangen
	v.add_child(Ui.label(Ui.t("herausforderung.empfangen", "Empfangene Herausforderungen"), 18, Ui.c_accent, true))
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	v.add_child(row)
	row.add_child(Ui.button(Ui.t("herausforderung.laden", "Herausforderung laden (.pep8h)"), _load_file))
	_status = Ui.label("", 14, Ui.c_text_dim)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_status)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	v.add_child(_list)
	_refresh_list()

	# ---------------------------------------------------- Entwerfen
	v.add_child(Ui.label(Ui.t("herausforderung.entwerfen", "Eigene Herausforderung entwerfen"), 18, Ui.c_accent, true))
	v.add_child(Ui.label(Ui.t("herausforderung.schritte", "1. Denk dir eine Regel aus, nach der abwehr(angriffe) antwortet.\n2. Schreibe sie als Referenzlösung. Sie bleibt bei dir und kommt nicht in die Datei.\n3. Wähle mindestens drei Angriffsfolgen, je Zeile eine Liste. Die Station berechnet daraus die erwarteten Rückgaben."), 0, Ui.c_text_dim))
	var draft := Game.challenge_draft
	v.add_child(Ui.label(Ui.t("herausforderung.feld_titel", "Titel"), 14, Ui.c_text_dim))
	_title_edit = LineEdit.new()
	_title_edit.max_length = Challenge.MAX_TITLE
	_title_edit.text = str(draft.get("titel", ""))
	_title_edit.placeholder_text = Ui.t("herausforderung.titel_beispiel", "z. B. Doppelschlag")
	v.add_child(_title_edit)
	v.add_child(Ui.label(Ui.t("herausforderung.feld_beschreibung", "Beschreibung für die anderen (die Regel nur andeuten)"), 14, Ui.c_text_dim))
	_desc_edit = TextEdit.new()
	_desc_edit.custom_minimum_size = Vector2(0, 80)
	_desc_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_desc_edit.text = str(draft.get("beschreibung", ""))
	v.add_child(_desc_edit)
	v.add_child(Ui.label(Ui.t("herausforderung.feld_referenz", "Referenzlösung (bleibt bei dir)"), 14, Ui.c_text_dim))
	_ref_edit = CodeEdit.new()
	_ref_edit.custom_minimum_size = Vector2(0, 190)
	_ref_edit.add_theme_font_override("font", Ui.font_mono)
	_ref_edit.indent_automatic = true
	_ref_edit.indent_use_spaces = true
	_ref_edit.indent_size = 4
	_ref_edit.gutters_draw_line_numbers = true
	_ref_edit.text = str(draft.get("referenz", DEFAULT_REFERENCE))
	v.add_child(_ref_edit)
	v.add_child(Ui.label(Ui.tf("herausforderung.feld_faelle", {"min": Challenge.MIN_CASES, "max": Challenge.MAX_CASES}, "Angriffsfolgen ({min} bis {max}, je Zeile eine Python-Liste)"), 14, Ui.c_text_dim))
	_cases_edit = TextEdit.new()
	_cases_edit.custom_minimum_size = Vector2(0, 120)
	_cases_edit.add_theme_font_override("font", Ui.font_mono)
	_cases_edit.text = str(draft.get("faelle", DEFAULT_CASES))
	v.add_child(_cases_edit)
	for e: Control in [_title_edit, _desc_edit, _ref_edit, _cases_edit]:
		e.connect("text_changed", _on_draft_changed)

	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", 8)
	v.add_child(actions)
	_check_button = Ui.primary_button(Ui.t("herausforderung.pruefen", "▶ Herausforderung prüfen"), _check)
	actions.add_child(_check_button)
	_save_button = Ui.button(Ui.t("herausforderung.speichern", "Als Datei speichern"), _save)
	_save_button.disabled = true
	actions.add_child(_save_button)
	_result = Ui.rich()
	v.add_child(_result)
	back.grab_focus()


func _exit_tree() -> void:
	if _title_edit != null:
		_store_draft()


func _store_draft() -> void:
	Game.challenge_draft = {
		"titel": _title_edit.text,
		"beschreibung": _desc_edit.text,
		"referenz": _ref_edit.text,
		"faelle": _cases_edit.text,
	}
	Game.save_game()


func _on_draft_changed(_arg: Variant = null) -> void:
	# Nach jeder Änderung muss neu geprüft werden
	_checked_payload = {}
	if _save_button != null:
		_save_button.disabled = true


# ---------------------------------------------------------------- Liste
func _refresh_list() -> void:
	for c in _list.get_children():
		c.queue_free()
	if Game.challenges.is_empty():
		_list.add_child(Ui.label(Ui.t("herausforderung.keine", "Noch keine geladen. Lass dir eine .pep8h-Datei geben und lade sie hier."), 14, Ui.c_text_dim))
		return
	for id: String in Game.challenges:
		var entry: Dictionary = Game.challenges[id]
		var payload: Dictionary = entry.get("payload", {})
		var p := Ui.panel(Ui.c_panel, Ui.c_border)
		var box := VBoxContainer.new()
		p.add_child(Ui.margin(box, 10))
		var solved := Game.is_solved(id)
		box.add_child(Ui.label(("✓ " if solved else "◆ ") + str(payload.get("titel", "")), 18, Ui.c_ok if solved else Ui.c_text, true))
		var info := Ui.tf("herausforderung.von", {"autor": str(payload.get("autor", "?")), "n": Challenge.cases_of(payload).size()}, "von {autor} · {n} Angriffsfolgen")
		if not bool(entry.get("signiert", false)):
			info += " · " + Ui.t("herausforderung.unsigniert", "unsigniert")
		box.add_child(Ui.label(info, 14, Ui.c_text_dim))
		var desc := str(payload.get("beschreibung", ""))
		if not desc.is_empty():
			var d := Ui.label(desc, 14, Ui.c_text)
			d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			box.add_child(d)
		var buttons := HFlowContainer.new()
		buttons.add_theme_constant_override("h_separation", 8)
		box.add_child(buttons)
		buttons.add_child(Ui.button(Ui.t("herausforderung.spielen", "Annehmen") if not solved else Ui.t("herausforderung.nochmal", "Nochmal spielen"), _play.bind(id)))
		buttons.add_child(Ui.button(Ui.t("herausforderung.entfernen", "Entfernen"), _remove.bind(id)))
		_list.add_child(p)


func _play(id: String) -> void:
	var m := Game.challenge_mission(id)
	if m != null:
		main.open_mission(m)


func _remove(id: String) -> void:
	Game.remove_challenge(id)
	_refresh_list()


func _load_file() -> void:
	var pep8 := JavaScriptBridge.get_interface("PEP8")
	if pep8 == null:
		_status.text = Ui.t("herausforderung.laden_nur_web", "Laden geht nur im Browser.")
		return
	_file_cb = JavaScriptBridge.create_callback(func(args: Array) -> void:
		if args.size() >= 2 and args[1] != null:
			import_text(str(args[1])))
	pep8.dateiWaehlen(".pep8h,.json", _file_cb)


## Auch für die E2E-Tests.
func import_text(text: String) -> Dictionary:
	var r := Game.add_challenge(text)
	if r.get("ok", false):
		_status.add_theme_color_override("font_color", Ui.c_ok)
		_status.text = Ui.t("herausforderung.geladen", "Herausforderung geladen.") if r.get("neu", true) \
			else Ui.t("herausforderung.schon_da", "Diese Herausforderung ist schon in deiner Liste.")
	else:
		_status.add_theme_color_override("font_color", Ui.c_error)
		_status.text = Ui.t("herausforderung.datei_fehler", "Das ist keine gültige Herausforderungsdatei.")
	_refresh_list()
	return r


# ---------------------------------------------------------------- Entwurf
func _case_lines() -> PackedStringArray:
	var lines := PackedStringArray()
	for line in _cases_edit.text.split("\n"):
		if not line.strip_edges().is_empty():
			lines.append(line.strip_edges())
	return lines


func _check() -> Dictionary:
	_store_draft()
	_checked_payload = {}
	_save_button.disabled = true
	if _title_edit.text.strip_edges().is_empty():
		_show_problem(Ui.t("herausforderung.problem_titel", "Gib der Herausforderung einen Titel."))
		return {"ok": false, "problem": "titel"}
	_check_button.disabled = true
	_result.text = Ui.t("herausforderung.prueft", "Die Station prüft deine Referenzlösung …")
	var r: Dictionary = await Challenge.check_draft(_ref_edit.text, _case_lines())
	_check_button.disabled = false
	if r.has("interner_fehler") or not r.has("ok"):
		_show_problem(Ui.t("herausforderung.problem_intern", "Die Prüfung ist fehlgeschlagen. Versuche es noch einmal."))
		return r
	if not r.get("ok", false):
		_show_problem(_problem_text(r))
		return r
	var payload := Challenge.build_payload(_title_edit.text, _desc_edit.text, str(r.get("faelle_json", "[]")), Game.display_name())
	_checked_payload = payload
	_save_button.disabled = false
	var lines := PackedStringArray()
	lines.append("[color=#%s]✓ %s[/color]" % [Ui.c_ok.to_html(false), Ui.t("herausforderung.gueltig", "Deine Referenzlösung besteht alle Fälle. Die Herausforderung ist gültig.")])
	for c: Dictionary in r.get("faelle", []):
		lines.append("[code]abwehr(%s)[/code] → [code]%s[/code]" % [_escape(str(c.get("titel", ""))), _escape(str(c.get("erwartet_text", "")))])
	lines.append(_escape(Ui.tf("herausforderung.autor_hinweis", {"autor": Game.display_name()}, "In der Datei steht als Autorin oder Autor: {autor}. Die Referenzlösung kommt nicht hinein.")))
	lines.append(Ui.t("herausforderung.randfall_tipp", "Prüfe selbst: Würde eine falsche Lösung an einem dieser Fälle scheitern? Wenn nicht, ergänze einen Randfall."))
	_result.text = "\n".join(lines)
	Sfx.play("erfolg")
	return r


func _problem_text(r: Dictionary) -> String:
	var line: Variant = r.get("zeile")
	var n := int(line) if line != null else 0
	var key := str(r.get("problem", ""))
	match key:
		"zu_wenige_faelle":
			return Ui.tf("herausforderung.problem_zu_wenige", {"min": Challenge.MIN_CASES}, "Es braucht mindestens {min} Angriffsfolgen.")
		"zu_viele_faelle":
			return Ui.tf("herausforderung.problem_zu_viele", {"max": Challenge.MAX_CASES}, "Höchstens {max} Angriffsfolgen.")
		"fall_zu_lang":
			return Ui.tf("herausforderung.problem_zu_lang", {"n": n}, "Folge {n} ist zu lang.")
		"fall_ungueltig", "fall_keine_liste":
			return Ui.tf("herausforderung.problem_liste", {"n": n}, "Folge {n} ist keine Python-Liste. Beispiel: [\"Laser\", \"EMP\"]")
		"fall_doppelt":
			return Ui.tf("herausforderung.problem_doppelt", {"n": n}, "Folge {n} kommt doppelt vor.")
		"rueckgabe_none":
			return Ui.tf("herausforderung.problem_none", {"n": n}, "Bei Folge {n} gibt deine Referenzlösung None zurück. Fehlt ein return?")
		"rueckgabe_ungueltig":
			return Ui.tf("herausforderung.problem_rueckgabe", {"n": n}, "Bei Folge {n} gibt deine Referenzlösung etwas zurück, das nicht in eine Datei passt. Erlaubt sind Zahlen, Texte, True/False und Listen davon.")
		"referenz_fehler":
			var e := ErrorExplainer.explain(r.get("fehler", {}) if r.get("fehler") is Dictionary else {}, Content.error_texts)
			return Ui.tf("herausforderung.problem_referenz", {"n": n, "fehler": "%s: %s" % [e.get("titel", ""), e.get("text", "")]}, "Deine Referenzlösung scheitert an Folge {n}. {fehler}")
	return key


func _show_problem(text: String) -> void:
	_result.text = "[color=#%s]✗ %s[/color]" % [Ui.c_error.to_html(false), _escape(text)]


func _escape(text: String) -> String:
	return text.replace("[", "[lb]")


func _save() -> String:
	if _checked_payload.is_empty():
		return ""
	var text := Challenge.build_file(_checked_payload, str(Game.profile.get("geheimnis", "")))
	var r := LocalFileProvider.new().submit(Challenge.file_name(str(_checked_payload.get("titel", ""))), text)
	Game.challenges_created += 1
	Game.save_game()
	_status.remove_theme_color_override("font_color")
	_status.text = Ui.tf("herausforderung.gespeichert", {"ort": r.get("ort", "")}, "Herausforderung gespeichert: {ort}. Gib die Datei weiter, zum Beispiel über die Klassenablage.")
	E2E.last_challenge = text
	return text


# ---------------------------------------------------------------- E2E
func e2e_draft(title: String, description: String, reference: String, cases: String) -> Dictionary:
	_title_edit.text = title
	_desc_edit.text = description
	_ref_edit.text = reference
	_cases_edit.text = cases
	var r: Dictionary = await _check()
	if r.get("ok", false):
		r["datei"] = _save()
	return r
