# Tests für „Drei Bedrohungsstufen“


def faelle(zufall):
    liste = [fall("beispiel", werte={"bedrohung": 55}, titel="Mittlere Bedrohung: 55")]
    liste.append(fall("zufall", werte={"bedrohung": zufall.randint(71, 100)}, titel="Zufällig hoch"))
    liste.append(fall("zufall", werte={"bedrohung": zufall.randint(41, 70)}, titel="Zufällig mittel"))
    liste.append(fall("zufall", werte={"bedrohung": zufall.randint(0, 40)}, titel="Zufällig niedrig"))
    for w in (70, 71, 40, 41, 0, 100):
        liste.append(fall("rand", werte={"bedrohung": w}, titel=f"Grenzfall: {w}"))
    return liste


def pruefe(fall, lauf):
    b = fall.werte["bedrohung"]
    soll = "rot" if b > 70 else ("gelb" if b > 40 else "gruen")
    ist = lauf.variable("stufe")
    if ist != soll:
        if b > 70 and ist == "gelb":
            return f"Bei {b} meldet dein Programm „gelb“, erwartet wird „rot“. Prüfe die Reihenfolge der Bedingungen: Die strengste muss zuerst kommen."
        return f"Bei Bedrohung {b} ist stufe = {ist!r}. Erwartet wird {soll!r}."
    return None
