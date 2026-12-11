extends Node
## Autoload "Content": lädt Inhalte zur Laufzeit.
##
## Web: per HTTP aus dem Ordner content/ neben index.html (über pep8_bridge.js).
##      Lehrkräfte können Inhalte auf dem Server ändern, ohne Godot zu öffnen.
## Desktop/Editor: aus res://content.
##
## Aufbau:
##   content/index.json                 Sprachen, Standardsprache
##   content/regeln.json                Hinweis- und Sternregeln (sprachunabhängig)
##   content/<sprache>/sprache.json     Kapitelliste
##   content/<sprache>/oberflaeche.csv  UI-Texte -> TranslationServer
##   content/<sprache>/fehler.json      Fehlererklärungen
##   content/<sprache>/pruefung.json    Meldungen des Testrahmens
##   content/<sprache>/kapitel_XX/      kapitel.json, story.json, missionen/, tests/

signal loaded
signal load_failed(message: String)
signal _file_loaded(id: int, ok: bool, text: String)

const DEFAULT_LANGUAGE := "de"

var language: String = DEFAULT_LANGUAGE
var languages: Array = []
var rules: Dictionary = {}
var chapters: Array[Chapter] = []
var error_texts: Dictionary = {}
var test_texts: Dictionary = {}
var language_info: Dictionary = {}
var is_loaded: bool = false
var last_error: String = ""

var _web: bool = OS.has_feature("web")
var _pep8: JavaScriptObject
var _load_callback: JavaScriptObject
var _translation: Translation


func _ready() -> void:
	if _web:
		_pep8 = JavaScriptBridge.get_interface("PEP8")
		if _pep8 != null:
			_load_callback = JavaScriptBridge.create_callback(_on_js_loaded)
			_pep8.setLadeHandler(_load_callback)


## Lädt eine Textdatei relativ zu content/. Liefert null bei Fehler.
func load_text(path: String) -> Variant:
	if _web and _pep8 != null:
		var id := int(_pep8.laden("content/" + path))
		while true:
			var args: Array = await _file_loaded
			if int(args[0]) == id:
				if bool(args[1]):
					return str(args[2])
				last_error = "%s: %s" % [path, str(args[2])]
				return null
		return null
	var full := "res://content/" + path
	if not FileAccess.file_exists(full):
		last_error = "%s: Datei fehlt" % path
		return null
	return FileAccess.get_file_as_string(full)


## Lädt und parst eine JSON-Datei relativ zu content/. Liefert null bei Fehler.
func load_json(path: String) -> Variant:
	var text: Variant = await load_text(path)
	if text == null:
		return null
	var json := JSON.new()
	if json.parse(text) != OK:
		last_error = "%s: JSON-Fehler in Zeile %d: %s" % [path, json.get_error_line(), json.get_error_message()]
		push_error(last_error)
		return null
	return json.data


## Lädt alle Inhalte einer Sprache (Kapitel, Missionen, Texte).
func load_language(code: String = "") -> bool:
	is_loaded = false
	var index: Variant = await load_json("index.json")
	if not index is Dictionary:
		_fail("content/index.json fehlt oder ist fehlerhaft. " + last_error)
		return false
	languages = index.get("sprachen", [])
	language = code if not code.is_empty() else str(index.get("standard", DEFAULT_LANGUAGE))
	var rules_data: Variant = await load_json("regeln.json")
	rules = rules_data if rules_data is Dictionary else {}

	var info: Variant = await load_json(language + "/sprache.json")
	if not info is Dictionary:
		_fail("Sprache '%s' nicht gefunden. %s" % [language, last_error])
		return false
	language_info = info
	await _load_ui_texts(language + "/oberflaeche.csv")
	var errors: Variant = await load_json(language + "/fehler.json")
	error_texts = errors if errors is Dictionary else {}
	var checks: Variant = await load_json(language + "/pruefung.json")
	test_texts = checks if checks is Dictionary else {}

	chapters.clear()
	for folder: String in info.get("kapitel", []):
		var chapter := await _load_chapter(folder)
		if chapter != null:
			chapters.append(chapter)
	is_loaded = true
	loaded.emit()
	return true


func _load_chapter(folder: String) -> Chapter:
	var base := "%s/%s/" % [language, folder]
	var data: Variant = await load_json(base + "kapitel.json")
	if not data is Dictionary:
		push_error("Kapitel %s: %s" % [folder, last_error])
		return null
	var chapter := Chapter.from_dict(data, folder)
	if chapter.planned:
		return chapter
	var story: Variant = await load_json(base + "story.json")
	if story is Dictionary:
		chapter.story = story
	for mission_id: String in chapter.mission_ids:
		var mission := await _load_mission(base, mission_id, chapter)
		if mission != null:
			chapter.missions.append(mission)
	for variant_id: String in data.get("varianten", []):
		var variant := await _load_mission(base, variant_id, chapter)
		if variant != null:
			variant.is_variant = true
			chapter.variants[variant.id] = variant
	return chapter


func _load_mission(base: String, mission_id: String, chapter: Chapter) -> Mission:
	var data: Variant = await load_json(base + "missionen/" + mission_id + ".json")
	if not data is Dictionary:
		push_error("Mission %s: %s" % [mission_id, last_error])
		return null
	return Mission.from_dict(data, chapter.folder, chapter.number)


## Lädt die Testdatei einer Mission (beim ersten Bedarf) und ersetzt Platzhalter.
func ensure_tests(mission: Mission) -> bool:
	if not mission.has_tests() or not mission.test_source.is_empty():
		return true
	var path := "%s/%s/%s" % [language, mission.chapter_folder, mission.tests_path]
	var text: Variant = await load_text(path)
	if text == null:
		push_error("Testdatei fehlt: " + path)
		return false
	mission.test_source = Mission.substitute(text, mission.identifiers)
	return true


func find_mission(mission_id: String) -> Mission:
	for chapter in chapters:
		var m := chapter.find_mission(mission_id)
		if m != null:
			return m
	return null


func find_chapter(folder: String) -> Chapter:
	for chapter in chapters:
		if chapter.folder == folder:
			return chapter
	return null


func chapter_of(mission: Mission) -> Chapter:
	return find_chapter(mission.chapter_folder)


## Story-Eintrag suchen (in allen Kapiteln).
func story_entry(entry_id: String) -> Dictionary:
	if entry_id.is_empty():
		return {}
	for chapter in chapters:
		if chapter.story.has(entry_id):
			var entry: Dictionary = chapter.story[entry_id]
			entry["id"] = entry_id
			return entry
	return {}


## Regelwert, z. B. rule("live.freie_hinweisstufen", 1)
func rule(path: String, default: Variant) -> Variant:
	var node: Variant = rules
	for part in path.split("."):
		if node is Dictionary and node.has(part):
			node = node[part]
		else:
			return default
	return node


# ------------------------------------------------------------------ UI-Texte
func _load_ui_texts(path: String) -> void:
	var text: Variant = await load_text(path)
	if text == null:
		push_warning("UI-Texte fehlen: " + path)
		return
	if _translation != null:
		TranslationServer.remove_translation(_translation)
	_translation = Translation.new()
	_translation.locale = language
	var rows := parse_csv(text)
	for i in range(1, rows.size()):
		var row: PackedStringArray = rows[i]
		if row.size() >= 2 and not row[0].is_empty():
			_translation.add_message(row[0], row[1].replace("\\n", "\n"))
	TranslationServer.add_translation(_translation)
	TranslationServer.set_locale(language)


## Einfacher CSV-Parser (Trennzeichen Komma, Felder in "" mit "" als Escape).
static func parse_csv(text: String) -> Array[PackedStringArray]:
	var rows: Array[PackedStringArray] = []
	var row := PackedStringArray()
	var field := ""
	var quoted := false
	var i := 0
	var n := text.length()
	while i < n:
		var c := text[i]
		if quoted:
			if c == "\"":
				if i + 1 < n and text[i + 1] == "\"":
					field += "\""
					i += 1
				else:
					quoted = false
			else:
				field += c
		else:
			if c == "\"":
				quoted = true
			elif c == ",":
				row.append(field)
				field = ""
			elif c == "\n" or c == "\r":
				if c == "\r" and i + 1 < n and text[i + 1] == "\n":
					i += 1
				row.append(field)
				field = ""
				if not (row.size() == 1 and row[0].is_empty()):
					rows.append(row)
				row = PackedStringArray()
			else:
				field += c
		i += 1
	if not field.is_empty() or row.size() > 0:
		row.append(field)
		rows.append(row)
	return rows


func _fail(message: String) -> void:
	last_error = message
	push_error(message)
	load_failed.emit(message)


func _on_js_loaded(args: Array) -> void:
	_file_loaded.emit(int(args[0]), bool(args[1]), str(args[2]))
