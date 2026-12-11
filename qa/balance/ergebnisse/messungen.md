# Messungen (automatisch erzeugt von `qa/balance/messen.py`)

Zeiten = Modellrechnung mit den Annahmen aus `ZEITMODELL` (Leser:in liest alles, keine Hinweise, durchschnittlich viele Läufe). Zählwerte sind belegt.

## Kapitel: Zeitanteile und Text

| Kap. | Missionen (Sim/Live) | Modellzeit gesamt | aktiv Code | Anleitung lesen | Story | Animation | Navigation/Laden | **Anteil aktiv** | aktiv+Anleitung | Story-Wörter (opt.) | Auftrag-Wörter (max) | längste Strecke ohne Eingabe |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 Erwachen | 3 (3/0) | 7:27 | 5:04 | 0:30 | 1:15 | 0:00 | 0:38 | **68 %** | 75 % | 174 (64) | 80 (33) | 0:43 (k00_m01_vorhersage_status) |
| 1 Notstrom | 10 (9/1) | 22:48 | 17:05 | 2:29 | 1:54 | 0:14 | 1:05 | **75 %** | 86 % | 257 (0) | 398 (98) | 0:51 (k01_m08_parsons_reserve → k01_m09_schreiben_kuehlung) |
| 2 Radar | 9 (8/1) | 23:21 | 18:10 | 2:17 | 1:36 | 0:18 | 1:00 | **78 %** | 88 % | 217 (0) | 366 (72) | 0:44 (k02_m09_live_radarwache) |
| 3 Abwehr | 9 (8/1) | 24:30 | 18:57 | 2:33 | 1:46 | 0:14 | 1:00 | **77 %** | 88 % | 242 (0) | 408 (92) | 0:52 (k03_m09_live_schwarmabwehr) |
| 4 Mutterschiff | 9 (8/1) | 32:18 | 27:07 | 2:14 | 1:43 | 0:14 | 1:00 | **84 %** | 91 % | 232 (0) | 358 (78) | 0:48 (k04_m09_live_mutterschiff) |
| 5 Werkzeugkasten | 9 (8/1) | 26:15 | 20:46 | 2:23 | 1:50 | 0:16 | 1:00 | **79 %** | 88 % | 250 (0) | 380 (98) | 0:57 (k05_m09_live_werkzeugtest) |
| 6 Daten-Forensik | 9 (8/1) | 26:38 | 20:43 | 2:58 | 1:43 | 0:14 | 1:00 | **78 %** | 89 % | 231 (0) | 474 (113) | 0:57 (k06_m09_live_spurensicherung) |
| 7 Sensordaten | 9 (8/1) | 33:05 | 27:34 | 2:33 | 1:44 | 0:14 | 1:00 | **83 %** | 91 % | 237 (0) | 407 (89) | 0:44 (k07_m09_live_stoersignal) |
| F Stationskern | 6 (2/4) | 29:18 | 22:52 | 2:30 | 2:11 | 0:59 | 0:45 | **78 %** | 87 % | 296 (0) | 401 (101) | 0:56 (fin_m02_reparatur_kernzugang → fin_m03_live_stufe1_radar) |
| **Summe** | 73 | 225:40 | 178:18 | 20:27 | 15:42 | 2:43 | 8:28 | **79 %** | 88 % | 2136 | 3272 | |

## Missionen

| Mission | Typ | Modus | PRIMM | Maschine | Wörter Auftrag | Wörter Story | Code lesen / Lösung (Zeilen) | Modell aktiv | Modell gesamt | vor 1. Eingabe |
|---|---|---|---|---|---|---|---|---|---|---|
| k00_m01_vorhersage_status | vorhersage | simulator | predict | – | 19 | 23 | 3 / 0 | 0:52 | 1:14 | 0:07 |
| k00_m02_veraendern_meldung | veraendern | simulator | modify | – | 28 | 0 | 2 / 3 | 1:18 | 1:34 | 0:10 |
| k00_m03_schreiben_systemcheck | schreiben | simulator | make | – | 33 | 34 | 0 / 3 | 2:54 | 3:26 | 0:12 |
| k01_m01_vorhersage_energie | vorhersage | simulator | predict | – | 19 | 0 | 3 / 0 | 0:44 | 0:56 | 0:07 |
| k01_m02_ausfuehren_reserve | vorhersage | simulator | run | energieverteiler | 28 | 0 | 5 / 0 | 0:57 | 1:13 | 0:10 |
| k01_m03_zeilen_zuweisung | zeile_anklicken | simulator | investigate | – | 18 | 27 | 6 / 0 | 1:07 | 1:31 | 0:07 |
| k01_m04_vorhersage_reihenfolge | vorhersage | simulator | investigate | – | 20 | 0 | 4 / 0 | 0:50 | 1:02 | 0:08 |
| k01_m05_reparatur_text_zahl | reparatur | simulator | modify | – | 20 | 28 | 4 / 4 | 1:30 | 1:55 | 0:20 |
| k01_m06_veraendern_shuttles | veraendern | simulator | modify | – | 47 | 32 | 2 / 4 | 1:58 | 2:35 | 0:32 |
| k01_m07_veraendern_labor | veraendern | simulator | modify | energieverteiler | 46 | 0 | 4 / 5 | 1:30 | 1:52 | 0:17 |
| k01_m08_parsons_reserve | parsons | simulator | make | – | 34 | 33 | 0 / 4 | 1:38 | 2:10 | 0:13 |
| k01_m09_schreiben_kuehlung | schreiben | simulator | make | – | 98 | 0 | 0 / 3 | 2:54 | 3:36 | 0:37 |
| k01_m10_live_notstrom | schreiben | live | make | energieverteiler | 68 | 43 | 1 / 5 | 3:58 | 5:02 | 0:45 |
| k02_m01_vorhersage_vergleich | vorhersage | simulator | predict | – | 25 | 0 | 3 / 0 | 0:44 | 0:58 | 0:09 |
| k02_m02_ausfuehren_einstufung | vorhersage | simulator | run | – | 27 | 0 | 6 / 0 | 1:12 | 1:28 | 0:10 |
| k02_m03_zeilen_zweig | zeile_anklicken | simulator | investigate | – | 30 | 36 | 8 / 0 | 1:24 | 1:56 | 0:27 |
| k02_m04_reparatur_gleich | reparatur | simulator | investigate | radar | 38 | 0 | 5 / 5 | 1:36 | 1:55 | 0:14 |
| k02_m05_reparatur_grenze | reparatur | simulator | modify | radar | 35 | 0 | 5 / 5 | 1:36 | 1:54 | 0:13 |
| k02_m06_veraendern_stufen | veraendern | simulator | modify | radar | 36 | 36 | 5 / 7 | 2:16 | 2:50 | 0:14 |
| k02_m07_parsons_kennung | parsons | simulator | make | radar | 53 | 0 | 0 / 5 | 1:50 | 2:15 | 0:20 |
| k02_m08_schreiben_schild | schreiben | simulator | make | anzeige | 50 | 0 | 0 / 2 | 2:09 | 2:33 | 0:19 |
| k02_m09_live_radarwache | schreiben | live | make | radar | 72 | 38 | 0 / 6 | 5:22 | 6:29 | 0:44 |
| k03_m01_vorhersage_durchlaeufe | vorhersage | simulator | predict | – | 24 | 0 | 4 / 0 | 0:42 | 0:56 | 0:09 |
| k03_m02_ausfuehren_welle | vorhersage | simulator | run | – | 27 | 0 | 3 / 0 | 0:50 | 1:05 | 0:10 |
| k03_m03_zeilen_summe | zeile_anklicken | simulator | investigate | – | 18 | 39 | 5 / 0 | 1:07 | 1:35 | 0:07 |
| k03_m04_reparatur_endlos | reparatur | simulator | investigate | anzeige | 45 | 41 | 4 / 5 | 1:30 | 2:09 | 0:34 |
| k03_m05_reparatur_startwert | reparatur | simulator | modify | anzeige | 50 | 0 | 4 / 4 | 1:30 | 1:54 | 0:19 |
| k03_m06_veraendern_sektoren | veraendern | simulator | modify | – | 52 | 0 | 2 / 2 | 1:18 | 1:42 | 0:20 |
| k03_m07_parsons_abwehr | parsons | simulator | make | anzeige | 52 | 33 | 0 / 7 | 2:14 | 2:53 | 0:20 |
| k03_m08_schreiben_schild | schreiben | simulator | make | anzeige | 48 | 0 | 0 / 5 | 4:24 | 4:47 | 0:18 |
| k03_m09_live_schwarmabwehr | schreiben | live | make | anzeige | 92 | 40 | 0 / 6 | 5:22 | 6:34 | 0:52 |
| k04_m01_vorhersage_index | vorhersage | simulator | predict | – | 19 | 0 | 2 / 0 | 0:36 | 0:48 | 0:07 |
| k04_m02_ausfuehren_laenge | vorhersage | simulator | run | – | 25 | 0 | 3 / 0 | 0:49 | 1:03 | 0:09 |
| k04_m03_zeilen_fracht | zeile_anklicken | simulator | investigate | – | 18 | 39 | 7 / 0 | 1:19 | 1:47 | 0:07 |
| k04_m04_reparatur_index | reparatur | simulator | investigate | – | 29 | 33 | 2 / 2 | 1:18 | 1:48 | 0:25 |
| k04_m05_veraendern_abwehrplan | veraendern | simulator | modify | band | 38 | 0 | 4 / 8 | 3:30 | 3:49 | 0:14 |
| k04_m06_veraendern_emp | veraendern | simulator | modify | – | 45 | 31 | 3 / 6 | 2:44 | 3:20 | 0:17 |
| k04_m07_parsons_filter | parsons | simulator | make | band | 41 | 0 | 0 / 5 | 1:50 | 2:10 | 0:15 |
| k04_m08_schreiben_muster | schreiben | simulator | make | band | 65 | 0 | 0 / 6 | 5:09 | 5:38 | 0:24 |
| k04_m09_live_mutterschiff | schreiben | live | make | band | 78 | 41 | 0 / 12 | 9:52 | 10:59 | 0:48 |
| k05_m01_vorhersage_aufruf | vorhersage | simulator | predict | – | 25 | 0 | 6 / 0 | 1:08 | 1:22 | 0:09 |
| k05_m02_ausfuehren_arbeitsbereich | vorhersage | simulator | run | – | 29 | 45 | 6 / 0 | 1:15 | 1:49 | 0:11 |
| k05_m03_vorhersage_print_return | vorhersage | simulator | investigate | – | 20 | 31 | 8 / 0 | 1:23 | 1:49 | 0:08 |
| k05_m04_reparatur_return | reparatur | simulator | investigate | anzeige | 45 | 0 | 3 / 3 | 1:24 | 1:46 | 0:17 |
| k05_m05_reparatur_parameter | reparatur | simulator | modify | anzeige | 42 | 29 | 3 / 3 | 1:24 | 1:58 | 0:29 |
| k05_m06_veraendern_werkzeug | veraendern | simulator | modify | anzeige | 43 | 0 | 3 / 5 | 2:04 | 2:25 | 0:16 |
| k05_m07_parsons_sortieranlage | parsons | simulator | make | band | 28 | 0 | 0 / 6 | 2:02 | 2:18 | 0:10 |
| k05_m08_schreiben_abwehr | schreiben | simulator | make | band | 50 | 0 | 8 / 13 | 5:12 | 5:36 | 0:19 |
| k05_m09_live_werkzeugtest | schreiben | live | make | band | 98 | 45 | 3 / 8 | 4:55 | 6:13 | 0:57 |
| k06_m01_vorhersage_split | vorhersage | simulator | predict | – | 28 | 0 | 3 / 0 | 0:44 | 1:00 | 0:10 |
| k06_m02_ausfuehren_strip | vorhersage | simulator | run | – | 31 | 0 | 4 / 0 | 0:59 | 1:16 | 0:12 |
| k06_m03_zeilen_ergebnis | zeile_anklicken | simulator | investigate | – | 24 | 33 | 6 / 0 | 1:15 | 1:43 | 0:09 |
| k06_m04_reparatur_lower | reparatur | simulator | investigate | – | 43 | 39 | 2 / 2 | 1:18 | 1:56 | 0:33 |
| k06_m05_veraendern_filter | veraendern | simulator | modify | band | 55 | 0 | 5 / 6 | 1:36 | 2:02 | 0:21 |
| k06_m06_parsons_zeitstempel | parsons | simulator | make | – | 51 | 21 | 0 / 6 | 2:02 | 2:36 | 0:19 |
| k06_m07_schreiben_chiffre | schreiben | simulator | make | – | 55 | 0 | 3 / 8 | 4:42 | 5:08 | 0:21 |
| k06_m08_schreiben_frachtbilanz | schreiben | simulator | make | – | 74 | 0 | 3 / 7 | 3:57 | 4:30 | 0:28 |
| k06_m09_live_spurensicherung | schreiben | live | make | band | 113 | 32 | 3 / 7 | 4:10 | 5:27 | 0:57 |
| k07_m01_vorhersage_abc | vorhersage | simulator | predict | – | 18 | 0 | 3 / 0 | 0:43 | 0:55 | 0:07 |
| k07_m02_ausfuehren_try | vorhersage | simulator | run | – | 27 | 43 | 9 / 0 | 1:46 | 2:20 | 0:10 |
| k07_m03_reparatur_absturz | reparatur | simulator | investigate | anzeige | 42 | 0 | 2 / 5 | 1:18 | 1:39 | 0:16 |
| k07_m04_zeilen_zu_breit | zeile_anklicken | simulator | investigate | – | 36 | 73 | 7 / 0 | 1:22 | 2:12 | 0:32 |
| k07_m05_veraendern_mittelwert | veraendern | simulator | modify | anzeige | 41 | 0 | 5 / 7 | 2:16 | 2:36 | 0:15 |
| k07_m06_veraendern_kanal | veraendern | simulator | modify | – | 44 | 0 | 3 / 6 | 2:44 | 3:06 | 0:16 |
| k07_m07_parsons_gueltig | parsons | simulator | make | band | 38 | 0 | 0 / 8 | 2:26 | 2:45 | 0:14 |
| k07_m08_schreiben_sensorleser | schreiben | simulator | make | anzeige | 72 | 0 | 3 / 10 | 6:12 | 6:44 | 0:27 |
| k07_m09_live_stoersignal | schreiben | live | make | anzeige | 89 | 23 | 4 / 14 | 8:46 | 9:49 | 0:44 |
| fin_m01_vorhersage_kombiniert | vorhersage | simulator | predict | – | 27 | 0 | 12 / 0 | 1:39 | 1:54 | 0:10 |
| fin_m02_reparatur_kernzugang | reparatur | simulator | investigate | anzeige | 47 | 40 | 5 / 7 | 1:36 | 2:16 | 0:18 |
| fin_m03_live_stufe1_radar | schreiben | live | make | radar | 79 | 19 | 2 / 6 | 4:04 | 5:04 | 0:39 |
| fin_m04_live_stufe2_wellen | schreiben | live | make | anzeige | 84 | 21 | 3 / 7 | 4:10 | 5:11 | 0:41 |
| fin_m05_live_stufe3_angriffsplan | schreiben | live | make | band | 63 | 23 | 11 / 14 | 4:13 | 5:07 | 0:34 |
| fin_m06_live_stufe4_kernsensoren | schreiben | live | make | band | 101 | 29 | 3 / 11 | 7:10 | 8:21 | 0:52 |

## Abfolge der Missionstypen

| Kap. | Abfolge (Typ) | Interaktion | gleicher Typ ≥ 3 in Folge | Tippen ≥ 4 in Folge | Maschinen |
|---|---|---|---|---|---|
| 0 | V Ä S | w t t | – | – | – |
| 1 | V V Z V R Ä Ä P S S* | w w w w t t t o t t | – | 4× ab Nr. 1 | energieverteiler |
| 2 | V V Z R R Ä P S S* | w w w t t t o t t | – | – | anzeige, radar |
| 3 | V V Z R R Ä P S S* | w w w t t t o t t | – | – | anzeige |
| 4 | V V Z R Ä Ä P S S* | w w w t t t o t t | – | – | band |
| 5 | V V V R R Ä P S S* | w w w t t t o t t | vorhersage×3 ab Nr. 1 | – | anzeige, band |
| 6 | V V Z R Ä P S S S* | w w w t t o t t t | schreiben×3 ab Nr. 7 | – | band |
| 7 | V V R Z Ä Ä P S S* | w w t w t t o t t | – | – | anzeige, band |
| F | V R S* S* S* S* | w t t t t t | schreiben×4 ab Nr. 3 | 5× ab Nr. 2 | anzeige, band, radar |

Legende: V Vorhersage, Z Zeile anklicken, P Parsons, R Reparatur, Ä Verändern, S Schreiben, * Live. Interaktion: w wählen, o ordnen, t tippen.

## Konzepte: Wiederaufgreifen (verteiltes Üben)

| Konzept | erstes Kap. | Missionen | in Kapiteln | aktiv (ordnen/ändern/schreiben/live) in Kapiteln | später aktiv wieder | Rollen |
|---|---|---|---|---|---|---|
| Kommentar | 0 | 23 | 0, 1, 2, 3, 4, 5, F | 0, 1, 2, 3, 4, 5, F | 1, 2, 3, 4, 5, F | {'lesen': 1, 'ändern': 6, 'schreiben': 6, 'live': 5, 'reparieren': 5} |
| print() | 0 | 50 | 0, 1, 2, 3, 4, 5, 6, 7, F | 0, 1, 2, 3, 4, 7, F | 1, 2, 3, 4, 7, F | {'lesen': 24, 'ändern': 7, 'schreiben': 6, 'reparieren': 6, 'ordnen': 5, 'live': 2} |
| Akkumulator/Zähler | 1 | 22 | 1, 3, 4, 5, 6, 7, F | 1, 3, 4, 5, 6, 7, F | 3, 4, 5, 6, 7, F | {'lesen': 7, 'reparieren': 3, 'ordnen': 1, 'schreiben': 3, 'live': 5, 'ändern': 3} |
| Rechnen | 1 | 37 | 1, 3, 4, 5, 6, 7, F | 1, 3, 4, 5, 6, 7, F | 3, 4, 5, 6, 7, F | {'lesen': 12, 'reparieren': 6, 'ändern': 7, 'ordnen': 2, 'schreiben': 4, 'live': 6} |
| Zuweisung | 1 | 64 | 1, 2, 3, 4, 5, 6, 7, F | 1, 2, 3, 4, 5, 6, 7, F | 2, 3, 4, 5, 6, 7, F | {'lesen': 22, 'reparieren': 8, 'ändern': 9, 'ordnen': 7, 'schreiben': 8, 'live': 10} |
| f-String | 1 | 1 | 1 | 1 | **nie** | {'schreiben': 1} |
| input() | 1 | 3 | 1, 3 | 1, 3 | 3 | {'ändern': 1, 'ordnen': 2} |
| int() | 1 | 13 | 1, 3, 6, 7, F | 1, 3, 6, 7, F | 3, 6, 7, F | {'ändern': 1, 'ordnen': 3, 'schreiben': 2, 'lesen': 4, 'reparieren': 1, 'live': 2} |
| round() | 1 | 1 | 1 | 1 | **nie** | {'schreiben': 1} |
| Vergleich | 2 | 31 | 2, 3, 4, 5, 6, 7, F | 2, 3, 4, 5, 6, 7, F | 3, 4, 5, 6, 7, F | {'lesen': 4, 'reparieren': 4, 'ändern': 4, 'ordnen': 5, 'schreiben': 6, 'live': 8} |
| and/or | 2 | 8 | 2, 6, 7, F | 2, 6, 7, F | 6, 7, F | {'ordnen': 1, 'schreiben': 2, 'live': 5} |
| elif | 2 | 3 | 2, 4 | 2, 4 | 4 | {'ändern': 1, 'live': 2} |
| else | 2 | 9 | 2, 4 | 2, 4 | 4 | {'lesen': 2, 'reparieren': 2, 'ändern': 2, 'ordnen': 1, 'live': 2} |
| if | 2 | 30 | 2, 3, 4, 5, 6, 7, F | 2, 3, 4, 5, 6, 7, F | 3, 4, 5, 6, 7, F | {'lesen': 3, 'reparieren': 3, 'ändern': 6, 'ordnen': 5, 'live': 9, 'schreiben': 4} |
| for | 3 | 29 | 3, 4, 5, 6, 7, F | 3, 4, 5, 6, 7, F | 4, 5, 6, 7, F | {'lesen': 5, 'reparieren': 2, 'ändern': 5, 'ordnen': 5, 'live': 8, 'schreiben': 4} |
| range() | 3 | 8 | 3, 4 | 3, 4 | 4 | {'lesen': 3, 'reparieren': 1, 'ändern': 1, 'ordnen': 1, 'live': 1, 'schreiben': 1} |
| while | 3 | 2 | 3 | 3 | **nie** | {'reparieren': 1, 'schreiben': 1} |
| .append() | 4 | 12 | 4, 5, 6, 7, F | 4, 5, 6, 7, F | 5, 6, 7, F | {'lesen': 2, 'ändern': 2, 'ordnen': 3, 'live': 4, 'schreiben': 1} |
| Index | 4 | 11 | 4, 6, 7, F | 4, 6, 7, F | 6, 7, F | {'lesen': 4, 'reparieren': 1, 'schreiben': 2, 'ordnen': 1, 'live': 2, 'ändern': 1} |
| Liste | 4 | 15 | 4, 5, 6, 7, F | 4, 5, 6, 7, F | 5, 6, 7, F | {'lesen': 5, 'ändern': 2, 'ordnen': 3, 'live': 4, 'schreiben': 1} |
| Slicing | 4 | 1 | 4 | 4 | **nie** | {'schreiben': 1} |
| in | 4 | 5 | 4, 6, F | 4, 6, F | 6, F | {'ändern': 1, 'reparieren': 2, 'live': 2} |
| len() | 4 | 8 | 4, 6, 7, F | 4, 7, F | 7, F | {'lesen': 4, 'reparieren': 2, 'schreiben': 1, 'ändern': 1} |
| negativer Index | 4 | 1 | 4 | – | **nie** | {'lesen': 1} |
| Parameter | 5 | 28 | 5, 6, 7, F | 5, 6, 7, F | 6, 7, F | {'lesen': 5, 'reparieren': 5, 'ändern': 4, 'ordnen': 3, 'schreiben': 4, 'live': 7} |
| def | 5 | 28 | 5, 6, 7, F | 5, 6, 7, F | 6, 7, F | {'lesen': 5, 'reparieren': 5, 'ändern': 4, 'ordnen': 3, 'schreiben': 4, 'live': 7} |
| return | 5 | 28 | 5, 6, 7, F | 5, 6, 7, F | 6, 7, F | {'lesen': 5, 'reparieren': 5, 'ändern': 4, 'ordnen': 3, 'schreiben': 4, 'live': 7} |
| .lower() | 6 | 6 | 6, F | 6, F | F | {'lesen': 2, 'reparieren': 1, 'schreiben': 1, 'live': 2} |
| .replace() | 6 | 2 | 6 | 6 | **nie** | {'lesen': 1, 'schreiben': 1} |
| .split() | 6 | 5 | 6, F | 6, F | F | {'lesen': 1, 'ordnen': 1, 'schreiben': 1, 'live': 2} |
| .startswith() | 6 | 1 | 6 | 6 | **nie** | {'ändern': 1} |
| .strip() | 6 | 3 | 6, F | 6, F | F | {'lesen': 1, 'schreiben': 1, 'live': 1} |
| is None | 7 | 1 | 7 | 7 | **nie** | {'schreiben': 1} |
| try/except | 7 | 9 | 7, F | 7, F | F | {'lesen': 3, 'reparieren': 1, 'ändern': 1, 'ordnen': 1, 'schreiben': 1, 'live': 2} |

## Übung vor Leistung (je Live-Einsatz und Konzept)

| Live-Einsatz | Konzept | Simulator-Missionen im Kapitel davor (davon ordnen/ändern/schreiben) | Missionen insgesamt davor |
|---|---|---|---|
| k01_m10_live_notstrom | Kommentar | 2 (2) | 5 |
| k02_m09_live_radarwache | Kommentar | 4 (4) | 10 |
| k02_m09_live_radarwache | Vergleich | 8 (5) | 8 |
| k02_m09_live_radarwache | and/or | 2 (2) | 2 |
| k02_m09_live_radarwache | elif | 1 (1) | 1 |
| k02_m09_live_radarwache | else | 6 (4) | 6 |
| k02_m09_live_radarwache | if | 6 (4) | 6 |
| k03_m09_live_schwarmabwehr | Akkumulator/Zähler | 6 (4) | 10 |
| k03_m09_live_schwarmabwehr | Kommentar | 4 (4) | 15 |
| k03_m09_live_schwarmabwehr | for | 6 (3) | 6 |
| k03_m09_live_schwarmabwehr | range() | 6 (3) | 6 |
| k04_m09_live_mutterschiff | .append() | 3 (2) | 3 |
| k04_m09_live_mutterschiff | Akkumulator/Zähler | 2 (2) | 13 |
| k04_m09_live_mutterschiff | Kommentar | 4 (4) | 20 |
| k04_m09_live_mutterschiff | Liste | 5 (2) | 5 |
| k04_m09_live_mutterschiff | Vergleich | 4 (4) | 16 |
| k04_m09_live_mutterschiff | elif | 0 (0) | 2 ⚠ |
| k04_m09_live_mutterschiff | else | 1 (1) | 8 |
| k04_m09_live_mutterschiff | for | 4 (4) | 11 |
| k04_m09_live_mutterschiff | if | 4 (4) | 12 |
| k05_m09_live_werkzeugtest | Akkumulator/Zähler | 2 (1) | 16 |
| k05_m09_live_werkzeugtest | Parameter | 8 (5) | 8 |
| k05_m09_live_werkzeugtest | Vergleich | 2 (2) | 19 |
| k05_m09_live_werkzeugtest | def | 8 (5) | 8 |
| k05_m09_live_werkzeugtest | for | 2 (2) | 14 |
| k05_m09_live_werkzeugtest | if | 3 (3) | 16 |
| k05_m09_live_werkzeugtest | return | 8 (5) | 8 |
| k06_m09_live_spurensicherung | .append() | 1 (1) | 7 |
| k06_m09_live_spurensicherung | .lower() | 4 (2) | 4 |
| k06_m09_live_spurensicherung | .split() | 3 (2) | 3 |
| k06_m09_live_spurensicherung | Index | 3 (2) | 8 |
| k06_m09_live_spurensicherung | Liste | 1 (1) | 9 |
| k06_m09_live_spurensicherung | Parameter | 5 (5) | 14 |
| k06_m09_live_spurensicherung | and/or | 0 (0) | 3 |
| k06_m09_live_spurensicherung | def | 5 (5) | 14 |
| k06_m09_live_spurensicherung | for | 3 (3) | 18 |
| k06_m09_live_spurensicherung | if | 3 (3) | 20 |
| k06_m09_live_spurensicherung | in | 1 (1) | 2 |
| k06_m09_live_spurensicherung | return | 5 (5) | 14 |
| k07_m09_live_stoersignal | Akkumulator/Zähler | 2 (1) | 20 |
| k07_m09_live_stoersignal | Parameter | 6 (5) | 21 |
| k07_m09_live_stoersignal | Vergleich | 2 (2) | 24 |
| k07_m09_live_stoersignal | and/or | 1 (1) | 5 |
| k07_m09_live_stoersignal | def | 6 (5) | 21 |
| k07_m09_live_stoersignal | for | 4 (3) | 23 |
| k07_m09_live_stoersignal | if | 2 (2) | 23 |
| k07_m09_live_stoersignal | int() | 6 (3) | 10 |
| k07_m09_live_stoersignal | return | 6 (5) | 21 |
| k07_m09_live_stoersignal | try/except | 6 (4) | 6 |
| fin_m03_live_stufe1_radar | Parameter | 2 (1) | 24 |
| fin_m03_live_stufe1_radar | Vergleich | 2 (1) | 27 |
| fin_m03_live_stufe1_radar | and/or | 0 (0) | 6 |
| fin_m03_live_stufe1_radar | def | 2 (1) | 24 |
| fin_m03_live_stufe1_radar | if | 2 (1) | 26 |
| fin_m03_live_stufe1_radar | return | 2 (1) | 24 |
| fin_m04_live_stufe2_wellen | Akkumulator/Zähler | 0 (0) | 21 |
| fin_m04_live_stufe2_wellen | Parameter | 2 (1) | 25 |
| fin_m04_live_stufe2_wellen | Vergleich | 2 (1) | 28 |
| fin_m04_live_stufe2_wellen | def | 2 (1) | 25 |
| fin_m04_live_stufe2_wellen | for | 2 (1) | 26 |
| fin_m04_live_stufe2_wellen | if | 2 (1) | 27 |
| fin_m04_live_stufe2_wellen | return | 2 (1) | 25 |
| fin_m05_live_stufe3_angriffsplan | .append() | 1 (0) | 10 |
| fin_m05_live_stufe3_angriffsplan | .lower() | 0 (0) | 5 |
| fin_m05_live_stufe3_angriffsplan | .strip() | 0 (0) | 2 ⚠ |
| fin_m05_live_stufe3_angriffsplan | Kommentar | 0 (0) | 22 |
| fin_m05_live_stufe3_angriffsplan | Liste | 1 (0) | 13 |
| fin_m05_live_stufe3_angriffsplan | Parameter | 2 (1) | 26 |
| fin_m05_live_stufe3_angriffsplan | Vergleich | 2 (1) | 29 |
| fin_m05_live_stufe3_angriffsplan | def | 2 (1) | 26 |
| fin_m05_live_stufe3_angriffsplan | for | 2 (1) | 27 |
| fin_m05_live_stufe3_angriffsplan | if | 2 (1) | 28 |
| fin_m05_live_stufe3_angriffsplan | return | 2 (1) | 26 |
| fin_m06_live_stufe4_kernsensoren | .append() | 1 (0) | 11 |
| fin_m06_live_stufe4_kernsensoren | .split() | 0 (0) | 4 |
| fin_m06_live_stufe4_kernsensoren | Index | 0 (0) | 10 |
| fin_m06_live_stufe4_kernsensoren | Liste | 1 (0) | 14 |
| fin_m06_live_stufe4_kernsensoren | Parameter | 2 (1) | 27 |
| fin_m06_live_stufe4_kernsensoren | Vergleich | 2 (1) | 30 |
| fin_m06_live_stufe4_kernsensoren | and/or | 0 (0) | 7 |
| fin_m06_live_stufe4_kernsensoren | def | 2 (1) | 27 |
| fin_m06_live_stufe4_kernsensoren | for | 2 (1) | 28 |
| fin_m06_live_stufe4_kernsensoren | if | 2 (1) | 29 |
| fin_m06_live_stufe4_kernsensoren | in | 1 (1) | 4 |
| fin_m06_live_stufe4_kernsensoren | int() | 1 (0) | 12 |
| fin_m06_live_stufe4_kernsensoren | return | 2 (1) | 27 |
| fin_m06_live_stufe4_kernsensoren | try/except | 1 (0) | 8 |

## Ratbarkeit

| Mission | Typ | Art | Optionen | Ratechance | Zeilen gesamt / richtig |
|---|---|---|---|---|---|
| k00_m01_vorhersage_status | vorhersage | auswahl | 3 | 0.33 | – |
| k01_m01_vorhersage_energie | vorhersage | auswahl | 4 | 0.25 | – |
| k01_m02_ausfuehren_reserve | vorhersage | freitext | – | – | – |
| k01_m03_zeilen_zuweisung | zeile_anklicken | – | – | – | 6 / 2 |
| k01_m04_vorhersage_reihenfolge | vorhersage | auswahl | 4 | 0.25 | – |
| k02_m01_vorhersage_vergleich | vorhersage | auswahl | 4 | 0.25 | – |
| k02_m02_ausfuehren_einstufung | vorhersage | auswahl | 4 | 0.25 | – |
| k02_m03_zeilen_zweig | zeile_anklicken | – | – | – | 8 / 4 |
| k03_m01_vorhersage_durchlaeufe | vorhersage | freitext | – | – | – |
| k03_m02_ausfuehren_welle | vorhersage | auswahl | 4 | 0.25 | – |
| k03_m03_zeilen_summe | zeile_anklicken | – | – | – | 5 / 2 |
| k04_m01_vorhersage_index | vorhersage | auswahl | 4 | 0.25 | – |
| k04_m02_ausfuehren_laenge | vorhersage | auswahl | 4 | 0.25 | – |
| k04_m03_zeilen_fracht | zeile_anklicken | – | – | – | 7 / 3 |
| k05_m01_vorhersage_aufruf | vorhersage | auswahl | 4 | 0.25 | – |
| k05_m02_ausfuehren_arbeitsbereich | vorhersage | auswahl | 4 | 0.25 | – |
| k05_m03_vorhersage_print_return | vorhersage | auswahl | 4 | 0.25 | – |
| k06_m01_vorhersage_split | vorhersage | auswahl | 4 | 0.25 | – |
| k06_m02_ausfuehren_strip | vorhersage | auswahl | 4 | 0.25 | – |
| k06_m03_zeilen_ergebnis | zeile_anklicken | – | – | – | 6 / 2 |
| k07_m01_vorhersage_abc | vorhersage | auswahl | 4 | 0.25 | – |
| k07_m02_ausfuehren_try | vorhersage | auswahl | 4 | 0.25 | – |
| k07_m04_zeilen_zu_breit | zeile_anklicken | – | – | – | 7 / 2 |
| fin_m01_vorhersage_kombiniert | vorhersage | auswahl | 4 | 0.25 | – |

## Zeitmodell (Annahmen)

| Parameter | Wert |
|---|---|
| lesen_wpm | 160 |
| story_zeichen_pro_s | 90 |
| story_klick | 1.0 |
| code_zeile_lesen | 6.0 |
| entscheidung | 15.0 |
| parsons_block | 12.0 |
| zeile_schreiben | 45.0 |
| zeile_aendern | 40.0 |
| lauf | 3.0 |
| rueckmeldung_lesen | 10.0 |
| laeufe_reparatur | 2 |
| laeufe_veraendern | 2 |
| laeufe_schreiben | 3 |
| laeufe_parsons | 2 |
| einsaetze_live | 2 |
| welle_animation | 0.9 |
| navigation_mission | 5.0 |
| navigation_kapitel | 15.0 |
| pyodide_start | 8.0 |
