# Tests für Stufe 3 „Angriffsplan“


def ohne_rueckgabe(fall, lauf, soll):
    """Rückmeldung, wenn die Station None bekommt."""
    aufruf = fall["aufruf"]["funktion"] + "(" + ", ".join(repr(a) for a in fall.argumente) + ")"
    if str(soll) in lauf.ausgabe:
        return f"Die Station ruft {aufruf} auf. Auf dem Monitor steht {soll}, aber die Station bekommt None zurück. print zeigt den Wert nur an, return gibt ihn an die Station."
    return f"Die Station ruft {aufruf} auf und bekommt None zurück. Fehlt ein return?"

PLAN = {"laser": "Spiegel", "rakete": "Abfangen", "emp": "Abschirmen"}
NAMEN = ["Laser", "Rakete", "EMP", "Plasma"]


def unordentlich(zufall, name):
    n = zufall.choice([name, name.lower(), name.upper()])
    return zufall.choice(["", " ", "  "]) + n + zufall.choice(["", " "])


def soll(a):
    return [PLAN.get(x.strip().lower(), "Schild") for x in a[:8]]


def faelle(zufall):
    liste = [fall("beispiel", aufruf=ruft("gegenplan", [" Laser", "EMP ", "RAKETE"]), titel="Folge 1: 3 Angriffe")]
    for i in range(4):
        n = zufall.randint(3, 12)
        liste.append(fall("zufall", aufruf=ruft("gegenplan", [unordentlich(zufall, zufall.choice(NAMEN)) for _ in range(n)]), titel=f"Folge {i + 2}: {n} Angriffe"))
    liste.append(fall("rand", aufruf=ruft("gegenplan", []), titel="Täuschung: keine Angriffe"))
    liste.append(fall("rand", aufruf=ruft("gegenplan", ["  plasma  "]), titel="Unbekannter Angriff"))
    liste.append(fall("rand", aufruf=ruft("gegenplan", ["emp"] * 6), titel="Sechs EMP"))
    liste.append(fall("rand", aufruf=ruft("gegenplan", ["Laser"] * 8 + [" RAKETE"] * 3), titel="Elf Angriffe: nur acht planen"))
    return liste


def pruefe(fall, lauf):
    a = fall.argumente[0]
    s = soll(a)
    r = lauf.rueckgabe
    if r is None:
        return ohne_rueckgabe(fall, lauf, s)
    if not isinstance(r, list):
        return f"gegenplan() gibt {r!r} zurück. Die Station erwartet eine Liste."
    if r != s:
        if len(r) != len(s):
            if len(a) > 8 and len(r) == len(a):
                return f"Für {len(a)} Angriffe gibt gegenplan() {len(r)} Gegenmaßnahmen zurück. Die Station schafft aber höchstens 8: Plane nur angriffe[:8]."
            return f"Für {len(a)} Angriffe gibt gegenplan() {len(r)} Gegenmaßnahmen zurück. Erwartet werden {len(s)}, für jeden der ersten 8 Angriffe genau eine."
        if "Schild" in r and r.count("Schild") > s.count("Schild"):
            return f"Bei {a} gibt gegenplan() {r} zurück. Zu oft „Schild“: Werden die Namen vor dem Aufruf mit strip() und lower() bereinigt?"
        return f"Bei {a} gibt gegenplan() {r} zurück. Erwartet wird {s}."
    return None


def anzeige(fall, lauf):
    return {"angriffe": fall.argumente[0], "plan": lauf.rueckgabe}
