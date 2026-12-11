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
    if not _berechnet(lauf.code, NAME, ["extra", NAME]):
        return f"{NAME} is 75, but typed in as a finished number. Repair the calculation: the station should work out 50 + extra itself."
    if not any("75" in line for line in lauf.zeilen):
        return "The value is right but not displayed. Keep the print line."
    return None


def _berechnet(code, ziel, namen):
    """True, wenn ziel irgendwo aus einer Rechnung mit einem der namen entsteht (nicht fest eingetragen)."""
    import ast
    try:
        baum = ast.parse(code)
    except SyntaxError:
        return True
    for knoten in ast.walk(baum):
        if isinstance(knoten, ast.Assign) and any(isinstance(z, ast.Name) and z.id == ziel for z in knoten.targets):
            if isinstance(knoten.value, ast.BinOp):
                benutzt = {n.id for n in ast.walk(knoten.value) if isinstance(n, ast.Name)}
                if benutzt & set(namen):
                    return True
    return False
