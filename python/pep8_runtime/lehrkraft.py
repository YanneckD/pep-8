"""Auswertungen für das Lehrkraft-Werkzeug (lehrkraft/index.html).

Aktionen (Feld "aktion" der Anfrage):

    lehrkraft_signaturen   Abgabedateien (.pep8) lesen und Signaturen prüfen
    lehrkraft_aehnlichkeit Ähnliche Lösungen zwischen Personen finden

Erneutes Ausführen einer Abgabe braucht keine eigene Aktion: Das Werkzeug
schickt Code, Testdatei und den gespeicherten Seed als normale Testanfrage
(siehe pruefung.pruefen). Gleicher Seed bedeutet gleiche Testfälle.

Die Signatur ist HMAC-SHA256 über den Payload-Text (UTF-8) mit dem Geheimnis
aus dem Zugangsschlüssel. Hier wird bewusst Python (hmac) statt WebCrypto
benutzt: WebCrypto fehlt auf Schulservern ohne https.
"""

from __future__ import annotations

import difflib
import hashlib
import hmac
import io
import json
import keyword
import tokenize

FORMAT = "pep8-export"

# Namen, die beim Normalisieren erhalten bleiben (sonst werden Bezeichner
# durchnummeriert, damit Umbenennen eine Kopie nicht verschleiert).
BEHALTEN = set(keyword.kwlist) | {
    "print", "input", "int", "float", "str", "bool", "len", "range", "list", "dict",
    "min", "max", "sum", "abs", "round", "sorted", "enumerate", "zip", "append",
    "True", "False", "None", "type", "isinstance", "math", "random",
}


def bearbeiten(anfrage: dict) -> dict:
    aktion = anfrage.get("aktion")
    if aktion == "lehrkraft_signaturen":
        return {"dateien": [pruefe_datei(d, anfrage.get("schluessel") or []) for d in anfrage.get("dateien") or []]}
    if aktion == "lehrkraft_aehnlichkeit":
        return aehnlichkeit(anfrage.get("abgaben") or [], float(anfrage.get("schwelle", 0.85)),
                            anfrage.get("referenzen") or {})
    return {"fehler_lehrkraft": f"Unbekannte Aktion {aktion!r}"}


# ------------------------------------------------------------- Signaturen
def signatur(geheimnis: str, payload_text: str) -> str:
    return hmac.new(geheimnis.encode("utf-8"), payload_text.encode("utf-8"), hashlib.sha256).hexdigest()


def _geheimnis_fuer(schluessel: list, klasse: str, pseudonym: str) -> str | None:
    for s in schluessel:
        if str(s.get("klasse", "")).upper() == klasse.upper() and str(s.get("pseudonym", "")).upper() == pseudonym.upper():
            return str(s.get("geheimnis", ""))
    return None


def pruefe_datei(datei: dict, schluessel: list) -> dict:
    """Prüft eine Abgabedatei. Ergebnis enthält den gelesenen Payload."""
    name = str(datei.get("name", ""))
    try:
        huelle = json.loads(datei.get("text", ""))
    except (ValueError, TypeError):
        return {"name": name, "ok": False, "fehler": "keine_json_datei"}
    if not isinstance(huelle, dict) or huelle.get("format") != FORMAT:
        return {"name": name, "ok": False, "fehler": "keine_abgabedatei"}
    payload_text = huelle.get("payload")
    if not isinstance(payload_text, str):
        return {"name": name, "ok": False, "fehler": "payload_fehlt"}
    try:
        payload = json.loads(payload_text)
    except ValueError:
        return {"name": name, "ok": False, "fehler": "payload_kaputt"}
    klasse = str(payload.get("klasse", ""))
    pseudonym = str(payload.get("schueler_id", ""))
    sig = str(huelle.get("signatur", ""))
    if not sig:
        status = "unsigniert"
    else:
        geheimnis = _geheimnis_fuer(schluessel, klasse, pseudonym)
        if geheimnis is None:
            status = "unbekannt"
        else:
            status = "gueltig" if hmac.compare_digest(sig, signatur(geheimnis, payload_text)) else "ungueltig"
    return {
        "name": name,
        "ok": True,
        "signatur": status,
        "klasse": klasse,
        "pseudonym": pseudonym,
        "payload": payload,
    }


# ------------------------------------------------------------ Ähnlichkeit
def normalisiere(code: str) -> list[str]:
    """Token-Folge ohne Kommentare/Leerzeilen; Bezeichner durchnummeriert,
    Zahlen und Texte vereinheitlicht."""
    namen: dict[str, str] = {}
    folge: list[str] = []
    try:
        for tok in tokenize.generate_tokens(io.StringIO(code).readline):
            art = tok.type
            if art in (tokenize.COMMENT, tokenize.NL, tokenize.ENCODING, tokenize.ENDMARKER):
                continue
            if art == tokenize.NAME:
                if tok.string in BEHALTEN:
                    folge.append(tok.string)
                else:
                    namen.setdefault(tok.string, f"v{len(namen) + 1}")
                    folge.append(namen[tok.string])
            elif art == tokenize.NUMBER:
                folge.append("ZAHL")
            elif art == tokenize.STRING or art in _FSTRING_TYPEN:
                folge.append("TEXT")
            elif art == tokenize.NEWLINE:
                folge.append("⏎")
            elif art == tokenize.INDENT:
                folge.append("→")
            elif art == tokenize.DEDENT:
                folge.append("←")
            else:
                folge.append(tok.string)
    except (tokenize.TokenError, IndentationError, SyntaxError):
        return code.split()
    return folge


_FSTRING_TYPEN = {getattr(tokenize, n) for n in ("FSTRING_START", "FSTRING_MIDDLE", "FSTRING_END") if hasattr(tokenize, n)}


def quote(a: list[str], b: list[str]) -> float:
    if not a and not b:
        return 1.0
    return difflib.SequenceMatcher(None, a, b, autojunk=False).ratio()


NAHE_SPIELRAUM = 0.02


def aehnlichkeit(abgaben: list, schwelle: float, referenzen: dict) -> dict:
    """abgaben: [{"wer", "mission", "code"}]. Liefert Paare je Mission mit
    Ähnlichkeit >= schwelle. "nahe_muster": beide sind der Musterlösung sehr
    ähnlich (bei kurzen Aufgaben normal, kein Verdacht)."""
    nach_mission: dict[str, list] = {}
    for a in abgaben:
        code = str(a.get("code", ""))
        if code.strip():
            nach_mission.setdefault(str(a.get("mission", "")), []).append((str(a.get("wer", "")), code, normalisiere(code)))
    paare = []
    for mission, liste in nach_mission.items():
        ref = normalisiere(referenzen[mission]) if mission in referenzen else None
        for i in range(len(liste)):
            for j in range(i + 1, len(liste)):
                wer_a, code_a, tok_a = liste[i]
                wer_b, code_b, tok_b = liste[j]
                if wer_a == wer_b:
                    continue
                q = quote(tok_a, tok_b)
                if q < schwelle:
                    continue
                # Unauffällig, wenn beide fast die Musterlösung sind, oder wenn sich die
                # beiden nicht ähnlicher sind als jede einzelne der Musterlösung: Dann
                # erklärt die gemeinsame Vorlage die Ähnlichkeit, nicht das Abschreiben.
                nahe = False
                if ref is not None:
                    ra, rb = quote(tok_a, ref), quote(tok_b, ref)
                    nahe = (ra >= 0.95 and rb >= 0.95) or q <= min(ra, rb) + NAHE_SPIELRAUM
                paare.append({
                    "mission": mission,
                    "a": wer_a,
                    "b": wer_b,
                    "aehnlichkeit": round(q, 3),
                    "identisch": code_a.strip() == code_b.strip(),
                    "nahe_muster": nahe,
                    "tokens": min(len(tok_a), len(tok_b)),
                })
    paare.sort(key=lambda p: (p["nahe_muster"], -p["aehnlichkeit"], -p["tokens"]))
    return {"paare": paare}
