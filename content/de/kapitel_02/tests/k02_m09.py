# Tests für den Live-Einsatz „Radarwache“
# Ein Beispielobjekt, zufällige Objekte und gezielte Grenzfälle.


def soll(k, s, v):
    if s < 20:
        return "Rauschen"
    if k == 4711 or (k >= 5000 and v <= 120):
        return "Freund"
    return "Feind"


def faelle(zufall):
    liste = [fall("beispiel", werte={"kennung": 4711, "signal": 80, "geschwindigkeit": 90}, titel="Objekt 1: Kennung 4711")]
    # Zufällige Objekte: jeweils eine andere Sorte, damit kein Zweig fehlt
    muster = [
        (lambda: zufall.randint(5000, 9999), lambda: zufall.randint(20, 100), lambda: zufall.randint(10, 120)),
        (lambda: zufall.randint(5000, 9999), lambda: zufall.randint(20, 100), lambda: zufall.randint(121, 300)),
        (lambda: zufall.randint(100, 4999), lambda: zufall.randint(20, 100), lambda: zufall.randint(10, 300)),
        (lambda: zufall.randint(100, 9999), lambda: zufall.randint(0, 19), lambda: zufall.randint(10, 300)),
    ]
    for i, (fk, fs, fv) in enumerate(muster):
        k, s, v = fk(), fs(), fv()
        liste.append(fall("zufall", werte={"kennung": k, "signal": s, "geschwindigkeit": v}, titel=f"Objekt {i + 2}: Kennung {k}"))
    for k, s, v, t in [
        (6000, 19, 50, "Signal 19: Rauschen"),
        (6000, 20, 50, "Signal genau 20"),
        (5000, 60, 120, "Genau 120 m/s"),
        (5000, 60, 121, "121 m/s: zu schnell"),
        (4999, 60, 50, "Kennung 4999: knapp unter 5000"),
    ]:
        liste.append(fall("rand", werte={"kennung": k, "signal": s, "geschwindigkeit": v}, titel=t))
    return liste


def pruefe(fall, lauf):
    k, s, v = fall.werte["kennung"], fall.werte["signal"], fall.werte["geschwindigkeit"]
    erwartet = soll(k, s, v)
    ist = lauf.variable("einstufung")
    if ist != erwartet:
        if erwartet == "Rauschen":
            return f"Bei Signal {s} ist es nur Rauschen, dein Programm meldet {ist!r}. Prüfe zuerst die Signalstärke."
        return f"Bei Kennung {k}, Signal {s} und {v} m/s ist einstufung = {ist!r}. Erwartet wird {erwartet!r}."
    return None


def anzeige(fall, lauf):
    return {n: lauf.variablen.get(n) for n in ("kennung", "signal", "geschwindigkeit", "einstufung")}
