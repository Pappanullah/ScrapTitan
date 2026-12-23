# Nachbesserung 2 zu REF_BOSS_144_Schlackenherz_3Ansichten.png
Prioritaet 1 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_BOSS_144_Schlackenherz_3Ansichten_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Roter Ofenroboter mit Feuerfenster im Bauch und Ziegel-Schornstein.
- Goldene Ringe und Messingnieten, cyanfarbene Zahnrad-Kerne.
- Drei Ansichten in gleicher Groesse, kleine Figur zum Groessenvergleich.

## Der genaue Fehler
Im Bild steht Text: ein Titel und die Namen der Ansichten. Ausserdem stimmen die Ansichten nicht ganz ueberein (zum Beispiel sitzt das Feuerfenster in der Seitenansicht zu weit vorn, die Teile wandern).

## Gegenmassnahme
Alle Texte sind gestrichen. Der Koerper ist als feste Teileliste mit festen Plaetzen beschrieben (Fenster nur vorne, Schornstein immer am Ruecken, Kern hinten), und der Satz "same body, only rotated" steht ausdruecklich im Prompt.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded-square shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic surfaces combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors: amber orange (#F5A623), gold (#FFD24A), cyan (#27D3E6), magenta (#E23FA8), danger red (#E5483B), success green (#3FCB6B), on deep navy (#141B3A) and violet (#2A1F5C). Never dark, never gray, never gritty. Giant enemies are huge scrap-metal colossi that look imposing but goofy and friendly, never scary, no blood, no gore. Every icon is a painted picture in the same toy style, never a text character. Everything is original.

IMAGE TO CREATE: a boss turnaround sheet of one giant friendly furnace robot with a heart-shaped red torso. Fixed parts list, exactly the same in every view: exactly 1 heart-shaped torso made of dark red (#C64838) and orange plates; exactly 1 round head with exactly 2 big round eyes and a goofy smile (face on the front only); exactly 2 arms with exactly 2 heavy round fists; exactly 2 legs with big red boots; exactly 1 round glowing molten-core window on the belly (visible on the front only, a thin edge only in the side view, never on the back); exactly 1 brick chimney with exactly 2 gold rings, always standing on the upper back behind the head, with a small steam puff; exactly 3 glowing cyan weak-point cores with gear-toothed rims (one on the chest, one on the right shoulder, one in the center of the upper back). Views, each in its own cell: the first cell shows the front view. The second cell shows the side view, facing left. The third cell shows the back view. All views show the exact same body, only rotated; same height, same scale, same colors, same feet on the ground line, same steam puff. In the front cell, a tiny plain amber-vested hero silhouette stands beside one foot for scale.

Colors: furnace red #C64838, deep wine #482728, amber orange #F5A623, gold #FFD24A, cyan #27D3E6.

Deliver as a grid sheet with clearly separated cells (three cells side by side), each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides, with a soft shadow ellipse under each figure.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, menacing glare, realism, text, labels, captions, title plate, numbers, letters, window on the back, different chimney positions.
```

## Danach pruefen
- Kein Titel, keine Ansichtsnamen, keine Buchstaben im Bild.
- Das Bauchfenster ist nur vorne voll zu sehen, hinten gibt es keins.
- Schornstein, Augen, Fuesse und Kerne sitzen in allen drei Ansichten am gleichen Platz.
- Drei Ansichten gleich gross, jede in einem eigenen grauen Feld.
