# QA-Log „Raumstation PEP-8“ (11.12.2026)

Prüfende Instanz: Claude (unabhängige QA, geplanter Start 03:31 Uhr, Ziel: fertig bis 04:30 Uhr).

## Ausgangslage

| Zeit | Eintrag |
|---|---|
| 03:31 | Start. `git status` sauber, letzter Commit `1fc46d9` (Finale). Die Agents, die bis 3 Uhr liefen, sind fertig und haben ihre Arbeit committet. Es liegen keine fremden, nicht committeten Änderungen vor. |
| 03:32 | Vorhandener Inhaltsprüfer (`tools/inhalte_pruefen.py`, 30 Seeds): 75 Missionen, 0 Probleme. Er dient als Ausgangswert. |

## Entscheidungen

| Zeit | Entscheidung | Begründung |
|---|---|---|
| 03:33 | Mutanten und Alternativlösungen werden **automatisch per `ast`** erzeugt, nicht von Hand je Mission. | 51 Code-Missionen × mehrere Fehllösungen von Hand sind in einer Stunde nicht machbar. Automatische Mutation deckt alle geforderten Kategorien ab: feste Werte, ±1, `print` statt `return`, weggelassene Randfall-Behandlung, vertauschte Vergleiche. Überlebende werden von Hand gesichtet. |
| 03:33 | Ein Mutant gilt als „abgelehnt“, wenn er bei mindestens einem von 4 Seeds scheitert. Alternativlösungen müssen 20 Seeds bestehen. | Gleichgewicht zwischen Laufzeit (ca. 40 s für alles) und Aussagekraft. |
| 03:36 | Überlebende Mutanten, bei denen nur die letzte `print`-Zeile fehlt, gelten als **kein Befund**, wenn der Auftrag keine Ausgabe verlangt. | Der Auftragstext jeder betroffenen Mission wurde gelesen. Die Station „liest“ dort Variablen. |
| 03:37 | Hinweisstufe 3 als Fragment ist in Ordnung, wenn Startcode + Fragment die vollständige Lösung ergibt (k03_m04, k05_m05, k05_m08). Sie ist **nicht** in Ordnung, wenn Zeilen fehlen. | Der Auftrag verlangt „Stufe 3 (Lösung) besteht alle Tests“. Ein Fragment, das genau die fehlerhafte Stelle ersetzt, erfüllt das sinngemäß. |
| 03:38 | Der E2E-Lauf wurde zunächst auf dem vorhandenen Build gestartet. Um 03:49 bei 28/72 (ohne Fehler) abgebrochen und auf dem neuen Build mit allen Behebungen neu gestartet. | Die Browser-Matrix soll den behobenen Stand zeigen. Das Log des abgebrochenen Laufs liegt in `qa/ergebnisse/e2e_alter_build_abgebrochen.log`. |
| 03:40 | Der Sammelbefehl `qa/alle_pruefungen.py` entstand erst nach den ersten Einzelprüfungen und nicht, wie im Auftrag verlangt, als Erstes. | Abweichung vom Auftrag: Erst die Prüfskripte schreiben, dann sammeln, ging schneller. Ergebnis ist dasselbe. |
| 03:41 | PRIMM-Lücken (Kapitel 0, Finale) und Schwierigkeitssprünge werden **nicht** behoben, sondern berichtet. | Neue Missionen zu planen ist eine inhaltliche Entscheidung der Autorin bzw. des Autors. Laut Projektstatus müssen neue Inhalte vorab freigegeben werden. |
| 03:41 | Simulator-Versuchszählung (M-08) wird nicht geändert. | Designentscheidung mit Folgen für die Spielbalance, gehört zur Autorin bzw. zum Autor. |
| 03:42 | Sicherheitsbefund S-01: Behebung per `ast`-Sperre (Dunder-Namen/-Attribute, `eval`/`exec`/`getattr`/… ) statt Prozessisolation. | Prozessisolation je Lauf wäre im Browser zu langsam (Pyodide neu laden). Die Sperre deckt alle gefundenen Wege ab, und keine Mission braucht diese Namen. |
| 03:43 | Befund S-02: `except:`/`BaseException` werden intern zu `except Exception` umgeschrieben, statt sie zu verbieten. | Für Lernende ändert sich nichts (Kapitel 7 erlaubt weiter nacktes `except:`), aber der Abbruch kommt immer durch. |
| 03:46 | Hinweisstufe 3 wird bei den sechs Missionen durch die **vollständige Musterlösung** ersetzt. | Das ist die eindeutigste Lösung für „Stufe 3 = Lösung“. Im Live-Einsatz fin_m06 kostet die Stufe Punkte und muss deshalb funktionieren. |
| 03:52 | M-09: Den Rufnamen aus dem Export entfernt, statt den Hinweistext zu ändern. | Den Hinweistext zu ändern hätte neue UI-Texte und neu erzeugte `.translation`-Dateien (Godot-Import) verlangt, während parallel der E2E-Lauf auf dem Build lief. Das Feld wird im Lehrkraft-Werkzeug nicht genutzt. |
| 03:55 | S-06: Beschädigten Spielstand sichern, aber noch **keine** Meldung im Spiel. | Aus demselben Grund wie oben (neue UI-Texte). Der Datenverlust ist damit verhindert, die Meldung ist im Bericht als offen markiert. |
| 03:56 | Entgegen der Entscheidung von 03:52/03:55 doch UI-Texte ergänzt (Meldung S-06, Hinweis M-09) und `.translation` per `godot --headless --import` neu erzeugt. | Es war noch Zeit. Der Import betrifft nur das Projekt, nicht den Build, auf dem der E2E-Lauf läuft. |
| 03:59 | G-04: Bei Listen nur Leerzeichen an `,` `[` `]` und die Anführungszeichenart ignorieren, nicht alle Leerzeichen. | Der erste Entwurf hätte `['Kurskorrigiert']` als richtig gewertet. Das ist im GUT-Test abgesichert. |
| 04:01 | M-08 doch behoben (Entscheidung von 03:41 revidiert), aber nur die Lücke „Leerzeile = neuer Versuch“. Ein erster Entwurf, der auch den unveränderten Startcode nicht zählte, wurde wieder verworfen. | Der Auftrag verlangt „zwei **eigene** Versuche“, also ist das eine Lücke und keine Balance-Frage. Dass der Startcode-Lauf zählt, ist im E2E-Test „Lösungssperre“ ausdrücklich festgelegt; diese Entwicklerentscheidung bleibt. |
| 03:47 | M-02: Die Tests von k01_m05/k01_m05b (de, en) prüfen per `ast`, dass das Ergebnis berechnet wird. | Kein neuer Lösungsweg wird erzwungen: Jede Rechnung, die eine der beteiligten Variablen enthält, zählt. |

## Änderungen (Phase 3)

| Datei | Änderung | Befund |
|---|---|---|
| `python/pep8_runtime/ausfuehrung.py` | `vorbereiten()` mit `_Vorbereiter` (Sperre + except-Umschreibung); gesperrte Namen aus den Schüler-Builtins entfernt | S-01, S-02 |
| `python/pep8_runtime/fehler.py` | `gesperrt()`; Methodenvorschlag per `difflib`; Rekursion markiert die häufigste Zeile | S-01, S-03, G-01 |
| `content/de/fehler.json`, `content/en/fehler.json` | `attribut_fehlt` korrigiert, neu: `attribut_fehlt_vorschlag`, `gesperrt` | S-01, S-03 |
| `content/de/finale/missionen/fin_m06_…json` | Hinweis 3 = vollständige Lösung | S-04 |
| `fin_m02`, `k05_m06`, `k06_m07`, `k06_m08`, `k07_m08` (Missions-JSON) | Hinweis 3 = vollständige Lösung | M-01 |
| `k07_m08_…json` | Auftrag: Erklärung `is None` | S-05 |
| `k01_m09_…json` | Auftrag: Erklärung f-String mit Beispiel | M-03 |
| `content/de/kapitel_01/tests/k01_m05.py`, `k01_m05b.py`, `content/en/kapitel_01/tests/k01_m05.py` | Prüfung „berechnet statt eingetippt“ | M-02 |
| `content/de/finale/tests/fin_m03.py`, `fin_m03_…json` | Randfall Geschwindigkeit 121; `wellen` 8 → 9 | G-02 |
| `docs/didaktik.md` | Kopfzeile, drei „geplant“-Zeilen, Quellen (KMK-Datum, bestätigte Seiten); um 04:00 vollständige Tabelle aller 51 Fehlvorstellungen in §4 ergänzt | M-06, M-07 |
| `tests/python/test_runtime.py` | 4 neue Tests (`TestSchutz`) | S-01–S-03 |
| `package.json` | Skripte `qa`, `qa:e2e` | – |
| `core/game_state.gd` | Rufname nicht mehr im Export; `load_problem` | M-09, S-06 |
| `core/save/save_service.gd` | Beschädigten Spielstand vor dem Überschreiben sichern | S-06 |
| `tests/unit/test_save.gd` | GUT-Test für beschädigten Spielstand | S-06 |
| `game/screens/boot_screen.gd`, `game/screens/profile_screen.gd` | Meldung bei beschädigtem Spielstand; Rufname-Hinweis „Bitte nicht deinen echten Namen“ | S-06, M-09 |
| `content/de/oberflaeche.csv` (neu erzeugt), `content/en/oberflaeche.csv`, `*.translation` (Godot-Import) | neue/geänderte UI-Texte de/en | S-06, M-09 |
| `core/learning/prediction.gd`, `tests/unit/test_prediction.gd` | Listen-Vorhersagen tolerant bei Leerzeichen/Anführungszeichen; GUT-Test | G-04 |
| `core/learning/mission_session.gd`, `tests/unit/test_mission.gd` | Versuchszählung ignoriert Leerzeilen/Kommentare; GUT-Test | M-08 |
| `qa/kontrast_pruefen.py` | neue Prüfung: WCAG-Kontraste der Palette | G-06 |
| `qa/lehrkraft_pruefen.py` | neue Prüfung: Ähnlichkeit (Abschreiben, Fehltreffer), Signatur-Manipulationen | M-11 |

## Nachprüfungen

| Zeit | Ergebnis |
|---|---|
| 03:48 | `qa/alle_pruefungen.py`: Python-Unittests ✓, Inhaltsprüfer ✓, GUT 44/44 ✓, Missionen 75 (0 Blocker/Schwer, Überlebende 30 → 26) ✓, Parsons ✓, Rückmeldung 36/36 ✓, Sicherheit 0 Verstöße (vorher 14) ✓ |
| 03:50 | Python-Unittests mit neuen Schutztests: 47/47 ✓ |
| 03:50 | Zwischen-Commit `ee77ef3`. Neuer E2E-Lauf (Build 20261211024913 mit allen Python-/Inhaltsbehebungen) im Hintergrund gestartet. |
| 03:53 | `qa/lehrkraft_pruefen.py`: Abschreiben 43/43 erkannt, Fehltreffer 1/8, Signatur-Manipulationen 4/4 erkannt ✓ |
| 03:56 | GUT 45/45 ✓ (inkl. neuem Test für beschädigten Spielstand). Die GDScript-Änderungen (Export, Spielstand) sind **nicht** im laufenden E2E-Build enthalten. |
| 03:56 | Sammelbefehl komplett grün (inkl. GUT, Inhaltsprüfer mit Übersetzungsvollständigkeit, neue Kontrastprüfung). E2E: Chromium 12/12 ohne Fehler, Firefox läuft. |
| 04:00 | GUT 46/46 ✓ (neuer Test `test_listen_tolerant`). |
| 04:02 | GUT 47/47 ✓ (neuer Test `test_code_essence_ignoriert_leerzeilen_und_kommentare`). |
| 04:00 | Kommunikationsdatei `qa/kommunikation.md` angelegt und committet (E2E läuft über 04:30 hinaus). Im Bericht geschätzte Zahl „42 Fehlvorstellungen“ nachgezählt und auf 51 korrigiert. |
| 04:04 | Neues Skript `qa/texte_pruefen.py` (Satzlängen, Begriffe; nur Bericht) in den Sammelbefehl aufgenommen. 782 Sätze, Ø 7,1 Wörter, 2 über 20 Wörter, Begriffe einheitlich. Ergebnis in Bericht 2.3/„Texte“. |
| 04:10 | Sammelbefehl nach allen Behebungen erneut ausgeführt: alle Pflichtprüfungen grün (Ausgabe `qa/ergebnisse/alle_pruefungen_nachher.txt`). Bericht Abschnitt 6 mit Vorher/Nachher-Tabelle; Vorgriffe vorher korrekt 3 (nicht 2). E2E: Chromium ohne Fehler, Firefox läuft. |
| 04:36 | E2E auf Build 03:59:48 (enthält alle Behebungen, geprüft per Dateizeit): **63 bestanden, 0 fehlgeschlagen, 9 gewollt übersprungen** auf allen 6 Profilen (36,4 min). Ladezeit lokal (Chromium): Python-Kern nach 1,9 s bereit (erster und zweiter Start), 0 externe Anfragen. Den von mir gestarteten Server (`tools/serve.mjs`, Port 8060, PID 38088) beendet. |
| 04:37 | Bericht fertig: Abschnitt 6 (E2E, Ladezeiten, Gesamtstand mit Tabelle je Schwere), Browser-Matrix 3.5, Kurzfazit, Abschnitt 4 (Ladezeit). Logs `build.log` und `e2e.log` des finalen Laufs committet; die beiden abgebrochenen E2E-Logs ebenfalls, als Beleg. `qa/balance/` (zweiter QA-Agent) bewusst nicht committet. **QA abgeschlossen.** |

## Nachtrag nach den Rückfragen an den Nutzer

Die Antworten des Nutzers: M-04 Regel anpassen und dokumentieren; M-05 mehr vorgeben; M-10 nur Versionsnummer; zusätzlich G-06, G-07, M-11 und M-07 beheben; G-03 erst nachstellen, dann begrenzen, ohne richtige Lösungen abzubrechen; nachprüfen mit Chromium und Firefox; am Ende pushen. In der Zwischenzeit hat der zweite QA-Agent (Balance) seine Änderungen committet und gepusht (bis 2764e4d). Mit dem neuen Stand ist der Sammelbefehl grün (86 Missionen).

| Zeit | Entscheidung / Änderung |
|---|---|
| 11:13 | **M-05:** k02_m09 ist schon durch den Balance-Agenten entschärft (k02_m08 mit elif und and). k04_m05: Das if-Gerüst (`if angriff == "EMP":`) steht jetzt im Startcode, Lernende ergänzen die zwei append und den else-Zweig. k06_m05: Der Startcode filtert mit `absender in zeile` (genau die Fehlvorstellung `in_statt_startswith`), Lernende ersetzen nur die Bedingung. startswith() wird im Auftrag mit zwei Beispielen erklärt. Hinweise angepasst, Hinweis 3 ist die ganze Musterlösung. Die Tests sind unverändert; der Startcode besteht sie weiterhin nicht. |
| 11:13 | `qa/didaktik_tabellen.py`: neue Spalte „Eigenanteil“ (Lösungszeilen, die nicht im Startcode stehen): k04_m05 3 statt 4, k06_m05 1 statt 2. Die Sprungformel bleibt unverändert (sie misst die Musterlösung), damit die Kurve nicht schöngerechnet wird. |
| 11:13 | **M-04:** Run gilt als abgedeckt, wenn ein Kapitel eine Vorhersage-Mission hat (das Spiel führt den Code danach Schritt für Schritt aus, `mission_screen.gd` in `_on_submit_prediction`). Kapitel 0 und Finale stehen als begründete Ausnahmen in `PRIMM_AUSNAHMEN` und in `docs/didaktik.md` Abschnitt 1. Dort war der Satz „Jedes Kapitel durchläuft alle fünf Phasen“ falsch und ist korrigiert. |
| 11:13 | **Neuer Befund G-08:** Die neue Mission fin_m04p (Balance-Agent) nutzt `.upper()`, das nirgends eingeführt wird (nur `lower()` in Kapitel 6). Behoben mit einem Tipp-Satz im Auftrag. |
| 11:14 | **M-10:** Spielversion auf 0.2.0 erhöht (`GAME_VERSION`, `package.json`, `package-lock.json`), weil sich seit 0.1.0 Missionen und Tests geändert haben. Das Lehrkraft-Werkzeug kennt die Version (`SPIELVERSION` in `lehrkraft.js`). In der Abgabenliste markiert es Abgaben anderer Versionen mit „andere Spielversion (x)“, in den Details mit einem erklärenden Satz. Abgaben werden weiter angenommen. `qa/lehrkraft_pruefen.py` meldet einen Verstoß, wenn die drei Versionsangaben auseinanderlaufen. |
| 11:15 | **G-06:** `c_border` von #2d4268 auf #4b6ead (gleicher Farbton, heller): kleinster Kontrast gegenüber `c_bg`, `c_panel` und `c_panel_hi` jetzt 3,05:1 statt 1,5:1 (WCAG 1.4.11; Knöpfe unterscheiden sich vom Panel nur durch den Rahmen). Die 15 übrigen Verwendungen (Rahmen, Nummer gesperrter Missionen) wurden durchgesehen: Keine liegt als Hintergrund unter Text, alle gewinnen Kontrast. Der Hochkontrastmodus bleibt unverändert (weiß). |
| 11:15 | **G-07:** Die drei Texte vor dem Laden der Inhalte in `boot_screen.gd` sind jetzt zweisprachig (`_vor_laden`). `Ui.t` geht dort nicht, weil die Übersetzungen erst mit den Inhalten geladen werden. Ohne gewählte Sprache entscheidet die Systemsprache. |
| 11:16 | **M-11:** Regel „nahe der Musterlösung“ in `python/pep8_runtime/lehrkraft.py` erweitert: Ein Paar ist auch dann unauffällig, wenn die beiden einander nicht ähnlicher sind als jede einzelne der Musterlösung (Spielraum 0,02). Vorher galt nur „beide ≥ 95 % zur Musterlösung“; Musterlösung gegen Fassung mit Zwischenvariable (94 %) wurde zum Verdacht. Die QA-Prüfung ist erweitert: Sie vergleicht alle Fassungen untereinander (79 statt 13 Paare) und prüft neu, ob die Kopie einer deutlich anderen Lösung weiter als Verdacht erscheint. Vorher: 2/79 Fehltreffer, 53/53 und 10/10 Kopien erkannt. Nachher: 0/79 Fehltreffer, 53/53 und 10/10. Zwei neue Unittests, Bemerkung im Werkzeug „durch die Musterlösung erklärt (unauffällig)“, `docs/didaktik.md` ergänzt. |
| 11:17 | **M-07** (Websuche): Becker et al. (2019) mit allen 12 Autoren, S. 177–210 und DOI 10.1145/3344429.3372508 bestätigt und vollständig eingetragen. GI (2016): „Heft 183/184“ ließ sich nicht belegen. Eingetragen ist die Angabe aus der GI Digital Library: LOG IN 36(1), Beilage, S. 1–88, Arbeitskreis „Bildungsstandards SII“. Den noch offenen Vermerk „Einzelheiten zu prüfen“ bei Denny 2014 im Fließtext entfernt (war schon bestätigt). Offen bleiben Sorva (2012), denn die Lage des Fehlvorstellungskatalogs im Anhang ist nicht am Original geprüft, und die Zuordnung zu einzelnen GI-Kompetenzformulierungen (inhaltlich, keine Quellenfrage). |
| 11:18 | **G-03 nachgestellt und behoben:** Über `python/pep8_cli.py` (Desktop-Einstieg) belegte `x = "a" * 1500000000` ohne Fehler 1,5 GB; der Verdacht ist damit bestätigt. Neu: `speicher_begrenzen()` setzt beim Start eine Prozessgrenze von 1 GB (Windows: Job Object mit `JOB_OBJECT_LIMIT_PROCESS_MEMORY`, sonst `RLIMIT_AS`; Umgebungsvariable `PEP8_SPEICHER_MB`, 0 = aus). Schlägt das Setzen fehl, läuft alles wie bisher. Zu große Anforderungen enden jetzt mit der vorhandenen Erklärung „speicher“ (Zeile 1 markiert). Damit keine richtige Lösung abbricht, prüft `qa/sicherheit_pruefen.py` neu alle 61 Musterlösungen mit Tests (de/en) über den begrenzten Desktop-Einstieg: 61/61 bestehen. Dazu kommen 3 Speicherfälle (1,5 GB Text, 2,4 GB Liste, 10**10), alle mit „speicher“. Der Browser ist nicht betroffen (dort begrenzt der Web Worker). |
| 11:32 | Nachprüfung Runde 2: Sammelbefehl grün (55 Python-Tests, GUT grün, 86 Missionen, 724/759 Mutanten, 104/104 Alternativen, 0 Vorgriffe, Sicherheit 0, Lehrkraft 0/79 Fehltreffer, Rahmen 3,05:1, Didaktik-Tabellen ohne Verstoß). Build und E2E Chromium + Firefox: 24 bestanden, 0 fehlgeschlagen, 2 gewollt übersprungen. Bericht: Statuszeilen, G-08, Abschnitt 6 „Runde 2“, Gesamtstand, Kurzfazit. Danach Commit und Push (vom Nutzer freigegeben). |
