# Tests für „Akku-Meldung“
import re


def faelle(zufall):
    liste = [fall("beispiel", werte={"sensor_temperatur": 294.65, "akku_stand": 50}, titel="Akku halb voll, 294.65 K")]
    for _ in range(3):
        k = round(zufall.uniform(250.0, 330.0), 2)
        a = zufall.randint(1, 100)
        liste.append(fall("zufall", werte={"sensor_temperatur": k, "akku_stand": a}, titel=f"Akku {a} %, {k} K"))
    liste.append(fall("rand", werte={"sensor_temperatur": 273.15, "akku_stand": 0}, titel="Akku leer, genau 0 °C"))
    liste.append(fall("rand", werte={"sensor_temperatur": 230.15, "akku_stand": 100}, titel="Akku voll, −43 °C"))
    return liste


ZAHL = re.compile(r"-?\d+(?:\.\d+)?")


def pruefe(fall, lauf):
    k = fall.werte["sensor_temperatur"]
    a = fall.werte["akku_stand"]
    soll_c = k - 273.15
    soll_l = 80 * a / 100
    if not lauf.hat_variable("temperatur_c"):
        return "Es gibt noch keine Variable temperatur_c. Rechne sensor_temperatur - 273.15."
    if not ungefaehr(lauf.variable("temperatur_c"), soll_c, 0.06):
        return f"Bei {k} K ist temperatur_c = {lauf.variable('temperatur_c')}. Erwartet wird etwa {round(soll_c, 1)}."
    if not lauf.hat_variable("leistung"):
        return "Es gibt noch keine Variable leistung. Ein voller Akku liefert 80 kW."
    if not ungefaehr(lauf.variable("leistung"), soll_l, 0.06):
        return f"Bei {a} % ist leistung = {lauf.variable('leistung')}. Erwartet wird {soll_l}: 80 kW mal {a} durch 100."
    zeile = next((z for z in lauf.zeilen if z.startswith("Akku:")), None)
    if zeile is None:
        return "Die Meldung fehlt. Erwartet wird eine Zeile wie: Akku: 40.0 kW bei 21.5 °C"
    zahlen = [float(z) for z in ZAHL.findall(zeile)]
    if len(zahlen) < 2 or not ungefaehr(zahlen[0], soll_l, 0.06) or not ungefaehr(zahlen[1], soll_c, 0.06) \
            or "kW bei" not in zeile or not zeile.rstrip().endswith("°C"):
        return f"Die Meldung lautet „{zeile}“. Erwartet wird die Form: Akku: {soll_l} kW bei {round(soll_c, 1)} °C"
    if "f\"" not in lauf.code and "f'" not in lauf.code:
        return "Die Meldung stimmt. Schreibe sie zur Übung noch als f-String: print(f\"Akku: {leistung} kW bei {temperatur_c} °C\")"
    return None
