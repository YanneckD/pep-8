# Tests für „def abwehr(angriffe)“
ARTEN = ["Laser", "Rakete", "EMP", "Ionen", "Plasma"]
PLAN = {"Laser": "Spiegel", "Rakete": "Abfangen", "EMP": "Abschirmen"}


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("abwehr", ["Laser", "EMP", "Ionen"]), titel="Laser, EMP, Ionen")]
    for _ in range(2):
        n = zufall.randint(3, 7)
        liste.append(fall("zufall", aufruf=ruft("abwehr", [zufall.choice(ARTEN) for _ in range(n)]), titel=f"Zufällige Folge ({n})"))
    liste.append(fall("rand", aufruf=ruft("abwehr", []), titel="Keine Angriffe"))
    liste.append(fall("rand", aufruf=ruft("abwehr", ["Plasma"]), titel="Ein unbekannter Angriff"))
    return liste


def pruefe(fall, lauf):
    a = fall.argumente[0]
    soll = [PLAN.get(x, "Schild") for x in a]
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, soll)
    if not isinstance(r, list):
        return f"abwehr({a}) gibt {r!r} zurück. Die Abwehr erwartet eine Liste."
    if r != soll:
        if len(r) != len(a):
            return f"abwehr({a}) gibt {len(r)} Gegenmaßnahmen zurück. Für {len(a)} Angriffe gehört je eine hinein: {soll}."
        return f"abwehr({a}) gibt {r} zurück. Erwartet wird {soll}."
    return None
