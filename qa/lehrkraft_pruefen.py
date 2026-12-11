"""QA 2.6 – Ähnlichkeitsprüfung und Signaturen des Lehrkraft-Werkzeugs.

Aufruf:  python qa/lehrkraft_pruefen.py
  * Abgeschrieben: Musterlösung mit umbenannten Variablen, anderen Kommentaren
    und Leerzeilen muss bei der Standardschwelle 0,90 markiert werden.
  * Unabhängig: strukturell andere richtige Lösungen derselben Aufgabe
    (while statt for, Zwischenvariable) sollen NICHT als Abschreiben gelten:
    entweder unter der Schwelle oder als „nahe Musterlösung“ gekennzeichnet.
    Ausgegeben wird die Quote falscher Treffer.
  * Signatur: Schüler-ID geändert, Punktzahl geändert -> nicht „gueltig“.
Exit-Code 1, wenn Abgeschriebenes nicht erkannt wird oder eine Manipulation als gültig gilt.
"""

from __future__ import annotations

import ast
import hashlib
import hmac
import json
import keyword
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(WURZEL / "qa"))
from missionen_pruefen import alternativen, missionen_laden  # noqa: E402
from pep8_runtime import ausfuehren  # noqa: E402
from pep8_runtime import lehrkraft as lk  # noqa: E402

SCHWELLE = 0.90


def abschreiben(code: str) -> str:
    """Umbenennen aller eigenen Variablen, neue Kommentare, andere Leerzeilen."""
    baum = ast.parse(code)
    eigene = {n.id for n in ast.walk(baum) if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Store)}
    eigene |= {a.arg for n in ast.walk(baum) if isinstance(n, ast.FunctionDef) for a in n.args.args}
    for n in ast.walk(baum):
        if isinstance(n, ast.Name) and n.id in eigene:
            n.id = "mein_" + n.id
        if isinstance(n, ast.arg) and n.arg in eigene:
            n.arg = "mein_" + n.arg
    zeilen = ast.unparse(baum).split("\n")
    aus = ["# meine Lösung, selbst geschrieben!"]
    for i, z in enumerate(zeilen):
        aus.append(z + ("   # wichtig" if i % 2 == 0 and not z.rstrip().endswith(":") else ""))
        if i % 3 == 2:
            aus.append("")
    return "\n".join(aus) + "\n"


def paare(abgaben, referenzen):
    r = ausfuehren({"aktion": "lehrkraft_aehnlichkeit", "abgaben": abgaben, "schwelle": SCHWELLE, "referenzen": referenzen})
    return r["paare"]


def signatur_tests() -> list[str]:
    geheimnis = "ABCDEFGHJKLMNPQR"
    schluessel = [{"klasse": "9B", "pseudonym": "NOVA", "geheimnis": geheimnis},
                  {"klasse": "9B", "pseudonym": "ORION", "geheimnis": "ZYXWVUTSRQPNMLKJ"}]

    def datei(payload, g=geheimnis):
        text = json.dumps(payload, ensure_ascii=False, separators=(",", ":"), sort_keys=True)
        return json.dumps({"format": "pep8-export", "version": 1, "payload": text,
                           "signatur": hmac.new(g.encode(), text.encode(), hashlib.sha256).hexdigest()})

    basis = {"schueler_id": "NOVA", "klasse": "9B", "freigabe": 2, "missionen": [{"mission": "k01_m10", "punkte": 60}]}
    echt = datei(basis)
    huelle = json.loads(echt)
    faelle = {}
    p = json.loads(huelle["payload"]); p["missionen"][0]["punkte"] = 100
    faelle["Punktzahl in der Datei geändert"] = json.dumps({**huelle, "payload": json.dumps(p, separators=(",", ":"), sort_keys=True)})
    p = json.loads(huelle["payload"]); p["schueler_id"] = "ORION"
    faelle["Schüler-ID auf andere Person geändert"] = json.dumps({**huelle, "payload": json.dumps(p, separators=(",", ":"), sort_keys=True)})
    p = json.loads(huelle["payload"]); p["missionen"][0]["abgaben"] = [{"code": "x = 1"}]
    faelle["Code ausgetauscht"] = json.dumps({**huelle, "payload": json.dumps(p, separators=(",", ":"), sort_keys=True)})
    faelle["Signatur entfernt"] = json.dumps({**huelle, "signatur": ""})
    r = ausfuehren({"aktion": "lehrkraft_signaturen", "schluessel": schluessel,
                    "dateien": [{"name": "echt.pep8", "text": echt}] + [{"name": k, "text": v} for k, v in faelle.items()]})
    probleme = []
    ergebnisse = {d["name"]: d.get("signatur") for d in r["dateien"]}
    print(f"  gültige Datei: {ergebnisse['echt.pep8']}")
    if ergebnisse["echt.pep8"] != "gueltig":
        probleme.append("gültige Datei nicht erkannt")
    for k in faelle:
        print(f"  {k}: {ergebnisse[k]}")
        if ergebnisse[k] == "gueltig":
            probleme.append(f"Manipulation unentdeckt: {k}")
    return probleme


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    erkannt = gesamt_ab = 0
    falsch = gesamt_unab = 0
    nicht_erkannt = []
    falsche_treffer = []
    gesamt_fremd = fremd_erkannt = 0
    fremd_nicht = []
    for s, kap, m, tests in missionen_laden(["de"]):
        loesung = m.get("musterloesung")
        if not loesung or m.get("typ") == "parsons":
            continue
        ref = {m["id"]: loesung}
        kopie = abschreiben(loesung)
        p = paare([{"wer": "A", "mission": m["id"], "code": loesung}, {"wer": "B", "mission": m["id"], "code": kopie}], ref)
        gesamt_ab += 1
        if p and p[0]["aehnlichkeit"] >= SCHWELLE:
            erkannt += 1
        else:
            nicht_erkannt.append(m["id"])
        # Unabhängig: Musterlösung gegen jede umgebaute Fassung und die Fassungen untereinander
        # (while statt for, Zwischenvariable, andere Ausgabeform). Kein Verdacht erwartet.
        alts = [(art, c) for art, c in alternativen(loesung) if art in ("while", "zwischen", "format")]
        fassungen = [("muster", loesung)] + alts
        for i in range(len(fassungen)):
            for j in range(i + 1, len(fassungen)):
                gesamt_unab += 1
                p = paare([{"wer": "A", "mission": m["id"], "code": fassungen[i][1]}, {"wer": "C", "mission": m["id"], "code": fassungen[j][1]}], ref)
                verdacht = [x for x in p if not x["nahe_muster"]]
                if verdacht:
                    falsch += 1
                    falsche_treffer.append((m["id"], fassungen[i][0] + "/" + fassungen[j][0], verdacht[0]["aehnlichkeit"]))
        # Abschreiben einer eigenen, von der Musterlösung abweichenden Lösung: Verdacht erwartet.
        for art, c in alts:
            # Nur Fassungen, die sich deutlich von der Musterlösung unterscheiden; eine
            # Kopie einer fast musterlösungsgleichen Fassung ist zu Recht unauffällig.
            if lk.quote(lk.normalisiere(c), lk.normalisiere(loesung)) >= 0.9:
                continue
            gesamt_fremd += 1
            p = paare([{"wer": "A", "mission": m["id"], "code": c}, {"wer": "B", "mission": m["id"], "code": abschreiben(c)}], ref)
            if p and not p[0]["nahe_muster"]:
                fremd_erkannt += 1
            else:
                fremd_nicht.append(m["id"] + "/" + art)
    print(f"Abgeschrieben (umbenannt, Kommentare, Leerzeilen) erkannt: {erkannt}/{gesamt_ab}; nicht erkannt: {nicht_erkannt}")
    print(f"Abschreiben einer abweichenden Lösung als Verdacht gemeldet: {fremd_erkannt}/{gesamt_fremd}; nicht gemeldet: {fremd_nicht}")
    quote = (falsch / gesamt_unab * 100) if gesamt_unab else 0
    print(f"Unabhängige, anders gebaute Lösungen fälschlich als Abschreiben markiert: {falsch}/{gesamt_unab} = {quote:.0f} %  {falsche_treffer}")
    print("Signaturen:")
    probleme = signatur_tests()
    for x in probleme:
        print("✗", x)
    # M-10: Spielversion an allen Stellen gleich, sonst warnt das Werkzeug falsch.
    import re
    versionen = {
        "core/game_state.gd": re.search(r'GAME_VERSION := "([^"]+)"', (WURZEL / "core/game_state.gd").read_text("utf-8")).group(1),
        "teacher/web/lehrkraft.js": re.search(r'const SPIELVERSION = "([^"]+)"', (WURZEL / "teacher/web/lehrkraft.js").read_text("utf-8")).group(1),
        "package.json": json.loads((WURZEL / "package.json").read_text("utf-8"))["version"],
    }
    print("Spielversion:", versionen)
    if len(set(versionen.values())) != 1:
        probleme.append(f"Spielversion uneinheitlich: {versionen}")
        print("✗", probleme[-1])
    fehler = len(nicht_erkannt) + len(fremd_nicht) + len(probleme)
    print(f"Verstöße: {fehler}")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())
