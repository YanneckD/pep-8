"""Prüft alle Inhalte (content/) mit der echten Python-Laufzeit.

Aufruf:  python tools/inhalte_pruefen.py [--seeds 30] [--sprache de]

Geprüft wird je Mission:
  * Pflichtfelder, bekannte Typen, keine offenen Platzhalter {{...}}
  * Musterlösung besteht alle Tests mit vielen Seeds
  * Startcode besteht die Tests NICHT (sonst wäre die Aufgabe schon gelöst)
  * Vorhersage: genau eine Auswahloption ist richtig
  * Zeile anklicken: Zeilennummern liegen im Startcode
  * Parsons: Musterlösung = Zeilen in Reihenfolge, Ablenker brechen die Tests
  * Story-Verweise existieren, Kapitel listet nur vorhandene Missionen
  * Hinweise: Simulator 2–3 Stufen, letzte Stufe bei Code-Aufgaben = Lösung
  * UI-Texte: de/oberflaeche.csv passt zum Code, andere Sprachen vollständig
  * Zeichen: Jedes Zeichen in Inhalten und UI-Texten gibt es in den Spielschriften
    (sonst erscheint ein leeres Kästchen; braucht fontTools, sonst übersprungen)

Ausgabe: Liste der Probleme, Exit-Code 1 bei Fehlern.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(WURZEL / "python"))

from pep8_runtime import ausfuehren  # noqa: E402

PLATZHALTER = re.compile(r"\{\{\s*([A-Za-z_0-9]+)\s*\}\}")
TYPEN = {"vorhersage", "zeile_anklicken", "parsons", "reparatur", "veraendern", "schreiben"}
CODE_TYPEN = {"reparatur", "veraendern", "schreiben"}
PRIMM = {"predict", "run", "investigate", "modify", "make"}


def ersetze(wert, abbildung):
    if isinstance(wert, str):
        for k, v in abbildung.items():
            wert = wert.replace("{{%s}}" % k, str(v))
        return wert
    if isinstance(wert, list):
        return [ersetze(x, abbildung) for x in wert]
    if isinstance(wert, dict):
        return {ersetze(k, abbildung): (v if k == "bezeichner" else ersetze(v, abbildung)) for k, v in wert.items()}
    return wert


def offene_platzhalter(wert) -> set[str]:
    gefunden: set[str] = set()
    if isinstance(wert, str):
        gefunden.update(PLATZHALTER.findall(wert))
    elif isinstance(wert, list):
        for x in wert:
            gefunden |= offene_platzhalter(x)
    elif isinstance(wert, dict):
        for k, v in wert.items():
            if k != "bezeichner":
                gefunden |= offene_platzhalter(v)
    return gefunden


class Pruefer:
    def __init__(self, seeds: int):
        self.seeds = seeds
        self.probleme: list[str] = []
        self.geprueft = 0

    def problem(self, ort: str, text: str) -> None:
        self.probleme.append(f"{ort}: {text}")

    # ------------------------------------------------------------ Laufzeit
    def tests_laufen(self, code: str, tests: str, seed: int, mission: dict) -> dict:
        return ausfuehren({
            "code": code,
            "tests": tests,
            "seed": seed,
            "schrittlimit": int(mission.get("schrittlimit", 3000)),
            "zeitlimit_s": float(mission.get("zeitlimit_s", 4.0)),
            "spur": False,
        })

    def lauf(self, code: str, mission: dict) -> dict:
        return ausfuehren({"code": code, "seed": 1, "spur": False,
                           "schrittlimit": int(mission.get("schrittlimit", 3000))})

    # ------------------------------------------------------------- Sprache
    def sprache(self, sprache: str) -> None:
        basis = WURZEL / "content" / sprache
        for pflicht in ("sprache.json", "fehler.json", "pruefung.json", "oberflaeche.csv"):
            if not (basis / pflicht).exists():
                self.problem(sprache, f"{pflicht} fehlt")
        sprachdaten = json.loads((basis / "sprache.json").read_text("utf-8")) if (basis / "sprache.json").exists() else {}
        kapitel_ordner = sprachdaten.get("kapitel", [])
        if not kapitel_ordner:
            kapitel_ordner = sorted(p.name for p in basis.iterdir() if p.is_dir())
        for eintrag in kapitel_ordner:
            ordner = eintrag if isinstance(eintrag, str) else eintrag.get("ordner", "")
            if (basis / ordner / "kapitel.json").exists():
                self.kapitel(basis / ordner, f"{sprache}/{ordner}")
            else:
                self.problem(f"{sprache}/{ordner}", "kapitel.json fehlt")

    def kapitel(self, ordner: Path, ort: str) -> None:
        kap = json.loads((ordner / "kapitel.json").read_text("utf-8"))
        if kap.get("geplant"):
            return
        story_datei = ordner / "story.json"
        story = json.loads(story_datei.read_text("utf-8")) if story_datei.exists() else {}
        for sid, eintrag in story.items():
            if eintrag.get("art") not in ("logbuch", "funk", "szene"):
                self.problem(f"{ort}/story:{sid}", f"unbekannte Art {eintrag.get('art')!r}")
            if not eintrag.get("zeilen"):
                self.problem(f"{ort}/story:{sid}", "keine Zeilen")
        for feld in ("story_start", "story_ende"):
            if kap.get(feld) and kap[feld] not in story:
                self.problem(ort, f"{feld} {kap[feld]!r} fehlt in story.json")
        ids = list(kap.get("missionen", [])) + list(kap.get("varianten", []))
        if not kap.get("missionen"):
            self.problem(ort, "keine Missionen")
        alle_ids = set(ids)
        for mid in ids:
            datei = ordner / "missionen" / f"{mid}.json"
            if not datei.exists():
                self.problem(ort, f"Mission {mid} fehlt")
                continue
            self.mission(datei, ordner, f"{ort}/{mid}", story, alle_ids)
        fp = kap.get("freigabepruefung")
        if fp and fp.get("mission") not in kap.get("missionen", []):
            self.problem(ort, "Freigabeprüfung verweist auf unbekannte Mission")
        for sid, eintrag in story.items():
            if eintrag.get("frei_nach") and eintrag["frei_nach"] not in alle_ids:
                self.problem(f"{ort}/story:{sid}", "frei_nach verweist auf unbekannte Mission")

    # ------------------------------------------------------------- Mission
    def mission(self, datei: Path, ordner: Path, ort: str, story: dict, alle_ids: set[str]) -> None:
        self.geprueft += 1
        roh = json.loads(datei.read_text("utf-8"))
        m = ersetze(roh, roh.get("bezeichner", {}))
        offen = offene_platzhalter(m)
        if offen:
            self.problem(ort, f"offene Platzhalter: {sorted(offen)}")
        if m.get("id") != datei.stem:
            self.problem(ort, "id passt nicht zum Dateinamen")
        typ = m.get("typ")
        if typ not in TYPEN:
            self.problem(ort, f"unbekannter Typ {typ!r}")
            return
        if m.get("primm_phase") not in PRIMM:
            self.problem(ort, f"unbekannte PRIMM-Phase {m.get('primm_phase')!r}")
        for feld in ("titel", "auftrag", "lernziel"):
            if not m.get(feld):
                self.problem(ort, f"Feld {feld} fehlt")
        for wann in ("vorher", "nachher"):
            sid = (m.get("story") or {}).get(wann)
            if sid and sid not in story:
                self.problem(ort, f"Story {sid!r} fehlt")
        if m.get("variante") and m["variante"] not in alle_ids:
            self.problem(ort, f"Variante {m['variante']} nicht im Kapitel gelistet")
        hinweise = m.get("hinweise", [])
        if not 2 <= len(hinweise) <= 3:
            self.problem(ort, f"{len(hinweise)} Hinweisstufen (erwartet 2–3)")

        tests_text = None
        if m.get("tests"):
            pfad = ordner / m["tests"]
            if not pfad.exists():
                self.problem(ort, f"Testdatei {m['tests']} fehlt")
                return
            tests_text = ersetze(pfad.read_text("utf-8"), roh.get("bezeichner", {}))
            if PLATZHALTER.search(tests_text):
                self.problem(ort, "offene Platzhalter in der Testdatei")
        elif typ in CODE_TYPEN or typ == "parsons":
            self.problem(ort, "Code-Aufgabe ohne Tests")
            return

        if typ in CODE_TYPEN or typ == "parsons":
            loesung = m.get("musterloesung", "")
            if not loesung:
                self.problem(ort, "Musterlösung fehlt")
                return
            if typ in CODE_TYPEN and len(hinweise) == 3 and hinweise[-1].strip() not in loesung:
                self.problem(ort, "letzte Hinweisstufe ist nicht Teil der Musterlösung")
            for seed in range(1, self.seeds + 1):
                erg = self.tests_laufen(loesung, tests_text, seed * 7919, m)
                if "testfehler" in erg:
                    self.problem(ort, "Testdatei fehlerhaft:\n" + erg.get("testfehler_details", ""))
                    return
                if not erg.get("tests", {}).get("bestanden"):
                    meldungen = [f.get("meldung") for f in erg.get("tests", {}).get("faelle", []) if not f.get("bestanden")]
                    self.problem(ort, f"Musterlösung besteht nicht (Seed {seed * 7919}): {meldungen[:2]} {erg.get('fehler')}")
                    break
            if typ in CODE_TYPEN:
                erg = self.tests_laufen(m.get("startcode", ""), tests_text, 4242, m)
                if erg.get("tests", {}).get("bestanden"):
                    self.problem(ort, "Startcode besteht die Tests bereits")
                elif m.get("modus") != "live":
                    for f in erg.get("tests", {}).get("faelle", []):
                        if not f.get("bestanden") and not f.get("meldung"):
                            self.problem(ort, "Startcode: Fall ohne Rückmeldung")
        if typ == "parsons":
            p = m.get("parsons", {})
            zeilen = p.get("zeilen", [])
            if "\n".join(zeilen).strip() != m.get("musterloesung", "").strip():
                self.problem(ort, "Parsons-Zeilen ergeben nicht die Musterlösung")
            for ablenker in p.get("ablenker", []):
                # Ablenker anstelle der Zeile, der er am ähnlichsten ist, muss scheitern
                ziel = max(range(len(zeilen)), key=lambda i: _gemeinsam(zeilen[i], ablenker))
                code = "\n".join(ablenker if i == ziel else z for i, z in enumerate(zeilen)) + "\n"
                erg = self.tests_laufen(code, tests_text, 99, m)
                if erg.get("tests", {}).get("bestanden"):
                    self.problem(ort, f"Ablenker {ablenker!r} besteht die Tests")
        if typ == "vorhersage":
            self.vorhersage(m, ort)
        if typ == "zeile_anklicken":
            block = m.get("zeile_anklicken", {})
            anzahl = len(m.get("startcode", "").rstrip("\n").split("\n"))
            zeilen = block.get("richtige_zeilen", [])
            if not zeilen or any(not 1 <= z <= anzahl for z in zeilen):
                self.problem(ort, "richtige_zeilen außerhalb des Startcodes")
            if not block.get("frage") or not block.get("erklaerung"):
                self.problem(ort, "Frage oder Erklärung fehlt")

    def vorhersage(self, m: dict, ort: str) -> None:
        block = m.get("vorhersage", {})
        code = block.get("code", m.get("startcode", ""))
        erg = self.lauf(code, m)
        ziel = block.get("ziel", "ausgabe")
        if ziel.startswith("variable:"):
            snap = erg.get("variablen", {}).get(ziel[9:])
            if snap is None and not erg.get("fehler"):
                self.problem(ort, f"Vorhersageziel {ziel} existiert nach dem Lauf nicht")
                return
            tatsaechlich = "" if snap is None else (snap.get("v") if snap.get("t") == "str" else snap.get("r"))
        elif ziel == "fehler":
            tatsaechlich = (erg.get("fehler") or {}).get("art") or "kein Fehler"
        else:
            tatsaechlich = erg.get("ausgabe", "").strip()
        if block.get("art", "auswahl") == "auswahl":
            optionen = block.get("optionen", [])
            richtige = [o for o in optionen if _gleich(o.get("text", ""), str(tatsaechlich))]
            if len(richtige) != 1:
                self.problem(ort, f"{len(richtige)} Optionen passen zum Ergebnis {tatsaechlich!r} (erwartet genau 1)")
            for o in optionen:
                if not o.get("rueckmeldung"):
                    self.problem(ort, f"Option {o.get('text')!r} ohne Rückmeldung")


def _normal(text: str) -> str:
    t = text.strip()
    if len(t) >= 2 and t[0] == t[-1] and t[0] in "\"'":
        t = t[1:-1]
    return "\n".join(z.strip() for z in t.split("\n"))


def _gleich(a: str, b: str) -> bool:
    a, b = _normal(a), _normal(b)
    if a == b:
        return True
    try:
        return abs(float(a.replace(",", ".")) - float(b.replace(",", "."))) < 1e-9
    except ValueError:
        return False


def _gemeinsam(a: str, b: str) -> int:
    import difflib

    return int(difflib.SequenceMatcher(None, a, b).ratio() * 1000)


def zeichen_pruefen(p: "Pruefer", sprachen: list[str]) -> None:
    try:
        from fontTools.ttLib import TTFont
    except ImportError:
        print("Hinweis: fontTools fehlt, Zeichenprüfung übersprungen (pip install fonttools)")
        return
    vorhanden: set[int] = set()
    for datei in ("AtkinsonHyperlegibleNext.ttf", "AtkinsonHyperlegibleMono.ttf", "PEP8Symbole.ttf"):
        vorhanden |= set(TTFont(WURZEL / "fonts" / datei).getBestCmap())
    for s in sprachen:
        basis = WURZEL / "content" / s
        for datei in sorted(basis.rglob("*")):
            if datei.suffix not in (".json", ".csv") or not datei.is_file():
                continue
            fehlend = sorted({z for z in datei.read_text("utf-8") if ord(z) > 127 and ord(z) not in vorhanden and z not in "\ufeff"})
            if fehlend:
                ort = datei.relative_to(WURZEL / "content").as_posix()
                p.problem(ort, "Zeichen fehlen in den Schriften: " + " ".join(f"{z} (U+{ord(z):04X})" for z in fehlend))


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--seeds", type=int, default=30)
    ap.add_argument("--sprache", action="append")
    args = ap.parse_args()
    index = json.loads((WURZEL / "content" / "index.json").read_text("utf-8"))
    sprachen = args.sprache or [s["code"] for s in index.get("sprachen", [])]
    p = Pruefer(args.seeds)
    for s in sprachen:
        p.sprache(s)
    # UI-Texte: deutsche Tabelle aktuell? Andere Sprachen vollständig?
    sys.path.insert(0, str(WURZEL / "tools"))
    import ui_texte_extrahieren as ui

    code_texte, _ = ui.sammeln()
    for s in sprachen:
        vorhanden = ui.lesen(WURZEL / "content" / s / "oberflaeche.csv")
        if s == "de" and vorhanden != code_texte:
            p.problem("de/oberflaeche.csv", "veraltet: python tools/ui_texte_extrahieren.py ausführen")
        fehlend = [k for k in code_texte if k not in vorhanden]
        if s != "de" and fehlend:
            p.problem(f"{s}/oberflaeche.csv", f"{len(fehlend)} Schlüssel fehlen, z. B. {fehlend[:3]}")
    zeichen_pruefen(p, sprachen)
    for z in p.probleme:
        print("✗", z)
    print(f"Missionen geprüft: {p.geprueft}, Probleme: {len(p.probleme)}")
    return 1 if p.probleme else 0


if __name__ == "__main__":
    sys.exit(main())
