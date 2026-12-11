# Tests für „Groß oder klein?“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

WOERTER = ["syndikat", "Syndikat", "SYNDIKAT", "SynDikat"]
REST = ["Statusbericht", "Funk vom", "Kurs korrigiert:", "Nachricht an", "Energie stabil"]


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("verdaechtig", "Nachricht vom Syndikat"), titel="Nachricht vom Syndikat")]
    for _ in range(3):
        if zufall.random() < 0.7:
            zeile = f"{zufall.choice(REST)} {zufall.choice(WOERTER)} {zufall.choice(REST)}"
        else:
            zeile = f"{zufall.choice(REST)} {zufall.choice(REST)}"
        liste.append(fall("zufall", aufruf=ruft("verdaechtig", zeile), titel=zeile))
    liste.append(fall("rand", aufruf=ruft("verdaechtig", "ALARM: SYNDIKAT IM ANFLUG"), titel="Alles groß geschrieben"))
    liste.append(fall("rand", aufruf=ruft("verdaechtig", ""), titel="Leere Zeile"))
    liste.append(fall("rand", aufruf=ruft("verdaechtig", "Energie stabil"), titel="Harmlose Zeile"))
    return liste


def pruefe(fall, lauf):
    zeile = fall.argumente[0]
    soll = "syndikat" in zeile.lower()
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, soll)
    if r is not soll:
        return f"verdaechtig({zeile!r}) gibt {r!r} zurück. Erwartet wird {soll}."
    return None
