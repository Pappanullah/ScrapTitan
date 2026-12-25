# Pruefung Paket 03 (Symbole Shop und Belohnung), Version 1, 25.12.2026
Bild: 03_icons_shop_1_v1.png (2048x2048). Beweisstufe B (angesehen, gemessen, auf 128/64/32 px, Datei pruefung_paket03_groessen.png). Noch NICHT freigegeben.

## Gemessen
- Hintergrund reines Magenta (254,1,255), kein Schatten, nichts abgeschnitten, kein Text. OK.
- Kontur, Navy (Stern, Schild, Pokal): 2,5 bis 3,1 Prozent. In der Naehe des Stil-Locks. OK.
- Kontur, farbig (Beutel gruen, Kiste braun, Geschenk dunkelrot): nur 1,3 bis 1,8 Prozent und NICHT navy. Das ist genau der Fehler aus Paket 01 v1. Die Lehre "immer #0E111E" wurde von Gemini bei drei von sechs Symbolen ignoriert.
- Gesamte Konturfarbe Median (36,29,30), weil braune und dunkelrote Konturen mitzaehlen.
- Glanz: Stern und Pokal mit Glanzpunkt. Beutel, Kiste, Geschenk nur ein weicher Streifen ohne Glanzpunkt.
- 32 px: Beutel, Kiste, Geschenk, Stern, Schild, Pokal alle erkennbar. Die farbigen Konturen wirken schon bei 64 px duenn und weich.

## Maengel
1. Beutel, Kiste, Geschenk: Kontur zu duenn und farbig statt navy (siehe oben).
2. Kiste hat viel Holzmaserung und kleine Nieten: bei 32 px grobe Flaeche, mehr Detail als der Stil-Lock.
3. Schild hat kein Emblem (so bestellt: "plain emblem plate"), wirkt leer.
4. Pokalsockel braun mit dunkelbrauner Kontur, ebenfalls nicht navy.
5. Groessen: Kiste 552x518, Beutel 507x566: leicht verschieden, noch im Rahmen.

## Ursache bei mir
Mein Prompt hat in Regel 1 geschrieben "dunkle Variante der eigenen Farbe bei farbigen Objekten". Das widerspricht der Lehre "immer navy". Gemini hat die Regel aus dem Hauptprompt befolgt. Geaendert: Hauptprompt schreibt jetzt "auf JEDEM Objekt dasselbe Navy #0E111E, nie dunkelgruen, dunkelrot oder braun". Alle 20 Paketdateien neu erzeugt.

## Urteil
Form, Farbe und Glanz gut (Stern, Pokal, Schild sehr nah am Stil-Lock). Beutel, Kiste, Geschenk haben die falsche Kontur; diese ersetze ich beim Nachbau in Figma durch Navy #0E111E in Lock-Dicke. Empfehlung: freigeben als Entwurf, kein zweiter Gemini-Durchlauf.

Freigabe: Paket 03 vom Nutzer am 25.12.2026 freigegeben. Nachbau-Auftraege fuer Figma: Kontur Navy #0E111E in Lock-Dicke bei Beutel, Kiste, Geschenk und Pokalsockel, Glanzpunkt ergaenzen, Kiste vereinfachen.
