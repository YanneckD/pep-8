# Tests für „Wiederholung: Der Verstärker schweigt“


def faelle(zufall):
    liste = [fall("beispiel", werte={"stufen": 3}, titel="3 Stufen")]
    for _ in range(2):
        s = zufall.randint(4, 12)
        liste.append(fall("zufall", werte={"stufen": s}, titel=f"{s} Stufen"))
    liste.append(fall("rand", werte={"stufen": 0}, titel="Keine Stufe"))
    liste.append(fall("rand", werte={"stufen": 1}, titel="Eine Stufe"))
    return liste


def pruefe(fall, lauf):
    s = fall.werte["stufen"]
    ist = lauf.variable("signal")
    if ist != 2 ** s:
        if ist == 0:
            return f"Bei {s} Stufen ist signal = 0. Woher kommt die 0? Beim Malnehmen bleibt 0 immer 0."
        return f"Bei {s} Stufen ist signal = {ist}. Erwartet wird {2 ** s}."
    return None
