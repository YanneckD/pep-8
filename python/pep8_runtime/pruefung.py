"""Testrahmen für Aufgaben.

Eine Testdatei (content/<sprache>/kapitel_XX/tests/*.py) ist normales Python
und definiert:

    def faelle(zufall):        # Pflicht: Liste von Testfällen
        return [fall("beispiel", {"energie": 50}), ...]

    def pruefe(fall, lauf):    # Pflicht: None = bestanden, sonst Rückmeldung
        if lauf.variable("energie") != 80:
            return "Die Station erwartet 80, dein Code liefert ..."

    def anzeige(fall, lauf):   # optional: Daten für die Maschinen-Animation
        return {"module": {...}}

Ab Kapitel 5 ruft die Station Funktionen der Spielenden auf. Dazu bekommt
ein Fall einen Aufruf; geprüft wird dann der Rückgabewert:

    fall("zufall", aufruf=ruft("schildstaerke", 40, 20))
    ...
    if lauf.rueckgabe != 60: ...

`zufall` ist ein random.Random mit dem gespeicherten Seed. Dadurch kann das
Lehrkraft-Werkzeug jeden Lauf exakt wiederholen.

Arten von Testfällen:
    "beispiel"  sichtbar, mit diesem Fall läuft die Visualisierung
    "zufall"    versteckte Zufallsfälle (Korrektheit)
    "rand"      Randfälle wie 0, leere Liste, negative Werte (Robustheit)

Zusätzliche Felder der Anfrage:
    nur_beispiel  Probelauf: nur der Beispielfall
    fall_index    „Verlorene Welle ansehen“: nur Fall i, mit Spur und mit
                  demselben Seed wie im Einsatz (seed + i + 1)
    referenz      Musterlösung; ihre Schritte auf dem Beispielfall kommen als
                  "referenz_schritte" zurück (Bonusziel Effizienz)
"""

from __future__ import annotations

import random
import traceback

from .ausfuehrung import Lauf, aufruf_text
from .werte import schnappschuss

STANDARD_TEXTE = {
    "variable_fehlt": "Die Station sucht die Variable „{name}“, findet sie aber nicht. Hast du sie umbenannt oder vergessen?",
    "fall_fehler": "Bei diesem Fall ist dein Code mit einem Fehler abgebrochen (Zeile {zeile}).",
    "fall_fehler_station": "Die Station hat {aufruf} aufgerufen. Dabei ist ein Fehler aufgetreten: {art} in Zeile {zeile}.",
    "testdatei_fehler": "Die Testdatei dieser Aufgabe enthält einen Fehler. Bitte der Lehrkraft melden.",
}

ARTEN = ("beispiel", "zufall", "rand")


class VariableFehlt(Exception):
    def __init__(self, name: str):
        super().__init__(name)
        self.name = name


class Fall(dict):
    """Ein Testfall. Ist ein dict, damit Testdateien einfach zugreifen können."""

    @property
    def art(self) -> str:
        return self["art"]

    @property
    def werte(self) -> dict:
        return self["werte"]

    @property
    def eingaben(self) -> list:
        return self["eingaben"]

    @property
    def titel(self) -> str:
        return self["titel"]

    @property
    def aufruf(self) -> dict | None:
        return self.get("aufruf")

    @property
    def argumente(self) -> list:
        return list((self.get("aufruf") or {}).get("argumente", []))


def ruft(funktion: str, *argumente) -> dict:
    """Aufruf durch die Station: ruft("schild", 40) heißt schild(40)."""
    return {"funktion": funktion, "argumente": list(argumente)}


def fall(art: str, werte: dict | None = None, eingaben: list | None = None, titel: str | None = None, **extra) -> Fall:
    if art not in ARTEN:
        raise ValueError(f"Unbekannte Fallart {art!r}, erlaubt: {ARTEN}")
    f = Fall(art=art, werte=dict(werte or {}), eingaben=list(eingaben or []), titel=titel or "")
    f.update(extra)
    return f


def ungefaehr(a: object, b: object, toleranz: float = 0.01) -> bool:
    """Vergleich von Kommazahlen mit Toleranz."""
    try:
        return abs(float(a) - float(b)) <= toleranz  # type: ignore[arg-type]
    except (TypeError, ValueError):
        return False


class TestLauf:
    """Sicht der Testdatei auf einen Durchlauf des Schülercodes."""

    def __init__(self, lauf: Lauf):
        self._lauf = lauf
        self.code: str = lauf.code
        self.ausgabe: str = lauf.ausgabe.text
        self.zeilen: list[str] = [z.rstrip() for z in self.ausgabe.splitlines() if z.strip()]
        self.variablen: dict = lauf.nutzer_variablen()
        self.fehler: dict | None = lauf.fehler
        self.schritte: int = lauf.schritte
        self.eingaben_gelesen: list[str] = lauf.gelesene_eingaben
        self.aufgerufen: bool = lauf.aufgerufen
        self.rueckgabe = lauf.rueckgabe

    def variable(self, name: str):
        if name not in self.variablen:
            raise VariableFehlt(name)
        return self.variablen[name]

    def hat_variable(self, name: str) -> bool:
        return name in self.variablen

    def gibt_aus(self, text: str) -> bool:
        return text in self.ausgabe


def _testmodul(quelltext: str) -> dict:
    namensraum = {
        "__name__": "aufgabentest",
        "fall": fall,
        "ruft": ruft,
        "ungefaehr": ungefaehr,
        "VariableFehlt": VariableFehlt,
    }
    exec(compile(quelltext, "aufgabentest.py", "exec"), namensraum)
    for pflicht in ("faelle", "pruefe"):
        if pflicht not in namensraum:
            raise ValueError(f"Testdatei definiert keine Funktion {pflicht}()")
    return namensraum


def pruefen(anfrage: dict) -> dict:
    """Führt Schülercode mit Visualisierung und allen Testfällen aus."""
    texte = dict(STANDARD_TEXTE)
    texte.update(anfrage.get("texte") or {})
    seed = int(anfrage.get("seed", 0))
    code = anfrage["code"]
    schrittlimit = int(anfrage.get("schrittlimit", 5000))
    zeitlimit = float(anfrage.get("zeitlimit_s", 5.0))

    try:
        modul = _testmodul(anfrage["tests"])
        faelle = list(modul["faelle"](random.Random(seed)))
    except Exception:  # noqa: BLE001
        return {"testfehler": texte["testdatei_fehler"], "testfehler_details": traceback.format_exc()}

    nummeriert = list(enumerate(faelle))
    beispiel_index = next((i for i, f in nummeriert if f.art == "beispiel"), 0)
    beispiel = faelle[beispiel_index] if faelle else fall("beispiel")
    vis_seed = seed
    fall_index = anfrage.get("fall_index")
    if fall_index is not None and 0 <= int(fall_index) < len(faelle):
        # Eine verlorene Welle ansehen: genau dieser Fall, mit seinem Seed
        beispiel_index = int(fall_index)
        beispiel = faelle[beispiel_index]
        nummeriert = [(beispiel_index, beispiel)]
        vis_seed = seed + beispiel_index + 1
    elif anfrage.get("nur_beispiel"):
        # Probelauf im Live-Einsatz: nur der sichtbare Beispielfall
        nummeriert = [(beispiel_index, beispiel)]
    vis = Lauf(
        code,
        bereitgestellt=beispiel.werte,
        eingaben=beispiel.eingaben,
        schrittlimit=schrittlimit,
        zeitlimit_s=zeitlimit,
        aufzeichnen=bool(anfrage.get("spur", True)),
        spur_limit=int(anfrage.get("spur_limit", 800)),
        seed=vis_seed,
        aufruf=beispiel.aufruf,
    ).starten()
    ergebnis = vis.als_dict()
    ergebnis["beispiel"] = _fall_info(beispiel)
    ergebnis["beispiel"]["index"] = beispiel_index
    if anfrage.get("referenz") and fall_index is None:
        ref = Lauf(
            str(anfrage["referenz"]),
            bereitgestellt=beispiel.werte,
            eingaben=beispiel.eingaben,
            schrittlimit=schrittlimit,
            zeitlimit_s=zeitlimit,
            aufzeichnen=False,
            seed=vis_seed,
            aufruf=beispiel.aufruf,
        ).starten()
        if not ref.fehler:
            ergebnis["referenz_schritte"] = ref.schritte

    # Syntaxfehler: Tests ergeben keinen Sinn
    if vis.fehler and vis.fehler["art"] in ("SyntaxError", "IndentationError", "TabError"):
        ergebnis["tests"] = {"faelle": [], "bestanden": False, "zaehler": {}, "nicht_ausgefuehrt": True}
        return ergebnis

    auswertung = []
    zaehler = {art: [0, 0] for art in ARTEN}
    for i, f in nummeriert:
        lauf = Lauf(
            code,
            bereitgestellt=f.werte,
            eingaben=f.eingaben,
            schrittlimit=schrittlimit,
            zeitlimit_s=zeitlimit,
            aufzeichnen=False,
            seed=seed + i + 1,
            aufruf=f.aufruf,
        ).starten()
        tl = TestLauf(lauf)
        meldung = None
        testfehler = None
        if lauf.fehler and lauf.fehler_im_aufruf:
            meldung = texte["fall_fehler_station"].format(aufruf=aufruf_text(f.aufruf), zeile=lauf.fehler.get("zeile") or "?", art=lauf.fehler.get("art", "?"))
        elif lauf.fehler:
            meldung = texte["fall_fehler"].format(zeile=lauf.fehler.get("zeile") or "?")
        else:
            try:
                meldung = modul["pruefe"](f, tl)
            except VariableFehlt as vf:
                meldung = texte["variable_fehlt"].format(name=vf.name)
            except Exception:  # noqa: BLE001
                meldung = texte["testdatei_fehler"]
                testfehler = traceback.format_exc()
        if isinstance(meldung, (list, tuple)):
            meldung = " ".join(str(m) for m in meldung if m) or None
        anzeige = None
        if "anzeige" in modul and not lauf.fehler:
            try:
                anzeige = modul["anzeige"](f, tl)
            except Exception:  # noqa: BLE001 – Anzeige ist optional
                anzeige = None
        bestanden = meldung is None
        zaehler[f.art][1] += 1
        if bestanden:
            zaehler[f.art][0] += 1
        eintrag = _fall_info(f)
        eintrag.update({
            "index": i,
            "bestanden": bestanden,
            "meldung": meldung,
            "ausgabe": tl.ausgabe[:500],
            "schritte": tl.schritte,
            "fehler": lauf.fehler,
            "anzeige": anzeige,
        })
        if f.aufruf and lauf.aufgerufen:
            eintrag["rueckgabe"] = schnappschuss(lauf.rueckgabe)
        if testfehler:
            eintrag["testfehler_details"] = testfehler
        auswertung.append(eintrag)

    ergebnis["tests"] = {
        "faelle": auswertung,
        "bestanden": all(e["bestanden"] for e in auswertung) and bool(auswertung),
        "zaehler": {k: v for k, v in zaehler.items() if v[1] > 0},
    }
    return ergebnis


def _fall_info(f: Fall) -> dict:
    return {
        "art": f.art,
        "titel": f.titel,
        "werte": {n: schnappschuss(w) for n, w in f.werte.items()},
        "eingaben": list(f.eingaben),
        **({"aufruf": aufruf_text(f.aufruf)} if f.aufruf else {}),
    }
