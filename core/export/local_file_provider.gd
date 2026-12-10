class_name LocalFileProvider
extends SyncProvider
## Abgabe als Datei: im Browser als Download, am Desktop in user://exporte/.


func submit(file_name: String, content: String) -> Dictionary:
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(content.to_utf8_buffer(), file_name, "application/json")
		return {"ok": true, "meldung": "download", "ort": file_name}
	var dir := "user://exporte"
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir.path_join(file_name)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "meldung": "schreibfehler", "ort": path}
	file.store_string(content)
	file.close()
	return {"ok": true, "meldung": "gespeichert", "ort": ProjectSettings.globalize_path(path)}


func describe() -> String:
	return "Datei"
