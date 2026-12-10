extends GutTest
## CSV-Parser der UI-Texte, Fehlererklärungen und die echten Inhaltsdateien.

const Loader := preload("res://core/content/content_loader.gd")


func test_csv_einfach() -> void:
	var rows := Loader.parse_csv("schluessel,de\na,Hallo\nb,Welt\n")
	assert_eq(rows.size(), 3)
	assert_eq(rows[1], PackedStringArray(["a", "Hallo"]))


func test_csv_anfuehrungszeichen_und_kommas() -> void:
	var rows := Loader.parse_csv("k,de\r\nx,\"Hallo, Welt\"\r\ny,\"Sag \"\"Hi\"\"\"\r\n")
	assert_eq(rows[1][1], "Hallo, Welt")
	assert_eq(rows[2][1], "Sag \"Hi\"")


func test_fehlererklaerung_mit_platzhaltern() -> void:
	var texte := {
		"name_unbekannt_vorschlag": {"titel": "Unbekannter Name", "text": "Zeile {zeile}: „{name}“? Meintest du „{vorschlag}“?", "tipp": "t"},
		"unbekannt": {"titel": "Fehler: {art}", "text": "{meldung}", "tipp": ""},
	}
	var e := ErrorExplainer.explain({"schluessel": "name_unbekannt_vorschlag", "art": "NameError", "zeile": 3,
		"parameter": {"name": "energi", "vorschlag": "energie"}, "original": "NameError: …"}, texte)
	assert_eq(e["text"], "Zeile 3: „energi“? Meintest du „energie“?")
	assert_eq(e["zeile"], 3)
	var u := ErrorExplainer.explain({"schluessel": "gibt_es_nicht", "art": "XError", "meldung": "kaputt"}, texte)
	assert_eq(u["titel"], "Fehler: XError")
	assert_eq(u["text"], "kaputt")


func _json(pfad: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(pfad))


func test_alle_fehlerschluessel_haben_texte_in_allen_sprachen() -> void:
	var de: Dictionary = _json("res://content/de/fehler.json")
	var en: Dictionary = _json("res://content/en/fehler.json")
	for k: String in de:
		assert_true(en.has(k), "en/fehler.json fehlt " + k)
		if de[k] is Dictionary:
			for feld in ["titel", "text", "tipp"]:
				assert_true((de[k] as Dictionary).has(feld), "%s.%s" % [k, feld])


func test_missionen_ohne_offene_platzhalter() -> void:
	for sprache in ["de", "en"]:
		var info: Dictionary = _json("res://content/%s/sprache.json" % sprache)
		for ordner: String in info["kapitel"]:
			var kap: Dictionary = _json("res://content/%s/%s/kapitel.json" % [sprache, ordner])
			if kap.get("geplant", false):
				continue
			for id: String in kap["missionen"]:
				var roh: Dictionary = _json("res://content/%s/%s/missionen/%s.json" % [sprache, ordner, id])
				var m := Mission.from_dict(roh, ordner, int(kap["nummer"]))
				assert_eq(m.id, id)
				var alles := JSON.stringify(m.raw)
				assert_eq(Mission.unresolved_placeholders(alles).size(), 0, "%s/%s" % [sprache, id])
