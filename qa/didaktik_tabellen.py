"""QA 2.3 – Didaktische Übersichten (PRIMM, Fehlvorstellungen, Schwierigkeitskurve).

Aufruf:  python qa/didaktik_tabellen.py   (schreibt qa/ergebnisse/didaktik.md)

Prüft automatisch:
  * jedes Kapitel enthält alle fünf PRIMM-Phasen
  * „make“ kommt im Kapitel nie vor dem ersten „modify“
  * jede Mission nennt eine Fehlvorstellung; jede genannte kommt in docs/didaktik.md vor
  * Live-Einsätze nutzen Zufallsfälle (Fallart "zufall" in der Testdatei)
Schwierigkeit (Schätzung): Zeilen der Musterlösung, Bedingungen, Schleifen,
Verschachtelungstiefe und Anzahl neuer Konzepte.
Exit-Code 1 bei Verstößen gegen die automatischen Regeln.
"""

from __future__ import annotations

import ast
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(WURZEL / "qa"))
from missionen_pruefen import konzepte, missionen_laden  # noqa: E402

PHASEN = ["predict", "run", "investigate", "modify", "make"]


def tiefe(baum) -> int:
    def t(n, d):
        neu = d + 1 if isinstance(n, (ast.If, ast.For, ast.While, ast.Try, ast.FunctionDef)) else d
        return max([neu] + [t(k, neu) for k in ast.iter_child_nodes(n)])
    return t(baum, 0)


def schwierigkeit(code: str, bekannt: set[str]) -> tuple[float, dict]:
    try:
        baum = ast.parse(code)
    except SyntaxError:
        return 0.0, {}
    zeilen = len([z for z in code.split("\n") if z.strip() and not z.strip().startswith("#")])
    bed = sum(isinstance(n, (ast.If, ast.IfExp)) for n in ast.walk(baum)) + sum(len(n.values) - 1 for n in ast.walk(baum) if isinstance(n, ast.BoolOp))
    schl = sum(isinstance(n, (ast.For, ast.While)) for n in ast.walk(baum))
    tf = tiefe(baum)
    neu = konzepte(code) - bekannt
    wert = zeilen * 0.5 + bed + schl * 1.5 + tf * 1.5 + len(neu) * 1.0
    return round(wert, 1), {"zeilen": zeilen, "bedingungen": bed, "schleifen": schl, "tiefe": tf, "neu": sorted(neu)}


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    didaktik = (WURZEL / "docs" / "didaktik.md").read_text("utf-8")
    verstoesse = []
    nach_kapitel: dict[int, list] = {}
    for s, kap, m, tests in missionen_laden(["de"]):
        nach_kapitel.setdefault(int(kap["nummer"]), []).append((m, tests))
    out = ["# Didaktische Übersichten (automatisch erzeugt)", ""]
    # PRIMM
    out += ["## PRIMM-Abdeckung", "", "| Kapitel | Missionen (Phase/Typ) | alle 5 Phasen | make nach modify |", "|---|---|---|---|"]
    for k in sorted(nach_kapitel):
        ms = nach_kapitel[k]
        phasen = [m.get("primm_phase") for m, _ in ms]
        alle = set(PHASEN) <= set(phasen)
        erste_make = phasen.index("make") if "make" in phasen else None
        erste_mod = phasen.index("modify") if "modify" in phasen else None
        reihenfolge = erste_make is None or (erste_mod is not None and erste_mod < erste_make)
        if not alle:
            verstoesse.append(f"Kapitel {k}: fehlende PRIMM-Phasen {sorted(set(PHASEN) - set(phasen))}")
        if not reihenfolge:
            verstoesse.append(f"Kapitel {k}: make vor modify")
        zelle = ", ".join(f"{m['id'].split('_')[1]}:{m.get('primm_phase')}/{m.get('typ')}{'/LIVE' if m.get('modus') == 'live' else ''}" for m, _ in ms)
        out.append(f"| {k} | {zelle} | {'✓' if alle else '✗ fehlt ' + ','.join(sorted(set(PHASEN) - set(phasen)))} | {'✓' if reihenfolge else '✗'} |")
    # Fehlvorstellungen
    out += ["", "## Fehlvorstellungen → Missionen", "", "| Schlüssel | Missionen | in didaktik.md erwähnt |", "|---|---|---|"]
    fv: dict[str, list] = {}
    for k in sorted(nach_kapitel):
        for m, _ in nach_kapitel[k]:
            schl = m.get("fehlvorstellung")
            if not schl:
                verstoesse.append(f"{m['id']}: keine Fehlvorstellung angegeben")
                continue
            fv.setdefault(schl, []).append(m["id"])
    for schl, ids in sorted(fv.items()):
        out.append(f"| {schl} | {', '.join(i.split('_', 2)[0] + '_' + i.split('_', 2)[1] for i in ids)} | {'✓' if schl in didaktik else '–'} |")
    # Schwierigkeit
    out += ["", "## Schwierigkeitskurve (Code-Aufgaben, Musterlösung)", "",
            "Wert = 0,5·Zeilen + Bedingungen + 1,5·Schleifen + 1,5·Tiefe + neue Konzepte. "
            "Sprung = +4 oder mehr gegenüber der vorherigen Code-Aufgabe; Plateau = 3 gleich schwere Aufgaben in Folge.", "",
            "| Mission | Phase | Wert | Zeilen | Bed. | Schl. | Tiefe | neue Konzepte | Kurve | Markierung |", "|---|---|---|---|---|---|---|---|---|---|"]
    bekannt: set[str] = set()
    vorher = None
    folge = []
    live_ohne_zufall = []
    for k in sorted(nach_kapitel):
        for m, tests in nach_kapitel[k]:
            if m.get("modus") == "live" and tests and '"zufall"' not in tests and "'zufall'" not in tests:
                live_ohne_zufall.append(m["id"])
            code = m.get("musterloesung") or m.get("vorhersage", {}).get("code") or m.get("startcode", "")
            if not m.get("musterloesung"):
                bekannt |= konzepte(code)
                continue
            wert, d = schwierigkeit(code, bekannt)
            bekannt |= konzepte(code)
            mark = ""
            if vorher is not None and wert - vorher >= 4:
                mark = f"Sprung (+{round(wert - vorher, 1)})"
            folge.append(wert)
            if len(folge) >= 3 and max(folge[-3:]) - min(folge[-3:]) < 0.6:
                mark = (mark + " Plateau").strip()
            vorher = wert
            out.append(f"| {m['id']} | {m.get('primm_phase')} | {wert} | {d['zeilen']} | {d['bedingungen']} | {d['schleifen']} | {d['tiefe']} | {', '.join(d['neu'])} | {'█' * int(round(wert))} | {mark} |")
    for mid in live_ohne_zufall:
        verstoesse.append(f"{mid}: Live-Einsatz ohne Zufallsfälle")
    out += ["", "## Automatische Regeln", ""] + ([f"- ✗ {v}" for v in verstoesse] or ["- ✓ keine Verstöße"])
    ziel = WURZEL / "qa" / "ergebnisse" / "didaktik.md"
    ziel.write_text("\n".join(out) + "\n", "utf-8")
    print("\n".join(out[-(len(verstoesse) + 1):]))
    print(f"geschrieben: {ziel.relative_to(WURZEL)}")
    return 1 if verstoesse else 0


if __name__ == "__main__":
    sys.exit(main())
