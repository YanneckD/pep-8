# Tests für „Kennung und Signal kombinieren“


def faelle(zufall):
    liste = [fall("beispiel", werte={"kennung": 4711, "signal": 80}, titel="Freund mit starkem Signal")]
    liste.append(fall("rand", werte={"kennung": 4711, "signal": 30}, titel="Richtige Kennung, schwaches Signal"))
    liste.append(fall("rand", werte={"kennung": 1234, "signal": 90}, titel="Falsche Kennung, starkes Signal"))
    liste.append(fall("rand", werte={"kennung": 4711, "signal": 50}, titel="Genau auf der Grenze"))
    liste.append(fall("zufall", werte={"kennung": zufall.randint(1, 9999), "signal": zufall.randint(0, 100)}, titel="Zufälliges Objekt"))
    return liste


def pruefe(fall, lauf):
    k, s = fall.werte["kennung"], fall.werte["signal"]
    soll = "Freund" if (k == 4711 and s >= 50) else "Unklar"
    ist = lauf.variable("status")
    if ist != soll:
        return f"Bei Kennung {k} und Signal {s} ist status = {ist!r}. Erwartet wird {soll!r}."
    return None
