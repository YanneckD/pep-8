# Tests für „Mittelwert ohne Daten“


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("mittelwert", [18, 21, 24]), titel="18, 21, 24")]
    for _ in range(2):
        n = zufall.randint(2, 8)
        liste.append(fall("zufall", aufruf=ruft("mittelwert", [zufall.randint(-20, 40) for _ in range(n)]), titel=f"{n} Temperaturen"))
    liste.append(fall("rand", aufruf=ruft("mittelwert", []), titel="Sensor ausgefallen: leere Liste"))
    liste.append(fall("rand", aufruf=ruft("mittelwert", [-5]), titel="Ein einzelner Wert"))
    return liste


def pruefe(fall, lauf):
    w = fall.argumente[0]
    r = lauf.rueckgabe
    if not w:
        if r is not None:
            return f"Bei einer leeren Liste gibt mittelwert() {r!r} zurück. Erwartet wird None."
        return None
    s = sum(w) / len(w)
    if r is None or isinstance(r, str) or not ungefaehr(r, s):
        return f"mittelwert({w}) gibt {r!r} zurück. Erwartet wird {round(s, 2)}."
    return None
