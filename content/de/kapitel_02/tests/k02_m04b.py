# Tests für „Wiederholung: Andockschleuse“


def faelle(zufall):
    liste = [fall("beispiel", werte={"andockcode": 2468}, titel="Code 2468")]
    liste.append(fall("zufall", werte={"andockcode": zufall.randint(1000, 2467)}, titel="Fremder Code"))
    liste.append(fall("zufall", werte={"andockcode": zufall.randint(2469, 9999)}, titel="Anderer Code"))
    liste.append(fall("rand", werte={"andockcode": 2469}, titel="Knapp daneben: 2469"))
    return liste


def pruefe(fall, lauf):
    c = fall.werte["andockcode"]
    soll = "offen" if c == 2468 else "zu"
    ist = lauf.variable("tor")
    if ist != soll:
        return f"Bei Code {c} ist tor = {ist!r}. Erwartet wird {soll!r}."
    return None
