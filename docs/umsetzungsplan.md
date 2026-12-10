# Umsetzungsplan Raumstation PEP-8 (erster Durchgang)

Stand: 10.12.2026 · Grundlage: Auftrag „Prompt_Raumstation_PEP-8“ und `docs/spike_bericht.md`

## 1. Architektur

```
┌──────────────────────── Browser-Tab (Hauptthread) ────────────────────────┐
│  Godot 4.7 (Web, nothreads)                                               │
│   game/  Darstellung: Station, Missionsbildschirm, Editor,                 │
│          Visualisierung, Maschinen, Story                                  │
│   core/  Logik ohne UI: TaskEngine, PrimmFlow, Hints, Scoring,             │
│          ErrorExplainer, Save, Profile, Export, Sync, Locale, Content      │
│   core/python/PythonRunner ── JavaScriptBridge ──┐                         │
│                                                  ▼                         │
│  pep8_bridge.js   Warteschlange, hartes Zeitlimit, Neustart                │
│  mobile_editor.js HTML-Eingabefeld für Touch-Geräte                        │
└──────────────────────────────────────┬────────────────────────────────────┘
                                       │ postMessage
┌──────────────────── Web Worker ──────▼────────────────────────────────────┐
│  Pyodide 314 (Python 3.14) + pep8_runtime:                                 │
│   ausfuehrung.py  Tracer, Schritt-/Zeitlimit, input() als Funk, Importsperre│
│   pruefung.py     Testrahmen mit Seed (beispiel / zufall / rand)           │
│   fehler.py       Fehler → Schlüssel + Parameter (Texte in content/)       │
│   lehrkraft.py    Signatur prüfen, Code normalisieren, Ähnlichkeit         │
└────────────────────────────────────────────────────────────────────────────┘
Lehrkraft-Werkzeug: lehrkraft/index.html im selben Build, nutzt dieselbe
Brücke und denselben Worker (gleiche Laufzeit = gleiche Ergebnisse).
Desktop-Entwicklung: LocalPythonRunner → python pep8_cli.py (gleiche Laufzeit).
```

**Ausführungsmodell:** Zuerst wird der Code ausgeführt, danach abgespielt. Python läuft vollständig durch und liefert Spur, Ausgabe, Fehler und Testergebnisse. Godot spielt die Spur ab: Einzelschritt, Wiedergabe, Tempo, Zurückspulen.

**Trennung der Schichten:** `core/` kennt keine Szenen. `game/` liest den Zustand über Signale. Inhalte (Missionen, Texte, Tests, Fehlererklärungen, UI-Texte) sind ausschließlich Dateien in `content/`. Alles GDScript ist statisch typisiert.

## 2. Ordnerstruktur

```
/core            python/ content/ learning/ save/ export/ locale/
/game            station/ mission/ editor/ visualization/ machines/ story/ ui/
/content         index.json (Verzeichnis aller Sprachen/Kapitel)
  /de            sprache.json, oberflaeche.csv, fehler.json, pruefung.json
    /kapitel_00  kapitel.json, missionen/*.json, tests/*.py, story/*.json
    /kapitel_01  …
  /en            Beispiel-Mission als Nachweis „neue Sprache ohne Codeänderung“
/python          pep8_runtime/ (Laufzeit), pep8_cli.py (Desktop)
/web             shell.html, pep8_bridge.js, py_worker.mjs, mobile_editor.js, sw.js,
                 hosting/ (.htaccess, web.config), vendor/pyodide/
/teacher/web     Lehrkraft-Werkzeug (HTML/JS)
/fonts           mitgelieferte Schriften (OFL)
/tests           unit/ (GUT), python/ (unittest), e2e/ (Playwright), content/ (Inhaltsprüfung)
/tools           build_web.mjs, serve.mjs, inhalte_pruefen.py
/docs            didaktik.md, content_plan.md, hosting.md, architektur.md, spike_bericht.md
```

## 3. Datenformate

### 3.1 Inhalte werden zur Laufzeit geladen (Abweichung, bitte bestätigen)
Im Web-Build liegen die Inhalte als normale Dateien im Ordner `content/` neben `index.html` und werden per HTTP geladen; sie sind nicht in die `.pck` eingebacken. **Damit kann eine Lehrkraft Missionen auf dem Schulserver ändern oder ergänzen, ohne Godot zu öffnen.** `content/index.json` listet Sprachen, Kapitel und Missionen (HTTP kann keine Ordner auflisten). `tools/inhalte_pruefen.py` prüft neue Inhalte: Ist das JSON gültig, besteht die Musterlösung alle Tests mit vielen Seeds, scheitert der Startcode wie erwartet? Im Godot-Editor kommen dieselben Dateien aus `res://content`.

### 3.2 Mission (verbesserte Fassung des Beispiels aus 6.11)
```json
{
  "id": "k01_m05_reparatur_typfehler",
  "kapitel": 1,
  "titel": "Dr. Pips Verteiler",
  "primm_phase": "investigate",
  "typ": "reparatur",
  "modus": "simulator",
  "lernziel": "Unterschied zwischen Text und Zahl erkennen und Typumwandlung anwenden",
  "fehlvorstellung": "text_vs_zahl",
  "story": { "vorher": "logbuch_k01_05", "nachher": "funk_k01_05" },
  "auftrag": "Der Verteiler meldet einen Fehler. Finde ihn und repariere den Code, sodass {{gesamt}} die Summe enthält.",
  "bezeichner": { "reserve": "reserve_energie", "zufuhr": "zufuhr", "gesamt": "gesamt" },
  "startcode": "{{reserve}} = \"50\"\n{{zufuhr}} = 25\n{{gesamt}} = {{reserve}} + {{zufuhr}}\nprint({{gesamt}})",
  "musterloesung": "{{reserve}} = 50\n{{zufuhr}} = 25\n{{gesamt}} = {{reserve}} + {{zufuhr}}\nprint({{gesamt}})",
  "tests": "tests/k01_m05.py",
  "schrittlimit": 2000,
  "bausteine": ["int()", "str()", "\"\"", "="],
  "hinweise": [
    "Schau dir an, welchen Typ die beiden Werte haben.",
    "Einer der Werte steht in Anführungszeichen. Was bedeutet das für Python?",
    "{{reserve}} = 50"
  ],
  "visualisierung": { "variablen": true, "maschine": "energieverteiler" },
  "variante": "k01_m05b_reparatur_typfehler"
}
```
Typabhängige Zusatzblöcke:
- `vorhersage`: `{ "frage", "art": "auswahl"|"freitext", "ziel": "variable:energie"|"ausgabe", "optionen": [{ "text", "rueckmeldung", "fehlvorstellung" }] }`. Ob eine Antwort richtig ist, entscheidet die **echte Ausführung**. So kann kein falscher Lösungsschlüssel entstehen; die Rückmeldungen je Option sprechen die Fehlvorstellung an.
- `zeile_anklicken`: `{ "frage", "richtige_zeilen": [3], "rueckmeldung_falsch" }`
- `parsons`: `{ "zeilen": [...], "ablenker": [...], "einrueckung": true }`. Das zusammengesetzte Programm wird ausgeführt und getestet, damit auch andere gültige Reihenfolgen zählen.
- `einsatz` (Live-Einsatz): `{ "wellen": 5, "maschine": "energieverteiler" }`, die Wellen sind die Zufallsfälle der Tests.

Platzhalter `{{name}}` werden in Startcode, Musterlösung, Tests, Hinweisen, Texten und Visualisierung gemeinsam ersetzt (Abschnitt 6.10).

### 3.3 Testdatei (Python, für Lehrkräfte lesbar)
```python
def faelle(zufall):                      # zufall = random.Random(seed)
    liste = [fall("beispiel", {"{{batterie}}": 80}, titel="Beispiel")]
    for i in range(5):
        liste.append(fall("zufall", {"{{batterie}}": zufall.randint(5, 100)}, titel=f"Welle {i + 1}"))
    liste.append(fall("rand", {"{{batterie}}": 0}, titel="Akku leer"))
    return liste

def pruefe(fall, lauf):                  # None = bestanden, sonst Rückmeldung
    erwartet = fall.werte["{{batterie}}"] * 2
    if lauf.variable("{{leistung}}") != erwartet:
        return f"Bei {fall.werte['{{batterie}}']} % erwartet die Station {erwartet} kW."

def anzeige(fall, lauf):                 # optional: Daten für die Maschinen-Animation
    return {"leistung": lauf.variable("{{leistung}}")}
```
Bereits implementiert und getestet (`python/pep8_runtime/pruefung.py`).

### 3.4 Weitere Dateien
| Datei | Inhalt |
|---|---|
| `content/<sprache>/fehler.json` | Schlüssel → verständliche Erklärung mit Platzhaltern (`{name}`, `{vorschlag}`) |
| `content/<sprache>/oberflaeche.csv` | UI-Texte (Schlüssel, Text), werden zur Laufzeit in den `TranslationServer` geladen |
| `content/<sprache>/kapitel_XX/story/*.json` | Logbuch/Funk/Szene: Sprecher (ZEN, Dr. Pip, Funk, Unbekannt), Zeilen, überspringbar |
| Spielstand `user://spielstand.json` | JSON + SHA-256-Prüfsumme (mit festem Salz) → einfaches Bearbeiten fällt auf |
| Zugangsschlüssel | `KLASSE·PSEUDONYM·GEHEIMNIS` mit Prüfzeichen, z. B. `9B-FALKE7-K7QM2XPA9RTD4WZH-Q`; als Code oder als Datei |
| Exportdatei `.pep8` | `{"format":"pep8-export","version":1,"payload":"<JSON-Text>","signatur":"<HMAC-SHA256 hex>"}`. Signiert wird der Payload-Text **byte-genau**; dadurch gibt es keine Probleme mit unterschiedlicher JSON-Formatierung in Godot und Python. Der Payload enthält Schüler-ID, Klasse, Spiel- und Laufzeitversion sowie je Versuch: Mission, Modus, eingereichter Code, Seed, Testergebnisse, Hinweise, Vorhersagen und Zeitstempel. |

## 4. Meilensteine

Ein Meilenstein ist erst fertig, wenn der Web-Build im Browser läuft und die zugehörigen Tests grün sind.

| M | Inhalt | Nachweis |
|---|---|---|
| **M0** ✅ | Spike (siehe Bericht) | 5 Browserprofile grün, 25 Python-Tests |
| **M1** | Grundgerüst: Theme und Schriften, Locale + `oberflaeche.csv`, ContentLoader, TaskEngine (Platzhalter), Code-Editor (CodeEdit, Bausteinleiste, Schriftgröße, Ursprungscode wiederherstellen), HTML-Editor für Touch-Geräte, ErrorExplainer + `fehler.json` | GUT-Tests TaskEngine/ErrorExplainer; E2E: Mission laden, Fehler erscheint auf Deutsch mit markierter Zeile |
| **M2** | Visualisierung: TracePlayer (Schritt, Wiedergabe, Tempo, Zurückspulen), Variablen-Kisten mit Typ (Farbe **und** Symbol), Listen-Regale mit Index 0, Funktions-Arbeitsbereich, Ersetzen-Animation | E2E: Spur vor/zurück, Kisten-Zustand prüfen |
| **M3** | Lernlogik: PRIMM-Ablauf, alle Aufgabentypen, Testrückmeldung in einfacher Sprache, Hinweise mit Kosten je Modus, Wertung (Sterne/Freigabepunkte), Abzeichen, Varianten zur Wiederholung | GUT: Scoring, Hinweiskosten, Freischaltung |
| **M4** | Profil, Speichern mit Prüfsumme, Zugangsschlüssel, signierter Export, `SyncProvider`/`LocalFileProvider`, Spielstand-Sicherung als Datei | GUT: HMAC-Gegenprobe mit Python; E2E: Export herunterladen |
| **M5** | Inhalte: Kapitel 0 (3 Missionen), Kapitel 1 (10 Missionen + Variante), Story, Stationsübersicht, Maschine „Energieverteiler“, Live-Einsatz „Notstrom halten“; englische Beispielmission | Inhaltsprüfung aller Missionen; E2E: Kapitel 1 komplett durchspielen (Musterlösungen) |
| **M6** | Lehrkraft-Werkzeug: Klasse und Schlüssel (druckbar), Import mehrerer Exporte, Signaturprüfung, erneute Ausführung mit Seeds + Abweichungen, Ähnlichkeitsprüfung, Übersicht + CSV, Klassenziel, Wochen-Simulation | E2E: Export aus dem Spiel → Import im Werkzeug → Signatur gültig, Abweichung nach Manipulation erkannt |
| **M7** | Dokumente (`didaktik.md`, `content_plan.md`, `hosting.md`, `architektur.md`, README), Service Worker, Barrierearmut (Tastatur, Kontrast, Schriftgröße), Abnahme-Durchlauf | Abnahmekriterien aus Abschnitt 10 abhaken |

## 5. Kapitel 0 und 1 (Vorschlag)

**Kapitel 0 „Erwachen“** (3 Missionen): (1) Vorhersage: Welche Statusmeldung erscheint zuerst? (`print`, Ablauf von oben nach unten) · (2) Verändern: Die Statusmeldung um den eigenen Rufnamen ergänzen, Kommentare · (3) Selbst schreiben: drei Systemmeldungen in der richtigen Reihenfolge senden. ZEN stellt sich vor; ein optionales Logbuch erklärt die Namensanspielungen und deutet auf `import this` hin (Abzeichen).

**Kapitel 1 „Notstrom“:**

| # | Mission | PRIMM | Typ | Fehlvorstellung / Ziel |
|---|---|---|---|---|
| 1 | Welchen Wert hat `energie` am Ende? | predict | Vorhersage (Auswahl) | „`=` heißt gleich“; eine Variable hält genau einen Wert |
| 2 | Ausführen und vergleichen | run | Vorhersage (Freitext) + Schrittmodus | eigene Vorhersage an der Spur prüfen, Sprung zum ersten abweichenden Schritt |
| 3 | Wo wird `reserve` verändert? | investigate | Zeile anklicken | Zuweisung erkennen |
| 4 | Was passiert, wenn Zeile 3 und 4 getauscht werden? | investigate | Vorhersage + Ausprobieren | Reihenfolge, `x = x + 1` |
| 5 | Dr. Pips Verteiler (`"50"` + `25`) | investigate | Reparatur | Text vs. Zahl (TypeError) |
| 6 | Funkspruch empfangen (`input()` liefert Text) | modify | Verändern | `int()`/`float()` |
| 7 | Drittes Modul versorgen | modify | Verändern | Variablen wiederverwenden |
| 8 | Energieberechnung zusammensetzen | make (mit Gerüst) | Parsons mit Ablenkern | Reihenfolge, Text vs. Zahl |
| 9 | Leistung aus Kelvin und Batteriestand melden | make | Freies Schreiben | Rechnen, `float`, f-String |
| 10 | **Live-Einsatz „Notstrom halten“** (Freigabeprüfung Stufe 1) | make | Freies Schreiben, 5 Zufallswellen + Randfall | verallgemeinern statt fest eintragen |
| 5b | Variante zu Mission 5 (wird angeboten, wenn die Lösung aufgedeckt wurde) | investigate | Reparatur | verteiltes Üben |

Damit kommen alle fünf PRIMM-Phasen und alle Aufgabentypen in Kapitel 1 vor. Parsons steht als „make mit Gerüst“ **nach** den Veränderungsaufgaben: So wird das Gerüst vor dem freien Schreiben abgebaut. Der Auftrag schlägt die Reihenfolge „Parsons vor Reparieren“ vor. Ich weiche bewusst davon ab, weil Mission 8 Typumwandlung braucht, die erst in Mission 5 und 6 eingeführt wird.

## 6. Entscheidungen, die ich bewusst treffe (bitte bestätigen oder korrigieren)

1. **Lehrkraft-Werkzeug als HTML-Seite im selben Build** (`lehrkraft/index.html`), nicht als Godot-Szene. Für Drucklisten, Tabellen, den Import mehrerer Dateien und CSV ist HTML deutlich besser geeignet. Die Seite nutzt dieselbe Python-Laufzeit; das erneute Ausführen liefert deshalb exakt dieselben Ergebnisse wie im Spiel.
2. **Inhalte und UI-Texte werden zur Laufzeit geladen** (3.1). UI-Texte kommen als CSV über `TranslationServer.add_translation`, nicht über Godots Import. So gilt: eine neue Sprache = ein neuer Ordner, ohne Neu-Export.
3. **Mobile Texteingabe über ein HTML-Eingabefeld** (siehe Spike-Bericht).
4. **Unit-Tests mit GUT 9.7.1**. Zusätzlich gibt es Python-Unit-Tests für die Laufzeit und eine automatische Inhaltsprüfung aller Missionen.
5. **Grafik ohne fremde Assets:** Die Station, die Maschinen und die Effekte zeichne ich prozedural in Godot (Formen, Shader, Partikel). Es gibt also keine Lizenzfragen, aber auch keine handgezeichnete Grafik. Schriften: Atkinson Hyperlegible (Braille Institute, OFL) und eine OFL-Monospace-Schrift.
6. **Importe im Schülercode** sind über eine Positivliste geregelt (math, random, time, string, statistics, …). `js`, `pyodide`, Netzwerk, `os` und `sys` sind gesperrt; `sys` ist gesperrt, weil man damit den Tracer abschalten könnte.
7. **Nicht im ersten Durchgang:** Der Modus „Angriffssimulation entwerfen“ (Herausforderungsdateien) ist die Hauptmechanik von Kapitel 4. Ich plane ihn im `content_plan.md` mit Dateiformat, baue ihn aber erst mit Kapitel 4. Die Wochen-Simulation (fester Seed) baue ich, weil sie zum Lehrkraft-Werkzeug gehört.

## 7. Risiken

| Risiko | Gegenmaßnahme |
|---|---|
| Mobile Texteingabe (bestätigt) | HTML-Eingabefeld, Parsons/Vorhersage als Hauptmodus am Smartphone |
| Kein Test auf echtem Safari/iOS/Android möglich | Playwright-WebKit und Emulation; Checkliste für Gerätetests im Spike-Bericht |
| Downloadgröße ca. 15 MB komprimiert | gzip/Brotli am Server, Service Worker, Pyodide lädt parallel zum Intro |
| http-Schulserver: kein Service Worker, kein WebCrypto | HMAC in Godot/Python statt WebCrypto; Spiel läuft auch ohne Service Worker |
| Falsche MIME-Typen am Schulserver | `.htaccess`/`web.config` liegen bei, Systemcheck-Seite zeigt Fehler verständlich |
| Spielstand liegt im Browserprofil; Schulrechner werden oft zurückgesetzt | Spielstand-Sicherung als Datei (Export/Import), Hinweis im README |
| Fälschungsschutz ohne Server | Wie im Auftrag: Signatur + erneutes Ausführen + Ähnlichkeitsprüfung, ehrlich dokumentiert |
| Umfang | Strikte Reihenfolge der Meilensteine; jeder Meilenstein für sich lauffähig |
