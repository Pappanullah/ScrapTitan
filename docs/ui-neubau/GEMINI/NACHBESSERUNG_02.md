# NACHBESSERUNG 02 (Runde 07 bis 10)

Stilsatz fuer jeden Prompt: "Bright, colorful, toy-like cartoon game UI asset, thick dark navy outlines, glossy highlights, copper rivets, orange / cyan / green accents, flat clean shapes, front view, centered, solid pure magenta background #FF00FF, no text, no letters, no numbers, no watermark."

## A. Effekt-Sprites als saubere Einzelbilder (24 Sheets unbrauchbar, M-0427)
Problem: Die Sheets haben kein gleichmaessiges Raster (unterste Zeile fast leer, Bilder verschieden gross), enthalten rosa Reste in Mitten (Funken, Sterne, Muenzregen) und beim Zuschneiden verschiebt sich das Raster.
Neu erzeugen: je Effekt EIN Bild mit EXAKT 4 Spalten mal 4 Zeilen, jede Zelle gleich gross, Effekt immer in der Zellenmitte, 16 Phasen von klein ueber gross bis ausgeblendet. Dunkelblauer Hintergrund #101828 statt Magenta (Magenta verschmilzt mit rosa Teilen). Liste: Funken, Sterne, Konfetti, Glanzstrahlen, Rauch, Dampf, Treffer-Burst, Muenzregen, Blitz, Kreis-Welle, Pfeil-Puls, Herz-Splitter. Nur 4x4 (die 6x6-Fassung weglassen). 
Prompt: "A 4 by 4 grid sprite sheet, 16 equal square cells with thin invisible gridlines, each cell shows one animation phase of a cartoon <EFFEKT> effect, centered in the cell, growing from tiny to large then fading out, bright toy-like colors, thick soft outline, solid dark navy background #101828, no text, no numbers. Square 1024 by 1024."

## B. Bilder mit Text im Bild (14 Stueck, M-0428)
Fenster-Schilder (Shop, Gear, Index, Rebirth, Quests, Upgrades, Dock, Karte, Einstellungen, Handel), Rang-Banderolen (4), Neu-Sticker. Das Spiel nutzt mehrere Sprachen, deshalb darf KEIN Text im Bild stehen.
Neu erzeugen als leere Plaketten: gleiche Form und Farbe, Textfeld leer.
- Fenster-Schild: "Empty hanging sign plate, cyan glossy panel in an orange riveted metal frame, two small hooks on top, blank empty center, <Stilsatz>. 512 by 160."
- Rang-Banderole: "Empty ribbon banner, orange glossy plate with cyan corner brackets, blank empty center, <Stilsatz>. 384 by 96." (vier Farben: orange, cyan, gruen, violett)
- Neu-Sticker: "Round red glossy badge in a gold riveted ring, a small white star in the center instead of text, <Stilsatz>. 256 by 256."

## C. Fehlendes Bild Nr. 86 (M-0425)
UI_Leiste_WaehrungSplitter_01_320x72: "Horizontal currency pill bar, round violet socket on the left with a dark center for an icon, long dark navy inner field, small copper rivet on the right end, violet metal rim, same style as the cyan and gold currency bars. <Stilsatz>. 320 by 72."

## D. Balken (Fortsetzung von NACHBESSERUNG_01 E)
Unveraendert: leerer Balken dunkelblau mit hellem Rand, sechs kraeftige Fuellungen, je 512 mal 64.
