class_name MissionSession
extends RefCounted
## Ablauf einer Mission (Lernlogik ohne Darstellung).
##
## Hält Seed, Versuche, Hinweise, Vorhersagen und das letzte Ergebnis und
## schreibt alles in den Fortschritt (Autoload Game). Die Oberfläche
## (game/mission/mission_screen.gd) ruft nur diese Methoden auf.

signal run_started
signal run_finished(outcome: Dictionary)
signal hint_revealed(stage: int, text: String, costs_independence: bool)
signal solved(outcome: Dictionary)

var mission: Mission
var progress: Dictionary
var last_result: Dictionary = {}
var last_outcome: Dictionary = {}
## Lagebeurteilung für den nächsten Live-Einsatz (-1 = keine), siehe Scoring.ASSESSMENTS
var assessment: int = -1
var current_seed: int = 0
var running: bool = false
var _last_run_code: String = ""
var _rng := RandomNumberGenerator.new()


func _init(m: Mission) -> void:
	mission = m
	progress = Game.progress(m.id)
	_rng.randomize()


func start() -> bool:
	if progress["status"] == "neu":
		progress["status"] = "begonnen"
		Game.save_game()
	return await Content.ensure_tests(mission)


func mode() -> String:
	return mission.mode


func initial_code() -> String:
	var saved := str(progress.get("letzter_code", ""))
	return saved if not saved.is_empty() else mission.code_with_tools(Game.toolbox)


func save_code(code: String) -> void:
	progress["letzter_code"] = code


func hints_revealed() -> int:
	return int(progress.get("hinweise", 0))


func attempts() -> int:
	return int(progress.get("versuche", 0))


func new_seed() -> int:
	if mission.is_live() and Game.week_seed > 0:
		return Game.week_seed
	return _rng.randi_range(1, 2_000_000_000)


func hard_limit_ms() -> int:
	return 8000 + int(mission.time_limit_s * 1000.0) * 3


## Code ohne Kommentarzeilen, Leerzeilen und Leerzeichen am Zeilenende.
static func code_essence(code: String) -> String:
	var lines := PackedStringArray()
	for line in code.split("\n"):
		var l := line.strip_edges(false, true)
		if l.strip_edges().is_empty() or l.strip_edges().begins_with("#"):
			continue
		lines.append(l)
	return "\n".join(lines)


# -------------------------------------------------------------- Ausführen
## Führt Code mit Tests aus. counts: zählt als eigener Versuch.
func run(code: String, counts: bool = true) -> Dictionary:
	if running:
		return {}
	running = true
	run_started.emit()
	current_seed = new_seed()
	var extra := {}
	if mission.is_code_task() and not mission.solution.is_empty():
		# Bonusziel Effizienz: Schritte der Musterlösung auf demselben Beispielfall
		extra["referenz"] = mission.solution
	var request := mission.build_request(code, current_seed, Content.test_texts, extra)
	var result: Dictionary = await Python.run(request, hard_limit_ms())
	running = false
	last_result = result
	var outcome := _evaluate(code, result, counts)
	last_outcome = outcome
	run_finished.emit(outcome)
	if outcome.get("geloest", false):
		solved.emit(outcome)
	return outcome


func _evaluate(code: String, result: Dictionary, counts: bool) -> Dictionary:
	var outcome := {"ergebnis": result, "geloest": false, "seed": current_seed}
	if result.has("interner_fehler"):
		outcome["interner_fehler"] = str(result["interner_fehler"])
		return outcome
	var error: Variant = result.get("fehler")
	if error is Dictionary:
		outcome["erklaerung"] = ErrorExplainer.explain(error, Content.error_texts)
	if result.get("import_this", false):
		Game.award_badge("zen")
	var tests: Dictionary = result.get("tests", {})
	outcome["tests"] = tests
	# Als neuer Versuch zählt nur eine inhaltliche Änderung: Leerzeilen,
	# Leerzeichen am Zeilenende und Kommentare zählen nicht (QA-Befund M-08:
	# die Lösung war sonst nach zwei Klicks mit eingefügter Leerzeile frei).
	var is_new_attempt := counts and code_essence(code) != code_essence(_last_run_code)
	_last_run_code = code
	if is_new_attempt:
		progress["versuche"] = attempts() + 1
	save_code(code)

	if not mission.has_tests():
		Game.save_game()
		return outcome
	var passed: bool = tests.get("bestanden", false)
	var steps := int(result.get("schritte", 0))
	if mission.is_live():
		var live := Scoring.live_result(Content.rules, tests, hints_revealed(), bool(progress["loesung_gesehen"]))
		outcome["live"] = live
		passed = live["bestanden"]
		if passed:
			progress["sterne"] = maxi(int(progress["sterne"]), int(live["sterne"]))
		if counts and assessment >= 0 and not (tests.get("faelle", []) as Array).is_empty():
			var lost := Scoring.lost_waves(tests)
			var hit := Scoring.assessment_category(lost) == assessment
			outcome["lage"] = {"tipp": assessment, "verloren": lost, "getroffen": hit}
			progress["lage_beurteilt"] = int(progress.get("lage_beurteilt", 0)) + 1
			if hit:
				progress["lage_getroffen"] = int(progress.get("lage_getroffen", 0)) + 1
				if Game.assessment_hits() >= 5:
					Game.award_badge("lageoffizier")
		if counts:
			assessment = -1
		if not passed and counts:
			# Nur zur Information für die Lehrkraft, ohne Abzug.
			progress["fehlversuche"] = int(progress["fehlversuche"]) + 1
	if passed:
		var best := int(progress.get("bester_schritte", 0))
		if best == 0 or steps < best:
			progress["bester_schritte"] = steps
		var reference := int(result.get("referenz_schritte", 0))
		if reference > 0:
			# Bonusziel: höchstens so viele Schritte wie die Musterlösung
			outcome["schritte"] = steps
			outcome["referenz_schritte"] = reference
			outcome["effizient"] = Scoring.efficiency_badge(steps, reference)
			if outcome["effizient"] and not bool(progress.get("effizient", false)):
				progress["effizient"] = true
				outcome["effizient_neu"] = true
				Game.award_badge("effizient_" + mission.id)
	if counts:
		Game.record_submission(mission.id, _submission(code, result, tests, passed))
	if passed and not mission.tool_name.is_empty():
		# Werkzeugkasten: die eigene Funktion für später aufbewahren
		outcome["werkzeug_neu"] = Game.store_tool(mission, code)
		outcome["werkzeug"] = mission.tool_name
	if passed:
		outcome["geloest"] = true
		Game.mark_solved(mission)
	else:
		Game.save_game()
	return outcome


func _submission(code: String, result: Dictionary, tests: Dictionary, passed: bool) -> Dictionary:
	var case_flags: Array = []
	for c: Dictionary in tests.get("faelle", []):
		case_flags.append(bool(c.get("bestanden", false)))
	var error: Variant = result.get("fehler")
	var entry := {
		"zeit": Time.get_datetime_string_from_system(true),
		"modus": mission.mode,
		"typ": mission.type,
		"code": code,
		"seed": current_seed,
		"bestanden": passed,
		"faelle": case_flags,
		"zaehler": tests.get("zaehler", {}),
		"hinweise": hints_revealed(),
		"schritte": int(result.get("schritte", 0)),
		"fehler": error.get("schluessel") if error is Dictionary else null,
	}
	if mission.is_live() and Game.week_seed > 0:
		entry["wochen_seed"] = Game.week_seed
	return entry


# ----------------------------------------------------------------- Hinweise
## Prüft, ob die nächste Hinweisstufe verfügbar ist. "" = ja, sonst Grund.
func next_hint_block_reason() -> String:
	return Scoring.hint_block_reason(Content.rules, mission.mode, hints_revealed() + 1, hints_revealed(),
		attempts(), mission.hints.size())


## Kostet der nächste Hinweis die (noch vorhandene) Eigenständigkeit?
func next_hint_costs_independence() -> bool:
	if bool(progress["loesung_gesehen"]):
		return false
	return Scoring.hint_costs_independence(Content.rules, mission.mode, hints_revealed() + 1)


func reveal_next_hint() -> Dictionary:
	var reason := next_hint_block_reason()
	if not reason.is_empty():
		return {"ok": false, "grund": reason}
	var stage := hints_revealed() + 1
	var costs := next_hint_costs_independence()
	progress["hinweise"] = stage
	if stage == mission.hints.size():
		progress["loesung_gesehen"] = true
	Game.save_game()
	var text := mission.hints[stage - 1]
	hint_revealed.emit(stage, text, costs)
	return {"ok": true, "stufe": stage, "text": text, "kostet_eigenstaendigkeit": costs}


func revealed_hint_texts() -> PackedStringArray:
	return mission.hints.slice(0, hints_revealed())


# --------------------------------------------------------------- Vorhersage
## Führt den Code der Vorhersage aus und vergleicht mit der Antwort.
## option_index >= 0 bei Auswahl, sonst Freitext answer.
func evaluate_prediction(answer: String, option_index: int = -1) -> Dictionary:
	var block := mission.prediction
	var code := str(block.get("code", mission.start_code))
	running = true
	run_started.emit()
	current_seed = new_seed()
	var request := mission.build_request(code, current_seed, Content.test_texts)
	request.erase("tests")
	var result: Dictionary = await Python.run(request, hard_limit_ms())
	running = false
	last_result = result
	var target := str(block.get("ziel", "ausgabe"))
	var actual := Prediction.actual_value(target, result)
	var snapshot_type := ""
	if target.begins_with("variable:"):
		var vars: Dictionary = result.get("variablen", {})
		snapshot_type = str(vars.get(target.substr(9), {}).get("t", ""))
	var correct := Prediction.matches(answer, actual, snapshot_type)
	var feedback := ""
	var options: Array = block.get("optionen", [])
	if option_index >= 0 and option_index < options.size():
		var opt: Variant = options[option_index]
		if opt is Dictionary:
			feedback = str(opt.get("rueckmeldung", ""))
	var divergent := 0
	if not correct:
		divergent = Prediction.first_divergent_step(target, answer, result.get("spur", []))
	var list: Array = progress["vorhersagen"]
	list.append({"antwort": answer, "richtig": correct, "zeit": Time.get_datetime_string_from_system(true)})
	progress["versuche"] = attempts() + 1
	var outcome := {
		"ergebnis": result,
		"richtig": correct,
		"tatsaechlich": actual,
		"antwort": answer,
		"rueckmeldung": feedback,
		"abweichung_schritt": divergent,
		"geloest": true,
	}
	var error: Variant = result.get("fehler")
	if error is Dictionary:
		outcome["erklaerung"] = ErrorExplainer.explain(error, Content.error_texts)
	if correct:
		Game.award_badge("erste_vorhersage")
		if Game.prediction_stats()["richtig"] >= 5:
			Game.award_badge("vorhersage_profi")
	# Eine falsche Vorhersage gilt als abgeglichen (die Mission ist erledigt,
	# der Abgleich ist das Lernziel), aber nicht als eigenständig gelöst.
	Game.mark_solved(mission, correct)
	last_outcome = outcome
	run_finished.emit(outcome)
	solved.emit(outcome)
	return outcome


# ------------------------------------------------------------ Zeile anklicken
func check_lines(lines: Array[int]) -> Dictionary:
	var expected: Array = mission.click_line.get("richtige_zeilen", [])
	var wanted := {}
	for l: Variant in expected:
		wanted[int(l)] = true
	var missing: Array[int] = []
	var wrong: Array[int] = []
	for l: int in wanted:
		if not lines.has(l):
			missing.append(l)
	for l in lines:
		if not wanted.has(l):
			wrong.append(l)
	var correct := missing.is_empty() and wrong.is_empty()
	progress["versuche"] = attempts() + 1
	var outcome := {"richtig": correct, "fehlend": missing, "falsch": wrong, "geloest": correct,
		"versuch": attempts()}
	if correct:
		Game.mark_solved(mission)
		solved.emit(outcome)
	else:
		Game.save_game()
	last_outcome = outcome
	return outcome


# ----------------------------------------------------------------- Parsons
## blocks: [{"text": String, "einrueckung": int}] in der gewählten Reihenfolge
static func parsons_code(blocks: Array) -> String:
	var lines := PackedStringArray()
	for b: Dictionary in blocks:
		lines.append("    ".repeat(int(b.get("einrueckung", 0))) + str(b.get("text", "")).strip_edges())
	return "\n".join(lines) + "\n"
