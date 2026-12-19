# Gesamtauswertung Referenzen (Stand 19.12.2026)
Grundlage: 16 Produkte, 39 Slides in `docs/ui-referenzen/` plus Deine Vorlage (30 Fenster). Alle Aussagen nennen Pfad; Zahlen sind **Augenmass aus Bildschirmfotos (1200 px breit), keine Pixelmessung**, ausser wo "gemessen" steht. Auf einzelne Palettenwerte (HEX) verzichte ich bewusst, bis sie per Python aus den Bildern gemessen sind (steht in der Bibel als offen).

## 12 Gemeinsamkeiten der besten Pakete
1. **Ein Fenster = eine Farbe im Titelband** (Rot Shop, Blau Index, Gelb Store, Gruen Upgrades): 001/slide_01-06, 009/slide_01-02.
2. **Dicke dunkle Aussenkontur** um Fenster, Karten, Knoepfe (001, 004, 005, 007, 009, 013).
3. **Titelband ca. 12 bis 15 % der Fensterhoehe**, Symbol ueberlappt das Band links (001/slide_02, 005/slide_01, 009/slide_01).
4. **Grosses rotes X rechts oben**, am besten als eigener Block in Bandhoehe (013/slide_01); duenne X (006) sind schwach.
5. **Hauptknopf Limettengruen, volle Breite der Karte**, Preis im Knopf (009/slide_01).
6. **Premium/Robux-Kauf in Violett/Magenta**, klar getrennt vom Gruen (001/slide_01, 003/slide_02).
7. **Drei Knopf-Zustaende auf einen Blick**: Claimed grau, Claim gruen, Locked rot (001/slide_02, 013/slide_01).
8. **Seltenheit als Farbe + Text-Pille** (Common grau, Uncommon gruen, Rare blau, Epic lila, Legendary gold, Mythic rot/pink, Secret dunkel/regenbogen): 001/slide_03, 003/slide_03, 007/slide_01.
9. **Glanz**: diagonaler heller Streifen auf Band und Karten (009, 001), Knopf oben heller.
10. **Muster in Flaechen** (Noppen/Raute/Streifen) statt glatter Farbe (001, 005, 009, 013).
11. **Fortschritt sichtbar**: Leiste mit Zahl "57/100" in der Leiste (001/slide_01), segmentiert (006/slide_02), Punkte-Stufen (009/slide_02), Index mit "4/4 +5 % Bonus" (004/slide_03).
12. **Belohnung inszeniert**: Strahlen hinter Karten, grosser "Continue/Collect"-Knopf (003/slide_03, 007/slide_01).

## 10 haeufigste Fehler (nicht uebernehmen)
1. Kleintext (< 14 px am Handy): 002/slide_05, 003/slide_02, 006, 014.
2. Kaufdruck: "ONLY 99", -60 %, Fake-Zeitlimit "Ends in ..." (003, 009/slide_01).
3. Seltenheit nur ueber Farbe in manchen Slots (001/slide_04, 014/slide_02).
4. Dunkle Neon-Optik wirkt unruhig und passt nicht zu hellem Spielzeug (006).
5. Zu viel auf einem Bildschirm: HUD mit 20+ Kacheln (007/slide_02) - ueber 25 % Flaeche.
6. Rotes "LOCKED" sieht wie ein Fehler aus (001/slide_02, 013/slide_01).
7. Duenne X-Knoepfe am Fensterrand (006/slide_01).
8. Regenbogenrand flimmert (015/slide_01).
9. Frei schwebende Symbole ohne Flaeche verschwinden auf hellem Grund (010/slide_01).
10. Niedrig aufgeloeste Slides (008/slide_02, 625 px) - nicht als Massstab nutzbar.

## Zahlen (Augenmass, nicht gemessen)
| Groesse | typischer Wert | Beleg |
|---|---|---|
| Titelband / Fensterhoehe | 12 bis 15 % | 001/s01, 009/s01, 013/s01 |
| Eckenradius | klein, ca. 3 bis 6 % der Kante (fast eckig) | 001, 009 |
| Konturdicke aussen | ca. 2 bis 3 % der Fensterbreite, sehr dunkel | 001, 005 |
| Schichten je Rahmen | 4: Aussenkontur, Farbband/Farbrand, Innenkontur hell, Glanz | 001, 009 |
| Knopfhoehe | ca. 7 bis 10 % der Fensterhoehe | 009/s01 |
| Fensterbreite | 40 bis 65 % der Bildbreite | 001 (40 %), 005 (60 %), 009 (65 %) |
| Seltenheitsstufen | 6 | 001/s03, 003/s03 |
| Spalten im Kartenraster | 3 bis 4 | 004, 007, 009 |
| Titeltext Kontrast (gemessen, Vorlage) | weiss auf Band 2.9:1 (zu schwach) | 00_eigene-vorlagen |

## Was fuer SCRAP TITAN am staerksten ist (Eignung)
Tagesgeschenk/Geschenk-Timer **008 (9/10)**, Shop + Upgrades **009 (9/10)**, Icon-Stil **012 (9/10)**, Handel/Inventar **005 (8/10)**, Index mit Bonus **004 (8/10)**, Beute-Enthuellung **003/007 (8/10)**.

## Luecken (ehrlich)
- **Stilfamilien nicht abgedeckt:** Steampunk/Industrie, Pixel, Low-Poly, Fantasy, Horror, Neon-Cyber (nur 006 als Dunkel-Neon), Tycoon, Ladebildschirm-Vielfalt, Kampf-HUD ausser 003. Der Listenanker bot fast nur "Stud"-Varianten (Noppen). Dafuer muesste ich andere Kategorien/Suchen der Seite oeffnen.
- **Ziel waren ca. 25 Produkte; gesichert 16.**
- Pipetten-Farbwerte (Phase B Punkt 3) fehlen noch, WCAG-Kontraste nur 1x gemessen.
