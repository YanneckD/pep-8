# Tests für „Wiederholung: Erster und letzter Funkspruch“
TEXTE = ["Kurs ok", "Ping", "Störung", "Funkstille", "Ruf an Zen", "Echo"]


def faelle(zufall):
    liste = [fall("beispiel", werte={"funksprueche": ["Ping", "Kurs ok", "Echo", "Störung"]}, titel="4 Funksprüche")]
    for _ in range(2):
        n = zufall.randint(2, 7)
        liste.append(fall("zufall", werte={"funksprueche": [zufall.choice(TEXTE) for _ in range(n)]}, titel=f"{n} Funksprüche"))
    liste.append(fall("rand", werte={"funksprueche": ["Ruf an Zen"]}, titel="Nur ein Funkspruch"))
    return liste


def pruefe(fall, lauf):
    f = fall.werte["funksprueche"]
    e = lauf.variable("erster")
    if e != f[0]:
        return f"Bei {f} ist erster = {e!r}. Erwartet wird {f[0]!r}. Python zählt ab 0."
    l = lauf.variable("letzter")
    if l != f[-1]:
        return f"Bei {f} ist letzter = {l!r}. Erwartet wird {f[-1]!r}."
    return None
