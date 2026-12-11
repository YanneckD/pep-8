# Tests für den Live-Einsatz „Spurensicherung“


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


def soll(p):
    namen = []
    for z in p:
        t = z.split(";")
        if "wartung" in t[2].lower() and t[1] not in namen:
            namen.append(t[1])
    return namen


def faelle(zufall):
    beispiel = ["03:10;W-12;Wartung gestartet", "03:11;ZEN;Status ok", "03:12;W-12;WARTUNG beendet"]
    liste = [fall("beispiel", aufruf=ruft("verdaechtige", beispiel), titel="Protokoll 1: 3 Zeilen")]
    for i in range(4):
        n = zufall.randint(5, 14)
        liste.append(fall("zufall", aufruf=ruft("verdaechtige", protokoll(zufall, n)), titel=f"Protokoll {i + 2}: {n} Zeilen"))
    liste.append(fall("rand", aufruf=ruft("verdaechtige", []), titel="Gelöschtes Protokoll"))
    liste.append(fall("rand", aufruf=ruft("verdaechtige", ["01:00;Wartungsdrohne W-3;Ping", "01:01;Radar;Signal schwach"]), titel="Falle: Wartung nur im Absender"))
    liste.append(fall("rand", aufruf=ruft("verdaechtige", ["02:00;Radar;wartung", "02:01;ZEN;Wartung", "02:02;Radar;Wartungsluke offen"]), titel="Mehrere Absender, einer doppelt"))
    return liste


def pruefe(fall, lauf):
    p = fall.argumente[0]
    s = soll(p)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s)
    if r != s:
        if isinstance(r, list) and len(r) != len(set(map(str, r))):
            return f"In der Liste {r} steht ein Absender mehrfach. Jeder Absender darf nur einmal vorkommen."
        if isinstance(r, list):
            falsch = [x for x in r if x not in s]
            if falsch:
                return f"{falsch[0]} steht in der Liste, obwohl in keinem Text von {falsch[0]} „wartung“ vorkommt. Nur der Text (teile[2]) zählt."
        return f"Für dieses Protokoll gibt verdaechtige() {r!r} zurück. Erwartet wird {s}."
    return None


def anzeige(fall, lauf):
    return {"protokoll": fall.argumente[0], "verdaechtige": lauf.rueckgabe}
