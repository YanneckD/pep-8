class_name StationView
extends Control
## Gezeichnete Ansicht der Station PEP-8 im Orbit eines Gasriesen.
## Jedes Kapitel ist ein Modul am Ring. Wiederhergestellte Module leuchten,
## gesperrte bleiben dunkel. Die Station verändert sich sichtbar mit dem
## Fortschritt (Lichter gehen an).

signal module_pressed(chapter: Chapter)

var chapters: Array[Chapter] = []
var _t: float = 0.0
var _hover: int = -1
var _stars: PackedVector2Array = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for i in 140:
		_stars.append(Vector2(rng.randf(), rng.randf()))


func set_chapters(list: Array[Chapter]) -> void:
	chapters = list
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _module_positions() -> Array[Vector2]:
	var c := _center()
	var r := _radius()
	var result: Array[Vector2] = []
	var n := maxi(chapters.size(), 1)
	for i in n:
		var a := -PI / 2.0 + TAU * float(i) / n
		result.append(c + Vector2(cos(a), sin(a) * 0.62) * r)
	return result


func _center() -> Vector2:
	return Vector2(size.x * 0.5, size.y * 0.52)


func _radius() -> float:
	return minf(size.x * 0.38, size.y * 0.62)


func _module_state(ch: Chapter) -> String:
	if Game.chapter_complete(ch):
		return "fertig"
	if Game.chapter_unlocked(ch):
		return "offen"
	return "gesperrt"


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#04070f"))
	for s in _stars:
		var tw := 0.5 + 0.5 * sin(_t * 1.3 + s.x * 40.0)
		draw_circle(Vector2(s.x * w, s.y * h), 1.0 + tw * 0.6, Color(1, 1, 1, 0.25 + 0.4 * tw))
	# Gasriese
	var planet_c := Vector2(w * 0.82, h * 1.05)
	var planet_r := h * 0.75
	draw_circle(planet_c, planet_r, Color("#3b2a52"))
	for i in 7:
		var band_r := planet_r * (1.0 - i * 0.11)
		draw_arc(planet_c, band_r, PI, TAU, 64, Color("#6b4a7a", 0.25 + 0.05 * i), planet_r * 0.06, true)
	draw_arc(planet_c, planet_r + 6, PI, TAU, 64, Color("#9b7ac0", 0.35), 6.0, true)
	# Ring der Station
	var c := _center()
	var r := _radius()
	var done := 0
	for ch in chapters:
		if Game.chapter_complete(ch):
			done += 1
	var ring_light := 0.25 + 0.6 * (float(done) / maxf(1.0, float(chapters.size())))
	_draw_ellipse(c, r, 0.62, Color("#5cc4ff", ring_light * 0.6), 5.0)
	_draw_ellipse(c, r * 0.97, 0.62, Color("#2d4268"), 2.0)
	# Kern
	draw_circle(c, 30, Color("#16243d"))
	draw_arc(c, 30, 0, TAU, 32, Color("#5cc4ff", ring_light), 3.0, true)
	draw_string(Ui.font_bold, c + Vector2(-40, 6), "PEP-8", HORIZONTAL_ALIGNMENT_CENTER, 80, 16, Ui.c_text)
	var positions := _module_positions()
	for i in chapters.size():
		var ch := chapters[i]
		var p := positions[i]
		var state := _module_state(ch)
		draw_line(c, p, Color("#2d4268"), 2.0)
		var col := Color("#3a4660")
		match state:
			"fertig":
				col = Color("#5fd38d")
			"offen":
				col = Color("#5cc4ff")
		var base_m := clampf(r * 0.16, 22.0, 38.0)
		var size_m := base_m if i != _hover else base_m * 1.15
		var rect := Rect2(p - Vector2(size_m, size_m * 0.7), Vector2(size_m * 2, size_m * 1.4))
		draw_rect(rect, Color("#0f1a2e"))
		draw_rect(rect, col, false, 3.0 if state != "gesperrt" else 1.5)
		# Fensterlichter: an, wenn wiederhergestellt; blinken, wenn offen
		for k in 4:
			var lit := state == "fertig" or (state == "offen" and int(_t * 2.0 + k) % 3 == 0)
			draw_rect(Rect2(rect.position + Vector2(8 + k * (rect.size.x - 16) / 4.0, 6), Vector2(8, 6)), Color("#ffe9a8") if lit else Color("#1a2640"))
		var number := "%d" % ch.number if ch.number < 90 else "F"
		draw_string(Ui.font_bold, rect.position + Vector2(0, rect.size.y * 0.62), number, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, int(clampf(base_m * 0.6, 15.0, 22.0)), col)
		# Beschriftung: offene Module immer, gesperrte nur bei genug Platz
		# (Details stehen ohnehin in der Liste daneben)
		var roomy := w >= 760.0
		if state == "gesperrt" and not roomy:
			continue
		var label_w := 180.0 if roomy else 130.0
		draw_string(Ui.font_regular, Vector2(p.x - label_w / 2.0, rect.end.y + 17), ch.module_name, HORIZONTAL_ALIGNMENT_CENTER,
			label_w, 14 if roomy else 13, Ui.c_text if state != "gesperrt" else Ui.c_text_dim)


func _draw_ellipse(c: Vector2, r: float, squash: float, color: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in 73:
		var a := TAU * i / 72.0
		pts.append(c + Vector2(cos(a), sin(a) * squash) * r)
	draw_polyline(pts, color, width, true)


func _gui_input(event: InputEvent) -> void:
	var pos := Vector2(-1, -1)
	if event is InputEventMouseMotion:
		var idx := _index_at(event.position)
		if idx != _hover:
			_hover = idx
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if idx >= 0 else Control.CURSOR_ARROW
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pos = event.position
	if pos.x >= 0:
		var idx := _index_at(pos)
		if idx >= 0:
			module_pressed.emit(chapters[idx])
			accept_event()


func _index_at(pos: Vector2) -> int:
	var positions := _module_positions()
	for i in chapters.size():
		if pos.distance_to(positions[i]) < clampf(_radius() * 0.16, 22.0, 38.0) + 10.0:
			return i
	return -1
