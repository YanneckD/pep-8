# Tests für „Wiederholung: Wartung, WARTUNG, wartung“

def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

ANFANG = ["wartung", "Wartung", "WARTUNG", "WarTung"]
REST = ["Modul 9", "Filter getauscht", "Luke geprüft", "03:12", "Kühlung"]


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("von_wartung", "Wartung: Modul 9 geprüft"), titel="Wartung: Modul 9 geprüft")]
    for _ in range(3):
        if zufall.random() < 0.7:
            zeile = f"{zufall.choice(ANFANG)} {zufall.choice(REST)}"
        else:
            zeile = f"{zufall.choice(REST)} {zufall.choice(ANFANG)}"
        liste.append(fall("zufall", aufruf=ruft("von_wartung", zeile), titel=zeile))
    liste.append(fall("rand", aufruf=ruft("von_wartung", "WARTUNG LÄUFT"), titel="Alles groß geschrieben"))
    liste.append(fall("rand", aufruf=ruft("von_wartung", ""), titel="Leere Zeile"))
    liste.append(fall("rand", aufruf=ruft("von_wartung", "Keine Wartung heute"), titel="Wartung nicht am Anfang"))
    return liste


def pruefe(fall, lauf):
    zeile = fall.argumente[0]
    soll = zeile.lower().startswith("wartung")
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, soll)
    if r is not soll:
        return f"von_wartung({zeile!r}) gibt {r!r} zurück. Erwartet wird {soll}."
    return None
