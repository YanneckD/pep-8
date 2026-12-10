class_name JsonUtil
extends RefCounted
## JSON-Hilfen für Daten aus Dateien, die Nutzerinnen und Nutzer laden
## (Spielstand, Schlüsseldatei, Abgabe).


## Wie JSON.parse_string, schreibt aber bei ungültigem Text keinen Fehler in
## die Konsole. Liefert null bei ungültigem JSON.
static func parse(text: String) -> Variant:
	var json := JSON.new()
	if json.parse(text) != OK:
		return null
	return json.data


## Kanonischer Text: Nach einer JSON-Rundreise sind alle Zahlen float. Damit
## Prüfsummen vor und nach dem Speichern gleich sind, wird vorher einmal
## umgewandelt und mit sortierten Schlüsseln ausgegeben.
static func canonical(value: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(value, "", true)), "", true)
