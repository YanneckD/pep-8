# Tests für „Fehler in der Reserveanzeige“
# {{reserve}} wird beim Laden durch den Bezeichner der Mission ersetzt.

NAME = "{{reserve}}"


def faelle(zufall):
    return [fall("beispiel", titel="Reserveanzeige")]


def pruefe(fall, lauf):
    wert = lauf.variable(NAME)
    if isinstance(wert, str):
        return f"{NAME} ist noch ein Text („{wert}“). Die Station braucht eine Zahl."
    if wert != 75:
        return f"{NAME} hat am Ende den Wert {wert}. Erwartet wird 75 (50 + 25)."
    if not any("75" in z for z in lauf.zeilen):
        return "Der Wert stimmt, aber er wird nicht angezeigt. Lass die print-Zeile stehen."
    return None
