# Didaktische Begründung: Raumstation PEP-8

*Für die Fachbereichsleitung Informatik. Stand: Dezember 2026, Kapitel 0 bis 7 und Finale spielbar. Eine automatisch erzeugte Zuordnung aller Missionen zu PRIMM-Phasen und Fehlvorstellungen steht in `qa/ergebnisse/didaktik.md`.*

## Kurzfassung

Raumstation PEP-8 ist ein Lernspiel im Browser. Jugendliche ab etwa 14 Jahren lernen damit Python von Grund auf. Die Spielhandlung *ist* das Programmieren: Jede Reparatur an der beschädigten Station ist eine Programmieraufgabe, und sonst gibt es keine Spielinhalte. Die Aufgabenfolge orientiert sich an empirisch untersuchten Ansätzen der Informatikdidaktik:

- PRIMM: erst Code lesen, dann verändern, dann selbst schreiben
- sichtbares Ausführungsmodell
- gezielte Arbeit an typischen Fehlvorstellungen
- getrennte Lern- und Leistungssituationen mit formativer Rückmeldung

Das Spiel läuft ohne Installation, ohne Server und ohne externe Dienste. Es speichert nur Pseudonyme.

Das Spiel unterstützt den Unterricht, es ersetzt ihn nicht. Die Grenzen sind in Abschnitt 12 benannt.

> **Hinweis zu den Quellen:** Alle Literaturangaben beziehen sich auf veröffentlichte Arbeiten. Wo Einzelheiten wie Seitenzahlen oder Heftnummern nicht sicher belegt werden konnten, steht **„zu prüfen“**. Vor einer Weitergabe nach außen sollten diese Stellen mit den Originalen abgeglichen werden.

---

## 1. PRIMM als didaktisches Rückgrat

PRIMM steht für *Predict, Run, Investigate, Modify, Make*. Der Ansatz wurde von Sentance, Waite und Kallia (2019) beschrieben und im Schulunterricht untersucht. Lernende arbeiten zuerst mit funktionierendem Code: Sie sagen voraus, was er tut, führen ihn aus und untersuchen ihn. Erst danach verändern sie ihn und schreiben schließlich eigenen Code. Das senkt die Einstiegshürde. Gleichzeitig lenkt es die Aufmerksamkeit auf das Verstehen statt auf planloses Ausprobieren. Die Autorinnen begründen das soziokulturell: Gemeinsames Sprechen über Code und der schrittweise Übergang von „fremdem“ zu „eigenem“ Code stehen im Mittelpunkt.

**Umsetzung im Spiel:**
- Jede Mission ist in den Inhaltsdateien genau einer PRIMM-Phase zugeordnet (Feld `primm_phase`). Die Phase wird über der Aufgabe angezeigt („Vorhersagen“, „Untersuchen“ …).
- Die Kapitel 1 bis 7 durchlaufen alle fünf Phasen. In Kapitel 1 sind es zehn Missionen (Tabelle in Abschnitt 13). „Run“ ist dabei in jeder Vorhersage-Mission enthalten: Nach der Vorhersage führt das Spiel den Code sichtbar Schritt für Schritt aus, so wie Sentance et al. (2019) Predict und Run als Paar beschreiben.
- Zwei bewusste Ausnahmen: **Kapitel 0** ist ein Einstieg aus drei Missionen (vorhersagen, verändern, selbst schreiben). Es soll in wenigen Minuten zu einem ersten eigenen Programm führen; Untersuchen und Reparieren kommen ab Kapitel 1. Das **Finale** führt keinen neuen Stoff ein, sondern ist eine Abrufübung über alle Kapitel (vorhersagen, reparieren, Live-Einsätze). Eine Verändern-Phase entfällt dort, weil die Live-Stufen auf bereits Verändertes und Geschriebenes aufbauen (Werkzeugkasten). Die Prüfung `qa/didaktik_tabellen.py` führt beide als Ausnahme, nicht als Lücke.
- Vorhersagen werden **vor** dem Ausführen abgefragt. Danach zeigt das Spiel die tatsächliche Ausführung Schritt für Schritt. Bei einer falschen Vorhersage springt die Anzeige zum ersten Schritt, an dem Vorhersage und Ausführung auseinanderlaufen. Dazu kommt die Frage: „Wo bist du von der Ausführung abgewichen?“

## 2. Lesen vor Schreiben

Die ITiCSE-Arbeitsgruppe um Lister et al. (2004) hat Studierende aus mehreren Ländern untersucht. Viele konnten kurzen Code nicht zuverlässig nachvollziehen („tracing“). Die Autorinnen und Autoren folgern, dass die Fähigkeit, Code zu lesen und zu verfolgen, dem Schreiben vorausgeht und eigens geübt werden muss.

**Umsetzung im Spiel:** Folgende Aufgabentypen trainieren das Lesen fremden Codes, bevor freies Schreiben verlangt wird:
- Vorhersage mit Auswahl oder Freitext
- Zeile anklicken
- Vorhersage für veränderten Code („Was passiert, wenn Zeile 3 und 4 vertauscht werden?“)
- Reparatur

In der Story stammt dieser fremde Code von Dr. Pip, dem verschwundenen Chefingenieur, oder wurde vom Angreifer manipuliert. Das Lesen von Code wird so Teil der Spielhandlung.

## 3. Sichtbares Ausführungsmodell („Notional Machine“)

Du Boulay (1986) beschreibt, dass Anfängerinnen und Anfänger eine Vorstellung davon brauchen, was „die Maschine“ beim Ausführen tut. Er nennt diese Vorstellung *notional machine*. Viele Fehler entstehen aus einem falschen Modell. Sorva (2013) fasst die Forschung zusammen und begründet, warum ein solches Modell ausdrücklich gelehrt und sichtbar gemacht werden sollte. Werkzeuge wie Python Tutor (Guo, 2013) zeigen, dass sich Ausführungsschritte gut visualisieren lassen.

**Umsetzung im Spiel:**
- **Variablen als beschriftete Kisten.** Der Typ ist durch Farbe *und* Symbol gekennzeichnet: `#` ganze Zahl, `0,5` Kommazahl, `Aa` Text, `✓✗` Wahrheitswert. Bekommt eine Variable einen neuen Wert, wird der alte sichtbar *ersetzt*. So wird erlebbar: Eine Variable hält genau einen Wert.
- **Listen als Regale** mit sichtbaren Indizes ab 0. Ab Kapitel 4 kommen sie in den Aufgaben vor.
- **Funktionsaufrufe als eigener Arbeitsbereich**, der erscheint und wieder verschwindet. Der Rückgabewert „fährt“ zur aufrufenden Stelle. Ab Kapitel 5 kommt das in den Aufgaben vor.
- **Erst ausführen, dann abspielen:** Das Programm läuft vollständig, und jede Zeile wird mit allen Variablenwerten aufgezeichnet. Die Lernenden können danach vor- und zurückspulen, Einzelschritte gehen und das Tempo wählen. Die aktuelle Zeile ist im Editor markiert.
- **Maschinen** wie der Energieverteiler in Kapitel 1 zeigen die Wirkung der Variablen in der Spielwelt. Ein Modul bekommt nur Strom, wenn die entsprechende Variable einen passenden Wert hat.

## 4. Gezielte Bearbeitung typischer Fehlvorstellungen

Typische Fehlvorstellungen beim Programmierenlernen sind gut dokumentiert, zum Beispiel in der Übersicht von Qian und Lehman (2017) und im Katalog von Sorva (2012, Anhang; zu prüfen). Das Spiel spricht sie gezielt an. Jede Mission nennt in ihrer Datei die adressierte Fehlvorstellung (Feld `fehlvorstellung`). Bei Auswahlaufgaben sind die falschen Optionen so gewählt, dass sie einer bestimmten Fehlvorstellung entsprechen. Wer sie wählt, bekommt eine passende Rückmeldung.

| Fehlvorstellung | Wo im Spiel | Wie |
|---|---|---|
| `=` bedeutet „ist gleich“ (Gleichung statt Zuweisung) | 1.1, 1.3 | `energie = energie + 15` vorhersagen; Option „Fehler“ und Option „0“ zielen auf die Gleichungsvorstellung. In 1.3 wird nur bei Zuweisungen ein neuer Wert gespeichert. |
| Eine Variable enthält mehrere Werte oder „merkt sich“ die Rechnung | 1.1, 1.2, 1.7 | Die Kiste ersetzt den alten Wert sichtbar. In 1.7 wird `rest` nicht automatisch neu berechnet, wenn ein Modul dazukommt. |
| `print` verändert eine Variable | 1.3 | Die Zeile `print(reserve - verbrauch)` rechnet, speichert aber nichts. |
| Die Reihenfolge der Anweisungen ist egal | 0.1, 1.4, 1.8 | Ausgabe-Reihenfolge vorhersagen; vertauschte Zeilen; Parsons-Aufgabe |
| Kommentare werden ausgeführt | 0.1 | Option mit „Hauptreaktor: online“ |
| Text und Zahl sind dasselbe (`"50"` vs. `50`) | 1.5, 1.5b, 1.6 | TypeError beim Addieren (1.5). Stilles Aneinanderhängen `"12" + "8"` ergibt `"128"` (1.5b). `input()` liefert Text (1.6). |
| Komma statt Punkt bei Kommazahlen | 1.9 | Hinweis und Fehlererklärung zu `273.15` |
| Lösung gilt nur für das Beispiel (hart kodierte Werte) | 1.7, 1.10 | Zufällige Testwerte; fest eingetragene Zahlen scheitern an der nächsten Welle |
| `print` statt `return` | 5.3, 5.4 | Nur der Rückgabewert wirkt auf die Maschine. `print` erscheint nur auf dem Kontrollmonitor. |
| Listenindex beginnt bei 1 | 4.1, 4.4 | Regal mit sichtbaren Indizes ab 0; Randfälle |
| Schleife um eins verschoben (off by one) | 3.5, 3.8 | Wellen zählen; Randfälle 0 und 1 |

**Alle Fehlvorstellungen in den Missionen.** Jede Mission nennt im Feld `fehlvorstellung` genau eine. Die Tabelle wird mit `python qa/didaktik_tabellen.py` erzeugt und geprüft (Stand: QA-Durchgang 11.12.2026). F = Finale.

| Schlüssel (`fehlvorstellung`) | Missionen |
|---|---|
| `abbruch_um_eins_verschoben` | 3.8 „Energie über Zeit“ |
| `append_gibt_neue_liste` | 4.3 „Frachtliste“, 4.7 „Starke Angriffe aussortieren“ |
| `bedingung_aendert_sich_selbst` | 3.4 „Endlose Abwehr“ |
| `bedingung_unvollstaendig` | 2.8 „Schildsteuerung“ |
| `beide_zweige_laufen` | 2.2 „Freund oder Feind“ |
| `einrueckung_bedeutungslos` | 2.3 „Welche Zeilen laufen?“, 3.7 „Schildaufbau“ |
| `except_beendet_programm` | F.1 „Alles zusammen“ |
| `except_ohne_typ_sicher` | 7.4 „Zu breit gefangen“ |
| `falsche_fehlerart` | 7.7 „Gültige Werte sammeln“ |
| `fehler_beenden_immer` | 7.3 „Absturz abfangen“, 7.6 „Kanal ohne Signal“ |
| `funktion_laeuft_bei_def` | 5.1 „Wann läuft das Werkzeug?“ |
| `gleich_statt_doppelgleich` | 2.4 „Ein Gleichheitszeichen zu wenig“ |
| `grenze_groesser_gleich` | F.4 „Stufe 2: Drohnenwellen“ |
| `grenzwert_ausgeschlossen` | 2.5 „Genau auf der Grenze“ |
| `in_statt_startswith` | 6.5 „Funkprotokoll filtern“ |
| `in_statt_vergleich` | 6.8 „Frachtbilanz“ |
| `index_beginnt_bei_1` | 4.1 „Der zweite Angriff“ |
| `initialisierung_in_schleife` | 3.3 „Der Trefferzähler“ |
| `input_liefert_zahl` | 1.6 „Energie von zwei Shuttles“ |
| `int_liefert_null` | 7.1 „Was passiert bei „abc“?“ |
| `komma_statt_punkt` | 1.9 „Akku-Meldung“ |
| `kommentar_wird_ausgefuehrt` | 0.1 „Was meldet das Terminal?“ |
| `laenge_gleich_letzter_index` | 4.2 „Wie lang ist die Folge?“, 4.4 „Falscher Index“ |
| `leere_liste_vergessen` | 7.5 „Mittelwert ohne Daten“ |
| `liste_beim_durchlaufen_aendern` | 4.5 „Passender Schild“ |
| `nur_beispielwert` | 1.10 „Live-Einsatz: Notstrom halten“, 2.9 „Live-Einsatz: Radarwache“, 3.9 „Live-Einsatz: Schwarmabwehr“, 4.9 „Live-Einsatz: Mutterschiff“, 5.9 „Live-Einsatz: Werkzeugtest“, 6.9 „Live-Einsatz: Spurensicherung“, 7.9 „Live-Einsatz: Störsignal“, F.3 „Stufe 1: Radar“, F.6 „Stufe 4: Kernsensoren“ |
| `oder_als_entweder_oder` | 2.7 „Kennung und Signal kombinieren“ |
| `parameter_argument_anzahl` | 5.5 „Fehlender Parameter“, 5.6 „Werkzeug erweitern“ |
| `parameter_global` | 5.2 „Der Arbeitsbereich“ |
| `print_aendert_variable` | 1.3 „Wo ändert sich der Wert?“ |
| `print_statt_return` | 5.3 „print oder return?“, 5.4 „Schild ohne Wirkung“, 5.8 „def abwehr(angriffe)“ |
| `range_inklusive_ende` | 3.1 „Wie oft feuert der Turm?“, 3.6 „Jeder zweite Sektor“ |
| `reihenfolge` | 0.3 „Systemcheck“ |
| `reihenfolge_der_bedingungen` | 2.6 „Drei Bedrohungsstufen“ |
| `reihenfolge_egal` | 1.4 „Vertauschte Befehle“, 1.8 „Notprogramm zusammensetzen“ |
| `return_in_schleife` | 5.7 „Sortieranlage“, 6.6 „Wer sendete um 03:12?“, F.2 „Manipulierte Kernsperre“ |
| `schleifenvariable_merkt_alle` | 3.2 „Welle für Welle“ |
| `slicing_grenzen` | 4.8 „Vorausplanen“ |
| `split_liefert_text` | 6.1 „Zeilen zerlegen“ |
| `startwert_beliebig` | 3.5 „Der Zähler lügt“ |
| `startwert_null_bei_maximum` | 7.8 „Robuster Sensorleser“ |
| `text_gleich_zahl` | 2.1 „Wahr oder falsch?“ |
| `text_ohne_anfuehrungszeichen` | 0.2 „Statusmeldung senden“ |
| `text_und_zahl_gleich` | 1.5 „Fehler in der Reserveanzeige“, 1.5b „Wiederholung: Seltsame Summe“ |
| `textmethode_veraendert_text` | 6.2 „Unveränderliche Texte“, 6.3 „Verlorene Ergebnisse“, 6.7 „Verschlüsselte Nachricht“ |
| `try_rest_laeuft_weiter` | 7.2 „Abgefangen“ |
| `variable_aktualisiert_sich` | 1.7 „Drittes Modul anschließen“ |
| `variable_merkt_rechnung` | 1.2 „Restenergie“ |
| `vergleich_ignoriert_gross` | 6.4 „Groß oder klein?“, F.5 „Stufe 3: Angriffsplan“ |
| `zaehlen_ohne_akkumulator` | 4.6 „Ist ein EMP dabei?“ |
| `zuweisung_als_gleichung` | 1.1 „Wie viel Energie?“ |

## 5. Kognitive Belastung und Hilfsgerüste

Die Theorie der kognitiven Belastung (Sweller, 1988) besagt: Das Arbeitsgedächtnis ist begrenzt. Freies Problemlösen beansprucht es so stark, dass für den Aufbau von Wissen wenig Kapazität bleibt. Dagegen helfen Aufgaben mit Hilfsgerüst, die später schrittweise abgebaut werden.

- **Parsons-Aufgaben** (Parsons & Haden, 2006): Vorgegebene Codezeilen werden in die richtige Reihenfolge gebracht. Die Lernenden müssen sich auf Struktur und Ablauf konzentrieren, nicht auf die Schreibweise. Ericson, Margulieux und Rick (2017) fanden Hinweise, dass Parsons-Aufgaben bei ähnlichem Lernerfolg weniger Zeit brauchen als das Schreiben oder Korrigieren desselben Codes. Im Spiel gibt es auch falsche Bausteine („Ablenker“), die gezielt Fehlvorstellungen aufgreifen. In 1.8 sind das `input` ohne `int` und die Subtraktion in falscher Richtung.
- **Veränderungs- und Reparaturaufgaben** geben einen funktionierenden oder fast funktionierenden Rahmen vor.
- **Abbau des Gerüsts** im Kapitel: Vorhersagen → Untersuchen → Reparieren → Verändern → Puzzle → Selbst schreiben → Live-Einsatz.
- **Bausteinleiste** im Editor (`:`, `()`, `""`, Einrücken …) mit den Schlüsselwörtern der jeweiligen Aufgabe. Sie entlastet von Tippfehlern, besonders auf Tablets.

## 6. Trennung von Lern- und Leistungssituationen, formatives Feedback

Black und Wiliam (1998) zeigen in ihrer Übersichtsarbeit, dass formative Beurteilung das Lernen deutlich unterstützen kann. Gemeint sind Rückmeldungen, die zeigen, wo man steht und wie es weitergeht. Hattie und Timperley (2007) unterscheiden Ebenen von Feedback und betonen Rückmeldungen zur Aufgabe und zum Vorgehen.

**Umsetzung im Spiel:** Die Trennung ist in der Spielwelt begründet.

| | Simulator (Lernsituation) | Live-Einsatz (Leistungssituation) |
|---|---|---|
| Fehler | folgenlos, beliebig viele Versuche | folgenlos, kein „Game Over“; nur für die Lehrkraft gezählt |
| Hinweise | Stufe 1 und 2 kostenlos; Lösung erst nach zwei eigenen Versuchen | Stufe 1 frei; ab Stufe 2 entfällt der Stern für Eigenständigkeit |
| Wertung | Fortschritt und Abzeichen | Sterne (Korrektheit, Robustheit, Eigenständigkeit), exportierbar |

**Abweichung vom ursprünglichen Auftrag (Abschnitt 4.2):** Ursprünglich kosteten Fehlversuche und Hinweise im Live-Einsatz Freigabepunkte. Die Balance-Prüfung (`qa/balance/bericht.md`, Streichliste und Spannung C3) hat gezeigt, dass die Punkte doppelt zu den Sternen waren und vor allem eines bewirkten: Wer Punkte maximieren wollte, probierte im Einsatz nicht mehr aus und mied Hilfe. Das widerspricht dem Ziel dieses Abschnitts (formative Rückmeldung) und Abschnitt 7 (Hilfesuche). Die Punkte sind deshalb gestrichen. Die Sterne bleiben die einzige Wertung; die Freigabe hing ohnehin nur am Bestehen. Ältere Exporte mit Punkten bleiben im Lehrkraft-Werkzeug lesbar, die Punkte werden dort ignoriert.

Testergebnisse werden **in einfacher Sprache** formuliert, zum Beispiel: „Bei 144 kW ist rest = 59. Das Labor wird noch nicht abgezogen.“ Eine Meldung wie „Test 3 failed“ gibt es nicht. Python-Fehlermeldungen werden ins Deutsche übertragen, die fehlerhafte Zeile wird markiert, und die Originalmeldung lässt sich aufklappen. So lernen die Jugendlichen auch, echte Fehlermeldungen zu lesen.

Die Forschung zu „verbesserten“ Fehlermeldungen ist nicht eindeutig (Becker et al., 2019; Denny, Luxton-Reilly & Carpenter, 2014). Das Spiel ersetzt die Originalmeldung deshalb nicht, sondern ergänzt sie. Es nennt immer die Zeile und einen konkreten nächsten Schritt.

## 7. Hilfesuche

Aleven et al. (2003) zeigen in ihrer Übersicht, dass Lernende in interaktiven Lernumgebungen Hilfe oft ungünstig nutzen. Manche vermeiden sie, obwohl sie sie bräuchten. Andere klicken sich bis zur Lösung durch, ohne nachzudenken.

**Konsequenz im Spiel:**
- Im Simulator sind Hinweise der Stufen 1 und 2 **kostenlos**. Wer Hilfe bestraft, schreckt gerade schwächere Lernende von der Hilfesuche ab.
- Die vollständige Lösung (Stufe 3) gibt es erst nach **zwei eigenen Versuchen**. Ein Versuch zählt nur, wenn der Code verändert wurde. So kann niemand einfach durchklicken.
- Wer ohne Hinweis löst, erhält das Abzeichen „Eigenständig gelöst“. Das ist ein Bonus statt einer Strafe. Im Live-Einsatz ist der erste Hinweis (Denkanstoß) frei und kostet den Stern nicht, damit die vermiedene Hilfesuche nicht in der Leistungssituation zurückkehrt.
- Bei Vorhersagen gibt es das Abzeichen nur für eine **richtige** Vorhersage. Eine falsche Vorhersage gilt als „abgeglichen“: Die Mission ist erledigt, weil der Abgleich mit der Ausführung das Lernziel ist, aber das Spiel lobt sie nicht als Erfolg.
- Bei „Zeile anklicken“ nennt das Spiel in den ersten beiden Versuchen nur, **wie viele** der gewählten Zeilen nicht passen. Die Zeilennummern erscheinen erst ab dem dritten Versuch. Sonst ließe sich die Lösung durch Ausschluss erraten, ohne den Code zu lesen.
- Wer die Lösung aufgedeckt hat, bekommt später eine **Variante** derselben Aufgabe angeboten. Seit der Balance-Prüfung gibt es zu jeder Reparaturmission eine Variante (1.5b, 2.4b, 2.5b, 3.4b, 3.5b, 4.4b, 5.4b, 5.5b, 6.4b, 7.3b, F.2b): dasselbe Konzept in neuem Zusammenhang, etwa der Startwert 1 beim Malnehmen statt 0 beim Addieren (3.5b) oder „irgendeiner“ statt „alle“ bei `return` in der Schleife (F.2b). Diese Wiederholung ist eine Gelegenheit zum verteilten Üben (vgl. Cepeda et al., 2006), kein Strafpunkt.

## 8. Verallgemeinerung durch Zufallsdaten

Testfälle werden bei jedem Durchlauf mit neuen Zufallswerten erzeugt. Es gibt drei Arten:
- sichtbare Beispiele
- versteckte Zufallstests
- Randfälle wie 0, Höchstwerte und Kommazahlen

Fest eingetragene Zahlen scheitern deshalb an der nächsten „Welle“. Genau daran erleben die Lernenden, **wozu** Variablen gut sind. Das Spiel folgt dabei dem Prinzip „Problem vor Konzept“: Das Werkzeug wird eingeführt, wenn das Spiel es nötig macht. Das ist verwandt mit Kapurs Arbeiten zu *productive failure* (Kapur, 2008), wobei das Spiel hier deutlich stärker anleitet.

Der Seed jedes Durchlaufs wird gespeichert. Das Lehrkraft-Werkzeug kann jeden Lauf deshalb exakt wiederholen.

**Verlorene Welle ansehen:** Scheitert ein versteckter Zufalls- oder Randfall, kann er mit dem Knopf „Diese Welle Schritt für Schritt ansehen“ abgespielt werden: derselbe Code, dieselben Werte, derselbe Seed, diesmal mit Spur. Das zählt nicht als Versuch und nicht als Einsatz. Vorher zeigte die Spur nur den Beispielfall, sodass genau der lehrreiche Fall (der verlorene) nicht nachvollziehbar war (Balance-Prüfung, Änderung 7).

**Bonusziel Effizienz:** Nach dem Lösen einer Code-Aufgabe vergleicht das Spiel die Ausführungsschritte des eigenen Programms mit denen der Musterlösung auf demselben Beispielfall. Wer höchstens so viele Schritte braucht, erhält das Abzeichen „Effizient“. Das Ziel ist freiwillig und erscheint erst nach dem Lösen, damit es das Lernziel nicht überlagert; es gibt Fortgeschrittenen aber einen Grund, eine gelöste Aufgabe noch einmal umzubauen (Balance-Prüfung, Änderung 3). Gemessen werden Schritte, nie die Zeichenzahl.

**Lagebeurteilung vor dem Live-Einsatz:** Vor dem Start kann man freiwillig tippen, wie viele Wellen der eigene Code hält („alle“, „fast alle“ = 1–2 verloren, „mehr verloren“). Ein Treffer gibt ein ◆ und zählt für das Abzeichen „Lageoffizier“ (ab 5 Treffern); ein falscher Tipp kostet nichts. Die Wette verlangt, vor dem Ausführen über Randfälle nachzudenken: eine Form der Selbsteinschätzung und des Testdenkens, das sonst erst nach dem Scheitern einsetzt. Sie macht zugleich die Vorhersage, das „P“ aus PRIMM, zum Teil des Einsatzes (Balance-Prüfung, Änderung 6).

## 9. Motivation ohne Ablenkung

Alle Spielelemente sind direkt an Lernhandlungen gekoppelt:
- Story
- Freigabestufen
- sichtbarer Wiederaufbau der Station (Lichter gehen an, Module leuchten)
- Live-Einsätze mit Wellen-Animation

Es gibt keine Spielinhalte, die man ohne Programmieren erledigen kann: kein Ballern, keine Sprungpassagen. Gegner sind ausschließlich Drohnen, Störsignale und Schadsoftware, nie Menschen.

Bezug zur Selbstbestimmungstheorie (Deci & Ryan, 2000; Ryan & Deci, 2000):
- **Kompetenzerleben:** Die Wirkung des eigenen Codes ist sichtbar, zum Beispiel wenn ein Modul Strom bekommt oder eine Welle gehalten wird. Fortschritt zeigt sich an Freigabestufen und Abzeichen.
- **Autonomie:** Eigene Lösungswege sind möglich, weil die Tests das Ergebnis prüfen und nicht die Schreibweise. Dazu kommen optionale Ziele: das Bonusziel Effizienz (Ausführungsschritte, nie Zeichenzahl, weil das unleserlichen Code belohnen würde), die Lagebeurteilung, Varianten, das Logbuch und ein geheimes Abzeichen für `import this`.
- **Eigenes wirkt weiter (Werkzeugkasten):** Die Funktionen `abwehr` (Kapitel 5) und `messwert` (Kapitel 7) werden nach dem Bestehen im Spielstand aufbewahrt. Im Finale stehen sie mit dem Kommentar „Dein Werkzeug aus Kapitel …“ im Startcode statt Dr. Pips Fassung. Das ist der eigentliche Sinn von Funktionen: einmal schreiben, später wiederverwenden. In den Werkzeugkasten kommt nur eine Fassung, die die Tests ihrer Mission bestanden hat; wer die Mission noch nicht bestanden hat, bekommt Pips Fassung. Ein unfertiger früherer Code kann das Finale also nicht blockieren (Balance-Prüfung, Änderung 10).
- **Soziale Eingebundenheit:** Das Klassenziel zeigt im Lehrkraft-Werkzeug, wie viele Personen ein Ziel gemeinsam erreicht haben. Die Wochen-Simulation gibt allen dieselben Angriffswellen und zeigt ein gemeinsames Klassenergebnis („Die Klasse hat 87 % aller Wellen gehalten“). Eine Rangliste gibt es bewusst nicht; verglichen wird höchstens die Effizienz (Ausführungsschritte).
- **Herausforderungen unter Mitschülerinnen und Mitschülern** (ab Freigabestufe 5): Wer eine Herausforderung entwirft, denkt sich eine Regel für `abwehr(angriffe)` aus, schreibt eine Referenzlösung und wählt mindestens drei Angriffsfolgen. Die Station berechnet daraus die erwarteten Rückgaben. Wer sie löst, erschließt die Regel aus Beispielen und Gegenbeispielen. Der Lernwert liegt vor allem beim Entwerfen: Gute Fälle auswählen heißt Randfälle suchen, also Testdenken. Damit kein Rangdruck entsteht, gibt es nur „gelöst“, keine Punkte, keine Abzeichen und keinen Vergleich; die Lehrkraft sieht in der Abgabe nur, wie viele Herausforderungen jemand erstellt und gelöst hat. Format und Abweichungen vom Plan stehen in `content_plan.md`.

**Ton:** Kurze, im Code erzeugte Signale für Erfolg, gehaltene und verlorene Wellen, Abzeichen, Hinweise und Funksprüche (abschaltbar, Standard an). Sie sind lernneutral, geben einer gehaltenen Welle aber eine spürbare Rückmeldung. Absichtlich gibt es keine Musik und keine Dauergeräusche, weil sie im Klassenraum stören und das Arbeitsgedächtnis belasten würden.

**Rhythmus:** Die Kapitel 2 bis 7 folgen bewusst demselben PRIMM-Ablauf (vorhersagen, ausführen, reparieren, verändern, selbst schreiben, Live-Einsatz). Die Balance-Prüfung hat empfohlen, ihn aufzubrechen, etwa durch eine eingeschobene Parsons- oder Klick-Aufgabe. Umgesetzt ist das nicht durch eine andere Reihenfolge, sondern durch neue Elemente innerhalb des Ablaufs: Drohnen und Vorhersage-Marker in den Maschinen, die Lagebeurteilung vor dem Einsatz, Varianten, den Werkzeugkasten, einen Funkspruch-Vorhersage-Auftrag im Finale (F.4p) und offene Fragen an den Kapitelenden. Die gleichbleibende Struktur ist eine Stärke für schwächere Lernende (sie wissen, was als Nächstes kommt); die Abwechslung kommt aus dem Inhalt, nicht aus dem Ablauf.

## 10. Bezug zu Bildungsstandards

Die Kapitel lassen sich den Bildungsstandards Informatik der Gesellschaft für Informatik zuordnen: Sekundarstufe I (GI, 2008) und Sekundarstufe II (GI, 2016). Schwerpunkte sind der Inhaltsbereich **„Algorithmen“** und der Prozessbereich **„Modellieren und Implementieren“**. Daneben kommen „Information und Daten“ (Datentypen, Listen) und „Darstellen und Interpretieren“ (Ausführung verfolgen, Fehlermeldungen deuten) vor.

| Kapitel | Inhaltsbereiche (GI) | Prozessbereiche (GI) |
|---|---|---|
| 0 Erwachen | Algorithmen (Sequenz) | Modellieren und Implementieren; Darstellen und Interpretieren |
| 1 Notstrom | Information und Daten (Datentypen); Algorithmen | Modellieren und Implementieren; Darstellen und Interpretieren |
| 2 Radar | Algorithmen (Verzweigung); Information und Daten (Wahrheitswerte) | Modellieren und Implementieren; Begründen und Bewerten |
| 3 Abwehr | Algorithmen (Wiederholung) | Modellieren und Implementieren |
| 4 Mutterschiff | Information und Daten (Listen); Algorithmen | Modellieren und Implementieren; Strukturieren und Vernetzen |
| 5 Werkzeugkasten | Algorithmen (Unterprogramme) | Strukturieren und Vernetzen; Modellieren und Implementieren |
| 6 Daten-Forensik, 7 Sensordaten | Information und Daten; Informatik, Mensch und Gesellschaft (Datenauswertung, Angriffe) | Begründen und Bewerten |

Die Bezeichnungen der Bereiche entsprechen den GI-Empfehlungen. Die genaue Zuordnung zu einzelnen Kompetenzformulierungen ist **zu prüfen**.

**KMK:** Bei einer Recherche im Dezember 2026 waren auf den Seiten der KMK **keine Bildungsstandards Informatik für die Allgemeine Hochschulreife** zu finden. Für Informatik werden dort weiterhin die *Einheitlichen Prüfungsanforderungen in der Abiturprüfung Informatik* (EPA) geführt. Bildungsstandards für die Allgemeine Hochschulreife gibt es dagegen etwa für Mathematik (2012) sowie für Biologie, Chemie und Physik (2020). Bitte vor Weitergabe erneut **prüfen**.

Der jeweilige Landeslehrplan oder das Kerncurriculum kann in der Tabelle ergänzt werden.

## 11. Datenschutz und Einsatzfähigkeit

- **Rein lokal:**
  - Das Spiel ist eine Sammlung statischer Dateien und braucht keinen Server mit Programmlogik. Python läuft im Browser (Pyodide) und wird mitgeliefert.
  - Zur Laufzeit gibt es keine Anfragen an fremde Server (in den automatischen Tests geprüft). Es gibt keine Telemetrie und keine Anmeldung.
- **Pseudonym:**
  - Im Spiel gibt es nur einen frei wählbaren Rufnamen und das Pseudonym aus dem Zugangsschlüssel. Klarnamen werden nicht abgefragt.
  - Die Zuordnung von Pseudonym zu Person führt die Lehrkraft außerhalb des Spiels.
- **Speicherorte:**
  - Der Spielstand liegt im Browser des Geräts.
  - Abgaben sind Dateien, die die Schülerinnen und Schüler selbst weitergeben, zum Beispiel über die Lernplattform.
  - Klassenlisten liegen im Browser des Lehrkraft-Geräts und als Datei bei der Lehrkraft.
  - Einzelheiten stehen in `hosting.md` und im README.
- **Computerraum:**
  - Das Spiel läuft in aktuellen Browsern ohne Installation und ohne besondere Server-Einstellungen.
  - Die Spielstände lassen sich als Datei sichern, falls Schulrechner zurückgesetzt werden.

## 12. Grenzen

- **Kein vollständiger Fälschungsschutz ohne Server.**
  - Abgaben sind mit einem persönlichen Schlüssel signiert (HMAC-SHA256). Wer diesen Schlüssel kennt, kann jedoch signieren.
  - Abgesichert wird deshalb durch die Kombination aus drei Prüfungen:
    - Die Signatur ordnet die Abgabe einer Person zu.
    - Das Lehrkraft-Werkzeug führt den Code mit denselben Zufallswerten **erneut aus**. Gefälschte Ergebnisse fallen auf.
    - Ähnlichkeitsprüfung: Abgeschriebener Code mit umbenannten Variablen fällt auf.
  - Ein Ähnlichkeitstreffer ist ein Gesprächsanlass, kein Beweis. Kurze Aufgaben haben zwangsläufig ähnliche Lösungen. Deshalb gilt ein Paar als „durch die Musterlösung erklärt“, wenn sich die beiden Lösungen nicht ähnlicher sind als jede einzelne der Musterlösung. Abschreiben zeigt sich gerade darin, dass zwei Lösungen einander ähnlicher sind als der gemeinsamen Vorlage.
- **Smartphone eingeschränkt:**
  - Vorhersage-, Untersuchungs- und Puzzle-Aufgaben funktionieren gut.
  - Freies Schreiben ist über ein eigenes Eingabefeld mit Bausteinleiste möglich, bleibt auf kleinen Bildschirmen aber mühsam.
  - Tablet und Desktop sind die Zielgeräte.
- **Automatische Prüfung ist begrenzt.** Die Tests prüfen das Verhalten des Codes, nicht seine Qualität. Lesbarkeit, Benennung und Vorgehen bleiben Thema im Unterricht.
- **Das Spiel ersetzt keinen Unterricht.** Es bietet Übung, Rückmeldung und einen roten Faden. Erklärungen, Gespräche über Lösungswege und das Einordnen in größere Zusammenhänge leistet die Lehrkraft.
- **Empirische Prüfung steht aus.** Die Gestaltung stützt sich auf die genannte Forschung. Ob das Spiel selbst wirksam ist, muss eine Erprobung im Unterricht zeigen.

---

## 13. Kapitel 1 „Notstrom“: Missionen im Einzelnen

Kapitel 0 „Erwachen“ (drei Missionen) geht voraus:

| Nr. | Mission | PRIMM | Typ | Lernziel | Fehlvorstellung |
|---|---|---|---|---|---|
| 0.1 | Was meldet das Terminal? | Vorhersagen | Vorhersage (Auswahl) | `print`-Ausgaben vorhersagen; Ablauf von oben nach unten; Kommentare | Kommentar wird ausgeführt; Reihenfolge |
| 0.2 | Statusmeldung senden | Verändern | Verändern | Texte in `print` ändern, Zeile ergänzen | Text ohne Anführungszeichen |
| 0.3 | Systemcheck | Selbst schreiben | Schreiben | eigenes Programm mit mehreren Ausgaben und Kommentar | Reihenfolge |

Kapitel 1:

| Nr. | Mission | PRIMM | Typ | Lernziel | Adressierte Fehlvorstellung | Begründung der Mechanik |
|---|---|---|---|---|---|---|
| 1.1 | Wie viel Energie? | Vorhersagen | Vorhersage (Auswahl) | Wert einer Variable nach mehreren Zuweisungen vorhersagen | `=` als Gleichung; Zuweisung ändert nichts | Jede falsche Option entspricht einer Fehlvorstellung und bekommt eine eigene Rückmeldung. Danach zeigt die Ausführung, wie der Wert ersetzt wird. |
| 1.2 | Restenergie | Ausführen | Vorhersage (Freitext) mit Schrittmodus | Programm schrittweise ausführen, Werte verfolgen | Variable merkt sich die Rechnung | Freitext statt Auswahl zwingt zum eigenen Rechnen. Der Schrittmodus mit Energieverteiler macht jede Zuweisung sichtbar. |
| 1.3 | Wo ändert sich der Wert? | Untersuchen | Zeile anklicken | Zuweisungen von Ausgaben unterscheiden | `print` verändert die Variable | Die Ablenkerzeile `print(reserve - verbrauch)` rechnet, speichert aber nicht. Die Rückmeldung nennt die Regel „links vom =“. |
| 1.4 | Vertauschte Befehle | Untersuchen | Vorhersage für veränderten Code | Reihenfolge bestimmt das Ergebnis | Reihenfolge egal | Vorher und nachher werden direkt verglichen. Ausgeführt und angezeigt wird die vertauschte Fassung. |
| 1.5 | Fehler in der Reserveanzeige | Verändern | Reparatur | Text und Zahl unterscheiden, TypeError beheben | `"50"` und `50` sind dasselbe | Echter Absturz mit deutscher Erklärung und markierter Zeile. Die Bezeichner sind übersetzbar (`{{reserve}}` → `reserve_energie`). |
| 1.5b | Wiederholung: Seltsame Summe | Verändern | Reparatur (Variante) | Text wird aneinandergehängt, Zahlen addiert | dieselbe | Wird nur angeboten, wenn bei 1.5 die Lösung aufgedeckt wurde. Diesmal ohne Absturz: Der falsche Wert `"128"` muss über die Typanzeige gefunden werden. |
| 1.6 | Energie von zwei Shuttles | Verändern | Verändern | `input()` lesen, mit `int()` umwandeln | `input()` liefert eine Zahl | Eingaben kommen als „Funksprüche“ mit Zufallswerten. Ohne `int()` scheitert die Summe sichtbar. |
| 1.7 | Drittes Modul anschließen | Verändern | Verändern | Programm um Variable erweitern, Rechnung anpassen | Variable aktualisiert sich von selbst | Bereitgestellte, zufällige `energie`. Der Energieverteiler zeigt alle Module. Eine fest eingetragene Lösung scheitert an den Zufallstests. |
| 1.8 | Notprogramm zusammensetzen | Selbst schreiben (mit Gerüst) | Parsons mit Ablenkern | Programm in sinnvolle Reihenfolge bringen | Reihenfolge egal; `input` ohne `int` | Senkt die Belastung vor dem freien Schreiben. Die zwei Ablenker greifen frühere Fehlvorstellungen auf. |
| 1.9 | Akku-Meldung | Selbst schreiben | Schreiben | Berechnungen mit Kommazahlen und Prozent; f-String | Komma statt Punkt | Kelvin in Celsius und Prozent in Leistung, mit Zufallswerten und Randfällen (0 %, 0 °C). Die Ausgabe wird tolerant geprüft. |
| 1.10 | Live-Einsatz: Notstrom halten | Selbst schreiben | Schreiben, Live-Einsatz (Freigabeprüfung 1) | Allgemein gültige Verteilungsrechnung | Lösung gilt nur für das Beispiel | Ein kostenloser Probelauf prüft das Beispiel. Der Einsatz prüft zufällige Wellen und Randfälle (10 kW, krumme Werte, Spitzenlast). Sterne für Korrektheit, Robustheit und Eigenständigkeit. Kein Game Over. |

Alle fünf PRIMM-Phasen und alle sechs Aufgabentypen kommen in Kapitel 1 vor: Vorhersage, Zeile anklicken, Parsons, Reparatur, Verändern und Schreiben.

---

## 14. Kapitel 2 „Radar“: Missionen im Einzelnen

Kapitel 2 setzt die Freigabestufe 1 voraus und endet mit einem Live-Einsatz (Freigabeprüfung 2). Es bringt Wahrheitswerte, Vergleiche, `if`/`elif`/`else` sowie `and`/`or`/`not`. Eine eigene Radar-Maschine gibt es noch nicht; die Variablenanzeige trägt die Visualisierung (Wahrheitswerte erscheinen mit eigenem Typsymbol). Die Maschine ist als Ausbau vorgesehen.

| Nr. | Mission | PRIMM | Typ | Lernziel | Adressierte Fehlvorstellung | Begründung der Mechanik |
|---|---|---|---|---|---|---|
| 2.1 | Wahr oder falsch? | Vorhersagen | Vorhersage (Auswahl) | Ergebnis eines Vergleichs vorhersagen | `"4711" == 4711` sei wahr; Vergleich liefere einen Wert statt `True`/`False` | Text und Zahl sehen gleich aus. Jede Option bekommt eine eigene Rückmeldung. |
| 2.2 | Freund oder Feind | Ausführen | Vorhersage mit Schrittmodus | Nur ein Zweig von `if`/`else` läuft | beide Zweige laufen | Im Schrittmodus springt die Markierung sichtbar über den nicht gewählten Zweig. |
| 2.3 | Welche Zeilen laufen? | Untersuchen | Zeile anklicken | Ausgeführte Zeilen bei gegebenem Wert bestimmen | Einrückung ist bedeutungslos | Der Auftrag nennt ausdrücklich, dass `if`/`else`-Zeilen nicht zählen. So misst die Aufgabe das Zweigverständnis und nicht die Kenntnis der Spur. |
| 2.4 | Ein Gleichheitszeichen zu wenig | Untersuchen | Reparatur | `=` (Zuweisung) von `==` (Vergleich) unterscheiden | `=` im `if` | Echter Syntaxfehler mit deutscher Erklärung (`syntax_gleich_vergleich`). Die Fehlermeldung ist hier der Lerngegenstand. |
| 2.4b | Wiederholung: Andockschleuse | Untersuchen | Reparatur (Variante) | `=` von `==` unterscheiden | dieselbe | Nur nach aufgedeckter Lösung bei 2.4. Neuer Zusammenhang (Andockcode), dieselbe Fehlerstelle. |
| 2.5 | Genau auf der Grenze | Verändern | Reparatur | `>` und `>=` unterscheiden | Grenzwert gehört nicht dazu | Der Fehler tritt nur bei genau 50 auf. Die Randfälle 49, 50 und 51 sind fester Bestandteil der Tests. |
| 2.5b | Wiederholung: Kühlung ab 80 Grad | Verändern | Reparatur (Variante) | `>` und `>=` unterscheiden | dieselbe | Grenze 80 °C statt Signal 50. |
| 2.6 | Drei Bedrohungsstufen | Verändern | Verändern | Mehrfachauswahl mit `elif` | Reihenfolge der Bedingungen egal | Grenzfälle 40/41 und 70/71. Die Rückmeldung erkennt die vertauschte Reihenfolge und benennt sie. |
| 2.7 | Kennung und Signal kombinieren | Selbst schreiben (mit Gerüst) | Parsons mit Ablenkern und Einrückung | `and` einsetzen, Block einrücken | `or` im Alltagssinn („entweder oder“) | Erste Parsons-Aufgabe mit Einrückung. Der `or`-Ablenker scheitert an Fall „richtige Kennung, schwaches Signal“. |
| 2.8 | Schildsteuerung | Selbst schreiben | Schreiben | Zusammengesetzte Bedingung mit `or` und `and` in einer `if`-`elif`-`else`-Kette | Bedingung unvollständig, `or`/`and` falsch verbunden | Drei Stufen „voll“/„halb“/„aus“ mit dem bereitgestellten Wahrheitswert `alarm`. Der Randfall „Alarm ohne Energie“ entlarvt `(alarm or bedrohung > 50) and energie >= 20`. Vorher wurde nur ein `bool` gespeichert; die Balance-Prüfung (Änderung 5) fand das zu nah an 2.6 und zu weit weg von 2.9. Die Mission ist jetzt die Rampe zum Live-Einsatz. |
| 2.9 | Live-Einsatz: Radarwache | Selbst schreiben | Schreiben, Live-Einsatz (Freigabeprüfung 2) | Mehrstufige Einstufung mit `and`/`or` und Grenzfällen | Lösung gilt nur für das Beispiel | Zufallsobjekte decken jeden Zweig ab, dazu Grenzfälle (Signal 19/20, 120/121 m/s, Kennung 4999/5000). Fest eingetragene Kennungen scheitern. |

---

## 15. Kapitel 3 „Abwehr“: Missionen im Einzelnen

Kapitel 3 setzt die Freigabestufe 2 voraus und endet mit dem Live-Einsatz „Schwarmabwehr“ (Freigabeprüfung 3). Es bringt `for` mit `range`, `while`, Zähler und Summen. Schleifen sind der Ort, an dem das Ausführungsmodell am meisten hilft: Der Schrittmodus zeigt jeden Durchlauf, die Schleifenvariable ändert sich sichtbar. Eine Endlosschleife bricht der Bordcomputer ab, ohne dass das Spiel hängt; sie wird in 3.4 bewusst zum Lerngegenstand.

| Nr. | Mission | PRIMM | Typ | Lernziel | Adressierte Fehlvorstellung | Begründung der Mechanik |
|---|---|---|---|---|---|---|
| 3.1 | Wie oft feuert der Turm? | Vorhersagen | Vorhersage (Freitext) | Anzahl der Durchläufe von `range(n)` | `range(5)` schließe die 5 ein | Freitext statt Auswahl: Die Zahl muss selbst ermittelt werden. |
| 3.2 | Welle für Welle | Ausführen | Vorhersage mit Schrittmodus | Schleifenvariable hat je Durchlauf einen Wert und behält den letzten | Variable merkt sich alle Werte; Endgrenze inklusive | Die Option „1, 2, 3“ greift die Vorstellung einer Variable als Sammelbehälter auf. |
| 3.3 | Der Trefferzähler | Untersuchen | Zeile anklicken | Muster „Startwert vor, Erhöhen in der Schleife“ | Initialisierung gehört in die Schleife | Die Erklärung beschreibt ausdrücklich, was bei einer Initialisierung in der Schleife passieren würde. |
| 3.4 | Endlose Abwehr | Untersuchen | Reparatur | Abbruchbedingung einer `while`-Schleife | Die Bedingung wird „von selbst“ falsch | Echte Endlosschleife, die der Bordcomputer abbricht (Schrittlimit). Der Hinweis lenkt den Blick im Schrittmodus auf die unveränderte Variable. |
| 3.4b | Wiederholung: Endloses Aufladen | Untersuchen | Reparatur (Variante) | Abbruchbedingung einer `while`-Schleife | dieselbe | Hier fehlt die Änderung der Bedingungsvariable ganz (`akku` wächst nicht). |
| 3.5 | Der Zähler lügt | Verändern | Reparatur | Startwert einer Summe | Startwert ist beliebig | Der Randfall „0 Wellen“ macht den falschen Startwert sofort sichtbar. Die Rückmeldung erkennt „genau eins zu viel“. |
| 3.5b | Wiederholung: Der Verstärker schweigt | Verändern | Reparatur (Variante) | Startwert eines Akkumulators | dieselbe | Beim Malnehmen ist der Startwert 1: Überträgt, statt eine Regel („immer 0“) auswendig zu lernen. |
| 3.6 | Jeder zweite Sektor | Verändern | Verändern | `range(start, ende, schritt)` | Endgrenze inklusive (off by one) | Gerade und ungerade Endwerte im Zufall; die Rückmeldung erkennt den fehlenden letzten Sektor. |
| 3.7 | Schildaufbau | Selbst schreiben (mit Gerüst) | Parsons mit Einrückung | Schleife mit Bedingung im Rumpf | Einrückung ohne Bedeutung | Zwei Einrückungsebenen. Ablenker: `< 50` (Grenzfall 50) und `range(anzahl + 1)` (liest einen Funkspruch zu viel). |
| 3.8 | Energie über Zeit | Selbst schreiben | Schreiben | `while` mit Zähler und Abbruchbedingung | Abbruch um eins verschoben | Grenzfälle „geht genau auf“ und „reicht nicht einmal“. Der Test verlangt `while`, damit die Aufgabe nicht mit `//` umgangen wird. |
| 3.9 | Live-Einsatz: Schwarmabwehr | Selbst schreiben | Schreiben, Live-Einsatz (Freigabeprüfung 3) | Summe über wachsende Wellen; Randfälle | Lösung gilt nur für das Beispiel | Zufällige Wellenzahl und Basis; Randfälle 0 Wellen, 1 Welle, 40 Wellen. Die Rückmeldung erkennt „nur eine Welle mal Anzahl“. |

---

## 16. Kapitel 4 „Mutterschiff“: Missionen im Einzelnen

Kapitel 4 setzt die Freigabestufe 3 voraus und endet mit dem Live-Einsatz „Mutterschiff“ (Freigabeprüfung 4). Es bringt Listen: Index ab 0, negativer Index, `len`, `append`, `in`, Durchlaufen mit `for` und einfaches Slicing. Die Variablenanzeige zeigt Listen als Regal mit Indizes unter jedem Fach. So bleibt der Unterschied zwischen Position und Inhalt sichtbar.

| Nr. | Mission | PRIMM | Typ | Lernziel | Adressierte Fehlvorstellung | Begründung der Mechanik |
|---|---|---|---|---|---|---|
| 4.1 | Der zweite Angriff | Vorhersagen | Vorhersage (Auswahl) | Zugriff über den Index | Index beginnt bei 1 | Die naheliegende falsche Antwort „Laser“ bekommt eine eigene Rückmeldung zum Zählen ab 0. |
| 4.2 | Wie lang ist die Folge? | Ausführen | Vorhersage mit Schrittmodus | `len` und `[-1]` | Länge gleich letzter Index; negativer Index unzulässig | Die Option „3 EMP“ verwechselt Länge und letzten Index. |
| 4.3 | Frachtliste | Untersuchen | Zeile anklicken | Verändern vs. Lesen einer Liste | `+` verändere die Liste; Lesen verändere sie | Die Falle `neu = fracht + [...]` baut eine neue Liste. Im Schrittmodus bleibt `fracht` dabei sichtbar unverändert. |
| 4.4 | Falscher Index | Untersuchen | Reparatur | IndexError beheben | Letzter Index ist `len(...)` | Echter IndexError mit deutscher Erklärung; Listen zufälliger Länge, Randfall mit nur einem Element. |
| 4.4b | Wiederholung: Erster und letzter Funkspruch | Untersuchen | Reparatur (Variante) | Erster und letzter Index | dieselbe | Zwei Fehler: `[1]` statt `[0]` und `len()` statt `len() - 1`. |
| 4.5 | Passender Schild | Verändern | Verändern | Ergebnisliste mit `append` aufbauen | Liste beim Durchlaufen verändern | Der Test prüft auch, dass `angriffe` unverändert bleibt. Randfall: leere Liste. |
| 4.6 | Ist ein EMP dabei? | Verändern | Verändern | `in`; Vorkommen zählen; Anteil als f-String „2/5“ | Zählen ohne Akkumulator | Randfälle „kein EMP“ und „leere Folge“. Der f-String aus 1.9 kommt hier wieder (verteiltes Üben, Balance-Prüfung Änderung 9); ein vergessenes `f` erkennt die Rückmeldung an den geschweiften Klammern. |
| 4.7 | Starke Angriffe aussortieren | Selbst schreiben (mit Gerüst) | Parsons mit Einrückung | Filtern in eine neue Liste | `append` gebe eine neue Liste zurück | Ablenker `starke = starke.append(wert)` (führt zu `None`) und `range(staerken)`. |
| 4.8 | Vorausplanen | Selbst schreiben | Schreiben | Slicing; Nachbarn über Indizes vergleichen | Slicing über das Ende hinaus sei ein Fehler | Randfälle: kürzer als drei, leer, gleiche Werte nicht benachbart. |
| 4.9 | Live-Einsatz: Mutterschiff | Selbst schreiben | Schreiben, Live-Einsatz (Freigabeprüfung 4) | Liste durchlaufen, Ergebnisliste und Summe | Lösung gilt nur für das Beispiel | Zufällige Folgen; Randfälle leere Folge, einzelner EMP, 15 gleiche Angriffe. |

## 17. Kapitel 5 „Werkzeugkasten“: Missionen im Einzelnen

Kapitel 5 setzt die Freigabestufe 4 voraus und endet mit dem Live-Einsatz „Werkzeugtest“ (Freigabeprüfung 5, höchste Stufe). Es bringt Funktionen: `def`, Parameter, `return`, den eigenen Arbeitsbereich einer Funktion und das Wiederverwenden vorhandener Funktionen. Stufe 4 ist Voraussetzung, weil mehrere Missionen Listen übergeben oder zurückgeben.

Ab Kapitel 2 zeigen Maschinen die Wirkung des Codes: ein Radarschirm (Einstufung farbig und mit Symbol), Anzeigen und ein Schildgenerator sowie ein Band, auf dem Listen als Pakete erscheinen. Ab Kapitel 5 speisen sie sich nur aus dem Rückgabewert; bei `None` zeigt die Maschine „keine Wirkung“.

Neue Mechanik: Ab der Reparatur 5.4 ruft die **Station** die Funktion der Spielenden selbst auf (Feld `station_ruft` in der Mission, `aufruf=ruft(...)` in der Testdatei). Geprüft wird nur der Rückgabewert. Über dem Editor steht, welchen Aufruf die Station macht, und nach dem Lauf, was sie zurückbekommen hat. So wird die Kernfehlvorstellung „`print` statt `return`“ unmittelbar sichtbar: Auf dem Monitor steht die richtige Zahl, die Station bekommt aber `None`. Die Variablenanzeige zeigt das Hauptprogramm und darunter den Arbeitsbereich der Funktion mit Parametern und lokalen Variablen. Fehlt die Funktion oder passt die Zahl der Parameter nicht, erklärt das Spiel das mit eigenen Meldungen (`station_funktion_fehlt`, `station_argumente`).

| Nr. | Mission | PRIMM | Typ | Lernziel | Adressierte Fehlvorstellung | Begründung der Mechanik |
|---|---|---|---|---|---|---|
| 5.1 | Wann läuft das Werkzeug? | Vorhersagen | Vorhersage (Auswahl) | Funktion läuft erst beim Aufruf | Funktion läuft schon bei `def` | Ein `print` im Rumpf macht die Reihenfolge sichtbar. |
| 5.2 | Der Arbeitsbereich | Ausführen | Vorhersage mit Schrittmodus | Parameter und lokale Variablen | Parameter sind global | Parameter und Variable im Hauptprogramm heißen gleich. Im Schrittmodus stehen beide getrennt nebeneinander. |
| 5.3 | print oder return? | Untersuchen | Vorhersage (Auswahl) | `print` zeigt an, `return` gibt zurück | `print` statt `return` | Zwei Fassungen desselben Werkzeugs; jede falsche Option entspricht einer Verwechslung. |
| 5.4 | Schild ohne Wirkung | Untersuchen | Reparatur | `print` durch `return` ersetzen | `print` statt `return` | Die Station ruft auf und bekommt `None`; die Rückmeldung nennt den Wert auf dem Monitor. |
| 5.4b | Wiederholung: Kühlung ohne Wirkung | Untersuchen | Reparatur (Variante) | `print` durch `return` ersetzen | dieselbe | Neue Rechnung, dieselbe Fehlerstelle. |
| 5.5 | Fehlender Parameter | Verändern | Reparatur | Parameter und Argumente zuordnen | Anzahl der Argumente egal | Die Station übergibt zwei Werte. Der Fehler wird an der def-Zeile erklärt. Zufällige Kosten entlarven die fest eingetragenen 15 kW. |
| 5.5b | Wiederholung: Flugzeit | Verändern | Reparatur (Variante) | Parameter und Argumente zuordnen | dieselbe | Division statt Multiplikation; die Rückmeldung erkennt die alte feste 2. |
| 5.6 | Werkzeug erweitern | Verändern | Verändern | Weiteren Parameter auswerten | — | Wahrheitswert als Parameter; Randfälle 0 Drohnen mit und ohne Schild. |
| 5.7 | Sortieranlage | Selbst schreiben (mit Gerüst) | Parsons mit Einrückung | Funktion mit Schleife, `return` danach | `return` in der Schleife | Die Einrückung von `return` entscheidet. Ablenker `print(schwere)` und `def` ohne Parameter. |
| 5.8 | def abwehr(angriffe) | Selbst schreiben | Schreiben | Liste zurückgeben, Funktion wiederverwenden | Rückgabe vs. Ausgabe | Dr. Pips `gegenmassnahme()` ist vorgegeben und wird in der eigenen Funktion aufgerufen. Randfälle: leere Folge, unbekannter Angriff. |
| 5.9 | Live-Einsatz: Werkzeugtest | Selbst schreiben | Schreiben, Live-Einsatz (Freigabeprüfung 5) | Funktion für beliebige Argumente | Lösung gilt nur für das Beispiel | `return` in der Schleife ist hier richtig (vorzeitiges Ende). Randfälle: keine Angriffe, kein Vorrat, Vorrat reicht genau. |

## 18. Kapitel 6 „Daten-Forensik“: Missionen im Einzelnen

Kapitel 6 setzt die Freigabestufe 5 voraus. Eine höhere Stufe gibt es nicht, deshalb ist der Live-Einsatz „Spurensicherung“ keine Freigabeprüfung; wer alle Missionen löst, erhält das Modulabzeichen. Das Kapitel bringt Text-Methoden (`split`, `strip`, `lower`, `replace`, `startswith`) und verbindet sie mit Listen und Funktionen aus den Kapiteln 4 und 5. Wie dort ruft die Station die Funktionen auf. Die Daten sind Protokollzeilen der Form „Uhrzeit;Absender;Text“; die Tests erzeugen sie zufällig, damit eine Auswertung nicht auf ein Beispiel passt, sondern allgemein stimmt. Die Story löst das Rätsel um das Wartungsprotokoll auf: Kein Mensch an Bord, sondern eine ferngesteuerte Wartungseinheit.

| Nr. | Mission | PRIMM | Typ | Lernziel | Adressierte Fehlvorstellung | Begründung der Mechanik |
|---|---|---|---|---|---|---|
| 6.1 | Zeilen zerlegen | Vorhersagen | Vorhersage (Auswahl) | `split` liefert eine Liste | `len` zähle Zeichen; Index ab 1; Trennzeichen bleibe erhalten | Jede falsche Option steht für genau eine dieser Annahmen. |
| 6.2 | Unveränderliche Texte | Ausführen | Vorhersage mit Schrittmodus | Text-Methoden liefern neue Texte | Methode verändere den Text | Zeile 2 wirft ihr Ergebnis weg; im Schrittmodus bleibt `kennung` sichtbar gleich. |
| 6.3 | Verlorene Ergebnisse | Untersuchen | Zeile anklicken | Gespeicherte vs. verlorene Ergebnisse | dieselbe | Die Ausgabe „Warnung in Sektor 4“ zeigt, dass die 4 nie ersetzt wurde. |
| 6.4 | Groß oder klein? | Untersuchen | Reparatur | Vergleich ohne Groß-/Kleinschreibung | Python ignoriere Großschreibung | Dr. Pips Werkzeug; Zufallszeilen mit gemischter Schreibweise, Randfall leere Zeile. |
| 6.4b | Wiederholung: Wartung, WARTUNG, wartung | Untersuchen | Reparatur (Variante) | Vergleich ohne Groß-/Kleinschreibung | dieselbe | Mit `startswith` statt `in`; Randfall „Wartung“ nicht am Anfang. |
| 6.5 | Funkprotokoll filtern | Verändern | Verändern | Filtern mit `startswith` | `in` prüfe den Anfang | Fallen: Absender wird im Text anderer erwähnt; `Drohne-71` beginnt wie `Drohne-7`. |
| 6.6 | Wer sendete um 03:12? | Selbst schreiben (mit Gerüst) | Parsons mit Einrückung | Treffer sofort zurückgeben, Standardwert danach | `return` des Standardwerts in der Schleife; `split()` ohne Trennzeichen | Ablenker `split()` und `print(teile[1])`. |
| 6.7 | Verschlüsselte Nachricht | Selbst schreiben | Schreiben | Mehrere `replace` nacheinander | Ergebnis von `replace` nicht gespeichert | Zufällige Nachrichten aus einer Wortliste; Rückmeldung erkennt den unveränderten Text. |
| 6.8 | Frachtbilanz | Selbst schreiben | Schreiben | Zerlegen, bereinigen, `int`, summieren | `in` statt Vergleich; Text statt Zahl | Falle „Wasserfilter“; uneinheitliche Schreibweise und Leerzeichen. |
| 6.9 | Live-Einsatz: Spurensicherung | Selbst schreiben | Schreiben, Live-Einsatz | Auswertung beliebiger Protokolle, Liste ohne Doppelte | Lösung gilt nur für das Beispiel | Randfälle: gelöschtes Protokoll, „Wartung“ nur im Absendernamen, doppelte Absender. |

## 19. Kapitel 7 „Sensordaten“: Missionen im Einzelnen

Kapitel 7 setzt die Freigabestufe 5 voraus und hat wie Kapitel 6 keine Freigabeprüfung. Es bringt das gezielte Abfangen von Fehlern mit `try`/`except` für `ValueError`, `ZeroDivisionError` und `IndexError`. Die Story begründet das: Das Syndikat schickt kaputte Daten, und ein Werkzeug, das bei der ersten Störung abstürzt, ist nutzlos. Leitsatz ist „Errors should never pass silently. Unless explicitly silenced.“ Deshalb fängt das Kapitel nie pauschal ab, sondern immer eine genannte Fehlerart; Mission 7.4 zeigt, was ein `except` ohne Fehlerart versteckt. Für 7.1 gibt es ein neues Vorhersageziel `fehler`: Vorhergesagt wird die Fehlerart.

| Nr. | Mission | PRIMM | Typ | Lernziel | Adressierte Fehlvorstellung | Begründung der Mechanik |
|---|---|---|---|---|---|---|
| 7.1 | Was passiert bei „abc“? | Vorhersagen | Vorhersage (Fehlerart) | `int("abc")` führt zu `ValueError` | `int` liefere 0; Verwechslung mit `TypeError` | Die Optionen trennen Typ- und Wertfehler. |
| 7.2 | Abgefangen | Ausführen | Vorhersage mit Schrittmodus | Ablauf von `try`/`except` | Rest des `try`-Blocks laufe weiter; `except` beende das Programm | Im Schrittmodus sieht man den Sprung aus Zeile 5 in den `except`-Block. |
| 7.3 | Absturz abfangen | Untersuchen | Reparatur | `try`/`except ValueError` | Fehler beenden immer das Programm | Station ruft mit gestörten Meldungen auf; Randfälle: leere Meldung, Leerzeichen, negative Zahl. |
| 7.3b | Wiederholung: Kommazahlen-Sensor | Untersuchen | Reparatur (Variante) | `try`/`except ValueError` | dieselbe | Mit `float()`; Randfall „1,5“ (Komma statt Punkt) ist eine Störung. |
| 7.4 | Zu breit gefangen | Untersuchen | Zeile anklicken | `except` ohne Fehlerart versteckt Tippfehler | `except:` sei sicherer | Ein `NameError` (txt statt text) wird stillschweigend zu `None`. |
| 7.5 | Mittelwert ohne Daten | Verändern | Verändern | Division durch null vermeiden | Leere Liste vergessen | Prüfung vorher oder `except ZeroDivisionError` sind beide richtig. |
| 7.6 | Kanal ohne Signal | Verändern | Verändern | `IndexError` abfangen; mit `while` einen Ausweichkanal suchen | dieselbe wie 7.3 | Randfälle: Index direkt hinter dem Ende, leere Liste, Kanal mit Wert 0, Ausweichen über mehrere Kanäle. Die `while`-Schleife aus Kapitel 3 kommt hier wieder, samt der Gefahr einer Endlosschleife, wenn `nummer` nicht verkleinert wird (verteiltes Üben). |
| 7.7 | Gültige Werte sammeln | Selbst schreiben (mit Gerüst) | Parsons mit Einrückung | `try` in der Schleife | Falsche Fehlerart | Ablenker `except TypeError:` und `append(text)` ohne Umwandlung. |
| 7.8 | Robuster Sensorleser | Selbst schreiben | Schreiben | Maximum gültiger Werte | Startwert 0 beim Maximum | Randfall nur negative Werte entlarvt den Startwert 0. |
| 7.9 | Live-Einsatz: Störsignal | Selbst schreiben | Schreiben, Live-Einsatz | Leere, kaputte und extreme Daten | Lösung gilt nur für das Beispiel | Grenzen -50 und 150 eingeschlossen; Messreihen ganz ohne gültigen Wert. |

## 20. Finale „Stationskern“: Missionen im Einzelnen

Das Finale setzt die Freigabestufe 5 voraus. Es führt keinen neuen Stoff ein, sondern wiederholt die Inhalte aller Kapitel in neuer Kombination (verteiltes Üben, vgl. Cepeda et al., 2006). Nach einer Vorhersage und einer Reparatur folgen vier Live-Einsätze als Abwehrstufen; zwischen Stufe 2 und 3 liegt eine kurze Vorhersage als Atempause. Jede Stufe greift ein früheres Modul auf, jetzt immer als Funktion, die die Station aufruft. Die Wertung entspricht dem Live-Einsatz (Sterne). Im Lehrkraft-Werkzeug erscheinen die vier Stufen in der Übersicht und im Klassenergebnis der Wochen-Simulation. Die Abschlussszene löst Dr. Pips Verbleib auf, zitiert „Now is better than never.“ und erklärt die Python-Anspielungen der Namen.

| Nr. | Mission | PRIMM | Typ | Lernziel | Adressierte Fehlvorstellung | Begründung der Mechanik |
|---|---|---|---|---|---|---|
| F.1 | Alles zusammen | Vorhersagen | Vorhersage (Auswahl) | Funktion, Liste, Schleife, Bedingung und `try` im Zusammenspiel | `except` beende die Schleife | Kurzes Programm, das alle Bausteine verbindet. |
| F.2 | Manipulierte Kernsperre | Untersuchen | Reparatur | Wann `return` in der Schleife richtig ist | `return` im `else` beendet nach dem ersten Element | Ein richtiger Code öffnet den Kern; Randfälle: falscher Code zuerst, keine Eingabe. |
| F.2b | Wiederholung: Störungsmelder | Untersuchen | Reparatur (Variante) | Wann `return` in der Schleife richtig ist | dieselbe | Gegenstück zu F.2: „irgendeine Meldung“ statt „alle Codes“. |
| F.3 | Stufe 1: Radar | Selbst schreiben | Live-Einsatz | Regeln aus Kapitel 2 als Funktion | Lösung gilt nur für das Beispiel | Zufallsobjekte für jeden Zweig, Grenzfälle wie in 2.9. |
| F.4 | Stufe 2: Drohnenwellen | Selbst schreiben | Live-Einsatz | Summe mit Bedingung im Rumpf (Kapitel 3, 4) | `>` und `>=` verwechselt | Randfälle: genau 10 und 11 Drohnen, leere Wellen, keine Welle. |
| F.4p | Funkpause | Vorhersagen | Vorhersage (Auswahl) | `split`, Index und `upper()` verfolgen (Kapitel 4, 6) | `split` liefere Text | Kurze Atempause zwischen zwei Live-Einsätzen mit einer Nachricht von Dr. Pip (Balance-Prüfung, Spannung C6). |
| F.5 | Stufe 3: Angriffsplan | Selbst schreiben | Live-Einsatz | Vorhandene Funktion wiederverwenden, Texte bereinigen, mit Slicing auf 8 Angriffe begrenzen (Kapitel 4, 5, 6) | Python ignoriere Großschreibung und Leerzeichen | Dr. Pips `gegenmassnahme()` ist vorgegeben; unordentliche Namen. Slicing kam vorher nur in 4.8 vor; der Randfall mit elf Angriffen verlangt `angriffe[:8]`. |
| F.6 | Stufe 4: Kernsensoren | Selbst schreiben | Live-Einsatz | Zerlegen, robust umwandeln, Liste ohne Doppelte (Kapitel 6, 7) | Lösung gilt nur für das Beispiel | Randfälle: genau 90, nur Störungen, keine Meldungen. |

---

## Literatur

- Aleven, V., Stahl, E., Schworm, S., Fischer, F., & Wallace, R. (2003). Help seeking and help design in interactive learning environments. *Review of Educational Research, 73*(3), 277–320.
- Becker, B. A., Denny, P., Pettit, R., Bouchard, D., Bouvier, D. J., Harrington, B., Kamil, A., Karkare, A., McDonald, C., Osera, P.-M., Pearce, J. L., & Prather, J. (2019). Compiler error messages considered unhelpful: The landscape of text-based programming error message research. In *Proceedings of the Working Group Reports on Innovation and Technology in Computer Science Education (ITiCSE-WGR '19)* (S. 177–210). ACM. https://doi.org/10.1145/3344429.3372508
- Black, P., & Wiliam, D. (1998). Assessment and classroom learning. *Assessment in Education: Principles, Policy & Practice, 5*(1), 7–74.
- Cepeda, N. J., Pashler, H., Vul, E., Wixted, J. T., & Rohrer, D. (2006). Distributed practice in verbal recall tasks: A review and quantitative synthesis. *Psychological Bulletin, 132*(3), 354–380.
- Deci, E. L., & Ryan, R. M. (2000). The “what” and “why” of goal pursuits: Human needs and the self-determination of behavior. *Psychological Inquiry, 11*(4), 227–268.
- Denny, P., Luxton-Reilly, A., & Carpenter, D. (2014). Enhancing syntax error messages appears ineffectual. In *Proceedings of the 2014 Conference on Innovation & Technology in Computer Science Education (ITiCSE '14)* (S. 273–278). ACM.
- du Boulay, B. (1986). Some difficulties of learning to program. *Journal of Educational Computing Research, 2*(1), 57–73.
- Ericson, B. J., Margulieux, L. E., & Rick, J. (2017). Solving Parsons problems versus fixing and writing code. In *Proceedings of the 17th Koli Calling International Conference on Computing Education Research* (S. 20–29). ACM.
- Gesellschaft für Informatik (GI) (2008). *Grundsätze und Standards für die Informatik in der Schule. Bildungsstandards Informatik für die Sekundarstufe I.* Beilage zu LOG IN, 28(150/151).
- Gesellschaft für Informatik (GI), Arbeitskreis „Bildungsstandards SII“ (2016). *Bildungsstandards Informatik für die Sekundarstufe II.* Beilage zu LOG IN, 36(1), S. 1–88. Berlin: LOG IN Verlag. Beschluss vom 29.01.2016.
- Guo, P. J. (2013). Online Python Tutor: Embeddable web-based program visualization for CS education. In *Proceedings of the 44th ACM Technical Symposium on Computer Science Education (SIGCSE '13)* (S. 579–584). ACM.
- Hattie, J., & Timperley, H. (2007). The power of feedback. *Review of Educational Research, 77*(1), 81–112.
- Kapur, M. (2008). Productive failure. *Cognition and Instruction, 26*(3), 379–424.
- Kultusministerkonferenz (KMK). (1989/2004). *Einheitliche Prüfungsanforderungen in der Abiturprüfung Informatik* (EPA). Beschluss vom 01.12.1989 i. d. F. vom 05.02.2004.
- Lister, R., Adams, E. S., Fitzgerald, S., Fone, W., Hamer, J., Lindholm, M., McCartney, R., Moström, J. E., Sanders, K., Seppälä, O., Simon, B., & Thomas, L. (2004). A multi-national study of reading and tracing skills in novice programmers. *ACM SIGCSE Bulletin, 36*(4), 119–150.
- Parsons, D., & Haden, P. (2006). Parson's programming puzzles: A fun and effective learning tool for first programming courses. In *Proceedings of the 8th Australasian Conference on Computing Education (ACE '06)* (S. 157–163).
- Qian, Y., & Lehman, J. (2017). Students' misconceptions and other difficulties in introductory programming: A literature review. *ACM Transactions on Computing Education, 18*(1), Article 1.
- Ryan, R. M., & Deci, E. L. (2000). Self-determination theory and the facilitation of intrinsic motivation, social development, and well-being. *American Psychologist, 55*(1), 68–78.
- Sentance, S., Waite, J., & Kallia, M. (2019). Teaching computer programming with PRIMM: A sociocultural perspective. *Computer Science Education, 29*(2–3), 136–176.
- Sorva, J. (2012). *Visual program simulation in introductory programming education* (Dissertation). Aalto University. *(Anhang mit Fehlvorstellungskatalog zu prüfen)*
- Sorva, J. (2013). Notional machines and introductory programming education. *ACM Transactions on Computing Education, 13*(2), Article 8.
- Sweller, J. (1988). Cognitive load during problem solving: Effects on learning. *Cognitive Science, 12*(2), 257–285.
