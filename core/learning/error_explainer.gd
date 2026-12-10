class_name ErrorExplainer
extends RefCounted
## Übersetzt das Fehler-Dictionary der Python-Laufzeit (python/pep8_runtime/
## fehler.py) in eine verständliche Erklärung. Die Texte stehen in
## content/<sprache>/fehler.json, z. B.:
##   "name_unbekannt_vorschlag": {
##       "titel": "Unbekannter Name",
##       "text": "Python kennt „{name}“ nicht. Meintest du „{vorschlag}“?",
##       "tipp": "Achte auf Groß- und Kleinschreibung." }


## Ergebnis: {titel, text, tipp, zeile, original, schluessel, art}
static func explain(error: Dictionary, texts: Dictionary) -> Dictionary:
	var key := str(error.get("schluessel", "unbekannt"))
	var entry: Dictionary = texts.get(key, texts.get("unbekannt", {}))
	var params: Dictionary = error.get("parameter", {}) if error.get("parameter") is Dictionary else {}
	var values := {}
	for p: String in params:
		var v: Variant = params[p]
		if v is Array:
			values[p] = ", ".join(PackedStringArray(v.map(func(x: Variant) -> String: return str(x))))
		else:
			values[p] = str(v)
	values["art"] = str(error.get("art", ""))
	values["meldung"] = str(error.get("meldung", ""))
	var line: Variant = error.get("zeile")
	values["zeile"] = str(int(line)) if line != null else "?"
	return {
		"schluessel": key,
		"art": str(error.get("art", "")),
		"titel": fill(str(entry.get("titel", key)), values),
		"text": fill(str(entry.get("text", str(error.get("meldung", "")))), values),
		"tipp": fill(str(entry.get("tipp", "")), values),
		"zeile": int(line) if line != null else 0,
		"original": str(error.get("original", "")),
	}


## Ersetzt {name}-Platzhalter. Unbekannte Platzhalter bleiben stehen.
static func fill(template: String, values: Dictionary) -> String:
	var result := template
	for k: String in values:
		result = result.replace("{%s}" % k, str(values[k]))
	return result
