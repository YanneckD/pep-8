# Tests für „Gültige Werte sammeln“
GESTOERT = ["x7", "", "abc", "3.5", "12a", "--", "NaN", "Störung", "4 2"]


def soll(texte):
    werte = []
    for t in texte:
        try:
            werte.append(int(t))
        except ValueError:
            pass
    return werte


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("gueltige_werte", ["12", "x7", "-3", ""]), titel="12, x7, -3 und leer")]
    n = zufall.randint(4, 8)
    t = [zufall.choice([str(zufall.randint(-50, 150)), zufall.choice(GESTOERT)]) for _ in range(n)]
    liste.append(fall("zufall", aufruf=ruft("gueltige_werte", t), titel=f"{n} gemischte Meldungen"))
    liste.append(fall("rand", aufruf=ruft("gueltige_werte", []), titel="Keine Meldungen"))
    liste.append(fall("rand", aufruf=ruft("gueltige_werte", ["abc", "?"]), titel="Nur Störungen"))
    return liste


def pruefe(fall, lauf):
    t = fall.argumente[0]
    s = soll(t)
    r = lauf.rueckgabe
    if r is None:
        return f"gueltige_werte({t}) gibt None zurück. Fehlt return werte, oder steht es an der falschen Stelle?"
    if r != s or any(isinstance(x, str) for x in r):
        return f"gueltige_werte({t}) gibt {r!r} zurück. Erwartet wird {s}."
    return None
