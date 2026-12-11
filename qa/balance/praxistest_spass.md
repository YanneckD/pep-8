# Praxistest „Lernen und Spaß“: Raumstation PEP-8

*Für die Lehrkraft, die den Test durchführt, und eine zweite Person als Beobachter:in. Der Test misst beides: ob Jugendliche freiwillig weiterspielen und ob sie messbar etwas lernen. Er ergänzt den Leitfaden `qa/praxistest.md` (Test mit lautem Denken bei 3 bis 5 Einzelpersonen, prüft die Verständlichkeit von Aufgaben). Empfohlene Reihenfolge: zuerst jenen kleinen Test, dann die gröbsten Textprobleme beheben, dann diesen Klassentest.*

## 1. Rahmen

| | |
|---|---|
| **Gruppe** | eine ganze Klasse (15–28 Personen), Klasse 9 oder 10, möglichst ohne Programmierunterricht vorher |
| **Zeit** | 2 Doppelstunden (2 × 90 min) im Abstand von höchstens einer Woche, dazwischen freiwilliges Spielen zu Hause |
| **Inhalt** | Kapitel 0 bis 3. Das sind die Kapitel der Balance-Prüfung, und Kapitel 3 ist laut Bericht die kritischste Stelle. Modellzeit für K0–K3: 78 min. Anfänger brauchen erfahrungsgemäß deutlich länger, deshalb erreichen nicht alle Kapitel 3. Das ist eingeplant (Auswertung je erreichtem Kapitel). |
| **Personen** | Lehrkraft (leitet und hilft nur technisch) und eine Beobachter:in je 6 bis 8 Lernende (Kollegin, Referendar, Lehramtsstudentin) |
| **Material** | Web-Build offline im Computerraum, persönliche Zugangsschlüssel aus dem Lehrkraft-Werkzeug (damit die Exporte gültig sind), Vor- und Nachtest auf Papier (Form A und B), Fragebogen auf Papier, Beobachtungsbögen, Uhr |
| **Datenschutz** | Nur Pseudonyme wie im Spiel. Die Bögen tragen das Pseudonym, keinen Namen. Keine Bildschirm- oder Tonaufnahmen ohne schriftliches Einverständnis der Eltern. Die Beobachtung gilt dem Spiel, nicht der Person, und das wird der Klasse vorher so gesagt. |

## 2. Ablauf

**Doppelstunde 1**

| Minuten | Was | Hinweis |
|---|---|---|
| 0–5 | Begrüßung, Zugangsschlüssel eingeben | „Wir testen das Spiel, nicht euch. Der Test wird nicht benotet.“ |
| 5–17 | **Vortest** (Abschnitt 5), Form A für die eine Hälfte, Form B für die andere | ohne Hilfsmittel, 12 min |
| 17–80 | **Spielen**, jede Person für sich | Die Lehrkraft hilft nur technisch. Inhaltliche Fragen: „Was sagt der Hinweis-Knopf?“ Die Beobachter:innen führen den Bogen (Abschnitt 3). |
| 80–88 | **Freie Phase**: „Ihr seid für heute fertig. Wer will, darf bis zum Klingeln weiterspielen. Alle anderen dürfen leise etwas anderes machen.“ | Messung „freiwillig weiterspielen“ (Abschnitt 3.2). Eine echte Alternative anbieten (z. B. Lesen, Hausaufgaben), sonst ist Weiterspielen nicht freiwillig. |
| 88–90 | Hinweis: „Ihr dürft zu Hause weiterspielen, müsst aber nicht.“ | nicht als Hausaufgabe aufgeben |

**Zwischen den Terminen:** Freiwilliges Spielen zu Hause wird über die Zeitstempel der Abgaben im Export sichtbar (jede Abgabe hat das Feld `zeit`, siehe `core/learning/mission_session.gd`).

**Doppelstunde 2**

| Minuten | Was | Hinweis |
|---|---|---|
| 0–5 | Weiterspielen, wo man aufgehört hat | Spielstand liegt im Browser. Prüfen, ob es derselbe Rechner und derselbe Browser ist. |
| 5–62 | **Spielen** | Beobachtung wie in Doppelstunde 1 |
| 62–68 | **Freie Phase** wie oben | zweite Messung |
| 68–70 | **Export** erstellen und abgeben (Profil → Abgabe) | Datei im Schulordner sammeln |
| 70–76 | **Fragebogen** (Abschnitt 4) | vor dem Nachtest, damit der Test die Stimmung nicht färbt |
| 76–88 | **Nachtest**, jeweils die *andere* Form als im Vortest | 12 min |
| 88–90 | Dank | |

**Optional nach zwei Wochen:** derselbe Nachtest noch einmal (Behaltensleistung).

## 3. Beobachtung

### 3.1 Beobachtungsbogen (je beobachteter Person eine Zeile pro Ereignis)

Jede Beobachter:in betreut 6 bis 8 Personen und geht langsam herum. Notiert werden **Uhrzeit**, **Mission** (steht oben im Missionsbildschirm) und ein **Kürzel**:

| Kürzel | Ereignis | Kürzel | Ereignis |
|---|---|---|---|
| **S** | seufzt, stöhnt, lehnt sich zurück | **Ü** | überspringt eine Story-Einblendung (vor dem Lesen) |
| **L** | lacht, freut sich hörbar | **G** | liest eine Story-Einblendung ganz |
| **F** | flucht, ärgert sich, schlägt auf den Tisch | **H** | öffnet einen Hinweis |
| **N** | Neugier: „Oh!“, zeigt dem Nachbarn etwas, liest freiwillig das Logbuch | **R** | klickt erkennbar wahllos (Vorhersage ohne Lesen, alle Zeilen markieren) |
| **A** | fragt den Nachbarn oder schaut ab | **W** | wendet sich ab: anderes Fenster, Handy, Gespräch über anderes |
| **X** | hört auf zu spielen (Abbruch vor der freien Phase) | **E** | Erfolgsmoment: Live-Einsatz bestanden, Reaktion |

| Pseudonym | Uhrzeit | Mission | Kürzel | Notiz (wörtliches Zitat, falls hörbar) |
|---|---|---|---|---|
| | | | | |

**Besonders beobachten** (Vermutungen aus dem Bericht, die hier bestätigt oder widerlegt werden):

| Stelle | Vermutung | Was zählt als Bestätigung |
|---|---|---|
| k01_m01–m04 | Vier Klick-Aufgaben in Folge langweilen Spielfreudige | gehäuft **S/W/R** |
| k01_m09 | Langer Auftrag (98 Wörter, drei neue Dinge) überfordert | gehäuft **H**, **S**, Lösung aufgedeckt |
| k02_m03, k01_m03 | „Zeile anklicken“ wird durch Probieren gelöst | **R**, im Export `versuche` ≥ 2 bei vielen |
| k02_m09 | Steilstelle, Abbruch bei Unsicheren | **F/X**, mehrere Fehlversuche, Hinweise gemieden |
| Kapitel 3, Mitte | Enttäuschung, weil keine Drohnen zu sehen sind | **W/S**, Äußerungen wie „langweilig“ |
| Story | Wird von vielen übersprungen | Anteil **Ü** zu **G** |

### 3.2 Freiwilliges Weiterspielen

- In jeder freien Phase nach 2 Minuten zählen: Wer spielt noch? Nach 5 Minuten noch einmal zählen.
- Aus den Exporten: Anzahl der Personen mit mindestens einer Abgabe **außerhalb der Unterrichtszeit** und Zahl ihrer Missionen. Achtung: Die Zeitstempel im Export sind in **UTC** (`Time.get_datetime_string_from_system(true)`). Im Winter also eine Stunde zur Ortszeit addieren, im Sommer zwei.

## 4. Fragebogen nach dem Spielen (10 Fragen, ca. 5 min)

**Auswahl der Instrumente** (geprüft am 11.12.2026):

| Instrument | Verfügbarkeit | Eignung für Jugendliche | Entscheidung |
|---|---|---|---|
| **PENS** (Ryan, Rigby & Przybylski, 2006) | **nicht frei verfügbar**, Rechte bei Immersyve. 19 bzw. 21 Items je nach Quelle. Struktur nur teilweise bestätigt (Johnson, Gardner & Perry, 2018). | für Erwachsene entwickelt | **nicht verwendet**, nur als Denkrahmen (Kompetenz, Autonomie) |
| **GEQ** (Game Experience Questionnaire) | frei im Umlauf, aber nie regulär veröffentlicht. Die 7-Faktor-Struktur ließ sich nicht bestätigen (Law, Brühlmann & Mekler, 2018, N = 633). | unklar | **nicht verwendet** |
| **EGameFlow** (Fu, Su & Yu, 2009) | veröffentlicht in *Computers & Education* 52(1) | an Studierenden validiert, lang | nicht verwendet |
| **KIM**, Kurzskala intrinsischer Motivation (Wilde, Bätz, Kovaleva & Urhahne, 2009, *ZfDN* 15, 31–45) | frei zugänglich (pedocs). Deutsche Kurzform des Intrinsic Motivation Inventory, 12 Items (Interesse, Kompetenz, Wahlfreiheit, Druck); akademische Nutzung des IMI erlaubt | **an Schülerinnen und Schülern geprüft** (N = 174, Museumsbesuch). Das Alter der Stichprobe wurde hier nicht nachgeprüft. | **verwendet**: 6 der 12 Items |
| **miniPXI** (Haider et al., 2022) | veröffentlicht, 11 Einzel-Items, Englisch | an Erwachsenen geprüft, Einzel-Item-Reliabilität .51–.83 | **verwendet**: 1 Konstrukt (Neugier), eigene Übersetzung, nur beschreibend auswerten |

**Hinweis zum Wortlaut:** Die KIM-Items unten sind sinngemäß wiedergegeben und auf „das Spiel“ bezogen. **Vor dem Einsatz mit dem Originalwortlaut in Wilde et al. (2009) abgleichen.** Die übrigen Items sind eigene Formulierungen und nicht validiert. Ausgewertet wird deshalb nur auf Gruppenebene, nie für einzelne Personen.

Skala für 1–8: **1 = stimmt gar nicht · 2 · 3 · 4 · 5 = stimmt völlig**

| Nr. | Frage | Quelle | misst |
|---|---|---|---|
| 1 | Das Spiel hat mir Spaß gemacht. | KIM, Interesse | Spaß |
| 2 | Ich fand das Spiel interessant. | KIM, Interesse | Spaß |
| 3 | Ich glaube, ich war im Spiel ziemlich gut. | KIM, Kompetenz | Kompetenzerleben |
| 4 | Ich konnte im Spiel so vorgehen, wie ich es wollte. | KIM, Wahlfreiheit | Autonomie |
| 5 | Beim Spielen habe ich mich unter Druck gefühlt. | KIM, Druck | Druck (Live-Einsatz) |
| 6 | Ich wollte wissen, wie die Geschichte weitergeht. | miniPXI, Neugier (eigene Übersetzung) | Neugier |
| 7 | Ich konnte sehen, was mein Code auf der Station bewirkt. | eigene Formulierung | sichtbare Wirkung |
| 8 | Ich würde das Spiel auch freiwillig weiterspielen. | eigene Formulierung | Motivation |
| 9 | Die Story-Texte habe ich … ☐ meistens gelesen ☐ manchmal gelesen ☐ meistens übersprungen | eigene Formulierung | Story-Nutzung (Selbstauskunft) |
| 10 | An welcher Stelle wolltest du am ehesten aufhören, und warum? *(offen)* | eigene Formulierung | Abbruchstellen |

## 5. Vor- und Nachtest (8 Aufgaben, 12 Minuten)

Unabhängig vom Spiel formuliert: keine Namen oder Begriffe aus PEP-8 und keine Aufgabe, die so im Spiel vorkommt. Zwei gleichwertige Formen A und B mit anderen Zahlen. Die eine Hälfte der Klasse bekommt im Vortest A und im Nachtest B, die andere umgekehrt. So wird der Lernzuwachs nicht mit dem Wiedererkennen verwechselt.

**Anweisung:** „Schreibe auf, was das Programm ausgibt. Wenn du es nicht weißt, schreibe ‚weiß nicht‘. Raten ist erlaubt.“

| Nr. | Kapitel | Form A | Lösung A | Form B (Änderung) | Lösung B |
|---|---|---|---|---|---|
| 1 | K0 | `print("A")`<br>`# print("B")`<br>`print("C")` | A, C (zwei Zeilen) | X / Y / Z | X, Z |
| 2 | K1 | `punkte = 10`<br>`punkte = punkte + 5`<br>`punkte = punkte * 2`<br>`print(punkte)` | 30 | Startwert 6, `+ 4` | 20 |
| 3 | K1 | `a = "4"`<br>`b = "2"`<br>`print(a + b)` | 42 (als Text zusammengesetzt) | `"1"`, `"5"` | 15 |
| 4 | K2 | `temp = 30`<br>`if temp > 30:`<br>`    print("heiß")`<br>`elif temp > 20:`<br>`    print("warm")`<br>`else:`<br>`    print("kalt")` | warm | `temp = 20` | kalt |
| 5 | K2 | `alter = 15`<br>`ausweis = False`<br>`if alter >= 16 or ausweis:`<br>`    print("rein")`<br>`else:`<br>`    print("draußen")` | draußen | `alter = 14`, `ausweis = True` | rein |
| 6 | K3 | `summe = 0`<br>`for i in range(4):`<br>`    summe = summe + i`<br>`print(summe)` | 6 | `range(5)` | 10 |
| 7 | K3 | *Das Programm soll 1 + 2 + 3 = 6 ausgeben, gibt aber 3 aus. Welche Zeile ist falsch, und wie muss das Programm richtig aussehen?*<br>`for zahl in range(1, 4):`<br>`    summe = 0`<br>`    summe = summe + zahl`<br>`print(summe)` | Zeile 2 gehört vor die Schleife (nicht eingerückt) | `range(1, 5)`, soll 10 ergeben, gibt 4 aus | wie A |
| 8 | K3 | `guthaben = 25`<br>`schritte = 0`<br>`while guthaben >= 10:`<br>`    guthaben = guthaben - 10`<br>`    schritte = schritte + 1`<br>`print(schritte, guthaben)` | 2 5 | `guthaben = 37` | 3 7 |

**Bewertung:** je Aufgabe 1 Punkt. Aufgabe 7: 1 Punkt nur für Zeile *und* Korrektur. Aufgabe 1: beide Zeilen in der richtigen Reihenfolge.

## 6. Auswertung

### 6.1 Kennzahlen

| Kennzahl | Berechnung | Quelle |
|---|---|---|
| Lernzuwachs je Kapitel | Mittelwert Nachtest − Mittelwert Vortest, getrennt nach Aufgaben je Kapitel (K0: 1 · K1: 2–3 · K2: 4–5 · K3: 6–8). **Nur Personen, die das Kapitel laut Export abgeschlossen haben.** | Tests, Export |
| Normierter Zuwachs | (Nach − Vor) / (Maximum − Vor) je Person, Median je Kapitel | Tests |
| Weiterspiel-Quote | Anteil, der in der freien Phase nach 2 bzw. 5 Minuten noch spielt; Anteil mit Abgaben außerhalb des Unterrichts | Beobachtung, Export |
| Story-Überspring-Quote | Ü / (Ü + G) aus dem Bogen; Selbstauskunft Frage 9 | Beobachtung, Fragebogen |
| Hängestellen | je Mission: Anteil mit Abbruch (X), mehr als 2 Fehlversuchen im Live-Einsatz oder aufgedeckter Lösung | Beobachtung, Export (`versuche`, `hinweise`, `fehlversuche`) |
| Bearbeitungsdauer | Abstand der Abgabe-Zeitstempel aufeinanderfolgender Missionen (Näherung; der Export enthält keine Startzeiten) | Export |
| Stimmung je Stelle | Zahl der S + F gegen L + N + E je Mission | Beobachtung |
| Unterschied stark/schwach | Fragebogen und Abbrüche getrennt für das obere und untere Drittel im Vortest | Tests, Fragebogen |

### 6.2 Wann muss ein Kapitel überarbeitet werden?

Ein Kapitel kommt auf die Überarbeitungsliste, wenn **eines** davon zutrifft:

**Lernen**
- **Kein messbarer Lernzuwachs:** Der mittlere Zuwachs bei den Aufgaben des Kapitels liegt unter 0,2 Punkten je Aufgabe, *oder* weniger als ein Drittel der Personen verbessert sich bei diesen Aufgaben.
- **Lösen ohne Verstehen:** Personen, die die zugehörigen Missionen gelöst haben, lösen die passende Testaufgabe im Nachtest nicht häufiger als Personen, die das Kapitel nicht erreicht haben.

**Hängenbleiben**
- **Mehr als die Hälfte** der Gruppe hängt an derselben Stelle: Abbruch, Lösung aufgedeckt oder mehr als 2 Fehlversuche im Live-Einsatz.
- An einer Mission sind **S + F mehr als doppelt so häufig** wie L + N + E, und das bei mindestens einem Drittel der Gruppe.

**Spaß und Motivation**
- Die Fragen 1 und 2 (Spaß, Interesse) liegen im Mittel **unter 3,0**, *oder* das untere Drittel im Vortest liegt dort mehr als 1 Punkt unter dem oberen. Das wäre das „Can-Problem“: Schwächere steigen aus.
- Frage 5 (Druck) liegt im Mittel **über 3,5**. Dann den Live-Einsatz entschärfen (Bericht, Änderungen 4 und 5, Spannung C3/C5).
- In beiden freien Phasen spielen **weniger als 20 %** weiter, *und* Frage 8 liegt unter 3,0.

**Story**
- Mehr als 70 % überspringen die Story meistens *und* Frage 6 (Neugier) liegt unter 3,0: Die Story trägt nicht. Überspringen viele, aber die Neugier ist hoch, ist das unbedenklich, denn die Aufgaben sind ohne Story verständlich.

### 6.3 Vermutungen aus dem Bericht, die der Test entscheidet

| Nr. | Vermutung (bericht.md) | bestätigt, wenn … |
|---|---|---|
| V1 | Kapitel 3 hat den geringsten Spielreiz (Spielreiz 2) | Kapitel 3 hat den höchsten Anteil S/W je Mission, und Abbrüche häufen sich dort |
| V2 | k02_m09 ist die Abbruchstelle für Unsichere | X oder mehr als 2 Fehlversuche bei mindestens der Hälfte des unteren Vortest-Drittels |
| V3 | Kapitel 1 unterfordert Schnelle | Das obere Vortest-Drittel zeigt in K1 gehäuft W/S und bewertet Frage 4 (Wahlfreiheit) niedrig |
| V4 | „Zeile anklicken“ wird erprobt statt verstanden | viele R-Notizen und `versuche` ≥ 2, aber Testaufgabe 4 (Zweige) im Nachtest nicht besser |
| V5 | Die Story wird gelesen, wenn sie kurz ist | Ü / (Ü + G) unter 50 % und Frage 6 ≥ 3,5 |
| V6 | Spielreiz ist der schwächere Teil, Lernen der stärkere | Lernzuwachs erfüllt die Kriterien, Spaß-Kennzahlen liegen knapp darunter |

### 6.4 Nach dem Test

1. Ergebnisse in die Kapitel-Matrix des Berichts eintragen. Die begründeten Einschätzungen durch beobachtete Werte ersetzen.
2. Nur Änderungen umsetzen, die sowohl ein Lernziel stärken (oder zumindest nicht schwächen) als auch die beobachtete Spaßlücke schließen (Top 10 im Bericht).
3. Nach Änderungen: `npm run qa` (automatische Prüfungen), danach `python qa/balance/messen.py` (Textmengen, Abfolgen), dann einen erneuten Kurztest mit einer anderen Klasse.

## 7. Quellen

- Fu, F.-L., Su, R.-C., & Yu, S.-C. (2009). EGameFlow: A scale to measure learners' enjoyment of e-learning games. *Computers & Education*, 52(1), 101–112. *(geprüft)*
- Haider, A. et al. (2022). miniPXI: Development and validation of an eleven-item measure of the Player Experience Inventory. *Proceedings of the ACM on Human-Computer Interaction (CHI PLAY)*. *(geprüft; vollständige Autorenliste und Seitenangaben nicht geprüft)*
- Johnson, D., Gardner, M. J., & Perry, R. (2018). Validation of two game experience scales: The Player Experience of Need Satisfaction (PENS) and Game Experience Questionnaire (GEQ). *International Journal of Human-Computer Studies*. *(per Suchtreffer erwähnt; Jahrgang und Seiten nicht geprüft)*
- Law, E. L.-C., Brühlmann, F., & Mekler, E. D. (2018). Systematic review and validation of the Game Experience Questionnaire (GEQ): Implications for citation and reporting practice. *Proceedings of CHI PLAY 2018*, 257–270. *(geprüft)*
- Ryan, R. M., Rigby, C. S., & Przybylski, A. (2006). The motivational pull of video games: A self-determination theory approach. *Motivation and Emotion*, 30(4), 347–363. *(geprüft)*
- Wilde, M., Bätz, K., Kovaleva, A., & Urhahne, D. (2009). Überprüfung einer Kurzskala intrinsischer Motivation (KIM). *Zeitschrift für Didaktik der Naturwissenschaften*, 15, 31–45. *(geprüft; Itemwortlaut vor Einsatz mit Original abgleichen)*
