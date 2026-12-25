# Pruefung Paket 11 (Knoepfe Teil 1), Version 1, 25.12.2026
Bild: 11_knoepfe_1_v1.png (2048x2048). Beweisstufe B (angesehen, Pixel gemessen). Noch NICHT freigegeben.
Hinweis: Die Datei lag schon im Ordner, bevor Du "Paket 11 ist da" gesagt hast.

## Gemessen
- Hintergrund reines Magenta (254,1,255), kein Schatten, kein Text, nichts abgeschnitten, Beschriftungsflaechen leer. OK.
- Neun Knoepfe im Raster 3x3, alle exakt gleich gross: 573 x 317 px (Verhaeltnis 1,81), gleiche Abstaende. Genau so waren Spalten (normal, gedrueckt, gesperrt) und Zeilen (Gruen, Orange, Cyan) bestellt.
- Kontur: Navy, 14 bis 15 px bei 317 px Hoehe, Oberkante, Unterkante und Seiten gleich dick (4,7 Prozent der Hoehe, ca. 2,6 Prozent der Breite). Passt zum Stil-Lock.
- Normal: heller Verlauf oben, dunklerer, dickerer Boden, diagonaler Glasstreifen, zwei Glanzpunkte oben links. Gruen oben #85E192, unten #50CA61; Orange #FFD87B bis #FFBD49; Cyan #86E4FB bis #4ED2FE.
- Gedrueckt: vertiefte dunkle Schale (Gruen #21742A, Orange #A85101, Cyan #0E5992), kein Glanz, kuerzerer Boden.
- Gesperrt: entsaettigtes Blaugrau (#5C6B81 bis #8FA0B5), kein Glanz, gedaempfte Kontur. In allen drei Zeilen gleich.

## Maengel
1. Gedrueckt-Orange ist ein dumpfes Braun (#A85101): wirkt schmutzig, nicht wie ein orangener Knopf im gedrueckten Zustand. Gedrueckt-Gruen auch sehr dunkel. Sollte nur etwa 15 Prozent dunkler sein.
2. Verhaeltnis 1,81 ist kompakt. Unsere Kaufknoepfe sind breiter (Handy 124x44, "Kaufen"-Zeile ca. 6 zu 1). Fuer Roblox wird die Mitte horizontal gedehnt; die Rundung links und rechts bleibt. Der diagonale Glasstreifen liegt genau in der Mitte und wuerde beim Dehnen verzerren: im Nachbau nicht als Bild, sondern als UIGradient.
3. Weisse Schrift auf hellem Gruen (#85E192 oben) hat nur ca. 1,9 zu 1 Kontrast. Nur mit dunkler Schriftkontur (UIStroke Navy) oder dunklerer Flaeche lesbar. Gesperrt (#5C6B81) dagegen ca. 5 zu 1.
4. Normal-Knoepfe haben keine Innenschale, gedrueckt und gesperrt schon: die Beschriftungsflaeche springt zwischen den Zustaenden.
5. Gesperrt ist in allen drei Zeilen identisch: man sieht nicht, welche Farbe der Knopf haette. Das ist nach Prompt so, fuer unseren Zweck ok.

## Urteil
Sauberste Lieferung der Rahmen-Pakete: gleiche Groesse, gleiche Kontur, klare Zustaende. Nachbau: nativ in Roblox (Frame, UICorner, UIStroke Navy, UIGradient hell zu dunkel, Boden als zweiter Frame, Glanz als UIGradient), nicht als Bild. Gedrueckt etwas heller, Schrift mit Navy-Kontur. Empfehlung: freigeben als Vorlage.

Freigabe: Paket 11 vom Nutzer am 25.12.2026 freigegeben (als Vorlage). Nachbau-Auftraege: nativ in Roblox bauen (Frame, UICorner, UIStroke Navy, UIGradient, Boden als zweiter Frame), Gedrueckt nur ca. 15 Prozent dunkler, Schrift mit Navy-Kontur, Beschriftungsflaeche in allen Zustaenden gleich.
