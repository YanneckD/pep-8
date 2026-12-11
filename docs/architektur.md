# Architektur

## Überblick

```
┌──────────────────────── Browser (Hauptthread) ────────────────────────┐
│  Godot 4 (WebAssembly, ohne Threads)                                  │
│   game/   Bildschirme, Editor, Visualisierung, Maschinen              │
│   core/   Lernlogik, Inhalte, Speichern, Export (ohne Darstellung)    │
│      │ PyodideRunner ── JavaScriptBridge ──► window.PEP8              │
│      │                                       (web/pep8_bridge.js)     │
│  mobile_editor.js (Textfeld-Overlay für Touch-Geräte)    │ postMessage│
└──────────────────────────────────────────────────────────┼────────────┘
                                                           ▼
┌──────────────────────── Web Worker ───────────────────────────────────┐
│  web/py_worker.mjs → Pyodide 314 (Python 3.14)                        │
│      python/pep8_runtime: ausführen, Spur, Fehler erklären, Tests,    │
│                           Lehrkraft-Aktionen                          │
└───────────────────────────────────────────────────────────────────────┘
          ▲ fetch (relativ, gleicher Server)
   content/<sprache>/…  Missionen, Story, Tests, UI-Texte
```

Leitideen:
- **Python läuft nie im Hauptthread.** Eine Endlosschleife friert das Spiel daher nicht ein. Python hat zwei Begrenzungen:
  - ein Schrittlimit (`sys.settrace`), das Python selbst abbricht
  - ein hartes Zeitlimit in JavaScript; danach wird der Worker beendet und neu gestartet (Status `neustart`)
- **Erst ausführen, dann abspielen.** Der Code läuft vollständig und liefert eine *Spur* (Zeile, Variablen, Ausgabe pro Schritt). Schrittmodus, Variablenkästen und Maschinen-Animation spielen nur diese Spur ab. Die Oberfläche bleibt dadurch flüssig und beliebig vor- und zurückspulbar.
- **Inhalt ist Datenwerk.** Missionen, Tests, Story und UI-Texte werden zur Laufzeit per HTTP aus `content/` geladen. Eine neue Sprache oder Mission braucht keinen Build.
- **Kein Backend.** Daten bleiben auf dem Gerät. Abgaben sind signierte Dateien (siehe `hosting.md`, Abschnitt 6).

## Godot-Teil

### Autoloads (`project.godot`)

| Name | Datei | Aufgabe |
|---|---|---|
| `Ui` | `game/ui/ui_service.gd` | Farben, Schriften, Theme, Textgrößen, Übersetzung (`Ui.t`, `Ui.tf`), Hilfsfunktionen für Controls |
| `Python` | `core/python/python_service.gd` | Wählt den `PythonRunner`: `PyodideRunner` (Web) oder `LocalPythonRunner` (Desktop, Entwicklung). Startet früh, meldet den Status. |
| `Content` | `core/content/content_loader.gd` | Lädt `content/index.json`, Sprache, Kapitel, Missionen, Story, Tests, Fehlertexte; ersetzt Platzhalter `{{name}}` |
| `Game` | `core/game_state.gd` | Profil, Fortschritt, Sterne, Abzeichen, Freigabestufen, Einstellungen, Wochen-Code; speichert über `SaveService` |
| `Sfx` | `game/ui/sound_service.gd` | Kurze Töne (Erfolg, Welle gehalten/verloren, Abzeichen, Hinweis, Funkspruch), im Code als `AudioStreamWAV` erzeugt, keine Audiodateien. Abschaltbar (`Game.settings.ton`). |
| `E2E` | `game/e2e_hooks.gd` | Testschnittstelle, nur aktiv mit `?e2e=1` |

### `core/`: Logik ohne Darstellung (per GUT getestet)

| Datei | Aufgabe |
|---|---|
| `content/mission.gd`, `chapter.gd` | Datenklassen aus JSON |
| `learning/mission_session.gd` | Ablauf einer Mission: Seed, Versuche, Hinweise, Vorhersagen, Lösung aufdecken, Ergebnis in den Fortschritt |
| `learning/scoring.gd` | Sterne im Live-Einsatz und Eigenständigkeit (Regeln aus `content/regeln.json`) |
| `learning/prediction.gd` | Auswertung von Vorhersagen (Auswahl/Freitext, Ziel Ausgabe oder Variable) |
| `learning/challenge.gd` | Herausforderungen: Datei `.pep8h` bauen und lesen, Entwurf über die Python-Aktion `herausforderung_pruefen` prüfen, daraus Testdatei und spielbare `Mission` (`is_challenge`) erzeugen |
| `learning/error_explainer.gd` | Fehlerschlüssel aus Python → Text aus `content/<sprache>/fehler.json` |
| `python/python_runner.gd` | Schnittstelle `run(anfrage, hart_ms)`; Implementierungen Pyodide und lokal |
| `save/save_service.gd` | Spielstand als JSON mit Prüfsumme (SHA-256 über kanonisches JSON) |
| `save/access_key.gd` | Zugangsschlüssel `KLASSE-PSEUDONYM-XXXX-XXXX-XXXX-XXXX-P` (Prüfzeichen mod 31) |
| `export/export_service.gd` | Abgabedatei `.pep8` mit HMAC-SHA256 über den Payload-Text |
| `export/sync_provider.gd`, `local_file_provider.gd` | Abgabeweg; heute Download, später z. B. Upload an einen Schulserver |
| `util/json_util.gd` | Stilles Parsen und kanonisches JSON |

### `game/`: Darstellung

- `main.gd`: Bildschirmwechsel, Story-Einblendungen, Meldungen, URL-Parameter (`?sprache=`, `?szene=systemcheck`, `?e2e=1`, dazu für Tests `&speichern=0`)
- `screens/`: Start, Profil, Station, Kapitel, Logbuch, Abzeichen, Einstellungen, Werkzeugkasten, Herausforderungen
- `station/station_view.gd`: Stationskarte mit Modulen (prozedural gezeichnet)
- `mission/mission_screen.gd`: Missionsbildschirm. Bei weniger als 900 px Breite gibt es Reiter (Auftrag, Anzeige, Rückmeldung). Weitere Dateien: `feedback_panel.gd`, `parsons_board.gd`.
- `editor/`: CodeEdit mit Hervorhebung. Auf Touch-Geräten öffnet sich ein HTML-Textfeld (`web/mobile_editor.js`), weil die Bildschirmtastatur in Godot-Web-Exporten unzuverlässig ist.
- `visualization/`: Spur-Abspieler, Variablenkästen, Ausgabe-Konsole, Steuerung
- `machines/`: Maschinen, die Variablenwerte darstellen (Kapitel 1: Energieverteiler). Die Mission wählt die Maschine über `visualisierung.maschine`.

## Python-Teil (`python/pep8_runtime`)

Dieselbe Laufzeit läuft im Browser (Pyodide) und am Desktop (`python/pep8_cli.py`). Einstieg ist `ausfuehren_json(text) → text`.

| Modul | Aufgabe |
|---|---|
| `__init__.py` | Verteilt Anfragen: normales Ausführen, Prüfen mit Tests, `lehrkraft_*`, `herausforderung_pruefen` |
| `ausfuehrung.py` | Kompilieren, Ausführen in eigenem Namensraum, Spur über `sys.settrace`, Schritt- und Zeitlimit, `input()` aus Funksprüchen, Import-Sperre (nur `ERLAUBTE_MODULE`), Begrenzung der Ausgabe |
| `fehler.py` | Fehler → Schlüssel + Werte (z. B. `name_unbekannt` mit Vorschlägen, `typ_text_plus_zahl`), Zeile im Schülercode |
| `werte.py` | Darstellbare Schnappschüsse von Werten (gekürzt, sicher) |
| `pruefung.py` | Testrahmen: `faelle(zufall)`, `pruefe(fall, lauf)`, `anzeige(fall, lauf)`, `TestLauf`, `ungefaehr`, `ruft(...)` für Aufrufe durch die Station |
| `herausforderung.py` | Aktion `herausforderung_pruefen`: Fälle mit `ast.literal_eval` lesen (nie ausführen), Referenzlösung je Fall unter denselben Grenzen ausführen, erwartete Rückgaben als JSON-Text liefern |
| `lehrkraft.py` | Signaturen der Abgaben prüfen, Ähnlichkeit von Code (normalisierte Token, `difflib`) |

## Datenfluss einer Code-Mission

1. `MissionSession.run(code)` erzeugt eine Anfrage:
   - Code
   - Testdatei-Quelltext (Platzhalter ersetzt)
   - Seed
   - Limits
   - übersetzte Meldungen
2. `Python.run()` → `PyodideRunner` → `PEP8.run()` → Worker → `pep8_runtime.ausfuehren`.
3. `pruefung.pruefen` erzeugt die Fälle aus dem Seed. Der Code läuft einmal pro Fall, `pruefe` bewertet jeden Lauf. Der erste Lauf liefert die Spur für die Anzeige. Hat ein Fall einen `aufruf` (ab Kapitel 5), ruft `Lauf` nach dem Hauptprogramm die genannte Funktion mit kopierten Argumenten auf, noch unter dem Tracer. Die Spur zeigt dann Hauptprogramm und Arbeitsbereich; der Rückgabewert steht in `lauf.rueckgabe` und im Ergebnis unter `station`.
4. Das Ergebnis enthält:
   - die Fälle mit Art (beispiel/zufall/rand) und Rückmeldung
   - die Spur
   - gegebenenfalls einen Fehlerschlüssel
   - im Live-Einsatz die `anzeige` je Welle
5. `MissionSession` aktualisiert Versuche und Sterne (`Scoring`) und speichert. Die Oberfläche spielt die Spur ab und zeigt die Rückmeldung.

## Lehrkraft-Werkzeug (`teacher/web`, im Build `lehrkraft/`)

Das Werkzeug ist reines HTML/JavaScript ohne Framework. Es lädt `../pep8_bridge.js` und nutzt denselben Python-Worker.

- **Klassen und Schlüssel:** `schluessel.js` (gleiche Regeln wie `access_key.gd`, Zufall aus `crypto.getRandomValues`).
- **Abgaben:** Signaturprüfung in Python (`lehrkraft_signaturen`). Zum Nachprüfen läuft jede Lösung erneut mit dem gespeicherten Seed durch die normalen Tests.
- **Übersicht** mit Klassenziel und CSV-Export, **Ähnlichkeit** (`lehrkraft_aehnlichkeit`) und **Wochen-Simulation** (Klassenergebnis der Live-Einsätze mit gleichem Wochen-Code, ohne Rangliste).
- Inhalte aus Abgaben gelten als nicht vertrauenswürdig und werden nur über `textContent` angezeigt.

## Tests

| Befehl | Was |
|---|---|
| `npm run test:python` | Unittests der Python-Laufzeit (Ausführung, Fehler, Testrahmen, Lehrkraft-Aktionen) |
| `npm run test:inhalte` | `tools/inhalte_pruefen.py`. Für alle Missionen und Sprachen prüft es: Lösung besteht mit vielen Seeds, Startcode besteht nicht, Vorhersagen, Parsons, Story-Verweise, Platzhalter, Hinweise, UI-Texte vollständig, alle Zeichen in den Spielschriften vorhanden |
| `npm run test:skripte` | Alle GDScript-Dateien kompilieren (Godot headless) |
| `npm run test:unit` | GUT-Unittests (`tests/unit`): Wertung, Vorhersagen, Schlüssel, Export, Speichern, Mission, Inhalte |
| `npm run test:e2e` | Playwright gegen `build/web` in Chromium, Firefox, WebKit, Android-Chrome, iOS-Safari und Tablet |

Die E2E-Tests:
- spielen Kapitel 0 und 1 vollständig durch
- prüfen Export und Signatur mit Node-Crypto
- testen Endlosschleife, Englisch, Layout, Touch-Eingabe und den kompletten Ablauf im Lehrkraft-Werkzeug
- schlagen fehl bei Konsolenfehlern und bei jeder Anfrage an einen fremden Server

## Erweiterungspunkte

| Was | Wie |
|---|---|
| Neue Mission / neues Kapitel | JSON + Testdatei in `content/` (siehe `content_plan.md`, Kurzanleitung) |
| Neue Sprache | Ordner `content/<code>/`, Eintrag in `content/index.json` |
| Neue Maschine | Meist reicht eine Konfiguration der vorhandenen `StationMachine` (`game/machines/station_machine.gd`) in der Mission: `visualisierung.maschine` = `radar`, `anzeige` (Balken oder Schild) oder `band`, dazu die Variablennamen; `rueckgabe` steht für den Rückgabewert an die Station. Eine ganz neue Maschine erbt von `Machine` (`machine.gd`) und implementiert `configure`, `reset`, `show_values`, `show_wave_result`, `clear_status` (Vorbild: `energy_distributor.gd`), registriert in `mission_screen.gd`. Im Live-Einsatz liefert `anzeige()` aus der Testdatei die Werte, der Rückgabewert kommt automatisch dazu. |
| Neuer Abgabeweg | Unterklasse von `SyncProvider` |
| Neuer Fehlertyp | Schlüssel in `fehler.py` (`analysiere`) und Text in `content/<sprache>/fehler.json` |
| Herausforderungen | Geplant, siehe `content_plan.md` |
