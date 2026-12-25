# ANALYSE REFERENZEN (UI-Gipfel, Welle 1)

Stand 25.12.2026. Zweck: herausfinden, was die besten Roblox-UI-Referenzen messbar besonders macht, damit SCRAP TITAN daraus Prinzipien (nicht Aussehen) uebernimmt. Die Prinzipien stehen in `docs/ui-neubau/PRINZIPIEN.md`. Einzelanalysen je Bild (12 Punkte, mit Messwerten) stehen in `docs/ui-neubau/analyse_teil/TEIL_1.md` bis `TEIL_4.md` (zusammen 2358 Zeilen). Diese Datei fasst sie zusammen.

## 1. Methode und Beweisstufe

- Material: 39 Slides aus 16 Produktvorschauen (builtbybit, nur angesehen, nichts gekauft oder geladen; `docs/ui-referenzen/INDEX.md`) plus die eigene Vorlage mit 30 Fenstern (`docs/ui-referenzen/00_eigene-vorlagen/`).
- Jedes Bild wurde von einem Agenten einzeln angesehen und mit Python gemessen (k-means-Farben, Flaechenanteile, WCAG-Kontrast, Kontur, Radius, Abstaende, Schrifthoehen). Vier Agenten, je ca. 11 Bilder.
- Beweisstufe der Messwerte: B (im Bild gemessen). Ich habe die Vergleichstabellen aller vier Teile gelesen und drei Farbwerte selbst nachgemessen: 005 Slide 1 Koerper `#25282E` (Agent: `#24252B`), 014 Slide 2 Koerper `#2A2A2A` (Agent: `#2A2A2A`), 001 Slide 1 Kopfband rot (Agent: `#E72155`, ich: `#DE2F4E` bis `#FE1878`, Verlauf). Eine volle Zweitmessung aller Werte habe ich NICHT gemacht (Stufe D fuer die Gesamtheit).
- Grenzen (ehrlich):
  - Alle Bilder sind Standbilder aus Videos, JPEG, 1536x674. Absolute Roblox-Pixelgroessen sind unbekannt; Vergleiche gehen nur ueber Verhaeltnisse oder Prozent der Bildhoehe.
  - Genauigkeit etwa +-2 px, Farben +-6 pro Kanal. Eckenradien, Schriftkontur und Schriftart sind teils GESCHAETZT (in den Teildateien markiert).
  - Animation, Ton, Haptik und Timing sind aus Standbildern NICHT messbar. Quelle fehlt. Ich erfinde dazu nichts (siehe Abschnitt 4, Frage 8).
  - 002 Slides 2 bis 4 sind Verkaufsblaetter mit 167x119-px-Thumbnails: nur grob verwertbar.
  - Die 30 Zellen der eigenen Vorlage sind 1200x600 (3-fach hochskaliert, weich). Layoutaussagen dort kommen aus Sichtung, nicht aus Pixelzaehlung.
- Korrektur zu `00_eigene-vorlagen/notizen.md` (gemessen): Zellen sind 1200x600 statt 400x200; Fensterbreite 38 bis 46 Prozent der Zelle statt ca. 50; Titelband ca. 12 Prozent der Fensterhoehe statt 15; Weiss auf Band 2,1 bis 2,8 zu 1 statt 2,9; Innenflaeche Navy `#0C1279` bis `#0E1966` (gesaettigter und heller als `#101030`).
- Rechtliches: Referenzen sind nur Inspiration fuer Prinzipien (Aufbau, Rhythmus, Proportionen, Gefuehl). Nichts wird nachgezeichnet, kopiert oder eingebaut.

## 2. Gesamttabelle (alle 39 Slides plus eigene Vorlage)

Werte GEMESSEN, sofern nicht (g) = geschaetzt. "Koerper/Bunt" = Anteile im Fenster (dunkel / neutral / bunt) oder 60-30-10 laut Teildatei. Eignung = 1 bis 10 fuer SCRAP TITAN (Agentenurteil).

| Bild | Zeigt | Dominant / Kopf | Anteile | Radius/Hoehe | Kontur relativ | Kleinste Schrift px | Eignung |
|---|---|---|---|---|---|---|---|
| 001/01 | Shop Kiste + Starter | Kopf #E72155 | 16/12/72 | 0.08-0.13 | Fenster 0.5%, Knopf 1.5% | 9-11 | 6 |
| 001/02 | Daily Rewards | Kopf #5CB6EC | 18/15/67 | 0.13 | 0.5% / 1.5% | 12 | 8 |
| 001/03 | Index | Kopf #439FEF | 29/18/53 | 0.09 | 0.5% / 1.5% | 13 | 8 |
| 001/04 | Season Pass | Kopf #F4B52C | 40/15/45 | 0.12 | 0.5% / 1.5% | 10-13 | 7 |
| 001/05 | Rebirth | Kopf #B82FD1 | 27/15/58 | 0.09 | 0.6% / 1.1% | 11-13 | 7 |
| 001/06 | Stock Shop | Kopf #E34360 | 33/18/50 | 0.10 | 0.5% / 1.5% | 11 | 8 |
| 002/01 | Collage 4 Fenster | je Fenster 1 Farbe | Market 61/14/25 | 0.12 (g) | 0.7% / ca. 4% | ca. 7 | 5 |
| 002/02-04 | Verkaufsblaetter | Grund #553ACB-#603AD9 | 57-76% Grund | n.m. | n.m. | ca. 6 (g) | 2-3 |
| 002/05 | Premium Shop | Kopf #7CBD4F | 27/17/56 | 0.13 | 0.5% / ca. 4% | ca. 7 | 6 |
| 003/01 | HUD Anime | UI #533A6F | UI ca. 26% (g) | Schraege 0.15 | 3.5% | 6 | 6 |
| 003/02 | Shop | #1E1E2B | 68 dunkel / 20 warm / 12 | Schraege 0.09 | 0.8% / 3% | 5 | 8 |
| 003/03 | Fund-Enthuellung | #210F2A | 75 / 25 | Schraege 0.04 | 2-6% | 11 | 7 |
| 004/01 | HUD hell | Himmel #0C9CF8 | Szene 86% hell | 0.09-0.16 | 4% | ca. 9 | 6 |
| 004/02 | Store | Kopf #F9C20B | 41/33/13/9 | 0.01 / 0.10-0.16 | 0.8% / 3-6% | ca. 9 | 5 |
| 004/03 | Index/Sammelbuch | #1C2E34 | 52/21/19/8 | 0.01 | 0.8% / 2% | ca. 10 | 7 |
| 005/01 | Pets | Koerper #25282E | 46 dunkel / 42 bunt | 0.03 / 0.13 | 3-6% | ca. 6 | 8 |
| 005/02 | Craft | #202127 | 43/36/21 | ca. 0.10 (g) | 3% | ca. 7 | 7 |
| 005/03 | Trade | #1E2226 | 50/25/25 | ca. 0.12 (g) | 2-4% | 6 | 7 |
| 006/01 | Upgrades+Quests | #0F0C0F | 65-69 dunkel | 0.13 | 1.7% | 4-5 | 6 |
| 006/02 | Milestones+Areas | #13160B | 67/17/16 | ca. 0.12 (g) | 1.5% (g) | 5 | 5 |
| 007/01 | Karten Seltenheit | #31573B | 75/11/14 | 0.037 / 0.5 Kapsel (g) | 2.1% | 12 | 5 |
| 007/02 | Kachelmenue | #19281D | 25/16/59 | ca. 0.10 (g) | 3.7% (g) | ca. 9 | 4 |
| 008/01 | Tagesgrid | #422BA6 | 82/5/13 | 0.25 Knopf (g) | 1.1% / 2.3% | ca. 8 (g) | 7 |
| 008/02 | Geschenk-Timer | #FEC325 | 56/16/28 | 0.22 Knopf (g) | 0.7% / 1.8% | 10 | 7 |
| 009/01 | Shop Wertstaffel | Wanne #161220 | 21/17/62 | 0.04-0.05 / 0.15 | 1.5% | ca. 7 | 8 |
| 009/02 | Upgrades | Rahmen #C7FA53 | 22/19/59 | 0.04 / 0.13 | 1.0% | 10 | 8 |
| 010/01 | Menuekacheln HUD | #636A7D | 54/34/12 | ca. 0.07 (g) | 3.6% | 13 | 8 |
| 011/01-02 | Ladebild | #415267 | 46-49 / 37-38 | Balken ca. 0.2 | keine | 9 / 18 | 6 |
| 012/01-02 | Icon-Pack | #FE3F70 / #C4DAE9 | 47/22/31 | n.a. | Icons 3-5% | 7 | 6 / 8 |
| 013/01 | Daily Rewards | orange 20.8% | kein 60-30-10 | 0-2 px eckig | 0.6% / 2.8% | n.m. | 8 |
| 013/02 | Trade Liste | grau 45% | - | 0-3 px | 0.8% / 3.2% | n.m. | 7 |
| 014/01 | Collage | Hintergrund blau 32.7% | - | Band 9-10 px, Karte 5 px | 1-3 px | 9 | 7 |
| 014/02 | Index | #2A2A2A 73% | 73 neutral / 11 Band | Band 0.16 | 0.6% | 7 | 7 |
| 015/01 | HUD Tabs | Blau 88.5% | Akzent unter 10% | Tab 12-14 px (g) | Tab 4 px | 4-7 | 8 |
| 016/01 | Timer | #0F0F13 72.7% | - | 9 px = 4.8% | 3.0% | n.m. | 6 |
| Eigene 30 | Fenster-Raster | Band #75D6EE nach #3AA3E0 | Navy #0C1279 | fast eckig | - | 8-12 in Zelle | - |

## 3. Die wichtigsten Zahlen quer ueber alle Bilder

- **Fensteraufbau in drei Teilen:** farbiges Kopfband 11 bis 17 Prozent der Fensterhoehe (001: 14-17, 004/02: 16, 013/02: 15.5, 014/02: 11, eigene Vorlage ca. 12), genau eine Kopffarbe je Fenster, darunter ein ruhiger dunkler Koerper (neutral S unter 10 bei 014; Helligkeit unter 32 auf 15 bis 60 Prozent der Flaeche bei 001/002; 43 bis 79 Prozent bei 003 bis 006), darauf wenige gesaettigte Farbtraeger (Saettigung 63 bis 94 Prozent, Helligkeit 86 bis 95 Prozent bei 003 bis 006).
- **Kontur ist das Lesbarkeitswerkzeug.** Weisse Schrift auf der Flaeche misst nur 1,0 bis 3,9 zu 1 (Lime 1,3 bis 1,8; Hellblau 1,6 bis 2,0; Pastell-Claim-Knopf 008/01: 1,03), mit dunkler Kontur 12 bis 20 zu 1. Das ist bei fast allen Referenzen so (001, 003, 004, 007, 008, 009, 013, 014, 015). Konturdicke: Fenster 0,5 bis 0,8 Prozent der Breite (4 px), Knoepfe und Karten 1,5 bis 4 Prozent der Breite bzw. 3 bis 6 Prozent der Hoehe, Icons 3 bis 5 Prozent der Symbolbreite (012: Median 2 px auf 64 px, eher Untergrenze), Text 2 bis 3 px (oder 13 bis 15 Prozent der Schrifthoehe bei 009).
- **Tiefe ohne weichen Schatten:** am Fensterrand ist kein Schattenabfall messbar (001). Tiefe entsteht aus Kontur + vertikalem Verlauf (hell oben, satt unten; 35 bis 45 Prozent Helligkeitsabfall im Knopf bei 003, ca. 35 Prozent bei 001) + dunkler Unterkante (009: Karte 3 px Kontur plus 6 bis 7 px Lippe, Knopf 2 px plus 4 bis 5 px; Lippe = 2 bis 2,5 mal Kontur) + diagonalen Lichtbalken.
- **Hero-Prinzip:** das wichtigste Element ist 2 bis 3,2 mal groesser als das naechste (001/01 Kiste 125 zu 45 px = 2,8; 002/05 88x105 zu 44x44; 009/01 118.000 zu 36.400 px2 = 3,2; 013/01 Schlusskarte 2,4 mal Flaeche). Wichtigste Zahl 2,5 bis 4,2 mal so hoch wie die kleinste Schrift (003/01 25 zu 6 px = 4,2; 015 37 zu 15 px = 2,5; 007/02 25 zu 9-11).
- **Raster:** ein einziger Abstandswert in beiden Achsen (008: 8 px = 8,5 Prozent Kachelbreite; 009: 14 bis 15 px; 003/02: Pitch 100 px, Luecke 7 bis 10 px; 003/01: 60 px Pitch, 3 px Luecke). 4er- oder 8er-Raster ist an den skalierten Videobildern selbst NICHT ablesbar (unbekannt).
- **Textur:** leise. Noppenraster 12,5 px Wiederholung, ca. +-5 Prozent Helligkeit (001); 21 bis 22 px (005); Kopfband-Muster 6 px (003); 014/02 Koerper 15 Prozent, Band 5 Prozent. Immer symmetrisch, regelmaessig.
- **Zustaende stecken im Material:** deaktiviert = grau ohne Glanz (005/02, Helligkeitsabstand ca. 0,4), gesperrt = Schloss (003/01), besessen = graue Plakette statt Preis (003/02), unbekannt = Silhouette (004/03), abgeholt = Helligkeit V 43 statt 100 (008/01).
- **Seltenheit waechst in mehreren Kanaelen:** 003/03 Schrift +45 Prozent (29 auf 42 px), Rahmen 2 auf 6 px, Leuchten 0 auf 10 px; Farbe wiederholt sich an 3 Stellen je Karte (Rahmen, Titel, Bild); 007/01 dreifach kodiert (Kartenfarbe, Plakette, Wort). Feste Folge in 001: Grau, Blau, Violett, Gold, Rot, Silber.
- **Fortschritt:** Fuellung entspricht der Zahl (001/04: 55 zu 57 Prozent; 001/05: 56 Prozent). 10 Segmente zeigen "fast fertig" besser als glatte Leiste (006/02: 9 von 10; 009/02: "Lv 0/10", bei kleineren Karten 5 Segmente). Vorher > Nachher in einer Zeile (001/05 mit Pfeil, 006/01 "50 > 100", 009/02 "0 > 2" in Gruen).
- **Schwaechen, die wir NICHT uebernehmen (wiederkehrend):** kleinste Schrift 4 bis 11 px (0,6 bis 1,6 Prozent der Bildhoehe), Tap-Ziele ca. 42 px bei 674 px Bildhoehe (auf dem Handy rechnerisch ca. 24 px), 30 und mehr gleichzeitige Ziele (001: ca. 12 im Fenster + 19 im HUD), Dauer-Kaufdruck und Verknappung (Starter Pack, X2, "LIMITED"), Regenbogen ohne Ruhepunkt (001: 5 Farbfamilien je 11 bis 17 Prozent), Gesperrt so grell wie Aktiv (013/01 S 98 gegen 96), uneinheitliche Zahlenformate (004/01 Komma und Punkt gemischt), Zeit nur als Text ohne Farbe oder Fuellstand (016), Glyphen im Text (Mittelpunkt, Strich; bei uns verboten).
- Unser Massstab dagegen: kleinste Schrift 14 px bei 381 px Handyhoehe = 3,7 Prozent der Bildhoehe (Referenzen im Mittel ca. 1,3 Prozent). Tippflaeche 44 px = 11,5 Prozent der Hoehe (Referenzen ca. 6 Prozent).

## 4. Die zehn Fragen quer beantwortet

**1. Hierarchie.** Alle guten Fenster fuehren in drei Schritten: Sekunde 1 Kopfband + Hero-Objekt, Sekunde 2 die Hauptaktion (ein Knopf, die einzige gruene bzw. lime Flaeche: 004/02, 008/02, 013/01, 015 Strahlenkranz um genau einen Knopf von vieren), Sekunde 3 der Rest. Die besten Fenster haben wenige konkurrierende Ziele: 010 HUD maximal 8 Bausteine im Ruhezustand, 001/05 Rebirth nur 8 Elemente ohne Scrollen, 011 Ladebild unter 1 Prozent der Flaeche (0,5). Groessenverhaeltnis wichtigstes zu unwichtigstem Element 2 bis 3,2 (Flaeche) bzw. 2,5 bis 4,2 (Schrifthoehe). Schwach: 001/01 mit ca. 31 Zielen gleichzeitig.

**2. Farbe.** 60-30-10 gibt es in Reinform kaum; die Funktion ist gleich: ein ruhiger Grund traegt die Flaeche (Navy/Dunkelgrau 43 bis 79 Prozent bei 003 bis 006, neutral 73 Prozent bei 014/02, ein Blau 88,5 Prozent bei 015), Farbe nur als Information. Die Farbkanaele: Zustand (grau/lime/rot), Funktion (014: Bandfarbe gruen Belohnung, rot Gefahr, blau Katalog), Seltenheit (6 feste Stufen), Geld (Lime/Gold, 015: Kontrast 7,4 zu Grund, Konturschwarz 14,6), Bezahlweg (Violett/Magenta getrennt vom Gruen, 001, 003/02). Regenbogen-Fenster (001/01) verlieren den Ruhepunkt. 008/02 nutzt Komplementkontrast statt Helligkeitskontrast (Fenster warm H 29 bis 52, Inhalt kuehl H 183 bis 256). Kontrast Weiss zu Flaeche ist fast immer unter 4,5; wir muessen auf Navy-Grund besser liegen.

**3. Form.** Fensterecken fast eckig (Radius 0,01 bis 0,04 der Hoehe; 001: 2 bis 3 px), Knoepfe 0,08 bis 0,16 der Hoehe (Ausreisser 008: 0,22 bis 0,25 mit Pillenform), Karten 0,03 bis 0,05. Kontur Fenster 0,5 bis 0,8 Prozent der Breite, Knopf 1,5 bis 4 Prozent. Kopfband 11 bis 17 Prozent. Schliessen-Knopf quadratisch und gross (004/02: 68x68 px mit 4 px Kontur; 013/02: 83x83 im Band). Karten-Seitenverhaeltnis Zeile 3,2 bis 4,6 zu 1 (001/01), Zeilenkarte 560x150 (001/06). Detailtafel 22 Prozent Breite (004/03), Kategorieliste zu Inhalt 30 zu 70 (006/02).

**4. Licht und Material.** Licht von oben; Objekte hell oben, satt unten, dunkle Unterkante; Glanz als Lichtbalken diagonal im oberen Drittel (001, 009); bei Icons Glanz als hellere Facette, nicht als weisser Punkt (012: 0 bis 2 weisse Pixel in 40 Icons); 5 bis 8 Toene je Objekt statt weicher Verlaeufe bei Icons (012). Material wirkt wie glaenzender Kunststoff/Gummi (001, 009) oder Karton/Pappe (003); Blech als Material kommt in den Teilanalysen nirgends vor (nicht gesondert geprueft, Stufe D); es waere unser Alleinstellungsmerkmal. Aussenschatten fehlen; Kontur und Lippe ersetzen sie. Eine Ausnahme: dunkle halbtransparente Koerper lassen die Welt durchscheinen (001, 002, 010: Platte V 31 bis 44 gegen Szene 55 bis 88).

**5. Textur.** Sehr leise, regelmaessig, symmetrisch: Noppen 12,5 px (001) bzw. 21 bis 22 px (005) Rasterperiode bei +-5 Prozent Helligkeit; Kopfband mit 6-px-Punktraster (003); 014/02 Koerper 15 Prozent, Band 5 Prozent Strukturkontrast; diagonale Lichtbalken 20 bis 60 px breit bei geringer Deckkraft. Strahlenfaecher hinter dem Fund statt Schatten (001/03; 003/03; 015 Strahlenkranz um einen Knopf). Nieten, Kratzer oder Rost werden in den Teilanalysen nicht als Textur genannt (nicht gesondert gesucht, Stufe D): hier waere Platz fuer unseren Stil.

**6. Typografie.** Sehr fette runde Grotesk, weisse Fuellung, dunkle Kontur, kleiner Schlagschatten nach unten. Stufen 001/01 (Grossbuchstabenhoehe): Titel 27, Geld 36, Paketname 17, Preis 17, Tile-Name 11, Unterzeile 9 bis 11 (Verhaeltnis 3,0 : 1,9 : 1,2 : 1). Zahlen: "$572,831" mit Tausenderkomma, K/M/B bei grossen Werten ("$1.3B"), "x1" fuer Mengen, Zeit als MM:SS ohne Verlaengerung (008/02), Vorher > Nachher in Gruen; Zuwachs wird bei 001 nicht hervorgehoben, bei 003/01 mit "+95 Prozent" und Serien-Flamme. Einheit beim Wert und Singular beachten (016: "1 HOUR"). Durchgehend 14 px oder mehr hat nur das Ladebild 011/02 (kleinste Schrift 18 px, aber nur ein Wort); alle Fenster haben irgendwo Text unter 14 px (4 bis 13 px).

**7. Ikonografie.** 012 gemessen: eine Konturfarbe (Dunkelblau `#081535` bis `#0F1330`), 3 bis 5 Prozent der Symbolbreite, 5 bis 6 Toene, Icon fuellt 83 Prozent der Rasterzelle (64 von 77 px), Breitenstreuung hoechstens ca. 13 Prozent, Licht von oben links (g), Sticker-Rand hell um dunkle Kontur (3 px, 1,4 Prozent). 007/01: Icon 75 Prozent der Karteninnenbreite. Symbole auf Plaketten: gedaempfte Platte (S 40 bis 60, V 38 bis 50) und gesaettigtes Symbol (S ueber 80), damit das Symbol vor der Platte steht (003/01). 001/02 Hero-Icon ragt im Kopf ueber den Rahmen (ca. 25 bis 35 Prozent der Kopfhoehe).

**8. Animation.** Aus Standbildern NICHT messbar: "unbekannt, Quelle fehlt". Indizien am Standbild (keine Belege): Strahlenfaecher und Lichtbalken deuten auf Glanz- oder Rotationsanimation (003/03, 001/03), angeschnittene letzte Karten laden zum Scrollen ein (001/03: Reihe 3 zu ca. 40 Prozent sichtbar; 004/02: 40 Prozent), 016 zeigt Zeitstufen als Kacheln (12 h, 6 h, 1 h, 15 min, jetzt), nicht als Bewegung. Alle Zeiten, Kurven und Ueberschwingwerte in der Bewegungssprache (SYSTEM_V3, Welle 2) sind daher unser eigener Entwurf, kein Referenzmesswert.

**9. UX.** Taps bis Kernhandlung: 1 (Claim/Kaufen direkt in der Karte; 003/03 mehrere Funde mit einem Tap quittieren). Immer sichtbar: Geld (groesste Schrift im HUD: 010 31 px zu 13 px), Menuekacheln mit Beschriftung auf dem Symbol (004/01: Kachel 74 px, Text 16 px), Zaehlerplaketten fuer Neues (006/01: 3 von 3 Reitern, ca. 14 px). Fortschritt: Leiste + Bruchzahl, Segmente. Mangel: Hilfetext sagt die Voraussetzung in einem Satz (005/02, Kontrast 10,9); Gefahraktion rot und raeumlich getrennt (006/01 "Abandon" 60 px von "Claim"). Gelegenheit: Dropraten sichtbar (001/01 5 Tiles; 002/05 7 von 7 Tiles mit Prozent), Quote im Fund ("1 IN 40,000", 003/03). Kaufdruck: in den meisten Referenzen hoch (Dauerangebote, Timer, Verknappung); fair sind 001/05 (freier und bezahlter Weg gleich gross, Nutzen in einer Unterzeile), 009/02 (eine Preisfarbe fuer alle Upgrades), 002/05 (Odds Pflicht). Daumenzone: Hauptaktion ist das groesste Ziel (004/01: Spring-Kreis 130 px, Angriff 85, Rest 70). Absolute Daumenwerte sind unbekannt.

**10. Emotion.** Gier durch sichtbare Dropraten und "Value"-Marken; Neugier durch Silhouetten (004/03: 100 Prozent der gezeigten Karten schwarz) und Fragezeichen-Slots; Stolz durch Vorher/Nachher in Gruen und Zaehler im Titel (014/02 "(5/20)"); Ordnung durch gleiches Raster; Spannung durch angeschnittene Reihen, "ACCEPTED" bei der Gegenseite (005/03) und Seltenheitsquote. Mittel sind immer konkret: Groesse, Saettigung, Anzahl, Farbwanderung (Geschenke 1,28 mal breiter, Steine 1 bis 3 nach Preis, Kartenfarbe nach Wert bei 009/01).

## 5. Die eigene Vorlage (30 Fenster)

Konstanter Rahmen in allen Zellen: 3 Tabs oben mittig, Icon-Raster links, Geld unten links, Hotbar mit 9 Slots, Geschenkitems rechts. Titelband in 25 der 27 Fenster mit Band identisch (Verlauf `#75D6EE` nach `#3AA3E0`, Mittel `#56BBEC`, ca. 12 Prozent der Fensterhoehe, Icon links, rotes X rechts); 05 und 26 mit Regenbogen als Sonderfall. Innenflaeche Navy `#0C1279` bis `#0E1966`. Hauptknopf Lime `#97DB45` in ca. 22 bis 24 von 30 Zellen, Premium Magenta/Lila, Gesperrt/Gefahr Orange-Rot. Wiederkehrende Schwaechen: Text in Slots und Zeilen 8 bis 12 px (bei 1200 px Zellbreite, am Handy unlesbar), abgeschnittene Karten (02, 07, 08, 10, 18), rote Warntexte ueberlappen den Rand (21 bis 23), zwei Wege fast gleich laut (04, 21 bis 24, 26), Titelband Weiss darauf nur 2,1 bis 2,8 zu 1, Seltenheit nur im Textetikett (10). Die Vorlage ist fuer uns eine Funktionsliste (30 Fensterarten), keine Stilvorlage.

## 6. Fazit: der gemeinsame Kniff in fuenf Saetzen

1. Ein ruhiger dunkler Koerper, darauf pro Zustand genau ein gesaettigtes, grosses Element.
2. Eine einzige durchgehende Konturregel (dunkle Kontur um alles, auch um Schrift), die Lesbarkeit und Familienzusammenhalt liefert, wo Flaechenkontrast schwach ist.
3. Tiefe aus Verlauf, Unterkante, Lippe und Lichtbalken, nicht aus weichen Schatten.
4. Zustand, Seltenheit und Fortschritt als feste, mehrkanalige Codes (Farbe + Form/Groesse + Wort).
5. Ein Abstandswert, ein Karten-Raster, ein Preisplatz je Fenster.

Wo SCRAP TITAN besser sein muss: Mindestschrift 14 px (3,7 Prozent der Handyhoehe), Mindestkontrast 4,5 zu 1 schon auf dem Navy-Grund statt nur ueber die Kontur, Tippflaeche 44 px, kein Dauer-Kaufdruck, Zustaende nie allein ueber Farbe, Material Blech statt Plastik, Textur (Nieten, Kratzer) als eigenes Merkmal. Die Prinzipien dazu stehen in `PRINZIPIEN.md`.

## 7. Offen / unbekannt

- Echte Bewegungswerte (Dauern, Kurven, Ueberschwingen) der Referenzen: Quelle fehlt (nur Standbilder). Bewegung wird in Welle 2 als Entwurf mit Messplan im Studio spezifiziert.
- Ton und Haptik der Referenzen: nicht erfassbar.
- Absolute Pixelgroessen im Roblox-Original, echte Daumenzonen: unbekannt; zu pruefen am echten Handy (Stufe A, steht in `docs/qualitaet/nutzer-tests.md`).
- Zweitmessung aller Werte: nicht gemacht (nur Stichproben, siehe Abschnitt 1).
- Gemini-Ergebnisse (20 Pakete in `docs/ui-neubau/gemini_ergebnisse/`) wurden hier nicht neu analysiert; ihr Stilgesetz steht in `NACHBAU_AUFTRAEGE.md`.
