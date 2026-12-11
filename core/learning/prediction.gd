class_name Prediction
extends RefCounted
## Vorhersagen (PRIMM „predict“): Antwort mit dem echten Ergebnis vergleichen
## und den ersten Schritt finden, an dem die Ausführung von der Vorhersage
## abweicht.
##
## Ziel der Vorhersage (Feld "ziel" im Block "vorhersage"):
##   "variable:<name>"  Wert der Variablen am Ende
##   "ausgabe"          gesamte Ausgabe
##   "fehler"           Fehlerart (z. B. ValueError) oder "kein Fehler"

const KEIN_FEHLER := "kein Fehler"


## Liefert den tatsächlichen Wert als Text (wie Python ihn anzeigt).
static func actual_value(target: String, result: Dictionary) -> String:
	if target.begins_with("variable:"):
		var var_name := target.substr(9)
		var vars: Dictionary = result.get("variablen", {})
		if vars.has(var_name):
			return display(vars[var_name])
		return ""
	if target == "ausgabe":
		return str(result.get("ausgabe", "")).strip_edges()
	if target == "fehler":
		var error: Variant = result.get("fehler")
		return str(error.get("art", "")) if error is Dictionary else KEIN_FEHLER
	return ""


## Anzeige eines Schnappschusses: Text ohne Anführungszeichen, sonst repr.
static func display(snapshot: Dictionary) -> String:
	if snapshot.get("t") == "str":
		return str(snapshot.get("v", ""))
	return str(snapshot.get("r", ""))


## Vergleicht eine Antwort mit dem tatsächlichen Wert (tolerant bei Leerzeichen,
## Anführungszeichen und Zahlenformat 2.0 / 2,0 / 2).
static func matches(answer: String, actual: String, snapshot_type: String = "") -> bool:
	var a := _normalize(answer)
	var b := _normalize(actual)
	if a == b:
		return true
	if snapshot_type == "str":
		return false
	var a_num := a.replace(",", ".")
	var b_num := b.replace(",", ".")
	if a_num.is_valid_float() and b_num.is_valid_float():
		return is_equal_approx(a_num.to_float(), b_num.to_float())
	# Listen: Leerzeichen und Art der Anführungszeichen egal, [1,2] = [1, 2]
	# (QA-Befund G-04). Groß-/Kleinschreibung bleibt streng (True ≠ true).
	if a.begins_with("[") and b.begins_with("["):
		return _compact(a) == _compact(b)
	return false


static func _compact(text: String) -> String:
	var r := RegEx.create_from_string("\\s*([,\\[\\]])\\s*")
	return r.sub(text.replace("\"", "'"), "$1", true)


static func _normalize(text: String) -> String:
	var t := text.strip_edges()
	if t.length() >= 2 and ((t.begins_with("\"") and t.ends_with("\"")) or (t.begins_with("'") and t.ends_with("'"))):
		t = t.substr(1, t.length() - 2)
	var lines := PackedStringArray()
	for line in t.split("\n"):
		lines.append(line.strip_edges())
	return "\n".join(lines)


## Index des Schritts, an dem die Ausführung von der Vorhersage abweicht.
## Idee: Wenn die vorhergesagte Zahl irgendwann der Wert der Variablen war,
## hat die Person danach eine Zeile übersehen -> Schritt, an dem sich der
## Wert von der Vorhersage weg verändert. Sonst: erste Zuweisung.
static func first_divergent_step(target: String, answer: String, trace: Array) -> int:
	if not target.begins_with("variable:"):
		return 0
	var var_name := target.substr(9)
	var first_assigned := -1
	var was_predicted := false
	for i in trace.size():
		var step: Dictionary = trace[i]
		var frames: Array = step.get("st", [])
		if frames.is_empty():
			continue
		var vars: Dictionary = frames[0].get("v", {})
		if not vars.has(var_name):
			continue
		if first_assigned < 0:
			first_assigned = maxi(i - 1, 0)
		var value := display(vars[var_name])
		var same := matches(answer, value, str(vars[var_name].get("t", "")))
		if was_predicted and not same:
			return maxi(i - 1, 0)
		was_predicted = same
	return maxi(first_assigned, 0)
