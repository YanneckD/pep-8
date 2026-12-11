# Tests für „Wiederholung: Kühlung ohne Wirkung“

def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def soll(t):
    return (t - 20) * 3


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("kuehlleistung", 50), titel="50 °C")]
    for _ in range(2):
        t = zufall.randint(21, 140)
        liste.append(fall("zufall", aufruf=ruft("kuehlleistung", t), titel=f"{t} °C"))
    liste.append(fall("rand", aufruf=ruft("kuehlleistung", 20), titel="Genau 20 °C: keine Kühlung nötig"))
    return liste


def pruefe(fall, lauf):
    t = fall.argumente[0]
    if lauf.rueckgabe is None:
        return ohne_rueckgabe(fall, lauf, soll(t))
    if lauf.rueckgabe != soll(t):
        return f"kuehlleistung({t}) gibt {lauf.rueckgabe!r} zurück. Erwartet wird {soll(t)}."
    return None
