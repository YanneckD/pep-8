# QA-Bericht „Raumstation PEP-8“

*Unabhängige Prüfung gegen den Auftrag (`Prompt_Raumstation_PEP-8`, `docs/`). Prüfstand: Commit `1fc46d9` (Finale), 11.12.2026, 03:31–04:30 Uhr. Alle Entscheidungen und Änderungen stehen in [log.md](log.md).*

Alle automatischen Prüfungen startet **ein** Befehl:

```
python qa/alle_pruefungen.py          # oder: npm run qa   (ohne Browser, ca. 1 Minute)
python qa/alle_pruefungen.py --e2e    # zusätzlich Playwright auf 6 Browserprofilen (vorher npm run build)
```

---

## 1. Kurzfazit

**Ja, mit Einschränkungen.**
Alle 75 Missionen sind inhaltlich tragfähig. Jede Musterlösung besteht 200 Seeds, jede automatisch umgebaute Alternativlösung wird akzeptiert, und in Live-Einsätzen scheitern fest eingetragene Werte überall. Vor dem Unterrichtseinsatz mussten aber zwei technische Lücken geschlossen werden: Schülercode konnte den Testrahmen umgehen (Punkte erschleichen, gesperrte Module erreichen), und ein nacktes `except:` um eine Endlosschleife ließ den Python-Kern hängen. Beide sind in Phase 3 behoben (Abschnitt 2, Status „behoben“). Offen bleiben didaktische Punkte (PRIMM-Lücken in Kapitel 0 und im Finale, drei Schwierigkeitssprünge) und der Praxistest mit echten Lernenden.

Stand nach Phase 3 (Abschnitt 6): Alle Pflichtprüfungen sind grün. Die E2E-Tests laufen auf allen 6 Browserprofilen ohne Fehler (63 bestanden, 9 gewollt übersprungen). Es gibt 0 Anfragen an fremde Server, und der Python-Kern ist lokal nach etwa 2 s bereit. Es gibt keinen offenen Blocker und keinen offenen schweren Befund.

---

## 2. Befundliste (nach Schwere)

Legende Status: **behoben** (Phase 3, Nachprüfung grün) · **offen** (Empfehlung, bewusst nicht geändert) · **Verdacht** (nicht vollständig nachgestellt)

### Blocker

Keine. Keine Musterlösung scheitert (0 Fehlschläge bei 51 Code-/Parsons-Missionen × 200 Seeds), kein Datenverlust gefunden, kein Datenschutzproblem gefunden. Der Hänger aus S-02 wäre im Browser ein Blocker, wenn es den harten Wachhund in `web/pep8_bridge.js` nicht gäbe. So kostet er „nur“ einen Neustart des Python-Kerns.

### Schwer

**S-01 · 2.6 Manipulation · Testrahmen aus dem Schülercode heraus umgehbar** — behoben
- Ort: `python/pep8_runtime/ausfuehrung.py` (`Lauf.starten`), betrifft jede Mission und das Lehrkraft-Werkzeug (gleiche Laufzeit).
- Nachstellen: `python qa/sicherheit_pruefen.py` (Vorher-Stand: `qa/ergebnisse/sicherheit_vorher.txt`). Schülercode sucht über `type.__subclasses__(object)` die Klasse `TestLauf` und ersetzt über `__init__.__globals__` die Funktion `_testmodul`, sodass `pruefe()` immer `None` liefert.
- Erwartet: Tests scheitern, gesperrte Module bleiben unerreichbar.
- Tatsächlich: Ein Programm ohne jede Lösung besteht den Live-Einsatz k01_m10. Die Manipulation wirkt auf **alle folgenden Läufe** im selben Worker nach. Über `_wrap_close.__init__.__globals__` ist das Modul `os` erreichbar (gesperrter Import umgangen); `eval`, `exec`, `getattr` mit zusammengesetztem Namen, `globals()`, `vars()` und `open()` waren frei verfügbar. `open('x.txt', 'w')` legte beim Test tatsächlich eine Datei an.
- Wie weit kommt man: volle Punktzahl im Live-Einsatz und gültige Signatur im Export, weil das Spiel selbst signiert. Bei der erneuten Ausführung im Lehrkraft-Werkzeug würde derselbe Trick ebenfalls greifen. Auffällig wäre nur der seltsame Code in der Codeansicht.
- Behebung: Vor dem Ausführen prüft die Laufzeit den Code mit `ast`. Gesperrt sind Attribute und Namen mit doppeltem Unterstrich (außer `__name__`) sowie `eval`, `exec`, `compile`, `getattr`, `setattr`, `delattr`, `vars`, `globals`, `locals`, `open`, `breakpoint` und `memoryview`. Zusätzlich werden diese Namen aus den Schüler-Builtins entfernt. Neue Erklärung `gesperrt` in `fehler.json` (de/en). Keine Mission verwendet einen dieser Namen (geprüft: alle Missionen bestehen weiter).
- Restrisiko: Eine Python-Sandbox innerhalb von Python ist nie vollständig dicht. Die Sperre hebt die Hürde von „ein Beitrag in einem Forum“ auf „echte Sicherheitsforschung“. Ehrlich bleibt: Wer seinen Zugangsschlüssel kennt, kann Exporte grundsätzlich selbst signieren (so auch dokumentiert in `core/export/export_service.gd`). Abhilfe dafür ist nur die erneute Ausführung plus Ähnlichkeitsprüfung im Lehrkraft-Werkzeug.

**S-02 · 2.5 Endlosschleifen · nacktes `except:` hebelt den Schrittzähler aus** — behoben
- Ort: `python/pep8_runtime/ausfuehrung.py` (`_lokal_trace`, `Abbruch`)
- Nachstellen:
  ```python
  while True:
      try:
          while True:
              x = 1
      except:
          pass
  ```
- Erwartet: nach 3000 Schritten Abbruch mit Erklärung „Endlosschleife“.
- Tatsächlich: Der Lauf hängt unbegrenzt (lokal > 60 s). Grund: Wirft die Trace-Funktion den `Abbruch`, schaltet Python das Tracing ab. Das nackte `except:` fängt den `Abbruch` (eine `BaseException`) ab, und die äußere Schleife läuft ungezählt weiter. Im Browser greift erst der harte Wachhund: Der Worker wird beendet und Pyodide komplett neu geladen (mehrere Sekunden, alle Variablen weg), und die Meldung lautet „Zeitlimit“ statt „Endlosschleife“. Kapitel 7 lehrt `try/except`, der Fall ist also realistisch. Dasselbe gilt für `except BaseException:` und `except (…, BaseException):`.
- Behebung: Vor dem Ausführen schreibt die Laufzeit per `ast` jedes nackte `except:` und jedes `BaseException` in `except` intern auf `Exception` um. Für Schülercode ändert sich dadurch nichts, aber `Abbruch` kommt immer durch. Die Zeilennummern bleiben erhalten.

**S-03 · 2.2 Rückmeldung · falsche Fachaussage bei falsch geschriebener Methode** — behoben
- Ort: `content/de/fehler.json` → `attribut_fehlt`, `python/pep8_runtime/fehler.py`
- Nachstellen: `name = "Zen"` / `print(name.uper())`
- Erwartet: „Die Methode uper gibt es für Texte (str) nicht. Meintest du upper?“
- Tatsächlich: „In Zeile 2 wird „uper“ bei einem Wert vom Typ str benutzt. **Diesen Typ gibt es so nicht.**“ Das ist fachlich falsch: Der Typ existiert, nur die Methode nicht. Einen Vorschlag gibt es nicht, obwohl Python selbst „Did you mean: 'upper'?“ liefert.
- Behebung: Text korrigiert (de/en), neuer Schlüssel `attribut_fehlt_vorschlag` mit „Meintest du …?“. Der Vorschlag wird per `difflib` aus den Attributen des Werts ermittelt.

**S-04 · 2.1 Hinweise · Hinweisstufe 3 im Live-Einsatz fin_m06 ist kein lauffähiger Code** — behoben
- Ort: `content/de/finale/missionen/fin_m06_live_stufe4_kernsensoren.json`
- Nachstellen: Live-Einsatz öffnen, alle drei Hinweise kaufen (60 Freigabepunkte) und Stufe 3 in den Startcode einfügen.
- Erwartet: Stufe 3 = Lösung, besteht die Tests.
- Tatsächlich: Die `for`-Zeile fehlt, und der Hinweis endet mit `except ValueError:` ohne Rumpf. Eingefügt ergibt das einen Syntaxfehler. Die Person bezahlt also Punkte für Code, der nicht läuft.
- Behebung: Stufe 3 enthält jetzt die vollständige Funktion.

**S-05 · 2.1 Lernreihenfolge · `is None` wird verwendet, aber nie eingeführt** — behoben
- Ort: `k07_m08_schreiben_sensorleser` (Musterlösung, Hinweis 2 und 3, Bausteinleiste `hoechster is None`)
- Nachstellen: `python qa/missionen_pruefen.py --nur k07_m08`, Spalte „vorgriff“
- Erwartet: Ein neuer Operator wird erklärt, bevor er gebraucht wird.
- Tatsächlich: Weder Kapiteltext noch Auftrag erklären `is`. Der Operator taucht nur in Hinweis 2 als fertige Bedingung auf.
- Behebung: Kurze Erklärung im Auftrag ergänzt („Ob eine Variable noch None ist, prüfst du mit is None …“).

**S-06 · 2.5 Speicherstand · beschädigter Spielstand geht still verloren** — behoben
- Ort: `core/game_state.gd` (`load_game`), `core/save/save_service.gd` (`load_file`)
- Nachstellen: `user://spielstand.json` durch ungültiges JSON ersetzen und das Spiel starten.
- Erwartet laut Auftrag: Kein Absturz, und ein Verlust wird klar gemeldet.
- Tatsächlich: Kein Absturz, aber das Spiel startet wortlos mit leerem Stand. Beim ersten Speichern wird die beschädigte Datei überschrieben, danach ist auch eine Rettung von Hand unmöglich.
- Behebung: `load_file` legt vor dem Überschreiben eine Sicherungskopie `spielstand_beschaedigt_<Zeit>.json` an (GUT-Test `test_beschaedigte_datei_wird_gesichert`). Start- und Profilbildschirm melden den Verlust jetzt deutlich (neue UI-Texte `start.spielstand_beschaedigt`, `profil.spielstand_beschaedigt`, de/en; Übersetzungsdateien per Godot-Import neu erzeugt) und verweisen auf „Spielstand sichern/laden“. Die Anzeige im Browser ist durch den E2E-Lauf nicht abgedeckt (siehe Abschnitt 6).

### Mittel

**M-01 · 2.1 Hinweise · Stufe 3 ist bei fünf weiteren Missionen keine vollständige Lösung** — behoben
- Orte: `fin_m02` (Fall „leere Liste“ fehlt: Stufe 3 eingesetzt liefert bei `[]` den Wert `True`, die Tests erwarten `False`), `k05_m06` (die `def`-Zeile mit dem zweiten Parameter fehlt), `k06_m07` (2 von 5 Ersetzungen), `k06_m08` (die `for`-Zeile fehlt), `k07_m08` (Schleife und `try` fehlen).
- Nachstellen: Prüfung „Zeilen der Lösung weder im Startcode noch in Hinweis 3“ (`qa/log.md`, 03:37)
- Erwartet laut Auftrag: „Hinweisstufe 3 (Lösung) besteht selbst alle Tests.“
- Behebung: Stufe 3 ist in allen fünf Missionen jetzt der vollständige Lösungscode.

**M-02 · 2.1 Mutationstest · abgeschriebene Ergebnisse bestehen in k01_m05, k01_m05b (und en/k01_m05)** — behoben
- Nachstellen: Mutant „fest“ in `qa/missionen_pruefen.py`. In k01_m05b besteht z. B. `gesamt = 20` ohne jede Rechnung, in k01_m05 besteht `reserve_energie = 75` / `print('Reserve jetzt: 75')`.
- Erwartet: Die Reparatur verlangt, den Typfehler zu beheben, und nicht, das Ergebnis einzutippen.
- Bewertung: Beides sind Simulator-Aufgaben ohne Zufallsdaten, daher nur Mittel. Die Fehlvorstellung „Text und Zahl“ wird so aber umgangen.
- Behebung: Die Tests verlangen jetzt, dass das Ergebnis aus den beiden Variablen berechnet wird, und geben sonst eine freundliche Meldung.

**M-03 · 2.3 Didaktik · f-String wird nur in Hinweis 2 erklärt** — behoben
- Ort: `k01_m09_schreiben_kuehlung`. Der Auftrag verlangt „mit einem f-String“, erklärt ihn aber nicht. Die Erklärung steht erst in Hinweis 2, und es ist die erste Stelle im Spiel, an der f-Strings vorkommen.
- Behebung: Ein Satz mit Beispiel im Auftrag ergänzt.

**M-04 · 2.3 PRIMM · Kapitel 0 und Finale durchlaufen nicht alle fünf Phasen** — offen
- Kapitel 0: nur predict → modify → make (es fehlen run und investigate). Finale: predict → investigate → 4× make (es fehlen run und modify; „make“ kommt ohne vorheriges „modify“).
- Bewertung: Für das Tutorial-Kapitel 0 und das Abschlusskapitel ist das vertretbar, widerspricht aber dem Auftrag („jedes Kapitel durchläuft alle fünf Phasen“) und `docs/didaktik.md` §1.
- Vorschlag: In Kapitel 0 eine kurze Run-/Investigate-Mission ergänzen (z. B. „Zeile anklicken: Welche Zeile gibt nichts aus?“, Kommentar). Im Finale vor Stufe 1 eine Modify-Aufgabe einschieben, oder die Abweichung in `didaktik.md` ausdrücklich begründen. Inhaltliche Neuplanung ist Sache der Autorin bzw. des Autors, deshalb nicht geändert.

**M-05 · 2.3 Schwierigkeitskurve · drei deutliche Sprünge** — offen
- `k02_m09` Live (+8 gegenüber k02_m08: vier Bedingungen, Tiefe 2 direkt nach einer Einzeiler-Aufgabe), `k04_m05` Modify (+8,5), `k06_m05` Modify (+9,5, neue Methode `startswith` plus Tiefe 3). Kurve und Werte: `qa/ergebnisse/didaktik.md`.
- Vorschlag: Im Praxistest (praxistest.md) diese drei Missionen gezielt beobachten. Gegebenenfalls eine Zwischenaufgabe einfügen oder Bausteine und Startcode stärker vorgeben.

**M-06 · 2.3 Dokumentation · `docs/didaktik.md` ist veraltet** — behoben
- Im Kopf steht „erster Entwicklungsdurchgang (Kapitel 0 und 1 spielbar)“. In der Fehlvorstellungstabelle stehen Kapitel 3, 4 und 5 noch als „geplant“. Die Tabelle in §4 beschreibt nur 11 Fehlvorstellungen, und zwar die von Kapitel 0 und 1 sowie drei damals geplante. Die Missionen nennen aber 51 verschiedene Fehlvorstellungen (Feld `fehlvorstellung`), und eine Zuordnung dieser 51 Schlüssel gab es in `didaktik.md` nicht.
- Behebung: Kopfzeile und die drei „geplant“-Zeilen mit den echten Missionen aktualisiert. In §4 steht zusätzlich die vollständige Tabelle aller 51 Schlüssel mit Missionsnummern und -titeln (automatisch aus den Inhalten erzeugt, Vorlage `qa/ergebnisse/didaktik.md`).

**M-07 · 2.3 Quellen · Angaben in `docs/didaktik.md`** — teilweise behoben
- KMK-EPA Informatik ohne Datum: richtig ist „Beschluss vom 1.12.1989 i. d. F. vom 5.2.2004“ (ergänzt).
- Bestätigt per Websuche: Denny, Luxton-Reilly & Carpenter (2014), S. 273–278; Ericson, Margulieux & Rick (2017), S. 20–29; GI (2008), LOG IN 28 (150/151). Für diese drei wurde der Vermerk „zu prüfen“ entfernt.
- Nicht bestätigt (Vermerk bleibt): GI (2016), Heftnummer 183/184. Gefunden wurde nur „LOG IN 36, Beilage, Beschluss vom 29.01.2016“. Becker et al. (2019), Seiten 177–210; die Autorenliste schwankt je nach Quelle zwischen 10 und 12 Personen. Sorva (2012), Anhang.
- Die übrigen 16 Angaben (u. a. Sentance et al. 2019; Lister et al. 2004; Sweller 1988; Hattie & Timperley 2007; Qian & Lehman 2017) stimmen nach meinem Kenntnisstand in Autoren, Jahr, Titel und Fundstelle. Einzeln per Websuche wurden sie aus Zeitgründen nicht geprüft.

**M-09 · 2.6 Datenschutz · frei eingegebener Rufname wurde exportiert** — behoben
- Ort: `core/game_state.gd` (`export_payload`). Im freien Spiel ohne Schlüssel wählt man einen Rufnamen. Der Hinweis lautet nur „kein echter Name nötig“, er schließt einen echten Namen also nicht aus. Der Rufname landete in jeder Exportdatei für die Lehrkraft, obwohl das Konzept „nur Pseudonyme“ verlangt und das Lehrkraft-Werkzeug das Feld nirgends nutzt.
- Behebung: Das Feld wird nicht mehr exportiert, lokal bleibt es für die Anrede. Der Hinweis lautet jetzt „Bitte nicht deinen echten Namen, sondern einen Fantasienamen“ (de/en).

**M-10 · 2.6 Lehrkraft-Werkzeug · Exporte älterer Spielversionen fallen nicht auf** — offen
- Ort: `core/game_state.gd` (`GAME_VERSION = "0.1.0"`, seit Projektbeginn unverändert), `teacher/web/lehrkraft.js:520` (zeigt die Version nur als Text an).
- Nachstellen: Ein Export von vor einer Inhaltsänderung (z. B. vor diesem QA-Durchgang mit den geänderten Tests von k01_m05) wird ohne Warnung angenommen. Die erneute Ausführung nutzt die **aktuellen** Tests, das Ergebnis kann also vom Spiel abweichen.
- Vorschlag: Die Build-Kennung (`build/web/build.json`) oder einen Hash der Inhalte in den Export schreiben. Das Lehrkraft-Werkzeug warnt dann bei einer Abweichung.

**M-11 · 2.6 Ähnlichkeit · Quote falscher Treffer** — offen (Information)
- `python qa/lehrkraft_pruefen.py`: Abgeschriebener Code (umbenannte Variablen, andere Kommentare und Leerzeilen) wird bei Schwelle 90 % in **43/43** Missionen erkannt. Unabhängige, anders gebaute richtige Lösungen (while statt for, Zwischenvariable) werden in **1 von 8** Fällen (12 %) als ähnlich markiert, ohne den Vermerk „nahe Musterlösung“: k07_m05, Ähnlichkeit 0,94.
- Bewertung: Die Stichprobe ist klein, und die Alternativen sind aus der Musterlösung abgeleitet, also eher zu ähnlich als echte Schülerlösungen. Bei kurzen Aufgaben ist hohe Ähnlichkeit normal. Das Werkzeug kennzeichnet sie deshalb mit „nahe Musterlösung“.
- Vorschlag: Im Lehrkraft-Werkzeug einen Satz ergänzen: „Hohe Ähnlichkeit ist ein Anlass für ein Gespräch, kein Beweis.“ Echte Klassendaten im Praxistest auswerten.
- Signaturen: Geänderte Punktzahl, geänderte Schüler-ID und ausgetauschter Code ergeben jeweils „ungültig“, eine entfernte Signatur ergibt „unsigniert“. Eine umbenannte Datei wird über den Payload zugeordnet (vorhandener Unittest).

**M-08 · 2.3 Lernsituation · „zwei eigene Versuche“ ließen sich mit Leerzeilen erfüllen** — behoben
- Ort: `core/learning/mission_session.gd` (`_evaluate`). Als neuer Versuch zählte jeder Lauf, dessen Code sich irgendwie vom vorigen unterschied. Eine eingefügte Leerzeile in der Mitte reichte. So war die Lösung (Stufe 3) nach zwei Klicks frei, ohne eigenen Versuch.
- Behebung: Verglichen wird jetzt der Code ohne Leerzeilen, Kommentarzeilen und Leerzeichen am Zeilenende (`MissionSession.code_essence`, GUT-Test). Der erste Lauf des Startcodes zählt weiterhin als Versuch. So ist es im vorhandenen E2E-Test „Lösungssperre“ ausdrücklich festgelegt, und diese Entwicklerentscheidung bleibt unverändert.

### Gering

**G-01 · 2.2 · Endlose Rekursion markiert die `def`-Zeile statt der Aufrufzeile** — behoben
- `def f(n):` / `    return f(n + 1)` / `f(1)` → Zeile 1 statt 2. Jetzt wird die häufigste Zeile im Traceback markiert (der rekursive Aufruf).

**G-02 · 2.1 · fin_m03: Grenze Geschwindigkeit 121 ungetestet** — behoben
- Mutant `geschwindigkeit <= 121` überlebt. Randfall „5000, Signal 60, Geschwindigkeit 121“ ergänzt.

**G-03 · 2.5 · Desktop-Laufzeit ohne Speichergrenze** — Verdacht
- `x = "a" * (10**10)` legt lokal 10 GB an (1,2 s, kein Fehler). Im Browser begrenzt WebAssembly den Speicher (MemoryError → Erklärung `speicher`); das konnte nicht im Browser nachgestellt werden. Der Desktop-Runner ist laut Kopfkommentar nur für die Entwicklung gedacht.

**G-04 · 2.1 Vorhersage · Freitext-Toleranz bei Listen** — behoben (vorsorglich)
- `Prediction.matches` lehnte `[1,2]` gegenüber `[1, 2]` und `["a"]` gegenüber `['a']` ab. Zurzeit hat keine Freitext-Vorhersage ein Listenziel (k01_m02 und k03_m01 fragen nach Zahlen), heute also ohne Wirkung. Behoben: Bei Listen sind Leerzeichen an Kommas und Klammern sowie die Art der Anführungszeichen egal. Leerzeichen *in* Texten, die Reihenfolge und die Groß-/Kleinschreibung (`true` ≠ `True`) bleiben streng, weil das didaktisch gewollt ist (GUT-Test `test_listen_tolerant`).

**G-06 · 2.8 Barrierearmut · Rahmenfarbe mit wenig Kontrast** — offen
- `python qa/kontrast_pruefen.py`: Alle Textfarben (inkl. Typfarben der Variablen) erreichen auf allen Hintergründen mindestens 5,5:1 (WCAG AA: 4,5:1). Nur die Rahmenfarbe `c_border` (#2d4268) liegt auf den Panels bei 1,5:1. Wo der Rahmen allein ein Eingabefeld oder einen Knopf abgrenzt, verlangt WCAG 1.4.11 mindestens 3:1. Der Hochkontrastmodus (weiße Rahmen) behebt das. Vorschlag: Rahmen im Standarddesign aufhellen (z. B. #5a76a8). Typen werden nie nur über die Farbe gezeigt, es gibt immer ein Symbol (`#`, `Aa`, `✓✗` …).

**G-07 · 2.7 Lokalisierung · drei feste deutsche Texte im Startbildschirm** — offen
- `game/screens/boot_screen.gd:46–50`: „Lade Stationsdaten …“, „FEHLER: …“ und „Die Inhalte konnten nicht geladen werden …“ laufen nicht über das Übersetzungssystem. Das ist teilweise begründet, weil sie erscheinen, bevor die Sprache geladen ist. „Lade Stationsdaten“ könnte aber zweisprachig sein. Sonst wurden keine festen UI-Texte gefunden (Suche nach Textzuweisungen ohne `Ui.t`).

**G-05 · 2.1 Mutationstest · Ausgaben werden oft nicht geprüft** — kein Handlungsbedarf
- In 14 Missionen überlebt das Weglassen der letzten `print`-Zeile. Die Aufträge verlangen dort aber Werte in Variablen, keine Ausgabe (geprüft je Auftragstext). Wo eine Ausgabe verlangt ist (k01_m05, k01_m09), prüfen die Tests sie.

---

## 3. Übersichtstabellen

### 3.1 Seed- und Mutationstests je Mission

Vollständige Rohdaten: `qa/ergebnisse/missionen.json`, Tabelle: `qa/ergebnisse/missionen_vorher.txt` / `missionen_nachher.txt`.

| Kennzahl | Wert |
|---|---|
| Missionen gesamt (de + en) | 75 (24 Vorhersage-/Klickaufgaben, 51 Code-/Parsons-Aufgaben) |
| Musterlösungen × 200 Seeds | 51 × 200 = 10 200 Läufe, **0 Fehlschläge** |
| automatisch erzeugte Fehllösungen (Mutanten) | 648, davon 618 abgelehnt (95,4 %), je Mutant 4 Seeds |
| überlebende Mutanten | 30 – davon 15 „Ausgabezeile weggelassen“ (G-05, Auftrag verlangt keine Ausgabe), 10 gleichwertig (z. B. `range(0, …)` bei Multiplikation, `>=` beim Maximum, `except: pass` statt `return None`, k00_m02 fester Text ist die Aufgabe), 4 echte Testlücken behoben (M-02 ×3, G-02), 1 in Parsons-Zeile (k02_m07, Zahl für Lernende nicht änderbar) |
| „print statt return“ (ab Kapitel 5) | alle abgelehnt außer k07_m03 (gleichwertig: Funktion liefert dort ohnehin None) |
| „fest eingetragen“ in **Live-Einsätzen** | 11/11 abgelehnt |
| alternative richtige Lösungen (umbenannt, while statt for, Zwischenvariable, Kommentare) | 84 Varianten, je 20 Seeds, **alle akzeptiert** |
| Schrittlimit | höchster Verbrauch 174 von 3000 (k03_m08); alle Musterlösungen < 6 % des Limits |
| Parsons | 7/7 lösbar, 0 Ablenker versehentlich richtig (an jeder Position geprüft), gültige Nachbartausche werden über die Tests akzeptiert |
| Vorhersagen | 19; bei allen Auswahlaufgaben passt genau eine Option zum echten Ergebnis (Projektprüfer, Code tatsächlich ausgeführt) |

### 3.2 PRIMM-Abdeckung

Siehe `qa/ergebnisse/didaktik.md` (automatisch). Kurzfassung:

| Kapitel | P | R | I | Mo | Ma | Live | Befund |
|---|---|---|---|---|---|---|---|
| 0 Erwachen | ✓ | – | – | ✓ | ✓ | – | M-04 |
| 1 Notstrom | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | |
| 2 Radar | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | |
| 3 Abwehr | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | |
| 4 Mutterschiff | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | |
| 5 Werkzeugkasten | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | |
| 6 Daten-Forensik | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | |
| 7 Sensordaten | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | |
| Finale | ✓ | – | ✓ | – | ✓ | 4× | M-04 |

### 3.3 Fehlvorstellungen → Missionen

Alle 11 Fehlvorstellungen aus `docs/didaktik.md` §4 werden von mindestens einer Mission adressiert. „print statt return“ (k05_m03, k05_m04), „Index ab 1“ (k04_m01, k04_m04) und „off by one“ (k03_m05, k03_m08) sind inzwischen gebaut und nicht mehr „geplant“. Jede Mission nennt eine Fehlvorstellung (51 verschiedene Schlüssel). Die vollständige Zuordnung steht in `qa/ergebnisse/didaktik.md`.

### 3.4 Schwierigkeitskurve

Siehe `qa/ergebnisse/didaktik.md` (Balken je Mission, markierte Sprünge und Plateaus). Sprünge: k02_m09, k03_m07, k04_m05, k04_m09, k05_m08, k06_m05, k06_m08, k07_m07, k07_m08, fin_m05. Die drei größten (≥ +8) stehen in M-05. Die übrigen liegen an Live- und Make-Aufgaben am Kapitelende, wo ein Anstieg gewollt ist.

### 3.5 Browser-Matrix

| Profil | Art | Ergebnis |
|---|---|---|
| Chrome (Desktop) | Playwright Chromium | ✓ 11 bestanden, 1 übersprungen, 0 Fehler |
| Firefox (Desktop) | Playwright Firefox | ✓ 11 bestanden, 1 übersprungen, 0 Fehler |
| Safari (macOS) | **Emulation**: Playwright WebKit unter Windows | ✓ 11 bestanden, 1 übersprungen, 0 Fehler |
| Chrome Android | **Emulation**: Chromium, Pixel 7 | ✓ 10 bestanden, 2 übersprungen, 0 Fehler |
| Safari iOS | **Emulation**: WebKit, iPhone 15 | ✓ 10 bestanden, 2 übersprungen, 0 Fehler |
| Tablet | **Emulation**: WebKit, iPad | ✓ 10 bestanden, 2 übersprungen, 0 Fehler |
| Edge | nicht getrennt geprüft (Chromium-Basis wie Chrome) | – |

Stand: Build 03:59:48 mit allen Behebungen. Übersprungen wird nur, was für das Gerät nicht gilt (siehe Abschnitt 6). Die E2E-Suite blockiert keine Anfragen, zeichnet aber jede Anfrage an fremde Hosts auf und erwartet null (`tests/e2e/spiel.spec.mjs:126`). Sie sammelt außerdem `pageerror`-Ereignisse.

### 3.6 Rückmeldung bei Anfängerfehlern

36 Fälle (33 ursprüngliche und 3 für die neue Sperre), Tabelle mit den echten deutschen Erklärungstexten: `qa/ergebnisse/rueckmeldung.md`. Vorher 30/33 korrekt (S-03, G-01, G-03), nachher 36/36. Bewertung der Texte: Sie sind kurz, in Du-Form und nennen die Zeile. Fachbegriffe wie „Typ str“ setzen Kapitel 1 voraus. Keiner der Texte verrät die Lösung, sie geben nur die Richtung vor. „Meintest du …?“ kommt bei Tippfehlern in Variablen, bei Groß-/Kleinschreibung und jetzt auch bei Methoden.

---

## 4. Was nicht geprüft werden konnte (und warum)

Der Prüfzeitraum war auf eine Stunde begrenzt. Dadurch blieb Folgendes offen:

- **Echte Geräte:** kein Mac, kein iPhone, kein Android-Gerät. Nur Playwright-Emulation; WebKit unter Windows ist nicht identisch mit Safari.
- **Ladezeiten:** nur lokal ohne Netzwerkdrosselung gemessen (Abschnitt 6). **Speicherverlauf** über ein ganzes Kapitel im Browser: nicht gemessen. Der Speicher nach 20 Abbrüchen wurde nur in der Python-Laufzeit geprüft, ohne Browser. Messwerte gibt es nur, wenn `psutil` installiert ist.
- **Speicherstand:** Beschädigte Datei per Code-Durchsicht und neuem GUT-Test geprüft (S-06). Eine ältere Speicherversion wurde nur per Code-Durchsicht geprüft: `from_dict` ergänzt fehlende Felder mit Standardwerten. Falsche Typen (z. B. `missionen` als Liste) würden ungeprüft übernommen (Verdacht, nicht nachgestellt). Gelöschter Browserspeicher wurde nicht im Browser getestet.
- **Lehrkraft-Werkzeug:** Die Bedienoberfläche wurde nur über die vorhandene E2E-Prüfung (`lehrkraft.spec.mjs`) getestet. „Gleiche Ergebnisse im Werkzeug wie im Spiel“ ist gegeben, weil beide dieselbe Python-Laufzeit mit demselben Seed nutzen (`lehrkraft.py` schickt eine normale Testanfrage). Ein eigener Vergleich über alle Musterlösungen im Browser wurde nicht gemacht.
- **Pseudo-Sprache (+40 % Textlänge), Tastaturbedienung, Schriftskalierung, Bedienung auf dem kleinsten Bildschirm:** nicht geprüft. Nur die vorhandene E2E-Prüfung „Layout passt sich an (Smartphone: Reiter)“ und `mobile_input.spec.mjs` laufen mit. WCAG-Kontraste wurden nur rechnerisch aus der Farbpalette geprüft (G-06), nicht am gerenderten Bild.
- **Texte (Verständlichkeit, per Skript `qa/texte_pruefen.py`):** 782 Sätze aus den deutschen Missionsaufträgen und Text-Hinweisen (ohne Story und Oberfläche), im Schnitt 7,1 Wörter. Nur 2 Sätze haben mehr als 20 Wörter (k02_m07 und k03_m05, je 22), beide noch gut lesbar. Die Begriffe sind einheitlich: „Variable“ 20-mal, nie „Speicher“ oder „Kiste“. „Werkzeug“ (19) wird in Kapitel 5 als Bild für „Funktion“ (16) eingeführt („Pips Werkzeugkasten: halbfertige Funktionen“). „String“ steht 3-mal neben 34-mal „Text“, das ist vertretbar. Ergebnis: `qa/ergebnisse/texte.md`.
- **Texte (Rechtschreibung, gendergerechte Ansprache):** nur Stichproben. Die Namen von Story und Welt wurden per Skript auf Einheitlichkeit geprüft: PEP-8, ZEN, Dr. Pip, Anaconda-Syndikat, Freigabestufe, Simulator, Live-Einsatz, alle einheitlich. Die Zen-of-Python-Zitate stimmen wörtlich (5 Zitate).
- **Story-Zeitlinie** und Überspringbarkeit: nicht systematisch geprüft.

## 5. Praxistest

Leitfaden: [praxistest.md](praxistest.md). Automatische Prüfungen ersetzen ihn nicht.

## 6. Nachprüfung nach Phase 3

Nach allen Behebungen erneut ausgeführt: `python qa/alle_pruefungen.py` am 11.12.2026 um 04:05 Uhr. Die vollständige Ausgabe steht in `qa/ergebnisse/alle_pruefungen_nachher.txt`. **Ergebnis: alle Pflichtprüfungen grün (Exit-Code 0).**

| Prüfung | vorher (03:31–03:45) | nachher |
|---|---|---|
| Python-Unittests | 43 OK | 47 OK (+4 Schutztests) |
| Inhaltsprüfer | 75 Missionen, 0 Probleme | 75 Missionen, 0 Probleme |
| GUT (Godot) | 44/44 | 47/47 (+3 Tests: Sicherung, Listen-Vorhersage, Leerzeilen-Versuch) |
| Musterlösungen über 200 Seeds | 0 Fehlschläge | 0 Fehlschläge |
| Mutanten abgelehnt | 618 / 648 (95,4 %) | 622 / 648 (96,0 %); die 26 übrigen sind gleichwertig oder ändern nur die Ausgabe (siehe 3.1) |
| Alternativlösungen akzeptiert | 84 / 84 | 84 / 84 |
| Vorgriffe auf noch nicht eingeführte Konzepte | 3 (k01_m09 zweimal → M-03, k07_m08 → S-05) | 0 |
| Parsons | 7/7 lösbar, kein Ablenker versehentlich richtig | unverändert |
| Rückmeldung Anfängerfehler | 30 / 33 | 36 / 36 (3 neue Fälle für die Sperre) |
| Sicherheit/Manipulation | 14 Verstöße | 0 Verstöße |
| Lehrkraft-Werkzeug | 43/43 erkannt, 1/8 Fehltreffer, 4/4 Signaturfälschungen erkannt | unverändert (M-11 offen) |
| Kontraste | Text ≥ 4,5:1, Rahmen 1,5:1 | unverändert (G-06 offen) |
| Didaktik-Tabellen (nur Bericht) | Kapitel 0 und Finale mit PRIMM-Lücken | unverändert (M-04 offen) |

### E2E im Browser

`npm run build` (03:59:48, Exit 0, `qa/ergebnisse/build.log`) und danach Playwright auf allen 6 Profilen (`qa/ergebnisse/e2e.log`). Der Build enthält alle Behebungen: Keine Datei in `content/`, `python/`, `core/` oder `game/` ist jünger als `build/web/index.pck`.

**Ergebnis: 63 bestanden, 0 fehlgeschlagen, 9 übersprungen (36,4 min).** Die 9 übersprungenen Tests sind laut Testcode gewollt: Das Lehrkraft-Werkzeug wird nur am Desktop geprüft, und Touch-Eingabe und Tastatur-Eingabe haben je einen eigenen Test für ihre Geräteart. Je Profil läuft dabei der komplette Durchlauf „Kapitel 0 bis 7 und Finale durchspielen, signierte Abgabe“, also die Musterlösungen aller Missionen im echten Browser. Außerdem laufen jeweils der Englisch-Test, das Layout, die Laufzeit-Prüfung (Rundweg, Spur, Fehler, Endlosschleifen) und null Anfragen an fremde Hosts.

Zwei frühere Läufe wurden abgebrochen, weil danach noch Behebungen kamen. Bis zum Abbruch gab es keine Fehler (Logs `e2e_alter_build_abgebrochen.log`, `e2e_zwischenstand_abgebrochen.log`).

### Ladezeiten

`node qa/ladezeit.mjs` gegen den lokalen Build (Chromium, Playwright, `qa/ergebnisse/ladezeit.json`):

| | Engine bereit | Python-Kern bereit |
|---|---|---|
| erster Start (leerer Cache) | 1,0 s | 1,9 s |
| zweiter Start (Cache) | 0,6 s | 1,9 s |

Externe Anfragen: **0** (Pyodide und alle Inhalte kommen vom eigenen Server). Einschränkung: Gemessen wurde lokal ohne Netzwerkdrosselung. Über eine Schul-WLAN-Leitung dauert der erste Start wegen der Pyodide-Dateien (mehrere MB) deutlich länger, das wurde nicht simuliert. Die Marke „Inhalte geladen“ wurde beim ersten Start nicht erfasst (Wert leer), deshalb fehlt sie in der Tabelle.

### Gesamtstand

Nach Phase 3 gibt es keinen offenen Blocker und keinen offenen schweren Befund. Alle 6 schweren Befunde (S-01 bis S-06) sind behoben und durch Tests abgesichert. | Schwere | gesamt | behoben | offen |
|---|---|---|---|
| Blocker | 0 | – | – |
| Schwer | 6 | 6 | 0 |
| Mittel | 11 | 7 | 4: M-04, M-05, M-10, M-11 (Information); dazu M-07 teilweise behoben |
| Gering | 7 | 3 | 2: G-06, G-07; G-03 Verdacht, G-05 kein Handlungsbedarf |

Die offenen Punkte brauchen inhaltliche Entscheidungen (PRIMM-Abfolge, Schwierigkeit, Gestaltung) oder sind nur Hinweise.
