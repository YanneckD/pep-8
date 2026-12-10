class_name Scoring
extends RefCounted
## Wertung und Kosten (Abschnitt 4.2 und 6.5). Alle Zahlen kommen aus
## content/regeln.json, damit Lehrkräfte sie anpassen können.
##
## Simulator: Hinweise Stufe 1 und 2 kostenlos, Stufe 3 (Lösung) erst nach
##            mindestens zwei eigenen Versuchen. Keine Note, nur Abzeichen.
## Live:      Jede Hinweisstufe kostet Freigabepunkte, Fehlversuche kosten
##            Punkte, aber kein „Game Over“. Sterne: Korrektheit, Robustheit,
##            Eigenständigkeit. Nie Zeichenzahl.

const DEFAULT_RULES := {
	"simulator": {"hinweis_kosten": [0, 0, 0], "loesung_ab_versuchen": 2},
	"live": {
		"hinweis_kosten": [10, 20, 30],
		"fehlversuch_kosten": 10,
		"startpunkte": 100,
		"mindestpunkte": 20,
		"loesung_ab_versuchen": 0,
	},
}


static func _rule(rules: Dictionary, mode: String, key: String) -> Variant:
	var section: Dictionary = rules.get(mode, {})
	if section.has(key):
		return section[key]
	return DEFAULT_RULES.get(mode, DEFAULT_RULES["simulator"]).get(key)


## Kosten einer Hinweisstufe (1..3) im jeweiligen Modus.
static func hint_cost(rules: Dictionary, mode: String, stage: int) -> int:
	var costs: Array = _rule(rules, mode, "hinweis_kosten")
	if stage < 1 or stage > costs.size():
		return 0
	return int(costs[stage - 1])


## Darf die Hinweisstufe angezeigt werden? Liefert "" oder einen Grund-Schlüssel.
static func hint_block_reason(rules: Dictionary, mode: String, stage: int, revealed: int, attempts: int, total: int) -> String:
	if stage > total:
		return "keine_weiteren"
	if stage > revealed + 1:
		return "reihenfolge"
	if stage == total:
		var needed := int(_rule(rules, mode, "loesung_ab_versuchen"))
		if attempts < needed:
			return "erst_versuchen"
	return ""


static func required_attempts_for_solution(rules: Dictionary, mode: String) -> int:
	return int(_rule(rules, mode, "loesung_ab_versuchen"))


## Auswertung eines Live-Einsatzes.
## tests: "tests"-Block der Laufzeit; hint_stages: höchste aufgedeckte Stufe;
## failed_attempts: vorherige gescheiterte Einsätze in dieser Mission.
static func live_result(rules: Dictionary, tests: Dictionary, hint_stages: int, failed_attempts: int) -> Dictionary:
	var counts: Dictionary = tests.get("zaehler", {})
	var random_ok := _all_passed(counts, "zufall") and _all_passed(counts, "beispiel")
	var edge_ok := _all_passed(counts, "rand")
	var independent := hint_stages == 0
	var points := int(_rule(rules, "live", "startpunkte"))
	points -= failed_attempts * int(_rule(rules, "live", "fehlversuch_kosten"))
	for stage in range(1, hint_stages + 1):
		points -= hint_cost(rules, "live", stage)
	points = maxi(points, int(_rule(rules, "live", "mindestpunkte")))
	var stars := 0
	if random_ok:
		stars += 1
		if edge_ok:
			stars += 1
		if independent:
			stars += 1
	return {
		"bestanden": random_ok,
		"sterne": stars,
		"korrektheit": random_ok,
		"robustheit": edge_ok,
		"eigenstaendigkeit": independent,
		"punkte": points if random_ok else 0,
	}


static func _all_passed(counts: Dictionary, kind: String) -> bool:
	if not counts.has(kind):
		return true
	var pair: Array = counts[kind]
	return int(pair[0]) == int(pair[1])


## Effizienz: Schritte im Vergleich zur Musterlösung (nur als Bonus).
static func efficiency_badge(steps: int, reference_steps: int) -> bool:
	return reference_steps > 0 and steps > 0 and steps <= reference_steps
