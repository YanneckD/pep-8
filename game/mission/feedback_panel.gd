class_name FeedbackPanel
extends ScrollContainer
## Rückmeldungen einer Mission: Fehlererklärung (mit aufklappbarer
## Originalmeldung), Testergebnisse in einfacher Sprache, Hinweise,
## Vorhersage-Auswertung und Erfolgsmeldung.

signal line_requested(line: int)
signal step_requested(index: int)
signal continue_requested
## „Verlorene Welle ansehen“: Index des Falls in der Testliste
signal case_requested(index: int)

var _box: VBoxContainer


func _init() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 10)
	add_child(_box)


func clear() -> void:
	for c in _box.get_children():
		c.queue_free()


func _section(color: Color) -> VBoxContainer:
	var p := Ui.panel(Color(color, 0.08), color)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	_box.add_child(p)
	return v


func add_info(text: String, color: Color = Color(0, 0, 0, 0)) -> void:
	var v := _section(color if color.a > 0 else Ui.c_border)
	v.add_child(Ui.rich(text))


## Fehlererklärung: verständlicher Text + markierte Zeile + echte Meldung zum Aufklappen.
func add_error(explanation: Dictionary) -> void:
	var v := _section(Ui.c_error)
	var line := int(explanation.get("zeile", 0))
	var head := Ui.label("✗ " + str(explanation.get("titel", "")), 0, Ui.c_error, true)
	v.add_child(head)
	if line > 0:
		var link := LinkButton.new()
		link.text = Ui.tf("fehler.in_zeile", {"zeile": line}, "Zeile {zeile} anzeigen")
		link.pressed.connect(func() -> void: line_requested.emit(line))
		v.add_child(link)
	v.add_child(Ui.rich(_escape(str(explanation.get("text", "")))))
	var tip := str(explanation.get("tipp", ""))
	if not tip.is_empty():
		v.add_child(Ui.rich("[color=#%s]%s[/color] %s" % [Ui.c_warn.to_html(false), Ui.t("fehler.tipp", "Tipp:"), _escape(tip)]))
	var original := str(explanation.get("original", ""))
	if not original.is_empty():
		var toggle := Ui.button(Ui.t("fehler.original_zeigen", "Originalmeldung von Python anzeigen"))
		var orig := Label.new()
		orig.text = original
		orig.add_theme_font_override("font", Ui.font_mono)
		orig.add_theme_font_size_override("font_size", 14)
		orig.add_theme_color_override("font_color", Ui.c_text_dim)
		orig.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		orig.visible = false
		toggle.pressed.connect(func() -> void:
			orig.visible = not orig.visible
			toggle.text = Ui.t("fehler.original_verbergen", "Originalmeldung verbergen") if orig.visible \
				else Ui.t("fehler.original_zeigen", "Originalmeldung von Python anzeigen"))
		v.add_child(toggle)
		v.add_child(orig)


## Testergebnisse: Zusammenfassung und die wichtigsten Rückmeldungen.
## viewable: Knopf „Ansehen“ an verlorenen Fällen (spielt den Fall Schritt für
## Schritt ab, zählt nicht als Versuch).
func add_tests(tests: Dictionary, live: bool, viewable: bool = false) -> void:
	if tests.get("nicht_ausgefuehrt", false):
		return
	var cases: Array = tests.get("faelle", [])
	if cases.is_empty():
		return
	var passed := 0
	for c: Dictionary in cases:
		if c.get("bestanden", false):
			passed += 1
	var all_ok := passed == cases.size()
	var v := _section(Ui.c_ok if all_ok else Ui.c_warn)
	var counts := {"ok": passed, "n": cases.size()}
	var summary := Ui.tf("tests.zusammenfassung_live", counts, "{ok} von {n} Wellen gehalten") if live \
		else Ui.tf("tests.zusammenfassung", counts, "{ok} von {n} Prüfungen bestanden")
	v.add_child(Ui.label(("✓ " if all_ok else "▲ ") + summary, 0, Ui.c_ok if all_ok else Ui.c_warn, true))
	# Fehlgeschlagene zuerst: Beispiel, dann Zufall, dann Randfälle
	var shown := 0
	for kind in ["beispiel", "zufall", "rand"]:
		for c: Dictionary in cases:
			if c.get("art") != kind or c.get("bestanden", false):
				continue
			if shown >= 4:
				break
			shown += 1
			var title := str(c.get("titel", ""))
			var kind_text := Ui.t("tests.art_" + kind, kind)
			var msg := str(c.get("meldung", ""))
			v.add_child(Ui.rich("[b]✗ %s[/b] [color=#%s](%s)[/color]\n%s" % [
				_escape(title), Ui.c_text_dim.to_html(false), kind_text, _escape(msg)]))
			if viewable and c.has("index"):
				var index := int(c["index"])
				var label := Ui.t("tests.welle_ansehen", "▶ Diese Welle Schritt für Schritt ansehen") if live \
					else Ui.t("tests.fall_ansehen", "▶ Diesen Fall Schritt für Schritt ansehen")
				var b := Ui.button(label, func() -> void: case_requested.emit(index))
				b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				v.add_child(b)
	if all_ok:
		var random_cases := (tests.get("zaehler", {}) as Dictionary).has("zufall")
		v.add_child(Ui.label(Ui.t("tests.alle_ok", "Alle Prüfungen bestanden – auch mit neuen Zufallswerten.") if random_cases
			else Ui.t("tests.alle_ok_fest", "Alle Prüfungen bestanden."), 0, Ui.c_text))


func add_live_result(live: Dictionary) -> void:
	var ok: bool = live.get("bestanden", false)
	var v := _section(Ui.c_ok if ok else Ui.c_error)
	var stars := ""
	for i in 3:
		stars += "★" if i < int(live.get("sterne", 0)) else "☆"
	v.add_child(Ui.label("%s  %s" % [stars, Ui.t("live.gehalten", "Einsatz erfolgreich!") if ok else Ui.t("live.nicht_gehalten", "Die Station hat nicht gehalten.")], 22, Ui.c_warn if ok else Ui.c_error, true))
	var rows := [
		["korrektheit", Ui.t("live.stern_korrekt", "Korrektheit: alle Zufallswellen")],
		["robustheit", Ui.t("live.stern_robust", "Robustheit: auch Randfälle")],
		["eigenstaendigkeit", Ui.t("live.stern_eigen", "Eigenständigkeit: höchstens der erste Hinweis")],
	]
	for r: Array in rows:
		var good: bool = live.get(r[0], false)
		v.add_child(Ui.label(("✓ " if good else "✗ ") + str(r[1]), 0, Ui.c_ok if good else Ui.c_text_dim))
	if not ok:
		v.add_child(Ui.label(Ui.t("live.kein_gameover", "Kein Problem: Dein Fortschritt bleibt erhalten. Prüfe die Rückmeldungen und starte den Einsatz erneut."), 0, Ui.c_text))


func add_hint(stage: int, total: int, text: String, costs_star: bool) -> void:
	var v := _section(Ui.c_accent)
	var stage_name := Ui.t("hinweis.stufe_%d" % stage, "Hinweis %d" % stage)
	if stage == total:
		stage_name = Ui.t("hinweis.loesung", "Lösung")
	var cost_text := ""
	if costs_star:
		cost_text = "  " + Ui.t("hinweis.kosten_text", "(kein Stern für Eigenständigkeit)")
	v.add_child(Ui.label("◆ " + stage_name + cost_text, 0, Ui.c_accent, true))
	if text.contains("\n") or stage == total:
		var code := Label.new()
		code.text = text
		code.add_theme_font_override("font", Ui.font_mono)
		code.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(code)
	else:
		v.add_child(Ui.rich(_escape(text)))


func add_prediction(outcome: Dictionary) -> void:
	var correct: bool = outcome.get("richtig", false)
	var v := _section(Ui.c_ok if correct else Ui.c_warn)
	var head := Ui.t("vorhersage.richtig", "Deine Vorhersage stimmt!") if correct else Ui.t("vorhersage.falsch", "Die Ausführung ergibt etwas anderes.")
	v.add_child(Ui.label(("✓ " if correct else "▲ ") + head, 0, Ui.c_ok if correct else Ui.c_warn, true))
	v.add_child(Ui.rich("%s [code]%s[/code]\n%s [code]%s[/code]" % [
		Ui.t("vorhersage.deine", "Deine Vorhersage:"), _escape(str(outcome.get("antwort", ""))),
		Ui.t("vorhersage.tatsaechlich", "Tatsächlich:"), _escape(str(outcome.get("tatsaechlich", "")))]))
	var fb := str(outcome.get("rueckmeldung", ""))
	if not fb.is_empty():
		v.add_child(Ui.rich(_escape(fb)))
	if not correct:
		v.add_child(Ui.label(Ui.t("vorhersage.reflexion", "Wo bist du von der Ausführung abgewichen? Gehe Schritt für Schritt durch und beobachte die Kisten."), 0, Ui.c_text))
		var step := int(outcome.get("abweichung_schritt", 0))
		var jump := Ui.button(Ui.t("vorhersage.springen", "Zum ersten abweichenden Schritt springen"), func() -> void: step_requested.emit(step))
		v.add_child(jump)


## Ergebnis der Lagebeurteilung vor dem Einsatz.
func add_assessment(info: Dictionary) -> void:
	var hit: bool = info.get("getroffen", false)
	var v := _section(Ui.c_accent if hit else Ui.c_border)
	var guesses := [Ui.t("lage.tipp_alle", "Tipp: Alle Wellen halten"), Ui.t("lage.tipp_fast_alle", "Tipp: 1–2 Ausfälle"), Ui.t("lage.tipp_mehr", "Tipp: mehr Ausfälle")]
	var guess_text := str(guesses[clampi(int(info.get("tipp", 0)), 0, 2)])
	var lost := int(info.get("verloren", 0))
	var head := Ui.t("lage.getroffen", "◆ Lagebeurteilung zutreffend") if hit else Ui.t("lage.daneben", "◇ Lagebeurteilung daneben")
	v.add_child(Ui.label(head, 0, Ui.c_accent if hit else Ui.c_text, true))
	v.add_child(Ui.label(Ui.tf("lage.vergleich", {"tipp": guess_text, "verloren": lost},
		"Deine Einschätzung – {tipp}. Verlorene Wellen: {verloren}."), 0, Ui.c_text))


## Bonusziel Effizienz nach dem Lösen: eigene Schritte gegen die Musterlösung.
func add_efficiency(steps: int, reference: int, reached: bool) -> void:
	var v := _section(Ui.c_accent)
	var head := Ui.t("effizienz.titel", "Bonusziel Effizienz")
	if reached:
		v.add_child(Ui.label("◆ %s: %s" % [head, Ui.t("effizienz.erreicht", "erreicht!")], 0, Ui.c_accent, true))
	else:
		v.add_child(Ui.label("◇ " + head, 0, Ui.c_accent, true))
	v.add_child(Ui.label(Ui.tf("effizienz.vergleich", {"schritte": steps, "referenz": reference},
		"Dein Programm brauchte {schritte} Ausführungsschritte, die Musterlösung {referenz}."), 0, Ui.c_text))
	if not reached:
		v.add_child(Ui.label(Ui.t("effizienz.anreiz", "Schaffst du es mit genauso wenigen? Die Mission bleibt gelöst, du kannst gefahrlos umbauen."), 14, Ui.c_text_dim))


func add_success(text: String, show_continue: bool = true) -> void:
	var v := _section(Ui.c_ok)
	v.add_child(Ui.label("✓ " + text, 0, Ui.c_ok, true))
	if show_continue:
		var b := Ui.primary_button(Ui.t("mission.weiter", "Weiter"), func() -> void: continue_requested.emit())
		b.name = "WeiterButton"
		v.add_child(b)


func scroll_top() -> void:
	await get_tree().process_frame
	scroll_vertical = 0


static func _escape(text: String) -> String:
	return text.replace("[", "[lb]")
