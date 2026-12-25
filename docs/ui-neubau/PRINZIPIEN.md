# PRINZIPIEN-KATALOG (UI-Gipfel, Welle 1)

Stand 25.12.2026. Grundlage: `docs/ui-neubau/ANALYSE_REFERENZEN.md` und die Einzelanalysen `analyse_teil/TEIL_1.md` bis `TEIL_4.md`. Jedes Prinzip ist ein uebertragbares Prinzip, nie ein Aussehen. Nichts aus den Referenzen wird kopiert.

## Lesehilfe

- Quelle: Bildname = Ordner/Slide in `docs/ui-referenzen/` (z. B. 009/01 = `009_bright-simulator-ui-kit/slide_01.jpg`).
- Beweis (bezieht sich auf den MESSWERT, nicht auf unsere Anwendung):
  - **B** = im Referenzbild mit Python gemessen (Genauigkeit etwa +-2 px, Farben +-6).
  - **Bg** = im Bild gesehen oder geschaetzt, nicht sauber gemessen.
  - **D** = Entwurf von uns, gestuetzt auf einen gemessenen Wert aus einer Referenz.
  - **E** = Entwurf/Vermutung ohne Referenzmessung (Quelle fehlt). Steht offen so da.
- "Anwendung" ist in ALLEN Zeilen ein Entwurf (Stufe D). Im Spiel ist noch nichts davon geprueft. Pruefung kommt in Welle 3/4 (Figma-Bild, Messung) und Phase D (Studio).
- Wo ein Referenzwert unserem Gesetz widerspricht, steht es in der Zeile (z. B. P-16, P-31): das Gesetz gewinnt.
- Messbarkeit: Bewegung, Ton und Haptik sind aus Standbildern nicht messbar. Dort steht "unbekannt, Quelle fehlt" und die Anwendung ist unser eigener Entwurf.
- Verbotene Glyphen: Pfeile, Haken, Sterne etc. werden in SCRAP TITAN immer als gezeichnete Bilder umgesetzt, nie als Textzeichen.

## 1. Farbe

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-01 | Ein ruhiger dunkler Koerper traegt die Flaeche, Farbe nur als Information | neutral 73 Prozent (#2A2A2A); 43 bis 79 Prozent dunkel; ein Blau 88,5 Prozent | 014/02, 003 bis 006, 015 | Fensterkoerper Navy (BG_DARK, BG_PANEL) mindestens 55 Prozent der Fensterflaeche; Farbe nur fuer Zustand, Funktion, Seltenheit, Geld | B |
| P-02 | Pro Zustand genau ein gesaettigtes, grosses Element auf ruhiger Flaeche | Karte S 91 gegen Karten S 8; einzige gruene Flaeche im Fenster | 007/01, 004/02, 008/02 | Jedes Fenster hat genau eine Hauptaktion in ACCENT_SUCCESS oder ACCENT_AMBER; alle anderen Knoepfe gedaempft | B |
| P-03 | Kopffarbe codiert die Fensterfunktion | 4 Funktionen in 4 Bandfarben (Belohnung gruen, Gefahr rot, Katalog blau); je Fenster 1 Kopffarbe | 014/01, 001, 002/01 | Orange Standard, Cyan Karte/Entdecken, Lila Talente, Rot Gefahr; je Fenster genau eine Kopffarbe (steht schon in der Auftragsvorgabe) | B |
| P-04 | Bezahl- oder Premiumweg hat eine eigene Farbe, getrennt von der Hauptaktion | Violett gegen Lime; Preisleiste gruen ueber magenta | 001/01, 003/02, Zelle 04 | ACCENT_MAGENTA nur fuer Premium; nie die Farbe der Hauptaktion; Premium nie lauter als der freie Weg | B |
| P-05 | Gesperrt ist leiser als aktiv | Gegenbeispiel: Locked S 98 gegen Claim S 96 (013/01); gut: Helligkeitsabstand ca. 0,4 bei Deaktiviert (005/02) | 013/01, 005/02 | Gesperrt: Saettigung hoechstens 25 Prozent, Helligkeit mindestens 40 Prozent niedriger als aktiv, plus Schloss (zweiter Kanal) | B, Schwelle D |
| P-06 | Warm/Kalt-Kontrast statt nur Helligkeitskontrast | Fenster H 29 bis 52, Inhalt H 183 bis 256 | 008/02 | Orange Kopf auf kaltem Navy-Koerper bewusst als Komplementpaar nutzen; Zustandsfarben dazu pruefen | B |
| P-07 | Wenige Akzentfamilien; Regenbogen nimmt den Ruhepunkt | 5 Farbfamilien je 11 bis 17 Prozent = kein Ruhepunkt (001/01) | 001/01 | Hoechstens 3 Akzentfamilien je Fenster; Regenbogen nur fuer Secret und Fund-Moment | B |
| P-08 | Szene darf Farbe mittragen: das ganze Fenster tont sich in der Seltenheitsfarbe | Gruen 75 Prozent der Flaeche bei der Seltenheits-Szene | 007/01 | Fund-Bildschirm: Abdunklung plus Tonung des Hintergrunds in Seltenheitsfarbe (leicht, Lesbarkeit zuerst) | B |

## 2. Form

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-09 | Fensterecken klein, Knoepfe deutlich runder | Fenster 0,01 bis 0,04 der Hoehe (2 bis 3 px); Knopf 0,08 bis 0,16; Pillen 0,22 bis 0,25 | 001, 004/02, 008 | UICorner: Fenster 0,03 der Hoehe, Knopf 0,15, Pille 0,25; alle Radien aus Variablen | B |
| P-10 | Kopfband 11 bis 17 Prozent der Fensterhoehe | 17 (001/01), 16 (004/02), 15,5 (013/02), 11 (014/02), ca. 12 (eigene Vorlage) | 001, 004, 013, 014 | Kopfband 14 Prozent, mindestens 44 px; bei kleinen Handy-Fenstern lieber Fenster kuerzen als Band verkleinern | B |
| P-11 | Konturdicke waechst mit dem Objekt, immer eine Farbe | Fenster 0,5 bis 0,8 Prozent der Breite (4 px); Knopf/Karte 3 bis 6 Prozent der Hoehe; Icon 3 bis 5 Prozent der Breite | 004/02, 009/01, 012 | Navy #0E111E: Fenster 4, Karte/Knopf 3, Icon 2 bis 3 (Stufen 4/3/2 als Variablen strich/dick, mittel, duenn) | B |
| P-12 | Schliessen-Knopf quadratisch und gross | 68x68 px mit 4 px Kontur (14 Prozent der Fensterhoehe); 83x83 im Band | 004/02, 013/02 | Schliessen 48 px Handy, 56 px PC, im Kopfband buendig innen; unsichtbare Tippflaeche mindestens 44 px | B |
| P-13 | Symbol oder Titelplakette ragt ueber den Rahmen | ca. 25 Prozent der Fensterhoehe (002/05); ca. 35 px (002/01, geschaetzt) | 002/05, 002/01 | Titelplakette ragt bereits ueber den Rahmen (Fensterrahmen v2); Hero-Symbol im Kopf als Option je Fenster | B/Bg |
| P-14 | Seitenverhaeltnisse als feste Familie | Zeilenkarte 3,2 zu 1 und 4,6 zu 1; Zeile 456x95 (4,8 zu 1); Detailtafel 22 Prozent der Breite | 001/01, 013/02, 004/03 | Karte 180x250 beibehalten, Listenzeile 4,8 zu 1, Detailtafel 22 Prozent als Standard fuer Sammlung/Werkstatt | B |

## 3. Licht

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-15 | Licht von oben: hell oben, satt unten | Helligkeitsabfall im Knopf 35 bis 45 Prozent (003/01), ca. 35 Prozent (001/01) | 003/01, 001/01 | Knopf-Verlauf oben/unten mit 30 bis 40 Prozent Helligkeitsabstand; Licht immer von oben links | B |
| P-16 | Glanz als hellere Facette oder diagonaler Balken, nicht als weisser Punkt | 0 bis 2 weisse Pixel in 40 Icons (012); Lichtbalken 20 bis 60 px breit (001) | 012, 001 | Abweichung vom Stilgesetz (genau ein Glanzpunkt je Objekt): der Glanzpunkt bleibt, aber als hellster Ton der eigenen Farbfamilie, nie reines Weiss. Gesetz gewinnt | B, Abweichung D |
| P-17 | Dunkle Unterkante (Lippe) statt Aussenschatten | Karte 3 px Kontur plus 6 bis 7 px Lippe, Knopf 2 plus 4 bis 5 px; Lippe 2 bis 2,5 mal Kontur | 009/01 | Knopf-Boden 4 bis 6 px sichtbar (= Druckweg, siehe P-50); harter Versatzschatten nach Stilgesetz, kein weicher Schatten | B |
| P-18 | Am Fensterrand kein weicher Aussenschatten | kein Helligkeitsabfall ausserhalb der Kontur messbar | 001 | Fenster nur Kontur plus harter Versatz (Gesetz); keine UIDropShadow-aehnlichen weichen Schatten | B |
| P-19 | Halbtransparenter Koerper laesst die Welt leicht durchscheinen | Platte V 31 bis 44 gegen Szene 55 bis 88 | 010/01, 001, 002 | Nur nutzen, wenn der Kontrast 4,5 zu 1 gemessen bleibt; sonst deckend. Fuer HUD-Platten sinnvoll | B, Anwendung D |
| P-20 | Szene zum dunklen Scrim abdunkeln, damit ein einziges Element fuehrt | mittlere Helligkeit 38 von 255; Kontrast 12 bis 18; Fund-Hintergrund 75 Prozent dunkel | 011/01, 003/03 | Fenster-Abdunklung 60 Prozent, Fund 68 Prozent (Auftragswert), Tween 160 ms | B |

## 4. Textur

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-21 | Textur bleibt leise | 14/02 Koerper 15 Prozent, Band 5 Prozent; Noppen +-5 Prozent Helligkeit (001) | 014/02, 001 | Streifen/Nieten 6 bis 10 Prozent Kontrast (Stilgesetz), nie ueber 15 | B |
| P-22 | Muster regelmaessig und symmetrisch, eine Rasterperiode je Fenster | 6 px (003 Kopf), 12,5 px (001), 21 bis 22 px (005) | 003, 001, 005 | Eine Rasterperiode je Material (z. B. Niete alle 24 px auf Handy-Fenster 750 breit, Entwurf), symmetrisch gesetzt | B, Wert D |
| P-23 | Strahlenfaecher hinter dem Objekt statt Schatten | 12-Strahlen-Fuecher bei Fund; Strahlenkranz um genau 1 von 4 Knoepfen | 001/03, 003/03, 015 | Fund: Strahlenfaecher dreht langsam; SHOP-Knopf bekommt nur bei echtem Grund Strahlenkranz | B/Bg |
| P-24 | Diagonale Lichtbalken mit geringer Deckkraft auf Band und Karte | 20 bis 60 px breit | 001 | Ruhe-Glanz auf Kopfband als statischer Balken; wandernder Balken nur bei Seltenheit (P-73) | B |

## 5. Schrift

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-25 | Weisse Schrift mit dunkler Kontur; Lesbarkeit kommt aus der Kontur | Weiss zu Flaeche 1,0 bis 3,9; mit Kontur 12 bis 20; Kontur 2 bis 3 px bzw. 13 bis 15 Prozent der Schrifthoehe | 001, 007, 008, 009, 013, 014 | Navy-Kontur 13 bis 15 Prozent der Schrifthoehe UND Kontrast Text zu Flaeche mindestens 4,5 zu 1 (besser als die Referenzen) | B |
| P-26 | Die wichtigste Zahl ist 2,5 bis 4,2 mal so hoch wie die kleinste Schrift | 25 zu 6 px = 4,2 (003/01); 37 zu 15 = 2,5 (015); 25 zu 9 bis 11 (007/02) | 003/01, 015, 007/02 | Geld 36 px gegen 14 px Standardtext = 2,6 | B |
| P-27 | Schriftstufen mit festem Verhaeltnis | 27 : 17 : 11 : 9 = 3,0 : 1,9 : 1,2 : 1 | 001/01 | Skala 14, 16, 18, 22, 28, 36, 48; nie eine Stufe dazwischen | B |
| P-28 | Mindestschrift relativ zur Bildhoehe viel groesser als die Referenzen | Referenzen kleinste Schrift im Mittel ca. 1,3 Prozent der Bildhoehe (4 bis 13 px bei 674 px) | alle | 14 px bei 381 px Handyhoehe = 3,7 Prozent; nichts darunter | B, Anwendung D |
| P-29 | Zahlen: eine Regel, Tausendertrennung, Kurzform bei grossen Werten | "$572,831" mit Trenner; "$1.3B"; Gegenbeispiel 004/01 mischt Komma und Punkt | 001/01, 002/01, 004/01 | Eine Formatregel je Sprache (DE Punkt, EN Komma), Kurzform K, M, B, T ab 10.000, gleiche Regel in allen Fenstern | B |
| P-30 | Zeit als MM:SS ohne die Breite zu aendern; Einheit beim Wert, Singular beachten | "61:31"; "1 HOUR" | 008/02, 016 | Timer-Breite fest; DE/EN Singular pruefen; Format je Groessenordnung festlegen | B |
| P-31 | Zuwachs und Vorher/Nachher in Gruen hervorheben | "0 nach 2" in Gruen; "+95 Prozent" | 009/02, 003/01 | Zuwachs in ACCENT_SUCCESS mit gezeichnetem Pfeil (kein Textzeichen); Verlust in ACCENT_DANGER | B |

## 6. Symbole

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-32 | Eine einzige Konturfarbe bindet viele Farben | alle Icons Dunkelblau #081535 bis #0F1330; 3 bis 5 Prozent der Symbolbreite (Median 2 px auf 64 px, Untergrenze) | 012 | Navy #0E111E, ca. 3 Prozent der Symbolbreite, auf JEDEM Icon (Gesetz) | B |
| P-33 | Wenige Toene je Icon statt weicher Verlaeufe | 5 bis 6 Toene (k=6), in 012/01 6 bis 8 | 012 | Unser Gesetz bleibt bei 3 Toenen plus 1 Glanz (einfacher, besser lesbar bei 24 px); die Referenz ist die Obergrenze. Gesetz gewinnt | B, Abweichung D |
| P-34 | Symbol fuellt 75 bis 85 Prozent des Behaelters | 83 Prozent (64 von 77 px); 75 Prozent (172 von 230 px) | 012/02, 007/01 | Symbol auf Karten 40 bis 45 Prozent der Kartenhoehe (Ziel aus dem Auftrag; PC-Stand war nur 28), auf Plaketten 80 Prozent | B, Ziel D |
| P-35 | Gesaettigtes Symbol auf gedaempfter Platte | Platte S 40 bis 60, V 38 bis 50; Symbol S ueber 80 | 003/01 | Icon-Plaketten in Navy/Stahl gedaempft, Symbol in Vollfarbe | B |
| P-36 | Beschriftung auf dem Symbol statt daneben spart Platz | Kachel 74 px, Text 16 px hoch; Text 16 Prozent der Plattenbreite | 004/01, 010/01 | HUD-Kacheln 56 px Mindestgroesse mit Beschriftung 14 px unten auf der Kachel; bei Gedraenge Beschriftung weglassen, Symbol genuegt | B |
| P-37 | Gleiche Groesse im Raster, kaum Streuung | Breitenstreuung hoechstens ca. 13 Prozent (P10 zu P90) | 012/02 | Icon-Familie auf 64-px-Raster, Pruefung bei 24 und 48 px; ein Bild je Sache durch alle Fenster | B |
| P-38 | Sticker-Rand: heller Aussenrand um die dunkle Kontur hebt vom Untergrund ab | 3 px hell = 1,4 Prozent | 012/01 | Nur Option fuer Icons auf dunklem Szenenhintergrund (z. B. HUD ueber Welt); nicht im Fenster | B, Anwendung D |

## 7. Layout

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-39 | Ein Abstandswert in beiden Achsen und zur Fensterwanne | 8 px = 8,5 Prozent der Kachelbreite (008); 14 bis 15 px (009); 7 bis 10 px = 8 bis 11 Prozent der Kartenhoehe (003/02) | 008/01, 009, 003/02 | 8-px-Raster mit 4-px-Halbschritt; ein Gap je Fenster, Wanne = Gap | B |
| P-40 | Hero-Objekt 2 bis 3,2 mal groesser als das naechste | 125 zu 45 px = 2,8; 118.000 zu 36.400 px2 = 3,2; Schlusskarte 2,4 mal Flaeche | 001/01, 009/01, 013/01 | Pro Fenster ein Hero (Titan-Vorschau, Hauptangebot, Fund-Karte) mit 2 bis 3 mal Flaeche | B |
| P-41 | Preis immer am gleichen Ort in der gleichen Plakette | 77x25 px rechts oben, 6 von 6 Karten | 003/02 | Preisknopf immer unten in der Karte, gleiche Hoehe 44 px | B |
| P-42 | Hoechstens 8 Bausteine im HUD im Ruhezustand | 8 gezaehlt (010); Gegenbeispiel 19 HUD + 12 Fenster = ca. 31 Ziele (001/01) | 010/01, 001/05, 001/01 | HUD zeigt nur was JETZT zaehlt; maximal 8 sichtbare Bausteine je Kontext (Kampf, Hafen, Erkunden) | B |
| P-43 | Listenzeile: Bild links, Text mitte, ein Knopf rechts, Zeile mindestens doppelt so hoch wie Knopf | Zeile 456x95, Knopf 134x46, Verhaeltnis 2,1 | 013/02, 006/02 | Listenzeile 64 px, Knopf 44 px (Handy); Verhaeltnis 1,45 wegen Handyhoehe; Zeilenpitch gleich | B, Werte D |
| P-44 | Kein toter Fuss im Fenster | 47 px tot = 8,6 Prozent | 013/02 | Fenster so kuerzen, dass unten nicht mehr als 4 Prozent leer bleibt | B |
| P-45 | Angeschnittene letzte Reihe ist ein Scroll-Hinweis | Reihe 3 zu ca. 40 Prozent sichtbar; 6 px Spalte rechts | 001/03, 004/02, 001/04 | Bei scrollbaren Listen 30 bis 40 Prozent der letzten Reihe sichtbar; nie eine wichtige Aktion anschneiden | B/Bg |
| P-46 | Hauptaktion ist das groesste Ziel in der Daumenzone | Spring 130 px, Angriff 85, Rest 70 (1,9 zu 1,2 zu 1) | 004/01 | Hauptknopf mindestens 56 px und 1,3 bis 1,9 mal Nebenknoepfe; Position per Daumen-Heatmap (Welle 2) | B, Zone unbekannt |
| P-47 | Kategorieliste links, Inhalt rechts im Verhaeltnis ca. 30 zu 70 | 139 zu 320 px = 30 zu 70; Detailtafel 22 Prozent | 006/02, 004/03 | Werkstatt, Sammlung, Stil: Liste 30 Prozent, Inhalt 70 Prozent | B |

## 8. Bewegung (Referenzen: unbekannt, Quelle fehlt; Anwendung ist unser Entwurf)

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-48 | Ruhe ist die Regel: hoechstens eine auffaellige Ruhe-Animation je Fenster | unbekannt, Quelle fehlt (Standbilder) | - | Kaufknopf pulsiert nur, wenn leistbar; seltene Karte Glanzstreifen alle 4 bis 6 s; Titan-Leiste atmet nur bei kritischem Wert | E |
| P-49 | Druckweg des Knopfs gleich der sichtbaren Bodendicke | gemessen ist nur die Bodendicke 4 bis 5 px (Knopf), 6 bis 7 px (Karte) | 009/01 | Knopf drueckt 4 bis 6 px nach unten, bis Boden verschwindet; Rueckfeder mit Ueberschwingen | B (Boden), D (Bewegung) |
| P-50 | Oeffnen langsamer als Schliessen; Hintergrund dimmt schneller als das Fenster kommt | unbekannt, Quelle fehlt | - | Oeffnen 220 ms, Ueberschwingen 6 Prozent, Dimmen 160 ms; Schliessen 120 ms; Studio-Messung Pflicht | E |
| P-51 | Staffelung statt Gleichzeitigkeit | unbekannt, Quelle fehlt; indirekt: Raster hat ein Pitch (003/02: 100 px) | 003/02 | Karten 30 ms Verzug je Karte; hoechstens 40 gleichzeitige Tweens (Auftrag) | E |
| P-52 | Bewegung muss kappbar sein | unbekannt, Quelle fehlt | - | Reduzierte Bewegung streicht Ueberschwingen und Schweben; LowVfxMode streicht Parallax und kuerzt Partikel um 70 Prozent; DisableCameraShake | E |

## 9. Ton (Referenzen: nicht erfassbar; Anwendung ist unser Entwurf)

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-53 | Seltenheit klingt hoeher | unbekannt, Quelle fehlt | - | Eine aufsteigende Tonleiter je Stufe; Quelle nur `AsphaltAudioAssets.luau` oder benannter Platzhalter; nichts kopieren | E |
| P-54 | Muenzkaskade: Tonhoehe steigt mit jeder Muenze | unbekannt, Quelle fehlt | - | Hoechstens 8 Toene je Kaskade, dann Wiederholung der letzten Tonhoehe | E |
| P-55 | Lautstaerke-Hierarchie und MuteAudio | unbekannt, Quelle fehlt | - | Tippen leise, Kaufen mittel, Fund laut; MuteAudio schaltet alles ab | E |

## 10. Haptik (Referenzen: nicht erfassbar)

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-56 | Handy-Vibration bei Rueckmeldung (leicht Tippen, mittel Kauf, stark seltener Fund) | Roblox-Doku (25.12.2026): `HapticEffect` (Typen UIHover, UIClick, UINotification, GameplayExplosion, GameplayCollision, Custom) nennt Controller und Handys; `HapticService` ist veraltet. Ob ein konkretes Handy vibriert: unbekannt, nur am Geraet pruefbar | - | Haptikplan in SYSTEM_V3 Abschnitt 7; Einstellung "Vibration"; kein Versprechen, bis Geraetetest (Stufe A) vorliegt | E |
| P-57 | Ersatz: sichtbare Rueckmeldung sofort | unbekannt; Ziel unter 100 ms bis zur ersten sichtbaren Aenderung | - | Jeder Tipp zeigt in unter 100 ms eine Reaktion (Boden sinkt); im Studio messen, nicht schaetzen | E |

## 11. UX

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-58 | Kernhandlung in einem Tap | Claim/Kaufen in der Karte; mehrere Funde mit 1 Tap quittiert | 001/02, 003/03 | Kaufen und Einsammeln ohne Zwischenfenster; Bestaetigung nur bei teuren Kaeufen | B |
| P-59 | Mangel sagen und naechsten Schritt anbieten | Hilfetext ein Satz, Kontrast 10,9; Zaehler "0/5" 10 px ueber dem Knopf | 005/02 | "Dir fehlen $1,200" direkt am Knopf, daneben Weg zum Verdienen | B, Text D |
| P-60 | Gefahr rot und raeumlich getrennt | "Abandon" 60 px von "Claim" | 006/01 | Gefahr-Knoepfe (Verkaufen, Verwerfen) rot, mindestens 60 px Abstand, mit Bestaetigung | B (geschaetzt) |
| P-61 | Fortschritt: Leiste plus Zahl, Fuellung entspricht der Zahl | Fuellung 55 zu 57 Prozent; 10 Segmente 9 gefuellt; 5 Segmente bei kleinen Karten | 001/04, 006/02, 009/02 | Leisten mit Teilstrichen und Zahl; "noch X bis Y"; Stufenpunkte auf Upgrade-Karten | B |
| P-62 | Vorher und Nachher in einer Zeile | "50 nach 100"; "0 nach 2"; 182x55 Pillen mit Pfeil | 006/01, 009/02, 001/05 | "360 zu 440" mit gezeichnetem Pfeil in jeder Upgrade-Karte | B |
| P-63 | Freier und bezahlter Weg gleich gross nur, wenn der freie Weg gleichwertig ist | 183x55 beide (001/05); als Schwaeche gewertet in Zellen 04, 21 bis 24, 26 (zwei Wege fast gleich laut) | 001/05, Vorlage | Premium nie lauter als der freie Weg; Nutzen des Bezahlwegs in einer Unterzeile; kein Countdown-Zwang | B |
| P-64 | Zufallsgegenstaende zeigen die Wahrscheinlichkeit | 7 von 7 Tiles mit Prozent; 5 Tiles mit Dropraten | 002/05, 001/01 | Pflicht bei Zufallskaeufen (Odds sichtbar, PolicyService pruefen: Best-Practice "Paid random items") | B |
| P-65 | Neu-Plakette nur mit Grund und mit Zahl | Plakette ca. 14 px an 3 von 3 Reitern; rotes Ausrufezeichen am Shop (002/04) | 006/01, 002/04 | Rote Punkte nur bei echtem neuen Inhalt; verschwinden nach dem Ansehen | B |
| P-66 | Kaufdruck begrenzen | Gegenbeispiel: ca. 19 HUD-Elemente, gut die Haelfte Angebote (001/01); "LIMITED", Timer (002/05, 009/01) | 001/01, 002/05 | 0 Dauer-Angebote im HUD, kein Countdown-Zwang, Preise immer sichtbar; Eltern-Sicht pruefen | B |

## 12. Belohnung

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-67 | Ein einziger Knopf beendet den Fund-Bildschirm | 1 gruene Flaeche, 234x46 px | 003/03 | Collect mindestens 56 px und ueberspringbar nach 600 ms (Auftrag) | B |
| P-68 | Die Quote ist am Fund sichtbar | Plakette 100x28 px unter jeder Karte, "1 IN 40,000" | 003/03 | "1 in 500" mindestens 16 px, in Seltenheitsfarbe | B |
| P-69 | Mehrfachfund in einem Tap quittieren | 5 Funde, 1 Tap | 003/03 | Stapel-Enthuellung mit gemeinsamem Collect; Einzel-Flip nur beim seltensten | B |
| P-70 | Serie steigert den Ton, der Hoehepunkt ist doppelt so gross | Karten blau, violett, gold, Regenbogen; Hoehepunkt 295 zu 145 px = 2,0 | 001/02 | Tagesserie und Pass: Schlusskarte 2 mal Hoehe, Secret-Rand | B |
| P-71 | Wert ueber Groesse, Anzahl und Farbwanderung kodieren | Geschenke 1,28 mal breiter; Steine 1, 2, 3; Kartenfarbe nach Preis | 008/02, 009/01 | Mehr Wert = mehr Gewicht in Groesse oder Anzahl der gezeichneten Teile, nicht nur eine Zahl | B |
| P-72 | Zukuenftige Belohnungen sichtbar halten | 7 von 7 Tagen sichtbar | 001/02 | Tages- und Passleiste zeigt alle Stufen; das naechste Ziel markiert | B |

## 13. Seltenheit

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-73 | Seltenheit waechst in mehreren Kanaelen gleichzeitig | Schrift 29 auf 42 px (+45 Prozent); Rahmen 2 auf 6 px; Leuchten 0 auf 10 px | 003/03 | Je Stufe Groesse, Rahmen, Leuchten und Dauer des Oeffnens steigen; langsamer Glanzstreifen alle 4 bis 6 s erst ab Selten | B |
| P-74 | Seltenheit ist in mindestens 3 Kanaelen codiert | Kartenfarbe, Plakettenfarbe, Wort (007/01); Rahmen, Titel, Bild (003/03) | 007/01, 003/03 | Farbe PLUS Form der Eckmarke PLUS Wort (Gesetz: Kreis, Quadrat, Raute, Sechseck, Stern, Funke, Secret) | B |
| P-75 | Feste Farbfolge mit 6 Stufen, Filter in derselben Folge | Grau, Blau, Violett, Gold, Rot, Silber; 6 Filter je 168x44 | 001/03 | Unsere 7 Stufen als fester Satz mit 5-Stufen-Variablen; Farbenblind-Modus ueber Form | B |
| P-76 | Unbekanntes als Silhouette zeigen | 100 Prozent der gezeigten Karten schwarz auf Weiss | 004/03 | Sammlung: Luecken als Navy-Silhouette mit Fragezeichen-Plakette (gezeichnet) | Bg |
| P-77 | Sammelbonus in zwei Ebenen | "+5% je Gruppe", "+130% gesamt" | 004/03 | Sammlung zeigt Gruppenbonus und Gesamtbonus; Zahlen echt aus der Wirtschaft ziehen, nicht erfinden | B |

## 14. Barrierefreiheit

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-78 | Kontrast Text zu Flaeche mindestens 4,5 zu 1 (gross 3 zu 1), real gemessen | Referenzen Weiss zu Flaeche 1,0 bis 3,9; Lime 1,3 bis 1,8; Pastell-Claim 1,03 | 001, 008, 013, 014 | Jede Text-Grund-Kombination aus Variablen am gerenderten Bild messen; Navy-Grund gibt es kostenlos Kontrast | B (Ist), D (Ziel) |
| P-79 | Zustand nie nur ueber Farbe | Status als Text in Pille UND Randfarbe; Gegenbeispiel Locked gleich grell wie Claim; Schalter nur ueber Farbe (Zelle 29) | 005/03, 013/01 | Immer zwei Kanaele: Farbe + Form/Symbol/Wort; Schalter mit Griffposition | B |
| P-80 | Tippflaeche gross genug | Referenz 42 px bei 674 px Hoehe = 6,2 Prozent = rechnerisch 24 px am Handy | 001 | Mindestens 44 px (11,5 Prozent der Hoehe 381); Hauptknopf 56; kleine Elemente mit unsichtbarer Vergroesserung (Schalter 32, Haken 36, Regler 16 auf 44) | B (Ref), D |
| P-81 | Dringlichkeit braucht mindestens zwei Kanaele | Gegenbeispiel: 0 Kanaele (nur Text), Sanduhr in allen 12 Kacheln gleich | 016 | Zeit-Anzeigen: Zahl + Fuellstand + Farbe; kein Blinken, kein Zwangs-Countdown | B |
| P-82 | Reduzierte Bewegung und LowVfxMode sind Pflicht, Flaechen bleiben schoen | unbekannt, Quelle fehlt | - | Texturen aus im LowVfxMode, Verlauf und Kontur bleiben; Option "Reduzierte Bewegung" | E |

## 15. Leistung

| Nr | Aussage | Messwert | Quelle | Anwendung auf SCRAP TITAN | Beweis |
|---|---|---|---|---|---|
| P-83 | Ein Karten-Aufbau fuer alle Karten | 6 von 6 Karten gleicher Aufbau, Pitch 100 px | 003/02 | Eine Karten-Komponente (Modul in `src/client/ui`), Zustaende per Eigenschaft, nicht pro Karte neu gebaut | B |
| P-84 | Skin = nur Farbwerte tauschen, Raster bleibt | 3 Skins, gleiches Layout, Fenster S 78/78/42 Prozent | 008/01 | Tag/Nacht, Zone, Jahreszeit als Variablenmodus; keine zweite Fensterstruktur | B |
| P-85 | Instanzbudget je Fenster | unbekannt in den Referenzen (nicht messbar aus Bildern) | - | Ziel unter 400 Instanzen je offenem Fenster, hoechstens 40 gleichzeitige Tweens, VFX-Pools hoechstens 24; im Studio messen (Skill studio-pruefung) | E |
| P-86 | Textur und Glanz nur dort, wo sie Information tragen | 5 bis 15 Prozent Strukturkontrast, meist nur Band und Koerper | 014/02 | Gradienten und Streifen mit wenigen Frames, Kacheltextur nur ueber die erlaubten Asphalt-Dateien; Fallback im LowVfxMode | B, Anwendung D |
| P-87 | HUD-Element muss ohne UIScale-Bruch skalieren | Referenzen unbekannt (skalierte Videos) | - | Einheiten in Skalierung, nie feste Pixelwerte, die brechen; testen bei 750x381, 1920x477, 1080p, 2436x1125, iPad, 4K | E |

## Zaehlung und Abdeckung

- 87 Prinzipien in 15 Gruppen (Farbe 8, Form 6, Licht 6, Textur 4, Schrift 7, Symbole 7, Layout 9, Bewegung 5, Ton 3, Haptik 2, UX 9, Belohnung 6, Seltenheit 5, Barrierefreiheit 5, Leistung 5).
- Davon mit gemessenem Referenzwert (Beweis B oder Bg, teils mit Anwendungswert als Entwurf D): 75. Reiner Entwurf ohne Referenzmessung (Beweis E): 12 (P-48, P-50, P-51, P-52, P-53, P-54, P-55, P-56, P-57, P-82, P-85, P-87). P-49 hat einen gemessenen Boden (B), die Bewegung darauf ist Entwurf (D).
- Nicht messbar und bewusst offen: alle Zeiten, Kurven, Toene, Haptik, Instanzbudget. Sie werden in Welle 2 (`SYSTEM_V3.md`) als Entwurf mit Messplan festgelegt und erst im Studio gemessen.
- Widerspruch zu unseren Gesetzen: P-16 (Glanzpunkt) und P-33 (3 Toene) folgen dem Stilgesetz, nicht der Referenz.
