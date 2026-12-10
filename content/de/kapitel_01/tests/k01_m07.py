# Tests für „Drittes Modul anschließen“


def faelle(zufall):
    liste = [fall("beispiel", werte={"energie": 120}, titel="Reaktor bei 120 kW")]
    for _ in range(3):
        e = zufall.randint(90, 160)
        liste.append(fall("zufall", werte={"energie": e}, titel=f"Reaktor bei {e} kW"))
    liste.append(fall("rand", werte={"energie": 85}, titel="Gerade genug Energie"))
    return liste


def pruefe(fall, lauf):
    e = fall.werte["energie"]
    if not lauf.hat_variable("labor"):
        return "Es gibt noch keine Variable labor. Lege sie mit labor = 10 an."
    if lauf.variable("labor") != 10:
        return f"labor hat den Wert {lauf.variable('labor')}. Das Labor braucht genau 10 kW."
    rest = lauf.variable("rest")
    soll = e - 60 - 15 - 10
    if rest == e - 60 - 15:
        return f"Bei {e} kW ist rest = {rest}. Das Labor wird noch nicht abgezogen."
    if rest != soll:
        return f"Bei {e} kW ist rest = {rest}. Erwartet wird {soll}."
    return None


def anzeige(fall, lauf):
    return {n: lauf.variablen.get(n) for n in ("energie", "lebenserhaltung", "licht", "labor", "rest")}
