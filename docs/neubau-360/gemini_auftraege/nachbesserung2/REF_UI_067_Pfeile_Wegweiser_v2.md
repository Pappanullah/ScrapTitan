# Nachbesserung 2 zu REF_UI_067_Pfeile_Wegweiser.png
Prioritaet 2 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_UI_067_Pfeile_Wegweiser_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Neun Wegweiser-Elemente: Pfeilkette, Zielscheibe, gruene und blaue Platte, Gefahrenring, Benutzen-Ring, Punktspur, Zeigehand, Kompass.
- Weiche Leuchtkanten und gemalte Spielzeugformen.
- Farben Hellweiss EFF4F8, Goldgelb FBD779, Eisblau A8E8F5.

## Der genaue Fehler
Unter allen neun Elementen stehen Beschriftungen. Der Auftrag soll aber keinen Text im Bild haben.

## Gegenmassnahme
Im Prompt steht ausdruecklich, dass es keine Beschriftung gibt, auch nicht unter den Elementen. Jedes Element steht allein in einer Zelle. Die Zeigehand ist ein orangefarbener Arbeitshandschuh, damit sie nicht wie ein weisser Zeichentrick-Handschuh aussieht. Der Kompass hat keine Buchstaben.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded-square shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic surfaces combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors: amber orange (#F5A623), gold (#FFD24A), cyan (#27D3E6), danger red (#E5483B), success green (#3FCB6B). Never dark, never gray, never gritty. Every icon is a painted picture in the same toy style; no glyph symbols, no emoji, no text characters used as icons.

IMAGE TO CREATE: a sheet of nine painted guidance markers, one marker per cell, in a 3 by 3 grid. Nothing is written under or next to any marker. The nine markers are: (1) a chain of three big golden floor arrows pointing right with a soft glow; (2) a bouncing yellow 3D arrow above a round red and white bullseye target; (3) a round green sell pad with a soft green column of light rising from it; (4) a round blue workshop pad with a soft blue column of light rising from it; (5) a red-orange danger ring lying flat on the ground with a faint glow; (6) a pulsing white interaction ring with two fainter rings around it; (7) a curved trail of round golden dots on the ground; (8) a pointing hand icon: a chunky orange leather work glove with a stitched cuff and three brass rivets on the back, exactly 4 fingers and 1 thumb, the index finger pointing; (9) a small brass compass with a glass top and a plain needle, with plain tick marks and no letters. All markers are painted 3D toy shapes.

Palette: pale white #EFF4F8, light gold #FBD779, ice blue #A8E8F5, success green #3FCB6B, danger red #E5483B.

Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides. Each marker sits fully inside its cell with a margin around it and has the cell to itself.

Countermeasure: no captions at all; each cell contains only the picture.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text, arrow text characters, captions under the markers, compass letters, white cartoon glove, text, labels, captions, numbers.
```

## Danach pruefen
- Kein Text, keine Beschriftung unter den Elementen, keine Buchstaben am Kompass.
- Genau neun Elemente in 3 mal 3 Zellen.
- Die Hand ist ein orangefarbener Arbeitshandschuh, nicht weiss.
- Alles liegt ganz in den Zellen, Farben hell.
