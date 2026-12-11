"""QA 2.1 – Inhaltliche Korrektheit aller Missionen (unabhängige Prüfung).

Aufruf:  python qa/missionen_pruefen.py [--seeds 200] [--json qa/ergebnisse/missionen.json]

Je Mission:
  S  Musterlösung gegen N Seeds (Standard 200)          -> Fehlschlag = Blocker
  H  Hinweisstufe 3 (falls Code) besteht selbst die Tests
  M  Mutationstests (automatisch erzeugte Fehllösungen):
       vergleich   < <-> <=, > <-> >=, == <-> !=
       konstante   jede ganze Zahl +1 / -1 (Schleifengrenzen, Indizes, Werte)
       bereich     range(..., b) -> range(..., b+1) / b-1
       logik       and <-> or
       print       return x -> print(x)            (nur mit Funktionen)
       weglassen   eine Anweisung / ein if-Zweig fehlt (Randfälle)
       fest        Werte des Beispielfalls fest eingetragen (abgeschrieben)
     Überlebende Mutanten = Tests zu schwach (Befund, nach Sichtung).
  A  Alternative richtige Lösungen (automatisch umgebaut) müssen bestehen:
       umbenennen  Parameter und lokale Variablen in Funktionen umbenannt
       while       for i in range(...) -> while-Schleife
       zwischen    Zwischenvariable vor Zuweisung/return
       format      zusätzliche Kommentare und Leerzeilen
  L  Schrittlimit: höchster Schrittverbrauch der Musterlösung / Limit
  K  Lernreihenfolge: verwendete Konzepte (ast) gegen die Einführung im Kapitel

Ausgabe: Tabelle je Mission + Problemliste; Exit-Code 1 bei Blockern/Schweren.
"""

from __future__ import annotations

import argparse
import ast
import copy
import json
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(WURZEL / "python"))
sys.path.insert(0, str(WURZEL / "tools"))

from pep8_runtime import ausfuehren  # noqa: E402
from inhalte_pruefen import ersetze  # noqa: E402

CODE_TYPEN = {"reparatur", "veraendern", "schreiben", "parsons"}
MUTANTEN_SEEDS = (7919, 15838, 4242, 31337)

# ----------------------------------------------------------- Lernreihenfolge
# Kapitel, in dem ein Konzept laut kapitel.json ("python") eingeführt wird.
KONZEPT_KAPITEL = {
    "print": 0, "kommentar": 0, "text": 0,
    "variable": 1, "rechnen": 1, "int()": 1, "float()": 1, "str()": 1, "input()": 1, "f-string": 1,
    "vergleich": 2, "if": 2, "and/or/not": 2, "bool": 2,
    "for": 3, "while": 3, "range()": 3, "+=": 3,
    "liste": 4, "index": 4, "len()": 4, "append": 4, "in": 4, "slicing": 4,
    "def": 5, "return": 5,
    "split": 6, "lower": 6, "strip": 6, "replace": 6, "startswith": 6,
    "try/except": 7,
}
# Nie (ausdrücklich) eingeführt – jede Verwendung ist ein Vorgriff oder braucht eine Erklärung.
NIE_EINGEFUEHRT = {
    "dict", "tuple", "set", "lambda", "comprehension", "import", "class", "global",
    "break", "continue", "is", "with", "yield", "assert", "raise", "finally",
}
BEKANNTE_BUILTINS = {"print", "int", "float", "str", "input", "range", "len", "bool", "type"}


def konzepte(code: str) -> set[str]:
    try:
        baum = ast.parse(code)
    except SyntaxError:
        return set()
    k: set[str] = set()
    if "#" in code:
        k.add("kommentar")
    for n in ast.walk(baum):
        if isinstance(n, ast.Assign) or isinstance(n, ast.AnnAssign):
            k.add("variable")
        elif isinstance(n, ast.AugAssign):
            k.add("+=")
        elif isinstance(n, ast.BinOp):
            k.add("rechnen")
        elif isinstance(n, ast.JoinedStr):
            k.add("f-string")
        elif isinstance(n, ast.Compare):
            for op in n.ops:
                if isinstance(op, (ast.In, ast.NotIn)):
                    k.add("in")
                elif isinstance(op, (ast.Is, ast.IsNot)):
                    k.add("is")
                else:
                    k.add("vergleich")
        elif isinstance(n, (ast.If, ast.IfExp)):
            k.add("if")
        elif isinstance(n, (ast.BoolOp,)) or (isinstance(n, ast.UnaryOp) and isinstance(n.op, ast.Not)):
            k.add("and/or/not")
        elif isinstance(n, ast.Constant) and isinstance(n.value, bool):
            k.add("bool")
        elif isinstance(n, ast.For):
            k.add("for")
        elif isinstance(n, ast.While):
            k.add("while")
        elif isinstance(n, ast.List):
            k.add("liste")
        elif isinstance(n, ast.Subscript):
            k.add("slicing" if isinstance(n.slice, ast.Slice) else "index")
        elif isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)):
            k.add("def")
        elif isinstance(n, ast.Return):
            k.add("return")
        elif isinstance(n, ast.Try):
            k.add("try/except")
            if n.finalbody:
                k.add("finally")
        elif isinstance(n, ast.Dict):
            k.add("dict")
        elif isinstance(n, ast.Tuple) and not isinstance(getattr(n, "_eltern", None), ast.Subscript):
            k.add("tuple")
        elif isinstance(n, ast.Set):
            k.add("set")
        elif isinstance(n, ast.Lambda):
            k.add("lambda")
        elif isinstance(n, (ast.ListComp, ast.DictComp, ast.SetComp, ast.GeneratorExp)):
            k.add("comprehension")
        elif isinstance(n, (ast.Import, ast.ImportFrom)):
            k.add("import")
        elif isinstance(n, ast.ClassDef):
            k.add("class")
        elif isinstance(n, (ast.Global, ast.Nonlocal)):
            k.add("global")
        elif isinstance(n, ast.Break):
            k.add("break")
        elif isinstance(n, ast.Continue):
            k.add("continue")
        elif isinstance(n, ast.With):
            k.add("with")
        elif isinstance(n, ast.Raise):
            k.add("raise")
        elif isinstance(n, ast.Assert):
            k.add("assert")
        elif isinstance(n, ast.Call):
            if isinstance(n.func, ast.Name):
                name = n.func.id
                if name in ("print", "int", "float", "str", "input", "range", "len"):
                    k.add("print" if name == "print" else f"{name}()")
                else:
                    k.add(f"aufruf:{name}")
            elif isinstance(n.func, ast.Attribute):
                k.add(f"methode:{n.func.attr}")
    # Methoden auf bekannte Namen abbilden
    for m in [x for x in k if x.startswith("methode:")]:
        name = m.split(":", 1)[1]
        if name in KONZEPT_KAPITEL:
            k.add(name)
    return k


def vorgriffe(code: str, kapitel: int, eigene_funktionen: set[str], bereitgestellt: set[str]) -> list[str]:
    gefunden = []
    for c in sorted(konzepte(code)):
        if c in NIE_EINGEFUEHRT:
            gefunden.append(f"{c} (nie eingeführt)")
        elif c in KONZEPT_KAPITEL:
            if KONZEPT_KAPITEL[c] > kapitel:
                gefunden.append(f"{c} (erst Kapitel {KONZEPT_KAPITEL[c]})")
        elif c.startswith("aufruf:"):
            name = c.split(":", 1)[1]
            if name not in eigene_funktionen and name not in bereitgestellt and name not in BEKANNTE_BUILTINS:
                gefunden.append(f"{name}() (eingebaute Funktion, nicht in kapitel.json)")
        elif c.startswith("methode:"):
            name = c.split(":", 1)[1]
            if name not in KONZEPT_KAPITEL:
                gefunden.append(f".{name}() (Methode, nicht in kapitel.json)")
            elif KONZEPT_KAPITEL[name] > kapitel:
                gefunden.append(f".{name}() (erst Kapitel {KONZEPT_KAPITEL[name]})")
    return gefunden


def definierte_funktionen(code: str) -> set[str]:
    try:
        return {n.name for n in ast.walk(ast.parse(code)) if isinstance(n, ast.FunctionDef)}
    except SyntaxError:
        return set()


# ---------------------------------------------------------------- Mutanten
class _Zaehler(ast.NodeVisitor):
    """Zählt Mutationsstellen in einer festen Reihenfolge."""

    def __init__(self):
        self.stellen: list[tuple[str, int]] = []

    def generic_visit(self, node):
        if isinstance(node, ast.Compare):
            for i, op in enumerate(node.ops):
                if type(op) in VERGLEICH_TAUSCH:
                    self.stellen.append(("vergleich", id(node) * 100 + i))
        if isinstance(node, ast.Constant) and type(node.value) is int:
            self.stellen.append(("konstante+", id(node)))
            self.stellen.append(("konstante-", id(node)))
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == "range" and node.args:
            self.stellen.append(("bereich+", id(node)))
            self.stellen.append(("bereich-", id(node)))
        if isinstance(node, ast.BoolOp):
            self.stellen.append(("logik", id(node)))
        if isinstance(node, ast.Return) and node.value is not None:
            self.stellen.append(("print", id(node)))
        for feld in ("body", "orelse"):
            liste = getattr(node, feld, None)
            if isinstance(liste, list) and liste and isinstance(liste[0], ast.stmt):
                for i in range(len(liste)):
                    self.stellen.append((f"weglassen:{feld}", id(node) * 1000 + i))
        super().generic_visit(node)


VERGLEICH_TAUSCH = {ast.Lt: ast.LtE, ast.LtE: ast.Lt, ast.Gt: ast.GtE, ast.GtE: ast.Gt, ast.Eq: ast.NotEq, ast.NotEq: ast.Eq}


def mutanten(code: str) -> list[tuple[str, str, int]]:
    """Liefert (art, code, zeile) für jede einzelne Mutation."""
    try:
        basis = ast.parse(code)
    except SyntaxError:
        return []
    ergebnis = []
    # Reihenfolge der Stellen über einen frischen Baum ermitteln, dann je Stelle neu parsen
    anzahl = _stellen_zaehlen(basis)
    for nummer in range(anzahl):
        baum = ast.parse(code)
        m = _Mutierer(nummer)
        neu = m.visit(baum)
        if m.art is None:
            continue
        ast.fix_missing_locations(neu)
        try:
            text = ast.unparse(neu)
        except Exception:  # noqa: BLE001
            continue
        if text.strip() == ast.unparse(ast.parse(code)).strip():
            continue
        ergebnis.append((m.art, text + "\n", m.zeile))
    return ergebnis


def _stellen_zaehlen(baum) -> int:
    m = _Mutierer(-1)
    m.visit(copy.deepcopy(baum))
    return m.zaehler


class _Mutierer(ast.NodeTransformer):
    def __init__(self, ziel: int):
        self.ziel = ziel
        self.zaehler = 0
        self.art: str | None = None
        self.zeile = 0

    def _treffer(self, art: str, node) -> bool:
        nr = self.zaehler
        self.zaehler += 1
        if nr == self.ziel:
            self.art = art
            self.zeile = getattr(node, "lineno", 0)
            return True
        return False

    def visit_Compare(self, node):
        self.generic_visit(node)
        for i, op in enumerate(node.ops):
            if type(op) in VERGLEICH_TAUSCH and self._treffer("vergleich", node):
                node.ops[i] = VERGLEICH_TAUSCH[type(op)]()
        return node

    def visit_Constant(self, node):
        if type(node.value) is int:
            if self._treffer("konstante", node):
                return ast.copy_location(ast.Constant(node.value + 1), node)
            if self._treffer("konstante", node):
                return ast.copy_location(ast.Constant(node.value - 1), node)
        return node

    def visit_Call(self, node):
        self.generic_visit(node)
        if isinstance(node.func, ast.Name) and node.func.id == "range" and node.args:
            ende = 1 if len(node.args) >= 2 else 0
            for delta in (1, -1):
                if self._treffer("bereich", node):
                    node.args[ende] = ast.BinOp(node.args[ende], ast.Add() if delta > 0 else ast.Sub(), ast.Constant(1))
        return node

    def visit_BoolOp(self, node):
        self.generic_visit(node)
        if self._treffer("logik", node):
            node.op = ast.Or() if isinstance(node.op, ast.And) else ast.And()
        return node

    def visit_Return(self, node):
        self.generic_visit(node)
        if node.value is not None and self._treffer("print", node):
            return ast.copy_location(ast.Expr(ast.Call(ast.Name("print", ast.Load()), [node.value], [])), node)
        return node

    def generic_visit(self, node):
        for feld in ("body", "orelse"):
            liste = getattr(node, feld, None)
            if isinstance(liste, list) and liste and isinstance(liste[0], ast.stmt):
                for i in range(len(liste)):
                    if self._treffer("weglassen", liste[i]):
                        if feld == "orelse":
                            liste[i] = ast.copy_location(ast.Pass(), liste[i])
                        else:
                            liste[i] = ast.copy_location(ast.Pass(), liste[i])
        return super().generic_visit(node)


def fest_eingetragen(mission: dict, tests: str, loesung: str) -> str | None:
    """Mutant „abgeschrieben“: alle Ergebnisse des Beispielfalls als feste Werte."""
    erg = ausfuehren({"code": loesung, "tests": tests, "seed": 7919, "spur": False,
                      "schrittlimit": int(mission.get("schrittlimit", 3000))})
    funktionen = definierte_funktionen(loesung)
    station = erg.get("station")
    zeilen: list[str] = []
    bereit = set((erg.get("beispiel") or {}).get("werte", {}).keys())
    for name, snap in (erg.get("variablen") or {}).items():
        if name in bereit or name in funktionen or snap.get("t") in ("function", "module"):
            continue
        r = snap.get("r")
        if r is None:
            continue
        try:
            ast.literal_eval(r)
        except Exception:  # noqa: BLE001
            continue
        zeilen.append(f"{name} = {r}")
    if station and station.get("aufruf"):
        fname = station["aufruf"].split("(")[0]
        rueck = (station.get("rueckgabe") or {}).get("r", "None")
        zeilen.append(f"def {fname}(*argumente):\n    return {rueck}")
    ausgabe = erg.get("ausgabe", "")
    if ausgabe:
        zeilen.append(f"print({ausgabe.rstrip(chr(10))!r})")
    return "\n".join(zeilen) + "\n" if zeilen else None


# ---------------------------------------------------- Alternative Lösungen
class _Umbenenner(ast.NodeTransformer):
    def visit_FunctionDef(self, node):
        lokale = {a.arg for a in node.args.args}
        for n in ast.walk(node):
            if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Store):
                lokale.add(n.id)
        global_namen = set()
        for n in ast.walk(node):
            if isinstance(n, (ast.Global, ast.Nonlocal)):
                global_namen |= set(n.names)
        lokale -= global_namen
        abb = {name: f"{name}_neu" for name in lokale}
        for a in node.args.args:
            a.arg = abb.get(a.arg, a.arg)
        for n in ast.walk(node):
            if isinstance(n, ast.Name) and n.id in abb:
                n.id = abb[n.id]
        return node


class _ForZuWhile(ast.NodeTransformer):
    def __init__(self):
        self.geaendert = False

    def visit_For(self, node):
        self.generic_visit(node)
        if not (isinstance(node.iter, ast.Call) and isinstance(node.iter.func, ast.Name) and node.iter.func.id == "range"
                and isinstance(node.target, ast.Name) and not node.orelse and 1 <= len(node.iter.args) <= 3):
            return node
        if any(isinstance(n, (ast.Continue, ast.Break)) for n in ast.walk(node)):
            return node
        a = node.iter.args
        start, stop, step = (ast.Constant(0), a[0], ast.Constant(1)) if len(a) == 1 else (a[0], a[1], a[2] if len(a) == 3 else ast.Constant(1))
        if len(a) == 3 and not (isinstance(step, ast.Constant) or (isinstance(step, ast.UnaryOp) and isinstance(step.operand, ast.Constant))):
            return node
        negativ = (isinstance(step, ast.UnaryOp)) or (isinstance(step, ast.Constant) and step.value < 0)
        var = node.target.id
        ende = f"_ende_{var}"
        self.geaendert = True
        return [
            ast.Assign([ast.Name(ende, ast.Store())], stop),
            ast.Assign([ast.Name(var, ast.Store())], start),
            ast.While(ast.Compare(ast.Name(var, ast.Load()), [ast.Gt() if negativ else ast.Lt()], [ast.Name(ende, ast.Load())]),
                      [*node.body, ast.AugAssign(ast.Name(var, ast.Store()), ast.Add(), step)], []),
        ]


class _Zwischen(ast.NodeTransformer):
    def __init__(self):
        self.n = 0

    def _block(self, liste):
        neu = []
        for s in liste:
            if isinstance(s, ast.Return) and s.value is not None and not isinstance(s.value, (ast.Name, ast.Constant)):
                self.n += 1
                name = f"ergebnis_{self.n}"
                neu.append(ast.Assign([ast.Name(name, ast.Store())], s.value))
                neu.append(ast.Return(ast.Name(name, ast.Load())))
            else:
                neu.append(s)
        return neu

    def generic_visit(self, node):
        super().generic_visit(node)
        for feld in ("body", "orelse", "finalbody"):
            liste = getattr(node, feld, None)
            if isinstance(liste, list) and liste and isinstance(liste[0], ast.stmt):
                setattr(node, feld, self._block(liste))
        return node


def alternativen(code: str) -> list[tuple[str, str]]:
    erg = []
    try:
        ast.parse(code)
    except SyntaxError:
        return erg
    baum = _Umbenenner().visit(ast.parse(code))
    if ast.unparse(baum) != ast.unparse(ast.parse(code)):
        erg.append(("umbenennen", ast.unparse(ast.fix_missing_locations(baum)) + "\n"))
    t = _ForZuWhile()
    baum = t.visit(ast.parse(code))
    if t.geaendert:
        erg.append(("while", ast.unparse(ast.fix_missing_locations(baum)) + "\n"))
    z = _Zwischen()
    baum = z.visit(ast.parse(code))
    if z.n:
        erg.append(("zwischen", ast.unparse(ast.fix_missing_locations(baum)) + "\n"))
    zeilen = code.rstrip("\n").split("\n")
    formatiert = ["# Alternative mit eigenen Kommentaren", ""]
    for z_ in zeilen:
        formatiert.append(z_ + ("  # Schritt" if z_.strip() and not z_.strip().startswith("#") and not z_.rstrip().endswith(":") else ""))
    erg.append(("format", "\n".join(formatiert) + "\n\n"))
    return erg


# ------------------------------------------------------------------- Lauf
def testlauf(code: str, tests: str, seed: int, mission: dict) -> dict:
    return ausfuehren({
        "code": code, "tests": tests, "seed": seed, "spur": False,
        "schrittlimit": int(mission.get("schrittlimit", 3000)),
        "zeitlimit_s": float(mission.get("zeitlimit_s", 4.0)),
    })


def besteht(erg: dict) -> bool:
    return bool(erg.get("tests", {}).get("bestanden"))


def missionen_laden(sprachen: list[str]):
    for s in sprachen:
        basis = WURZEL / "content" / s
        sprache = json.loads((basis / "sprache.json").read_text("utf-8"))
        ordner_liste = sprache.get("kapitel") or sorted(p.name for p in basis.iterdir() if p.is_dir())
        for eintrag in ordner_liste:
            ordner = basis / (eintrag if isinstance(eintrag, str) else eintrag.get("ordner", ""))
            if not (ordner / "kapitel.json").exists():
                continue
            kap = json.loads((ordner / "kapitel.json").read_text("utf-8"))
            if kap.get("geplant"):
                continue
            for mid in list(kap.get("missionen", [])) + list(kap.get("varianten", [])):
                datei = ordner / "missionen" / f"{mid}.json"
                if not datei.exists():
                    continue
                roh = json.loads(datei.read_text("utf-8"))
                m = ersetze(roh, roh.get("bezeichner", {}))
                tests = None
                if m.get("tests"):
                    tests = ersetze((ordner / m["tests"]).read_text("utf-8"), roh.get("bezeichner", {}))
                yield s, kap, m, tests


def mission_pruefen(s: str, kap: dict, m: dict, tests: str | None, seeds: int, mit_mutanten: bool) -> dict:
    nummer = int(kap.get("nummer", 0))
    kapitel_eff = 8 if nummer == 99 else nummer
    r = {"sprache": s, "kapitel": nummer, "id": m["id"], "typ": m.get("typ"), "modus": m.get("modus", "simulator"),
         "primm": m.get("primm_phase"), "probleme": [], "mutanten": {}, "ueberlebende": [], "alternativen": {},
         "vorgriffe": {}}
    loesung = m.get("musterloesung", "")
    bereit = {b.get("name") for b in m.get("bereitgestellt", []) if isinstance(b, dict)}

    # K – Lernreihenfolge
    quellen = {"startcode": m.get("startcode", ""), "musterloesung": loesung}
    if m.get("vorhersage", {}).get("code"):
        quellen["vorhersage"] = m["vorhersage"]["code"]
    for i, h in enumerate(m.get("hinweise", []), 1):
        try:
            ast.parse(h)
            if any(c in h for c in "=()") and "\n" in h or h.strip().startswith(("def ", "for ", "if ", "while ", "print(")):
                quellen[f"hinweis{i}"] = h
        except SyntaxError:
            pass
    eigene = definierte_funktionen(loesung) | definierte_funktionen(m.get("startcode", ""))
    auftrag = m.get("auftrag", "")
    for wo, code in quellen.items():
        v = vorgriffe(code, kapitel_eff, eigene, bereit)
        # Ein Konzept, das der Auftrag selbst mit Beispiel einführt, ist kein Vorgriff
        # (z. B. „Tipp: round(wert, 1) rundet …“, „prüfst du mit is None“).
        erklaert = [x for x in v if (x.split(" ")[0].rstrip("()").lstrip(".") + ("(" if "()" in x.split(" ")[0] else "")) in auftrag
                    or (x.startswith("is ") and " is None" in auftrag)]
        if erklaert:
            r.setdefault("im_auftrag_eingefuehrt", {})[wo] = erklaert
        v = [x for x in v if x not in erklaert]
        if v:
            r["vorgriffe"][wo] = v

    if m.get("typ") not in CODE_TYPEN or not tests:
        return r

    # S – Musterlösung gegen viele Seeds
    max_schritte = 0
    fehlschlaege = []
    for k in range(seeds):
        seed = 1 + k * 7919
        erg = testlauf(loesung, tests, seed, m)
        if "testfehler" in erg:
            r["probleme"].append(("blocker", f"Testdatei fehlerhaft (Seed {seed})"))
            return r
        for f in erg.get("tests", {}).get("faelle", []):
            max_schritte = max(max_schritte, f.get("schritte", 0))
            if f.get("testfehler_details"):
                r["probleme"].append(("blocker", f"Testdatei wirft Ausnahme (Seed {seed}): {f['testfehler_details'].strip().splitlines()[-1]}"))
        if not besteht(erg):
            meld = [f.get("meldung") for f in erg.get("tests", {}).get("faelle", []) if not f.get("bestanden")]
            fehlschlaege.append((seed, meld[:1], erg.get("fehler")))
    r["seeds"] = seeds
    r["seed_fehler"] = len(fehlschlaege)
    if fehlschlaege:
        r["probleme"].append(("blocker", f"Musterlösung scheitert bei {len(fehlschlaege)}/{seeds} Seeds, z. B. {fehlschlaege[0]}"))

    # L – Schrittlimit
    limit = int(m.get("schrittlimit", 3000))
    r["schritte_max"] = max_schritte
    r["schrittlimit"] = limit
    if max_schritte > limit * 0.5:
        r["probleme"].append(("mittel", f"Musterlösung braucht bis zu {max_schritte} von {limit} Schritten (>50 %)"))

    # H – Hinweisstufe 3
    hinweise = m.get("hinweise", [])
    if m.get("typ") != "parsons" and len(hinweise) == 3:
        h3 = hinweise[-1]
        try:
            ast.parse(h3)
            kandidat = h3 if h3.rstrip().endswith("\n") else h3 + "\n"
            # Hinweis 3 ist oft nur der Kern; mit dem Startcode-Rest ergänzt prüfen
            if not all(besteht(testlauf(kandidat, tests, sd, m)) for sd in MUTANTEN_SEEDS):
                r["hinweis3_allein"] = False
            else:
                r["hinweis3_allein"] = True
        except SyntaxError:
            r["hinweis3_allein"] = None

    if not mit_mutanten:
        return r

    # M – Mutanten
    liste = mutanten(loesung)
    fest = fest_eingetragen(m, tests, loesung)
    if fest:
        liste.append(("fest", fest, 0))
    for art, code, zeile in liste:
        stat = r["mutanten"].setdefault(art, [0, 0])
        stat[1] += 1
        ueberlebt = all(besteht(testlauf(code, tests, sd, m)) for sd in MUTANTEN_SEEDS)
        if ueberlebt:
            r["ueberlebende"].append({"art": art, "zeile": zeile, "code": code})
        else:
            stat[0] += 1

    # A – Alternativen
    for art, code in alternativen(loesung):
        ok = all(besteht(testlauf(code, tests, 1 + k * 7919, m)) for k in range(20))
        r["alternativen"][art] = ok
        if not ok:
            erg = testlauf(code, tests, 1, m)
            meld = [f.get("meldung") for f in erg.get("tests", {}).get("faelle", []) if not f.get("bestanden")]
            r["probleme"].append(("schwer", f"Alternative richtige Lösung ({art}) wird abgelehnt: {meld[:1]} {erg.get('fehler')}"))
            r.setdefault("abgelehnte_alternativen", []).append({"art": art, "code": code})
    return r


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser()
    ap.add_argument("--seeds", type=int, default=200)
    ap.add_argument("--sprache", action="append")
    ap.add_argument("--ohne-mutanten", action="store_true")
    ap.add_argument("--json", default=str(WURZEL / "qa" / "ergebnisse" / "missionen.json"))
    ap.add_argument("--nur")
    args = ap.parse_args()
    index = json.loads((WURZEL / "content" / "index.json").read_text("utf-8"))
    sprachen = args.sprache or [x["code"] for x in index["sprachen"]]
    ergebnisse = []
    for s, kap, m, tests in missionen_laden(sprachen):
        if args.nur and args.nur not in m["id"]:
            continue
        r = mission_pruefen(s, kap, m, tests, args.seeds, not args.ohne_mutanten)
        ergebnisse.append(r)
        mut = sum(v[1] for v in r["mutanten"].values())
        tot = sum(v[0] for v in r["mutanten"].values())
        alt = "".join("✓" if ok else "✗" for ok in r["alternativen"].values())
        print(f"{s} {r['id']:<40} {r['typ']:<16} seeds:{r.get('seed_fehler', '-')!s:>3} "
              f"mut:{tot:>3}/{mut:<3} alt:{alt:<5} schr:{r.get('schritte_max', '-')}/{r.get('schrittlimit', '-')}"
              + (f"  vorgriff:{sum(len(v) for v in r['vorgriffe'].values())}" if r["vorgriffe"] else ""))
    Path(args.json).parent.mkdir(parents=True, exist_ok=True)
    Path(args.json).write_text(json.dumps(ergebnisse, ensure_ascii=False, indent=1), "utf-8")
    schlimm = [(r["id"], p) for r in ergebnisse for p in r["probleme"] if p[0] in ("blocker", "schwer")]
    print(f"\nMissionen: {len(ergebnisse)}; Blocker/Schwer: {len(schlimm)}")
    for mid, (stufe, text) in schlimm:
        print(f"  [{stufe}] {mid}: {text}")
    return 1 if schlimm else 0


if __name__ == "__main__":
    sys.exit(main())
