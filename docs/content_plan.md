# Content-Plan: Raumstation PEP-8

Dieses Dokument enthält die Planung der Kapitel 2 bis 7 und des Finales. Umgesetzt sind alle Kapitel von 0 bis 7 und das Finale (die tatsächlichen Missionen weichen im Detail vom Plan unten ab, siehe `didaktik.md`, Abschnitte 13 bis 20).

Für jedes Kapitel sind festgehalten:
- Story-Beitrag
- Python-Inhalte
- Missionsliste mit PRIMM-Phase, Typ, Lernziel und Mechanik
- adressierte Fehlvorstellungen
- neue Spielmechanik bzw. Maschine
- die Freigabestufe, die das Kapitel voraussetzt

Ganz unten folgen das Format für **Herausforderungsdateien** (Mitschülerinnen und Mitschüler fordern sich gegenseitig heraus) und eine **Kurzanleitung, wie Lehrkräfte selbst Missionen anlegen**.

Grundsätze für alle Kapitel:
- Jedes Kapitel durchläuft alle fünf PRIMM-Phasen und endet mit einem Live-Einsatz als Freigabeprüfung oder Abwehr-Einsatz.
- 8 bis 12 Missionen pro Kapitel; mindestens eine Reparatur von Dr. Pips Code und eine Parsons-Aufgabe.
- Zufallswerte in allen Code-Aufgaben. Randfälle passen zum Kapitel, z. B. 0, leere Liste, negative Werte, Grenzwerte bei Vergleichen.
- Story: ein Logbuch von Dr. Pip, ein Funkspruch, ein Hinweis auf das Anaconda-Syndikat pro Kapitel. Überspringbar, geschlechtsneutral, Ansprache mit „du“ und Rufname.
- ZEN zitiert höchstens ein bis zwei Leitsätze aus dem Zen of Python pro Kapitel, passend zur Situation.

---

## Kapitel 2: Radar · Freund-Feind-Erkennung (setzt Freigabe 1 voraus) — umgesetzt

**Story:** Das Radar meldet unbekannte Objekte. Sind es Rettungsshuttles oder Drohnen des Syndikats? Dr. Pips Erkennungscode ist manipuliert und lässt Drohnen mit einer bestimmten Kennung durch. Erster deutlicher Hinweis auf einen Insider.

**Python:** `bool`, Vergleichsoperatoren, `if`/`elif`/`else`, `and`/`or`/`not`, Verschachtelung (sparsam)

**Maschine:** *Radarschirm*. Objekte erscheinen mit Kennung, Geschwindigkeit und Signalstärke. Der Code entscheidet „Freund“, „Feind“ oder „unklar“. Die Einstufung wird farbig *und* mit Symbol angezeigt (◆ Freund, ▲ Feind, ? unklar). Der Schild schaltet je nach Bedrohungsstufe.

| Nr. | Mission | PRIMM | Typ | Lernziel | Fehlvorstellung / Mechanik |
|---|---|---|---|---|---|
| 2.1 | Wahr oder falsch? | predict | Vorhersage (Auswahl) | Wert von Vergleichen vorhersagen (`5 > 3`, `"5" == 5`) | Vergleich liefert Zahl statt Wahrheitswert; `"5" == 5` |
| 2.2 | Freund oder Feind | run | Vorhersage + Schrittmodus | `if`/`else` verfolgen; nur ein Zweig läuft | beide Zweige werden ausgeführt |
| 2.3 | Welche Zeile läuft? | investigate | Zeile anklicken | Bei gegebener Kennung die ausgeführten Zeilen markieren | Einrückung bedeutungslos |
| 2.4 | `=` oder `==`? | investigate | Reparatur | Zuweisung vs. Vergleich | `=` im `if` (Fehlererklärung `syntax_gleich_vergleich`) |
| 2.5 | Manipulierter Filter | modify | Reparatur | Falscher Grenzwert (`>` statt `>=`), Randfall genau auf der Grenze | Grenzwerte; Randfall 50 bei „ab 50“ |
| 2.6 | Drei Bedrohungsstufen | modify | Verändern | `elif` ergänzen | Reihenfolge der Bedingungen (die allgemeinere zuerst verschluckt die speziellere) |
| 2.7 | Kennungen kombinieren | make | Parsons mit Ablenkern | `and`/`or` | „oder“ im Alltagssinn (exklusiv) |
| 2.8 | Schildsteuerung | make | Schreiben | Schild „voll“/„halb“/„aus“ je nach Alarm, Bedrohung und Energie | `or` und `and` in einer `if`-`elif`-Kette |
| 2.9 | Live: Radarwache | make | Live-Einsatz (Freigabe 2) | Zufällige Objektwellen korrekt einstufen | Randfälle auf Grenzwerten; hart kodierte Kennungen scheitern |

---

## Kapitel 3: Abwehrsysteme · Drohnenschwärme (Freigabe 2) — umgesetzt

**Story:** Erste Schwärme greifen an. Die Abwehr muss Welle für Welle reagieren und darf ihre Energie nicht überziehen. Ein Logbuch zeigt, dass Dr. Pip das Wartungsprotokoll untersucht hat, kurz bevor er verschwand.

**Python:** `for` mit `range`, `while`, Zähler, Akkumulator (Summe), Abbruchbedingung

**Maschine:** *Abwehrturm mit Energiespeicher*. Jede Welle wird als Animation abgespielt: Drohnen anfliegen lassen, Schuss oder Schild, Energieanzeige. Ein Schrittzähler zeigt die Effizienz (optionaler Bestwert).

| Nr. | Mission | PRIMM | Typ | Lernziel | Fehlvorstellung / Mechanik |
|---|---|---|---|---|---|
| 3.1 | Wie oft feuert der Turm? | predict | Vorhersage (Freitext) | Anzahl der Durchläufe von `range(n)` | `range(5)` läuft bis 5 einschließlich (off by one) |
| 3.2 | Welle für Welle | run | Schrittmodus | Schleifenvariable beobachten | Schleifenvariable „merkt“ sich alle Werte |
| 3.3 | Summenzähler | investigate | Zeile anklicken | Wo wird der Akkumulator verändert? Wo initialisiert? | Initialisierung in der Schleife |
| 3.4 | Endlose Abwehr | investigate | Reparatur | `while` ohne Änderung der Bedingung (Endlosschleife wird vom Spiel abgebrochen) | Bedingung wird „von selbst“ falsch |
| 3.5 | Energie reicht nicht | modify | Reparatur | Akkumulator falsch initialisiert | Startwert 1 statt 0 |
| 3.6 | Mehr Wellen | modify | Verändern | `range(start, ende, schritt)` | Grenzen von `range` |
| 3.7 | Schildaufbau | make | Parsons | Schleife mit Bedingung im Rumpf, Einrückung | Einrückung entscheidet über Schleifenrumpf |
| 3.8 | Energie über Zeit | make | Schreiben | `while` bis Energie verbraucht, Zähler | Abbruchbedingung um eins verschoben |
| 3.9 | Live: Schwarmabwehr | make | Live-Einsatz (Freigabe 3) | Zufällige Wellenzahl und -stärke; Randfall 0 Wellen | Hart kodierte Wellenzahl scheitert |

---

## Kapitel 4: Angriffsmuster des Mutterschiffs (Freigabe 3) — umgesetzt

**Story:** Ein Drohnen-Mutterschiff erscheint. Es kündigt seine Angriffsfolge an, weil seine Programmierung arrogant ist, und das ist die Chance der Station. Funksprüche des Syndikats werden häufiger.

**Python:** Listen: Index ab 0, negativer Index, `len`, `append`, `in`, Durchlaufen mit `for`, einfaches Slicing

**Maschine:** *Bossgegner-Einsatz*. Die Angriffsliste wird bei jedem Durchlauf zufällig erzeugt, z. B. `angriffe = ["Laser", "Laser", "Rakete", "EMP"]`. Der Code baut eine Liste von Gegenmaßnahmen. Die Animation spielt Angriff und Abwehr paarweise ab. Listen werden als Regal mit Indizes angezeigt.

| Nr. | Mission | PRIMM | Typ | Lernziel | Fehlvorstellung / Mechanik |
|---|---|---|---|---|---|
| 4.1 | Der erste Angriff | predict | Vorhersage (Auswahl) | `angriffe[0]`, `angriffe[1]`, `angriffe[-1]` | Index beginnt bei 1 |
| 4.2 | Wie lang ist die Folge? | run | Schrittmodus | `len`, letzter Index = `len - 1` | IndexError beim Zugriff auf `angriffe[len(angriffe)]` |
| 4.3 | Frachtliste | investigate | Zeile anklicken | Wo wird die Liste verändert (`append`) und wo nur gelesen? | `append` gibt eine neue Liste zurück |
| 4.4 | Falscher Index | investigate | Reparatur | IndexError (Fehlererklärung `index_bereich`) | off by one |
| 4.5 | Passender Schild | modify | Verändern | Durchlaufen, je Angriff Gegenmaßnahme anhängen | Liste wird beim Durchlaufen verändert |
| 4.6 | Ist ein EMP dabei? | modify | Verändern | `in`, Zählen | Zählen ohne Akkumulator |
| 4.7 | Abwehrplan | make | Parsons | Ergebnisliste aufbauen | Reihenfolge `append` / Schleife |
| 4.8 | Vorausplanen | make | Schreiben | Muster erkennen (z. B. auf zwei Laser folgt eine Rakete), Slicing | Grenzen beim Slicing |
| 4.9 | Live: Mutterschiff | make | Abwehr-Einsatz (Freigabe 4 vorbereitend) | Zufällige Angriffsfolgen, Randfall leere Liste | Hart kodierte Folge scheitert |

---

## Kapitel 5: Werkzeugkasten · Maschinen als Funktionen (Freigabe 4) — umgesetzt

**Story:** Dr. Pips Werkzeugkasten wird gefunden: eine Sammlung halbfertiger Funktionen. Die spielende Person führt sie weiter. Eigene Funktionen bleiben im Werkzeugkasten und lassen sich in späteren Kapiteln wiederverwenden. In einer Notiz steht Dr. Pips Verdacht gegen das Wartungsprotokoll.

**Python:** `def`, Parameter, `return` vs. `print`, Wiederverwendung, lokaler Gültigkeitsbereich (Grundlagen)

**Mechanik:** Ab hier ruft die **Station** die Funktion der Spielenden mit Daten auf. Nur der **Rückgabewert** wirkt auf die Maschine: Der Schild baut sich auf, das Paket fährt aufs Band. `print` erscheint nur auf dem Kontrollmonitor. Die Visualisierung zeigt den Funktionsaufruf als eigenen Arbeitsbereich. Der Rückgabewert fährt zur aufrufenden Stelle.

| Nr. | Mission | PRIMM | Typ | Lernziel | Fehlvorstellung / Mechanik |
|---|---|---|---|---|---|
| 5.1 | Was kommt zurück? | predict | Vorhersage | Rückgabewert eines Aufrufs vorhersagen | Funktion läuft schon bei `def` |
| 5.2 | Der Arbeitsbereich | run | Schrittmodus | Parameter, lokale Variablen, Rückkehr | Parameter sind global |
| 5.3 | print oder return? | investigate | Vorhersage (Auswahl) | Maschine reagiert nur auf `return` | **`print` statt `return`** (Kernmission) |
| 5.4 | Schild ohne Wirkung | investigate | Reparatur | `print` durch `return` ersetzen | dieselbe |
| 5.5 | Fehlender Parameter | modify | Reparatur | TypeError bei falscher Argumentzahl | Parameter vs. Argument |
| 5.6 | Werkzeug erweitern | modify | Verändern | Weiteren Parameter mit sinnvoller Bedeutung ergänzen | — |
| 5.7 | Sortieranlage | make | Parsons | Funktion mit Schleife und `return` nach der Schleife | `return` in der Schleife bricht ab |
| 5.8 | `def abwehr(angriffe)` | make | Schreiben | Liste von Gegenmaßnahmen zurückgeben | Rückgabe vs. Ausgabe |
| 5.9 | Live: Werkzeugtest | make | Live-Einsatz (Freigabe 5) | Station ruft Funktion mit Zufallsdaten und Randfällen auf | — |

---

## Kapitel 6*: Daten-Forensik · dem Anaconda-Syndikat auf der Spur (Freigabe 5) — umgesetzt

*Nur umsetzen, wenn es sich natürlich einfügt.* Nach Kapitel 5 ist das der Fall: Die Werkzeuge aus Kapitel 5 werden zur Auswertung benutzt.

**Story:** Höhepunkt des Rätsels. Logbücher, Funkprotokolle und Frachtlisten werden ausgewertet: Wer hat das Wartungsprotokoll eingespielt? Welche Drohne sendete zur Angriffszeit? Wo ist Dr. Pip?

**Python:** String-Methoden (`split`, `lower`, `strip`, `count`, `startswith`, `replace`), Listen + Funktionen kombiniert, optional Dictionaries

**Mechanik:** *Daten-Missionen*. Die Antwort ergibt sich aus Daten, nicht aus Raten. Tests prüfen mit zufällig erzeugten Protokollen, ob die Auswertung allgemein stimmt.

| Nr. | Mission | PRIMM | Typ | Lernziel |
|---|---|---|---|---|
| 6.1 | Zeilen zerlegen | predict | Vorhersage | Ergebnis von `split` |
| 6.2 | Groß oder klein? | investigate | Reparatur | `lower()` vor dem Vergleich; Strings sind unveränderlich |
| 6.3 | Funkprotokoll filtern | modify | Verändern | Liste von Zeilen filtern |
| 6.4 | Wer sendete um 03:12? | make | Schreiben | Zeitstempel suchen, Funktion wiederverwenden |
| 6.5 | Verschlüsselte Nachricht | make | Schreiben | Einfache Ersetzungs-Chiffre entschlüsseln |
| 6.6 | Frachtbilanz (optional mit dict) | make | Schreiben | Zählen pro Kategorie |
| 6.7 | Live: Spurensicherung | make | Live-Einsatz | Zufällige Protokolle korrekt auswerten |

## Kapitel 7*: Korrupte Sensordaten (Freigabe 5) — umgesetzt

**Story:** Das Syndikat stört die Sensoren mit kaputten Daten. Robuste Maschinen dürfen dadurch nicht abstürzen.

**Python:** `try`/`except` (gezielt `ValueError`, `ZeroDivisionError`, `IndexError`), Eingaben prüfen, `isdigit`

| Nr. | Mission | PRIMM | Typ | Lernziel |
|---|---|---|---|---|
| 7.1 | Was passiert bei „abc“? | predict | Vorhersage | `int("abc")` führt zu ValueError |
| 7.2 | Absturz abfangen | investigate | Reparatur | `try`/`except ValueError` |
| 7.3 | Zu breit gefangen | investigate | Untersuchen | Warum `except:` ohne Typ Fehler versteckt („Errors should never pass silently.“) |
| 7.4 | Mittelwert ohne Daten | modify | Verändern | Division durch null vermeiden |
| 7.5 | Robuster Sensorleser | make | Schreiben | Liste mit gemischten Werten verarbeiten |
| 7.6 | Live: Störsignal | make | Live-Einsatz | Randfälle: leere, kaputte und extreme Daten |

## Finale: Angriff auf den Stationskern (Freigabe 5) — umgesetzt

**Story:** Das Syndikat greift den Stationskern direkt an. Dr. Pips Verbleib wird aufgeklärt (Vorschlag: Er hat sich in einem abgeschotteten Modul verschanzt und die Spuren gelegt, denen die Spielenden gefolgt sind). ZEN zitiert zum Abschluss „Now is better than never.“

**Mechanik:** Mehrstufiger Abwehr-Einsatz. Jede Stufe benutzt Werkzeuge aus früheren Kapiteln: Radar-Einstufung, Wellen-Abwehr, Angriffsliste und robuste Sensorauswertung. Die Funktionen aus dem Werkzeugkasten dürfen wiederverwendet werden. Wertung wie im Live-Einsatz, mit einer Gesamtübersicht für die Lehrkraft.

---

## Herausforderungen unter Mitschülerinnen und Mitschülern

**Modus „Angriffssimulation entwerfen“** (Bildschirm „Herausforderungen“ im Stationsmenü, ab Freigabestufe 5, also nach dem Live-Einsatz in Kapitel 5):
1. Eine Person denkt sich eine Regel für `abwehr(angriffe)` aus, schreibt dafür eine Referenzlösung und mindestens drei Angriffsfolgen (je Zeile eine Python-Liste, höchstens 12).
2. Das Spiel führt die Referenz in der Python-Laufzeit auf jeder Folge aus (Aktion `herausforderung_pruefen`, gleiche Schritt- und Zeitgrenzen und Import-Sperre wie Schülercode). Nur wenn sie überall einen einfachen Wert zurückgibt (Zahl, Text, True/False, Listen davon), ist die Herausforderung gültig und kann als Datei gespeichert werden.
3. Andere Personen laden die Datei und schreiben `abwehr(angriffe)` selbst. Gespielt wird sie als Schreib-Mission im Simulator, ohne Hinweise und ohne Musterlösung. Bestanden ist sie, wenn die Rückgabe bei allen Folgen mit der Referenz übereinstimmt (Kommazahlen mit Toleranz, Tupel gelten als Listen).
4. Lernwert: Wer gute Folgen auswählt, muss die eigene Regel durchdrungen haben (Randfälle!). Wer löst, erschließt eine Regel aus Beispielen und Gegenbeispielen.
5. Kein Vergleich: Es gibt weder Punkte noch eine Rangliste, nur „gelöst“. Gelöste Herausforderungen geben keine Abzeichen und keine Freigabe. Die Abgabe für die Lehrkraft enthält nur zwei Zahlen (`herausforderungen: {erstellt, geloest}`).

**Dateiformat** (`.pep8h`, JSON, signiert wie die Abgabe):

```json
{
  "format": "pep8-herausforderung",
  "version": 1,
  "payload": "<JSON-Text, siehe unten>",
  "signatur": "<HMAC-SHA256 über payload mit dem persönlichen Geheimnis, leer ohne Schlüssel>"
}
```

Payload:

```json
{
  "autor": "ORION12",
  "titel": "Doppelschlag",
  "beschreibung": "Auf zwei gleiche Angriffe folgt immer ein EMP …",
  "funktion": "abwehr",
  "parameter": ["angriffe"],
  "faelle": "[{\"angriffe\": [\"Laser\", \"Laser\"], \"erwartet\": [\"Spiegel\", \"EMP\"], \"titel\": \"['Laser', 'Laser']\", \"erwartet_text\": \"['Spiegel', 'EMP']\"}, …]",
  "referenz_ok": true,
  "sprache": "de",
  "spielversion": "0.1.0",
  "erstellt": "2027-01-15T10:00:00"
}
```

- `faelle` ist ein JSON-Text, kein Array: Godot liest jede JSON-Zahl als Kommazahl, der Text bewahrt `1` gegenüber `1.0`. Die erzeugte Testdatei liest ihn mit `json.loads`.
- Die Referenzlösung steht **nicht** in der Datei.
- **Abweichung vom ursprünglichen Plan:** Die Datei enthält keinen Zufallsgenerator (`generator`) und keinen eigenen Prüfcode (`regeln`), sondern nur Daten. Eine fremde Datei kann so keinen Code ins Spiel bringen, und die Prüfung bleibt für 13-Jährige durchschaubar („gleiche Rückgabe wie die Referenz“). Zufallsfälle ließen sich später ergänzen, indem die Referenz beim Laden erneut läuft; dafür müsste sie aber mitgeliefert werden.
- Umsetzung: `python/pep8_runtime/herausforderung.py`, `core/learning/challenge.gd`, `game/screens/challenge_screen.gd`. Die Signatur ordnet eine Datei für die Lehrkraft einer Person zu. Im Spiel wird sie nur als „signiert/unsigniert“ angezeigt, weil fremde Geheimnisse nicht bekannt sind.

---

## Kurzanleitung: Eine Mission anlegen (für Lehrkräfte)

Missionen sind Dateien, kein Programmcode des Spiels. Godot-Kenntnisse sind nicht nötig.

1. Eine Datei `content/de/kapitel_XX/missionen/<id>.json` anlegen. Als Vorlage eignet sich eine vorhandene Mission desselben Typs.
2. Die `id` in die Liste `missionen` der `kapitel.json` eintragen. Die Reihenfolge dort ist die Reihenfolge im Spiel.
3. Bei Code-Aufgaben eine Testdatei `content/de/kapitel_XX/tests/<name>.py` anlegen. Sie braucht:
   - `faelle(zufall)`: liefert eine Liste von `fall(art, werte, eingaben, titel)`.
     Soll die Station eine Funktion der Spielenden aufrufen (ab Kapitel 5), bekommt der Fall `aufruf=ruft("name", arg1, arg2)`. In `pruefe` steht dann der Rückgabewert in `lauf.rueckgabe`, die Argumente in `fall.argumente`. In der Mission beschreibt `station_ruft` (`signatur`, `beschreibung`) den Aufruf für die Anzeige über dem Editor.
   - `pruefe(fall, lauf)`: gibt `None` zurück, wenn bestanden, sonst eine Rückmeldung in einfacher Sprache.
   - optional `anzeige(fall, lauf)` für die Maschinen-Animation im Live-Einsatz.
4. Prüfen mit `python tools/inhalte_pruefen.py`. Das Skript führt die Musterlösung mit vielen Zufallswerten aus und prüft unter anderem:
   - Der Startcode besteht noch nicht.
   - Genau eine Auswahloption einer Vorhersage ist richtig.
   - Alle Story-Verweise existieren.
5. Seite neu laden. Inhalte werden zur Laufzeit geladen, ein neuer Build ist nicht nötig.

Wichtige Felder:

| Feld | Bedeutung |
|---|---|
| `typ` | `vorhersage`, `zeile_anklicken`, `parsons`, `reparatur`, `veraendern`, `schreiben` |
| `primm_phase` | `predict`, `run`, `investigate`, `modify`, `make` |
| `modus` | `simulator` (Lernen) oder `live` (Leistung, Freigabeprüfung) |
| `bezeichner` | Platzhalter für Variablennamen: `{"reserve": "reserve_energie"}`, im Text als `{{reserve}}`. Gilt für Startcode, Lösung, Hinweise, Tests und Visualisierung. |
| `bereitgestellt` | Variablen, die die Station mit Zufallswerten vorgibt (Werte kommen aus den Testfällen) |
| `hinweise` | Zwei oder drei Stufen: Denkanstoß, konkreter Tipp, Lösung |
| `vorhersage` | `frage`, `art` (`auswahl`/`freitext`), `ziel` (`ausgabe`, `variable:name` oder `fehler` für die Fehlerart), `optionen` mit `rueckmeldung`, optional `code` (veränderte Fassung) und `schrittmodus` |
| `visualisierung` | `variablen` (Variablenanzeige) und optional `maschine`: `energieverteiler` (Kapitel 1), `radar` (`einstufung`, `kennung`, `details`), `anzeige` (`wert`, `form` `balken`/`schild`, `max`, `einheit`, `texte`) oder `band` (`eingang`, `ausgang`); bei allen `titel` und `zusatz`. Der Name `rueckgabe` steht für den Rückgabewert an die Station. |
| `zeile_anklicken` | `frage`, `richtige_zeilen`, `rueckmeldung_falsch`, `erklaerung` |
| `parsons` | `zeilen` (richtige Reihenfolge), `ablenker`, `einrueckung` |
| `visualisierung` | `variablen`, optional `maschine` mit `quelle` und `module` |
| `variante` / `ist_variante` | Wiederholungsaufgabe, die nach aufgedeckter Lösung angeboten wird. Sie wird in `kapitel.json` unter `varianten` eingetragen. |
| `fehlvorstellung` | Kennung der adressierten Fehlvorstellung (für Auswertung und Dokumentation) |

**Neue Sprache:** Den Ordner `content/<code>/` mit diesen Dateien anlegen:
- `sprache.json`, `oberflaeche.csv`, `fehler.json`, `pruefung.json`
- die Kapitelordner

Danach die Sprache in `content/index.json` eintragen. Codeänderungen sind nicht nötig. Den Nachweis liefert die englische Beispielmission `content/en/kapitel_01`. Fehlende UI-Texte zeigt `python tools/ui_texte_extrahieren.py --pruefen <code>`.
