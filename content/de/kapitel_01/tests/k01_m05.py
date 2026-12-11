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
    if not _berechnet(lauf.code, NAME, ["zusatz", NAME]):
        return f"{NAME} ist 75, aber als fertige Zahl eingetragen. Repariere die Rechnung: Die Station soll 50 + zusatz selbst ausrechnen."
    if not any("75" in z for z in lauf.zeilen):
        return "Der Wert stimmt, aber er wird nicht angezeigt. Lass die print-Zeile stehen."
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
