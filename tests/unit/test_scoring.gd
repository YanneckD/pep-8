extends GutTest
## Wertungsregeln (core/learning/scoring.gd) mit den Regeln aus content/regeln.json.

var rules := {
	"simulator": {"hinweis_kosten": [0, 0, 0], "loesung_ab_versuchen": 2},
	"live": {"hinweis_kosten": [10, 20, 30], "fehlversuch_kosten": 10, "startpunkte": 100,
		"mindestpunkte": 20, "loesung_ab_versuchen": 0},
}


func _tests(beispiel: Array, zufall: Array, rand: Array) -> Dictionary:
	return {"zaehler": {"beispiel": beispiel, "zufall": zufall, "rand": rand}}


func test_simulator_hinweise_kostenlos() -> void:
	for stufe in [1, 2, 3]:
		assert_eq(Scoring.hint_cost(rules, "simulator", stufe), 0)


func test_live_hinweise_kosten_staffel() -> void:
	assert_eq(Scoring.hint_cost(rules, "live", 1), 10)
	assert_eq(Scoring.hint_cost(rules, "live", 2), 20)
	assert_eq(Scoring.hint_cost(rules, "live", 3), 30)


func test_loesung_erst_nach_versuchen() -> void:
	# Stufe 3 (Lösung) im Simulator erst nach 2 Versuchen
	assert_eq(Scoring.hint_block_reason(rules, "simulator", 3, 2, 1, 3), "erst_versuchen")
	assert_eq(Scoring.hint_block_reason(rules, "simulator", 3, 2, 2, 3), "")


func test_hinweise_nur_der_reihe_nach() -> void:
	assert_eq(Scoring.hint_block_reason(rules, "simulator", 3, 0, 5, 3), "reihenfolge")


func test_keine_weiteren_hinweise() -> void:
	assert_eq(Scoring.hint_block_reason(rules, "simulator", 4, 3, 5, 3), "keine_weiteren")


func test_live_drei_sterne() -> void:
	var r := Scoring.live_result(rules, _tests([1, 1], [4, 4], [3, 3]), 0, 0)
	assert_true(r["bestanden"])
	assert_eq(r["sterne"], 3)
	assert_eq(r["punkte"], 100)


func test_live_randfall_verfehlt() -> void:
	var r := Scoring.live_result(rules, _tests([1, 1], [4, 4], [2, 3]), 0, 0)
	assert_true(r["bestanden"])
	assert_false(r["robustheit"])
	assert_eq(r["sterne"], 2)


func test_live_zufallswelle_verfehlt() -> void:
	var r := Scoring.live_result(rules, _tests([1, 1], [3, 4], [3, 3]), 0, 0)
	assert_false(r["bestanden"])
	assert_eq(r["sterne"], 0)
	assert_eq(r["punkte"], 0)


func test_live_punkte_abzug_und_minimum() -> void:
	var r := Scoring.live_result(rules, _tests([1, 1], [4, 4], [3, 3]), 2, 1)
	assert_eq(r["punkte"], 100 - 10 - 10 - 20)
	assert_false(r["eigenstaendigkeit"])
	var tief := Scoring.live_result(rules, _tests([1, 1], [4, 4], [3, 3]), 3, 9)
	assert_eq(tief["punkte"], 20)


func test_effizienz() -> void:
	assert_true(Scoring.efficiency_badge(10, 12))
	assert_false(Scoring.efficiency_badge(13, 12))
	assert_false(Scoring.efficiency_badge(10, 0))
