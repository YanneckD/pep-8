extends Node
## Autoload "Ui": Theme, Schriften, Farben, Skalierung und Layout-Modus.
##
## Barrierearmut: Die Schrift ist skalierbar, es gibt ein kontrastreiches
## Farbschema, und Typen werden über Farbe UND Symbol unterschieden.
## Skalierung: Das Layout rechnet in CSS-Pixeln (Faktor = devicePixelRatio
## x Schriftgröße des Nutzers), damit Smartphones lesbar bleiben.

signal layout_changed(narrow: bool)
signal theme_changed

const NARROW_WIDTH := 900.0

# Grundpalette (dunkler Stationslook)
var c_bg := Color("#070b14")
var c_panel := Color("#0f1a2e")
var c_panel_hi := Color("#16243d")
var c_border := Color("#4b6ead")  # 3:1 gegenüber allen Hintergründen (WCAG 1.4.11, QA G-06)
var c_text := Color("#e6edf3")
var c_text_dim := Color("#a9b8cc")
var c_accent := Color("#5cc4ff")
var c_ok := Color("#5fd38d")
var c_warn := Color("#f7c95c")
var c_error := Color("#ff6b8b")
var c_zen := Color("#7fd6ff")
var c_pip := Color("#e8c48a")
var c_enemy := Color("#ff7a5c")

## Typfarben + Symbol + Name für die Variablen-Kisten
var type_styles := {
	"int": {"farbe": Color("#5cc4ff"), "symbol": "#", "name": "Zahl"},
	"float": {"farbe": Color("#b48cff"), "symbol": "0,5", "name": "Kommazahl"},
	"str": {"farbe": Color("#a5e075"), "symbol": "Aa", "name": "Text"},
	"bool": {"farbe": Color("#f7c95c"), "symbol": "✓✗", "name": "Wahrheitswert"},
	"none": {"farbe": Color("#8b9bb4"), "symbol": "–", "name": "Nichts"},
	"list": {"farbe": Color("#ff9e64"), "symbol": "[ ]", "name": "Liste"},
	"tuple": {"farbe": Color("#ff9e64"), "symbol": "( )", "name": "Tupel"},
	"dict": {"farbe": Color("#ff7ab6"), "symbol": "{ }", "name": "Wörterbuch"},
	"func": {"farbe": Color("#c3a6ff"), "symbol": "def", "name": "Funktion"},
	"obj": {"farbe": Color("#8b9bb4"), "symbol": "?", "name": "Objekt"},
}

var font_regular: Font
var font_bold: Font
var font_mono: Font
var font_mono_bold: Font
var theme: Theme

var font_scale: float = 1.0
var high_contrast: bool = false
var base_font_size: int = 18
var code_font_size: int = 18
var narrow: bool = false
var touch: bool = false
var device_pixel_ratio: float = 1.0
var url_parameters: Dictionary = {}


func _ready() -> void:
	_read_device()
	_load_fonts()
	build_theme()
	get_tree().root.size_changed.connect(_update_scale)
	_update_scale()


func _read_device() -> void:
	if OS.has_feature("web"):
		var pep8 := JavaScriptBridge.get_interface("PEP8")
		if pep8 != null:
			var info: Variant = JSON.parse_string(str(pep8.geraet()))
			if info is Dictionary:
				touch = bool(info.get("grob", false))
				device_pixel_ratio = maxf(1.0, float(info.get("dpr", 1.0)))
				url_parameters = _parse_query(str(info.get("parameter", "")))
	else:
		device_pixel_ratio = maxf(1.0, DisplayServer.screen_get_scale())
		for arg in OS.get_cmdline_user_args():
			var parts := arg.trim_prefix("--").split("=", true, 1)
			url_parameters[parts[0]] = parts[1] if parts.size() > 1 else "1"


static func _parse_query(query: String) -> Dictionary:
	var result := {}
	for part in query.trim_prefix("?").split("&", false):
		var kv := part.split("=", true, 1)
		result[kv[0].uri_decode()] = kv[1].uri_decode() if kv.size() > 1 else "1"
	return result


func param(key: String, default: String = "") -> String:
	return str(url_parameters.get(key, default))


func _load_fonts() -> void:
	var symbols: FontFile = load("res://fonts/PEP8Symbole.ttf")
	var regular_file: FontFile = load("res://fonts/AtkinsonHyperlegibleNext.ttf")
	var mono_file: FontFile = load("res://fonts/AtkinsonHyperlegibleMono.ttf")
	regular_file.fallbacks = [symbols]
	mono_file.fallbacks = [symbols, regular_file]
	font_regular = _weighted(regular_file, 400)
	font_bold = _weighted(regular_file, 700)
	font_mono = _weighted(mono_file, 400)
	font_mono_bold = _weighted(mono_file, 700)


static func _weighted(file: FontFile, weight: int) -> FontVariation:
	var v := FontVariation.new()
	v.base_font = file
	v.variation_opentype = {"wght": weight}
	return v


## Setzt Schriftgröße/Kontrast und baut das Theme neu.
func apply_settings(scale: float, contrast: bool) -> void:
	font_scale = clampf(scale, 0.8, 1.8)
	if contrast != high_contrast:
		high_contrast = contrast
		_apply_palette()
	build_theme()
	_update_scale()
	theme_changed.emit()


func _apply_palette() -> void:
	if high_contrast:
		c_bg = Color("#000000")
		c_panel = Color("#0a0a0a")
		c_panel_hi = Color("#1a1a1a")
		c_border = Color("#ffffff")
		c_text = Color("#ffffff")
		c_text_dim = Color("#e0e0e0")
		c_accent = Color("#4dd2ff")
	else:
		c_bg = Color("#070b14")
		c_panel = Color("#0f1a2e")
		c_panel_hi = Color("#16243d")
		c_border = Color("#4b6ead")
		c_text = Color("#e6edf3")
		c_text_dim = Color("#a9b8cc")
		c_accent = Color("#5cc4ff")


func build_theme() -> void:
	var t := Theme.new()
	t.default_font = font_regular
	t.default_font_size = base_font_size

	var panel := box(c_panel, c_border, 8, 1)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)

	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var bg := c_panel_hi
		var border := c_border
		var width := 1
		match state:
			"hover":
				bg = c_panel_hi.lightened(0.12)
				border = c_accent
			"pressed":
				bg = c_accent.darkened(0.55)
				border = c_accent
			"disabled":
				bg = c_panel.darkened(0.2)
			"focus":
				bg = Color(0, 0, 0, 0)
				border = c_warn
				width = 3
		var sb := box(bg, border, 6, width)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		if state == "focus":
			sb.draw_center = false
		t.set_stylebox(state, "Button", sb)
	t.set_color("font_color", "Button", c_text)
	t.set_color("font_hover_color", "Button", c_text)
	t.set_color("font_pressed_color", "Button", Color.WHITE)
	t.set_color("font_focus_color", "Button", c_text)
	t.set_color("font_disabled_color", "Button", c_text_dim.darkened(0.3))
	t.set_constant("h_separation", "Button", 8)

	t.set_color("font_color", "Label", c_text)
	t.set_color("default_color", "RichTextLabel", c_text)
	t.set_font("normal_font", "RichTextLabel", font_regular)
	t.set_font("bold_font", "RichTextLabel", font_bold)
	t.set_font("mono_font", "RichTextLabel", font_mono)
	t.set_font("italics_font", "RichTextLabel", font_regular)

	var edit_bg := box(Color("#0b1322") if not high_contrast else Color.BLACK, c_border, 6, 1)
	edit_bg.content_margin_left = 8
	edit_bg.content_margin_right = 8
	edit_bg.content_margin_top = 6
	edit_bg.content_margin_bottom = 6
	var edit_focus := box(Color(0, 0, 0, 0), c_warn, 6, 2)
	edit_focus.draw_center = false
	for cls in ["LineEdit", "TextEdit", "CodeEdit"]:
		t.set_stylebox("normal", cls, edit_bg)
		t.set_stylebox("focus", cls, edit_focus)
		t.set_stylebox("read_only", cls, edit_bg)
		t.set_color("font_color", cls, c_text)
		t.set_color("font_readonly_color", cls, c_text)
		t.set_color("caret_color", cls, c_warn)
		t.set_color("selection_color", cls, Color(c_accent, 0.35))
	t.set_font("font", "CodeEdit", font_mono)
	t.set_font_size("font_size", "CodeEdit", code_font_size)
	t.set_color("line_number_color", "CodeEdit", c_text_dim)
	t.set_color("current_line_color", "CodeEdit", Color(1, 1, 1, 0.04))
	t.set_color("background_color", "CodeEdit", Color("#0b1322") if not high_contrast else Color.BLACK)

	t.set_stylebox("panel", "TooltipPanel", box(c_panel_hi, c_accent, 6, 1))
	t.set_color("font_color", "TooltipLabel", c_text)

	var tab_sel := box(c_panel_hi, c_accent, 6, 2)
	var tab_unsel := box(c_panel, c_border, 6, 1)
	for sb: StyleBoxFlat in [tab_sel, tab_unsel]:
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
	t.set_stylebox("tab_selected", "TabBar", tab_sel)
	t.set_stylebox("tab_unselected", "TabBar", tab_unsel)
	t.set_stylebox("tab_hovered", "TabBar", tab_unsel)
	t.set_stylebox("tab_focus", "TabBar", edit_focus)
	t.set_color("font_selected_color", "TabBar", c_text)
	t.set_color("font_unselected_color", "TabBar", c_text_dim)
	t.set_stylebox("panel", "TabContainer", box(c_panel, c_border, 6, 1))
	t.set_stylebox("tab_selected", "TabContainer", tab_sel)
	t.set_stylebox("tab_unselected", "TabContainer", tab_unsel)
	t.set_stylebox("tab_hovered", "TabContainer", tab_unsel)
	t.set_stylebox("tab_focus", "TabContainer", edit_focus)
	t.set_color("font_selected_color", "TabContainer", c_text)
	t.set_color("font_unselected_color", "TabContainer", c_text_dim)

	t.set_stylebox("panel", "PopupPanel", box(c_panel, c_accent, 8, 2))
	t.set_stylebox("panel", "AcceptDialog", box(c_panel, c_accent, 8, 2))
	t.set_stylebox("scroll", "VScrollBar", box(Color(1, 1, 1, 0.04), Color(0, 0, 0, 0), 4, 0))
	t.set_stylebox("grabber", "VScrollBar", box(c_border, Color(0, 0, 0, 0), 4, 0))
	t.set_stylebox("grabber_highlight", "VScrollBar", box(c_accent.darkened(0.3), Color(0, 0, 0, 0), 4, 0))
	t.set_stylebox("grabber_pressed", "VScrollBar", box(c_accent, Color(0, 0, 0, 0), 4, 0))
	t.set_stylebox("slider", "HSlider", box(c_panel_hi, c_border, 4, 1))
	t.set_stylebox("grabber_area", "HSlider", box(c_accent.darkened(0.3), Color(0, 0, 0, 0), 4, 0))
	t.set_stylebox("grabber_area_highlight", "HSlider", box(c_accent, Color(0, 0, 0, 0), 4, 0))
	t.set_color("font_color", "CheckBox", c_text)
	t.set_color("font_hover_color", "CheckBox", c_text)
	t.set_color("font_pressed_color", "CheckBox", c_text)
	t.set_stylebox("focus", "CheckBox", edit_focus)
	t.set_color("font_color", "LinkButton", c_accent)
	t.set_stylebox("panel", "ItemList", edit_bg)
	t.set_color("font_color", "ItemList", c_text)

	theme = t
	get_tree().root.theme = t


static func box(bg: Color, border: Color, radius: int, width: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _update_scale() -> void:
	var root := get_tree().root
	var physical := Vector2(root.size)
	if physical.x <= 0 or physical.y <= 0:
		return
	var factor := device_pixel_ratio * font_scale
	# Sehr kleine Fenster: nicht kleiner skalieren als 340 logische Pixel Breite
	if physical.x / factor < 340.0:
		factor = physical.x / 340.0
	var logical := (physical / factor).floor()
	root.content_scale_size = Vector2i(logical)
	var now_narrow := logical.x < NARROW_WIDTH
	if now_narrow != narrow:
		narrow = now_narrow
		layout_changed.emit(narrow)


func logical_size() -> Vector2:
	return Vector2(get_tree().root.content_scale_size)


func type_color(type_name: String) -> Color:
	return type_styles.get(type_name, type_styles["obj"])["farbe"]


func type_symbol(type_name: String) -> String:
	return type_styles.get(type_name, type_styles["obj"])["symbol"]


func type_name_text(type_name: String) -> String:
	return t("typ." + type_name, type_styles.get(type_name, type_styles["obj"])["name"])


## Übersetzter UI-Text mit Rückfallwert, falls der Schlüssel fehlt.
func t(key: String, fallback: String = "") -> String:
	var text := tr(key)
	if text == key:
		return fallback if not fallback.is_empty() else key
	return text


## Übersetzter UI-Text mit {platzhalter}.
func tf(key: String, values: Dictionary, fallback: String = "") -> String:
	var text := t(key, fallback)
	for k: String in values:
		text = text.replace("{%s}" % k, str(values[k]))
	return text


# ----------------------------------------------------------- UI-Helfer
func label(text: String, size: int = 0, color: Color = Color(0, 0, 0, 0), bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if size > 0:
		l.add_theme_font_size_override("font_size", size)
	if color.a > 0:
		l.add_theme_color_override("font_color", color)
	if bold:
		l.add_theme_font_override("font", font_bold)
	return l


func rich(bbcode: String = "", fit: bool = true) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = fit
	r.scroll_active = not fit
	r.selection_enabled = true
	r.text = bbcode
	return r


func button(text: String, callback: Callable = Callable(), tooltip: String = "") -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tooltip
	if callback.is_valid():
		b.pressed.connect(callback)
	return b


func primary_button(text: String, callback: Callable = Callable()) -> Button:
	var b := button(text, callback)
	var sb := box(c_accent.darkened(0.45), c_accent, 6, 2)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	b.add_theme_stylebox_override("normal", sb)
	var hover := sb.duplicate() as StyleBoxFlat
	hover.bg_color = c_accent.darkened(0.3)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_font_override("font", font_bold)
	return b


func panel(bg: Color = Color(0, 0, 0, 0), border: Color = Color(0, 0, 0, 0), radius: int = 8) -> PanelContainer:
	var p := PanelContainer.new()
	if bg.a > 0 or border.a > 0:
		p.add_theme_stylebox_override("panel", box(bg if bg.a > 0 else c_panel, border if border.a > 0 else c_border, radius, 1))
	return p


func margin(child: Control, size: int = 12) -> MarginContainer:
	var m := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, size)
	m.add_child(child)
	return m


func spacer(vertical: bool = false) -> Control:
	var c := Control.new()
	if vertical:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	else:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c
