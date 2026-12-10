# Tests für „Passender Schild“
ARTEN = ["Laser", "Rakete", "EMP"]


def plan(a):
    return ["Abschirmen" if x == "EMP" else "Schild" for x in a]


def faelle(zufall):
    liste = [fall("beispiel", werte={"angriffe": ["Laser", "EMP", "Rakete"]}, titel="Laser, EMP, Rakete")]
    for _ in range(2):
        n = zufall.randint(3, 7)
        liste.append(fall("zufall", werte={"angriffe": [zufall.choice(ARTEN) for _ in range(n)]}, titel=f"Zufällige Folge ({n})"))
    liste.append(fall("rand", werte={"angriffe": []}, titel="Keine Angriffe"))
    liste.append(fall("rand", werte={"angriffe": ["EMP", "EMP"]}, titel="Nur EMP"))
    return liste


def pruefe(fall, lauf):
    a = fall.werte["angriffe"]
    ist = lauf.variable("abwehr")
    if lauf.variable("angriffe") != a:
        return "Die Liste angriffe wurde verändert. Hänge nur an abwehr an."
    if ist != plan(a):
        if isinstance(ist, list) and len(ist) != len(a):
            return f"Für {len(a)} Angriffe enthält abwehr {len(ist)} Einträge. Für jeden Angriff gehört genau ein Eintrag hinein."
        return f"Bei {a} ist abwehr = {ist}. Erwartet wird {plan(a)}."
    return None
