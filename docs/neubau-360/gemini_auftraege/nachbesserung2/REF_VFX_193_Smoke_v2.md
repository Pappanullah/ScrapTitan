# Nachbesserung 2 zu REF_VFX_193_Smoke.png
Prioritaet 5 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_VFX_193_Smoke_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Acht Kacheln mit Rauch und Staub: graue Wolke, Sandring, Gras, Sandwirbel, Ziegelstaub, lila Rauch, gruener Nebel, Konfetti.
- Dunkles Blau (2C3B5D, 55698A) als Grundton mit hellem Rauchgrau (C6D3DB) als Akzent.
- Dicke Umrisse, Spielzeug-Look, Licht von links oben.

## Der genaue Fehler
Im Bild steht Text (acht Kachelnamen und "Low Effects"), der Auftrag soll keinen verlangen. Ausserdem verdeckt die Plakette "Low Effects" einen Teil der Konfetti-Kachel.

## Gegenmassnahme
Keine Beschriftung und keine Plakette mehr: genau acht gleich grosse Kacheln fuellen das ganze Raster, jede Kachel ist einzeln begrenzt und nichts liegt ueber einer Kachel. Die Vereinfachung fuer Low Effects entfaellt in diesem Bild.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic combined with polished brass and warm copper metal, visible rivets, small gears. Light always comes from the upper left, soft white highlight on the upper-left edges, gentle darker-navy shadow on the lower-right edges. Saturated friendly colors, never dark, never gritty, never photorealistic. Every effect is a painted toy-like picture, not a realistic particle.

IMAGE TO CREATE: a VFX sprite sheet of eight toy-like smoke and dust effects in a 4 by 2 grid (4 columns, 2 rows), exactly 8 cells of identical size that together fill the whole image. Each cell contains exactly one effect, centered, in this order. Row 1, left to right: the first cell a soft pale puff cloud made of 5 round lobes; the second a tan dust ring spreading flat after a landing; the third flying bits of grass and small green leaves above a patch of dirt; the fourth a sand swirl in a spiral of tan grains. Row 2, left to right: the first cell a burst of orange-red brick dust puffs; the second a purple smoke puff; the third a green swamp mist with rounded wisps; the fourth a colorful confetti smoke puff with small multicolor paper pieces. All eight effects have the same size, the same outline weight and the same glossy look.

Palette: deep navy #141B3A and #2C3B5D, soft sky blue #55698A, pale smoke white #C6D3DB, amber orange #F5A623, gold #FFD24A, success green #3FCB6B, magenta #E23FA8.

Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides of every cell. Every effect lies fully inside its cell; nothing overlaps a neighboring cell and no extra box, plaque or badge sits in any corner of the image, so all eight cells stay completely visible.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text, text, labels, captions, numbers, corner box, plaque. Also avoid: realistic particles, smoke photos, scary fire.
```

## Danach pruefen
- Kein Text, keine Zahlen, keine Plakette im Bild.
- Genau acht Kacheln in 4 mal 2, alle vollstaendig sichtbar (auch Konfetti unten rechts).
- Alle Effekte gleich gross und gleich dick umrandet, Farben bunt statt grau.
- Licht kommt bei allen von links oben.
