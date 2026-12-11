"""QA 2.3 – Verständlichkeit und Begriffe der Aufgabentexte (nur Bericht, kein Ersatz fürs Lesen).

Aufruf:  python qa/texte_pruefen.py   (schreibt qa/ergebnisse/texte.md)
  * Satzlänge je Auftrag (Wörter): Sätze über 20 Wörter werden gelistet.
    Für 14-Jährige ohne Vorwissen sind kurze Sätze das Ziel (Auftrag: „kurze Sätze“).
  * Begriffe: wie oft konkurrierende Wörter für dasselbe Konzept vorkommen
    (z. B. Variable/Speicher/Kiste), damit uneinheitliche Fachbegriffe auffallen.
Exit-Code immer 0 (Bewertung durch Menschen).
"""

from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(WURZEL / "qa"))
from missionen_pruefen import missionen_laden  # noqa: E402

GRENZE = 20
BEGRIFFE = {
    "Variable": [r"\bVariablen?\b", r"\bSpeicher(platz|zelle)?\b", r"\bKisten?\b"],
    "Funktion": [r"\bFunktion(en)?\b", r"\bWerkzeug(e)?\b", r"\bUnterprogramm\b"],
    "Rückgabewert": [r"\bRückgabewert", r"\bzurückgeben|gibt .* zurück", r"\bliefert\b"],
    "Liste": [r"\bListen?\b", r"\bArray\b", r"\bRegal\b"],
    "Text (str)": [r"\bText(e)?\b", r"\bString(s)?\b", r"\bZeichenkette"],
}


def saetze(text: str) -> list[str]:
    text = re.sub(r"`[^`]*`", "CODE", text)
    teile = re.split(r"(?<=[.!?:])\s+|\n+", text)
    return [t.strip() for t in teile if len(t.split()) > 0]


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    lang: list[tuple[str, int, str]] = []
    alle = []
    zaehler = {k: Counter() for k in BEGRIFFE}
    for s, kap, m, tests in missionen_laden(["de"]):
        auftrag = m.get("auftrag", "")
        texte = [auftrag] + [h for h in m.get("hinweise", []) if not re.search(r"^\s*(def |for |if |\w+ = )", h, re.M)]
        for t in texte:
            for satz in saetze(t):
                n = len(satz.split())
                alle.append(n)
                if n > GRENZE:
                    lang.append((m["id"], n, satz))
            for k, muster in BEGRIFFE.items():
                for mu in muster:
                    zaehler[k][mu] += len(re.findall(mu, t))
    out = ["# Texte: Satzlängen und Begriffe (automatisch erzeugt)", "",
           f"Sätze gesamt: {len(alle)}, Durchschnitt {sum(alle) / max(len(alle), 1):.1f} Wörter, "
           f"über {GRENZE} Wörter: {len(lang)}", "", "## Lange Sätze", "", "| Mission | Wörter | Satz |", "|---|---|---|"]
    for mid, n, satz in sorted(lang, key=lambda x: -x[1]):
        out.append(f"| {mid} | {n} | {satz.replace('|', '/')} |")
    out += ["", "## Konkurrierende Begriffe (Treffer in Aufträgen und Hinweisen)", "", "| Konzept | Varianten |", "|---|---|"]
    for k, c in zaehler.items():
        out.append(f"| {k} | " + ", ".join(f"`{mu}`: {n}" for mu, n in c.items()) + " |")
    (WURZEL / "qa" / "ergebnisse" / "texte.md").write_text("\n".join(out) + "\n", "utf-8")
    print("\n".join(out[:3]))
    print("\n".join(out[-(len(BEGRIFFE) + 1):]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
