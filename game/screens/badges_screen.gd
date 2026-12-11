class_name BadgesScreen
extends Control
## Abzeichen (Lernmodus: Bonus statt Strafe).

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
	head.add_child(Ui.label(Ui.t("abzeichen.titel", "Abzeichen"), 24, Ui.c_text, true))
	var defs: Dictionary = Content.language_info.get("abzeichen", {})
	for id: String in defs:
		var d: Dictionary = defs[id]
		var own_count := Game.collected_badge_count(id) if id in Game.COLLECTED_BADGES else 0
		var have := Game.badges.has(id) or own_count > 0
		if d.get("geheim", false) and not have:
			continue
		var p := Ui.panel(Ui.c_panel, Ui.c_warn if have else Ui.c_border)
		var row := HBoxContainer.new()
		p.add_child(row)
		row.add_child(Ui.label("★" if have else "☆", 28, Ui.c_warn if have else Ui.c_text_dim))
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var name_text := str(d.get("name", id))
		if own_count > 0:
			name_text += " × %d" % own_count
		info.add_child(Ui.label(name_text, 0, Ui.c_text if have else Ui.c_text_dim, true))
		info.add_child(Ui.label(str(d.get("beschreibung", "")), 14, Ui.c_text_dim))
		v.add_child(p)
	back.grab_focus()
