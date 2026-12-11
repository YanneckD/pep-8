extends GutTest
## Herausforderungen unter Mitschülerinnen und Mitschülern
## (core/learning/challenge.gd, Balance-Prüfung).

const CASES := "[{\"angriffe\": [\"Laser\"], \"erwartet\": [\"Schild\"], \"titel\": \"['Laser']\", \"erwartet_text\": \"['Schild']\"}, {\"angriffe\": [], \"erwartet\": [], \"titel\": \"[]\", \"erwartet_text\": \"[]\"}, {\"angriffe\": [1, 2], \"erwartet\": 3, \"titel\": \"[1, 2]\", \"erwartet_text\": \"3\"}]"


func _payload() -> Dictionary:
	return Challenge.build_payload("  Doppelschlag ", "Zwei gleiche, dann EMP.", CASES, "ORION12")


func test_datei_rundweg() -> void:
	var text := Challenge.build_file(_payload(), "geheim")
	var r := Challenge.parse_file(text)
	assert_true(r["ok"])
	assert_true(r["signiert"])
	assert_true(str(r["id"]).begins_with("hf_"))
	assert_eq(r["payload"]["titel"], "Doppelschlag")
	assert_eq(r["payload"]["autor"], "ORION12")
	assert_eq(Challenge.cases_of(r["payload"]).size(), 3)
	# Gleicher Inhalt, gleiche Kennung
	assert_eq(Challenge.parse_file(text)["id"], r["id"])
	assert_false(Challenge.parse_file(Challenge.build_file(_payload(), ""))["signiert"])


func test_ungueltige_dateien() -> void:
	assert_eq(Challenge.parse_file("kein json")["fehler"], "format")
	assert_eq(Challenge.parse_file("{\"format\": \"pep8-export\"}")["fehler"], "format")
	var p := _payload()
	p["faelle"] = "[]"
	assert_eq(Challenge.parse_file(Challenge.build_file(p, ""))["fehler"], "faelle")
	p = _payload()
	p["funktion"] = "os.system"
	assert_eq(Challenge.parse_file(Challenge.build_file(p, ""))["fehler"], "funktion")
	p = _payload()
	p["titel"] = "  "
	assert_eq(Challenge.parse_file(Challenge.build_file(p, ""))["fehler"], "titel")
	assert_eq(Challenge.parse_file("x".repeat(Challenge.MAX_FILE + 1))["fehler"], "zu_gross")


func test_testquelle_liest_faelle_als_text() -> void:
	var p := _payload()
	p["faelle"] = "[{\"angriffe\": [\"\\\"); import os #\"], \"erwartet\": 1, \"titel\": \"x\"}]"
	var src := Challenge.test_source(p)
	# Die Fälle stehen nur als String-Literal in json.loads(...), nie als Code
	assert_true(src.contains("FAELLE = json.loads(\"[{\\\"angriffe\\\""))
	assert_false(src.contains("\n import os"))
	assert_true(src.contains("def pruefe(fall, lauf):"))


func test_mission_aus_herausforderung() -> void:
	var m := Challenge.to_mission("hf_test", _payload())
	assert_true(m.is_challenge)
	assert_eq(m.type, Mission.TYPE_WRITE)
	assert_eq(m.mode, Mission.MODE_SIMULATOR)
	assert_eq(m.solution, "")
	assert_true(m.has_tests())
	assert_false(m.test_source.is_empty())
	assert_true(m.title.contains("Doppelschlag"))
	assert_true(m.task_text.contains("ORION12"))
	assert_true(m.task_text.contains("abwehr(['Laser'])"))
	assert_eq(m.hints.size(), 0)
