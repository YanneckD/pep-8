class_name StationMachine
extends Machine
## Datengesteuerte Maschinen für die Kapitel ab 2. Gewählt über
## "visualisierung": {"maschine": "<art>", ...} in der Mission.
##
## Arten und Felder (Variablennamen; "rueckgabe" = Rückgabewert an die Station):
##   "radar"    "einstufung", optional "kennung", "details": ["signal", ...]
##              Ein Objekt auf dem Radarschirm, farbig UND mit Symbol eingestuft.
##   "anzeige"  "wert", "form": "schild" | "balken", optional "max" (sonst
##              automatisch), "einheit", "texte": {"true": .., "false": ..},
##              "zusatz": [{"variable", "name", "einheit"}]
##   "band"     "eingang" (Liste), "ausgang" (Liste oder Anzahl der gehaltenen
##              Elemente), optional "eingang_name", "ausgang_name", "zusatz"
## Gemeinsam: "titel".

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
	queue_redraw()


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
	queue_redraw()


func show_wave_result(ok: bool, text: String) -> void:
	status_ok = ok
	status_text = text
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
		label = str(v)
		active = true
		frac = 1.0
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
