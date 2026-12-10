class_name ParsonsBoard
extends VBoxContainer
## Code-Zeilen ordnen (Parsons-Aufgabe): Zeilen aus dem Vorrat (teils
## Ablenker) in die richtige Reihenfolge und Einrückung bringen.
##
## Bedienung: Ziehen mit Maus/Finger ODER antippen (Vorrat -> Programm,
## Programm -> auswählen) und mit den Knöpfen verschieben/einrücken.
## Vollständig per Tastatur bedienbar (Tab, Enter, Knöpfe).

signal changed

var allow_indent: bool = true
var _pool: VBoxContainer
var _program: VBoxContainer
var _selected: Control = null
var _move_bar: HFlowContainer
var _columns: BoxContainer
var _drops: Array[Control] = []


func _init() -> void:
	add_theme_constant_override("separation", 8)
	# Nebeneinander, wenn die längste Zeile in eine halbe Breite passt, sonst
	# untereinander (Tablet hochkant, schmale Fenster). So bleibt jede
	# Code-Zeile vollständig lesbar.
	_columns = BoxContainer.new()
	_columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_columns.add_theme_constant_override("separation", 10)
	add_child(_columns)
	_pool = _column(_columns, Ui.t("parsons.vorrat", "Bausteine (nicht alle werden gebraucht)"))
	_program = _column(_columns, Ui.t("parsons.programm", "Dein Programm"))
	resized.connect(_update_orientation)
	_move_bar = HFlowContainer.new()
	_move_bar.add_theme_constant_override("h_separation", 4)
	add_child(_move_bar)
	_move_bar.add_child(Ui.button(Ui.t("parsons.hoch", "▲ Hoch"), _move.bind(-1)))
	_move_bar.add_child(Ui.button(Ui.t("parsons.runter", "▼ Runter"), _move.bind(1)))
	_move_bar.add_child(Ui.button(Ui.t("parsons.einruecken", "Einrücken"), _indent.bind(1)))
	_move_bar.add_child(Ui.button(Ui.t("parsons.ausruecken", "Ausrücken"), _indent.bind(-1)))
	_move_bar.add_child(Ui.button(Ui.t("parsons.zuruecklegen", "Zurücklegen"), _return_selected))


func _column(parent: Control, title: String) -> VBoxContainer:
	var outer := VBoxContainer.new()
	outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(outer)
	outer.add_child(Ui.label(title, 14, Ui.c_text_dim))
	var drop := ParsonsDropArea.new(self)
	drop.size_flags_vertical = Control.SIZE_EXPAND_FILL
	drop.custom_minimum_size = Vector2(200, 160)
	outer.add_child(drop)
	_drops.append(drop)
	return drop.list


func _update_orientation() -> void:
	if size.x <= 0:
		return
	var widest := 0.0
	for list: VBoxContainer in [_pool, _program]:
		for c in list.get_children():
			if c is ParsonsBlock:
				widest = maxf(widest, (c as ParsonsBlock).get_combined_minimum_size().x + (56.0 if allow_indent else 0.0))
	# Rand der Ablagefläche + Bildlaufleiste
	var need := widest + 32.0
	var vertical := size.x * 0.5 - 5.0 < need
	if _columns.vertical != vertical:
		_columns.vertical = vertical
	for d in _drops:
		d.custom_minimum_size.y = 110.0 if vertical else 160.0


func columns_stacked() -> bool:
	return _columns.vertical


## lines: richtige Zeilen (Text, ggf. mit Einrückung durch führende Leerzeichen);
## distractors: Ablenker. Alles wird gemischt in den Vorrat gelegt.
func setup(lines: Array, distractors: Array, indent: bool, seed_value: int) -> void:
	allow_indent = indent
	for c in _pool.get_children():
		c.queue_free()
	for c in _program.get_children():
		c.queue_free()
	var all: Array = []
	for l: Variant in lines:
		all.append(str(l).strip_edges())
	for d: Variant in distractors:
		all.append(str(d).strip_edges())
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in range(all.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = all[i]
		all[i] = all[j]
		all[j] = tmp
	for text: String in all:
		_pool.add_child(ParsonsBlock.new(text, self))
	_move_bar.get_child(2).visible = indent
	_move_bar.get_child(3).visible = indent
	_update_orientation.call_deferred()


## Ergebnis für MissionSession.parsons_code: [{text, einrueckung}]
func program_blocks() -> Array:
	var result: Array = []
	for c in _program.get_children():
		if c is ParsonsBlock and not c.is_queued_for_deletion():
			result.append({"text": c.text, "einrueckung": c.indent})
	return result


## Für Tests/E2E: Programm direkt setzen
func set_program(blocks: Array) -> void:
	for c in _program.get_children():
		c.reparent(_pool)
		(c as ParsonsBlock).indent = 0
	for b: Dictionary in blocks:
		for c in _pool.get_children():
			if c is ParsonsBlock and c.text == str(b.get("text", "")).strip_edges():
				c.reparent(_program)
				c.indent = int(b.get("einrueckung", 0))
				break
	changed.emit()


func block_pressed(block: ParsonsBlock) -> void:
	if block.get_parent() == _pool:
		block.reparent(_program)
		_select(block)
		changed.emit()
	else:
		_select(block if _selected != block else null)


func _select(block: Control) -> void:
	if _selected != null and is_instance_valid(_selected):
		(_selected as ParsonsBlock).set_selected(false)
	_selected = block
	if block != null:
		(block as ParsonsBlock).set_selected(true)


func _move(direction: int) -> void:
	if _selected == null or _selected.get_parent() != _program:
		return
	var idx := _selected.get_index() + direction
	if idx >= 0 and idx < _program.get_child_count():
		_program.move_child(_selected, idx)
		_selected.grab_focus()
		changed.emit()


func _indent(direction: int) -> void:
	if _selected == null or _selected.get_parent() != _program or not allow_indent:
		return
	var b := _selected as ParsonsBlock
	b.indent = clampi(b.indent + direction, 0, 4)
	changed.emit()


func _return_selected() -> void:
	if _selected == null or _selected.get_parent() != _program:
		return
	var b := _selected as ParsonsBlock
	b.indent = 0
	b.reparent(_pool)
	_select(null)
	changed.emit()


## Drop aus Ziehen: Block an Position in Liste einfügen
func drop_block(block: ParsonsBlock, target_list: VBoxContainer, at_y: float) -> void:
	var insert_at := target_list.get_child_count()
	for i in target_list.get_child_count():
		var c := target_list.get_child(i) as Control
		if c == block:
			continue
		if at_y < c.position.y + c.size.y * 0.5:
			insert_at = i
			break
	var indent_from_x := block.indent
	if block.get_parent() != target_list:
		block.reparent(target_list)
	if target_list == _pool:
		block.indent = 0
	else:
		block.indent = indent_from_x
	target_list.move_child(block, mini(insert_at, target_list.get_child_count() - 1))
	_select(block if target_list == _program else null)
	changed.emit()


## Zusätzlicher Knopf in der Bedienleiste unter den Bausteinen (z. B. Prüfen)
func add_action(button: Button) -> void:
	_move_bar.add_child(button)


func is_program(list: VBoxContainer) -> bool:
	return list == _program


class ParsonsBlock extends Button:
	var board: ParsonsBoard
	var indent: int = 0:
		set(value):
			indent = value
			_refresh()

	func _init(line_text: String, owner_board: ParsonsBoard) -> void:
		board = owner_board
		text = line_text
		alignment = HORIZONTAL_ALIGNMENT_LEFT
		add_theme_font_override("font", Ui.font_mono)
		custom_minimum_size = Vector2(0, 40)
		pressed.connect(func() -> void: board.block_pressed(self))
		_refresh()

	func set_selected(value: bool) -> void:
		var sb := Ui.box(Ui.c_panel_hi if not value else Color(Ui.c_warn, 0.25), Ui.c_warn if value else Ui.c_border, 6, 2 if value else 1)
		sb.content_margin_left = 10 + indent * 28
		add_theme_stylebox_override("normal", sb)
		add_theme_stylebox_override("hover", sb)

	func _refresh() -> void:
		var sb := Ui.box(Ui.c_panel_hi, Ui.c_border, 6, 1)
		sb.content_margin_left = 10 + indent * 28
		add_theme_stylebox_override("normal", sb)
		var hover := sb.duplicate() as StyleBoxFlat
		hover.border_color = Ui.c_accent
		add_theme_stylebox_override("hover", hover)
		tooltip_text = Ui.tf("parsons.einrueckung", {"n": indent}, "Einrückung: {n}") if indent > 0 else ""

	func _get_drag_data(_at_position: Vector2) -> Variant:
		var preview := Label.new()
		preview.text = text
		preview.add_theme_font_override("font", Ui.font_mono)
		set_drag_preview(preview)
		return {"parsons_block": self}

	# Ablegen auf einem anderen Block: an dessen Position einfügen
	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		return data is Dictionary and data.has("parsons_block") and data["parsons_block"] != self

	func _drop_data(at_position: Vector2, data: Variant) -> void:
		board.drop_block(data["parsons_block"], get_parent() as VBoxContainer, position.y + at_position.y)


class ParsonsDropArea extends PanelContainer:
	var list: VBoxContainer
	var board: ParsonsBoard

	func _init(owner_board: ParsonsBoard) -> void:
		board = owner_board
		add_theme_stylebox_override("panel", Ui.box(Color("#0b1322"), Ui.c_border, 8, 1))
		var scroll := ScrollContainer.new()
		# AUTO statt DISABLED: Sonst gibt die längste Code-Zeile ihre volle Breite
		# als Mindestbreite nach oben weiter und drückt auf Tablets die Anzeige-
		# spalte zusammen. Lange Zeilen scrollen jetzt innerhalb der Liste.
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		add_child(scroll)
		list = VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 4)
		scroll.add_child(list)

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		return data is Dictionary and data.has("parsons_block")

	func _drop_data(at_position: Vector2, data: Variant) -> void:
		var block: ParsonsBlock = data["parsons_block"]
		board.drop_block(block, list, at_position.y - list.position.y)
