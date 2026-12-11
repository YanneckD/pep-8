"""QA 2.2 – Rückmeldung bei typischen Anfängerfehlern.

Aufruf:  python qa/rueckmeldung_pruefen.py   (schreibt qa/ergebnisse/rueckmeldung.md)

Je Fall wird der fehlerhafte Code mit der echten Laufzeit ausgeführt und
geprüft: richtiger Erklärungsschlüssel, richtige Zeile, Vorschlag bei
Tippfehlern. Die fertige deutsche Erklärung (aus content/de/fehler.json)
wird in die Ergebnisdatei geschrieben, damit ein Mensch sie bewerten kann.
Exit-Code 1, wenn Schlüssel oder Zeile nicht stimmen.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(WURZEL / "python"))
from pep8_runtime import ausfuehren  # noqa: E402

# (Name, Code, erwarteter Schlüssel (oder Tupel erlaubter), erwartete Zeile, Zusatzprüfung)
FAELLE = [
    ("print ohne Klammern", 'print "Hallo"\n', ("syntax_allgemein", "syntax_klammer_offen", "syntax_print_klammer"), 1, None),
    ("fehlender Doppelpunkt", "x = 3\nif x > 2\n    print(x)\n", "syntax_doppelpunkt", 2, None),
    ("Klammer fehlt (zu)", "x = 3\nprint((x + 2)\ny = 1\n", ("syntax_klammer_offen",), 2, None),
    ("Klammer zu viel", "x = 3\nprint(x + 2))\n", ("syntax_klammer_zu",), 2, None),
    ("Anführungszeichen offen", 'name = "Zen\nprint(name)\n', "syntax_anfuehrungszeichen", 1, None),
    ("Einrückung fehlt", "x = 3\nif x > 2:\nprint(x)\n", "einrueckung_erwartet", 3, None),
    ("Einrückung unerwartet", "x = 3\n    print(x)\n", "einrueckung_unerwartet", 2, None),
    ("Einrückung passt nicht", "x = 3\nif x > 2:\n        print(x)\n    print(1)\n", "einrueckung_passt_nicht", 4, None),
    ("Tabs und Leerzeichen gemischt", "x = 3\nif x > 2:\n    print(x)\n\tprint(1)\n", ("einrueckung_tab", "einrueckung_passt_nicht", "einrueckung_unerwartet"), 4, None),
    ("Tippfehler Variable", "energie = 50\nprint(enrgie)\n", "name_unbekannt_vorschlag", 2, ("vorschlag", "energie")),
    ("Tippfehler Funktion", "prnt(5)\n", "name_unbekannt_vorschlag", 1, ("vorschlag", "print")),
    ("Groß-/Kleinschreibung", "Energie = 5\nprint(energie)\n", "name_unbekannt_vorschlag", 2, ("vorschlag", "Energie")),
    ("Text plus Zahl", 'x = "5" + 3\n', "typ_text_plus_zahl", 1, None),
    ("int() mit Wort", 'x = int("fünf")\n', "wert_umwandlung_int", 1, None),
    ("Index außerhalb", "liste = [1, 2, 3]\nprint(liste[3])\n", "index_bereich", 2, None),
    ("Division durch 0", "a = 5\nb = 0\nprint(a / b)\n", "division_null", 3, None),
    ("= statt == in Bedingung", "x = 3\nif x = 3:\n    print(x)\n", "syntax_gleich_vergleich", 2, None),
    ("Endlosschleife while True", "while True:\n    x = 1\n", ("endlosschleife",), None, None),
    ("vergessenes Hochzählen", "i = 0\nwhile i < 5:\n    print(i)\n", ("endlosschleife", "ueberlauf"), None, None),
    ("riesiges range", "s = 0\nfor i in range(10**9):\n    s += i\n", ("endlosschleife",), None, None),
    ("Rekursion ohne Ende", "def f(n):\n    return f(n + 1)\nf(1)\n", ("rekursion", "endlosschleife"), 2, None),
    # Desktop-Python legt 10 GB an (kein Fehler); im Browser MemoryError -> "speicher". Siehe Bericht G-03.
    ("riesiger Text", 'x = "a" * (10**9)\n', ("speicher", "ueberlauf", "unbekannt", None), None, None),
    ("Zuweisung falschrum", "5 = x\n", "syntax_zuweisung_falschrum", 1, None),
    ("Komma fehlt", 'print("a" "b" 3)\n', ("syntax_komma", "syntax_allgemein"), 1, None),
    ("Variable mit Zahl am Anfang", "2x = 4\n", ("syntax_zahl_name", "syntax_allgemein"), 1, None),
    ("Methode falsch geschrieben", 'name = "Zen"\nprint(name.uper())\n', "attribut_fehlt_vorschlag", 2, ("vorschlag", "upper")),
    ("Methode gibt es nicht", 'x = 5\nx.append(3)\n', "attribut_fehlt", 2, None),
    ("gesperrt: eval", 'x = eval("1+1")\n', "gesperrt", 1, None),
    ("gesperrt: Dunder", 'x = (1).__class__\n', "gesperrt", 1, None),
    ("Funktion ohne Argument", "def f(a):\n    return a\nprint(f())\n", "typ_argument_fehlt", 3, None),
    ("input ohne Funkspruch", "x = input()\n", "funk_leer", 1, None),
    ("Import gesperrt js", "import js\n", "import_gesperrt", 1, None),
    ("Import gesperrt pyodide", "import pyodide\n", "import_gesperrt", 1, None),
    ("Import Netzwerk", "import urllib.request\n", "import_gesperrt", 1, None),
    ("Import über __import__", "m = __import__('js')\n", ("import_gesperrt", "gesperrt"), 1, None),
    ("lokale Variable vor Zuweisung", "z = 1\ndef f():\n    z = z + 1\n    return z\nf()\n", "name_lokal_vor_zuweisung", 3, None),
]


def text_fuer(fehler: dict, texte: dict) -> str:
    t = texte.get(fehler.get("schluessel", "unbekannt")) or texte.get("unbekannt") or {}
    teile = []
    for feld in ("titel", "text", "tipp"):
        wert = t.get(feld, "") if isinstance(t, dict) else str(t)
        for k, v in list((fehler.get("parameter") or {}).items()) + [("zeile", fehler.get("zeile"))]:
            wert = wert.replace("{" + k + "}", str(v))
        if wert:
            teile.append(wert)
    return " | ".join(teile)


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    texte = json.loads((WURZEL / "content" / "de" / "fehler.json").read_text("utf-8"))
    zeilen = ["# Rückmeldung bei Anfängerfehlern (automatisch erzeugt)", "",
              "| Fall | erwartet | Schlüssel | Zeile | ok | Erklärung (de) |", "|---|---|---|---|---|---|"]
    fehlschlaege = 0
    for name, code, erwartet, zeile, zusatz in FAELLE:
        erg = ausfuehren({"code": code, "spur": False, "schrittlimit": 5000, "zeitlimit_s": 3.0})
        f = erg.get("fehler") or {}
        erlaubt = erwartet if isinstance(erwartet, tuple) else (erwartet,)
        ok = f.get("schluessel") in erlaubt and (zeile is None or f.get("zeile") == zeile)
        if zusatz and ok:
            ok = (f.get("parameter") or {}).get(zusatz[0]) == zusatz[1]
        if erg.get("interner_fehler"):
            ok = False
        fehlschlaege += not ok
        erklaerung = text_fuer(f, texte).replace("\n", " ").replace("|", "/") if f else "(kein Fehler gemeldet)"
        zeilen.append(f"| {name} | {'/'.join(str(e) for e in erlaubt)} @ {zeile} | {f.get('schluessel')} | {f.get('zeile')} | {'✓' if ok else '✗'} | {erklaerung} |")
        print(("✓" if ok else "✗"), name, f.get("schluessel"), f.get("zeile"), (f.get("parameter") or {}).get("vorschlag", ""))
    ziel = WURZEL / "qa" / "ergebnisse" / "rueckmeldung.md"
    ziel.parent.mkdir(parents=True, exist_ok=True)
    ziel.write_text("\n".join(zeilen) + "\n", "utf-8")
    print(f"Fälle: {len(FAELLE)}, abweichend: {fehlschlaege}")
    return 1 if fehlschlaege else 0


if __name__ == "__main__":
    sys.exit(main())
