# Tests für „Fehlender Parameter“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("energiebedarf", 3, 20), titel="3 Schilde zu je 20 kW")]
    for _ in range(2):
        s = zufall.randint(1, 9)
        k = zufall.choice([10, 12, 18, 20, 25, 30])
        liste.append(fall("zufall", aufruf=ruft("energiebedarf", s, k), titel=f"{s} Schilde zu je {k} kW"))
    liste.append(fall("rand", aufruf=ruft("energiebedarf", 0, 25), titel="Kein Schild"))
    return liste


def pruefe(fall, lauf):
    s, k = fall.argumente
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s * k)
    if r != s * k:
        if r == s * 15 and k != 15:
            return f"energiebedarf({s}, {k}) gibt {r} zurück, also {s} mal 15. Die Station übergibt aber {k} kW pro Schild. Verwende den Parameter kosten."
        return f"energiebedarf({s}, {k}) gibt {r!r} zurück. Erwartet wird {s * k}."
    return None
