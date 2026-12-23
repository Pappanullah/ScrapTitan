# Nachbesserung 2 zu REF_VFX_203_Ice.png
Prioritaet 5 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_VFX_203_Ice_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Acht Eis-Effekte: Kristalle, Frostring, Eiswuerfel, Rutschspur, Eiszapfen, Kaltwolke, Risse.
- Eisblau (B6E8F4) auf dunklem Blau (222D52, 53678B).
- Dicke Umrisse bei den meisten Kacheln.

## Der genaue Fehler
Im Bild steht Text (acht Kachelnamen und "Low Effects"), der Auftrag soll keinen verlangen. Die Kachel "Ice Crack" war anders gestaltet (hellblau, ohne Umriss) und von der Plakette verdeckt.

## Gegenmassnahme
Keine Beschriftung und keine Plakette. Die Riss-Kachel wird wie alle anderen beschrieben: dicker dunkelblauer Umriss, glaenzend, gesaettigtes Eisblau, Rissmuster auf einer kleinen Eisplatte.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic combined with polished brass and warm copper metal, visible rivets, small gears. Light always comes from the upper left, soft white highlight on the upper-left edges, gentle darker-navy shadow on the lower-right edges. Saturated friendly colors, never dark, never gritty, never photorealistic. Every effect is a painted toy-like picture, not a realistic particle.

IMAGE TO CREATE: a VFX sprite sheet of eight ice effects in a 4 by 2 grid (4 columns, 2 rows), exactly 8 cells of identical size that together fill the whole image. Each cell contains exactly one effect, centered. All eight are drawn in the exact same style: thick dark navy outline, glossy saturated ice-blue fill, white highlight on the upper left. Row 1, left to right: 3 ice crystals of different heights (no snowflakes); a frost ring on the ground; an ice block cube with rounded corners; a slide trail on the ground. Row 2, left to right: a glowing frozen orb; 4 icicles hanging in a row; a cold puff cloud in pale blue; a crack pattern on a small square ice plate, drawn with the same thick navy outline, glossy fill and highlights as every other cell (not pale, not outline-free).

Palette: deep navy #141B3A and #222D52, ice blue #53C6F0, pale ice #B6E8F4, cyan #27D3E6, white highlights #FFFFFF, violet accent #8A4FE0.

Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides of every cell. Every effect lies fully inside its cell; nothing overlaps a neighboring cell and no extra box, plaque or badge sits in any corner of the image, so the crack cell in the lower right stays completely visible.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text, text, labels, captions, numbers, corner box, plaque, snowflakes, outline-free cell, different style in one cell. Also avoid: realistic particles, smoke photos, scary fire.
```

## Danach pruefen
- Kein Text, keine Zahlen, keine Plakette im Bild.
- Die Riss-Kachel hat denselben dicken Umriss und Glanz wie die anderen sieben.
- Acht Kacheln in 4 mal 2, alle vollstaendig sichtbar.
- Eis ist kraeftig blau und cyan, nicht blass oder grau.
