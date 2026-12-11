# Tests für „Wiederholung: Seltsame Summe“


def faelle(zufall):
    return [fall("beispiel", titel="Verbrauchsanzeige")]


def pruefe(fall, lauf):
    gesamt = lauf.variable("gesamt")
    if isinstance(gesamt, str):
        return f"gesamt ist der Text „{gesamt}“. Python hat zwei Texte aneinandergehängt, statt zu rechnen."
    if gesamt != 20:
        return f"gesamt hat den Wert {gesamt}. Erwartet wird 20 (12 + 8)."
    if not _berechnet(lauf.code, "gesamt", ["licht", "heizung"]):
        return "gesamt ist 20, aber als fertige Zahl eingetragen. Repariere die Typen von licht und heizung, damit die Station licht + heizung selbst rechnen kann."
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
