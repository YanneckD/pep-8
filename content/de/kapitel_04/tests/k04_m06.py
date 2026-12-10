# Tests für „Ist ein EMP dabei?“
ARTEN = ["Laser", "Rakete", "EMP"]


def faelle(zufall):
    liste = [fall("beispiel", werte={"angriffe": ["EMP", "Laser", "EMP"]}, titel="Zwei EMP")]
    for _ in range(2):
        n = zufall.randint(3, 8)
        liste.append(fall("zufall", werte={"angriffe": [zufall.choice(ARTEN) for _ in range(n)]}, titel=f"Zufällige Folge ({n})"))
    liste.append(fall("rand", werte={"angriffe": ["Laser", "Rakete"]}, titel="Kein EMP"))
    liste.append(fall("rand", werte={"angriffe": []}, titel="Leere Folge"))
    return liste


def pruefe(fall, lauf):
    a = fall.werte["angriffe"]
    dabei = lauf.variable("emp_dabei")
    anzahl = lauf.variable("anzahl_emp")
    if dabei is not ("EMP" in a):
        return f"Bei {a} ist emp_dabei = {dabei!r}. Erwartet wird {'EMP' in a}."
    if anzahl != a.count("EMP"):
        return f"Bei {a} ist anzahl_emp = {anzahl}. Erwartet wird {a.count('EMP')}."
    return None
