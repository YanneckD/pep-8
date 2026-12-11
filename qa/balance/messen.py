"""Balance-Prüfung „Lernen vs. Spielspaß“: Messgrößen aus den Inhaltsdateien.

Nur lesend. Erzeugt:
  qa/balance/ergebnisse/messungen.json   (Rohdaten je Mission/Kapitel)
  qa/balance/ergebnisse/messungen.md     (Tabellen für den Bericht)

Aufruf:  python qa/balance/messen.py

Was ist *belegt* (gezählt) und was *Modell* (geschätzt)?
  - Wortzahlen, Zeilenzahlen, Typabfolgen, Konzeptvorkommen, Optionenzahlen,
    Fallzahlen der Live-Einsätze: gezählt (belegt).
  - Zeiten: Modell mit den Parametern in ZEITMODELL. Jeder Parameter ist eine
    Annahme und im Bericht als solche ausgewiesen. Die Zahlen dienen dem
    *Vergleich* zwischen Kapiteln, nicht als absolute Spielzeit.
"""
from __future__ import annotations

import ast
import json
import random
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
INHALT = WURZEL / "content" / "de"
AUS = Path(__file__).resolve().parent / "ergebnisse"

# --------------------------------------------------------------- Zeitmodell
# Alle Werte in Sekunden. Annahmen, nicht gemessen (siehe Bericht A2).
ZEITMODELL = {
    "lesen_wpm": 160,            # stilles Lesen Sachtext, Klasse 9–10 (Annahme, eher großzügig)
    "story_zeichen_pro_s": 90,   # Schreibmaschinen-Effekt in story_overlay.gd (belegt: length/90, 0.3..2.5 s)
    "story_klick": 1.0,          # Weiterklicken je Story-Zeile
    "code_zeile_lesen": 6.0,     # eine Codezeile lesen und gedanklich ausführen
    "entscheidung": 15.0,        # Antwort wählen / Zeilen wählen / prüfen
    "parsons_block": 12.0,       # je Baustein (inkl. Ablenker) ansehen und ziehen
    "zeile_schreiben": 45.0,     # je selbst geschriebener Zeile (Anfänger, inkl. Nachdenken)
    "zeile_aendern": 40.0,       # je geänderter/ergänzter Zeile
    "lauf": 3.0,                 # Ausführen bis Ergebnis sichtbar (Worker, Spur laden)
    "rueckmeldung_lesen": 10.0,  # Testrückmeldung lesen je Lauf
    "laeufe_reparatur": 2,
    "laeufe_veraendern": 2,
    "laeufe_schreiben": 3,
    "laeufe_parsons": 2,
    "einsaetze_live": 2,         # Probelauf zählt extra; 2 echte Einsätze im Mittel
    "welle_animation": 0.9,      # WAVE_DELAY in mission_screen.gd (belegt)
    "navigation_mission": 5.0,   # Wechsel zur nächsten Mission (auto-weiter, belegt in main.gd)
    "navigation_kapitel": 15.0,  # Station → Kapitel → erste Mission
    "pyodide_start": 8.0,        # erster Start Pyodide (Annahme; nicht gemessen, siehe qa/bericht.md 4)
}

AKTIV_TYPEN = {"vorhersage", "zeile_anklicken", "parsons", "reparatur", "veraendern", "schreiben"}


def woerter(text: str) -> int:
    return len(re.findall(r"[\wÄÖÜäöüß\-]+", text or ""))


def ersetze(text: str, bez: dict) -> str:
    for k, v in bez.items():
        text = text.replace("{{%s}}" % k, v)
    return text


def lese_zeit(w: int) -> float:
    return w / ZEITMODELL["lesen_wpm"] * 60.0


def story_zeit(eintrag: dict) -> tuple[float, int]:
    """Zeit für eine Story-Einblendung (liest alles) und Wortzahl."""
    t = 0.0
    w = 0
    for z in eintrag.get("zeilen", []):
        txt = z.get("text", "")
        tipp = min(2.5, max(0.3, len(txt) / ZEITMODELL["story_zeichen_pro_s"]))
        ww = woerter(txt)
        w += ww
        t += max(tipp, lese_zeit(ww)) + ZEITMODELL["story_klick"]
    return t, w


def code_zeilen(code: str) -> int:
    return sum(1 for z in (code or "").splitlines() if z.strip() and not z.strip().startswith("#"))


# ---------------------------------------------------------------- Konzepte
METHODEN = {"split", "lower", "upper", "strip", "count", "startswith", "endswith", "replace", "isdigit", "join", "find", "append", "pop", "index"}


def konzepte(code: str) -> set[str]:
    """Python-Konzepte im Code (AST-basiert)."""
    k: set[str] = set()
    if not code.strip():
        return k
    if "#" in code:
        k.add("Kommentar")
    if re.search(r"\bf\"|\bf'", code):
        k.add("f-String")
    try:
        baum = ast.parse(code)
    except SyntaxError:
        return k
    for n in ast.walk(baum):
        t = type(n).__name__
        if isinstance(n, ast.Call) and isinstance(n.func, ast.Name):
            name = n.func.id
            if name in {"print", "input", "int", "float", "str", "len", "range", "round", "abs", "min", "max", "sum"}:
                k.add(name + "()")
        if isinstance(n, ast.Call) and isinstance(n.func, ast.Attribute) and n.func.attr in METHODEN:
            k.add("." + n.func.attr + "()")
        if isinstance(n, ast.Assign):
            k.add("Zuweisung")
        if isinstance(n, ast.AugAssign) or (isinstance(n, ast.Assign) and isinstance(n.value, ast.BinOp)
                                             and any(isinstance(x, ast.Name) and isinstance(n.targets[0], ast.Name) and x.id == n.targets[0].id
                                                     for x in ast.walk(n.value))):
            k.add("Akkumulator/Zähler")
        if isinstance(n, ast.BinOp):
            k.add("Rechnen")
        if isinstance(n, ast.Compare):
            if any(isinstance(o, (ast.In, ast.NotIn)) for o in n.ops):
                k.add("in")
            if any(isinstance(o, (ast.Is, ast.IsNot)) for o in n.ops):
                k.add("is None")
            if any(isinstance(o, (ast.Lt, ast.Gt, ast.LtE, ast.GtE, ast.Eq, ast.NotEq)) for o in n.ops):
                k.add("Vergleich")
        if isinstance(n, ast.If):
            k.add("if")
            if n.orelse:
                if len(n.orelse) == 1 and isinstance(n.orelse[0], ast.If):
                    k.add("elif")
                else:
                    k.add("else")
        if isinstance(n, ast.BoolOp):
            k.add("and/or")
        if isinstance(n, ast.UnaryOp) and isinstance(n.op, ast.Not):
            k.add("not")
        if isinstance(n, ast.For):
            k.add("for")
        if isinstance(n, ast.While):
            k.add("while")
        if isinstance(n, ast.List):
            k.add("Liste")
        if isinstance(n, ast.Subscript):
            if isinstance(n.slice, ast.Slice):
                k.add("Slicing")
            else:
                k.add("Index")
                if isinstance(n.slice, ast.UnaryOp) and isinstance(n.slice.op, ast.USub):
                    k.add("negativer Index")
        if isinstance(n, ast.FunctionDef):
            k.add("def")
            if n.args.args:
                k.add("Parameter")
        if isinstance(n, ast.Return):
            k.add("return")
        if isinstance(n, ast.Try):
            k.add("try/except")
        if isinstance(n, ast.Dict):
            k.add("dict")
        if isinstance(n, ast.Break):
            k.add("break")
        if t == "JoinedStr":
            k.add("f-String")
    return k


# ----------------------------------------------------- Live-Fälle zählen
def live_faelle(testdatei: Path) -> dict:
    """Führt faelle(zufall) mit Stubs aus und zählt die Fallarten (beispiel/zufall/rand)."""
    if not testdatei.exists():
        return {}
    arten: Counter = Counter()

    class Fall:
        def __init__(self, art, werte=None, eingaben=None, titel="", aufruf=None, **kw):
            self.art = art

    def fall(art, *a, **kw):
        return Fall(art, *a, **kw)

    def ruft(name, *args):
        return (name, args)

    ns = {"fall": fall, "ruft": ruft, "__name__": "faelle_stub"}
    try:
        exec(compile(testdatei.read_text(encoding="utf-8"), str(testdatei), "exec"), ns)
        liste = ns["faelle"](random.Random(1))
        for f in liste:
            arten[f.art] += 1
    except Exception as e:  # noqa: BLE001
        return {"fehler": repr(e)}
    return dict(arten)


# ------------------------------------------------------------------ Daten
def lade_kapitel() -> list[dict]:
    kapitel = []
    for ordner in sorted(INHALT.iterdir()):
        kj = ordner / "kapitel.json"
        if not kj.exists():
            continue
        k = json.loads(kj.read_text(encoding="utf-8"))
        story = json.loads((ordner / "story.json").read_text(encoding="utf-8")) if (ordner / "story.json").exists() else {}
        missionen = []
        for mid in k.get("missionen", []):
            mp = ordner / "missionen" / f"{mid}.json"
            m = json.loads(mp.read_text(encoding="utf-8"))
            m["_ordner"] = ordner
            missionen.append(m)
        k["_story"] = story
        k["_missionen"] = missionen
        k["_ordner"] = ordner
        kapitel.append(k)
    kapitel.sort(key=lambda k: k["nummer"])
    return kapitel


def mission_messen(m: dict, story: dict) -> dict:
    bez = m.get("bezeichner", {})
    typ = m["typ"]
    live = m.get("modus") == "live"
    auftrag = ersetze(m.get("auftrag", ""), bez)
    start = ersetze(m.get("startcode", ""), bez)
    loesung = ersetze(m.get("musterloesung", ""), bez)
    vh = m.get("vorhersage") or {}
    za = m.get("zeile_anklicken") or {}
    pa = m.get("parsons") or {}
    r: dict = {"id": m["id"], "titel": m.get("titel"), "typ": typ, "modus": m.get("modus"), "primm": m.get("primm_phase"),
               "maschine": (m.get("visualisierung") or {}).get("maschine", ""), "station_ruft": bool(m.get("station_ruft"))}

    # Texte
    r["w_auftrag"] = woerter(auftrag)
    vh_text = " ".join([vh.get("frage", "")] + [o.get("text", "") if isinstance(o, dict) else str(o) for o in vh.get("optionen", [])])
    r["w_vorhersage"] = woerter(ersetze(vh_text, bez))
    rueck = " ".join(o.get("rueckmeldung", "") for o in vh.get("optionen", []) if isinstance(o, dict))
    # Rückmeldung: nur die eine gewählte Option wird gelesen → Mittelwert
    n_opt = max(1, len(vh.get("optionen", [])))
    r["w_rueckmeldung"] = round(woerter(rueck) / n_opt) + woerter(za.get("erklaerung", ""))
    r["w_hinweise"] = sum(woerter(h) for h in m.get("hinweise", []) if not re.search(r"[=():]\s*$|\n", h))
    sv = (m.get("story") or {}).get("vorher", "")
    sn = (m.get("story") or {}).get("nachher", "")
    r["story_vorher"] = sv
    r["story_nachher"] = sn
    tv, wv = story_zeit(story.get(sv, {})) if sv else (0.0, 0)
    tn, wn = story_zeit(story.get(sn, {})) if sn else (0.0, 0)
    r["w_story"] = wv + wn
    r["t_story"] = tv + tn
    r["t_story_vorher"] = tv

    # Code
    code_zum_lesen = ersetze(vh.get("code", m.get("startcode", "")), bez) if typ in ("vorhersage", "zeile_anklicken") else start
    r["zeilen_start"] = code_zeilen(start)
    r["zeilen_lesen"] = code_zeilen(code_zum_lesen)
    r["zeilen_loesung"] = code_zeilen(loesung) if loesung else (len(pa.get("zeilen", [])) if pa else 0)
    if pa:
        loesung = "\n".join(pa.get("zeilen", []))
    r["konzepte"] = sorted(konzepte(loesung or code_zum_lesen))
    r["konzepte_gelesen"] = sorted(konzepte(code_zum_lesen))

    # Ratbarkeit
    if vh:
        r["vh_art"] = vh.get("art")
        r["vh_optionen"] = len(vh.get("optionen", [])) if vh.get("art") == "auswahl" else 0
        r["vh_ratechance"] = round(1 / r["vh_optionen"], 2) if r["vh_optionen"] else None
    if za:
        n_z = r["zeilen_lesen"] if r["zeilen_lesen"] else code_zeilen(start)
        alle = len([z for z in code_zum_lesen.splitlines() if z.strip()])
        r["za_zeilen"] = alle
        r["za_richtig"] = len(za.get("richtige_zeilen", []))
        r["za_kombinationen"] = 2 ** alle - 1
    if pa:
        r["pa_bausteine"] = len(pa.get("zeilen", []))
        r["pa_ablenker"] = len(pa.get("ablenker", []))
        r["pa_einrueckung"] = bool(pa.get("einrueckung"))

    # Zeitmodell
    Z = ZEITMODELL
    t_anleitung = lese_zeit(r["w_auftrag"])
    aktiv = 0.0
    anim = 0.0
    if typ == "vorhersage":
        aktiv = r["zeilen_lesen"] * Z["code_zeile_lesen"] + lese_zeit(r["w_vorhersage"]) + Z["entscheidung"] + lese_zeit(r["w_rueckmeldung"])
        # Schrittmodus/Wiedergabe nach der Vorhersage: aktiv beobachten
        if vh.get("schrittmodus") or m.get("primm_phase") == "run":
            aktiv += r["zeilen_lesen"] * 2.0
    elif typ == "zeile_anklicken":
        aktiv = r["zeilen_lesen"] * Z["code_zeile_lesen"] + Z["entscheidung"] * 1.5 + lese_zeit(r["w_rueckmeldung"])
    elif typ == "parsons":
        bl = r.get("pa_bausteine", 0) + r.get("pa_ablenker", 0)
        aktiv = bl * Z["parsons_block"] + Z["laeufe_parsons"] * (Z["lauf"] + Z["rueckmeldung_lesen"])
    elif typ == "reparatur":
        aktiv = r["zeilen_start"] * Z["code_zeile_lesen"] + Z["zeile_aendern"] + Z["laeufe_reparatur"] * (Z["lauf"] + Z["rueckmeldung_lesen"])
    elif typ == "veraendern":
        neu = max(1, r["zeilen_loesung"] - r["zeilen_start"])
        aktiv = r["zeilen_start"] * Z["code_zeile_lesen"] + neu * Z["zeile_aendern"] + Z["laeufe_veraendern"] * (Z["lauf"] + Z["rueckmeldung_lesen"])
    elif typ == "schreiben":
        neu = max(1, r["zeilen_loesung"] - r["zeilen_start"])
        aktiv = r["zeilen_start"] * Z["code_zeile_lesen"] + neu * Z["zeile_schreiben"] + Z["laeufe_schreiben"] * (Z["lauf"] + Z["rueckmeldung_lesen"])
    if live:
        faelle = live_faelle(m["_ordner"] / m["tests"]) if m.get("tests") else {}
        r["live_faelle"] = faelle
        n = sum(v for k, v in faelle.items() if isinstance(v, int))
        r["live_faelle_n"] = n
        anim = Z["einsaetze_live"] * n * Z["welle_animation"]
        aktiv += Z["lauf"] + Z["rueckmeldung_lesen"]  # Probelauf
    r["t_aktiv"] = round(aktiv, 1)
    r["t_anleitung"] = round(t_anleitung, 1)
    r["t_animation"] = round(anim, 1)
    r["t_navigation"] = Z["navigation_mission"]
    r["t_gesamt"] = round(aktiv + t_anleitung + anim + r["t_story"] + Z["navigation_mission"], 1)
    # Strecke ohne eigene Eingabe vor der ersten Handlung: Story vorher + Auftrag lesen (+ Code lesen bei Vorhersage zählt als aktiv)
    r["t_vor_erster_eingabe"] = round(tv + t_anleitung, 1)
    return r


def laeufe(typen: list[str]) -> list[tuple[str, int, int]]:
    """Folgen gleicher Typen: (typ, start_index, laenge)."""
    out = []
    i = 0
    while i < len(typen):
        j = i
        while j + 1 < len(typen) and typen[j + 1] == typen[i]:
            j += 1
        out.append((typen[i], i, j - i + 1))
        i = j + 1
    return out


def interaktionsart(typ: str) -> str:
    """Grobe Interaktionsart: wählen (Klick), ordnen (Ziehen), tippen (Code)."""
    return {"vorhersage": "wählen", "zeile_anklicken": "wählen", "parsons": "ordnen"}.get(typ, "tippen")


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    AUS.mkdir(parents=True, exist_ok=True)
    kapitel = lade_kapitel()
    Z = ZEITMODELL
    alle: list[dict] = []
    kap_daten = []
    for k in kapitel:
        story = k["_story"]
        ts, ws = story_zeit(story.get(k.get("story_start", ""), {})) if k.get("story_start") else (0.0, 0)
        te, we = story_zeit(story.get(k.get("story_ende", ""), {})) if k.get("story_ende") else (0.0, 0)
        opt = {sid: e for sid, e in story.items() if e.get("optional")}
        ms = []
        for m in k["_missionen"]:
            r = mission_messen(m, story)
            r["kapitel"] = k["nummer"]
            ms.append(r)
            alle.append(r)
        t_aktiv = sum(r["t_aktiv"] for r in ms)
        t_anl = sum(r["t_anleitung"] for r in ms)
        t_story = sum(r["t_story"] for r in ms) + ts + te
        t_anim = sum(r["t_animation"] for r in ms)
        t_nav = sum(r["t_navigation"] for r in ms) + Z["navigation_kapitel"] + (Z["pyodide_start"] if k["nummer"] == 0 else 0)
        gesamt = t_aktiv + t_anl + t_story + t_anim + t_nav
        # längste Strecke ohne eigene Eingabe: Kapitelstart-Story + erste Mission (Story vorher + Auftrag)
        strecken = []
        for i, r in enumerate(ms):
            s = r["t_vor_erster_eingabe"] + (ts if i == 0 else 0)
            strecken.append((s, r["id"]))
        # Ende: letzte Mission story nachher + Kapitelende
        letzte = ms[-1]
        t_n_letzte = story_zeit(story.get(letzte["story_nachher"], {}))[0] if letzte["story_nachher"] else 0.0
        strecken.append((t_n_letzte + te, "Kapitelende"))
        # Mitte: Story nachher einer Mission + Story vorher/Auftrag der nächsten
        for i in range(len(ms) - 1):
            tn = story_zeit(story.get(ms[i]["story_nachher"], {}))[0] if ms[i]["story_nachher"] else 0.0
            strecken.append((tn + ms[i + 1]["t_vor_erster_eingabe"], ms[i]["id"] + " → " + ms[i + 1]["id"]))
        laengste = max(strecken)
        typen = [r["typ"] for r in ms]
        kap_daten.append({
            "nummer": k["nummer"], "titel": k["titel"], "missionen": len(ms),
            "simulator": sum(1 for r in ms if r["modus"] == "simulator"),
            "live": sum(1 for r in ms if r["modus"] == "live"),
            "w_story": sum(r["w_story"] for r in ms) + ws + we,
            "w_story_optional": sum(story_zeit(e)[1] for e in opt.values()),
            "w_auftrag": sum(r["w_auftrag"] for r in ms),
            "w_auftrag_max": max(r["w_auftrag"] for r in ms),
            "t_aktiv": round(t_aktiv), "t_anleitung": round(t_anl), "t_story": round(t_story),
            "t_animation": round(t_anim), "t_navigation": round(t_nav), "t_gesamt": round(gesamt),
            "anteil_aktiv": round(t_aktiv / gesamt, 3),
            "anteil_aktiv_plus_anleitung": round((t_aktiv + t_anl) / gesamt, 3),
            "anteil_passiv": round((t_story + t_anim + t_nav) / gesamt, 3),
            "anteil_story": round(t_story / gesamt, 3),
            "laengste_strecke_s": round(laengste[0]), "laengste_strecke_ort": laengste[1],
            "typen": typen,
            "interaktion": [interaktionsart(t) for t in typen],
            "laeufe_typ_ueber_3": [x for x in laeufe(typen) if x[2] > 3],
            "laeufe_typ_ab_3": [x for x in laeufe(typen) if x[2] >= 3],
            "laeufe_tippen_ab_4": [x for x in laeufe([interaktionsart(t) for t in typen]) if x[2] >= 4],
            "maschinen": sorted({r["maschine"] for r in ms if r["maschine"]}),
            "story_eintraege": len(story), "story_optional": len(opt),
            "freigabe_noetig": k.get("freigabe_noetig"), "freigabe_stufe": (k.get("freigabepruefung") or {}).get("stufe"),
        })

    # ---------------------------------------------- Konzepte: verteiltes Üben
    aktiv_rollen = {"parsons": "ordnen", "reparatur": "reparieren", "veraendern": "ändern", "schreiben": "schreiben"}
    vorkommen: dict[str, list] = defaultdict(list)
    for r in alle:
        rolle = "live" if r["modus"] == "live" else aktiv_rollen.get(r["typ"], "lesen")
        quelle = r["konzepte"] if rolle != "lesen" else r["konzepte_gelesen"]
        for c in quelle:
            vorkommen[c].append((r["kapitel"], r["id"], rolle))
    konzept_tabelle = []
    for c, v in vorkommen.items():
        kaps = sorted({x[0] for x in v})
        erste = min(kaps)
        aktiv_kaps = sorted({x[0] for x in v if x[2] != "lesen"})
        konzept_tabelle.append({
            "konzept": c, "missionen": len(v), "kapitel": kaps, "aktiv_in_kapiteln": aktiv_kaps,
            "erstes_kapitel": erste, "spaeter_aktiv": [x for x in aktiv_kaps if x > erste],
            "nur_einmal": len(v) == 1,
            "rollen": dict(Counter(x[2] for x in v)),
        })
    konzept_tabelle.sort(key=lambda x: (x["erstes_kapitel"], x["konzept"]))

    # ------------------------------- Übung vor Leistung (Live je Konzept)
    uebung = []
    for k in kap_daten:
        ms = [r for r in alle if r["kapitel"] == k["nummer"]]
        for i, r in enumerate(ms):
            if r["modus"] != "live":
                continue
            davor_kap = ms[:i]
            davor_alle = [x for x in alle if (x["kapitel"] < r["kapitel"] if r["kapitel"] != 99 else x["kapitel"] != 99)] + davor_kap
            zeilen = []
            for c in r["konzepte"]:
                if c in {"Zuweisung", "print()", "Rechnen"}:
                    continue
                im_kap = [x for x in davor_kap if x["modus"] == "simulator" and c in (x["konzepte"] + x["konzepte_gelesen"])]
                im_kap_aktiv = [x for x in im_kap if x["typ"] in aktiv_rollen]
                gesamt = [x for x in davor_alle if c in (x["konzepte"] + x["konzepte_gelesen"])]
                zeilen.append({"konzept": c, "sim_im_kapitel": len(im_kap), "sim_im_kapitel_aktiv": len(im_kap_aktiv), "vorher_gesamt": len(gesamt)})
            uebung.append({"live": r["id"], "kapitel": r["kapitel"], "konzepte": zeilen})

    # ------------------------------------------------------- Ratbarkeit
    rate = [{"id": r["id"], "typ": r["typ"], "optionen": r.get("vh_optionen"), "ratechance": r.get("vh_ratechance"), "art": r.get("vh_art"),
             "za_zeilen": r.get("za_zeilen"), "za_richtig": r.get("za_richtig")}
            for r in alle if r["typ"] in ("vorhersage", "zeile_anklicken")]

    daten = {"zeitmodell": ZEITMODELL, "kapitel": kap_daten, "missionen": alle, "konzepte": konzept_tabelle, "uebung_vor_leistung": uebung, "ratbarkeit": rate}
    for r in alle:
        r.pop("_ordner", None)
    (AUS / "messungen.json").write_text(json.dumps(daten, ensure_ascii=False, indent=1, default=str), encoding="utf-8")
    (AUS / "messungen.md").write_text(markdown(daten), encoding="utf-8")
    print(markdown(daten))
    return 0


def mmss(s: float) -> str:
    s = int(round(s))
    return f"{s // 60}:{s % 60:02d}"


def kname(n: int) -> str:
    return "F" if n == 99 else str(n)


def markdown(d: dict) -> str:
    L = ["# Messungen (automatisch erzeugt von `qa/balance/messen.py`)", ""]
    L += ["Zeiten = Modellrechnung mit den Annahmen aus `ZEITMODELL` (Leser:in liest alles, keine Hinweise, durchschnittlich viele Läufe). Zählwerte sind belegt.", ""]
    L += ["## Kapitel: Zeitanteile und Text", "",
          "| Kap. | Missionen (Sim/Live) | Modellzeit gesamt | aktiv Code | Anleitung lesen | Story | Animation | Navigation/Laden | **Anteil aktiv** | aktiv+Anleitung | Story-Wörter (opt.) | Auftrag-Wörter (max) | längste Strecke ohne Eingabe |",
          "|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
    for k in d["kapitel"]:
        L.append(f"| {kname(k['nummer'])} {k['titel']} | {k['missionen']} ({k['simulator']}/{k['live']}) | {mmss(k['t_gesamt'])} | {mmss(k['t_aktiv'])} | {mmss(k['t_anleitung'])} | {mmss(k['t_story'])} | {mmss(k['t_animation'])} | {mmss(k['t_navigation'])} | **{k['anteil_aktiv']*100:.0f} %** | {k['anteil_aktiv_plus_anleitung']*100:.0f} % | {k['w_story']} ({k['w_story_optional']}) | {k['w_auftrag']} ({k['w_auftrag_max']}) | {mmss(k['laengste_strecke_s'])} ({k['laengste_strecke_ort']}) |")
    tot = {x: sum(k[x] for k in d["kapitel"]) for x in ("t_gesamt", "t_aktiv", "t_anleitung", "t_story", "t_animation", "t_navigation", "w_story", "w_auftrag")}
    L.append(f"| **Summe** | {sum(k['missionen'] for k in d['kapitel'])} | {mmss(tot['t_gesamt'])} | {mmss(tot['t_aktiv'])} | {mmss(tot['t_anleitung'])} | {mmss(tot['t_story'])} | {mmss(tot['t_animation'])} | {mmss(tot['t_navigation'])} | **{tot['t_aktiv']/tot['t_gesamt']*100:.0f} %** | {(tot['t_aktiv']+tot['t_anleitung'])/tot['t_gesamt']*100:.0f} % | {tot['w_story']} | {tot['w_auftrag']} | |")
    L += ["", "## Missionen", "",
          "| Mission | Typ | Modus | PRIMM | Maschine | Wörter Auftrag | Wörter Story | Code lesen / Lösung (Zeilen) | Modell aktiv | Modell gesamt | vor 1. Eingabe |",
          "|---|---|---|---|---|---|---|---|---|---|---|"]
    for r in d["missionen"]:
        L.append(f"| {r['id']} | {r['typ']} | {r['modus']} | {r['primm']} | {r['maschine'] or '–'} | {r['w_auftrag']} | {r['w_story']} | {r['zeilen_lesen']} / {r['zeilen_loesung']} | {mmss(r['t_aktiv'])} | {mmss(r['t_gesamt'])} | {mmss(r['t_vor_erster_eingabe'])} |")
    L += ["", "## Abfolge der Missionstypen", "", "| Kap. | Abfolge (Typ) | Interaktion | gleicher Typ ≥ 3 in Folge | Tippen ≥ 4 in Folge | Maschinen |", "|---|---|---|---|---|---|"]
    kurz = {"vorhersage": "V", "zeile_anklicken": "Z", "parsons": "P", "reparatur": "R", "veraendern": "Ä", "schreiben": "S"}
    for k in d["kapitel"]:
        ms = [r for r in d["missionen"] if r["kapitel"] == k["nummer"]]
        seq = " ".join(kurz[r["typ"]] + ("*" if r["modus"] == "live" else "") for r in ms)
        inter = " ".join({"wählen": "w", "ordnen": "o", "tippen": "t"}[x] for x in k["interaktion"])
        L.append(f"| {kname(k['nummer'])} | {seq} | {inter} | {', '.join(f'{t}×{n} ab Nr. {i+1}' for t, i, n in k['laeufe_typ_ab_3']) or '–'} | {', '.join(f'{n}× ab Nr. {i+1}' for t, i, n in k['laeufe_tippen_ab_4']) or '–'} | {', '.join(k['maschinen']) or '–'} |")
    L += ["", "Legende: V Vorhersage, Z Zeile anklicken, P Parsons, R Reparatur, Ä Verändern, S Schreiben, * Live. Interaktion: w wählen, o ordnen, t tippen.", ""]
    L += ["## Konzepte: Wiederaufgreifen (verteiltes Üben)", "", "| Konzept | erstes Kap. | Missionen | in Kapiteln | aktiv (ordnen/ändern/schreiben/live) in Kapiteln | später aktiv wieder | Rollen |", "|---|---|---|---|---|---|---|"]
    for c in d["konzepte"]:
        L.append(f"| {c['konzept']} | {kname(c['erstes_kapitel'])} | {c['missionen']} | {', '.join(kname(x) for x in c['kapitel'])} | {', '.join(kname(x) for x in c['aktiv_in_kapiteln']) or '–'} | {', '.join(kname(x) for x in c['spaeter_aktiv']) or '**nie**'} | {c['rollen']} |")
    L += ["", "## Übung vor Leistung (je Live-Einsatz und Konzept)", "", "| Live-Einsatz | Konzept | Simulator-Missionen im Kapitel davor (davon ordnen/ändern/schreiben) | Missionen insgesamt davor |", "|---|---|---|---|"]
    for u in d["uebung_vor_leistung"]:
        for z in u["konzepte"]:
            flag = " ⚠" if z["sim_im_kapitel_aktiv"] == 0 and z["vorher_gesamt"] < 3 else ""
            L.append(f"| {u['live']} | {z['konzept']} | {z['sim_im_kapitel']} ({z['sim_im_kapitel_aktiv']}) | {z['vorher_gesamt']}{flag} |")
    L += ["", "## Ratbarkeit", "", "| Mission | Typ | Art | Optionen | Ratechance | Zeilen gesamt / richtig |", "|---|---|---|---|---|---|"]
    for r in d["ratbarkeit"]:
        L.append(f"| {r['id']} | {r['typ']} | {r.get('art') or '–'} | {r.get('optionen') or '–'} | {r.get('ratechance') or '–'} | {(str(r['za_zeilen']) + ' / ' + str(r['za_richtig'])) if r.get('za_zeilen') else '–'} |")
    L += ["", "## Zeitmodell (Annahmen)", "", "| Parameter | Wert |", "|---|---|"]
    for a, b in d["zeitmodell"].items():
        L.append(f"| {a} | {b} |")
    return "\n".join(L) + "\n"


if __name__ == "__main__":
    sys.exit(main())
