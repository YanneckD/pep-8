# Tests für „Absturz abfangen“
GESTOERT = ["x7", "", "abc", "3.5", "12a", "--", "NaN", "Störung", "4 2"]


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("messwert", "x7"), titel="Gestörte Meldung x7")]
    liste.append(fall("zufall", aufruf=ruft("messwert", str(zufall.randint(-40, 140))), titel="Gültige Meldung"))
    g = zufall.choice(GESTOERT)
    liste.append(fall("zufall", aufruf=ruft("messwert", g), titel=f"Gestörte Meldung {g!r}"))
    liste.append(fall("rand", aufruf=ruft("messwert", ""), titel="Leere Meldung"))
    liste.append(fall("rand", aufruf=ruft("messwert", " 7 "), titel="Zahl mit Leerzeichen"))
    liste.append(fall("rand", aufruf=ruft("messwert", "-4"), titel="Negative Zahl"))
    return liste


def soll(text):
    try:
        return int(text)
    except ValueError:
        return None


def pruefe(fall, lauf):
    t = fall.argumente[0]
    s = soll(t)
    r = lauf.rueckgabe
    if s is None and r is not None:
        return f"messwert({t!r}) gibt {r!r} zurück. Für eine gestörte Meldung erwartet die Station None."
    if s is not None and r != s:
        if r is None:
            return f"messwert({t!r}) gibt None zurück. {t!r} ist aber eine gültige Zahl: Erwartet wird {s}."
        return f"messwert({t!r}) gibt {r!r} zurück. Erwartet wird {s}."
    if s is not None and isinstance(r, str):
        return f"messwert({t!r}) gibt den Text {r!r} zurück. Die Station erwartet eine Zahl."
    return None
