extends GutTest
## Spielstand mit Prüfsumme (core/save/save_service.gd).

const PFAD := "user://test_spielstand.json"


func after_all() -> void:
	if FileAccess.file_exists(PFAD):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PFAD))


func _daten() -> Dictionary:
	return {"profil": {"rufname": "Nova"}, "missionen": {"k01": {"versuche": 3, "punkte": 80, "sterne": 2}}, "liste": [1, 2.5, "x"]}


func test_einpacken_und_auspacken() -> void:
	var r := SaveService.unwrap_data(SaveService.wrap_data(_daten()))
	assert_true(r["ok"])
	assert_true(r["gueltig"], "Prüfsumme muss nach JSON-Rundreise stimmen")
	assert_eq(r["daten"]["profil"]["rufname"], "Nova")


func test_veraenderung_wird_erkannt() -> void:
	var text := SaveService.wrap_data(_daten()).replace("\"punkte\": 80", "\"punkte\": 100")
	var r := SaveService.unwrap_data(text)
	assert_true(r["ok"])
	assert_false(r["gueltig"])


func test_kein_spielstand() -> void:
	assert_false(SaveService.unwrap_data("Hallo")["ok"])
	assert_false(SaveService.unwrap_data("{\"format\": \"anders\"}")["ok"])


func test_datei_speichern_und_laden() -> void:
	assert_true(SaveService.save(_daten(), PFAD))
	var r := SaveService.load_file(PFAD)
	assert_true(r["ok"])
	assert_true(r["gueltig"])
	# Zweimal speichern/laden bleibt gültig (Zahlen werden nach dem Laden zu float)
	assert_true(SaveService.save(r["daten"], PFAD))
	assert_true(SaveService.load_file(PFAD)["gueltig"])


## QA-Befund S-06: Ein beschädigter Spielstand wird gesichert, bevor er überschrieben werden kann.
func test_beschaedigte_datei_wird_gesichert() -> void:
	var f := FileAccess.open(PFAD, FileAccess.WRITE)
	f.store_string("{\"format\": \"pep8-spielstand\", \"daten\": {kaputt")
	f.close()
	var r := SaveService.load_file(PFAD)
	assert_false(r["ok"])
	assert_true(r.has("sicherung"))
	assert_true(FileAccess.file_exists(r["sicherung"]))
	assert_true(FileAccess.get_file_as_string(r["sicherung"]).contains("kaputt"))
	DirAccess.remove_absolute(r["sicherung"])
