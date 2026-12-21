# NACHBESSERUNG 03 (fuenf Bildsorten, ohne die es nicht geht)

Stand 21.12.2026. Diese Datei enthaelt fertige Einzel-Prompts. Zuerst in Gemini den Stil-Anker (`../03_gemini/01_STIL_ANKER.md`) mit den Referenzbildern abschicken, dann je Abschnitt den Prompt kopieren. Hintergrund immer reines Magenta #FF00FF (Ausnahme Abschnitt 5: kein Magenta, siehe dort). In keinem Bild darf Schrift, Zahl, Glyphe oder Emoji stehen. Der Stil-Satz steht in jedem Prompt schon drin.

## Abgleich mit NACHBESSERUNG_01 und 02 (zuerst gelesen)
| Nr. | Mangel | Schon in 01/02? | Folge |
|---|---|---|---|
| 1 | M-0438 Hover Pille und PremiumViolett | 01 Abschnitt B nennt die Knoepfe nur allgemein als Blatt-Neuauflage (17 Stueck). 02 enthaelt es NICHT, obwohl die Mangelliste auf 02 verweist. | Hier als eigener, gezielter Prompt (Abschnitt 1). |
| 2 | M-0431 Titelband rechts | Nein. | Neu (Abschnitt 2). |
| 3 | M-0423 Fortschrittsbalken | 01 Abschnitt E und 02 Abschnitt D beschreiben nur grob (512x64, ohne Rand und Dehnung). | Hier genauer, 9-Slice-tauglich (Abschnitt 3). 01 E und 02 D damit ersetzt. |
| 4 | M-0437 Dock-Farb-Vorschauen | Nein. | Neu (Abschnitt 4). |
| 5 | Niederlage-Hintergrund | Nein (RUNDE_06 Bild 15 ist nur das Banner 1024x160, RUNDE_10 Bild 15 der Sieg-Hintergrund). | Neu (Abschnitt 5). |
| - | M-0425 Splitter-Leiste, M-0428 leere Plaketten | Ja, 02 Abschnitt C und B. | Nur Verweis, hier nicht wiederholt. |
| - | M-0444 Banner-Platte | Nein, aber nicht in dieser Aufgabe verlangt. | Offen, nur Hinweis: eigener Prompt noetig, falls die Platte neu soll. |

## 1. Hover-Bilder Knopf Pille und PremiumViolett ohne rosa Ring (M-0438)
Fehler: Der Hover-Zustand hatte einen rosa Leuchtring, der mit dem Magenta-Hintergrund verschmolz, deshalb nicht hochgeladen. Gebraucht: nur der Hover-Zustand, je Knopfart ein Einzelbild, dieselbe Groesse und Form wie das Normal-Bild (vorher im Spiel nachmessen und die Pixelmasse hier einsetzen; falls unbekannt 384 mal 128).

Ausgabe 1a: `UI_Knopf_Pille_Hover_01_384x128.png`
```
[ROLE] You are a senior game UI artist drawing production-ready interface art for a children's game.
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
[SUBJECT] pill-shaped button with fully rounded ends, amber #FFB020, blank empty text area, HOVER state only. The hover look is ONLY a brighter, lighter amber fill (about 12 percent lighter) and a thin white inner highlight line INSIDE the dark navy outline. There is NO outer glow, NO halo, NO ring, NO shadow outside the outline. Everything outside the dark outline is pure flat magenta #FF00FF with a hard clean edge.
[CANVAS] 384x128 px, one PNG, sRGB, 4 px safe margin, perfectly flat solid pure magenta #FF00FF background with no texture, no gradient, no shadow and no glow outside the shapes. Never use magenta or pink inside the artwork itself.
[REGEL] No text, no letters, no numbers, no glyphs, no emoji anywhere in the image.
NEGATIVE: no text, no letters, no numbers, no glyphs, no emoji, no symbols that look like characters, no watermark, no signature, no logos, no photorealism, no 3D render look, no white halo around edges, no checkerboard pattern, no magenta or pink inside the artwork, no pink or magenta glow, no outer glow, no cropped edges, no blur, no noise, no extra elements.
```

Ausgabe 1b: `UI_Knopf_PremiumViolett_Hover_01_384x128.png`
```
[ROLE] You are a senior game UI artist drawing production-ready interface art for a children's game.
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
[SUBJECT] premium button, violet #BC68FF, small gold sparkle shape on the top-right corner (drawn shape, not a character), blank empty text area, HOVER state only. The hover look is ONLY a brighter, lighter violet fill (about 12 percent lighter) and a thin white inner highlight line INSIDE the dark navy outline. There is NO outer glow, NO halo, NO pink ring, NO shadow outside the outline. Everything outside the dark outline is pure flat magenta #FF00FF with a hard clean edge. Keep the violet clearly different from the magenta background.
[CANVAS] 384x128 px, one PNG, sRGB, 4 px safe margin, perfectly flat solid pure magenta #FF00FF background with no texture, no gradient, no shadow and no glow outside the shapes. Never use magenta or pink inside the artwork itself.
[REGEL] No text, no letters, no numbers, no glyphs, no emoji anywhere in the image.
NEGATIVE: no text, no letters, no numbers, no glyphs, no emoji, no symbols that look like characters, no watermark, no signature, no logos, no photorealism, no 3D render look, no white halo around edges, no checkerboard pattern, no magenta or pink inside the artwork, no pink or magenta glow, no outer glow, no cropped edges, no blur, no noise, no extra elements.
```

Pruefen vor dem Hochladen: Ecken des Bildes sind exakt #FF00FF, kein rosa Saum um den Knopf (Zoom 400 Prozent).

## 2. Titelband rechts mit Zierstueck, 4 Farben (M-0431)
Fehler: Das Titelband ist rechts leer und flach. Neu: gleiche Bandform wie RUNDE_05 Bild 16 bis 19, aber rechts ein kleines Zierstueck (Zahnrad-Rand mit zwei Nieten, nur Form, kein Zeichen), links weiterhin die leere runde Fassung. In der Mitte bleibt ein glatter, leerer Streifen fuer den Titel. 9-Slice-tauglich: linke 96 px und rechte 96 px duerfen Zierstuecke haben, der mittlere Teil ist gleichfoermig.

Ausgaben: `UI_Rahmen_TitelbandAmber_02_640x80.png`, `UI_Rahmen_TitelbandGruen_02_640x80.png`, `UI_Rahmen_TitelbandCyan_02_640x80.png`, `UI_Rahmen_TitelbandViolett_02_640x80.png`

Vorlage (die Farbe je Bild tauschen: amber #FFB020, green #43D959, cyan #1EC8FF, violet #BC68FF):
```
[ROLE] You are a senior game UI artist drawing production-ready interface art for a children's game.
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
[SUBJECT] horizontal title band, COLOR_PLACEHOLDER, empty round socket on the left end, a small round gear-shaped ornament with two copper rivets on the right end, long smooth empty middle strip with a thin gloss line, thin diagonal warning-stripe edge along the bottom. 9-slice friendly: the middle 448 px identical along the whole length, only the outer 96 px at each end carry ornaments. Frame only, nothing inside the ornaments.
[CANVAS] 640x80 px, one PNG, sRGB, 4 px safe margin, perfectly flat solid pure magenta #FF00FF background with no texture, no gradient, no shadow and no glow outside the shapes. Never use magenta or pink inside the artwork itself.
[REGEL] No text, no letters, no numbers, no glyphs, no emoji anywhere in the image.
NEGATIVE: no text, no letters, no numbers, no glyphs, no emoji, no symbols that look like characters, no watermark, no signature, no logos, no photorealism, no 3D render look, no white halo around edges, no checkerboard pattern, no magenta or pink inside the artwork, no pink or magenta glow, no outer glow, no cropped edges, no blur, no noise, no extra elements.
```

## 3. Fortschrittsbalken Leer und Fuellung, 9-Slice, bei 20 px Hoehe lesbar (M-0423)
Fehler beim Test: Leer-Bild wirkte weisslich und verzerrt, gruene Fuellung ging verloren. Ursache: zu feine Details, zu hell, Bild zu schmal skaliert. Neu: sehr flach, fast ohne Details, kraeftige Farben, Rand mindestens 6 px bei 64 px Hoehe, damit er bei 20 px Hoehe noch 2 px Rand hat. Die linke und rechte Endkappe je 32 px breit (Rundung), dazwischen eine Mitte, die sich ohne Verzerrung dehnen laesst (keine Nieten, keine Muster, keine Diagonalen im Mittelteil).

Ausgabe 3a: `UI_Balken_Leer_02_512x64.png`
```
[ROLE] You are a senior game UI artist drawing production-ready interface art for a children's game.
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
[SUBJECT] empty progress bar track, dark navy #1A2240 inside, bold light blue-grey #C4CEE8 rim of 6 px and a very dark navy #0E111E outer outline, smooth flat inside with no pattern, no rivets, no gloss strip, rounded ends with a radius of 32 px. Not white, not light inside.
[CANVAS] 512x64 px, one PNG, sRGB, 4 px safe margin, perfectly flat solid pure magenta #FF00FF background with no texture, no gradient, no shadow and no glow outside the shapes. Never use magenta or pink inside the artwork itself.
[REGEL] No text, no letters, no numbers, no glyphs, no emoji anywhere in the image.
NEGATIVE: no text, no letters, no numbers, no glyphs, no emoji, no symbols that look like characters, no watermark, no signature, no logos, no photorealism, no 3D render look, no white halo around edges, no checkerboard pattern, no magenta or pink inside the artwork, no pink or magenta glow, no outer glow, no cropped edges, no blur, no noise, no extra elements.
```

Ausgabe 3b bis 3g (Fuellung, je Farbe ein Bild): `UI_Balken_Fuellung_Gruen_02_512x64.png`, `..._Amber_...`, `..._Cyan_...`, `..._Rot_...`, `..._Violett_...`, `..._Gelb_...` (Farbwerte: green #43D959, amber #FFB020, cyan #1EC8FF, red #FF483E, violet #BC68FF, gold #FFD23F).
```
[ROLE] You are a senior game UI artist drawing production-ready interface art for a children's game.
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
[SUBJECT] progress bar fill only, no frame, no outline, saturated COLOR_PLACEHOLDER flat color, one slightly lighter thin gloss stripe along the top third, one slightly darker stripe along the bottom 15 percent, rounded ends with a radius of 32 px, the middle 448 px is perfectly uniform along the length with no pattern and no rivets.
[CANVAS] 512x64 px, one PNG, sRGB, 4 px safe margin, perfectly flat solid pure magenta #FF00FF background with no texture, no gradient, no shadow and no glow outside the shapes. Never use magenta or pink inside the artwork itself.
[REGEL] No text, no letters, no numbers, no glyphs, no emoji anywhere in the image.
NEGATIVE: no text, no letters, no numbers, no glyphs, no emoji, no symbols that look like characters, no watermark, no signature, no logos, no photorealism, no 3D render look, no white halo around edges, no checkerboard pattern, no magenta or pink inside the artwork, no pink or magenta glow, no outer glow, no cropped edges, no blur, no noise, no extra elements.
```

Pruefen: Beide Bilder im Spiel bei 20 px Hoehe nebeneinander ansehen (Handy-Abstand). Gruen muss gegen Dunkelblau klar lesbar bleiben.

## 4. Dock-Farb-Vorschauen, 5 Stueck (M-0437)
Fehler: Die Farbkarten im Stil-Fenster sind einfarbige Kloetze. Neu: eine kleine Zeichnung des Docks in der jeweiligen Farbe, Schraegansicht von vorne oben, die gleiche Dock-Form in allen fuenf Bildern (nur Farbe und Material wechseln): rechteckige Werkstatt-Plattform mit kleinem Kran, zwei Kisten und einer Roboter-Ladestation, Plattform in der Farbe. Kein Boden, kein Schatten ausserhalb, kein Text.

Ausgaben: `UI_DockVorschau_Standard_01_256x192.png`, `UI_DockVorschau_Eisblau_01_256x192.png`, `UI_DockVorschau_Gold_01_256x192.png`, `UI_DockVorschau_Giftgruen_01_256x192.png`, `UI_DockVorschau_Violett_01_256x192.png`

Farben je Bild:
- Standard: amber #FFB020 Plattform, kupfer und messing Details (wie das normale Dock).
- Eisblau: Plattform helles Eisblau #7FD8FF, Kran und Kisten weiss und blau-grau #C4CEE8.
- Gold: Plattform gold #FFD23F, Details messing #E3B04B und kupfer, leichter Glanz.
- Giftgruen: Plattform kraeftig gruen #43D959 mit gelbgruenen Akzenten, Details dunkelnavy.
- Violett: Plattform violett #BC68FF, Details gold und dunkelnavy.
```
[ROLE] You are a senior game UI artist drawing production-ready interface art for a children's game.
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
[SUBJECT] small isometric scrapyard dock diorama seen from front and above, one rectangular platform with a small crane, two crates and a robot charging station, the platform and main parts in COLOR_PLACEHOLDER (see list), identical shapes and identical camera angle in every image of this set, object centered, only the object is drawn.
[CANVAS] 256x192 px, one PNG, sRGB, 4 px safe margin, perfectly flat solid pure magenta #FF00FF background with no texture, no gradient, no shadow and no glow outside the shapes. Never use magenta or pink inside the artwork itself.
[REGEL] No text, no letters, no numbers, no glyphs, no emoji anywhere in the image.
NEGATIVE: no text, no letters, no numbers, no glyphs, no emoji, no symbols that look like characters, no watermark, no signature, no logos, no photorealism, no 3D render look, no white halo around edges, no checkerboard pattern, no magenta or pink inside the artwork, no pink or magenta glow, no outer glow, no cropped edges, no blur, no noise, no extra elements.
```

Hinweis: Das Magenta nur im Hintergrund, nie in der Zeichnung. Giftgruen und Violett duerfen nicht ins Rosa kippen.

## 5. Niederlage-Hintergrund 1024x576, passend zum Sieg-Hintergrund
Gegenstueck zu `UI_Hintergrund_Sieg-Hintergrund_01_1024x576` (RUNDE_10 Bild 15, goldene Strahlen und Konfetti). Hier ruhig, dunkelviolett, kein Spott: weiche dunkle Strahlen, langsame Staubfunken, kleine matte Schrottteile am Rand. Die Mitte bleibt leer und ruhig, damit dort eine Tafel stehen kann. Kein Magenta-Hintergrund, weil das Bild das ganze Feld fuellt (nur dunkles Violett). Gleiche Bildaufteilung wie der Sieg-Hintergrund, damit beide austauschbar sind.

Ausgabe: `UI_Hintergrund_Niederlage-Hintergrund_01_1024x576.png`
```
[ROLE] You are a senior game UI artist drawing production-ready interface art for a children's game.
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
[SUBJECT] defeat backdrop, calm and quiet, fills the whole canvas, deep dark violet from #1A1030 at the edges to #2C365F-leaning violet #3A2A6A in the center, soft broad rays fanning from the top center in slightly lighter violet, a few slow small dust sparks in soft blue-grey #C4CEE8, a few small muted scrap shapes (bolt, gear, bent plate) at the lower corners in dark navy and dim copper, empty calm center area for a panel, same layout and composition as the golden victory backdrop but low contrast and no gold, no confetti, no red, no skull, no sad face.
[CANVAS] 1024x576 px, one PNG, sRGB, 4 px safe margin, perfectly flat solid dark violet (the artwork itself fills the whole canvas, NO magenta anywhere) background with no texture, no gradient, no shadow and no glow outside the shapes. Never use magenta or pink inside the artwork itself.
[REGEL] No text, no letters, no numbers, no glyphs, no emoji anywhere in the image.
NEGATIVE: no text, no letters, no numbers, no glyphs, no emoji, no symbols that look like characters, no watermark, no signature, no logos, no photorealism, no 3D render look, no white halo around edges, no checkerboard pattern, no magenta or pink inside the artwork, no pink or magenta glow, no outer glow, no cropped edges, no blur, no noise, no extra elements.
```

Pruefen: Mitte ruhig (keine hellen Flecken), Helligkeit insgesamt deutlich unter dem Sieg-Bild, nirgends Magenta.

## Nach der Lieferung
Neue Bilder zuerst in `../04_ergebnisse/` ablegen, dann Pruefstufe B im Spiel wie bei den anderen Runden. Mangelliste fuehrt der Hauptagent, hier wurde sie nicht geaendert.
