# Tests für „Ein Gleichheitszeichen zu wenig“


def faelle(zufall):
    liste = [fall("beispiel", werte={"kennung": 4711}, titel="Kennung 4711")]
    liste.append(fall("zufall", werte={"kennung": zufall.randint(1000, 4710)}, titel="Fremde Kennung"))
    liste.append(fall("zufall", werte={"kennung": zufall.randint(4712, 9999)}, titel="Andere Kennung"))
    liste.append(fall("rand", werte={"kennung": 4710}, titel="Knapp daneben: 4710"))
    return liste


def pruefe(fall, lauf):
    k = fall.werte["kennung"]
    soll = "Freund" if k == 4711 else "Feind"
    ist = lauf.variable("status")
    if ist != soll:
        return f"Bei Kennung {k} ist status = {ist!r}. Erwartet wird {soll!r}."
    if soll not in lauf.zeilen:
        return "status stimmt, wird aber nicht angezeigt. Lass die print-Zeile stehen."
    return None
