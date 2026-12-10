class_name LocalPythonRunner
extends PythonRunner
## Nur für die Entwicklung am Desktop: ruft ein lokales Python mit
## res://python/pep8_cli.py auf. So lassen sich Inhalte ohne Browser testen.
##
## Python wird gesucht über (in dieser Reihenfolge):
##  1. Umgebungsvariable PEP8_PYTHON
##  2. Projekteinstellung pep8/python_executable
##  3. "py -3", "python3", "python" im PATH
##  4. %LOCALAPPDATA%/Programs/Python/Python3*/python.exe (Windows)

var _python: String = ""
var _python_args: PackedStringArray = []
var _next_id: int = 1
var _threads: Dictionary = {}


func start() -> void:
	_set_status("laedt", "Lokales Python wird gesucht …")
	if _find_python():
		_set_status("bereit", "Lokales Python: " + _python)
	else:
		_set_status("fehler", "Kein lokales Python gefunden. PEP8_PYTHON setzen.")


func describe() -> String:
	return "Lokales Python (%s)" % _python


func run(request: Dictionary, hard_limit_ms: int = DEFAULT_HARD_LIMIT_MS) -> Dictionary:
	if _python.is_empty():
		return {"interner_fehler": "Kein lokales Python gefunden"}
	var id := _next_id
	_next_id += 1
	var req := request.duplicate()
	req["id"] = id
	var path := OS.get_user_data_dir().path_join("pep8_anfrage_%d.json" % id)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(req))
	file.close()
	var args := _python_args.duplicate()
	args.append(ProjectSettings.globalize_path("res://python/pep8_cli.py"))
	args.append(path)
	args.append(str(hard_limit_ms / 1000.0))
	var thread := Thread.new()
	_threads[id] = thread
	thread.start(_execute.bind(id, args, path))
	var result: Dictionary = await _await_result(id)
	thread.wait_to_finish()
	_threads.erase(id)
	return result


func _execute(id: int, args: PackedStringArray, path: String) -> void:
	var output: Array = []
	var exit_code := OS.execute(_python, args, output, true)
	DirAccess.remove_absolute(path)
	var text := "".join(PackedStringArray(output)) if output.size() > 0 else ""
	var result: Dictionary
	if exit_code != 0:
		result = {"interner_fehler": "Python beendet mit Code %d" % exit_code, "details": text.left(2000)}
	else:
		result = PythonRunner._parse_result(text)
	_deliver.call_deferred(id, result)


func _deliver(id: int, result: Dictionary) -> void:
	result_ready.emit(id, result)


func _find_python() -> bool:
	var candidates: Array = []
	var env := OS.get_environment("PEP8_PYTHON")
	if not env.is_empty():
		candidates.append([env, []])
	var setting: String = ProjectSettings.get_setting("pep8/python_executable", "")
	if not setting.is_empty():
		candidates.append([setting, []])
	if OS.get_name() == "Windows":
		var base := OS.get_environment("LOCALAPPDATA").path_join("Programs/Python")
		var dir := DirAccess.open(base)
		if dir != null:
			var names := dir.get_directories()
			names.reverse()
			for name in names:
				if name.begins_with("Python3"):
					candidates.append([base.path_join(name).path_join("python.exe"), []])
		candidates.append(["py", ["-3"]])
	candidates.append(["python3", []])
	candidates.append(["python", []])
	for candidate: Array in candidates:
		var exe: String = candidate[0]
		var pre: Array = candidate[1]
		var check_args := PackedStringArray(pre)
		check_args.append("-c")
		check_args.append("import sys; print(sys.version_info[0] * 100 + sys.version_info[1])")
		var out: Array = []
		if OS.execute(exe, check_args, out, true) == 0 and out.size() > 0:
			var version := str(out[0]).strip_edges().to_int()
			if version >= 310:
				_python = exe
				_python_args = PackedStringArray(pre)
				return true
	return false
