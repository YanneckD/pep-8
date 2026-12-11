extends Node
## Autoload "Game": Profil, Fortschritt, Abzeichen, Freigabestufe, Einstellungen.
## Speichert automatisch nach jeder Änderung (SaveService, mit Prüfsumme).

signal changed
signal badge_awarded(badge_id: String)
signal clearance_raised(level: int)

const GAME_VERSION := "0.1.0"
const MAX_SUBMISSIONS_PER_MISSION := 20

var profile: Dictionary = {}
var settings: Dictionary = {}
var missions: Dictionary = {}
var badges: Dictionary = {}
var clearance: int = 0
var story_seen: Dictionary = {}
## Werkzeugkasten: eigene, bestandene Funktionen {name: {code, mission, kapitel, zeit}}
var toolbox: Dictionary = {}
## Herausforderungen: geladene Dateien {id: {payload, signiert, geladen}};
## der Fortschritt steht wie bei Missionen in missions[id] (id beginnt mit "hf_").
var challenges: Dictionary = {}
## Entwurf einer eigenen Herausforderung {titel, beschreibung, referenz, faelle}
var challenge_draft: Dictionary = {}
var challenges_created: int = 0
var week_seed: int = 0
var tampered: bool = false
## Pfad der Sicherungskopie, falls der Spielstand beim Laden beschädigt war
## (leer = alles in Ordnung). Noch ohne Anzeige im Spiel (QA-Befund S-06).
var load_problem: String = ""
var created: String = ""
var _loading: bool = false
## Für Tests: Speichern abschalten
var persist: bool = true


func _ready() -> void:
	reset()
	load_game()


func reset() -> void:
	profile = {"pseudonym": "", "klasse": "", "geheimnis": "", "rufname": ""}
	settings = {"schrift": 1.0, "kontrast": false, "code_schrift": 18, "tempo": 1.0, "sprache": "", "story_aus": false, "ton": true}
	missions = {}
	badges = {}
	clearance = 0
	story_seen = {}
	toolbox = {}
	challenges = {}
	challenge_draft = {}
	challenges_created = 0
	week_seed = 0
	tampered = false
	created = Time.get_datetime_string_from_system(true)


# ------------------------------------------------------------- Profil
func has_key() -> bool:
	return not str(profile.get("geheimnis", "")).is_empty()


func display_name() -> String:
	var n := str(profile.get("pseudonym", ""))
	if n.is_empty():
		n = str(profile.get("rufname", ""))
	return n if not n.is_empty() else Ui.t("profil.anwaerter", "Anwärter·in")


## Zugangsschlüssel übernehmen. Liefert das Ergebnis von AccessKey.parse.
func apply_key(code: String) -> Dictionary:
	var parsed := AccessKey.parse(code)
	if parsed.get("ok", false):
		profile["pseudonym"] = parsed["pseudonym"]
		profile["klasse"] = parsed["klasse"]
		profile["geheimnis"] = parsed["geheimnis"]
		save_game()
	return parsed


func set_free_name(name_text: String) -> void:
	profile["rufname"] = name_text.strip_edges().left(20)
	save_game()


# ------------------------------------------------------------ Fortschritt
func progress(mission_id: String) -> Dictionary:
	if not missions.has(mission_id):
		missions[mission_id] = {
			"status": "neu",
			"versuche": 0,
			"fehlversuche": 0,
			"hinweise": 0,
			"loesung_gesehen": false,
			"eigenstaendig": false,
			"sterne": 0,
			"effizient": false,
			"lage_beurteilt": 0,
			"lage_getroffen": 0,
			"vorhersagen": [],
			"bester_schritte": 0,
			"letzter_code": "",
			"abgaben": [],
			"variante_offen": false,
		}
	return missions[mission_id]


func is_solved(mission_id: String) -> bool:
	return missions.has(mission_id) and missions[mission_id].get("status") == "geloest"


func record_submission(mission_id: String, entry: Dictionary) -> void:
	var p := progress(mission_id)
	var list: Array = p["abgaben"]
	list.append(entry)
	while list.size() > MAX_SUBMISSIONS_PER_MISSION:
		list.pop_front()
	save_game()


## own_work = false: gelöst, aber nicht aus eigener Kraft (z. B. falsche
## Vorhersage, die nur abgeglichen wurde). Dann gibt es kein
## Eigenständig-Abzeichen, die Mission zählt aber als erledigt.
func mark_solved(mission: Mission, own_work: bool = true) -> void:
	var p := progress(mission.id)
	if mission.is_challenge:
		# Herausforderungen: nur der Status, keine Abzeichen und keine Freigabe
		p["status"] = "geloest"
		save_game()
		return
	var first_time: bool = p["status"] != "geloest"
	p["status"] = "geloest"
	if own_work and Scoring.independent(Content.rules, mission.mode, int(p["hinweise"]), bool(p["loesung_gesehen"])):
		p["eigenstaendig"] = true
		award_badge("eigenstaendig_" + mission.id)
	if bool(p["loesung_gesehen"]) and not mission.variant_id.is_empty():
		p["variante_offen"] = true
	if first_time:
		_check_chapter_badges(mission)
	save_game()


func _check_chapter_badges(mission: Mission) -> void:
	var chapter := Content.chapter_of(mission)
	if chapter == null:
		return
	if chapter.exam_mission_id == mission.id and chapter.clearance_reward > clearance:
		clearance = chapter.clearance_reward
		award_badge("freigabe_%d" % clearance)
		clearance_raised.emit(clearance)
	var all_done := true
	for m in chapter.missions:
		if not m.optional and not is_solved(m.id):
			all_done = false
	if all_done:
		award_badge("modul_" + chapter.module_id)


func chapter_complete(chapter: Chapter) -> bool:
	if chapter.missions.is_empty():
		return false
	for m in chapter.missions:
		if not m.optional and not is_solved(m.id):
			return false
	return true


func chapter_unlocked(chapter: Chapter) -> bool:
	return not chapter.planned and clearance >= chapter.required_clearance


## Ist die Mission spielbar? (Vorgänger im Kapitel gelöst; Wiederholen geht immer.)
func mission_unlocked(chapter: Chapter, index: int) -> bool:
	if index <= 0:
		return true
	if Ui.param("alles_offen") == "1":
		return true
	return is_solved(chapter.missions[index - 1].id) or is_solved(chapter.missions[index].id)


## Abzeichen, die es je Mission einmal gibt und die gesammelt gezählt werden
## ("eigenstaendig_k01_m02" usw.).
const COLLECTED_BADGES := ["eigenstaendig", "effizient"]


## Eine bestandene eigene Funktion in den Werkzeugkasten legen.
func store_tool(mission: Mission, code: String) -> bool:
	var block := Mission.def_block(code, mission.tool_name)
	if block.is_empty():
		return false
	var is_new := not toolbox.has(mission.tool_name)
	toolbox[mission.tool_name] = {"code": block, "mission": mission.id, "kapitel": mission.chapter_number,
		"zeit": Time.get_datetime_string_from_system(true)}
	save_game()
	return is_new


## Lädt eine Herausforderungsdatei. Antwort wie Challenge.parse_file, plus "neu".
func add_challenge(text: String) -> Dictionary:
	var r := Challenge.parse_file(text)
	if not r.get("ok", false):
		return r
	r["neu"] = not challenges.has(r["id"])
	challenges[r["id"]] = {"payload": r["payload"], "signiert": r["signiert"],
		"geladen": Time.get_datetime_string_from_system(true)}
	save_game()
	return r


func remove_challenge(id: String) -> void:
	challenges.erase(id)
	missions.erase(id)
	save_game()


func challenge_mission(id: String) -> Mission:
	if not challenges.has(id):
		return null
	return Challenge.to_mission(id, challenges[id].get("payload", {}))


## Zutreffende Lagebeurteilungen über alle Live-Einsätze.
func assessment_hits() -> int:
	var n := 0
	for id: String in missions:
		n += int(missions[id].get("lage_getroffen", 0))
	return n


func collected_badge_count(base: String) -> int:
	var n := 0
	for id: String in badges:
		if id.begins_with(base + "_"):
			n += 1
	return n


func award_badge(badge_id: String) -> void:
	if badges.has(badge_id):
		return
	badges[badge_id] = Time.get_datetime_string_from_system(true)
	badge_awarded.emit(badge_id)
	save_game()


func prediction_stats() -> Dictionary:
	var total := 0
	var right := 0
	for id: String in missions:
		for p: Dictionary in missions[id].get("vorhersagen", []):
			total += 1
			if p.get("richtig", false):
				right += 1
	return {"gesamt": total, "richtig": right}


# ------------------------------------------------------------- Speichern
func to_dict() -> Dictionary:
	return {
		"spielversion": GAME_VERSION,
		"erstellt": created,
		"profil": profile,
		"einstellungen": settings,
		"missionen": missions,
		"abzeichen": badges,
		"freigabe": clearance,
		"story": story_seen,
		"werkzeugkasten": toolbox,
		"herausforderungen": challenges,
		"herausforderung_entwurf": challenge_draft,
		"herausforderungen_erstellt": challenges_created,
		"wochen_seed": week_seed,
		"manipuliert": tampered,
	}


func from_dict(data: Dictionary) -> void:
	reset()
	profile.merge(data.get("profil", {}), true)
	settings.merge(data.get("einstellungen", {}), true)
	missions = data.get("missionen", {})
	badges = data.get("abzeichen", {})
	clearance = int(data.get("freigabe", 0))
	story_seen = data.get("story", {})
	toolbox = data.get("werkzeugkasten", {})
	challenges = data.get("herausforderungen", {}) if data.get("herausforderungen") is Dictionary else {}
	challenge_draft = data.get("herausforderung_entwurf", {}) if data.get("herausforderung_entwurf") is Dictionary else {}
	challenges_created = int(data.get("herausforderungen_erstellt", 0))
	week_seed = int(data.get("wochen_seed", 0))
	tampered = bool(data.get("manipuliert", false))
	created = str(data.get("erstellt", created))


func save_game() -> void:
	changed.emit()
	if _loading or not persist:
		return
	SaveService.save(to_dict())


func load_game() -> void:
	_loading = true
	var result := SaveService.load_file()
	if result.get("ok", false):
		from_dict(result["daten"])
		if not result.get("gueltig", true):
			tampered = true
	load_problem = str(result.get("sicherung", ""))
	_loading = false
	changed.emit()


## Spielstand als Datei (Sicherung, weil Schulrechner oft zurückgesetzt werden).
func backup_text() -> String:
	return SaveService.wrap_data(to_dict())


func restore_backup(text: String) -> Dictionary:
	var result := SaveService.unwrap_data(text)
	if not result.get("ok", false):
		return result
	from_dict(result["daten"])
	if not result.get("gueltig", true):
		tampered = true
	save_game()
	return result


func reset_all() -> void:
	reset()
	save_game()


# --------------------------------------------------------------- Export
## Inhalt der Exportdatei (Abschnitt 6.9).
func export_payload() -> Dictionary:
	var entries: Array = []
	var challenges_solved := 0
	for mission_id: String in missions:
		var p: Dictionary = missions[mission_id]
		if mission_id.begins_with("hf_"):
			# Herausforderungen von Mitschülerinnen und Mitschülern: nur gezählt
			if p.get("status") == "geloest":
				challenges_solved += 1
			continue
		entries.append({
			"mission": mission_id,
			"status": p.get("status"),
			"versuche": p.get("versuche"),
			"fehlversuche": p.get("fehlversuche"),
			"hinweise": p.get("hinweise"),
			"loesung_gesehen": p.get("loesung_gesehen"),
			"eigenstaendig": p.get("eigenstaendig"),
			"sterne": p.get("sterne"),
			"effizient": p.get("effizient", false),
			"lage_beurteilt": p.get("lage_beurteilt", 0),
			"lage_getroffen": p.get("lage_getroffen", 0),
			"vorhersagen": p.get("vorhersagen"),
			"bester_schritte": p.get("bester_schritte"),
			"abgaben": p.get("abgaben"),
		})
	var runtime := ""
	if Python.runner is PyodideRunner:
		runtime = Python.describe()
	return {
		"schueler_id": profile.get("pseudonym", ""),
		"klasse": profile.get("klasse", ""),
		# Kein Rufname im Export: frei eingegebener Text könnte ein Klarname sein
		# (QA-Befund M-09, Konzept: „nur Pseudonyme“). Lokal bleibt er für die Anrede.
		"spielversion": GAME_VERSION,
		"laufzeit": runtime,
		"sprache": Content.language,
		"exportiert": Time.get_datetime_string_from_system(true),
		"freigabe": clearance,
		"abzeichen": badges.keys(),
		"wochen_seed": week_seed,
		"spielstand_manipuliert": tampered,
		"herausforderungen": {"erstellt": challenges_created, "geloest": challenges_solved},
		"missionen": entries,
	}


func build_export() -> Dictionary:
	var payload := export_payload()
	var text := ExportService.build_file(payload, str(profile.get("geheimnis", "")))
	return {"text": text, "name": ExportService.file_name(str(profile.get("pseudonym", "")), str(profile.get("klasse", ""))), "signiert": has_key()}
