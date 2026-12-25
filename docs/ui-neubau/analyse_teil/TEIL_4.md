# TEIL 4: Analyse der Referenzen 013 bis 016 und der eigenen Vorlage (30 Fenster)

Stand: 25.12.2026. Analyse einzeln, mit Python/PIL/numpy gemessen. Jeder Wert ist als GEMESSEN (Python) oder GESCHAETZT markiert.
Nur Standbilder, keine Animation, keine Spielzeit. Produktnamen: 013 Ultra UI Pack, 014 Roblox Simulator GUI Pack, 015 Roblox Stud GUI Packs, 016 Timer Overlays. Kein Bild und kein Produkttext wurde ins Projekt kopiert.

Vorbemerkungen zur Messung (ehrlich zuerst):
- Alle Slides sind 1536x674 JPG mit schwarzen Balken. Vorschau-Breite GEMESSEN: 013 = 1277 px (x 130 bis 1407), 014 = 1207 px (166 bis 1372), 015 = 1087 px (224 bis 1310), 016 = 1120 px (208 bis 1327). Alle Pixelwerte sind Pixel im Slide, nicht im Spiel. JPG-Rauschen: Kantenmessungen +/- 1 px.
- Die Skalierung der Vorschau auf echte Bildschirmgroessen ist unbekannt. Daher sind Schriftgroessen nur untereinander vergleichbar (Verhaeltnisse), nicht als absolute Spielwerte.
- Die 60-30-10-Werte sind Flaechenanteile nach Farbfamilien (HSV-Klassen), gemessen im jeweiligen Fenster/Block, nicht im ganzen Bild, ausser wo angegeben.
- Kontrastverhaeltnis nach WCAG-Formel aus Medianpixeln. Weisse Schrift hat bei allen Referenzen eine dunkle Kontur; die Kontur traegt die Lesbarkeit, nicht der Grund. Beides ist angegeben.

======================================================================
## 013 / slide_01.jpg  (Ultra UI Pack: Fenster "Daily Rewards")
======================================================================
Kopfzeile: C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\013_ultra-ui-pack\slide_01.jpg. Zeigt ein Fenster: magenta Titelband mit Kalender-Icon, rotes X, 6 kleine Tageskarten (2 Reihen x 3) plus eine hohe Regenbogen-Karte (Tag 7). Auf Himmel-Hintergrund. Eignung fuer SCRAP TITAN: 8 von 10 (Kartenstatus per Knopffarbe, dicke Kontur, kantige Form; die Pastell-Regenbogen-Palette passt nicht).

1 Hierarchie
- Sekunde 1: Regenbogen-Karte Tag 7 (hoechste, einzige mit Farbverlauf) und das magenta Band. Sekunde 2: der einzige lime-gruene Knopf (Tag 2, "Claim"). Sekunde 3: die sieben rosa "Locked"-Knoepfe (wiederholt, gleiche Saettigung wie der aktive Knopf), dann Kartenueberschriften.
- Konkurrierende Elemente: 7 Karten + 7 Knoepfe + Titel + X + Kalender-Icon = 17 Elemente. GEMESSEN/gezaehlt.
- Groessenverhaeltnis: Tag-7-Karte 168x384 px (GEMESSEN) gegen kleine Karte 144x187 px: Flaeche 2,4 zu 1. Kleinste Schrift (Item-Name, Grossbuchstabe 9 px) gegen groesste (Tag-Beschriftung 23 px): 2,6 zu 1. Karte (26,9k px2) gegen Knopf (ca. 118x44 = 5,2k px2): ca. 5 zu 1 (Knopf GESCHAETZT aus Screenshot).

2 Farbe
- Dominant (GEMESSEN, Fensterflaeche, Farbfamilien): orange (Pappkarton-Icons) 20,8 Prozent, magenta 16,1, cyan 8,8, grau 11,0, schwarz/sehr dunkel 10,1, lila 8,1, blau 6,3, weiss 6,3, rot 5,5, gelb 3,7, gruen 3,1. Es gibt KEIN 60-30-10: die groesste Familie hat nur 21 Prozent. Es ist ein Bunt-Raster mit schwarzer Struktur. Mittlere Saettigung 59,7 Prozent, mittlere Helligkeit 72,5 Prozent (GEMESSEN).
- Hex (GEMESSEN): Titelband #EB38EF / #CF3AEA / #B53CE7 (Verlauf, S 74-76, V 91-94). Karte 1 Cyan #10F1F6 (S 93, V 97). Karte 6 Gelb #FAE408. Karton #FCA669 und #F6924E. Rahmenblau zwischen den Karten #054595. Knopf "Claim" #D3F309 bis #6CF40E. Knopf "Locked" #ED0492 (S 98). Knopf "Claimed" #EFF0F0 bis #8A8B8B (S 0). X-Knopf #EE0102 / #B10304. Konturschwarz #060409.
- Kontrast (GEMESSEN): weisse Schrift gegen Konturschwarz 20,4 zu 1. Weiss gegen Karte-1-Cyan nur 1,4 zu 1; weiss gegen "Claim"-Lime 1,8 zu 1; weiss gegen magenta Band 3,4 zu 1; weiss gegen "Locked"-Rosa 4,9 zu 1. Ohne Kontur waeren drei von vier Faellen unlesbar.
- Farbe als Information: Knopffarbe = Zustand (grau = abgeholt, lime = abholbar, rosa = gesperrt). Kartenfarbe nur Dekoration plus Tag-7-Regenbogen als "Hauptgewinn". Schwaeche: Gesperrt ist so grell wie Aktiv.

3 Form
- Eckenradius (GEMESSEN am vergroesserten Ausschnitt): Fenster, Karten, Knoepfe, X fast 0 bis 2 px, also quasi eckig. Radius/Hoehe fast 0.
- Konturdicke (GEMESSEN): Fenster 3 bis 4 px bei 641 px Breite = 0,6 Prozent. Karte 4 px bei 144 px = 2,8 Prozent. Knopfrand ca. 3 px (GESCHAETZT).
- Raster: Fenster 641x510 (Seitenverhaeltnis 1,26), Kopfband 548x80 plus X 82x78 (X fast quadratisch), Bandhoehe/Fensterhoehe 15,7 Prozent. Karte Seitenverhaeltnis 0,77; Tag-7-Karte 0,44. Abstaende (GEMESSEN): Fensterrand zu Karte 3 bis 4 px, Karte zu Karte 8 bis 9 px, Reihe zu Reihe 11 bis 14 px. Das sind keine sauberen 4er-Vielfachen (3, 8/9, 11-14); das Layout wirkt per Hand gesetzt.

4 Licht und Material
- Lichtrichtung: von oben (links oben leicht). Karton: Oberseite hell #FCA669, rechte Seitenflaeche dunkler #E77B31. Knoepfe: senkrechter Verlauf hell oben, dunkel unten, dazu heller Innenrand und dunkles Unterband. Band: Verlauf hell oben nach dunkel unten.
- Toene pro Objekt: Knopf Claim 3 Toene (Spitzlicht #D3F309, Mitte, Schatten #3F8220). Karton 3 Toene.
- Glanzlicht sitzt oben am Knopf (1 bis 2 px heller Streifen), Kantenlicht als heller Innenrand an Karten und X (GEMESSEN am Ausschnitt). Innenschatten: dunkles Unterband am Knopf. Aussenschatten: keiner erkennbar, nur schwarze Kontur plus ein graues Fussband unter den Karten (#6D6B76, ca. 4,8 Prozent der Flaeche).
- Material: glatter Plastik-/Zuckerguss-Look. Tiefe entsteht durch Kontur + Verlauf im Knopf, nicht durch Schatten.

5 Textur
- Rautengitter im Band und auf den Karten. Band (GEMESSEN, sauberer Bereich): Wiederholung 41 px horizontal, ca. 31 bis 34 px vertikal. Linienkontrast: Leuchtdichte-Standardabweichung 7,8 bei Mittel 101 = 7,7 Prozent; Linien sind dunkler als der Grund (ca. 15 Stufen). Symmetrisch: ja (regelmaessiges Rautenraster, 45 Grad). Karten nutzen dasselbe Gitter, schwaecher.

6 Typografie
- Charakter: rund-fette Geometric-Sans (Blockschrift mit runden Bauchungen), nur ein Schnitt. Gewichte: alles Black/ExtraBold.
- Stufen (Hoehe Grossbuchstabe weiss, GEMESSEN): Tag-Beschriftung 23 px, Fenstertitel 21 px, Knopfschrift ca. 14 px, Item-Name 9 px. Verhaeltnis 2,6 : 2,3 : 1,6 : 1.
- Kontur: dunkel, 3 bis 4 px, ca. 15 Prozent der Grossbuchstabenhoehe, Strichbreite weiss 6 px (Kontur etwa 0,5 bis 0,7 mal Strichbreite). Schatten: keiner separat. Buchstabenabstand: eng (Buchstaben beruehren Kontur der Nachbarn, GEMESSEN am Profil). Zahlen: "Day 7", "31" im Kalender, einfache Ziffern.

7 Ikonografie
- Zeichenstil: flache Vektoren mit Verlauf, dunkle Kontur. Kalender-Icon im Band (ca. 70 px) und Karton-Icon pro Karte. Detailgrad niedrig. Groesse relativ zum Behaelter: Karton ca. 110x95 px in Karte 144x187 = 76 Prozent der Kartenbreite (GESCHAETZT). Alle sechs Karten zeigen denselben Karton (Platzhalter).

8 Animation
- unbekannt, Quelle fehlt (nur Standbild). Indiz am Standbild: Mauszeiger steht neben dem "Locked"-Knopf von Tag 3, es ist kein Hover-Zustand erkennbar.

9 UX
- Taps bis Kernhandlung: 1 Tap (Claim) nach Oeffnen des Fensters. Oeffnen selbst nicht zu sehen.
- Daumenzone: Fenster zentriert, Knoepfe in den unteren Dritteln der Karten, X oben rechts (schwer erreichbar mit dem Daumen am Handy; GESCHAETZT).
- Immer sichtbar vs versteckt: alle 7 Tage sichtbar, kein Scrollen. Fortschritt wird durch Tagesnummer und Zustandsknopf gezeigt. Mangel/Gelegenheit: die naechste Abholung ist der einzige lime Knopf. Dringlichkeit: keine (kein Timer). Kaufdruck: vermieden (kein Preis, kein Kaufknopf).

10 Emotion
- Vorfreude und Belohnung durch die Regenbogen-Karte (Tag 7) als Fixpunkt; ein spielerisches, weiches Gefuehl durch Pastellhintergrund, Zuckerguss-Verlaeufe und runde Schrift. Mittel: Farbverlauf der letzten Karte, lime Knopf.

11 Prinzipien-Kandidaten
| Aussage | Messwert | Quelle |
|---|---|---|
| Genau ein aktiver Knopf soll sich farblich von allen anderen absetzen | 1 lime von 7 Knoepfen, S 96 (Locked hat S 98, Fehler) | gemessen |
| Zustand ueber Knopffarbe, nicht nur Text: 3 Zustaende in 3 Farben | grau S 0 / lime / rosa | gemessen |
| Dicke Kontur um Schrift, wenn Grund hell/bunt ist | Kontrast weiss/Grund 1,4 bis 3,4, mit Kontur 20,4 | gemessen |
| Letzte Belohnung der Reihe hervorheben ueber Flaeche (hoeher, breiter, Verlauf) | 2,4 mal Kartenflaeche | gemessen |
| Gesperrt muss leiser sein als aktiv | Locked und Claim beide S ca. 96-98 (Gegenbeispiel) | gemessen |
| Rahmenabstaende festes Raster (4er) | hier 3/8/11-14 px, uneinheitlich (Gegenbeispiel) | gemessen |

12 Schwaechen / nicht uebernehmen
- Gesperrt-Knopf genauso grell wie aktiv; Lesbarkeit weisser Schrift auf Cyan/Lime nur durch Kontur; sechsmal derselbe Platzhalter-Karton; Rainbow-Pastell-Hintergrund statt Blech; Text "Item Name" nur 9 px hoch (am Handy unlesbar); Rautenband als reiner Zierrat; uneinheitliche Abstaende; X nur oben rechts.

======================================================================
## 013 / slide_02.jpg  (Ultra UI Pack: Fenster "Trade" als Liste)
======================================================================
Kopfzeile: C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\013_ultra-ui-pack\slide_02.jpg. Zeigt ein schmales Fenster: Regenbogen-Titelband mit Geld-Icon, rotes X, 4 Listenzeilen mit Avatar, Name, Handle und lime "Trade"-Knopf. Eignung: 7 von 10 (Listenzeile + Knopf gut uebertragbar; Fenster zu grau und leer unten).

1 Hierarchie
- Sekunde 1: Regenbogen-Band mit weissem Titel. Sekunde 2: die vier gleich grossen lime Knoepfe (Rhythmus). Sekunde 3: Avatar und Namen. 
- Konkurrierende Elemente: 4 Zeilen x 4 (Avatar, Name, Handle, Knopf) + Titel + X + Icon = 19; praktisch aber nur 4 wiederholte Gruppen.
- Groessenverhaeltnis: Titel (Grossbuchstabe T 29 px) gegen Handle (ca. 11 px, GESCHAETZT) = 2,6 zu 1. Zeile 456x95 px gegen Knopf 134x46 px: Flaeche 4,2 zu 1 (GEMESSEN/GESCHAETZT).

2 Farbe
- Fensterflaeche (GEMESSEN): grau 45,0 Prozent, blau 15,4, gruen 11,3, sehr dunkel 8,6, cyan 5,5, lila 2,9, weiss 2,9, gelb 2,8, rot 2,5, orange 2,2. Naeherung an 60-30-10: ca. 45 / 15 / 11. Mittlere Saettigung 42,5, Helligkeit 47,8 Prozent.
- Hex (GEMESSEN): Zeile 1 dunkelblau #033053 / #012E69 (S 96-99, V 33-42), Zeilen 2-4 grau #4D4D52 (S 6, V 32) mit blaugruenem Durchscheinen #2D5668 (translucent, Hintergrund scheint durch), Trade-Knopf #CAF514 oben bis #6CF60C unten, leerer Fuss #6C6878 (47 px hoch, tote Flaeche), X #ED0202 / #AF0405, Band Spektrum #9105F3 bis #48ECF2.
- Kontrast (GEMESSEN): weiss/Zeile 1 13,1 zu 1; weiss/Zeile 2 8,4 zu 1; Handle hellgrau/Zeile 2 5,0 zu 1; weiss/Trade-Lime nur 1,9 zu 1 (Kontur traegt).
- Farbe als Information: Zeile 1 blau, 2-4 grau. Bedeutung unbekannt (Auswahl oder Hover; Cursor steht auf Zeile 2, also nicht Hover). Regenbogen im Band nur Dekoration.

3 Form
- Fenster 482x547 (Seitenverhaeltnis 0,88), Band 85 px = 15,5 Prozent, X ca. 83x83 (quadratisch). Zeilen 456x95 (4,8 zu 1), Zeilenabstand 8 bis 9 px (Teilung 103), Rand zu Zeile 12 px. Kontur: Fenster 3 bis 4 px = 0,8 Prozent der Breite; Zeile 3 px = 3,2 Prozent der Hoehe. Eckenradius fast 0 bis 2 px (GEMESSEN am Ausschnitt), Knopf ca. 3 px (GESCHAETZT).
- Knopf 134x46 (2,9 zu 1), rechtsbuendig, vertikal mittig in Zeile.

4 Licht und Material
- Licht von oben. Zeilen mit heller Innenlinie oben und dunklem Innenrahmen (Indiz aus Ausschnitt). Knopf: Verlauf hell/dunkel mit hellem Oberrand (#EBFCA4) und dunklem Unterband (#2C600A). Kein erkennbarer Aussenschatten. Tiefe aus Kontur plus Knopfverlauf.
- Material: halbtransparentes dunkles Glas (Wolkenfarbe scheint durch), Plastik-Knopf.

5 Textur
- Rautengitter im Band, schwach; auf Zeilen ein feines Rautenmuster mit Kontrast Standardabweichung 6,0 bei Mittel 85 = 7 Prozent (GEMESSEN, Zeile 2). Knopf: Wiederholung 7 px, Kontrast 2 Prozent (Standardabweichung 4,2 bei Mittel 209). Nicht symmetrisch messbar; visuell regelmaessig.

6 Typografie
- Gleiche Rund-Black wie 013_01. Stufen (Hoehe weiss, GEMESSEN): Titel "Trade" Grossbuchstabe 29 px, Knopf "Trade" 17 px (inkl. Oberlaenge), Name 18 px inkl. Unterlaenge (Kappenhoehe ca. 14, GESCHAETZT), Handle 15 px inkl. Unterlaenge (ca. 11). Verhaeltnis ca. 2,6 : 1,5 : 1,3 : 1. Kontur dunkel 3 bis 4 px. Zahlen: keine. Handle in Hellgrau, Name in Weiss: zwei Schriftgewichte nicht, sondern zwei Farben.

7 Ikonografie
- Avatar-Figur (Blockfigur gelb/blau/gruen, ca. 47x70 px, flach mit dunklem Umriss), Geld-Icon im Band (gruen/orange/gelb 3D-Schein). Groesse Avatar/Zeile: 70/95 = 74 Prozent der Zeilenhoehe (GEMESSEN).

8 Animation
- unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps bis Kernhandlung: 1 (Trade). Daumenzone: Knoepfe rechts, mittig vertikal verteilt, gut erreichbar rechts; X oben rechts weit. Immer sichtbar: 4 Zeilen, kein Scrollbalken sichtbar (Scroll unbekannt). Fortschritt/Mangel/Dringlichkeit: nicht gezeigt. Kaufdruck: vermieden (Tausch).
- Schwaeche: 47 px toter Fuss (8,6 Prozent der Fensterhoehe) ohne Inhalt.

10 Emotion
- Soziale Waerme und Einfachheit: gleichfoermige Liste, ein Knopf je Zeile; Mittel: wiederholter Lime-Knopf als Rhythmus, Avatar als Gesicht.

11 Prinzipien-Kandidaten
| Aussage | Messwert | Quelle |
|---|---|---|
| Listenzeile: Bild links, Text mitte, ein Knopf rechts, gleiche Hoehe | Zeile 456x95, Knopf 134x46, Teilung 103 | gemessen |
| Zeilenhoehe mindestens doppelt so hoch wie Knopf | 95 zu 46 = 2,1 | gemessen |
| Name hell, Nebentext gedaempft, beide >= 5:1 | 8,4 und 5,0 | gemessen |
| Fensterfuss nicht leer lassen oder Fenster kuerzen | 47 px tot = 8,6 Prozent | gemessen |
| Titelband 15 Prozent der Fensterhoehe, X quadratisch im Band | 15,5 Prozent, 83x83 | gemessen |

12 Schwaechen / nicht uebernehmen
- Grau-in-grau-Zeilen (45 Prozent Grau) wirken tot; Regenbogen-Band ohne Funktion; Weiss auf Lime nur durch Kontur lesbar; toter Fuss; unklare Auswahlzeile; keine Zustaende (online/offline) gezeigt.

======================================================================
## 014 / slide_01.jpg  (Roblox Simulator GUI Pack: Collage aus 5 Fenstern, 6 Fortschrittsleisten, Tabs, HUD-Icons)
======================================================================
Kopfzeile: C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\014_roblox-simulator-gui-pack\slide_01.jpg. Zeigt Fenster "Daily Rewards", "Watch For Rewards", "Playtime Rewards", "Index", "Rebirth" (alle leicht gedreht, mit rauem schwarzem Ausschneiderand), sechs Tier-Fortschrittsleisten (Silver bis Rainbow), sechs Tier-Tabs und eine Icon-Spalte links (Backpack, Index, Rebirth, Shop, Ready) plus Icon-Reihe oben. Hintergrund Violett-Cyan-Verlauf. Eignung: 7 von 10 (dunkler Koerper + Farbband je Funktion passt; Ausschneiderand und Rotation sind Praesentationsmittel).

1 Hierarchie
- Sekunde 1: farbige Titelbaender (gruen, rot, blau-violett) auf dunklem Koerper, vor allem das Rot und das Gruen. Sekunde 2: gruene Geldbuendel in Daily/Playtime/Rebirth. Sekunde 3: Leisten und Tabs (viel Kleintext).
- Konkurrierende Elemente: Collage von ca. 25 Gruppen; pro Fenster 4 bis 14 Elemente. Als einzelnes Fenster (Playtime): 12 Slots + Titel + X + Warnung + Skip-Knopf = 16.
- Groessenverhaeltnis (Playtime-Fenster, GESCHAETZT aus 3x-Zoom): Titel ca. 22 px Kappenhoehe gegen Slot-Beschriftung "Cash" 11 px (GEMESSEN 11 px hoch) = 2 zu 1; Fensterbreite ca. 300 px gegen Slotbreite ca. 45 px = 6,7 zu 1.

2 Farbe
- Dominant (GEMESSEN, ganze Vorschau): blau (Hintergrund) 32,7 Prozent, grau (Fensterkoerper) 22,6, lila 15,3, sehr dunkel 8,5, gruen 6,6, cyan 4,5, orange 3,7. Nur in den Fenstern: Koerper neutrales Dunkelgrau #323134 / #37373A (S 5-6, V 20-22). Naeherung an 60-30-10 im Fenster: ca. 60 Prozent neutrales Dunkel, ca. 25 Prozent Hintergrund (nicht Teil der UI), ca. 15 Prozent Akzent (Band, Gruen).
- Hex (GEMESSEN): Koerper #37373A (Playtime), #282828 (Index), Playtime-Band #06AF2F (S 96, V 69), Rebirth-Band #AE2A06 (13 Grad, S 96, V 68), Index-Band #6C6ACD (S 48, V 81), Daily-Koerper #333235 mit orangebraunem Tag-7-Feld #532A0B. Fortschrittsleisten-Grund Lavendel #9278CB. Tier-Leistenfarben: silber #A4A3AB, gold #C6BB14, diamant #0D8ABA, candy #A70D9F, vulcan #D85C06, rainbow #8A1B6A.
- Kontrast (GEMESSEN): weiss/Koerper #37373A 11,9 zu 1 (hoch); weiss/Lavendel 3,6 zu 1; farbige Tier-Woerter auf Lavendel nur 1,5 (silber), 1,8 (gold), 2,4 (candy/rainbow). Rote Warnung "Leaving Resets Progress" #D73E42 auf #37373A nur 2,6 zu 1 (schwach). Orange "Skip All" #D19447 auf Koerper 4,5 zu 1.
- Farbe als Information: Bandfarbe = Funktion (gruen Belohnung, rot Rebirth/Gefahr, blau Katalog, grau Daily); Tier-Farbe = Seltenheit (Normal, Gold, Diamond, Candy, Vulcan, Rainbow) in Leiste, Tab und Wort identisch. Gruen = Geld und "Claim", rot = Warnung, orange = Skip/Kaufen. Das ist eine saubere Farbsprache.

3 Form
- Eckenradius (GEMESSEN an 014_02, selbes Pack): Fenster/Band ca. 9 bis 10 px, Karten ca. 5 px, X ca. 4 px, Tabs ca. 4 px. Radius/Hoehe: Band 10/62 = 0,16.
- Konturdicke: Fenster hat keine schwarze Konturlinie, nur einen Rand 1 bis 3 px (#161716) und einen rauen Ausschneiderand 5 bis 30 px (Praesentationseffekt, Indiz). Leisten haben 2 px dunklen Rand.
- Raster: Playtime 4x3 Slots (Slots ca. 44x44, GESCHAETZT), Tier-Leisten ca. 335 breit x 32 hoch (10 zu 1), Fuellstand aller sechs Leisten 0,64 bis 0,67 (GEMESSEN, Musterdaten gleich).
- Seitenverhaeltnis Fenster ca. 1,25 (Daily) bis 1,35 (Rebirth), GESCHAETZT wegen Drehung.

4 Licht und Material
- Licht von oben. Band: Verlauf hell oben nach dunkel unten plus heller diagonaler Glanzstreifen links (GEMESSEN visuell). Koerper dunkles Metall/Kunststoff mit feinem hellen Innenrand 2 px grau (#4E4E4E). Slots: dunkle eingelassene Kacheln mit innerem Schatten. Geldbuendel: 3 Toene Gruen mit weissem Glanz. Rote X-Knoepfe: Bevel (heller Rand, dunkle Mitte).
- Material: matt-dunkles Panel mit Noppen (Lego-/Stud-Anmutung), glaenzende Akzente. Tiefe: eingelassene Slots (Innenschatten), erhabene Baender.

5 Textur
- Noppenmuster (kleine quadratische Studs) im Koerper und im Band. GEMESSEN an 014_02: Koerper Wiederholung 6 px, Kontrast Standardabweichung 5,8 bei Mittel 39 = ca. 15 Prozent; Band Wiederholung 22 px, ca. 5 Prozent. Symmetrisch: ja (regelmaessig).

6 Typografie
- Rund-Black (wie 013), weiss mit dunkler Kontur. Stufen (GEMESSEN): Titel ca. 20 px (bei 014_02), Leistentext ca. 9 px, Slotlabel "Cash" 11 px. Verhaeltnis Titel zu Leistentext 2,2 zu 1. Farbige Schlagwoerter in Tierfarbe mit dunkler Kontur, Buchstabenabstand eng. Zahlen: "18:18" Timer weiss 14 px, Waehrungsformate mit Abkuerzung "5.4T$/1Qa$" (grosse Zahlen abgekuerzt), Multiplikator "X7 Cash".

7 Ikonografie
- Dreidimensionale Flachrender (Geldbuendel, Rucksack, Buch, Korb, Geschenk) mit dunkler Kontur 2 bis 3 px und Verlauf; Detailgrad mittel; Groesse relativ zu Slot ca. 80 Prozent. Icon-Spalte: Icons in dunklen Quadraten ca. 72x75 mit Beschriftung unter dem Icon.

8 Animation
- unbekannt, Quelle fehlt (nur Standbild). Indiz: Fenster sind gedreht (Praesentation, kein Spielzustand); "Ready!" unter Geschenk-Icon deutet auf einen Zustandswechsel hin (Indiz, nicht Bewegung).

9 UX
- Taps bis Kernhandlung: Claim 1 Tap; Rebirth 1 Tap (grau) oder 1 Tap Skip (lila, kostet 900). Daumenzone: Icon-Spalte am linken Rand (Mitte links), Geld/Skip unten im Fenster.
- Immer sichtbar vs versteckt: Icon-Spalte immer; Fenster bei Bedarf. Fortschritt: Leisten (Tier), Rebirth-Leiste (Fuellstand ca. 30 Prozent, GESCHAETZT), Playtime-Timer "18:18" je Slot, "Claim!" in Gruen wenn bereit. Mangel: "Rebirth only consumes Cash" in Rot. Dringlichkeit: "Leaving Resets Progress!" in Rot. 
- Kaufdruck: erzeugt, mittel bis hoch: "Skip Rebirth 900" (lila, saturiert) neben grauem, gedaempftem "Rebirth"; "Skip All! 95" in Orange. Der kostenlose Weg ist grau (wirkt gesperrt) und der bezahlte lila: das schiebt zum Kauf. Fuer uns nicht uebernehmen.

10 Emotion
- Sammeltrieb und Fortschritt: Tier-Leisten mit Farbe, Fortschritt bei 2/3 (Zeigarnik: fast voll), Verlustangst durch rote Warnung, Neugier durch Index mit dunklen Silhouetten (siehe slide_02). Mittel: Farbcodierung, Leisten, Rot.

11 Prinzipien-Kandidaten
| Aussage | Messwert | Quelle |
|---|---|---|
| Bandfarbe codiert die Fensterfunktion (gruen Belohnung, rot Gefahr, blau Katalog) | 4 Funktionen in 4 Bandfarben, S 48-96 | gemessen |
| Dunkler Koerper neutral, Farbe nur in Band und Akzent | Koerper S 5-6, V 20-22 | gemessen |
| Tierfarbe gleich in Leiste, Tab und Wort | 6 Tiers, je 1 Farbe | gemessen |
| Zustaende "bereit" als Wort in Gruen, "wartet" als Zeit in Weiss | Claim vs 18:18 | gemessen |
| Fortschrittsleiste: Fuellung und Ziel in selber Farbe, Rest dunkel | Rest #2D2D2F, Fuell 0,64-0,67 | gemessen |
| Kleiner Text unter 10 px vermeiden | Leistentext 9 px, Slotlabel 11 px | gemessen |

12 Schwaechen / nicht uebernehmen
- Farbige Woerter auf Lavendel mit Kontrast 1,5 bis 2,4; rote Warnung 2,6 zu 1; Rotation und rauer Rand (Praesentation); viele winzige Texte; Kaufweg (Skip) farblich vor dem kostenlosen Weg; Zahlenabkuerzung "Qa$" nur fuer Eingeweihte; Hintergrund violett stoert.

======================================================================
## 014 / slide_02.jpg  (Index-Fenster, Tier-Tabs, Icon-Spalte)
======================================================================
Kopfzeile: C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\014_roblox-simulator-gui-pack\slide_02.jpg. Zeigt ein gerade stehendes Fenster "Index (5/20)" mit blau-violettem Band, rotem X, vier Sammelkarten (schwarz, magenta, tuerkis, gelb); links sechs Tier-Tabs (Normal, Gold, Diamond, Candy, Vulcan, Rainbow) und eine Icon-Spalte; unten Icon-Reihe. Eignung: 7 von 10 (dunkles Fenster mit farbigem Band ist nah an unserem dunkelblauen Fenster; Tier-Tabs und Sammelkarten uebertragbar; Lila-Ton und die 60 Prozent Leerflaeche nicht).

1 Hierarchie
- Sekunde 1: blau-violettes Band mit weissem "Index" und gelbem "(5/20)". Sekunde 2: die farbigen Sammelkarten (4 Stueck, oben) und die Tier-Tabs links. Sekunde 3: leere dunkle Flaeche (ca. 60 Prozent des Fensters).
- Konkurrierende Elemente: Fenster 7 (Titel, Zaehler, X, 4 Karten) + 6 Tabs + 5 Icons + 5 Icons unten = 23.
- Groessenverhaeltnis: Titel 20 px, Tab "Normal" 14 px, Kartenlabel 7 px: 2,9 : 2,0 : 1 (GEMESSEN). Fenster ca. 470x550 gegen Karte ca. 84x92 = 33,6 zu 1 (Flaeche).

2 Farbe
- Fenster (GEMESSEN): neutrales Dunkelgrau #2A2A2A 73,1 Prozent, #1A1A1A 12,6, Band #6B69CD / #5855AC / #4C4A99 (Verlauf, S 49-52, V 60-81) ca. 11 Prozent, Rest Akzente. Das ist nahezu 60-30-10: 73 Prozent Neutral / 12 Prozent Schwarz / 15 Prozent Farbe. Familien im Fensterblock: grau 41,8, sehr dunkel 29,8, blau 17,1, gelb 3,2, magenta 2,8, cyan 2,7 (Prozent).
- Hex (GEMESSEN): Zaehler "(5/20)" #F4EF8C (S 43-52, V 96). Karten: schwarz #2A2A2A / #4F4F4F, magenta #AE3493 bis #CC50B1, tuerkis #158D90 / #32A9AE, gelb #C8B64F / #A99733. Tabs: Normal #B0B0AF (S 0), Gold #D6C810 (S 92), Rainbow #6A4C94. X #D3292D mit Hellrand #FCCACB. Hintergrund Violett #9C4EFC bis Cyan #86CCFD.
- Kontrast (GEMESSEN): weiss/Koerper 14,3 zu 1; weiss/Band #6B69CD 4,6 zu 1 (Band-Mitte), 7,7 zu 1 am dunklen Bandrand; weiss/Normal-Tab nur 1,7 zu 1 (Kontur traegt); Kartenlabel weiss auf Magenta ca. 3 zu 1 bei 7 px Hoehe (zu klein).
- Farbe als Information: Tab- und Kartenfarbe = Seltenheitsstufe; schwarze Karte = vermutlich unentdeckt/Silhouette (Indiz: Karte 1 nahezu schwarz mit gleichem Label). Gelb = Fortschrittszahl.

3 Form
- Eckenradius (GEMESSEN am Randverlauf): Fenster/Band 9 bis 10 px, Karte 4 bis 5 px, X 4 px, Tab 4 px (Radius/Hoehe Band 0,16, Karte 0,05).
- Konturdicke: Fenster 1 bis 3 px dunkler Rand (kein schwarzer Strich), Text 3 bis 4 px. Verhaeltnis Rand zu Breite 0,6 Prozent.
- Raster: Fenster 470x550 (Seitenverhaeltnis 0,855), Band ca. 62 px = 11 Prozent der Fensterhoehe. Karten 82 bis 86 x 90 bis 92 (0,9), Kartenabstand 26 px. Tabs 121x42 (2,9 zu 1), Teilung 64 px (Abstand 22 px). Icon-Spalte ca. 72x75, Teilung ca. 90. Die Abstaende 22/26/64/90 sind kein 4er-Raster.

4 Licht und Material
- Licht von oben links (diagonale Glanzstreifen auf Band und Karten laufen von oben links nach unten rechts, GEMESSEN visuell). Band: heller 1-2 px Innenrand oben (Kantenlicht), zwei breite helle Diagonalen links. Karten: diagonale Streifen, dazu Noppen. Tabs: Verlauf hell oben/dunkel unten, Konturrand. X: Bevel. Aussenschatten: weicher dunkler Schatten unter dem Fenster nicht sichtbar (raue Silhouette stattdessen, Praesentationseffekt).
- Material: Plastik-Noppen-Platte mit Glanz (Lego-Anmutung). Tiefe: erhabene Baender, Karten mit Streifenglanz, eingelassener Koerper.

5 Textur
- Noppen (quadratische 3D-Studs): Koerper Wiederholung 6 px, Kontrast 15 Prozent (Standardabweichung 5,8 bei Mittel 39, GEMESSEN); Band Wiederholung 22 px, ca. 5 Prozent; Karte Wiederholung 36 px mit Diagonalstreifen, Kontrast hoch (Standardabweichung 11,2 bei Mittel 94 = 12 Prozent). Symmetrisch: ja (Noppen), Streifen nein (diagonal).

6 Typografie
- Rund-Black, weiss mit dunkler Kontur 3 bis 4 px. Stufen (GEMESSEN): Titel 20 px (Strichbreite 4 px), Tab 14 px, Icon-Label ca. 10 px, Kartenlabel 7 px. Zaehler "(5/20)" gelb, gleiche Hoehe wie Titel. Schatten: keiner. Buchstabenabstand eng. Zahlenformat: Bruch "5/20" in Klammern.

7 Ikonografie
- Flache 3D-Renderings mit Kontur (Rucksack, Buch, Rebirth-Pfeile, Korb, Geschenk), dunkles Quadrat als Behaelter ca. 72x75, Icon fuellt ca. 85 Prozent (GESCHAETZT). Label unter dem Icon. Detailgrad mittel bis hoch (Schnallen, Nahtlinien).

8 Animation
- unbekannt, Quelle fehlt (nur Standbild). Indiz: Glanzstreifen auf Band schraeg (koennte durchlaufen, Indiz, nicht belegt).

9 UX
- Taps bis Kernhandlung: 1 (Tab waehlen oder Karte ansehen). Daumenzone: Tabs und Icon-Spalte links (linker Daumen), Fenster mitte. X oben rechts im Fenster.
- Immer sichtbar: Icon-Spalte, Reihe unten. Versteckt: Index-Inhalt hinter Tabs. Fortschritt: Zaehler "5/20" im Titel (immer sichtbar, kein Extraweg). Mangel: Silhouette der unentdeckten Karte. Gelegenheit: leere Platzhalterflaeche (ca. 60 Prozent leer) laedt zum Fuellen ein. Dringlichkeit: keine. Kaufdruck: keiner im Index.
- Inkonsistenz: Zaehler sagt 5, gezeigt sind 4 Karten (Musterdaten).

10 Emotion
- Sammeln und Vollstaendigkeitsdrang: Zaehler im Titel plus leere Flaeche (Zeigarnik-Effekt: Unvollstaendiges motiviert). Mittel: Farbtiers, Zaehler in Gelb.

11 Prinzipien-Kandidaten
| Aussage | Messwert | Quelle |
|---|---|---|
| Neutraler Koerper (S unter 10) traegt 70 Prozent der Fensterflaeche, Farbe nur im Band | 73 Prozent #2A2A2A | gemessen |
| Sammelfortschritt als Zaehler im Titelband in Akzentfarbe | "(5/20)" gelb, gleiche Hoehe wie Titel | gemessen |
| Seltenheit als Farbfamilie ueber Tab, Karte, Wort | 6 Tiers | gemessen |
| Titelband 11 Prozent der Fensterhoehe, Radius 0,16 der Bandhoehe | 62 px, r 10 | gemessen |
| Karten mit Kontrast zwischen Etikett und Flaeche; Etikett nicht unter 10 px | Etikett 7 px (Gegenbeispiel) | gemessen |
| Noppen/Strukturmuster unter 15 Prozent Kontrast halten | 15 Prozent Koerper, 5 Prozent Band | gemessen |

12 Schwaechen / nicht uebernehmen
- Kartenlabel 7 px; 60 Prozent Leerflaeche ohne Hinweis ("noch nichts entdeckt"); weisse Schrift auf hellgrauem Tab nur durch Kontur lesbar; Violett-Hintergrund; Zaehler/Kartenanzahl unstimmig; Splatter-Rand ist Praesentation; Tabs ohne aktiven Zustand sichtbar (kein Tab als gewaehlt markiert).

======================================================================
## 015 / slide_01.jpg  (Roblox Stud GUI Packs: HUD-Szene auf blauem Grund)
======================================================================
Kopfzeile: C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\015_roblox-stud-gui-packs\slide_01.jpg. Zeigt ein HUD, kein Fenster: oben mittig drei Tabs (BUY gelb, HOME gruen, SELL blau), links Spalte mit vier Icon-Knoepfen (SHOP, CODES, INVITE, REBIRTH), unten links Geldanzeige "$ 676,767" in Lime mit Boost-Zeile, rechts ein Pack-Item mit Preiszahl und Regenbogen-Name. Einfarbig blauer Hintergrund. Eignung: 8 von 10 (HUD-Hierarchie, aktive Tab groesser, grosse Geldzahl; Farbvielfalt und Regenbogen-Schrift nicht).

1 Hierarchie
- Sekunde 1: Geldzahl unten links (Lime auf Blau, 37 px) und der gruene HOME-Tab oben (groesster Tab, ragt tiefer). Sekunde 2: das lila Pack-Icon rechts mit Glitzer. Sekunde 3: die vier linken Icon-Knoepfe, dann Boost-Zeile.
- Konkurrierende Elemente: 3 Tabs + 4 Knoepfe + Geld + Boost + Pack (Icon, Preis, Name) = 11.
- Groessenverhaeltnis (GEMESSEN): Geldziffern 37 px (Hoehe inkl. $) gegen Icon-Label 15 px = 2,5 zu 1; Boost-Zeile 18 px. HOME-Tab 199 breit gegen BUY/SELL 146 bis 147 breit = 1,36 zu 1; HOME hat Unterkante bei y 58 gegen 41 (17 px tiefer).

2 Farbe
- Dominant (GEMESSEN, Vorschau): blau 88,5 Prozent (Hintergrund #0A4BB4 38,4 / #073697 17,0 / #083CA2 12,4 / #0E59C3 11,6), weiss 3,2, sehr dunkel 2,0, gruen 1,8, gelb 0,9, cyan 0,8, lila 1,1. Das ist 90 zu 10: ein Farbfeld plus Akzente. Saettigung des Grundes 88 Prozent, V 68 Prozent.
- Hex (GEMESSEN): Geld #71F909 / #8CFA0A (S 96, V 98). Tabs: BUY #F9ED51 / #F5CE09 / #F6B40B, HOME #53F70A / #CAFA51, SELL #078FF1 / #50EBEC. Konturschwarz #05080A. Pack #D068F9. Icon-Knopfrahmen farbig (gelb-gruen-violett verlaufend bei SHOP, cyan CODES, violett INVITE, gelb-rot REBIRTH).
- Kontrast (GEMESSEN): Lime-Geld gegen Blau 7,4 zu 1; weiss gegen Blau 9,8 zu 1; Lime gegen Konturschwarz 14,6; weiss gegen Konturschwarz 20,1. Tab-Schrift weiss gegen Tab-Flaeche nur 1,4 (HOME), 1,5 (BUY), 3,4 (SELL); die Kontur (4 bis 7 px) traegt.
- Farbe als Information: Gruen = Geld und Home (aktiv), Gelb = Kaufen, Blau = Verkaufen, Lila = Premium/Pack. Die gewaehlte Tab ist ausser durch Groesse auch durch Gruen markiert.

3 Form
- Tabs: unten abgerundet (Radius ca. 12 bis 14 px, GESCHAETZT am Zoom), haengen vom oberen Rand. Icon-Knoepfe: quadratisch 82x82, Teilung ca. 90 (Abstand 8 bis 9 px, GEMESSEN), Radius ca. 6 px (GESCHAETZT), farbiger Innenrand 3 px plus schwarzer Aussenrand. Kontur Tabs ca. 4 px (GEMESSEN am Profil), Textkontur 4 bis 7 px bei Strichbreite 6 bis 7 px (Kontur etwa 1 mal Strichbreite).
- Seitenverhaeltnisse: Tab HOME 199x58 (3,4 zu 1), BUY 146x41 (3,6 zu 1). Knopf 1 zu 1.

4 Licht und Material
- Licht von oben. Tabs mit diagonalen hellen Streifen und feinen Noppen (Stud-Muster), Verlauf oben hell, unten satt. Ein Strahlenkranz (heller Lichtfleck mit Strahlen) hinter dem SHOP-Knopf und hinter dem Pack-Icon (Aufmerksamkeitseffekt; Indiz fuer Animation, nicht belegt). Icons haben dicke dunkle Kontur (3 bis 4 px) plus weissen Glanzpunkt. Aussenschatten: keiner, Trennung durch Kontur.
- Material: glatter Kunststoff mit Noppen; weicher Glow fuer Special.

5 Textur
- Diagonale Streifen und kleine Noppen auf den Tabs; Kontrast gering (ca. 10 bis 15 Prozent, GESCHAETZT). Wiederholung der Streifen ca. 12 px (GESCHAETZT). Symmetrisch: nein (diagonal).

6 Typografie
- Rund-Black in Versalien, weiss, dicke dunkle Kontur. Stufen (GEMESSEN): Geld 33 bis 37 px, Boost-Zeile 18 px, Tab-Text ca. 16 (BUY) bis 26 (HOME) px, Icon-Label 15 px. Verhaeltnis Geld zu Label 2,5 zu 1. Regenbogen-Farbverlauf im Pack-Namen (Violett, Blau, Gruen, Gelb). Zahlenformat: Dollar-Zeichen, Tausenderkomma, keine Abkuerzung: "676,767". Preis des Packs als Zahl mit Muenzensymbol (67). Schreibfehler im Produkttext ("FIRENDS") nicht uebernehmen.

7 Ikonografie
- Kraeftig umrissene Flach-Icons mit Glanzlichtern (roter Korb, Code-Tafel, gelbe Gesichtsfigur, rot-weisser Pfeil), Konturdicke ca. 4 px, Detailgrad niedrig bis mittel. Icon belegt ca. 65 Prozent der Knopfbreite, Label darunter im selben Quadrat (GESCHAETZT).

8 Animation
- unbekannt, Quelle fehlt (nur Standbild). Indizien: Lichtstrahlen/Glitzer um SHOP und Pack; HOME-Tab groesser und tiefer (vermutlich Auswahlzustand, Indiz).

9 UX
- Taps bis Kernhandlung: 1 (Tab oder Knopf). Daumenzone (GESCHAETZT, PC-Layout 16:9): linke Spalte mittig links, Geld unten links; Tabs oben mittig (weit vom Daumen). Pack rechts. Immer sichtbar: alles (HUD). Fortschritt: Geldzahl; Mangel/Dringlichkeit: nicht gezeigt; Gelegenheit: Glow um SHOP. Kaufdruck: mittel, Shop mit Strahlenkranz hervorgehoben, Pack zeigt Preis.
- Boost-Zeile unter dem Geld zeigt Sozialbonus (+10 Prozent) als Mini-Bindung.

10 Emotion
- Reichtum und Spielfreude: grosse leuchtende Geldzahl, fette Konturen, knalliges Gruen. Mittel: Lime auf Blau, Groesse der Zahl, Glitzer.

11 Prinzipien-Kandidaten
| Aussage | Messwert | Quelle |
|---|---|---|
| Die wichtigste Zahl ist 2,5 mal so hoch wie jede andere Schrift | 37 zu 15 px | gemessen |
| Aktiver Tab groesser und ragt tiefer | 199 zu 146 breit, 58 zu 41 tief | gemessen |
| Ein Hintergrund-Farbton, Akzente max 10 Prozent der Flaeche | blau 88,5 Prozent | gemessen |
| Knopfgrid gleiche Groesse, gleicher Abstand | 82x82, Abstand 8-9 | gemessen |
| Geldfarbe hebt sich 7 zu 1 vom Grund ab und hat Konturschwarz 14,6 zu 1 | 7,4 / 14,6 | gemessen |
| Genau ein Knopf bekommt Strahlenkranz | 1 von 4 (SHOP) | gemessen/gezaehlt |

12 Schwaechen / nicht uebernehmen
- Weisse Tab-Schrift auf Gelb/Gruen nur durch Kontur lesbar; Regenbogen-Text; Farbrahmen der Icons jeweils anders (ohne System); keine Warn- oder Zustandsfarbe sichtbar; Strahlenkranz kann Ablenkung sein; Rechtschreibfehler im Muster.

======================================================================
## 016 / slide_01.jpg  (Timer-Overlays: 12 Zeitstufen als Kacheln)
======================================================================
Kopfzeile: C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\016_timer-overlays\slide_01.jpg. Zeigt ein Raster 4x3 mit zwoelf quadratischen, dunklen Kacheln mit weissem Sanduhr-Icon und Zeitbeschriftung (24 Stunden bis "NOW!"), verbunden durch Pfeile, vor unscharfer Voxel-Landschaft. Eignung: 6 von 10 (die Stufenfolge ist als Muster nuetzlich; die Darstellung selbst ist statisch und ohne Farbwechsel).

1 Hierarchie
- Sekunde 1: weisse Sanduhr-Icons (12 gleiche). Sekunde 2: die Zeitworte. Sekunde 3: Pfeile. Keine Kachel hebt sich ab, auch "NOW!" nicht (gleiche Groesse, Farbe, Gewicht, GEMESSEN: Beschriftungshoehe 21 bis 22 px in allen).
- Konkurrierende Elemente: 12 Kacheln + 11 Pfeile = 23, alle gleichwertig.
- Groessenverhaeltnis: Sanduhr 74x105 px gegen Text 21 px Hoehe = 5,0 zu 1; Icon-Flaeche gegen Kachel 56 Prozent der Kachelhoehe.

2 Farbe
- Dominant (GEMESSEN, Kachelblock): sehr dunkel 72,7 Prozent der Flaeche (Kachel halbtransparent schwarz), weiss 8,4, Rest Hintergrundlandschaft (cyan 20,4, blau 12,1 im ganzen Bild). Kachel-Hex je nach Landschaft: #012028 (oben) bis #231818 (unten), S 20 bis 90 wegen Durchscheinen. Das ist KEINE absichtliche Farbstufe; gemessen: Kachel 1 bis 4 teal-dunkel, Kachel 9 bis 12 neutral dunkel nur wegen des Hintergrunds.
- Kontrast (GEMESSEN): weiss/Kachel 17,0 zu 1 (Zeile 1) und 17,2 zu 1 (Zeile 3). Sehr gut.
- Farbe als Information: keine. Der Hintergrund ist die einzige Farbe; weder Rot noch Gelb noch Gruen fuer Naehe der Frist. Schwaeche fuer Dringlichkeit.

3 Form
- Kachel quadratisch 188x188 px, Konturdicke 5 bis 6 px (GEMESSEN) = 3,0 Prozent der Kachelbreite, Eckenradius ca. 9 px (GEMESSEN am Randverlauf) = 4,8 Prozent der Kachelbreite. Abstand Kachel zu Kachel 98 px (mit Pfeil 38x15 px dazwischen), Zeilenabstand 25 px (GEMESSEN). Pfeile weiss mit dunkler Kontur, Strichstaerke ca. 6 px.
- Raster 4 Spalten x 3 Zeilen; Lesereihenfolge Z-Muster (links nach rechts, oben nach unten).

4 Licht und Material
- Kein Licht, flaches dunkles Glas; Kachel halbtransparent. Sanduhr: weisse Flaeche mit dunklem Innenraster, ohne Verlauf; Kontrast durch Konturschwarz. Tiefe entsteht nur ueber 6 px Kontur und Transparenz. Kein Innenschatten, kein Aussenschatten.

5 Textur
- Keine. Kacheln flach. (Kontrast 0 Prozent, GEMESSEN: Flaeche gleichmaessig.)

6 Typografie
- Rund-Black in Versalien, weiss, Kontur dunkel 5 bis 6 px (breiter als Strichbreite ca. 6 px). Eine einzige Groesse (21 bis 22 px Hoehe). Zahlenformat: Zahl plus Einheit ("24 HOURS", "45 MINS", "1 HOUR" mit Singular-Beachtung, "NOW!" mit Ausrufezeichen). Buchstabenabstand eng. Schatten: keiner.

7 Ikonografie
- Eine Sanduhr, weiss, dicker Umriss, 74x105 px, identisch in allen Kacheln. Sandstand identisch (weisser Flaechenanteil im Icon 27,6 bis 28,5 Prozent in allen 12, GEMESSEN): das Icon zeigt also keinen Fortschritt. Detailgrad niedrig.

8 Animation
- unbekannt, Quelle fehlt (nur Standbild). Indiz: 12 identische Kacheln, ohne Bewegungsspuren.

9 UX
- Zeitdarstellung: Text mit Einheit, abgestuft 24, 12, 6, 5, 4, 3, 2, 1 Stunden, dann 45, 30, 15 Minuten, dann Jetzt. Die Stufen verdichten sich zum Ende (12 Schritte; Abstand 12 h, 6 h, 1 h, 1 h, ... dann 15 min). Format "Zahl + Einheit", keine Sekunden, kein Doppelpunktformat. Farbwechsel: keiner (GEMESSEN: Beschriftung weiss in allen 12). Sanduhr-Fuellstand: identisch.
- Taps: 0 (reine Anzeige/Meldung). Daumenzone: nicht relevant. Dringlichkeit: nur durch Wort "NOW!" und Satzzeichen. Fortschritt: nur durch Lage im Raster. Kaufdruck: neutral (Timer ohne Preis).

10 Emotion
- Erwartung/Vorfreude (Countdown), aber ohne Steigerung. Mittel: ein bekanntes Icon (Sanduhr), Pfeile als Weg zum Ziel. Wirkung schwach, weil kein Mittel die Naehe der Frist ausdrueckt.

11 Prinzipien-Kandidaten
| Aussage | Messwert | Quelle |
|---|---|---|
| Zeitstufen verdichten sich, je naeher das Ereignis rueckt | 12 h, 6 h, 1 h, 15 min, jetzt | gemessen (gezaehlt) |
| Einheit steht immer beim Wert ("HOURS", "MINS"), Singular beachten | 1 HOUR | gemessen |
| Anzeigetext mindestens 17:1 Kontrast auf Overlay-Flaeche | 17,0 zu 1 | gemessen |
| Overlay-Kachel quadratisch, Kontur 3 Prozent der Breite, Radius 5 Prozent | 5-6 px, 9 px bei 188 px | gemessen |
| Dringlichkeit braucht mindestens einen Zusatzkanal (Farbe oder Groesse), nicht nur Text | hier 0 Kanaele (Gegenbeispiel) | gemessen |
| Icon-Fortschritt muss sich mit dem Wert aendern | Sandstand in allen 12 gleich (Gegenbeispiel) | gemessen |

12 Schwaechen / nicht uebernehmen
- Keine Farb-, Groessen- oder Fuellstandsaenderung bis zum Ende; "NOW!" nicht hervorgehoben; Sanduhr zeigt keinen Fortschritt; 12 gleiche Kacheln; Halbtransparenz laesst Kachelfarbe vom Hintergrund abhaengen; kein Sekundenformat fuer Nah-Ablauf; Pfeile ohne Funktion.

======================================================================
## Vergleichstabelle (eine Zeile je Slide)
======================================================================
| Slide | Eignung | Konturdicke relativ | Eckenradius | Textkontrast weiss/Grund (mit Kontur) | dominante Farbe (Flaeche) | Schrifthoehen-Verhaeltnis | Staerke | Hauptschwaeche |
|---|---|---|---|---|---|---|---|---|
| 013_01 Daily Rewards | 8 | Fenster 0,6 Prozent, Karte 2,8 Prozent | 0-2 px (eckig) | 1,4 bis 4,9 (20,4) | orange 20,8 Prozent, kein 60-30-10 | 2,6 zu 1 | Knopffarbe = Zustand | Locked so grell wie Aktiv |
| 013_02 Trade | 7 | Fenster 0,8, Zeile 3,2 | 0-3 px | 1,9 bis 13,1 (20,4) | grau 45 Prozent | 2,6 zu 1 | klare Listenzeile mit 1 Knopf | 47 px toter Fuss |
| 014_01 Collage | 7 | Rand 1-3 px, kein Schwarz | Band 9-10 px, Karte 5 px | 1,5 bis 11,9 | Hintergrund blau 32,7; Koerper grau 22,6 | 2,2 zu 1 | Bandfarbe = Funktion, Tier-Farben | Farbwoerter 1,5 bis 2,4; Kaufdruck |
| 014_02 Index | 7 | Rand 1-3 px = 0,6 Prozent | Band 10 px (0,16), Karte 5 px | 1,7 bis 14,3 | grau 73 Prozent, Band 11 | 2,9 zu 1 | 70 Prozent Neutral, Zaehler im Titel | Label 7 px, 60 Prozent leer |
| 015 HUD | 8 | Tab 4 px, Text 4-7 px (1 mal Strich) | Tab 12-14 px (GESCHAETZT) | 1,4 bis 9,8 (20,1) | blau 88,5 Prozent | 2,5 zu 1 | Geldzahl 2,5 mal, aktive Tab groesser | Regenbogen-Text, Tab-Schrift schwach |
| 016 Timer | 6 | Kachel 3,0 Prozent | 9 px (4,8 Prozent) | 17,0 (Kachel) | sehr dunkel 72,7 | keine Stufe (1 zu 1) | Verdichtende Zeitstufen, hoher Kontrast | kein Farbwechsel, Icon ohne Fortschritt |

Was machen diese Bilder besonders gut, was ist der gemeinsame Kniff:
Alle sechs Bilder trennen die Aufgaben der Farbe sehr streng. Ein neutraler oder ruhiger Grund (dunkles Grau bei 014, einfarbiges Blau bei 015, halbtransparentes Schwarz bei 016) traegt die Flaeche, und Farbe taucht nur dort auf, wo sie etwas sagt: Zustand (013: grau, lime, rosa), Funktion (014: gruen, rot, blau am Titelband), Seltenheit (014: sechs Tier-Farben in Leiste, Tab und Wort) oder Wichtigkeit (015: Lime-Geld, gruene aktive Tab). Der zweite gemeinsame Kniff ist die dicke dunkle Kontur um Schrift und Formen: sie macht weisse Schrift selbst auf Lime, Cyan oder Gelb lesbar (Kontrast weiss/Grund nur 1,4 bis 1,9, mit Kontur 20 zu 1) und trennt jede Form vom Hintergrund, ohne Schatten zu brauchen. Drittens sind Hierarchien einfach: eine grosse Zahl (015), ein einziger aktiver Knopf (013), ein hohes Titelband mit Zaehler (014). Die Schwaechen kehren ebenfalls wieder: viel zu kleiner Nebentext (7 bis 11 px), Farbkanal doppelt belegt (Locked so grell wie Aktiv), und der Zeitaspekt wird nur als Text gezeigt (016), obwohl Farbe, Groesse und Fuellstand zur Verfuegung stuenden. Fuer SCRAP TITAN heisst das: Ruhiger Navy-Koerper, Farbe nur als Information, Kontur als Lesbarkeitswerkzeug, aber Nebentext groesser und Dringlichkeit ueber mindestens zwei Kanaele.

======================================================================
## Eigene Vorlage (30 Fenster)
======================================================================
Quelle: C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\00_eigene-vorlagen\fensterraster.png (2000x1200, 5 Spalten x 6 Zeilen, Zelle 400x200) und zellen\01 bis 30 (PNG). Notizen aus notizen.md gelesen (als Daten behandelt). Pruefung der Notizen mit eigener Messung:

Korrektur zu den Notizen (GEMESSEN): Die Zell-PNG sind 1200x600, nicht 400x200 (3-fach hochskaliert aus dem Raster, daher weich). Fensterbreite gemessen am Titelband 38 bis 46 Prozent der Zellbreite (Titelband ca. 450 bis 530 px von 1200; nicht "ca. 50 Prozent"), kleine Dialoge (Codes, Settings, Teleport, Gift Request) 21 bis 28 Prozent. Titelbandhoehe ca. 44 px von ca. 360 px Fensterhoehe = ca. 12 Prozent (Notizen: 15 Prozent). Weisser Titel gegen Band: 2,1 bis 2,4 zu 1 im Mittel (2,8 an der dunkelsten Bandstelle, 1,7 an der hellsten) GEMESSEN, die Notiz 2,9 gilt nur fuer den dunklen Rand. Innenflaeche: Navy mit Saettigung, z. B. #0C1279 bis #0E1966 (S 85-90, V 40-50), heller als in den Notizen genannt (#101030), geht nach unten in Blaugrau #3D4F67 ueber. Titelband einheitlich Verlauf #75D6EE (oben) bis #3AA3E0 (unten), Mittel #56BBEC (S 63, V 94, Hue 201). Genauigkeit: Hex-Werte der Baender GEMESSEN (Median), alles Weitere Naehe wegen Hochskalierung. 

Konstanter Rahmen in allen 30 Zellen (nicht einzeln gemessen, aus Ansicht): oben mittig Tabs Shop (#F2D670 gelb), Home (#4CC6CA cyan), Sell (#D169B3 magenta) GEMESSEN in Zelle 04; links Icon-Raster 2x3, unten links Geld in Lime, unten mittig Hotbar mit 9 leeren Slots, rechts unten Icon-Reihe, rechts Geschenk-Items. Das Fenster ist der einzige Wechsel. Die drei Tabs entsprechen denen aus 015 (gelb/gruen/blau).

Hauptknopf: fast immer lime #97DB45 (Median ueber Zellen: #91CB4B bis #ADEB54, S ca. 68, V ca. 86). Premium/Preis: Magenta #D568B4 oder Lila #B778F8. Gesperrt/Locked: Orange-Rot #BA4939 bis #DA424D. Schliessen-X: Rot.

| Nr | Fenstertyp | Titelband HEX (gemessen, Median) | Hauptknopf (gemessen) | auffaelligstes Layout-Muster | Schwaeche |
|---|---|---|---|---|---|
| 01 | Werbe-Belohnung | #54BBEB | lime #9CDC48 ("Watch Now") | 6 Seltenheitskarten in einer Reihe, Garantie-Zeile, breiter Knopf unten | Kartentext winzig, 6 Karten plus Garantie plus Knopf: zu dicht |
| 02 | Daily Rewards | #58BCEB | lime #75CB47 (Claim je Karte) | Tageskarten horizontal, rechts abgeschnitten (7 Tage nicht komplett) | Kartenrand abgeschnitten, Scroll noetig |
| 03 | Gluecksrad | kein Band (Rad direkt auf Himmel) | drei Preisknoepfe blau/gruen/orange | Rad zentral mit 6 farbigen Feldern, Preisleiste unten | kein Fensterrahmen, Rad ohne Beschriftung der Preise |
| 04 | Upgrades | #56BCED | Preis gruen #93D548, Premium magenta #D368B2 | 3 Zeilen Icon, Text, Preisstapel gruen ueber magenta | Text klein, Preisstapel eng |
| 05 | Gratis-Belohnung | Regenbogen links, rechts #59B1EB | lime #99DB46 (Claim) | Bildkarte links, 2 Aufgaben mit Haken rechts, Claim unten | Aufgabentext winzig |
| 06 | Store Geld | #55B8EB | lime #9BE045, orange #F9C14E | zwei grosse Kaufkarten, Codes-Feld darunter, daneben zweites Fenster (Gift) | zwei Fenster gleichzeitig, volle Seite |
| 07 | Store Gamepasses | #56BAEE | lime #A6E84E, magenta #D357B2 | zwei Karten (gruen/magenta) mit Beschreibung, Geldkarten darunter | Beschreibung zu klein, Karten abgeschnitten |
| 08 | Store Forever | #55B9EB | lime #B3E363, Lila #B778F8 | Paketfolge mit Pfeilen (Item zu Item) auf Regenbogen-Grund, Packs darunter | Regenbogen unruhig, Karten abgeschnitten |
| 09 | Store Good Deal | #56B8EE | lime #ADEB54, orange #F0A748 | breite Karten uebereinander (Server-Glueck, VIP) | sehr bunt, Text auf Verlauf |
| 10 | Store Limited | #55B9EB | lime #98D642, lila #A91FEF | grosse Regenbogenkarte oben, 3 Seltenheitskarten unten (Epic, Epic, Secret) | Seltenheit steht im Text, farbig nur teilweise |
| 11 | Inventar | kein Band, Reiter links #70CBFD | keiner | Raster 9x3 Slots, Reiter links, Suchfeld oben | kein Titel, Slots winzig, Reiter ohne Text |
| 12 | Index | #55BBEC | Fortschrittsleiste lime #9BE646 | Tabs links nach Seltenheit (Normal bis Secret), Karten 4x2, Leiste unten | Tabs ohne klaren aktiven Zustand |
| 13 | Fuse | #55BBED | lime #96DC44 (Fuse, unter Fenster) | 5 Slots, 3 moegliche Ergebnisse, Knopf ausserhalb des Fensters | Knopf aussen, Text klein |
| 14 | Sprung-Pet | kein Fenster (Overlay) | kein Knopf, 2 runde Icons | abgedunkelter Vollbild-Overlay, Pet in der Mitte, Linien links und rechts | Ablauf nicht erkennbar (Standbild), Beschriftung winzig |
| 15 | Playtime Rewards | #5DBBEA | Karten gruen/orange/lila, Timer-Knopf unten | 4x2 Karten, jede mit Timer unten | Zeitwerte winzig |
| 16 | Trading | #53BEEE | lime #A1D44C (Ready), gross "READY" gruen | zwei Haelften (du / Gegenueber), Slotraster, Ready unten | Gegenseite abgedunkelt, Namen winzig |
| 17 | Leaderboard | #5EBCE9 | kein Knopf, Zeilen orange/blau/gold | Zeilen farbig nach Platz (Gold #FBC750, Blau, Orange #EC7B35), Kategorien oben | Zeile 4 abgeschnitten, Text klein |
| 18 | Season Pass | #5ABDEC | lime #96DA4E, magenta #D857BA (Premium-Reihe) | zwei Reihen (Gratis oben, Premium unten) mit Fortschrittsleiste dazwischen | 5 Spalten abgeschnitten, zu dicht |
| 19 | Teleport | #59BCE9 | lime #8DCA49 ("Teleport" je Zeile) | 5 schmale Zeilen mit Icon, Name, Knopf rechts | Ortsname winzig |
| 20 | Geschenk-Anfrage | #5BB2EB | lime #91CB4B (Accept), orange-rot (Decline) | kleiner Dialog, zwei Knoepfe nebeneinander | Namen klein, Decline fast so laut wie Accept |
| 21 | Swords | #56BDED | lime #97D449 (Locked/Owned), magenta (Preis) | 3 Zeilen Waffe, Statistik, Equip/Preis rechts, gesperrt rot "Need 1 Rebirths" | roter Text ueberlappt Rand, Statistik winzig |
| 22 | Gears | #56B9EF | lime #94D349, magenta #D467B5 | wie 21 | gleiche Schwaechen wie 21 |
| 23 | Seeds | #53BBEC | lime #89C94A (Stock), magenta | wie 21, plus "Out of stock" rot | Bestandstext winzig, rote Texte |
| 24 | Rebirth | #54BAEE | lime #9BE445 (Rebirth), lila #B060C6 (Skip) | Belohnungsreihe, Bedingungsleiste, "OR" zwischen zwei Wegen | Leiste ohne Zahl lesbar, zwei Wege fast gleich laut |
| 25 | Base Skins | #54BAEE | lime #90CD47 (Equipped), orange-rot #BA4939 (Locked) | 3 Zeilen mit Icon, Anforderung, Zustand rechts | Anforderungstext winzig |
| 26 | Offline Earnings | Regenbogen, Rest #5AB1E9 | lime #96D54A (Claim), Claim x5 regenbogen/lila | grosse Geldzahl mittig, zwei Knoepfe unten | Kein Band-Kontrast, Regenbogen-Titel schwach lesbar |
| 27 | Codes | #53BDEE | lime #97DB43 (Redeem) | kleiner Dialog: Hinweiszeile, Textfeld, Knopf | Hinweistext winzig |
| 28 | Update Log | #55BEEE | kein Knopf (Reiter cyan #55BEEE und lila) | Liste links (Bilder), Detail rechts mit Platzhaltertext | Platzhaltertext, kleine Schrift |
| 29 | Settings | #57BBEB | Schalter lime #97D949 (an), orange-rot (aus) | 4 Zeilen mit Schalter/Regler rechts | Schalterzustand nur durch Farbe |
| 30 | Admin Panel | #56BBEB | Rot #DA424D ("Shutdown") | Seitenmenue links, Detail rechts, grosse Leerflaeche | Leerflaeche, rote Gefahr-Knopf ohne Absicherung sichtbar |

Hinweis zur Genauigkeit: Hex-Werte sind Mediane aus segmentierten Blobs der 1200x600-Zellen; Blobgroessen schwanken wegen Kantenglaettung, bei Karten mit Verlauf (06, 08, 09) ist die Hauptfarbe unsicherer. Layoutangaben stammen aus der Ansicht der Zellen, nicht aus Pixelzaehlung. Fenstertypnamen sind aus Dateinamen und Titelzeilen abgeleitet.

Muster, die sich ueber die 30 Fenster wiederholen (Fliesstext):
Titelband: in 25 der 27 Fenster mit Band identischer Verlauf von #75D6EE nach #3AA3E0 (Mittel #56BBEC), ca. 12 Prozent der Fensterhoehe, links ein kleines Icon (Kalender, Herz, Schwert, Stern), rechts ein rotes X; nur 05 und 26 haben einen Regenbogen-Verlauf als Sonderstellung (Belohnungsmoment). Das einheitliche Band ist das staerkste System der Vorlage, ist aber mit Kontrast weiss/Band 2,1 bis 2,8 zu 1 der schwaechste Lesepunkt. Innenflaeche: immer dunkles Navy (#0C1279 bis #0E1966) im oberen Teil, nach unten Blaugrau; Listenzeilen darin sind dunkler als der Rahmen. Knoepfe: lime #97DB45 als Hauptknopf in ca. 22 bis 24 der 30 Zellen (GEMESSEN als Lime-Blob; nicht jeder Blob ist ein Knopf; Claim, Redeem, Teleport, Equip, Accept, Rebirth); magenta/lila als Premium/Preis-Knopf (04, 07, 21-24); rot/orange fuer Gesperrt, Ablehnen oder Gefahr (20, 21, 25, 30). Ein Kauf- oder Sonderknopf neben dem Hauptknopf kommt oft vor (04, 21, 22, 23, 24, 26): zwei Wege nebeneinander mit fast gleicher Lautstaerke. Seltenheit: Orange, Lila, Gruen, Cyan und Regenbogen als Kartenrahmen oder Namensleiste (02, 08, 10, 12, 15); die hoechste Stufe ist immer Regenbogen oder Gold, aber oft nur durch Text im Etikett belegt (Epic, Secret). Tablett (Reiter/Seitenleisten): Seltenheitsreiter links (12), Kategorienreiter oben (17), Menue links (30), Reiter gleich bunt wie die Seltenheit. Wiederkehrende Schwaeche: Text in Slots und Zeilen ca. 8 bis 12 px in der Zelle (Zellbreite 1200 px), also am Handy unlesbar; Fenster mit abgeschnittenen Karten (02, 07, 08, 10, 18); rote Warntexte ueberlappen den Fensterrand (21, 22, 23). Ausserdem teilt jedes Fenster dasselbe HUD, sodass Titelband und Knopf als einziges System die Fenster zusammenhalten.
