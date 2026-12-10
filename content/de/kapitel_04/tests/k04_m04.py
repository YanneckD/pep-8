# Tests für „Falscher Index“
ARTEN = ["Laser", "Rakete", "EMP"]


def faelle(zufall):
    liste = [fall("beispiel", werte={"angriffe": ["Laser", "Laser", "Rakete", "EMP"]}, titel="Folge mit 4 Angriffen")]
    for _ in range(2):
        n = zufall.randint(2, 8)
        liste.append(fall("zufall", werte={"angriffe": [zufall.choice(ARTEN) for _ in range(n)]}, titel=f"Folge mit {n} Angriffen"))
    liste.append(fall("rand", werte={"angriffe": ["Rakete"]}, titel="Nur ein Angriff"))
    return liste


def pruefe(fall, lauf):
    a = fall.werte["angriffe"]
    ist = lauf.variable("letzter")
    if ist != a[-1]:
        return f"Bei {a} ist letzter = {ist!r}. Erwartet wird {a[-1]!r}."
    return None
