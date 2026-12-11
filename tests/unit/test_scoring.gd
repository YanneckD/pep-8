extends GutTest
## Wertungsregeln (core/learning/scoring.gd) mit den Regeln aus content/regeln.json.
## Seit der Balance-Prüfung gibt es keine Freigabepunkte mehr, nur Sterne.

var rules := {
	"simulator": {"loesung_ab_versuchen": 2, "freie_hinweisstufen": 0},
	"live": {"loesung_ab_versuchen": 0, "freie_hinweisstufen": 1},
}


func _tests(beispiel: Array, zufall: Array, rand: Array) -> Dictionary:
	return {"zaehler": {"beispiel": beispiel, "zufall": zufall, "rand": rand}}


func test_loesung_erst_nach_versuchen() -> void:
	# Stufe 3 (Lösung) im Simulator erst nach 2 Versuchen
	assert_eq(Scoring.hint_block_reason(rules, "simulator", 3, 2, 1, 3), "erst_versuchen")
	assert_eq(Scoring.hint_block_reason(rules, "simulator", 3, 2, 2, 3), "")


func test_hinweise_nur_der_reihe_nach() -> void:
	assert_eq(Scoring.hint_block_reason(rules, "simulator", 3, 0, 5, 3), "reihenfolge")


func test_keine_weiteren_hinweise() -> void:
	assert_eq(Scoring.hint_block_reason(rules, "simulator", 4, 3, 5, 3), "keine_weiteren")


func test_erster_live_hinweis_frei() -> void:
	assert_false(Scoring.hint_costs_independence(rules, "live", 1))
	assert_true(Scoring.hint_costs_independence(rules, "live", 2))
	# Nur die erste „teure“ Stufe kostet etwas, danach ist der Stern schon weg
	assert_false(Scoring.hint_costs_independence(rules, "live", 3))
	assert_true(Scoring.hint_costs_independence(rules, "simulator", 1))


func test_eigenstaendig() -> void:
	assert_true(Scoring.independent(rules, "live", 1, false))
	assert_false(Scoring.independent(rules, "live", 2, false))
	assert_false(Scoring.independent(rules, "live", 1, true))
	assert_true(Scoring.independent(rules, "simulator", 0, false))
	assert_false(Scoring.independent(rules, "simulator", 1, false))


func test_live_drei_sterne() -> void:
	var r := Scoring.live_result(rules, _tests([1, 1], [4, 4], [3, 3]), 0)
	assert_true(r["bestanden"])
	assert_eq(r["sterne"], 3)
	assert_false(r.has("punkte"))


func test_live_erster_hinweis_behaelt_stern() -> void:
	var r := Scoring.live_result(rules, _tests([1, 1], [4, 4], [3, 3]), 1)
	assert_eq(r["sterne"], 3)
	assert_true(r["eigenstaendigkeit"])


func test_live_randfall_verfehlt() -> void:
	var r := Scoring.live_result(rules, _tests([1, 1], [4, 4], [2, 3]), 0)
	assert_true(r["bestanden"])
	assert_false(r["robustheit"])
	assert_eq(r["sterne"], 2)


func test_live_zufallswelle_verfehlt() -> void:
	var r := Scoring.live_result(rules, _tests([1, 1], [3, 4], [3, 3]), 0)
	assert_false(r["bestanden"])
	assert_eq(r["sterne"], 0)


func test_live_hinweise_kosten_nur_eigenstaendigkeit() -> void:
	var r := Scoring.live_result(rules, _tests([1, 1], [4, 4], [3, 3]), 2)
	assert_false(r["eigenstaendigkeit"])
	assert_eq(r["sterne"], 2)
	var loesung := Scoring.live_result(rules, _tests([1, 1], [4, 4], [3, 3]), 3, true)
	assert_eq(loesung["sterne"], 2)


func test_effizienz() -> void:
	assert_true(Scoring.efficiency_badge(10, 12))
	assert_false(Scoring.efficiency_badge(13, 12))
	assert_false(Scoring.efficiency_badge(10, 0))


func test_lagebeurteilung() -> void:
	var t := _tests([1, 1], [3, 4], [2, 3])
	assert_eq(Scoring.lost_waves(t), 2)
	assert_eq(Scoring.assessment_category(0), 0)
	assert_eq(Scoring.assessment_category(1), 1)
	assert_eq(Scoring.assessment_category(2), 1)
	assert_eq(Scoring.assessment_category(3), 2)
	assert_eq(Scoring.lost_waves({}), 0)
