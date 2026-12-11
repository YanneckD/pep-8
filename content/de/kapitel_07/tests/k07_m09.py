# Tests für den Live-Einsatz „Störsignal“
GESTOERT = ["x7", "", "abc", "3.5", "12a", "--", "NaN", "Störung", "4 2"]


def gueltig(texte):
    werte = []
    for t in texte:
        try:
            w = int(t)
        except ValueError:
            continue
        if -50 <= w <= 150:
            werte.append(w)
    return werte


def soll(texte):
    w = gueltig(texte)
    return sum(w) / len(w) if w else None


def reihe(zufall, n):
    r = []
    for _ in range(n):
        x = zufall.random()
        if x < 0.6:
            r.append(str(zufall.randint(-50, 150)))
        elif x < 0.8:
            r.append(zufall.choice(GESTOERT))
        else:
            r.append(str(zufall.choice([-51, 151, 9999, -273, 1000000])))
    return r


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("temperatur", ["20", "x", "9999", "24"]), titel="Messreihe 1: 4 Meldungen")]
    for i in range(4):
        n = zufall.randint(4, 12)
        liste.append(fall("zufall", aufruf=ruft("temperatur", reihe(zufall, n)), titel=f"Messreihe {i + 2}: {n} Meldungen"))
    liste.append(fall("rand", aufruf=ruft("temperatur", []), titel="Sensor ausgefallen"))
    liste.append(fall("rand", aufruf=ruft("temperatur", ["abc", "151", "-51"]), titel="Nur Störungen"))
    liste.append(fall("rand", aufruf=ruft("temperatur", ["-50", "150"]), titel="Genau auf den Grenzen"))
    return liste


def pruefe(fall, lauf):
    t = fall.argumente[0]
    s = soll(t)
    r = lauf.rueckgabe
    if s is None:
        if r is not None:
            return f"In {t} gibt es keinen gültigen Wert. Erwartet wird None, temperatur() gibt aber {r!r} zurück."
        return None
    if r is None or isinstance(r, (str, bool)) or not ungefaehr(r, s):
        gueltige = gueltig(t)
        zeige = round(r, 2) if isinstance(r, float) else repr(r)
        return f"temperatur({t}) gibt {zeige} zurück. Gültig sind {gueltige}, der Mittelwert ist {round(s, 2)}."
    return None


def anzeige(fall, lauf):
    return {"messungen": fall.argumente[0], "temperatur": lauf.rueckgabe}
