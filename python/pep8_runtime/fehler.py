"""Fehleranalyse: ordnet Python-Fehler einem Schlüssel zu.

Die verständlichen Erklärungen selbst stehen NICHT hier, sondern in den
Inhaltsdateien (content/<sprache>/fehler.json). Diese Datei liefert nur
    schluessel  -> welcher Erklärungstext passt
    parameter   -> Werte für Platzhalter im Text (z. B. {name}, {vorschlag})
    zeile       -> fehlerhafte Zeile im Schülercode
    original    -> die echte Python-Meldung (aufklappbar im Spiel)
"""

from __future__ import annotations

import difflib
import keyword
import re
import traceback

DATEINAME = "programm.py"


def _zeile_aus_traceback(exc: BaseException) -> int | None:
    """Innerste Zeile im Schülercode."""
    zeile = None
    tb = exc.__traceback__
    while tb is not None:
        if tb.tb_frame.f_code.co_filename == DATEINAME:
            zeile = tb.tb_lineno
        tb = tb.tb_next
    return zeile


def original_meldung(exc: BaseException) -> str:
    """Traceback wie in Python, aber nur mit Zeilen aus dem Schülercode."""
    if isinstance(exc, SyntaxError):
        return "".join(traceback.format_exception_only(type(exc), exc)).rstrip()
    rahmen = [
        f
        for f in traceback.extract_tb(exc.__traceback__)
        if f.filename == DATEINAME
    ]
    teile = ["Traceback (most recent call last):\n"]
    teile.extend(traceback.format_list(rahmen))
    teile.extend(traceback.format_exception_only(type(exc), exc))
    return "".join(teile).rstrip()


def _syntax_schluessel(exc: SyntaxError) -> tuple[str, dict]:
    msg = exc.msg or ""
    if isinstance(exc, TabError):
        return "einrueckung_tab", {}
    if isinstance(exc, IndentationError):
        if "expected an indented block" in msg:
            return "einrueckung_erwartet", {}
        if "unexpected indent" in msg:
            return "einrueckung_unerwartet", {}
        if "unindent does not match" in msg:
            return "einrueckung_passt_nicht", {}
        return "einrueckung_allgemein", {}
    if "expected ':'" in msg:
        return "syntax_doppelpunkt", {}
    if "unterminated string" in msg or "unterminated triple-quoted" in msg or "EOL while scanning" in msg:
        return "syntax_anfuehrungszeichen", {}
    m = re.search(r"'(.)' was never closed", msg)
    if m:
        return "syntax_klammer_offen", {"klammer": m.group(1)}
    m = re.search(r"unmatched '(.)'", msg)
    if m:
        return "syntax_klammer_zu", {"klammer": m.group(1)}
    m = re.search(r"closing parenthesis '(.)' does not match opening parenthesis '(.)'", msg)
    if m:
        return "syntax_klammer_passt_nicht", {"zu": m.group(1), "auf": m.group(2)}
    if "Maybe you meant '==' or ':='" in msg or "Maybe you meant '==' instead of '='" in msg:
        if "cannot assign to literal" in msg:
            return "syntax_zuweisung_falschrum", {}
        return "syntax_gleich_vergleich", {}
    if "cannot assign to literal" in msg or "cannot assign to expression" in msg:
        return "syntax_zuweisung_falschrum", {}
    if "Perhaps you forgot a comma" in msg:
        return "syntax_komma", {}
    if "invalid decimal literal" in msg:
        return "syntax_zahl_name", {}
    if "invalid character" in msg:
        m = re.search(r"invalid character '(.)'", msg)
        return "syntax_zeichen", {"zeichen": m.group(1) if m else "?"}
    if "is a keyword" in msg or "invalid syntax" in msg and exc.text and _beginnt_mit_schluesselwort(exc.text):
        return "syntax_schluesselwort", {}
    return "syntax_allgemein", {}


def _beginnt_mit_schluesselwort(text: str) -> bool:
    wort = text.strip().split(" ", 1)[0].rstrip(":")
    return keyword.iskeyword(wort) and wort not in ("if", "elif", "else", "for", "while", "def", "return", "import", "from")


# Nur Namen, die Anfänger tatsächlich benutzen. Alle Builtins würden zu
# verwirrenden Vorschlägen führen (z. B. "Hallo" -> "all").
HAEUFIGE_NAMEN = {
    "print", "input", "int", "float", "str", "bool", "len", "range", "list",
    "dict", "round", "abs", "min", "max", "sum", "type", "sorted", "True",
    "False", "None", "and", "or", "not", "if", "elif", "else", "for",
    "while", "def", "return", "in", "import", "break", "continue",
}


def _namensvorschlaege(name: str, namensraum: dict | None) -> list[str]:
    kandidaten = set(HAEUFIGE_NAMEN)
    if namensraum:
        kandidaten |= {n for n in namensraum if not n.startswith("__")}
    kandidaten.discard(name)
    # Groß-/Kleinschreibung ist der häufigste Grund
    gleich_ohne_gross = [k for k in kandidaten if k.lower() == name.lower()]
    aehnlich = difflib.get_close_matches(name, sorted(kandidaten), n=3, cutoff=0.7)
    ergebnis: list[str] = []
    for k in gleich_ohne_gross + aehnlich:
        if k not in ergebnis and not k.startswith("_"):
            ergebnis.append(k)
    return ergebnis[:3]


def analysiere(exc: BaseException, namensraum: dict | None = None) -> dict:
    """Ergebnis als dict für das Spiel."""
    parameter: dict = {}
    if isinstance(exc, SyntaxError):
        schluessel, parameter = _syntax_schluessel(exc)
        zeile = exc.lineno
        spalte = exc.offset
    else:
        zeile = _zeile_aus_traceback(exc)
        spalte = None
        schluessel = "unbekannt"
        text = str(exc)
        if isinstance(exc, NameError):
            name = getattr(exc, "name", None)
            if not name:
                m = re.search(r"name '([^']+)' is not defined", text)
                name = m.group(1) if m else "?"
            vorschlaege = _namensvorschlaege(name, namensraum)
            schluessel = "name_unbekannt_vorschlag" if vorschlaege else "name_unbekannt"
            parameter = {"name": name, "vorschlag": vorschlaege[0] if vorschlaege else "", "vorschlaege": vorschlaege}
            if isinstance(exc, UnboundLocalError):
                schluessel = "name_lokal_vor_zuweisung"
        elif isinstance(exc, TypeError):
            if "can only concatenate str" in text or re.search(r"unsupported operand type\(s\) for \+: '(int|float)' and 'str'", text):
                schluessel = "typ_text_plus_zahl"
            elif "unsupported operand type" in text:
                m = re.search(r"for (.+?): '(\w+)' and '(\w+)'", text)
                schluessel = "typ_operation"
                if m:
                    parameter = {"operator": m.group(1), "typ1": m.group(2), "typ2": m.group(3)}
            elif "not callable" in text:
                m = re.search(r"'(\w+)' object is not callable", text)
                schluessel = "typ_nicht_aufrufbar"
                parameter = {"typ": m.group(1) if m else "?"}
            elif "missing" in text and "required positional argument" in text:
                schluessel = "typ_argument_fehlt"
            elif "takes" in text and "positional argument" in text:
                schluessel = "typ_argumente_zu_viele"
            elif "not supported between instances" in text:
                schluessel = "typ_vergleich"
            else:
                schluessel = "typ_allgemein"
        elif isinstance(exc, ValueError):
            m = re.search(r"invalid literal for int\(\) with base 10: (.+)$", text)
            m2 = re.search(r"could not convert string to float: (.+)$", text)
            if m:
                schluessel = "wert_umwandlung_int"
                parameter = {"wert": m.group(1)}
            elif m2:
                schluessel = "wert_umwandlung_float"
                parameter = {"wert": m2.group(1)}
            else:
                schluessel = "wert_allgemein"
        elif isinstance(exc, IndexError):
            schluessel = "index_bereich"
        elif isinstance(exc, ZeroDivisionError):
            schluessel = "division_null"
        elif isinstance(exc, KeyError):
            schluessel = "schluessel_fehlt"
            parameter = {"schluessel": repr(exc.args[0]) if exc.args else "?"}
        elif isinstance(exc, AttributeError):
            schluessel = "attribut_fehlt"
            m = re.search(r"'(\w+)' object has no attribute '(\w+)'", text)
            if m:
                parameter = {"typ": m.group(1), "attribut": m.group(2), "vorschlag": ""}
                # Vorschlag wie bei Namen (QA-Befund S-03): ähnlichste öffentliche Methode
                obj = getattr(exc, "obj", None)
                kandidaten = [n for n in dir(obj) if not n.startswith("_")] if obj is not None else []
                treffer = difflib.get_close_matches(m.group(2), kandidaten, n=1, cutoff=0.6)
                if treffer:
                    schluessel = "attribut_fehlt_vorschlag"
                    parameter["vorschlag"] = treffer[0]
        elif isinstance(exc, EOFError):
            schluessel = "funk_leer"
        elif isinstance(exc, ImportError):
            schluessel = "import_gesperrt" if getattr(exc, "gesperrt", False) else "import_unbekannt"
            parameter = {"modul": getattr(exc, "name", None) or "?"}
        elif isinstance(exc, RecursionError):
            schluessel = "rekursion"
            # Markiere den Selbstaufruf (häufigste Zeile), nicht die def-Zeile (QA-Befund G-01)
            zeilen = [f.lineno for f in traceback.extract_tb(exc.__traceback__) if f.filename == DATEINAME and f.lineno]
            if zeilen:
                zeile = max(set(zeilen), key=zeilen.count)
        elif isinstance(exc, OverflowError):
            schluessel = "ueberlauf"
        elif isinstance(exc, MemoryError):
            schluessel = "speicher"
    return {
        "art": type(exc).__name__,
        "schluessel": schluessel,
        "zeile": zeile,
        "spalte": spalte,
        "meldung": str(exc) if not isinstance(exc, SyntaxError) else (exc.msg or ""),
        "original": original_meldung(exc),
        "parameter": parameter,
    }


def gesperrt(name: str, zeile: int) -> dict:
    """Fehler-dict für gesperrte Namen (eval, getattr, __class__ …)."""
    return {
        "art": "Gesperrt",
        "schluessel": "gesperrt",
        "zeile": zeile or None,
        "spalte": None,
        "meldung": name,
        "original": f"'{name}' ist auf der Station gesperrt.",
        "parameter": {"name": name},
    }


def abbruch(grund: str, zeile: int | None, limit: int | float) -> dict:
    """Fehler-dict für Abbrüche durch Schritt- oder Zeitlimit."""
    return {
        "art": "Abbruch",
        "schluessel": "endlosschleife" if grund == "schrittlimit" else "zeitlimit",
        "zeile": zeile,
        "spalte": None,
        "meldung": grund,
        "original": f"Ausführung nach {limit} {'Schritten' if grund == 'schrittlimit' else 'Sekunden'} abgebrochen.",
        "parameter": {"limit": limit},
    }
