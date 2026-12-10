# Tests für „Jeder zweite Sektor“


def faelle(zufall):
    liste = [fall("beispiel", werte={"letzter": 8}, titel="Letzter Sektor: 8")]
    gerade = zufall.randint(5, 10) * 2
    liste.append(fall("zufall", werte={"letzter": gerade}, titel=f"Letzter Sektor: {gerade}"))
    ungerade = zufall.randint(5, 10) * 2 + 1
    liste.append(fall("zufall", werte={"letzter": ungerade}, titel=f"Letzter Sektor: {ungerade}"))
    liste.append(fall("rand", werte={"letzter": 2}, titel="Nur Sektor 2"))
    liste.append(fall("rand", werte={"letzter": 1}, titel="Kein gerader Sektor ab 2"))
    return liste


def pruefe(fall, lauf):
    n = fall.werte["letzter"]
    soll = [f"Sektor {s} gesichert" for s in range(2, n + 1, 2)]
    ist = [z for z in lauf.zeilen if z.startswith("Sektor")]
    if ist == soll:
        return None
    if soll and ist == soll[:-1]:
        return f"Bei letzter = {n} fehlt Sektor {n - n % 2}. range hört vor der Endgrenze auf."
    gezeigt = ", ".join(z.split()[1] for z in ist) or "keine"
    erwartet = ", ".join(str(s) for s in range(2, n + 1, 2)) or "keine"
    return f"Bei letzter = {n} werden die Sektoren {gezeigt} gesichert. Erwartet: {erwartet}."
