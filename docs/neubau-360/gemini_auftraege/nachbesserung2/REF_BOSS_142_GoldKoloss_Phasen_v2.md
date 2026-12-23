# Nachbesserung 2 zu REF_BOSS_142_GoldKoloss_Phasen.png
Prioritaet 1 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_BOSS_142_GoldKoloss_Phasen_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Goldener Roboter mit fliegenden Muenzen und Konfetti.
- Drei Phasen nebeneinander, Lebensbalken unter jeder Phase.
- Farben: dunkles Marineblau, Himmelblau, helles Weiss-Blau im Hintergrund.

## Der genaue Fehler
Im Bild steht Text, der Auftrag soll keinen verlangen: ein Titel, die Phasennamen und Prozentzahlen.

## Gegenmassnahme
Titel, Phasen-Schilder und Zahlen sind aus dem Prompt gestrichen; die Schilder bleiben leer, die Lebensbalken zeigen die Phase nur durch ihre Fuellung (voll, zwei Drittel, ein Drittel). Der Koerper ist als feste Teileliste beschrieben, damit er in allen drei Feldern gleich bleibt.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded-square shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic surfaces combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors: amber orange (#F5A623), gold (#FFD24A), cyan (#27D3E6), magenta (#E23FA8), danger red (#E5483B), success green (#3FCB6B), on deep navy (#141B3A) and violet (#2A1F5C); sunny sky blue and fresh green for the world. Never dark, never gray, never gritty. Giant enemies are huge scrap-metal colossi that look imposing but goofy and friendly, never scary, no blood, no gore. Every icon is a painted picture in the same toy style, never a text character. Everything is original.

IMAGE TO CREATE: a three-panel boss phase sheet. The same friendly giant gold treasure colossus appears in all three panels, same camera, same size, front three-quarter view, full body. Fixed parts list: exactly 1 head with exactly 2 ruby-red round eyes (#E5483B) and a crown shaped like an open treasure-chest lid; exactly 2 arms ending in exactly 2 heavy round fists made of stacked gold bars; exactly 2 legs; exactly 2 big gold coins stuck on the shoulders like medals (one per shoulder); exactly 1 chest gem window; exactly 3 glowing cyan weak-point cores (one at the chest gem frame, one on each knee). All views show the exact same body, only the pose and the effects change. Same body and proportions in every panel, only the action changes: panel 1 the colossus raises one fist to punch the ground; panel 2 he rolls a giant coin like a wheel while small coins scatter around him; panel 3 two small treasure chests next to him burst open with colorful paper confetti and the chest gem glows bright. The cyan cores glow a little brighter in each panel. Under each panel one empty navy health bar strip with a green fill: nearly full in panel 1, two thirds full in panel 2, one third full in panel 3, shown only by the length of the fill, with nothing written on or near it. Above each panel an empty amber plate with nothing on it.

Colors: gold #FFD24A, ruby red #E5483B, cyan #27D3E6, deep navy #141B3A, sky blue #5DB7E3.

Deliver as a grid sheet with clearly separated cells (three equal cells side by side), each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides, nothing cropped. Damage is cartoon only: small dents and a few dust puffs, the boss always stays friendly and goofy.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, fire destruction, scary eyes, text, labels, captions, numbers, letters, title banner, percent signs, different bodies in different panels.
```

## Danach pruefen
- Kein Text, keine Buchstaben, keine Zahlen, keine Prozentzeichen im Bild.
- Der Koloss hat in allen drei Feldern dieselbe Teileliste (2 Augen, 2 Arme, 2 Beine, 2 Muenzmedaillen, 3 Kerne).
- Die drei Lebensbalken sind voll, zwei Drittel, ein Drittel gefuellt, ohne Beschriftung.
- Gold, Rubinrot und Cyan sind kraeftig, der Boss wirkt freundlich.
