# TEIL 2: Analyse UI-Referenzen 003 bis 006 (11 Bilder)

Stand: 25.12.2026, Welle 1 (nur Analyse, nichts im Spiel geaendert).
Quelle: C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\ (Bildschirmfotos von Produktvorschauen, je 1536x674 JPG). Es wurde kein Bild kopiert.

## Methodik und ehrliche Grenzen

- Jedes Bild wurde einzeln angesehen; Details wurden mit Python (PIL, numpy, scikit-learn k-means, scipy) ausgeschnitten, 2x bis 3x vergroessert und nochmals angesehen.
- GEMESSEN (Python) heisst: aus Pixeln berechnet. Boxen fuer Text, Knoepfe und Karten habe ich von Hand gesetzt; Texthoehen und Laengen sind deshalb +-2 px, Kontur- und Radiuswerte +-1 px (JPEG-Unschaerfe, Videovorschau). GESCHAETZT heisst: am Bild beurteilt, nicht berechnet.
- Alle Pixelwerte beziehen sich auf das Vorschaubild, nicht auf echte Roblox-Pixel. Die Vorschau (Szene) ist je Bildreihe verschieden gross: Reihe 003 = 1180 x 594 px, Reihe 004 = 1422 x 674 px, Reihe 005 und 006 = 1024 x 512 px (Hoehe H). Zum Vergleich unter den Reihen werden Groessen auch in Prozent von H angegeben.
- Kontrast: WCAG-Formel, Text = Mittel der hellsten 10 Prozent der Pixel im Textfeld, Grund = Mittel der dunkelsten 40 Prozent im selben Feld. Bei Text mit dunkler Kontur ist der Grund also die Kontur; der echte Grund hinter der Kontur kann abweichen.
- Flaechenanteile (60-30-10) sind Farbfamilien-Anteile im Fensterausschnitt: dunkel = Helligkeit V unter 30 Prozent, grau/weiss = Saettigung unter 18 Prozent, sonst Farbton-Gruppe. Bei HUD-Bildern dominiert die 3D-Szene; dort steht eine eigene Aussage.
- Animation: alles sind Standbilder. Der Mauszeiger ist in jedem Bild sichtbar (Aufnahme einer laufenden Vorschau), was nur zeigt, dass es Hover-Interaktion geben kann, nicht wie sie aussieht.
- Die grossen Ziffern "1/3", "2/3" in Reihe 006 sind Folien-Nummern des Produkts, kein UI.

---

# BILDREIHE 003: anime-ui-pack-24-screens

## 003 / slide_01.jpg

Pfad: docs/ui-referenzen/003_anime-ui-pack-24-screens/slide_01.jpg
Zeigt: HUD (Hauptanzeige) ueber 3D-Szene bei Sonnenuntergang: links Waehrung plus 8 Menue-Kacheln (2x4), oben Lebens- und Gegnerbalken, rechts Serien-Zaehler und drei Angebote, unten Faehigkeitsleiste, Erfahrungsbalken, drei Kauf-Schnellknoepfe.
Eignung fuer SCRAP TITAN: 6 von 10 (Aufbau der Gruppen gut uebertragbar; Palette violett/rosa und die Dichte passen nicht; zu viele Angebote).

1 Hierarchie
- Sekunde 1: die grosse cremefarbene Geldzahl im gruenen Feld oben links (Ziffernhoehe 25 px, GEMESSEN) und die Serien-Zahl rechts "X19" (ca. 30 px, GESCHAETZT). Sekunde 2: die 2x4-Kachelgruppe links (Kachel 57 x 57 px, GEMESSEN). Sekunde 3: Erfahrungsbalken und "POWER"-Zahl unten Mitte (Zahl 17 px hoch inkl. Blitz, GEMESSEN).
- Konkurrierende Elemente: ca. 31 (GESCHAETZT, gezaehlt: 10 links, 5 oben, 4 rechts, 12 unten). Das ist viel; der Blick entscheidet nur durch Farbe und Groesse, nicht durch Reduktion.
- Groesse: Geldzahl 25 px gegen kleinste Schrift (Rate "pro Sekunde") 6 px = 4,2 zu 1 (GEMESSEN). Kachel 3249 px2 gegen Geldfeld 177 x 47 = 8319 px2 = 2,6 zu 1.

2 Farbe
- Szene dominiert: Rot/Rosa-Familie 57,8 Prozent, Orange 14,0, Violett 9,0, dunkel 7,5 (GEMESSEN). Mittlere Helligkeit 65, Saettigung 44 Prozent. UI-Flaeche nur ca. 26 Prozent der Szene (Summe der Bounding-Boxen, GESCHAETZT, obere Grenze).
- UI-Plattenfarben (GEMESSEN, k-means je Kachel): Violett #533A6F, Orange-Braun #7B553B, Gruen #30613D, Blau #485B83, Stahlblau #38597A, Bordeaux #782D3D, Graugruen #50504A, Pflaume #5F4068. Alle Platten sind gedaempft (Saettigung 40 bis 60, Helligkeit 38 bis 50 Prozent); die Symbole darauf sind viel saettigter (Saettigung ueber 80) und springen dadurch vor.
- Akzente: Geld-Gruen #529159 / #335C46, Erfahrung Violett #B185F2, Leben Rosa #E1869B, Gold #DDB056.
- Kontraste (GEMESSEN): Geldzahl 16,1 zu 1, "5.13M POWER" 16,1, Kachelbeschriftung 10,5 bis 12,2, Rate "pro Sekunde" 8,3, kleinste Zeile Gegner-Lebenspunkte 6,5. Alles ueber 4,5.
- Farbe als Information: Gruen = Geld, Violett = Erfahrung/Level, Rosa = Leben, Kachelfarben nur zur Unterscheidung (keine Seltenheit). Angebote sind farbcodiert: Violett "2X POWER", Gruen "2X COINS".

3 Form
- Kacheln mit zwei abgeschraegten Ecken (oben rechts, unten links) statt Rundung; Schraege ca. 8 bis 9 px bei 57 px Kante = 15 Prozent (GESCHAETZT am Ausschnitt). Balken laufen mit schraegen Enden. Radius/Hoehe fuer runde Ecken: nicht vorhanden.
- Kontur dunkel, 2 px (GEMESSEN, +-1) = 3,5 Prozent der Kachelbreite; Balken 2 px bei 23 px Hoehe = 9 Prozent.
- Raster: Kachel-Abstand (Pitch) 60 px, Luecke 3 px = 5 Prozent der Kachel (GEMESSEN). Zwei Spalten, vier Zeilen.
- Proportionen (GEMESSEN aus Boxen): Kachel 1,0 zu 1; Geldfeld 3,8 zu 1; Erfahrungsbalken ca. 17 zu 1; Lebensbalken oben ca. 10 zu 1; Schnellknopf "+15M" 3,9 zu 1.

4 Licht und Material
- Licht von oben: Kachel "SHOP" Helligkeit oberer Rand 0,52, Mitte 0,45 bis 0,53, unterer Rand 0,19 (GEMESSEN, Zeilenmittel). Knopf "+15M": oben 0,70, Mittelteil 0,60 bis 0,66, unteres Drittel 0,35 bis 0,46, unterste Kontur 0,13: Verlauf von hell nach dunkel um 35 bis 45 Prozent von oben nach unten.
- Glanzlicht: duenne helle Kante oben; Innenschatten fehlt; Aussenschatten als dunkle Kontur plus weicher Schlagschatten unter Schrift (Ansicht am Ausschnitt).
- Material: wirkt wie lackierter Kunststoff/Emaille mit dunkler Fassung; Symbole wie Sticker mit weisser Innenkontur. Tiefe entsteht durch Kontur, Verlauf und Schlagschatten, nicht durch echte Schatten.

5 Textur
- Auf den Kachelplatten feines Punktmuster, kaum sichtbar; Fensterkoerper (siehe Bild 2) zeigt Rastermuster mit nur 7 Prozent Kontrast (an der JPEG-Rauschgrenze, GEMESSEN). Auf dem Geld-Feld sichtbares Punktraster (gruen auf dunkelgruen), Periode nicht sicher messbar.

6 Typografie
- Charakter: kursive, kondensierte Comic-Grotesk (Superhelden-Stil), nur Grossbuchstaben bei Etiketten.
- Gewichte: Zahlen extra fett; Etiketten fett. Kontur dunkel 1 bis 2 px plus Schlagschatten. Buchstabenabstand eng (GESCHAETZT).
- Stufen (Hoehe GEMESSEN): Geldzahl 25 / "POWER" 17 / Knopfzahlen 15 / Kachelname 9 bis 10 / Rate und Prozent 6 bis 7. Verhaeltnis grosst zu kleinst 4,2.
- Zahlenformat: K/M-Kuerzel ("147M", "+60M", "5.13M"), Tausendertrennung mit Komma bei Lebenspunkten ("8,599 / 10,000"), Zuwachs mit Plus ("+1.90M / sec", "+15M") in eigenen Schnellknoepfen. Zuwachs ist durch Plus und Farbfeld hervorgehoben.

7 Ikonografie
- Gezeichnete 3D-Cartoon-Symbole mit dicker dunkler Aussenkontur und Innenlicht (Geldbuendel, Einkaufstasche, Pfeile, Planet, Geschenk, Schriftrolle, Medaille). Detailgrad mittel bis hoch, jedes Symbol hat ein dominantes Detail in einer zweiten Farbe.
- Groesse relativ zur Kachel: Symbol ca. 60 bis 65 Prozent der Kachelhoehe (GESCHAETZT); Beschriftung als untere Zeile. Kleine Zusatzplakette (Zahl 6 als rosa Stern, "NEW" als Band) hangt an der Ecke.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Indiz: Serien-Zaehler "X19" mit Flamme und Prozent-Streifen deutet auf einen pulsierenden Zaehler hin; nicht belegt.

9 UX
- Taps bis Kernhandlung: Faehigkeit "M1" 0 zusaetzliche Taps (immer sichtbar); Shop oeffnen 1 Tap, Angebot kaufen 1 weiterer Tap (2 gesamt; plus Systemabfrage). Kauf-Schnellknoepfe "+15M/+60M/+250M" je 1 Tap.
- Daumenzone (Landscape-Handy, GESCHAETZT): Menue links Mitte (linker Daumen), Angebote rechts Mitte, Faehigkeiten unten Mitte; nichts in der Ecke unten rechts.
- Immer sichtbar: alles; nichts versteckt. Fortschritt: Erfahrungsbalken mit Zahlen; Mangel: gesperrte Faehigkeit mit Schloss und "LV 30/LV 40"; Gelegenheit: "NEW"-Band, Zahl-Plakette 6 an "UNITS"; Dringlichkeit: Countdown "27:01" am Startangebot.
- Kaufdruck: hoch (drei Angebote gleichzeitig, "ONE TIME!", Countdown, "ONLY 99").

10 Emotion
- Gier und Fortschritt: grosse Geldzahl mit Rate, Serien-Flamme, Prozent-Hervorhebung (+95 Prozent). Mittel: Zahlengroesse, Farbe Gruen/Gold, Zuwachs-Plus.

11 Prinzipien-Kandidaten
- Eine Zahl ist mindestens 4 mal so hoch wie die kleinste Zeile | 25 px gegen 6 px = 4,2 zu 1 | gemessen
- Plattenfarbe gedaempft (S 40 bis 60, V 38 bis 50), Symbol saettigt (S ueber 80): Symbol steht vor Platte | gemessen
- Menuegruppe als Raster mit festem Pitch und kleiner Luecke | 60 px Pitch, 3 px Luecke = 5 Prozent | gemessen
- Verlauf hell oben, dunkel unten gibt Koerper | 35 bis 45 Prozent Helligkeitsabfall im Knopf | gemessen
- Gesperrtes ist sichtbar gesperrt (Schloss plus Level-Zahl) | Platte grau-blau, 2 Slots | geschaetzt

12 Schwaechen, nicht uebernehmen
- 31 Elemente, drei Dauer-Angebote rechts: Kaufdruck zu hoch, Konflikt mit Fairness-Gesetz.
- Kleinste Schrift 6 px = 1,0 Prozent von H, unter unserer Mindestgroesse (14 px).
- Kursive, schraege Schrift und Schraegkanten erschweren das Lesen auf kleinen Handys; Abschraegungen nicht als Aussehen kopieren.

---

## 003 / slide_02.jpg

Pfad: docs/ui-referenzen/003_anime-ui-pack-24-screens/slide_02.jpg
Zeigt: Fenster "Shop": orangefarbenes Kopfband mit Symbol, drei Reiter, sechs Karten (2 Spalten x 3 Zeilen) mit Symbol, Titel, Beschreibung, Preis-Plakette, Geschenk-Knopf, Schliessen-Knopf.
Eignung fuer SCRAP TITAN: 8 von 10 (orange Kopf, dunkles Fenster, Karten mit Farbtoenung, klare Preis-Plakette passen sehr gut).

1 Hierarchie
- Sekunde 1: Kopfband "SHOP" (Hoehe 35 px, orange auf dunklem Fenster, GEMESSEN). Sekunde 2: die sechs Karten als Block; die farbigen Symbolkacheln links jeder Karte. Sekunde 3: Preise rechts (Plakette violett mit Muenzzeichen).
- Konkurrierende Elemente: Kopf, 3 Reiter, 6 Karten mit je Symbol, Titel, Text, Preis, Geschenk = ca. 40 kleine Teile, aber nach Karten gruppiert (6 Gruppen). Gruppierung macht es lesbar.
- Groesse: "SHOP" 35 px gegen Kartentext 5 px = 7 zu 1; Kartentitel 14 px gegen Beschreibung 5 px = 2,8 zu 1 (GEMESSEN).

2 Farbe
- Fenster (GEMESSEN): dunkel-kalt dominiert: dunkel 37,1 + Violett 16,7 + Blau 14,3 = 68 Prozent; warm (Rot, Orange, Gelb) 20 Prozent; Gruen 4,7; Weiss/Grau 7,0. Naeherung 60-30-10: 68 dunkelkalt / 20 warm / 12 Rest.
- Dominant #1E1E2B (35,4 Prozent), #2C306D (24,0), #5A3233 (20,4). Akzent Orange #D5933C (6,4), Weiss #D8CFD0 (5,2). Mittlere Saettigung 59, Helligkeit 41 Prozent.
- Kartengrund je Karte nach Farbton, dunkel getoent (GEMESSEN): Schaden #531731 (Bordeaux), Glueck #1B3468 (Blau), Boss #572C1D (Braun), Muenzen #1B4B2C (Gruen), Power #341F64 (Violett), Server #1D3565 (Blau). Alle V 29 bis 41, S 63 bis 74 Prozent. Kopfband #DAB983 / Orange, Reiter aktiv #DAB983 Orange gegen inaktiv #3B325E Violett.
- Kontrast (GEMESSEN): Kartentitel 17,4 zu 1, Beschreibung 12,9, Reiter aktiv 12,1, inaktiv 13,6, Preis-Zahl 11,9, "OWNED" 7,5.
- Farbe als Information: Gruen-Karte = Besitz (Plakette "OWNED" ersetzt den Preis, grau mit Haken); sonst ist die Kartenfarbe Dekoration. Preis immer in derselben Violett-Plakette: Geld ist an der Form erkennbar, nicht an der Kartenfarbe.

3 Form
- Fenster: Rechteck mit abgeschraegten Ecken, aussen 3 bis 4 px dunkle Kontur (GEMESSEN, 0,8 Prozent der Fensterhoehe). Seitenverhaeltnis Fenster 648 x 435 = 1,49 zu 1. Kopfband 300 x ca. 60 px, mit Zackenkante rechts (Schmiss-Effekt). Reiter als Trapeze.
- Karten (GEMESSEN): 298 x 93 px, 3,2 zu 1; Luecke horizontal 10 px, vertikal 7 bis 8 px; Pitch 100 px vertikal. Kartenschraege ca. 8 bis 9 px = 9 Prozent der Hoehe.
- Symbolkachel ca. 60 x 60 px (1,0 zu 1), Preisplakette 77 x 25 px (3,1 zu 1). Kontur der Plaketten 2 px.

4 Licht und Material
- Licht oben links bis oben: Reiter aktiv Zeilenmittel 0,76 oben, 0,62 bis 0,74 Mitte, 0,28 bis 0,50 unten, dann heller Fusssteg 0,83 bis 0,93 (GEMESSEN). Preis-Plakette: oben 0,63, Mitte 0,59, unten 0,22 (dunkel). Karten selbst fast flach (Mittelwert 0,10 bis 0,35).
- Kantenlicht: dunkles Fenster hat helle Innenkante; Reiter und Plaketten tragen helle Oberkante und dunkle Unterkante. Aussenschatten: dunkle Unterkante der Plakette.
- Material: bedruckter Karton/Kunststoff im Comic-Stil; das Kopfband mit Rasterdruck wirkt wie gedrucktes Papier mit Zackenrand. Tiefe: Unterkantenschatten, Konturen, ueberlappende Elemente (Symbol ragt aus Kopfband).

5 Textur
- Kopfband: Punktraster, Periode 6,0 px, Kontrast 17 Prozent (GEMESSEN, Frequenzanalyse, Spitzenverhaeltnis 46). Regelmaessig, symmetrisch.
- Fensterkoerper und Karten: Raster-Kontrast nur 7 bis 13 Prozent (an der Rauschgrenze); optisch ein schwaches Diagonalraster auf den Karten. Wiederholung ca. 12 px (nur grob GEMESSEN, JPEG-Anteil moeglich).

6 Typografie
- Kursive kondensierte Comic-Schrift, Titel "SHOP" mit dicker dunkler Kontur und gelblich-cremefarbener Fuellung (#FDFDEE auf #23170E = 17,0 zu 1).
- Stufen (Hoehe, GEMESSEN): Titel 35 / Kartentitel 14 / Reiter 12 bis 14 / Preiszahl 11 / Beschreibung 5. Verhaeltnis grosst zu kleinst 7,0.
- Zahlenformat: "149", "49", "199" nur Ganzzahlen ohne Trennung (kleine Preise). Verstaerker in Kartentiteln "2X". Preis immer mit Muenz-Kreis (gezeichnet).

7 Ikonografie
- Fette Cartoon-Symbole (Blitz, Stern, Schriftrolle, Geldbuendel, Hantel, Planet) auf quadratischer Kachel mit Eckschraege; Symbol fuellt ca. 70 Prozent der Kachel (GESCHAETZT), weisse Innenkontur, dunkle Aussenkontur. Kachelfarbe = eine Akzentfarbe je Karte (Rot, Blau, Orange, Gruen, Violett, Blau).
- Kleine Geschenk-Plakette 32 x 28 px unter dem Preis (aus Schraege-Rahmen).

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Indiz: Zackenkante und Strichpinsel am Kopfband sehen nach Wisch-Effekt aus (nur Form, keine Bewegung belegt).

9 UX
- Taps: Shop oeffnen 1 Tap (Kachel links), Karte kaufen 1 Tap auf die Preis-Plakette = 2 Taps; Geschenk 2 Taps. Wechsel Reiter 1 Tap.
- Daumenzone: Fenster zentriert, Preise rechts in jeder Karte (rechte Daumenzone), Schliessen oben rechts (schwer erreichbar mit rechtem Daumen, GESCHAETZT).
- Immer sichtbar: Preis, Beschreibung. Besitz-Zustand klar ("OWNED"). Dringlichkeit: nur ueber Dauer-Angebot, nicht in diesem Fenster. Kaufdruck mittel: sechs Boosts, aber keine Zeitbegrenzung ausser "Server Luck 15 Minuten" (Wecker-Plakette).

10 Emotion
- Neugier und Gier: kraeftige Symbole, Multiplikatoren "2X" im Titel. Ordnung: gleichmaessiges Kartenraster mit klarem Preisplatz rechts.

11 Prinzipien-Kandidaten
- Preis steht immer an derselben Stelle in derselben Plakette | Plakette 77 x 25 px rechts oben in jeder Karte, 6 von 6 | gemessen
- Kartenfarbe kodiert nicht den Preis, Besitz hat eigene Form | 1 Karte "OWNED" in grau statt Preis | gemessen
- Karten-Pitch gleich in beiden Achsen | 100 px vertikal, Luecke 7 bis 10 px = 8 bis 11 Prozent der Kartenhoehe | gemessen
- Titel mindestens 2,5 mal so hoch wie Fliesstext in Karte | 14 gegen 5 px = 2,8 | gemessen
- Aktiver Reiter hat andere Farbe UND Fusssteg, inaktive sind dunkel | aktiv Orange #DAB983, inaktiv Violett #3B325E, Helligkeitsabstand 0,4 | gemessen

12 Schwaechen, nicht uebernehmen
- Beschreibungstext 5 px (0,84 Prozent von H) = nicht lesbar auf Handy; wir halten Mindestschrift 14 px.
- Ueberdimensionierte Zackenkante am Kopfband ist Kitsch und teuer in der Umsetzung; Kopfband bei uns als ruhige orange Leiste.
- Rasterpunkte und Diagonalraster erzeugen Rauschen; wir nutzen hoechstens 6 bis 8 Prozent Textur-Kontrast.

---

## 003 / slide_03.jpg

Pfad: docs/ui-referenzen/003_anime-ui-pack-24-screens/slide_03.jpg
Zeigt: Beute-Enthuellung ("Summon Reveal"): fuenf Karten nebeneinander mit Seltenheits-Ueberschrift, Strahlenhintergrund, Banner oben, gruener Knopf "COLLECT", Kauf-Hinweis "2X LUCK".
Eignung fuer SCRAP TITAN: 7 von 10 (wichtig fuer Fund- und Beute-Enthuellung; Komposition uebertragbar, Farbe nicht).

1 Hierarchie
- Sekunde 1: die Seltenheits-Ueberschrift der hoechsten Karte "SECRET!" (42 px, mit weissem Rahmen und Leuchten) und die Karten im Zentrum. Sekunde 2: der leuchtende Kartenrahmen der seltensten Karte. Sekunde 3: gruener Knopf "COLLECT".
- Konkurrierende Elemente: 5 Karten + 5 Ueberschriften + 5 Quoten-Plaketten + Banner + Knopf + Angebot = ca. 18; wenige Farbwelten (Violett Hintergrund).
- Groesse (GEMESSEN): Seltenheits-Schrift 29 px (COMMON) bis 42 px (SECRET) = Faktor 1,45; Kartenname 21 px; Quote 13 bis 15 px; "LV 7" 11 px. Gross zu klein 42 : 11 = 3,8 zu 1.

2 Farbe
- Szene: dunkel 38,4 + Violett 36,6 = 75 Prozent (Strahlenhintergrund #210F2A, #381961); Karten ca. 25 Prozent der Flaeche. Karten-Familien: Rot/Pink 27,4, dunkel 23,8, Weiss/Grau 17,7, Orange 11,4, Violett 10,6 (GEMESSEN im Kartenbereich).
- Farbe = Seltenheit (GEMESSEN, Hauptfarben je Karte): Common Grau #565459 / #93928D, Legendary Orange #8A4E25 / #DB9140, Mythic Pink-Rot #762036 / #C14B65, Secret Violett mit Regenbogen-Sterne #876595. Seltenheitsfarbe steht gleichzeitig in Rahmen, Ueberschrift und Kartenflaeche: dreifach kodiert.
- Kontrast: Ueberschriften 16,5 bis 18,0 zu 1, Kartenname 18,3, Quote 16,0 bis 18,5, "COLLECT" 12,1, "LV 7" 12,9, Seltenheits-Sterne klein (Diamanten) hell auf dunkel. (alles GEMESSEN)
- Gruener Knopf #72BA6C / #225128: einzige gruene Flaeche im Bild = Kernhandlung.

3 Form
- Karten: Hochformat 170 x 218 px = 0,78 zu 1 (GEMESSEN aus Rand), Ecken abgeschraegt ca. 9 px (4 Prozent Breite), Luecke zwischen Karten 8 px (GESCHAETZT). Rahmen: weiss/silber 4 bis 6 px bei Secret (dick) gegen 2 bis 3 px bei Common.
- Quote-Plakette: Pille 100 x 28 px (3,6 zu 1), Radius = halbe Hoehe (Vollrundung, Radius/Hoehe 0,5, GESCHAETZT). Knopf "COLLECT" 234 x 46 px = 5,1 zu 1, abgeschraegte Seiten.
- Ueberschriften schraeg gedreht (ca. 4 bis 6 Grad, GESCHAETZT), jede Karte anders gekippt.

4 Licht und Material
- Licht: Licht von hinten (Strahlen strahlen von einer Mitte aus) und Rim-Licht um Secret (weiss, Leuchtring ca. 10 px, GESCHAETZT). Legendary hat orangenen Halo. Common ohne Halo: Leuchten wird mit Seltenheit staerker.
- Knopf "COLLECT": Zeilenmittel 0,60 bis 0,71 oben und Mitte, dann Abfall auf 0,29 bis 0,43 unten, heller Randstrich 0,81 (GEMESSEN): Verlauf plus Randlinie.
- Material: bedruckte Sammelkarten mit Hochglanz-Folie (Secret mit Regenbogen-Rahmen), Gummi-Knopf in Gruen mit Glanzband.

5 Textur
- Halftone-Punkte (Comic-Raster) im Kartenbild, Periode ca. 4,4 bis 6 px (GEMESSEN, Spitze nicht eindeutig, JPEG), Kontrast bis 37 Prozent (auf Bildinhalt, enthaelt Kanten). Strahlen im Hintergrund als Dreiecks-Streifen mit je ca. 15 Prozent Helligkeitsunterschied (GESCHAETZT). Regelmaessig, nur radial symmetrisch.

6 Typografie
- Ueberschriften: sehr fette, kursive, kondensierte Schrift, weisse bis goldene Fuellung, dicke dunkle Kontur und Schatten. Karten-Name: fette Kursive, weiss auf schwarzer Unterlegung (18,3 zu 1).
- Stufen: Seltenheit 29 bis 42 / Name 21 / Quote 13 bis 15 / "LV" 11. Verhaeltnis gross zu klein 3,8.
- Zahlenformat: "1 IN 40,000" mit Tausendertrennung (Komma), "x13" fuer Anzahl, "LV 7" fuer Stufe; Seltenheit als Wahrscheinlichkeit "1 IN 4". Quote ist Teil der Karte, nicht versteckt.

7 Ikonografie
- Neue Karten tragen Band "NEW", Haken-Plakette "AUTO-EQUIPPED", Sterne/Diamanten als Seltenheitsstufen (5 Stueck, hier gezeichnet als Rauten). Silhouette der Figur im Kartenbild (dunkel, Farbton wie Rahmen) und kleines Symbol oben im Bild. Konturstaerke der Plaketten 2 px.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Indizien am Standbild: Strahlen radial (Streifen), Lichtkeil schraeg zwischen Karte 1 und 2 (Glanzdurchlauf?), Leuchtring um Secret. Ketten oben haengen ins Bild (Banner haengt?). Alles Indizien, nicht belegt.

9 UX
- Taps bis Kernhandlung: 1 Tap "COLLECT" schliesst alle fuenf Funde auf einmal (1 Tap fuer 5 Karten). Kein weiterer Dialog sichtbar.
- Daumenzone: Knopf unten Mitte (guter Daumenweg), Angebot unten rechts (rechte Daumenzone).
- Immer sichtbar: alle fuenf Funde, Quoten, Seltenheit. Fortschritt: "NEW" und Stufenzahl. Gelegenheit: "2X LUCK" mit "ONLY 49" Robux im Moment des Hoechstgefuehls (Kaufdruck am Hoehepunkt).
- Kaufdruck: mittel bis hoch (Angebot direkt neben dem Erfolgs-Knopf).

10 Emotion
- Spannung und Stolz: Seltenheit durch Groesse (+45 Prozent), Leuchten, dickeren Rahmen, mehr Farbe; Gier nach der naechsten seltensten Karte durch sichtbare Quote "1 IN 40,000".

11 Prinzipien-Kandidaten
- Seltenheit waechst in mehreren Kanaelen gleichzeitig | Schriftgroesse 29 auf 42 px (+45 Prozent), Rahmen 2 auf 6 px, Leuchten von keins auf 10 px | gemessen / geschaetzt
- Quote ist sichtbar am Fund | Plakette 100 x 28 px unter jeder Karte | gemessen
- Ein einziger gruener Knopf beendet den Bildschirm | 1 gruene Flaeche, 234 x 46 px | gemessen
- Mehrfach-Fund in einem Tap quittieren | 5 Funde, 1 Tap | gemessen
- Seltenheitsfarbe wiederholt sich in Rahmen, Titel und Bild | 3 Stellen je Karte | gemessen

12 Schwaechen, nicht uebernehmen
- Verkaufsangebot direkt im Beute-Moment: nicht uebernehmen (Fairness und Eltern-Prueferrolle).
- Gedrehte Schrift und dicke Strahlen erzeugen Unruhe; Strahlen schaetzungsweise 15 Prozent Hintergrundkontrast, bei LowVfxMode abschaltbar machen.
- Quote "1 IN 4" bis "1 IN 40,000" ohne Erklaerung der Gesamtwahrscheinlichkeit.

---

# BILDREIHE 004: simulator-ui-frame-set

## 004 / slide_01.jpg

Pfad: docs/ui-referenzen/004_simulator-ui-frame-set/slide_01.jpg
Zeigt: HUD vor blauem Wolkenhimmel: oben drei Balken (Leben, Zeit mit "Join Now", Boss), links fuenf Menue-Kacheln, links unten Waehrungen, Mitte unten Kraft-Zahl, Level-Balken und drei Kauf-Schnellknoepfe, rechts zwei "2x"-Angebote, rechts unten Spring-Kreis, Angriff und zwei Faehigkeiten.
Eignung fuer SCRAP TITAN: 6 von 10 (Daumen-Anordnung rechts unten sehr gut; Bonbonfarben und Wolken-Neon passen nicht zu Blech).

1 Hierarchie
- Sekunde 1: die gruene Kraft-Zahl "67.67B Power" (Hoehe ca. 22 bis 23 px, GESCHAETZT aus Ausschnitt) und der breite Level-Balken (430 x 45 px, GEMESSEN). Sekunde 2: die kraeftigen farbigen Kacheln links und die zwei Angebote rechts. Sekunde 3: Aktionskreis rechts unten (Spring 130 px).
- Konkurrierende Elemente: ca. 27 (GESCHAETZT: 3 Balken oben, 5 Kacheln, 2 Angebote + 2 Geschenke, 3 Waehrungen, 6 unten Mitte, 4 rechts unten).
- Groesse: Waehrung "$67Qi" 29 px gegen kleinste Zeile "OP Auto Clicker" ca. 9 px = 3,2 zu 1 (GEMESSEN / GESCHAETZT).

2 Farbe
- Szene: Cyan/Blau 52,8 Prozent, Weiss/Grau 33,3 (Wolken), also 86 Prozent kalt-hell; Helligkeit 88, Saettigung 45 (GEMESSEN). UI ist komplementaer dazu und sehr saettigt.
- UI-Fuellfarben (GEMESSEN, k-means je Element): Gelb #ECB426, Gruen #5AE25D, Rosa #954051, Gold #F2C226, Blau #33B4F2, Violett #B57EDC, Limette #B5EC46, Rot #F35A5B. Saettigung 63 bis 88, Helligkeit 86 bis 95: alles grell, wenige gedaempfte Flaechen.
- Kontrast (GEMESSEN): Zahlen weiss mit schwarzer Kontur 11,4 bis 16,6 zu 1; Gruene Kraft-Zahl 13,6; "Potion" 8,5 (kleinster Wert); "OP Auto Clicker" gold auf blau knapp ueber 4,5 (GESCHAETZT, kleine Schrift).
- Farbe als Information: Rot = Leben, Violett = Boss/Ulti, Gruen = Kraft/positiv, Gold = Waehrung/Ability, Regenbogen = Hoechststufe (Knopf "+1M"). Staffelung gelb, rot, Regenbogen bei "+10K / +100K / +1M" kodiert Wert (aufsteigend).

3 Form
- Kacheln: abgerundete Quadrate 74 x 72 px (1,0 zu 1), Radius aussen ca. 6 bis 7 px = 9 Prozent (GEMESSEN). Knopf "+10K" 159 x 47 px = 3,4 zu 1, Radius ca. 4 bis 5 px = 0,10 Radius/Hoehe. "2x Power" 170 x 60 px = 2,8 zu 1, Radius ca. 9 bis 10 px = 0,16. Kreis fuer Spring 130 px Durchmesser.
- Kontur schwarz, 3 px (GEMESSEN) = 4 Prozent der Kachelbreite, 6 Prozent der Knopfhoehe. Balkenkontur 3 px bei 45 px Hoehe = 6,7 Prozent.
- Raster: Kacheln versetzt in zwei Spalten (3 + 2, gestaffelt), Luecke ca. 4 bis 6 px (GEMESSEN grob). Breiter Balken unten Mitte 430 x 45 px = 9,6 zu 1.

4 Licht und Material
- Licht oben und Rueckprall unten: Kachel "Store" Zeilenmittel 0,81 oben, 0,51 bis 0,59 Mitte, 0,71 unten (GEMESSEN); Knopf "+10K": 0,82 oben, 0,59 bis 0,60 Mitte, 0,88 bis 0,94 unten. Muster: heller Rand oben und unten, dunklere Mitte (Kissen-/Gel-Look).
- Material: glaenzender Spielzeug-Kunststoff (Bonbon, Lego-artig) mit schwarzer Fassung; Zahlen mit weisser Fuellung. Tiefe durch Kontur und Randlicht, kaum Schlagschatten.

5 Textur
- Auf den Kacheln feines Noppenmuster (Lego-Stud-Quadrate), nur im Ausschnitt sichtbar; Kontrast ca. 3 Prozent im Kopfband von Bild 2 (GEMESSEN, praktisch unsichtbar), Wiederholung 14 px (Autokorrelation, GEMESSEN). Symmetrisch, regelmaessig.

6 Typografie
- Charakter: runde, sehr fette Grotesk (aehnlich Roblox "Luckiest"-Stil, GESCHAETZT), aufrecht, Mischschrift, dicke schwarze Kontur 2 bis 3 px, kein sichtbarer Schlagschatten.
- Stufen (Hoehe, GESCHAETZT +-2): "$67Qi" 29 / "Power" 22 / "Level" 18 bis 20 / Knopfzahlen 18 / Lebenszahl 12 / Auto-Clicker-Etikett 9. Verhaeltnis gross zu klein 3,2.
- Zahlenformat uneinheitlich: "67,67K / 367.6K" mischt Komma und Punkt als Dezimalzeichen (Fehler), "67.67B", "$67Qi", "+10K". K/B/Qi-Kuerzel; Zuwachs mit Plus in den Knoepfen.

7 Ikonografie
- Dicke 3D-Cartoon-Symbole (Korb, Pfeil, Stern, Buch, Feuer) mit dunkler Kontur; Symbol fuellt ca. 75 Prozent der Kachel, Beschriftung ueberlappt das Symbol unten (Text sitzt auf dem Symbol, nicht daneben). Kleine Plaketten: "0%" Pille, Tasten-Buchstaben "P", "E" in Quadrat.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Kein Bewegungsindiz im Bild.

9 UX
- Taps: Angriff 0 (Knopf immer sichtbar, Daumen rechts unten 85 x 88 px), Spring 1 Tap (Kreis 130 px = groesstes Ziel), Shop 1 Tap, Kauf-Schnellknopf 1 Tap.
- Daumenzone: Aktionen in Fingerbogen rechts unten (Angriff, Skill 2, Ulti im Halbkreis), Menue links Mitte. Das ist die staerkste Stelle dieses Bildes.
- Immer sichtbar: alles. Fortschritt: Level-Balken plus Zahl plus Kraft. Gelegenheit: Geschenk-Symbol an Angeboten; Dringlichkeit: "Join Now" mit Zeit "67s". Kaufdruck hoch (zwei Dauerangebote plus Auto-Clicker-Plaketten mit Robux-Preis).

10 Emotion
- Gier und Spass: grosse Kraft-Zahl, Regenbogen-Stufe, Level-Stern. Mittel: Saettigung, Groesse, Kontur.

11 Prinzipien-Kandidaten
- Hauptaktion ist das groesste Ziel im Daumenbereich | Spring-Kreis 130 px, Angriff 85 px, Rest 70 px | gemessen
- Werte-Staffel durch Farbstufen im selben Format | 3 Schnellknoepfe gelb, rot, Regenbogen, gleiche Groesse 159 x 47 px | gemessen
- Gleiche Konturstaerke an allen Elementen | 3 px an Kachel, Knopf und Balken | gemessen
- Beschriftung auf dem Symbol statt daneben spart Platz | Kachel 74 px, Text 16 px hoch auf Symbol | gemessen
- Hell oben und hell unten, Mitte dunkler | Helligkeit 0,82 / 0,59 / 0,94 | gemessen

12 Schwaechen, nicht uebernehmen
- Uneinheitliche Zahlen (Komma/Punkt gemischt), Regenbogen-Knopf und grelle Farben (Saettigung 63 bis 88, Helligkeit bis 95): zu laut, schwach fuer Navy-Blech-Look.
- Zwei Dauerangebote und Robux-Plaketten im HUD: Kaufdruck zu hoch.
- Beschriftung teils ohne Platz (Text ueberlappt Symbole), Lesbarkeit hell auf hell bei "Potion".

---

## 004 / slide_02.jpg

Pfad: docs/ui-referenzen/004_simulator-ui-frame-set/slide_02.jpg
Zeigt: Fenster "Store!": gelbes Kopfband mit rotem Schliessen-Knopf, grosse Angebotskarte "LIMITED!" (Figur, Faehigkeit, Rest-Zaehler, Kauf-Knopf mit Preis, Geschenk-Knopf), darunter Abschnittsleiste und angeschnittene Karten mit Rabatt-Pillen.
Eignung fuer SCRAP TITAN: 5 von 10 (Kopfband und Rest-Zaehler brauchbar; violett-orange Verlaufsflaeche und Dauer-Werbung nicht).

1 Hierarchie
- Sekunde 1: grosses "LIMITED!" (44 px) und das gelbe Kopfband. Sekunde 2: die Figur links und der gruene Kauf-Knopf mit Preis. Sekunde 3: Rabatt-Pillen "-34%" unten.
- Konkurrierende Elemente: ca. 14 im sichtbaren Teil (Fenster, Kopf, Titel, Schliessen, Figur, 4 Textzeilen, Kauf, Geschenk, Leiste, 3 Karten).
- Groesse (GEMESSEN): "LIMITED!" 44 px gegen Beschreibung ca. 9 px je Zeile = 4,9 zu 1; "Store!" Titel 38 px. Kauf-Knopf 170 x 72 px.

2 Farbe
- Fenster (GEMESSEN): Gelb/Orange/Rot 41 Prozent, Violett/Blau 33, dunkel 13, Weiss/Grau 9 (kein klarer 60-Anteil: zu viele gleich starke Farben). Kopfband: Gelb #F9C20B (34,0) und #FCEA04 (29,8) in Verlauf.
- Angebotskarte: Verlauf von Violett #8252C8 zu Gold/Creme #F1DBAA (diagonal); Kauf-Knopf Limette #A4F515. Schliessen-Knopf Rot #EC5B5A.
- Kontraste (GEMESSEN): "Store!" 15,6; "LIMITED!" 12,8; "1000 / 1000 LEFT" 12,7; Zeile "wielding limitless solar fury" 9,1; Preis "299" auf gruenem Grund nur 6,7 (hell auf hellgruen); "Gift" 6,8; Rabatt "-34%" 7,8; "Supernova Beam" (gruen auf dunkel) 8,7.
- Farbe als Information: Gruen = Kaufen, Blau = Geschenk, Rot = Schliessen, Orange-Pille = Rabatt, Gold-Titel = Besonderes. Seltenheit nicht farbkodiert.

3 Form
- Fenster 710 x 493 px = 1,44 zu 1 (GEMESSEN, unten abgeschnitten); Kontur aussen 4 px (0,8 Prozent der Hoehe); Ecken fast eckig, Radius ca. 4 px = 0,01 Radius/Hoehe (GEMESSEN). Kopfband 81 px hoch = 16 Prozent der Fensterhoehe.
- Schliessen-Knopf ca. 68 x 68 px (quadratisch, 1,0 zu 1), 4 px Kontur, Radius klein. Kauf-Knopf 170 x 72 px (2,4 zu 1), Kontur 2 bis 3 px; Geschenk-Knopf 77 x 72 px.
- Abstaende: Innenrand zur Angebotskarte 15 bis 17 px.

4 Licht und Material
- Kopfband hat Glanz in der Mitte: Zeilenmittel Rand 0,72, Mitte 0,91, wieder 0,72 (GEMESSEN): Wolken-/Zylinder-Look, Licht von vorn. Knopf gruen: oben 0,71 bis 0,82, Mitte schwankt wegen Text. Angebotskarte hat inneren Schatten in Violett und hellere Gold-Seite.
- Material: Plastik/Gummi, Fenster mit schwarzer Fassung, Schliessen-Knopf mit weisser Innenkante (Glas-Gel). Tiefe: starke schwarze Kontur plus Verlaeufe.

5 Textur
- Noppen-Muster ueber Kopfband und Karte: Kopfband Kontrast 3,2 Prozent (nahezu unsichtbar), Karte (Violett) 10,3 Prozent, Gold-Seite 12,9 Prozent (GEMESSEN); Periode 6,0 bis 7,1 px (Frequenzanalyse), 14 px (Autokorrelation, Kopf). Regelmaessig, symmetrisch.

6 Typografie
- Fette runde Grotesk, aufrecht, weisse Fuellung mit dicker schwarzer Kontur; Titel "LIMITED!" in Creme mit rosa-orange Verlauf und dunkler Kontur.
- Stufen (GEMESSEN): Titel "LIMITED!" 44 / "Store!" 38 / Schlagzeilen "Ability:" 37 (inkl. Doppelzeile, Einzelzeile ca. 22) / Name "Solaris Emperor" 22 / "1000 / 1000 LEFT" ca. 26 mit Unterzeile / Beschreibung 9 pro Zeile / Rabatt 18.
- Zahlenformat: "1000 / 1000 LEFT" ohne Tausendertrennung, "$1.5M/s  x1050" mit Mittelpunkt-Zeichen als Trenner, "-34%".

7 Ikonografie
- Preise mit gezeichnetem Robux-Kreis; Geschenk-Symbol mit Schleife; Figur als gemaltes Vorschaubild (kein UI-Symbol). Detailgrad: Symbole gross und glatt, Figur sehr detailreich (ungleich).

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Kein Indiz.

9 UX
- Taps: Kauf 1 Tap (Preis-Knopf), Geschenk 1 Tap, Schliessen 1 Tap. Karten unterhalb muessen gescrollt werden (angeschnitten = Scroll-Hinweis).
- Daumenzone: Kauf-Knopf Fenstermitte rechts (rechter Daumen gut), Schliessen oben rechts (weit; mit linker Hand schwer).
- Immer sichtbar: Rest-Zaehler "1000 / 1000 LEFT" (Verknappung), Rabatt-Pillen, Garantie-Titel. Gelegenheit/Dringlichkeit: "LIMITED!" plus Zaehler = starker Kaufdruck. Fortschritt fehlt.

10 Emotion
- Gier und Knappheit: "LIMITED!", Rest-Zahl, Rabatt in Prozent, goldener Verlauf. Mittel: Grossschrift, Zahl 1000 / 1000, Farbe.

11 Prinzipien-Kandidaten
- Kopfband 16 Prozent der Fensterhoehe, Titel links, Schliessen rechts | 81 von 493 px | gemessen
- Kaufen ist die einzige gruene Flaeche im Fenster | 1 gruene Flaeche, Hell/Dunkel-Kontrast 6,7 | gemessen
- Schliessen-Knopf quadratisch und gross | 68 x 68 px, 4 px Kontur | gemessen
- Fenster-Kontur 4 px aussen, innen Plaketten 2 bis 3 px | 0,8 Prozent Hoehe / 3 bis 6 Prozent Elementhoehe | gemessen
- Angeschnittene Karten unten als Scroll-Hinweis | Karten 40 Prozent sichtbar | geschaetzt

12 Schwaechen, nicht uebernehmen
- Verknappungs-Zaehler "LIMITED" mit Rest-Zahl und Rabatten: Kaufdruck; fuer Kinder und Eltern-Pruefer ungeeignet.
- Violett-Orange-Verlauf und viele Gold-Toene (kein 60-30-10, Anteile 41/33/13/9).
- Preis-Zahl hat nur 6,7 zu 1 und stoesst auf Gruenverlauf; Gelb auf Gold in Zeilen "Ability / Special" ist mit 13 zu 1 gut, aber dekorativ ueberladen.
- Mittelpunkt-Sonderzeichen im Text (bei uns Glyphen-Verbot).

---

## 004 / slide_03.jpg

Pfad: docs/ui-referenzen/004_simulator-ui-frame-set/slide_03.jpg
Zeigt: Fenster "Index!": cyanfarbenes Kopfband, Kartenraster (4 Spalten) mit Silhouetten und Seltenheits-Gruppen-Leisten, rechts Detailtafel zur gewaehlten Karte, unten Leiste "INDEX BONUS" mit Zaehler.
Eignung fuer SCRAP TITAN: 7 von 10 (Sammelbuch mit Gruppen-Bonus und Silhouetten-Neugier; dunkler Koerper passt; cyan Kopf als Variante zu Orange).

1 Hierarchie
- Sekunde 1: Cyan-Kopfband mit "Index!" (39 px). Sekunde 2: die vier Karten der ersten Gruppe und die Detailtafel rechts (Name 28 px). Sekunde 3: die Bonusleiste unten "INDEX BONUS : +130% Cash" (24 px).
- Konkurrierende Elemente: ca. 25 (2 Gruppenleisten, 8 Karten, Detailtafel mit 7 Zeilen, Fussleiste, Kopf, Schliessen).
- Groesse (GEMESSEN): "Index!" 39 px gegen kleinste Detailzeile ca. 10 px = 3,9 zu 1.

2 Farbe
- Fenster (GEMESSEN): dunkel 52,2 Prozent, Weiss/Grau 21,4, Cyan/Blau 19,1, Gruen 4,7, Rest 2,6. Naeherung 60-30-10: 52 Dunkel / 21 Neutral / 19 Cyan-Kopf / 8 Gruen+Rest.
- Dominant #1C2E34 (29,7), #0A0F0E (25,0), Kopf #10D2F9 (11,7); Karten-Silhouetten #141913 (55,7) + #61745F (31,2) + #C8CCC7 (13,1). Gruppenleisten #151A17 (80,7), Gold-Text #CBB758, Gruen #577D2C.
- Kontraste (GEMESSEN): "Index!" 16,0; "Uncommon" (gruen #93E272 auf schwarz) 12,3; "4/4" 19,3; "+5% Cash Bonus Done!" gold 10,9; Karten-Name gruen 9,8; Karten-Rang 9,7; Detail "Ability" 13,4; Special-Text 12,4; "Owned x67 | Lvl 67" 12,8; "Found in" 12,7; "INDEX BONUS" 18,3; "Collected : 67" 17,0.
- Farbe als Information: Gruen = Seltenheit "Uncommon" und "Owned"; Gold = Bonus; Violett = Multiplikator "x67.6"; Silhouette schwarz-weiss = unbekannt/nicht entdeckt.

3 Form
- Fenster 710 x 493 px = 1,44 zu 1, Kontur 4 px, Radius ca. 4 px. Kopf 81 px. Karten (GEMESSEN): Pitch 120 px horizontal, Breite 112 px inkl. weissem Rand, Luecke 8 px; Hoehe ca. 154 px, Seitenverhaeltnis 0,72 zu 1. Karte: weisser Rand 2 px (Streifen 444 bis 446), Radius ca. 6 px.
- Detailtafel 160 x 366 px (0,44 zu 1). Fussleiste 710 x 43 px = 16,5 zu 1, Kontur 3 bis 4 px. Fortschrittsmarke links in der Leiste (gruenes Quadrat ca. 38 px).

4 Licht und Material
- Kopf Zeilenmittel 0,72 bis 0,91 (GEMESSEN wie Bild 2): Mittenglanz. Karten schwarz mit weissem Licht-Hintergrund in der Mitte (Silhouette leuchtet). Dunkler Koerper (Helligkeit 0,10 bis 0,30) mit duenner hellerer Innenkante.
- Material: Karten wie matte Folie, Leisten dunkles Glas/Metall. Tiefe: Kontrast Schwarz zu Weiss in Silhouetten, helle Kante der Karten.

5 Textur
- Raster im Koerper (Lego-Noppen) 5 bis 7 px Periode, im Fensterkoerper gering; Kontrast auf der Fussleiste 175 Prozent und Koerper 78 Prozent sind Messartefakte durch Textkanten, nicht Textur (Hinweis). Kopf-Noppen 2,8 Prozent Kontrast (GEMESSEN), praktisch nicht sichtbar.

6 Typografie
- Runde fette Grotesk, weiss mit schwarzer Kontur. Rang-Texte farbig (gruen). Stufen (GEMESSEN): Titel 39 / Detailname 28 / Fussleiste 24 / Gruppenkopf 18 bis 20 / Karten-Rang 17 / Detailzeilen 14 bis 18.
- Zahlenformat: "4/4", "Owned x67 | Lvl 67", "$67K/s", "x67.6", "1 in 67", "Collected : 67", "+130% Cash". Senkrechter Strich als Trenner (Glyphe: bei uns nicht).

7 Ikonografie
- Buch-Symbol im Kopf; Silhouetten ersetzen Bilder (schwarze Figur auf weissem Leuchten). Detailgrad niedrig; Name "Name" ist Platzhalter. Gold-Haken "Done!" als Text.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps: Karte ansehen 1 Tap (Detailtafel rechts); kein Kaufvorgang. Scrollen vertikal (zweite Gruppe angeschnitten).
- Daumenzone: Raster Mitte, Detail rechts (rechter Daumen), Schliessen oben rechts. Immer sichtbar: Gruppenfortschritt "4/4" plus Bonus-Zeile, Gesamtfortschritt unten.
- Fortschritt: Gruppen-Bonus "+5% Cash Bonus Done!", Gesamt "INDEX BONUS : +130% Cash", Zaehler "Collected : 67". Mangel: Silhouette. Kein Kaufdruck.

10 Emotion
- Ordnung und Sammeltrieb: Raster, Gruppen mit Bonus, Silhouetten als Neugier. Mittel: Fortschritts-Bruch (4/4), Prozent-Bonus, Zaehler.

11 Prinzipien-Kandidaten
- Sammelbuch zeigt Gesamtbonus und Gruppenbonus gleichzeitig | 2 Ebenen: "+5% je Gruppe", "+130% gesamt" | gemessen
- Unbekannte Eintraege als Silhouetten | 100 Prozent der gezeigten Karten schwarz auf Weiss | geschaetzt
- Seltenheits-Gruppen mit eigenem Kopf | Leiste 40 px hoch, Text 18 bis 20 px | gemessen
- Detailtafel feste Breite rechts, Raster links | 160 px / 710 px = 22 Prozent | gemessen
- Dunkler Koerper schwaecht nicht den Kontrast des farbigen Textes | 9,7 bis 12,3 zu 1 fuer gruenen Text | gemessen

12 Schwaechen, nicht uebernehmen
- "Name" als Platzhalter, Rechtschreibfehler ("UnCommon") und Zeichen als Trenner (|): Polierfehler.
- Alle Karten identisch (Silhouette) = keine Orientierung nach Muster.
- Fussleiste 16,5 zu 1 und Marke fuer Gesamtfortschritt ohne Skala.

---

# BILDREIHE 005: pet-simulator-ui-pack-28-menus

Hinweis: Bild 1 ist ein Ausschnitt (Fenster 1024 x 512 px, oben und unten schwarze Balken); Bild 2 und 3 sind Vollbilder.

## 005 / slide_01.jpg

Pfad: docs/ui-referenzen/005_pet-simulator-ui-pack-28-menus/slide_01.jpg
Zeigt: Fenster "Pets" (Inventar): magentafarbenes Kopfband mit Tatzen-Symbol, zwei Reiter, Suchfeld, vier "Beste Pets"-Platzhalter, Kartenraster (4 Spalten) mit Seltenheits-Farben, rechts Detailtafel mit Werten und Knopfreihe "Equip / Lock / Delete", unten drei Sammelknoepfe.
Eignung fuer SCRAP TITAN: 8 von 10 (dunkler neutraler Koerper mit farbigen Karten, Seltenheit klar; Noppen-Textur laesst sich zu Nieten umdeuten).

1 Hierarchie
- Sekunde 1: farbige Karten (Gelb, Violett, Blau, Gruen) im dunklen Fenster. Sekunde 2: Detailtafel rechts mit grossem gelbem Bild und gruenem "Equip". Sekunde 3: Kopfband mit Tatze.
- Konkurrierende Elemente: ca. 45 (8 Karten, 4 Slots, 2 Reiter, Suche, 3 Knoepfe unten, Detailtafel 10 Teile, Kopf, Schliessen).
- Groesse (GEMESSEN): Titel "Pets" nur 14 px hoch (1,9 Prozent der Fensterbreite, 2,7 Prozent von H) gegen Kartenname ca. 12 px: Verhaeltnis 1,2 zu 1; Titel nicht dominant. Gross zu klein (Equip 18 px / Stat-Zeile 9 px) = 2,0 zu 1; flache Hierarchie.

2 Farbe
- Fenster (GEMESSEN): dunkel 46,1 Prozent; Violett 18,1; Gelb 10,3; Blau 9,1; Gruen 5,0; Grau 5,1; Rest 6. 60-30-10 Naeherung: 46 dunkel / 42 bunte Karten / 12 Neutral+Rest. Dominante #24252B (48,5), Violett #CF73DC (16,6), Gelb #E9D44E (10,9).
- Seltenheit als Farbe (GEMESSEN): Legendary Gelb #EDDE4A (S 69, V 93), Epic Magenta #D974F0, Rare Blau #527BDD, Uncommon Gruen #7EE192, Common weiss/grau. Konsequent: gleiche Farbe auf Kartenflaeche und Etikett; Details (Typ RAINBOW/DIAMOND/GOLD/VOID) als kleine Plakette oben.
- Knopffarben (GEMESSEN): Gruen #5ABB39 (Equip, positiv), Gold #D6B148 (Lock), Rot #B95054 (Delete), Blau (Sort), Grau (Unequip). Kopfband Magenta #D792E8 / #C866DE / #E782DB (Verlauf).
- Kontrast (GEMESSEN): "Your Best Pets" 15,5; Titel "Pets" 15,4; Kartenname 11,7; "Equip" 12,8; "Delete" 13,0; Suche-Platzhalter 9,7; "RAINBOW"-Plakette 5,1; Karten-Seltenheit "Legendary" 6,0 (schwach); Stat-Zeile "Power" 7,9.

3 Form
- Fenster 733 x 481 px = 1,52 zu 1; Kopfband 60 px = 12,5 Prozent der Hoehe; Radius gering (ca. 4 bis 8 px, GESCHAETZT).
- Karten (GEMESSEN): 104 x 120 px = 0,87 zu 1; Pitch 115 px; Luecke 8 bis 9 px (= 8 Prozent der Breite); Radius ca. 4 px = 0,03 Radius/Hoehe. Zeilenabstand ca. 10 px.
- Knopf "Equip" 175 x 38 px = 4,6 zu 1, Radius ca. 5 px = 0,13; Lock / Delete je 82 x 36 px. Reiter 148 x 38 px (3,9 zu 1). Suchfeld Pille mit halbem Radius (Vollrundung).
- Kontur dunkel, 2 bis 4 px (GEMESSEN am Equip-Knopf: 2 px oben, 4 px unten = Fussbalken). Relativ ca. 6 Prozent der Knopfhoehe.

4 Licht und Material
- Licht oben: "Equip" Zeilenmittel 0,69 oben, 0,53 bis 0,63 Mitte, 0,42 bis 0,45 unten (GEMESSEN); Kopfband flach 0,56 bis 0,68. Karte gelb 0,66 bis 0,90, hellere Randzone unten.
- Material: Lego-Steine (Noppen) aus glaenzendem Plastik; das Kopfband hat einen diagonalen Glanzstreifen (leichte Aufhellung rechts). Tiefe: Noppen als Relief, dunkle Fassung, farbige Karten wie Bausteine.

5 Textur
- Noppen im Kopfband und auf Karten: Pitch 22 px (Autokorrelation, Korrelation 0,71, GEMESSEN), Kopfband-Kontrast 12,7 Prozent; auf der gelben Karte Pitch 21 px, Kontrast 19 Prozent. Regelmaessig, symmetrisch, Noppen ca. 14 px gross mit Schattenrand.
- Dunkler Koerper: leichtes Noppen-Raster (nur sichtbar in Slots).

6 Typografie
- Runde fette Grotesk (Roblox-nah), aufrecht, weiss mit schwarzer Kontur 1 bis 2 px. Rang-Etiketten (RAINBOW, DIAMOND) in Kapitaelchen in weissen Plaketten.
- Stufen (GEMESSEN): Equip 18 / Titel 14 / Kartenname 12 bis 16 / Reiter 12 / Stat-Zeile 9 / Karten-Seltenheit ca. 5 bis 6. Verhaeltnis gross zu klein 3,0 (Equip zu Seltenheit).
- Zahlenformat: "12/100" als Bruch in Gold, "0/4", "x20", "x4", "1 / 30", "750". Gold hebt Zaehler hervor.

7 Ikonografie
- Gezeichnete voxel-artige Pets als Kartenbild; Tatze, Buch, Korb im Kopf/Reiter; Stat-Symbole 14 px (Pilz, Geld, Funken, Stern, Ring). Plaketten mit Kontur 1 bis 2 px. Detailgrad: Kartenbild hoch, Stat-Symbole klein (nur Farbe lesbar).

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Kein Indiz.

9 UX
- Taps: Pet auswaehlen 1, "Equip" 1 = 2 Taps; "Equip Best" 1 Tap fuer alles. Delete: 2 Taps (Delete plus vermutlich Bestaetigung, nicht sichtbar).
- Daumenzone: Sammelknoepfe unten links, Detail rechts, Reiter oben links. Delete rot direkt neben Lock gelb (Fehlklick-Risiko, 8 px Luecke).
- Immer sichtbar: Speicher "12/100" mit Balken (Mangel), "Your Best Pets 0/4" Slots (Gelegenheit). Fortschritt: Balken violett 9 Prozent gefuellt.
- Kaufdruck: keiner im Fenster.

10 Emotion
- Sammeltrieb und Ordnung: Seltenheitsfarben, Slots fuer Beste, Speicher-Balken. Mittel: Kartenfarbe, Zaehler in Gold.

11 Prinzipien-Kandidaten
- Seltenheit = Kartenfarbe, gleiche Farbe in Etikett | 5 Stufen, je 1 Farbe, S 44 bis 70, V 87 bis 94 | gemessen
- Dunkler neutraler Fensterkoerper laesst farbige Inhalte leuchten | Koerper #24252B, S 5 bis 15 Prozent, V 14 bis 19 | gemessen
- Aktions-Knopfreihe feste Folge: Gruen gross, dann Gelb, Rot kleiner | 175 px, 82 px, 82 px | gemessen
- Zaehler mit Gold gegen weissen Text | Gold #D1C18B auf Schwarz 10,4 zu 1 | gemessen
- Textur mit einer Raster-Groesse in allen Bereichen | Pitch 21 bis 22 px | gemessen

12 Schwaechen, nicht uebernehmen
- Titel nur 14 px; flache Hierarchie.
- Delete (rot) neben Lock; kein Abstand; destruktive Aktion braucht Abstand und Bestaetigung.
- Kleinste Texte (Stat 9 px, Seltenheit unter 7 px) zu klein; Plakette RAINBOW 5,1 zu 1 knapp.
- Magenta-Kopf ist zu bunt fuer unser Orange-Navy.

---

## 005 / slide_02.jpg

Pfad: docs/ui-referenzen/005_pet-simulator-ui-pack-28-menus/slide_02.jpg
Zeigt: Fenster "Craft": gelbes Kopfband, links Raster mit Pets zum Auswaehlen, rechts gelbe Hinweisflaeche "Pick 5 of the same pet", Zaehler "Selected 0/5", deaktivierter Knopf "Craft!"; dahinter HUD mit Menue-Kacheln rechts (2 x 6), Waehrungen unten links, Leiste unten, Knopf "Hatch".
Eignung fuer SCRAP TITAN: 7 von 10 (Zustandslogik und Hilfetext sehr gut; Farbwelt Spielzeug).

1 Hierarchie
- Sekunde 1: die grosse gelbe Hinweisflaeche rechts und die Pets-Karten. Sekunde 2: HUD-Zahl "572K" (36 px) unten links und Knopf "Hatch" (40 px). Sekunde 3: Menue-Kacheln rechts mit roten Plaketten "1".
- Konkurrierende Elemente: Fenster ca. 20, HUD ca. 20 = ca. 40.
- Groesse (GEMESSEN): "Hatch" 40 px, "572K" 36 px gegen Menue-Beschriftung ca. 7 bis 8 px = 5 zu 1; Craft-Titel 25 px.

2 Farbe
- Fenster (GEMESSEN): dunkel 43,1; Weiss/Grau 17,4 (weisse Pets); Gelb 17,9; Orange 9,3; Cyan/Blau 4,3; Gruen 3,4; Violett 3,3; Rot 1,3. Dominant #202127 (43,7), Gelb #E7D33B (14,9), Creme #EFD671 (8,4).
- Kopfband Gelb-Orange #EBBB3F / #F5D77E; Hinweisflaeche Gelb #E5E344. Menue-Kacheln je eine Farbe: Gruen #698932, Hellgruen #8FBE50, Orange #E0A53B, Violett #A968DB, Blau #3B9ABB, Gruen #76C544 (Farbe nur Unterscheidung).
- Kontraste (GEMESSEN): "Hatch" 19,1; "Craft!" Knopf-Text 17,2; Hinweis "Pick 5 of the same pet" 10,9; "Selected 0/5" 16,1; "572K" 12,3; "Auto: OFF" 17,0; Menue-Etikett "Daily" 7,4 (klein, 4,5 ueberschritten); Plakette "1" (rot, 1-stellig) 5,2.
- Farbe als Information: Gelb der Hinweisflaeche = Aufgabe; deaktivierter Knopf Grau; Plakette Rot = Benachrichtigung; Seltenheit wie Bild 1.

3 Form
- Fenster 682 x 418 px = 1,63 zu 1; Kopfband 55 px = 13 Prozent der Hoehe. Pets-Raster rechts schmaler Scroll-Streifen. Hinweisflaeche 218 x 150 px = 1,45 zu 1; Knopf "Craft!" 218 x 45 px = 4,8 zu 1.
- Menue-Kacheln 100 x 105 px, Pitch 119 px horizontal / 118 px vertikal, Luecke 10 bis 13 px, Kontur 3 px (GEMESSEN) = 3 Prozent. Radius ca. 12 px (GESCHAETZT).

4 Licht und Material
- Licht oben: gleiche Noppen-Plastik wie Bild 1; Knopf "Craft!" im grauen Zustand mit Schraegstrich-Glanz. Schatten: schwarze Fassung des Fensters, Noppen mit Schattenrand.
- Material: Kunststoffbausteine; deaktivierter Knopf wirkt grau und matt (kein Glanz) = Zustand ueber Material kodiert.

5 Textur
- Noppen auf Hinweisflaeche und Kopfband, Pitch ca. 22 px (GESCHAETZT aus Bild 1; hier Kopf-Kontrast 9,6 Prozent, GEMESSEN). Slots im Raster mit Randpunkten (Kontrast 46 Prozent, enthaelt Kanten).

6 Typografie
- Gleiche Familie wie Bild 1: runde fette Grotesk mit Kontur. Stufen (GEMESSEN): "Hatch" 40 / "572K" 36 / Craft-Titel 25 / "Craft!" 19 / "Selected 0/5" 14 / Menue-Etikett 7 bis 11.
- Zahlenformat: "572K", "1.24K" (Waehrungen), "1.22K / 1.64K XP", "0/5".

7 Ikonografie
- Gezeichnete 3D-Kachel-Symbole (Kalender, Karte, Funken, Fusion-Flasche, Stern, Pfeile, Tatze, Geschenk); kraeftig, Kontur dick, mittlerer Detailgrad; Symbol fuellt ca. 65 Prozent der Kachel, Etikett als Zeile darunter. Stern-Muenze als Waehrungs-Symbol gross (ca. 78 px).

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps bis Kernhandlung: 5 Pets auswaehlen (5 Taps), dann "Craft!" (1 Tap) = 6 Taps. Der Knopf ist erst nach 5 aktiv (Zustand sichtbar). Hilfetext sagt genau was zu tun ist.
- Daumenzone: Menue rechts (rechter Daumen gut), "Hatch" unten rechts gross; Waehrungen unten links.
- Immer sichtbar: Zaehler, Auto-Schalter ("Auto: OFF"), Plaketten fuer Neues. Fortschritt: Zaehler 0/5 und Level-Balken 1.22K / 1.64K XP. Kaufdruck: keiner im Fenster.

10 Emotion
- Neugier und Fortschritt: "Pick 5" als klare Aufgabe, Craft als Belohnungsweg; Auto-Schalter spricht Bequemlichkeit an.

11 Prinzipien-Kandidaten
- Hilfetext sagt die Voraussetzung in einem Satz | 1 Satz, 22 Zeichen breit, Kontrast 10,9 | gemessen
- Deaktivierter Knopf ist sichtbar grau, kein Glanz | Helligkeitsabstand zum aktiven Knopf ca. 0,4 | geschaetzt
- Zaehler "0/5" direkt ueber dem Knopf | Abstand ca. 10 px | gemessen
- Menue-Kacheln mit roter Zahl als Hinweis | Plakette 5,2 zu 1 (klein), Durchmesser ca. 20 px | gemessen
- Hauptknopf im HUD ist das groesste Beschriftungselement | 40 px | gemessen

12 Schwaechen, nicht uebernehmen
- Kleine Menue-Etiketten (7 bis 8 px) und Plakette 5,2 zu 1.
- Fenster-Titel "Craft" nur 25 px bei Fenster 682 px; Kopf nicht fuehrend.
- Raster ohne Auswahl-Rahmen im Bild (Auswahl nicht sichtbar, daher Zustand unklar).

---

## 005 / slide_03.jpg

Pfad: docs/ui-referenzen/005_pet-simulator-ui-pack-28-menus/slide_03.jpg
Zeigt: Fenster "Trade": magentafarbenes Kopfband, zwei Angebotsfelder (eigenes und fremdes) mit Zaehler und Statuspillen "READY"/"ACCEPTED", unten Auswahlraster und rechts drei gestapelte Knoepfe "Not Ready / Accept / Cancel" mit Hinweis "Both must press Accept".
Eignung fuer SCRAP TITAN: 7 von 10 (Statuslogik und Zweiseiten-Layout; Farben zu bunt).

1 Hierarchie
- Sekunde 1: Kopfband "Trade" mit grossen Pfeilen und die zwei Angebotsfelder. Sekunde 2: gruener Knopf "Accept" und roter "Cancel". Sekunde 3: Statuspillen.
- Konkurrierende Elemente: ca. 40 (2 Felder, 2 Pillen, 14 Pets, Raster, 3 Knoepfe, Hinweis).
- Groesse (GEMESSEN): Titel 27 px; "Both must press Accept" 18 px; Knopf-Text 13 bis 16 px; Statuspillen 6 px. Gross zu klein 27 : 6 = 4,5 zu 1.

2 Farbe
- Fenster (GEMESSEN): dunkel 50,3 Prozent; Violett 13,8; Weiss/Grau 11,0; Gruen 8,7; Blau 6,5; Gelb 4,2; Rot 3,3; Orange 2,3. Dominant #1E2226 (52,0), Violett #C697D2 (21,3).
- Farbe als Information (GEMESSEN): Eigenes Angebot Cyan #48AFD6, Fremdes Angebot Violett #9B6CD0, Status gruen #73C241 / #5EB640 fuer READY und ACCEPTED; Knoepfe: Accept gruen #56BD33, Cancel rot #CF4246, Not Ready grau. Haken-Marken in Gruen auf gewaehlten Karten.
- Kontraste (GEMESSEN): Titel 17,8; "Both must press Accept" 16,7; "Not Ready" 13,7; "Accept" 10,2; "Cancel" 12,7; "VoxelPeak" 9,4; "Your Offer" 4,0 (unter 4,5); "READY" 3,9; "ACCEPTED" 3,0 (schwach); "3/8" 7,6.

3 Form
- Fenster 762 x 482 px = 1,58 zu 1; Kopfband 60 px (12,4 Prozent). Zwei Angebotsfelder je 366 x 175 px (2,1 zu 1) mit gruenem Rand 2 px (Rahmen zeigt Status); Raster-Slots 5 px Luecke; Knopf "Accept" 218 x 42 px = 5,2 zu 1.
- Kontur: Knoepfe 2 bis 4 px; Radius ca. 5 px (0,12 Radius/Hoehe, GESCHAETZT). Karten im Raster 54 x 79 px (0,68 zu 1).

4 Licht und Material
- Wie Bild 1: Plastik mit Noppen, Knoepfe mit dunklerer Unterkante; Statuspillen flach. Deaktivierter Zustand (Not Ready, grau) ohne Glanz.

5 Textur
- Noppen im Kopfband (Kontrast ca. 10 Prozent, GEMESSEN bei Bild 2: 9,6), in den Slots als dunkles Punktmuster mit Periode 5 bis 5,6 px (GEMESSEN, aber enthaelt Kanten; Kontrast nicht belastbar).

6 Typografie
- Runde fette Grotesk wie Bild 1 und 2. Stufen (GEMESSEN): Titel 27 / Hinweis 18 / Knopftext 13 bis 16 / Karten-Name 8 / Pillen 6 bis 8 / Zaehler 8.
- Zahlenformat: "3/8", Spielername "VoxelPeak's Offer" im Titel des Feldes.

7 Ikonografie
- Zwei grosse Pfeile (gruen und orange) am Titel; Haken-Zeichen gezeichnet auf ausgewaehlten Karten; Status nur als Text in Pille (ohne Symbol).

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps: Pet in Angebot 1 Tap je Pet; "Accept" 1 Tap, beide muessen bestaetigen. Gesamt je nach Anzahl (3 Pets = 4 Taps).
- Daumenzone: Knopfsaeule rechts unten im Fenster (rechter Daumen gut), "Cancel" direkt unter "Accept" (Fehlklick-Risiko: 8 bis 10 px Luecke).
- Immer sichtbar: Zaehler "3/8", Status beider Seiten, Hinweis "Both must press Accept". Fortschritt: Statuspillen; Mangel: Rest-Slots leer. Kaufdruck: keiner.

10 Emotion
- Vertrauen und Ordnung: zwei symmetrische Felder, gleiche Struktur fuer beide Seiten, klare Status. Spannung durch "ACCEPTED" bei der Gegenseite.

11 Prinzipien-Kandidaten
- Zwei Seiten, gleiche Struktur, Farbe unterscheidet | Feldgroesse 366 x 175 px beide, Kopffarbe Cyan vs Violett | gemessen
- Status ist Text in Pille UND Randfarbe | 2 Kanaele | gemessen
- Knopfsaeule: gruen oben, rot unten, grau Zustand oben | 218 px breit, 3 Stueck | gemessen
- Hinweiszeile direkt ueber den Knoepfen | Hoehe 18 px, Kontrast 16,7 | gemessen
- Gewaehlte Karten tragen Haken im Raster | Haken ca. 10 px | geschaetzt

12 Schwaechen, nicht uebernehmen
- Statuspillen 6 px hoch, Kontrast 3,0 bis 4,0 zu 1: durchgefallen.
- Gruener Rand um beide Felder immer gruen, auch ohne Status: Status nicht eindeutig.
- Cancel neben Accept ohne Abstand.

---

# BILDREIHE 006: anime-rng-td-ultra-ui

Hinweis: Beide Bilder zeigen mehrere Fenster gleichzeitig (Produkt-Vorschau), jedes mit eigenem Farbthema. Fensterkoerper fast schwarz. Titel sitzen auf einem gezackten "Wesen"-Banner (Silhouette einer Kreatur) und ragen ueber den Fensterrand.

## 006 / slide_01.jpg

Pfad: docs/ui-referenzen/006_anime-rng-td-ultra-ui/slide_01.jpg
Zeigt: drei Fenster gleichzeitig: "Upgrades" (violett, drei Karten mit Verbesserungen), "Quests" (blau, Reiter Daily/Weekly/Limited, Liste und Detail, Knoepfe), und eine Objekt-Info "Label / Material" (Tooltip).
Eignung fuer SCRAP TITAN: 6 von 10 (Karten-Logik "vorher zu nachher" und Quest-Liste gut; schwarze Koerper und Kreatur-Banner passen nicht).

1 Hierarchie
- Sekunde 1: die farbigen Titel-Banner mit Leuchten (violett, blau). Sekunde 2: die drei gelb-umrandeten Upgrade-Karten (je ein Symbol 55 px gross). Sekunde 3: gruene Knoepfe "Upgrade" / "Claim All".
- Konkurrierende Elemente: Upgrades ca. 20, Quests ca. 35, Tooltip 5 (ca. 60 zusammen, aber drei getrennte Fenster).
- Groesse (GEMESSEN): Titel "Upgrades" 28 px, "Quests" 27 px; "Level 1" 20 px; Kartentitel 14 bis 17 px; Beschreibung 6 bis 7 px; Fortschrittszeilen "Progress" 5 px. Gross zu klein 28 : 5 = 5,6 zu 1.

2 Farbe
- Fenster dunkel (GEMESSEN): Upgrades dunkel 68,5 Prozent, Gruen 11,3, Gelb 6,7, Weiss 5,3, Blau 3,6, Orange 2,8; Quests dunkel 65,0, Cyan/Blau 23,7, Gruen 3,5. Naeherung 60-30-10: 65 bis 69 dunkel / 12 bis 24 Themenfarbe / 10 bis 20 Rest.
- Dominant #0F0C0F (65,7), #0B121D (61,5); Themenfarbe Quest #2260B8 (7,2); Upgrade-Rahmen Gold #B7B046, Karten-Symbole Gold, Blau #1893CF, Gruen #49BF35.
- Kontraste (GEMESSEN): "Level 1" 18,3; Kartentitel gold 10,8; Beschreibung 11,3 bis 12,4; "50 > 100" 10,3; "100" Preis 10,6; Quest-Titel 11,3; "Weekly" (inaktiv) 5,9; "Daily" (aktiv, weiss auf blau) 3,2 (schwach); "75%" 2,3 (nicht lesbar); Titel "Upgrades" 3,1 (Violett auf Violett); "Claim All" 3,5; "Claim" 2,8; "Upgrade" Knopf 3,7 (weiss auf mittelgrun).
- Farbe als Information: Gold-Rahmen und Gold-Symbol = Geld; Blau = Zugewinn; Gruen = Leben und Knopf; Rot = Abbrechen ("Abandon") und Schliessen; Rosa/Regenbogen-Kachel = Belohnung. Farbthema je Fenster ersetzt Seltenheit.

3 Form
- Upgrade-Karte (GEMESSEN): 120 x 167 px = 0,72 zu 1; Rahmen 2 px Gold = 1,7 Prozent der Breite; Radius ca. 22 px = 0,18 Radius/Breite, 0,13 Radius/Hoehe (stark gerundet, Pillenform oben). Abstand zwischen Karten ca. 10 bis 13 px.
- Quest-Fenster 527 x 322 px = 1,64 zu 1 (ohne Banner), dunkle Innenfelder mit duenner Hellkante 2 px, Radius ca. 6 px. Reiter 153 x 22 px = 7,0 zu 1. "Claim All" 125 x 26 px = 4,8 zu 1. Reward-Kachel 49 x 50 px.
- Kontur duenn (1 bis 2 px), Elemente schweben durch Glow statt durch Kontur.

4 Licht und Material
- Licht oben: Knopf "Upgrade" Zeilenmittel 0,64 oben, 0,70 bis 0,77 (Glanzband bei 40 bis 60 Prozent der Hoehe), 0,51 bis 0,57 unten (GEMESSEN); "Claim All" 0,63 oben bis 0,48 unten.
- Material: Glas/Gel-Knoepfe auf schwarzem Glas; Titel-Banner wie Eis und Rauch mit Leuchten (Neon). Tiefe: Glow (aeusserer Schein) und Kontrast Schwarz/Neon.

5 Textur
- Koerper mit sehr feinem Punktraster (kaum sichtbar). Banner mit Rauch- und Risse-Textur (Bild, kein Muster). Kein messbares Muster; Kontrast unter 7 Prozent.

6 Typografie
- Runde fette Grotesk, weiss mit duenner dunkler Kontur (1 px), Titel farbig mit dunkler Kontur und Verlauf. Stufen (GEMESSEN): Titel 28 / "Level 1" 20 / Kartentitel 17 / Zahlen 10 bis 13 / Beschreibung 6 bis 7 / "Progress" 5.
- Zahlenformat: "50 > 100" (Vorher/Nachher) mit Pfeil als Zeichen ">", "100" Preis mit Muenzkreis, "300x" Menge, "23h 59m" Restzeit, "75%". Vorher/Nachher steht in einer Zeile (klar).

7 Ikonografie
- Flache bis halbflache Symbole (Truhe, Barren, Kreuz) in Einzelfarbe mit Innenlinien, Kontur nur als Farbwechsel; ca. 60 x 60 px. Reward-Kacheln mit Regenbogen-Hintergrund und Edelstein. Detailgrad niedrig bis mittel. Dornenfoermige rote Schliessen-Markierung statt Knopf.

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild). Kein Indiz (nur Leuchten an Titeln, nicht belegt).

9 UX
- Taps: Upgrade kaufen 1 Tap (Knopf je Karte); "Claim All" 1 Tap; Quest-Detail ansehen 1 Tap in der Liste; "Claim" 1 Tap.
- Daumenzone: Knoepfe am Fensterboden (Upgrade unten in der Karte, Claim unten rechts) = gut. Schliessen oben rechts, klein.
- Immer sichtbar: Stufe, Kosten, Vorher/Nachher, Restzeit "Daily Quests ends in 23h 59m" (Dringlichkeit). Plakette "1" an Reitern = Neues. Fortschritt in Balken je Teilziel.
- Kaufdruck gering: Kosten klar, kein Angebot.

10 Emotion
- Stolz und Fortschritt: Vorher/Nachher-Zahlen in Gruen, Belohnungs-Kacheln mit Regenbogen.

11 Prinzipien-Kandidaten
- Verbesserung zeigt Vorher > Nachher in einer Zeile | 50 > 100, Ziffernhoehe 10 px, Kontrast 10,3 | gemessen
- Kosten direkt ueber dem Knopf, Knopf am Kartenboden | Abstand ca. 6 px, Knopf 77 x 23 px | gemessen
- Reiter mit Zahl-Plakette fuer Neues | 3 von 3 Reitern, Plakette ca. 14 px | gemessen
- Gesamt-Anspruch "Claim All" getrennt von Einzel-Claim | Knopf 125 x 26 px links unten | gemessen
- Gefaehrliche Aktion rot und raeumlich getrennt | "Abandon" rot, 60 px von "Claim" entfernt | geschaetzt

12 Schwaechen, nicht uebernehmen
- Schwarze Koerper (V 4 bis 28 Prozent) und Titel auf dunklem Banner: Titel "Upgrades" 3,1 zu 1; kleine Texte 5 bis 7 px; "75%" 2,3 zu 1.
- Weisser Text auf mittelgruenen Knoepfen nur 2,8 bis 3,7 zu 1.
- Kreatur-Banner als Titel: nicht Blech-Cartoon, teuer.

---

## 006 / slide_02.jpg

Pfad: docs/ui-referenzen/006_anime-rng-td-ultra-ui/slide_02.jpg
Zeigt: zwei Fenster: "Milestones" (limettengruen, linke Kategorieliste, Fortschrittsbalken in Segmenten, Liste von Erfolgen mit Belohnungen und Haken) und "Areas" (pink/violett, Liste von Zielorten mit Bildkarten).
Eignung fuer SCRAP TITAN: 5 von 10 (Segment-Fortschritt und Erfolgsliste uebertragbar; Gestaltung sonst zu duester).

1 Hierarchie
- Sekunde 1: die leuchtenden Titel-Banner (Limette, Pink). Sekunde 2: die Erfolgs-Zeilen mit Belohnungs-Kacheln und Haken. Sekunde 3: "Claim All" und Segmentbalken.
- Konkurrierende Elemente: Milestones ca. 35 (4 Kategorien, Balken, 4+ Zeilen mit je 5 Teilen), Areas ca. 5.
- Groesse (GEMESSEN): Titel 33 px; Kategorie-Knopf-Text 9 bis 10 px; Erfolgs-Titel 8 bis 10 px; Beschreibung ca. 5 bis 6 px je Zeile; Gross zu klein 33 : 5,5 = 6 zu 1.

2 Farbe
- Milestones (GEMESSEN): dunkel 66,8 Prozent, Gruen 17,0, Gelb 5,1, Grau/Weiss 5,0, Rosa/Rot 2,8. Dominant #13160B (59,1), #3E4923 (15,3), #60883A (12,1), Akzent Limette #ADC62E (6,4), Rosa Belohnung #BD406D (3,1). Areas: dunkel 79,0, Orange 6,0, Violett 6,5.
- Naeherung 60-30-10: Milestones 67 dunkel / 17 Gruen (Thema) / 16 Rest; Areas 79 / 6 / 15.
- Kontraste (GEMESSEN): "Category Progress" 12,5; "9 / 10" 12,8; "Battle Achievement" gruen 7,0; "God of War" orange 8,2; Beschreibung grau 3,6 (schwach); Kategorie-Knoepfe 8,8 bis 9,3; "Claim All" 3,9; Titel "Milestones" 8,1; "Areas" 4,3; "Market" 13,6; "Gold Shop" 11,2; "Purchase..." 5,5; Mengen "300x" 1,8 (auf Pink, unlesbar).
- Farbe als Information: Gruen = fertig (Haken) und Fortschritt; Orange = Erfolgstitel; Gruen/Hellgruen = Kategorie; Pink-Regenbogen-Kacheln = Belohnung. Fortschritt segmentiert in 10 Teile, 9 gefuellt.

3 Form
- Milestones-Fenster 529 x 325 px = 1,63 zu 1, Kontur 2 px (limettengruen), Radius ca. 6 px; Kategorie-Knoepfe 139 x 34 px = 4,1 zu 1, Luecke 7 px, Radius ca. 4 px. Erfolgszeile 320 x 52 px (6,2 zu 1), Pitch 71 px, Luecke ca. 19 px. Haken-Knopf 30 x 52 px. Areas-Fenster 394 x 245 px = 1,61 zu 1, Bildkarten 90 x 70 px.
- Fortschrittsbalken 342 x 11 px = 31 zu 1, 10 Segmente.

4 Licht und Material
- Knopf "Claim All": Zeilenmittel 0,57 bis 0,65 oben und Mitte, 0,48 bis 0,56 unten (GEMESSEN); Kategorie-Knoepfe glaenzend mit hellem Oberstreifen (Gel). Koerper dunkel (V 22 bis 28 Prozent), Banner leuchtet (Neon).
- Material: Gel-Knoepfe auf Glas; keine Schatten, Tiefe durch Glow und Kontrast.

5 Textur
- Segmentbalken als diskretes Muster (10 Segmente, je ca. 34 px). Sonst keine messbare Textur (Kontrast unter 7 Prozent).

6 Typografie
- Runde fette Grotesk, weisse bis farbige Fuellung, 1 px Kontur; Titel mit dunkler Kontur. Stufen (GEMESSEN): Titel 33 / Fortschritt 11 / Kategorie 9 bis 10 / Erfolgstitel 8 bis 10 / Menge 6 / Beschreibung 5 bis 6.
- Zahlenformat: "9 / 10 (90%)" (Bruch und Prozent), "300x" Menge.

7 Ikonografie
- Belohnungskacheln mit Edelstein und Karte auf Pink-Regenbogen; Haken weiss auf Gruen. Detailgrad mittel. Areas mit Bildkarten (Foto-Ausschnitte).

8 Animation
- Unbekannt, Quelle fehlt (nur Standbild).

9 UX
- Taps: Erfolg einloesen 1 Tap auf Haken-Knopf; "Claim All" 1 Tap; Kategorie wechseln 1 Tap. Zu den Areas 1 Tap auf Karte.
- Daumenzone: Kategorien links, Claim All links unten (linker Daumen); Haken rechts am Zeilenende.
- Immer sichtbar: Gesamt-Fortschritt "9 / 10 (90%)" in 10 Segmenten, Belohnungen mit Mengen. Fortschritt: Segmentbalken; Gelegenheit: gruene Haken = einloesbar. Kaufdruck keiner.

10 Emotion
- Stolz und Ordnung: 90 Prozent in Segmenten (fast voll), Haken-Reihe, Belohnungs-Kacheln.

11 Prinzipien-Kandidaten
- Fortschritt in 10 Segmenten zeigt "fast fertig" besser als eine glatte Linie | 10 Segmente, 9 gefuellt, 342 x 11 px | gemessen
- Einloesbare Zeilen tragen grossen Haken rechts | Haken-Knopf 30 x 52 px | gemessen
- Sammel-Knopf "Claim All" einzeln links unten | 139 px breit | gemessen
- Zeilenpitch gleichmaessig | 71 px, Abstand 19 px | gemessen
- Kategorie als linke Liste, Inhalt rechts | 139 px zu 320 px = 30 zu 70 | gemessen

12 Schwaechen, nicht uebernehmen
- Beschreibung 5 bis 6 px und 3,6 zu 1; Menge "300x" nur 1,8 zu 1.
- Schwarze Koerper, Neon-Glow und Kreatur-Banner passen nicht zu Navy-Blech.
- Areas-Fenster ist leer (viel Leerraum); Bildkarten klein.

---

# VERGLEICHSTABELLE

Alle Werte GEMESSEN, ausser mit (g) = GESCHAETZT. Kontur relativ = Konturdicke / Elementbreite (Kachel oder Knopf). Radius/Hoehe fuer Knopf oder Karte, Abschraegung bei 003 in Klammern.

| Bild | Dominantfarbe HEX | 60-30-10 (Prozent) | Radius/Hoehe | Kontur relativ | Kleinste Schrift px (Prozent von H) | Eignung |
|---|---|---|---|---|---|---|
| 003/01 HUD | #955F53 Szene (UI gedaempft #533A6F) | Szene 72, UI ca. 26 (g) | (Schraege 0,15) | 3,5 Prozent | 6 (1,0) | 6 |
| 003/02 Shop | #1E1E2B | 68 dunkelkalt / 20 warm / 12 Rest | (Schraege 0,09) | 0,8 Prozent Fenster, 3 Prozent Karte | 5 (0,84) | 8 |
| 003/03 Reveal | #210F2A / #381961 | 75 Hintergrund / 25 Karten | (Schraege 0,04) | 2 bis 6 Prozent (Rahmen) | 11 (1,9) | 7 |
| 004/01 HUD | #DDE3E8 Wolken / #0C9CF8 Himmel | Szene 86 kalt-hell, UI grell | 0,09 bis 0,16 | 4 Prozent | ca. 9 (1,3) (g) | 6 |
| 004/02 Store | #3F3A62 / Kopf #F9C20B | 41 warm / 33 violett / 13 dunkel / 9 weiss | 0,01 (Fenster), 0,10 bis 0,16 (Knopf) | 0,8 Prozent Fenster, 3 bis 6 Prozent Knopf | ca. 9 (1,3) | 5 |
| 004/03 Index | #1C2E34 / #0A0F0E | 52 dunkel / 21 neutral / 19 cyan / 8 Rest | 0,01 | 0,8 Prozent, Karte 2 Prozent | ca. 10 (1,5) | 7 |
| 005/01 Pets | #24252B | 46 dunkel / 42 bunt / 12 Rest | 0,03 (Karte), 0,13 (Knopf) | 3 bis 6 Prozent | ca. 6 (1,2) | 8 |
| 005/02 Craft | #202127 | 43 dunkel / 36 Gelb+Orange+Weiss / 21 Rest | ca. 0,10 (g) | 3 Prozent | ca. 7 (1,4) | 7 |
| 005/03 Trade | #1E2226 | 50 dunkel / 25 bunt / 25 Rest | ca. 0,12 (g) | 2 bis 4 Prozent | 6 (1,2) | 7 |
| 006/01 Upgrades+Quests | #0F0C0F / #0B121D | 65 bis 69 dunkel / 12 bis 24 Thema / 10 bis 20 Rest | 0,13 (Karte; Radius/Breite 0,18) | 1,7 Prozent | 4 bis 5 (0,9) | 6 |
| 006/02 Milestones+Areas | #13160B / #1C0C1D | 67 dunkel / 17 Gruen / 16 Rest (Areas 79 / 6 / 15) | ca. 0,12 (g) | 1,5 Prozent (g) | 5 (1,0) | 5 |

# WAS MACHEN DIESE BILDER BESONDERS GUT, WAS IST DER GEMEINSAME KNIFF

Alle elf Bilder trennen konsequent eine ruhige, dunkle Grundflaeche (43 bis 79 Prozent Flaechenanteil im Fenster) von wenigen, sehr satten Farbtraegern: Seltenheits-Karten, Kauf-Knoepfe, Themenband. Die Aussage "Hier klicken" und "Das ist selten" entsteht allein aus Saettigung (63 bis 94 Prozent) und Helligkeit (86 bis 95 Prozent) gegen einen dunklen Grund, nicht aus Zierrat. Zweiter Kniff: Immer dieselbe Konturregel (dunkle Aussenkontur, 2 bis 4 px bzw. 3 bis 6 Prozent Elementhoehe) und derselbe Lichtverlauf (hell oben, dunkler unten, bei 004 zusaetzlich heller Fussrand) auf allen Plaketten, Knoepfen und Karten; dadurch lesen sich auch bunte Teile als eine Familie. Dritter Kniff: Zustaende stecken im Material, nicht in Zusatztext: deaktiviert = grau und ohne Glanz (005 Craft), gesperrt = Schloss und Platte (003 HUD), besessen = graue Plakette statt Preis (003 Shop), unbekannt = Silhouette (004 Index). Vierter Kniff: Gruppierung statt Reduktion; auch Fenster mit 35 bis 45 Teilen bleiben lesbar, weil jede Karte denselben Raster-Aufbau (Symbol links, Titel oben, Preis rechts) traegt (Pitch 100 px, Luecke 7 bis 10 px). Fuenfter Kniff: Seltenheit waechst gleichzeitig in mehreren Kanaelen (Farbe, Schriftgroesse +45 Prozent, Rahmenstaerke, Leuchten). Die Schwaechen sind ebenfalls gemeinsam: Mini-Texte unter 7 px, Kontraste unter 4,5 bei Statuspillen und gruenen Knoepfen, Dauer-Angebote mit Verknappung.

# NICHT MESSBAR / OFFEN

- Alle Animationen, Timing, Hover-Zustaende: Quelle fehlt (nur Standbild).
- Echte Roblox-Pixelgroessen (Vorschau skaliert, Kompression); Prozent von H ist der belastbarere Vergleich.
- Radius an abgeschraegten Ecken (003, 004/02) nur als Naeherung; Schriftgroessen in Punkt unbekannt (nur Hoehe in px).
- Rasterperiode (Punkte, Noppen) teils mit JPEG-Raster vermischt: belastbar nur 003 Kopfband (6 px), 005 Noppen (21 bis 22 px).
- Auch die Zaehlung "konkurrierende Elemente" ist von Hand gezaehlt (GESCHAETZT).
