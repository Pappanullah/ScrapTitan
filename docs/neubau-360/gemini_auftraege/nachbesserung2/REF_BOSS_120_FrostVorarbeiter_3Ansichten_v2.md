# Nachbesserung 2 zu REF_BOSS_120_FrostVorarbeiter_3Ansichten.png
Prioritaet 1 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_BOSS_120_FrostVorarbeiter_3Ansichten_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Weiss-blauer Eis-Roboter mit gelbem Bauhelm und Schneeflocken-Zeichen.
- Schal, Pfeife und Eiswuerfel-Hammer mit Zahnraedern.
- Farben: Creme (#F5F3E9), Eisblau (#9AB5CB), Graublau (#596677).

## Der genaue Fehler
Im Bild steht Text: ein Titel (mit abweichendem Namen "Ice Cream Foreman") und Ansichtsnamen. Der Auftrag soll keinen Text verlangen.

## Gegenmassnahme
Titel und Beschriftungen fallen weg, im Prompt steht kein Name des Bosses mehr. Teileliste und Ansichten sind fest, der Hammer ist in allen Ansichten in derselben Hand.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded-square shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic surfaces combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors: amber orange (#F5A623), gold (#FFD24A), cyan (#27D3E6), magenta (#E23FA8), danger red (#E5483B), success green (#3FCB6B), on deep navy (#141B3A) and violet (#2A1F5C). Never dark, never gray, never gritty. Giant enemies are huge scrap-metal colossi that look imposing but goofy and friendly, never scary, no blood, no gore.

IMAGE TO CREATE: A boss character turnaround sheet with exactly three equal grid cells side by side. The boss is a giant foreman robot shaped like a big ice-cream scoop, in pale blue and white (#9AB5CB, #F5F3E9).

FIXED PARTS LIST (identical in every view): exactly 1 round scoop-shaped body, exactly 2 legs, exactly 2 arms with big mitten hands, exactly 2 big round friendly eyes, exactly 1 yellow (#FFD24A) hard hat with a painted snowflake emblem, exactly 1 frosty scarf, exactly 1 brass whistle on a chain, exactly 1 giant ice-cube hammer with gear details held in the right hand (the hammer is on the same side in every view), cyan weak-point cores with gear-toothed rims on chest, joints and back.

VIEWS: The left cell shows the front view. The middle cell shows the side view in profile facing left. The right cell shows the back view. All views show the exact same body, only rotated. Same scale, same colors, full body inside each cell.

SCALE: A small blocky hero silhouette in an amber vest (#F5A623) stands next to the front view only, without face details.

COLORS: pale blue (#9AB5CB), cream white (#F5F3E9), slate blue (#596677), hard hat yellow (#FFD24A), cyan glow (#27D3E6), navy outline (#141B3A).

DELIVERY: Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides, soft shadow ellipse under each figure. The boss looks huge but goofy and friendly.

COUNTERMEASURE: There is no title, no name and no captions anywhere. Only the painted snowflake emblem on the hard hat is allowed as a picture.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text, text, labels, captions, numbers, title, name. Also avoid: menacing glare, weapons aimed at people, realism.
```

## Danach pruefen
- Kein Text, kein Titel, kein Name.
- Drei gleiche Ansichten mit Hammer in derselben Hand, Bauhelm, Schal, Pfeife.
- Raster mit grauen Zellen, Rand 5 Prozent, Mini-Spieler nur vorn.
- Farben: Eisblau, Creme, Helmgelb, Cyan-Kerne.
