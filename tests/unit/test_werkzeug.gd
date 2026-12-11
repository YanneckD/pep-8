extends GutTest
## Werkzeugkasten: eigene Funktionen herauslösen und im Startcode ersetzen
## (core/content/mission.gd, Balance-Prüfung Änderung 10).

const PIP := "# Werkzeug aus Kapitel 7 (Dr. Pips Fassung):\ndef messwert(text):\n    try:\n        return int(text)\n    except ValueError:\n        return None\n\ndef ueberhitzt(meldungen):\n    sensoren = []\n    \n    return sensoren\n"
const EIGEN := "def hilfe():\n    pass\n\ndef messwert(text):\n    # meine Fassung\n    try:\n        return int(text.strip())\n    except ValueError:\n        return None\n\n\nprint(messwert(\"4\"))\n"


func test_def_block_findet_funktion() -> void:
	var block := Mission.def_block(EIGEN, "messwert")
	assert_true(block.begins_with("def messwert(text):"))
	assert_true(block.ends_with("return None"))
	assert_false(block.contains("print(messwert"))
	assert_eq(Mission.def_block(EIGEN, "gibtsnicht"), "")


func test_ersetzen_mit_kommentar() -> void:
	var block := Mission.def_block(EIGEN, "messwert")
	var code := Mission.replace_def_block(PIP, "messwert", block, "# Dein Werkzeug aus Kapitel 7:")
	assert_true(code.begins_with("# Dein Werkzeug aus Kapitel 7:\ndef messwert(text):\n    # meine Fassung"))
	assert_true(code.contains("\n\ndef ueberhitzt(meldungen):"))
	assert_false(code.contains("Dr. Pips Fassung"))


func test_code_with_tools() -> void:
	var m := Mission.from_dict({"id": "f", "startcode": PIP, "werkzeuge": ["messwert"]}, "finale", 99)
	assert_eq(m.code_with_tools({}), PIP)
	var mit := m.code_with_tools({"messwert": {"code": Mission.def_block(EIGEN, "messwert"), "kapitel": 7}})
	assert_true(mit.contains("# meine Fassung"))
	assert_true(mit.contains("def ueberhitzt"))
