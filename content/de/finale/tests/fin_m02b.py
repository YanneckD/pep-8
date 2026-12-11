# Tests für „Wiederholung: Störungsmelder“

def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

RUHIG = ["ok", "bereit", "Funk klar", "stabil"]


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("stoerung_gefunden", ["ok", "Störung", "bereit"]), titel="Störung an zweiter Stelle")]
    for _ in range(2):
        n = zufall.randint(2, 6)
        m = [zufall.choice(RUHIG) for _ in range(n)]
        if zufall.random() < 0.6:
            m[zufall.randint(1, n - 1)] = "Störung"
        liste.append(fall("zufall", aufruf=ruft("stoerung_gefunden", m), titel=f"{n} Meldungen"))
    liste.append(fall("rand", aufruf=ruft("stoerung_gefunden", ["ok", "bereit", "Störung"]), titel="Störung ganz am Ende"))
    liste.append(fall("rand", aufruf=ruft("stoerung_gefunden", []), titel="Keine Meldungen"))
    liste.append(fall("rand", aufruf=ruft("stoerung_gefunden", ["Störung"]), titel="Nur eine Störung"))
    return liste


def pruefe(fall, lauf):
    m = fall.argumente[0]
    s = "Störung" in m
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s)
    if r is not s:
        return f"Bei {m} gibt stoerung_gefunden() {r!r} zurück. Erwartet wird {s}. Werden wirklich alle Meldungen angeschaut?"
    return None
