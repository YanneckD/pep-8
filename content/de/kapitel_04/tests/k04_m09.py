# Tests für den Live-Einsatz „Mutterschiff“
ARTEN = ["Laser", "Rakete", "EMP"]
PLAN = {"Laser": ("Spiegel", 5), "Rakete": ("Abfangen", 12), "EMP": ("Abschirmen", 20)}


def faelle(zufall):
    liste = [fall("beispiel", werte={"angriffe": ["Laser", "Rakete", "EMP", "Laser"]}, titel="Folge 1: 4 Angriffe")]
    for i in range(4):
        n = zufall.randint(3, 12)
        liste.append(fall("zufall", werte={"angriffe": [zufall.choice(ARTEN) for _ in range(n)]}, titel=f"Folge {i + 2}: {n} Angriffe"))
    liste.append(fall("rand", werte={"angriffe": []}, titel="Täuschung: keine Angriffe"))
    liste.append(fall("rand", werte={"angriffe": ["EMP"]}, titel="Ein einzelner EMP"))
    liste.append(fall("rand", werte={"angriffe": ["Rakete"] * 15}, titel="15 Raketen hintereinander"))
    return liste


def pruefe(fall, lauf):
    a = fall.werte["angriffe"]
    soll_abwehr = [PLAN[x][0] for x in a]
    soll_energie = sum(PLAN[x][1] for x in a)
    ist = lauf.variable("abwehr")
    if ist != soll_abwehr:
        if isinstance(ist, list) and len(ist) != len(a):
            return f"Für {len(a)} Angriffe enthält abwehr {len(ist)} Einträge. Erwartet wird {soll_abwehr}."
        return f"Bei {a} ist abwehr = {ist!r}. Erwartet wird {soll_abwehr}."
    e = lauf.variable("energie")
    if isinstance(e, str) or not ungefaehr(e, soll_energie):
        return f"Bei {a} ist energie = {e}. Erwartet werden {soll_energie} kW."
    return None


def anzeige(fall, lauf):
    return {n: lauf.variablen.get(n) for n in ("angriffe", "abwehr", "energie")}
