# Tests für Stufe 4 „Kernsensoren“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

SENSOREN = ["K1", "K2", "K3", "K4", "K5"]
GESTOERT = ["x", "", "9a", "heiß", "3.5", "--"]


def soll(meldungen):
    s = []
    for m in meldungen:
        t = m.split(";")
        try:
            w = int(t[1])
        except ValueError:
            continue
        if w > 90 and t[0] not in s:
            s.append(t[0])
    return s


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("ueberhitzt", ["K1;80", "K3;95", "K2;x", "K3;99"]), titel="Messung 1: 4 Meldungen")]
    for i in range(4):
        n = zufall.randint(4, 12)
        mm = []
        for _ in range(n):
            wert = str(zufall.randint(40, 120)) if zufall.random() < 0.75 else zufall.choice(GESTOERT)
            mm.append(f"{zufall.choice(SENSOREN)};{wert}")
        liste.append(fall("zufall", aufruf=ruft("ueberhitzt", mm), titel=f"Messung {i + 2}: {n} Meldungen"))
    liste.append(fall("rand", aufruf=ruft("ueberhitzt", []), titel="Sensoren schweigen"))
    liste.append(fall("rand", aufruf=ruft("ueberhitzt", ["K1;90", "K2;91"]), titel="Genau 90 und 91"))
    liste.append(fall("rand", aufruf=ruft("ueberhitzt", ["K4;x", "K4;", "K5;heiß"]), titel="Nur Störungen"))
    return liste


def pruefe(fall, lauf):
    mm = fall.argumente[0]
    s = soll(mm)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s)
    if r != s:
        if isinstance(r, list) and len(r) != len(set(map(str, r))):
            return f"In der Liste {r} steht ein Sensor mehrfach. Jeder Sensor darf nur einmal vorkommen."
        return f"Bei {mm} gibt ueberhitzt() {r!r} zurück. Erwartet wird {s}."
    return None


def anzeige(fall, lauf):
    return {"meldungen": fall.argumente[0], "ueberhitzt": lauf.rueckgabe}
