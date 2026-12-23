# Nachbesserung 2 zu REF_CHAR_014_Figur_Neutral_3Ansichten.png
Prioritaet 1 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_CHAR_014_Figur_Neutral_3Ansichten_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Figur in drei Ansichten (vorn, Seite, hinten) mit Brille, Weste und Rucksack mit zwei Tanks.
- Fuenf Farbpunkte als Palette am Rand.
- Farben: Hautton F6C495, Navy 394962, heller blaugrauer Hintergrund.

## Der genaue Fehler
Im Bild steht Text: die Beschriftungen Front, Side, Back unter den drei Ansichten. Der Auftrag soll keinen Text verlangen.

## Gegenmassnahme
Die Beschriftungen sind komplett gestrichen. Statt der Schriftzeilen steht im Prompt ein Raster aus drei klar getrennten Zellen, und eine Schlusszeile verbietet jeden Text. Die Teileliste (Beine, Arme, Tanks) und die Ansichten sind fest vorgegeben.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

Create ONE finished image. Follow this style guide exactly.

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded-square shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic surfaces combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors: amber orange (#F5A623), gold (#FFD24A), cyan (#27D3E6), magenta (#E23FA8), danger red (#E5483B), success green (#3FCB6B), deep navy (#141B3A), violet (#2A1F5C). Never dark, never gray, never gritty. Characters are small friendly robots and chunky blocky humans with big heads, simple faces, no realistic proportions. Absolutely no emoji, no glyph symbols, no text characters used as icons; every symbol is a painted picture in the same toy style. Everything is original.

IMAGE TO CREATE: A character turnaround sheet of ONE chunky, blocky toy-like hero with a big head. The hero has exactly 1 head, 2 round eyes, 1 small smile, 2 arms, 2 legs. Tan skin (#F6C495), short brown hair, protective brass goggles pushed up on the forehead. Amber orange (#F5A623) vest with a gold zipper, light blue shirt, dark navy (#394962) trousers with copper knee pads, brown boots with brass buckles. On the back: exactly 1 brass backpack carrying exactly 2 copper tanks and exactly 1 green fill-level gauge. On the belt: exactly 1 small cyan (#27D3E6) cutter tool. Standing neutral pose, arms relaxed at the sides.

Views, three separate cells, each view its own sentence:
- Cell 1 (left): front view, full body, face and zipper visible.
- Cell 2 (middle): side view facing right, full body, backpack and both tanks visible in profile.
- Cell 3 (right): back view, full body, backpack with both tanks and the gauge facing the viewer.
All views show the exact same body, same outfit, same proportions, same height, only rotated.

Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides. The three figures stand on the same invisible floor line at equal height and scale, nothing cropped, nothing touching a cell border. Below the three cells, in the lower right corner, five small plain round color dots in a row (amber, gold, cyan, navy, copper) as a palette, completely without writing.

Counter-measure: the three cells have NO captions underneath, no strip of writing, nothing under the figures except empty floor and a soft shadow ellipse.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: text, labels, captions, numbers, letters, digits, title banner, emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted shapes, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, parts cut off, different outfit in different views, extra or missing limbs. Also avoid: realistic anatomy, weapons that look like guns.
```

## Danach pruefen
- Nirgends im Bild Buchstaben oder Ziffern (auch nicht auf Tanks oder Anzeige).
- Drei Ansichten gleich: gleiche Weste, zwei Tanks, ein Messgeraet, ein Cyan-Werkzeug am Guertel.
- Alle drei Figuren komplett im Bild, gleiche Hoehe, mit Rand.
- Farben bunt: Amberweste, Cyan, Kupfer; kein Grau ausser dem Zellhintergrund.
