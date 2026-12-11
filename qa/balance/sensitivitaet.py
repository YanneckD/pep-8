"""Empfindlichkeit des Zeitmodells: Wie stark hängt der Anteil aktiver Codearbeit
von den Annahmen ab? Rechnet messen.py mit veränderten Parametern neu.

Aufruf: python qa/balance/sensitivitaet.py  → qa/balance/ergebnisse/sensitivitaet.md
"""
import importlib.util
import sys
from pathlib import Path

HIER = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("messen", HIER / "messen.py")
messen = importlib.util.module_from_spec(spec)
spec.loader.exec_module(messen)

BASIS = dict(messen.ZEITMODELL)
SZENARIEN = {
    "Basis (Lea liest alles, 160 WpM)": {},
    "Langsame Leserin (120 WpM)": {"lesen_wpm": 120},
    "Sehr schnelle Codearbeit (alle Code-Zeiten halbiert)": {"code_zeile_lesen": 3.0, "entscheidung": 8.0, "parsons_block": 6.0, "zeile_schreiben": 22.0, "zeile_aendern": 20.0},
    "Ungünstig: halbe Codezeit + 120 WpM + 10 s Laden je Lauf": {"lesen_wpm": 120, "code_zeile_lesen": 3.0, "entscheidung": 8.0, "parsons_block": 6.0, "zeile_schreiben": 22.0, "zeile_aendern": 20.0, "lauf": 10.0, "navigation_mission": 10.0},
}


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    zeilen = ["# Empfindlichkeit des Zeitmodells (automatisch erzeugt)", "",
              "Anteil aktiver Codearbeit an der Modellzeit je Kapitel. „Jonas“ (überspringt Story) liegt immer über der Basis.", "",
              "| Szenario | " + " | ".join(["K0", "K1", "K2", "K3", "K4", "K5", "K6", "K7", "F", "gesamt"]) + " |",
              "|---|" + "---|" * 10]
    for name, aend in SZENARIEN.items():
        messen.ZEITMODELL.clear()
        messen.ZEITMODELL.update(BASIS)
        messen.ZEITMODELL.update(aend)
        kap = messen.lade_kapitel()
        werte = []
        ges_a = ges_t = 0.0
        for k in kap:
            story = k["_story"]
            ts = messen.story_zeit(story.get(k.get("story_start", ""), {}))[0] if k.get("story_start") else 0
            te = messen.story_zeit(story.get(k.get("story_ende", ""), {}))[0] if k.get("story_ende") else 0
            rs = [messen.mission_messen(m, story) for m in k["_missionen"]]
            a = sum(r["t_aktiv"] for r in rs)
            t = sum(r["t_gesamt"] for r in rs) + ts + te + messen.ZEITMODELL["navigation_kapitel"]
            ges_a += a
            ges_t += t
            werte.append(f"{a / t * 100:.0f} %")
        werte.append(f"**{ges_a / ges_t * 100:.0f} %**")
        zeilen.append(f"| {name} | " + " | ".join(werte) + " |")
    text = "\n".join(zeilen) + "\n"
    (HIER / "ergebnisse" / "sensitivitaet.md").write_text(text, encoding="utf-8")
    print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
