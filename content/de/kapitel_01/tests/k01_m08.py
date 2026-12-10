# Tests für „Notprogramm zusammensetzen“


def faelle(zufall):
    liste = [fall("beispiel", eingaben=["100"], titel="Reaktor bei 100 kW")]
    for _ in range(2):
        e = zufall.randint(61, 150)
        liste.append(fall("zufall", eingaben=[str(e)], titel=f"Reaktor bei {e} kW"))
    return liste


def pruefe(fall, lauf):
    e = int(fall.eingaben[0])
    rest = lauf.variable("rest")
    if isinstance(lauf.variable("energie"), str):
        return "energie ist ein Text. Einer deiner Bausteine liest den Wert ohne int() ein."
    if rest != e - 60:
        return f"Bei {e} kW ist rest = {rest}. Erwartet wird {e - 60}. Prüfe, in welcher Richtung abgezogen wird."
    if not any(z.startswith("Rest:") for z in lauf.zeilen):
        return "Der Rest wird nicht angezeigt. Es fehlt die print-Zeile."
    return None
