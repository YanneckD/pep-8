"""Erzeugt content/de/oberflaeche.csv aus den Rückfalltexten im Code.

Alle UI-Texte stehen im GDScript als Ui.t("schluessel", "Deutscher Text")
bzw. Ui.tf("schluessel", {...}, "Text mit {platzhalter}"). Dieses Skript
sammelt sie und schreibt die deutsche Tabelle. Für andere Sprachen zeigt es
an, welche Schlüssel noch fehlen.

Aufruf:
    python tools/ui_texte_extrahieren.py               # de/oberflaeche.csv neu schreiben
    python tools/ui_texte_extrahieren.py --pruefen en  # fehlende Schlüssel in en anzeigen
"""

from __future__ import annotations

import argparse
import csv
import io
import re
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
ORDNER = ["game", "core"]
STR = r'"((?:[^"\\]|\\.)*)"'
MUSTER_T = re.compile(r"Ui\.t\(\s*" + STR + r"\s*,\s*" + STR + r"\s*\)")
MUSTER_TF = re.compile(r"Ui\.tf\(\s*" + STR + r"\s*,\s*(?:\{[^{}]*\}|[A-Za-z_][A-Za-z_0-9]*)\s*,\s*" + STR + r"\s*\)", re.S)
MUSTER_OHNE = re.compile(r"Ui\.tf?\(\s*" + STR + r"\s*\)")

# Schlüssel, die im Code zusammengesetzt werden (z. B. "primm." + phase)
DYNAMISCH = {
    "primm.predict": "Vorhersagen",
    "primm.run": "Ausführen",
    "primm.investigate": "Untersuchen",
    "primm.modify": "Verändern",
    "primm.make": "Selbst schreiben",
    "typ_aufgabe.vorhersage": "Vorhersage",
    "typ_aufgabe.zeile_anklicken": "Zeile finden",
    "typ_aufgabe.parsons": "Puzzle",
    "typ_aufgabe.reparatur": "Reparatur",
    "typ_aufgabe.veraendern": "Verändern",
    "typ_aufgabe.schreiben": "Schreiben",
    "tests.art_beispiel": "Beispiel",
    "tests.art_zufall": "Zufallstest",
    "tests.art_rand": "Randfall",
    "hinweis.stufe_1": "Hinweis 1 · Denkanstoß",
    "hinweis.stufe_2": "Hinweis 2 · Konkreter Tipp",
    "hinweis.stufe_3": "Hinweis 3 · Lösung",
    "story.art_logbuch": "Logbuch",
    "story.art_funk": "Funkspruch",
    "story.art_szene": "Szene",
    "sprecher.zen": "ZEN",
    "sprecher.pip": "Dr. Pip",
    "sprecher.funk": "Funk",
    "sprecher.syndikat": "???",
    "sprecher.system": "PEP-8",
    "profil.schluessel_fehler_format": "Der Schlüssel ist ungültig. Bitte genau abschreiben (Bindestriche beachten).",
    "profil.schluessel_fehler_zeichen": "Der Schlüssel enthält Zeichen, die nicht vorkommen dürfen (z. B. 0, O, 1 oder I).",
    "profil.schluessel_fehler_pruefzeichen": "Das letzte Prüfzeichen passt nicht. Wahrscheinlich ist ein Zeichen vertippt.",
    "profil.schluessel_fehler_datei_ungueltig": "Diese Datei ist keine gültige Schlüsseldatei.",
}


def gd_unescape(text: str) -> str:
    # \n bleibt als \n stehen (der Loader wandelt es um), \" und \\ werden aufgelöst
    return text.replace('\\"', '"').replace("\\t", "\t").replace("\\\\", "\\")


def sammeln() -> tuple[dict[str, str], list[str]]:
    texte: dict[str, str] = {}
    warnungen: list[str] = []
    for ordner in ORDNER:
        for datei in sorted((WURZEL / ordner).rglob("*.gd")):
            quelle = datei.read_text("utf-8")
            rel = datei.relative_to(WURZEL).as_posix()
            for muster in (MUSTER_T, MUSTER_TF):
                for m in muster.finditer(quelle):
                    schluessel, text = m.group(1), gd_unescape(m.group(2))
                    if schluessel in texte and texte[schluessel] != text:
                        warnungen.append(f"{rel}: Schlüssel {schluessel!r} mit abweichendem Text")
                        continue
                    texte[schluessel] = text
            for m in MUSTER_OHNE.finditer(quelle):
                warnungen.append(f"{rel}: Schlüssel {m.group(1)!r} ohne Rückfalltext")
    for k, v in DYNAMISCH.items():
        texte.setdefault(k, v)
    return dict(sorted(texte.items())), warnungen


def lesen(pfad: Path) -> dict[str, str]:
    if not pfad.exists():
        return {}
    zeilen = list(csv.reader(io.StringIO(pfad.read_text("utf-8"))))
    return {z[0]: z[1] for z in zeilen[1:] if len(z) >= 2 and z[0]}


def schreiben(pfad: Path, texte: dict[str, str], sprache: str) -> None:
    puffer = io.StringIO()
    w = csv.writer(puffer, lineterminator="\n")
    w.writerow(["schluessel", sprache])
    for k, v in texte.items():
        w.writerow([k, v])
    pfad.write_text(puffer.getvalue(), "utf-8", newline="\n")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--pruefen", metavar="SPRACHE")
    args = ap.parse_args()
    texte, warnungen = sammeln()
    for w in warnungen:
        print("!", w)
    if args.pruefen:
        vorhanden = lesen(WURZEL / "content" / args.pruefen / "oberflaeche.csv")
        fehlend = [k for k in texte if k not in vorhanden]
        for k in fehlend:
            print(f"fehlt: {k}  ({texte[k]!r})")
        print(f"{len(texte) - len(fehlend)} von {len(texte)} Schlüsseln übersetzt")
        return 0
    schreiben(WURZEL / "content" / "de" / "oberflaeche.csv", texte, "de")
    print(f"{len(texte)} UI-Texte geschrieben")
    return 1 if any("abweichendem" in w for w in warnungen) else 0


if __name__ == "__main__":
    sys.exit(main())
