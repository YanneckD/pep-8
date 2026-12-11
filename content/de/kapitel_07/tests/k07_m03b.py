# Tests für „Wiederholung: Kommazahlen-Sensor“
GESTOERT = ["x7", "", "abc", "1,5", "12a", "--", "Störung", "4 2"]


def soll(text):
    try:
        return float(text)
    except ValueError:
        return None


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("druck", "abc"), titel="Gestörte Meldung abc")]
    liste.append(fall("zufall", aufruf=ruft("druck", str(round(zufall.uniform(0.5, 9.5), 1))), titel="Gültige Meldung"))
    g = zufall.choice(GESTOERT)
    liste.append(fall("zufall", aufruf=ruft("druck", g), titel=f"Gestörte Meldung {g!r}"))
    liste.append(fall("rand", aufruf=ruft("druck", "1,5"), titel="Komma statt Punkt"))
    liste.append(fall("rand", aufruf=ruft("druck", "3"), titel="Ganze Zahl"))
    return liste


def pruefe(fall, lauf):
    t = fall.argumente[0]
    s = soll(t)
    r = lauf.rueckgabe
    if s is None and r is not None:
        return f"druck({t!r}) gibt {r!r} zurück. Für eine gestörte Meldung erwartet die Station None."
    if s is not None and (isinstance(r, (str, bool)) or r is None or not ungefaehr(r, s)):
        return f"druck({t!r}) gibt {r!r} zurück. Erwartet wird {s}."
    return None
