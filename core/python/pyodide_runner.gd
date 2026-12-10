class_name PyodideRunner
extends PythonRunner
## Python im Browser: Godot -> JavaScriptBridge -> window.PEP8 (pep8_bridge.js)
## -> Web Worker (py_worker.mjs) -> Pyodide -> zurück über einen Callback.

var _pep8: JavaScriptObject
# Die Callback-Objekte müssen referenziert bleiben, sonst räumt Godot sie ab.
var _result_callback: JavaScriptObject
var _status_callback: JavaScriptObject
var info: Dictionary = {}


func start() -> void:
	_pep8 = JavaScriptBridge.get_interface("PEP8")
	if _pep8 == null:
		_set_status("fehler", "pep8_bridge.js fehlt in der HTML-Vorlage")
		return
	_result_callback = JavaScriptBridge.create_callback(_on_js_result)
	_status_callback = JavaScriptBridge.create_callback(_on_js_status)
	_pep8.setHandler(_result_callback)
	_pep8.onStatus(_status_callback)
	_pep8.start()


func run(request: Dictionary, hard_limit_ms: int = DEFAULT_HARD_LIMIT_MS) -> Dictionary:
	if _pep8 == null:
		return {"interner_fehler": "Python-Laufzeit nicht verfügbar"}
	var id: int = int(_pep8.run(JSON.stringify(request), hard_limit_ms))
	return await _await_result(id)


func describe() -> String:
	if _pep8 != null and _pep8.info != null:
		return "Pyodide %s (Python %s)" % [str(_pep8.info.pyodide), str(_pep8.info.python)]
	return "Pyodide"


func restarts() -> int:
	return int(_pep8.neustarts) if _pep8 != null else 0


func _on_js_result(args: Array) -> void:
	var id := int(args[0])
	var result := PythonRunner._parse_result(str(args[1]))
	result_ready.emit(id, result)


func _on_js_status(args: Array) -> void:
	_set_status(str(args[0]), str(args[1]))
