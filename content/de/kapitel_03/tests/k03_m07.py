# Tests für „Schildaufbau“


def faelle(zufall):
    liste = [fall("beispiel", eingaben=["3", "30", "70", "50"], titel="3 Wellen: 30, 70, 50")]
    n = zufall.randint(3, 6)
    werte = [str(zufall.randint(10, 90)) for _ in range(n)]
    liste.append(fall("zufall", eingaben=[str(n)] + werte, titel=f"{n} zufällige Wellen"))
    liste.append(fall("rand", eingaben=["0"], titel="Keine Welle"))
    liste.append(fall("rand", eingaben=["2", "50", "51"], titel="Grenzfall 50 und 51"))
    return liste


def pruefe(fall, lauf):
    n = int(fall.eingaben[0])
    staerken = [int(x) for x in fall.eingaben[1:n + 1]]
    soll = sum(1 for s in staerken if s <= 50)
    ist = lauf.variable("abgewehrt")
    if ist != soll:
        return f"Bei den Stärken {staerken} ist abgewehrt = {ist}. Erwartet wird {soll}."
    if not any(z.startswith("Abgewehrt:") for z in lauf.zeilen):
        return "Das Ergebnis wird nicht angezeigt. Die print-Zeile gehört nach der Schleife ganz nach links."
    return None
