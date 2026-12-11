extends GutTest
## Vorhersagen vergleichen (core/learning/prediction.gd).


func test_zahlen_tolerant() -> void:
	assert_true(Prediction.matches("55", "55"))
	assert_true(Prediction.matches(" 55 ", "55"))
	assert_true(Prediction.matches("2,5", "2.5"))
	assert_true(Prediction.matches("2", "2.0"))
	assert_false(Prediction.matches("54", "55"))


func test_text_mit_und_ohne_anfuehrungszeichen() -> void:
	assert_true(Prediction.matches("\"Hallo\"", "Hallo", "str"))
	assert_true(Prediction.matches("'Hallo'", "Hallo", "str"))
	assert_true(Prediction.matches("Hallo", "Hallo", "str"))


func test_text_streng_bei_zahlformat() -> void:
	# "50" als Text ist nicht dasselbe wie 50.0
	assert_false(Prediction.matches("50.0", "50", "str"))


func test_mehrzeilige_ausgabe() -> void:
	assert_true(Prediction.matches("a\n b \nc", "a\nb\nc"))
	assert_false(Prediction.matches("a\nc", "a\nb\nc"))


func test_anzeige_schnappschuss() -> void:
	assert_eq(Prediction.display({"t": "str", "v": "Hallo", "r": "'Hallo'"}), "Hallo")
	assert_eq(Prediction.display({"t": "int", "v": 5, "r": "5"}), "5")


func test_tatsaechlicher_wert() -> void:
	var result := {"variablen": {"x": {"t": "int", "v": 7, "r": "7"}}, "ausgabe": "Hallo\n"}
	assert_eq(Prediction.actual_value("variable:x", result), "7")
	assert_eq(Prediction.actual_value("variable:y", result), "")
	assert_eq(Prediction.actual_value("ausgabe", result), "Hallo")
	assert_eq(Prediction.actual_value("fehler", result), "kein Fehler")
	assert_eq(Prediction.actual_value("fehler", {"fehler": {"art": "ValueError"}}), "ValueError")


func _schritt(wert: Variant) -> Dictionary:
	if wert == null:
		return {"st": [{"v": {}}]}
	return {"st": [{"v": {"x": {"t": "int", "v": wert, "r": str(wert)}}}]}


func test_erster_abweichender_schritt() -> void:
	# x = 40 ; x = x + 15  -> Vorhersage 40: Abweichung bei der zweiten Zuweisung
	var spur := [_schritt(null), _schritt(40), _schritt(55)]
	assert_eq(Prediction.first_divergent_step("variable:x", "40", spur), 1)
	# Wert nie vorhergesagt: erste Zuweisung zeigen
	assert_eq(Prediction.first_divergent_step("variable:x", "0", spur), 0)
	assert_eq(Prediction.first_divergent_step("ausgabe", "x", spur), 0)


## QA-Befund G-04: Listen tolerant bei Leerzeichen und Anführungszeichen, streng beim Inhalt.
func test_listen_tolerant() -> void:
	assert_true(Prediction.matches("[1,2,3]", "[1, 2, 3]", "list"))
	assert_true(Prediction.matches("[\"EMP\", 'Laser']", "['EMP', 'Laser']", "list"))
	assert_true(Prediction.matches("[ 'a' , 'b' ]", "['a', 'b']", "list"))
	assert_false(Prediction.matches("['Kurskorrigiert']", "['Kurs korrigiert']", "list"))
	assert_false(Prediction.matches("[1, 2]", "[2, 1]", "list"))
	assert_false(Prediction.matches("true", "True", "bool"))
