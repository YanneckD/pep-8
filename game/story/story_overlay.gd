class_name StoryOverlay
extends Control
## Zeigt Story-Einträge (Logbuch, Funkspruch, Szene) zwischen den Missionen.
## Immer überspringbar. Format (content/<sprache>/kapitel_XX/story.json):
##   "logbuch_k01_05": {
##       "art": "logbuch" | "funk" | "szene",
##       "titel": "Logbuch Dr. Pip, Tag 212",
##       "zeilen": [{"sprecher": "pip", "text": "…"}]
##   }
## Sprecher: zen, pip, funk, syndikat, system. {name} = Name der Spielfigur.

signal closed

const SPEAKERS := {
	"zen": {"name": "ZEN", "farbe": "c_zen"},
	"pip": {"name": "Dr. Pip", "farbe": "c_pip"},
	"funk": {"name": "Funk", "farbe": "c_warn"},
	"syndikat": {"name": "???", "farbe": "c_enemy"},
	"system": {"name": "PEP-8", "farbe": "c_text_dim"},
}

var _entries: Array = []
var _entry_index: int = 0
var _line_index: int = 0
var _speaker_label: Label
var _title_label: Label
var _text: RichTextLabel
var _portrait: StoryPortrait
var _next_button: Button
var _typing: Tween


func _init(entries: Array) -> void:
	_entries = entries


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := Ui.panel(Ui.c_panel, Ui.c_accent)
	panel.custom_minimum_size = Vector2(minf(760.0, Ui.logical_size().x - 24.0), 0)
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	_title_label = Ui.label("", 14, Ui.c_text_dim)
	v.add_child(_title_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	_portrait = StoryPortrait.new()
	_portrait.custom_minimum_size = Vector2(84, 84)
	row.add_child(_portrait)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text_box)
	_speaker_label = Ui.label("", 18, Ui.c_zen, true)
	text_box.add_child(_speaker_label)
	_text = Ui.rich("")
	_text.custom_minimum_size = Vector2(0, 90)
	text_box.add_child(_text)
	var buttons := HBoxContainer.new()
	v.add_child(buttons)
	var skip := Ui.button(Ui.t("story.ueberspringen", "Überspringen"), _finish)
	buttons.add_child(skip)
	buttons.add_child(Ui.spacer())
	_next_button = Ui.primary_button(Ui.t("story.weiter", "Weiter ▶"), _advance)
	buttons.add_child(_next_button)
	_show_current()
	_next_button.grab_focus()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			_finish()
			get_viewport().set_input_as_handled()


func _show_current() -> void:
	if _entry_index >= _entries.size():
		_finish()
		return
	var entry: Dictionary = _entries[_entry_index]
	var lines: Array = entry.get("zeilen", [])
	if _line_index >= lines.size():
		_entry_index += 1
		_line_index = 0
		_show_current()
		return
	var kind := str(entry.get("art", "szene"))
	var kind_text := Ui.t("story.art_" + kind, kind.capitalize())
	_title_label.text = "%s · %s" % [kind_text, str(entry.get("titel", ""))]
	var line: Dictionary = lines[_line_index]
	var speaker := str(line.get("sprecher", "zen"))
	var info: Dictionary = SPEAKERS.get(speaker, SPEAKERS["system"])
	var color: Color = Ui.get(info["farbe"])
	_speaker_label.text = Ui.t("sprecher." + speaker, info["name"])
	_speaker_label.add_theme_color_override("font_color", color)
	_portrait.set_speaker(speaker, color)
	var text := str(line.get("text", "")).replace("{name}", Game.display_name())
	_text.text = FeedbackPanel._escape(text).replace("`", "")
	if kind == "logbuch":
		_text.add_theme_font_override("normal_font", Ui.font_mono)
	else:
		_text.remove_theme_font_override("normal_font")
	_text.visible_ratio = 0.0
	if _typing != null:
		_typing.kill()
	_typing = create_tween()
	_typing.tween_property(_text, "visible_ratio", 1.0, clampf(text.length() / 90.0, 0.3, 2.5))


func _advance() -> void:
	if _typing != null and _typing.is_running():
		_typing.kill()
		_text.visible_ratio = 1.0
		return
	_line_index += 1
	_show_current()


func _finish() -> void:
	for e: Dictionary in _entries:
		if e.has("id"):
			Game.story_seen[str(e["id"])] = true
	Game.save_game()
	closed.emit()
	queue_free()


## Einfaches gezeichnetes Porträt je Sprecher (keine fremden Grafiken).
class StoryPortrait extends Control:
	var speaker: String = "zen"
	var color: Color = Color.CYAN
	var t: float = 0.0

	func set_speaker(s: String, c: Color) -> void:
		speaker = s
		color = c
		queue_redraw()

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.45
		draw_circle(c, r, Color(color, 0.12))
		match speaker:
			"zen":
				draw_arc(c, r * 0.9, 0, TAU, 48, color, 3.0, true)
				draw_arc(c, r * 0.55, t, t + TAU * 0.75, 32, color.lightened(0.3), 2.0, true)
				draw_circle(c, r * 0.22 + sin(t * 2.0) * 2.0, color)
			"pip":
				var rect := Rect2(c - Vector2(r * 0.6, r * 0.75), Vector2(r * 1.2, r * 1.5))
				draw_rect(rect, Color(color, 0.2))
				draw_rect(rect, color, false, 2.0)
				for i in 4:
					var y := rect.position.y + 12 + i * 11
					draw_line(Vector2(rect.position.x + 8, y), Vector2(rect.end.x - 8 - (i % 2) * 10, y), color, 1.5)
			"funk":
				var pts := PackedVector2Array()
				for i in 40:
					var x := c.x - r + i * (2.0 * r / 39.0)
					pts.append(Vector2(x, c.y + sin(i * 0.7 + t * 8.0) * r * 0.35 * randf_range(0.6, 1.0)))
				draw_polyline(pts, color, 2.0, true)
			"syndikat":
				var pts2 := PackedVector2Array()
				for i in 30:
					var a := i / 29.0
					pts2.append(Vector2(c.x - r * 0.8 + a * r * 1.6, c.y + sin(a * TAU * 1.5 + t) * r * 0.4))
				draw_polyline(pts2, color, 5.0, true)
				draw_circle(pts2[pts2.size() - 1], 5.0, color)
			_:
				draw_rect(Rect2(c - Vector2(r * 0.5, r * 0.5), Vector2(r, r)), color, false, 2.0)
