class_name OutputConsole
extends VBoxContainer
## Kontrollmonitor: zeigt print-Ausgaben bis zum aktuellen Schritt und
## eingegangene Funksprüche (input()).
## Wichtig für print vs. return: Was hier steht, ist nur Anzeige, es wirkt
## nicht auf die Maschine.

var _text: RichTextLabel
var _radio: Label
var _title: Label


func _init() -> void:
	add_theme_constant_override("separation", 4)
	_title = Ui.label(Ui.t("vis.kontrollmonitor", "Kontrollmonitor (print)"), 14, Ui.c_text_dim)
	add_child(_title)
	_radio = Ui.label("", 14, Ui.c_warn)
	_radio.visible = false
	add_child(_radio)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = false
	_text.scroll_following = true
	_text.selection_enabled = true
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.custom_minimum_size = Vector2(0, 70)
	_text.add_theme_font_override("normal_font", Ui.font_mono)
	_text.add_theme_color_override("default_color", Color("#c8f7c5"))
	var sb := Ui.box(Color("#050a07"), Ui.c_border, 6, 1)
	_text.add_theme_stylebox_override("normal", sb)
	add_child(_text)


func show_output(full: String, upto: int, inputs: PackedStringArray, truncated: bool = false) -> void:
	var shown := full.left(upto) if upto >= 0 else full
	if truncated and upto >= full.length():
		shown += "\n" + Ui.t("vis.ausgabe_gekuerzt", "[… Ausgabe gekürzt]")
	_text.text = shown if not shown.is_empty() else ""
	_text.add_theme_color_override("default_color", Color("#c8f7c5"))
	if inputs.is_empty():
		_radio.visible = false
	else:
		_radio.visible = true
		_radio.text = Ui.tf("vis.funk", {"werte": ", ".join(inputs)}, "Funksprüche empfangen: {werte}")


func clear() -> void:
	_text.text = ""
	_radio.visible = false
