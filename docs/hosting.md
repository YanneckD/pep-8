# Hosting auf einem Schulserver

Raumstation PEP-8 besteht nur aus **statischen Dateien**. Nötig sind:
- kein Backend
- keine Datenbank
- kein Login
- keine besonderen HTTP-Header

Jeder Webserver, der Dateien ausliefern kann, genügt, z. B.:
- Apache
- nginx
- IIS
- der Webspace eines Schulportals
- ein NAS mit Weboberfläche
- `python -m http.server` auf einem Lehrkraft-Laptop

## 1. Was hochgeladen wird

Nach `npm run build` liegt alles im Ordner `build/web/`. Den **gesamten Inhalt** dieses Ordners in ein Verzeichnis auf dem Server kopieren, z. B. `https://schule.example/pep8/`. Die versteckte Datei `.htaccess` gehört dazu.

| Pfad | Inhalt | Größe (ca.) |
|---|---|---|
| `index.html`, `index.js`, `index.wasm`, `index.pck` | Spiel (Godot-Web-Export) | 41 MB (`index.wasm` allein ca. 39 MB) |
| `vendor/pyodide/` | Python 3.14 im Browser (Pyodide) | 13 MB |
| `python/` | Laufzeit des Spiels (Testrahmen, Fehlererklärungen) | < 0,1 MB |
| `content/` | Missionen, Story, Tests, UI-Texte (`de`, `en`) | < 1 MB |
| `lehrkraft/` | Lehrkraft-Werkzeug | < 0,1 MB |
| `pep8_bridge.js`, `py_worker.mjs`, `mobile_editor.js`, `sw.js` | Brücke zu Python, Eingabe auf Tablets, Offline-Cache | < 0,1 MB |
| `.htaccess`, `web.config` | Dateitypen für Apache bzw. IIS | — |
| `build.json` | Build-Kennung | — |

Insgesamt sind das rund 55 MB. Beim ersten Start lädt jedes Gerät etwa diese Menge; danach kommt fast alles aus dem Browser-Cache (siehe Abschnitt 5). Mit gzip- oder Brotli-Kompression auf dem Server sinkt die Übertragung deutlich: `.wasm` lässt sich gut komprimieren.

**Tipp für den Unterrichtsbeginn:** Wenn 30 Geräte gleichzeitig 55 MB laden, ist das WLAN der Engpass. Lassen Sie die Seite einmal vor der Stunde auf allen Geräten öffnen, z. B. am Ende der vorherigen Stunde.

## 2. Dateitypen (MIME-Types)

Einige Server kennen die neueren Dateitypen nicht. Dann bleibt der Start beim Laden hängen. Diese Zuordnungen müssen stimmen:

| Endung | MIME-Type | Warum |
|---|---|---|
| `.wasm` | `application/wasm` | Spiel und Python; ohne den richtigen Typ ist der Start langsamer oder schlägt fehl |
| `.mjs` | `text/javascript` | Python-Worker (JavaScript-Modul); mit falschem Typ verweigert der Browser die Ausführung |
| `.pck` | `application/octet-stream` | Spieldaten |
| `.py` | `text/plain` | Python-Laufzeit, wird als Text geladen |
| `.json`, `.csv` | `application/json`, `text/csv` (UTF-8) | Inhalte |
| `.zip` | `application/zip` | Python-Standardbibliothek |

- **Apache:** Die mitgelieferte `.htaccess` setzt die Typen. Voraussetzung ist `AllowOverride FileInfo` (bei vielen Hostern Standard).
- **IIS:** Die mitgelieferte `web.config` setzt die Typen.
- **nginx:** In der Server-Konfiguration ergänzen:

```nginx
types {
    application/wasm wasm;
    text/javascript  mjs;
}
location /pep8/ {
    gzip on;
    gzip_types application/wasm text/javascript application/json text/plain text/css;
}
```

- **Testserver zum Ausprobieren:** `npm run serve` (Port 8060) oder `python -m http.server` im Ordner `build/web`. Python 3.14 liefert `.wasm` und `.mjs` richtig aus (geprüft). Für ältere Python-Versionen ist das zu prüfen. Unter Windows kann zusätzlich die Registry die Zuordnung überschreiben. Im Zweifel `npm run serve` nehmen.

**Prüfen:** Öffnen Sie `index.html?szene=systemcheck`. Der Systemcheck zeigt, ob Python startet und Code ausführt.

## 3. Keine besonderen Header nötig

- **COOP/COEP sind nicht nötig.** Das Spiel nutzt bewusst den Godot-Export ohne Threads. Sie müssen keine Header wie `Cross-Origin-Opener-Policy` oder `Cross-Origin-Embedder-Policy` setzen. Das wurde mit einem absichtlich „nackten“ Testserver geprüft (`tools/serve.mjs`).
- **Keine externen Anfragen:** Alle Dateien liegen auf dem eigenen Server: Pyodide, Schriften und Inhalte. Das Spiel ruft keine anderen Server auf (kein CDN, keine Telemetrie, keine Schriften von Google). Die E2E-Tests prüfen das bei jedem Lauf.
- **Unterverzeichnis:** Das Spiel läuft in jedem Unterverzeichnis. Alle Pfade sind relativ.

## 4. HTTP oder HTTPS?

Das Spiel läuft auf beiden. Unterschiede:

| | HTTPS (oder `localhost`) | nur HTTP im Schulnetz |
|---|---|---|
| Spiel, Python, Missionen | ✓ | ✓ |
| Spielstand speichern | ✓ | ✓ |
| Export mit Signatur | ✓ | ✓ (Signatur wird in Godot berechnet, nicht über WebCrypto) |
| Lehrkraft-Werkzeug inkl. Signaturprüfung | ✓ | ✓ (Prüfung läuft in Python) |
| Offline-Cache (Service Worker) | ✓ | ✗: Der Browser erlaubt Service Worker nur in „sicheren Kontexten“. Das Spiel lädt dann bei jedem Besuch neu bzw. aus dem normalen HTTP-Cache. |
| Zugangsschlüssel erzeugen (Zufall) | ✓ | ✓ (`crypto.getRandomValues` ist auch ohne HTTPS verfügbar) |

**Empfehlung:** Nutzen Sie HTTPS, wo es möglich ist. Dann klappt der zweite Start auch ohne Netz.

## 5. Updates und Cache

- Jeder Build erhält eine Kennung (`build.json`). Der Service Worker (`sw.js`) verwirft beim nächsten Besuch automatisch den Cache eines älteren Builds.
- **Pyodide** (`vendor/`) und das Spiel werden aus dem Cache geliefert und im Hintergrund aktualisiert.
- **Inhalte** (`content/`) und die Python-Laufzeit (`python/`) werden immer zuerst frisch vom Server geholt, sonst aus dem Cache. Wenn Sie eine Mission ändern oder ergänzen, genügt es, die Datei auf dem Server zu ersetzen. Ein neuer Build ist nicht nötig. Prüfen Sie geänderte Inhalte vorher mit `python tools/inhalte_pruefen.py`.
- Hängt nach einem Update etwas, hilft ein Neuladen ohne Cache: Strg+Umschalt+R, auf Tablets Tab schließen und neu öffnen.

## 6. Wo die Daten liegen (Datenschutz)

**Auf dem Server liegen keine Schülerdaten.** Der Server liefert nur Dateien aus und erfährt nichts außer den üblichen Zugriffsprotokollen des Webservers (IP-Adresse, Uhrzeit, Datei). Diese Protokolle kann die Schule wie bei jeder Webseite selbst begrenzen.

| Daten | Ort | Wer sieht sie |
|---|---|---|
| Spielstand (Fortschritt, Code, Sterne, Werkzeugkasten, geladene Herausforderungen) | im Browser des Geräts: IndexedDB unter der Adresse des Spiels (Godot `user://spielstand.json`) | nur dieses Gerät bzw. dieses Browser-Profil |
| Sicherungskopie des Spielstands | Datei, die die Person selbst herunterlädt (Profil → Sicherung) | wer die Datei hat |
| Abgabe für die Lehrkraft | Datei `pep8_<klasse>_<pseudonym>_<datum>.pep8`, die die Person herunterlädt und auf dem schulüblichen Weg abgibt (Lernplattform, Mail, USB) | Lehrkraft |
| Klassenliste der Lehrkraft (Pseudonyme, Geheimnisse der Schlüssel) | im Browser der Lehrkraft: `localStorage` unter der Adresse des Lehrkraft-Werkzeugs; Sicherung als Datei `pep8_klasse_<name>.json` | nur die Lehrkraft |
| Herausforderung (`herausforderung_<titel>.pep8h`) | Datei, die die Person selbst erzeugt und an Mitschülerinnen und Mitschüler weitergibt. Inhalt: Titel, Beschreibung, Testfälle, Spielname; **ohne** Referenzlösung | wer die Datei bekommt |
| Eingelesene Abgaben im Lehrkraft-Werkzeug | im Speicher der geöffneten Seite und in `localStorage` | nur die Lehrkraft |

- **Pseudonyme:** Schülerinnen und Schüler werden nur mit Pseudonymen geführt, z. B. „NOVA“ oder „VEGA12“. Die Zuordnung zu echten Namen führt die Lehrkraft außerhalb des Spiels, z. B. auf Papier oder in der Notenverwaltung.
- **Gemeinsam genutzte Geräte:** Mehrere Personen im selben Browser-Profil teilen sich den Spielstand. Dafür gibt es die Sicherung als Datei und den Zugangsschlüssel. Am Stundenende eine Sicherung herunterladen und in der nächsten Stunde laden.
- **Browserdaten löschen** löscht auch den Spielstand. Darauf sollten die Schülerinnen und Schüler hingewiesen werden. Die Sicherungsdatei schützt davor.

## 7. Lehrkraft-Werkzeug

Das Lehrkraft-Werkzeug liegt im selben Build unter **`lehrkraft/`**, z. B. `https://schule.example/pep8/lehrkraft/`. Es läuft komplett im Browser der Lehrkraft und nutzt dasselbe Python wie das Spiel, um Abgaben erneut zu prüfen.

Wenn Schülerinnen und Schüler die Adresse nicht kennen sollen, kann der Ordner `lehrkraft/` vor dem Hochladen entfernt werden. Die Lehrkraft öffnet ihn dann lokal mit `npm run serve` oder über einen eigenen Server. Es gibt dort ohnehin nichts zu holen: Ohne die Klassendatei der Lehrkraft enthält das Werkzeug keine Daten.

Die Signatur der Abgaben ist ein **Schutz vor einfachem Bearbeiten**, kein Schutz vor Betrug durch Fachleute:
- Wer den Zugangsschlüssel kennt, kann gültig signieren.
- Ein Spielstand ohne Schlüssel ist unsigniert und wird auch so angezeigt.

## 8. Ganz ohne Server (Notfall)

Bei einem Ausfall des Netzes:
1. Den Ordner `build/web` auf einen USB-Stick kopieren.
2. Auf einem Rechner mit Python `python -m http.server 8060` im Ordner starten.
3. Andere Geräte im selben Netz öffnen `http://<ip-des-rechners>:8060/`.

**Doppelklick auf `index.html` (Adresse `file://`) funktioniert nicht.** Browser erlauben dort weder Web Worker noch WebAssembly-Laden.
