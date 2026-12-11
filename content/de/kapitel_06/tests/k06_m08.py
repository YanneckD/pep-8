# Tests für „Frachtbilanz“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

WAREN = ["Wasser", "Akku", "Sauerstoff", "Wasserfilter", "Medizin"]


def schreibweise(zufall, ware):
    w = zufall.choice([ware, ware.lower(), ware.upper()])
    return zufall.choice(["", " "]) + w + zufall.choice(["", " "])


def soll(liste, ware):
    return sum(int(e.split(";")[1]) for e in liste if e.split(";")[0].strip().lower() == ware.lower())


def faelle(zufall):
    beispiel = ["Wasser;12", "Akku; 3", "wasser ;5", "Wasserfilter;2"]
    liste = [fall("beispiel", aufruf=ruft("menge_von", beispiel, "Wasser"), titel="Wasser in 4 Einträgen")]
    for _ in range(2):
        n = zufall.randint(4, 9)
        f = [f"{schreibweise(zufall, zufall.choice(WAREN))};{zufall.choice(['', ' '])}{zufall.randint(1, 40)}" for _ in range(n)]
        w = zufall.choice(WAREN)
        liste.append(fall("zufall", aufruf=ruft("menge_von", f, w), titel=f"{n} Einträge, Ware {w}"))
    liste.append(fall("rand", aufruf=ruft("menge_von", [], "Akku"), titel="Leere Frachtliste"))
    liste.append(fall("rand", aufruf=ruft("menge_von", ["Akku;4", "Medizin;1"], "Sauerstoff"), titel="Ware fehlt"))
    liste.append(fall("rand", aufruf=ruft("menge_von", ["MEDIZIN;7", " medizin;3"], "medizin"), titel="Gesuchte Ware klein geschrieben"))
    return liste


def pruefe(fall, lauf):
    f, w = fall.argumente
    s = soll(f, w)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s)
    if isinstance(r, str):
        return f"menge_von(..., {w!r}) gibt den Text {r!r} zurück. Die Station erwartet eine Zahl. Wandle die Mengen mit int() um."
    if r != s:
        return f"Bei {f} gibt menge_von(..., {w!r}) {r!r} zurück. Erwartet wird {s}."
    return None
