# Tests für „Vorausplanen“
ARTEN = ["Laser", "Rakete", "EMP"]


def doppelt(a):
    return sum(1 for i in range(1, len(a)) if a[i] == a[i - 1])


def faelle(zufall):
    liste = [fall("beispiel", werte={"angriffe": ["Laser", "Laser", "EMP", "EMP", "EMP"]}, titel="Beispiel aus dem Auftrag")]
    for _ in range(2):
        n = zufall.randint(4, 9)
        liste.append(fall("zufall", werte={"angriffe": [zufall.choice(ARTEN) for _ in range(n)]}, titel=f"Zufällige Folge ({n})"))
    liste.append(fall("rand", werte={"angriffe": ["Rakete", "Laser"]}, titel="Kürzer als drei"))
    liste.append(fall("rand", werte={"angriffe": []}, titel="Leere Folge"))
    liste.append(fall("rand", werte={"angriffe": ["EMP", "Laser", "EMP"]}, titel="Gleich, aber nicht benachbart"))
    return liste


def pruefe(fall, lauf):
    a = fall.werte["angriffe"]
    e = lauf.variable("erste_drei")
    if e != a[:3]:
        return f"Bei {a} ist erste_drei = {e!r}. Erwartet wird {a[:3]}."
    d = lauf.variable("doppelt")
    if d != doppelt(a):
        return f"Bei {a} ist doppelt = {d}. Erwartet wird {doppelt(a)}. Verglichen wird nur mit dem direkt davor."
    return None
