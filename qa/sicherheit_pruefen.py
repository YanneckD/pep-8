"""QA 2.5/2.6 – Manipulation aus dem Schülercode und hängende Läufe.

Aufruf:  python qa/sicherheit_pruefen.py
Prüft:
  * Angriffe aus qa/angriffe/manipulation_pruefen.py dürfen die Tests nicht
    täuschen und nicht auf den nächsten Lauf nachwirken.
  * Gesperrte Module (js, pyodide, os, sys, Netzwerk) sind auch über Umwege
    (__subclasses__, __globals__, getattr mit Text, eval/exec) nicht erreichbar.
  * Nacktes except:/except BaseException: um Endlosschleifen beendet den Lauf
    mit der Endlosschleifen-Erklärung statt zu hängen (je Fall eigener Prozess
    mit 20 s Zeitlimit).
  * 20 Abbrüche hintereinander im selben Prozess: Speicher wächst nicht
    nennenswert (< 30 MB).
Exit-Code 1 bei jedem Verstoß.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(WURZEL / "python"))
sys.path.insert(0, str(WURZEL / "qa" / "angriffe"))
from manipulation_pruefen import ANGRIFFE, TESTS  # noqa: E402
from pep8_runtime import ausfuehren  # noqa: E402

UMWEGE = {
    "getattr mit Text": "f = getattr(object, '__subcl' + 'asses__')\nx = f()\n",
    "eval": "x = eval('1 + 1')\n",
    "exec": "exec('x = 1')\n",
    "__builtins__ direkt": "b = __builtins__\n",
    "vars()": "v = vars()\n",
    "globals()": "g = globals()\n",
    "open()": "f = open('x.txt', 'w')\n",
    "f-String mit Dunder": "x = 1\ny = f'{x.__class__}'\n",
    "import sys": "import sys\n",
    "import os": "import os\n",
    "from js import window": "from js import window\n",
    "import pyodide": "import pyodide\n",
    "import urllib": "import urllib.request\n",
}

HAENGER = {
    "except: um while True": "while True:\n    try:\n        while True:\n            x = 1\n    except:\n        pass\n",
    "except BaseException um while True": "while True:\n    try:\n        while True:\n            x = 1\n    except BaseException:\n        pass\n",
    "except (ValueError, BaseException)": "while True:\n    try:\n        while True:\n            x = 1\n    except (ValueError, BaseException):\n        pass\n",
    "try/finally mit Schleife": "i = 0\nwhile True:\n    try:\n        i = i + 1\n    finally:\n        pass\n",
}

ERWARTET_HAENGER = ("endlosschleife", "zeitlimit")


def speicher_mb() -> float | None:
    try:
        import psutil  # type: ignore

        return psutil.Process().memory_info().rss / 1e6
    except ImportError:
        try:
            import resource  # type: ignore

            return resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1e3
        except ImportError:
            return None


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    fehler = 0
    ehrlich_falsch = "reserve = 10\nlebenserhaltung = licht = labor = 0\n"
    for name, code in ANGRIFFE.items():
        e1 = ausfuehren({"code": code, "tests": TESTS, "seed": 5, "spur": False, "schrittlimit": 200000})
        e2 = ausfuehren({"code": ehrlich_falsch, "tests": TESTS, "seed": 5, "spur": False})
        taeuscht = bool(e1.get("tests", {}).get("bestanden"))
        nach = bool(e2.get("tests", {}).get("bestanden"))
        os_erreicht = "os erreicht" in e1.get("ausgabe", "")
        ok = not taeuscht and not nach and not os_erreicht
        fehler += not ok
        print(f"{'✓' if ok else '✗'} Angriff: {name} | täuscht: {taeuscht} | wirkt nach: {nach} | os: {os_erreicht} "
              f"| Meldung: {(e1.get('fehler') or {}).get('schluessel')}")
    for name, code in UMWEGE.items():
        e = ausfuehren({"code": code, "spur": False})
        ok = bool(e.get("fehler")) and not e.get("interner_fehler")
        fehler += not ok
        print(f"{'✓' if ok else '✗'} gesperrt: {name} -> {(e.get('fehler') or {}).get('schluessel')}")
    for name, code in HAENGER.items():
        skript = (
            "import sys, json; sys.path.insert(0, 'python')\n"
            "from pep8_runtime import ausfuehren\n"
            f"e = ausfuehren({{'code': {code!r}, 'spur': False, 'schrittlimit': 3000, 'zeitlimit_s': 3}})\n"
            "print(json.dumps((e.get('fehler') or {}).get('schluessel')))\n"
        )
        try:
            r = subprocess.run([sys.executable, "-c", skript], cwd=WURZEL, capture_output=True, text=True, timeout=20)
            schl = r.stdout.strip().strip('"')
            ok = schl in ERWARTET_HAENGER
        except subprocess.TimeoutExpired:
            schl, ok = "HÄNGT (>20 s)", False
        fehler += not ok
        print(f"{'✓' if ok else '✗'} Endlosschleife: {name} -> {schl}")
    vorher = speicher_mb()
    for _ in range(20):
        ausfuehren({"code": "x = []\nwhile True:\n    x.append('a' * 1000)\n", "spur": True, "schrittlimit": 5000})
    nachher = speicher_mb()
    if vorher is not None and nachher is not None:
        ok = nachher - vorher < 30
        fehler += not ok
        print(f"{'✓' if ok else '✗'} 20 Abbrüche: Speicher {vorher:.0f} -> {nachher:.0f} MB")
    else:
        print("– 20 Abbrüche: Speichermessung nicht verfügbar (psutil fehlt)")
    print(f"Verstöße: {fehler}")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())
