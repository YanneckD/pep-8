# Tests for "Bug in the reserve display"

NAME = "{{reserve}}"


def faelle(zufall):
    return [fall("beispiel", titel="Reserve display")]


def pruefe(fall, lauf):
    value = lauf.variable(NAME)
    if isinstance(value, str):
        return f"{NAME} is still text (“{value}”). The station needs a number."
    if value != 75:
        return f"{NAME} ends up as {value}. Expected: 75 (50 + 25)."
    if not any("75" in line for line in lauf.zeilen):
        return "The value is right but not displayed. Keep the print line."
    return None
