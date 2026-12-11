class_name SettingsScreen
extends Control
## Einstellungen: Schriftgröße, Kontrast, Sprache, Story, Zurücksetzen,
## Systemcheck. Alles per Tastatur bedienbar.

var main: Node
var _scale_label: Label


func _init(main_node: Node) -> void:
	main = main_node


func _ready() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 14)
	scroll.add_child(Ui.margin(v, 16))
	var head := HBoxContainer.new()
	v.add_child(head)
	var back := Ui.button(Ui.t("mission.zurueck", "◀ Zurück"), func() -> void: main.open_station())
	head.add_child(back)
	head.add_child(Ui.label(Ui.t("einstellungen.titel", "Einstellungen"), 24, Ui.c_text, true))

	# Schriftgröße
	v.add_child(Ui.label(Ui.t("einstellungen.schrift", "Schriftgröße der Oberfläche"), 0, Ui.c_text, true))
	var row := HBoxContainer.new()
	v.add_child(row)
	var slider := HSlider.new()
	slider.min_value = 0.8
	slider.max_value = 1.6
	slider.step = 0.1
	slider.value = float(Game.settings.get("schrift", 1.0))
	slider.custom_minimum_size = Vector2(240, 30)
	slider.accessibility_name = Ui.t("einstellungen.schrift", "Schriftgröße der Oberfläche")
	row.add_child(slider)
	_scale_label = Ui.label("%d %%" % int(slider.value * 100), 0, Ui.c_text)
	row.add_child(_scale_label)
	slider.drag_ended.connect(func(_c: bool) -> void: _apply_scale(slider.value))
	slider.value_changed.connect(func(val: float) -> void:
		_scale_label.text = "%d %%" % int(val * 100)
		if not slider.is_hovered():
			_apply_scale(val))

	var contrast := CheckBox.new()
	contrast.text = Ui.t("einstellungen.kontrast", "Hoher Kontrast")
	contrast.button_pressed = bool(Game.settings.get("kontrast", false))
	contrast.toggled.connect(func(on: bool) -> void:
		Game.settings["kontrast"] = on
		Game.save_game()
		Ui.apply_settings(float(Game.settings.get("schrift", 1.0)), on)
		main.open_settings())
	v.add_child(contrast)

	var story := CheckBox.new()
	story.text = Ui.t("einstellungen.story_aus", "Funksprüche vor und nach Missionen nicht automatisch zeigen (bleiben im Logbuch)")
	story.button_pressed = bool(Game.settings.get("story_aus", false))
	story.toggled.connect(func(on: bool) -> void:
		Game.settings["story_aus"] = on
		Game.save_game())
	v.add_child(story)

	var sound := CheckBox.new()
	sound.text = Ui.t("einstellungen.ton", "Töne")
	sound.button_pressed = bool(Game.settings.get("ton", true))
	sound.toggled.connect(func(on: bool) -> void:
		Game.settings["ton"] = on
		Game.save_game()
		Sfx.play("welle_ok"))
	v.add_child(sound)

	# Sprache
	if Content.languages.size() > 1:
		v.add_child(Ui.label(Ui.t("einstellungen.sprache", "Sprache"), 0, Ui.c_text, true))
		var langs := HFlowContainer.new()
		v.add_child(langs)
		for l: Dictionary in Content.languages:
			var code := str(l.get("code", ""))
			var b := Ui.button(str(l.get("name", code)), func() -> void:
				Game.settings["sprache"] = code
				Game.save_game()
				main._show(BootScreen.new(main)))
			b.disabled = code == Content.language
			langs.add_child(b)

	v.add_child(Ui.label(Ui.t("einstellungen.technik", "Technik"), 0, Ui.c_text, true))
	v.add_child(Ui.label(Ui.tf("einstellungen.python", {"info": Python.describe()}, "Python-Laufzeit: {info}"), 14, Ui.c_text_dim))
	v.add_child(Ui.label(Ui.tf("einstellungen.version", {"version": Game.GAME_VERSION}, "Spielversion {version}"), 14, Ui.c_text_dim))
	var reset := Ui.button(Ui.t("einstellungen.zuruecksetzen", "Spielstand löschen …"), _confirm_reset)
	v.add_child(reset)
	back.grab_focus()


func _apply_scale(val: float) -> void:
	Game.settings["schrift"] = val
	Game.save_game()
	Ui.apply_settings(val, bool(Game.settings.get("kontrast", false)))


func _confirm_reset() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.dialog_text = Ui.t("einstellungen.zuruecksetzen_frage", "Wirklich den gesamten Spielstand löschen? Sichere ihn vorher unter „Profil und Abgabe“.")
	dialog.ok_button_text = Ui.t("einstellungen.loeschen", "Löschen")
	dialog.cancel_button_text = Ui.t("allgemein.abbrechen", "Abbrechen")
	add_child(dialog)
	dialog.confirmed.connect(func() -> void:
		Game.reset_all()
		main._show(BootScreen.new(main)))
	dialog.popup_centered()
