# Nachbesserung 2 zu REF_VFX_195_Shock.png
Prioritaet 5 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_VFX_195_Shock_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Acht Bodenringe in Schraegansicht: weiss, gold, cyan, rot gezackt, violett, Staub, klein, Boss-Dreifachring.
- Dunkler blauer Grund (374768, 647897) mit hellem Weissgelb (F9F6E8).
- Dicke Umrisse und Spielzeug-Look.

## Der genaue Fehler
Im Bild steht Text (Kachelnamen, teils zweizeilig, und "Low Effects"), der Auftrag soll keinen verlangen. Die Plakette verdeckt zum Teil die Boss-Kachel, und eine zweizeilige Beschriftung ragt aus ihrer Kachel.

## Gegenmassnahme
Keine Beschriftung und keine Plakette: acht gleich grosse Kacheln, jeder Ring liegt mit Rand komplett in seiner Kachel. Die Boss-Kachel unten rechts bleibt frei.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic combined with polished brass and warm copper metal, visible rivets, small gears. Light always comes from the upper left, soft white highlight on the upper-left edges, gentle darker-navy shadow on the lower-right edges. Saturated friendly colors, never dark, never gritty, never photorealistic. Every effect is a painted toy-like picture, not a realistic particle.

IMAGE TO CREATE: a VFX sprite sheet of eight shock ring effects lying on the ground, all seen from the same low slanted angle, in a 4 by 2 grid (4 columns, 2 rows), exactly 8 cells of identical size that together fill the whole image. Each cell contains exactly one ring effect, centered, with the full ring and its outer glow inside the cell. Row 1, left to right: a white ring; a golden double ring (2 rings); a cyan ripple with 3 thin waves; a red-orange warning ring with a zigzag edge. Row 2, left to right: a violet ring with 6 small sparks; a wide tan dust ring; a small tap ring (clearly the smallest ring of the sheet); a boss landing triple ring (3 concentric rings, the biggest ring of the sheet but still fully inside its cell). All eight effects share the same outline weight and glossy look.

Palette: deep navy #141B3A and #374768, cream white #F9F6E8, gold #FFD24A, cyan #27D3E6, danger red #E5483B, amber orange #F5A623, violet #2A1F5C with magenta #E23FA8 sparks.

Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides of every cell. Nothing overlaps a neighboring cell and no extra box, plaque or badge sits in any corner of the image, so the boss ring cell in the lower right stays completely visible.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text, text, labels, captions, numbers, corner box, plaque. Also avoid: realistic particles, smoke photos, scary fire.
```

## Danach pruefen
- Kein Text, keine Zahlen, keine Plakette im Bild.
- Acht Ringe in 4 mal 2, jeder komplett innerhalb seiner Kachel, Boss-Dreifachring ganz sichtbar.
- Alle Ringe aus demselben Blickwinkel, gleiche Umrissstaerke.
- Farben bunt: weiss, gold, cyan, rot, violett, sandfarben, Boss-Ring gut erkennbar.
