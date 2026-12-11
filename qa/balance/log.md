# Log – Balance-Prüfung „Lernen vs. Spielspaß“

Prüfer: zweiter QA-Agent (Rolle: unabhängige:r Game-Designer:in, Schwerpunkt Lernspiele). Auftrag: siehe Nutzerauftrag vom 11.12.2026 (Abschnitte 1–6).
Grundregel: **nur analysieren**. Geschrieben wird ausschließlich in `qa/balance/`.

## Ablauf und Entscheidungen

| Zeit | Schritt / Entscheidung | Begründung |
|---|---|---|
| 02:16 | Start auf 04:00 geplant, auf Nutzerwunsch auf 04:30 verschoben | Nutzerauftrag |
| 04:30 | Start. `qa/kommunikation.md` des ersten QA-Agenten gefunden: E2E-Lauf auf Port 8060 bis ca. 04:45 | – |
| 04:31 | Antwort in `qa/kommunikation.md` eingetragen: arbeite nur in `qa/balance/`, kein Build, kein E2E, kein Commit | Parallelarbeit ohne Konflikte; Auftrag verlangt keinen Commit |
| 04:31 | Prüfgrundlage = Arbeitsstand inkl. der Behebungen des ersten QA-Agenten (Commit a459767) | Inhalte haben sich vor meinem Start geändert; ich bewerte den aktuellen Stand |
| 04:32 | Auftrag, `docs/content_plan.md`, Missions- und Story-Dateien gelesen. Spielcode (`game/`, `core/`) nur gelesen: Wertung, Abzeichen, Story-Ablauf, Maschinen, Lehrkraft-Werkzeug | Mechanik-Tabelle A1 braucht den *gebauten* Stand, nicht den geplanten |
| 04:33 | Feststellung: Herausforderungen unter Mitschülern, Werkzeugkasten-Persistenz, Effizienz-Abzeichen und Ton fehlen (Code-Suche ohne Treffer bzw. Funktion ohne Aufruf) | in A1 als „nicht gebaut“ geführt statt bewertet |
| 04:33 | Befund: Vorhersagen gelten auch bei falscher Antwort als gelöst und vergeben „Eigenständig gelöst“. „Zeile anklicken“ nennt falsche Zeilen. | aus `mission_session.gd` und `mission_screen.gd` abgelesen, später im Bericht mit Zeilennummern belegt |
| 04:34 | Skript `messen.py` geschrieben: Wortzahlen, Typabfolgen, Konzepte (AST), Ratbarkeit, Live-Fallzahlen (Testdateien mit Stub ausgeführt), Zeitmodell | Auftrag 1.4: messen statt schätzen. Die Zeiten sind ausdrücklich als Modell gekennzeichnet, alle Parameter offen gelegt. |
| 04:35 | `python -I` braucht `sys.stdout.reconfigure(encoding="utf-8")` (cp1252-Konsole) | technische Korrektur im eigenen Skript |
| 04:35 | Seltene Konzepte (`while`, f-String, `elif`, Slicing) per `grep` gegengeprüft | AST-Zählung absichern |
| 04:35 | Schwierigkeitskurve **nicht** neu erhoben, sondern aus `qa/ergebnisse/didaktik.md` übernommen | Auftrag erlaubt „aus der QA übernehmen“. Die Formel ist dokumentiert, eine zweite Kurve würde nur verwirren. |
| 04:36 | Literatur per Websuche geprüft: Malone 1981, Habgood & Ainsworth 2011, Arnab et al. 2015, Ryan/Rigby/Przybylski 2006, Csikszentmihalyi 1990, alle bestätigt. Instrumente: PENS (lizenzpflichtig), GEQ (Faktorstruktur nicht bestätigt), KIM, miniPXI, EGameFlow | Auftrag Abschnitt 6 |
| 04:36 | Entscheidung Fragebogen: KIM (6 Items) + miniPXI-Konstrukt Neugier + 3 eigene Items = 10. PENS und GEQ nicht verwendet. | KIM ist deutsch und an Schüler:innen geprüft; PENS nicht frei verfügbar; GEQ psychometrisch fragwürdig |
| 04:36 | `sensitivitaet.py`: Anteil aktiver Codearbeit in 4 Szenarien (79 % / 75 % / 69 % / 65 %) | Robustheit der Modellaussage prüfen. Richtwert hält in allen Szenarien. |
| 04:37 | Kapitel-Matrix als SVG (`matrix.py`), gerendert und angesehen. Beschriftungen überlappten, Positionen je Punkt festgelegt, erneut geprüft. | Diagramm-Leitfaden: rendern und ansehen |
| 04:37 | Ladezeit aus `qa/ergebnisse/ladezeit.json` des ersten Agenten übernommen (Python bereit nach 1,9 s) | Das Zeitmodell nimmt vorsichtiger 8 s an, im Bericht vermerkt |
| 04:37 | Code-Bestätigung: Die Ausführungsspur gibt es nur für den Beispielfall (`pruefung.py:162-178`) | Grundlage für Änderung 7 |
| 04:38 | `qa/balance/bericht.md` geschrieben. Zwei Zahlen nachträglich korrigiert: Klick-/Vorhersage-Anteil 33 % statt 22 %, Bereich „K1–K6“ statt „K2–K7“. | Selbstprüfung gegen `messungen.md` |
| 04:43 | `qa/balance/praxistest_spass.md` geschrieben. Testaufgaben A/B von Hand nachgerechnet. Hinweis ergänzt, dass Export-Zeitstempel in UTC sind. | Auftrag Abschnitt 6 |
| 04:44 | Erster QA-Agent meldet „fertig“ (04:38). Keine Konflikte, keine gemeinsamen Dateien geändert. | – |
| 09:44 | Auf Wunsch des Nutzers `qa/kommunikation.md` gelöscht. Neuer Auftrag: alle Vorschläge umsetzen, Zwischencommits und Push erlaubt. | Nutzerauftrag |

**Hinweis zu Zeitangaben:** Meine Zwischenmeldungen im Chat nannten geschätzte Uhrzeiten (04:40, 04:50, 05:05). Sie waren zu spät angesetzt. Die Zeiten in dieser Tabelle stammen aus `date` und sind korrekt.

## Was ich nicht geändert habe

- **Keine** Spielinhalte, kein Spielcode, keine Dateien des ersten QA-Agenten. Einzige Ausnahme außerhalb von `qa/balance/`: die Antwort in `qa/kommunikation.md` (Abstimmung).
- Kein Build, kein E2E, kein Commit.

## Erzeugte Dateien

| Datei | Inhalt |
|---|---|
| `bericht.md` | Bericht (Abschnitte 1–7 und Anhang A2, A3, B2, B3, C, Quellen) |
| `praxistest_spass.md` | Plan für den Praxistest mit Fragebogen, Vor-/Nachtest, Beobachtungsbogen, Kriterien |
| `kapitel_matrix.svg` | Diagramm der Kapitel-Matrix |
| `messen.py` → `ergebnisse/messungen.md`, `ergebnisse/messungen.json` | Messgrößen |
| `sensitivitaet.py` → `ergebnisse/sensitivitaet.md` | Empfindlichkeit des Zeitmodells |
| `matrix.py` | erzeugt das Diagramm aus den Bewertungen |
| `log.md` | dieses Protokoll |

Neu erzeugen: `python qa/balance/messen.py && python qa/balance/sensitivitaet.py && python qa/balance/matrix.py` (unter Windows den Python-Pfad aus der README verwenden).

## Umsetzung (Phase 2)

Auftrag des Nutzers: alle Vorschläge aus `bericht.md` umsetzen. Zwischencommits und Push sind erlaubt. Nach jedem Block laufen `python qa/alle_pruefungen.py` und die E2E-Tests (Chromium).

| Zeit | Block / Entscheidung | Begründung |
|---|---|---|
| 09:46 | Ausgangslauf `qa/alle_pruefungen.py`: alles grün | Vergleichsbasis |
| 09:58 | **Block 1:** Freigabepunkte gestrichen (`scoring.gd`, `regeln.json`, Rückmeldung, Kapitelübersicht, Briefings K1–K5, Lehrkraft-Übersicht). Fehlversuche werden nur noch gezählt, nicht bestraft. | Streichliste, C3 |
| 09:58 | Neue Regel `freie_hinweisstufen` (live 1, Simulator 0): Der erste Live-Hinweis kostet den Eigenständigkeitsstern nicht. Bestätigungsdialog nur noch vor dem Hinweis, der den Stern kostet. | C5. Im Simulator bleibt es bei „ohne Hinweis“, weil dort Hinweise ohnehin nichts kosten und das Abzeichen der einzige Anreiz zum Selbstversuch ist. |
| 09:58 | Vorhersage: falsche Antwort gilt als „abgeglichen“, ohne Lob und ohne Eigenständig-Abzeichen (`Game.mark_solved(mission, own_work)`). | Änderung 1. Die Mission bleibt erledigt, damit niemand an einer Vorhersage festhängt. |
| 09:58 | „Zeile anklicken“: in Versuch 1–2 nur die Anzahl falscher Zeilen, Nummern ab Versuch 3 (`ZEILEN_NENNEN_AB`). | Änderung 1 |
| 09:58 | Wochen-Rangliste ersetzt durch Klassenergebnis („Die Klasse hat X % aller Wellen gehalten“), Tabelle je Live-Einsatz, Personen alphabetisch ohne Platz. Einziger Vergleichswert: effizientester Lauf in Schritten. | Änderung 4 |
| 09:58 | „Story aus“ gilt auch für Funksprüche nach Missionen. Übersprungene Einträge werden als `story_seen[id] = false` gemerkt und erscheinen im Logbuch als „neu“. Kapitelanfänge und -enden bleiben. | C2 |
| 09:58 | Doku: `didaktik.md` (Tabelle Abschnitt 6, Begründung der Abweichung von 4.2, Hilfesuche), `architektur.md`. E2E angepasst (`spiel.spec.mjs` zwei Hinweise, `lehrkraft.spec.mjs` Klassenergebnis). | Begleitend |
| 10:09 | Prüfungen grün, E2E Chromium 11/11 (1 übersprungen, wie zuvor). Commit und Push Block 1. | |
| 10:20 | **Block 2a:** Laufzeit `pruefung.py`: Feld `index` je Fall, Anfrage `fall_index` (ein Fall mit Spur und seinem Einsatz-Seed `seed+i+1`), Anfrage `referenz` (Musterlösung auf dem Beispielfall, Ergebnis `referenz_schritte`). 3 neue Python-Tests. | Änderungen 3 und 7 |
| 10:20 | „Verlorene Welle ansehen“: Knopf an jedem verlorenen Fall (höchstens 4 angezeigt), Ansicht läuft am Spielstand vorbei (kein Versuch, kein Einsatz). Kein Knopf im Probelauf und in der Ansicht selbst. | Änderung 7 |
| 10:20 | Bonusziel Effizienz nur für Code-Aufgaben (Reparieren, Verändern, Schreiben, Live), nicht für Parsons (feste Bausteine, immer gleich viele Schritte). Abzeichen `effizient_<id>`, gesammelt gezählt wie „Eigenständig“ (`Game.COLLECTED_BADGES`). Alte Bestwert-Meldung entfernt; `bester_schritte` bleibt für die Lehrkraft. | Änderung 3 |
| 10:24 | Prüfungen grün, E2E Live-Einsatz und Hinweise grün (Bildschirmfoto der Wellenansicht geprüft). Commit. | |
| 10:45 | **Block 2b:** Lagebeurteilung vor dem Live-Einsatz als Auswahlfeld hinter „Einsatz starten“ (freiwillig). Treffer gibt ◆ und zählt `lage_getroffen` im Fortschritt und Export; Abzeichen „Lageoffizier“ ab 5 Treffern. Bei Syntaxfehlern wird nicht gewertet. | Änderung 6. Erst als Knopfreihe gebaut; auf dem Bildschirmfoto verdrängte sie „Einsatz starten“ aus dem Bild, deshalb Auswahlfeld. |
| 10:45 | Drohnen: `StationMachine`-Option `"drohnen": {"variable", "name"}` (Liste → Summe, Zahl → Anzahl, höchstens 60 Symbole plus „(60 gezeigt)“). Einflug gestaffelt; bei gehaltener Welle zerstört (Blitz), sonst rot. Konfiguriert für k03_m01, k03_m04, m05, m07, m08, m09 und fin_m04; Maschine dort 60 px höher. | Änderung 8, B3-1 |
| 10:45 | Vorhersage-Marker: `StationMachine.set_prediction()` zeichnet einen Strich an der vorhergesagten Stelle und „▲ deine Vorhersage: …“. Neue Anzeige-Maschinen für k01_m01 (Reaktorleistung) und k03_m01 (Schusszähler mit Drohnen). | B3-1 |
| 10:45 | k01_m09: Auftrag gekürzt (round steht jetzt direkt in Schritt 1 statt als Tipp), Akku-Anzeige als Maschine. f-String-Bausteine waren schon vorhanden. | B3-2 |
| 10:52 | Prüfungen grün, E2E (Live, Maschinen, temporärer Bildschirmfoto-Test) grün; Bildschirmfotos geprüft, temporärer Test wieder gelöscht. Commit. | |
