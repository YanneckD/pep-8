class_name BootScreen
extends Control
## Start: Der Bordcomputer fährt hoch (Inhalte laden, Python vorladen),
## danach Profil (beim ersten Start) oder Station.

var main: Node
var _log: Label
var _lines: PackedStringArray = []


func _init(main_node: Node) -> void:
	main = main_node


func _ready() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(minf(560.0, Ui.logical_size().x - 32.0), 0)
	v.add_theme_constant_override("separation", 12)
	center.add_child(v)
	var title := Ui.label("PEP-8 · BORDCOMPUTER", 28, Ui.c_zen, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	_log = Ui.label("", 0, Ui.c_text_dim)
	_log.add_theme_font_override("font", Ui.font_mono)
	v.add_child(_log)
	Python.status_changed.connect(_on_python)
	_add("Notstromkreis aktiv.")
	_boot()


func _add(text: String) -> void:
	_lines.append("> " + text)
	_log.text = "\n".join(_lines.slice(maxi(0, _lines.size() - 8)))


func _on_python(status: String, text: String) -> void:
	if status in ["laedt", "bereit", "fehler"] and not text.is_empty():
		_add(text)


## Texte vor dem Laden der Inhalte: Die Übersetzungen kommen erst mit den
## Inhalten (Content.load_language). Deshalb sind diese Texte hier fest zweisprachig.
## Ohne gewählte Sprache entscheidet die Systemsprache.
func _vor_laden(language: String, de: String, en: String) -> String:
	var l := language if not language.is_empty() else OS.get_locale_language()
	return en if l.begins_with("en") else de


func _boot() -> void:
	var language := Ui.param("sprache", str(Game.settings.get("sprache", "")))
	_add(_vor_laden(language, "Lade Stationsdaten …", "Loading station data …"))
	var ok: bool = await Content.load_language(language)
	if not ok:
		_add(_vor_laden(language, "FEHLER: ", "ERROR: ") + Content.last_error)
		var hint := Ui.label(_vor_laden(language,
			"Die Inhalte konnten nicht geladen werden. Liegt der Ordner content/ neben index.html?",
			"The content could not be loaded. Is the folder content/ next to index.html?"), 0, Ui.c_error)
		add_child(hint)
		return
	_add(Ui.tf("start.module", {"n": Content.chapters.size()}, "{n} Stationsmodule erkannt."))
	if not Game.load_problem.is_empty():
		_add(Ui.t("start.spielstand_beschaedigt", "Warnung: Der Spielstand war beschädigt und wurde nicht geladen. Eine Kopie ist gesichert."))
	if Game.tampered:
		_add(Ui.t("start.manipuliert", "Warnung: Der Spielstand wurde außerhalb des Spiels verändert."))
	await get_tree().create_timer(0.4).timeout
	if str(Game.profile.get("pseudonym", "")).is_empty() and str(Game.profile.get("rufname", "")).is_empty():
		main._show(ProfileScreen.new(main, true))
	else:
		main.open_station()
