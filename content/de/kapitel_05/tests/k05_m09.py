# Tests für den Live-Einsatz „Werkzeugtest“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"


def soll(staerken, vorrat):
    gehalten = 0
    for s in staerken:
        if s > vorrat:
            break
        vorrat -= s
        gehalten += 1
    return gehalten


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("schildplan", [30, 20, 40, 10], 60), titel="Welle 1: 4 Angriffe, 60 kW")]
    for i in range(4):
        n = zufall.randint(3, 10)
        st = [zufall.randint(5, 50) for _ in range(n)]
        v = zufall.randint(0, 220)
        liste.append(fall("zufall", aufruf=ruft("schildplan", st, v), titel=f"Welle {i + 2}: {n} Angriffe, {v} kW"))
    liste.append(fall("rand", aufruf=ruft("schildplan", [], 50), titel="Täuschung: keine Angriffe"))
    liste.append(fall("rand", aufruf=ruft("schildplan", [10, 20], 0), titel="Schild ohne Energie"))
    liste.append(fall("rand", aufruf=ruft("schildplan", [25, 25, 10, 5], 50), titel="Vorrat reicht genau"))
    liste.append(fall("rand", aufruf=ruft("schildplan", [5] * 12, 100), titel="12 schwache Angriffe"))
    return liste


def pruefe(fall, lauf):
    st, v = fall.argumente
    erwartet = soll(st, v)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, erwartet)
    if r != erwartet:
        return f"schildplan({st}, {v}) gibt {r!r} zurück. Der Schild hält {erwartet} Angriff(e)."
    return None


def anzeige(fall, lauf):
    st, v = fall.argumente
    return {"staerken": st, "vorrat": v, "gehalten": lauf.rueckgabe}
