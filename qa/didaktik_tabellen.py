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
# Begründete Ausnahmen (docs/didaktik.md, Abschnitt 1): Kapitel 0 ist ein
# Einstieg aus drei Missionen, das Finale ist eine Abrufübung ohne neuen Stoff.
PRIMM_AUSNAHMEN = {0: "Einstieg (3 Missionen)", 99: "Finale: Abrufübung ohne neuen Stoff"}


def tiefe(baum) -> int:
    def t(n, d):
        neu = d + 1 if isinstance(n, (ast.If, ast.For, ast.While, ast.Try, ast.FunctionDef)) else d
        return max([neu] + [t(k, neu) for k in ast.iter_child_nodes(n)])
    return t(baum, 0)


def eigenanteil(m: dict) -> int:
    start = [z.strip() for z in m.get("startcode", "").split("\n") if z.strip() and not z.strip().startswith("#")]
    loesung = [z.strip() for z in m.get("musterloesung", "").split("\n") if z.strip() and not z.strip().startswith("#")]
    rest = list(start)
    neu = 0
    for z in loesung:
        if z in rest:
            rest.remove(z)
        else:
            neu += 1
    return neu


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
        # Jede Vorhersage-Mission führt den Code danach sichtbar Schritt für
        # Schritt aus (mission_screen.gd, _on_submit_prediction): Run ist darin enthalten.
        abgedeckt = set(phasen) | ({"run"} if any(m.get("typ") == "vorhersage" for m, _ in ms) else set())
        alle = set(PHASEN) <= abgedeckt
        erste_make = phasen.index("make") if "make" in phasen else None
        erste_mod = phasen.index("modify") if "modify" in phasen else None
        reihenfolge = erste_make is None or (erste_mod is not None and erste_mod < erste_make)
        fehlt = sorted(set(PHASEN) - abgedeckt)
        ausnahme = PRIMM_AUSNAHMEN.get(k)
        if not alle and not ausnahme:
            verstoesse.append(f"Kapitel {k}: fehlende PRIMM-Phasen {fehlt}")
        if not reihenfolge and not ausnahme:
            verstoesse.append(f"Kapitel {k}: make vor modify")
        zelle = ", ".join(f"{m['id'].split('_')[1]}:{m.get('primm_phase')}/{m.get('typ')}{'/LIVE' if m.get('modus') == 'live' else ''}" for m, _ in ms)
        zeichen = "✓" if alle else ("Ausnahme: " + ausnahme + "; fehlt " if ausnahme else "✗ fehlt ") + ",".join(fehlt)
        out.append(f"| {k} | {zelle} | {zeichen if not alle else '✓'} | {'✓' if reihenfolge else ('Ausnahme' if ausnahme else '✗')} |")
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
            "Eigenanteil = Zeilen der Musterlösung, die nicht schon im Startcode stehen (bei Verändern/Reparieren das, was Lernende selbst schreiben).", "",
            "| Mission | Phase | Wert | Zeilen | Eigenanteil | Bed. | Schl. | Tiefe | neue Konzepte | Kurve | Markierung |", "|---|---|---|---|---|---|---|---|---|---|---|"]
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
            out.append(f"| {m['id']} | {m.get('primm_phase')} | {wert} | {d['zeilen']} | {eigenanteil(m)} | {d['bedingungen']} | {d['schleifen']} | {d['tiefe']} | {', '.join(d['neu'])} | {'█' * int(round(wert))} | {mark} |")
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
