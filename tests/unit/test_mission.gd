extends GutTest
## Missionen: Platzhalter, Felder, Anfrage (core/content/mission.gd).

func _roh() -> Dictionary:
	return {
		"id": "m1", "kapitel": 1, "titel": "Reserve {{reserve}}", "typ": "reparatur",
		"bezeichner": {"reserve": "reserve_energie"},
		"startcode": "{{reserve}} = \"50\"\n",
		"musterloesung": "{{reserve}} = 50\n",
		"hinweise": ["Schau auf {{reserve}}", "b", "{{reserve}} = 50"],
		"vorhersage": {"ziel": "variable:{{reserve}}"},
		"tests": "tests/m1.py",
		"bereitgestellt": [{"name": "energie", "beschreibung": "…"}],
	}


func test_platzhalter_werden_ersetzt() -> void:
	var m := Mission.from_dict(_roh(), "kapitel_01", 1)
	assert_eq(m.title, "Reserve reserve_energie")
	assert_eq(m.start_code, "reserve_energie = \"50\"\n")
	assert_eq(m.hints[0], "Schau auf reserve_energie")
	assert_eq(m.prediction["ziel"], "variable:reserve_energie")
	assert_eq(m.identifiers["reserve"], "reserve_energie")


func test_bezeichner_block_bleibt_unveraendert() -> void:
	var d: Dictionary = Mission.substitute_deep({"bezeichner": {"a": "{{a}}"}, "x": "{{a}}"}, {"a": "b"})
	assert_eq(d["bezeichner"]["a"], "{{a}}")
	assert_eq(d["x"], "b")


func test_offene_platzhalter_finden() -> void:
	assert_eq(Mission.unresolved_placeholders("x = {{fehlt}} + {{ auch }}"), PackedStringArray(["fehlt", "auch"]))
	assert_eq(Mission.unresolved_placeholders("x = 1").size(), 0)


func test_typen_und_standardwerte() -> void:
	var m := Mission.from_dict(_roh(), "kapitel_01", 1)
	assert_true(m.is_code_task())
	assert_false(m.is_live())
	assert_true(m.has_tests())
	assert_eq(m.mode, Mission.MODE_SIMULATOR)
	assert_eq(m.step_limit, 3000)
	assert_eq(m.provided_names(), PackedStringArray(["energie"]))


func test_anfrage_fuer_die_laufzeit() -> void:
	var m := Mission.from_dict(_roh(), "kapitel_01", 1)
	m.test_source = "def faelle(z): return []"
	var r := m.build_request("print(1)", 42, {"variable_fehlt": "x"}, {"nur_beispiel": true})
	assert_eq(r["code"], "print(1)")
	assert_eq(r["seed"], 42)
	assert_eq(r["tests"], m.test_source)
	assert_true(r["nur_beispiel"])


## QA-Befund M-08: Leerzeilen, Leerzeichen am Zeilenende und Kommentare sind keine neue Lösung.
func test_code_essence_ignoriert_leerzeilen_und_kommentare() -> void:
	var a := MissionSession.code_essence("x = 1\nprint(x)\n")
	assert_eq(MissionSession.code_essence("x = 1\n\n# Kommentar\nprint(x)   \n\n"), a)
	assert_ne(MissionSession.code_essence("x = 2\nprint(x)\n"), a)
	assert_ne(MissionSession.code_essence("    x = 1\nprint(x)\n"), a)
