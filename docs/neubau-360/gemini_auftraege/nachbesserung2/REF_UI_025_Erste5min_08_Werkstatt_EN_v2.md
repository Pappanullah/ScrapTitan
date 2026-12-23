# Nachbesserung 2 zu REF_UI_025_Erste5min_08_Werkstatt_EN.png
Prioritaet 2 (1 Modelle, 2 UI, 3 Items, 4 Welt und Himmel, 5 Effekte). Speichere das neue Bild als REF_UI_025_Erste5min_08_Werkstatt_EN_v2.png in docs/ui-neubau/04_ergebnisse/roh/musterspiel.

## Was am Bild gut war (soll bleiben)
- Grosses Fenster mit Messingrahmen, Titelband und vier Rohstoff-Zaehlern oben.
- Fuenf Upgrade-Zeilen als dunkelblaue Karten mit gemalten Symbolen.
- Zwei kleine Roboter als Helfer am Fensterrand.
- Farben Dunkelblau 333864, Himmelblau 4799C3, Silbergrau A8C5C7.

## Der genaue Fehler
Alle fuenf Zeilen zeigen denselben Preis und dieselben Kosten. Das wirkt wie ein Platzhalter und nicht wie ein echtes Fenster.

## Gegenmassnahme
Der Prompt verlangt keine Zahlen. Stattdessen unterscheiden sich die Zeilen sichtbar: jede Zeile hat mehr gemalte Kostensymbole (1, 2, 3, 4, 5 Stueck) und mehr gefuellte Stufenpunkte; eine Zeile ist abgedunkelt.

## Text fuer Gemini (komplett kopieren, neuer Chat, Original NICHT mehr davor einfuegen)
```
19.5:9, 2532x1170

STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded-square shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic surfaces combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors on deep navy (#141B3A) and violet (#2A1F5C) interface backgrounds; sunny sky blue and fresh green for the world. Never dark, never gray, never gritty. All interface elements use the same corner radius (about 20 percent of button height), the same outline weight and the same upper-left lighting. Every icon is a painted picture in the same toy style; no glyph symbols, no emoji, no text characters used as icons.

IMAGE TO CREATE: a mobile game UI screenshot of a workshop window. A large rounded window in navy with a thick brass frame and an amber title bar (left empty) with a painted gear icon at the left and a red round close button with a painted white cross at the top right. Under the title bar a stock row of four chips, each a painted material icon with an empty count plate: gear, sand pile, moss tuft, red crystal. Below, a vertical list of exactly five equipment rows, each a rounded dark-navy card of equal height: left a painted item icon (blade, pack strap, boots, helmet, gloves), in the center an empty name plate and a row of small painted level dots, on the right a green price button. The five rows must clearly differ from each other: row 1 shows 1 filled level dot and a price button with 1 painted cost icon, row 2 shows 2 filled dots and 2 cost icons, row 3 shows 3 filled dots and 3 cost icons, row 4 shows 4 filled dots and 4 cost icons, row 5 shows 5 filled dots and 5 cost icons and its price button is dim and flat dark (not affordable, no padlock). The cost icons are painted gears and steel bars in different mixes per row, so no two rows look alike. A small amber down-arrow shape at the bottom shows that the list scrolls. Two small friendly toy robots stand at the lower left and lower right outside the window, waving.

Palette: deep navy #333864, sky blue #4799C3, silver #A8C5C7, brass gold #FFD24A, success green #3FCB6B.

Deliver one finished scene, 5 percent empty margin on all sides, nothing cropped. The window sits fully inside the frame with its title bar, close button and scroll arrow completely visible.

Countermeasure: no numbers anywhere, so no repeated placeholder price; the difference between rows is carried only by the count of painted dots and cost icons, and by the dim last row.

No text, no letters, no numbers, no labels, no watermarks anywhere in the image; leave name plates, banners and signs empty. Original design, not resembling any existing character, mascot, game or logo.

NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text, text characters as icons, identical rows, padlock, text, labels, captions, numbers.
```

## Danach pruefen
- Kein Text, keine Zahlen im Bild.
- Die fuenf Zeilen sehen verschieden aus (1 bis 5 Punkte, 1 bis 5 Kostensymbole).
- Genau eine Zeile ist abgedunkelt, ohne Schloss.
- Fenster, Schliessknopf und Scroll-Pfeil sind ganz im Bild.
