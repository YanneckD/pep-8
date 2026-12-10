# Tests für „Werkzeug erweitern“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def soll(d, s):
    return d * 8 + (25 if s else 0)


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("abwehr_energie", 4, True), titel="4 Drohnen, Schild an")]
    for schild in (True, False):
        d = zufall.randint(1, 20)
        liste.append(fall("zufall", aufruf=ruft("abwehr_energie", d, schild), titel=f"{d} Drohnen, Schild {'an' if schild else 'aus'}"))
    liste.append(fall("rand", aufruf=ruft("abwehr_energie", 0, False), titel="Keine Drohnen, Schild aus"))
    liste.append(fall("rand", aufruf=ruft("abwehr_energie", 0, True), titel="Keine Drohnen, Schild an"))
    return liste


def pruefe(fall, lauf):
    d, s = fall.argumente
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, soll(d, s))
    if r != soll(d, s):
        if s and r == d * 8:
            return f"abwehr_energie({d}, True) gibt {r} zurück. Der Schild läuft, also kommen noch 25 kW dazu."
        if not s and r == d * 8 + 25:
            return f"abwehr_energie({d}, False) gibt {r} zurück. Der Schild läuft nicht, also kommen keine 25 kW dazu."
        return f"abwehr_energie({d}, {s}) gibt {r!r} zurück. Erwartet wird {soll(d, s)}."
    return None
