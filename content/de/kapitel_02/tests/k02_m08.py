# Tests für „Schildsteuerung“ (drei Stufen: voll, halb, aus)


def faelle(zufall):
    liste = [fall("beispiel", werte={"alarm": False, "bedrohung": 80, "energie": 50}, titel="Hohe Bedrohung, viel Energie")]
    liste.append(fall("zufall", werte={"alarm": False, "bedrohung": zufall.randint(51, 100), "energie": zufall.randint(20, 100)}, titel="Zufällig: Bedrohung und Energie hoch"))
    liste.append(fall("zufall", werte={"alarm": False, "bedrohung": zufall.randint(51, 100), "energie": zufall.randint(0, 19)}, titel="Zufällig: zu wenig Energie"))
    liste.append(fall("zufall", werte={"alarm": False, "bedrohung": zufall.randint(0, 50), "energie": zufall.randint(0, 100)}, titel="Zufällig: geringe Bedrohung"))
    liste.append(fall("zufall", werte={"alarm": True, "bedrohung": zufall.randint(0, 50), "energie": zufall.randint(20, 100)}, titel="Zufällig: Alarm bei geringer Bedrohung"))
    liste.append(fall("rand", werte={"alarm": True, "bedrohung": 80, "energie": 0}, titel="Alarm ohne Energie"))
    liste.append(fall("rand", werte={"alarm": False, "bedrohung": 51, "energie": 19}, titel="19 kW bei Bedrohung 51"))
    liste.append(fall("rand", werte={"alarm": False, "bedrohung": 51, "energie": 20}, titel="Genau 20 kW"))
    liste.append(fall("rand", werte={"alarm": False, "bedrohung": 50, "energie": 80}, titel="Bedrohung genau 50"))
    return liste


def _soll(a, b, e):
    if a or (b > 50 and e >= 20):
        return "voll"
    if b > 50:
        return "halb"
    return "aus"


def pruefe(fall, lauf):
    a, b, e = fall.werte["alarm"], fall.werte["bedrohung"], fall.werte["energie"]
    soll = _soll(a, b, e)
    ist = lauf.variable("schild")
    if ist not in ("voll", "halb", "aus"):
        return f"schild ist {ist!r}. Erlaubt sind nur die Texte \"voll\", \"halb\" und \"aus\"."
    if ist == soll:
        return None
    lage = f"Bei Alarm {a}, Bedrohung {b} und {e} kW ist schild = {ist!r}. Erwartet wird {soll!r}."
    if a and soll == "voll":
        return lage + " Bei Alarm läuft der Schild immer voll, egal wie viel Energie da ist."
    if soll == "halb":
        return lage + " Die Bedrohung ist hoch, aber für den vollen Schild fehlt Energie."
    if soll == "aus" and b == 50:
        return lage + " „Über 50“ heißt: 50 selbst gehört nicht dazu."
    return lage


def anzeige(fall, lauf):
    return {"schild": lauf.variablen.get("schild"), "alarm": fall.werte["alarm"], "bedrohung": fall.werte["bedrohung"], "energie": fall.werte["energie"]}
