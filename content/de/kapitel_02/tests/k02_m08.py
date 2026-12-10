# Tests für „Schildsteuerung“


def faelle(zufall):
    liste = [fall("beispiel", werte={"bedrohung": 80, "energie": 50}, titel="Hohe Bedrohung, viel Energie")]
    liste.append(fall("zufall", werte={"bedrohung": zufall.randint(51, 100), "energie": zufall.randint(20, 100)}, titel="Zufällig: Schild an"))
    liste.append(fall("zufall", werte={"bedrohung": zufall.randint(0, 50), "energie": zufall.randint(0, 100)}, titel="Zufällig: geringe Bedrohung"))
    liste.append(fall("rand", werte={"bedrohung": 51, "energie": 19}, titel="Zu wenig Energie: 19 kW"))
    liste.append(fall("rand", werte={"bedrohung": 51, "energie": 20}, titel="Genau 20 kW"))
    liste.append(fall("rand", werte={"bedrohung": 50, "energie": 80}, titel="Bedrohung genau 50"))
    return liste


def pruefe(fall, lauf):
    b, e = fall.werte["bedrohung"], fall.werte["energie"]
    soll = b > 50 and e >= 20
    ist = lauf.variable("schild_an")
    if not isinstance(ist, bool):
        return f"schild_an ist {ist!r}. Es muss True oder False sein."
    if ist != soll:
        return f"Bei Bedrohung {b} und {e} kW ist schild_an = {ist}. Erwartet wird {soll}."
    return None
