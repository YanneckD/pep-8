extends Node
## Autoload "Python": wählt die passende PythonRunner-Implementierung
## (Web: Pyodide, Desktop: lokales Python) und startet sie früh, damit
## Pyodide schon während Intro und Story lädt.

signal status_changed(status: String, text: String)

var runner: PythonRunner


func _ready() -> void:
	if OS.has_feature("web"):
		runner = PyodideRunner.new()
	else:
		runner = LocalPythonRunner.new()
	runner.status_changed.connect(_on_status_changed)
	runner.start()


func is_ready() -> bool:
	return runner != null and runner.is_ready()


func status() -> String:
	return runner.status if runner != null else "aus"


func status_text() -> String:
	return runner.status_text if runner != null else ""


## Führt eine Anfrage aus. Muss mit await aufgerufen werden.
func run(request: Dictionary, hard_limit_ms: int = PythonRunner.DEFAULT_HARD_LIMIT_MS) -> Dictionary:
	return await runner.run(request, hard_limit_ms)


func describe() -> String:
	return runner.describe() if runner != null else "-"


func _on_status_changed(new_status: String, text: String) -> void:
	status_changed.emit(new_status, text)
