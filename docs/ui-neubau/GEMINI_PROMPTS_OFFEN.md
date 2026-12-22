# Gemini-Prompts, die noch offen sind (Stand 22.12.2026)

Zuerst den Stil-Anker (`03_gemini/01_STIL_ANKER.md`) mit den Referenzbildern schicken, dann den Prompt. Hintergrund reines Magenta #FF00FF, keine Schrift, keine Zahl, keine Glyphe.

## Schon als fertiger Prompt vorhanden (nicht neu schreiben)
| Fehlendes Bild | Wo der Prompt steht |
|---|---|
| Hover Pille und PremiumViolett | GEMINI/NACHBESSERUNG_03.md Abschnitt 1 |
| Titelbaender (rechts, Farben) | NACHBESSERUNG_03.md Abschnitt 2 |
| Fortschrittsbalken Fuellungen (9-Slice) | NACHBESSERUNG_03.md Abschnitt 3 |
| Dock-Farb-Vorschauen | NACHBESSERUNG_03.md Abschnitt 4 |
| Niederlage-Hintergrund | NICHT bauen (Nutzerentscheid: keine Niederlage-Tafel) |
| Splitter-Leiste, leere Plaketten | NACHBESSERUNG_02.md Abschnitt C und B |

## Neu (heute gefunden)

### 1. Gebietsbild Reaktorkern (M-0486)
Ausgabe: `UI_Icon_16_ZoneReaktor_128.png`, 128x128, rund wie die anderen Zonenbilder (Ziel: Icon_16_ZoneMagma als Groessenvorbild).
```
[ROLE] You are a senior game UI artist drawing production-ready interface art for a children's game.
STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. Corner radius about 14 percent of the shorter side of each shape. Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B.
[SUBJECT] pill-shaped button with fully rounded ends, amber #FFB020, blank empty text area, HOVER state only. The hover look is ONLY a brighter, lighter amber fill (about 12 percent lighter) and a thin white inner highlight line INSIDE the dark navy outline. There is NO outer glow, NO halo, NO ring, NO shadow outside the outline. Everything outside the dark outline is pure flat magenta #FF00FF with a hard clean edge.
[CANVAS] 384x128 px, one PNG, sRGB, 4 px safe margin, perfectly flat solid pure magenta #FF00FF background with no texture, no gradient, no shadow and no glow outside the shapes. Never use magenta or pink inside the artwork itself.
[REGEL] No text, no letters, no numbers, no glyphs, no emoji anywhere in the image.
NEGATIVE: no text, no letters, no numbers, no glyphs, no emoji, no symbols that look like characters, no watermark, no signature, no logos, no photorealism, no 3D render look, no white halo around edges, no checkerboard pattern, no magenta or pink inside the artwork, no pink or magenta glow, no outer glow, no cropped edges, no blur, no noise, no extra elements.
```
Motiv-Zusatz fuer diesen Prompt: a round badge showing a glowing cyan-green reactor core sphere inside a metal ring with small cooling fins, toy-like, no text. Same size, outline and badge shape as the other ten zone badges.

## Noch ohne Prompt (Bedarf, aber erst nach Pruefung im Spiel)
- Boss-Leiste: gesperrter Boss (Schloss auf Kopfbild)
- Ansage-Platte und Toast mit Kreis, Gesperrt-Knopf mit Schloss (laut Mangelliste, Wortlaut dort)
- Rang-Abzeichen 8 und 9, Nr. 79 und 86 (siehe RUNDE_07/RUNDE_10)
