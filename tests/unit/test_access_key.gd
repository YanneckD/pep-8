extends GutTest
## Zugangsschlüssel (core/save/access_key.gd).


func test_bauen_und_lesen() -> void:
	var code := AccessKey.build("9b", "nova", "ABCDEFGHJKLMNPQR")
	assert_string_starts_with(code, "9B-NOVA-ABCD-EFGH-JKLM-NPQR-")
	var r := AccessKey.parse(code)
	assert_true(r["ok"])
	assert_eq(r["klasse"], "9B")
	assert_eq(r["pseudonym"], "NOVA")
	assert_eq(r["geheimnis"], "ABCDEFGHJKLMNPQR")


func test_pruefzeichen_wie_im_lehrkraft_werkzeug() -> void:
	# Gleiche Berechnung wie teacher/web/schluessel.js und tests/e2e/spiel.spec.mjs
	var payload := "9B-NOVA-ABCDEFGHJKLMNPQR"
	var total := 0
	for i in payload.length():
		total += (i + 1) * payload.unicode_at(i)
	assert_eq(AccessKey.check_char(payload), AccessKey.ALPHABET[total % 31])


func test_kleinschreibung_und_leerzeichen() -> void:
	var code := AccessKey.build("9B", "NOVA", "ABCDEFGHJKLMNPQR")
	assert_true(AccessKey.parse("  " + code.to_lower() + " ")["ok"])


func test_tippfehler_wird_erkannt() -> void:
	var code := AccessKey.build("9B", "NOVA", "ABCDEFGHJKLMNPQR")
	var falsch := code.replace("EFGH", "EFGJ")
	assert_eq(AccessKey.parse(falsch)["fehler"], "pruefzeichen")


func test_verwechselbare_zeichen_verboten() -> void:
	var code := AccessKey.build("9B", "NOVA", "ABCDEFGHJKLMNPQR").replace("ABCD", "AB0D")
	assert_eq(AccessKey.parse(code)["fehler"], "zeichen")


func test_falsches_format() -> void:
	assert_eq(AccessKey.parse("9B-NOVA-ABCD")["fehler"], "format")
	assert_eq(AccessKey.parse("")["fehler"], "format")


func test_schluesseldatei() -> void:
	var datei := JSON.stringify({"format": "pep8-schluessel", "klasse": "9B", "pseudonym": "NOVA", "geheimnis": "ABCDEFGHJKLMNPQR"})
	var r := AccessKey.parse(datei)
	assert_true(r["ok"])
	assert_eq(r["pseudonym"], "NOVA")
	assert_eq(AccessKey.parse("{\"format\": \"anders\"}")["fehler"], "datei_ungueltig")


func test_geheimnis_zufaellig_und_gueltig() -> void:
	var a := AccessKey.generate_secret()
	var b := AccessKey.generate_secret()
	assert_eq(a.length(), 16)
	assert_ne(a, b)
	for c in a:
		assert_true(AccessKey.ALPHABET.contains(c))
