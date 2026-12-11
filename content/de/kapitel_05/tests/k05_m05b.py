# Tests für „Wiederholung: Flugzeit“

def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("flugzeit", 60, 4), titel="60 kWh, 4 kWh pro Minute")]
    for _ in range(2):
        v = zufall.choice([3, 4, 5, 6, 8])
        a = v * zufall.randint(5, 30)
        liste.append(fall("zufall", aufruf=ruft("flugzeit", a, v), titel=f"{a} kWh, {v} kWh pro Minute"))
    liste.append(fall("rand", aufruf=ruft("flugzeit", 0, 5), titel="Leerer Akku"))
    return liste


def pruefe(fall, lauf):
    a, v = fall.argumente
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, a / v)
    if isinstance(r, str) or not ungefaehr(r, a / v):
        if ungefaehr(r, a / 2) and v != 2:
            return f"flugzeit({a}, {v}) gibt {r} zurück, also {a} geteilt durch 2. Die Station übergibt aber {v} kWh pro Minute. Verwende den Parameter verbrauch."
        return f"flugzeit({a}, {v}) gibt {r!r} zurück. Erwartet wird {a / v}."
    return None
