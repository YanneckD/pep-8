"""Herausforderungen unter Mitschülerinnen und Mitschülern (Aktion
"herausforderung_pruefen").

Die Autorin oder der Autor schreibt eine Referenzabwehr `def abwehr(angriffe)`
und mindestens drei Fälle, je Zeile eine Python-Liste. Die Referenz läuft auf
jedem Fall mit denselben Grenzen wie Schülercode. Ihre Rückgaben werden die
erwarteten Werte der Herausforderung; die Referenz selbst verlässt das Gerät
nicht.

Anfrage:
    aktion      "herausforderung_pruefen"
    code        Referenzlösung
    faelle      [text]  je Fall ein Python-Literal (Liste), z. B. '["Laser", "EMP"]'
    funktion    Name der Funktion (Standard "abwehr")
Antwort:
    ok          bool
    faelle      [{"angriffe": wert, "erwartet": wert, "titel": text, "erwartet_text": text}]
    faelle_json dieselbe Liste als JSON-Text (Godot liest Zahlen als float;
                der Text bewahrt 1 gegenüber 1.0 für die spätere Prüfung)
    problem     Schlüssel des ersten Problems (siehe PROBLEME), sonst None
    zeile       betroffene Fallzeile (1-basiert) oder None
    fehler      Fehler-Dict der Referenz (wie bei Läufen) oder None
"""

from __future__ import annotations

import ast
import json

from .ausfuehrung import Lauf

MIN_FAELLE = 3
MAX_FAELLE = 12
MAX_ZEICHEN = 300

PROBLEME = (
    "zu_wenige_faelle",   # weniger als MIN_FAELLE
    "zu_viele_faelle",    # mehr als MAX_FAELLE
    "fall_zu_lang",       # eine Zeile länger als MAX_ZEICHEN
    "fall_ungueltig",     # kein Python-Literal
    "fall_keine_liste",   # Literal, aber keine Liste
    "fall_doppelt",       # derselbe Fall zweimal
    "referenz_fehler",    # Referenz stürzt ab oder fehlt
    "rueckgabe_none",     # Referenz gibt None zurück
    "rueckgabe_ungueltig",  # Rückgabe ist kein einfacher Wert (Zahl, Text, Liste …)
)


def _einfach(wert: object, tiefe: int = 0) -> bool:
    """Nur Werte, die sich als JSON speichern und exakt vergleichen lassen."""
    if tiefe > 4:
        return False
    if wert is None or isinstance(wert, (bool, int, str)):
        return True
    if isinstance(wert, float):
        return wert == wert and wert not in (float("inf"), float("-inf"))
    if isinstance(wert, (list, tuple)):
        return len(wert) <= 200 and all(_einfach(w, tiefe + 1) for w in wert)
    if isinstance(wert, dict):
        return len(wert) <= 50 and all(isinstance(k, str) and _einfach(v, tiefe + 1) for k, v in wert.items())
    return False


def _json(wert: object) -> object:
    if isinstance(wert, (list, tuple)):
        return [_json(w) for w in wert]
    if isinstance(wert, dict):
        return {k: _json(v) for k, v in wert.items()}
    return wert


def pruefen(anfrage: dict) -> dict:
    code = str(anfrage.get("code", ""))
    funktion = str(anfrage.get("funktion", "abwehr")) or "abwehr"
    texte = [str(t).strip() for t in (anfrage.get("faelle") or [])]
    texte = [t for t in texte if t]
    schrittlimit = int(anfrage.get("schrittlimit", 3000))
    zeitlimit = float(anfrage.get("zeitlimit_s", 2.0))

    def problem(art: str, zeile: int | None = None, fehler: dict | None = None) -> dict:
        return {"ok": False, "problem": art, "zeile": zeile, "fehler": fehler, "faelle": []}

    if len(texte) < MIN_FAELLE:
        return problem("zu_wenige_faelle")
    if len(texte) > MAX_FAELLE:
        return problem("zu_viele_faelle")
    werte = []
    for nr, text in enumerate(texte, start=1):
        if len(text) > MAX_ZEICHEN:
            return problem("fall_zu_lang", nr)
        try:
            wert = ast.literal_eval(text)
        except (ValueError, SyntaxError, TypeError, MemoryError, RecursionError):
            return problem("fall_ungueltig", nr)
        if not isinstance(wert, list) or not _einfach(wert):
            return problem("fall_keine_liste", nr)
        if wert in werte:
            return problem("fall_doppelt", nr)
        werte.append(wert)

    faelle = []
    for nr, wert in enumerate(werte, start=1):
        lauf = Lauf(
            code,
            schrittlimit=schrittlimit,
            zeitlimit_s=zeitlimit,
            aufzeichnen=False,
            seed=nr,
            aufruf={"funktion": funktion, "argumente": [wert]},
        ).starten()
        if lauf.fehler:
            return problem("referenz_fehler", nr, lauf.fehler)
        if lauf.rueckgabe is None:
            return problem("rueckgabe_none", nr)
        if not _einfach(lauf.rueckgabe):
            return problem("rueckgabe_ungueltig", nr)
        faelle.append({"angriffe": _json(wert), "erwartet": _json(lauf.rueckgabe),
                       "titel": repr(wert), "erwartet_text": repr(lauf.rueckgabe)})
    return {"ok": True, "problem": None, "zeile": None, "fehler": None, "faelle": faelle,
            "faelle_json": json.dumps(faelle, ensure_ascii=False)}
