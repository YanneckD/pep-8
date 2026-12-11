# Tests für Stufe 2 „Drohnenwellen“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def soll(w):
    return sum(d * 4 + (10 if d > 10 else 0) for d in w)


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("wellenenergie", [3, 12]), titel="Welle 1: 3 und 12 Drohnen")]
    for i in range(4):
        n = zufall.randint(2, 8)
        liste.append(fall("zufall", aufruf=ruft("wellenenergie", [zufall.randint(0, 20) for _ in range(n)]), titel=f"Angriff {i + 2}: {n} Wellen"))
    liste.append(fall("rand", aufruf=ruft("wellenenergie", []), titel="Täuschung: keine Welle"))
    liste.append(fall("rand", aufruf=ruft("wellenenergie", [10, 11]), titel="Genau 10 und 11 Drohnen"))
    liste.append(fall("rand", aufruf=ruft("wellenenergie", [0, 0, 25]), titel="Leere Wellen und eine große"))
    return liste


def pruefe(fall, lauf):
    w = fall.argumente[0]
    s = soll(w)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s)
    if r != s:
        if 10 in w and r == s + 10 * w.count(10):
            return f"wellenenergie({w}) gibt {r} zurück. Eine Welle mit genau 10 Drohnen bekommt keinen Zuschlag, nur mehr als 10."
        return f"wellenenergie({w}) gibt {r!r} zurück. Erwartet werden {s} kW."
    return None


def anzeige(fall, lauf):
    return {"wellen": fall.argumente[0], "energie": lauf.rueckgabe}
