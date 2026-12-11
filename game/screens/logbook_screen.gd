class_name LogbookScreen
extends Control
## Logbuch: bereits gesehene Story-Einträge erneut ansehen, dazu optionale
## Einträge (z. B. die Erklärung der Namen PEP 8, ZEN, Pip, Anaconda).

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
	v.add_theme_constant_override("separation", 8)
	var framed := Ui.margin(v, 16)
	framed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(framed)
	var head := HBoxContainer.new()
	v.add_child(head)
	var back := Ui.button(Ui.t("mission.zurueck", "◀ Zurück"), func() -> void: main.open_station())
	head.add_child(back)
	head.add_child(Ui.label(Ui.t("logbuch.titel", "Logbuch und Funksprüche"), 24, Ui.c_text, true))
	var any := false
	for ch in Content.chapters:
		for id: String in ch.story:
			var entry: Dictionary = ch.story[id]
			var optional := bool(entry.get("optional", false))
			if not Game.story_seen.has(id) and not optional:
				continue
			if optional and not _optional_unlocked(entry):
				continue
			any = true
			var label := "%s · %s" % [Ui.t("story.art_" + str(entry.get("art", "szene")), str(entry.get("art", ""))), str(entry.get("titel", id))]
			var unread: bool = not Game.story_seen.has(id) or Game.story_seen[id] == false
			if unread:
				label = "◆ " + label + " " + Ui.t("logbuch.neu", "(neu)")
			var b := Ui.button(label, func() -> void: main.play_story([id]))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			v.add_child(b)
	if not any:
		v.add_child(Ui.label(Ui.t("logbuch.leer", "Noch keine Einträge."), 0, Ui.c_text_dim))
	back.grab_focus()


func _optional_unlocked(entry: Dictionary) -> bool:
	var after := str(entry.get("frei_nach", ""))
	return after.is_empty() or Game.is_solved(after) or Game.story_seen.has(after)
