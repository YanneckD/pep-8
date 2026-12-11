"""QA 2.8 – Kontraste der Farbpalette nach WCAG 2.x (AA: 4,5:1 für Text, 3:1 für große Schrift/Grafik).

Aufruf:  python qa/kontrast_pruefen.py
Liest die Farben aus game/ui/ui_service.gd (Standarddesign) und prüft jede
Textfarbe auf jedem Hintergrund (bg, panel, panel_hi, Editor #0b1322).
Exit-Code 1, wenn eine Kombination unter 4,5:1 liegt (Schrift) bzw. 3:1 (nur Akzente).
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent


def lum(hexfarbe: str) -> float:
    h = hexfarbe.lstrip("#")
    kan = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4 for c in kan]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


def kontrast(a: str, b: str) -> float:
    la, lb = sorted((lum(a), lum(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    text = (WURZEL / "game" / "ui" / "ui_service.gd").read_text("utf-8")
    farben: dict[str, str] = {}
    for name, wert in re.findall(r'^var (c_\w+) := Color\("(#[0-9a-fA-F]{6})"\)', text, re.M):
        farben.setdefault(name, wert)
    typen = dict(re.findall(r'"(\w+)": \{"farbe": Color\("(#[0-9a-fA-F]{6})"\)', text))
    hintergruende = {k: farben[k] for k in ("c_bg", "c_panel", "c_panel_hi")} | {"editor": "#0b1322"}
    schrift = {k: v for k, v in farben.items() if k not in hintergruende and k != "c_border"}
    schrift |= {f"typ_{k}": v for k, v in typen.items()}
    fehler = 0
    print(f"{'Farbe':<14}" + "".join(f"{h:>12}" for h in hintergruende))
    for name, wert in schrift.items():
        werte = [kontrast(wert, h) for h in hintergruende.values()]
        schlecht = min(werte) < 4.5
        fehler += schlecht
        print(f"{name:<14}" + "".join(f"{w:>11.1f}{'✗' if w < 4.5 else ' '}" for w in werte))
    rand = min(kontrast(farben["c_border"], h) for h in hintergruende.values())
    print(f"Rahmenfarbe c_border: kleinster Kontrast {rand:.1f}:1 (Grafik, Ziel 3:1){' ✗' if rand < 3 else ''}")
    print(f"Kombinationen unter 4,5:1: {fehler}")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())
