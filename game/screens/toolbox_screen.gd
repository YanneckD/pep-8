class_name ToolboxScreen
extends Control
## Werkzeugkasten: eigene Funktionen, die in einer Mission bestanden haben
## und im Finale wieder in den Startcode kommen (Balance-Prüfung, Änderung 10).

var main: Node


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
	var heading := Ui.label(Ui.t("werkzeug.titel", "Werkzeugkasten"), 24, Ui.c_text, true)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(heading)
	v.add_child(Ui.label(Ui.t("werkzeug.erklaerung", "Hier liegen Funktionen, die du selbst geschrieben hast und die bestanden haben. Im Finale setzt die Station sie wieder ein."), 0, Ui.c_text_dim))
	if Game.toolbox.is_empty():
		v.add_child(Ui.label(Ui.t("werkzeug.leer", "Noch leer."), 0, Ui.c_text_dim))
	for name: String in Game.toolbox:
		var entry: Dictionary = Game.toolbox[name]
		var p := Ui.panel(Ui.c_panel, Ui.c_border)
		var box := VBoxContainer.new()
		p.add_child(box)
		var m := Content.find_mission(str(entry.get("mission", "")))
		var origin := m.title if m != null else str(entry.get("mission", ""))
		box.add_child(Ui.label("%s()" % name, 20, Ui.c_accent, true))
		box.add_child(Ui.label(Ui.tf("werkzeug.herkunft", {"kapitel": entry.get("kapitel", "?"), "mission": origin}, "Aus Kapitel {kapitel}: {mission}"), 14, Ui.c_text_dim))
		var code := Label.new()
		code.text = str(entry.get("code", ""))
		code.add_theme_font_override("font", Ui.font_mono)
		code.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(code)
		v.add_child(p)
	back.grab_focus()
