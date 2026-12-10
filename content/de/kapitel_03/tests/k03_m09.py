# Tests für den Live-Einsatz „Schwarmabwehr“


def soll(w, b):
    gesamt = sum(i * b for i in range(1, w + 1))
    return {"gesamt": gesamt, "letzte": w * b, "energie": gesamt * 4}


def faelle(zufall):
    liste = [fall("beispiel", werte={"wellen": 3, "basis": 5}, titel="Schwarm 1: 3 Wellen, Basis 5")]
    for i in range(4):
        w = zufall.randint(2, 15)
        b = zufall.randint(2, 20)
        liste.append(fall("zufall", werte={"wellen": w, "basis": b}, titel=f"Schwarm {i + 2}: {w} Wellen, Basis {b}"))
    liste.append(fall("rand", werte={"wellen": 0, "basis": 7}, titel="Fehlalarm: 0 Wellen"))
    liste.append(fall("rand", werte={"wellen": 1, "basis": 9}, titel="Nur eine Welle"))
    liste.append(fall("rand", werte={"wellen": 40, "basis": 1}, titel="Großer Schwarm: 40 Wellen"))
    return liste


def pruefe(fall, lauf):
    w, b = fall.werte["wellen"], fall.werte["basis"]
    s = soll(w, b)
    for name in ("gesamt", "letzte", "energie"):
        ist = lauf.variable(name)
        if isinstance(ist, str) or not ungefaehr(ist, s[name]):
            if name == "gesamt" and ungefaehr(ist, w * b):
                return f"Bei {w} Wellen ist gesamt = {ist}. Das ist nur eine Welle mal Anzahl. Jede Welle ist größer als die vorige."
            return f"Bei {w} Wellen und Basis {b} ist {name} = {ist}. Erwartet wird {s[name]}."
    return None


def anzeige(fall, lauf):
    return {n: lauf.variablen.get(n) for n in ("wellen", "basis", "gesamt", "letzte", "energie")}
