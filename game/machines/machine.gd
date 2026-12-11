class_name Machine
extends Control
## Basis aller Maschinen in der Visualisierung.
##
## Das Missionsbild ruft:
##   configure(config)        einmal, mit dem Block "visualisierung" der Mission
##   reset()                  vor jedem neuen Lauf bzw. jeder neuen Welle
##   show_values(vars, anim)  bei jedem Spurschritt bzw. pro Welle; vars ist
##                            name -> Schnappschuss (Spur) oder roher Wert (anzeige).
##                            Der Schlüssel "rueckgabe" enthält den Wert, den die
##                            Station von der aufgerufenen Funktion zurückbekommt.
##   show_wave_result(ok, t)  Ergebnis einer Welle im Live-Einsatz
##   clear_status()           nach den Wellen


func configure(_config: Dictionary) -> void:
	pass


func reset() -> void:
	pass


func show_values(_vars: Dictionary, _animate: bool = true) -> void:
	pass


func show_wave_result(_ok: bool, _text: String) -> void:
	pass


func clear_status() -> void:
	pass


## Schnappschuss -> roher Wert (Zahl, Text, bool, Liste); rohe Werte bleiben.
static func raw(v: Variant) -> Variant:
	if v is Dictionary and (v as Dictionary).has("t"):
		var d: Dictionary = v
		match str(d.get("t", "")):
			"none":
				return null
			"list", "tuple":
				var out: Array = []
				for e: Variant in d.get("w", []):
					out.append(raw(e))
				return out
			_:
				return d.get("v", d.get("r"))
	return v


static func fmt(v: Variant) -> String:
	if v == null:
		return "None"
	if v is bool:
		return "True" if v else "False"
	if v is float:
		var f: float = v
		if is_equal_approx(f, roundf(f)) and absf(f) < 1e9:
			return str(int(roundf(f)))
		return "%.1f" % f
	return str(v)
