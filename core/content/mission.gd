class_name Mission
extends RefCounted
## Eine Aufgabe, geladen aus content/<sprache>/kapitel_XX/missionen/<id>.json.
##
## Platzhalter {{name}} werden beim Laden in allen Texten, im Startcode, in
## der Musterlösung, den Hinweisen und der Testdatei durch die Bezeichner aus
## "bezeichner" ersetzt (Abschnitt 6.10). Dieselbe Mission kann so in einer
## anderen Sprache andere Variablennamen verwenden.

## Aufgabentypen
const TYPE_PREDICT := "vorhersage"
const TYPE_CLICK_LINE := "zeile_anklicken"
const TYPE_PARSONS := "parsons"
const TYPE_REPAIR := "reparatur"
const TYPE_MODIFY := "veraendern"
const TYPE_WRITE := "schreiben"

const MODE_SIMULATOR := "simulator"
const MODE_LIVE := "live"

const PRIMM_PHASES: PackedStringArray = ["predict", "run", "investigate", "modify", "make"]

var id: String = ""
var chapter_folder: String = ""
var chapter_number: int = 0
var title: String = ""
var type: String = TYPE_WRITE
var primm_phase: String = "make"
var mode: String = MODE_SIMULATOR
var learning_goal: String = ""
var misconception: String = ""
var task_text: String = ""
var identifiers: Dictionary = {}
var start_code: String = ""
var solution: String = ""
var tests_path: String = ""
var test_source: String = ""
var step_limit: int = 3000
var time_limit_s: float = 4.0
var hints: PackedStringArray = []
var snippets: PackedStringArray = []
var provided: Array = []          # [{name, beschreibung}]
var station_call: Dictionary = {} # Block "station_ruft": {signatur, beschreibung}
var prediction: Dictionary = {}   # Block "vorhersage"
var click_line: Dictionary = {}   # Block "zeile_anklicken"
var parsons: Dictionary = {}      # Block "parsons"
var mission_live: Dictionary = {} # Block "einsatz"
var visualization: Dictionary = {}
var story_before: String = ""
var story_after: String = ""
var variant_id: String = ""
var is_variant: bool = false
var optional: bool = false
var raw: Dictionary = {}
## Werkzeugkasten: Diese Mission liefert die Funktion tool_name (Feld
## "werkzeug"); tools (Feld "werkzeuge") setzt gespeicherte eigene Funktionen
## in den Startcode ein.
var tool_name: String = ""
var tools: PackedStringArray = []
## Herausforderung einer Mitschülerin oder eines Mitschülers (Challenge.to_mission):
## kein Kapitel, keine Musterlösung, keine Abzeichen.
var is_challenge: bool = false


static func from_dict(data: Dictionary, folder: String, number: int) -> Mission:
	var m := Mission.new()
	m.identifiers = data.get("bezeichner", {})
	var d: Dictionary = substitute_deep(data, m.identifiers)
	m.raw = d
	m.id = str(d.get("id", ""))
	m.chapter_folder = folder
	m.chapter_number = int(d.get("kapitel", number))
	m.title = str(d.get("titel", m.id))
	m.type = str(d.get("typ", TYPE_WRITE))
	m.primm_phase = str(d.get("primm_phase", "make"))
	m.mode = str(d.get("modus", MODE_SIMULATOR))
	m.learning_goal = str(d.get("lernziel", ""))
	m.misconception = str(d.get("fehlvorstellung", ""))
	m.task_text = str(d.get("auftrag", ""))
	m.start_code = str(d.get("startcode", ""))
	m.solution = str(d.get("musterloesung", ""))
	m.tests_path = str(d.get("tests", ""))
	m.step_limit = int(d.get("schrittlimit", 3000))
	m.time_limit_s = float(d.get("zeitlimit_s", 4.0))
	m.hints = PackedStringArray(d.get("hinweise", []))
	m.snippets = PackedStringArray(d.get("bausteine", []))
	m.provided = d.get("bereitgestellt", [])
	m.station_call = d.get("station_ruft", {}) if d.get("station_ruft") is Dictionary else {}
	m.prediction = d.get("vorhersage", {})
	m.click_line = d.get("zeile_anklicken", {})
	m.parsons = d.get("parsons", {})
	m.mission_live = d.get("einsatz", {})
	m.visualization = d.get("visualisierung", {"variablen": true})
	var story: Dictionary = d.get("story", {})
	m.story_before = str(story.get("vorher", ""))
	m.story_after = str(story.get("nachher", ""))
	m.variant_id = str(d.get("variante", ""))
	m.is_variant = bool(d.get("ist_variante", false))
	m.optional = bool(d.get("optional", false))
	m.tool_name = str(d.get("werkzeug", ""))
	m.tools = PackedStringArray(d.get("werkzeuge", []))
	return m


## Quelltext der Funktion name (def-Zeile ganz links bis zur nächsten nicht
## eingerückten Zeile), ohne Leerzeilen am Ende. "" wenn nicht gefunden.
static func def_block(code: String, name: String) -> String:
	var lines := code.split("\n")
	var start := -1
	for i in lines.size():
		if lines[i].begins_with("def %s(" % name):
			start = i
			break
	if start < 0:
		return ""
	var end := start + 1
	while end < lines.size() and (lines[end].strip_edges().is_empty() or lines[end].begins_with(" ") or lines[end].begins_with("\t")):
		end += 1
	while end > start + 1 and lines[end - 1].strip_edges().is_empty():
		end -= 1
	return "\n".join(lines.slice(start, end))


## Ersetzt den def-Block name durch block. Steht direkt darüber eine
## Kommentarzeile, wird sie durch comment ersetzt (wenn nicht leer).
static func replace_def_block(code: String, name: String, block: String, comment: String = "") -> String:
	var old := def_block(code, name)
	if old.is_empty() or block.is_empty():
		return code
	var at := code.find(old)
	var result := code.substr(0, at) + block + code.substr(at + old.length())
	if not comment.is_empty():
		var before := result.substr(0, at).trim_suffix("\n")
		var line_start := before.rfind("\n") + 1
		if before.substr(line_start).begins_with("#"):
			result = result.substr(0, line_start) + comment + "\n" + result.substr(at)
	return result


## Startcode mit den eigenen Werkzeugen aus dem Werkzeugkasten.
func code_with_tools(toolbox: Dictionary) -> String:
	var code := start_code
	for name in tools:
		if toolbox.has(name):
			var entry: Dictionary = toolbox[name]
			var comment := Ui.tf("werkzeug.kommentar", {"kapitel": entry.get("kapitel", "?")}, "# Dein Werkzeug aus Kapitel {kapitel} (Ursprungscode zeigt Dr. Pips Fassung):")
			code = replace_def_block(code, name, str(entry.get("code", "")), comment)
	return code


## Ersetzt {{name}} in allen Strings (rekursiv), außer im Block "bezeichner".
static func substitute_deep(value: Variant, mapping: Dictionary) -> Variant:
	if value is String:
		return substitute(value, mapping)
	if value is Array:
		var out: Array = []
		for item: Variant in value:
			out.append(substitute_deep(item, mapping))
		return out
	if value is Dictionary:
		var out_dict := {}
		for key: Variant in value:
			var new_key: Variant = substitute(key, mapping) if key is String else key
			out_dict[new_key] = value[key] if str(key) == "bezeichner" else substitute_deep(value[key], mapping)
		return out_dict
	return value


static func substitute(text: String, mapping: Dictionary) -> String:
	if not text.contains("{{"):
		return text
	var result := text
	for key: String in mapping:
		result = result.replace("{{%s}}" % key, str(mapping[key]))
	return result


## Platzhalter, die nach der Ersetzung noch übrig sind (für die Inhaltsprüfung).
static func unresolved_placeholders(text: String) -> PackedStringArray:
	var found := PackedStringArray()
	var regex := RegEx.create_from_string("\\{\\{\\s*([A-Za-z_0-9]+)\\s*\\}\\}")
	for m: RegExMatch in regex.search_all(text):
		found.append(m.get_string(1))
	return found


func has_tests() -> bool:
	return not tests_path.is_empty()


func is_live() -> bool:
	return mode == MODE_LIVE


## Code-Aufgaben: der Code wird geschrieben bzw. verändert und getestet.
func is_code_task() -> bool:
	return type in [TYPE_REPAIR, TYPE_MODIFY, TYPE_WRITE]


func provided_names() -> PackedStringArray:
	var names := PackedStringArray()
	for p: Variant in provided:
		if p is Dictionary:
			names.append(str(p.get("name", "")))
		else:
			names.append(str(p))
	return names


## Baut die Anfrage an die Python-Laufzeit (Format: python/pep8_runtime/__init__.py).
func build_request(code: String, seed_value: int, test_texts: Dictionary, extra: Dictionary = {}) -> Dictionary:
	var request := {
		"code": code,
		"seed": seed_value,
		"schrittlimit": step_limit,
		"zeitlimit_s": time_limit_s,
		"spur": true,
		"spur_limit": 800,
		"texte": test_texts,
	}
	if has_tests() and not test_source.is_empty():
		request["tests"] = test_source
	request.merge(extra, true)
	return request
