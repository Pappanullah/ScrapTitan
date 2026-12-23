# Nachbesserung 2 zu REF_VFX_199_Weather.png
Prioritaet 5 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_VFX_199_Weather_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Acht Felder mit Wetter-Teilchen: Tropfen, Flocken, Sand, Blaetter, Saeure, Lavafunken, Nebel, Wind.
- Je Feld eine kleine Reihe mit mehreren Varianten.
- Dunkelblauer Grund (2A375C, 576D92) mit hellem Weiss-Blau (D9E7EC).

## Der genaue Fehler
Im Bild steht Text (acht Kachelnamen und "Low Effects"), der Auftrag soll keinen verlangen. Im Feld Wind fehlt die vierte Variante, weil die Plakette sie verdeckt. Die Sandkoerner sehen wie graue Steine aus.

## Gegenmassnahme
Keine Beschriftung und keine Plakette. Jedes Feld zeigt genau 4 Varianten in einem 2 mal 2 Mini-Raster, alle sichtbar. Sandkoerner werden ausdruecklich als winzige, warm gelbe Koernchen mit Glanzpunkt beschrieben, nicht als Steine.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic combined with polished brass and warm copper metal, visible rivets, small gears. Light always comes from the upper left, soft white highlight on the upper-left edges, gentle darker-navy shadow on the lower-right edges. Saturated friendly colors, never dark, never gritty, never photorealistic. Every effect is a painted toy-like picture, not a realistic particle.

IMAGE TO CREATE: a sheet of eight weather particle sprites in a 4 by 2 grid (4 columns, 2 rows), exactly 8 cells of identical size that together fill the whole image. Each cell contains exactly 4 variants of one particle, arranged as a small 2 by 2 mini grid with equal spacing, all 4 variants fully visible and none hidden or overlapped. Row 1, left to right: raindrops (4 drop shapes of different sizes, sky blue); snowflakes (4 round, soft, simple flake shapes in white and light blue); sand grains (4 variants, each variant a small cluster of 3 to 5 tiny warm-yellow rounded grains with a white glint dot, clearly tiny sand and not stones, no gray, no angular rocks); leaves (4 green and amber leaf shapes). Row 2, left to right: acid drops (4 lime-green drops with small bubbles); lava sparks (4 orange and gold spark shapes); fog wisps (4 soft rounded white-blue wisps); wind swirls (4 different swirl shapes, all 4 clearly visible). All eight cells use the same outline weight and the same glossy look.

Palette: deep navy #141B3A and #2A375C, sky blue #27D3E6 and #576D92, soft white #D9E7EC, sand yellow #E8C46A, lime green #A7E37A, amber orange #F5A623, danger red #E5483B.

Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides of every cell. No extra box, plaque or badge sits in any corner of the image, so every mini grid stays complete.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text, text, labels, captions, numbers, corner box, plaque, gray pebbles, stones, rocks. Also avoid: realistic particles, smoke photos, scary fire.
```

## Danach pruefen
- Kein Text, keine Zahlen, keine Plakette im Bild.
- Jede der acht Kacheln zeigt genau 4 Varianten, auch Wind unten rechts.
- Sand sieht aus wie winzige gelbe Koernchen, nicht wie graue Steine.
- Gleiche Umrissstaerke und Groesse in allen Kacheln, Farben bunt.
