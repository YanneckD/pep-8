"""Kapitel-Matrix (Lerndichte × Spielreiz) als SVG für den Bericht.

Die Werte sind die begründeten Einschätzungen aus bericht.md, Abschnitt 2
(keine Messwerte). Hervorgehoben: Abstand zwischen beiden Achsen ≥ 2
oder beide Werte ≤ 2,5 („unten links“).

Aufruf: python qa/balance/matrix.py  → qa/balance/kapitel_matrix.svg
"""
from pathlib import Path

# Kapitel: (Lerndichte, Spielreiz)
WERTE = {
    "K0": (3.0, 3.0),
    "K1": (4.0, 3.0),
    "K2": (4.0, 3.5),
    "K3": (4.0, 2.0),
    "K4": (4.5, 3.5),
    "K5": (5.0, 3.0),
    "K6": (4.0, 4.0),
    "K7": (4.5, 3.0),
    "F": (4.0, 4.0),
}

LAGE = {"K1": "links", "K2": "links", "K4": "oben", "K7": "oben", "K5": "unten"}

W, H = 560, 440
L, R, T, B = 70, 30, 56, 64          # Ränder
PW, PH = W - L - R, H - T - B
SURFACE, INK, INK2, GRID = "#ffffff", "#191919", "#666666", "#e7e7e7"
BLAU, WARN = "#257de0", "#fbb315"


def x(v: float) -> float:
    return L + (v - 1) / 4 * PW


def y(v: float) -> float:
    return T + PH - (v - 1) / 4 * PH


def auffaellig(ld: float, sr: float) -> bool:
    return abs(ld - sr) >= 2 or (ld <= 2.5 and sr <= 2.5)


def main() -> None:
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" font-family="system-ui, sans-serif" role="img" aria-labelledby="t d">',
         '<title id="t">Kapitel-Matrix: Lerndichte und Spielreiz je Kapitel (Einschätzung 1–5)</title>',
         '<desc id="d">' + "; ".join(f"{k}: Lerndichte {v[0]}, Spielreiz {v[1]}" for k, v in WERTE.items()) + '</desc>',
         f'<rect width="{W}" height="{H}" fill="{SURFACE}"/>',
         f'<text x="{L}" y="24" font-size="16" font-weight="600" fill="{INK}">Lerndichte und Spielreiz je Kapitel</text>',
         f'<text x="{L}" y="42" font-size="12" fill="{INK2}">Begründete Einschätzung 1–5, keine Messung · Grundlage: bericht.md, Abschnitt 2</text>']
    # Gitter
    for i in range(1, 6):
        s.append(f'<line x1="{x(i)}" y1="{T}" x2="{x(i)}" y2="{T + PH}" stroke="{GRID}" stroke-width="1"/>')
        s.append(f'<line x1="{L}" y1="{y(i)}" x2="{L + PW}" y2="{y(i)}" stroke="{GRID}" stroke-width="1"/>')
        s.append(f'<text x="{x(i)}" y="{T + PH + 18}" font-size="12" fill="{INK2}" text-anchor="middle">{i}</text>')
        s.append(f'<text x="{L - 10}" y="{y(i) + 4}" font-size="12" fill="{INK2}" text-anchor="end">{i}</text>')
    # Diagonale (Gleichgewicht)
    s.append(f'<line x1="{x(1)}" y1="{y(1)}" x2="{x(5)}" y2="{y(5)}" stroke="{INK2}" stroke-width="1" stroke-dasharray="4 4"/>')
    s.append(f'<text x="{x(1.6)}" y="{y(1.6) - 10}" font-size="11" fill="{INK2}" transform="rotate(-38 {x(1.6)} {y(1.6) - 10})">Gleichgewicht</text>')
    s.append(f'<text x="{L + PW / 2}" y="{H - 18}" font-size="13" fill="{INK}" text-anchor="middle">Lerndichte →</text>')
    s.append(f'<text x="18" y="{T + PH / 2}" font-size="13" fill="{INK}" text-anchor="middle" transform="rotate(-90 18 {T + PH / 2})">Spielreiz →</text>')
    # Punkte (gleiche Koordinaten zusammenfassen)
    gruppen: dict[tuple, list[str]] = {}
    for k, v in WERTE.items():
        gruppen.setdefault(v, []).append(k)
    for (ld, sr), namen in gruppen.items():
        cx, cy = x(ld), y(sr)
        label = ", ".join(namen)
        if auffaellig(ld, sr):
            p = f"{cx},{cy - 9} {cx + 9},{cy + 7} {cx - 9},{cy + 7}"
            s.append(f'<polygon points="{p}" fill="{WARN}" stroke="{INK}" stroke-width="1.5"><title>{label}: Lerndichte {ld}, Spielreiz {sr} (Abstand ≥ 2)</title></polygon>')
            label += " ⚠ Abstand 2"
        else:
            s.append(f'<circle cx="{cx}" cy="{cy}" r="6" fill="{BLAU}" stroke="{SURFACE}" stroke-width="2"><title>{label}: Lerndichte {ld}, Spielreiz {sr}</title></circle>')
        # Beschriftungsposition je Punkt, damit nichts überlappt: rechts, links, oben, unten
        lage = LAGE.get(namen[0], "rechts")
        anchor, dx, dy = {"rechts": ("start", 12, 4), "links": ("end", -12, 4),
                          "oben": ("middle", 0, -14), "unten": ("end", 8, 26)}[lage]
        s.append(f'<text x="{cx + dx}" y="{cy + dy}" font-size="12" fill="{INK}" text-anchor="{anchor}">{label}</text>')
    # Legende
    lx, ly = L + 8, T + 10
    s.append(f'<circle cx="{lx}" cy="{ly}" r="6" fill="{BLAU}"/><text x="{lx + 12}" y="{ly + 4}" font-size="11" fill="{INK2}">Kapitel</text>')
    s.append(f'<polygon points="{lx},{ly + 13} {lx + 8},{ly + 27} {lx - 8},{ly + 27}" fill="{WARN}" stroke="{INK}" stroke-width="1.2"/><text x="{lx + 12}" y="{ly + 26}" font-size="11" fill="{INK2}">hervorgehoben (Abstand ≥ 2 oder unten links)</text>')
    s.append("</svg>")
    out = Path(__file__).resolve().parent / "kapitel_matrix.svg"
    out.write_text("\n".join(s), encoding="utf-8")
    print(out)


if __name__ == "__main__":
    main()
