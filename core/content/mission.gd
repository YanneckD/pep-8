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
	return m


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
