"""Desktop-Einstieg für den LocalPythonRunner (nur Entwicklung).

Aufruf:  python pep8_cli.py <anfrage.json> [hartes_zeitlimit_s]
Gibt das Ergebnis als JSON (UTF-8) auf stdout aus.

Das harte Zeitlimit entspricht dem Beenden des Web Workers im Browser:
Hängt der Schülercode außerhalb des Tracers (z. B. in einer langen
eingebauten Berechnung), wird der Prozess mit einer Abbruchmeldung beendet.

Die Speichergrenze entspricht dem begrenzten Speicher des Web Workers: Ohne sie
konnte ein Schülerprogramm wie  x = [0] * 10**10  den Rechner ausbremsen (QA G-03).
Mit Grenze löst die Anforderung einen MemoryError aus, den die Laufzeit als
verständliche Meldung „speicher“ zurückgibt. Musterlösungen brauchen weniger als
100 MB (geprüft von qa/sicherheit_pruefen.py), die Grenze liegt bei 1 GB und
lässt sich mit der Umgebungsvariable PEP8_SPEICHER_MB ändern (0 = keine Grenze).
"""

from __future__ import annotations

import json
import os
import sys
import threading

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pep8_runtime import ausfuehren_json  # noqa: E402

SPEICHER_MB = 1024


def speicher_begrenzen(mb: int) -> bool:
    """Begrenzt den Speicher dieses Prozesses. Gibt zurück, ob es geklappt hat.
    Schlägt es fehl, läuft alles wie bisher (die Grenze ist nur ein Schutz)."""
    if mb <= 0:
        return False
    grenze = mb * 1024 * 1024
    try:
        if sys.platform == "win32":
            import ctypes
            from ctypes import wintypes

            class IoCounters(ctypes.Structure):
                _fields_ = [(n, ctypes.c_ulonglong) for n in (
                    "ReadOperationCount", "WriteOperationCount", "OtherOperationCount",
                    "ReadTransferCount", "WriteTransferCount", "OtherTransferCount")]

            class BasicLimit(ctypes.Structure):
                _fields_ = [("PerProcessUserTimeLimit", ctypes.c_int64), ("PerJobUserTimeLimit", ctypes.c_int64),
                            ("LimitFlags", wintypes.DWORD), ("MinimumWorkingSetSize", ctypes.c_size_t),
                            ("MaximumWorkingSetSize", ctypes.c_size_t), ("ActiveProcessLimit", wintypes.DWORD),
                            ("Affinity", ctypes.c_size_t), ("PriorityClass", wintypes.DWORD),
                            ("SchedulingClass", wintypes.DWORD)]

            class ExtendedLimit(ctypes.Structure):
                _fields_ = [("BasicLimitInformation", BasicLimit), ("IoInfo", IoCounters),
                            ("ProcessMemoryLimit", ctypes.c_size_t), ("JobMemoryLimit", ctypes.c_size_t),
                            ("PeakProcessMemoryUsed", ctypes.c_size_t), ("PeakJobMemoryUsed", ctypes.c_size_t)]

            kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
            kernel32.CreateJobObjectW.restype = wintypes.HANDLE
            kernel32.GetCurrentProcess.restype = wintypes.HANDLE
            kernel32.SetInformationJobObject.argtypes = [wintypes.HANDLE, ctypes.c_int, ctypes.c_void_p, wintypes.DWORD]
            kernel32.AssignProcessToJobObject.argtypes = [wintypes.HANDLE, wintypes.HANDLE]
            job = kernel32.CreateJobObjectW(None, None)
            if not job:
                return False
            info = ExtendedLimit()
            info.BasicLimitInformation.LimitFlags = 0x100  # JOB_OBJECT_LIMIT_PROCESS_MEMORY
            info.ProcessMemoryLimit = grenze
            if not kernel32.SetInformationJobObject(job, 9, ctypes.byref(info), ctypes.sizeof(info)):  # ExtendedLimitInformation
                return False
            return bool(kernel32.AssignProcessToJobObject(job, kernel32.GetCurrentProcess()))
        import resource

        resource.setrlimit(resource.RLIMIT_AS, (grenze, grenze))
        return True
    except (OSError, ValueError, ImportError, AttributeError):
        return False


def main() -> None:
    speicher_begrenzen(int(os.environ.get("PEP8_SPEICHER_MB", SPEICHER_MB)))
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
