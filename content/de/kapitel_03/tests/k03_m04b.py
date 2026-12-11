# Tests für „Wiederholung: Endloses Aufladen“


def soll(a):
    n = 0
    while a < 100:
        a += 15
        n += 1
    return n


def faelle(zufall):
    liste = [fall("beispiel", werte={"akku": 40}, titel="Akku bei 40 kWh")]
    for _ in range(2):
        a = zufall.randint(0, 99)
        liste.append(fall("zufall", werte={"akku": a}, titel=f"Akku bei {a} kWh"))
    liste.append(fall("rand", werte={"akku": 100}, titel="Schon voll: 100 kWh"))
    liste.append(fall("rand", werte={"akku": 85}, titel="Genau eine Ladung bis 100: 85 kWh"))
    return liste


def pruefe(fall, lauf):
    a = fall.werte["akku"]
    ist = lauf.variable("ladungen")
    if ist != soll(a):
        return f"Bei {a} kWh ist ladungen = {ist}. Erwartet wird {soll(a)}."
    return None
