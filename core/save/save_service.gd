class_name SaveService
extends RefCounted
## Lokales Speichern (user://, im Web automatisch IndexedDB).
## Der Spielstand trägt eine SHA-256-Prüfsumme, damit einfaches Bearbeiten
## der Datei auffällt. Das ist ausdrücklich KEIN Fälschungsschutz (Salz und
## Verfahren stehen im Quelltext), sondern nur eine Hürde; die echte
## Absicherung liegt beim erneuten Ausführen durch das Lehrkraft-Werkzeug.

const FILE_PATH := "user://spielstand.json"
const FORMAT := "pep8-spielstand"
const VERSION := 1
const SALT := "PEP-8/Spielstand/v1"


static func checksum(data: Dictionary) -> String:
	var text := SALT + JsonUtil.canonical(data)
	return text.sha256_text()


static func wrap_data(data: Dictionary) -> String:
	return JSON.stringify({
		"format": FORMAT,
		"version": VERSION,
		"daten": data,
		"pruefsumme": checksum(data),
	}, "\t", true)


## Liefert {ok, daten, gueltig, fehler}. gueltig=false bei falscher Prüfsumme.
static func unwrap_data(text: String) -> Dictionary:
	var parsed: Variant = JsonUtil.parse(text)
	if not parsed is Dictionary or parsed.get("format") != FORMAT:
		return {"ok": false, "fehler": "kein_spielstand"}
	var data: Variant = parsed.get("daten")
	if not data is Dictionary:
		return {"ok": false, "fehler": "kein_spielstand"}
	var valid: bool = str(parsed.get("pruefsumme", "")) == checksum(data)
	return {"ok": true, "daten": data, "gueltig": valid}


static func save(data: Dictionary, path: String = FILE_PATH) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Spielstand konnte nicht gespeichert werden: %d" % FileAccess.get_open_error())
		return false
	file.store_string(wrap_data(data))
	file.close()
	return true


static func load_file(path: String = FILE_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "fehler": "keine_datei"}
	var text := FileAccess.get_file_as_string(path)
	var result := unwrap_data(text)
	if not result.get("ok", false):
		# Beschädigte Datei sichern, bevor das nächste Speichern sie überschreibt
		# (QA-Befund S-06). So lässt sich der Stand noch von Hand retten.
		var copy_path := path.get_basename() + "_beschaedigt_%d.json" % int(Time.get_unix_time_from_system())
		var copy := FileAccess.open(copy_path, FileAccess.WRITE)
		if copy != null:
			copy.store_string(text)
			copy.close()
		push_warning("Spielstand beschädigt, gesichert unter " + copy_path)
		result["sicherung"] = copy_path
	return result
