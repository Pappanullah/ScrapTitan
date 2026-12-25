# KATALOG STUDS-NACHBAU (Phase 0, Stand 25.12.2026)

Zwei Quellordner, 41 Dateien. Beweisstufe: B (jedes Bild von 001 einzeln angesehen; die 30 Fenster von 00 am Gesamtraster angesehen, Einzelzellen noch nicht einzeln, siehe Grenzen).

## 001_studs-ui-pack-2 (6 Bilder, JPG, je 1536x674, Videobilder aus der Produktseite, mit schwarzen Seitenstreifen; Nutzflaeche ca. 1197x674)
Quelle: BuiltByBit "Studs UI Pack 2 v1.4.3", $14.99 angezeigt. Nur die Werbebilder liegen vor, das Paket selbst wurde nie gekauft oder geladen. Lizenzstatus: **offen**, siehe [LIZENZEN.md](../LIZENZEN.md) und die Frage am Ende des Berichts.

| Datei | Typ | Inhalt | Set | Abgeleitet noetig |
|---|---|---|---|---|
| slide_01.jpg | Fenster Shop + HUD | Rotes Band mit Korb-Symbol, rotes X, Kiste mit Wahrscheinlichkeits-Slots, Starter-Pack-Karte, gruene und lila Kaufknoepfe; links Menuekacheln (Daily, Shop, Pass, Rebirth, Index), oben Tabs (Shop rot, My Base blau, Upgrades gruen), unten XP-Leiste orange und drei gruene Level-Knoepfe, rechts Boost-Plaketten (X2 Money, X2 Luck), unten links Geld-Anzeige | Hauptset | nein |
| slide_02.jpg | Fenster Daily Rewards | Blaues Band mit Kalender-Symbol, gelber CLAIM-ALL-Knopf, 7 Tageskarten, 4 Knopfzustaende (CLAIMED grau, CLAIM gruen, LOCKED rot), Tag 7 gross mit Regenbogen | Hauptset | nein |
| slide_03.jpg | Fenster Index | Blaues Band mit Buch, Slot-Raster 4 Spalten mit Strahlen, rechts Seltenheitsliste (Common bis Secret) | Hauptset | nein |
| slide_04.jpg | Fenster Season Pass | Gold-orangenes Band mit Ticket, Premium-Pass-Knopf, Stufenkopf, zwei Zeilen (FREE, PREMIUM) mit Haken und Schloss, XP-Leiste, SKIP lila und CLAIM gruen | Hauptset | nein |
| slide_05.jpg | Fenster Rebirth | Violettes Band mit Symbol, Vorher/Nachher-Felder gruen, Pfeil, Anforderungsleiste orange, Rebirth gruen ODER Skip lila | Hauptset | nein |
| slide_06.jpg | Fenster Stock Shop | Rotes Band, Restock-Knopf gold, Karten mit Seltenheitsnamen, Stock-Zaehler, Preis lila (Robux) und gruen (Geld) | Hauptset | nein |

Dauerhaft sichtbare Teile in allen sechs Bildern: Tab-Leiste oben, Menuekacheln links, Boost-Plaketten rechts, Geld-Anzeige links unten, XP-Leiste unten mitte.

## 00_eigene-vorlagen (fensterraster.png/.webp 2000x1200 = 5 Spalten x 6 Zeilen, 30 Zellen; zellen/ 30 PNG je 1200x600, aus 400x200 hochgerechnet und deshalb weich)
Gemeinsame Teile in jeder Zelle: Himmel-Regenbogen-Hintergrund, Tab-Leiste oben (Shop, Home, Sell), Menuekacheln links, Boost-Kacheln rechts, Hotbar und Geld unten. Fenster: dunkelblaue Innenflaeche, hellblaues Titelband, kleines rotes X.

| Zelle | Fenster | Zelle | Fenster |
|---|---|---|---|
| 01 | Watch for Rewards | 16 | Trading |
| 02 | Daily Rewards (Reiter, 7 Tage) | 17 | Leaderboard |
| 03 | Gluecksrad (Rad, ohne Rahmen) | 18 | Season Pass |
| 04 | Upgrades (Liste) | 19 | Teleport |
| 05 | Free Reward | 20 | Gift Request (Dialog) |
| 06 bis 10 | Store: Geld, Gamepasses, Forever, Good Deal, Limited (je mit Gift-Seitenfenster) | 21 bis 23 | Swords, Gears, Seeds (Listen) |
| 11 | Inventar (Raster, ohne Band) | 24 | Rebirth |
| 12 | Index (Seltenheits-Reiter links) | 25 | Base Skins |
| 13 | Fuse | 26 | Offline Earnings |
| 14 | Sprung-Pet (Vollbild, dunkel) | 27 | Codes |
| 15 | Playtime Rewards | 28 | Update Log |
| | | 29 | Settings |
| | | 30 | Admin Panel |

Alle 30: Set, abgeleitet nein (alle sind Teil des Rasters). Die Admin-Zelle 30 ist fuer Spieler irrelevant (nur Entwickler-Konsole, siehe DevConsoleWindow).

## Grenzen (ehrlich)
1. Die 30 Zellen habe ich am Gesamtraster gesehen, nicht jede einzeln in voller Groesse. Die Einzelansicht folgt in Phase 1 per Gruppen von je 7.
2. Die Zellen sind 400x200 hochgerechnet. Texte in Slots sind darin nicht lesbar. 1:1 mit "hoechstens 2 px" ist deshalb nur gegen dieses weiche Bild messbar, nicht gegen ein Original.
3. Die Slides von 001 sind komprimierte Videobilder (1536x674). Ein 1:1-Nachbau ist moeglich, aber nur gegen diese Bilder messbar.
4. Gemini wurde noch nicht benutzt. Gemini-Fehler: bisher keine, weil noch nichts gesendet wurde.

## Nachtrag 25.12.2026: Einzelsicht der 30 Zellen (je Zelle einzeln geoeffnet, in 4 Gruppen; Beweis B, Hex-Werte nur Schaetzungen aus weichem Bild)
Neue Entscheidung des Nutzers: beide Ordner sind nur noch Inspiration (siehe EIGENER_STIL.md). Pack-001-Bilder gehen nie an Gemini.
Gemeinsam in allen Zellen: Titelband Hellblau ca. #5CC8F0 mit rotem X (ca. #D83A3A), Innen Dunkelblau (#1E2440 bis #1B2A6B), Hauptknopf Gruen (#6CD65A), Premium Lila/Pink, Rest-Seltenheit ueber Farbe.
| Zelle | Fenster | Aufbau | Zustaende sichtbar | Gemini-Fehler |
|---|---|---|---|---|
| 01 | Watch For Rewards | 6 Karten mit Prozent oben, Garantie-Zeile, gruener Knopf | keine | n/a |
| 02 | Daily Rewards | Reihe Tageskarten je eigene Farbe, Claim-Knopf je Karte, Skip All orange | nur Claim | n/a |
| 03 | Gluecksrad | Rad 6 Segmente, 3 Kaufstufen mit Multiplikator | keine | n/a |
| 04 | Upgrades | 3 gleiche Zeilen, alt > neu, zwei Preisknoepfe | keine | n/a |
| 05 | Free Reward | grosse Vorschau links, 2 Aufgaben mit Status, Claim | gruen/grau | n/a |
| 06 bis 10 | Store (Geld, Gamepasses, Forever, Good Deal, Limited) | Kategorien mit eigener Kartenfarbe, Zwischenueberschriften, Gift-Seitenpanel | besessen nicht erkennbar | n/a |
| 11 | Inventar | Raster ca. 10 Spalten, Suche, Kategorie-Icons, Panel halbtransparent | keine | n/a |
| 12 | Index | Reiter links nach Seltenheit, 4x2 Karten, Silhouette = unentdeckt, Fortschrittsbalken | unentdeckt | n/a |
| 13 | Fuse | 5 Eingabeslots, 3 Ergebnisse, grosser Hauptknopf | keine | n/a |
| 14 | Sprung-Pet | Vollbild abgedunkelt, Zaehler 1/4, runde Knoepfe | hell/ausgegraut | n/a |
| 15 | Playtime Rewards | 4x2 Karten, Statusknopf rot/gruen/grau, letzte Karte Regenbogen | 3 Zustaende | n/a |
| 16 | Trading | zwei Seiten mit Slot-Raster, READY-Stempel, Gegenseite abgedunkelt | bereit/abgedunkelt | n/a |
| 17 | Leaderboard | Reiter, Zeilen Platz 1 gold, 2 blau, 3 rotorange | aktiver Reiter | n/a |
| 18 | Season Pass | Fortschritt, zwei Reihen Gratis/Premium, gesperrt = Grau | gesperrt/frei | n/a |
| 19 | Teleport | 5 gleiche Zeilen, Icon, Zweizeiler, Knopf | keine | n/a |
| 20 | Gift Request | kleines Popup, Regenbogen-Band, Accept gruen / Decline rot | keine | n/a |
| 21 bis 23 | Swords, Gears, Seeds | Kartenliste, Seltenheit als Namensfarbe, roter Sperrgrund, Besitz gruen/Preis pink | besessen/gesperrt/ausverkauft | n/a |
| 24 | Rebirth | Rewards-Slots, Anforderungsleiste, Rebirth gruen ODER Skip pink | keine | n/a |
| 25 | Base Skins | 3 Karten, Stufenfarbe an Titel und Icon, Equip grau / Equipped gruen / Locked rot | 3 Zustaende | n/a |
| 26 | Offline Earnings | grosse Zahl zentral, Glanzstrahlen, Claim gruen, Zusatz Regenbogen | keine | n/a |
| 27 | Codes | kleines Fenster, Eingabefeld, Redeem | keine | n/a |
| 28 | Update Log | Liste links, Details rechts, Kategorie-Pillen | keine | n/a |
| 29 | Settings | 4 Zeilen, Schalter rot/gruen, Regler | an/aus | n/a |
| 30 | Admin Panel | Menue links, Gefahrenaktion rot | keine | n/a (nur Entwickler) |
Gemini-Fehler bisher: keine, weil noch nichts von Gemini vorliegt.

## Gemini-Ergebnisse
### Paket 01, Bild 1: studs_material_proben_a.png (25.12.2026, Beweis C, Messung [werkzeuge/paket_pruefen.py](werkzeuge/paket_pruefen.py))
Bestanden: 9 von 9 Feldern gefunden, Groesse gleich (Abweichung 0,7 Prozent), Hintergrund rein #FF00FF (100 Prozent der Luecken- und Randpixel), Lichteinfall oben links in 9 von 9, kein Text (Sichtpruefung B).
**Gemini-Fehler:**
1. Mittelfarbe weicht bei 3 Feldern um mehr als 28 je Kanal ab: Feld 5 Lochblech (35), Feld 6 Zahnradband (34), Feld 9 gebuerstetes Stahl (32, wirklich zu dunkel: #B6BFCB statt #D5DCEB). Bei 5 und 6 verzerren Loecher und Zahnraeder den Median, das ist Muster, kein Farbfehler. Feld 4 (28) liegt an der Grenze (Rauten heller als Grund).
2. Kontur nur etwa 1,5 Prozent der Hoehe statt 3 Prozent (Vorgabe). Korrektur per Python: Tintenkontur #14100C, 4 px aussen.
3. Magenta-Saum an der Kontur (Antialiasing). Korrektur per Python (Kante auf Tinte gesetzt).
4. Aufloesung nur 1024x1024, Feldgroesse 305 px, also unter der geplanten doppelten Zielgroesse; fuer 9-Slice und Fuellungen reicht es, fuer grosse Karten nicht (dann Gemini-Folge-Prompt mit "2048 px" oder per Kachel wiederholen).

### Paket 01, Bild 2: studs_material_nieten_a.png (1152x864, Beweis C/B)
8 von 8 Objekten, Hintergrund rein (Rand max. Abweichung 4), Licht oben links, kein Text. Loecher (Mutter, Scheibe) sind magenta und damit nach dem Freistellen transparent, gewollt. **Gemini-Fehler:** Objektgroessen verschieden (Breite plus/minus 5,7 Prozent, bei Sechskant/Stern erwartbar), Kontur duenn (Korrektur wie Bild 1, 3 px Tinte). Alle Motive passen zum Schrott-Thema (Zahnrad, Mutter, Kreuzschraube).
### Paket 01, Bild 3: studs_palette_chips_a.png (2304x1728, Beweis C)
12 von 12 Feldern, Hintergrund rein (max. Abweichung 5), Licht oben links. **Farbtreue: Abweichung zur Soll-Farbe hoechstens 3 je Kanal in allen 12 Feldern** (Messung Medianfarbe der Mitte). Erkenntnis: Gemini trifft Hex-Werte bei glatten Flaechen praktisch exakt; Abweichungen in Bild 1 kamen vom Muster, nicht von Gemini. **Gemini-Fehler:** Feldgroesse schwankt um 6 Prozent in der Breite (Checkliste: 3); Form ist abgeschraegtes Quadrat statt "Rounded-Bevel-Plate" (ist aber der gewuenschte Fasen-Look); Nieten in den Ecken ohne Auftrag. Als Fusion mit dem Stil: passt.

### Paket 02 (25.12.2026, Beweis C/B)
**Bild 1 studs_rahmen_baender_a.png (864x1152):** 8 von 8 Baendern, Breite gleich (0,0 Prozent), Hoehe plus/minus 4,2 Prozent, Hintergrund rein, Farbtreue hoechstens 7 je Kanal (alle 8 bestanden, Cyan 7, Gruen 6), Kerbe links bei allen 8 gleich (40 px), kein Symbol auf den Baendern, Rautenmuster dezent. **Gemini-Fehler:** Seitenverhaeltnis 6,6:1 statt 8:1 (minus 17,5 Prozent, Toleranz war 15) - fuer Baender unkritisch, weil in Roblox gestreckt wird; Nieten in den Ecken oben rechts und oben links zusaetzlich zur Reihe (nicht verlangt, passt aber); Kerbe ist ein Halbkreis mit Fase (wie verlangt).
**Bild 2 studs_rahmen_fenster_a.png (1152x864):** 4 von 4 Koerpern, Innenflaeche #1F253B (Soll #1B2038, Abweichung 4), Licht oben links bei 2 von 4 gemessen (Rest Dunkelflaeche, Messung nicht aussagekraeftig). **Gemini-Fehler:** (1) Raster nicht gleich gross und nicht in gleichmaessigen Zellen (Zellen verschieden, Checkliste: gleich) - gewollt anders als Auftrag, aber brauchbar; (2) Rahmendicke 26 px absolut bei allen vier (gemessen: links 25-26, rechts 25-26, unten 26-27, oben ohne Band 22-23, mit Band 45), das ist konstant und gut fuer 9-Slice; (3) Rahmen duenn: 7 bis 13 Prozent der kurzen Seite, bei Handy-Fenstern ab 244 px Breite noch ok; (4) Band oben bei Fenster 1 und 2 steel gray ohne Kerbe (wie beauftragt, Kerbe-Band kommt aus Bild 1).
**Bild 3 studs_rahmen_x_knopf_a.png (1728x576):** 3 von 3, gleich gross (0,0 Prozent Breite), Zustand 2 dunkler und mit kleinerer Schattenkante, Zustand 3 entsaettigt. **Gemini-Fehler:** Zustand 1 Mittelfarbe #FF5D56 statt #FF483E (24, Glanz hellt auf), Zustand 3 #8D7272 statt #6B5A5A (34, Kreuz zaehlt in den Median); Kreuz ist ein klares Zeichen aus zwei Balken (kein Buchstabe).

### Paket 03 (25.12.2026, Beweis C/B)
**Bild 1 studs_knopf_grid_a.png (1344x756):** 20 von 20 Feldern, Breite gleich (0,3 Prozent), Hintergrund rein, Verhaeltnis Breite zu Hoehe 2,67 bis 2,90 (Soll 3:1, Toleranz bestanden), kein Text, kein Symbol. Zustandsregeln gemessen: gedrueckt ist 23 bis 35 Prozent dunkler als normal (Soll mindestens 6, bestanden); Glanz (oben heller als unten) nur bei normal, +37 bis +59 gegen hoechstens +10 in den anderen Spalten (bestanden); gesperrt Saettigung unter 35 Prozent der normalen bei Gruen (33), Gold (0), Rot (19), **Violett nicht (47)**; erledigt unter 30 Prozent: Gold (7), Rot (19), **Gruen knapp (33), Violett nicht (38)**; Stahl-Zeile nicht auswertbar (schon grau). **Gemini-Fehler:** (1) Hoehe schwankt um 8,5 Prozent, weil gedrueckte Knoepfe flacher gezeichnet sind (Soll gleich gross, wirkt aber wie eingedrueckt; ich uebernehme es); (2) gesperrt und erledigt in Violett und Gruen noch zu bunt, Korrektur per Saettigungs-Reduktion beim Einbau oder Folge-Prompt; (3) Gedrueckt-Spalte ist saettigter statt nur dunkler (bei Gold +16 Prozent), unkritisch; (4) Nieten in vier Ecken ohne Auftrag, passt zum Stil.
**Bild 2 studs_plakette_grid_a.png (1152x864):** 12 von 12, Breite gleich (0,8 Prozent), Hintergrund rein, Medaillons rund (244x244), Zahnradring mit 12 Zaehnen gezaehlt per Sicht (B), Fahnen mit V-Kerbe rechts und Loch links (transparent). Farben passen (Zahlen-Pille Rand Gold, Gruen, Cyan, Violett; Innen #1F1F36 gegen Soll #101326, hellerer Innenton, tolerierbar). **Gemini-Fehler:** Zahlen-Pillen nur 1,7:1 statt 2,5:1 (minus 31 Prozent, Checkliste bestanden nicht); fuer lange Zahlen per 9-Slice dehnbar, deshalb kein Nachprompt noetig; Innenton Pille #1F1F36 statt #101326.

### Paket 04 (25.12.2026, Beweis C/B)
Alle vier Bilder: Hintergrund rein (Randpixel hoechstens 11 Abweichung von #FF00FF), Anzahl 8 / 12 / 12 / 6 gefunden wie bestellt, kein Text und keine Buchstaben im Bild (Sicht, alle 38 Symbole einzeln angesehen), Licht oben links, Kontur dunkel, passen thematisch zur Schrott-Welt. Messung der Zellgroesse nicht sinnvoll bei freien Symbolen (Breite plus/minus 35 bis 50 Prozent je nach Motiv), nur die Fertigkeits-Medaillons sind gleich gross (Breite 1,3 Prozent).
**Gemini-Fehler:** (1) Waehrungs/Kampf- und Menue-Symbole stehen nicht in gleich grossen Zellen, Motivgroesse schwankt (Checkliste 6 Prozent nicht erfuellt); beim Einbau skaliere ich jedes Symbol auf eine gemeinsame Hoehe von 256 px. (2) Kontur der freien Symbole duenn und zum Teil braun statt #14100C, Korrektur per Python (3 px Tinte). (3) Fertigkeit 9 (Ausdauer) ist eine Lunge mit Zahnraedern, nicht eindeutig lesbar; Ersatz noetig (Vorschlag: Stiefel mit Flammensohle oder Batterie). (4) Seltenheit mythisch hat unregelmaessige Zacken (sichtbar etwa 12, ungleich lang), nicht exakt wie verlangt; fuer 6 Silhouetten reicht es, trotzdem Nachbesserung per Python-Nachzeichnen (Vektor) geplant. (5) Seltenheit episch hat Loch (transparent), Soll war "innerer Lochring": passt. (6) Ticket (Waehrung 4) und Fahne (Menue 8) tragen einen Stern als gezeichnetes Bild (kein Text-Zeichen, laut Regel erlaubt).
**Offen:** Seltenheit ersetzt die Seltenheitsformen aus EIGENER_STIL.md nur zum Teil: Kreis, Raute, Sechskant, Zahnrad, Saegeblatt, Schluesselloch-Schild sind wie geplant vorhanden.

### Paket 05 (25.12.2026, Beweis C/B)
**Bild 1 studs_leisten_a.png (864x1152):** 10 von 10 Streifen, Breite gleich (0,1 Prozent), Hintergrund rein (Rand 100 Prozent), Paare (Rinne/Fuellung) gleich gross (Hoehenunterschied hoechstens 2 px), Fuellfarben hoechstens 17 je Kanal vom Soll (Gruen 17, Cyan 17, Gold 10, Kupfer 5, Rot 11), Boss-Zeile dicker wie verlangt (112 gegen 78 px), keine Symbole. **Gemini-Fehler:** Verhaeltnis 8,8:1 statt 12:1 (minus 27 Prozent); fuer Leisten per 9-Slice egal. Rinnen-Innenton #1F2539 statt #101326 (heller, passt zu Fensterinnen #1F253B aus Paket 02, daher nehme ich ihn als neuen Soll-Wert INNEN #1F253B). Fuellung hat eigene Fasenkappen und volle Hoehe, sie passt deshalb nur mit Inset in den Kanal (siehe oben).
**Bild 2 studs_tabs_a.png (1728x576):** 6 von 6, gleich gross (Breite 0,4 Prozent), Verhaeltnis 2,53:1 (Soll 3:1, minus 16 Prozent), aktiv heller mit Glanz, inaktiv dunkler und entsaettigt (Cyan Saettigung 0,80 gegen 0,47, Violett 0,58 gegen 0,33, Kupfer 0,68 gegen 0,68 aber Helligkeit 0,85 gegen 0,58). **Gemini-Fehler:** Obere Ecken abgeschraegt wie verlangt, aber auch die unteren Ecken sind leicht gefast (Soll: flach); beim Einbau lege ich den Tab so, dass der Fensterrahmen die Unterkante verdeckt. Kupfer-Tab inaktiv ist braun statt entsaettigt.

### Paket 06 (25.12.2026, Beweis C/B)
**Bild 1 studs_slots_a.png (1248x832):** 6 von 6, Groesse gleich (Breite 2,4 Prozent, Hoehe 2,8), Hintergrund rein, 6 verschiedene Marker (Kreis mit Niete, Raute, Sechskant, 8-Zahn-Zahnrad, Saegeblatt, Schluesselloch-Schild), Rahmendicke 39 px rundum, Innenflaeche leer und dunkel. Rahmenfarbe gemessen am rechten Streifen: Steel 5, Selten 26, Episch 22, Legendaer 32, Mythisch 34, Geheim 35 Abweichung je Kanal (Soll war die Basisfarbe; der Streifen enthaelt den hellen Glanz, daher hellere Werte, Messung begrenzt aussagekraeftig). **Gemini-Fehler:** Marker stehen ueber dem Rahmen statt innen (wie verlangt, "in the corner", passt); Mythisch-Saegeblatt hat wieder unregelmaessige Zacken.
**Bild 2 studs_karten_a.png (1248x832):** 3 von 3, Groesse gleich (3,5 Prozent), Verhaeltnis 0,70 (Soll 0,75, minus 7 Prozent), Innenfenster #1B203A (Soll #1B2038, Abweichung 2), Namensschild Messing vorhanden, gesperrt: graublau mit Schloss-Plakette, neu: Gold-Rahmen mit rotem Punkt oben rechts. **Gemini-Fehler:** Karte 3 hat zusaetzlich seitliche Stahl-Laschen (nicht verlangt, aber stimmig); gesperrte Karte noch mit gelblichem Namensschild statt graublau.
**Bild 3 studs_listenzeilen_a.png (1728x576):** 3 von 3, Breite 0,1 Prozent Abweichung, Verhaeltnis 9,8:1 (Soll 10:1), linke Rundfassung und rechte Pillenfassung vorhanden, gewaehlt Gold-Rahmen mit helleren Innenton (#353C58), gesperrt flach graublau mit kleinem Schloss in der linken Fassung. **Gemini-Fehler:** keine nennenswerten.

### Paket 07 (25.12.2026, Beweis C/B)
**Bild 1 studs_muster_a.png (1248x832):** 6 von 6 Kacheln, Hintergrund rein, Kachelgroesse 361 bis 376 px (Breite 4,1 Prozent Abweichung), Muster je Kachel wie bestellt (Raute, Loch, Zahnrad, Rost, Sechseck, Warnstreifen), kein Text. Kachelbarkeit gemessen (Differenz der Randspalten gegen typische Nachbardifferenz): Raute 1,2 / 1,1 bestanden, Zahnrad 0,4 / 1,2 bestanden, Sechseck 0,3 / 0,5 bestanden, Warnstreifen 0,3 / 0,7 bestanden; **Lochblech links-rechts 2,0 (nicht nahtlos)**, Rost 1,4 / 1,8 (Gemini hat Nieten und einen Plattenrand hineingemalt, also keine Kachel). **Gemini-Fehler:** (1) Rost-Kachel ist eine Platte mit Nieten und Rand, nicht kachelbar; (2) Lochblech nicht nahtlos; (3) Kachelmuster haben einen 2-px-Magentasaum am Rand (per Python abgeschnitten). **Loesung:** alle sechs gibt es zusaetzlich als Spiegelkachel (2x2 gespiegelt, nahtlos per Konstruktion); fuer Rost nutze ich die Platte als Hintergrund fuer Zonen-Karten, nicht als Kachel.
**Bild 2 studs_ladebild_a.png (1344x756):** Schrottplatz bei Daemmerung mit Riesenroboter aus Schrott (cyanfarbene Augen), Kran, Fass-Haufen, warmer Himmel, kein Text, kein Logo, kein Roblox-Charakter. Unteres Viertel dunkler (Helligkeit 48 gegen 91) und ruhiger (Kantenstaerke 34 gegen 47, unterste 12 Prozent 31). **Gemini-Fehler:** Stil realistischer und detailreicher als die UI-Familie (feine Schraffuren, Rost-Textur, weiche Verlaeufe), Kontur nicht #14100C 3 Prozent, nur im Hintergrund eines Ladebilds tolerierbar; vor dem Einbau ca. 20 Prozent abdunkeln, damit die Ladeleiste (Paket 05) lesbar bleibt. Der Roboter ist ein generischer Entwurf, nicht einer der Titanen aus dem Spiel; fuer die Marke besser ein spaeteres Bild mit dem echten Boss.

### Paket 08 (25.12.2026, Beweis B/C): sieben Mockups als Stilziel (1344x756 je Bild, kein Einbau, nur Vergleich)
Dateien in eingang/: studs_mockup_hud_a, _kampf_a, _shop_a, _daily_a, _index_a, _pass_a, _einstellungen_a (.png). Alle 7 einzeln angesehen: **kein Text, keine Zahlen, keine Buchstaben**, nur leere Platzhalter wie verlangt; Hintergrund ein unscharfer Schrottplatz (Kraene, Haufen) in Daemmerung, UI klar abgesetzt. Familie zu Paket 01 bis 07 erkennbar: Fasenecken, Nieten, Kupfer/Messing-Ecklaschen, Stahlrahmen, dunkle Innenflaechen, glaenzende Knoepfe.
**Gemessene Farben (Median 12x12 px an hand gesetzten Stellen, Beweis C):** gruener Aktionsknopf #54D05B (Soll #43D959, Abweichung 17), roter Angriffsknopf #F75943 (17), Shop-Band Kupfer #D78E4B (17), Daily-Band Gruen #4ECA5C (15), Schalter an #45D15D (8), X-Knopf #F84F40 (7); **Index-Band #4D6E90 statt #4B7BC8 (56, zu grau)**, **Pass-Band #EECE7A statt #E3B04B (47, zu hell, Glanzstelle moeglich)**. Premium-Karte-Messpunkt traf das Innenfenster (nicht auswertbar).
**Fensterbreite (Anteil an der Bildbreite, Handy-Querformat 16:9):** Shop 48 Prozent, Einstellungen 44, Daily 63, Index 75, Pass 86. Eigene Regel war Handy hoechstens 70 Prozent Breite: **Index und Pass ueberschreiten sie**, im Spiel verkleinere ich beide auf 70 Prozent und ordne die Inhalte neu.
**Tintenanteil (Pixel nahe #14100C) je Bild:** HUD 2,1, Kampf 3,1, Shop 14,0, Daily 14,3, Index 12,8, Pass 8,8, Einstellungen 18,0 Prozent. Die HUD-Bilder haben sehr wenig Tinte, weil sie freistehende Elemente zeigen.
**Gemini-Fehler / Abweichungen vom Auftrag:** (1) Daily: erste drei Tage sind bereits flaches Stahlgrau (erledigt) wie verlangt, vierter Tag Gold mit Leuchtrand; der Claim-Knopf sitzt aber auf dem Fensterrand statt im Innenraum. (2) Index: Tab-Spalte hat 5 Knoepfe, nicht verlangt viele; Fortschrittsleiste oben leer, aber ohne Fuellung. (3) Pass: Premium-Reihe ist violett wie verlangt, die Verbindungsschiene hat Nieten; Zeilen sitzen zu dicht (Abstand ca. 6 px bei 756 Hoehe, Regel mindestens 12 px). (4) Kampf: Skill-Knoepfe haben Kreis-Abklingring (blau/gold); es fehlt ein sichtbares Ziel fuer die Angriffsleiste. (5) Alle Mockups: Fensterrahmen mit Eckwinkeln und Titelband mit Kerbe, aber der Rahmen ist dicker und kantiger als der Fensterkoerper aus Paket 02 (26 px bei 524 px Breite gegen etwa 45 px Rahmen im Mockup bei 650 px Breite); Entscheidung: fuer die Figma-Seite gilt der Koerper aus Paket 02 plus Ecklaschen aus Paket 03 (Plaketten), das Mockup ist nur Stilziel.

### Paket 09 (25.12.2026, Beweis B): HUD-Zerlegung, sechs Einzelteile
Dateien in eingang/studs_zerlegung_hud/ (6 Bilder mit UUID-Namen plus studs_zerlegung_hud.json) und freigestellt in material/: studs_hud_knopf_eckig_v (798x788), studs_hud_knopf_rund_gruen_v (933x933), studs_hud_medaillon_v (936x937), studs_hud_pill_waehrung_v (1053x353), studs_hud_pill_zeit_v (1086x412), studs_hud_platte_breit_v (1402x438). Alle einzeln angesehen. **Achtung Benennung:** hud_pill_zeit ist die dunkle Einsatzplatte mit Kupfereckwinkeln, hud_platte ist die helle steinfarbene Innenplatte (dunkler Text), hud_pill_waehrung ist der Kupferkanal mit Sockel links (Symbol bei 0,167 der Breite, Text bei 0,645).
**9-Slice-Masse:** die Zahlen in studs_zerlegung_hud.json sind von Gemini geschaetzt und alle mit uncertain markiert, nicht gemessen und nicht verwendet. In der Figma-Seite werden die sechs Teile als ganze Bilder skaliert (Beweis B, Bild). Gemessene Masse fuer Studio-Einbau stehen noch aus.
**Figma:** Seite "Studs Stil" in Datei ZDclJFuMBfvUoQXM9gkQyy: Bausteine-Tafel (162 Bilder) plus 14 Bildschirme (7 mal PC 1920x1080, 7 mal Handy 750x381). Pruefung siehe docs/ui-neubau/studs/figma/PRUEFUNG_RUNDE1.md, Maengel M-1005 bis M-1028.
