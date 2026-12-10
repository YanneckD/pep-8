class_name PythonRunner
extends RefCounted
## Schnittstelle zur Python-Ausführung.
##
## Implementierungen:
##  - [PyodideRunner]: Web (Produktion), Python läuft im Web Worker.
##  - [LocalPythonRunner]: Desktop (nur Entwicklung), ruft lokales Python auf.
## Beide verwenden dieselbe Laufzeitumgebung aus res://python/pep8_runtime.
##
## Verwendung:
##     var ergebnis: Dictionary = await runner.run(anfrage)
## Das Anfrage- und Ergebnisformat ist in python/pep8_runtime/__init__.py beschrieben.

## Status der Laufzeit: "aus", "laedt", "bereit", "neustart", "fehler".
signal status_changed(status: String, text: String)
## Intern: ein Ergebnis ist eingetroffen.
signal result_ready(id: int, result: Dictionary)

## Hartes Zeitlimit in Millisekunden (Worker wird danach beendet).
const DEFAULT_HARD_LIMIT_MS := 10000

var status: String = "aus"
var status_text: String = ""


## Startet die Laufzeit (lädt Pyodide bzw. prüft lokales Python).
func start() -> void:
	pass


func is_ready() -> bool:
	return status == "bereit"


## Führt eine Anfrage aus und liefert das Ergebnis-Dictionary.
## Muss mit await aufgerufen werden.
func run(_request: Dictionary, _hard_limit_ms: int = DEFAULT_HARD_LIMIT_MS) -> Dictionary:
	push_error("PythonRunner.run() nicht implementiert")
	return {"interner_fehler": "nicht implementiert"}


## Kurze Beschreibung der Laufzeit (für Diagnose).
func describe() -> String:
	return "PythonRunner"


func _set_status(new_status: String, text: String) -> void:
	status = new_status
	status_text = text
	status_changed.emit(new_status, text)


## Wartet auf das Ergebnis mit der passenden id.
func _await_result(id: int) -> Dictionary:
	while true:
		var args: Array = await result_ready
		if int(args[0]) == id:
			return args[1]
	return {}


static func _parse_result(text: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	return {"interner_fehler": "Ungültige Antwort der Python-Laufzeit", "roh": text.left(500)}
