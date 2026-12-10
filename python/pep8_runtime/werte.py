"""Wandelt Python-Werte in kleine, JSON-taugliche Schnappschüsse um.

Jeder Schnappschuss ist ein dict mit
    "t": Typkennung (int, float, str, bool, none, list, tuple, dict, func, obj)
    "r": Darstellung wie in Python (repr), ggf. gekürzt
    "v": der Wert selbst (nur bei einfachen Typen)
    "w": Elemente (nur bei Containern), "n": Gesamtlänge
    "k": True, wenn gekürzt wurde
Lange Listen und Texte werden gekürzt, damit Spuren klein bleiben.
"""

from __future__ import annotations

import math
import types

MAX_TEXT = 200
MAX_ELEMENTE = 30
MAX_TIEFE = 3


def _kurz(text: str, laenge: int = MAX_TEXT) -> tuple[str, bool]:
    if len(text) <= laenge:
        return text, False
    return text[:laenge] + "…", True


def schnappschuss(wert: object, tiefe: int = 0) -> dict:
    """Schnappschuss eines einzelnen Werts."""
    if wert is None:
        return {"t": "none", "r": "None"}
    if isinstance(wert, bool):
        return {"t": "bool", "v": wert, "r": repr(wert)}
    if isinstance(wert, int):
        r, k = _kurz(repr(wert), 60)
        if abs(wert) < 2**53:
            return {"t": "int", "v": wert, "r": r}
        return {"t": "int", "v": None, "r": r, "k": k}
    if isinstance(wert, float):
        if math.isfinite(wert):
            return {"t": "float", "v": wert, "r": repr(wert)}
        return {"t": "float", "v": None, "r": repr(wert)}
    if isinstance(wert, str):
        v, k = _kurz(wert)
        snap = {"t": "str", "v": v, "r": repr(v)}
        if k:
            snap["k"] = True
            snap["n"] = len(wert)
        return snap
    if isinstance(wert, (list, tuple)):
        art = "list" if isinstance(wert, list) else "tuple"
        if tiefe >= MAX_TIEFE:
            return {"t": art, "w": [], "n": len(wert), "k": True, "r": "[…]"}
        elemente = [schnappschuss(e, tiefe + 1) for e in wert[:MAX_ELEMENTE]]
        r, _ = _kurz(repr(wert))
        snap = {"t": art, "w": elemente, "n": len(wert), "r": r}
        if len(wert) > MAX_ELEMENTE:
            snap["k"] = True
        return snap
    if isinstance(wert, dict):
        if tiefe >= MAX_TIEFE:
            return {"t": "dict", "w": [], "n": len(wert), "k": True, "r": "{…}"}
        paare = []
        for i, (schl, w) in enumerate(wert.items()):
            if i >= MAX_ELEMENTE:
                break
            paare.append([schnappschuss(schl, tiefe + 1), schnappschuss(w, tiefe + 1)])
        r, _ = _kurz(repr(wert))
        snap = {"t": "dict", "w": paare, "n": len(wert), "r": r}
        if len(wert) > MAX_ELEMENTE:
            snap["k"] = True
        return snap
    if isinstance(wert, types.FunctionType):
        code = wert.__code__
        parameter = list(code.co_varnames[: code.co_argcount])
        return {
            "t": "func",
            "name": wert.__name__,
            "parameter": parameter,
            "r": f"<Funktion {wert.__name__}({', '.join(parameter)})>",
        }
    try:
        r, k = _kurz(repr(wert), 100)
    except Exception:  # repr eines Schülerobjekts kann selbst scheitern
        r, k = "<Objekt>", False
    return {"t": "obj", "r": r, "typ": type(wert).__name__}


def ist_anzeigbar(name: str, wert: object) -> bool:
    """Welche globalen Namen in der Variablenanzeige erscheinen."""
    if name.startswith("__"):
        return False
    if isinstance(wert, types.ModuleType):
        return False
    return True


def namensraum_schnappschuss(namensraum: dict, ausblenden: set[str]) -> dict:
    return {
        name: schnappschuss(wert)
        for name, wert in namensraum.items()
        if name not in ausblenden and ist_anzeigbar(name, wert)
    }
