# Pruefung Paket 14 (Leisten und Anzeigen), Version 1, 25.12.2026
Bild: 14_leisten_1_v1.png (2048x2048). Beweisstufe B (angesehen, Pixel gemessen). Noch NICHT freigegeben.
Hinweis: Die Datei lag schon im Ordner, bevor Du "Paket 14 ist da" gesagt hast.

## Gemessen und gesehen
- Hintergrund reines Magenta (254,1,255..253), kein Schatten, nichts abgeschnitten, kein Text, keine Zahlen. Alle Textzonen leer. OK.
- Alle sechs Elemente wie bestellt vorhanden, alle 886 px breit (Spalte links 89 bis 975, rechts 1073 bis 1959):
  1. Geld-Anzeige (886x316): dunkle Pille, goldene runde Muenze links ueberlappt den Rand, leere Textzone, gruenes Quadrat rechts (Platz fuer das Plus). 
  2. Drei Leisten (je 886x156): leer, halb gefuellt mit Orange (ca. 45 Prozent), voll Gruen mit Glasstreifen. 
  3. Segmentleiste (886x244): 10 Segmente, 6 in Cyan mit Glanzpunkt, 4 dunkel. Genau wie bestellt.
  4. Beutel-Leiste (886x304): quadratischer leerer Symbol-Schacht links, Orange-Fuellung mit Glasstreifen, 10 Teilstriche UNTER der Leiste. 
  5. Timer (886x349): runder dunkler Schacht links mit Stahlring (Uhr-Platz), leere Textzone. 
  6. Titan-Namensleiste (886x326): breite dunkle Pille, leere Namenszone oben, duenne Orange-Level-Leiste unten.
- Konturen Navy, Dicke ca. 6 Prozent der Leistenhoehe. Aufbau einheitlich: dunkle Pille, hellerer Rand, vertiefte Schiene.

## Maengel
1. Teilstriche der Beutel-Leiste schweben als zehn lose Striche ausserhalb der Leiste auf dem Magenta, nicht an der Leiste befestigt.
2. Leisten sind zu duenn fuer Text: die vertiefte Schiene misst ca. 70 px bei 156 px Leistenhoehe. In der HUD-Groesse (24 px Leiste) bleiben ca. 10 px, zu klein fuer eine Zahl "57/100" in der Leiste (Mindestschrift 14 px). Zahl muss neben oder ueber der Leiste stehen, oder die Leiste hoeher (36 px).
3. Titan-Namensleiste: Level-Leiste unten nur ca. 25 px von 326 px (8 Prozent): bei 44 px Leistenhoehe ca. 3 px, unsichtbar.
4. Muenze der Geld-Anzeige ist eine glatte Scheibe ohne Zahnrad-Relief (Stil-Lock-Muenze hatte es). Muss in Figma die Lock-Muenze werden. Sie ueberlappt den Rand: separate Ebene.
5. Fuellung links hat runde Enden, rechts bei der halb gefuellten Orange-Leiste eine kantige Kappe: uneinheitlich.
6. Alle Pillen sind sehr dunkel (#1B2650 bis #2A3868) und liegen im Spiel auf dem dunklen HUD (#161C3E): wenig Abstand zum Hintergrund. Heller Rand und Navy-Kontur retten es nur teilweise.

## Urteil
Vollstaendig und einheitlich, passt zum Fenster-Paket (gleiche Pillen-Sprache). Gute Vorlage fuer Geld-Anzeige, Fortschrittsleisten und Titan-Leiste. Nachbau nativ in Roblox (Frame, UICorner, UIStroke, UIGradient): Leisten hoeher, Zahl neben der Leiste, Level-Leiste dicker (10 bis 12 Prozent), Teilstriche in die Leiste, Lock-Muenze. Empfehlung: freigeben als Vorlage.

Freigabe: Paket 14 vom Nutzer am 25.12.2026 freigegeben (als Vorlage). Nachbau: Leisten hoeher, Zahl neben der Leiste, Level-Leiste 10 bis 12 Prozent, Teilstriche in der Leiste, Lock-Muenze, einheitliche runde Fuellkappen.
