extends Node
## Kompiliert alle GDScript-Dateien des Projekts und meldet Fehler.
##   godot --headless --path . res://tests/check_scripts.tscn

func _ready() -> void:
	var failed := 0
	var count := 0
	for path in _collect("res://"):
		count += 1
		var script: Variant = load(path)
		if script == null or not (script is GDScript) or not (script as GDScript).can_instantiate():
			failed += 1
			printerr("FEHLER: ", path)
	print("Skripte geprüft: %d, fehlerhaft: %d" % [count, failed])
	get_tree().quit(1 if failed > 0 else 0)


func _collect(dir_path: String) -> PackedStringArray:
	var result := PackedStringArray()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return result
	for sub in dir.get_directories():
		if sub.begins_with(".") or sub in ["addons", "node_modules", "build", "test-results"]:
			continue
		result.append_array(_collect(dir_path.path_join(sub)))
	for f in dir.get_files():
		if f.ends_with(".gd"):
			result.append(dir_path.path_join(f))
	return result
