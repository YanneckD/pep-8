"""QA 2.1 – Parsons-Aufgaben.

Aufruf:  python qa/parsons_pruefen.py

Prüft je Parsons-Mission:
  * Lösbarkeit: Zeilen in Musterreihenfolge bestehen 50 Seeds.
  * Ablenker: Ein Ablenker anstelle IRGENDEINER Zeile (mit deren Einrückung)
    darf die Tests nicht bestehen. Ein Ablenker, der irgendwo eingesetzt
    besteht, ist „versehentlich richtig“.
  * Alternative Reihenfolgen: Vertauschen zweier benachbarter Zeilen auf
    gleicher Ebene. Bestehende Vertauschungen werden gezählt (das Spiel
    bewertet über Tests, akzeptiert sie also automatisch).
Exit-Code 1, wenn ein Ablenker besteht oder die Musterlösung scheitert.
"""

from __future__ import annotations

import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(WURZEL / "qa"))
from missionen_pruefen import besteht, missionen_laden, testlauf  # noqa: E402

SEEDS = (7919, 15838, 4242, 31337, 99)


def einrueckung(z: str) -> str:
    return z[: len(z) - len(z.lstrip())]


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    probleme = 0
    for s, kap, m, tests in missionen_laden(["de", "en"]):
        if m.get("typ") != "parsons":
            continue
        p = m.get("parsons", {})
        zeilen = p.get("zeilen", [])
        code = "\n".join(zeilen) + "\n"
        loesbar = all(besteht(testlauf(code, tests, 1 + k * 7919, m)) for k in range(50))
        if not loesbar:
            probleme += 1
        richtig = []
        for ab in p.get("ablenker", []):
            for i, z in enumerate(zeilen):
                kandidat = list(zeilen)
                kandidat[i] = einrueckung(z) + ab.strip()
                if all(besteht(testlauf("\n".join(kandidat) + "\n", tests, sd, m)) for sd in SEEDS):
                    richtig.append((ab, i + 1))
        tausch = 0
        for i in range(len(zeilen) - 1):
            if einrueckung(zeilen[i]) != einrueckung(zeilen[i + 1]):
                continue
            k = list(zeilen)
            k[i], k[i + 1] = k[i + 1], k[i]
            if all(besteht(testlauf("\n".join(k) + "\n", tests, sd, m)) for sd in SEEDS):
                tausch += 1
        probleme += len(richtig)
        print(f"{s} {m['id']:<34} lösbar:{'✓' if loesbar else '✗'} ablenker:{len(p.get('ablenker', []))} "
              f"versehentlich richtig:{richtig or '-'} gültige Nachbartausche:{tausch}")
    print(f"Probleme: {probleme}")
    return 1 if probleme else 0


if __name__ == "__main__":
    sys.exit(main())
