# Tests für „Starke Angriffe aussortieren“


def faelle(zufall):
    liste = [fall("beispiel", werte={"staerken": [20, 80, 50, 51]}, titel="20, 80, 50, 51")]
    n = zufall.randint(4, 8)
    liste.append(fall("zufall", werte={"staerken": [zufall.randint(0, 100) for _ in range(n)]}, titel="Zufällige Stärken"))
    liste.append(fall("rand", werte={"staerken": []}, titel="Keine Angriffe"))
    liste.append(fall("rand", werte={"staerken": [10, 30]}, titel="Nur schwache Angriffe"))
    return liste


def pruefe(fall, lauf):
    s = fall.werte["staerken"]
    soll = [x for x in s if x > 50]
    ist = lauf.variable("starke")
    if ist != soll:
        return f"Bei {s} ist starke = {ist!r}. Erwartet wird {soll}."
    return None
