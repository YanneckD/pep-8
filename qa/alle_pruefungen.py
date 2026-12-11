"""Startet alle automatischen QA-Prüfungen (Regressionstest).

Aufruf:   python qa/alle_pruefungen.py            (schnell: ohne Browser, ~1 Minute)
          python qa/alle_pruefungen.py --e2e      (zusätzlich Playwright auf allen Browserprofilen;
                                                   vorher: npm run build)
          npm run qa                                (dasselbe wie der erste Aufruf)

Reihenfolge:
  1. vorhandene Projekttests: Python-Unittests, Inhaltsprüfer
  2. qa/missionen_pruefen.py     200 Seeds, Mutanten, Alternativen, Lernreihenfolge
  3. qa/parsons_pruefen.py       Lösbarkeit, Ablenker, Reihenfolgen
  4. qa/rueckmeldung_pruefen.py  Rückmeldung bei Anfängerfehlern
  5. qa/sicherheit_pruefen.py    Manipulation aus dem Schülercode, Endlosschleifen
  6. qa/didaktik_tabellen.py     PRIMM, Fehlvorstellungen, Schwierigkeit (berichtet nur)
     qa/texte_pruefen.py          Satzlängen und Begriffe (berichtet nur)
  7. optional E2E (Playwright)
Exit-Code 0 nur, wenn alle Pflichtprüfungen bestehen.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
PY = sys.executable

PRUEFUNGEN = [
    ("Python-Unittests", [PY, "-m", "unittest", "discover", "-s", "tests/python"], True),
    ("Inhaltsprüfer (Projekt)", [PY, "tools/inhalte_pruefen.py"], True),
    ("Missionen: Seeds/Mutanten/Alternativen", [PY, "qa/missionen_pruefen.py", "--seeds", "200"], True),
    ("Parsons", [PY, "qa/parsons_pruefen.py"], True),
    ("Rückmeldung Anfängerfehler", [PY, "qa/rueckmeldung_pruefen.py"], True),
    ("Sicherheit/Manipulation", [PY, "qa/sicherheit_pruefen.py"], True),
    ("Lehrkraft-Werkzeug: Ähnlichkeit/Signatur", [PY, "qa/lehrkraft_pruefen.py"], True),
    ("Kontraste (WCAG AA)", [PY, "qa/kontrast_pruefen.py"], True),
    ("Didaktik-Tabellen", [PY, "qa/didaktik_tabellen.py"], False),
    ("Texte (Satzlänge, Begriffe)", [PY, "qa/texte_pruefen.py"], False),
]


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    liste = list(PRUEFUNGEN)
    node = shutil.which("node") or shutil.which("node.exe")
    if node and "--ohne-godot" not in sys.argv:
        liste.insert(2, ("Godot-Unittests (GUT)", [node, "tools/godot_tests.mjs"], True))
    if "--e2e" in sys.argv:
        npx = shutil.which("npx") or shutil.which("npx.cmd") or "npx"
        liste.append(("E2E Playwright", [npx, "playwright", "test", "-c", "tests/e2e/playwright.config.mjs", "--reporter=line"], True))
    env = dict(os.environ, PYTHONIOENCODING="utf-8", PLAYWRIGHT_BROWSERS_PATH="0")
    ergebnisse = []
    for name, befehl, pflicht in liste:
        start = time.time()
        print(f"\n=== {name} ===", flush=True)
        r = subprocess.run(befehl, cwd=WURZEL, env=env, text=True, encoding="utf-8", errors="replace", capture_output=True)
        ausgabe = (r.stdout or "") + (r.stderr or "")
        print("\n".join(ausgabe.strip().splitlines()[-12:]))
        ergebnisse.append((name, r.returncode == 0, pflicht, round(time.time() - start, 1)))
    print("\n=== Zusammenfassung ===")
    fehler = 0
    for name, ok, pflicht, dauer in ergebnisse:
        zeichen = "✓" if ok else ("✗" if pflicht else "!")
        print(f"{zeichen} {name} ({dauer} s){'' if pflicht else '  [nur Bericht]'}")
        fehler += (not ok) and pflicht
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())
