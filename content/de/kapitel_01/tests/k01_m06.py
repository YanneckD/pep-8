# Tests für „Energie von zwei Shuttles“
# Die Funkwerte (Eingaben) sind zufällig, damit nur eine allgemeine Lösung besteht.

NAME = "{{gesamt}}"


def faelle(zufall):
    liste = [fall("beispiel", eingaben=["30", "45"], titel="Shuttles Alpha und Beta")]
    for i in range(3):
        a = zufall.randint(5, 95)
        b = zufall.randint(5, 95)
        liste.append(fall("zufall", eingaben=[str(a), str(b)], titel=f"Funkwerte {a} und {b}"))
    liste.append(fall("rand", eingaben=["0", "0"], titel="Beide Akkus leer"))
    return liste


def pruefe(fall, lauf):
    a, b = (int(x) for x in fall.eingaben)
    if len(lauf.eingaben_gelesen) < 2:
        return "Dein Programm liest nur einen Funkwert. Lies auch Shuttle B mit input() ein."
    wert = lauf.variable(NAME)
    if isinstance(wert, str):
        return f"{NAME} ist der Text „{wert}“. Wandle die Eingaben mit int() in Zahlen um."
    if wert != a + b:
        return f"Bei den Funkwerten {a} und {b} ist {NAME} = {wert}. Erwartet wird {a + b}."
    if not any(str(a + b) in z for z in lauf.zeilen):
        return f"{NAME} stimmt, wird aber nicht angezeigt. Gib es mit print aus."
    return None
