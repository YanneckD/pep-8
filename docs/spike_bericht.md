# Spike-Bericht: Godot-Web-Export mit Pyodide im Web Worker

Stand: 10.12.2026 · Ergebnis: **Die Architektur trägt.** Eine Annahme hält nicht (mobile Texteingabe, siehe Punkt 9); dafür gibt es eine Alternative.

## Geprüfte Versionen

| Komponente | Version | Quelle / Prüfung |
|---|---|---|
| Godot | **4.7.2-stable** (18.08.2026) | GitHub-Releases von godotengine/godot; neueste stabile 4.x-Version, lokal installiert (Steam) inkl. Exportvorlagen |
| Pyodide | **314.0.8** (13.11.2026), enthält **Python 3.14.2** | GitHub-Releases von pyodide/pyodide; 315.0.0a3 ist eine Alpha und wird nicht verwendet |
| Python (Desktop-Entwicklung) | 3.14.10 | per winget installiert |
| Node.js (nur Build/Tests) | 26.15.0 LTS | per winget installiert |
| Playwright | 1.65.2 (Chromium, Firefox, WebKit) | npm |
| GUT (Unit-Tests GDScript) | 9.7.1 (vorgesehen) | GitHub-Releases von bitwes/Gut |

Verwendet wird nur das **Pyodide-Kernpaket** (6,7 MB Download): Standardbibliothek inkl. `difflib`, `hmac`, `hashlib`, `random`. Zusatzpakete (numpy usw.) sind nicht nötig.

## Ergebnisse der neun Spike-Punkte

| # | Prüfpunkt | Ergebnis |
|---|---|---|
| 1 | Web-Export mit eigener HTML-Vorlage | ✅ `web/shell.html`: deutscher Ladebildschirm „PEP-8 · Bordcomputer“, Python lädt parallel zum Spiel |
| 2 | Pyodide im Web Worker | ✅ `web/py_worker.mjs` (Modul-Worker), Python läuft nie im Hauptthread |
| 3 | Rundweg Godot → JS → Worker → Python → zurück mit Callback | ✅ `JavaScriptBridge.create_callback`. Der E2E-Test prüft den Weg bis zurück in Godot: Godot schreibt das ausgewertete Ergebnis selbst wieder in die Seite. |
| 4 | Ausführungsspur mit Zeilen und Variablen, Anzeige in Godot | ✅ `sys.settrace`, Schnappschüsse je Zeile inkl. Funktionsrahmen und Rückgabewerten. Godot zeigt Schritt vor/zurück, markiert die Zeile und listet die Variablen. |
| 5 | `while True: pass` friert nicht ein | ✅ Zwei Stufen: (a) Schrittlimit im Tracer → Meldung „Endlosschleife“; (b) Code, der außerhalb des Tracers hängt (`sum(range(10**12))`), wird nach hartem Zeitlimit durch Beenden des Workers abgebrochen. Danach startet der Worker neu (ca. 1 s). Godot rendert währenddessen nachweislich weiter. |
| 6 | Browser | ✅ Automatisch getestet: Chromium, Firefox, WebKit, „Android-Chrome“ (Pixel 7) und „iOS-Safari“ (iPhone 15). ⚠️ Die beiden Mobilprofile sind **Emulationen**, und WebKit unter Windows ist **nicht** Safari auf macOS. Tests auf echten Geräten stehen noch aus (Checkliste unten). |
| 7 | Rein statisch, kein CDN | ✅ Pyodide liegt lokal unter `vendor/pyodide/`. Der Test zeichnet alle Netzanfragen auf: keine einzige geht an eine fremde Domain. |
| 8 | Single-Thread-Export ohne COOP/COEP | ✅ Godot-Variante „nothreads“; der Testserver sendet absichtlich keine besonderen Header (`crossOriginIsolated === false`). Ein Abbruch über SharedArrayBuffer wird nicht gebraucht, das Beenden des Workers ersetzt ihn. **Ein Schulserver braucht keine besonderen Header**, nur korrekte MIME-Typen (`.wasm`, `.mjs`); Vorlagen für Apache (`.htaccess`) und IIS (`web.config`) liegen bei. |
| 9 | Texteingabe mobil | ❌ **Annahme hält nicht.** Mit `html/experimental_virtual_keyboard` fokussiert Godot beim Antippen zwar ein verstecktes `<textarea>` (das öffnet auf echten Geräten die Tastatur), eingegebener Text kommt im Test aber **nicht** im CodeEdit an. Am Desktop funktioniert die Eingabe in allen Browsern. → Vorschlag siehe unten. |

## Messwerte

| | Wert |
|---|---|
| Build-Größe gesamt (unkomprimiert) | ca. 75 MB, davon Godot-Engine `index.wasm` 39,5 MB, Pyodide ca. 13 MB |
| Übertragung mit gzip | Engine ca. 10 MB, Pyodide-Wasm ca. 3,6 MB; insgesamt etwa 15–16 MB |
| Ladezeit (lokaler Server, ohne Cache) | Godot bereit nach ca. 0,9 s, Python bereit nach ca. 1,9 s |
| Python-Lauf einer kleinen Aufgabe | ca. 30 ms |
| Neustart nach hartem Abbruch | ca. 1 s |

Im Schulnetz hängt die Ladezeit vom Server ab. 30 Rechner gleichzeitig ziehen ohne Cache rund 30 × 15 MB. Daher gehören gzip/Brotli auf dem Server (siehe `docs/hosting.md`) und der Service Worker dazu.

## Neue Risiken aus dem Spike

1. **Schriften:** Godots eingebaute Schrift hat keine Symbole wie ▶ oder ◀ (es erscheinen leere Kästchen). → Gut lesbare, frei lizenzierte Schriften mitliefern (Atkinson Hyperlegible für die Oberfläche, eine Monospace-Schrift für Code).
2. **Hochformat am Smartphone:** Das Desktop-Layout wird nur verkleinert. → Eigenes gestapeltes Layout ist ohnehin geplant (Abschnitt 6.8).
3. **Service Worker und WebCrypto gibt es nur in sicheren Kontexten** (https oder localhost). Auf einem Schulserver mit reinem http fällt der Service Worker weg; das Spiel läuft trotzdem, nur ohne Offline-Cache. Die HMAC-Signatur wird deshalb **nicht** mit WebCrypto berechnet, sondern in Godot (`HMACContext`) bzw. im Lehrkraft-Werkzeug in Python (`hmac`); beides funktioniert auch über http.
4. **Python-Versionen:** Im Browser läuft Python 3.14.2, lokal 3.14.10. Die Fehlermeldungen innerhalb von 3.14 sind gleich; die Content-Tests laufen trotzdem in beiden Umgebungen.
5. **Bare `except:` im Schülercode** fängt auch den Schrittlimit-Abbruch ab. Dann greift das harte Zeitlimit; die Meldung lautet weiterhin „Zeitlimit“. Für Kapitel 7 (`try/except`) wird darauf in der Aufgabe hingewiesen.

## Vorschlag für die mobile Texteingabe

Auf Touch-Geräten öffnet Antippen des Code-Editors ein **HTML-Eingabefeld über dem Spiel** (natives `<textarea>`, Autokorrektur und Großschreibung aus, Monospace). Dazu kommt eine HTML-Bausteinleiste (`:`, `()`, `[]`, `""`, Einrücken, Schlüsselwörter des Kapitels) und ein Knopf „Übernehmen“, der den Code an Godot zurückgibt. Vorteile: Die Tastatur ist zuverlässig, iOS-Eigenheiten (Auswahl, Einfügen, Diktat) funktionieren, und die Barrierefreiheit ist besser. Am Desktop bleibt der Godot-CodeEdit mit Hervorhebung. Parsons-, Vorhersage- und Untersuchungsaufgaben brauchen keine Tastatur.

## Checkliste für Tests auf echten Geräten (bitte selbst durchführen)

`index.html?szene=systemcheck` auf dem Zielgerät öffnen (Schulserver oder `npm run serve` im selben WLAN):
- [ ] Safari auf macOS: Status „Python bereit“, Beispiel „Variablen“ ausführen, Schritte vor/zurück
- [ ] Beispiel „Harte Schleife“: Nach ca. 6 s erscheint „zeitlimit“, das Spiel reagiert weiter
- [ ] iPad/Tablet quer: Bedienung per Touch
- [ ] Android-Chrome und iOS-Safari: Lädt das Spiel? Läuft Python? (Die Texteingabe wird mit dem HTML-Feld nachgeliefert.)

## Wie die Ergebnisse reproduziert werden

```
npm run build            # bzw. build:debug
npm run test:python      # 25 Unit-Tests der Python-Laufzeit
npm run test:e2e         # Spike-Tests in 5 Browserprofilen
npm run serve            # http://localhost:8060/index.html?szene=systemcheck
```
