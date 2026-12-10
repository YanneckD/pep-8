# Tests für „Genau auf der Grenze“


def faelle(zufall):
    liste = [fall("beispiel", werte={"signal": 80}, titel="Starkes Signal: 80")]
    liste.append(fall("zufall", werte={"signal": zufall.randint(51, 100)}, titel="Zufälliges starkes Signal"))
    liste.append(fall("zufall", werte={"signal": zufall.randint(0, 49)}, titel="Zufälliges schwaches Signal"))
    liste.append(fall("rand", werte={"signal": 50}, titel="Genau auf der Grenze: 50"))
    liste.append(fall("rand", werte={"signal": 49}, titel="Knapp darunter: 49"))
    return liste


def pruefe(fall, lauf):
    s = fall.werte["signal"]
    soll = "Objekt" if s >= 50 else "Rauschen"
    ist = lauf.variable("status")
    if ist != soll:
        if s == 50:
            return "Bei genau 50 meldet dein Programm noch „Rauschen“. „Ab 50“ heißt: Die 50 gehört dazu."
        return f"Bei Signalstärke {s} ist status = {ist!r}. Erwartet wird {soll!r}."
    return None
