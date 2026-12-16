# Sprungfeder (Gegner)

## 1. Name, ID, Zone, Aufgabe
Sprungfeder (Gegner) · `SpringJumper` · Zahnrad-Wüste · Springt den Spieler an, 4 gleichzeitig.

## 2. Persönlichkeit
Kichernder Flummi.

## 3. Maße (Spielfigur = 5 Studs hoch)
Höhe 6, Breite 3,6 Studs

## 4. Erkennungsmerkmal
eine einzige Sprungfeder

## 5. Farben
60 % Hellblau #6EBEE6, 30 % Silberblau, 10 % Weiß

## 6. Teile (beweglich / fest), Material lackiertes Blech
beweglich: Beine und Sonderteil; fest: Rumpf

## 7. Drehpunkte
Feder unten, Kugel oben

## 8. Zustände und Varianten
Ruhe, Angriffs-Warnung, getroffen, zerfallen; Elite: größer mit Leuchtaugen

## 9. Animationen
Laufen, Warnung 0,8 bis 1 s, Treffer 0,15 s, Zerfallen 0,6 s

## 10. Dreiecke und Anzahl (Zielwerte, noch nicht gemessen)
höchstens 2500 Dreiecke; 4 gleichzeitig

## 11. Gemini-Prompt (Datei `SpringJumper_modell_v1`)

```text
Use the uploaded picture only as the style guide for colours, edges, rivets, seam lines, material and lighting. Do not copy the objects shown in it.

Image type: orthographic 3D model reference sheet of one single small enemy robot. It belongs to the same desert robot family as the scuttler in the second uploaded picture, but has a completely different silhouette.

Size and proportions: as tall as a small toy person; a round ball body sitting on one single thick coil spring with a flat round foot plate. No legs and no arms except two tiny flapping fins.

From top to bottom: a small white propeller cap that does not spin yet; a light blue ball body (#6EBEE6) with a horizontal navy seam; two very large excited eyes glowing cream; an open grinning mouth; two tiny white fins at the sides; a thick silver-blue coil (#8FA0BD) with exactly four turns; a round navy foot plate with a white rim.

Personality: over-excited, giggly, cannot stand still.

Style: bright chunky toy design, like a premium collectible toy made of painted tin. Thick rounded edges, oversized bolts and rivets, clear dark navy seam lines (#141824) between parts, a big readable silhouette built from few large shapes with only a little small detail, head and eyes emphasized. Materials: matte painted tin, soft rubber, glossy glass eyes and a few small glowing parts; rust only as clean warm orange patches. Saturated cheerful colours, no grime, no noise textures. Soft studio light from the front left, gentle soft shading, no hard shadows. Friendly for children, never gory and never frightening. Do not use the bright warning red #FF463C anywhere.

Camera: exactly four views side by side, from left to right: front view, left side view, back view, three-quarter front view. The first three are strictly orthographic. All four show the identical design, stand on one shared ground line, at identical height and identical scale, with clear empty space between them.

Background: one plain flat light grey (#D9DDE3), no floor pattern, no scenery, no decoration.

No text, no letters, no numbers, no labels, no watermark, no logos, no extra characters, no extra objects, no cropping, no perspective distortion, no motion blur, no depth of field, no photorealism.
```

Reparatur, Ansichten passen nicht zusammen:

```text
The views do not match each other. Redraw all views as the exact same object rotated: same number of coil turns, fins and eyes, same colours, same sizes, same ground line and same scale. Keep everything else.
```

Reparatur, Stil sieht anders aus:

```text
The style drifted. Keep the design but redraw it as a bright chunky painted-tin toy with thick rounded edges, oversized rivets, dark navy seam lines, soft light from the front left, a plain light grey background and no photorealism, matching the uploaded style picture.
```

Reparatur, Teile fehlen oder sind dazuerfunden:

```text
Some parts are missing or were invented. Follow my part list exactly: add every listed part, remove every part that is not listed, and do not add any objects, text or decoration.
```

## 12. Abnahme (Ja/Nein)

- [ ] Nur eine Feder, keine Beine?
- [ ] Vier Windungen?
- [ ] Fröhlich und frech?
