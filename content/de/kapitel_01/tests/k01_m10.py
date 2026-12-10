# Tests für den Live-Einsatz „Notstrom halten“
# Wellen: ein sichtbarer Beispielfall, zufällige Wellen (Korrektheit)
# und Randfälle (Robustheit).


def faelle(zufall):
    liste = [fall("beispiel", werte={"energie": 110}, titel="Welle 1: 110 kW")]
    for i in range(4):
        e = zufall.randint(40, 200)
        liste.append(fall("zufall", werte={"energie": e}, titel=f"Welle {i + 2}: {e} kW"))
    liste.append(fall("rand", werte={"energie": 10}, titel="Reaktor fast aus: 10 kW"))
    liste.append(fall("rand", werte={"energie": 13}, titel="Krumme Leistung: 13 kW"))
    liste.append(fall("rand", werte={"energie": 250}, titel="Leistungsspitze: 250 kW"))
    return liste


def pruefe(fall, lauf):
    e = fall.werte["energie"]
    verfuegbar = e - 10
    soll = {
        "reserve": 10,
        "lebenserhaltung": verfuegbar * 60 / 100,
        "licht": verfuegbar * 25 / 100,
        "labor": verfuegbar * 15 / 100,
    }
    for name, wert in soll.items():
        ist = lauf.variable(name)
        if isinstance(ist, str) or not ungefaehr(ist, wert):
            if name == "lebenserhaltung" and ungefaehr(ist, e * 60 / 100):
                return f"Bei {e} kW bekommt die Lebenserhaltung {ist}. Ziehe die Reserve ab, bevor du die Prozente berechnest."
            return f"Bei {e} kW ist {name} = {ist}. Erwartet wird {round(wert, 2)}."
    return None


def anzeige(fall, lauf):
    return {n: lauf.variablen.get(n) for n in ("energie", "reserve", "lebenserhaltung", "licht", "labor")}
