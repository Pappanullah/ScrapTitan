# ANALYSE TEIL 3: Referenzen 007 bis 012 (11 Bilder)

Stand: 25.12.2026. Methode: jedes Bild einzeln angesehen, Ausschnitte 2x bis 4x vergroessert, danach mit Python (PIL, numpy, scipy) gemessen.

Legende: [G] = GEMESSEN (Python, Pixelwerte), [S] = GESCHAETZT (Augenmass am Ausschnitt oder aus Messwerten abgeleitet).
Alle Pixelwerte sind Pixel im 1536x674-Bildschirmfoto, nicht Roblox-Einheiten. Der Aufnahmemassstab ist unbekannt. Verhaeltnisse (Prozent, Radius/Hoehe, Kontur relativ) sind belastbar, absolute Pixel nur innerhalb eines Bildes vergleichbar.
Kontraste nach WCAG-Formel. Bei fast allen Kits steht weisser Text mit dunkler Kontur auf Farbflaechen: das Verhaeltnis Text zu Flaeche allein ist dann niedrig, die Lesbarkeit tragen die Konturen. Das wird als eigener Befund gefuehrt.
Hue-Familien (60-30-10): Pixel der Vorschau nach Farbton in Familien gezaehlt (dunkel = V unter 25 Prozent, grau/weiss = S unter 16 Prozent, sonst nach Farbton). Das ist die gemessene Flaechenverteilung, nicht die Absicht des Designers.
Animation: bei allen Bildern nur Standbild, daher in Abschnitt 8 stets "unbekannt, Quelle fehlt (nur Standbild)" plus eventuelle Indizien.

---

## BILD 1 von 11: 007 slide_01

- Pfad: docs/ui-referenzen/007_studs-simulator-ui-kit-44/slide_01.jpg
- Zeigt: Enthuellungsfenster (Fund/Haustier-Ergebnis): drei Karten (gewoehnlich, ungewoehnlich, gewoehnlich) auf gruenem Strahlenburst, Seltenheitsplakette, Wahrscheinlichkeit, Knopf "Continue". Vorschau 97 bis 1440 (1343 x 674, unten beschnitten).
- Eignung fuer SCRAP TITAN: 5 von 10 (Aufbau und Seltenheit-als-Farbe uebertragbar, Optik hell/gruen/Noppen passt nicht zu Blech-Cartoon mit dunkelblauen Fenstern).

1 Hierarchie
- Sekunde 1: die mittlere, gruene Karte mit dem roten Herz (einzige stark gesaettigte Rotflaeche; Herz S 91 Prozent, V 100 Prozent [G]) vor dem Strahlenburst.
- Sekunde 2: die beiden grauen Nachbarkarten und die Namensschilder. Sekunde 3: Plakette mit Seltenheit, "1 in 4", dann Knopf unten.
- Konkurrierende Elemente: 3 Karten, 3 Namen, 3 Plaketten, 3 Quoten, 1 Knopf, dazu abgedunkeltes HUD links unten = 14 Bausteine, aber nur 3 Gruppen. Hierarchie entsteht durch Farbe (nur die Mitte ist bunt).
- Groessenverhaeltnis: Karte 242 x 277 px [G] gegen kleinste Schrift (Plakette, Grossbuchstabenhoehe 12 px [G]) = 23 zu 1 in der Hoehe. Herz 172 px breit [G] = 75 Prozent der Karteninnenbreite.

2 Farbe
- Dominant: Gruen (Burst und Hintergrund) 75,2 Prozent [G]; Quantisierung: #31573B 21 Prozent, #6CC571 12 Prozent, hellgrau #C1CFC2 14,5 Prozent.
- Akzente: Herz #FE1728 (Schatten #C9131E), Pfote peach #DE7870 mit pink #CA2957.
- 60-30-10 gemessen: gruen 75 / grau-weiss 11 (gewoehnliche Karten) / Rest 14 (dunkel 4,5, rot 4,1, cyan 2,2, Rest) [G]. Mittlere S 39 Prozent, V 56 Prozent [G].
- Kontrast: Weiss auf Knopfgruen #4DC01D 2,64; Weiss auf grauer Plakette #8D8F96 3,23; Weiss auf gruener Plakette #62CF62 1,98 [G]. Text hat dunkle Kontur, sonst nicht lesbar.
- Farbe als Information: Seltenheit steuert Kartenfarbe (grau #ACAEBB S 8 Prozent gegen gruen #90ED94 S 39 Prozent [G]), Plakettenfarbe UND die Tonung des ganzen Burst (gruen). Geld, Gefahr, Erfolg hier nicht dargestellt.

3 Form
- Karte: 242 x 277 px, Seitenverhaeltnis 0,87 [G]; Ecken Radius 10 px = 0,037 der Hoehe [G]; Kontur ca. 5 px = 2,1 Prozent der Breite [G].
- Plakette: 157 x 39 px (4,0 zu 1) [G], Radius 17 bis 20 px = 0,44 bis 0,51 der Hoehe, also volle Kapsel [G]; Kontur 3 px = 7,7 Prozent der Hoehe [G].
- Knopf "Continue": ca. 250 px breit, Kontur 4 px [G], Eckenradius ca. 6 px [G, aus Kantenprofil]; unten am Bildrand beschnitten.
- Raster: Kartenabstand von Kante zu Kante 95 px = 0,39 Kartenbreite [G]; Mittelpunkte 336 px auseinander [G]. Vielfache von 4/6/8: nicht belegbar, Massstab unbekannt.

4 Licht und Material
- Lichtrichtung oben links: Herz mit zwei weissen Glanzflecken oben links (448 von 32400 Pixeln fast weiss = 1,4 Prozent [G]). Strahlen und runde, halbtransparente Halos hinter jeder Karte (Leuchtkranz) [S].
- Toene pro Objekt: Herz 2 Toene Rot (#FE1728 49 Prozent, #C9131E 9 Prozent) plus Glanz [G]; Pfote 3 bis 4 Toene [G, Quantisierung].
- Innenschatten: Karten mit hellem Innenrand [S]. Aussenschatten: keiner, stattdessen Leuchten. Kantenlicht: heller Rand an der Plakette unten [S].
- Material: glaenzender Gummi/Gelee-Plastik (Icons) auf Noppenplatte (Bausteinoptik). Tiefe: schwarze Kontur plus Leuchthalo plus Strahlenburst, kaum Verlauf.

5 Textur
- Noppenraster auf den Karten: Periode 29 px horizontal [G], 8,3 Noppen pro Kartenbreite [G]; Kontrast (Standardabweichung/Mittel) 10 Prozent auf grau, 8 Prozent auf gruen [G]. Regelmaessig, symmetrisch: ja.

6 Typografie
- Charakter: schwere, runde Groteske, Weiss mit dicker schwarzer Kontur; Namen klein in Gelb/Gruen-Toenen gefuellt.
- Stufen (Hoehe Grossbuchstaben/Ziffern): Waehrung "572K" 25 px, Knopf 19 px, Plakette 12 px, Quote ca. 12 px [G]. Verhaeltnis 2,1 : 1,6 : 1 [G].
- Zahlenformat: K-Suffix mit 3 geltenden Ziffern (572K, 1.24K), Quote als "1 in 4" [G aus Bild]. Zuwachs-Hervorhebung: nein.

7 Ikonografie
- 3D-gerendert, glaenzend, kaum Kontur (duenn, dunkel). Gross: Herz 75 Prozent der Karteninnenbreite [G]. Sitzt mittig direkt auf der Karte, keine eigene Plakette.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Indiz: Strahlenburst, Halos und Mauszeiger deuten auf einen Aufblitz-Effekt bei der Enthuellung [Indiz].

9 UX
- Taps bis Kernhandlung: 1 (Continue) [aus Bild]. Knopf unten Mitte = Daumenzone [S]. Immer sichtbar: Aktion; Waehrung links unten abgedunkelt.
- Fortschritt/Mangel: keiner. Gelegenheit: Quote "1 in 4" zeigt Seltenheit offen. Dringlichkeit: keine. Kaufdruck: vermieden.

10 Emotion
- Neugier und Stolz ueber Aufblitz-Burst und die einzige bunte Karte; Spannung durch die Dreierwahl.

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Seltenheit tont die ganze Szene (Burst), nicht nur die Karte | Gruen 75 Prozent der Flaeche | gemessen |
| Eine gesaettigte Karte unter neutralen: Aufmerksamkeit ohne Groesse | Herz S 91 Prozent gegen Karten S 8 Prozent | gemessen |
| Icon fuellt ca. drei Viertel der Karteninnenbreite | 172 von 230 px = 75 Prozent | gemessen |
| Dreifach-Kodierung Seltenheit: Kartenfarbe, Plakettenfarbe, Textwort | 3 Kanaele | gemessen |
| Kontur ca. 2 Prozent der Breite bei grossen Flaechen, ca. 8 Prozent der Hoehe bei Kapseln | 2,1 / 7,7 Prozent | gemessen |

12 Schwaechen / nicht uebernehmen
- Weisser Text auf gruener Plakette Kontrast 1,98, Plakettenschrift nur 12 px. Noppenraster unruhig. Knopf am Rand beschnitten. Helle Gruen-Optik, kein Blech/Navy. Halos und Burst nehmen 75 Prozent Flaeche mit einer Farbe (unser LowVfxMode muss das abschalten koennen).

---

## BILD 2 von 11: 007 slide_02

- Pfad: docs/ui-referenzen/007_studs-simulator-ui-kit-44/slide_02.jpg
- Zeigt: Spiel-HUD: links 2x2 Icon-Kacheln, rechts 2 Spalten Kacheln, Questband oben Mitte, Hotbar mit 5 Plaetzen, Level-Balken, Waehrung unten links, Angebotskacheln rechts. Vorschau 256 bis 1279 x 81 bis 592 (1024 x 512, Seitenverhaeltnis 2 zu 1).
- Eignung: 4 von 10 (Kachel-mit-Beschriftung-Prinzip brauchbar, aber 30+ Elemente und 8 Farbfamilien sind das Gegenteil unseres Ziels).

1 Hierarchie
- Sekunde 1: die rechte Kachelspalte (viele gesaettigte Kacheln) und der Charakter. Sekunde 2: linke Kacheln und Waehrung 572K. Sekunde 3: Hotbar, Level-Balken, Questband.
- Konkurrierende Elemente: linke 4 + rechte 11 Kacheln + 3 Angebote (Starter Pack, X2 Money, X2 Luck) + 3 Menue-Kacheln oben + Questband + 5 Hotbar + Level + 3 Knoepfe + 2 Waehrungen = ca. 35 [G, gezaehlt am Bild].
- Groessenverhaeltnis: Kachel 81 px, Waehrungsziffern 25 px, Beschriftung 9 px [G, Beschriftung S] = 9 zu 1 Kachel zu Text.

2 Farbe
- Dominant: Szene (Himmel, Gras, Grau) neutral/kuehl; Hue-Familien: grau/weiss 25 Prozent, gruen 15,5, dunkel 14,3, cyan 13,3, blau 13,1 [G].
- UI-Akzente: Kacheln rot #F54768, violett #A565ED, gelb #EFAA31, rosa #F2609F, blau #3D7AD3; Angebot gelb #F3C120 (S 87), Luck violett #A65BEC; Level-Balken orange #E69424 [G].
- 60-30-10: 25 / 16 / 59 (sehr breit gestreut, 6 Familien ueber 5 Prozent) [G]. Mittlere S 43 Prozent, V 53 Prozent [G].
- Kontrast: Weiss auf roter Kachel 3,51, auf violetter 3,69 [G]; dunkler Text auf gelbem Angebot 10,85 [G]; Waehrung Gold auf Boden 4,16 [G].
- Farbe als Information: nur teilweise. Gelb = Bezahlangebot (X2 Money), Violett = Glueck (X2 Luck); Kachelfarben der Menuepunkte sonst Kategorie-Deko ohne feste Regel [S].

3 Form
- Kachel ca. 81 x 83 px (fast quadratisch), Abstand 6 px [G]; Kontur dunkel ca. 3 px = 3,7 Prozent der Breite [G]; Eckenradius ca. 8 px = 0,10 der Hoehe [S] (automatische Messung am verwaschenen Rand unzuverlaessig).
- Hotbar-Platz ca. 66 px, Waehrungs-Plus-Knopf ca. 34 px, Level-Balken 363 x 33 px (11 zu 1) [G aus Kanten, gerundet]. Raster 6-px-Abstand, Vielfache von 6: ja fuer 6/12/18 [G, begrenzt].

4 Licht und Material
- Licht oben; jede Kachel mit dunkler Kontur und leicht hellerem Oberkante-Verlauf [S]. Icons 3D-glaenzend, eine Lichtquelle oben links.
- Aussenschatten: keiner sichtbar; Beschriftung hat dicke schwarze Kontur als "Schatten". Tiefe: Kontur und Icon-Rendering, Kacheln selbst flach.
- Material: Plastik/Gummi mit Noppenspur in Kacheln und im Level-Balken.

5 Textur
- Noppen im Level-Balken: Periode ca. 13 bis 14 px, Kontrast 30 Prozent [G, schliesst Balkenrand ein, daher oberer Schaetzwert]. In Kacheln kaum sichtbar (unter 5 Prozent [S]). Regelmaessig, symmetrisch: ja.

6 Typografie
- Schwere runde Groteske, Weiss mit schwarzer Kontur; Zahlen gold mit Kontur. Stufen: Waehrung 25 px, Questtitel ca. 11 px, Level 11 px, XP-Text 10 px, Beschriftung ca. 9 px [G/S gemischt] = 2,8 : 1,2 : 1.
- Zahlen: K-Suffix (572K, 1.22K/1.64K XP), Bruch mit Schraegstrich. Zuwachs-Hervorhebung: keine.

7 Ikonografie
- 3D-gerendert, saftig, schwarze Kontur duenn; Icon fuellt ca. 75 bis 85 Prozent der Kachel, Beschriftung ueberlappt unteres Icon-Ende [S]. Sitzt direkt auf farbiger Kachel, keine eigene Plakette.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps bis Kernhandlung: 1 (Kachel antippen) [aus Bild]. Menue links und rechts am Rand = Daumenzonen im Querformat. Immer sichtbar: alles. Versteckt: nichts.
- Fortschritt: Level-Balken, Questband "0/5". Gelegenheit/Dringlichkeit: "Starter Pack", "X2"-Kacheln mit Robux-Preis. Kaufdruck: hoch (3 Bezahlkacheln dauerhaft im Blick).

10 Emotion
- Gier (Angebote, Waehrung), Neugier (Fuse, Spin, Codes), Ueberforderung als Nebenwirkung.

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Kachel plus Wortbeschriftung statt Icon allein | Beschriftung ca. 11 Prozent der Kachelhoehe | geschaetzt |
| Waehrung ist das groesste Textelement | 25 px gegen 9 bis 11 px, Faktor 2,5 | gemessen |
| Kachelabstand klein und gleich | 6 px, 7 Prozent der Kachelbreite | gemessen |
| Bezahlangebote bekommen eigene Farbe (gelb) | Gelb S 87 Prozent, einzige Kachelfarbe mit Zweck | gemessen |

12 Schwaechen / nicht uebernehmen
- 35 Elemente, 8 Hue-Familien, keine Ruheflaeche; Kachelfarben ohne Bedeutung; Beschriftung 9 px zu klein fuer Handy; dauerhafte Bezahlkacheln erzeugen Kaufdruck (Fairness-Frage).

---

## BILD 3 von 11: 008 slide_01

- Pfad: docs/ui-referenzen/008_stud-retention-rewards-suite/slide_01.jpg
- Zeigt: Taegliche Belohnungen (7-Tage-Leiter, Serie) in drei Farbvarianten (blau, dunkelviolett, Pastell) nebeneinander. Vorschau 170 bis 1366 (1197 x 674).
- Eignung: 7 von 10 (Leiter-Logik, Zustaende und Streak direkt auf unser Fenster uebertragbar; die dunkle Variante der Mitte ist farblich am naechsten an unseren dunkelblauen Fenstern).

1 Hierarchie
- Sekunde 1: Ueberschrift des Bildes (Buchstabenhoehe 38 px [G]) und drei Fenster; im Fenster die goldenen Muenzen und der Claim-Knopf. Sekunde 2: Titel "DAILY REWARDS!" (28 px [G]), Tag-3-Kachel mit gelber Kontur. Sekunde 3: Tag-7-Truhe, Serie-Text.
- Elemente pro Fenster: Titel+Icon, X, 6 Tageskacheln (je Icon + 2 Texte), Tag-7-Reihe (Icon + 3 Texte), Serie (2 Zeilen), Knopf = ca. 25 Bausteine in 4 Gruppen [G, gezaehlt].
- Groesse: Titel 28 px zu kleinster Schrift ca. 8 px = 3,5 zu 1 [G/S]; Kachel 94 x 92 px zu Knopf 131 x 48 px; Fenster 333 x 386 px belegt 15,9 Prozent der Vorschau, drei Fenster 47,8 Prozent [G].

2 Farbe
- Dominant Fenster 1: Blau 76,9 Prozent [G] (#37A5FC Flaeche, Kacheln #3A86C4, S 68 Prozent, V 76 Prozent [G]); Hintergrund Violettblau #422BA6.
- Akzente: Gold (Muenzen #E3C45A/#FFE834), Gruen Claim #50D440, Rot X #F42036, Violett Truhe/Rand, Gelb Rand Tag 3.
- 60-30-10 (Fenster 1): blau 77 / gruen 4,6 + gelb 4,6 (Akzent) / grau-dunkel-orange 14 [G]; ganzes Bild blau 82 Prozent [G].
- Kontraste: Weiss auf Kachel #3A86C4 3,90 [G]; Weiss auf Claim #50D440 1,94 [G]; Claim #50D440 gegen Fenster 1,36 (nur Farbton, kaum Helligkeit) [G]; Skin Mitte Claim #15F0C8 gegen Fenster 5,42 [G]; Skin Pastell Claim #78DCA8 gegen Fenster 1,03 (praktisch unsichtbar ohne Kontur) [G]; Flieder "Mythic Chest" auf Reihe 3,07 [G]; Titelweiss gegen Hintergrund 17,6 [G].
- Farbe als Information: Zustand ueber Helligkeit: abgeholter Tag dunkelbraun (#6D610F, V 43) gegen verfuegbar gelb (#FFE834, V 100) bei gleicher Saettigung (86 gegen 80) [G]. Tag 3 (heute) gelbe Kontur. Tag 7 violette Kontur und Fliedertitel = Spezialbelohnung. Claim gruen = Aktion. Gold = Geld, Cyan = Edelstein.

3 Form
- Fenster ca. 333 x 386 px (0,86), Kontur 3 bis 4 px innen plus dunkler Aussenring = 1,1 Prozent der Breite [G]; Eckenradius ca. 16 px = 0,04 der Hoehe [S].
- Kachel 94 x 92 px (1,02), Abstand 8 px waagrecht UND senkrecht [G] (8,5 Prozent der Kachelbreite); Kachelradius ca. 8 px = 0,09 [S]. Tag-7-Reihe ca. 297 x 74 px (4,0) [S/G].
- Claim: 131 x 48 px (2,73) [G], Radius 10 bis 14 px = 0,21 bis 0,29 der Hoehe [G], Kontur 3 px = 2,3 Prozent der Breite, dunkle Unterlippe ca. 5 px [G]. Schliessen-Knopf rot ca. 46 px, ragt halb ueber den Fensterrand [S]. Kalender-Icon ueberlappt Fenster oben links.
- Raster: ein 8-px-Abstand durchgaengig; Vielfache von 8 belegt (8 px waagrecht/senkrecht) [G].

4 Licht und Material
- Licht von oben; Fensterflaeche leichter Verlauf, Knoepfe mit dunkler Unterlippe (5 px) und hellem Oberkantenband [G aus Profil]. Kachel flach, etwas dunkler als Fenster (Leuchtdichte-Verhaeltnis 1,48 zu 1 [G]).
- Toene: Muenzen 3 bis 4 Toene (hell #E3C45A, dunkel #574927) [G]. Aussenschatten: weicher dunkler Hof unter dem Fenster (ca. 7 px) [S/G]. Kantenlicht: hellere Kontur der Tag-3-Kachel.
- Material: glatter Plastikkunststoff mit Streifen; Tiefe durch Unterlippe und Kachelvertiefung (Kachel dunkler = eingelassen).

5 Textur
- Diagonale Streifen im Fenster: Periode 34 px waagrecht [G], Kontrast ca. 8 Prozent (P10 bis P90 relativ zum Median) [G]; regelmaessig symmetrisch: ja. Kachelflaechen glatt.

6 Typografie
- Schwere runde Display-Schrift, Weiss mit dunkelblauer Kontur ca. 3 px (Titel), Beschriftung Weiss mit dunkler Kontur. Stufen (Grossbuchstaben): Bildtitel 38, Fenstertitel 28, Claim 13 (nur Fuellung), Tag-Labels ca. 9, Serie ca. 8 [G/S] = Verhaeltnis 4,75 : 3,5 : 1,6 : 1,1 : 1.
- Zahlen: "+100", "+250", "+500" mit Plus, ohne Tausendertrennung, "Day 7", "4 days to go". Zuwachs-Hervorhebung: Plus-Vorzeichen, kein Farbwechsel. Serie in Gelb abgesetzt (Akzent auf Text).

7 Ikonografie
- 3D-glaenzend mit dunkler (brauner/navy) Kontur, ca. 2 px; Muenzen ca. 45 Prozent der Kachelhoehe [S]; Truhe links in der Reihe. Sitzt direkt auf der Kachel; abgeholt = gleiches Icon, nur abgedunkelt.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps bis Kernhandlung: 1 (Claim) [aus Bild]. Claim unten rechts (Daumenzone rechts) [S]. Sichtbar immer: alle 7 Tage (Ueberblick). Fortschritt: abgeholte Tage dunkel, "Streak: 2 days", "Day 3 is ready!", "4 days to go". Gelegenheit: heutige Kachel markiert. Dringlichkeit: Serie (Verlustangst, mild). Kaufdruck: keiner.

10 Emotion
- Vorfreude und Gier ("Mythic Chest" am Ende der Leiter), Stolz (Serie, abgehakt), Ordnung (6+1-Raster).

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Zustand ueber Helligkeit, nicht ueber Farbton: abgeholt = dunkel | V 43 gegen 100 bei S 86 gegen 80 | gemessen |
| Ein Abstandswert in beiden Achsen | 8 px waagrecht und senkrecht, 8,5 Prozent Kachelbreite | gemessen |
| Heute genau eine Kontur-Farbe, sonst keine Hervorhebung | 1 von 6 Kacheln | gemessen |
| Endbelohnung bekommt eine eigene Vollbreite-Reihe mit anderer Konturfarbe | Seitenverhaeltnis 4 zu 1 | geschaetzt |
| Skin = nur Farbwerte tauschen, Raster bleibt | 3 Skins, gleiches Layout, Fenster S 78/78/42 Prozent | gemessen |

12 Schwaechen / nicht uebernehmen
- Claim-Kontrast zum Fenster 1,36 (blau) und 1,03 (Pastell): ohne Kontur nicht erkennbar. Tag-Labels ca. 9 px zu klein. Flieder-Text 3,07. Marketingtitel und Skinnamen sind Beiwerk. Streifen leicht bewegt wirkend (kein Problem, aber LowVfxMode muss Streifenfarbe nicht animieren).

---

## BILD 4 von 11: 008 slide_02

- Pfad: docs/ui-referenzen/008_stud-retention-rewards-suite/slide_02.jpg
- Zeigt: "Free Gifts" Fenster: sechs Geschenke mit Countdown (zwei bereit, vier mit Wartezeit), "Claim All", Zaehler 0/6. Vorschau 455 bis 1080 x 23 bis 651 (626 x 629 quadratisch).
- Eignung: 7 von 10 (Zeit-Leiter und Wert-ueber-Groesse sofort uebertragbar; gelb-orange Fenster passt zur orangen Kopfleiste, nicht zu Dunkelblau).

1 Hierarchie
- Sekunde 1: das warme Fenster gegen die kuehle Welt (Fenster 40,4 Prozent der Vorschau [G]); darauf die kuehlen, bunten Geschenke. Sekunde 2: gruener "Claim All". Sekunde 3: Countdown-Zahlen und Zaehler.
- Konkurrierende Elemente: Titel+Icon, X, 6 Geschenke mit 6 Labels, 2 Textzeilen, 1 Knopf = 17.
- Groesse: Geschenk oben 68 px, unten 87 px breit (Faktor 1,28 [G]); Titel 33 px zu Zaehler 10 px = 3,3 zu 1 [G]. Claim-All-Knopf 169 x 62 px.

2 Farbe
- Dominant: Fenster Verlauf oben #F9DF34 (H 52, S 79) bis unten #FF8108 (H 29, S 97) [G]. Gelb 39 Prozent, Orange 30 Prozent der Fensterflaeche [G]. Welt blaugrau #3D3E4A/#406074.
- Akzente: Geschenke blau #2C58D1, cyan #16DEED, violett #5132B4 mit Gold-/Pink-Baendern; CTA gruen #59DA42; X rot #DB2846 [G].
- 60-30-10 gemessen (ganzes Bild): blau-grau (Welt) 56 / gelb 16 / Rest 28 (orange 12,5, dunkel 4, grau 4, gruen, rot) [G]. Fenster S 78, V 83 Prozent [G].
- Kontrast: Weiss (Timer) auf Orange 1,67 [G]; Weiss auf Gruen 1,82 [G]; Gruen-Text "Claim!" auf Orange 1,51 [G]. Lesbarkeit nur durch dunkle Kontur.
- Farbe als Information: Gruen = bereit/Aktion (zweimal "Claim!"), Weiss = wartet; Geschenkfarbe kuehl gegen Warm = Komplement, Wert ueber Groesse (nicht Farbe).

3 Form
- Fenster 425 x 374 px (1,14) [G], Kontur 3 px = 0,7 Prozent [G]; Eckenradius ca. 14 px = 0,04 der Hoehe [S]. Kein Kopfband: Titel mit Geschenk-Icon sitzt ueber dem Rand (Ueberlappung).
- Claim All: 169 x 62 px (2,7), Radius 13,7 px = 0,22 der Hoehe [G], Kontur 3 px = 1,8 Prozent der Breite [G], gruene Flaeche mit dunklem Rand und helleren Oberkantenband. X-Knopf ca. 55 px, ragt ueber Fensterrand.
- Raster 3 Spalten x 2 Reihen; Spaltenabstand ca. 130 px, Reihenabstand ca. 125 px [G/S].

4 Licht und Material
- Licht von oben (Verlauf heller oben); keine Kachelhinterlegung, Geschenke frei auf dem Fenster. Aussenschatten: keiner. Kontur: dunkelbraun #2C110A, 3 px [G].
- Toene pro Geschenk: 3 bis 4 (Vorderseite hell, Seite dunkel, Band zwei Toene) [G Quantisierung #FECE25/#AE7821].
- Material: glatter Kunststoff; Tiefe durch Kontur und Verlauf, nicht durch Glanz.

5 Textur
- Diagonale Streifen im Fenster, Kontrast ca. 7 Prozent (Standardabweichung/Mittel) [G]; Periode ca. 10 bis 27 px (Autokorrelation uneindeutig) [G/S]. Regelmaessig.

6 Typografie
- Schwere runde Display-Schrift, Titel Weiss mit dicker dunkler Kontur. Stufen: Titel 33, Claim All 16, Timer 15, Hinweis 16 (mit Unterlaengen, ca. 12 Grossbuchstaben), Zaehler 10 [G]. Verhaeltnis 3,3 : 1,6 : 1,5 : 1.
- Zahlen: Zeit als MM:SS auch ueber 60 ("61:31", nicht 1:01:31) [G aus Bild]; "0/6 claimed" gruen als Fortschrittszeile.

7 Ikonografie
- 3D-glaenzend, dunkle Kontur ca. 2 bis 3 px. Das Titel-Icon (Geschenk) ragt aus dem Fenster. Groesse kodiert Wert: unten 28 Prozent groesser als oben [G].

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps: 1 (Claim All) oder 1 je Geschenk. Knopf unten rechts. Fortschritt: "0/6 claimed". Dringlichkeit: Countdown je Geschenk. Gelegenheit: zwei Geschenke zeigen "Claim!". Erklaerung: "Bigger gifts = better loot!". Kaufdruck: keiner.

10 Emotion
- Gier (groessere Geschenke = mehr), Spannung (Countdowns), Neugier (Inhalt unbekannt).

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Wert ueber Groesse kodieren, nicht ueber Zahlen | Faktor 1,28 Breite | gemessen |
| Warmes Fenster, kuehle Inhalte: Komplementkontrast statt Helligkeitskontrast | Fenster H 29 bis 52, Inhalt H 183 bis 256 | gemessen |
| Eine Gruen-Aktion pro Fenster, alles andere Weiss | 1 Knopf, Claim-Labels | gemessen |
| Zaehler "x/6" plus Erklaerzeile statt versteckter Regel | 2 Textzeilen | gemessen |
| Timer-Format nie verlaengern (MM:SS) | 61:31 | gemessen |

12 Schwaechen / nicht uebernehmen
- Weiss auf Orange 1,67 ohne Kontur nicht lesbar. Gruen-Text auf Orange 1,51. "61:31" statt Stunden verwirrt. Kein Kopfband, daher Titel schwebend. Gelb-Orange-Verlauf mit Streifen ist laut (S 97 Prozent).

---

## BILD 5 von 11: 009 slide_01

- Pfad: docs/ui-referenzen/009_bright-simulator-ui-kit/slide_01.jpg
- Zeigt: Shop-Fenster: gelber Rahmen, dunkle Wanne, Titelplakette oben Mitte, fuenf Reiter plus Angebotszeit, grosse Startpaket-Karte links, sechs Edelstein-/Truhenkarten mit gruenen Kaufknoepfen. Vorschau 170 bis 1366 (1197 x 674).
- Eignung: 8 von 10 (Aufbau: farbiger Rahmen, dunkle Wanne, Reiter, Hero-Karte, Wertstaffel fast 1 zu 1 fuer unseren Shop; Plastikglanz und Gruenknopf muessen in Blech-Optik uebersetzt werden).

1 Hierarchie
- Sekunde 1: Startpaket-Karte (violett, 315 x 376 px = 118.000 px2 gegen normale Karte 200 x 182 = 36.400 px2, Faktor 3,2 [G]) mit dickem gruenem 199-Preis. Sekunde 2: die sechs Karten, aufsteigend in Farbe. Sekunde 3: Reiter und Zaehler.
- Konkurrierende Elemente: Titel, X, Waehrung, 6 Reiter, Hero-Karte (Titel, 3 Icons, 3 Punkte, Timer, Preis, Rabattmarke), 6 Karten (Icon, Betrag, Name, Preis) + 2 Marken = ca. 45 Bausteine in 6 Gruppen.
- Groesse: Kartenhoehe 182 px zu kleinster Schrift (Marke "POPULAR" ca. 7 px) = 26 zu 1 [S]; Titel 19 px zu "Ends in" 11 px = 1,7 zu 1 [G].

2 Farbe
- Dominant: dunkle Wanne ca. 24 Prozent (V unter 25) [G]; sonst Mehrfarbigkeit: violett 17, gruen 10, cyan 9, gelb 9, blau 9 Prozent im Fenster [G].
- Rahmen gelb #EDC643 (H 46); Reiter aktiv rosa #EF3AA3 (H 325, S 76), inaktiv #433D49 [G]; Kaufknopf gruen #B1ED40 oben bis #72D757 unten (H 81 bis 107, S 60 bis 73) [G].
- 60-30-10 gemessen (Fenster): dunkel/neutral 24 / violett 17 / Rest 59 breit [G]. Mittlere S 54 Prozent, V 67 Prozent [G].
- Kontrast: Weiss auf Kaufgruen 2,02, auf Kartenblau 1,70, auf Violett 2,94, auf Gelb 1,65, auf aktivem Reiter 3,62; Grau-Text auf inaktivem Reiter 3,52 [G]. Lesbarkeit durch ca. 2 px dunkle Kontur (13 bis 15 Prozent der Schrifthoehe) [G/S].
- Farbe als Information: Kartenfarbe wandert mit dem Preis: Blau (49, 99, 199), Violett (399), Pink (799), Regenbogen (1,599 "BEST") [G]. Kaufknopf immer gleiches Gruen. Gelber Punkt-Text = selten ("Legendary"), Cyan-Text = Edelsteine.

3 Form
- Fenster 1009 x 521 px (1,94) [G]; Rahmenband oben 42 px = 8 Prozent der Hoehe, seitlich 11 px, Rahmen 8 px orange plus 2 dunkle Linien [G]. Wanne 988 x 465 px.
- Karte 200 x 182 px (1,10), Kontur 3 px = 1,5 Prozent der Breite, unten dunkle Lippe 6 bis 7 px [G]; Eckenradius innen 7 px (aussen ca. 9) = 0,04 bis 0,05 der Hoehe [G]. Hero-Karte 315 x 376 (0,84).
- Kaufknopf 190 x 40 px (4,75), Kontur 2 px = 1,1 Prozent, Lippe 4 bis 5 px [G]; Radius ca. 6 px = 0,15 der Hoehe [S]. Reiter 150 x 40 px (3,75).
- Raster: Abstand Karte zu Karte 14 px waagrecht und senkrecht, Wanne zu Karte 15 px [G]: ein Abstandswert (14 bis 15 px). Vielfache von 4/6/8: Massstab unbekannt, aber Einheitlichkeit gemessen.

4 Licht und Material
- Licht oben links; Karten mit hellem Oberkantenband (#D1F2FF, 2 px) und dunklem Unterrand, Verlauf von hell oben nach satt unten [G aus Profil]. Diagonale weisse Glanzstreifen (durchscheinend) quer ueber die Karten von rechts oben nach links unten [S].
- Toene pro Objekt: Edelstein 4 bis 5 (Cyan, Blau, Weiss-Facette, Dunkelblau) [G]. Aussenschatten: dunkle Lippe unten statt weichem Schatten. Kantenlicht: ja (Oberkantenband).
- Material: glaenzender Plastikstein mit Glasglanz; Wanne dunkles Gummi/Kunststoff; Titelplakette Metall/Stein (grau #47464E mit Noppen) [S]. Tiefe: Wanne eingelassen, Karten erhaben (Lippe).

5 Textur
- Noppen im gelben Rahmen: Periode 13,5 px [G]; Kontrast nur ca. 3 Prozent [G] (sehr subtil). Auf den Karten Muster Periode 14 bis 16 px [G], Kontrast schwer vom Inhalt zu trennen, ueber 10 Prozent [S]. Regelmaessig symmetrisch: ja.

6 Typografie
- Schwere runde Groteske, durchgehend Weiss mit dunkler Kontur ca. 2 px; Akzentzeilen farbig gefuellt (Gelb, Cyan).
- Stufen (Hoehe): Titel 19, Hero-Titel 19, Hero-Preis 18, Betrag +500 ca. 20, Kartenname 13, Preis 14, Punkte 13, Timer 11, Marken 7 bis 10 [G/S]. Obere zu untere Stufe 19 : 7 = 2,7.
- Zahlenformat: Tausendertrennung per Komma ("1,599", "5,000"), K-Suffix mit 1 bis 2 Stellen ("+1.2K", "+7.5K", "+40K"), "+" bei Betraegen, Zeit HH:MM:SS. Zuwachs: Betrag gross mit Plus und Kontur, ueberlappt das Icon.

7 Ikonografie
- 3D-glaenzend, dunkelblaue Kontur ca. 2 bis 3 px; Anzahl der Steine waechst mit Wert (1, 2, 3 Steine) [G, gezaehlt]. Icon ca. 50 Prozent der Kartenbreite, Betrag und Name ueberlappen das Icon [S]. Preis-Knopf hat Robux-Sechseck.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Indiz: Glanzstreifen ueber den Karten (Hinweis auf Schimmer-Effekt moeglich) [Indiz].

9 UX
- Taps bis Kauf: 1 (Kaufknopf der Karte) nach Oeffnen des Shops [aus Bild]. Kaufknoepfe am Kartenunterrand (untere Haelfte), X oben rechts weit oben. Immer sichtbar: Reiter, Preise. Fortschritt/Mangel: keine. Dringlichkeit: "New offers in 40:58", "Ends in 06:40:58", "-60%", "POPULAR", "BEST". Kaufdruck: hoch (Rabatt, Knappheit, Preisanker, Bestwert-Marke).

10 Emotion
- Gier (Staffel bis +40K), Neugier (Truhe/Vault), Spannung (Countdown), Ordnung (Raster 3 x 2).

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Hero-Angebot belegt ca. das Dreifache einer Normalkarte | 118.000 zu 36.400 px2 = 3,2 | gemessen |
| Eine CTA-Farbe fuer alle Kaeufe, Kartenfarbe wandert mit dem Wert | CTA H 81 bis 107, 7 von 7 Knoepfen | gemessen |
| Ein Abstandswert fuer Raster und Wanne | 14, 14, 15 px | gemessen |
| Erhabene Karte: 3 px Kontur plus 6 bis 7 px Lippe; Knopf 2 px plus 4 bis 5 px | Lippe = 2 bis 2,5 mal Kontur | gemessen |
| Wertstaffel sichtbar machen: Anzahl Icons waechst mit Preis | 1, 2, 3 Steine | gemessen |
| Text immer Weiss mit Kontur, nie auf Kontrast der Flaeche allein verlassen | Kontur ca. 2 px = 13 bis 15 Prozent der Schrifthoehe | gemessen/geschaetzt |

12 Schwaechen / nicht uebernehmen
- Kontraste Weiss auf Flaeche 1,65 bis 2,9 (nur Kontur rettet). Sechs Farbfamilien plus Regenbogenkarte laut; Betrag ueberlappt Icon. Kleinste Marken 7 px. Drei Dringlichkeitssignale gleichzeitig (Fairness: fuer junge Spieler nicht uebernehmen). Glanzstreifen verringern Text-Ruhe. Titelplakette grau wirkt tot gegen den Rahmen.

---

## BILD 6 von 11: 009 slide_02

- Pfad: docs/ui-referenzen/009_bright-simulator-ui-kit/slide_02.jpg
- Zeigt: Upgrade-Fenster: limettengruener Rahmen, Titelplakette, 3 x 2 Karten mit Icon, Name, Zeile, Stufenleiste, Vorschau "0 > 2", orangem Preisknopf. Vorschau 170 bis 1366 (1197 x 674).
- Eignung: 8 von 10 (Karte mit Stufenleiste und Vorher/Nachher-Wert ist genau das Muster fuer unsere Verbesserungen).

1 Hierarchie
- Sekunde 1: sechs bunte Karten mit grossen Icons (gleichrangig, kein Held). Sekunde 2: orange Preisknoepfe (starke Warm-Zeile unter jeder Karte). Sekunde 3: Name und Stufenleiste.
- Konkurrierende Elemente: je Karte 5 (Icon, Name, Zeile, Leiste, Preis) = 30 + Titel, X, Waehrung = 33.
- Groesse: Karte 292 x 204 px; Titel 24 px (mit Unterlaenge) zu kleinster Zeile 10 px = 2,4 zu 1 [G].

2 Farbe
- Dominant: Fenster dunkel 22,6 Prozent, gruen 18,8, orange 13,8, blau 8,9, rot 8,4, gelb 7,8 [G]. Rahmen Limette #C7FA53 (H 78, S 67).
- Kartenfarben: blau #5BDCFC (H 194), rot #E8819C (H 352), gruen #BDEC5D (H 80), hellblau #8ADBF4, gelb #F9D55C (H 46), violett #D172F1 (H 285) [G, Flaechenmittel]. Preisknopf orange #F0BA3C bis #F9961E (H 33 bis 42) auf allen sechs [G].
- 60-30-10 (Fenster): dunkel 23 / gruen 19 / Rest 58 breit gestreut [G]. S 57, V 66 Prozent [G].
- Kontrast: Weiss auf Kartenblau 1,60, auf Rot 2,61; Weiss auf Orange-Knopf 1,78; Untertitel auf Blau 1,53 [G]. Dunkle Kontur traegt alles.
- Farbe als Information: Kartenfarbe = Kategorie (kein Rang). Waehrung: Muenze gegen Edelstein im Preisknopf (Pet Slots kosten Edelsteine: blauer Stein statt Muenze) [G]. Vorschau-Wert gruen (Zuwachs).

3 Form
- Fenster 953 x 513 px (1,86) [G]. Karte 292 x 204 px (1,43), Abstand 14 bis 15 px [G], Radius innen 7 px = 0,03 bis 0,04 der Hoehe [G], Kontur 3 px = 1,0 Prozent [G].
- Preisknopf 271 x 46 px (5,9), Kontur 2 px = 0,7 Prozent, Lippe 5 px [G]. Stufenleiste ca. 270 x 36 px, 10 runde Segmente [G aus Bild], "Lv 0/5" bei 5-Stufen-Upgrade mit 5 Segmenten (Leiste passt sich an).
- Raster 3 x 2, Abstand 14 px: ein Wert wie im Shop [G].

4 Licht und Material
- Licht oben links; Verlauf in der Karte hell zu satt, diagonaler Glanzstreifen, oberes Randband hell (#CEF4FF, 2 px) [G]. Stufenleiste eingelassen dunkel (#191C25) [G].
- Toene pro Icon 4 bis 5 [S]. Aussenschatten: Unterlippe. Material: Plastikbausteine, Glanzstreifen = Glas.

5 Textur
- Noppen im Limetten-Rahmen: Periode 13,5 px (Autokorrelation 13/27/41) [G], Kontrast ca. 6 Prozent (161 gegen 186 Helligkeit) [G]. Karten zeigen Noppenmuster schwach. Regelmaessig.

6 Typografie
- Wie 009 slide_01: weisse schwere runde Schrift mit dunkler Kontur. Stufen: Titel 24, Name ca. 16, Preis 16, "Lv" 12, Vorschau 10, Untertitel ca. 9 bis 11 [G/S] = 2,4 : 1,6 : 1,6 : 1,2 : 1.
- Zahlen: "Lv 0/10", Vorschau "0 > 2" und "0% > 2%" in Gruen: Vorher/Nachher-Schreibweise; Preise ohne Trennung bei dreistellig.

7 Ikonografie
- 3D-glaenzend, dunkle Kontur 2 bis 3 px. Icon ca. 80 px = 27 Prozent der Kartenbreite, links, Text rechts daneben [S]. Waehrungs-Icon im Knopf (Muenze/Edelstein) 28 px.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps: 1 (Preisknopf). Preisknopf unten in jeder Karte. Fortschritt: Segmentleiste mit Zahl. Vorschau des naechsten Werts ("0 > 2"). Kein Zeitdruck, kein Kaufdruck ausser Waehrung.

10 Emotion
- Ordnung (Raster), Gier (Wert wird besser, Segmente zum Fuellen), Stolz (gefuellte Leiste).

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Fortschritt immer als Segmente plus Zahl | 10 Segmente + "Lv 0/10" | gemessen |
| Vorher/Nachher-Wert zeigen, nicht nur Stufe | "0 > 2", Gruen | gemessen |
| Eine Preisfarbe fuer alle Upgrades, Waehrung am Icon erkennbar | 6 von 6 orange | gemessen |
| Karte passt Segmentzahl an (5 statt 10) | "Lv 0/5" | gemessen |
| Gleicher Rasterabstand wie im Shop | 14 bis 15 px | gemessen |

12 Schwaechen / nicht uebernehmen
- Sechs Kartenfarben ohne Bedeutung. Weiss auf Blau 1,6; Untertitel 1,53. Kleinschrift ca. 9 px. Waehrung nur am Icon (bei Edelsteinen nur ein blauer Stein): fuer Farbenblinde nicht robust.

---

## BILD 7 von 11: 010 slide_01

- Pfad: docs/ui-referenzen/010_essential-ui-pack/slide_01.jpg
- Zeigt: Minimal-HUD: linke Spalte Shop, Rebirth, Index (gross) plus Spin, Invite (klein), Waehrungszahlen unten links (orange und gruen), Weltschild rechts. Vorschau 217 bis 1319 (1103 x 674).
- Eignung: 8 von 10 (Plattenprinzip mit durchscheinender dunkler Platte, grosse Beschriftung und gestapelte Waehrungen sehr nah an unserem Ziel; nur die Anzahl Tasten muss zu unseren Bedarfen passen).

1 Hierarchie
- Sekunde 1: roter Korb (Shop) und bunter Spin-Rad-Kreis (die einzigen sehr gesaettigten Icons) plus gruene Waehrungszahl. Sekunde 2: restliche Icons. Sekunde 3: Beschriftungen und Weltschild.
- Konkurrierende Elemente: 5 Tasten, 2 Zahlen, 1 Weltschild = 8 [G, gezaehlt]. Wenig.
- Groesse: grosse Platte 83 x 83 px gegen kleine 70 x 70 px = 1,19 [G]; gruene Zahl 31 px gegen Beschriftung 13 px = 2,4 zu 1 [G]; Platte zu Beschriftung 6,4 zu 1.

2 Farbe
- Dominant: Szene kuehl (Himmel/Boden): blau 54 Prozent, cyan 34 Prozent [G]; Platten dunkelblaugrau.
- Akzente: Korb #B01345 (H 341, S 89), Regenbogen, Orange-/Gruenzahl.
- 60-30-10: blau 54 / cyan 34 / Rest 12 (UI praktisch im Rest-Bereich, ca. 4 Prozent Flaeche) [G].
- Kontrast: Weiss auf Platte #5C716A 5,22 [G]; Weiss auf Himmel 1,70 [G]; Gruene Zahl auf Boden 1,09, Orange auf Boden 1,63 [G] (nur Kontur und Verlauf).
- Farbe als Information: Gruen = Geld (Hauptwaehrung), Orange = zweite Waehrung (gleicher Zahlenstil, nur Farbe); Gelb-Orange-Verlauf mit brauner Kontur, Gruen-Verlauf mit dunkelgruener Kontur [S, aus Ausschnitt]. Auswahlzustand: Shop-Platte mit farbigem Haarlinienrand (Regenbogenkante).

3 Form
- Platte 83 x 83 px quadratisch, Kontur 3 px = 3,6 Prozent [G]; Eckenradius ca. 6 px = 0,07 [S] (Kantenmessung durch Lichter im Icon gestoert). Abstand senkrecht 6 bis 8 px, Spaltenabstand 10 px [G].
- Icon fuellt ca. 80 bis 90 Prozent der Platte, Beschriftung ueberlappt Icon-Unterkante, Beschriftungshoehe 13 px = 16 Prozent der Plattenbreite [G]. Raster 2 Spalten; kleine Tasten rechts versetzt.

4 Licht und Material
- Platten: durchscheinend dunkel (V 31 bis 44 Prozent gegen Szene V 55 bis 88 Prozent [G]), geschaetzte Deckkraft ca. 50 Prozent [S]. Icons: 3D, Licht oben links, 4 bis 5 Toene (Korb #B01345/#B23963/#5A0B34) [G].
- Aussenschatten: keiner. Kantenlicht: nur beim gewaehlten Knopf. Tiefe: Kontrast Plattendunkel zu Icon. Material: mattes dunkles Glas.

5 Textur
- Keine auf den Platten (glatt). Szene hat Kachelboden (gross, Weltgeometrie).

6 Typografie
- Schwere runde Groteske, Weiss mit dicker schwarzer Kontur ca. 2 px; Waehrungszahlen mit Farbverlauf und gefaerbter Kontur.
- Stufen (Hoehe inkl. $): Gruen-Zahl 31, Orange-Zahl 22, Beschriftung 13 bis 14, Weltschild 13 bis 14 [G]; Verhaeltnis 2,4 : 1,7 : 1.
- Zahlen: "$1.24K": Dollarzeichen vorne, 2 Dezimalstellen, K-Suffix, keine Tausendertrennung [G aus Bild]. Tastenhinweis in der Beschriftung: "Spin (X)".

7 Ikonografie
- 3D-glaenzend, dunkelblaue Kontur ca. 3 px, Icon 80 bis 90 Prozent der Platte, Beschriftung auf Icon-Unterkante. Sitz: direkt auf Platte, ohne Eigenplakette.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Indiz: Regenbogen-Kante an der Shop-Platte deutet auf animierten Hover-/Fokus-Rahmen [Indiz].

9 UX
- Taps bis Kernhandlung: 1 pro Taste. Linke Spalte (bei Handy Daumenzone links); ohne Abzeichen, ohne Fortschritt, ohne Dringlichkeit. Immer sichtbar. Kaufdruck: keiner.

10 Emotion
- Ordnung und Ruhe; leichte Gier durch die grosse gruene Geldzahl; Neugier (Spin-Rad).

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Plattenfuellung durchscheinend, nicht deckend | Platte V 31 bis 44 gegen Szene 55 bis 88 | gemessen |
| Hauptkacheln 1,2 mal Nebenkacheln | 83 zu 70 px = 1,19 | gemessen |
| Beschriftung 16 Prozent der Plattenbreite, ueberlappt das Icon | 13 px auf 83 px | gemessen |
| Geld ist die groesste Schrift im HUD | 31 px gegen 13 px | gemessen |
| Konturfarbe der Grossziffern folgt dem Farbton der Fuellung | orange/braun, gruen/dunkelgruen | geschaetzt |
| Max. 8 HUD-Bausteine im Ruhezustand | 8 gezaehlt | gemessen |

12 Schwaechen / nicht uebernehmen
- Gruene Zahl auf Boden Kontrast 1,09: auf hellem Untergrund waere sie unlesbar ohne Kontur. Zwei Waehrungen nur durch Farbe getrennt. Beschriftung 13 px gerade ausreichend (unser Minimum 14). Weltschild "Price Random" unklar. Kein Zustand fuer Gesperrt oder Neu.

---

## BILD 8 von 11: 011 slide_01

- Pfad: docs/ui-referenzen/011_roblox-loading-screen-gui/slide_01.jpg
- Zeigt: Ladebildschirm: abgedunkeltes Fantasie-Gemaelde, graues Logo mit Schriftzug, "Preparing world", Prozentzahl, weisser Balken mit Rautenenden, "SKIP". Vorschau 111 bis 1425 x 0 bis 596 (1316 x 597).
- Eignung: 6 von 10 (Aufbau: Scrim plus ein weisses Element; Stil Fantasy-Gemaelde und graues Logo passen nicht).

1 Hierarchie
- Sekunde 1: Logo (128 x 128 px) und Schriftzug in der Mitte. Sekunde 2: weisser Ladebalken (einziges weisses Flaechenelement). Sekunde 3: "SKIP" unten rechts, Prozentzahl.
- Konkurrierende Elemente: Logo, Schriftzug, Untertitel, Hinweiszeile, Prozent, Balken, Skip = 7 in 3 Gruppen.
- Groesse: Logo 128 px zu Prozentzahl 9 px = 14 zu 1 [G]; Balken 369 x 10 px.

2 Farbe
- Dominant: Dunkel 49,4 Prozent, Blau 36,5 Prozent, Grau/Weiss 12,0 Prozent [G]; Quantisierung #415267, #212B36, #060709; mittlere Helligkeit 38 von 255, V 26 Prozent [G].
- Akzent: Weiss (Balken, Text) unter 1 Prozent der Flaeche (Balken ca. 4.070 px2 von 786.000 = 0,5 Prozent) [G]; Logo grau #7E8389.
- 60-30-10 gemessen: 49 / 37 / 14 (Weiss-UI darin unter 1 Prozent) [G].
- Kontrast: Titelweiss gegen Szene 18,5; Balkenfuellung gegen Spur 14,9; Skip 12,5; Logo-Schriftzug grau gegen Szene 3,8 bis 4,5 [G].
- Farbe als Information: Weiss = Fortschritt, dunkle Spur = Rest. Sonst keine.

3 Form
- Balken 369 x 10 px (37 zu 1), 28 Prozent der Vorschaubreite, 1,7 Prozent der Hoehe [G]; Enden flach (Radius ca. 2 px, S) mit weissen Rauten (ca. 12 px) beidseitig im Abstand 195 px von der Mitte [G]. Keine Fensterform, kein Kopfband.
- Skip mit Unterstrich 2 px; Raster nur Mittelachse.

4 Licht und Material
- Keine UI-Materialien: flaches Vektorweiss. Szene: gemaltes Licht von oben, Vignette: Mitte Helligkeit 63 gegen Rand 51 (plus 23 Prozent) [G]. Tiefe nur durch die Szene.

5 Textur
- UI: keine. Hintergrund: Gemaelde mit Feindetail.

6 Typografie
- Geometrische Groteske (Montserrat-aehnlich), halbfett/fett, Grossbuchstaben fuer Skip/Play und Wortmarke, Weiss ohne Kontur, grosser Buchstabenabstand bei der Wortmarke.
- Stufen: Wortmarke 24, Hinweis "Preparing world" 16, Skip 11, Prozent 9, "By ..." 7 [G, teilweise mit Schwellenverlust]. Verhaeltnis 2,7 : 1,8 : 1,2 : 1.
- Zahlenformat: "57.77%" mit 2 Dezimalstellen (falsche Genauigkeit), Fuellung entspricht 56,9 Prozent [G].

7 Ikonografie
- Nur Logo (flaches Monogramm) und Rauten. Keine UI-Icons.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Indiz: Balkenfuellung mit Prozentzahl 57,77 Prozent = laufender Ladevorgang [Indiz].

9 UX
- Taps bis Spielstart: 0 (automatisch), Skip 1 Tap. Balken unten Mitte = Daumenzone. Skip immer sichtbar (respektiert Geduld). Fortschritt: Balken plus Prozentzahl. Keine Tipps, keine Dringlichkeit, kein Kaufdruck.

10 Emotion
- Staunen und Neugier durch die Welt; Ruhe; Markenstolz des Studios.

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Szene wird zu einem dunklen Scrim, damit ein einziges weisses Element reicht | mittlere Helligkeit 38 von 255; Kontrast 12 bis 18 | gemessen |
| Balken ist duenn und schmal | 10 px hoch, 28 Prozent Breite | gemessen |
| Balken und spaeterer Knopf teilen sich denselben Platz | Balken y 586 bis 596, PLAY y 575 bis 592 | gemessen |
| Immer ein Ueberspringen | Skip sichtbar | gemessen |
| UI bleibt unter 1 Prozent der Flaeche | 0,5 Prozent | gemessen |

12 Schwaechen / nicht uebernehmen
- Zwei Dezimalstellen bei Prozent. Skip 11 px, Prozentzahl 9 px (unter unserem Minimum 14). Logo grau auf Gemaelde Kontrast 3,8. Kein Tipp-Text. Kein Fortschrittsgefuehl ausser Balken (kein Meilenstein, keine Beute).

---

## BILD 9 von 11: 011 slide_02

- Pfad: docs/ui-referenzen/011_roblox-loading-screen-gui/slide_02.jpg
- Zeigt: gleicher Ladebildschirm im Fertig-Zustand: Balken ist durch "PLAY" mit Unterstrich ersetzt. Vorschau 111 bis 1425 x 0 bis 476 (1316 x 477).
- Eignung: 6 von 10 (Zustandswechsel Balken zu Knopf sauber, Optik nicht passend).

1 Hierarchie
- Sekunde 1: Logo und Schriftzug. Sekunde 2: "PLAY" (einziges weisses Element, Grossbuchstabenhoehe 18 px, 69 px breit) [G]. Sekunde 3: Roblox-Menue links oben. Elemente: 3 Gruppen. Groesse Logo 128 px zu PLAY 18 px = 7 zu 1.

2 Farbe
- Blau 45,5 Prozent, dunkel 37,7 Prozent, grau/weiss 14,5 Prozent [G]; mittlere Helligkeit 62 von 255 (im sichtbaren Ausschnitt heller als slide_01 wegen anderem Ausschnitt) [G]. Akzent: Weiss unter 1 Prozent. Kontrast PLAY gegen Szene ca. 12 bis 18 [G aus slide_01-Messung, gleiche Szene].
- 60-30-10: 46 / 38 / 17 [G]. Farbe als Information: keine.

3 Form
- PLAY ohne Flaeche, nur Text plus Unterstrich 2 bis 3 px (y 603 bis 605) [G]; Unterstrichbreite ca. 90 px. Kein Knopfrahmen, kein Radius.

4 Licht und Material
- Wie slide_01: flach, keine Materialien.

5 Textur
- Keine UI-Textur.

6 Typografie
- Geometrische fette Groteske, Weiss, Grossbuchstaben, Unterstrich. Stufen: PLAY 18, Wortmarke 24 = 1,3 zu 1.

7 Ikonografie
- Nur Logo.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps: 1 (PLAY). Mitte unten = Daumenzone. Zustand klar: kein Balken mehr, nur noch ein Wort. Kein Kaufdruck.

10 Emotion
- Vorfreude, Ruhe, Bereitschaft; keine Spannung durch Reizueberflutung.

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Fertig-Zustand = ein einziges Wort, gleicher Ort wie der Balken | y 575 bis 592 gegen Balken y 586 bis 596 | gemessen |
| Unterstrich statt Knopfrahmen reicht als Klickhinweis | 2 bis 3 px Unterstrich | gemessen |
| Ein weisses Element pro Zustand | 1 Element, unter 1 Prozent Flaeche | gemessen |

12 Schwaechen / nicht uebernehmen
- Kein Rahmen: Touch-Ziel nicht erkennbar (Wort 69 x 18 px, deutlich unter 44 px Hoehe). Fuer Kinder zu unscheinbar. Wir nehmen das Zustandswechsel-Prinzip, nicht die Knopflosigkeit.

---

## BILD 10 von 11: 012 slide_01

- Pfad: docs/ui-referenzen/012_guesster-icon-pack/slide_01.jpg
- Zeigt: Werbecollage des Icon-Packs: ca. 30 saisonale Icons als Sticker (weihnachtlich), grosser Schriftzug "ICON PACK", Plakette "1250+ ICONS", auf zweigeteiltem Hintergrund (dunkles Weinrot oben, kraeftiges Pink unten). Vorschau 95 bis 1441 (1347 x 674).
- Eignung: 6 von 10 (Ikonografie Stickerstil sehr gut, Farbwelt Pink/Weinrot passt nicht, kein Fenster/HUD).

1 Hierarchie
- Sekunde 1: grosser Schriftzug "ICON PACK" mit blauen/pinken 3D-Buchstaben (Hoehe 130 px, Breite 343 px [G]) und das Geschenk darueber (Breite ca. 207 px [G]). Sekunde 2: umliegende Icons. Sekunde 3: Plakette "1250+ ICONS" (Hoehe 42 px [G]).
- Konkurrierende Elemente: Schriftzug, Plakette, ca. 30 Icons = 32 [G, gezaehlt]. Viele, aber gleichartig (gleiche Kontur), dadurch lesbar als Menge.
- Groesse: Schriftzug 130 px zu kleinstem Icon ca. 55 px = 2,4 zu 1; Geschenk 207 px zu kleinstem Icon = 3,8 zu 1 [G/S].

2 Farbe
- Dominant: Pink/Rot 47,0 Prozent, dunkel 21,8 Prozent, grau/weiss 8,7 Prozent, blau 7,8 Prozent [G]; Quantisierung #FE3F70 23 Prozent, #512432 17 Prozent, #2D2229 14 Prozent.
- 60-30-10: 47 / 22 / 31 (Icons und Schriftzug) [G]. Mittlere S 55 Prozent, V 62 Prozent; chromatisch S 64, V 75 Prozent [G].
- Farbe als Information: jedes Icon traegt eine Objektfarbe (Mais gelb/gruen, Geschenk rot/gruen, Bonbon rot/weiss); gemeinsames Binde-Mittel ist die dunkelblaue Kontur, nicht die Farbe.
- Kontrast: Titel Weiss auf Pink hoch (S 100 Prozent Hintergrund) [G aus Bildfarben], Details in slide_02.

3 Form
- Stickerform: Icon mit dunkler Navy-Kontur 14 bis 15 px am Geschenk (ca. 6,8 Prozent der Breite 207 px) plus heller Aussenrand 3 px (1,4 Prozent) [G, Profile links/unten]. Silhouetten unregelmaessig (Mais, Banane, Schneemann) = Form folgt dem Objekt.
- Seitenverhaeltnis Icons ca. 1 : 1 (hoch/breit 0,9 bis 1,1) [S]. Hintergrundtrennung: runde Kerbe in der dunklen Zone [S].

4 Licht und Material
- Lichtrichtung oben links bei allen Icons [S]. Facettierter Look: jede Flaeche in flachen Polygonen mit hellem und dunklem Ton, Geschenk mit durchscheinendem hellem Glanzband quer (Pastell #E96D8C, nicht Weiss) [G].
- Toene pro Objekt: Geschenk 6 bis 8 Toene (Rot 3, Gruen 2, Navy) [G Quantisierung]. Weisse Glanzpunkte: 0 Pixel fast weiss (min-Kanal ueber 0,93) in der Geschenkflaeche [G]; nur Kristallkugel und Schneeflocke mit kleinen Funkeln [S].
- Material: glaenzender Kunststoff/Lack mit Sticker-Aufkleberkante; Tiefe: dicke Kontur plus Facettenschatten, kein weicher Schatten.

5 Textur
- Keine feine Textur im Icon. Hintergrund: Strahlen hinter Icons (halbtransparente Sternbuendel) als weicher Effekt, Kontrast ca. 10 bis 15 Prozent [S].

6 Typografie
- Schriftzug: runde 3D-Buchstaben mit dicker Extrusion, Blau fuer "ICON", Pink fuer "PACK", Weiss auf rotem Band fuer "GUESSTER". Plakette "1250+" Weiss, Kontur dunkel, sehr gross (42 px) [G]. Zahlen: "1250+" ohne Tausendertrennung mit Plus.

7 Ikonografie (Schwerpunkt)
- Zeichenstil: Cartoon-3D-Lack, flache Facetten, dicke dunkle Navy-Kontur, abgerundete Ecken.
- Konturdicke: Geschenk 6,8 Prozent der Breite plus Sticker-Rand 1,4 Prozent [G]; im Raster (slide_02) 3 bis 5 Prozent [G]; Kontur wird bei grossen Icons relativ dicker (Sticker-Variante).
- Detailgrad: mittel (6 bis 8 Toene, ein Muster pro Icon, keine Mikrodetails).
- Groesse/Sitz: Icons stehen frei, kein Behaelter, jeder mit Sticker-Rand. Abstand zwischen Icons gross (Icons wirken "geworfen").

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Indiz: Strahlen und Funkeln als Aufblitz-Dekoration [Indiz].

9 UX
- Werbebild: keine Bedienung. Hinweis: Menge (1250+) als Kaufargument.

10 Emotion
- Freude, Sammelfreude (Menge), Weihnachtsstimmung durch Motive.

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Eine einheitliche Konturfarbe bindet viele Farben | alle Icons dunkelblau #081535 bis #0F1330 | gemessen |
| Sticker-Rand: heller Aussenrand um dunkle Kontur hebt vom Untergrund ab | 3 px hell, 1,4 Prozent | gemessen |
| Icon-Kontur 3 bis 7 Prozent der Breite, nach Groesse gestaffelt | 3 bis 5 (Raster), 6,8 (Hero) | gemessen |
| Glanz als hellere Facette, nicht als weisser Punkt | 0 weisse Pixel | gemessen |
| 6 bis 8 Toene je Objekt statt Verlauf | Quantisierung | gemessen |

12 Schwaechen / nicht uebernehmen
- Farbwelt Pink/Weinrot, Weihnachtsmotive. Hintergrund mit Strahlen und Halos laut. Wir uebernehmen nur Konturlogik und Facettenschatten.

---

## BILD 11 von 11: 012 slide_02

- Pfad: docs/ui-referenzen/012_guesster-icon-pack/slide_02.jpg
- Zeigt: Uebersichtsraster des Icon-Packs: 10 Spalten x 6 Reihen = 60 Icons (Muenze, Stern, Gem, Geschenk, Schluessel, Buch, Feuer, Schild, Krone, Pokal usw.) auf hellem Schachbrett-Verlauf, jedes mit grauer Beschriftungsplatte; untere Reihen verblassen (Abdunkelung/Aufhellung zum unteren Rand). Vorschau 217 bis 1319 (1103 x 674).
- Eignung: 8 von 10 (Raster, Konturlogik, Toene und Symbolgroesse sind der Massstab fuer unsere gezeichneten Symbole; Farbpalette muss auf Navy/Orange/Blech uebertragen werden).

1 Hierarchie
- Sekunde 1: bunte Icons als gleichwertiges Raster (kein Held; Gleichgewicht). Sekunde 2: Logo oben Mitte. Sekunde 3: Beschriftungen (7 px) und Signatur unten.
- Konkurrierende Elemente: 60 Icons plus 60 Namen: bewusst gleichrangig.
- Groesse: Icon 64 px breit gegen Beschriftung 7 px = 9 zu 1 [G].

2 Farbe
- Dominant: hellblauer Verlauf: blau 50,2 Prozent, grau/weiss 35,2 Prozent [G]; Quantisierung #C4DAE9 17 Prozent, #77C2EE 16 Prozent, #DBE4ED 15,5 Prozent. Mittlere S 30 Prozent, V 85 Prozent [G].
- 60-30-10: 50 / 35 / 15 (Icons als Akzentflaeche) [G].
- Farbe als Information: Objektfarbe (Muenze gold, Gem blau, Luck gruen, Herz rot, Feuer orange); Ton je Icon: 1 Hauptfarbfamilie plus 1 Nebenfarbe. Konsistenz: Kontur immer dunkles Navy.
- Kontrast: Weiss-Beschriftung auf grauer Plakette #858FAA 3,27 [G].

3 Form
- Raster: Rastermass 76,9 px (waagrecht) x 77,4 px (senkrecht) [G]; Icon-Breite Median 64 px, P10 56,9, P90 65 (Deckel bei 65 px), Standardabweichung 5,6 px [G, 40 Icons der Reihen 1 bis 4]. Icon fuellt 83 Prozent der Zelle [G], Luecke zwischen Icons ca. 13 px = 17 Prozent des Rasters.
- Kontur: dunkler Lauf Median 2,0 px, Mittel 2,2 px, Spanne 1 bis 5 px [G, 54 Icons, Schwelle Helligkeit unter 80; durch JPEG-Weichzeichnung eher Untergrenze, Vergroesserung 4x zeigt ca. 3 px]. Relativ: 3 bis 5 Prozent der Icon-Breite [G]. Beschriftungsplatte: ca. 64 x 23 px (2,8), Radius ca. 8 px = 0,35 der Hoehe [S].
- Schmale Icons (Schwert 33 px, Axt 44 px) behalten gleiche Hoehe: Hoehenraster statt Breitenraster [G].

4 Licht und Material
- Lichtrichtung oben links bei allen Icons [S]. Facettenlicht: heller Ton oben links, mittlerer Grundton, dunkler Ton unten rechts; 5 bis 6 Toene je Icon, Helligkeitsstufen z. B. Muenze V 68, 90, 95, 97 Prozent; Gem V 69, 85, 87, 93, 98 Prozent [G, k=6 Quantisierung].
- Glanzpunkte: 2 Pixel mit min-Kanal ueber 0,965 in 40 Icons, also praktisch 0 [G]. Glanz = hellere Facette (V plus 8 bis 12 Punkte) [G]. Innenschatten: nein; Aussenschatten: keiner (Plakette darunter). Kantenlicht: keines.
- Material: Lack/Kunststoff, glaenzend durch Facettenstufen; Tiefe durch dunkle Kontur plus 3-Ton-Facette.

5 Textur
- Auf Icons: keine feine Textur (flaechig). Hintergrund Schachbrett: Periode 27 bis 32 px, Kontrast unter 1 Prozent [G]; reine Praesentation.

6 Typografie
- Beschriftungen Weiss, fett, runde Grotesk, Grossbuchstaben ca. 7 px, dunkle Kontur; Logo gross, rund und 3D. Stufen: Logo ca. 80 px, Beschriftung 7 px = 11 zu 1 [S/G].

7 Ikonografie (Schwerpunkt)
- Zeichenstil: flache Cartoon-Facetten, kein Verlauf, kein weicher Schatten, abgerundete Ecken.
- Konturdicke 3 bis 5 Prozent der Symbolbreite (dunkelblau, gleichmaessig) [G]; dieselbe Kontur an allen 60 Icons (Konsistenz).
- Toene: 5 bis 6 Toene (3 je Farbfamilie: hell, Grund, Schatten; plus Nebenfarbe) [G].
- Glanzpunkte: keine weissen; Glanz durch hellere Facette [G].
- Groesse im Raster: 64 px in 77-px-Zelle = 83 Prozent; Rand 6,5 px pro Seite [G].
- Konsistenz: Breite P10 bis P90 56,9 bis 65 px = 13 Prozent Streuung [G]; eine Lichtrichtung; eine Kontur; Hoehenraster fuer schmale Formen.
- Sitz: Icon schwebt ohne Plakette, Beschriftung sitzt in transluzenter grauer Plakette am unteren Zellenrand und ueberlappt das Icon-Ende um ca. 5 px [G/S].

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Katalog: kein Bedienelement. Findbarkeit durch Namen unter jedem Icon.

10 Emotion
- Ordnung und Sammlerfreude (voll belegtes Raster); Neugier auf Menge.

11 Prinzipien-Kandidaten
| Aussage | Messwert | gemessen/geschaetzt |
| Icon fuellt 80 bis 85 Prozent der Zelle, Hoehenraster fuer schmale Formen | 64 von 77 px = 83 Prozent | gemessen |
| Eine Konturfarbe, 3 bis 5 Prozent der Symbolbreite, an allen Icons gleich | Median 2 px auf 64 px (Untergrenze) | gemessen |
| 5 bis 6 Toene je Icon: hell, Grund, Schatten plus Nebenfarbe | k=6 Quantisierung | gemessen |
| Glanz als hellere Facette, nie als weisser Punkt | 2 Pixel in 40 Icons | gemessen |
| Eine Lichtrichtung fuer alle Icons (oben links) | 1 | geschaetzt |
| Streuung der Icon-Breite hoechstens ca. 13 Prozent (P10 zu P90) | 56,9 zu 65 px | gemessen |

12 Schwaechen / nicht uebernehmen
- Untere zwei Reihen im Bild verblasst (Praesentationseffekt, keine Aussage). Beschriftungen 7 px klein. Hellblau/Schachbrett nicht unser Stil. Wir uebernehmen Raster, Kontur, Toene, Glanzregel, nicht die Farbwelt.

---

## VERGLEICHSTABELLE

Spalten: Dominantfarbe (Quantisierung, HEX) | 60-30-10 gemessen (Prozent, Hue-Familien) | Radius/Hoehe | Kontur relativ zur Breite | kleinste Schrift (Grossbuchstabenhoehe px) | Eignung 1 bis 10

| Bild | Dominantfarbe | 60-30-10 | Radius/Hoehe | Kontur relativ | kleinste Schrift | Eignung |
| 007 s01 | #31573B | 75 / 11 / 14 | 0,037 Karte [G]; 0,5 Kapsel [G] | 2,1 Prozent [G] | 12 px [G] | 5 |
| 007 s02 | #19281D / #546566 | 25 / 16 / 59 | ca. 0,10 [S] | 3,7 Prozent [G] | ca. 9 px [S] | 4 |
| 008 s01 | #422BA6 | 82 / 5 / 13 (Fenster 77 / 9 / 14) | 0,25 Knopf [G]; Fenster 0,04 [S] | 1,1 Prozent Fenster, 2,3 Knopf [G] | ca. 8 px [S] | 7 |
| 008 s02 | #FEC325 (Fenster), #3D3E4A (Welt) | 56 / 16 / 28 | 0,22 Knopf [G] | 0,7 Prozent Fenster [G]; 1,8 Knopf [G] | 10 px [G] | 7 |
| 009 s01 | #45807E (Szene); Wanne #161220 | 21 / 17 / 62 | 0,04 bis 0,05 Karte [G]; 0,15 Knopf [S] | 1,5 Prozent Karte [G] | ca. 7 px [S] | 8 |
| 009 s02 | #498A6E (Szene); Rahmen #C7FA53 | 22 / 19 / 59 | 0,035 bis 0,045 Karte [G]; 0,13 Knopf [S] | 1,0 Prozent Karte [G] | 10 px [G] | 8 |
| 010 s01 | #636A7D | 54 / 34 / 12 | ca. 0,07 [S] | 3,6 Prozent [G] | 13 px [G] | 8 |
| 011 s01 | #415267 | 49 / 37 / 14 | ca. 0,2 Balken [S] | keine (flach) | 9 px [G] | 6 |
| 011 s02 | #475669 | 46 / 38 / 17 | keiner (nur Text) | keine | 18 px [G] | 6 |
| 012 s01 | #FE3F70 | 47 / 22 / 31 | n. a. (Icons) | 6,8 Prozent Hero [G] | nur Titel 42 px [G] | 6 |
| 012 s02 | #C4DAE9 | 50 / 35 / 15 | n. a. (Icons) | 3 bis 5 Prozent [G] | 7 px [G] | 8 |

---

## WAS MACHEN DIESE BILDER BESONDERS GUT, WAS IST DER GEMEINSAME KNIFF

Alle elf Bilder verlassen sich auf einen einzigen Hebel: Die Flaeche, die informiert, ist ruhig oder neutral, und genau ein Element pro Zustand ist gesaettigt und gross. Bei 007 ist es die eine bunte Karte unter grauen (S 91 gegen 8 Prozent), bei 008 der Zustand ueber Helligkeit (abgeholt V 43, verfuegbar V 100), bei 011 das einzige weisse Element auf einem Scrim (Kontrast 12 bis 18), bei 009 der gleichfarbige Kaufknopf auf wertabhaengig wandernden Kartenfarben. Der zweite Kniff ist ein durchgaengiger Konturstapel: dunkle Kontur, helle Oberkante, dunkle Unterlippe; alle Texte weiss mit dunkler Kontur; bei den Icons eine Konturfarbe, 3 bis 5 Prozent der Breite und 5 bis 6 Toene statt Verlauf. Der dritte Kniff ist ein Abstandswert, der in beiden Achsen und zur Wanne gleich bleibt (8 px bei 008, 14 bis 15 px bei 009). Wert wird nicht nur ueber Zahl, sondern ueber Groesse, Anzahl und Farbwanderung kodiert (Geschenke 1,28 mal, Steine 1 bis 3, Kartenfarbe nach Preis). Gemeinsame Schwaeche: Kontrast Weiss zu Flaeche liegt bei 1,0 bis 3,9, die Lesbarkeit haengt allein an der Kontur; das duerfen wir nicht nachbauen, sondern muessen mit dunklem Navy-Grund und Mindestkontrast 4,5 zu 1 besser machen. Unser Vorteil: dunkle Fensterwanne wie bei 009 (Wanne 24 Prozent Flaeche) gibt den Texten Kontrast von selbst. Nicht kopieren: Farbenvielfalt (6 bis 8 Familien), Dauer-Bezahlangebote und gleichzeitige Dringlichkeitssignale (009 s01), Prozentanzeige mit zwei Dezimalstellen (011), Schriften unter 14 px.
