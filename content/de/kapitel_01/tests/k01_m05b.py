# Tests für „Wiederholung: Seltsame Summe“


def faelle(zufall):
    return [fall("beispiel", titel="Verbrauchsanzeige")]


def pruefe(fall, lauf):
    gesamt = lauf.variable("gesamt")
    if isinstance(gesamt, str):
        return f"gesamt ist der Text „{gesamt}“. Python hat zwei Texte aneinandergehängt, statt zu rechnen."
    if gesamt != 20:
        return f"gesamt hat den Wert {gesamt}. Erwartet wird 20 (12 + 8)."
    return None
