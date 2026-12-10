class_name ExportService
extends RefCounted
## Signierte Exportdatei für die Lehrkraft (Abschnitt 6.9).
##
## Datei (.pep8):
##   {"format":"pep8-export","version":1,"payload":"<JSON-Text>","signatur":"<hex>"}
## Die Signatur ist HMAC-SHA256 über den Payload-Text (UTF-8, byte-genau) mit
## dem Geheimnis aus dem Zugangsschlüssel. Das Lehrkraft-Werkzeug prüft sie mit
## Python (hmac) – identische Bytes, daher keine Probleme durch JSON-Formatierung.
##
## Ehrlich: Ohne Server ist das kein vollständiger Fälschungsschutz. Wer das
## Geheimnis kennt, kann signieren. Die Signatur ordnet die Datei einer Person
## zu; erneutes Ausführen und Ähnlichkeitsprüfung sichern den Rest ab.

const FORMAT := "pep8-export"
const VERSION := 1


static func hmac_hex(secret: String, text: String) -> String:
	var ctx := HMACContext.new()
	ctx.start(HashingContext.HASH_SHA256, secret.to_utf8_buffer())
	ctx.update(text.to_utf8_buffer())
	return ctx.finish().hex_encode()


## payload: Dictionary mit allen Daten. secret leer -> unsigniert.
static func build_file(payload: Dictionary, secret: String) -> String:
	var payload_text := JSON.stringify(payload, "", true)
	var file := {
		"format": FORMAT,
		"version": VERSION,
		"payload": payload_text,
		"signatur": hmac_hex(secret, payload_text) if not secret.is_empty() else "",
	}
	return JSON.stringify(file, "\t")


static func verify_file(text: String, secret: String) -> bool:
	var data: Variant = JsonUtil.parse(text)
	if not data is Dictionary or data.get("format") != FORMAT:
		return false
	return str(data.get("signatur", "")) == hmac_hex(secret, str(data.get("payload", "")))


static func file_name(pseudonym: String, school_class: String) -> String:
	var date := Time.get_datetime_string_from_system(false, false).replace(":", "").replace("-", "").replace("T", "_")
	var who := pseudonym if not pseudonym.is_empty() else "freies_spiel"
	return "pep8_%s_%s_%s.pep8" % [school_class.to_lower() if not school_class.is_empty() else "ohne_klasse", who.to_lower(), date]
