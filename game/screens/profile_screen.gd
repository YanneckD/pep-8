class_name ProfileScreen
extends Control
## Profil und Abgabe: Zugangsschlüssel der Lehrkraft eingeben, freies Spiel
## mit Rufnamen, signierten Export erzeugen, Wochen-Code eingeben,
## Spielstand sichern/laden (Schulrechner werden oft zurückgesetzt).
##
## Datenschutz: Es werden nur Pseudonyme verwendet, keine Klarnamen.

var main: Node
var first_run: bool
var _key_edit: LineEdit
var _name_edit: LineEdit
var _week_edit: LineEdit
var _status: Label
var _info: RichTextLabel
var _file_cb: JavaScriptObject


func _init(main_node: Node, is_first_run: bool) -> void:
	main = main_node
	first_run = is_first_run


func _ready() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(minf(680.0, Ui.logical_size().x - 24.0), 0)
	v.add_theme_constant_override("separation", 14)
	center.add_child(Ui.margin(v, 16))

	if first_run:
		v.add_child(Ui.label(Ui.t("profil.willkommen", "Willkommen an Bord der PEP-8"), 26, Ui.c_zen, true))
		v.add_child(Ui.rich(Ui.t("profil.einleitung", "Die Station wurde angegriffen. Du übernimmst als Anwärterin oder Anwärter für Systemtechnik.\nHast du von deiner Lehrkraft einen Zugangsschlüssel bekommen? Dann gib ihn hier ein. Ohne Schlüssel kannst du frei spielen, aber keine gültige Abgabe erzeugen.")))
	else:
		var head := HBoxContainer.new()
		head.add_child(Ui.button(Ui.t("mission.zurueck", "◀ Zurück"), func() -> void: main.open_station()))
		head.add_child(Ui.label(Ui.t("profil.titel", "Profil und Abgabe"), 24, Ui.c_text, true))
		v.add_child(head)
		_info = Ui.rich("")
		v.add_child(_info)
		_refresh_info()

	# Zugangsschlüssel
	var key_panel := _panel(v, Ui.t("profil.schluessel_titel", "Zugangsschlüssel der Lehrkraft"))
	_key_edit = LineEdit.new()
	_key_edit.placeholder_text = "KLASSE-PSEUDONYM-XXXX-XXXX-XXXX-XXXX-X"
	_key_edit.add_theme_font_override("font", Ui.font_mono)
	_key_edit.text_submitted.connect(func(_t: String) -> void: _apply_key())
	key_panel.add_child(_key_edit)
	var key_row := HFlowContainer.new()
	key_row.add_theme_constant_override("h_separation", 8)
	key_panel.add_child(key_row)
	key_row.add_child(Ui.primary_button(Ui.t("profil.schluessel_pruefen", "Schlüssel übernehmen"), _apply_key))
	if OS.has_feature("web"):
		key_row.add_child(Ui.button(Ui.t("profil.schluessel_datei", "Schlüsseldatei laden"), _load_key_file))

	# Freies Spiel
	var name_panel := _panel(v, Ui.t("profil.frei_titel", "Ohne Schlüssel spielen"))
	name_panel.add_child(Ui.label(Ui.t("profil.frei_text", "Wähle einen Rufnamen. Bitte nicht deinen echten Namen, sondern einen Fantasienamen. Die Station spricht dich damit an."), 0, Ui.c_text_dim))
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = Ui.t("profil.rufname", "Rufname, z. B. Nova")
	_name_edit.max_length = 20
	_name_edit.text = str(Game.profile.get("rufname", ""))
	name_panel.add_child(_name_edit)
	name_panel.add_child(Ui.button(Ui.t("profil.frei_los", "Mit diesem Rufnamen spielen"), _apply_name))

	if not first_run:
		# Abgabe
		var export_panel := _panel(v, Ui.t("profil.export_titel", "Abgabe für die Lehrkraft"))
		export_panel.add_child(Ui.label(Ui.t("profil.export_text", "Erzeugt eine signierte Datei mit deinen Lösungen. Gib sie deiner Lehrkraft (z. B. über die Lernplattform)."), 0, Ui.c_text_dim))
		export_panel.add_child(Ui.primary_button(Ui.t("profil.export_knopf", "Abgabedatei erzeugen"), _export))
		# Wochen-Simulation
		var week_panel := _panel(v, Ui.t("profil.woche_titel", "Wochen-Simulation"))
		week_panel.add_child(Ui.label(Ui.t("profil.woche_text", "Gibt deine Lehrkraft einen Wochen-Code aus, bekommen alle im Live-Einsatz dieselben Angriffswellen."), 0, Ui.c_text_dim))
		var week_row := HBoxContainer.new()
		week_panel.add_child(week_row)
		_week_edit = LineEdit.new()
		_week_edit.placeholder_text = "W-123456"
		_week_edit.text = ("W-%d" % Game.week_seed) if Game.week_seed > 0 else ""
		_week_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		week_row.add_child(_week_edit)
		week_row.add_child(Ui.button(Ui.t("profil.woche_setzen", "Übernehmen"), _apply_week))
		# Sicherung
		var backup_panel := _panel(v, Ui.t("profil.sicherung_titel", "Spielstand sichern"))
		backup_panel.add_child(Ui.label(Ui.t("profil.sicherung_text", "Der Spielstand liegt nur in diesem Browser. Sichere ihn als Datei, wenn Schulrechner zurückgesetzt werden."), 0, Ui.c_text_dim))
		var b_row := HFlowContainer.new()
		b_row.add_theme_constant_override("h_separation", 8)
		backup_panel.add_child(b_row)
		b_row.add_child(Ui.button(Ui.t("profil.sichern", "Spielstand speichern"), _backup))
		if OS.has_feature("web"):
			b_row.add_child(Ui.button(Ui.t("profil.laden", "Spielstand laden"), _restore))

	_status = Ui.label("", 0, Ui.c_warn)
	v.add_child(_status)
	if first_run:
		_key_edit.grab_focus()


func _panel(parent: Control, title: String) -> VBoxContainer:
	var p := Ui.panel(Ui.c_panel, Ui.c_border)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	v.add_child(Ui.label(title, 0, Ui.c_text, true))
	parent.add_child(p)
	return v


func _refresh_info() -> void:
	if _info == null:
		return
	var who := Game.display_name()
	var lines := PackedStringArray()
	if Game.has_key():
		lines.append(Ui.tf("profil.angemeldet", {"name": who, "klasse": Game.profile.get("klasse", "")}, "Angemeldet als [b]{name}[/b] (Klasse {klasse}). Abgaben werden signiert."))
	else:
		lines.append(Ui.tf("profil.frei", {"name": who}, "Freies Spiel als [b]{name}[/b]. Ohne Zugangsschlüssel ist die Abgabe nicht gültig."))
	if not Game.load_problem.is_empty():
		lines.append("[color=#%s]%s[/color]" % [Ui.c_error.to_html(false), Ui.t("profil.spielstand_beschaedigt", "Dein gespeicherter Spielstand war beschädigt und konnte nicht geladen werden. Die beschädigte Datei wurde aufgehoben. Hast du eine Sicherung, lade sie unten unter „Spielstand sichern“.")])
	if Game.tampered:
		lines.append("[color=#%s]%s[/color]" % [Ui.c_error.to_html(false), Ui.t("profil.manipuliert", "Der Spielstand wurde außerhalb des Spiels verändert. Das wird in der Abgabe vermerkt.")])
	_info.text = "\n".join(lines)


func _apply_key() -> void:
	var result := Game.apply_key(_key_edit.text)
	if result.get("ok", false):
		_status.text = Ui.tf("profil.schluessel_ok", {"name": result["pseudonym"]}, "Schlüssel gültig. Willkommen, {name}!")
		_status.add_theme_color_override("font_color", Ui.c_ok)
		_refresh_info()
		if first_run:
			await get_tree().create_timer(0.8).timeout
			main.open_station()
	else:
		_status.add_theme_color_override("font_color", Ui.c_error)
		_status.text = Ui.t("profil.schluessel_fehler_" + str(result.get("fehler", "format")), "Der Schlüssel ist ungültig. Bitte genau abschreiben (Bindestriche beachten).")


func _apply_name() -> void:
	Game.set_free_name(_name_edit.text)
	if first_run:
		main.open_station()
	else:
		_refresh_info()
		_status.text = Ui.t("profil.gespeichert", "Gespeichert.")


func _export() -> void:
	var exp := Game.build_export()
	var r := LocalFileProvider.new().submit(exp["name"], exp["text"])
	if r.get("ok", false):
		var msg := Ui.tf("profil.export_ok", {"ort": r.get("ort", "")}, "Abgabedatei erzeugt: {ort}")
		if not exp["signiert"]:
			msg += "\n" + Ui.t("profil.export_unsigniert", "Achtung: ohne Zugangsschlüssel nicht signiert.")
		_status.text = msg
	else:
		_status.text = Ui.t("profil.export_fehler", "Die Datei konnte nicht erzeugt werden.")
	E2E.last_export = exp["text"]


func _apply_week() -> void:
	var t := _week_edit.text.strip_edges().to_upper().trim_prefix("W-").trim_prefix("W")
	if t.is_empty():
		Game.week_seed = 0
		_status.text = Ui.t("profil.woche_aus", "Wochen-Simulation ausgeschaltet.")
	elif t.is_valid_int() and t.to_int() > 0:
		Game.week_seed = t.to_int()
		_status.text = Ui.t("profil.woche_ok", "Wochen-Code übernommen.")
	else:
		_status.text = Ui.t("profil.woche_fehler", "Ungültiger Wochen-Code.")
	Game.save_game()


func _backup() -> void:
	var name_text := "pep8_spielstand_%s.json" % Game.display_name().to_lower()
	var r := LocalFileProvider.new().submit(name_text, Game.backup_text())
	_status.text = Ui.tf("profil.sicherung_ok", {"ort": r.get("ort", "")}, "Spielstand gesichert: {ort}")


func _restore() -> void:
	_pick_file(".json", func(_n: String, text: String) -> void:
		var r := Game.restore_backup(text)
		_status.text = Ui.t("profil.laden_ok", "Spielstand geladen.") if r.get("ok", false) else Ui.t("profil.laden_fehler", "Das ist keine gültige Spielstand-Datei.")
		_refresh_info())


func _load_key_file() -> void:
	_pick_file(".pep8key,.json,.txt", func(_n: String, text: String) -> void:
		_key_edit.text = text.strip_edges()
		_apply_key())


func _pick_file(accept: String, on_loaded: Callable) -> void:
	var pep8 := JavaScriptBridge.get_interface("PEP8")
	if pep8 == null:
		return
	_file_cb = JavaScriptBridge.create_callback(func(args: Array) -> void:
		if args.size() >= 2 and args[1] != null:
			on_loaded.call(str(args[0]), str(args[1])))
	pep8.dateiWaehlen(accept, _file_cb)
