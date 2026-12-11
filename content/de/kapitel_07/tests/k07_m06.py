# Tests für „Kanal ohne Signal“


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("kanal", [14, 9, 31], 5), titel="Kanal 5 bei 3 Kanälen")]
    n = zufall.randint(3, 7)
    d = [zufall.randint(0, 99) for _ in range(n)]
    liste.append(fall("zufall", aufruf=ruft("kanal", d, zufall.randint(0, n - 1)), titel="Vorhandener Kanal"))
    liste.append(fall("zufall", aufruf=ruft("kanal", d, zufall.randint(n, n + 5)), titel="Abgeschalteter Kanal"))
    liste.append(fall("rand", aufruf=ruft("kanal", [7, 8], 2), titel="Kanal direkt hinter dem Ende"))
    liste.append(fall("rand", aufruf=ruft("kanal", [], 0), titel="Alle Kanäle abgeschaltet"))
    liste.append(fall("rand", aufruf=ruft("kanal", [0, 5], 0), titel="Kanal mit dem Wert 0"))
    liste.append(fall("rand", aufruf=ruft("kanal", [3, 0], 9), titel="Ausweichen bis zu Kanal 1 mit dem Wert 0"))
    return liste


def pruefe(fall, lauf):
    d, n = fall.argumente
    s = d[min(n, len(d) - 1)] if d else "kein Signal"
    r = lauf.rueckgabe
    if r != s or type(r) is not type(s):
        if d and n >= len(d) and r == "kein Signal":
            return f"kanal({d}, {n}) gibt 'kein Signal' zurück. Kanal {n} ist abgeschaltet, aber davor gibt es noch Kanäle: Erwartet wird {s!r} aus Kanal {len(d) - 1}."
        return f"kanal({d}, {n}) gibt {r!r} zurück. Erwartet wird {s!r}."
    return None
