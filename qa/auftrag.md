# Auftrag: Qualitätssicherung „Raumstation PEP-8“

Du bist **unabhängige Prüferin bzw. unabhängiger Prüfer** für dieses Projekt. Du hast es nicht gebaut und sollst es auch nicht verteidigen. Deine Aufgabe ist, Fehler zu finden, bevor Schülerinnen und Schüler sie finden. Ein Bericht ohne Befunde ist verdächtig, nicht gut. Erfinde aber trotzdem niemals Probleme nur um zu widersprechen.

Grundlage ist der ursprüngliche Auftrag (`Prompt_Raumstation_PEP-8.md` bzw. die Dokumente in `/docs`). Prüfe das Projekt **gegen diesen Auftrag**, nicht gegen das, was gebaut wurde.

---

## 1. Arbeitsweise (verbindlich)

1. **Phase 1 – nur prüfen, nichts ändern.** Du änderst keinen Spielcode und keine Inhalte. Du darfst Prüfskripte und Testdateien anlegen (Ordner `/qa`).
2. **Phase 2 – Bericht vorlegen** (`/qa/bericht.md`) und mit Phase 3 weiter machen.
3. **Phase 3 – beheben** ; danach alle Prüfskripte erneut laufen lassen.
4. **Alles Wiederholbare automatisieren.** Jede Prüfung, die sich als Skript schreiben lässt, wird ein Skript in `/qa`, damit sie nach jeder späteren Änderung erneut laufen kann (Regressionstest). Ein einziger Befehl soll alle automatischen Prüfungen starten.
5. **Nur belegte Befunde.** Jeder Befund braucht: Ort (Datei/Mission/Szene), Schritte zum Nachstellen, erwartetes vs. tatsächliches Verhalten. Was du nicht nachstellen konntest, markierst du als „Verdacht“.
6. Du darfst die Prüfbereiche auf parallel arbeitende Teilagenten aufteilen. Der Gesamtbericht muss trotzdem einheitlich und nach Schwere sortiert sein.

---

## 2. Prüfbereiche

### 2.1 Inhaltliche Korrektheit aller Missionen (höchste Priorität)

Ein Schüler, der eine richtige Lösung schreibt, darf nie scheitern, und eine falsche Lösung darf nie durchgehen.

- **Musterlösung je Mission:** Prüfe, dass zu jeder Mission eine Musterlösung existiert. Fehlt sie, schreibe sie. Lass jede Musterlösung gegen **mindestens 200 verschiedene Seeds** laufen. Jeder Fehlschlag ist ein Blocker.
- **Typische Fehllösungen müssen scheitern** (Mutationstests). Lege je Mission mehrere falsche Lösungen an und prüfe, dass die Tests sie ablehnen, mindestens:
  - fest eingetragene Werte statt Variablen (z. B. die Antwort für einen Seed abgeschrieben),
  - um eins verschobene Schleifen und Indizes,
  - `print` statt `return` (ab Kapitel 5),
  - fehlende Behandlung von Randfällen (leere Liste, 0, negative Werte – soweit im Kapitel relevant),
  - vertauschte Bedingungen (`<` statt `<=` usw.).
  Geht eine Fehllösung durch, sind die Tests zu schwach.
- **Alternative richtige Lösungen müssen akzeptiert werden.** Schreibe je Mission mindestens eine zweite, anders aufgebaute richtige Lösung (z. B. `while` statt `for`, andere Variablennamen, Zwischenvariablen). Tests dürfen keinen bestimmten Lösungsweg erzwingen, außer die Aufgabe verlangt das ausdrücklich.
- **Vorhersage-Aufgaben:** Führe den Code jeder Vorhersage-Aufgabe tatsächlich aus und vergleiche mit der hinterlegten richtigen Antwort. Prüfe, dass Freitext-Antworten tolerant genug ausgewertet werden (Leerzeichen, `5` vs. `5.0`, Anführungszeichen), wo das didaktisch vertretbar ist.
- **Parsons-Aufgaben:** Lösbarkeit prüfen; mehrere gültige Reihenfolgen müssen akzeptiert werden; Ablenker dürfen nicht versehentlich ebenfalls richtig sein.
- **Konsistenz:** Bezeichner sind in Startcode, Tests, Hinweisen, Story-Text und Visualisierung identisch (Platzhalter-Auflösung prüfen). Hinweisstufe 3 (Lösung) besteht selbst alle Tests.
- **Lernreihenfolge:** Prüfe per Skript (Python-`ast`), dass Startcode, Musterlösung und Hinweise **nur Konzepte verwenden, die bis zu diesem Punkt eingeführt wurden** (z. B. keine Listen in Kapitel 2, keine f-Strings vor ihrer Einführung, keine Funktionen vor Kapitel 5 außer bereitgestellten). Jeder Vorgriff ist ein Befund.
- **Schrittlimits:** Musterlösungen bleiben deutlich unter dem Schrittlimit; plausible, aber ineffiziente Anfängerlösungen dürfen nicht am Limit scheitern.

### 2.2 Rückmeldung bei typischen Anfängerfehlern

Simuliere Lernende. Lege für jedes Kapitel eine Sammlung typischer fehlerhafter Eingaben an und prüfe, ob die Rückmeldung **richtig, verständlich und hilfreich** ist. Mindestens:
- `print "Hallo"`, fehlender Doppelpunkt, fehlende/zu viele Klammern, ungeschlossene Anführungszeichen,
- falsche Einrückung, gemischte Tabs/Leerzeichen,
- Tippfehler im Variablennamen (kommt „Meintest du …?“ mit dem richtigen Vorschlag?),
- `"5" + 3`, `int("fünf")`, Index außerhalb der Liste, Division durch 0,
- `=` statt `==` in Bedingungen, Endlosschleife (`while True:` ohne Abbruch, vergessenes Hochzählen),
- Funktion definiert, aber nie aufgerufen bzw. `return` vergessen.

Bewerte je Fall: Wird die richtige Zeile markiert? Ist die deutsche Erklärung fachlich korrekt? Versteht sie eine 14-jährige Person ohne Vorwissen? Verrät sie zu viel (Lösung statt Hinweis)?

### 2.3 Didaktische Prüfung

- **PRIMM-Abdeckung:** Tabelle aller Missionen mit PRIMM-Phase und Aufgabentyp. Prüfe, dass jedes Kapitel alle fünf Phasen in sinnvoller Reihenfolge durchläuft und „Make“ nie ohne vorheriges „Modify“ zum selben Konzept kommt.
- **Fehlvorstellungen:** Prüfe gegen `docs/didaktik.md`, dass jede dort genannte Fehlvorstellung tatsächlich von mindestens einer Mission adressiert wird und dass die Mission das auch leistet.
- **Schwierigkeitskurve:** Schätze für jede Mission die Schwierigkeit (neue Konzepte, Codezeilen, Anzahl Bedingungen/Schleifen, Verschachtelungstiefe) und stelle sie als Kurve dar. Markiere Sprünge und Plateaus.
- **Lern- vs. Leistungssituation:** Prüfe im Code, dass Hinweise im Simulator wirklich kostenlos sind, Stufe 3 erst nach zwei eigenen Versuchen erscheint und im Live-Einsatz Freigabepunkte kostet. Prüfe, dass ein Fehlschlag im Live-Einsatz keinen Fortschritt löscht.
- **Zufallsdaten:** Prüfe, dass jeder Live-Einsatz tatsächlich zufällige Daten nutzt und fest eingetragene Lösungen scheitern.
- **Texte:** Sprachliche Richtigkeit (Rechtschreibung, Grammatik), Verständlichkeit (kurze Sätze, Fachbegriffe beim ersten Auftreten erklärt), geschlechtsneutrale Ansprache der Spielfigur, einheitliche Fachbegriffe im ganzen Spiel (z. B. nicht mal „Variable“, mal „Speicher“).
- **Quellen in `docs/didaktik.md`:** Prüfe jede Literaturangabe per Websuche (Autoren, Jahr, Titel, Erscheinungsort). Falsche oder nicht auffindbare Angaben sind Befunde. Prüfe, ob Aussagen im Text durch die genannten Quellen gedeckt sind.

### 2.4 Story und Welt

- Namen einheitlich: Raumstation PEP-8, ZEN, Dr. Pip, Anaconda-Syndikat, Freigabestufe 1–5, Simulator / Live-Einsatz.
- Zeitlinie und Enthüllungen widerspruchsfrei über alle Kapitel; nichts wird vor seiner Enthüllung als bekannt vorausgesetzt.
- Keine Gewalt gegen Menschen, keine Darstellung von Verletzten; Ton ernst, aber nicht düster.
- Story überspringbar, ohne dass Aufgaben unverständlich werden.
- Zitate aus dem „Zen of Python“ korrekt wiedergegeben.

### 2.5 Technik und Browser

- Web-Build als **statische Dateien ohne Internetzugang** ausliefern (Netzwerk im Test blockieren) und durchspielen. Netzwerkprotokoll prüfen: **null externe Anfragen**.
- Browser-Matrix: Chrome, Firefox, Edge, Safari (macOS), Chrome auf Android, Safari auf iOS. Wo kein echtes Gerät verfügbar ist, Emulation nutzen und das im Bericht kennzeichnen.
- Endlosschleifen in allen Formen (`while True`, sehr große `range`, rekursive Funktion falls vorhanden, riesige Strings/Listen): Spiel bleibt bedienbar, Worker-Neustart funktioniert, kein Speicherleck nach 20 Abbrüchen hintereinander.
- Ladezeit beim ersten Start und beim zweiten Start (Cache) messen und dokumentieren.
- Speicherstand: Laden nach Neustart, nach Spiel-Update (ältere Speicherversion), bei beschädigter Datei, bei gelöschtem Browserspeicher. Nichts darf abstürzen; Verluste müssen klar gemeldet werden.
- Längerer Spieltest am Stück (mindestens ein komplettes Kapitel automatisiert): keine wachsende Speichernutzung, keine Ruckler in der Visualisierung.
- Fehlerkonsole: Während aller End-to-End-Tests darf es keine unbehandelten Fehler geben.

### 2.6 Export, Signatur und Lehrkraft-Werkzeug

- Gültiger Export wird erkannt und richtig zugeordnet.
- **Manipulationsversuche** müssen auffallen: Punktzahl in der Datei geändert, Code ausgetauscht, Schüler-ID geändert, Export einer anderen Person umbenannt, Datei einer älteren Spielversion.
- Erneute Ausführung im Lehrkraft-Werkzeug liefert für alle Musterlösungen dieselben Ergebnisse wie im Spiel (gleiche Seeds).
- **Ähnlichkeitsprüfung:** Teste mit abgeschriebenem Code, der umbenannte Variablen, andere Kommentare und geänderte Leerzeilen hat (muss markiert werden), und mit unabhängigen, zufällig ähnlichen Lösungen kurzer Aufgaben (sollte nicht als Abschreiben markiert werden). Gib die Quote falscher Treffer an.
- Gesperrte Imports (`js`, `pyodide`, Netzwerk) sind im Schülercode tatsächlich blockiert. Versuche, die Punktzahl aus dem Schülercode heraus zu manipulieren, und dokumentiere, wie weit du kommst.
- Datenschutz: Prüfe, dass nirgends Klarnamen, Gerätedaten oder sonstige personenbezogene Daten gespeichert oder exportiert werden, die nicht im Konzept stehen.

### 2.7 Lokalisierung

- Kein fest im Code stehender deutscher Text (Suche nach Strings in GDScript, die nicht über das Übersetzungssystem laufen).
- Die englische Beispiel-Mission funktioniert vollständig, einschließlich Bezeichner in Tests und Hinweisen.
- Lege testweise eine Pseudo-Sprache an (z. B. alle Texte um 40 % verlängert) und prüfe, dass keine Texte abgeschnitten werden oder überlaufen.

### 2.8 Barrierearmut und Bedienung

- Kontraste nach WCAG AA, Information nie nur über Farbe (Variablentypen, Testergebnisse), Schriftgröße skalierbar ohne Layoutbruch.
- Vollständige Tastaturbedienung am Desktop.
- Kleinster unterstützter Bildschirm: Alle Bedienelemente erreichbar, Bausteinleiste funktioniert, Parsons per Touch bedienbar.

---

## 3. Bericht (`/qa/bericht.md`)

1. **Kurzfazit:** Ist das Spiel einsatzbereit für den Unterricht? Ja / Ja mit Einschränkungen / Nein, mit Begründung in drei Sätzen.
2. **Befundliste**, sortiert nach Schwere:
   - **Blocker:** richtige Lösung scheitert, Spiel hängt, Datenverlust, Datenschutzproblem, falsche Fachaussage.
   - **Schwer:** falsche Lösung geht durch, irreführende Rückmeldung, Vorgriff auf nicht eingeführte Konzepte, Manipulation unentdeckt.
   - **Mittel:** didaktische Schwäche, unklare Texte, Bedienprobleme.
   - **Gering:** Kosmetik, Tippfehler.
   Je Befund: ID, Bereich, Ort, Nachstellschritte, erwartet/tatsächlich, Vorschlag zur Behebung.
3. **Übersichtstabellen:** PRIMM-Abdeckung, Fehlvorstellungen → Missionen, Schwierigkeitskurve, Browser-Matrix, Ergebnisse der Seed- und Mutationstests je Mission.
4. **Was nicht geprüft werden konnte** und warum (z. B. kein echtes iOS-Gerät).
5. **Leitfaden für einen Praxistest mit echten Lernenden** (`/qa/praxistest.md`): Ablauf für 3 bis 5 Schülerinnen und Schüler, Methode des lauten Denkens, Beobachtungsbogen (wo hängen sie, welche Hinweise nutzen sie, wo verstehen sie Texte nicht), kurzer Fragebogen danach, Kriterien, wann eine Mission überarbeitet werden muss. Automatische Prüfungen ersetzen diesen Test nicht.

Beginne mit Bereich 2.1 und lege zuerst den Befehl an, der alle automatischen Prüfungen startet.

Egal was passiert, stelle diese QA fertig und höre nicht auf, um etwas nachzufragen. Du bist als didaktischer Prüfer auf dich alleine gestellt. Halte aber alle Entscheidungen und Änderungen in einem übersichtlichen Log fest.
