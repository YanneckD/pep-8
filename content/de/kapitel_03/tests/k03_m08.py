# Tests für „Energie über Zeit“


def faelle(zufall):
    liste = [fall("beispiel", werte={"energie": 100, "verbrauch": 30}, titel="100 kW, 30 kW pro Runde")]
    for _ in range(2):
        v = zufall.randint(5, 40)
        e = zufall.randint(v, 300)
        liste.append(fall("zufall", werte={"energie": e, "verbrauch": v}, titel=f"{e} kW, {v} kW pro Runde"))
    liste.append(fall("rand", werte={"energie": 90, "verbrauch": 30}, titel="Geht genau auf: 90 kW"))
    liste.append(fall("rand", werte={"energie": 29, "verbrauch": 30}, titel="Reicht nicht einmal: 29 kW"))
    liste.append(fall("rand", werte={"energie": 0, "verbrauch": 15}, titel="Leerer Speicher"))
    return liste


def pruefe(fall, lauf):
    e, v = fall.werte["energie"], fall.werte["verbrauch"]
    soll = e // v
    if "while" not in lauf.code:
        return "Nutze für diese Aufgabe eine while-Schleife."
    ist = lauf.variable("runden")
    if ist != soll:
        if ist in (soll + 1, soll - 1):
            return f"Bei {e} kW und {v} kW pro Runde ist runden = {ist}, erwartet wird {soll}. Prüfe die Abbruchbedingung am Grenzfall."
        return f"Bei {e} kW und {v} kW pro Runde ist runden = {ist}. Erwartet wird {soll}."
    if not any(str(soll) in z for z in lauf.zeilen):
        return "runden stimmt, wird aber nicht angezeigt. Gib es mit print aus."
    return None
