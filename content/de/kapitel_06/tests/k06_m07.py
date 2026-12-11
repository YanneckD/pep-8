# Tests für „Verschlüsselte Nachricht“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

WOERTER = ["wartung", "in", "modul", "drohne", "angriff", "um", "station", "kern", "signal", "kontakt", "sektor", "neun", "lager", "code"]
CODE = [("a", "4"), ("e", "3"), ("i", "1"), ("o", "0"), (" ", "_")]


def verschluesseln(klar):
    for alt, neu in CODE:
        klar = klar.replace(alt, neu)
    return klar


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("entschluesseln", "w4rtung_1n_m0dul_9"), titel="w4rtung_1n_m0dul_9")]
    for _ in range(3):
        klar = " ".join(zufall.choice(WOERTER) for _ in range(zufall.randint(2, 5)))
        geheim = verschluesseln(klar)
        liste.append(fall("zufall", aufruf=ruft("entschluesseln", geheim), titel=geheim))
    liste.append(fall("rand", aufruf=ruft("entschluesseln", ""), titel="Leere Nachricht"))
    liste.append(fall("rand", aufruf=ruft("entschluesseln", "psst"), titel="Nichts zu ersetzen"))
    return liste


def klartext(geheim):
    for alt, neu in CODE:
        geheim = geheim.replace(neu, alt)
    return geheim


def pruefe(fall, lauf):
    g = fall.argumente[0]
    s = klartext(g)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s)
    if r != s:
        if r == g and g != s:
            return f"entschluesseln({g!r}) gibt den Text unverändert zurück. Wird das Ergebnis von replace() gespeichert?"
        return f"entschluesseln({g!r}) gibt {r!r} zurück. Erwartet wird {s!r}."
    return None
