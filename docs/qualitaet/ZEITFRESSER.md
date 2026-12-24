# Zeitfresser (Teil A, gemessen am 24.12.2026)

Quelle aller Zahlen: `python3 -X utf8 tools/durchsatz.py --ab 2026-12-12` (Git-Log plus Maengelliste) und Zeitmessung der Befehle. Gewinn-Spalte ist eine **Schaetzung** und als solche markiert.

## Ausgangszahlen
| Messwert | Wert | Quelle |
|---|---|---|
| Commits gesamt auf andere-liga | 556 (ab 28.11.2026) | `git rev-list --count HEAD` |
| Commits 12. bis 15.12. (Spiel-Phase) | 300 in 38,7 aktiven Stunden, davon 226 mit Aenderung unter `src/` (75 %) | durchsatz.py |
| Commits 19. bis 24.12. (Modell-Phase) | 179 in 28,3 aktiven Stunden, davon 89 mit `src/` (50 %); am 24.12.: 7 Commits, 0 mit `src/` | durchsatz.py |
| Maengel gesamt | 733, davon 274 erledigt mit Beweisstufe B oder A (37 %) | durchsatz.py |
| Erledigt mit B/A je aktiver Stunde | 12.-15.12.: 5,29 | 16.-24.12.: 2,34 | 23.12.: 0,43 | durchsatz.py |
| Nur ein Maengel-Beleg mit Stufe A | 1 von 733 | `grep` auf (A) |
| Laufzeit Release-Gate | 11,2 s | `time` |
| Laufzeit `tests/run_all.luau` | 1,3 s | `time` |
| Laufzeit `selene src` | 1,6 s | `time` |
| Laufzeit `docs_zahlen_schreiben` | 0,4 s | `time` |
| Studio-Start bis spielbar | nicht einzeln gemessen (unbekannt); in jedem Skript warte ich 20 s | Skripte |

Gegenprobe der Durchsatzzahl: zweites Verfahren (Maengel-Zeilen aus dem Log gegen die heutige Datei) gab dieselben Werte (274 von 733).

## Tabelle Zeitfresser (nach geschaetztem Gewinn sortiert)
| Rang | Zeitfresser | Beleg (gemessen) | Gegenmassnahme | Geschaetzter Gewinn (Schaetzung) |
|---|---|---|---|---|
| 1 | Die Arbeit ist von Spielaenderungen zu Modell-Handarbeit gewandert: Anteil Commits mit `src/` 75 % auf 50 % auf 0 % (24.12.) | durchsatz.py | Wochenziel-Tafel: je Tag mindestens ein sichtbares Spiel-Paket (Randidee 111); Warteschlange fuer den User, damit ich nie warte | hoch: bis zu 2x B-Aenderungen je Stunde zurueck |
| 2 | Eine Lieferung nach der anderen von Hand in Claude Design (nur der User kann) | 3 von 80 Modellen angenommen | Welle plus Stapel, Warteschlange mit Reihenfolge nach Spielwirkung (docs/WARTESCHLANGE_USER.md) | hoch, haengt am User |
| 3 | Pro Modell 4 bis 6 Einzelschritte und ein Satz des Users (LavaSlug: 2 Uploads, SnowGolem: 1) | Sitzungsverlauf | `tools/referenzen/stapel.py` plus `bb_stapel.luau`: 5 bis 10 Modelle, ein Satz, ein Gate, ein Commit | mittel bis hoch |
| 4 | Foto-Aufbau im Spiel: LavaSlug brauchte 9 Anlaeufe (schwarzes Bild: Welt nicht geladen, Figur gestorben, Kamera von Spiel ueberschrieben) | Sitzungsverlauf | Vorlagen-Foto-Szene im Himmel (Randidee 100) mit festem Skript | mittel |
| 5 | Doku-Pflege je Commit in 5 bis 7 Dateien (Maengel, WERKZEUGE, HANDOFF, modellplan, Memory, ZAHLEN) | Commits 86f3745, 2e364f9 | Tagesbericht-Datei aus Skript statt Prosa (`durchsatz.py --tagesbericht`), Doku nur noch einmal je Teil | mittel |
| 6 | Kontextverlust: die Sitzung wurde in diesem Auftrag schon zweimal verdichtet | Zusammenfassungen am Sitzungsanfang | kurze Standdatei `docs/AGENT_HANDOFF.md` ist da; neu: ENTSCHEIDUNGEN.md, damit nichts erneut erklaert wird | mittel |
| 7 | Messfehler und verworfene Arbeit: 1 Upload verworfen (dunkle Vertexfarben), 1 Bildratenlauf mit 0 Gegnern (zwei ZoneEnemies-Ordner) | Maengel M-0722, M-0736 | Probemodell zuerst, Trockenlauf, Voraussetzung vor der Messung pruefen (stapel.py, Foto-Skript) | mittel |
| 8 | Fragen und Freigaben an den User (4 Saetze fuer 2 Modelle und die Place) | Sitzungsverlauf | ENTSCHEIDUNGEN.md: Standardantworten; Fragen nur bei Geld, Upload, Veroeffentlichung, Loeschen | mittel |
| 9 | Unteragenten kosten viel fuer wenig: Inventar 137 k Tokens, 108 Aufrufe, 226 s; Luecken 118 k Tokens, 108 s; jeder Bericht braucht Stichproben | Agentenlaeufe heute | Agenten nur fuer gleichartige breite Suchen, Haiku/sucher wo moeglich, Berichte als Datei mit Stichprobenliste | klein bis mittel |
| 10 | Maengelliste waechst schneller als sie schrumpft (733 Zeilen, 276 offen), keine Rangfolge | maengelliste.md | Wert-durch-Aufwand-Sortierung in der Warteschlange, nur Maengel mit Spielwirkung zaehlen | mittel |
| 11 | Animationen: kommen beim Upload nicht mit, Abspieler fehlt (nur Daten gelesen, nicht abgespielt) | M-0721, glb_clips.py | Clip-Daten aus der GLB ins Spiel (Arbeitspaket AP-1 in LAUNCH_LANDKARTE.md) | hoch fuer das Aussehen, nicht fuer Tempo |
| 12 | Handy und echtes Geraet fehlen: Stufe A = 1 Beleg | maengelliste.md | Warteschlange-Eintrag 1, Handy-Bildraten-Tor, Handy-Foto | hoch fuer Qualitaet |
| 13 | Gemeinsamer Limit-Topf mit Claude Design, Verbrauch je Aufgabe unbekannt | LIMIT_PLAN.md | Kosten-Zaehler: User liefert vor und nach einem Lauf die Prozentzahlen (Randidee 119) | unbekannt |

## Widerlegt (kein Zeitfresser)
- **Release-Gate und Tests:** zusammen unter 15 s je Commit. Beschleunigung bringt fast nichts. Das neue `tools/vorab.py` (0,6 s fuer 265 Dateien) faengt Dateiebene-Fehler nur frueher.
