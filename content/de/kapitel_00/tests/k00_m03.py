# Tests für „Systemcheck“

ERWARTET = ["Lebenserhaltung: OK", "Kommunikation: GESTÖRT", "Navigation: OK"]


def faelle(zufall):
    return [fall("beispiel", titel="Systemcheck")]


def pruefe(fall, lauf):
    zeilen = lauf.zeilen
    for i, soll in enumerate(ERWARTET):
        if i >= len(zeilen):
            return f"Es fehlt noch die Meldung „{soll}“ (Zeile {i + 1} auf dem Monitor)."
        if zeilen[i] != soll:
            return f"Meldung {i + 1} lautet „{zeilen[i]}“. Erwartet wird genau „{soll}“. Achte auf jedes Zeichen."
    if len(zeilen) > 3:
        return "Es erscheinen mehr als drei Meldungen. Gib genau die drei geforderten aus."
    if "#" not in lauf.code:
        return "Alle Meldungen stimmen. Es fehlt nur noch ein Kommentar mit #, der erklärt, was das Programm tut."
    return None
