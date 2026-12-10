# Tests für „Der Zähler lügt“


def soll(w):
    return sum(i * 3 for i in range(1, w + 1))


def faelle(zufall):
    liste = [fall("beispiel", werte={"wellen": 3}, titel="3 Wellen")]
    for _ in range(2):
        w = zufall.randint(4, 12)
        liste.append(fall("zufall", werte={"wellen": w}, titel=f"{w} Wellen"))
    liste.append(fall("rand", werte={"wellen": 0}, titel="Kein Angriff: 0 Wellen"))
    liste.append(fall("rand", werte={"wellen": 1}, titel="Nur eine Welle"))
    return liste


def pruefe(fall, lauf):
    w = fall.werte["wellen"]
    ist = lauf.variable("gesamt")
    if ist != soll(w):
        if ist == soll(w) + 1:
            return f"Bei {w} Wellen ist gesamt = {ist}, also genau eins zu viel. Woher kommt die zusätzliche 1?"
        return f"Bei {w} Wellen ist gesamt = {ist}. Erwartet wird {soll(w)}."
    return None
