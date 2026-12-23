# Nachbesserung 2 zu REF_BOSS_072_Titan01_Schrottling.png
Prioritaet 1 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_BOSS_072_Titan01_Schrottling_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Kupferne Kapsel als Koerper (DB8845, A75635) mit Antenne.
- Zwei grosse blaue Augen, Federbeine, Zangenhaende, Aufziehschluessel am Ruecken.
- Alle drei Ansichten zeigen den gleichen Koerper.

## Der genaue Fehler
Im Bild stehen die Beschriftungen Front, Side, Back. Der Auftrag soll keinen Text verlangen.

## Gegenmassnahme
Die Beschriftungen sind gestrichen, der Prompt verbietet jeden Text. Die Teile (zwei Beine, zwei Arme, zwei Augen, eine Antenne, ein Schluessel) sind fest vorgegeben, damit die Ansichten gleich bleiben.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
16:9, 3840x2160

Create ONE finished image. Follow this style guide exactly.

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded-square shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic surfaces combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors: amber orange (#F5A623), gold (#FFD24A), cyan (#27D3E6), magenta (#E23FA8), danger red (#E5483B), success green (#3FCB6B), deep navy (#141B3A), violet (#2A1F5C). Never dark, never gray, never gritty. Giant enemies are huge scrap-metal colossi that look imposing but goofy and friendly, never scary, no blood, no gore. Absolutely no emoji, no glyph symbols; every symbol is a painted picture in the same toy style. Everything is original.

IMAGE TO CREATE: A character turnaround sheet of ONE tiny, friendly scrap robot, knee-high, cute and harmless, like a wind-up toy. Fixed parts list: exactly 1 rounded capsule body in copper orange (#DB8845) with rust-red (#A75635) painted patches, exactly 2 big round blue eyes, exactly 2 short legs each with 1 visible coil spring, exactly 2 arms ending in exactly 2 small pincer hands, exactly 1 small brass antenna on top, exactly 1 brass wind-up key on the back, exactly 1 cyan (#27D3E6) round gear-edged weak-point core on the belly (visible from the front only).

Views, each view its own sentence:
- Cell 1 (left): front view, full body, belly core visible.
- Cell 2 (middle): side view facing right, full body, the wind-up key visible in profile on the back.
- Cell 3 (right): back view, full body, wind-up key facing the viewer, no belly core.
All views show the exact same body, only rotated; same size, same colors, same number of parts.

Deliver as a grid sheet with clearly separated cells, each cell on a flat light grey #C9CED3 background, 5 percent empty margin on all sides. The three figures have the same height and stand on the same invisible floor line with a soft shadow ellipse, nothing cropped.

Counter-measure: the sheet has NO captions under or above the cells; every cell contains only the figure.

Thick navy outline, glossy plastic, brass rivets, light from the upper left, saturated colors.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: text, labels, captions, numbers, letters, digits, name plates with writing, emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted shapes, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, parts cut off, different body in different views, extra or missing limbs. Also avoid: sharp teeth, sad eyes.
```

## Danach pruefen
- Kein Buchstabe und keine Ziffer im Bild.
- Alle drei Ansichten: gleiche Kapsel, zwei Beine mit Feder, zwei Zangenhaende, eine Antenne.
- Aufziehschluessel nur seitlich und hinten, Cyan-Kern nur vorn.
- Drei gleich grosse Zellen auf hellgrauem Grund, nichts abgeschnitten.
