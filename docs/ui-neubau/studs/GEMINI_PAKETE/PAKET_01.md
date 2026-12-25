# PAKET 01: Palette und Materialproben (Blech, Kupfer, Messing, Nieten)

**Ziel:** Materialgrundlage und Farbtreue testen: Wie genau trifft Gemini unsere Hex-Farben? Daraus entstehen Fuellungen, Muster und Nietenkoepfe.
**Erwartete Bilder:** 3
**Dateinamen (genau so speichern):** `studs_material_proben_a.png`, `studs_material_nieten_a.png`, `studs_palette_chips_a.png`
**Referenzbilder zum Hochladen:** keine (nur mein Text)

## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne im Browser gemini.google.com (Du bist dort schon eingeloggt). Klicke links oben auf "Neuer Chat".
2. Hier laedst Du nichts hoch, sondern fuegst nur den Text ein.
3. Kopiere den Text aus dem Block "PROMPT" (alles zwischen den drei Backticks) und fuege ihn in das Textfeld ein. Druecke Enter.
4. Wenn das Bild fertig ist: Mit der Maus auf das Bild gehen, oben rechts auf den Pfeil nach unten (Herunterladen) klicken. Speichere die Datei in den Ordner `C:\Dev\Roblox\ScrapTitan\docs\ui-neubau\studs\eingang\` und gib ihr genau den Dateinamen aus der Liste oben. Bei mehreren Bildern im selben Chat den naechsten Prompt einfuegen und das Gleiche wiederholen.
5. Schreib mir "Paket 01 ist da". Wenn Gemini ein Bild ablehnt oder Text ins Bild schreibt, kopiere den Satz unter "Wenn es misslingt" und schicke ihn in denselben Chat.

## Bild 1: `studs_material_proben_a.png` (3x3 Materialfelder, Seitenverhaeltnis 1:1)

PROMPT:
```
Create ONE image, square 1:1. It contains a clean 3 by 3 grid of 9 equally sized square material swatches, with 24 px of pure magenta #FF00FF gap between and around the swatches. Each swatch is a stylized painted material tile with a thick dark outline and chamfered corners. The 9 swatches, left to right, top to bottom: (1) painted steel plate #8A96AE with tiny scratches, (2) copper plate #D9833A with soft wear, (3) brass plate #E3B04B with soft wear, (4) dark blue-steel diamond tread plate: base #1B2038 with raised diamonds #2A3158, (5) perforated steel plate with a regular grid of round holes showing dark #101326 behind, (6) a horizontal row of interlocking small gears in brass on dark steel #1B2038 (gear band tile), (7) worn rusty orange-brown metal #8F4A12 with darker rust spots, (8) steel plate with a seam in the middle and two rows of rivets along the seam, (9) brushed light steel #D5DCEB with fine horizontal brush lines.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 2: `studs_material_nieten_a.png` (4x2 Nieten, Schrauben, Muttern, Seitenverhaeltnis 4:3)

PROMPT:
```
Create ONE image, 4:3 landscape. It contains a clean 4 by 2 grid of 8 single hardware objects, each centered in its own equal cell, on pure magenta #FF00FF, with generous magenta space around each object. Each object is drawn large, front view, lit from the top left. The 8 objects left to right, top to bottom: (1) round steel rivet head, (2) round brass rivet head, (3) hexagon nut in steel, (4) hexagon bolt head in copper, (5) round screw head in steel with a plain cross-shaped slot, (6) flat washer in steel with a round hole, (7) small eight-tooth gear wheel in brass, (8) star-shaped rivet in copper with five points.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 3: `studs_palette_chips_a.png` (12 Farbmuster, Seitenverhaeltnis 4:3)

PROMPT:
```
Create ONE image, 4:3 landscape. A clean 4 by 3 grid of 12 equally sized chamfered color chips, each chip a flat rounded-bevel plate with a thick dark outline and the standard glossy top highlight, with 24 px of pure magenta #FF00FF between and around them. The base colors, left to right, top to bottom, must match these hex values as closely as possible: #43D959 green, #BC68FF violet, #FFD23F gold, #FF483E red, #1EC8FF cyan, #D9833A copper, #E3B04B brass, #8A96AE steel, #4B7BC8 steel blue, #8C97B0 grey-done, #5A5F70 locked grey, #1B2038 dark window blue.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Annahme-Checkliste (ich messe mit Python, Beweisstufe C)
- Hintergrund und Zwischenraeume: Farbe #FF00FF mit Abweichung hoechstens 12 pro Farbkanal; mehr als 98 Prozent der Hintergrundpixel muessen innerhalb davon liegen.
- Rasterfelder gleich gross (hoechstens 3 Prozent Unterschied), Anzahl Felder stimmt (9, 8, 12).
- Mittelfarbe jedes Feldes: Abweichung zur Soll-Farbe hoechstens 28 pro Kanal (Gemini trifft Hex nie exakt, ich korrigiere danach per Farbverschiebung; bei mehr als 28 fehlerhaft = Gemini-Fehler im KATALOG).
- Kein Text, keine Buchstaben, keine Zahlen im Bild (Prueffeld: ich suche Kantenmuster in Schriftgroesse).
- Einheitlicher Lichteinfall oben links (Helligkeit oben-links groesser als unten-rechts in mindestens 80 Prozent der Felder).
- Dunkle Kontur geschlossen um jedes Objekt.

## Wenn es misslingt (Folge-Prompt, in denselben Chat)
> Fix the previous image: <beschreibe den Fehler, z. B. "there is text in the cells" oder "the background is not pure magenta">. Keep everything else identical. Remove all text and letters. The background must be exactly flat #FF00FF everywhere. Keep light from the top left and the thick dark outline #14100C.
Wenn Gemini bei mehreren Versuchen den Hintergrund nicht einfarbig liefert: sage mir das, ich stelle per Python frei (Farbabstand), das klappt auch bei leichtem Verlauf.