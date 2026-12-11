class_name StationMachine
extends Machine
## Datengesteuerte Maschinen für die Kapitel ab 2. Gewählt über
## "visualisierung": {"maschine": "<art>", ...} in der Mission.
##
## Arten und Felder (Variablennamen; "rueckgabe" = Rückgabewert an die Station):
##   "radar"    "einstufung", optional "kennung", "details": ["signal", ...]
##              Ein Objekt auf dem Radarschirm, farbig UND mit Symbol eingestuft.
##   "anzeige"  "wert", "form": "schild" | "balken", optional "max" (sonst
##              automatisch), "einheit", "texte": {"true": .., "false": ..}
##              bzw. {"<Text>": ..}, "stufen": {"<Text>": 0.0 bis 1.0},
##              "zusatz": [{"variable", "name", "einheit"}]
##   "band"     "eingang" (Liste), "ausgang" (Liste oder Anzahl der gehaltenen
##              Elemente), optional "eingang_name", "ausgang_name", "zusatz"
## Gemeinsam: "titel", optional "drohnen": {"variable": <Name>, "name": <Text>}.
##   Zeigt über der Anzeige so viele Drohnen, wie die Variable angibt (bei
##   Listen die Summe, höchstens MAX_DRONES Symbole plus „+n“). Neue Drohnen
##   fliegen ein; nach einer gehaltenen Welle werden sie zerstört, sonst rot.

const C_BG := Color("#060c18")
const C_GRID := Color("#1c3352")
const C_LINE := Color("#2d4268")
const C_ON := Color("#5cc4ff")
const C_GOOD := Color("#5fd38d")
const C_BAD := Color("#ff6b8b")
const C_WARN := Color("#ffc857")
const C_DIM := Color("#3a4660")

## Einstufungen: Farbe UND Symbol (nicht nur Farbe, Barrierefreiheit)
const CATEGORIES := {
	"freund": ["◆", C_GOOD], "feind": ["▲", C_BAD], "rauschen": ["○", C_DIM],
	"unklar": ["?", C_WARN], "objekt": ["●", C_ON],
	"gruen": ["◆", C_GOOD], "gelb": ["■", C_WARN], "rot": ["▲", C_BAD],
}

var kind := "anzeige"
var cfg: Dictionary = {}
var values: Dictionary = {}
var status_text := ""
var status_ok := true
var _time := 0.0
var _changed := 0.0        # Zeitpunkt der letzten Wertänderung (Animation)
var _auto_max := 0.0
var _flash := 0.0
const MAX_DRONES := 60
const DRONE_STRIP := 50.0
var _drone_spawn: Array[float] = []   # Ankunftszeit je sichtbarer Drohne
var _status_time := -10.0
## Vorhersage der Spielenden (Vorhersage-Missionen): bleibt über reset() hinweg
## stehen, damit sie neben dem tatsächlichen Wert sichtbar ist.
var prediction := ""


func _init() -> void:
	custom_minimum_size = Vector2(300, 190)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func configure(config: Dictionary) -> void:
	cfg = config
	kind = str(config.get("maschine", "anzeige"))
	reset()


func reset() -> void:
	values = {}
	_auto_max = 0.0
	_drone_spawn.clear()
	status_text = ""
	queue_redraw()


## Höhe, die die Maschine mindestens braucht (mit Drohnenstreifen höher).
func wanted_height(base: float) -> float:
	return base + (DRONE_STRIP + 10.0 if cfg.has("drohnen") else 0.0)


func show_values(vars: Dictionary, animate: bool = true) -> void:
	var changed := false
	for k: String in vars:
		var v: Variant = Machine.raw(vars[k])
		if not values.has(k) or str(values[k]) != str(v):
			changed = true
		values[k] = v
	if changed and animate:
		_changed = _time
		_flash = 0.6
	var main: Variant = _value(str(cfg.get("wert", "")))
	if main is float or main is int:
		_auto_max = maxf(_auto_max, float(main))
	_update_drones(animate)
	queue_redraw()


func set_prediction(text: String) -> void:
	prediction = text.strip_edges()
	queue_redraw()


func drone_count() -> int:
	var d: Variant = cfg.get("drohnen", {})
	if not (d is Dictionary):
		return 0
	var v: Variant = _value(str((d as Dictionary).get("variable", "")))
	if v is Array:
		var total := 0
		for e: Variant in v:
			if e is int or e is float:
				total += maxi(0, int(e))
		return total
	if v is int or v is float:
		return maxi(0, int(v))
	return 0


func _update_drones(animate: bool) -> void:
	if not cfg.has("drohnen"):
		return
	var n := mini(drone_count(), MAX_DRONES)
	if n < _drone_spawn.size():
		_drone_spawn.resize(n)
	var start := _time if animate else _time - 10.0
	var added := 0
	while _drone_spawn.size() < n:
		# Gestaffelt einfliegen, bei vielen neuen Drohnen schneller
		_drone_spawn.append(start + added * minf(0.06, 0.4 / maxf(1.0, n)))
		added += 1


func show_wave_result(ok: bool, text: String) -> void:
	status_ok = ok
	status_text = text
	# Erst wirken lassen, wenn die Drohnen angekommen sind
	var arrival: float = float(_drone_spawn.back()) + 0.3 if not _drone_spawn.is_empty() else _time
	_status_time = maxf(_time, arrival)
	queue_redraw()


func clear_status() -> void:
	status_text = ""
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_flash = maxf(0.0, _flash - delta)
	queue_redraw()


func _value(name: String) -> Variant:
	return values.get(name) if not name.is_empty() else null


func _has(name: String) -> bool:
	return not name.is_empty() and values.has(name)


# ------------------------------------------------------------------ Zeichnen
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), C_BG)
	var title := str(cfg.get("titel", ""))
	if not title.is_empty():
		draw_string(Ui.font_regular, Vector2(10, 20), title, HORIZONTAL_ALIGNMENT_LEFT, size.x - 20, 14, Ui.c_text_dim)
	var area := Rect2(8, 28, size.x - 16, size.y - 36 - (26 if not status_text.is_empty() else 0))
	if cfg.has("drohnen"):
		_draw_drones(Rect2(area.position, Vector2(area.size.x, DRONE_STRIP - 6)))
		area = Rect2(area.position + Vector2(0, DRONE_STRIP), area.size - Vector2(0, DRONE_STRIP))
	match kind:
		"radar":
			_draw_radar(area)
		"band":
			_draw_band(area)
		_:
			_draw_gauge(area)
	_draw_extras(area)
	if not status_text.is_empty():
		var col := Ui.c_ok if status_ok else Ui.c_error
		draw_rect(Rect2(0, size.y - 26, size.x, 26), Color(0, 0, 0, 0.7))
		draw_string(Ui.font_regular, Vector2(8, size.y - 8), ("✓ " if status_ok else "✗ ") + status_text, HORIZONTAL_ALIGNMENT_LEFT, size.x - 16, 15, col)


func _no_effect_text(name: String) -> String:
	if name == "rueckgabe" and values.has("rueckgabe") and values["rueckgabe"] == null:
		return Ui.t("maschine.keine_wirkung", "Rückgabe None: keine Wirkung")
	return Ui.t("maschine.wartet", "wartet auf Werte")


func _draw_radar(area: Rect2) -> void:
	var r := minf(area.size.y * 0.5, area.size.x * 0.28)
	var c := Vector2(area.position.x + r + 6, area.get_center().y)
	draw_circle(c, r, Color("#08182a"))
	for i in range(1, 4):
		draw_arc(c, r * i / 3.0, 0, TAU, 48, C_GRID, 1.0, true)
	draw_line(c - Vector2(r, 0), c + Vector2(r, 0), C_GRID, 1.0)
	draw_line(c - Vector2(0, r), c + Vector2(0, r), C_GRID, 1.0)
	var ang := fmod(_time * 1.6, TAU)
	for k in 12:
		var a := ang - k * 0.05
		draw_line(c, c + Vector2(cos(a), sin(a)) * r, Color(C_ON, 0.35 * (1.0 - k / 12.0)), 2.0, true)
	var key := str(cfg.get("einstufung", ""))
	var text_x := c.x + r + 18
	var text_w := area.end.x - text_x
	if not _has(key) or _value(key) == null:
		draw_string(Ui.font_regular, Vector2(text_x, c.y), _no_effect_text(key), HORIZONTAL_ALIGNMENT_LEFT, text_w, 15, Ui.c_text_dim)
		return
	var label := str(_value(key))
	var cat: Array = CATEGORIES.get(label.to_lower(), ["?", C_WARN])
	var col: Color = cat[1]
	var seed_text := str(_value(str(cfg.get("kennung", "")))) + label
	var h := float(abs(seed_text.hash() % 1000)) / 1000.0
	var blip := c + Vector2(cos(h * TAU), sin(h * TAU)) * r * (0.35 + 0.45 * h)
	var pulse := 1.0 + 0.25 * sin(_time * 5.0) + _flash
	draw_circle(blip, 11.0 * pulse, Color(col, 0.25))
	draw_string(Ui.font_regular, blip + Vector2(-8, 7), str(cat[0]), HORIZONTAL_ALIGNMENT_CENTER, 16, 20, col)
	draw_string(Ui.font_bold if Ui.font_bold != null else Ui.font_regular, Vector2(text_x, c.y - 8), "%s %s" % [cat[0], label], HORIZONTAL_ALIGNMENT_LEFT, text_w, 22, col)
	var y := c.y + 18
	var parts := PackedStringArray()
	var kennung_key := str(cfg.get("kennung", ""))
	if _has(kennung_key):
		parts.append("%s %s" % [kennung_key, Machine.fmt(_value(kennung_key))])
	for d: Variant in cfg.get("details", []):
		if _has(str(d)):
			parts.append("%s %s" % [str(d), Machine.fmt(_value(str(d)))])
	for p in parts:
		draw_string(Ui.font_mono, Vector2(text_x, y), p, HORIZONTAL_ALIGNMENT_LEFT, text_w, 14, Ui.c_text_dim)
		y += 18


func _draw_gauge(area: Rect2) -> void:
	var key := str(cfg.get("wert", ""))
	var v: Variant = _value(key)
	var unit := str(cfg.get("einheit", ""))
	var texts: Dictionary = cfg.get("texte", {})
	var frac := 0.0
	var label := ""
	var active := false
	if v is bool:
		frac = 1.0 if v else 0.0
		active = v
		label = str(texts.get("true" if v else "false", Machine.fmt(v)))
	elif v is float or v is int:
		var mx := float(cfg.get("max", 0.0))
		if mx <= 0.0:
			mx = maxf(_auto_max, 1.0)
		frac = clampf(float(v) / mx, 0.0, 1.0)
		active = float(v) > 0.0
		label = "%s %s" % [Machine.fmt(v), unit]
	elif v != null:
		# Textstufen, z. B. "stufen": {"voll": 1.0, "halb": 0.5, "aus": 0.0}
		var levels: Dictionary = cfg.get("stufen", {})
		label = str(texts.get(str(v), str(v)))
		frac = float(levels.get(str(v), 1.0))
		active = frac > 0.0
	var has_value := _has(key) and v != null
	if str(cfg.get("form", "balken")) == "schild":
		var c := Vector2(area.get_center().x, area.end.y - 18)
		var rx := minf(area.size.x * 0.42, area.size.y * 1.1)
		var ry := area.size.y - 34
		# Generator
		draw_rect(Rect2(c.x - 34, c.y - 4, 68, 14), Color("#1a2a44"))
		draw_rect(Rect2(c.x - 34, c.y - 4, 68, 14), C_ON if active else C_LINE, false, 2.0)
		if has_value and frac > 0.0:
			var grow := clampf((_time - _changed) * 2.5, 0.0, 1.0)
			var f := frac * grow
			var col := C_ON.lerp(C_GOOD, frac)
			for i in 4:
				var s := 1.0 - i * 0.06
				var pts := PackedVector2Array()
				for k in 33:
					var a := PI + PI * k / 32.0
					pts.append(c + Vector2(cos(a) * rx * s, sin(a) * ry * s * f))
				draw_polyline(pts, Color(col, (0.9 - i * 0.2) * (0.5 + 0.5 * f)), 3.0 - i * 0.5, true)
			var fill := PackedVector2Array([c])
			for k in 33:
				var a := PI + PI * k / 32.0
				fill.append(c + Vector2(cos(a) * rx, sin(a) * ry * f))
			draw_colored_polygon(fill, Color(col, 0.10 + 0.08 * sin(_time * 3.0)))
		var text := label if has_value else _no_effect_text(key)
		draw_string(Ui.font_mono, Vector2(area.position.x, c.y - ry * 0.45), text, HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 20, Color.WHITE if has_value else Ui.c_text_dim)
	else:
		var bar := Rect2(area.position.x + 10, area.get_center().y - 16, area.size.x - 20, 32)
		draw_rect(bar, Color("#1a2640"))
		draw_rect(bar, C_LINE, false, 2.0)
		if has_value:
			var grow := clampf((_time - _changed) * 3.0, 0.0, 1.0)
			var col := C_GOOD if active else C_DIM
			draw_rect(Rect2(bar.position + Vector2(2, 2), Vector2((bar.size.x - 4) * frac * grow, bar.size.y - 4)), col)
		var text := label if has_value else _no_effect_text(key)
		draw_string_outline(Ui.font_mono, bar.position + Vector2(0, 22), text, HORIZONTAL_ALIGNMENT_CENTER, bar.size.x, 18, 6, Color("#06101f"))
		draw_string(Ui.font_mono, bar.position + Vector2(0, 22), text, HORIZONTAL_ALIGNMENT_CENTER, bar.size.x, 18, Color.WHITE if has_value else Ui.c_text_dim)
		_draw_prediction(bar)


## Marker „deine Vorhersage“ an der Balkenanzeige: Strich an der vorhergesagten
## Stelle (bei Zahlen) und der Text darunter.
func _draw_prediction(bar: Rect2) -> void:
	if prediction.is_empty():
		return
	var caption := Ui.tf("maschine.vorhersage", {"wert": prediction}, "▲ deine Vorhersage: {wert}")
	var x := bar.position.x
	var align := HORIZONTAL_ALIGNMENT_LEFT
	if prediction.replace(",", ".").is_valid_float():
		var mx := float(cfg.get("max", 0.0))
		if mx <= 0.0:
			mx = maxf(_auto_max, 1.0)
		var frac := clampf(prediction.replace(",", ".").to_float() / mx, 0.0, 1.0)
		x = bar.position.x + 2 + (bar.size.x - 4) * frac
		draw_line(Vector2(x, bar.position.y - 6), Vector2(x, bar.end.y + 6), C_WARN, 3.0)
		align = HORIZONTAL_ALIGNMENT_CENTER
	var w := 220.0
	var tx := clampf(x - (w * 0.5 if align == HORIZONTAL_ALIGNMENT_CENTER else 0.0), bar.position.x, bar.end.x - w)
	draw_string(Ui.font_regular, Vector2(tx, bar.end.y + 22), caption, align, w, 14, C_WARN)


func _draw_band(area: Rect2) -> void:
	var in_key := str(cfg.get("eingang", ""))
	var out_key := str(cfg.get("ausgang", ""))
	var inputs: Variant = _value(in_key)
	var output: Variant = _value(out_key)
	var row_h := minf(44.0, (area.size.y - 20) / 2.0)
	var y_in := area.position.y + 16
	var y_out := y_in + row_h + 24
	var held := -1
	if output is int or output is float:
		held = int(output)
	draw_string(Ui.font_regular, Vector2(area.position.x, y_in - 3), str(cfg.get("eingang_name", in_key)), HORIZONTAL_ALIGNMENT_LEFT, area.size.x, 12, Ui.c_text_dim)
	if inputs is Array:
		_draw_items(inputs, Rect2(area.position.x, y_in, area.size.x, row_h - 8), held, false)
	else:
		draw_string(Ui.font_regular, Vector2(area.position.x + 4, y_in + 22), Ui.t("maschine.wartet", "wartet auf Werte"), HORIZONTAL_ALIGNMENT_LEFT, area.size.x, 14, Ui.c_text_dim)
	if held >= 0:
		return
	# Band
	var belt := Rect2(area.position.x, y_out + row_h - 6, area.size.x, 6)
	draw_rect(belt, Color("#1a2640"))
	var off := fmod(_time * 40.0, 16.0)
	var x := belt.position.x - 16 + off
	while x < belt.end.x:
		draw_line(Vector2(x, belt.position.y), Vector2(x + 6, belt.end.y), C_LINE, 2.0)
		x += 16
	draw_string(Ui.font_regular, Vector2(area.position.x, y_out - 3), str(cfg.get("ausgang_name", out_key)), HORIZONTAL_ALIGNMENT_LEFT, area.size.x, 12, Ui.c_text_dim)
	if output is Array:
		_draw_items(output, Rect2(area.position.x, y_out, area.size.x, row_h - 10), -1, true)
	else:
		draw_string(Ui.font_regular, Vector2(area.position.x + 4, y_out + 20), _no_effect_text(out_key), HORIZONTAL_ALIGNMENT_LEFT, area.size.x, 14, Ui.c_text_dim)


## Elemente als Pakete. held >= 0: die ersten held Elemente gehalten (grün), Rest rot.
func _draw_items(items: Array, row: Rect2, held: int, slide: bool) -> void:
	var n := items.size()
	if n == 0:
		draw_string(Ui.font_regular, row.position + Vector2(4, row.size.y * 0.6), Ui.t("maschine.leer", "(leer)"), HORIZONTAL_ALIGNMENT_LEFT, row.size.x, 14, Ui.c_text_dim)
		return
	var gap := 4.0
	var w := clampf((row.size.x - gap * (n - 1)) / n, 18.0, 110.0)
	var shown := mini(n, int((row.size.x + gap) / (w + gap)))
	for i in shown:
		var t := clampf((_time - _changed) * 4.0 - i * 0.35, 0.0, 1.0) if slide else 1.0
		var px := row.position.x + i * (w + gap)
		px = lerpf(row.position.x - w, px, t)
		var r := Rect2(px, row.position.y, w, row.size.y)
		var col := C_ON
		if held >= 0:
			col = C_GOOD if i < held else C_BAD
		draw_rect(r, Color(col, 0.18))
		draw_rect(r, col, false, 2.0)
		var text := Machine.fmt(items[i])
		draw_string(Ui.font_mono, r.position + Vector2(3, r.size.y * 0.5 + 6), text, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 6, 13, Color.WHITE)
	if shown < n:
		draw_string(Ui.font_regular, Vector2(row.end.x - 40, row.end.y + 12), "+%d" % (n - shown), HORIZONTAL_ALIGNMENT_RIGHT, 40, 12, Ui.c_text_dim)
	if held >= 0:
		var msg := Ui.tf("maschine.gehalten", {"n": held, "von": n}, "{n} von {von} gehalten")
		draw_string(Ui.font_regular, Vector2(row.position.x, row.end.y + 22), msg, HORIZONTAL_ALIGNMENT_LEFT, row.size.x, 14, Ui.c_text)


func _draw_drones(strip: Rect2) -> void:
	var d: Dictionary = cfg.get("drohnen", {})
	var total := drone_count()
	var name := str(d.get("name", Ui.t("maschine.drohnen", "Drohnen")))
	var n := _drone_spawn.size()
	var caption := "%s: %d" % [name, total]
	if total > n and n > 0:
		caption += "  " + Ui.tf("maschine.drohnen_gezeigt", {"n": n}, "({n} gezeigt)")
	draw_string(Ui.font_regular, Vector2(strip.position.x, strip.end.y + 2), caption, HORIZONTAL_ALIGNMENT_LEFT, strip.size.x, 12, Ui.c_text_dim)
	if n == 0:
		return
	var per_row := maxi(1, int(strip.size.x / 14.0))
	var rows := ceili(float(n) / per_row)
	var cell := minf(14.0, (strip.size.y - 12) / maxf(1.0, rows))
	var since := _time - _status_time
	var exploding := not status_text.is_empty() and status_ok and since >= 0.0
	var failed := not status_text.is_empty() and not status_ok and since >= 0.0
	for i in n:
		var row := i / per_row
		var col := i % per_row
		var target := Vector2(strip.position.x + 7 + col * 14.0, strip.position.y + 6 + row * cell)
		var t := clampf((_time - _drone_spawn[i]) * 3.0, 0.0, 1.0)
		if t <= 0.0:
			continue
		var pos := target.lerp(target + Vector2(0, -30), 1.0 - t) + Vector2(0, sin(_time * 4.0 + i) * 1.2)
		var r := maxf(3.0, cell * 0.38)
		if exploding:
			# Zerstört: kurzer Blitz, dann verschwunden
			var e := clampf(since * 2.5 - i * 0.01, 0.0, 1.0)
			if e >= 1.0:
				continue
			draw_circle(pos, r * (1.0 + e * 1.6), Color(C_WARN, 0.6 * (1.0 - e)))
			continue
		var c := C_BAD if failed else C_ON
		if failed:
			pos.y += minf(since, 1.0) * 4.0
		var tri := PackedVector2Array([pos + Vector2(-r, -r * 0.6), pos + Vector2(r, -r * 0.6), pos + Vector2(0, r)])
		draw_colored_polygon(tri, Color(c, 0.85 * t))


func _draw_extras(area: Rect2) -> void:
	var y := area.position.y + 2
	for z: Variant in cfg.get("zusatz", []):
		if not (z is Dictionary):
			continue
		var key := str(z.get("variable", ""))
		if not _has(key):
			continue
		var t := "%s: %s %s" % [str(z.get("name", key)), Machine.fmt(_value(key)), str(z.get("einheit", ""))]
		draw_string(Ui.font_mono, Vector2(area.position.x, y), t.strip_edges(), HORIZONTAL_ALIGNMENT_RIGHT, area.size.x, 13, C_WARN)
		y += 16
