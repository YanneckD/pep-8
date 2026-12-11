class_name StationScreen
extends Control
## Stationsübersicht: Module (Kapitel), Freigabestufe, Abzeichen, Menü.
## Die Module sind zusätzlich als Knopfliste bedienbar (Tastatur, Screenreader).

var main: Node
var _view: StationView


func _init(main_node: Node) -> void:
	main = main_node


func _ready() -> void:
	var root: Container
	if Ui.narrow:
		root = VBoxContainer.new()
	else:
		root = HBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 0)
	add_child(root)
	_view = StationView.new()
	_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_view.custom_minimum_size = Vector2(0, 260)
	_view.set_chapters(Content.chapters)
	_view.module_pressed.connect(_open)
	root.add_child(_view)

	var side_scroll := ScrollContainer.new()
	side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side_scroll.custom_minimum_size = Vector2(340, 0) if not Ui.narrow else Vector2(0, 300)
	side_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_scroll.add_theme_stylebox_override("panel", Ui.box(Color(Ui.c_bg, 0.94), Ui.c_border, 0, 0))
	root.add_child(side_scroll)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 10)
	side_scroll.add_child(Ui.margin(side, 14))

	side.add_child(Ui.label(Ui.t("station.titel", "Forschungsstation PEP-8"), 22, Ui.c_zen, true))
	side.add_child(Ui.label(Ui.tf("station.person", {"name": Game.display_name()}, "Systemtechnik: {name}"), 0, Ui.c_text))
	var clearance := Ui.label(Ui.tf("station.freigabestufe", {"stufe": Game.clearance}, "Freigabestufe {stufe} von 5"), 0, Ui.c_warn, true)
	side.add_child(clearance)
	var bar := ProgressBar.new()
	bar.max_value = 5
	bar.value = Game.clearance
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 10)
	side.add_child(bar)

	var nav := HFlowContainer.new()
	nav.add_theme_constant_override("h_separation", 6)
	nav.add_theme_constant_override("v_separation", 6)
	side.add_child(nav)
	nav.add_child(Ui.button(Ui.t("station.profil", "Profil und Abgabe"), func() -> void: main.open_profile()))
	nav.add_child(Ui.button(Ui.t("station.logbuch_kurz", "Logbuch"), func() -> void: main._show(LogbookScreen.new(main))))
	nav.add_child(Ui.button(Ui.tf("station.abzeichen", {"n": Game.badges.size()}, "Abzeichen ({n})"), func() -> void: main._show(BadgesScreen.new(main))))
	if not Game.toolbox.is_empty():
		nav.add_child(Ui.button(Ui.tf("station.werkzeugkasten", {"n": Game.toolbox.size()}, "Werkzeugkasten ({n})"), func() -> void: main._show(ToolboxScreen.new(main))))
	if Challenge.unlocked():
		nav.add_child(Ui.button(Ui.t("station.herausforderungen", "Herausforderungen"), func() -> void: main.open_challenges()))
	nav.add_child(Ui.button(Ui.t("station.einstellungen", "Einstellungen"), func() -> void: main.open_settings()))

	side.add_child(Ui.label(Ui.t("station.module", "Stationsmodule"), 14, Ui.c_text_dim))
	for ch in Content.chapters:
		var name := "%s %d: %s" % [Ui.t("station.kapitel", "Kapitel"), ch.number, ch.module_name] if ch.number < 90 else ch.module_name
		if Game.chapter_unlocked(ch):
			var b := Ui.button(("✓ " if Game.chapter_complete(ch) else "") + name, _open.bind(ch))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			side.add_child(b)
		else:
			var why := Ui.t("station.geplant", "in Planung") if ch.planned \
				else Ui.tf("station.freigabe", {"stufe": ch.required_clearance}, "Freigabe {stufe}")
			side.add_child(Ui.label("■ %s · %s" % [name, why], 14, Ui.c_text_dim))

	var stats := Game.prediction_stats()
	if int(stats["gesamt"]) > 0:
		side.add_child(Ui.label(Ui.tf("station.vorhersagen", {"richtig": stats["richtig"], "gesamt": stats["gesamt"]}, "Vorhersagen: {richtig} von {gesamt} richtig"), 14, Ui.c_text_dim))
	await get_tree().process_frame
	var first := _first_open_button(side)
	if first != null:
		first.grab_focus()


func _first_open_button(container: Node) -> Button:
	for c in container.get_children():
		if c is Button and not c.disabled:
			return c
	return null


func _open(ch: Chapter) -> void:
	if not Game.chapter_unlocked(ch):
		main.toast(Ui.t("station.gesperrt", "Dieses Modul ist noch gesperrt."), Ui.c_warn)
		return
	main.open_chapter(ch)
