extends Node
## Autoload "E2E": Testschnittstelle für die Browser-Tests (Playwright).
## Nur aktiv mit URL-Parameter ?e2e=1. Ein Befehl:
##   window.pep8_test_cmd(JSON.stringify({cmd: "...", args: {...}}))
## Ergebnis: window.pep8_test_result (JSON-Text), solange läuft: window.pep8_test_busy

var main: Node
var last_export: String = ""
var last_challenge: String = ""
var _window: JavaScriptObject
var _cmd_cb: JavaScriptObject


func _ready() -> void:
	if not OS.has_feature("web") or Ui.param("e2e") != "1":
		return
	Game.persist = Ui.param("speichern", "1") == "1"
	_window = JavaScriptBridge.get_interface("window")
	_cmd_cb = JavaScriptBridge.create_callback(_on_cmd)
	_window.pep8_test_cmd = _cmd_cb
	_window.pep8_test_ready = true


func _on_cmd(args: Array) -> void:
	var data: Variant = JSON.parse_string(str(args[0]))
	_window.pep8_test_busy = true
	var result: Variant = null
	if data is Dictionary:
		result = await _dispatch(str(data.get("cmd", "")), data.get("args", {}) if data.get("args") is Dictionary else {})
	_window.pep8_test_result = JSON.stringify({"ok": true, "wert": result, "zustand": state()})
	_window.pep8_test_busy = false


func _dispatch(cmd: String, a: Dictionary) -> Variant:
	var screen: Control = main.current_screen() if main != null else null
	match cmd:
		"zustand":
			return state()
		"profil_frei":
			Game.set_free_name(str(a.get("name", "Test")))
			main.open_station()
		"schluessel":
			return Game.apply_key(str(a.get("code", "")))
		"station":
			main.open_station()
		"kapitel":
			main.open_chapter(Content.find_chapter(str(a.get("ordner", ""))))
			await get_tree().process_frame
			main.skip_story()
		"oeffne_mission":
			var m := Content.find_mission(str(a.get("id", "")))
			if m == null:
				return "unbekannte Mission"
			Game.story_seen[m.story_before] = true
			main.open_mission(m)
			await get_tree().process_frame
			await get_tree().process_frame
			screen = main.current_screen()
			if screen is MissionScreen:
				while (screen as MissionScreen).session == null or not (screen as MissionScreen).is_node_ready():
					await get_tree().process_frame
				await get_tree().create_timer(0.2).timeout
		"code":
			if screen is MissionScreen:
				(screen as MissionScreen).e2e_set_code(str(a.get("text", "")))
		"ausfuehren":
			if screen is MissionScreen:
				await (screen as MissionScreen).e2e_run(bool(a.get("schritte", false)))
		"probelauf":
			if screen is MissionScreen:
				await (screen as MissionScreen).e2e_probe()
		"vorhersage":
			if screen is MissionScreen:
				await (screen as MissionScreen).e2e_predict(str(a.get("antwort", "")))
		"zeilen":
			if screen is MissionScreen:
				(screen as MissionScreen).e2e_click_lines(a.get("zeilen", []))
		"parsons":
			if screen is MissionScreen:
				(screen as MissionScreen).e2e_parsons(a.get("bloecke", []))
		"hinweis":
			if screen is MissionScreen:
				return (screen as MissionScreen).e2e_hint()
		"lage":
			if screen is MissionScreen:
				(screen as MissionScreen).session.assessment = int(a.get("tipp", -1))
		"welle_ansehen":
			if screen is MissionScreen:
				await (screen as MissionScreen).e2e_view_case(int(a.get("index", 0)))
		"spur":
			if screen is MissionScreen:
				(screen as MissionScreen).player.go(int(a.get("index", 0)))
		"weiter":
			if screen is MissionScreen:
				(screen as MissionScreen).mission_finished.emit((screen as MissionScreen).mission.id)
				await get_tree().create_timer(0.3).timeout
				main.skip_story()
				await get_tree().create_timer(0.3).timeout
		"story_ueberspringen":
			main.skip_story()
		"export":
			var exp := Game.build_export()
			last_export = exp["text"]
			return exp["text"]
		"zuruecksetzen":
			Game.reset()
		"einstellungen":
			main.open_settings()
		"profil":
			main.open_profile()
		"freigabe":
			Game.clearance = int(a.get("stufe", 0))
		"editor_oeffnen":
			if screen is MissionScreen:
				(screen as MissionScreen).editor.open_mobile_editor()
		"herausforderungen":
			main.open_challenges()
		"herausforderung_entwerfen":
			if screen is ChallengeScreen:
				return await (screen as ChallengeScreen).e2e_draft(str(a.get("titel", "")), str(a.get("beschreibung", "")),
					str(a.get("referenz", "")), str(a.get("faelle", "")))
			return "kein Herausforderungsbildschirm"
		"herausforderung_laden":
			if screen is ChallengeScreen:
				return (screen as ChallengeScreen).import_text(str(a.get("text", "")))
			return Game.add_challenge(str(a.get("text", "")))
		"herausforderung_spielen":
			var hm := Game.challenge_mission(str(a.get("id", "")))
			if hm == null:
				return "unbekannte Herausforderung"
			main.open_mission(hm)
			await get_tree().process_frame
			await get_tree().process_frame
			screen = main.current_screen()
			if screen is MissionScreen:
				while (screen as MissionScreen).session == null or not (screen as MissionScreen).is_node_ready():
					await get_tree().process_frame
				await get_tree().create_timer(0.2).timeout
		"woche":
			Game.week_seed = int(a.get("seed", 0))
	return null


func state() -> Dictionary:
	var screen: Control = main.current_screen() if main != null else null
	var s := {
		"bildschirm": screen.get_script().get_global_name() if screen != null and screen.get_script() != null else "",
		"python": Python.status(),
		"inhalte": Content.is_loaded,
		"sprache": Content.language,
		"kapitel": Content.chapters.map(func(c: Chapter) -> String: return c.folder),
		"profil": Game.profile.duplicate(),
		"freigabe": Game.clearance,
		"abzeichen": Game.badges.keys(),
		"geloest": Game.missions.keys().filter(func(k: String) -> bool: return Game.is_solved(k)),
		"story_offen": main.is_story_open() if main != null else false,
		"layout_schmal": Ui.narrow,
	}
	if screen is MissionScreen:
		s["mission"] = (screen as MissionScreen).e2e_state()
	return s
