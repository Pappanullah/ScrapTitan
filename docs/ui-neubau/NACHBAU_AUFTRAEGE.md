# Nachbau-Auftraege aus den 20 Gemini-Paketen (Stand 25.12.2026)
Quelle: docs/ui-neubau/gemini_ergebnisse/PRUEFUNG_01.md bis PRUEFUNG_20.md. Alle 20 Pakete sind vom Nutzer als Stilvorlage freigegeben. Gemini-Bilder gehen nie ungeprueft ins Spiel: alles wird in Figma als Vektor nachgebaut und in Roblox nativ (Frame, UICorner, UIStroke, UIGradient, gezeichnete Symbole) gebaut. Nutzer-Entscheide: Legendaer ist golden gefuellt; Eckwinkel um die Titan-Leiste und Eckbeschlaege an Fenstern sind im Nachbau drin, bis der Nutzer widerspricht; "schoen" gilt erst nach Vorher/Nachher-Bildern.

## A. Stil-Gesetz (aus Paket 01 bis 09, gemessen)
- Kontur auf JEDEM Objekt dasselbe Navy #0E111E, nie getoent (gruen, rot, braun, kupfern, violett). Dicke ca. 3 Prozent der Symbolbreite (Fenster 648 px: 12 px, Roblox UIStroke 3 bis 4).
- 3-Ton-Cel-Shading, Licht oben links, genau ein Glanz je Objekt plus ein Glanzpunkt, KEIN weicher Schatten (harter Versatzschatten wird im Spiel gezeichnet).
- Fenster: Rahmenblau #35559F, Tablett #1D2549 (oben #283862), Kopfband 13 Prozent der Hoehe mit runden Ecken, Titelplakette ueber dem Fensterrand, Muster symmetrisch bei 6 bis 10 Prozent Kontrast, Tablettrand mit Innenschatten.
- Seltenheit immer Farbe PLUS Form der Eckmarke: Gewoehnlich grau Kreis #9AA4B8, Ungewoehnlich gruen Quadrat #4CC85A, Selten blau Raute #35C6FF, Episch lila Sechseck #BA68F0, Legendaer gold Stern #FFD54F (golden gefuellt), Mythisch rosa Funke #FF5C7A (nicht Gefahr-Rot #E5383B), Secret Navy mit Regenbogenrand.
- Keine Glyphen, keine Emojis in UI-Texten; Symbole gezeichnet. Das Zeichen ">" in "360 > 440" besser als gezeichneter Pfeil.

## B. Symbole (Pakete 02 bis 08, 48 Stueck)
- Kontur Navy #0E111E in Lock-Dicke bei ALLEN, besonders Beutel, Kiste, Geschenk, Pokalsockel (waren gruen, braun, dunkelrot), Fackel-Flamme.
- Fackel: Schlauchende schliessen. Schluessel: helleres Messing, Schloss und Schluessel nicht dieselbe Orange, Griffloch vereinfachen. Krone und Pfeil: Glanzpunkte.
- Wecker heller (Blautoene), Drohne groesser und kompakter, Zeilen in Buch und Kalender grober (3 bis 4).
- Bombe in hellerem Anthrazit #3A4468 mit hellem Rand, Faust vereinfachen, Rakete etwas groesser, Titan-Auge als Bullauge behalten.
- Baum in der Kugel heller #D9A8FF, Muetze mit Glanzpunkt, Wuerfelpunkte Navy.
- Reglerplatte in Lock-Dicke, Schallwellen dicker, NEU-Stern gold oder orange (nicht rosarot), Tauschpfeile ohne Luecke.
- Fehlen noch: Icons fuer Talente, Stil, Pass, Sammlung, Handel.
- Ein Bild je Sache durch alle Fenster: gruener Rucksack = Bag, orange Tasche = SHOP, Zahnrad-Muenze = Geld.

## C. Knoepfe (Pakete 11 bis 13), nativ in Roblox
- Aufbau: Frame, UICorner (Pille), UIStroke Navy, UIGradient hell zu dunkel, Boden als zweiter dunklerer Frame, Glanz als Verlauf (nicht Bild, damit dehnbar).
- Farben: Gruen (Haupt), Orange, Cyan, Rot #E5383B, Lila, Stahl (Mittelton #8FA0B5 mit Navy-Schrift). Gedrueckt nur ca. 15 Prozent dunkler. Gesperrt = einheitlich der Look aus Paket 11 (dunkle Innenschale, #5C6B81 bis #8FA0B5) fuer ALLE Farben.
- Schrift auf Knoepfen weiss mit Navy-UIStroke. Beschriftungsflaeche in allen Zustaenden gleich.
- Mindesthoehe 44 px (Handy), Hauptknopf (Kaufen, Collect) mindestens 56 px.
- Schliessen-Knopf 44 bis 48 px, rot, weisses X mit roter Randlinie. Schalter 44x28 px (AN gruen, AUS grau), Reglerknopf Navy-Kontur, Schiene und Knopf getrennt, Haekchen-Kasten gruen/Navy.
- Reiter selbst bauen: aktiv groesser, orange, glaenzend, Leuchten als UIStroke hellorange, mit dem Tablett verbunden; inaktiv kleiner, Navy; beide mindestens 44 px hoch.

## D. Karten, Leisten, Abzeichen (Pakete 10, 14, 15)
- Karte: Seitenverhaeltnis 0,72; Symbolschacht und Titelplatte IMMER Navy (nicht getoent); Kontur Navy; Eckmarke klein (ca. 18 Prozent der Kartenbreite, mindestens 14 px) und ganz auf der Karte; Muster symmetrisch.
- Leisten: hoeher (mindestens 36 px), Zahl NEBEN der Leiste nicht darin (Mindestschrift 14 px), Level-Leiste 10 bis 12 Prozent der Hoehe, Teilstriche IN der Leiste, runde Fuellkappen, Muenze = Lock-Muenze mit Zahnrad (separate Ebene, ragt aus der Pille).
- Pillen heller als der HUD-Grund (#161C3E), damit sie nicht verschmelzen (Geld, Titan, Hinweis unterscheidbar).
- NEU-Band: Dreieck-Eckband selbst bauen (Paket 15 Streifen unbrauchbar). Banner: Mittelstueck plus zwei feste Enden (9-Slice), Navy-Kontur.
- Hinweisleiste mindestens 48 px hoch (Schrift 14 bis 16 px), Farbring plus Keil (Info blau, Erfolg gruen, Fehler rot, Belohnung gold). Sprechblase heller (#2A3868) oder mit hellem Innenrand. Benachrichtigungspunkt rot, klein und gross.

## E. Effekte (Paket 16), als Partikel
- Funkelstern, Muenze, Konfetti (5 Formen), Wolke einzeln ausschneiden und als ParticleEmitter-Bilder benutzen (nicht als Blatt).
- Strahlenfaecher (12 Strahlen) und Auswahlring selbst bauen: goldener Verlauf mit Transparenz, Ring als UIStroke mit Verlauf (kein schwerer Rahmen).
- Dampf: drei getrennte Wolken.

## F. Bildschirme (Pakete 17 bis 20)
- Layouts im richtigen Verhaeltnis bauen: Handy 750 zu 381, PC 16 zu 9. Gemini-Bilder 17, 18, 20 waren 2,33 zu 1.
- Kein Knopf unter 44 px (Preisknopf, Reiter, Schliessen waren 25, 31, 39 px).
- HUD: Beutel-Zahl neben die Leiste, Schrift mindestens 14 px, drei Tabletts unterscheidbar, Titan-Leiste mit Eckwinkeln (Nutzer-Ja).
- Shop: Titelplatten Navy, Stufenpunkte zeichnen (Paket 19 hatte keine), Untertitel mit Kontrast mindestens 4,5 zu 1 (waren 2,2 bis 4,0), Symbole 40 bis 45 Prozent der Kartenhoehe auf dem PC, Sicherheitsrand mindestens 3 Prozent, Roblox-Leiste oben links (Menue, Chat) im Spiel pruefen (Stufe E).
- Fund-Bildschirm: Abdunklung 60 bis 70 Prozent, "1 in 500" mindestens 14 px, Collect mindestens 56 px, Sternmarke auf der Karte, Banner aus drei Teilen, Legendaer-Karte golden gefuellt (Nutzer-Entscheid), Muenzen als weniger und kleinere Partikel.

## G. Reihenfolge (Vorschlag)
1. Figma: Tokens und Stile aktualisieren (Farben, Kontur, Masse), dann Komponenten: Knoepfe (6 Farben x 3 Zustaende), Reiter, Schalter/Regler/Haken, Karte (6 Stufen), Leisten, Abzeichen, Hinweisleiste.
2. Figma: Fensterrahmen als Komponente (Orange, Cyan, Lila), Kartenzustaende (gekauft, gesperrt, max).
3. Figma: Handy-HUD, Shop Handy, Shop PC, Fund im richtigen Verhaeltnis.
4. Bilder an den Nutzer (Vorher/Nachher); erst nach seinem "schoen" Tokens nach src/client/ui/UiTheme.luau und Umsetzung Fenster fuer Fenster (HUD, Shop, Mehr, Aufgaben, Karte, Werkstatt, Talente, Sammlung, Stil, Geschenk, Einstellungen, Drohnen, Pass, Popups/Banner, Rest).
5. Pruefer-Rollen und Maengelliste (mindestens 10 neue Maengel je Paket), Daumen-Test, DE+EN-Texte.

## Stand Nachbau in Figma (Datei "Scrap Titan UI Kit", Seite "Bausteine v2")
- 25.12.2026: Knopf v2 (Komponentensatz 15:99): 6 Farben (Gruen, Orange, Cyan, Rot, Lila, Stahl) x 3 Zustaende (Normal, Gedrueckt, Gesperrt) = 18 Varianten, Hoehe 56 px, Breite dehnbar, Beschriftung als Textfeld-Eigenschaft, Kontur Navy 3 px, Farben und Kontur an Variablen gebunden (17 neue Variablen in "Farben": knopf/rot-oben usw., boden/*).
- Reiter v2 (16:9): Aktiv (orange, 56 px, Leuchten, mit Tablett verbunden) und Inaktiv (Navy, 48 px).
- Vorschau-Rahmen 16:10 mit Tablett, Reitern und Knoepfen.
- Die alten Bausteine (Seite "Komponenten") sind unveraendert; sie werden erst ersetzt, wenn der Nutzer die Bilder bestaetigt hat.
- Offen aus Abschnitt C: Schalter, Regler, Haekchen-Kasten, Schliessen-Knopf.
- 25.12.2026 (2): Schliessen v2 (18:64, 48 px, Normal/Gedrueckt), Schalter v2 (18:73, 56x32, An/Aus), Regler v2 (18:74, 240x40), Haken-Kasten v2 (18:88, 36 px, An/Aus), Karte v2 (19:121, 6 Stufen, 180x250, Eckmarke je Stufe in Form PLUS Farbe auf dunkler Markenplatte, Legendaer golden gefuellt). 8 neue Variablen karte/*-oben/unten in "Farben". Vorschau-Rahmen 19:128.
- Bekannte Grenze: Karten-Instanzen duerfen in Figma nicht gestreckt werden (Teile skalieren nicht mit); feste Groesse 180x250, im Spiel ueber UIScale.
- Offen: Kartenzustaende (gekauft/gesperrt/max), Leisten, Abzeichen/Banner/NEU-Band, Fensterrahmen, Effekte, dann die vier Bildschirme.
- 25.12.2026 (3): Karte v2 (19:121) jetzt 24 Varianten (6 Stufen x Normal, Gekauft, Gesperrt, Max): Gekauft = gruener Haken oben rechts plus gruener Streifen unter dem Titel, Gesperrt = Abdunklung plus gezeichnetes Schloss, Max = goldenes Leuchten plus MAX-Band.
- Fensterrahmen v2 (21:232): Orange, Cyan, Lila; 640x400, dehnbar (Constraints, im Test auf 860x520), Titelplakette ragt ueber den Rand, Kopfband mit Streifenmuster, Tablett mit Innenschatten, Schliessen-Knopf als verschachtelte Instanz, Nieten unten.
- Leisten: Geld-Pille v2 (22:155, Muenze ragt heraus, Pille hellere Farbe flaeche/pille #2A3868), Leiste v2 (22:202, 4 Farben, Teilstriche in der Leiste, Zahl daneben), Hinweisleiste v2 (22:238, 4 Arten mit Farbring, gezeichnetem Symbol und Keil, 56 px hoch), Punkt v2 (22:246, klein 16 / gross 30), Sprechblase v2 (22:247).
- Abzeichen: NEU-Band v2 (23:159, Dreieck-Eckband), Banner v2 (23:187, Gold/Rot/Cyan, Mittelstueck dehnbar plus zwei feste Enden).
- Effekte v2 (24:154): Funkelstern, Muenze, 5 Konfettiformen, Wolke, Dampf, Strahlenfaecher (12 Strahlen, Verlauf), Auswahlring (Verlauf, duenn). Noch nicht einzeln als Bilder exportiert.
- Vorschau-Rahmen: 25:154 (Fenster mit allen neuen Bausteinen). Neue Variable flaeche/pille.
- Offen: Handy-HUD, Shop Handy, Shop PC, Fund im richtigen Verhaeltnis; Secret-Stufe (Navy mit Regenbogenrand) fehlt noch in Karte v2; Icons fuer Talente/Stil/Pass/Sammlung/Handel.
- 25.12.2026 (4): Bildschirme in Figma, Seite "Bildschirme v2": Handy HUD 750x381 (28:177), Handy Shop 750x381 (28:302), PC Shop 960x540 = 16:9 im Massstab 1:2 (29:273), Fund 750x381 (29:564). Alles aus Instanzen der Bausteine, Hintergrund nur Platzhalter.
- Neue Bausteine auf "Bausteine v2": Icon Rucksack v2 (27:289, gruen = Bag), Icon Krone-Zahnrad v2 (27:298), Rundknopf v2 (27:319), Titan-Leiste v2 (27:323, mit 4 Eckwinkeln), Upgrade-Karte v2 (27:437, Power/Bag/Speed/Magnet, Preisknopf 44 px).
- Gemessen im Entwurf: Knoepfe 56 px, Preisknopf 44 px (Flaeche 38), Reiter 56/48, Schliessen 48, Rundknopf 56; kleinste Schrift 14 px; Sicherheitsrand ca. 3 Prozent (HUD 24/12 px bei 750x381, 29/16 px bei 960x540); Fund: Collect 56 px, "1 in 500" 16 px, Abdunklung 68 Prozent (Shop 60).
- Abweichungen/Offen: (a) alte Icon "Shop" (Icons-Seite) ist gruen, Gesetz sagt orange Tasche = SHOP: in den Bildschirmen wird die orange Icon "Beutel" fuer SHOP benutzt, die alte Icon-Benennung muss beim Einbau bereinigt werden; (b) die Beutel-Leiste im HUD ist eine vom Baustein geloeste Kopie (Fuellung per Hand), sonst laesst sich die Fuellbreite in Figma nicht setzen; im Spiel ist die Fuellung ein Prozentwert; (c) PC-Fenster 79 Prozent der Breite (Vorgabe 65 bis 68), Symbole nur ca. 28 Prozent der Kartenhoehe (Wunsch 40 bis 45) wegen vier Karten: Entscheidung noetig; (d) Stufenpunkte auf Shop-Karten (Mangel Paket 19) nicht gebaut; (e) Werte Speed +3 -> +4 Prozent und Magnet 46 -> 50 sind Beispielwerte; (f) Roblox-Leiste oben links auf dem PC (Stufe E) im Spiel pruefen; (g) Secret-Stufe der Karte fehlt.

- UI-GIPFEL Welle 1 (25.12.2026): Referenzanalyse und Prinzipien-Katalog fertig (`ANALYSE_REFERENZEN.md`, `PRINZIPIEN.md` mit 87 Prinzipien, `analyse_teil/TEIL_1-4.md`, Stand in `WELLE_1.md`). Nur Doku, nichts im Spiel. Naechste Welle: `SYSTEM_V3.md` (Farbe, Material, Licht, Typo, Raster, Symbole, Bewegung, Ton, UX, Leistung). Bausteine v3 und neue Bildschirme erst danach.

- UI-GIPFEL Welle 2 (25.12.2026): Design-System v3 als Entwurf (`SYSTEM_V3.md`: Farbfamilien mit 5 Stufen, Modi, gemessene Kontraste, 6 Materialien, Typo, Raster, Symbole, Ton/Haptik, UX, Leistung, Module; `BEWEGUNG_V3.md`: 9 benannte Bewegungen, TweenInfo-Tabelle, Mikrointeraktionen, Rituale; `IDEEN_V3.md`: 28 Ideen bewertet, 10 spezifiziert; Messskript `messskripte/kontrast_v3.py`; Stand in `WELLE_2.md`). Nur Doku, nichts im Spiel. Naechste Welle: Figma-Seite "Bausteine v3".

- UI-GIPFEL Welle 3 Zwischenstand (25.12.2026): Figma-Seite "Bausteine v3" begonnen: Variablen "Farben v3" (40), Knopf v3 (21 Varianten), Seltenheit v3 (7 Formen), Stufenpunkte, Fortschrittsring, Karte Sammlung v3 (Secret, Holo, Silhouette), Titan-Auge (5 Zustaende), Muenzkaskaden-Storyboard. Stand und Luecken in `WELLE_3.md`. Nichts im Spiel.

- UI-GIPFEL Welle 3 fertig und Welle 4 begonnen (25.12.2026): Bausteine v3 komplett (Reiter, Schalter, Regler, Haken, Schliessen, Fensterrahmen, Banner, Rituale, Stile, Masse- und Bewegungsvariablen), HUD Handy in drei Zustaenden (Figma "Bildschirme v3"), Pruefung in `PRUEFUNG_HUD_HANDY.md` (18 Maengel M-0847 bis M-0864, 13 behoben). Stand `WELLE_4.md`. Nichts im Spiel, Freigabe steht aus.

- UI-GIPFEL Runde 2, Welle 5 (25.12.2026): Handy-HUD v4 (Schrottplatz-Arcade: Gummi-Knoepfe, Messingtafeln mit Nieten, Stahlrinne mit Riffel, Zahnrad-Ring am Hauptknopf). Bilder: docs/neubau-360/fotos/hud_nachher_handy_{hafen,kampf,erkunden}_v4_entwurf.jpg, Uebersicht docs/ui-neubau/hud_v4_runde2_uebersicht.jpg. Nachbau erst nach Abnahme (ABNAHME_V4.md, folgt in Phase 5). Material und Schichtenrezept: MATERIAL_V4.md. Pruefung: PRUEFUNG_HUD_V4.md. Eigene Texturen brauchen Upload (nur nach Satz 'Upload jetzt <Dateiname>').

## UI-GIPFEL Runde 3, Welle 6 (25.12.2026)
- Phase A fertig: INVENTUR_V5.md, ABSTAND_V5.md, SUCHLISTE_V5.md, LIZENZEN.md (leer), Vergleichsbild vergleich_v5_ref_vs_ist.jpg.
- Neue Erlaubnis fuer freies Material gilt nur je Paket nach "Ja, <Name>" oder "Ja, alle"; Anfrage D01 bis D35 liegt vor.
- Naechste Schritte nach Freigabe: Laden in docs/ui-neubau/fremd/<paket>/, Kontaktblaetter, Veredelungs-Pipeline, Blender-Symbolstudio, LEITMOTIV_V5.md.

