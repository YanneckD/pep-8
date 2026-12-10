class_name VariableBox
extends PanelContainer
## Eine Variable als beschriftete Kiste. Der Typ wird über Farbe UND
## Symbol + Typname angezeigt (nicht nur Farbe). Listen erscheinen als Regal
## mit sichtbaren Indizes ab 0.
##
## Ändert sich der Wert, fliegt der alte Wert aus der Kiste und der neue fällt
## hinein: Eine Variable hält genau einen Wert.

const SLOT_WIDTH := 64.0

var var_name: String = ""
var snapshot: Dictionary = {}
var provided: bool = false

var _name_label: Label
var _type_label: Label
var _value_holder: Control
var _value_label: Label
var _shelf: HFlowContainer
var _note: Label
var _style: StyleBoxFlat


func _init(name_text: String, snap: Dictionary, is_provided: bool = false) -> void:
	var_name = name_text
	provided = is_provided
	mouse_filter = Control.MOUSE_FILTER_PASS
	_style = Ui.box(Ui.c_panel_hi, Ui.c_border, 8, 2)
	_style.content_margin_left = 8
	_style.content_margin_right = 8
	_style.content_margin_top = 4
	_style.content_margin_bottom = 6
	add_theme_stylebox_override("panel", _style)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	v.add_child(head)
	_name_label = Ui.label(name_text, 0, Ui.c_text, true)
	_name_label.add_theme_font_override("font", Ui.font_mono_bold)
	_name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_child(_name_label)
	head.add_child(Ui.spacer())
	_type_label = Ui.label("", 13, Ui.c_text_dim)
	_type_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_child(_type_label)
	if provided:
		var tag := Ui.label(Ui.t("vis.bereitgestellt_kurz", "⚡ Bordcomputer"), 12, Ui.c_warn)
		tag.autowrap_mode = TextServer.AUTOWRAP_OFF
		tag.tooltip_text = Ui.t("vis.bereitgestellt", "Vom Bordcomputer bereitgestellt")
		tag.mouse_filter = Control.MOUSE_FILTER_PASS
		v.add_child(tag)
	_value_holder = Control.new()
	_value_holder.clip_contents = true
	_value_holder.custom_minimum_size = Vector2(110, 34)
	v.add_child(_value_holder)
	_value_label = _make_value_label("")
	_value_holder.add_child(_value_label)
	_shelf = HFlowContainer.new()
	_shelf.add_theme_constant_override("h_separation", 3)
	_shelf.add_theme_constant_override("v_separation", 4)
	_shelf.visible = false
	v.add_child(_shelf)
	_note = Ui.label("", 12, Ui.c_text_dim)
	_note.visible = false
	v.add_child(_note)
	set_value(snap, false)


func _make_value_label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", Ui.font_mono)
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Ui.c_text)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.position = Vector2(4, 2)
	l.size = Vector2(_value_holder.custom_minimum_size.x - 8, 30)
	return l


static func value_text(snap: Dictionary) -> String:
	var t := str(snap.get("t", ""))
	match t:
		"bool":
			return ("True ✓" if snap.get("v", false) else "False ✗")
		"func":
			return "def %s(%s)" % [snap.get("name", ""), ", ".join(PackedStringArray(snap.get("parameter", [])))]
	return str(snap.get("r", ""))


func set_value(snap: Dictionary, animate: bool = true) -> void:
	var old := snapshot
	snapshot = snap
	var t := str(snap.get("t", "obj"))
	var color := Ui.type_color(t)
	_style.border_color = color
	_type_label.text = "%s %s" % [Ui.type_symbol(t), Ui.type_name_text(t)]
	_type_label.add_theme_color_override("font_color", color.lightened(0.2))
	var is_container := t in ["list", "tuple"]
	_shelf.visible = is_container
	_value_holder.visible = not is_container
	_note.visible = false
	if is_container:
		_fill_shelf(snap, old if animate else {})
		return
	var text := value_text(snap)
	var width := clampf(Ui.font_mono.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 16, 110, 320)
	_value_holder.custom_minimum_size = Vector2(width, 34)
	if snap.get("k", false):
		_note.text = Ui.tf("vis.gekuerzt", {"n": snap.get("n", "?")}, "gekürzt (insgesamt {n} Zeichen)")
		_note.visible = true
	if not animate or old.is_empty() or value_text(old) == text:
		_value_label.text = text
		_value_label.size = Vector2(width - 8, 30)
		return
	# Alter Wert fliegt hinaus, neuer fällt hinein
	var leaving := _value_label
	_value_label = _make_value_label(text)
	_value_label.size = Vector2(width - 8, 30)
	_value_label.position = Vector2(4, -32)
	_value_holder.add_child(_value_label)
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(leaving, "position:y", 40.0, 0.35)
	tw.tween_property(leaving, "modulate:a", 0.0, 0.35)
	tw.tween_property(_value_label, "position:y", 2.0, 0.35)
	tw.chain().tween_callback(leaving.queue_free)
	flash()


func flash() -> void:
	var tw := create_tween()
	modulate = Color(1.5, 1.5, 1.5)
	tw.tween_property(self, "modulate", Color.WHITE, 0.5)


func _fill_shelf(snap: Dictionary, old: Dictionary) -> void:
	for c in _shelf.get_children():
		c.queue_free()
	var items: Array = snap.get("w", [])
	var old_items: Array = old.get("w", []) if old.get("t") == snap.get("t") else []
	# Mindestbreite nach Inhalt (begrenzt): kurze Listen stehen in einer Reihe,
	# lange brechen erst ab etwa 420 px um.
	var total := 0.0
	for item: Dictionary in items:
		total += clampf(Ui.font_mono.get_string_size(value_text(item), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 12, SLOT_WIDTH, 160.0) + 3.0
	_shelf.custom_minimum_size.x = minf(total, 420.0)
	if items.is_empty():
		var empty := Ui.label(Ui.t("vis.leere_liste", "leer (0 Einträge)"), 14, Ui.c_text_dim)
		_shelf.add_child(empty)
	for i in items.size():
		var item: Dictionary = items[i]
		var slot := VBoxContainer.new()
		slot.add_theme_constant_override("separation", 0)
		var cell := PanelContainer.new()
		var sb := Ui.box(Ui.c_bg, Ui.type_color(str(item.get("t", ""))), 4, 2)
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		cell.add_theme_stylebox_override("panel", sb)
		# Breite nach Inhalt (bis 160 px), damit Texte wie "Rakete" lesbar bleiben;
		# das Regal bricht bei Platzmangel in die nächste Zeile um.
		var text_w := Ui.font_mono.get_string_size(value_text(item), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 12
		cell.custom_minimum_size = Vector2(clampf(text_w, SLOT_WIDTH, 160.0), 32)
		var vl := Label.new()
		vl.text = value_text(item)
		vl.add_theme_font_override("font", Ui.font_mono)
		vl.add_theme_font_size_override("font_size", 16)
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		vl.tooltip_text = value_text(item)
		vl.mouse_filter = Control.MOUSE_FILTER_PASS
		cell.add_child(vl)
		slot.add_child(cell)
		var idx := Ui.label(str(i), 13, Ui.c_text_dim)
		idx.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		idx.tooltip_text = Ui.tf("vis.index", {"i": i}, "Index {i}")
		idx.mouse_filter = Control.MOUSE_FILTER_PASS
		slot.add_child(idx)
		_shelf.add_child(slot)
		if i >= old_items.size() or value_text(old_items[i]) != value_text(item):
			if not old.is_empty():
				cell.modulate = Color(1.6, 1.6, 1.6)
				create_tween().tween_property(cell, "modulate", Color.WHITE, 0.5)
	if snap.get("k", false):
		_note.text = Ui.tf("vis.liste_gekuerzt", {"n": snap.get("n", "?")}, "… gekürzt, insgesamt {n} Einträge")
		_note.visible = true
