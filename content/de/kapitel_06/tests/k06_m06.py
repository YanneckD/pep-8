# Tests für „Wer sendete um 03:12?“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

ABSENDER = ["ZEN", "Kassiopeia", "Drohne-7", "Drohne-71", "W-12", "Radar", "Wartungsdrohne W-3"]
TEXTE = ["Statusbericht", "Kurs korrigiert", "Wartung gestartet", "Energie stabil", "WARTUNG beendet",
         "Sektor 4 frei", "Signal schwach", "Ping", "Wartungsluke offen", "Schild aktiv"]


def uhrzeit(zufall):
    return f"{zufall.randint(0, 5):02d}:{zufall.randint(0, 59):02d}"


def protokoll(zufall, n):
    return [f"{uhrzeit(zufall)};{zufall.choice(ABSENDER)};{zufall.choice(TEXTE)}" for _ in range(n)]


def soll(p, zeit):
    for z in p:
        t = z.split(";")
        if t[0] == zeit:
            return t[1]
    return "unbekannt"


def faelle(zufall):
    beispiel = ["03:10;ZEN;Statusbericht", "03:11;Radar;Signal schwach", "03:12;Drohne-7;Kurs korrigiert", "03:12;W-12;Ping"]
    liste = [fall("beispiel", aufruf=ruft("absender_um", beispiel, "03:12"), titel="Protokoll mit 4 Zeilen, 03:12")]
    n = zufall.randint(5, 9)
    p = protokoll(zufall, n)
    liste.append(fall("zufall", aufruf=ruft("absender_um", p, zufall.choice(p).split(";")[0]), titel=f"{n} Zeilen, Uhrzeit vorhanden"))
    liste.append(fall("rand", aufruf=ruft("absender_um", ["01:00;ZEN;Ping", "02:00;Radar;Ping"], "03:12"), titel="Uhrzeit nicht im Protokoll"))
    liste.append(fall("rand", aufruf=ruft("absender_um", [], "03:12"), titel="Leeres Protokoll"))
    return liste


def pruefe(fall, lauf):
    p, zeit = fall.argumente
    s = soll(p, zeit)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s)
    if r != s:
        if s != "unbekannt" and r == "unbekannt":
            return f"Um {zeit} hat {s} gesendet, die Funktion gibt aber \"unbekannt\" zurück. Wird jede Zeile richtig zerlegt? Und läuft return \"unbekannt\" erst nach der Schleife?"
        return f"absender_um(..., {zeit!r}) gibt {r!r} zurück. Erwartet wird {s!r}."
    return None
