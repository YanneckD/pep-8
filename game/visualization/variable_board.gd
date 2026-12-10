class_name VariableBoard
extends ScrollContainer
## Zeigt die Variablen eines Spurschritts:
##  - Hauptprogramm: Kisten der globalen Variablen
##  - Funktionsaufrufe: eigener Arbeitsbereich (lokale Variablen, Parameter),
##    erscheint beim Aufruf und verschwindet danach wieder; der Rückgabewert
##    fährt sichtbar zur aufrufenden Stelle.

var _content: VBoxContainer
var _frames: Array[Dictionary] = []   # [{key, panel, flow, boxes: {name: VariableBox}, title}]
var _provided: PackedStringArray = []
var _empty_label: Label
var _overlay: Control
var _pending_return: Dictionary = {}


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 8)
	add_child(_content)
	_empty_label = Ui.label(Ui.t("vis.keine_variablen", "Noch keine Variablen."), 0, Ui.c_text_dim)
	_content.add_child(_empty_label)
	_overlay = Control.new()
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.top_level = true
	add_child(_overlay)


func set_provided(names: PackedStringArray) -> void:
	_provided = names


func clear() -> void:
	for f in _frames:
		(f["panel"] as Control).queue_free()
	_frames.clear()
	_pending_return = {}
	_empty_label.visible = true


## Zeigt den Zustand eines Schritts. animate=false beim Springen.
func show_step(step: Dictionary, animate: bool = true) -> void:
	var frames: Array = step.get("st", [])
	# Rahmen, die verschwunden sind, ausblenden (Funktion ist zurückgekehrt)
	while _frames.size() > frames.size():
		var gone: Dictionary = _frames.pop_back()
		_remove_frame(gone, animate)
	for depth in frames.size():
		var frame: Dictionary = frames[depth]
		var key := "%d:%s" % [depth, frame.get("name", "")]
		if depth < _frames.size() and _frames[depth]["key"] != key:
			while _frames.size() > depth:
				_remove_frame(_frames.pop_back(), false)
		if depth >= _frames.size():
			_frames.append(_create_frame(key, frame, depth, animate))
		_update_frame(_frames[depth], frame.get("v", {}), animate and depth < _frames.size())
	_empty_label.visible = _frames.is_empty() or (_frames.size() == 1 and (_frames[0]["boxes"] as Dictionary).is_empty())
	# Rückgabewert anzeigen
	if step.get("e") == "rueckgabe" and not _frames.is_empty():
		_show_return_value(_frames.back(), step.get("rw", {}), animate)


func _create_frame(key: String, frame: Dictionary, depth: int, animate: bool) -> Dictionary:
	var is_module := depth == 0
	var panel := PanelContainer.new()
	var color := Ui.c_border if is_module else Ui.type_color("func")
	var sb := Ui.box(Ui.c_panel if is_module else Color(Ui.type_color("func"), 0.08), color, 10, 2 if not is_module else 1)
	panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	panel.add_child(v)
	var title_text := Ui.t("vis.hauptprogramm", "Hauptprogramm") if is_module \
		else Ui.tf("vis.arbeitsbereich", {"fn": frame.get("name", "")}, "Arbeitsbereich von {fn}()")
	var title := Ui.label(title_text, 14, Ui.c_text_dim if is_module else Ui.type_color("func"), not is_module)
	v.add_child(title)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	v.add_child(flow)
	if depth > 0:
		var indent := MarginContainer.new()
		indent.add_theme_constant_override("margin_left", 18 * depth)
		indent.add_child(panel)
		_content.add_child(indent)
		if animate:
			indent.modulate.a = 0.0
			panel.position.x = 40
			var tw := create_tween().set_parallel(true)
			tw.tween_property(indent, "modulate:a", 1.0, 0.3)
		return {"key": key, "panel": indent, "flow": flow, "boxes": {}, "return_box": null}
	_content.add_child(panel)
	return {"key": key, "panel": panel, "flow": flow, "boxes": {}, "return_box": null}


func _remove_frame(frame: Dictionary, animate: bool) -> void:
	var panel: Control = frame["panel"]
	var ret: Variant = frame.get("return_box")
	if animate and ret != null and is_instance_valid(ret):
		_pending_return = {"text": VariableBox.value_text((ret as VariableBox).snapshot), "from": (ret as Control).get_global_rect()}
	if animate:
		var tw := create_tween()
		tw.tween_property(panel, "modulate:a", 0.0, 0.25)
		tw.tween_callback(panel.queue_free)
	else:
		panel.queue_free()


func _update_frame(frame: Dictionary, vars: Dictionary, animate: bool) -> void:
	var boxes: Dictionary = frame["boxes"]
	var flow: HFlowContainer = frame["flow"]
	var changed_box: VariableBox = null
	for name_key: String in vars:
		var snap: Dictionary = vars[name_key]
		if boxes.has(name_key):
			var box: VariableBox = boxes[name_key]
			if VariableBox.value_text(box.snapshot) != VariableBox.value_text(snap) or box.snapshot.get("t") != snap.get("t") \
					or str(box.snapshot.get("w", "")) != str(snap.get("w", "")):
				box.set_value(snap, animate)
				changed_box = box
		else:
			var box := VariableBox.new(name_key, snap, _provided.has(name_key) and frame["key"].begins_with("0:"))
			flow.add_child(box)
			boxes[name_key] = box
			changed_box = box
			if animate:
				box.scale = Vector2(0.6, 0.6)
				box.pivot_offset = Vector2(40, 20)
				box.modulate.a = 0.0
				var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(box, "scale", Vector2.ONE, 0.3)
				tw.tween_property(box, "modulate:a", 1.0, 0.2)
	for name_key: String in boxes.keys():
		if not vars.has(name_key):
			(boxes[name_key] as Control).queue_free()
			boxes.erase(name_key)
	if not _pending_return.is_empty() and animate:
		_fly_return_value(changed_box)


func _show_return_value(frame: Dictionary, snap: Dictionary, _animate: bool) -> void:
	var flow: HFlowContainer = frame["flow"]
	var existing: Variant = frame.get("return_box")
	if existing != null and is_instance_valid(existing):
		(existing as VariableBox).set_value(snap, false)
		return
	var box := VariableBox.new(Ui.t("vis.rueckgabewert", "Rückgabewert"), snap)
	flow.add_child(box)
	frame["return_box"] = box


func _fly_return_value(target: VariableBox) -> void:
	var info := _pending_return
	_pending_return = {}
	var label := Label.new()
	label.text = str(info.get("text", ""))
	label.add_theme_font_override("font", Ui.font_mono_bold)
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", Ui.type_color("func"))
	_overlay.add_child(label)
	var from: Rect2 = info.get("from", Rect2())
	label.global_position = from.position + Vector2(8, 8)
	var to := from.position + Vector2(0, -60)
	if target != null:
		await get_tree().process_frame
		if is_instance_valid(target):
			to = target.get_global_rect().position + Vector2(8, 20)
	var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(label, "global_position", to, 0.55)
	tw.tween_property(label, "modulate:a", 0.0, 0.25)
	tw.tween_callback(label.queue_free)
