class_name EnergyDistributor
extends Machine
## Maschine „Energieverteiler“ (Kapitel 1): Ein Notstromreaktor speist
## mehrere Stationsmodule. Die Werte kommen aus den Variablen des aktuellen
## Spurschritts bzw. aus der Anzeige eines Testfalls (Live-Einsatz).
##
## Konfiguration in der Mission (Block "visualisierung"):
##   "quelle": {"name": "Notstromreaktor", "variable": "energie", "einheit": "kW"}
##   "module": [{"name": "Lebenserhaltung", "variable": "lebenserhaltung", "max": 60, "einheit": "kW"}]

var source: Dictionary = {}
var modules: Array = []
var values: Dictionary = {}
var status_text: String = ""
var status_ok: bool = true
var _pulse: float = 0.0
var _flash: Dictionary = {}   # Modulname -> Zeit
var _wave_result: int = 0     # 0 nichts, 1 ok, -1 fehlgeschlagen
var _wave_time: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(300, 190)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func configure(config: Dictionary) -> void:
	source = config.get("quelle", {})
	modules = config.get("module", [])
	values = {}
	queue_redraw()


## vars: name -> Schnappschuss (aus der Spur) oder rohe Werte (aus "anzeige")
func show_values(vars: Dictionary, animate: bool = true) -> void:
	var new_values := {}
	for m: Dictionary in _all_parts():
		var var_name := str(m.get("variable", ""))
		if vars.has(var_name):
			var v: Variant = vars[var_name]
			if v is Dictionary:
				v = v.get("v")
			if v is float or v is int:
				new_values[var_name] = float(v)
	for k: String in new_values:
		if animate and (not values.has(k) or not is_equal_approx(float(values[k]), float(new_values[k]))):
			_flash[k] = 0.6
	values = new_values
	queue_redraw()


func reset() -> void:
	values = {}
	queue_redraw()


func show_wave_result(ok: bool, text: String) -> void:
	_wave_result = 1 if ok else -1
	_wave_time = 1.2
	status_ok = ok
	status_text = text
	queue_redraw()


func clear_status() -> void:
	status_text = ""
	_wave_result = 0
	queue_redraw()


func _all_parts() -> Array:
	var parts: Array = modules.duplicate()
	if not source.is_empty():
		parts.append(source)
	return parts


func _process(delta: float) -> void:
	_pulse += delta
	for k: String in _flash.keys():
		_flash[k] = float(_flash[k]) - delta
		if _flash[k] <= 0.0:
			_flash.erase(k)
	if _wave_time > 0.0:
		_wave_time -= delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var font := Ui.font_regular
	var mono := Ui.font_mono
	draw_rect(Rect2(Vector2.ZERO, size), Color("#060c18"))
	# Reaktor
	var reactor_center := Vector2(clampf(w * 0.16, 76.0, 96.0), h * 0.46)
	var src_var := str(source.get("variable", ""))
	var has_power := values.has(src_var) and float(values[src_var]) > 0.0
	var radius := minf(46.0, h * 0.28)
	var glow := 0.5 + 0.5 * sin(_pulse * 3.0)
	var core_color := Color("#5cc4ff") if has_power else Color("#3a4660")
	if _wave_result == -1 and _wave_time > 0.0:
		core_color = Color("#ff6b8b")
	draw_circle(reactor_center, radius + 10.0 * glow, Color(core_color, 0.12))
	draw_circle(reactor_center, radius, Color(core_color, 0.35))
	draw_arc(reactor_center, radius, 0, TAU, 48, core_color, 3.0, true)
	draw_circle(reactor_center, radius * 0.45, core_color.lightened(0.3) if has_power else core_color)
	var src_name := str(source.get("name", "Reaktor"))
	var name_w := reactor_center.x * 2.0 - 4.0
	draw_string(font, Vector2(2.0, reactor_center.y + radius + 22.0), src_name, HORIZONTAL_ALIGNMENT_CENTER, name_w, 13, Ui.c_text_dim)
	if values.has(src_var):
		var t := "%s %s" % [_fmt(float(values[src_var])), str(source.get("einheit", ""))]
		var tp := Vector2(2.0, reactor_center.y + 6.0)
		draw_string_outline(mono, tp, t, HORIZONTAL_ALIGNMENT_CENTER, name_w, 17, 6, Color("#06101f"))
		draw_string(mono, tp, t, HORIZONTAL_ALIGNMENT_CENTER, name_w, 17, Color.WHITE)
	# Module
	var n := maxi(modules.size(), 1)
	var mod_x := reactor_center.x + radius + 70.0
	var mod_w := maxf(120.0, w - mod_x - 12.0)
	var slot_h := (h - 20.0) / n
	for i in modules.size():
		var m: Dictionary = modules[i]
		var var_name := str(m.get("variable", ""))
		var rect := Rect2(mod_x, 10.0 + i * slot_h + 4.0, mod_w, slot_h - 8.0)
		var has_value := values.has(var_name)
		var value := float(values.get(var_name, 0.0))
		var max_value := maxf(1.0, float(m.get("max", 100.0)))
		var powered := has_value and value > 0.0
		var line_color := Color("#5cc4ff") if powered else Color("#2d4268")
		var start := reactor_center + Vector2(radius, 0)
		var end := Vector2(rect.position.x, rect.get_center().y)
		draw_line(start, end, line_color, 3.0 if powered else 1.5, true)
		if powered:
			var dot := start.lerp(end, fmod(_pulse * 0.8 + i * 0.3, 1.0))
			draw_circle(dot, 4.0, Color("#bfe9ff"))
		var flash := float(_flash.get(var_name, 0.0))
		var bg := Color("#0f1a2e").lerp(Color("#2b5d7d"), clampf(flash, 0.0, 1.0))
		draw_rect(rect, bg)
		draw_rect(rect, line_color if powered else Color("#2d4268"), false, 2.0)
		var label := str(m.get("name", var_name))
		draw_string(font, rect.position + Vector2(8, 20), label, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 16, 15, Ui.c_text)
		var bar := Rect2(rect.position + Vector2(8, rect.size.y - 16), Vector2(rect.size.x - 16, 8))
		draw_rect(bar, Color("#1a2640"))
		if has_value:
			var frac := clampf(value / max_value, 0.0, 1.0)
			var over := value > max_value
			var bar_color := Color("#ff6b8b") if over else (Color("#5fd38d") if powered else Color("#3a4660"))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), bar_color)
			var vt := "%s %s" % [_fmt(value), str(m.get("einheit", ""))]
			if over:
				vt += " ⚠"
			draw_string(mono, rect.position + Vector2(8, 20), vt, HORIZONTAL_ALIGNMENT_RIGHT, rect.size.x - 16, 15, Color.WHITE)
		else:
			draw_string(font, rect.position + Vector2(8, 20), Ui.t("maschine.offline", "offline"), HORIZONTAL_ALIGNMENT_RIGHT, rect.size.x - 16, 14, Ui.c_text_dim)
	if not status_text.is_empty():
		var col := Ui.c_ok if status_ok else Ui.c_error
		var sym := "✓ " if status_ok else "✗ "
		draw_rect(Rect2(0, h - 26, w, 26), Color(0, 0, 0, 0.7))
		draw_string(font, Vector2(8, h - 8), sym + status_text, HORIZONTAL_ALIGNMENT_LEFT, w - 16, 15, col)


static func _fmt(v: float) -> String:
	if is_equal_approx(v, roundf(v)):
		return str(int(roundf(v)))
	return "%.1f" % v
