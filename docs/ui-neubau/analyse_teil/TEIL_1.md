# TEIL_1: Analyse der Referenzen "Studs UI Pack 2" (6 Bilder) und "Steal an Egg Full Pack" (5 Bilder)

Stand: 25.12.2026. Nur Analyse, nichts ins Projekt kopiert. Alle Pfade relativ zu `docs/ui-referenzen/`.

## Messhinweise (vorab, gelten fuer alle Bilder)

- Alle Bilder sind 1536x674 JPG, Bildschirmfotos aus einem Video (Kompressionsflimmern). Alle Pixelwerte: GEMESSEN mit Python, Genauigkeit etwa +-2 px, Farben +-6 pro Kanal.
- Ordner 001: Vorschau liegt in x 170 bis 1366 (1196x674, 16:9-nah), links/rechts schwarze Balken. Das ist die Bezugsgroesse "Bildhoehe 674".
- Ordner 002 Slide 1 bis 4: Vorschau x 256 bis 1280, y 81 bis 593 (1024x512). Slide 5: x 418 bis 1118, y 129 bis 545 (700x416).
- Schrifthoehe = Hoehe des ersten Grossbuchstabens bzw. der weissen Fuellung, ohne Kontur. Bei kleinen Texten +-2 px.
- Kontrast: zwei Werte je Text. "Fuellung zu Flaeche" (weisse Schrift gegen die Farbe direkt dahinter) und "Fuellung zu Kontur" (weiss gegen die dunkle Aussenlinie). Die Flaechenfarbe ist der Median der Pixel neben dem Text, daher +-0.3.
- 60-30-10 wird hier nicht als Farbname-Verteilung gemessen, sondern als Dreiteilung "dunkel (Helligkeit unter 32 Prozent) / hell-neutral (Saettigung unter 20 Prozent) / bunt", innerhalb des Fensterrechtecks. Zusaetzlich die Verteilung der bunten Anteile auf Farbfamilien. Das Fensterrechteck enthaelt auch durchscheinende Spielwelt (die Panele sind halbtransparent).
- Animation: aus Standbildern nicht messbar. Pro Bild nur Indizien.

---

# ORDNER 001: studs-ui-pack-2 (Stil: heller Lego-Cartoon, Regenbogen, Lime-Gruen-Knoepfe)

Gemeinsamer Rahmen aller 6 Bilder: gleiche Spielszene (Lego-Landschaft), gleiche HUD-Elemente rund ums Fenster. Nur das Fenster in der Mitte wechselt. HUD (GEMESSEN, Pixel im 1196x674-Rahmen):
- Oben Mitte: 3 Reiter, "Shop" rot 162x59, "My Base" blau 207x78 (aktiv, groesser, 1.3x), "Upgrades" lime 162x59.
- Links: "Daily Rewards" 200x62 lime mit rotem Ausrufezeichen-Plaettchen, darunter Raster 2x2 aus Quadraten 98x100 (Shop rot, Pass gelb, Rebirth violett, Index blau).
- Rechts: Starter Pack (Geschenk, Preis 19), "X2 Money" und "X2 Luck" je 142x48 mit Preis 9.
- Unten Mitte: XP-Leiste 480x32 "Level 5, 57/100 XP" (Fuellung gemessen 55 Prozent, passt zu 57), darunter drei Lime-Knoepfe "+5 Levels", "+10 Levels", "+25 Levels" je 151x42.
- Unten links: Geld "$572,831" (Schrifthoehe 36 px, gruen), Plus-Knopf, Friend Boost. Unten rechts drei Mini-Multiplikatoren (x1.1, x1.3, N/A).
- Rund 19 HUD-Elemente stehen immer dauerhaft um das Fenster herum, gut die Haelfte davon sind Kauf- oder Boost-Angebote.

---

## 001/slide_01.jpg
**Pfad:** `001_studs-ui-pack-2/slide_01.jpg`. **Zeigt:** Shop-Fenster mit Exklusiv-Kiste (Dropraten) und Limited Starter Pack, im HUD-Rahmen. **Eignung fuer SCRAP TITAN: 6 von 10.** Gliederung und Rarity-Prozentzeile sind gut uebertragbar, die Regenbogen-Karte und der Kaufdruck passen nicht zu Blech/Navy.

**1 Hierarchie**
- Sekunde 1: roter Kopf "Shop" mit Korb-Symbol und die riesige Kiste links in der oberen Karte (Kiste ca. 125 px breit, 2.8x so gross wie die Droptiles mit 45 px). Sekunde 2: die zwei grossen Preisknoepfe (55 violett, 29 lime). Sekunde 3: Dropraten-Reihe und Starter Pack unten.
- Konkurrierende Elemente: im Fenster ca. 12 (Kiste, 5 Tiles, 2 Preisknoepfe, Packname, 3 Pack-Tiles, 1 Preis), plus ca. 19 im HUD. Das Auge hat gut 30 gleichzeitige Ziele (GEZAEHLT).
- Groessenverhaeltnis: Titel-Grossbuchstabe 27 px zu kleinster Beschriftung (3 Crates, Starter Pack) 9 bis 11 px = 2.5 bis 3 zu 1 (GEMESSEN). Fenster 600x408 = 30.4 Prozent der Vorschauflaeche.

**2 Farbe**
- Kopf: #E72155 (59 Prozent des Kopfs), Kopf-Schatten #790E1E (21), Kopf-Licht #E786A9 (20) (alle GEMESSEN, k-means). Fensterkoerper dunkel #38262D (30 Prozent des Fensters, halbtransparent).
- Fensterrechteck: dunkel 16 Prozent, hell-neutral 12 Prozent, bunt 72 Prozent. Bunt verteilt: Magenta 17, Violett 13, Rot 11, Orange 11, Gruen 11, Gelb 3, Cyan 2.5, Blau 2. Das ist KEIN 60-30-10, sondern ein Regenbogen mit fuenf Familien zu je 11 bis 17 Prozent. Mittlere Saettigung der bunten Pixel 66, Helligkeit 78 (GEMESSEN).
- Farbe als Information: Dropraten-Zahlen tragen Seltenheitsfarbe (65 weiss, 45 gruen, 15 gelb-orange, 1 blau, 0.01 Regenbogen); Lime = Hauptkauf/Weiter, Violett = Bundle/Premium, Rot = Rabattmarke und Alarm, Orange/Gelb = Wert-Label ("VALUE!").
- Kontrast Titel weiss zu Kopf-Rot 4.56, weiss zu Kontur 16.3 (GEMESSEN). Auf Lime-Knopf: weisse "29" zu Lime nur 1.59, aber zu Kontur 13.9. Die Lesbarkeit kommt ausschliesslich aus der dunklen Kontur, nicht aus dem Flaechenkontrast.

**3 Form**
- Fensterecken fast eckig (Radius 2 bis 3 px, Radius/Hoehe unter 1 Prozent). Knoepfe Radius ca. 4 bis 6 px bei 48 px Hoehe = 0.08 bis 0.13. Schliessen-Knopf 52x50, Radius ca. 6 bis 8 px (0.14) (GEMESSEN, Genauigkeit gering).
- Kontur: Fenster aussen 3 px (0.5 Prozent der Fensterbreite), innerer Rahmen 2 bis 3 px, Knopf 2 px bei 131 px Breite (1.5 Prozent) und 4 Prozent der Knopfhoehe (GEMESSEN). Dazu eine dickere untere Kante am Knopf (ca. 2 px dunkelgruen unter dem Verlauf).
- Raster: Karten 567x178 (Seitenverhaeltnis 3.2) und 567x123 (4.6), Rand links 15, rechts 18, Abstand zwischen Karten 10, Tiles 65 breit im Abstand 71 (Luecke 6). Kein sauberes 4er/8er-Raster ablesbar, weil das Video skaliert ist (GESCHAETZT: Quelle vermutlich 1.6x groesser). Kopfband 68 von 408 = 17 Prozent der Fensterhoehe (GEMESSEN).

**4 Licht und Material**
- Licht von oben (GESCHAETZT aus den Kisten: Oberseite hell, Frontseite mittel, rechte Seite dunkler). Knopf: vertikaler Verlauf von #FBFC89 oben ueber #B8FE26 zu #66FA20 unten, dann dunkle Kante (GEMESSEN, Spaltenmittel). Roter Schliessen-Knopf analog: #FB60A8 oben, #F21225 unten, #830908 Kante.
- Kein weicher Aussenschatten am Fenster (Helligkeit ausserhalb der Kontur konstant, GEMESSEN). Tiefe entsteht aus Kontur plus Verlauf plus dunkler Unterkante, nicht aus Schatten. Glanzlicht: heller Streifen am oberen Drittel des Knopfs.
- Materialwirkung: glaenzender Kunststoff/Gummi (Lego-Brick). Kopfband mit durchscheinenden diagonalen Lichtbalken (Glas-Effekt).

**5 Textur**
- Kopf und Karten tragen ein feines Noppenraster (Lego-Studs). Gemessen an der Studs-Zeile in 001/slide_04 (gleiche Bibliothek): Wiederholung 12.5 px, Helligkeitsschwankung etwa +-5 Prozent (Standardabweichung 8 bei Mittel 155). Also sehr leise. Symmetrisch, regelmaessig.
- Zusaetzlich grosse diagonale Lichtbalken (20 bis 60 px breit, geringe Deckkraft) im Kopf und auf Karten.

**6 Typografie**
- Sehr fette, runde Grotesk (Sans-Rundung, Black). Weisse Fuellung, dunkle Kontur ca. 2 bis 3 px (GESCHAETZT, ca. 8 bis 10 Prozent der Schrifthoehe) plus kleiner Schlagschatten nach unten. Buchstabenabstand normal bis leicht offen (GESCHAETZT).
- Stufen (Hoehe Grossbuchstabe, GEMESSEN): Fenstertitel 27, Geld 36, Paketname 17, Preiszahl 17, Tile-Name 11, Unterzeile 9 bis 11. Verhaeltnis 27 : 17 : 11 : 9 = 3.0 : 1.9 : 1.2 : 1.
- Zahlen: "$572,831" mit Komma als Tausendertrenner, keine K/M/B-Abkuerzung. Prozentzahlen farbig nach Seltenheit. Mengen als "x1". Zuwachs wird nicht hervorgehoben.

**7 Ikonografie**
- Voll ausgemalte 3D-Kunststoff-Icons (Kiste, Korb, Geld, Kleeblatt, Schaufel), dicke dunkle Kontur (ca. 2 bis 3 px bei 125 px Kiste = 2 Prozent), 3 Tonstufen pro Flaeche, kleine Glanzkanten. Icons fuellen 70 bis 80 Prozent ihres Tiles und sitzen auf dunkel getoenten Tiles (Tonfarbe zur Seltenheit). Robux-Symbol: gruen auf Violett, weiss auf Lime (Farbumkehr je nach Grund).

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Indiz: der Mauszeiger steht auf dem Bild, sonst keine Bewegungsspur. Die roten Rabattmarken (-67, -69, Lesbarkeit unsicher) schneiden unter dem Zeiger an.

**9 UX**
- Taps bis Kernhandlung: Shop-Reiter oder Shop-Knopf links 1 Tap, Kaufknopf 1 Tap (Roblox-Kaufdialog folgt, nicht im Bild). Immer sichtbar: komplettes HUD. Versteckt: nichts, das Fenster ist die einzige Ebene.
- Daumenzone: linke Spalte (x 185 bis 386) und rechte Spalte (x 1213 bis 1355) liegen in den Daumenzonen eines Querformat-Handys. Schliessen-Knopf 52x50 oben rechts im Fenster (weit weg vom Daumen). Kleinster Tap-Knopf 42 px hoch = 6.2 Prozent der Bildhoehe = auf einem 390 px hohen Handy nur ca. 24 px (GERECHNET), weit unter 44 px.
- Fortschritt: XP-Leiste mit Zahl 57/100. Mangel: Plus-Knopf am Geld. Gelegenheit: "VALUE!", "Limited", Starter Pack. Kaufdruck: sehr hoch, zwei Roblox-Kaeufe im Fenster, drei weitere im HUD.

**10 Emotion:** Gier durch Dropraten-Tabelle und "VALUE!"; Neugier durch Regenbogenkarte; Freude durch kraeftige Farben. Mittel: Prozentzeile in Seltenheitsfarbe und die grosse Kiste als Hero.

**11 Prinzipien-Kandidaten**
1. Eine Hero-Grafik, 2.5 bis 3 mal groesser als alles andere in der Karte | 125 px zu 45 px = 2.8 | gemessen.
2. Text bekommt Lesbarkeit aus dunkler Kontur, nicht aus Flaechenkontrast | weiss zu Kontur 13 bis 17, weiss zu Flaeche 1.3 bis 7 | gemessen.
3. Dropraten sichtbar, farbig nach Seltenheit, 5 Stufen in einer Reihe | 5 Tiles je 65 px | gemessen.
4. Kopfband 17 Prozent der Fensterhoehe, Titel 27 px Grossbuchstabe (4 Prozent der Bildhoehe) | gemessen.
5. Knopf = vertikaler Verlauf hell nach satt plus dunkle Unterkante, kein Aussenschatten | Differenz oben/unten ca. 35 Prozent Helligkeit | gemessen.
6. Hauptknopf der Karte in einer einzigen Signalfarbe (Lime), Nebenangebot in einer zweiten (Violett) | 2 Farben | gemessen.

**12 NICHT uebernehmen:** Regenbogen-Karte mit 5 gleichstarken Farbfamilien (kein Ruhepunkt); 30+ gleichzeitige Ziele; Dauer-Angebote im HUD (Starter Pack, X2, Level kaufen) mit Kaufdruck; Tap-Ziele unter 44 px; Lego-Noppen und Lime-Gruen als Markenfarbe; Weiss auf Lime/Gelb ohne starke Kontur (1.3 bis 1.8).

---

## 001/slide_02.jpg
**Pfad:** `001_studs-ui-pack-2/slide_02.jpg`. **Zeigt:** Fenster "Daily Rewards", 7-Tage-Raster mit Status. **Eignung: 8 von 10.** Sehr klare Zustandsfarben, gutes Vorbild fuer unser Tagesbelohnungs-Fenster.

**1 Hierarchie**
- Sekunde 1: grosse Karte "DAY 7" rechts (rainbow, 2 Zeilen hoch) und der Titel. Sekunde 2: das gruene "CLAIM" bei Tag 2 (das einzige gruene Ding im Raster). Sekunde 3: restliche rot "LOCKED".
- Elemente im Fenster: 7 Karten, 7 Statusknoepfe, "CLAIM ALL", X = 16. Plus HUD 19.
- Groessenverhaeltnis: Karte Tag 7 etwa 160x295 gegen Tag 1 bis 6 etwa 165x145, also die Hero-Karte ist 2.0x so hoch. Titel 26 zu "ITEM NAME!" 12 = 2.2 zu 1 (GEMESSEN).

**2 Farbe**
- Fenster 720x408 (Seitenverhaeltnis 1.76, 36.4 Prozent der Vorschau). Kopf blau #5CB6EC (39 Prozent), Fensterkoerper dunkel #241D1F / #4F675F.
- Dreiteilung: dunkel 18, hell-neutral 15, bunt 67 Prozent. Bunt: Orange 16, Blau 12, Cyan 9, Violett 8.5, Gruen 6.5, Magenta 6, Rot 4.5, Gelb 4 (GEMESSEN).
- Farbe als Information (die staerkste Stelle des Bildes): Statusknoepfe CLAIMED grau (#7F7F7F), CLAIM lime (#93DE29 / #84F812), LOCKED rot (#E80A2C / #A6184D). Tageskarten wechseln den Ton: Tag 1 bis 3 blau, 4 und 5 violett, 6 gelb, 7 Regenbogen = Steigerung zum Hoehepunkt.
- Kontrast: LOCKED weiss zu Rot 6.9; CLAIMED weiss zu Grau 3.75; CLAIM weiss zu Lime 1.56 (wieder nur ueber Kontur 14.1). "CLAIM ALL" dunkle Schrift zu Orange 8.7.

**3 Form**
- Fenster Radius ca. 2 bis 3 px. Karten Radius ca. 5 px, Knopf "CLAIM" 100x30 mit Radius ca. 4 (0.13). Karten 165x145 (1.14), Abstand 8 bis 9. 3 Spalten plus 1 breite Spalte (Raster 3+3+1). Kopf 68 px = 17 Prozent.
- Konturen: Karten 2 px dunkel, Knopf 2 px.

**4 Licht und Material**
- Kartenflaeche: vertikaler Verlauf von #BCF5FD oben ueber #64BFFC zu #4B9FF3 unten (GEMESSEN). Hinter der Kiste leichte diagonale Lichtstreifen. Knopf wie in slide_01. Material: Kunststoff/Gummi.

**5 Textur:** feines Noppenraster plus diagonale Streifen auf Karten und Kopf (Kontrast klein, siehe slide_01: Periode ca. 12.5 px, +-5 Prozent). Regenbogenkarte Tag 7 mit Strahlenfaecher.

**6 Typografie:** Tagesueberschrift "DAY 1" 19 px, Itemname 12 px (alles Grossbuchstaben, weiss mit Kontur), Statuswort 15 bis 17 px, Titel 26 px. Stufen 26 : 19 : 16 : 12. Keine Zahlen mit Tausendern.

**7 Ikonografie:** gleiche Kiste (3D-Kunststoff) in jeder Karte, Kalender-Symbol mit "31" im Kopf, Groesse Kiste ca. 70 px in 165 px Karte = 42 Prozent der Kartenbreite. Kiste ueberlappt Tagesbeschriftung leicht (Tiefe durch Ueberlappung).

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Indiz: keine.

**9 UX**
- Taps bis Kernhandlung: Daily-Knopf (1) dann CLAIM (2) oder "CLAIM ALL" (2). Erreichbarkeit: Statusknoepfe sitzen unten in jeder Karte (Daumennaehe), aber nur 30 px hoch (4.5 Prozent der Bildhoehe, auf 390 px Handy ca. 17 px, GERECHNET).
- Fortschritt: 7 Tage sichtbar nebeneinander, Zukunft sichtbar aber gesperrt (Gelegenheit, Vorfreude). Dringlichkeit: rotes Plaettchen "!" am HUD-Knopf, Karte "OP" am Tag 7 (rotes Schildchen). Kaufdruck: keiner in diesem Fenster.

**10 Emotion:** Vorfreude/Gier auf Tag 7 durch Groesse, Regenbogen und "OP"-Schildchen; Ordnung durch Raster.

**11 Prinzipien-Kandidaten**
1. Drei Zustaende, drei Farben, ein Wort je Zustand: grau / lime / rot | CR weiss zu Flaeche 3.75 / 1.56 / 6.9, Kontur trennt | gemessen.
2. Hoehepunkt der Serie hat 2x Kartenhoehe und eigenes Farbschema | 295 zu 145 px | gemessen.
3. Karte steigert den Ton pro Tag (blau, violett, gelb, Regenbogen) | 4 Stufen | gemessen.
4. Eine Sammelaktion ("CLAIM ALL") im Kopf neben Schliessen | Knopf 148x34 | gemessen.
5. Zukunftsbelohnungen sichtbar halten | 7 von 7 sichtbar | gezaehlt.

**12 NICHT uebernehmen:** Statusknopf nur 30 px hoch; Weiss auf Lime; Himmelblau als Fensterkopf (passt nicht zu Orange-Kopf-Vorgabe); Kiste in jeder Karte identisch (Kinderlogik, keine Einzigartigkeit).

---

## 001/slide_03.jpg
**Pfad:** `001_studs-ui-pack-2/slide_03.jpg`. **Zeigt:** "Index" (Sammelbuch), Raster 4 Spalten und Seltenheits-Filterliste rechts. **Eignung: 8 von 10.** Die sechsstufige Seltenheitsskala und die Slot-Gestaltung sind direkt nuetzlich fuer den Fund/Index.

**1 Hierarchie**
- Sekunde 1: blauer Kopf "Index" mit Buch und die gelben Fragezeichen-Boxen (Kontrast gelb auf dunkel). Sekunde 2: die sechs Filterknoepfe rechts in Seltenheitsfarbe. Sekunde 3: Itemnamen.
- Elemente: 12 sichtbare Slots (4 x 3, letzte Zeile angeschnitten), 6 Filter, X = 19. Plus HUD.
- Groessenverhaeltnis: Titel 26 px zu Itemname ca. 13 px (Mischschrift, Messung unsicher) = ca. 2 zu 1 (Titel GEMESSEN, Itemname GESCHAETZT).

**2 Farbe**
- Fenster 602x408 (1.48). Kopf blau #439FEF (42 Prozent) und hellblau #9CD4F3, Fensterkoerper nahezu schwarz-gruen #1C533C und #0D1410.
- Dreiteilung: dunkel 29, hell-neutral 18, bunt 53 Prozent. Bunt: Gruen 17.5 (Slot-Hintergruende), Blau 14, Orange 8, Cyan 7, Gelb 6 (GEMESSEN). Dunkelster Anteil im Vergleich zu slide_01/02, die Slots sind bewusst dunkel, damit die gelben Boxen leuchten.
- Farbe als Information: sechs Seltenheitsstufen. Common grau-weiss (#B0B1B0), Rare hellblau (#6FBEF6), Epic violett (#B439F6), Legendary orange-gold (#F9AB37), Mythical rot-rosa (#EF3361), Secret dunkelgrau mit Silberverlauf (#7E7E7E). Tonfolge Grau, Blau, Violett, Gold, Rot, Silber (GEMESSEN).
- Kontrast: weisse Filterschrift zu Flaeche: Epic 4.1, Mythical 4.3, Secret 3.8, Rare 1.9, Common 1.9, Legendary 2.0; zu Kontur 13 bis 16 (GEMESSEN).

**3 Form:** Fenster Radius 2 bis 3 px. Slots ca. 130x130 (quadratisch), Abstand 17, Radius ca. 5 px, Konturdicke 2 px (1.5 Prozent der Slotbreite). Filterknoepfe 168x44 (Seitenverhaeltnis 3.8), Abstand 10, Radius ca. 4. Rechte Spalte steht ausserhalb des Fensterkoerpers, bindet aber an den Kopf an.

**4 Licht und Material:** Slot: dunkler Grund mit radialem Strahlenfaecher (helle Keile) hinter dem Item, dadurch Buehnenlicht von hinten (Vignette). Item gelb mit weissen Fragezeichen-Glanzpunkten. Filterknoepfe: Verlauf hell oben, satt unten, dazu Glanzstreifen diagonal (Glas/Plastik).

**5 Textur:** Strahlenfaecher hinter den Items (Muster grau auf Schwarz, Kontrast etwa 35 Prozent GESCHAETZT), Noppen im Kopf (siehe oben). Symmetrisch radial.

**6 Typografie:** Itemname unten im Slot 13 px weiss mit Kontur (Mischschrift), Titel 26, Filter 16 bis 21. Gleiche runde Black-Schrift.

**7 Ikonografie:** Gelbe Fragezeichen-Kiste = "unbekannt/noch nicht gefunden" (Neugier). Kiste fuellt ca. 62 Prozent der Slotbreite, sitzt zentriert ueber der Beschriftung. Kopf-Icon Buch ueberlappt den Rahmen (springt heraus).

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Indiz: keine.

**9 UX:** Taps: Index-Knopf links (1), danach Scrollen. Scrollbalken rechts schmal (ca. 4 px). Filter als Dauerliste statt Dropdown. Fortschrittsanzeige (Gesamtzahl) fehlt hier. Mangel/Gelegenheit: gelbe "?" zeigen Luecken. Kaufdruck: keiner.

**10 Emotion:** Neugier und Sammelgier durch Fragezeichen-Slots und angeschnittene letzte Zeile (Scroll-Einladung).

**11 Prinzipien-Kandidaten**
1. Sechs Seltenheiten als feste Farbfolge Grau, Blau, Violett, Gold, Rot, Silber | 6 Stufen | gemessen.
2. Slots dunkel (Helligkeit 8 bis 33), damit bunte Items leuchten | 29 Prozent Dunkelanteil | gemessen.
3. Angeschnittene letzte Reihe als Scroll-Hinweis | Reihe 3 zu ca. 40 Prozent sichtbar | gemessen.
4. Strahlenfaecher hinter dem Item statt Schatten | gesehen, Kontrast geschaetzt | geschaetzt.
5. Filter als dauerhaft sichtbare Liste in Seltenheitsfarbe | 6 Knoepfe je 168x44 | gemessen.

**12 NICHT uebernehmen:** Weisse Filterschrift auf Hellblau/Grau/Gold (1.9 bis 2.0 Flaechenkontrast); keine Sammelquote sichtbar; Itemnamen unter 14 px Hoehe; Filterliste ausserhalb des Fensterkoerpers (wird auf Handy zu breit).

---

## 001/slide_04.jpg
**Pfad:** `001_studs-ui-pack-2/slide_04.jpg`. **Zeigt:** "Season Pass" mit Gratis- und Premium-Reihe, Level-Leiste, SKIP und CLAIM. **Eignung: 7 von 10.** Zwei-Reihen-Raster mit Haken/Schloss ist stark, Premium-Verkaufsdruck weniger.

**1 Hierarchie**
- Sekunde 1: oranger Kopf "Season Pass" mit Ticket. Sekunde 2: die beiden Tickets links "FREE" (blau) und "PREMIUM" (gold). Sekunde 3: Level-Leiste und CLAIM.
- Elemente: Kopfzeile 6 Level-Zellen, 2 Reihen x 5 sichtbare Items = 10, 2 Reihenschilder, Leiste, SKIP, CLAIM, Premium Pass, X = ca. 24.
- Groessenverhaeltnis: Titel 27 zu Itemname 10 bis 13 = 2.1 bis 2.7 zu 1. Reihenschild 100x95 gegen Item 100x95 gleich gross (gleichrangig).

**2 Farbe**
- Fenster 720x408. Kopf orange/gelb #F4B52C (60 Prozent des Kopfs), Kopfschatten #744314. Fensterkoerper dunkel #1A281D (35 Prozent) und #465C4E (24).
- Dreiteilung: dunkel 40, hell-neutral 15, bunt 45 Prozent. Bunt: Orange 17, Gelb 11, Gruen 10 (GEMESSEN). Von allen sechs Bildern der hoechste Dunkelanteil und der ruhigste Gesamteindruck.
- Farbe als Information: gruener Haken = abgeholt, goldenes Schloss = Premium gesperrt, Lime = CLAIM, Violett = SKIP (kostet Robux). Reihe FREE blau, Reihe PREMIUM gold.
- Kontrast: "FREE" weiss zu Hellblau 1.6, zu Kontur 14.9; "Lvl 5" weiss zu Dunkel 12.9 (GEMESSEN); "SKIP" weiss zu Violett 4.5; "CLAIM" weiss zu Lime 1.3, zu Kontur 13.2.

**3 Form:** Fenster Radius 2 bis 3. Zellen (Item) 100x95, Radius ca. 6 (0.06), Kontur doppelt: dunkel aussen 2 px, helle Innenlinie 1 px (GEMESSEN). Abstand 17 (Pitch 117). Kopfzeile Zellen 103x34 Radius ca. 4. Leiste 316x30. SKIP 107x34 und CLAIM 107x34 je Radius ca. 4.

**4 Licht und Material:** Item-Zelle: dunkler Grund mit Strahlenfaecher (wie Index). Haken: gruen mit Verlauf und Kontur, Schloss gold. Kopf: hellste Zone oben links, Noppenreihe unten am Kopf (siehe Textur). Material: Plastik/Gummi.

**5 Textur (GEMESSEN):** Am Kopfunterrand eine Noppenzeile aus Rechtecken mit Rundung: Wiederholung 12.5 px, Peak-zu-Peak ca. 8 Helligkeitsstufen von 155 = ca. 5 Prozent, regelmaessig, symmetrisch. Zusaetzlich diagonale Lichtbalken im Kopf (grob, 30 bis 80 px breit).

**6 Typografie:** Titel 27 px, Ticketschild "FREE/PREMIUM" 16, Level-Wort "Lvl 5" 23 (zweifarbig: "Lvl" weiss, "5" orange), "57/100 XP" 12 bis 15 px auf der Leiste, Itemname 10 bis 13. Kein K/M/B. Zuwachs "57/100" als Bruch.

**7 Ikonografie:** Ticketformen mit Zackenkante (blau FREE, gold PREMIUM), Fragezeichenkisten. Haken und Schloss ca. 22 px in der Zelle unten rechts (Plakettenposition, ueberlappt die Ecke).

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Indiz: keine.

**9 UX:** Taps: Pass-Knopf (1), CLAIM (2). Fortschritt: Leiste 55 Prozent gefuellt (GEMESSEN), Zahl daneben. Mangel: Schloss zeigt, was fehlt. Dringlichkeit: gering. Kaufdruck: mittel (Premium-Pass-Knopf im Kopf, SKIP gegen Robux in Violett). Horizontales Scrollen noetig (Zelle 6 angeschnitten).

**10 Emotion:** Ordnung und Fortschritt durch Leiste und Haken, Gier auf die Premium-Reihe durch sichtbar gesperrte goldene Items.

**11 Prinzipien-Kandidaten**
1. Zwei Reihen (kostenlos / Premium) mit identischer Zellengroesse, Schloss-Plakette in der Ecke | 100x95 beide | gemessen.
2. Fortschritt als Leiste plus Bruchzahl, Fuellung = Zahl | 55 zu 57 Prozent | gemessen.
3. Angeschnittene Spalte rechts als Scroll-Hinweis | ca. 6 px sichtbar | gemessen.
4. Hoechster Dunkelanteil (40 Prozent) gibt Ruhe trotz bunter Items | gemessen.
5. Zweifarbiger Wert ("Lvl" weiss, Zahl orange) als Hervorhebung | gesehen | gemessen (Farbe).

**12 NICHT uebernehmen:** Premium-Verkaufsknopf im Kopf als Dauerreklame; SKIP gegen Robux in Violett; Weiss auf Hellblau (1.6) und Lime (1.3); 10 bis 13 px Itemname; horizontales Scrollen ohne Pfeil.

---

## 001/slide_05.jpg
**Pfad:** `001_studs-ui-pack-2/slide_05.jpg`. **Zeigt:** Rebirth-Fenster (Vorher/Nachher-Multiplikator, Anforderung, Fortschritt, Rebirth oder Skip). **Eignung: 7 von 10.** Sehr reduziert, gutes Muster fuer ein "Aufstieg"-Fenster, Skip gegen Robux unpassend.

**1 Hierarchie**
- Sekunde 1: zwei Pillen "X1 Money" und "X1.3 Money" mit Pfeil (Wert vorher/nachher). Sekunde 2: orange Fortschrittsleiste. Sekunde 3: zwei Knoepfe "Rebirth" OR "Skip".
- Elemente im Fenster: 2 Pillen, Pfeil, Anforderungstext, Leiste, 2 Knoepfe, OR, X = 8. Das ruhigste der sechs Bilder.
- Groessenverhaeltnis: Pillenschrift 21 zu "description" 11 bis 13 = 1.7 zu 1. Titel 21 px. Fenster 480x303 (18 Prozent der Vorschau), deutlich kleiner als die anderen.

**2 Farbe**
- Kopf violett #B82FD1 (49 Prozent), dunkler #5F1768, Fensterkoerper #3F614E / #1F2B1B.
- Dreiteilung: dunkel 27, hell-neutral 15, bunt 58 Prozent. Bunt: Gruen 24 (Pillen und Knopf), Violett 14, Orange 5, Gelb 5, Blau 4 (GEMESSEN).
- Farbe als Information: Gruen = Geld/Wert/Weiter, Violett = Premium (Skip), Orange = Fortschritt. Pfeil blau-weiss.
- Kontrast: Titel weiss zu Violett 6.4; "X1 Money" weiss zu Lime-Gruen 2.0 (zu Kontur 14.2); "description" weiss zu Dunkelgrau 5.0 (nur hier Fliesstext auf ruhigem Grund).

**3 Form:** Pillen 182x55 (3.3), Radius ca. 5 (0.09). Leiste 434x28 (Fuellung 56 Prozent, GEMESSEN). Knoepfe 183x55. Kopf 48 von 303 = 16 Prozent. Kontur 2 px.

**4 Licht und Material:** gleiche Knopf-Verlaeufe, Kopf mit Facetten-Glanz (diagonale Dreieckbaender, Glas-Kristall-Eindruck). Fortschrittsleiste: orange Verlauf, Restflaeche dunkel mit Noppenraster (Lego). Kein Aussenschatten.

**5 Textur:** wie oben. Leiste-Rest hell-gepunktet (Noppen, 12 px).

**6 Typografie:** Titel 21, Pillen 21, "Requirements:" 9 bis 19 (Mischschrift), Beschreibung 11 bis 13, "[keep your stats]" ca. 12 in Gold (Unterzeile in Klammern, GESCHAETZT 11 bis 13). Zahlen "X1.3": X-Prefix statt Pfeil-Vergleich, kein Tausender.

**7 Ikonografie:** Rebirth-Symbol (rote Pfeile um Ball) ueberlappt den Kopf links. Pfeil weiss-blau zwischen den Pillen, 36 px.

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Indiz: keine.

**9 UX:** Taps: Rebirth-Knopf links (1) dann Rebirth/Skip (2). Zwei Wege (frei erarbeiten oder bezahlen) klar nebeneinander getrennt durch "OR". Fortschritt in Prozent der Anforderung (Leiste 56 Prozent). Kaufdruck: eine Option (Skip, Preis 19 Robux Plaettchen), ehrlich neben der freien Option.

**10 Emotion:** Spannung und Stolz: Vorher/Nachher macht den Gewinn (X1 zu X1.3) sichtbar, Fortschrittsleiste erzeugt "fast geschafft".

**11 Prinzipien-Kandidaten**
1. Vorher/Nachher-Wert nebeneinander mit Pfeil, gleiche Pillengroesse | 182x55 je | gemessen.
2. Anforderung als Satz plus Leiste, Fuellung = Fortschritt | 56 Prozent | gemessen.
3. Freier und bezahlter Weg gleich gross nebeneinander, Trennwort dazwischen | 183x55 je | gemessen.
4. Nur 8 Elemente im Fenster, kein Scrollen | gezaehlt.
5. Nutzen des Bezahlwegs in einer Unterzeile ("keep your stats") | 1 Zeile | gesehen.

**12 NICHT uebernehmen:** Robux-Skip als gleichwertiger Knopf; Fenster mittig ueber der Spielwelt ohne Abdunkelung (Szene lenkt ab); Beschreibungsfliesstext 11 bis 13 px.

---

## 001/slide_06.jpg
**Pfad:** `001_studs-ui-pack-2/slide_06.jpg`. **Zeigt:** "Stock Shop" mit Kistenzeilen (Seltenheit, Bestand, zwei Preisoptionen), Restock-Knopf. **Eignung: 8 von 10.** Zeilenkarte mit Rarity-Tile und zwei Preiswegen ist ein sehr direktes Vorbild fuer unsere Shop-Zeile.

**1 Hierarchie**
- Sekunde 1: roter Kopf "Stock Shop" mit Korb. Sekunde 2: die zwei grossen Tiles links (weiss = Common, hellblau = Rare), dann "Crate Name". Sekunde 3: Preisknoepfe (violett 14, lime $100).
- Elemente: 2 sichtbare Zeilen (je Tile, Name, Seltenheit, Bestand, Text, 2 Preise = 7) + Restock + X = ca. 16. Plus HUD.
- Groessenverhaeltnis: Tile ca. 135x135 gegen Preisknopf 128x40 (grob 3.4x Flaeche); Titel 27 zu "Crate Name" 17 zu Seltenheitswort 11 bis 13 zu Fliesstext 11 = 2.5 : 1.5 : 1 (GEMESSEN, Mischschrift ungenau).

**2 Farbe**
- Fenster 600x408. Kopf rot #E34360 (56 Prozent), Kontur #661C1B. Fensterkoerper dunkel #324F3F / #211A15.
- Dreiteilung: dunkel 33, hell-neutral 18, bunt 50 Prozent. Bunt: Gruen 16, Orange 9, Rot 7, Magenta 5, Blau 4, Violett 3.5 (GEMESSEN).
- Farbe als Information: Tile-Hintergrund = Seltenheit (Common weiss-grau #DCDBD9, Rare hellblau), Seltenheitswort in gleicher Familie, Violett-Knopf = Robux, Lime-Knopf = Spielgeld ($100, $500), Orange = "Stock x3" (Menge/Knappheit).
- Kontrast: "Crate Name" weiss zu Dunkelgrau 6.4; "$100" dunkle/weisse Schrift zu Lime nur 1.4 (zu Kontur 14.3); Fliesstext weiss zu Dunkelgrau 10.4 (nur hier nutzbar); "Stock x3" Orange zu Dunkel 6.2.

**3 Form:** Zeilenkarte 560x150 (3.7), Radius ca. 4, Kontur 2 px, Abstand zwischen Zeilen 12. Tile 135x135 quadratisch mit eigener Kontur. Preisknoepfe 128x40 Radius ca. 4 (0.1). Kopf 68 = 17 Prozent.

**4 Licht und Material:** Tile mit hellem Verlauf (#FAFAFA oben, #C4C4C4 unten) und Noppenraster, Kiste mit Facetten. Knopf wie oben. Zeilengrund dunkel halbtransparent.

**5 Textur:** Tile-Noppenraster, Kontrast gering (3 bis 5 Prozent, Periode 12 px, GESCHAETZT fuer dieses Bild), Kopf mit Facettenbaendern.

**6 Typografie:** Titel 27, Kistenname 17 (weiss mit Kontur), Seltenheit 11 bis 13 in Seltenheitsfarbe (ohne dicke Kontur), Fliesstext 11 (weiss, Lorem ipsum, Mischschrift), Bestand 13 bis 17 in Orange "Stock x3", Preise 20 bis 23. Preisformat "$100", "$500" (kein K/M/B). Tausender noch nicht noetig.

**7 Ikonografie:** Kiste (Kunststoff) zentriert auf quadratischem Tile, 70 Prozent der Tilebreite. Robux-Symbol als Sechseck-Plaettchen links im Preisknopf.

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Indiz: keine.

**9 UX:** Taps: Shop (1), Preisknopf (2). Zwei Preiswege je Zeile. Bestand als Knappheit ("Stock x3", "x5"), Restock-Knopf im Kopf gegen Robux. Kaufdruck: mittel. Scrollbalken sichtbar. Preisknoepfe liegen rechts unten in der Zeile (Rechtsdaumen).

**10 Emotion:** Gier/Sammeln durch Seltenheitstiles; Knappheit durch "Stock".

**11 Prinzipien-Kandidaten**
1. Zeilenkarte = Quadrat-Tile links (Seltenheit als Tilefarbe), Text mittig, Preise unten rechts | Tile 135, Karte 560x150 | gemessen.
2. Zwei Preiswege je Zeile in zwei Farben (Premiumwaehrung violett, Spielgeld lime) | je 128x40 | gemessen.
3. Knappheit als eigene orange Zeile "Stock xN" | 1 Zeile | gemessen (Farbe).
4. Fliesstext nur auf ruhigem dunklem Grund | CR 10.4 | gemessen.
5. Seltenheitswort in Seltenheitsfarbe direkt unter dem Namen | 11 bis 13 px | geschaetzt.

**12 NICHT uebernehmen:** Zwei Dauer-Kaufwege (Restock gegen Robux); Lime-Knopf mit weisser Schrift (1.4); Fliesstext 11 px; Common-Tile in reinem Weiss (blendet).

---

# ORDNER 002: steal-an-egg-full-pack (Stil: moderner Cartoon, dunkle halbtransparente Panele, farbige Kopfbaender)

Dieser Stil ist naeher an SCRAP TITAN (dunkles Panel mit farbigem Kopf, kleinere Schrift, weniger Regenbogen). Bildqualitaet in Slide 2 bis 4 niedrig (Thumbnails 167x119).

---

## 002/slide_01.jpg
**Pfad:** `002_steal-an-egg-full-pack/slide_01.jpg`. **Zeigt:** Titelcollage mit sechs Fenstern (Premium Shop, The Market, Trail Shop, Fuse Machine) und HUD-Knoepfen ueber verschwommener Spielwelt. **Eignung: 5 von 10.** Als Stilueberblick gut, als Messquelle klein (Fenster nur 270 bis 330 px breit).

**1 Hierarchie**
- Sekunde 1: die Ueberschrift "FULL Steal an Egg UI Pack" (Hoehe 43 px, pastell-regenbogen mit Kontur). Sekunde 2: Premium Shop oben links (hellster, bunter). Sekunde 3: die dunklen Fenster Market, Fuse, Trail.
- Elemente: 4 Fenster, 2 HUD-Knoepfe (Shop rot-gruen, Index cyan), Hotbar 9 Slots, Geld "$1.3B", Timer, Ueberschrift = ca. 18 Gruppen.
- Groessenverhaeltnis: Ueberschrift 43 px zu Fenstertitel 12 px = 3.6 zu 1 (GEMESSEN, Titel klein).

**2 Farbe**
- Gesamtinhalt: Gruen-Olive Spielwelt #A8C16A / #7E8A53 / #4A5B60 (63 Prozent), das UI selbst liegt dazwischen.
- Fenster: Premium Shop: Blau-Violett #55557F (31 Prozent) + Dunkel #323138 (24); The Market: Dunkelgrau-Gruen #19211C (44 Prozent), #34403C (24), Kopf tuerkis #6DB1A8; Trail Shop: Gruen #365237 + Karten in Hellgrau/Gruen/Blau; Fuse: #403A40 (46) mit violettem Kopf (#A951C8).
- Dreiteilung je Fenster (GEMESSEN): Market dunkel 61, neutral 14, bunt 25 (nur Gruen/Cyan); Fuse dunkel 47, neutral 10, bunt 43; Premium dunkel 15, neutral 15, bunt 70 (Blau 21, Gruen 14, Violett 11, Orange 11).
- Jedes Fenster hat genau EINE Kopffarbe: Gruen (Premium), Tuerkis (Market), Gelb-Orange (Trail), Violett (Fuse). Fensterkoerper dagegen dunkel. Farbe als Information: Trail-Karten in Grau/Gruen/Blau/Violett = Seltenheit (Common, Uncommon, Rare); Preis lime-gruen (Geld) oder violett (Premium-Waehrung).
- Kontrast: Fenstertitel weiss zu Kopf 2.7 bis 4.9, zu Kontur 15 bis 16; Preisknopf weiss zu Gruen 1.7 bis 2.0, zu Kontur 13.

**3 Form:** Premium Shop 328x207 (1.58), Market 321x205 (1.57), Trail Shop 273x151 (1.81), Fuse 213x198 (1.08). Eckenradius Fenster ca. 6 bis 8 px (Radius/Hoehe 0.03). Aussenkontur dunkel 2 bis 3 px (0.7 Prozent der Fensterbreite). Kopf ca. 28 von 207 = 14 Prozent (GEMESSEN, Premium).

**4 Licht und Material:** Kopf: gruener Verlauf mit schraegem Lichtschwung (Glanzband). Koerper halbtransparent dunkel mit Weichzeichner der Spielwelt dahinter (Frosted-Glas). Knoepfe: Verlauf hell oben, satt unten, dunkle Kante. Material: glaenzender Kunststoff auf mattem Glas. Tiefe: halbtransparenter Koerper plus Hell-Dunkel-Kopf.

**5 Textur:** Kaum Textur (glatte Verlaeufe). Premium Shop mit Sternen/Wolken-Illustration im Angebotsfeld (Bildmaterial, kein Muster).

**6 Typografie:** Sehr fette runde Schrift, weiss mit dunkler Kontur (ca. 1 bis 2 px), Fenstertitel 12 bis 13 px Grossbuchstabe, Ueberschrift Pack 43 px mit Kontur. "Sell" 12 px. Zahlen: "$1.3B", "$265.1M", "$2.5M", "+150K" = K/M/B-Abkuerzung (erste Quelle mit Abkuerzung). Zeit "in 4m 17s" und "10d 13h 27m 11s".

**7 Ikonografie:** Gemalte Illustrationen (Haustiere mit Glanz), runde Waehrungsplaettchen im Preisknopf, Waehrungs-Sechseck gross als Kopf-Icon (ueberlappt den Rahmen links). Items in dunklen Rahmen-Tiles.

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Indiz: Das Ei-Kunstwerk im Premium Shop ragt ueber die Kartenkante hinaus (Pop-out).

**9 UX:** Taps: HUD-Knopf Shop (1). Immer sichtbar: Shop und Index am linken Rand, Hotbar unten, Timer rechts unten. Fortschritt/Mangel: Geld "$1.3B". Dringlichkeit: "Limited Time Offers" mit Ablaufzeit. Kaufdruck: hoch im Premium Shop (4 Preisstufen).

**10 Emotion:** Gier und Neugier durch Pet-Odds und Raritaetsrand; Spannung durch Timer.

**11 Prinzipien-Kandidaten**
1. Eine Kopffarbe je Fenster, Koerper stets dunkel | 4 von 4 Fenstern | gemessen.
2. Dunkler halbtransparenter Koerper (Helligkeit unter 32 auf 47 bis 61 Prozent) laesst Farben leuchten | gemessen.
3. Grosse Zahlen mit K/M/B | "$1.3B" | gesehen.
4. Hero-Icon im Kopf ueberlappt den Rahmen links | ca. 35 px ueber Kopfkante | geschaetzt.
5. Kopf 14 Prozent der Fensterhoehe, Titel 12 px | gemessen.

**12 NICHT uebernehmen:** Aussehen der Pet-Karten und Ei-Kunstwerk; blasse Textmengen unter 10 px (Trail-Details); Preisknopf weiss auf Lime ohne starke Kontur; Collage-Ueberlagerung.

---

## 002/slide_02.jpg
**Pfad:** `002_steal-an-egg-full-pack/slide_02.jpg`. **Zeigt:** Produktuebersicht (Verkaufsblatt) 1 von 3: Shop, Index (2 Varianten), HUD, Code, Active Pets, Growing Eggs, Fuse Machine (2 Varianten), Group Gift. **Eignung: 2 von 10.** Verkaufsblatt mit Thumbnails 167x119; nur Struktur (Fensterliste) verwertbar.

**1 Hierarchie:** Sekunde 1: Titel "Steal an Egg UI Pack" (Hoehe ca. 25 px, hellgelb mit dunkler Kontur) und Preis "7600" (Robux gruen, rechts oben). Sekunde 2: Raster 5x2. Sekunde 3: Captions. Konkurrenz: 10 gleich grosse Thumbnails + Titel + Preis + Logo = 13. Thumbnails je 167x119 (1.4), Anteil an Blattflaeche zusammen 38 Prozent (GERECHNET). Titel zu Caption ca. 25 : 6 (GESCHAETZT).

**2 Farbe:** Blattgrund violett-blau #553ACB (33 Prozent) und #693FE8 (27) = 60 Prozent Grundfarbe (GEMESSEN), Thumbnail-Inhalte hellblau/grau (#A5BADA 12, #6B7283 12, #31383F 12) = 36 Prozent, Akzente gruen #95B456 4 und Titelgelb ca. 1 (Verteilung 60/36/4, fast klassisch 60-30-10). Saettigung Grund 71 bis 73, Helligkeit 80 bis 91. Kontrast Titel dunkel (#160B18 Kontur) zu Gelb 7.9, Preis gruen zu Violett 3.2.

**3 Form:** Thumbnails Radius ca. 2, ohne Kontur. Bildfeld 1024x512 (2:1). Raster: Pitch 205 horizontal, 183 vertikal, Rand 19 (GEMESSEN grob).

**4 Licht und Material:** Flacher Violett-Grund mit leichtem Radialglanz zur Mitte (GESCHAETZT). Thumbnails: Spiel-UI auf Himmel-Verlauf. Kein Schatten.

**5 Textur:** Tempel-Logo-Muster (Torii) im Hintergrund, sehr leise (Kontrast ca. 5 Prozent GESCHAETZT).

**6 Typografie:** Titel gelb-weiss, fette Rundschrift, dunkle Kontur; Untertitel "imported + Animated + SFX Included" in Spationierter Kapitaelchen-Schrift (Abstand weit) ca. 9 px; Captions weiss 6 bis 8 px. Preis "7600" mit Robux-Symbol.

**7 Ikonografie:** Torii-Tor vor jeder Caption (Wiederholsymbol, 20 px), Kreis-Logo "10/25" oben links.

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Der Text behauptet "Animated + SFX Included" (Produktaussage, kein Beleg).

**9 UX:** Reines Verkaufsblatt, Fenster darin nicht bedienbar. Fensterliste zeigt Umfang eines Shop-Pakets (Shop, Index, Code, HUD, Pets, Fuse, Gift) = nuetzliche Checkliste fuer unsere Fensterliste.

**10 Emotion:** Besitzwunsch durch Vollstaendigkeit (10 Fenster auf einen Blick, Preis).

**11 Prinzipien-Kandidaten**
1. Uebersichtsblatt mit gleich grossen Thumbnails im 5x2-Raster | je 167x119 | gemessen.
2. Eine ruhige Grundflaeche 60 Prozent, Inhalt 36, Akzent 4 | gemessen.
3. Jede Variante benennen ("First Variant") | 10 Captions | gezaehlt.

**12 NICHT uebernehmen:** Alles aus dem Blatt als Stilquelle; Thumbnails zu klein fuer Lesbarkeit; Behauptungen ohne Beleg.

---

## 002/slide_03.jpg
**Pfad:** `002_steal-an-egg-full-pack/slide_03.jpg`. **Zeigt:** Verkaufsblatt 2 von 3: Playtime Rewards, Sell (2 Varianten, "The Market"), Settings, Confirm Sale, Trail Shop, Weapon Shop, Notifications, Buy Speed ("+150K"), 2x Egg Growth. **Eignung: 3 von 10.** Wie slide_02, aber mit nuetzlichen Fenstertypen (Settings, Bestaetigung, Banner).

**1 Hierarchie:** Gleicher Aufbau wie slide_02 (Titel, Preis, 10 Thumbnails). Sekunde 1 Titel, Sekunde 2 die bunten Kaufbanner (Buy Speed tuerkis "+150K", 2x Egg Growth violett-orange). Elemente 13.

**2 Farbe:** Blattgrund #603AD9 (57 Prozent), dunkel #303D46 (12), grau #7E8088 (11), hell #C4C3D7 (8), Blau #216AC6 (8), Cyan #4FB5D7 (4) (GEMESSEN). Mehr Himmelblau, weil Thumbnails Himmel zeigen. Fenster-Thumbnails: Kopf gelb-orange (Waffe/Trail), Tuerkis (Markt), Gruen (Bestaetigung), Violett (Eier). Wieder: eine Kopffarbe je Fenster.

**3 Form:** Thumbnails 167x119. Im Thumbnail "Confirm Sale": kleines Fenster ca. 65x35 mit Kopf, zwei Knoepfe (Cancel rot, Confirm gruen) in gleicher Breite. "Settings": zwei Regler (gelb) und zwei Schalter (rot, Aus-Zustand). Fenster-Radius sehr klein.

**4 Licht und Material:** wie slide_02. Buy-Speed-Banner: Tuerkis mit diagonalen Schuppen (Muster) und Glanzfleck.

**5 Textur:** Buy-Speed-Banner mit Raute/Schuppenmuster (Periode ca. 6 px im Thumbnail, nicht belastbar).

**6 Typografie:** Banner "+150K" gross (ca. 18 px im Thumbnail), K-Abkuerzung. Captions 6 bis 8 px.

**7 Ikonografie:** Turnschuh-Symbol im Banner, Warndreieck bei Bestaetigung, Geschenk bei Playtime. Symbole sitzen links neben dem Titel am Rand (ueberlappend).

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Banner "+150K" mit Strahlen im Hintergrund: Strahlen sind ein Indiz fuer Aufleuchten, kein Beleg.

**9 UX:** Zeigt Fenstertypen: Bestaetigungsdialog mit zwei gleich grossen Knoepfen (Abbrechen/Bestaetigen), Settings mit Reglern und Schaltern, Benachrichtigungen. Taps bis Verkauf: Auswahl (n), Sell (1), Confirm (1).

**10 Emotion:** Belohnung (+150K Banner), Kontrolle (Settings), Sicherheit (Confirm Sale).

**11 Prinzipien-Kandidaten**
1. Bestaetigungsdialog klein, zwei gleich breite Knoepfe in Rot und Gruen | 2 Knoepfe | gemessen (Thumbnail, grob).
2. Zuwachs-Banner mit grosser Zahl und K-Abkuerzung | gesehen | geschaetzt.
3. Aus-Zustand von Schaltern in Rot | gesehen | geschaetzt.

**12 NICHT uebernehmen:** Alles Thumbnail-Genaue; Tuerkis-Schuppenmuster; Zahlen unter 8 px.

---

## 002/slide_04.jpg
**Pfad:** `002_steal-an-egg-full-pack/slide_04.jpg`. **Zeigt:** Verkaufsblatt 3 von 3: Notification Frames, Backpack, Extra HUD (Shop-Knopf mit Ausrufezeichen und "x2 Speed Only 3.0"), sonst fuenf Platzhalter "THAT'S ALL FOLKS!". **Eignung: 2 von 10.** Fast kein Inhalt. Nur Benachrichtigungstexte und Extra-HUD sind lesbar.

**1 Hierarchie:** Titel, Preis, 5 Thumbnails mit Inhalt + 5 violette Platzhalter. Sekunde 1: violette "THAT'S ALL FOLKS!"-Kacheln. Elemente 13.

**2 Farbe:** Blattgrund #5D2AC5 (40) und #703BE6 (36) = 76 Prozent (GEMESSEN); damit nahezu 75 : 15 : 10 (Violett, Hellblau Himmel 10, Rest 14). Platzhalterkacheln Violett-Verlauf. Benachrichtigungstexte: Gruen ("Successfully upgraded your base!") und Rot ("Get closer to your Pen to place pets!") direkt auf der Szene, ohne Plakette.

**3 Form:** Wie slide_02. Backpack-Thumbnail: Liste mit Slot-Raster.

**4 Licht und Material:** wie slide_02.

**5 Textur:** Hintergrund Torii-Muster (leise).

**6 Typografie:** Benachrichtigung gruen/rot, ca. 6 bis 8 px im Thumbnail, mit Kontur; Platzhalter-Schriftzug weiss, fett, verzerrt (Comic-Schriftzug).

**7 Ikonografie:** Extra-HUD: roter Einkaufswagen-Knopf mit rotem Ausrufezeichen-Plaettchen, darunter tuerkis "x2 Speed Only 3.0" (Angebot mit Preis).

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild).

**9 UX:** Benachrichtigungen als farbiger Text (Erfolg gruen, Warnung rot) ohne Box, mittig ueber der Hotbar, kurz. Zeigt: Rueckmeldung in zwei Farben, eine Zeile.

**10 Emotion:** Rueckmeldung/Erfolg gruen, Warnung rot (Klarheit).

**11 Prinzipien-Kandidaten**
1. Rueckmeldung als eine farbige Textzeile: gruen Erfolg, rot Fehler | 2 Farben | gesehen, Wert geschaetzt.
2. HUD-Plaettchen "!" in Rot am Shop-Knopf als Neu-Signal | 1 Plaettchen | gezaehlt.
3. Angebot als zweizeiliger Knopf mit Preis | gesehen | geschaetzt.

**12 NICHT uebernehmen:** Platzhalterkacheln; Text ohne Plakette auf wechselndem Hintergrund (Lesbarkeit); Mini-Schrift.

---

## 002/slide_05.jpg
**Pfad:** `002_steal-an-egg-full-pack/slide_05.jpg`. **Zeigt:** Premium Shop gross (Limited-Time-Ei "BEYOND EGG", Dropraten-Tiles, 4 Preisstufen mit Geschenkknopf), plus durchscheinendes Geisterbild "OFFLINE CLAIM $26K". **Eignung: 6 von 10.** Die beste Messquelle des Ordners; Preisleiste mit Mengenrabatt und Odds-Anzeige ist wichtig, Optik zu verspielt.

**1 Hierarchie**
- Sekunde 1: gruener Kopf mit grossem Waehrungs-Sechseck links (ca. 85 px, ueberlappt den Rahmen) und Titel "Premium Shop". Sekunde 2: das helle Ei-Kunstwerk und die Hero-Karte "Angelic" rechts (groesste Tile, 25 Prozent). Sekunde 3: vier Preisknoepfe unten.
- Elemente: Kopf (Icon, Titel, X), Untertitel, Ei-Banner, "New!", Timer, 7 Tiles, 4 Preise, 4 Geschenkknoepfe = ca. 22.
- Groessenverhaeltnis: Hero-Tile ca. 88x105 zu kleine Tiles 44x44 = 2.0 zu 1 (Hoehe). Titel 22 px zu "x1/x3" ca. 7 px = 3.1 zu 1 (GEMESSEN/GESCHAETZT).

**2 Farbe**
- Fenster 541x344 (1.57). Kopf gruen #7CBD4F (53 Prozent), dunkler #2E5320 (35). Koerper #4D4660 (39 Prozent) und #29282F (22), halbtransparent. Banner violett-blau mit Sternenhimmel.
- Dreiteilung: dunkel 27, hell-neutral 17, bunt 56 (Gruen 14, Violett 13, Orange 10, Blau 9). Mittlere Saettigung der bunten Pixel nur 50 (weniger bunt als 001: 60 bis 67), Helligkeit 62 (GEMESSEN).
- Farbe als Information: Preisknopf Lime-Gruen (normal), oberster Preis (3089) mit Regenbogenverlauf = Top-Angebot, Geschenkknopf violett, "New!" rot-weiss, Seltenheit am Tile-Rand, Prozent weiss in der Tile-Ecke. Ueberschrift "Limited Time Offers" gold (#2F210F auf Gold-Ton).
- Kontrast: Titel weiss zu Kopf-Gruen 2.6 bis 4.3, zu Kontur 16.3; Preiszahl weiss zu Lime 1.8, zu Kontur 12.8; "New!" 4.7; "X" weiss zu Rot 4.6; Prozente klein (16 px Hoehe Gruppe) 4.8.

**3 Form:** Fenster Radius ca. 7 px (0.02 der Hoehe), Kontur 2 bis 3 px (0.5 Prozent der Breite). Kopf 60 von 344 = 17 Prozent. Schliessen-Knopf 55x43 (1.3) Radius ca. 5. Preisknopf 82x30 (2.7) Radius ca. 4 (0.13), Geschenkknopf 32x30 quadratisch. Tiles 44x44 (1.0) mit 2 px Kontur und Radius ca. 5. Pitch der Preisknoepfe 118 (Gruppe aus Preis + Geschenk = 118).

**4 Licht und Material:** Kopf: Verlauf Gruen mit diagonalem Lichtschwung (heller Bogen), obere Innenkante hell, untere dunkel (Profil: Kontur 3 px, dann #7CBD4F). Koerper: halbtransparent, Weichzeichner der Szene. Banner: Himmel-Illustration mit violetter Dunkelrand-Vignette. Knoepfe: Lime-Verlauf, dunkle untere Kante (3 bis 4 px dunkler Streifen, GEMESSEN: Profil 160 zu 21).

**5 Textur:** Ei-Kunstwerk mit Noppen/Schuppen (feine Details, Wiederholung ca. 8 px), ansonsten glatt. Kein Muster auf Koerper.

**6 Typografie:** Titel 22 px (Grossbuchstabe) weiss, Kontur ca. 2 px; "Limited Time Offers" 25 px Gold mit dunkler Kontur (gelbe Schrift, anderer Farbton als Titel = zweite Titelebene); Preiszahlen 13 bis 16 px; Prozente 10 bis 12 px; Multiplikator "x1, x3, x10, x35" ca. 7 px (GESCHAETZT, zu klein); Timer "10d 13h 27m 11s" ca. 12 px (Einheiten als Buchstaben, nicht mit Doppelpunkt). Zahlen: 99, 199, 1089, 3089 ohne Tausendertrenner (hier fehlt der Punkt), Prozent mit Dezimal (6.5%, 0.5%).

**7 Ikonografie:** Gemalte Tiere (Pixelkunst-Stil, goldene Glanzkanten), Seltenheitsrand pro Tile, Waehrungs-Sechseck als Preissymbol (weiss in gruenem Knopf), Geschenk-Symbol gelb auf violettem Plaettchen. Waehrungs-Sechseck gross im Kopf 85 px (ca. 25 Prozent der Fensterhoehe).

**8 Animation:** unbekannt, Quelle fehlt (nur Standbild). Indiz: Geisterbild "OFFLINE CLAIM! $26K" unter dem Titel (Ueberblendung zweier Fenster, Hinweis auf Ein-/Ausblenden), Mauszeiger sichtbar, Ei-Kunstwerk ragt ueber den Kartenrand hinaus.

**9 UX:** Taps: Shop (1), Preisknopf (2). Vier Mengenstufen (x1, x3, x10, x35) mit steigendem Preis (99, 199, 1089, 3089), jeder mit eigenem Geschenkknopf (Gabe an Freund = sozialer Hebel). Dropraten sichtbar (Pflicht fuer zufaellige Kaeufe). Dringlichkeit: Timer (Tage bis Sekunden), "New!", "Limited Time!". Kaufdruck: hoch.

**10 Emotion:** Gier (Odds, Hero-Tile "Angelic", Regenbogenpreis), Dringlichkeit (Timer), Teilen (Geschenk).

**11 Prinzipien-Kandidaten**
1. Dropraten direkt im Tile (Prozent unten rechts), Hero-Tile 2x groesser | 88x105 zu 44x44 | gemessen.
2. Mengenstufen als Reihe gleicher Knoepfe (82x30) mit kleinem Multiplikator, hoechste Stufe mit eigenem Verlauf | 4 Stufen | gemessen.
3. Kopf-Icon ragt ueber die Fensterkante (Tiefe ohne Schatten) | ca. 25 Prozent der Fensterhoehe | gemessen.
4. Zweite Titelebene in Gold ("Limited Time Offers", 25 px) unter dem weissen Titel (22 px) | gemessen.
5. Odds sichtbar Pflicht fuer bezahlte Zufallsgegenstaende | 7 von 7 Tiles mit Prozent | gezaehlt.

**12 NICHT uebernehmen:** Geisterbild-Ueberlagerung und Ei-Kunstwerk, das den Text ueberdeckt ("BEYOND EGG" teils verdeckt); Multiplikator 7 px; Preiszahlen ohne Tausendertrennung; Weiss auf Lime 1.8; Pixelart-Tiere im UI; Dauer-Timer als Druckmittel.

---

# Vergleichstabelle (je Bild eine Zeile; alle Zahlen GEMESSEN, wo nicht anders vermerkt)

| Bild | Dominantfarbe Kopf (HEX) | Dunkel/Neutral/Bunt (Prozent im Fenster) | Radius/Hoehe Knopf | Kontur relativ (Fenster / Knopf) | Kleinste Schrift (Hoehe px) | Eignung |
|---|---|---|---|---|---|---|
| 001/01 Shop | #E72155 | 16 / 12 / 72 | 0.08 bis 0.13 | 0.5 Prozent / 1.5 Prozent | 9 bis 11 | 6 |
| 001/02 Daily | #5CB6EC | 18 / 15 / 67 | 0.13 | 0.5 Prozent / 1.5 Prozent | 12 | 8 |
| 001/03 Index | #439FEF | 29 / 18 / 53 | 0.09 (Filter 0.1) | 0.5 Prozent / 1.5 Prozent | 13 | 8 |
| 001/04 Season Pass | #F4B52C | 40 / 15 / 45 | 0.12 | 0.5 Prozent / 1.5 Prozent | 10 bis 13 | 7 |
| 001/05 Rebirth | #B82FD1 | 27 / 15 / 58 | 0.09 | 0.6 Prozent / 1.1 Prozent | 11 bis 13 | 7 |
| 001/06 Stock Shop | #E34360 | 33 / 18 / 50 | 0.10 | 0.5 Prozent / 1.5 Prozent | 11 | 8 |
| 002/01 Collage | je Fenster 1 Kopffarbe (gruen, tuerkis, gelb, violett) | Market 61 / 14 / 25; Fuse 47 / 10 / 43 | ca. 0.12 (geschaetzt) | 0.7 Prozent / ca. 4 Prozent der Hoehe | ca. 7 | 5 |
| 002/02 Blatt 1 | Blattgrund #553ACB | 60 Grund / 36 Inhalt / 4 Akzent | n.m. | n.m. | ca. 6 (geschaetzt) | 2 |
| 002/03 Blatt 2 | Blattgrund #603AD9 | 57 Grund / 43 Rest | n.m. | n.m. | ca. 6 (geschaetzt) | 3 |
| 002/04 Blatt 3 | Blattgrund #5D2AC5 | 76 Grund / 24 Rest | n.m. | n.m. | ca. 6 (geschaetzt) | 2 |
| 002/05 Premium Shop | #7CBD4F | 27 / 17 / 56 | 0.13 | 0.5 Prozent / ca. 4 Prozent der Hoehe | ca. 7 (x1, x3) | 6 |

n.m. = nicht messbar (Thumbnails zu klein).

# Was machen diese Bilder besonders gut, was ist der gemeinsame Kniff

Der gemeinsame Kniff beider Packs ist eine strenge Dreiteilung jedes Fensters: ein farbiges Kopfband (14 bis 17 Prozent der Fensterhoehe, genau eine Kopffarbe je Fenster), ein dunkler, halbtransparenter Koerper (Helligkeit unter 32 auf 15 bis 60 Prozent der Flaeche) und darauf bunte, stark umrandete Objekte (Knoepfe, Tiles, Icons). Das Dunkel ist der Ruhepunkt, das Bunte darauf wirkt dadurch leuchtend. Lesbarkeit entsteht nicht durch Flaechenkontrast (weiss auf Lime nur 1.3 bis 1.8), sondern durch eine ca. 2 bis 3 px dunkle Kontur um weisse Schrift (Kontrast zur Kontur 12 bis 17) und dieselbe Kontur um jedes Icon. Tiefe kommt aus einem vertikalen Verlauf (hell oben, satt unten), einer dunkleren Unterkante und diagonalen Lichtbalken, nicht aus weichen Schatten (am Fensterrand kein Schattenabfall messbar). Zustaende werden ueber wenige feste Farben mit einem Wort gezeigt (grau, lime, rot; Haken, Schloss), Seltenheit ueber eine feste Farbfolge (Grau, Blau, Violett, Gold, Rot, Silber). Ein Hero-Objekt ist 2 bis 3 mal groesser als alles andere. Schwaeche beider Packs: sehr viel Dauer-Kaufdruck im HUD, 30 und mehr gleichzeitige Ziele, kleinste Tap-Ziele (42 px bei 674 px Bildhoehe, auf dem Handy rechnerisch ca. 24 px) und kleinste Schrift 7 bis 11 px. Beim Steal-an-Egg-Pack stimmen Dunkelanteil und Ruhe besser zu SCRAP TITAN als beim Lego-Regenbogen des Studs-Packs.
