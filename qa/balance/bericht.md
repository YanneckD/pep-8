# Balance-Prüfung „Lernen vs. Spielspaß“: Raumstation PEP-8

*Prüfstand: Arbeitsstand vom 11.12.2026 einschließlich der Behebungen des ersten QA-Durchgangs (Commit `a459767`). Geprüft wurden die Inhaltsdateien `content/de`, der Spielcode `game/` und `core/` (nur gelesen), `docs/didaktik.md`, `docs/content_plan.md` und der ursprüngliche Auftrag. Es wurde nichts am Spiel geändert. Alle Skripte, Rohdaten und das Protokoll liegen in `qa/balance/`.*

**Kennzeichnung jeder Aussage:**
- **[belegt]**: aus Daten oder Code abgelesen, mit Fundstelle bzw. Skript
- **[begründet]**: aus etablierten Design-Prinzipien abgeleitet
- **[Vermutung]**: Einschätzung ohne direkten Beleg. Muss im Praxistest geprüft werden.

**Messgrundlage:** `python qa/balance/messen.py` erzeugt `ergebnisse/messungen.md` und `.json` (Wortzahlen, Typabfolgen, Konzeptvorkommen, Ratbarkeit, Zeitmodell). `sensitivitaet.py` prüft, wie stark das Zeitmodell von den Annahmen abhängt. `matrix.py` zeichnet das Diagramm. Für die Schwierigkeitskurve nutzt der Bericht die Kurve des ersten QA-Durchgangs (`qa/ergebnisse/didaktik.md`). Zeiten sind eine **Modellrechnung**: Ihre Parameter sind Annahmen (Tabelle am Ende von `messungen.md`). Sie taugen zum Vergleich zwischen Kapiteln, nicht als echte Spielzeit.

---

## 1. Gesamturteil in drei Sätzen

PEP-8 ist kein „Arbeitsblatt mit Raumschiff-Grafik“. Das Programmieren ist durchgehend die Spielhandlung: Je nach Annahmen sind 65 bis 79 % der Modellzeit aktive Codearbeit, die Story bleibt schlank (2 136 Wörter im ganzen Spiel), und die Kernmechanik „die Station ruft deine Funktion auf, nur `return` wirkt“ ist intrinsische Integration im Sinne von Habgood & Ainsworth.
Die Schwäche liegt auf der Spaßseite, und zwar in drei Bereichen:
- **Spektakel:** Die Spielwelt reagiert sachlich mit Balken, Radarpunkten und Förderband, ohne Ton. Ausgerechnet das Kapitel „Drohnenschwärme“ zeigt keine Drohnen.
- **Autonomie:** Der Weg ist einspurig und ohne optionale Ziele. Die geplanten Herausforderungen unter Mitschülern und der Werkzeugkasten fehlen.
- **Vorhersehbarer Rhythmus:** Die Kapitel 2 bis 7 folgen fast demselben Ablaufmuster.

Lerntechnisch sind zwei Lücken zu schließen: Bei „Zeile anklicken“ verrät die Rückmeldung die Lösung, Vorhersagen gelten auch falsch beantwortet als gelöst, und einige Konzepte (`while`, f-Strings, Slicing) kommen nur einmal vor. Mit den kleineren Änderungen aus Abschnitt 5 lässt sich beides verbessern, ohne Lernzeit zu opfern.

---

## 2. Kapitel-Matrix

![Kapitel-Matrix](kapitel_matrix.svg)

*Diagramm: `kapitel_matrix.svg`, erzeugt von `matrix.py`. Dreiecke markieren Kapitel mit einem Abstand von 2 oder mehr zwischen beiden Achsen. Kein Kapitel liegt „unten links“.*

**Bewertungsgrundlage:**
- **Lerndichte:** Anteil aktiver Codearbeit, PRIMM-Vollständigkeit, Ratbarkeit, verteiltes Üben, Dichte neuer Konzepte.
- **Spielreiz:** sichtbare Wirkung, Neugier/Story, Abwechslung, Autonomie, Herausforderungskurve (Abschnitt B2 im Anhang).

Beide Werte sind **[begründet]** und stützen sich auf die **[belegten]** Messgrößen in der Tabelle.

| Kap. | Lerndichte | Spielreiz | Abstand | Begründung (Kurzform) |
|---|---|---|---|---|
| 0 Erwachen | 3 | 3 | 0 | 3 Missionen, 69 % aktiv, PRIMM-Lücke (kein run/investigate, M-04). Keine Maschine, nur Textausgabe. Starker Story-Haken (gestörter Funkspruch von Dr. Pip, 14-Stunden-Frist) und schnelles Erfolgserlebnis. |
| 1 Notstrom | 4 | 3 | 1 | Alle PRIMM-Phasen, 75 % aktiv. Schwierigkeit flach (Werte 2–4, Plateau). Die ersten 4 Missionen sind Klick-Aufgaben in Folge. Energieverteiler nur in 3 von 10 Missionen. Kapitelende ohne Rätsel-Haken (nur „Als Nächstes brauchen wir Bedingungen“). |
| 2 Radar | 4 | 3,5 | 0,5 | 78 % aktiv. Radar mit Freund/Feind-Symbolen in 6 von 9 Missionen. Die Sabotage-Story (Hintertür-Kennung) ist mit der Reparaturaufgabe verwoben. Steilstelle vor dem Live-Einsatz (+8, M-05). „Zeile anklicken“ lässt sich ohne Verstehen lösen. Starkes Kapitelende (Syndikat-Funkspruch). |
| 3 Abwehr | 4 | **2** | **2** | 77 % aktiv, Schleifen sauber aufgebaut. Spielreiz klar unter dem Versprechen: Das Kapitel heißt „Drohnenschwärme“, gezeigt wird aber eine Zahlenanzeige („Abwehrturm“ als Balken). Der Live-Einsatz ist eine Summenrechnung, kein Abwehrkampf. `while` wird hier eingeführt und danach nie wieder gebraucht. |
| 4 Mutterschiff | 4,5 | 3,5 | 1 | 84 % aktiv (höchster Wert), Listen dicht geübt. Boss-Fantasie mit zufälliger Angriffsliste, Förderband-Maschine. Sprung bei k04_m05 (+8,5). Gutes Kapitelende (Wärmequelle, Pips Werkzeugkiste). |
| 5 Werkzeugkasten | **5** | 3 | **2** | Didaktisch das stärkste Kapitel: Die Station ruft die Funktion auf, nur `return` wirkt, `print` erscheint nur auf dem Monitor, und „Rückgabe None: keine Wirkung“ ist in der Maschine sichtbar. Spielerisch dagegen wenig Neues: dieselben Maschinen, und der „Werkzeugkasten“ ist nur Thema, eigene Funktionen werden nicht aufbewahrt. Der Live-Einsatz ist leichter als die Mission davor (11 gegenüber 15). |
| 6 Daten-Forensik | 4 | 4 | 0 | Höhepunkt der Neugier: Entschlüsseln, Zeitstempel und die Enthüllung von W-12 ergeben sich aus den Daten. Maschine nur in 2 von 9 Missionen, aber das Rätsel trägt. Sprung bei k06_m05 (+9,5). |
| 7 Sensordaten | 4,5 | 3 | 1,5 | `try/except` gut eingebettet (Pip lebt, Störsignal). Schwierigkeit steigt bis 17,5 im Live-Einsatz (höchster Wert im Spiel). |
| F Stationskern | 4 | 4 | 0 | Abrufübung aller Konzepte („Die Regeln kennst du aus Kapitel 2“, jetzt als Funktion) und Auflösung der Story. Aber 4 Live-Einsätze hintereinander, nur Schreiben (Frustgefahr für Can), und kein Modify/Run (M-04). |

**Lesart:** Kein Kapitel ist ein „Arbeitsblatt mit Raumschiff“ (unten rechts mit Lerndichte 4–5 und Spielreiz 1–2), aber **Kapitel 3** liegt nahe daran. **Kapitel 5** verschenkt Spielreiz, obwohl seine Kernmechanik am besten integriert ist. Kein Kapitel ist „Schokolade ohne Lernen“: Lerndichte unter 3 kommt nicht vor.

---

## 3. Mechanik-Tabelle (Prüfung A1)

LM-GM-Zuordnung in Anlehnung an Arnab et al. (2015): Welche Lernmechanik setzt welche Spielmechanik um? **„Ohne Python sinnlos?“** prüft die intrinsische Integration (Habgood & Ainsworth, 2011): Ist der Lerninhalt die Spielhandlung, oder nur die Eintrittskarte zu ihr?

| # | Mechanik | Status | Lernmechanik (LM) | Spielmechanik (GM) | Ohne Python sinnlos? | Urteil |
|---|---|---|---|---|---|---|
| 1 | **Vorhersage** (Auswahl/Freitext) vor dem Ausführen | gebaut, 18 Missionen | Hypothese bilden, Ausführungsmodell prüfen | Wette/Quiz, sofortige Auflösung | Ja | **Kern**, ohne Einsatz: Falsche Antworten gelten als gelöst und bringen sogar „Eigenständig gelöst“ [belegt: `mission_session.gd:242,251`, `game_state.gd:108-114`] |
| 2 | **Ausführen im Schrittmodus**, Spur zurückspulen | gebaut | Beobachten, Demonstration, Notional Machine | Zeitsteuerung/Replay | Ja | **Kern** |
| 3 | **Zeile anklicken** | gebaut, 6 Missionen | Analysieren, Identifizieren | Suchen/Markieren | Ja | **Kern**, per Durchprobieren lösbar: Die Rückmeldung nennt die falschen Zeilen [belegt: `mission_screen.gd:497`] |
| 4 | **Parsons** mit Ablenkern und Einrückung | gebaut, 7 Missionen | Strukturieren, Ordnen, Syntaxbelastung senken | Puzzle (Ziehen) | Ja | **Kern** |
| 5 | **Reparatur** (Dr. Pips bzw. sabotierter Code) | gebaut, 13 Missionen | Debuggen, fremden Code lesen | Sabotage-Rätsel | Ja | **Kern**. Ein Musterbeispiel für Kopplung: Die Sabotage ist zugleich Story (k02: Hintertür-Kennung) |
| 6 | **Verändern** | gebaut, 12 Missionen | Modifizieren, Transfer | Upgrade/Erweitern | Ja | **Kern** |
| 7 | **Schreiben** (Simulator) | gebaut | Erstellen | Bauen | Ja | **Kern** |
| 8 | **Live-Einsatz** mit Zufallswellen, Randfällen, Probelauf | gebaut, 11 Einsätze | Anwenden, Verallgemeinern, Testen, Leistungsnachweis | Bosskampf, Wellen | Ja: Fest eingetragene Werte scheitern an der nächsten Welle | **Kern** |
| 9 | **Station ruft Funktion auf, nur `return` wirkt** (ab Kapitel 5) | gebaut, 23 Missionen | `print` vs. `return` erleben, Funktionsbegriff | Ursache und Wirkung in der Welt | Ja | **Kern**, beste intrinsische Integration im Spiel |
| 10 | **Maschinen** (Energieverteiler, Radar, Anzeige/Turm, Band) | gebaut, in 36 von 73 Missionen | Rückmeldung, Ausführungsmodell sichtbar | Spielwelt reagiert | Ja (zeigt Werte des eigenen Codes) | **Kern bzw. Verstärker**. Wirkung sachlich, kein Spektakel |
| 11 | **Variablen-Kisten, Listen-Regal, Funktions-Arbeitsbereich** | gebaut | Notional Machine | – | Ja | **Kern** (Lernwerkzeug) |
| 12 | **Fehlererklärungen** mit markierter Zeile | gebaut | Rückmeldung, Fehler lesen lernen | ZEN kommentiert | Ja | **Verstärker** |
| 13 | **Hinweise in 3 Stufen** (Simulator kostenlos, Live kostet Punkte) | gebaut | Hilfsgerüst, Hilfesuche | Ressourcen/Kosten | Ja | **Verstärker** |
| 14 | **Sterne** (Korrektheit, Robustheit, Eigenständigkeit) | gebaut | Bewertungskriterien, Randfälle bedenken | Bewertung in 3 Sternen | Ja (Robustheit = Randfälle) | **Verstärker** |
| 15 | **Freigabepunkte** (100 − Fehlversuche − Hinweise) | gebaut | Leistungsbewertung | Punkte | Nein, die Zahl ist austauschbar | **Dekoration**: doppelt zu den Sternen; einzige Funktion ist die Rangliste der Wochen-Simulation |
| 16 | **Freigabestufen 1–5** (schalten Kapitel frei) | gebaut | Beherrschung vor Neuem | Level/Schlüssel | Teilweise | **Verstärker** |
| 17 | **Stationsansicht**: Module leuchten nach Kapitelende | gebaut | Fortschritt sichtbar | Welt verändert sich | Nein (ginge mit jedem Quiz) | **Verstärker**, eher schwach (nur Fensterlichter/Farbe) |
| 18 | **Story-Szenen von ZEN** (Konzept einführen, z. B. k01_start: „Dafür gibt es Variablen“) | gebaut | Problem vor Konzept, Vorwissen aktivieren | Erzählung | Teilweise | **Verstärker** |
| 19 | **Logbücher von Dr. Pip, Funksprüche, Syndikat** | gebaut, je Kapitel 1–3 Einträge | (Kontext, Sinnstiftung) | Rätsel/Mystery | Nein | **Verstärker** (Neugier) |
| 20 | **Optionales Logbuch „Namen“, geheimes Abzeichen für `import this`** | gebaut | Neugier auf Python-Kultur | Easter Egg | Ja (`import this`) | **Verstärker**, klein |
| 21 | **Abzeichen** „Eigenständig gelöst ×n“, „Gedankenleser“, „Ausführungsmodell im Kopf“ | gebaut | Belohnt selbstständiges Lösen und richtige Vorhersagen | Sammeln | Teilweise | **Verstärker**, aber durch Fehler 1 und 3 entwertet |
| 22 | **Abzeichen** „Freigabestufe n“, „Modul n abgeschlossen“ | gebaut | – | Sammeln | Nein | **Dekoration**: doppelt zu Freigabeanzeige und Stationsansicht, aber kostet nichts |
| 23 | **Varianten nach aufgedeckter Lösung** | Mechanik gebaut, **1 Variante im ganzen Spiel** (k01_m05b) [belegt] | Verteiltes Üben | Zweite Chance | Ja | **Verstärker**, praktisch nicht vorhanden |
| 24 | **Persönlicher Bestwert (Ausführungsschritte)** | gebaut, erscheint nur beim erneuten Lösen [belegt: `mission_session.gd:135-138`] | Effizienz, Lösungen vergleichen | Highscore | Ja | **Dekoration** in der heutigen Form (unsichtbares Ziel) |
| 25 | **Effizienz-Abzeichen** | Funktion vorhanden, **nie aufgerufen** [belegt: `scoring.gd:94`] | – | – | – | nicht wirksam |
| 26 | **Werkzeugkasten**: eigene Funktionen bleiben erhalten | **nicht gebaut** [belegt: kein Treffer für „werkzeugkasten“ im Code; Finale nutzt Pips Funktion, nicht die eigene] | Wiederverwendung | Inventar/Crafting | Ja | **fehlt** (größtes ungenutztes Potenzial) |
| 27 | **Herausforderungen unter Mitschülern** („Angriffssimulation entwerfen“) | **nicht gebaut** (`content_plan.md`: „geplant“; kein Code) | Testfälle entwerfen | Gegenseitig herausfordern | Ja | **fehlt** |
| 28 | **Wochen-Simulation** (gemeinsamer Seed, Rangliste im Lehrkraft-Werkzeug) | gebaut | Gemeinsame Besprechung | Wettbewerb | Teilweise | **Verstärker mit Risiko**: Platz nach Punkten, also Fehlversuche und Hinweise bestraft [belegt: `lehrkraft.js:723`] |
| 29 | **Klassenziel** (Lehrkraft-Werkzeug) | gebaut, nur für Lehrkraft sichtbar | – | Kooperation | Nein | **Verstärker**, wirkt nur, wenn die Lehrkraft es zeigt |
| 30 | **Bausteinleiste** | gebaut | Syntaxbelastung senken | Bedienung | – | Werkzeug |

**Ergebnis A1 [begründet]:** Alle 11 Kernmechaniken bestehen den Test „ohne Python sinnlos“. Die Belohnungsschicht (Punkte, Modul-Abzeichen, Bestwert) ist dünn und teilweise Dekoration, schadet aber kaum. Die zwei Mechaniken, die Autonomie und Eingebundenheit tragen sollten (Nr. 26, 27), fehlen.

---

## 4. Persona-Protokolle (Prüfung B1, Kapitel 0–3 und Finale)

*Schrittweiser Durchgang anhand der Inhaltsdateien und des Spielablaufs in `main.gd` (Story vorher/nachher, automatischer Sprung zur nächsten Mission). Die Reaktionen sind **[Vermutung]**, die zugehörigen Fakten **[belegt]**.*

### Lea, 15: gewissenhaft, kein Vorwissen, liest alles
| Stelle | Beobachtung |
|---|---|
| K0 | Klar geführt, 3 kurze Missionen. Die Story (k00_start, 5 Zeilen) erklärt Lage und Rolle. **Neugier** durch den Funkspruch von Dr. Pip. |
| K1 m01–m04 | Vorhersagen mit guten Erklärungen je Antwort, z. B. „In Python bedeutet = aber: Berechne rechts, speichere links.“ **Erfolgserlebnis.** |
| K1 m06 | `input()` und `int()` sind neu in einer Verändern-Aufgabe (Konzeptsprung, Kurve 2,0 → 4,0). Lea schafft es über die Hinweise. |
| **K1 m09** | **Überforderungsrisiko:** 98 Wörter Auftrag (längster in K0–2). Drei Neuheiten auf einmal: Umrechnung von Kelvin, f-String, `round`. Dazu Fachwissen (Prozentrechnung). |
| K2 m09 Live | 72 Wörter, verschachteltes `A or (B and C)`. Steilstelle +8. Lea will es „richtig“ machen und meidet die kostenpflichtigen Hinweise. **Frust möglich.** |
| K3 | Gut aufgebaut. Die Aufgabentexte sind präzise (z. B. „höchstens 50 heißt: 50 zählt noch mit“). |
| Finale | Die Abrufübung tut Lea gut („Die Regeln kennst du aus Kapitel 2“). |
| **Abbruchpunkt** | **keiner** erwartet. Kritische Stellen: k01_m09 und k02_m09. |

### Jonas, 16: will spielen, überspringt jeden Text, ungeduldig
| Stelle | Beobachtung |
|---|---|
| Story | Jede Einblendung hat „Überspringen“ [belegt: `story_overlay.gd:71`]. Die Einstellung „Story nicht automatisch zeigen“ gilt nur für Story *vor* Missionen. Logbücher *nach* Missionen sowie Kapitelanfang und -ende erscheinen trotzdem [belegt: `main.gd:72,84`], also muss Jonas oft wegklicken. |
| Aufträge ohne Story | Verständlich: Jeder Auftrag nennt die bereitgestellten Variablen und das Ziel selbst. Die Story ist für das Lösen **nicht nötig** [belegt: Stichprobe aller Aufträge K0–3]. Gut. |
| K0 | Kein Spektakel: nur Text auf dem Kontrollmonitor. Erträglich, weil es nur 3 Missionen sind (Modell ca. 7 Minuten). |
| **K1 m01–m04** | Vier Klick-Aufgaben in Folge („w w w w“), kein eigener Code, die Maschine nur in m02. Fühlt sich an wie ein Quiz. **Langeweile.** |
| K1 m10 Live | Endlich Wellen. Der Energieverteiler zeigt je Welle ✓/✗. **Kurzer Kick.** |
| K2 | Der Radarschirm mit Symbolen (◆/▲/?) ist das beste visuelle Element in K0–3. |
| **K3** | Erwartung „Drohnenschwärme abwehren“, gezeigt werden Balkenanzeige und Zahlen. **Enttäuschung.** |
| **Abbruchpunkt** | **K3, Mitte (m04–m06) [Vermutung]:** Das Versprechen „Abwehr“ wird nicht eingelöst. Zweiter Kandidat: K1 m04, wenn er vor allem tippen will. |

### Mira, 17: lernt schnell, etwas Scratch-Erfahrung
| Stelle | Beobachtung |
|---|---|
| K0–K1 | 13 Missionen auf Schwierigkeit 1,5–4 [belegt: Kurve], das Plateau in K1 ist vom ersten QA-Durchgang markiert. Es gibt keinen Weg, Bekanntes zu überspringen (Missionen strikt nacheinander [belegt: `game_state.gd:152`]) oder sich durch einen Test zu bewähren. **Unterforderung.** |
| Zusatzherausforderung | Es gibt keine. Der Schritt-Bestwert erscheint erst beim erneuten Lösen, das Effizienz-Abzeichen wird nie vergeben, Bonusaufgaben fehlen [belegt]. Einziger Anreiz: 3 Sterne im Live-Einsatz. |
| K2 | Mehr Futter (`elif`-Reihenfolge, Grenzwerte). Die Sabotage-Story spricht sie an. |
| K3 | Reizvoll ist `range(start, ende, schritt)`. Dass die Schleifenabwehr nur eine Summe ausgibt, empfindet sie als Rechenaufgabe. |
| Finale | Die Kombinationsaufgaben sind auf ihrem Niveau. |
| **Abbruchpunkt** | **Ende K1 / Anfang K2 [Vermutung]**: aus Langeweile, wenn sie ohne Lehrkraft spielt. Im Unterricht spielt sie weiter, aber ohne Flow. |

### Can, 14: unsicher, gibt bei Fehlern schnell auf
| Stelle | Beobachtung |
|---|---|
| K0 m01 | Selbst eine falsche Vorhersage gilt als gelöst, mit erklärender Rückmeldung. **Sehr frühes Erfolgserlebnis** (gut für Can, auch wenn es lerntechnisch unsauber ist, siehe C). |
| Fehlermeldungen | Freundlich und auf Deutsch, ZEN sagt: „Eine Fehlermeldung ist kein Urteil über dich.“ (k01_zen_fehler). Die Fehlerzeile ist markiert. **Hilft.** |
| Hilfe | Im Simulator sind Stufe 1 und 2 frei, die Lösung kommt nach 2 Versuchen. Die Hinweise sind auffindbar, weil der Knopf immer sichtbar ist. **Gut.** |
| K1 m10 Live | Ein Fehlversuch kostet 10 Punkte, und die Meldung „Die Station hat nicht gehalten.“ erscheint in Rot. Darunter steht aber „Kein Problem: Dein Fortschritt bleibt erhalten.“ Vertretbar. |
| **K2 m09 Live** | Steilstelle (+8 nach einer Einzeilen-Aufgabe). Hinweise kosten jetzt Punkte, also meidet Can sie. Die vermiedene Hilfesuche kehrt im Live-Einsatz zurück [begründet nach Aleven et al., siehe `didaktik.md`]. |
| Variante | Hat Can sich die Lösung angesehen, gibt es keine Wiederholungsaufgabe. Nur K1 m05 hat eine Variante [belegt]. |
| Finale | Vier Live-Einsätze hintereinander. Jeder Fehlversuch kostet. |
| **Abbruchpunkt** | **k02_m09 [Vermutung]**: erster Live-Einsatz mit echtem Sprung, Hilfe kostet. Zweiter Kandidat: Finale Stufe 3/4. |

---

## 5. Top 10 Änderungen (sortiert nach Wirkung pro Aufwand)

Aufwand: **S** unter einem halben Tag · **M** 1–3 Tage · **L** über 3 Tage. Alle Vorschläge sind so gewählt, dass sie keine Lernzeit ohne Gegenwert verbrauchen.

| # | Problem | Vorschlag | Wirkung aufs Lernen | Wirkung auf den Spaß | Aufwand |
|---|---|---|---|---|---|
| 1 | „Zeile anklicken“ verrät die falschen Zeilen: alle markieren, Genanntes abwählen, gelöst [belegt]. Falsche Vorhersagen gelten als gelöst und bekommen „Eigenständig gelöst“ [belegt]. | Rückmeldung nur „x Zeilen stimmen noch nicht“, Zeilennummern erst ab dem 3. Versuch. „Eigenständig“ bei Vorhersagen nur für richtige Antworten. Falsche Vorhersagen bleiben „gelöst“ (siehe C1), bekommen aber „Ausführungsmodell abgeglichen“ statt eines Lob-Abzeichens. | Verhindert Lösen ohne Verstehen. Die Abzeichen zeigen wieder echtes Können. | Kompetenzerleben wird glaubwürdig: Ein Abzeichen ist wieder etwas wert. | S |
| 2 | Kapitelende K1 ohne Rätsel. Bei K3 überwiegt die Lernvorschau („Dafür brauchen wir Listen“) den Haken [belegt: Story-Texte]. | Jedes Kapitelende mit einer offenen Frage beenden, wie es K2, K6 und K7 schon tun. Die Lernvorschau als zweiten Satz behalten. Beispiel K1: Die Notbeleuchtung zeigt eine geöffnete Wartungsluke, die laut Protokoll nie geöffnet wurde. | Neutral (die Lernvorschau bleibt) | Neugier (Malone), Zug ins nächste Kapitel | S |
| 3 | Es gibt keine Zusatzherausforderung für Schnelle. Bestwert und Effizienz-Abzeichen sind unsichtbar bzw. nie verwendet [belegt]. | Nach dem Lösen „Bonusziel: Die Musterlösung braucht N Schritte. Schaffst du es mit weniger?“ einblenden und `Scoring.efficiency_badge` anschließen. Nur Schritte zählen, nie Zeichen. | Lösungen vergleichen, Schleife statt Wiederholung, Alternativen ausprobieren | Mira: Herausforderung und Autonomie (optional) | S |
| 4 | Die Wochen-Rangliste sortiert nach Punkten. Wer Hinweise nimmt oder ausprobiert, landet unten [belegt]. Das widerspricht dem Auftrag: kein Wettbewerb in der Leistungssituation. | Die Rangliste durch eine Klassenverteilung ersetzen („Die Klasse hat 87 % aller Wellen gehalten“) und Bestwerte nur bei Schritten (Effizienz) zeigen. Plätze höchstens optional und nur für die Top 3 nennen. | Schützt die Hilfesuche, lädt zum Ausprobieren ein | Eingebundenheit statt Bloßstellung, Schwächere steigen nicht aus | S |
| 5 | Steilstelle vor dem ersten richtigen Live-Einsatz (k02_m09, +8, M-05). k02_m08 ist eine Einzeiler-Aufgabe ohne `elif` und ohne kombiniertes `or (… and …)`. | k02_m08 um eine Stufe erweitern: Schild „aus/halb/voll“ mit `elif` und einer `and`-Bedingung. Oder einen Parsons-Baustein „A or (B and C)“ vor den Live-Einsatz stellen. | Hilfsgerüst schließen, Übung vor Leistung | Flow statt Frust (Can, Lea) | S–M |
| 6 | Vorhersagen haben keinen Einsatz. Der Live-Einsatz beginnt ohne Spannungsaufbau. | **Vorhersage als Wette vor dem Einsatz:** „Wie viele der N Wellen hält dein Code?“ bzw. „Welcher Randfall wird kritisch?“. Liegt die Vorhersage richtig, gibt es einen Bonusstern „Lagebeurteilung“, sonst keinen Abzug. | Selbsteinschätzung, über Randfälle nachdenken, Testdenken | Spannung und Einsatz: Die Vorhersage wird Teil des Abwehrkampfs | M |
| 7 | Scheitern im Live-Einsatz ist wenig lehrreich: Die Spur zeigt nur den Beispielfall, eine verlorene Welle lässt sich nicht nachverfolgen [belegt: `pruefung.py:162-178`]. | „Verlorene Welle ansehen“: Ein Klick auf eine ✗-Welle führt den Code mit genau diesen Werten im Schrittmodus aus. Das zählt als Analyse, nicht als Einsatz. | Debuggen am konkreten Gegenbeispiel (stärkste Rückmeldung) | Scheitern wird interessant: Man sieht, *warum*, und will es nochmal versuchen | M |
| 8 | K3 verspricht Drohnenschwärme und zeigt einen Balken [belegt: Maschine „anzeige“]. | Die Abwehrturm-Anzeige zeigt je Welle Drohnensymbole in der Anzahl `welle * basis`, die vom Schild absorbiert werden. Der Zähler läuft sichtbar hoch. | Macht den Akkumulator sichtbar (Ausführungsmodell) | Spektakel für Jonas, Versprechen eingelöst | M |
| 9 | `while` kommt nur in Kapitel 3 vor (2 Missionen), f-String nur einmal (k01_m09), Slicing, `.startswith` und `is None` je einmal [belegt: `messungen.md`]. Varianten gibt es nur eine. | Content-Anpassung ohne neue Missionen: Die Meldung in K4/K5 als f-String verlangen, im Live-Einsatz von K7 eine `while`-Teilaufgabe (Messung bis zum ersten gültigen Wert), Slicing in Finale Stufe 3. Für jede Reparatur-Mission eine Variante anlegen. | Verteiltes Üben (Wiederholung über Kapitel hinweg) | Kompetenzerleben: „Damals schwer, jetzt nebenbei“ | M |
| 10 | Der Werkzeugkasten ist nur Thema. Eigene Funktionen kommen nie zurück [belegt]. | Funktionen, die in K5/K6 bestanden haben (z. B. `einstufen`, `gegenmassnahme`), im Spielstand speichern. Im Finale steht dann „Dein Werkzeug aus Kapitel 5“ im Startcode statt Pips Fassung (die Musterlösung bleibt als Ersatz). | Wiederverwendung, der eigentliche Sinn von Funktionen | Eigenes wirkt weiter: Kompetenz, Bindung an die Geschichte | M–L |

**Bewusst nicht in der Top 10, aber empfehlenswert:**
- **Ton**, abschaltbar: kurze Signale für gehaltene bzw. verlorene Wellen und für Funksprüche. Es gibt heute keinerlei Audio [belegt]. Lernneutral, stärkt die Atmosphäre. Aufwand M wegen Lizenzen für Tondateien.
- **Herausforderungen unter Mitschülern** (`content_plan.md`). Stärkt beide Seiten (Testfälle entwerfen, Eingebundenheit), Aufwand L. Erst nach Änderung 4 sinnvoll, damit kein Rangdruck entsteht.
- **Rhythmus variieren:** K2–K7 folgen fast identisch dem Muster „w w w t t t o t t“ [belegt]. Ein Parsons- oder Klick-Element zwischen die Schreibaufgaben einzuschieben, durchbricht die Vorhersehbarkeit, ohne Lernzeit zu kosten.

---

## 6. Streichliste

Elemente, die weder Lernen noch Spaß nennenswert tragen:

| Element | Befund | Empfehlung |
|---|---|---|
| **Freigabepunkte** als eigene Zahl | Doppelt zu den Sternen. Bestraft Ausprobieren und Hilfe [belegt: `scoring.gd`]. Einzige Verwendung ist die Wochen-Rangliste. | Streichen bzw. in den Sternen aufgehen lassen. Die Freigabe hängt ohnehin nur am Bestehen. |
| **„Neuer persönlicher Bestwert“** in der heutigen Form | Erscheint nur beim erneuten Lösen. Es gibt keinen Grund für einen zweiten Versuch [belegt]. | Entweder in Änderung 3 überführen (sichtbares Ziel) oder streichen. |
| **`Scoring.efficiency_badge`** | Toter Code, nie aufgerufen [belegt] | In Änderung 3 nutzen oder entfernen. |
| **„Eigenständig gelöst“ für Vorhersage-Missionen** | Wird automatisch vergeben, auch bei falscher Antwort [belegt]. Das Abzeichen verliert dadurch seinen Wert. | Für Vorhersagen streichen (siehe Änderung 1). |
| **Abzeichen „Modul n“ und „Freigabestufe n“** | Doppelt zu Stationsansicht und Freigabeanzeige | Grenzfall: Sie kosten nichts. Behalten, aber nicht weiter ausbauen. |

Die Liste ist kurz, und das ist ein gutes Zeichen: Das Spiel hat kaum Dekoration.

---

## 7. Was nur Menschen beantworten können

| Frage | Warum nicht prüfbar | Wie prüfen |
|---|---|---|
| Macht es tatsächlich Spaß? Wird freiwillig weitergespielt? | Spaß lässt sich nicht aus Daten ablesen | Beobachtung „Weiterspielen nach Stundenende“, Fragebogen (`praxistest_spass.md`) |
| Stimmen die Zeitanteile? | Das Zeitmodell beruht auf Annahmen | Bildschirmaufnahme oder Zeitstempel im Export: Startzeit je Mission ergänzen (Exportdatei hat heute nur Abgabezeiten) |
| Wo brechen die Personas wirklich ab (k02_m09? K3?) | Persona-Durchgänge sind Vermutungen | Beobachtungsbogen mit Stellenliste; Kriterium „mehr als die Hälfte hängt an derselben Stelle“ |
| Wird die Story gelesen oder weggeklickt? | Das Spiel zeichnet keine Story-Nutzung auf (keine Telemetrie, gewollt) | Beobachtung (Strichliste „Überspringen“), Frage im Fragebogen |
| Lernen die Jugendlichen messbar etwas? | Kein Vor- und Nachtest vorhanden | Vor- und Nachtest mit 8 Aufgaben, unabhängig vom Spiel formuliert |
| Ist die sachliche Grafik für 14- bis 17-Jährige reizvoll genug? | Geschmackssache, kulturabhängig | Offene Frage: „Was hat dich gelangweilt?“ |

**Plan:** siehe `qa/balance/praxistest_spass.md`, ein Test in zwei Doppelstunden mit Vor- und Nachtest, Beobachtungsbogen, Fragebogen mit 10 Fragen und Überarbeitungskriterien.

---

## 8. Umsetzung (Stand 11.12.2026)

*Nachtrag: Der Nutzer hat nach Abschluss der Prüfung beauftragt, alle Vorschläge umzusetzen. Die Abschnitte 1 bis 7 und der Anhang beschreiben den Stand **vor** der Umsetzung und bleiben unverändert. Einzelentscheidungen und Uhrzeiten stehen in `log.md`, Abschnitt „Umsetzung (Phase 2)“. Nach jedem Block liefen `qa/alle_pruefungen.py` und die E2E-Tests (Chromium).*

| Vorschlag | Umgesetzt | Abweichung / Anmerkung |
|---|---|---|
| 1 Zeile anklicken, Vorhersagen | Zeilennummern erst ab Versuch 3; falsche Vorhersage „abgeglichen“, ohne Eigenständig-Abzeichen | – |
| 2 Kapitelenden mit offener Frage | K1 (Luke Modul 9), K3 (Signal von innen) | – |
| 3 Bonusziel Effizienz | Nach dem Lösen: Schritte gegen Musterlösung, Abzeichen „Effizient“ | Nur Code-Aufgaben, nicht Parsons (feste Bausteine) |
| 4 Klassenergebnis statt Rangliste | Lehrkraft-Werkzeug: „Die Klasse hat X % aller Wellen gehalten“, Personen alphabetisch | Keine optionale Top-3-Anzeige: Ein Platz wäre wieder ein Rang |
| 5 Steilstelle k02_m08 | Schild „voll/halb/aus“ mit `elif` und `and`, 9 Testfälle | – |
| 6 Vorhersage als Wette | „Lagebeurteilung“ als Auswahlfeld vor dem Live-Einsatz, Abzeichen „Lageoffizier“ | Frage nach der Zahl gehaltener Wellen in drei Stufen; der Randfall-Tipp war zu schwer auswertbar |
| 7 Verlorene Welle ansehen | Knopf an jeder verlorenen Welle, gleicher Seed, zählt nicht als Versuch | – |
| 8 Drohnen in K3 | Drohnen-Symbole, gestaffelter Einflug, Explosion bzw. Durchbruch; auch fin_m04 | – |
| 9 Verteiltes Üben, Varianten | f-String in k04_m06, `while`/`try` in k07_m06, Slicing in fin_m05; 10 neue Varianten (1 gab es schon) | `while`-Teilaufgabe als Index-Schleife mit `IndexError` statt „bis zum ersten gültigen Wert“, weil k07_m06 so ohne neuen Auftrag auskommt |
| 10 Werkzeugkasten | `abwehr` (K5) und `messwert` (K7) kommen ins Finale; Bildschirm „Werkzeugkasten“ | Pips Fassung bleibt Ersatz, solange keine eigene bestanden hat |
| B3-1 Vorhersage im Gerät | Marker „▲ deine Vorhersage“ in der Maschine; Anzeigen für k01_m01 und k03_m01 | – |
| B3-2 k01_m09 | Auftrag gekürzt, Akku-Anzeige | – |
| C2 Story aus | Gilt jetzt für alle Funksprüche vor und nach Missionen; übersprungene Einträge sind im Logbuch als „neu“ markiert | Kapitelanfänge und -enden bleiben |
| C5 Hilfe im Live-Einsatz | Erster Hinweis frei | – |
| C6 Erholung im Finale | Vorhersage-Mission F.4p „Funkpause“ zwischen den Live-Stufen | – |
| Streichliste | Freigabepunkte gestrichen, Bestwert-Meldung durch Bonusziel ersetzt, `efficiency_badge` angeschlossen, Eigenständig bei falscher Vorhersage gestrichen | Modul- und Freigabe-Abzeichen bleiben (wie empfohlen) |
| Ton | Sechs im Code erzeugte Signale, abschaltbar | Keine Tondateien, daher keine Lizenzfragen |
| Herausforderungen (C4) | Entwerfen, prüfen, als `.pep8h` weitergeben, laden, lösen; ab Freigabestufe 5 | Vereinfacht: nur Daten in der Datei, kein Zufallsgenerator und kein eigener Prüfcode (Begründung in `content_plan.md`). Kein Vergleich, nur „gelöst“ |
| Rhythmus | Nicht durch Umstellen der Reihenfolge, sondern durch neue Elemente im Ablauf | Begründung in `docs/didaktik.md`, Abschnitt 9 |

**Nebenbei behoben:** Der neue Bildschirm „Herausforderungen“ nutzte nicht die volle Breite (Inhalt in der ScrollContainer ohne `EXPAND_FILL`, auf dem Bildschirmfoto sichtbar). Werkzeugkasten, Logbuch und Abzeichen sind gleich aufgebaut und haben dieselbe Korrektur bekommen; in der Standards-Tabelle von `didaktik.md` standen Kapitel 2 bis 7 noch als „geplant“.

**Offen:** Ob die Änderungen den Spielreiz tatsächlich heben, kann nur der Praxistest zeigen (`praxistest_spass.md`). Die Kapitel-Matrix in Abschnitt 2 ist deshalb bewusst **nicht** neu bewertet worden.

---

# Anhang: Prüfungen im Einzelnen

## A2 Lerndichte [belegt durch Zählung, Zeiten = Modell]

| Kap. | Missionen (Sim/Live) | Modellzeit | aktiv Code | Anleitung | Story | Animation | Nav./Laden | **Anteil aktiv** | Story-Wörter | längste Strecke ohne Eingabe |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 3 (3/0) | 7:27 | 5:04 | 0:30 | 1:15 | 0:00 | 0:38 | **68 %** | 174 | 0:43 |
| 1 | 10 (9/1) | 22:48 | 17:05 | 2:29 | 1:54 | 0:14 | 1:05 | **75 %** | 257 | 0:51 |
| 2 | 9 (8/1) | 23:21 | 18:10 | 2:17 | 1:36 | 0:18 | 1:00 | **78 %** | 217 | 0:44 |
| 3 | 9 (8/1) | 24:30 | 18:57 | 2:33 | 1:46 | 0:14 | 1:00 | **77 %** | 242 | 0:52 |
| 4 | 9 (8/1) | 32:18 | 27:07 | 2:14 | 1:43 | 0:14 | 1:00 | **84 %** | 232 | 0:48 |
| 5 | 9 (8/1) | 26:15 | 20:46 | 2:23 | 1:50 | 0:16 | 1:00 | **79 %** | 250 | 0:57 |
| 6 | 9 (8/1) | 26:38 | 20:43 | 2:58 | 1:43 | 0:14 | 1:00 | **78 %** | 231 | 0:57 |
| 7 | 9 (8/1) | 33:05 | 27:34 | 2:33 | 1:44 | 0:14 | 1:00 | **83 %** | 237 | 0:44 |
| F | 6 (2/4) | 29:18 | 22:52 | 2:30 | 2:11 | 0:59 | 0:45 | **78 %** | 296 | 0:56 |
| **Σ** | 73 | 3:45 h | 2:58 h | 20 min | 16 min | 3 min | 8 min | **79 %** | 2 136 | |

**Empfindlichkeit** (`ergebnisse/sensitivitaet.md`): Mit langsamer Leserin (120 WpM) sinkt der Anteil auf 75 %, bei halbierter Codezeit auf 69 %. Im ungünstigsten Fall (halbe Codezeit, 120 WpM, 10 s Laden je Lauf) liegt er bei 65 %, Kapitel 0 bei 56 %. **Der Richtwert „deutlich über der Hälfte“ hält in allen Szenarien.** Jonas überspringt die Story und liegt deshalb immer höher. Ladezeit laut erstem QA-Durchgang: Python nach 1,9 s bereit (lokal, Chromium, `qa/ergebnisse/ladezeit.json`). Das Modell nimmt vorsichtiger 8 s an.

**Längste Strecke ohne eigene Eingabe:** höchstens 57 s (vor k05_m09 und k06_m09: Einsatz-Briefing plus 98 bzw. 113 Wörter Auftrag). Der Richtwert von 2 Minuten wird überall deutlich eingehalten. Ich halte für diese Zielgruppe einen strengeren Richtwert für passend: **unter 1 Minute vor einer Leistungssituation**, weil Lesen unter Druck schlechter gelingt [begründet]. Auch der wird knapp eingehalten. Kritisch sind die langen Live-Aufträge (k06_m09: 113 Wörter, fin_m06: 101). Sie sind Lesestrecke direkt vor der Prüfung.

**Abweichung vom Richtwert, begründet:** Die Lerndichte ist eher **zu hoch** als zu niedrig. Das Spiel hat fast keine Erholungszonen: weniger als 10 % Story und Animation, keine Mission ohne Code. Für Jonas fehlt dadurch der Kontrast, der Action spürbar macht [begründet: Flow braucht Wechsel von Anspannung und Erholung]. Mehr Lesezeit ist trotzdem keine gute Antwort. Empfehlenswerter ist mehr *Wirkung* je Lauf (Änderungen 7 und 8).

**Übung vor Leistung** (`messungen.md`, Abschnitt „Übung vor Leistung“): Jeder Live-Einsatz hat im selben Kapitel mindestens 2 aktive Simulator-Missionen zum Kernkonzept, meist 4–5. Ausnahmen:
- k02_m09: `elif` nur 1-mal und `and/or` nur 2-mal vorher geübt (Steilstelle, Änderung 5).
- k04_m09: `elif` im Kapitel 0-mal, insgesamt 2-mal.
- Finale: absichtlich ohne neue Übung (Abrufübung). `.strip()` wurde nur 2-mal zuvor genutzt, darunter nie in einer Live-Aufgabe.

## A3 Lernlücken [belegt]

1. **Nur einmal geübt, dann nie wieder:**
   - f-String (k01_m09, im Auftrag gefordert und später nie wieder)
   - `round()` (k01_m09)
   - Slicing (k04_m08)
   - negativer Index (nur gelesen, k04_m01)
   - `.startswith()` (k06_m05)
   - `.replace()` (nur K6)
   - `is None` (k07_m08)
   - **`while`** (k03_m04 und k03_m08, danach nie wieder, auch nicht im Live-Einsatz von K3). `while` ist Lehrplanstoff (Auftrag 5.1), wird aber nicht gefestigt.
   - `elif` nur in K2 und K4, `range()` nur in K3/K4, `input()` nur in K1/K3. Das ist vertretbar, weil ab K5 Daten als Parameter kommen.
2. **Verteiltes Üben gelingt bei den Kernkonzepten:** Zuweisung, Vergleich, `if`, `for`, Akkumulator, Liste/`append`, `def`/`return` tauchen in jedem späteren Kapitel aktiv wieder auf. Schleifen werden in K4–K7 und im Finale 5- bis 8-mal wieder gebraucht.
3. **Ohne Verstehen lösbar:**
   - **Zeile anklicken (6 Missionen):** per Durchprobieren in 2 Versuchen lösbar, weil die Rückmeldung die falschen Zeilen nennt [belegt: `mission_screen.gd:494-499`].
   - **Vorhersage (18 Missionen):** Die Ratechance liegt bei 25 % (4 Optionen; nur K0 m01 hat 3). Raten kostet aber nichts, denn jede Antwort schließt die Mission ab. Lerntechnisch ist das tragbar, weil die Rückmeldung danach erklärt (Vorhersage = Selbstüberprüfung, keine Prüfung). Die Belohnung „Eigenständig gelöst“ belohnt aber das Raten (Änderung 1).
   - **Parsons (7 Missionen):** 4–8 Bausteine plus 2 Ablenker mit Einrückung. Durchprobieren ergibt sehr viele Kombinationen. Die Testrückmeldung grenzt ein, macht Raten aber nicht effizient [begründet]. Unkritisch.
   - **Live-Einsätze:** Durch Zufallswerte und Randfälle sind fest eingetragene Lösungen ausgeschlossen. Mutantentests des ersten QA-Durchgangs: 26 „Überlebende“, siehe `qa/bericht.md`. Unkritisch.

## B2 Spaßfaktoren je Kapitel

*Malone (1981): Herausforderung, Neugier, Fantasie. Csikszentmihalyi (1990): Flow. Ryan, Rigby & Przybylski (2006): Kompetenz, Autonomie, Eingebundenheit.*

**Sichtbare Wirkung [belegt]:** Nach „Ausführen“ springt die Spur ans Ende, und die Maschine zeigt sofort das Ergebnis (`mission_screen.gd:_load_trace`). Im Live-Einsatz wird jede Welle 0,9 s lang mit ✓ oder ✗ angezeigt.

Missionen mit Maschine je Kapitel:

| K0 | K1 | K2 | K3 | K4 | K5 | K6 | K7 | F |
|---|---|---|---|---|---|---|---|---|
| 0/3 | 3/10 | 6/9 | 5/9 | 4/9 | 6/9 | 2/9 | 5/9 | 5/6 |

Die übrigen Missionen haben nur Variablen-Kisten und den Monitor. Die Wirkung ist **sachlich** (Balken, Radarpunkt, Band), es gibt keine Explosion, keinen Ton und keine Partikel. Die Stationsansicht zeigt den Fortschritt (Module leuchten), verändert sich aber nur am Kapitelende. **Urteil [begründet]:** mehr als ein grüner Haken, weniger als Spektakel. Gut gelungen ist die *Bedeutung* der Wirkung („Rückgabe None: keine Wirkung“ ist didaktisch erstklassig). Schwach ist die *Wucht*.

**Herausforderung und Flow [belegt: Kurve aus `qa/ergebnisse/didaktik.md`]:**
- Auf Kapitelebene ist ein klares **Sägezahnmuster** zu sehen: Jedes Kapitel beginnt mit leichten Vorhersagen (Erholung), steigt an und gipfelt im Live-Einsatz.
- **Plateau:** Kapitel 1 bleibt durchgehend bei 2–4 (Mira).
- **Steilstellen:** k02_m09 (+8), k04_m05 (+8,5), k06_m05 (+9,5).
- **Umgekehrte Spitze:** In K5 ist der Live-Einsatz (11) leichter als k05_m08 (15). Für Can ist das gut, als Bewährungsprobe aber flach.
- **Finale:** ein Hochplateau (10–15) aus 4 Live-Einsätzen ohne Erholung.

**Abwechslung [belegt: `messungen.md`]:**
- Keine Mission eines Typs mehr als dreimal hintereinander, außer im Finale (Schreiben/Live 4×).
- Aber die Kapitel 2–7 haben fast dasselbe Interaktionsmuster „wählen ×3 → tippen ×3 → ordnen → tippen ×2“. Nach dem zweiten Kapitel weiß man, was kommt [begründet: Vorhersehbarkeit dämpft Neugier].
- **Neue Elemente:**

| K1 | K2 | K3 | K4 | K5 | K6 | K7 | F |
|---|---|---|---|---|---|---|---|
| Energieverteiler | Radar | Anzeige | Förderband | Funktionsaufruf durch die Station | – | Vorhersageziel „Fehler“ | Mehrstufenkampf |

Neue Gegnertypen gibt es nur als Text (Schwarm, Mutterschiff, Störsignal), nie als Grafik.

**Neugier und Story [belegt: Story-Dateien]:**
- Das Syndikat ist vor der Enthüllung spürbar: Funksprüche in K1, K2 (Ende), K3, K5, K6 und K7, immer mit Bezug zur Handlung („Sie haben unsere Hintertür gefunden. Dann eben mit Schwärmen.“).
- Kapitelenden mit offener Frage: K0 ✓ (14-Stunden-Frist), K1 ✗ (nur Lernvorschau), K2 ✓, K3 ◐, K4 ✓, K5 ✓, K6 ✓✓ (W-12 entlarvt, Pip lebt), K7 ✓.
- Dr. Pips Logbücher haben je 2 Sätze (rund 40 Wörter). Sie sind kurz genug, um freiwillig gelesen zu werden [Vermutung], und bauen einen echten Spannungsbogen auf: von der Dateigröße des Protokolls bis zum Versteck in Modul 9.
- Die Story ist **schlank** (rund 29 Wörter je Mission) und trägt trotzdem [begründet].

**Autonomie [belegt]:** einspurig. Die Missionen sind strikt nacheinander freigeschaltet, die Kapitel über Freigabestufen. Echte Wahl gibt es nur bei:
- eigenen Lösungswegen (die Tests prüfen Ergebnisse, nicht die Schreibweise)
- dem optionalen Logbuch
- `import this`
- dem Nachspielen für 3 Sterne

Optionale Herausforderungen und eigene Angriffsmuster fehlen. **Das ist der schwächste SDT-Faktor.**

**Kompetenzerleben [belegt]:** Das Finale nimmt die Aufgaben früherer Kapitel als Funktionen wieder auf (fin_m03 sagt ausdrücklich „Die Regeln kennst du aus der Radarwache in Kapitel 2“). Das ist das gewünschte Erlebnis „Damals war das schwer, jetzt …“. Der Werkzeugkasten nutzt das nicht, weil eigene Funktionen nicht gespeichert werden.

**Scheitern [belegt]:**
- Kein „Game Over“, der Fortschritt bleibt erhalten.
- Bis zu 4 gescheiterte Fälle werden mit konkreten Werten erklärt.
- Ein Fehlversuch kostet 10 Punkte.
- Die verlorene Welle lässt sich aber nicht im Schrittmodus nachverfolgen, die Spur zeigt nur den Beispielfall.

**Urteil [begründet]:** eher interessant als bestrafend, mit großem Potenzial (Änderung 7).

**Belohnungen:**
- **Intrinsisch:** Wirkung in der Maschine, Story-Enthüllung, Abrufübung im Finale.
- **Extrinsisch:** Sterne, Punkte, Abzeichen.

**Verleitet zum Abarbeiten statt Verstehen:** „Eigenständig gelöst ×n“ zählt Missionen, auch geratene Vorhersagen. Punkte bestrafen Ausprobieren im Live-Einsatz.

**Atmosphäre [belegt]:** Die Station ist animiert (Sterne funkeln, Gasriese, blinkende Fenster). Story-Texte erscheinen mit Schreibmaschinen-Effekt, ZEN kommentiert Fehler (k01_zen_fehler, k03_zen_schleife). Es gibt **keinen Ton**, und die Erfolgsmeldung im Missionsbildschirm ist ein Standardtext („Mission erfüllt!“). ZEN kommentiert nur über Story-Einträge, und die haben 34 der 74 Missionsdateien.

**Urteil [begründet]:** näher an „Lernplattform mit Hintergrundbild“ als an einer lebendigen Welt, aber stimmig, ernst und schulgeeignet.

| Kap. | Wirkung | Flow | Abwechslung | Neugier | Autonomie | Kompetenz | Spielreiz |
|---|---|---|---|---|---|---|---|
| 0 | gering (kein Gerät) | leicht, kurz | 3 Typen | hoch (Pip-Funk) | gering | schnelles Erfolgserlebnis | 3 |
| 1 | mittel (Verteiler) | Plateau | 4× Klick zu Beginn | mittel, Ende schwach | gering | gut | 3 |
| 2 | gut (Radar) | Steilstelle Live | Muster | hoch (Hintertür) | gering | gut | 3,5 |
| 3 | **gering** (Balken statt Drohnen) | gut | Muster | mittel | gering | gut | **2** |
| 4 | mittel (Band, Boss) | Sprung m05 | Muster | gut | gering | gut | 3,5 |
| 5 | mittel (`return` wirkt) | Live flacher als Training | Muster | gut | gering | Werkzeugkasten nur Thema | 3 |
| 6 | gering (2/9 Gerät) | Sprung m05 | Muster | **sehr hoch** | gering | gut | 4 |
| 7 | mittel | steigt gut | Muster | hoch (Pip lebt) | gering | gut | 3 |
| F | gut (3 Maschinen) | Hochplateau | 4× Live | Auflösung | gering | **sehr gut** (Abrufübung) | 4 |

## B3 Der Jonas-Test

**Würde jemand ohne Interesse an Python Kapitel 0 bis 2 freiwillig zu Ende spielen? Eher nein, nur knapp [Vermutung].**
- **Dafür:** Die Abschnitte sind kurz (Modell: K0 7 min, K1 23 min, K2 23 min). Die Story ist überspringbar und für das Lösen nicht nötig. Der Radar in K2 ist das erste Element mit Spielgefühl.
- **Dagegen:** Bis zum ersten Live-Einsatz (Mission 13 insgesamt) passiert in der Welt wenig Sichtbares. Es gibt keinen Ton, kein Spektakel und keine Wahl.

**Die drei wahrscheinlichsten Abbruchstellen**, und was Jonas halten würde, **ohne** das Programmieren zurückzudrängen:

1. **K1 m01–m04 (vier Klick-Aufgaben in Folge, Maschine nur in m02).** *Was hält ihn:* Die Vorhersagen in K1 sofort an den Energieverteiler koppeln: Nach der Antwort fließt der vorhergesagte Wert neben dem tatsächlichen in die Anzeige, und ein falscher Wert lässt sichtbar ein Modul flackern. Das kostet keine Lernzeit, die Vorhersage bleibt dieselbe.
2. **k01_m09 (98-Wörter-Auftrag mit Kelvin, f-String und `round`, keine Maschine).** *Was hält ihn:* Den Auftrag auf das Ziel verkürzen („Melde: Akku: 40.0 kW bei 21.5 °C“). Die Erklärung des f-Strings als Baustein in die Bausteinleiste verschieben. Die Akkuanzeige des Shuttles als Maschine nutzen.
3. **k02_m09 Live (Steilstelle, 72 Wörter Regeltext).** *Was hält ihn:* die Zwischenstufe aus Änderung 5, die Wette vor dem Einsatz (Änderung 6) und „Verlorene Welle ansehen“ (Änderung 7). Der Einsatz wird dadurch spannender *und* lehrreicher.

## C Spannungsverhältnisse: Wo sich Lernen und Spaß behindern

| # | Spannung | Befund | Auflösung |
|---|---|---|---|
| C1 | **PRIMM-Vorhersagen bremsen** | 24 von 73 Missionen (33 %) sind reine Vorhersage- oder Klick-Aufgaben, oft gehäuft zu Kapitelbeginn (3× in Folge in K1–K6). Ohne Einsatz wirken sie wie ein Quiz [begründet]. Dass jede Antwort „löst“, ist lerntechnisch richtig (Vorhersage als Selbstprüfung, keine Hürde), nimmt aber die Spannung. | Vorhersage als **Einsatz** vor dem Abwehrkampf (Änderung 6), Vorhersage im Gerät sichtbar machen (B3-1). Das Lösen bei falscher Antwort beibehalten, aber ehrlich belohnen (Änderung 1). |
| C2 | **Story unterbricht den Lernfluss** | Kaum. Die Story macht 7 % der Modellzeit aus, die längste Einblendung dauert unter 60 s, und alles ist überspringbar [belegt]. Kleiner Reibungspunkt: Die Einstellung „Story aus“ gilt nicht für Logbücher nach Missionen. | Einstellung auf alle nicht-kritischen Einträge ausweiten. Die Kapitelenden bleiben (Haken). Gelesenes bleibt im Logbuch nachlesbar (bereits vorhanden). |
| C3 | **Punkte führen zu vorsichtigem Abschreiben statt Ausprobieren** | Jeder Fehlversuch kostet 10 Punkte, jeder Hinweis 10–30. Der Probelauf ist frei, prüft aber nur den Beispielfall [belegt]. Wer Punkte maximieren will, testet nicht im Einsatz. Die Sterne bestrafen Fehlversuche dagegen nicht. | Punkte streichen (Streichliste) und nur Sterne behalten, oder Fehlversuche nicht mehr bepunkten. „Verlorene Welle ansehen“ ist ausdrücklich kein Einsatz (Änderung 7). |
| C4 | **Herausforderungen unter Mitschülern werden zum Wettbewerb gegen Schwächere** | Die Herausforderungen sind nicht gebaut. Die vorhandene Wochen-Rangliste sortiert aber nach Punkten [belegt]. Der Auftrag (4.4) fordert dagegen Wettbewerb „nie in der benoteten Leistungssituation“. | Änderung 4: Klassenverteilung statt Platz, Effizienz als einziger Vergleichswert. Herausforderungen später kooperativ rahmen („Die Klasse knackt das Muster von ORION12“). |
| C5 | **Hilfesuche im Live-Einsatz** | Hinweise kosten Punkte. Die vermiedene Hilfesuche, die der Simulator verhindert, kehrt im Live-Einsatz zurück (Can) [begründet]. | Hinweis Stufe 1 im Live-Einsatz kostenlos machen. Die Sterne für Eigenständigkeit reichen als Anreiz. |
| C6 | **Hohe Lerndichte gegen Erholung** | Keine Mission ohne Code, Finale mit 4 Live-Einsätzen am Stück [belegt] | Keine Spielinhalte ohne Code (Auftrag 4.5!). Erholung stattdessen durch *leichte, spektakuläre* Code-Momente, z. B. eine kurze Vorhersage mit großer Wirkung zwischen den Finalstufen. |

---

## Quellen (per Websuche geprüft am 11.12.2026)

| Angabe | Status | Belegt |
|---|---|---|
| Malone, T. W. (1981). Toward a theory of intrinsically motivating instruction. *Cognitive Science*, 5(4), 333–369. | ✓ bestätigt (Scilit, DBLP; DOI 10.1016/S0364-0213(81)80017-1) | Herausforderung, Neugier, Fantasie |
| Habgood, M. P. J., & Ainsworth, S. E. (2011). Motivating children to learn effectively: Exploring the value of intrinsic integration in educational games. *Journal of the Learning Sciences*, 20(2), 169–206. | ✓ bestätigt (DOI 10.1080/10508406.2010.508029) | Intrinsische Integration. Im intrinsischen Spiel wurde mehr gelernt und freiwillig etwa siebenmal länger gespielt (Zusammenfassung, Volltext nicht gelesen). |
| Arnab, S. et al. (2015). Mapping learning and game mechanics for serious games analysis. *British Journal of Educational Technology*, 46(2), 391–411. | ✓ bestätigt (DOI 10.1111/bjet.12113; online bereits 2014) | LM-GM-Modell |
| Ryan, R. M., Rigby, C. S., & Przybylski, A. (2006). The motivational pull of video games: A self-determination theory approach. *Motivation and Emotion*, 30(4), 347–363. | ✓ bestätigt (DOI 10.1007/s11031-006-9051-8). Hinweis: Manche Quellen nennen die Seiten 344–360. Der Mitautor heißt C. Scott Rigby. | PENS: Kompetenz, Autonomie, Eingebundenheit |
| Csikszentmihalyi, M. (1990). *Flow: The Psychology of Optimal Experience*. New York: Harper & Row. | ✓ bestätigt (WorldCat) | Flow: Passung von Herausforderung und Können |

Instrumente für den Praxistest: siehe `praxistest_spass.md`.
