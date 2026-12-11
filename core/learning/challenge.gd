class_name Challenge
extends RefCounted
## Herausforderungen unter Mitschülerinnen und Mitschülern (Balance-Prüfung,
## Format in docs/content_plan.md, vereinfacht):
##
## Datei (.pep8h):
##   {"format":"pep8-herausforderung","version":1,"payload":"<JSON-Text>","signatur":"<hex>"}
## Payload:
##   {autor, titel, beschreibung, funktion:"abwehr", parameter:["angriffe"],
##    faelle:"<JSON-Text: [{angriffe, erwartet, titel, erwartet_text}]>",
##    referenz_ok:true, sprache, spielversion, erstellt}
##
## Die erwarteten Rückgaben hat die Referenzlösung der Autorin oder des Autors
## beim Entwerfen berechnet (Python-Aktion "herausforderung_pruefen"). Die
## Referenz selbst steht nicht in der Datei. Die Fälle bleiben JSON-Text, damit
## Zahlen exakt ankommen (Godot liest jede JSON-Zahl als float).
## Abweichung vom Plan: kein Zufallsgenerator und kein eigener Prüfcode in der
## Datei; verglichen wird nur die Rückgabe. So enthält eine fremde Datei nur
## Daten, nie ausführbaren Code.

const FORMAT := "pep8-herausforderung"
const VERSION := 1
const FUNCTION := "abwehr"
const PARAMETER := "angriffe"
const MIN_CASES := 3
const MAX_CASES := 12
const MAX_FILE := 60000
const MAX_TITLE := 60
const MAX_TEXT := 600
## Freischaltung: ab Freigabestufe 5 (nach dem Live-Einsatz in Kapitel 5,
## wenn Funktionen mit return sicher sitzen)
const REQUIRED_CLEARANCE := 5


static func unlocked() -> bool:
	return Game.clearance >= REQUIRED_CLEARANCE


## Prüft einen Entwurf in der Python-Laufzeit. Antwort siehe herausforderung.py.
static func check_draft(reference: String, case_lines: PackedStringArray) -> Dictionary:
	var request := {
		"aktion": "herausforderung_pruefen",
		"code": reference,
		"faelle": Array(case_lines),
		"funktion": FUNCTION,
		"schrittlimit": 3000,
		"zeitlimit_s": 2.0,
	}
	return await Python.run(request)


static func build_payload(title: String, description: String, cases_json: String, author: String) -> Dictionary:
	return {
		"autor": author.substr(0, 40),
		"titel": title.strip_edges().substr(0, MAX_TITLE),
		"beschreibung": description.strip_edges().substr(0, MAX_TEXT),
		"funktion": FUNCTION,
		"parameter": [PARAMETER],
		"faelle": cases_json,
		"referenz_ok": true,
		"sprache": Content.language,
		"spielversion": Game.GAME_VERSION,
		"erstellt": Time.get_datetime_string_from_system(true),
	}


static func build_file(payload: Dictionary, secret: String) -> String:
	var payload_text := JSON.stringify(payload, "", true)
	return JSON.stringify({
		"format": FORMAT,
		"version": VERSION,
		"payload": payload_text,
		"signatur": ExportService.hmac_hex(secret, payload_text) if not secret.is_empty() else "",
	}, "\t")


static func file_name(title: String) -> String:
	var slug := ""
	var plain := title.to_lower().replace("ä", "ae").replace("ö", "oe").replace("ü", "ue").replace("ß", "ss")
	for c in plain:
		slug += c if (c >= "a" and c <= "z") or (c >= "0" and c <= "9") else "_"
	slug = slug.strip_edges().substr(0, 30)
	return "herausforderung_%s.pep8h" % (slug if not slug.replace("_", "").is_empty() else "ohne_titel")


## Liest eine Datei. Antwort: {ok, fehler, payload, signiert, id}
static func parse_file(text: String) -> Dictionary:
	if text.length() > MAX_FILE:
		return {"ok": false, "fehler": "zu_gross"}
	var data: Variant = JsonUtil.parse(text)
	if not data is Dictionary or data.get("format") != FORMAT:
		return {"ok": false, "fehler": "format"}
	if int(data.get("version", 0)) != VERSION:
		return {"ok": false, "fehler": "version"}
	var payload_text := str(data.get("payload", ""))
	var payload: Variant = JsonUtil.parse(payload_text)
	if not payload is Dictionary:
		return {"ok": false, "fehler": "format"}
	var checked := validate_payload(payload)
	if not checked.get("ok", false):
		return checked
	return {
		"ok": true,
		"fehler": "",
		"payload": checked["payload"],
		"signiert": not str(data.get("signatur", "")).is_empty(),
		"id": "hf_" + payload_text.sha256_text().substr(0, 10),
	}


## Prüft Inhalt und Umfang und gibt eine bereinigte Kopie zurück.
static func validate_payload(p: Dictionary) -> Dictionary:
	if str(p.get("funktion", "")) != FUNCTION:
		return {"ok": false, "fehler": "funktion"}
	var cases := cases_of(p)
	if cases.size() < MIN_CASES or cases.size() > MAX_CASES:
		return {"ok": false, "fehler": "faelle"}
	for c: Variant in cases:
		if not c is Dictionary or not (c as Dictionary).get("angriffe") is Array or not (c as Dictionary).has("erwartet"):
			return {"ok": false, "fehler": "faelle"}
	var title := str(p.get("titel", "")).strip_edges().substr(0, MAX_TITLE)
	if title.is_empty():
		return {"ok": false, "fehler": "titel"}
	return {"ok": true, "payload": {
		"autor": str(p.get("autor", "")).substr(0, 40),
		"titel": title,
		"beschreibung": str(p.get("beschreibung", "")).substr(0, MAX_TEXT),
		"funktion": FUNCTION,
		"parameter": [PARAMETER],
		"faelle": str(p.get("faelle", "")),
		"referenz_ok": bool(p.get("referenz_ok", false)),
		"sprache": str(p.get("sprache", "")),
		"spielversion": str(p.get("spielversion", "")),
		"erstellt": str(p.get("erstellt", "")),
	}}


## Die Fälle zur Anzeige (Zahlen als float, nur für Texte verwenden).
static func cases_of(payload: Dictionary) -> Array:
	var parsed: Variant = JsonUtil.parse(str(payload.get("faelle", "")))
	return parsed if parsed is Array else []


## Testdatei für die Python-Laufzeit. Die Fälle stehen als Text-Literal
## darin und werden mit json.loads gelesen, nie als Code ausgeführt.
static func test_source(payload: Dictionary) -> String:
	var lines := PackedStringArray([
		"# Herausforderung (automatisch erzeugt)",
		"import json",
		"FUNKTION = %s" % JSON.stringify(FUNCTION),
		"FAELLE = json.loads(%s)" % JSON.stringify(str(payload.get("faelle", "[]"))),
		"T_NONE = %s" % JSON.stringify(Ui.t("herausforderung.test_none", "Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?")),
		"T_FALSCH = %s" % JSON.stringify(Ui.t("herausforderung.test_falsch", "{aufruf} gibt {ist} zurück. Laut Herausforderung kommt {soll} heraus.")),
		"",
		"",
		"def _gleich(a, b):",
		"    if isinstance(a, tuple):",
		"        a = list(a)",
		"    if isinstance(b, float) or isinstance(a, float):",
		"        return isinstance(a, (int, float)) and not isinstance(a, bool) and ungefaehr(a, b, 1e-6)",
		"    if isinstance(a, list) and isinstance(b, list):",
		"        return len(a) == len(b) and all(_gleich(x, y) for x, y in zip(a, b))",
		"    if isinstance(a, dict) and isinstance(b, dict):",
		"        return a.keys() == b.keys() and all(_gleich(a[k], b[k]) for k in a)",
		"    return type(a) is type(b) and a == b",
		"",
		"",
		"def faelle(zufall):",
		"    return [fall(\"beispiel\" if i == 0 else \"rand\", aufruf=ruft(FUNKTION, f[\"angriffe\"]),",
		"                 titel=f[\"titel\"], erwartet=f[\"erwartet\"]) for i, f in enumerate(FAELLE)]",
		"",
		"",
		"def pruefe(fall, lauf):",
		"    aufruf = FUNKTION + \"(\" + repr(fall.argumente[0]) + \")\"",
		"    r = lauf.rueckgabe",
		"    if r is None:",
		"        return T_NONE.format(aufruf=aufruf)",
		"    if not _gleich(r, fall[\"erwartet\"]):",
		"        return T_FALSCH.format(aufruf=aufruf, ist=repr(r), soll=repr(fall[\"erwartet\"]))",
		"    return None",
		"",
	])
	return "\n".join(lines)


## Baut eine spielbare Schreib-Mission (Simulator, ohne Musterlösung).
static func to_mission(id: String, payload: Dictionary) -> Mission:
	var cases := cases_of(payload)
	var first: Dictionary = cases[0] if not cases.is_empty() and cases[0] is Dictionary else {}
	var author := str(payload.get("autor", ""))
	var task := str(payload.get("beschreibung", "")).strip_edges()
	task += ("\n\n" if not task.is_empty() else "") + Ui.tf("herausforderung.auftrag", {
		"autor": author if not author.is_empty() else "?",
		"n": cases.size(),
		"aufruf": "%s(%s)" % [FUNCTION, str(first.get("titel", "[]"))],
		"rueckgabe": str(first.get("erwartet_text", "")),
	}, "Herausforderung von {autor}. Die Station ruft abwehr(angriffe) mit {n} Angriffsfolgen auf.\nBeispiel: {aufruf} gibt {rueckgabe} zurück.")
	var m := Mission.from_dict({
		"id": id,
		"kapitel": 0,
		"titel": "◆ " + str(payload.get("titel", "")),
		"primm_phase": "make",
		"typ": Mission.TYPE_WRITE,
		"modus": Mission.MODE_SIMULATOR,
		"lernziel": Ui.t("herausforderung.lernziel", "Eine Regel aus Beispielen erschließen und als Funktion umsetzen"),
		"auftrag": task,
		"startcode": "def %s(%s):\n    pass\n" % [FUNCTION, PARAMETER],
		"musterloesung": "",
		"tests": "herausforderung",
		"station_ruft": {
			"signatur": "%s(%s)" % [FUNCTION, PARAMETER],
			"beschreibung": Ui.t("herausforderung.station", "Die Station prüft die Rückgabe mit den Fällen aus der Herausforderung."),
		},
		"bausteine": ["def abwehr(angriffe):", "for angriff in angriffe:", "return"],
		"hinweise": [],
		"visualisierung": {"variablen": true},
	}, "", 0)
	m.is_challenge = true
	m.test_source = test_source(payload)
	return m
