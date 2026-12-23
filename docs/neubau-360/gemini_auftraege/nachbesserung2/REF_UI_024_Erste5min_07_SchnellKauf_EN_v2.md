# Nachbesserung 2 zu REF_UI_024_Erste5min_07_SchnellKauf_EN.png
Prioritaet 2 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_UI_024_Erste5min_07_SchnellKauf_EN_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Breite gruene Kaufleiste unten in der Mitte mit goldenem Rand und gemaltem Schneidgeraet-Symbol.
- Daumen-hoch-Blase ueber der Figur und kleine Cyan-Sprechblase rechts.
- Kleines Einsatzbild unten rechts mit der abgedunkelten Leiste nach dem Kauf.
- Helle Farben (Himmelblau 54BEF2, Weissblau E8F7FB, Holzbraun B98759).

## Der genaue Fehler
Die Figur traegt einen orangen Anzug mit Helm. In Bild 018 (Ankunft) hat der Held aber eine braune Fliegerkappe mit Cyan-Brille, orange Jacke und blaue Latzhose. Die Figur ist also nicht dieselbe.

## Gegenmassnahme
Der Held wird im Prompt Teil fuer Teil festgelegt (Kappe, Brille, Jacke, Latzhose, Stiefel, Werkzeug) und es steht ausdruecklich da, dass kein Helm und keine Ruestung vorkommt. Der Text im Bild entfaellt, alle Schilder bleiben leer.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
19.5:9, 2532x1170

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded-square shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic surfaces combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors on deep navy (#141B3A) and violet (#2A1F5C) interface backgrounds; sunny sky blue and fresh green for the world. Never dark, never gray, never gritty. Characters are small friendly robots and chunky blocky humans with big heads, simple faces, no realistic proportions. All interface elements use the same corner radius (about 20 percent of button height), the same outline weight and the same upper-left lighting. Every icon is a painted picture in the same toy style; no glyph symbols, no emoji, no text characters used as icons.

IMAGE TO CREATE: a mobile game screenshot, quick-buy moment on the sunny toy start island. At the bottom center a wide rounded green bar with a gold rim and a painted cutter icon at its left end; the bar pulses with a soft white halo and its text area is left empty. Above the hero a small floating empty green price plate. The hero looks at the viewer and a painted thumbs-up pops up in a round amber bubble. On the right side a small cyan tooltip bubble, empty inside. In the lower right corner a small inset shows the same bar after purchase: dimmed, with tiny stars bursting from the cutter in the hero's hand, which glows brighter. The rest of the interface is standard: an empty money panel top left, an empty level bar top center, a round gear button top right.

HERO (exactly the same character as in the arrival screen, never changed): a small young character with exactly 2 arms, 2 legs and 2 big brown eyes, a round friendly face with a small smile, a brown leather aviator cap with cyan goggles pushed up on the forehead, an orange work jacket with rolled sleeves, blue denim overalls with two brass buttons, brown boots, a brown tool belt, and a small cyan energy cutter with a brass handle in the right hand. No helmet, no armor, no orange full-body suit. The hero appears once in the main scene, in a three-quarter front view, and once small in the inset, same outfit.

Palette: sky blue #54BEF2, pale ice #E8F7FB, wood brown #B98759, success green #3FCB6B, amber #F5A623.

Deliver one finished scene, 5 percent empty margin on all sides, nothing cropped. Every button, plate and bubble is fully visible and complete.

Countermeasure: keep the hero outfit exactly as described above in both the main scene and the inset; do not invent a helmet or a suit. Bars, plates and bubbles are painted empty shapes only.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text, pop-up confirmation dialogs, helmet, orange full-body suit, armor, text, labels, captions, numbers.
```

## Danach pruefen
- Kein Text, keine Buchstaben, keine Zahlen im Bild.
- Der Held hat Fliegerkappe mit Cyan-Brille, orange Jacke, blaue Latzhose (kein Helm).
- Held im Hauptbild und im Einsatzbild sieht gleich aus.
- Alle Leisten und Blasen liegen komplett im Bild, Farben bleiben hell.
