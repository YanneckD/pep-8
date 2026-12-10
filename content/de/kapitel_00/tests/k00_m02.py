# Tests für „Statusmeldung senden“


def faelle(zufall):
    return [fall("beispiel", titel="Statusmeldung")]


def pruefe(fall, lauf):
    zeilen = lauf.zeilen
    if len(zeilen) < 3:
        return f"Auf dem Monitor stehen {len(zeilen)} Meldungen. Erwartet werden drei."
    if zeilen[0] != "Hier spricht das Bordterminal.":
        return "Die erste Meldung soll unverändert bleiben: Hier spricht das Bordterminal."
    if zeilen[1] == "Systemtechnik meldet sich zum Dienst." or not zeilen[1].strip():
        return "Die zweite Meldung ist noch die alte. Baue deinen Rufnamen ein."
    if zeilen[2] != "Bereit für Anweisungen.":
        return f"Die dritte Meldung lautet „{zeilen[2]}“. Erwartet wird genau: Bereit für Anweisungen."
    return None
