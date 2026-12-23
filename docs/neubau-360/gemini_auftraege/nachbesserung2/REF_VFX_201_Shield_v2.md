# Nachbesserung 2 zu REF_VFX_201_Shield.png
Prioritaet 5 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_VFX_201_Shield_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Acht Schild-Effekte: Cyan-Blase mit Roboter, Gold-Kuppel, Hex-Raster, Riss, Puls, Schild-Bild, Zahnrad, Regenbogen.
- Dunkelblauer Grund (334566, 5D7293) mit fast weissen Lichtern (FBFCFD).
- Dicke Umrisse, freundliche Formen.

## Der genaue Fehler
Im Bild steht Text (acht Kachelnamen und "Low Effects"), der Auftrag soll keinen verlangen. Die Beschriftung "Rainbow Shield" sass mitten in der Kachel, und die Plakette ragte hinein.

## Gegenmassnahme
Keine Beschriftung und keine Plakette: acht gleich grosse Kacheln, jeder Schild liegt mittig und mit Rand in seiner Kachel. Der kleine Roboter wird mit festen Teilen beschrieben.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic combined with polished brass and warm copper metal, visible rivets, small gears. Light always comes from the upper left, soft white highlight on the upper-left edges, gentle darker-navy shadow on the lower-right edges. Saturated friendly colors, never dark, never gritty, never photorealistic. Every effect is a painted toy-like picture, not a realistic particle.

IMAGE TO CREATE: a VFX sprite sheet of eight shield effects in a 4 by 2 grid (4 columns, 2 rows), exactly 8 cells of identical size that together fill the whole image. Each cell contains exactly one effect, centered. Where a small hero appears, it is always the same tiny toy robot: exactly 1 round head, 2 round eyes, 2 arms, 2 legs, orange body, same size in every cell. Row 1, left to right: a cyan bubble around the small robot; a golden dome over the small robot; a hex-pattern flash (honeycomb cells lighting up) on a round shield surface; a cartoon shield with 3 crack lines. Row 2, left to right: a shield pulse made of 3 expanding rings; a small painted shield picture popping up with 4 sparks; a gear-shaped shield with 8 teeth; a rainbow shield made of 5 colored arcs. All eight effects have the same size, the same outline weight and the same glossy look, and every shield sits in the middle of its cell.

Palette: deep navy #141B3A and #334566, cyan #27D3E6, gold #FFD24A, amber orange #F5A623, magenta #E23FA8, near white #FBFCFD.

Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides of every cell. Every effect lies fully inside its cell; nothing overlaps a neighboring cell and no extra box, plaque or badge sits in any corner of the image.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text, text, labels, captions, numbers, corner box, plaque. Also avoid: realistic particles, smoke photos, scary fire.
```

## Danach pruefen
- Kein Text, keine Zahlen, keine Plakette im Bild.
- Acht Kacheln in 4 mal 2, jeder Schild mittig mit Rand.
- Der kleine Roboter ist in beiden Kacheln gleich (2 Arme, 2 Beine, 2 Augen).
- Gleiche Umrissstaerke in allen Kacheln, Farben bunt.
