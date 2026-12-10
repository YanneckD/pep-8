# Tests für „Sortieranlage“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("schwere_pakete", [80, 120, 101, 100]), titel="80, 120, 101, 100 kg")]
    n = zufall.randint(4, 8)
    liste.append(fall("zufall", aufruf=ruft("schwere_pakete", [zufall.randint(20, 200) for _ in range(n)]), titel=f"{n} zufällige Pakete"))
    liste.append(fall("rand", aufruf=ruft("schwere_pakete", []), titel="Keine Pakete"))
    liste.append(fall("rand", aufruf=ruft("schwere_pakete", [60, 100]), titel="Nur leichte Pakete"))
    return liste


def pruefe(fall, lauf):
    g = fall.argumente[0]
    soll = [x for x in g if x > 100]
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, soll)
    if r != soll:
        if isinstance(r, list) and len(r) < len(soll):
            return f"schwere_pakete({g}) gibt {r} zurück. Es fehlen Pakete. Kommt return vielleicht schon in der Schleife?"
        return f"schwere_pakete({g}) gibt {r!r} zurück. Erwartet wird {soll}."
    return None
