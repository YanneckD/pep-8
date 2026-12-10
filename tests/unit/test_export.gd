extends GutTest
## Signierte Abgabe (core/export/export_service.gd).


func test_hmac_rfc4231_testfall_2() -> void:
	# RFC 4231, Test Case 2 (HMAC-SHA256)
	assert_eq(ExportService.hmac_hex("Jefe", "what do ya want for nothing?"),
		"5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843")


func test_signieren_und_pruefen() -> void:
	var payload := {"schueler_id": "NOVA", "klasse": "9B", "missionen": [{"mission": "k01", "punkte": 80}], "text": "Grüße ✓"}
	var datei := ExportService.build_file(payload, "ABCDEFGHJKLMNPQR")
	assert_true(ExportService.verify_file(datei, "ABCDEFGHJKLMNPQR"))
	assert_false(ExportService.verify_file(datei, "ABCDEFGHJKLMNPQS"))


func test_manipulation_wird_erkannt() -> void:
	var datei := ExportService.build_file({"schueler_id": "NOVA", "punkte": 80}, "GEHEIM")
	var daten: Dictionary = JSON.parse_string(datei)
	daten["payload"] = str(daten["payload"]).replace("80", "100")
	assert_false(ExportService.verify_file(JSON.stringify(daten), "GEHEIM"))


func test_ohne_schluessel_unsigniert() -> void:
	var daten: Dictionary = JSON.parse_string(ExportService.build_file({"a": 1}, ""))
	assert_eq(daten["signatur"], "")
	assert_eq(daten["format"], "pep8-export")


func test_dateiname() -> void:
	var name := ExportService.file_name("NOVA", "9B")
	assert_string_starts_with(name, "pep8_9b_nova_")
	assert_string_ends_with(name, ".pep8")
	assert_string_starts_with(ExportService.file_name("", ""), "pep8_ohne_klasse_freies_spiel_")
