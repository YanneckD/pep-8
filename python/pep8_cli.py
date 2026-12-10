"""Desktop-Einstieg für den LocalPythonRunner (nur Entwicklung).

Aufruf:  python pep8_cli.py <anfrage.json> [hartes_zeitlimit_s]
Gibt das Ergebnis als JSON (UTF-8) auf stdout aus.

Das harte Zeitlimit entspricht dem Beenden des Web Workers im Browser:
Hängt der Schülercode außerhalb des Tracers (z. B. in einer langen
eingebauten Berechnung), wird der Prozess mit einer Abbruchmeldung beendet.
"""

from __future__ import annotations

import json
import os
import sys
import threading

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pep8_runtime import ausfuehren_json  # noqa: E402


def main() -> None:
    with open(sys.argv[1], encoding="utf-8") as datei:
        anfrage_text = datei.read()
    hart = float(sys.argv[2]) if len(sys.argv) > 2 else 10.0
    ergebnis: list[str] = []
    faden = threading.Thread(target=lambda: ergebnis.append(ausfuehren_json(anfrage_text)), daemon=True)
    faden.start()
    faden.join(hart)
    if faden.is_alive():
        anfrage = json.loads(anfrage_text)
        text = json.dumps({
            "id": anfrage.get("id"),
            "fehler": {
                "art": "Abbruch", "schluessel": "zeitlimit", "zeile": None, "spalte": None,
                "meldung": "hart", "original": f"Ausführung nach {hart} Sekunden hart abgebrochen.",
                "parameter": {"limit": hart},
            },
            "ausgabe": "", "spur": [], "schritte": 0, "variablen": {}, "hart_abgebrochen": True,
        }, ensure_ascii=False)
    else:
        text = ergebnis[0]
    sys.stdout.buffer.write(text.encode("utf-8"))
    sys.stdout.flush()
    os._exit(0)  # hängenden Faden nicht abwarten


if __name__ == "__main__":
    main()
