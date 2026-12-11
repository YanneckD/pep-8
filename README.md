# Raumstation PEP-8

Ein Lernspiel für Python ab Klasse 9, gebaut mit Godot 4 und Pyodide. Es läuft komplett im Browser, auch auf Tablets.

Die Raumstation PEP-8 wird von Drohnen des Anaconda-Syndikats angegriffen. Der Chefingenieur Dr. Pip ist verschwunden. Die Spielenden reparieren die Station Modul für Modul mit echtem Python-Code. Die Missionen folgen PRIMM (Predict, Run, Investigate, Modify, Make): erst vorhersagen und lesen, dann verändern, dann selbst schreiben. Jedes Kapitel endet mit einem Live-Einsatz mit Zufallswerten.

**Stand:**
- Kapitel 0 „Erwachen“ (3 Missionen) und Kapitel 1 „Notstrom“ (Variablen, Datentypen, `input`, f-Strings; 10 Missionen + Live-Einsatz) sind spielbar.
- Kapitel 2 „Radar“ (Bedingungen), Kapitel 3 „Abwehr“ (Schleifen), Kapitel 4 „Mutterschiff“ (Listen), Kapitel 5 „Werkzeugkasten“ (Funktionen), Kapitel 6 „Daten-Forensik“ (Texte auswerten) und Kapitel 7 „Sensordaten“ (Fehler abfangen) sind spielbar, je 9 Missionen inkl. Live-Einsatz. Ab Kapitel 2 zeigen Maschinen (Radar, Schild, Anzeigen, Band) die Wirkung des Codes; ab Kapitel 5 ruft die Station die Funktionen der Spielenden selbst auf, und nur der Rückgabewert wirkt auf die Maschine. Das Finale „Stationskern“ verbindet alles in vier Abwehrstufen.
- Zusätzliche Angebote ohne Zwang: 11 Varianten (erscheinen, wenn die Lösung angesehen wurde), Bonusziel Effizienz, Lagebeurteilung vor Live-Einsätzen, ein Werkzeugkasten (eigene Funktionen aus Kapitel 5 und 7 kehren im Finale zurück) und ab Freigabestufe 5 **Herausforderungen**: eigene Aufgaben für Mitschülerinnen und Mitschüler entwerfen, als Datei weitergeben und lösen. Töne lassen sich in den Einstellungen abschalten.
- Ein Lehrkraft-Werkzeug ist enthalten.
- Englisch ist als Beispiel für eine zweite Sprache angelegt.

## Schnellstart (nur spielen)

Den fertigen Ordner `build/web` auf einen Webserver legen und `index.html` öffnen. Einzelheiten stehen in [docs/hosting.md](docs/hosting.md).

Lokal geht es so:

```
npm run serve          # http://localhost:8060/
```

| Adresse | Was |
|---|---|
| `/` | Spiel |
| `/lehrkraft/` | Lehrkraft-Werkzeug (Klassen und Zugangsschlüssel, Abgaben prüfen, Übersicht, Ähnlichkeit, Wochen-Code) |
| `/?sprache=en` | Englisch |
| `/?szene=systemcheck` | Systemcheck: startet Python? |

## Datenschutz in Kürze

- Kein Backend, keine Konten, keine Telemetrie, keine Anfragen an fremde Server.
- Der Spielstand liegt im Browser des Geräts (IndexedDB). Eine Sicherung als Datei ist jederzeit möglich.
- Abgaben sind Dateien (`.pep8`), die Schülerinnen und Schüler selbst herunterladen und auf dem schulüblichen Weg abgeben. Sie enthalten nur ein **Pseudonym** und die Klasse. Ein HMAC aus dem persönlichen Zugangsschlüssel schützt sie vor einfachem Bearbeiten.
- Die Klassenliste der Lehrkraft (Pseudonyme, Schlüssel) liegt nur im Browser der Lehrkraft und in deren Sicherungsdatei.
- Herausforderungsdateien (`.pep8h`) geben Schülerinnen und Schüler selbst weiter. Sie enthalten Titel, Beschreibung, Testfälle und den Spielnamen (Pseudonym, ohne Zugangsschlüssel den selbst gewählten Rufnamen). Das Spiel zeigt den Namen vor dem Speichern an. Die Referenzlösung bleibt auf dem Gerät.

Die vollständige Tabelle „wo liegt was“ steht in [docs/hosting.md, Abschnitt 6](docs/hosting.md#6-wo-die-daten-liegen-datenschutz).

## Entwicklung

### Voraussetzungen

| Werkzeug | Version (getestet) | Wofür |
|---|---|---|
| Godot | 4.7 (Web-Exportvorlagen installiert) | Spiel bauen, GDScript-Tests |
| Node.js | 26 | Build-Skript, Testserver, Playwright |
| Python | 3.14 | Python-Unittests, Inhaltsprüfung, lokales Ausführen am Desktop |

Godot wird über die Umgebungsvariable `GODOT` gefunden, sonst über übliche Installationspfade (`tools/godot_pfad.mjs`). Für Playwright einmalig ausführen:

```
npm install
npx playwright install    # Browser
```

### Befehle

```
npm run build            # Godot-Export + Pyodide + Python-Laufzeit + Inhalte + Lehrkraft-Werkzeug → build/web
npm run build:dateien    # nur Dateien neu kopieren (Inhalte, JS, Python), ohne Godot-Export
npm run serve            # Testserver auf Port 8060 (absichtlich ohne besondere Header)

npm test                 # Python-Unittests, Inhaltsprüfung, GDScript-Kompilierung, GUT-Unittests
npm run test:e2e         # Playwright: Chromium, Firefox, WebKit, Android, iOS, Tablet (vorher build)
npm run texte            # UI-Texte aus dem Code nach content/de/oberflaeche.csv extrahieren
```

Im Godot-Editor läuft das Spiel am Desktop mit lokalem Python (`LocalPythonRunner`). Inhalte lassen sich so ohne Browser ausprobieren. Python wird über `PEP8_PYTHON` oder den PATH gefunden.

### Ordner

| Ordner | Inhalt |
|---|---|
| `core/` | Lernlogik, Inhalte laden, Speichern, Export (GDScript, ohne Darstellung) |
| `game/` | Bildschirme, Editor, Visualisierung, Maschinen |
| `python/pep8_runtime/` | Python-Laufzeit: Ausführen mit Spur, Fehlererklärungen, Testrahmen, Lehrkraft-Aktionen |
| `web/` | HTML-Vorlage, Brücke zu Python, Worker, Touch-Editor, Service Worker, Pyodide, Server-Konfiguration |
| `content/` | **Alle Inhalte**: Missionen, Tests, Story, UI-Texte, Fehlertexte, je Sprache |
| `teacher/web/` | Lehrkraft-Werkzeug (wird nach `build/web/lehrkraft/` kopiert) |
| `tests/` | `python/` (unittest), `unit/` (GUT), `e2e/` (Playwright) |
| `tools/` | Build, Testserver, Inhaltsprüfung, Textextraktion |
| `docs/` | Dokumentation |

### Dokumentation

- [docs/didaktik.md](docs/didaktik.md): didaktische Begründung mit Literatur; Fehlvorstellungen; Bezug zu den Bildungsstandards; Tabellen pro Mission
- [docs/content_plan.md](docs/content_plan.md): Planung der Kapitel 2 bis 7 und des Finales, Herausforderungsdateien, **Anleitung für eigene Missionen**
- [docs/hosting.md](docs/hosting.md): Schulserver, MIME-Types, HTTP/HTTPS, Updates, Datenorte
- [docs/architektur.md](docs/architektur.md): Aufbau, Datenfluss, Tests, Erweiterungspunkte
- [docs/spike_bericht.md](docs/spike_bericht.md): technischer Spike (Pyodide im Worker, Endlosschleifen, Godot-Web ohne Threads)
- [docs/umsetzungsplan.md](docs/umsetzungsplan.md): Umsetzungsplan mit Meilensteinen

## Eigene Missionen und Sprachen

Inhalte sind Daten, kein Code. Eine Mission besteht aus einer JSON-Datei und, bei Code-Aufgaben, einer kleinen Python-Testdatei. Nach dem Ändern prüft man sie mit:

```
python tools/inhalte_pruefen.py
```

Eine neue Sprache ist ein neuer Ordner `content/<code>/`. Siehe [docs/content_plan.md](docs/content_plan.md#kurzanleitung-eine-mission-anlegen-für-lehrkräfte).

## Lizenzen

- Pyodide: MPL 2.0 (`web/vendor/pyodide/LICENSE`)
- Schriften: SIL Open Font License (`fonts/`)
- Godot: MIT
- GUT: MIT (`addons/gut`)
- Grafiken werden prozedural im Spiel gezeichnet.
