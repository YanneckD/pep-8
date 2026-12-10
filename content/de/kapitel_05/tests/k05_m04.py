# Tests für „Schild ohne Wirkung“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def soll(b):
    return b * 2 + 10


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("schildstaerke", 20), titel="Bedrohung 20")]
    for _ in range(2):
        b = zufall.randint(1, 90)
        liste.append(fall("zufall", aufruf=ruft("schildstaerke", b), titel=f"Bedrohung {b}"))
    liste.append(fall("rand", aufruf=ruft("schildstaerke", 0), titel="Keine Bedrohung"))
    return liste


def pruefe(fall, lauf):
    b = fall.argumente[0]
    if lauf.rueckgabe is None:
        return ohne_rueckgabe(fall, lauf, soll(b))
    if lauf.rueckgabe != soll(b):
        return f"schildstaerke({b}) gibt {lauf.rueckgabe!r} zurück. Erwartet wird {soll(b)}."
    return None
