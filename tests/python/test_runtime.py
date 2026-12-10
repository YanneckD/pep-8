"""Unit-Tests der Python-Laufzeitumgebung (laufen mit CPython).

    python -m unittest discover -s tests/python -v
"""

from __future__ import annotations

import json
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "python"))

from pep8_runtime import ausfuehren, ausfuehren_json  # noqa: E402


def lauf(code: str, **kw) -> dict:
    anfrage = {"code": code}
    anfrage.update(kw)
    return ausfuehren(anfrage)


class TestSpur(unittest.TestCase):
    def test_einfache_spur(self):
        e = lauf("energie = 10\nenergie = energie + 5\nprint(energie)")
        self.assertIsNone(e["fehler"])
        self.assertEqual(e["ausgabe"], "15\n")
        zeilen = [s["z"] for s in e["spur"] if s["e"] == "zeile"]
        self.assertEqual(zeilen, [1, 2, 3])
        # Vor Zeile 2 ist energie 10, vor Zeile 3 ist sie 15
        self.assertEqual(e["spur"][1]["st"][0]["v"]["energie"]["v"], 10)
        self.assertEqual(e["spur"][2]["st"][0]["v"]["energie"]["v"], 15)
        self.assertEqual(e["spur"][-1]["e"], "ende")
        self.assertEqual(e["variablen"]["energie"]["t"], "int")

    def test_typen(self):
        e = lauf("a = 1\nb = 2.5\nc = 'x'\nd = True\nf = [1, 2]\ng = None")
        typen = {n: s["t"] for n, s in e["variablen"].items()}
        self.assertEqual(typen, {"a": "int", "b": "float", "c": "str", "d": "bool", "f": "list", "g": "none"})

    def test_funktionsaufruf_in_spur(self):
        e = lauf("def doppelt(x):\n    y = x * 2\n    return y\nz = doppelt(4)")
        ereignisse = [s["e"] for s in e["spur"]]
        self.assertIn("aufruf", ereignisse)
        rueck = [s for s in e["spur"] if s["e"] == "rueckgabe"][0]
        self.assertEqual(rueck["rw"]["v"], 8)
        innen = [s for s in e["spur"] if s["e"] == "zeile" and s["z"] == 3][0]
        self.assertEqual(len(innen["st"]), 2)
        self.assertEqual(innen["st"][1]["v"]["y"]["v"], 8)

    def test_bereitgestellt_und_eingabe(self):
        e = lauf("x = int(input()) + basis\nprint(x)", bereitgestellt={"basis": 5}, eingaben=["7"])
        self.assertEqual(e["ausgabe"], "7\n12\n")
        self.assertEqual(e["eingaben_gelesen"], ["7"])
        self.assertTrue(any(s.get("in") == "7" for s in e["spur"]))

    def test_spur_limit(self):
        e = lauf("for i in range(100):\n    x = i", spur_limit=20)
        self.assertTrue(e["spur_gekuerzt"])
        self.assertEqual(len(e["spur"]), 21)  # 20 + Endschritt
        self.assertIsNone(e["fehler"])


class TestLimits(unittest.TestCase):
    def test_endlosschleife(self):
        e = lauf("while True:\n    pass", schrittlimit=1000)
        self.assertEqual(e["fehler"]["schluessel"], "endlosschleife")
        self.assertIn(e["fehler"]["zeile"], (1, 2))

    def test_except_faengt_abbruch_nicht(self):
        e = lauf("while True:\n    try:\n        pass\n    except Exception:\n        pass", schrittlimit=500)
        self.assertEqual(e["fehler"]["schluessel"], "endlosschleife")

    def test_zeitlimit(self):
        e = lauf("x = 0\nwhile True:\n    x = x + 1", schrittlimit=10**9, zeitlimit_s=0.3, spur=False)
        self.assertEqual(e["fehler"]["schluessel"], "zeitlimit")

    def test_ausgabe_begrenzt(self):
        e = lauf("for i in range(2000):\n    print('Zeile', i)", schrittlimit=100000, spur=False)
        self.assertTrue(e["ausgabe_gekuerzt"])
        self.assertLessEqual(e["ausgabe"].count("\n"), 500)

    def test_import_gesperrt(self):
        for modul in ("js", "pyodide", "os", "sys", "socket"):
            e = lauf(f"import {modul}")
            self.assertEqual(e["fehler"]["schluessel"], "import_gesperrt", modul)

    def test_import_erlaubt(self):
        e = lauf("import math\nimport random\nx = math.sqrt(16)")
        self.assertIsNone(e["fehler"])
        self.assertEqual(e["variablen"]["x"]["v"], 4.0)
        self.assertNotIn("math", e["variablen"])

    def test_import_this(self):
        e = lauf("import this")
        self.assertTrue(e["import_this"])
        self.assertIn("Readability counts", e["ausgabe"])
        e2 = lauf("import this")
        self.assertIn("Readability counts", e2["ausgabe"])


class TestFehler(unittest.TestCase):
    def schluessel(self, code: str, **kw) -> dict:
        f = lauf(code, **kw)["fehler"]
        self.assertIsNotNone(f, code)
        return f

    def test_syntax(self):
        faelle = {
            "if True\n    pass": "syntax_doppelpunkt",
            "print('hallo)": "syntax_anfuehrungszeichen",
            "print((1 + 2)": "syntax_klammer_offen",
            "x = 1)": "syntax_klammer_zu",
            "if x = 5:\n    pass": "syntax_gleich_vergleich",
            "if True:\nprint(1)": "einrueckung_erwartet",
            "x = 1\n    y = 2": "einrueckung_unerwartet",
            "50 = energie": "syntax_zuweisung_falschrum",
        }
        for code, erwartet in faelle.items():
            f = self.schluessel(code)
            self.assertEqual(f["schluessel"], erwartet, f"{code!r}: {f}")
            self.assertIsNotNone(f["zeile"])

    def test_name_mit_vorschlag(self):
        f = self.schluessel("energie = 5\nprint(Energie)")
        self.assertEqual(f["schluessel"], "name_unbekannt_vorschlag")
        self.assertEqual(f["parameter"]["vorschlag"], "energie")
        self.assertEqual(f["zeile"], 2)
        self.assertIn("NameError", f["original"])
        self.assertIn("print(Energie)", f["original"])

    def test_name_ohne_vorschlag(self):
        f = self.schluessel("print(Hallo)")
        self.assertEqual(f["schluessel"], "name_unbekannt")

    def test_typfehler_text_plus_zahl(self):
        for code in ('x = "50" + 25', 'x = 25 + "50"'):
            self.assertEqual(self.schluessel(code)["schluessel"], "typ_text_plus_zahl")

    def test_weitere(self):
        self.assertEqual(self.schluessel('int("abc")')["schluessel"], "wert_umwandlung_int")
        self.assertEqual(self.schluessel("l = [1]\nl[5]")["schluessel"], "index_bereich")
        self.assertEqual(self.schluessel("x = 1 / 0")["schluessel"], "division_null")
        self.assertEqual(self.schluessel("x = input()")["schluessel"], "funk_leer")


TESTDATEI = '''
def faelle(zufall):
    liste = [fall("beispiel", {"basis": 10}, titel="Beispiel")]
    for i in range(4):
        liste.append(fall("zufall", {"basis": zufall.randint(1, 100)}, titel=f"Welle {i + 1}"))
    liste.append(fall("rand", {"basis": 0}, titel="Leerer Akku"))
    return liste

def pruefe(fall, lauf):
    if lauf.variable("ergebnis") != fall.werte["basis"] * 2:
        return f"Bei {fall.werte['basis']} erwartet: {fall.werte['basis'] * 2}"

def anzeige(fall, lauf):
    return {"ergebnis": lauf.variable("ergebnis")}
'''


class TestPruefung(unittest.TestCase):
    def test_richtig(self):
        e = lauf("ergebnis = basis * 2", tests=TESTDATEI, seed=42)
        self.assertTrue(e["tests"]["bestanden"])
        self.assertEqual(e["tests"]["zaehler"], {"beispiel": [1, 1], "zufall": [4, 4], "rand": [1, 1]})
        self.assertEqual(e["beispiel"]["werte"]["basis"]["v"], 10)
        self.assertEqual(e["tests"]["faelle"][1]["anzeige"]["ergebnis"] % 2, 0)

    def test_fest_eingetragen_scheitert(self):
        e = lauf("ergebnis = 20", tests=TESTDATEI, seed=42)
        self.assertFalse(e["tests"]["bestanden"])
        self.assertTrue(e["tests"]["faelle"][0]["bestanden"])  # Beispiel passt zufällig
        self.assertFalse(all(f["bestanden"] for f in e["tests"]["faelle"][1:]))

    def test_seed_reproduzierbar(self):
        a = lauf("ergebnis = basis * 2", tests=TESTDATEI, seed=7)
        b = lauf("ergebnis = basis * 2", tests=TESTDATEI, seed=7)
        c = lauf("ergebnis = basis * 2", tests=TESTDATEI, seed=8)
        werte = lambda e: [f["werte"]["basis"]["v"] for f in e["tests"]["faelle"]]  # noqa: E731
        self.assertEqual(werte(a), werte(b))
        self.assertNotEqual(werte(a), werte(c))

    def test_variable_fehlt(self):
        e = lauf("resultat = basis * 2", tests=TESTDATEI, seed=1)
        self.assertIn("ergebnis", e["tests"]["faelle"][0]["meldung"])

    def test_syntaxfehler_ueberspringt_tests(self):
        e = lauf("ergebnis = (", tests=TESTDATEI, seed=1)
        self.assertTrue(e["tests"]["nicht_ausgefuehrt"])

    def test_kaputte_testdatei(self):
        e = lauf("x = 1", tests="def faelle(z): return 1/0\ndef pruefe(f, l): pass")
        self.assertIn("testfehler", e)


class TestJson(unittest.TestCase):
    def test_json_rundweg(self):
        text = ausfuehren_json(json.dumps({"id": 3, "code": "x = float('nan')\ny = 'ü'"}))
        e = json.loads(text)
        self.assertEqual(e["id"], 3)
        self.assertEqual(e["variablen"]["y"]["v"], "ü")
        self.assertIsNone(e["variablen"]["x"]["v"])

    def test_kaputtes_json(self):
        self.assertIn("interner_fehler", json.loads(ausfuehren_json("{kaputt")))


if __name__ == "__main__":
    unittest.main()
