"""Führt Schülercode aus und zeichnet dabei eine Ausführungsspur auf.

Ausführungsmodell: erst ausführen, dann abspielen. Der Code läuft hier
vollständig durch; sys.settrace hält jede Zeile mit einem Schnappschuss der
Variablen fest. Das Spiel spielt diese Spur danach als Animation ab.

Schutz vor Endlosschleifen:
  * Schrittlimit (Zeilen im Schülercode), konfigurierbar pro Aufgabe
  * weiches Zeitlimit, im Tracer geprüft
  * hartes Zeitlimit außerhalb von Python (Web Worker wird beendet bzw.
    Prozess abgebrochen), falls der Tracer nicht mehr zum Zug kommt
"""

from __future__ import annotations

import ast
import builtins
import copy
import linecache
import random
import sys
import time

from . import fehler as fehlermodul
from .werte import namensraum_schnappschuss, schnappschuss

DATEINAME = fehlermodul.DATEINAME

# Module, die Schülercode importieren darf. Alles andere wird freundlich
# abgelehnt (js, pyodide, Netzwerk, sys, os …). Das ist kein Sicherheitsnetz
# im strengen Sinn, sondern hält die Aufgaben fair und die Spur intakt.
ERLAUBTE_MODULE = {
    "math", "random", "time", "string", "statistics", "datetime",
    "collections", "itertools", "functools", "this", "decimal",
    "fractions", "copy", "json", "re", "textwrap", "operator",
}

# Namen, die Schülercode nicht verwenden darf. Über sie ließe sich der
# Testrahmen erreichen (Punkte erschleichen) oder die Importsperre umgehen.
# Keiner davon wird im Spiel gelehrt. (QA-Befund S-01)
GESPERRTE_NAMEN = {
    "eval", "exec", "compile", "getattr", "setattr", "delattr", "vars",
    "globals", "locals", "open", "breakpoint", "memoryview", "help",
}


class _Vorbereiter(ast.NodeTransformer):
    """Prüft und vereinfacht den Schülercode vor dem Ausführen.

    * Gesperrte Namen und Attribute mit doppeltem Unterstrich -> Fehler
      `gesperrt` (QA-Befund S-01).
    * `except:` und `except BaseException` werden zu `except Exception`.
      Sonst fängt Schülercode den Abbruch durch das Schrittlimit ab, Python
      schaltet das Tracing ab, und der Lauf hängt (QA-Befund S-02).
    """

    def __init__(self) -> None:
        self.verstoss: tuple[str, int] | None = None

    def _melde(self, name: str, node: ast.AST) -> None:
        if self.verstoss is None:
            self.verstoss = (name, getattr(node, "lineno", 0) or 0)

    def visit_Name(self, node: ast.Name) -> ast.AST:
        if node.id in GESPERRTE_NAMEN or (node.id.startswith("__") and node.id != "__name__"):
            self._melde(node.id, node)
        return node

    def visit_Attribute(self, node: ast.Attribute) -> ast.AST:
        if node.attr.startswith("__") and node.attr.endswith("__"):
            self._melde("." + node.attr, node)
        return self.generic_visit(node)

    def visit_ExceptHandler(self, node: ast.ExceptHandler) -> ast.AST:
        self.generic_visit(node)
        exception = ast.Name("Exception", ast.Load())
        if node.type is None:
            node.type = ast.copy_location(exception, node)
        elif isinstance(node.type, ast.Name) and node.type.id == "BaseException":
            node.type = ast.copy_location(exception, node.type)
        elif isinstance(node.type, ast.Tuple):
            node.type.elts = [ast.copy_location(ast.Name("Exception", ast.Load()), e)
                              if isinstance(e, ast.Name) and e.id == "BaseException" else e
                              for e in node.type.elts]
        return node


def vorbereiten(quelltext: str):
    """Liefert (Codeobjekt, None) oder (None, Verstoß als (name, zeile)).
    Syntaxfehler werden als SyntaxError weitergereicht."""
    baum = ast.parse(quelltext, DATEINAME, "exec")
    v = _Vorbereiter()
    baum = v.visit(baum)
    if v.verstoss:
        return None, v.verstoss
    ast.fix_missing_locations(baum)
    return compile(baum, DATEINAME, "exec"), None


AUSGABE_MAX_ZEICHEN = 20_000
AUSGABE_MAX_ZEILEN = 500


class Abbruch(BaseException):
    """Abbruch durch Schritt- oder Zeitlimit.

    Erbt von BaseException, damit `except Exception:` im Schülercode
    den Abbruch nicht verschluckt.
    """

    def __init__(self, grund: str):
        super().__init__(grund)
        self.grund = grund


class ImportGesperrt(ImportError):
    gesperrt = True


class Ausgabe:
    """Ersetzt sys.stdout und begrenzt die Ausgabe."""

    def __init__(self) -> None:
        self._teile: list[str] = []
        self.zeichen = 0
        self.zeilen = 0
        self.gekuerzt = False

    def write(self, text: str) -> int:
        if self.gekuerzt:
            return len(text)
        rest = AUSGABE_MAX_ZEICHEN - self.zeichen
        if len(text) > rest:
            text = text[:rest]
            self.gekuerzt = True
        neue_zeilen = text.count("\n")
        if self.zeilen + neue_zeilen > AUSGABE_MAX_ZEILEN:
            erlaubt = AUSGABE_MAX_ZEILEN - self.zeilen
            stuecke = text.split("\n")
            text = "\n".join(stuecke[: erlaubt + 1])
            neue_zeilen = erlaubt
            self.gekuerzt = True
        self._teile.append(text)
        self.zeichen += len(text)
        self.zeilen += neue_zeilen
        return len(text)

    def flush(self) -> None:
        pass

    @property
    def text(self) -> str:
        return "".join(self._teile)


class Lauf:
    """Ein einzelner Durchlauf des Schülercodes."""

    def __init__(
        self,
        code: str,
        bereitgestellt: dict | None = None,
        eingaben: list | None = None,
        schrittlimit: int = 5000,
        zeitlimit_s: float = 5.0,
        aufzeichnen: bool = True,
        spur_limit: int = 800,
        seed: int | None = None,
        aufruf: dict | None = None,
    ) -> None:
        self.code = code
        self.bereitgestellt = dict(bereitgestellt or {})
        self.eingaben = [str(e) for e in (eingaben or [])]
        self.schrittlimit = schrittlimit
        self.zeitlimit_s = zeitlimit_s
        self.aufzeichnen = aufzeichnen
        self.spur_limit = spur_limit
        self.seed = seed
        # Aufruf durch die Station (ab Kapitel 5): {"funktion": name, "argumente": [...]}
        self.aufruf = dict(aufruf) if aufruf else None
        self.aufgerufen = False
        self.rueckgabe: object = None
        self._im_stationsaufruf = False
        self.fehler_im_aufruf = False
        self.parameter: dict = {}

        self.ausgabe = Ausgabe()
        self.spur: list[dict] = []
        self.spur_gekuerzt = False
        self.schritte = 0
        self.gelesene_eingaben: list[str] = []
        self.fehler: dict | None = None
        self.namensraum: dict = {}
        self.import_this = False
        self._frist = 0.0
        self._letzte_zeile: int | None = None
        self._offene_eingabe: str | None = None
        self._ausblenden: set[str] = set()

    # ------------------------------------------------------------ Builtins
    def _input(self, aufforderung: object = "") -> str:
        if aufforderung != "":
            self.ausgabe.write(str(aufforderung))
        if not self.eingaben:
            raise EOFError("Kein Funkspruch mehr in der Leitung (input() ohne weitere Eingabe).")
        wert = self.eingaben.pop(0)
        self.ausgabe.write(wert + "\n")
        self.gelesene_eingaben.append(wert)
        self._offene_eingabe = wert
        return wert

    def _import(self, name, globals=None, locals=None, fromlist=(), level=0):
        basis = name.split(".")[0]
        if level != 0 or basis not in ERLAUBTE_MODULE:
            fehler = ImportGesperrt(f"Das Modul '{name}' ist auf der Station nicht verfügbar.")
            fehler.name = name
            raise fehler
        if basis == "this":
            self.import_this = True
            sys.modules.pop("this", None)  # damit der Zen bei jedem Lauf erscheint
        return builtins.__import__(name, globals, locals, fromlist, level)

    def _beenden(self, *args) -> None:
        raise SystemExit(*args)

    # ------------------------------------------------------------- Tracer
    def _stapel(self, frame) -> list[dict]:
        rahmen = []
        f = frame
        while f is not None:
            if f.f_code.co_filename == DATEINAME:
                if f.f_code.co_name == "<module>":
                    variablen = namensraum_schnappschuss(f.f_globals, self._ausblenden)
                    rahmen.append({"name": "<modul>", "zeile": f.f_lineno, "v": variablen})
                else:
                    variablen = namensraum_schnappschuss(dict(f.f_locals), set())
                    rahmen.append({"name": f.f_code.co_name, "zeile": f.f_lineno, "v": variablen})
            f = f.f_back
        rahmen.reverse()  # Modul zuerst, innerster Aufruf zuletzt
        if self._im_stationsaufruf and (not rahmen or rahmen[0]["name"] != "<modul>"):
            # Die Station ruft die Funktion auf, nachdem das Hauptprogramm
            # durchgelaufen ist. Das Hauptprogramm bleibt sichtbar.
            rahmen.insert(0, {"name": "<modul>", "zeile": 0, "v": namensraum_schnappschuss(self.namensraum, self._ausblenden)})
        return rahmen

    def _aufnehmen(self, frame, ereignis: str, extra: dict | None = None) -> None:
        if not self.aufzeichnen:
            return
        if len(self.spur) >= self.spur_limit:
            self.spur_gekuerzt = True
            return
        schritt = {
            "e": ereignis,
            "z": frame.f_lineno,
            "st": self._stapel(frame),
            "o": self.ausgabe.zeichen,
        }
        if self._offene_eingabe is not None:
            schritt["in"] = self._offene_eingabe
            self._offene_eingabe = None
        if extra:
            schritt.update(extra)
        self.spur.append(schritt)

    def _global_trace(self, frame, ereignis, arg):
        if frame.f_code.co_filename != DATEINAME:
            return None
        if ereignis == "call" and frame.f_code.co_name != "<module>":
            self._aufnehmen(frame, "aufruf", {"fn": frame.f_code.co_name})
        return self._lokal_trace

    def _lokal_trace(self, frame, ereignis, arg):
        if ereignis == "line":
            self.schritte += 1
            self._letzte_zeile = frame.f_lineno
            if self.schritte > self.schrittlimit:
                raise Abbruch("schrittlimit")
            if self.schritte & 255 == 0 and time.monotonic() > self._frist:
                raise Abbruch("zeitlimit")
            self._aufnehmen(frame, "zeile")
        elif ereignis == "return" and frame.f_code.co_name != "<module>":
            self._aufnehmen(frame, "rueckgabe", {"fn": frame.f_code.co_name, "rw": schnappschuss(arg)})
        return self._lokal_trace

    # ---------------------------------------------------------- Ausführen
    def starten(self) -> "Lauf":
        quelltext = self.code if self.code.endswith("\n") else self.code + "\n"
        linecache.cache[DATEINAME] = (len(quelltext), None, quelltext.splitlines(True), DATEINAME)
        try:
            code_obj, verstoss = vorbereiten(quelltext)
        except SyntaxError as exc:
            self.fehler = fehlermodul.analysiere(exc)
            return self
        except (ValueError, RecursionError, MemoryError) as exc:  # z. B. Nullbyte, extrem tiefe Verschachtelung
            self.fehler = fehlermodul.analysiere(exc)
            return self
        if verstoss:
            self.fehler = fehlermodul.gesperrt(verstoss[0], verstoss[1])
            return self

        eigene_builtins = {n: w for n, w in builtins.__dict__.items() if n not in GESPERRTE_NAMEN}
        eigene_builtins["input"] = self._input
        eigene_builtins["__import__"] = self._import
        eigene_builtins["exit"] = self._beenden
        eigene_builtins["quit"] = self._beenden
        self.namensraum = {"__builtins__": eigene_builtins, "__name__": "__main__"}
        self.namensraum.update(self.bereitgestellt)
        self._ausblenden = {"__builtins__", "__name__"}

        if self.seed is not None:
            random.seed(self.seed)

        alt_stdout = sys.stdout
        alt_trace = sys.gettrace()
        self._frist = time.monotonic() + self.zeitlimit_s
        sys.stdout = self.ausgabe
        sys.settrace(self._global_trace)
        try:
            exec(code_obj, self.namensraum)
            if self.aufruf:
                self._station_ruft()
        except _FunktionFehlt as exc:
            self.fehler = exc.fehler
            self.fehler_im_aufruf = True
        except Abbruch as exc:
            limit = self.schrittlimit if exc.grund == "schrittlimit" else self.zeitlimit_s
            self.fehler = fehlermodul.abbruch(exc.grund, self._letzte_zeile, limit)
        except SystemExit:
            pass
        except BaseException as exc:  # noqa: BLE001 – jeder Schülerfehler wird erklärt
            self.fehler = fehlermodul.analysiere(exc, self.namensraum)
            if self._im_stationsaufruf:
                self._stationsfehler_ergaenzen(exc)
        finally:
            if self.fehler and self._im_stationsaufruf:
                self.fehler_im_aufruf = True
            self._im_stationsaufruf = False
            sys.settrace(alt_trace)
            sys.stdout = alt_stdout

        if self.aufzeichnen:
            endschritt = {
                "e": "fehler" if self.fehler else "ende",
                "z": (self.fehler or {}).get("zeile") or self._letzte_zeile or 0,
                "st": [{"name": "<modul>", "zeile": 0, "v": namensraum_schnappschuss(self.namensraum, self._ausblenden)}],
                "o": self.ausgabe.zeichen,
            }
            if self._offene_eingabe is not None:
                endschritt["in"] = self._offene_eingabe
            self.spur.append(endschritt)
        return self

    # ------------------------------------------------------- Stationsaufruf
    def aufruf_text(self) -> str:
        return aufruf_text(self.aufruf)

    def _station_ruft(self) -> None:
        name = str(self.aufruf.get("funktion", ""))
        funktion = self.namensraum.get(name)
        if not callable(funktion) or getattr(getattr(funktion, "__code__", None), "co_filename", None) != DATEINAME:
            eigene = {n: w for n, w in self.namensraum.items()
                      if n not in self._ausblenden and callable(w)
                      and getattr(getattr(w, "__code__", None), "co_filename", None) == DATEINAME}
            vorschlaege = [n for n in fehlermodul._namensvorschlaege(name, eigene) if n in eigene]
            raise _FunktionFehlt({
                "art": "Station",
                "schluessel": "station_funktion_fehlt" if not vorschlaege else "station_funktion_fehlt_vorschlag",
                "zeile": None,
                "spalte": None,
                "meldung": f"{name}() nicht gefunden",
                "original": f"Station: Funktion {name}() nicht gefunden",
                "parameter": {"fn": name, "aufruf": self.aufruf_text(), "vorschlag": vorschlaege[0] if vorschlaege else ""},
            })
        argumente = copy.deepcopy(list(self.aufruf.get("argumente", [])))
        code = funktion.__code__
        namen = code.co_varnames[: code.co_argcount]
        self.parameter = {n: schnappschuss(a) for n, a in zip(namen, argumente)}
        self._im_stationsaufruf = True
        self.rueckgabe = funktion(*argumente)
        self._im_stationsaufruf = False
        self.aufgerufen = True

    def _stationsfehler_ergaenzen(self, exc: BaseException) -> None:
        """Fehler direkt beim Aufruf (falsche Anzahl Werte) liegt in keiner Schülerzeile."""
        if self.fehler is None or self.fehler.get("zeile") is not None:
            return
        name = str(self.aufruf.get("funktion", ""))
        funktion = self.namensraum.get(name)
        code = getattr(funktion, "__code__", None)
        if code is not None:
            self.fehler["zeile"] = code.co_firstlineno
        if isinstance(exc, TypeError) and "argument" in str(exc):
            self.fehler["schluessel"] = "station_argumente"
            self.fehler["parameter"] = {
                "fn": name,
                "aufruf": self.aufruf_text(),
                "anzahl": str(len(self.aufruf.get("argumente", []))),
                "erwartet": str(code.co_argcount) if code is not None else "?",
            }

    # ------------------------------------------------------------ Ergebnis
    def nutzer_variablen(self) -> dict:
        """Echte Python-Werte der Variablen nach dem Lauf (für Tests)."""
        return {
            n: w
            for n, w in self.namensraum.items()
            if n not in self._ausblenden and not n.startswith("__")
        }

    def als_dict(self) -> dict:
        return {
            "ausgabe": self.ausgabe.text,
            "ausgabe_gekuerzt": self.ausgabe.gekuerzt,
            "spur": self.spur,
            "spur_gekuerzt": self.spur_gekuerzt,
            "schritte": self.schritte,
            "fehler": self.fehler,
            "variablen": namensraum_schnappschuss(self.namensraum, self._ausblenden) if self.namensraum else {},
            "bereitgestellt": sorted(self.bereitgestellt.keys()),
            "eingaben_gelesen": self.gelesene_eingaben,
            "import_this": self.import_this,
            **({"station": {"aufruf": self.aufruf_text(), "aufgerufen": self.aufgerufen,
                            "rueckgabe": schnappschuss(self.rueckgabe),
                            "argumente": self.parameter}} if self.aufruf else {}),
        }


class _FunktionFehlt(Exception):
    def __init__(self, fehler: dict):
        super().__init__(fehler["meldung"])
        self.fehler = fehler


def aufruf_text(aufruf: dict | None) -> str:
    """Lesbare Form eines Stationsaufrufs, z. B. schild(40, 'EMP')."""
    if not aufruf:
        return ""
    return f"{aufruf.get('funktion', '')}({', '.join(repr(a) for a in aufruf.get('argumente', []))})"
