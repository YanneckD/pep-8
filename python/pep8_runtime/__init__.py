"""Python-Laufzeitumgebung von Raumstation PEP-8.

Dieselbe Umgebung läuft im Browser (Pyodide im Web Worker) und am Desktop
(lokales Python über pep8_cli.py). Einstiegspunkt ist `ausfuehren_json`.

Anfrage (JSON):
    code            Schülercode (Platzhalter bereits ersetzt)
    bereitgestellt  {name: wert}  vom Bordcomputer vorgegebene Variablen
    eingaben        [text]        Funksprüche für input()
    seed            int           für Zufallstests
    schrittlimit    int           Zeilen bis zum Abbruch
    zeitlimit_s     float         weiches Zeitlimit pro Durchlauf
    spur            bool          Ausführungsspur aufzeichnen
    spur_limit      int           max. aufgezeichnete Schritte
    tests           str | None    Quelltext der Testdatei
    texte           {schluessel: text}  übersetzte Meldungen des Testrahmens
    aktion          "ausfuehren" (Standard) | "lehrkraft_*" (siehe lehrkraft.py)
                    | "herausforderung_pruefen" (siehe herausforderung.py)
"""

from __future__ import annotations

import json
import sys
import time

VERSION = "1.0.0"


def ausfuehren(anfrage: dict) -> dict:
    start = time.perf_counter()
    aktion = anfrage.get("aktion", "ausfuehren")
    if aktion.startswith("lehrkraft_"):
        from . import lehrkraft

        ergebnis = lehrkraft.bearbeiten(anfrage)
    elif aktion == "herausforderung_pruefen":
        from .herausforderung import pruefen as herausforderung_pruefen

        ergebnis = herausforderung_pruefen(anfrage)
    elif anfrage.get("tests"):
        from .pruefung import pruefen

        ergebnis = pruefen(anfrage)
    else:
        from .ausfuehrung import Lauf

        ergebnis = Lauf(
            anfrage.get("code", ""),
            bereitgestellt=anfrage.get("bereitgestellt"),
            eingaben=anfrage.get("eingaben"),
            schrittlimit=int(anfrage.get("schrittlimit", 5000)),
            zeitlimit_s=float(anfrage.get("zeitlimit_s", 5.0)),
            aufzeichnen=bool(anfrage.get("spur", True)),
            spur_limit=int(anfrage.get("spur_limit", 800)),
            seed=anfrage.get("seed"),
        ).starten().als_dict()
    ergebnis["laufzeit_ms"] = round((time.perf_counter() - start) * 1000, 1)
    ergebnis["python"] = sys.version.split()[0]
    ergebnis["runtime"] = VERSION
    if "id" in anfrage:
        ergebnis["id"] = anfrage["id"]
    return ergebnis


def ausfuehren_json(text: str) -> str:
    try:
        anfrage = json.loads(text)
    except json.JSONDecodeError as exc:
        return json.dumps({"interner_fehler": f"Anfrage ist kein gültiges JSON: {exc}"})
    try:
        ergebnis = ausfuehren(anfrage)
    except Exception as exc:  # noqa: BLE001 – darf den Worker nie abstürzen lassen
        import traceback

        ergebnis = {"interner_fehler": f"{type(exc).__name__}: {exc}", "details": traceback.format_exc()}
        if "id" in anfrage:
            ergebnis["id"] = anfrage["id"]
    try:
        return json.dumps(ergebnis, ensure_ascii=False, allow_nan=False, default=str)
    except ValueError as exc:  # z. B. NaN in einer optionalen Anzeige
        return json.dumps({"interner_fehler": f"Ergebnis nicht als JSON darstellbar: {exc}", "id": anfrage.get("id")})
