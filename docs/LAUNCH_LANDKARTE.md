# Launch-Landkarte SCRAP TITAN (24.12.2026)

Quelle: Inventar eines Unteragenten (13 von 13 Zitat-Stichproben und 4 Gegenzaehlungen vom Hauptagenten bestaetigt), Messungen vom 24.12. (Gate, Tests, Bildrate, Smoketest 40/0), Mangelliste (733 Zeilen, 274 mit B/A erledigt). Ampel: **rot** = Launch unmoeglich oder unbelegt, **gelb** = vorhanden, aber unbewiesen oder duenn, **gruen** = vorhanden und bewiesen (mindestens B). Stufe A (echtes Geraet) ist fast nirgends belegt, deshalb ist nichts "gruen mit A". "Unbekannt" heisst: nicht belegbar, Ort zum Nachsehen steht dabei.

## Ampel je Dimension
| Dimension | Ampel | Beweis | Groesster Mangel | Naechster Schritt |
|---|---|---|---|---|
| Kernschleife (schneiden, tragen, verkaufen, aufruesten) | gelb | B (Smoketest 40/0, PC) | Handy-Gefuehl unbekannt | Warteschlange 10 (Handy-Test), Wow-erster-Blick-Zeitmessung |
| Erste 60 Sekunden | gelb | C | FTUE 4 Schritte vorhanden, nie mit echtem Kind gesehen | Spielerzettel (Warteschlange f) |
| Fortschrittskurve | gelb | D | 5 Upgrades, CutterPower 17 Stufen, Rebirth: Kurve nicht simuliert | Wirtschafts-Simulator (Randidee 109) |
| Tag-1/Tag-7-Wiederkehr | gelb | D | Daily mit Serie, PlaytimeGift da; kein Offline-Verdienst (Entscheid 21.12.); Wirkung unbekannt | Analytics-Funnel auswerten, sobald Spieler da sind |
| Gegner, Bosse, Titanen (Spielregeln) | gruen-gelb | B | 40 Gegner mit Auftakt, 12 Bosse mit Phasen, 5 Titan-Klassen: Regeln da, Balance unbewiesen | Gegner-Zoo-Szene (Randidee 101) plus Schadenssimulation |
| Modelle (3D) | rot | B fuer 2 von 80 | 2 von 80 Claude-Design-Modellen im Spiel (LavaSlug, SnowGolem), Rest alte Bloecke | Wellen 1 bis 3 (Warteschlange a) |
| Animationen | gelb-rot | B (PC, idle und Angriff) | Abspieler gebaut, aber aus; Gehen, Treffer, Tod, Angriff gemessen (B, PC); PC ca. 8 FPS Kosten bei 20 Gegnern, Handy unbekannt | AP-1 Resttests, Handy-Messung, dann Schalter an |
| Welt und Zonen | gelb | D | 10 Zonen definiert; Himmel je Insel (M-0693), Hafen-Gegner ohne Config (M-0699) offen | AP-3 |
| UI fuer Kinder | gelb | B (PC) | Handy-Layout nur in Simulation geprueft; Glyphverbot erzwungen (Test 14) | Handy-Foto je Fenster, Device-Simulator-Skill |
| Audio | gelb | D | 19 Sound-Keys, 3 Musikstuecke; Mischung und Lautstaerke ungehoert | Hoertest (nur Du), Warteschlange 11 |
| Effekte | gelb | B | VFX-Pools <= 24 erzwungen; Kosten bei 20 Gegnern: ca. 10 FPS weniger am PC (71,5 auf 61,1) | Handy-Messung, Wenig-Effekte-Knopf |
| Wirtschaft und Balance | gelb | D | nur Konfigurationszahlen, keine Simulation | Wirtschafts-Simulator |
| Faire Monetarisierung | rot | D | 4 Gamepaesse plus 14 Produkte, alle IDs = 0; keine angezeigten Wahrscheinlichkeiten; kein Eintrag im Creator Dashboard | Warteschlange 15; Zufallsprodukte mit Quoten |
| Handy-Leistung | rot | unbekannt | Nie auf einem Handy gemessen; StreamingEnabled laut Doku an, im Repo nicht gesetzt | Handy-Bildraten-Tor (Randidee 105), Warteschlange 10 |
| Netzwerk, Server-Autoritaet | gelb | C | 94 RemoteEvents, 21 von 22 Handlern in Dateien mit SecurityAudit; DropScrap ohne SecurityAudit, aber mit Rate-Limiter und PlayerRemoving-Cleanup, wirkt nur auf eigene Daten (geprueft, kein Fehler) | Server-Authority-Skill, Angriffsprobe je Remote |
| Sicherheit allgemein | gelb | C | 180 SecurityAudit-Aufrufe in 39 Dateien; keine externe Pruefung | Hacker-Rolle der Prueferrollen |
| Datenspeicherung | gruen-gelb | C | ProfileStore, SCHEMA_VERSION 6, Autosave 60 s, Migration, Fallback; echter Ausfall nie getestet | Studio-Test mit Test-Speicher (Skill) |
| Moderation, Textfilter | gelb | C | Kein Freitext im Spiel gefunden (0 Treffer FilterStringAsync); Haustiernamen fest | Beibehalten; vor jedem Freitext erst Filter bauen |
| Barrierefreiheit | gelb | D | MuteAudio, ReducedMotion, DisableCameraShake, HideDamageNumbers da; Farbblind und Schriftgroesse fehlen; LowVfxMode wird gelesen, aber nie gesetzt (M-0757) | Knopf fuer Wenig Effekte (Ja/Nein-Liste 3), Schriftgroesse |
| Sprachen | gelb | D | de und en (ca. 820 Zeilen), keine weiteren | nach Launch |
| Spieleseite | rot | D | Kein Thumbnail final, kein Store-Icon in Dateien gefunden, Store-Text enthaelt Glyphen, Altersfreigabe nicht gemeldet | Warteschlange 13, 14, Bildwelle B |
| Analytics | gelb | D | Funnel 5 Schritte, 2 feste Custom-Events, 17 Wirtschaftslabels; keine Auswertung | Funnel-Dashboard in Creator Dashboard (nur Du) |
| Live-Ops | rot | D | Keine Live-Config (ConfigService 0 Treffer); 18 statische FeatureFlags (10 an, 8 aus); WORLD_EVENTS, GADGETS, Season Pass aus | AP-6 |
| Testabdeckung | gruen-gelb | B | 37 Lune-Pruefungen gruen, Gate 11 s, Smoketest 40/0; Spielgefuehl nicht testbar | Replay-Bots (Randidee 108) |
| Dokumentation | gelb | B | umfangreich, aber 23.12. mit 180 neuen Maengeln fast nur Doku (4 erledigt); Gefahr der Selbstbeschaeftigung | Wochenziel (Randidee 111) |

## Meilensteine (Aufwand in Arbeitspaketen = ein Commit mit Beleg; keine Zeitangaben erfunden)
| Meilenstein | Inhalt | Abnahme (pruefbar) | Pakete |
|---|---|---|---|
| **M1 Spielbar auf dem Handy** | Handy-Test, Handy-Bildrate gemessen, Wenig-Effekte-Knopf, erste 60 Sekunden ohne Hilfe | Warteschlange 10 beantwortet; Bildrate auf Handy gemessen und gemeldet; Stufe A fuer Kernschleife | 4 (Knopf, Messskript, Kinder-Standbild, Fotos) |
| **M2 Sieht aus wie ein Spiel der oberen Liga** | Wellen 1 bis 3 (Gegner Wueste/Moor, 3 Bosse, 8 Begleiter) im Spiel, Himmel und Boden fuer den Hafen | je Modell Foto PC plus Handy-Simulation, Messung gruen, Smoketest 0 Fehler | 21 Modelle ueber Stapel plus 6 |
| **M3 Es bewegt sich** | Animations-Abspieler (idle, walk, attack mit Auftakt, hit, death) hinter Schalter | Messwerte: Schlagmoment unter 0,15 s vom Auftakt, Bildrate mit 20 Gegnern auf PC mindestens 55 FPS | 3 |
| **M4 Spieleseite und Geld** | Thumbnail, Symbole, Altersfreigabe, Gamepass-IDs, Zufallsprodukte mit Quoten | alle 18 IDs ungleich 0, Kauftest im Studio-Testmodus, Seite ohne Glyphen | 5 (davon 4 nur Du) |
| **M5 Bindung** | Wochenziele, Tag-7-Belohnung pruefen, Analytics-Funnel lesbar, Live-Config fuer Preise | Funnel-Test-Simulator zeigt alle 5 Schritte; ein Live-Wert aenderbar ohne Neustart | 4 |
| **M6 Veroeffentlichen** | Zonen 4 bis 10 mit Modellen (Wellen 4 bis 7), Titanen, echte Spieler-Tests | 5 echte Kinder-Tests (Zettel), Gate gruen, Place gespeichert (nur auf Deinen Satz), Veroeffentlichung nur durch Dich | rund 40 |

## Kuerzester Weg zu "spielbar, huebsch, stabil"
1. Handy-Test jetzt (M1): ohne ihn sind alle Aussagen ueber Leistung und Gefuehl bestenfalls Stufe C.
2. Bildwelle A und Modellwellen 1 bis 3 (M2) in einem Stapel: ein Satz je Welle statt je Modell.
3. Animationen (M3), weil starre Figuren der groesste sichtbare Unterschied zu Top-10-Spielen sind.
4. Dann Spieleseite und Geld (M4), erst danach Zonen 4 bis 10.

**Wird weggelassen bis nach dem Launch:** weitere Sprachen, Titanen-Modelle (20, Zuordnung M-0698 offen), Season Pass, World-Events (Flag aus), Gadgets (Flag aus), Freitext fuer Haustiere, eigene Musik, Zusatz-Zonen-Effekte, alles Vorbereiten von Katalogen ohne Spielwirkung.

## Messlage
Durchsatz (`python3 -X utf8 tools/durchsatz.py`): erledigt mit Stufe B/A je aktiver Stunde 5,29 (12.-15.12.) gegen 2,34 (16.-24.12.). Nach dieser Offensive wird derselbe Wert in `docs/qualitaet/tagesbericht.md` taeglich neu erzeugt; das Ziel ist wieder mindestens 5.

## Arbeitspakete (AP), auf die oben verwiesen wird
| AP | Inhalt | Abnahme |
|---|---|---|
| AP-1 | Animations-Abspieler (**gebaut am 24.12., Schalter aus**): Motor6D-Kette statt WeldConstraint, Client-Controller, Server-Attribut AnimAtk, hinter FeatureFlags.ENEMY_ANIMATIONS; offen: Handy messen, Abtastrate fuer schnelle Stellen | Messwerte Schlagmoment gegen windup, Bildrate 20 Gegner |
| AP-2 | Einstellung "Wenig Effekte" mit Knopf (LowVfxMode setzen und speichern ohne neues Speicherfeld) | Schalter im Spiel sichtbar, Foto, Smoketest |
| AP-3 | Himmel je Insel, Hafen-Gegner mit Config, Titan-Zuordnung (M-0693, M-0698, M-0699) | je Punkt ein Foto |
| AP-4 | Zufallsprodukte mit angezeigten Wahrscheinlichkeiten und PolicyService | Foto der Anzeige, Test |
| AP-5 | Handy-Bildraten-Tor | Wert aus Device Simulator im Gate-Bericht |
| AP-6 | Live-Config fuer Preise und Flags (ConfigService), ohne neues Speicherfeld | ein Wert im Studio aenderbar ohne Neustart |
