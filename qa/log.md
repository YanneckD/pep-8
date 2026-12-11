# QA-Log „Raumstation PEP-8“ (11.12.2026)

Prüfende Instanz: Claude (unabhängige QA, geplanter Start 03:31 Uhr, Ziel: fertig bis 04:30 Uhr).

## Ausgangslage

| Zeit | Eintrag |
|---|---|
| 03:31 | Start. `git status` sauber, letzter Commit `1fc46d9` (Finale). Die Agents, die bis 3 Uhr liefen, sind fertig und haben ihre Arbeit committet. Es liegen keine fremden, nicht committeten Änderungen vor. |
| 03:32 | Vorhandener Inhaltsprüfer (`tools/inhalte_pruefen.py`, 30 Seeds): 75 Missionen, 0 Probleme. Er dient als Ausgangswert. |

## Entscheidungen

| Zeit | Entscheidung | Begründung |
|---|---|---|
| 03:33 | Mutanten und Alternativlösungen werden **automatisch per `ast`** erzeugt, nicht von Hand je Mission. | 51 Code-Missionen × mehrere Fehllösungen von Hand sind in einer Stunde nicht machbar. Automatische Mutation deckt alle geforderten Kategorien ab: feste Werte, ±1, `print` statt `return`, weggelassene Randfall-Behandlung, vertauschte Vergleiche. Überlebende werden von Hand gesichtet. |
| 03:33 | Ein Mutant gilt als „abgelehnt“, wenn er bei mindestens einem von 4 Seeds scheitert. Alternativlösungen müssen 20 Seeds bestehen. | Gleichgewicht zwischen Laufzeit (ca. 40 s für alles) und Aussagekraft. |
| 03:36 | Überlebende Mutanten, bei denen nur die letzte `print`-Zeile fehlt, gelten als **kein Befund**, wenn der Auftrag keine Ausgabe verlangt. | Der Auftragstext jeder betroffenen Mission wurde gelesen. Die Station „liest“ dort Variablen. |
| 03:37 | Hinweisstufe 3 als Fragment ist in Ordnung, wenn Startcode + Fragment die vollständige Lösung ergibt (k03_m04, k05_m05, k05_m08). Sie ist **nicht** in Ordnung, wenn Zeilen fehlen. | Der Auftrag verlangt „Stufe 3 (Lösung) besteht alle Tests“. Ein Fragment, das genau die fehlerhafte Stelle ersetzt, erfüllt das sinngemäß. |
| 03:38 | Der E2E-Lauf wurde zunächst auf dem vorhandenen Build gestartet. Um 03:49 bei 28/72 (ohne Fehler) abgebrochen und auf dem neuen Build mit allen Behebungen neu gestartet. | Die Browser-Matrix soll den behobenen Stand zeigen. Das Log des abgebrochenen Laufs liegt in `qa/ergebnisse/e2e_alter_build_abgebrochen.log`. |
| 03:40 | Der Sammelbefehl `qa/alle_pruefungen.py` entstand erst nach den ersten Einzelprüfungen und nicht, wie im Auftrag verlangt, als Erstes. | Abweichung vom Auftrag: Erst die Prüfskripte schreiben, dann sammeln, ging schneller. Ergebnis ist dasselbe. |
| 03:41 | PRIMM-Lücken (Kapitel 0, Finale) und Schwierigkeitssprünge werden **nicht** behoben, sondern berichtet. | Neue Missionen zu planen ist eine inhaltliche Entscheidung der Autorin bzw. des Autors. Laut Projektstatus müssen neue Inhalte vorab freigegeben werden. |
| 03:41 | Simulator-Versuchszählung (M-08) wird nicht geändert. | Designentscheidung mit Folgen für die Spielbalance, gehört zur Autorin bzw. zum Autor. |
| 03:42 | Sicherheitsbefund S-01: Behebung per `ast`-Sperre (Dunder-Namen/-Attribute, `eval`/`exec`/`getattr`/… ) statt Prozessisolation. | Prozessisolation je Lauf wäre im Browser zu langsam (Pyodide neu laden). Die Sperre deckt alle gefundenen Wege ab, und keine Mission braucht diese Namen. |
| 03:43 | Befund S-02: `except:`/`BaseException` werden intern zu `except Exception` umgeschrieben, statt sie zu verbieten. | Für Lernende ändert sich nichts (Kapitel 7 erlaubt weiter nacktes `except:`), aber der Abbruch kommt immer durch. |
| 03:46 | Hinweisstufe 3 wird bei den sechs Missionen durch die **vollständige Musterlösung** ersetzt. | Das ist die eindeutigste Lösung für „Stufe 3 = Lösung“. Im Live-Einsatz fin_m06 kostet die Stufe Punkte und muss deshalb funktionieren. |
| 03:47 | M-02: Die Tests von k01_m05/k01_m05b (de, en) prüfen per `ast`, dass das Ergebnis berechnet wird. | Kein neuer Lösungsweg wird erzwungen: Jede Rechnung, die eine der beteiligten Variablen enthält, zählt. |

## Änderungen (Phase 3)

| Datei | Änderung | Befund |
|---|---|---|
| `python/pep8_runtime/ausfuehrung.py` | `vorbereiten()` mit `_Vorbereiter` (Sperre + except-Umschreibung); gesperrte Namen aus den Schüler-Builtins entfernt | S-01, S-02 |
| `python/pep8_runtime/fehler.py` | `gesperrt()`; Methodenvorschlag per `difflib`; Rekursion markiert die häufigste Zeile | S-01, S-03, G-01 |
| `content/de/fehler.json`, `content/en/fehler.json` | `attribut_fehlt` korrigiert, neu: `attribut_fehlt_vorschlag`, `gesperrt` | S-01, S-03 |
| `content/de/finale/missionen/fin_m06_…json` | Hinweis 3 = vollständige Lösung | S-04 |
| `fin_m02`, `k05_m06`, `k06_m07`, `k06_m08`, `k07_m08` (Missions-JSON) | Hinweis 3 = vollständige Lösung | M-01 |
| `k07_m08_…json` | Auftrag: Erklärung `is None` | S-05 |
| `k01_m09_…json` | Auftrag: Erklärung f-String mit Beispiel | M-03 |
| `content/de/kapitel_01/tests/k01_m05.py`, `k01_m05b.py`, `content/en/kapitel_01/tests/k01_m05.py` | Prüfung „berechnet statt eingetippt“ | M-02 |
| `content/de/finale/tests/fin_m03.py`, `fin_m03_…json` | Randfall Geschwindigkeit 121; `wellen` 8 → 9 | G-02 |
| `docs/didaktik.md` | Kopfzeile, drei „geplant“-Zeilen, Quellen (KMK-Datum, bestätigte Seiten) | M-06, M-07 |
| `tests/python/test_runtime.py` | 4 neue Tests (`TestSchutz`) | S-01–S-03 |
| `package.json` | Skripte `qa`, `qa:e2e` | – |

## Nachprüfungen

| Zeit | Ergebnis |
|---|---|
| 03:48 | `qa/alle_pruefungen.py`: Python-Unittests ✓, Inhaltsprüfer ✓, GUT 44/44 ✓, Missionen 75 (0 Blocker/Schwer, Überlebende 30 → 26) ✓, Parsons ✓, Rückmeldung 36/36 ✓, Sicherheit 0 Verstöße (vorher 14) ✓ |
| 03:50 | Python-Unittests mit neuen Schutztests: 47/47 ✓ |
