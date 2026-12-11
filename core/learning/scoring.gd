class_name Scoring
extends RefCounted
## Wertung (Abschnitt 4.2 und 6.5, angepasst nach der Balance-Prüfung, siehe
## qa/balance/bericht.md, Streichliste). Alle Zahlen kommen aus
## content/regeln.json, damit Lehrkräfte sie anpassen können.
##
## Es gibt keine Punkte mehr, nur Sterne: Korrektheit, Robustheit,
## Eigenständigkeit. Fehlversuche werden nicht bestraft, Ausprobieren ist
## erwünscht. Nie Zeichenzahl.
## Simulator: Die Lösung (letzte Hinweisstufe) gibt es erst nach mindestens
##            zwei eigenen Versuchen.
## Live:      Hinweisstufe 1 ist ein freier Denkanstoß. Ab Stufe 2 geht der
##            Stern für Eigenständigkeit verloren.

const DEFAULT_RULES := {
	"simulator": {"loesung_ab_versuchen": 2, "freie_hinweisstufen": 0},
	"live": {"loesung_ab_versuchen": 0, "freie_hinweisstufen": 1},
}


static func _rule(rules: Dictionary, mode: String, key: String) -> Variant:
	var section: Dictionary = rules.get(mode, {})
	if section.has(key):
		return section[key]
	return DEFAULT_RULES.get(mode, DEFAULT_RULES["simulator"]).get(key)


## Anzahl der Hinweisstufen, die die Eigenständigkeit nicht kosten.
static func free_hint_stages(rules: Dictionary, mode: String) -> int:
	return int(_rule(rules, mode, "freie_hinweisstufen"))


## Kostet das Aufdecken dieser Stufe (1..n) die Eigenständigkeit, die bisher
## noch bestand? Nur die erste „teure“ Stufe kostet etwas, danach ist der
## Stern schon weg.
static func hint_costs_independence(rules: Dictionary, mode: String, stage: int) -> bool:
	return stage == free_hint_stages(rules, mode) + 1


## Gilt eine Lösung mit so vielen Hinweisen noch als eigenständig?
static func independent(rules: Dictionary, mode: String, hint_stages: int, solution_seen: bool) -> bool:
	return not solution_seen and hint_stages <= free_hint_stages(rules, mode)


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
## solution_seen: letzte Hinweisstufe (Lösung) gesehen.
static func live_result(rules: Dictionary, tests: Dictionary, hint_stages: int, solution_seen: bool = false) -> Dictionary:
	var counts: Dictionary = tests.get("zaehler", {})
	var random_ok := _all_passed(counts, "zufall") and _all_passed(counts, "beispiel")
	var edge_ok := _all_passed(counts, "rand")
	var own := independent(rules, "live", hint_stages, solution_seen)
	var stars := 0
	if random_ok:
		stars += 1
		if edge_ok:
			stars += 1
		if own:
			stars += 1
	return {
		"bestanden": random_ok,
		"sterne": stars,
		"korrektheit": random_ok,
		"robustheit": edge_ok,
		"eigenstaendigkeit": own,
	}


static func _all_passed(counts: Dictionary, kind: String) -> bool:
	if not counts.has(kind):
		return true
	var pair: Array = counts[kind]
	return int(pair[0]) == int(pair[1])


## Lagebeurteilung vor dem Live-Einsatz (Balance-Prüfung, Änderung 6):
## 0 = alle Wellen gehalten, 1 = fast alle (1–2 verloren), 2 = mehr verloren.
const ASSESSMENTS := ["alle", "fast_alle", "mehr"]


static func lost_waves(tests: Dictionary) -> int:
	var lost := 0
	var counts: Dictionary = tests.get("zaehler", {})
	for kind: String in counts:
		var pair: Array = counts[kind]
		lost += int(pair[1]) - int(pair[0])
	return lost


static func assessment_category(lost: int) -> int:
	if lost <= 0:
		return 0
	if lost <= 2:
		return 1
	return 2


## Effizienz: Schritte im Vergleich zur Musterlösung (nur als Bonus).
static func efficiency_badge(steps: int, reference_steps: int) -> bool:
	return reference_steps > 0 and steps > 0 and steps <= reference_steps
