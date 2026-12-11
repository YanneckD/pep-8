# Tests für „Wiederholung: Kühlung ab 80 Grad“


def faelle(zufall):
    liste = [fall("beispiel", werte={"temperatur": 95}, titel="Heiß: 95 °C")]
    liste.append(fall("zufall", werte={"temperatur": zufall.randint(81, 140)}, titel="Zufällig heiß"))
    liste.append(fall("zufall", werte={"temperatur": zufall.randint(-20, 79)}, titel="Zufällig kühl"))
    liste.append(fall("rand", werte={"temperatur": 80}, titel="Genau auf der Grenze: 80 °C"))
    liste.append(fall("rand", werte={"temperatur": 79}, titel="Knapp darunter: 79 °C"))
    return liste


def pruefe(fall, lauf):
    t = fall.werte["temperatur"]
    soll = "an" if t >= 80 else "aus"
    ist = lauf.variable("kuehlung")
    if ist != soll:
        if t == 80:
            return "Bei genau 80 °C bleibt die Kühlung aus. „Ab 80“ heißt: Die 80 gehört dazu."
        return f"Bei {t} °C ist kuehlung = {ist!r}. Erwartet wird {soll!r}."
    return None
