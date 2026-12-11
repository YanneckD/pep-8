extends Control
## Hauptszene: steuert die Bildschirme (Start, Profil, Station, Kapitel,
## Mission, Einstellungen) sowie Story-Einblendungen und Meldungen.
##
## URL-Parameter (Web) bzw. Kommandozeile nach "--" (Desktop):
##   ?szene=systemcheck   Spike/Systemcheck
##   ?sprache=en          Sprache wählen
##   ?e2e=1               Testschnittstelle für Playwright aktivieren

var _screen_root: Control
var _overlay_root: Control
var _toast_box: VBoxContainer
var _current: Control
var _story_open: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Ui.c_bg
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_screen_root = Control.new()
	_screen_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_screen_root)
	_overlay_root = Control.new()
	_overlay_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay_root)
	_toast_box = VBoxContainer.new()
	_toast_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	_toast_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast_box)
	Game.badge_awarded.connect(_on_badge)
	Game.clearance_raised.connect(_on_clearance)
	Ui.apply_settings(float(Game.settings.get("schrift", 1.0)), bool(Game.settings.get("kontrast", false)))
	if Ui.param("szene") == "systemcheck":
		_show(load("res://spike/spike.tscn").instantiate())
		return
	E2E.main = self
	_show(BootScreen.new(self))


func _show(screen: Control) -> void:
	if _current != null:
		_current.queue_free()
	_current = screen
	_screen_root.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func current_screen() -> Control:
	return _current


# ---------------------------------------------------------------- Navigation
func open_station() -> void:
	var s := StationScreen.new(self)
	_show(s)


func open_chapter(chapter: Chapter) -> void:
	var first_visit := not chapter.story_start.is_empty() and not Game.story_seen.has(chapter.story_start)
	_show(ChapterScreen.new(self, chapter))
	if first_visit:
		await play_story([chapter.story_start])


func open_mission(mission: Mission) -> void:
	if not mission.story_before.is_empty() and not Game.story_seen.has(mission.story_before):
		if _story_off():
			_skip_story(mission.story_before)
		else:
			await play_story([mission.story_before])
	var screen := MissionScreen.new()
	screen.setup(mission)
	if mission.is_challenge:
		screen.back_requested.connect(open_challenges)
		screen.mission_finished.connect(func(_id: String) -> void: open_challenges())
	else:
		screen.back_requested.connect(func() -> void: open_chapter(Content.chapter_of(mission)))
		screen.mission_finished.connect(_on_mission_finished)
	_show(screen)


func open_challenges() -> void:
	_show(ChallengeScreen.new(self))


func _on_mission_finished(mission_id: String) -> void:
	var mission := Content.find_mission(mission_id)
	var chapter := Content.chapter_of(mission)
	if not mission.story_after.is_empty() and not Game.story_seen.has(mission.story_after):
		if _story_off():
			_skip_story(mission.story_after)
		else:
			await play_story([mission.story_after])
	if chapter != null and Game.chapter_complete(chapter) and not chapter.story_end.is_empty() \
			and not Game.story_seen.has(chapter.story_end):
		await play_story([chapter.story_end])
		open_station()
		return
	# Nächste offene Mission des Kapitels
	if chapter != null and not mission.is_variant:
		var idx := chapter.mission_index(mission_id)
		if idx >= 0 and idx + 1 < chapter.missions.size():
			open_mission(chapter.missions[idx + 1])
			return
	open_chapter(chapter)


## Einstellung „Story aus“: gilt für Funksprüche vor und nach Missionen.
## Kapitelanfänge und Kapitelenden bleiben (Haken der Geschichte).
func _story_off() -> bool:
	return bool(Game.settings.get("story_aus", false))


## Übersprungene Einträge bleiben im Logbuch nachlesbar (als „neu“ markiert).
func _skip_story(entry_id: String) -> void:
	Game.story_seen[entry_id] = false
	Game.save_game()


func open_settings() -> void:
	var s := SettingsScreen.new(self)
	_show(s)


func open_profile() -> void:
	_show(ProfileScreen.new(self, false))


# ------------------------------------------------------------------- Story
func play_story(entry_ids: Array) -> void:
	var entries: Array = []
	for id: String in entry_ids:
		var e := Content.story_entry(id)
		if not e.is_empty():
			entries.append(e)
	if entries.is_empty():
		return
	_story_open = true
	if entries.any(func(e: Dictionary) -> bool: return str(e.get("art", "")) == "funk"):
		Sfx.play("funk")
	var overlay := StoryOverlay.new(entries)
	_overlay_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_root.add_child(overlay)
	await overlay.closed
	_overlay_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_story_open = false


func is_story_open() -> bool:
	return _story_open


func skip_story() -> void:
	for c in _overlay_root.get_children():
		if c is StoryOverlay:
			(c as StoryOverlay)._finish()


# ------------------------------------------------------------------ Toasts
func toast(text: String, color: Color = Color(0, 0, 0, 0)) -> void:
	var p := Ui.panel(Ui.c_panel_hi, color if color.a > 0 else Ui.c_accent)
	p.custom_minimum_size = Vector2(280, 0)
	p.add_child(Ui.label(text, 0, Ui.c_text))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_box.add_child(p)
	p.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.25)
	tw.tween_interval(3.5)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


func _on_badge(badge_id: String) -> void:
	var info := badge_info(badge_id)
	if info.is_empty():
		return
	toast("★ %s: %s" % [Ui.t("abzeichen.neu", "Neues Abzeichen"), info.get("name", badge_id)], Ui.c_warn)
	Sfx.play("abzeichen")


func _on_clearance(level: int) -> void:
	toast(Ui.tf("freigabe.neu", {"stufe": level}, "Freigabestufe {stufe} erreicht! Neue Bereiche der Station sind offen."), Ui.c_ok)


## Abzeichen-Info aus sprache.json ("abzeichen"); "eigenstaendig_<id>" usw.
## (Game.COLLECTED_BADGES) werden gesammelt angezeigt.
static func badge_info(badge_id: String) -> Dictionary:
	var defs: Dictionary = Content.language_info.get("abzeichen", {})
	if defs.has(badge_id):
		return defs[badge_id]
	for kind: String in Game.COLLECTED_BADGES:
		if badge_id.begins_with(kind + "_"):
			var m := Content.find_mission(badge_id.trim_prefix(kind + "_"))
			var base: Dictionary = defs.get(kind, {"name": kind})
			return {"name": "%s (%s)" % [base.get("name", ""), m.title if m != null else badge_id], "beschreibung": base.get("beschreibung", "")}
	return {}
