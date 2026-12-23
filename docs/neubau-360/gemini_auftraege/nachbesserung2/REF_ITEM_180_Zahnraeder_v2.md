# Nachbesserung 2 zu REF_ITEM_180_Zahnraeder.png
Prioritaet 3 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_ITEM_180_Zahnraeder_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Acht Zahnrad-Symbole in klarer Reihenfolge: Kupfer rund, Messing rund, Eisen eckig, Doppelzahnrad, Stern, Gold mit Krone, Cyan-Schaltkreis, Regenbogen.
- Die Rahmenformen nach Seltenheit (rund, Noppen, Zahnrand, Krone).
- Die Farbwelt aus dunklem Marineblau, Kupfer und Stahlgrau mit glaenzender Spielzeug-Optik.

## Der genaue Fehler
Im Bild stehen acht Namen als Text. Der Auftrag soll keinen Text verlangen.

## Gegenmassnahme
Alle Namen sind aus dem Prompt entfernt, unter jedem Symbol bleibt eine leere Platte. Zusaetzlich steht jetzt am Ende ein ausdrueckliches Textverbot und die Negativliste enthaelt text, labels, captions, numbers.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors: amber orange #F5A623, gold #FFD24A, cyan #27D3E6, magenta #E23FA8, danger red #E5483B, success green #3FCB6B, deep navy #141B3A, violet #2A1F5C. Never dark, never gray, never gritty. Rarity is shown by frame shape, not by color alone: Common has a plain round frame, Rare a frame with small corner studs, Epic a frame with a gear-toothed edge, Legendary a frame with a crown-shaped top and sparkle. Every icon is a painted picture in the same toy style; no emoji, no glyph symbols. Everything is original.

IMAGE TO CREATE: An item sheet with exactly 8 painted game icons of gears, in a grid of 4 columns by 2 rows, all 8 icons exactly the same size. Top row, left to right: a small round copper gear, a medium round brass gear, a large angular iron gear with square teeth, a double gear made of two meshed gears. Bottom row, left to right: a star-shaped gear with pointed tips, a golden gear with a small crown on top, a cyan glowing gear with a painted circuit pattern, a rainbow gear with a smooth color gradient. Each gear sits in its own rarity frame: plain round for the copper and brass gears, corner studs for iron and double, gear-toothed edge for star and gold, crown-shaped top with sparkle for cyan and rainbow. Under each icon draw a small completely EMPTY rounded name plate in plain navy with nothing on it. Palette: #976A35 copper, #D8A94A brass, #657889 iron, #FFD24A gold, #27D3E6 cyan, on deep navy #252556.

Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides. The eight icons fill the sheet evenly, no big empty areas between the cells. Same outline weight and same upper-left light on all eight icons. Fix against the previous attempt: the name plates must stay blank; do not write any name, word or letter anywhere.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, text, letters, numbers, labels, captions, names, watermark, signature, blurry or distorted shapes, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, real brand logos, copyrighted characters, existing game UI copies, cropped edges, elements cut off.
```

## Danach pruefen
- Nirgends Buchstaben oder Ziffern, auch nicht auf den Platten.
- Genau 8 Zahnraeder in 4 mal 2 Zellen, alle gleich gross, in der genannten Reihenfolge.
- Rahmenform passt zur Seltenheit (rund, Noppen, Zahnrand, Krone).
- Farben bunt und glaenzend, Hintergrund der Zellen hellgrau.
