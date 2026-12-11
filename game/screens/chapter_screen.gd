class_name ChapterScreen
extends Control
## Kapitel (Stationsmodul): Missionsliste mit PRIMM-Phase, Status, Sternen,
## Wiederholungsangeboten (Varianten) und Story.

var main: Node
var chapter: Chapter


func _init(main_node: Node, ch: Chapter) -> void:
	main = main_node
	chapter = ch


func _ready() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	scroll.add_child(Ui.margin(v, 16))

	var head := HFlowContainer.new()
	head.add_theme_constant_override("h_separation", 10)
	v.add_child(head)
	head.add_child(Ui.button(Ui.t("kapitel.station", "◀ Station"), func() -> void: main.open_station()))
	var heading := "%s %d · %s" % [Ui.t("station.kapitel", "Kapitel"), chapter.number, chapter.title] if chapter.number < 90 \
		else "%s · %s" % [Ui.t("station.finale", "Finale"), chapter.title]
	head.add_child(Ui.label(heading, 24, Ui.c_text, true))
	if not chapter.story_start.is_empty():
		head.add_child(Ui.button(Ui.t("kapitel.story", "Briefing ansehen"), func() -> void: main.play_story([chapter.story_start])))
	v.add_child(Ui.rich(FeedbackPanel._escape(chapter.description)))
	if not chapter.python_topics.is_empty():
		v.add_child(Ui.label(Ui.tf("kapitel.python", {"themen": chapter.python_topics}, "Python: {themen}"), 14, Ui.c_text_dim))

	var first_focus: Button = null
	for i in chapter.missions.size():
		var m := chapter.missions[i]
		var card := _mission_card(m, i)
		v.add_child(card)
		if first_focus == null and not Game.is_solved(m.id) and Game.mission_unlocked(chapter, i):
			first_focus = card.get_meta("button")
		# Wiederholung anbieten (verteiltes Üben), wenn die Lösung aufgedeckt wurde
		var p: Dictionary = Game.progress(m.id) if Game.missions.has(m.id) else {}
		if p.get("variante_offen", false) and chapter.variants.has(m.variant_id):
			var variant: Mission = chapter.variants[m.variant_id]
			var offer := Ui.panel(Color(Ui.c_accent, 0.06), Ui.c_accent)
			var row := HFlowContainer.new()
			offer.add_child(row)
			row.add_child(Ui.label(Ui.tf("kapitel.wiederholung", {"titel": m.title}, "Wiederholung zu „{titel}“: eine ähnliche Aufgabe, diesmal ganz allein?"), 0, Ui.c_text))
			row.add_child(Ui.button(Ui.t("kapitel.wiederholung_los", "Variante starten"), func() -> void: main.open_mission(variant)))
			v.add_child(offer)
	if first_focus != null:
		first_focus.call_deferred("grab_focus")


func _mission_card(m: Mission, index: int) -> PanelContainer:
	var unlocked := Game.mission_unlocked(chapter, index)
	var solved := Game.is_solved(m.id)
	var color := Ui.c_ok if solved else (Ui.c_enemy if m.is_live() else (Ui.c_accent if unlocked else Ui.c_border))
	var card := Ui.panel(Ui.c_panel, color)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	card.add_child(row)
	var num := Ui.label("%d" % (index + 1), 26, color, true)
	num.custom_minimum_size = Vector2(36, 0)
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(num)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	var title := m.title
	if m.is_live():
		title = "%s · %s" % [Ui.t("modus.live", "LIVE-EINSATZ"), title]
	info.add_child(Ui.label(title, 0, Ui.c_text, true))
	var meta := "%s · %s" % [Ui.t("primm." + m.primm_phase, m.primm_phase), Ui.t("typ_aufgabe." + m.type, m.type)]
	info.add_child(Ui.label(meta, 14, Ui.c_text_dim))
	var p: Dictionary = Game.missions.get(m.id, {})
	var status := ""
	if solved:
		status = "✓ " + Ui.t("kapitel.geloest", "gelöst")
		if p.get("eigenstaendig", false):
			status += " · " + Ui.t("kapitel.eigenstaendig", "eigenständig")
		if m.is_live():
			var stars := ""
			for s in 3:
				stars += "★" if s < int(p.get("sterne", 0)) else "☆"
			status += " · %s · %d %s" % [stars, int(p.get("punkte", 0)), Ui.t("kapitel.punkte", "Punkte")]
	elif not unlocked:
		status = "■ " + Ui.t("kapitel.gesperrt", "erst die vorherige Mission lösen")
	if not status.is_empty():
		info.add_child(Ui.label(status, 14, Ui.c_ok if solved else Ui.c_text_dim))
	var b := Ui.primary_button(Ui.t("kapitel.starten", "Starten") if not solved else Ui.t("kapitel.wiederholen", "Wiederholen"), func() -> void: main.open_mission(m))
	b.disabled = not unlocked
	b.name = "Start_" + m.id
	row.add_child(b)
	card.set_meta("button", b)
	return card
