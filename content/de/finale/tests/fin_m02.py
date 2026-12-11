# Tests für „Manipulierte Kernsperre“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

CODES = ["A1", "B7", "C3", "D9", "E5", "F2", "Z9", "X0"]


def soll(codes, gueltige):
    return len(codes) > 0 and all(c in gueltige for c in codes)


def faelle(zufall):
    gueltige = ["A1", "B7", "C3", "D9"]
    liste = [fall("beispiel", aufruf=ruft("zugang_erlaubt", ["A1", "Z9"], gueltige), titel="A1 richtig, Z9 falsch")]
    for _ in range(2):
        g = zufall.sample(CODES, 4)
        n = zufall.randint(1, 4)
        if zufall.random() < 0.5:
            c = [zufall.choice(g) for _ in range(n)]
        else:
            c = [zufall.choice(g) for _ in range(n - 1)] + [zufall.choice([x for x in CODES if x not in g])]
            zufall.shuffle(c)
        liste.append(fall("zufall", aufruf=ruft("zugang_erlaubt", c, g), titel=f"{len(c)} Code(s)"))
    liste.append(fall("rand", aufruf=ruft("zugang_erlaubt", ["A1", "B7", "C3"], gueltige), titel="Alle Codes richtig"))
    liste.append(fall("rand", aufruf=ruft("zugang_erlaubt", ["Z9", "A1"], gueltige), titel="Falscher Code zuerst"))
    liste.append(fall("rand", aufruf=ruft("zugang_erlaubt", [], gueltige), titel="Kein Code eingegeben"))
    return liste


def pruefe(fall, lauf):
    c, g = fall.argumente
    s = soll(c, g)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s)
    if r is not s:
        if not c:
            return f"Ohne eingegebenen Code gibt zugang_erlaubt() {r!r} zurück. Ohne Code gibt es keinen Zugang: Erwartet wird False."
        return f"Bei den Codes {c} gibt zugang_erlaubt() {r!r} zurück. Erwartet wird {s}. Werden wirklich alle Codes geprüft?"
    return None
