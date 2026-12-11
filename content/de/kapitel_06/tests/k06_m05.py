# Tests für „Funkprotokoll filtern“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

NAMEN = ["ZEN", "Kassiopeia", "Drohne-7", "Drohne-71", "Radar"]
TEXTE = ["Kurs korrigiert", "Drohne-7 im Anflug", "Status ok", "Signal schwach", "Ruf an ZEN", "Ping"]


def faelle(zufall):
    beispiel = ["Drohne-7: Kurs korrigiert", "ZEN: Drohne-7 im Anflug", "Drohne-71: Ping", "Drohne-7: Ping"]
    liste = [fall("beispiel", aufruf=ruft("funksprueche_von", beispiel, "Drohne-7"), titel="Funkprotokoll mit 4 Zeilen, Absender Drohne-7")]
    for _ in range(2):
        n = zufall.randint(4, 9)
        p = [f"{zufall.choice(NAMEN)}: {zufall.choice(TEXTE)}" for _ in range(n)]
        a = zufall.choice(NAMEN)
        liste.append(fall("zufall", aufruf=ruft("funksprueche_von", p, a), titel=f"{n} Zeilen, Absender {a}"))
    liste.append(fall("rand", aufruf=ruft("funksprueche_von", [], "ZEN"), titel="Leeres Protokoll"))
    liste.append(fall("rand", aufruf=ruft("funksprueche_von", ["Radar: Ruf an ZEN", "Radar: Ping"], "ZEN"), titel="Absender schweigt"))
    return liste


def pruefe(fall, lauf):
    p, a = fall.argumente
    soll = [z for z in p if z.startswith(a + ":")]
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, soll)
    if r != soll:
        if isinstance(r, list):
            zu_viel = [z for z in r if z not in soll]
            if zu_viel:
                return f"Für {a} gibt die Funktion auch {zu_viel[0]!r} zurück. Diese Zeile stammt nicht von {a}."
        return f"funksprueche_von({p}, {a!r}) gibt {r!r} zurück. Erwartet wird {soll}."
    return None
