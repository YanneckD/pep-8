# Leitfaden: Praxistest mit echten Lernenden

*Für die Lehrkraft oder die Person, die den Test durchführt. Automatische Prüfungen zeigen, ob Aufgaben technisch korrekt sind. Ob Jugendliche sie verstehen, zeigt nur dieser Test.*

## Ziel

Herausfinden, wo Lernende ohne Vorwissen hängen bleiben, welche Texte sie nicht verstehen und ob die Hinweise helfen, ohne die Lösung vorwegzunehmen.

## Rahmen

- **Teilnehmende:** 3 bis 5 Schülerinnen und Schüler, etwa 14 Jahre, möglichst ohne Programmiererfahrung. Mindestens eine Person mit wenig Leseroutine.
- **Dauer:** 2 × 45 Minuten pro Person, einzeln oder zu zweit (Paare sprechen von selbst laut).
- **Umfang:** Sitzung 1: Kapitel 0 und 1 (inkl. Live-Einsatz). Sitzung 2: Kapitel 2 bis 4 so weit wie möglich. Ein weiterer Termin für Kapitel 5 bis 7 ist sinnvoll.
- **Besonders beobachten** (Hinweise aus der automatischen Prüfung, `bericht.md`):
  - k01_m09 (erster f-String), k02_m09 (Live, großer Schwierigkeitssprung), k04_m05, k06_m05 (Sprünge bei Modify-Aufgaben), k07_m08 (`is None`)
  - Kapitel 0 (nur drei Missionen, ohne Run/Investigate): Reicht der Einstieg?
- **Material:** ein Rechner pro Person mit dem Spiel (Web-Build, offline), Bildschirmaufnahme mit Ton nur mit schriftlichem Einverständnis der Eltern, sonst Notizen. Beobachtungsbogen (unten) ausgedruckt, Stoppuhr.
- **Datenschutz:** Nur Pseudonyme verwenden (wie im Spiel). Keine Namen auf Bögen. Aufnahmen nach der Auswertung löschen.

## Ablauf je Sitzung

1. **Begrüßung (5 min):** „Wir testen das Spiel, nicht dich. Wenn etwas unklar ist, liegt es am Spiel.“
2. **Lautes Denken üben (3 min):** An einer Alltagsaufgabe zeigen, wie man beim Arbeiten laut sagt, was man denkt („Ich lese gerade … ich glaube, das heißt …“).
3. **Spielen (30 min):** Die Testleitung hilft **nicht** inhaltlich. Erlaubt ist nur: „Was denkst du gerade?“, „Was würdest du jetzt tun?“, „Was erwartest du?“. Erst nach 3 Minuten völligem Stillstand darf ein Tipp kommen. Das wird im Bogen notiert.
4. **Kurzer Fragebogen (5 min)**, siehe unten.
5. **Nachgespräch (5 min):** „Was war am schwierigsten?“, „Welcher Text war unklar?“, „Hättest du ohne Hinweise weitergemacht?“

## Beobachtungsbogen (je Mission eine Zeile)

| Mission | Start (Uhrzeit) | Ende | Versuche | Hinweisstufen genutzt (1/2/3) | Wo hängt die Person? (Zeile/Text/Konzept) | Text nicht verstanden (Zitat) | Fehlermeldung gelesen? hilfreich? (ja/teils/nein) | Tipp der Testleitung nötig? | Stimmung (😀/😐/😣) |
|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | |

Zusätzlich frei notieren:
- Wörter, über die die Person stolpert, oder die sie anders verwendet (z. B. „Speicher“ statt „Variable“)
- Momente, in denen die Person die Story überspringt, und ob die Aufgabe danach trotzdem verstanden wird
- Bedienprobleme (Bausteinleiste, Parsons per Touch, Abspielen der Ausführung)
- Ob die Visualisierung (Variablenkisten, Maschinen) angeschaut wird

## Fragebogen nach der Sitzung (Skala 1 = stimmt gar nicht … 4 = stimmt genau)

1. Ich wusste meistens, was ich tun soll.
2. Die Texte der Aufgaben waren verständlich.
3. Die Fehlermeldungen haben mir geholfen, den Fehler zu finden.
4. Die Hinweise haben geholfen, ohne die Lösung zu verraten.
5. Der Live-Einsatz war spannend und fair.
6. Ich möchte weiterspielen.
7. Offene Frage: Was sollten wir unbedingt ändern?

## Kriterien: Wann muss eine Mission überarbeitet werden?

Eine Mission kommt auf die Überarbeitungsliste, wenn **eines** davon zutrifft:

- **Mehr als die Hälfte** der Teilnehmenden braucht für eine Simulator-Mission länger als **10 Minuten** (Live-Einsatz: 15 Minuten).
- **Zwei oder mehr** Personen öffnen Hinweisstufe 3 (Lösung), oder die Testleitung muss inhaltlich helfen.
- **Zwei oder mehr** Personen verstehen denselben Satz im Auftrag oder in einer Fehlermeldung nicht oder anders als gemeint.
- Eine Person löst die Aufgabe **ohne das Lernziel** (z. B. Werte abgeschrieben, Lösung durch Probieren ohne Verständnis; im Nachgespräch fragen: „Warum funktioniert das jetzt?“).
- Im Fragebogen liegen die Mittelwerte zu Frage 1, 2 oder 3 **unter 2,5**.

Nach jeder Überarbeitung: `npm run qa` ausführen (automatische Prüfungen) und die Mission mit einer neuen Person erneut testen.
