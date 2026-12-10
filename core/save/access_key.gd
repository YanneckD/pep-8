class_name AccessKey
extends RefCounted
## Persönlicher Zugangsschlüssel der Lehrkraft (Abschnitt 6.9).
##
## Format:  KLASSE-PSEUDONYM-XXXX-XXXX-XXXX-XXXX-P
##   KLASSE, PSEUDONYM: A–Z und 0–9 (Großbuchstaben)
##   XXXX…: 16 Zeichen Geheimnis (80 Bit) aus einem Alphabet ohne
##          verwechselbare Zeichen (kein I, O, 0, 1)
##   P:     Prüfzeichen gegen Tippfehler
## Dieselbe Berechnung steht im Lehrkraft-Werkzeug (teacher/web/schluessel.js).
## Alternativ als Datei: {"format":"pep8-schluessel","klasse":…,"pseudonym":…,"geheimnis":…}

const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const SECRET_LENGTH := 16
const CHECK_MODULUS := 31


static func normalize(code: String) -> String:
	var t := code.strip_edges().to_upper().replace(" ", "").replace("_", "-")
	t = t.replace("Ä", "AE").replace("Ö", "OE").replace("Ü", "UE").replace("ß", "SS")
	return t


static func check_char(payload: String) -> String:
	var total := 0
	for i in payload.length():
		total += (i + 1) * payload.unicode_at(i)
	# Primzahl-Modulus: Jede Änderung eines einzelnen Zeichens verändert das
	# Prüfzeichen (bei 32 würden z. B. Unterschiede von 2 an Position 16 nicht auffallen).
	return ALPHABET[total % CHECK_MODULUS]


## Liefert {ok, klasse, pseudonym, geheimnis} oder {ok: false, fehler}.
static func parse(input: String) -> Dictionary:
	var trimmed := input.strip_edges()
	if trimmed.begins_with("{"):
		var data: Variant = JsonUtil.parse(trimmed)
		if data is Dictionary and data.get("format") == "pep8-schluessel":
			return parse(build(str(data.get("klasse", "")), str(data.get("pseudonym", "")), str(data.get("geheimnis", ""))))
		return {"ok": false, "fehler": "datei_ungueltig"}
	var code := normalize(trimmed)
	var parts := code.split("-", false)
	if parts.size() != 7:
		return {"ok": false, "fehler": "format"}
	var school_class := parts[0]
	var pseudonym := parts[1]
	var secret := "".join(parts.slice(2, 6))
	if not _valid_name(school_class) or not _valid_name(pseudonym):
		return {"ok": false, "fehler": "format"}
	if secret.length() != SECRET_LENGTH:
		return {"ok": false, "fehler": "format"}
	for c in secret:
		if not ALPHABET.contains(c):
			return {"ok": false, "fehler": "zeichen"}
	var payload := "%s-%s-%s" % [school_class, pseudonym, secret]
	if parts[6] != check_char(payload):
		return {"ok": false, "fehler": "pruefzeichen"}
	return {"ok": true, "klasse": school_class, "pseudonym": pseudonym, "geheimnis": secret}


static func build(school_class: String, pseudonym: String, secret: String) -> String:
	var k := normalize(school_class)
	var p := normalize(pseudonym)
	var s := normalize(secret).replace("-", "")
	var payload := "%s-%s-%s" % [k, p, s]
	return "%s-%s-%s-%s-%s-%s-%s" % [k, p, s.substr(0, 4), s.substr(4, 4), s.substr(8, 4), s.substr(12, 4), check_char(payload)]


static func generate_secret() -> String:
	var crypto := Crypto.new()
	var bytes := crypto.generate_random_bytes(SECRET_LENGTH)
	var s := ""
	for b in bytes:
		s += ALPHABET[b % ALPHABET.length()]
	return s


static func _valid_name(text: String) -> bool:
	if text.is_empty() or text.length() > 16:
		return false
	for c in text:
		if not ("A" <= c and c <= "Z") and not ("0" <= c and c <= "9"):
			return false
	return true
