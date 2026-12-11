# Tests für Stufe 1 „Radar“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def soll(k, s, v):
    if s < 20:
        return "Rauschen"
    if k == 4711 or (k >= 5000 and v <= 120):
        return "Freund"
    return "Feind"


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("einstufen", 4711, 80, 90), titel="Objekt 1: Kennung 4711")]
    muster = [
        (lambda: zufall.randint(5000, 9999), lambda: zufall.randint(20, 100), lambda: zufall.randint(10, 120)),
        (lambda: zufall.randint(5000, 9999), lambda: zufall.randint(20, 100), lambda: zufall.randint(121, 300)),
        (lambda: zufall.randint(100, 4999), lambda: zufall.randint(20, 100), lambda: zufall.randint(10, 300)),
        (lambda: zufall.randint(100, 9999), lambda: zufall.randint(0, 19), lambda: zufall.randint(10, 300)),
    ]
    for i, (fk, fs, fv) in enumerate(muster):
        k, s, v = fk(), fs(), fv()
        liste.append(fall("zufall", aufruf=ruft("einstufen", k, s, v), titel=f"Objekt {i + 2}: Kennung {k}"))
    liste.append(fall("rand", aufruf=ruft("einstufen", 4711, 19, 50), titel="4711, aber Signal 19"))
    liste.append(fall("rand", aufruf=ruft("einstufen", 5000, 20, 120), titel="Alles genau auf der Grenze"))
    liste.append(fall("rand", aufruf=ruft("einstufen", 4999, 60, 50), titel="Kennung 4999"))
    liste.append(fall("rand", aufruf=ruft("einstufen", 5000, 60, 121), titel="Knapp zu schnell: 121"))
    return liste


def pruefe(fall, lauf):
    k, s, v = fall.argumente
    erwartet = soll(k, s, v)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, erwartet)
    if r != erwartet:
        return f"einstufen({k}, {s}, {v}) gibt {r!r} zurück. Erwartet wird {erwartet!r}."
    return None


def anzeige(fall, lauf):
    k, s, v = fall.argumente
    return {"kennung": k, "signal": s, "geschwindigkeit": v, "einstufung": lauf.rueckgabe}
