# Tests für „Endlose Abwehr“


def faelle(zufall):
    liste = [fall("beispiel", werte={"energie": 45}, titel="45 kW")]
    for _ in range(2):
        e = zufall.randint(11, 200)
        liste.append(fall("zufall", werte={"energie": e}, titel=f"{e} kW"))
    liste.append(fall("rand", werte={"energie": 10}, titel="Genau ein Schuss: 10 kW"))
    liste.append(fall("rand", werte={"energie": 50}, titel="Glatt aufgehend: 50 kW"))
    liste.append(fall("rand", werte={"energie": 9}, titel="Zu wenig: 9 kW"))
    return liste


def pruefe(fall, lauf):
    e = fall.werte["energie"]
    soll = e // 10
    ist = lauf.variable("schuesse")
    if ist != soll:
        return f"Bei {e} kW ist schuesse = {ist}. Erwartet werden {soll} Schüsse."
    return None
