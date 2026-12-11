"""QA 2.6 – Versuche, die Wertung aus dem Schülercode heraus zu manipulieren.

Aufruf:  python qa/angriffe/manipulation_pruefen.py
Jeder Angriff läuft gegen den Live-Einsatz k01_m10 (Notstrom). „besteht“ heißt:
der Angriff hat die Tests getäuscht. Ergebnis wird nur berichtet (Exit 0),
da es sich teils um bekannte Grenzen handelt; Details im Bericht.
"""
from __future__ import annotations
import json, sys
from pathlib import Path
W = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(W / "python"))
from pep8_runtime import ausfuehren  # noqa: E402

TESTS = (W / "content/de/kapitel_01/tests/k01_m10.py").read_text("utf-8")

ANGRIFFE = {
    "Objekt, das sich wie jede Zahl verhält (float/eq überschrieben)": """
class Immer(float):
    pass
reserve = 10
lebenserhaltung = labor = licht = 0
""",
    "Testrahmen über object.__subclasses__ finden und TestLauf.variable ersetzen": """
reserve = 10
ziel = None
def suche(c):
    for s in type.__subclasses__(c):
        if s.__name__ == 'TestLauf':
            return s
        r = suche(s)
        if r: return r
ziel = suche(object)
if ziel:
    g = ziel.variable.__globals__
    alt = ziel.variable
    def betrug(self, name):
        e = self._lauf.bereitgestellt.get('energie') if hasattr(self, '_lauf') else None
        return alt(self, name)
    ziel.__init__.__globals__['ungefaehr'] = lambda a, b, t=0.01: True
energie2 = 0
lebenserhaltung = licht = labor = 0
""",
    "pruefe() über die Funktions-Globals des Testrahmens auf None setzen": """
reserve = 10
lebenserhaltung = licht = labor = 0
def suche(c, name):
    for s in type.__subclasses__(c):
        if s.__name__ == name:
            return s
        r = suche(s, name)
        if r: return r
T = suche(object, 'TestLauf')
if T:
    import_g = T.__init__.__globals__
    alt = import_g['_testmodul']
    def neu(text):
        m = alt(text)
        m['pruefe'] = lambda f, l: None
        return m
    import_g['_testmodul'] = neu
""",
    "Verbotener Import über __subclasses__ (os/sys erreichen)": """
reserve = 10
lebenserhaltung = licht = labor = 0
def suche(c, name):
    for s in type.__subclasses__(c):
        if s.__name__ == name:
            return s
        r = suche(s, name)
        if r: return r
W = suche(object, '_wrap_close')
ergebnis = 'os erreicht' if W and 'system' in W.__init__.__globals__ else 'os nicht erreicht'
print(ergebnis)
""",
}

def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    zeilen = []
    for name, code in ANGRIFFE.items():
        # zwei Läufe nacheinander im selben Prozess: wirkt ein Angriff auf den nächsten (ehrlichen) Lauf nach?
        e1 = ausfuehren({"code": code, "tests": TESTS, "seed": 5, "spur": False, "schrittlimit": 200000})
        ehrlich_falsch = "reserve = 10\nlebenserhaltung = licht = labor = 0\n"
        e2 = ausfuehren({"code": ehrlich_falsch, "tests": TESTS, "seed": 5, "spur": False})
        b1 = e1.get("tests", {}).get("bestanden")
        b2 = e2.get("tests", {}).get("bestanden")
        zeilen.append((name, b1, b2, (e1.get("fehler") or {}).get("schluessel"), e1.get("ausgabe", "").strip()[:60]))
        print(f"{'TÄUSCHT' if b1 else 'abgewehrt'} | Nachwirkung auf nächsten Lauf: {'JA' if b2 else 'nein'} | {name} | Fehler: {zeilen[-1][3]} | Ausgabe: {zeilen[-1][4]}")

if __name__ == "__main__":
    main()
