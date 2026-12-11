# Tests für „Robuster Sensorleser“
GESTOERT = ["x7", "", "abc", "3.5", "12a", "--", "NaN", "Störung", "4 2"]


def soll(texte):
    werte = []
    for t in texte:
        try:
            werte.append(int(t))
        except ValueError:
            pass
    return max(werte) if werte else None


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("hoechster_wert", ["12", "x7", "31", "-3"]), titel="12, x7, 31, -3")]
    for _ in range(2):
        n = zufall.randint(4, 9)
        t = [zufall.choice([str(zufall.randint(-50, 150)), zufall.choice(GESTOERT)]) for _ in range(n)]
        liste.append(fall("zufall", aufruf=ruft("hoechster_wert", t), titel=f"{n} gemischte Meldungen"))
    liste.append(fall("rand", aufruf=ruft("hoechster_wert", ["-3", "x", "-1"]), titel="Nur negative Werte"))
    liste.append(fall("rand", aufruf=ruft("hoechster_wert", []), titel="Keine Meldungen"))
    liste.append(fall("rand", aufruf=ruft("hoechster_wert", ["abc", ""]), titel="Nur Störungen"))
    return liste


def pruefe(fall, lauf):
    t = fall.argumente[0]
    s = soll(t)
    r = lauf.rueckgabe
    if r != s or type(r) is not type(s):
        if s is not None and s < 0 and r == 0:
            return f"Bei {t} gibt hoechster_wert() 0 zurück. 0 kommt in den Messungen aber gar nicht vor. Startet hoechster bei 0?"
        return f"hoechster_wert({t}) gibt {r!r} zurück. Erwartet wird {s!r}."
    return None
