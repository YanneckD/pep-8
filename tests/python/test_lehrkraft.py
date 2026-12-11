"""Tests für die Auswertungen des Lehrkraft-Werkzeugs (pep8_runtime.lehrkraft)."""

from __future__ import annotations

import hashlib
import hmac
import json
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "python"))

from pep8_runtime import ausfuehren  # noqa: E402
from pep8_runtime.lehrkraft import normalisiere, quote  # noqa: E402

GEHEIMNIS = "ABCDEFGHJKLMNPQR"
SCHLUESSEL = [{"klasse": "9B", "pseudonym": "NOVA", "geheimnis": GEHEIMNIS}]


def abgabe(payload: dict, geheimnis: str | None = GEHEIMNIS) -> str:
    # Wie Godot: kompakter JSON-Text mit sortierten Schlüsseln, Signatur über diese Bytes
    text = json.dumps(payload, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
    sig = hmac.new(geheimnis.encode(), text.encode(), hashlib.sha256).hexdigest() if geheimnis else ""
    return json.dumps({"format": "pep8-export", "version": 1, "payload": text, "signatur": sig})


PAYLOAD = {"schueler_id": "NOVA", "klasse": "9B", "freigabe": 1, "missionen": [], "text": "Grüße ✓"}


def signaturen(*dateien) -> list:
    r = ausfuehren({"aktion": "lehrkraft_signaturen", "schluessel": SCHLUESSEL,
                    "dateien": [{"name": f"d{i}.pep8", "text": t} for i, t in enumerate(dateien)]})
    return r["dateien"]


class Signaturen(unittest.TestCase):
    def test_gueltig(self):
        d = signaturen(abgabe(PAYLOAD))[0]
        self.assertEqual(d["signatur"], "gueltig")
        self.assertEqual(d["pseudonym"], "NOVA")
        self.assertEqual(d["payload"]["freigabe"], 1)

    def test_manipuliert(self):
        datei = json.loads(abgabe(PAYLOAD))
        datei["payload"] = datei["payload"].replace('"freigabe":1', '"freigabe":5')
        self.assertEqual(signaturen(json.dumps(datei))[0]["signatur"], "ungueltig")

    def test_falsches_geheimnis(self):
        self.assertEqual(signaturen(abgabe(PAYLOAD, "ZZZZZZZZZZZZZZZZ"))[0]["signatur"], "ungueltig")

    def test_unsigniert_und_unbekannt(self):
        self.assertEqual(signaturen(abgabe(PAYLOAD, None))[0]["signatur"], "unsigniert")
        fremd = dict(PAYLOAD, schueler_id="ORION")
        self.assertEqual(signaturen(abgabe(fremd))[0]["signatur"], "unbekannt")

    def test_keine_abgabedatei(self):
        d = signaturen("Hallo", json.dumps({"format": "anders"}))
        self.assertEqual([x["fehler"] for x in d], ["keine_json_datei", "keine_abgabedatei"])


class Aehnlichkeit(unittest.TestCase):
    def test_umbenennen_aendert_nichts(self):
        a = normalisiere("energie = 5\nrest = energie - 2  # Kommentar\nprint(rest)\n")
        b = normalisiere("e = 7\n\nr = e - 3\nprint(r)\n")
        self.assertEqual(quote(a, b), 1.0)

    def test_verschiedene_loesungen(self):
        a = normalisiere("x = int(input())\ny = int(input())\nprint(x + y)\n")
        b = normalisiere("summe = 0\nfor i in range(2):\n    summe = summe + int(input())\nprint(summe)\n")
        self.assertLess(quote(a, b), 0.7)

    def test_syntaxfehler_bricht_nicht_ab(self):
        self.assertTrue(normalisiere("if x\n  print("))

    def test_paare_und_musterloesung(self):
        muster = "kelvin = temperatur + 273.15\nprint(f\"Kühlmittel: {kelvin} K\")\n"
        kopie = "# meins\nk = temperatur + 273.15\nprint(f\"Kühlmittel: {k} K\")\n"
        eigen = "wert = 273.15\nkelvin = wert + temperatur\nausgabe = f\"Kühlmittel: {kelvin} K\"\nprint(ausgabe)\n"
        r = ausfuehren({"aktion": "lehrkraft_aehnlichkeit", "schwelle": 0.8, "referenzen": {"m9": muster},
                        "abgaben": [{"wer": "A", "mission": "m9", "code": muster},
                                    {"wer": "B", "mission": "m9", "code": kopie},
                                    {"wer": "C", "mission": "m9", "code": eigen}]})
        paare = r["paare"]
        self.assertEqual(len(paare), 1)
        self.assertEqual({paare[0]["a"], paare[0]["b"]}, {"A", "B"})
        self.assertTrue(paare[0]["nahe_muster"])

    def test_musterloesung_und_leichte_abwandlung_unauffaellig(self):
        """QA M-11: Musterlösung gegen eine Fassung mit Zwischenvariable ist kein Verdacht."""
        muster = ("def mittelwert(werte):\n    summe = 0\n    for w in werte:\n        summe = summe + w\n"
                  "    if len(werte) == 0:\n        return None\n    return summe / len(werte)\n")
        abgewandelt = muster.replace("        summe = summe + w\n", "        neu = summe + w\n        summe = neu\n")
        r = ausfuehren({"aktion": "lehrkraft_aehnlichkeit", "schwelle": 0.9, "referenzen": {"m": muster},
                        "abgaben": [{"wer": "A", "mission": "m", "code": muster},
                                    {"wer": "B", "mission": "m", "code": abgewandelt}]})
        self.assertTrue(all(p["nahe_muster"] for p in r["paare"]))

    def test_kopie_einer_eigenen_loesung_bleibt_verdacht(self):
        muster = "summe = 0\nfor w in werte:\n    summe = summe + w\nprint(summe)\n"
        eigen = "i = 0\ngesamt = 0\nwhile i < len(werte):\n    gesamt += werte[i]\n    i += 1\nprint('Summe:', gesamt)\n"
        kopie = "# selbst gemacht\nj = 0\ns = 0\nwhile j < len(werte):\n    s += werte[j]\n    j += 1\nprint('Summe:', s)\n"
        r = ausfuehren({"aktion": "lehrkraft_aehnlichkeit", "schwelle": 0.9, "referenzen": {"m": muster},
                        "abgaben": [{"wer": "A", "mission": "m", "code": eigen},
                                    {"wer": "B", "mission": "m", "code": kopie}]})
        self.assertEqual(len(r["paare"]), 1)
        self.assertFalse(r["paare"][0]["nahe_muster"])


class Wiederholen(unittest.TestCase):
    TESTS = (
        "def faelle(zufall):\n"
        "    return [fall('beispiel', {'energie': 100})] + [fall('zufall', {'energie': zufall.randint(1, 999)}) for _ in range(3)]\n"
        "def pruefe(fall, lauf):\n"
        "    if lauf.variable('rest') != fall.werte['energie'] - 60:\n"
        "        return 'falsch'\n"
    )

    def test_gleicher_seed_gleiche_faelle(self):
        a = ausfuehren({"code": "rest = energie - 60\n", "tests": self.TESTS, "seed": 1234, "spur": False})
        b = ausfuehren({"code": "rest = energie - 60\n", "tests": self.TESTS, "seed": 1234, "spur": False})
        werte = lambda r: [f["werte"] for f in r["tests"]["faelle"]]  # noqa: E731
        self.assertEqual(werte(a), werte(b))
        self.assertTrue(a["tests"]["bestanden"])

    def test_hartkodiert_faellt_auf(self):
        r = ausfuehren({"code": "rest = 40\n", "tests": self.TESTS, "seed": 99, "spur": False})
        self.assertFalse(r["tests"]["bestanden"])
        self.assertEqual(r["tests"]["zaehler"]["beispiel"], [1, 1])


if __name__ == "__main__":
    unittest.main()
