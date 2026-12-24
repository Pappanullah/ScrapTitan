# Warteschlange fuer den User (Stand 24.12.2026)

Regel: Du arbeitest immer nur die oberste Zeile ab, ich arbeite parallel weiter. Jede Zeile hat hoechstens 5 Schritte. Wert/Aufwand = Spielwirkung geteilt durch Deine Minuten (Schaetzung von mir, nicht gemessen).
Was ich waehrenddessen tue, steht je Zeile. "Blockiert" heisst: das kann ich ohne Dich nicht beweisen oder starten.

## a) Claude Design (Modelle)
Regeln aus `docs/neubau-360/modelle/LIMIT_PLAN.md`: ein Lauf zur Zeit, kein grosser Lauf, wenn weniger als ein Drittel Limit uebrig ist, danach immer mein Satz mit Dateiname. Vor jedem Lauf und danach die zwei Prozentzahlen von claude.ai/settings/usage notieren (Limit-Kostenzaehler, Randidee 119).

| Rang | Aufgabe | Warum nur Du | Min | Schritte | Erkennungszeichen | Ich tue waehrenddessen | Blockiert ohne Dich |
|---|---|---|---|---|---|---|---|
| 1 | **Welle 1: Gegner Wueste und Moor**, ein Modell nach dem anderen, Reihenfolge: SandSkitter, CogBeetle, SpringJumper, DustDevilBot, ClockMender (5 aus den 10, Rest spaeter) | nur Du hast Claude Design | je 10 bis 15 | 1 In Claude Design den Inhalt von `docs\neubau-360\modelle\claude_design\pakete\<Zonenordner>\<Id>\PROMPT.md (Zonenordner z. B. 01_Wueste)` einfuegen (die Bilder im selben Ordner mit anhaengen). 2 Lauf abwarten, bis eine Seite mit dem Modell und einer Download-Schaltflaeche erscheint. 3 GLB und Seite (HTML) in den Ordner `docs\neubau-360\modelle\claude_design\eingang` legen, Namen egal. 4 Mir schreiben: `<Id> ist da` | Du siehst das Modell drehbar auf der Seite | Annahme (`annehmen.py`), Messung, weisse Fassung, Stapelvorbereitung | Gegner der Zone Wueste/Moor bleiben Wuerfel |
| 2 | **Messlauf 1 bis 3** (SandSkitter mit Opus, Sonnet, Haiku), nur wenn Modellwahl in Claude Design existiert | Modellwahl ist in der Oberflaeche | 30 | Anleitung in `docs\neubau-360\modelle\MODELLVERGLEICH.md` (5 Schritte): Modell waehlen, Prozentzahl vorher, Lauf, Prozentzahl nachher, "Lauf 1" an mich | Modellname unter dem Eingabefeld | Messtabelle fuellen | wissen, welches Modell Limit spart |
| 3 | **Welle 2: Bosse Hafen, Wueste, Moor** (RustKraken, ClockworkSphinx, BogMother) | wie 1 | je 20 | wie 1, aber nach Welle 1 | wie 1 | wie 1 | Bosse bleiben alte Bloecke |
| 4 | **Welle 3: Begleiter** (Zahni, Packo, Flitz, Schnippi, Herzi, Jaeger, Schildi, Goldi) | wie 1 | je 10 | wie 1 | wie 1 | wie 1 | Sammelreiz |
| 5 | CamoStalker neu laufen lassen: Prompt aus `pakete\07_NeonSpielplatz\CamoStalker\PROMPT.md` plus die 4 Bilder dort | wie 1 | 15 | wie 1; die Korrekturzeilen stehen schon am Ende von `PROMPT.md` (Abschnitt CORRECTIONS FROM THE PREVIOUS RUN), Du musst nichts dazuschreiben. Gleiches gilt fuer SnowGolem und LavaSlug (Zusammenbruch im Tod-Clip, M-0792, M-0795): beide neu laufen lassen | wie 1 | warte, mache andere Pakete | CamoStalker-Upload |
| 6 | Messlaeufe 4 bis 6 (schlanker Prompt, Zahni, RustKraken) | wie 2 | 60 | wie 2 | wie 2 | | schlanker Prompt unbelegt |
| 7 | Welle 4 bis 7 | wie 1 | je 10 bis 20 | wie 1 | wie 1 | | spaetere Zonen und Bosse |

Nach jeder Welle: ich schreibe Dir `Upload jetzt <Dateiname>` je Datei, Du schreibst den Satz zurueck (nur das erlaubt mir das Hochladen).

## b) Referenzbilder (Luecken, hoechstens 12 je Welle)
Prompts, Stil-Block, Groessen, Dateinamen und Zielordner: `docs/neubau-360/LUECKENLISTE_BILDER.md`. Welle A (erste 60 Sekunden): Rang 3, 4, 5, 6, 7 dort. Welle B (Spieleseite): 1, 2, 12. Reste spaeter.

| Rang | Aufgabe | Warum nur Du | Min | Schritte | Erkennungszeichen | Ich tue waehrenddessen |
|---|---|---|---|---|---|---|
| 8 | Bildwelle A: 5 Bilder (Hafen-Himmel, Boden-Kacheln, Titan gegen Spieler, Zahlen-Blasen, Begleiter-Szene) | Bildgenerator (Gemini/Claude Design) ist Dein Konto | 40 | 1 `LUECKENLISTE_BILDER.md` oeffnen. 2 Stil-Block plus Prompt der Zeile einfuegen. 3 Bild unter dem Dateinamen im Zielordner speichern. 4 fuer 5 Zeilen wiederholen. 5 mir schreiben: `Bilder A fertig` | Dateien liegen im Zielordner | Bilder katalogisieren (Skill bild-katalog), Fehler markieren, in die Spielwelt einbauen |
| 9 | Bildwelle B: Thumbnail, Gamepass-Symbole, Geld-Pakete | wie 8 | 25 | wie 8 | wie 8 | Spieleseite vorbereiten |

## c) Tests auf echtem Geraet (Stufe A)
| Rang | Aufgabe | Warum nur Du | Min | Schritte | Erkennungszeichen | Ich tue waehrenddessen | Blockiert |
|---|---|---|---|---|---|---|---|
| 10 | **Erste 60 Sekunden am Handy** | echtes Handy habe nur Du | 10 | 1 Roblox am Handy oeffnen, "Schrott-Titan" starten (Privatserver). 2 Telefon quer halten. 3 60 Sekunden spielen, ohne etwas zu erklaeren. 4 Bildschirmvideo aufnehmen (Aufnahme-Knopf des Handys). 5 Video und einen Satz "ruckelt/ruckelt nicht, unklar war X" an mich | Spielfigur im Hafen, oben Geldanzeige | Messskripte vorbereiten, Handy-Bildraten-Tor planen | Stufe A, Handy-Bildrate |
| 11 | Gleicher Test am PC | nur Du | 10 | wie 10, Bildschirmaufnahme mit Windows-Taste + Alt + R | wie 10 | wie 10 | Stufe A fuer PC |
| 12 | LavaSlug und SnowGolem ansehen | nur Du siehst, ob sie gefallen | 5 | 1 Meine Fotos oeffnen: `docs\neubau-360\fotos\lavaslug_nachher_pc.jpg` und `snowgolem_nachher_pc.jpg`. 2 Zwei Saetze an mich: gefaellt es, was stoert (Gegner-Zoo-Szene zum Selbstansehen im Spiel baue ich als Randidee 101) | Eisblauer Golem, brauner Schneckenpanzer | Prueferrollen | A-Beleg fuer Modelle |

## d) Roblox-Konto-Dinge (nur Du, Anmeldung)
| Rang | Aufgabe | Min | Schritte | Erkennungszeichen | Ich tue | Blockiert |
|---|---|---|---|---|---|---|
| 13 | Altersfreigabe (Fragebogen) ausfuellen | 10 | 1 create.roblox.com, Anmelden. 2 Erlebnis "Schrott-Titan", links "Einstellungen", "Altersfreigabe". 3 Fragen ehrlich beantworten (Gewalt: Fantasie-Roboter, kein Blut). 4 Speichern. 5 mir "Alter: <Ergebnis>" | Anzeige "Ab 9" oder "Ab 13" | Gewalt im Spiel pruefen | Veroeffentlichung |
| 14 | Spieleseite: Name, Beschreibung, Tags | 15 | Texte liegen in `docs/o76/p8/store_text.md` (enthaelt Glyphen, ich ersetze sie vorher) | Seite "Erlebnis" mit Texten | Texte bereinigen | Seite |
| 15 | Gamepasses und Entwicklerprodukte anlegen (Preise aus `Monetization.luau`, Namen unten) | 30 | 1 Creator Dashboard, "Monetarisierung". 2 je Eintrag: Name, Preis, Symbol. 3 ID kopieren und in `docs/WARTESCHLANGE_USER.md`-Tabelle unten notieren. 4 mir "IDs fertig" | Liste mit IDs | Code auf IDs umstellen (Gesetz: id nur in Monetization) | Kaeufe, 18 Platzhalter-IDs |
| 16 | Importer-Klick fuer Animationen (nur falls AP-1 ohne Klick scheitert) | 10 | Ich schreibe Dir dann genau die Datei und die Menuepunkte | | | |

Namensvorschlaege (aus Monetization.luau, Preise in Robux): Gamepaesse VIP-Gruender 299, Doppel-Tragen 199, Riesen-Magnet 149, Doppeltes Glueck 499. Entwicklerprodukte (14): Starter-Paket 79, Geld-Boost 30 Minuten 49, weitere siehe Datei. Zufallsprodukte nur mit angezeigten Wahrscheinlichkeiten (siehe ENTSCHEIDUNGEN.md).

## e) Ja/Nein-Liste (Empfehlung vorausgefuellt)
| Nr | Frage | Empfehlung |
|---|---|---|
| 1 | Soll ich die elf Pruefer-Rollen ueber LavaSlug und SnowGolem laufen lassen? | Ja |
| 2 | Soll ich den Animations-Abspieler (AP-1) hinter einem Schalter bauen, auch wenn Handy-Kosten unbekannt sind? | Ja, aus bei Auslieferung |
| 3 | Soll ich einen Einstellungs-Knopf fuer "Wenig Effekte" bauen (LowVfxMode hat heute keinen Knopf)? | Ja |
| 4 | Darf ich Studio-Fotos in den Repo-Ordner legen (je ca. 100 bis 300 KB)? | Ja |
| 5 | Soll `docs/o76/p8/thumbnail_vizzbees_original.webp` geprueft und, falls fremd, nach `_archiv` verschoben werden? | Ja (Herkunft unklar, Rechtsrisiko) |
| 6 | Soll ich eine Wochenziel-Tafel (Datei) mit "ein sichtbares Spiel-Paket am Tag" fuehren? | Ja |
| 7 | Darf ich Offline-Verdienst weiterhin weglassen (Entscheidung vom 21.12.)? | Ja |
| 8 | Sollen Kinder Haustiere frei benennen? | Nein (Textfilter fehlt, Namen bleiben fest) |
| 9 | Soll ich geplante Tagesaufgaben vorschlagen (nur Vorschlag, nichts ohne Dein Ja)? | Ja, spaeter |
| 10 | Darf ich Meshy nutzen? | Nein (kostet Geld; nur mit Kostenrechnung und Deinem Ja) |

## f) Echte Spieler (Zettel)
Ein Kind (8 bis 12) oder Freund spielt 5 Minuten, ohne dass Du etwas erklaerst. Du schaust nur zu und schreibst auf:
1. Wo hat die Person gezoegert? 2. Was hat sie angefasst/versucht, das nicht ging? 3. Hat sie gelacht oder "wow" gesagt? Wo? 4. Hat sie aufgehoert? Warum? 5. Hat sie gefragt, was sie tun soll?
Dazu Handy-Typ und Bildrate-Eindruck (ruckelt ja/nein). Zettel an mich als Foto oder Text.

## Was passiert, wenn Du nichts tust
Ich arbeite die Spiel-Pakete ab (Animations-Abspieler hinter Schalter, Wenig-Effekte-Knopf, Gegner-Zoo-Szene, Silhouetten-Matrix, Handy-Fotos in Simulation). Stufe A bleibt ohne Dich 1 von 733. Ohne Rang 1 und 3 bis 4 bleiben 77 von 80 Modellen alte Bloecke.
