# Uhrwerk-Heiler (Gegner)

## 1. Name, ID, Zone, Aufgabe
Uhrwerk-Heiler (Gegner) · `ClockMender` · Zahnrad-Wüste · Heilt die anderen; soll man zuerst erkennen.

## 2. Persönlichkeit
Besorgter alter Uhrmacher.

## 3. Maße (Spielfigur = 5 Studs hoch)
Höhe 5, Breite 4 Studs

## 4. Erkennungsmerkmal
grüne Lampe und Plus-Zeichen

## 5. Farben
60 % Creme #F0DC96, 30 % Messing, 10 % Grün #50DC78

## 6. Teile (beweglich / fest), Material lackiertes Blech
beweglich: Beine und Sonderteil; fest: Rumpf

## 7. Drehpunkte
Arme an der Schulter, Zeiger in der Mitte

## 8. Zustände und Varianten
Ruhe, Angriffs-Warnung, getroffen, zerfallen; Elite: größer mit Leuchtaugen

## 9. Animationen
Laufen, Warnung 0,8 bis 1 s, Treffer 0,15 s, Zerfallen 0,6 s

## 10. Dreiecke und Anzahl (Zielwerte, noch nicht gemessen)
höchstens 2500 Dreiecke; 2 gleichzeitig

## 11. Gemini-Prompt (Datei `ClockMender_modell_v1`)

```text
Use the uploaded picture only as the style guide for colours, edges, rivets, seam lines, material and lighting. Do not copy the objects shown in it.

Image type: orthographic 3D model reference sheet of one single small enemy robot. It belongs to the same desert robot family as the scuttler in the second uploaded picture, but has a completely different silhouette.

Size and proportions: about as tall as a small toy person; a round body that hovers above a single small wheel; taller than wide.

From top to bottom: a green glass healing lamp (#50DC78) on a short stalk; a cream round head-body (#F0DC96) with a clock face on the belly without numbers and two brass hands; two kind half-closed green eyes and little round spectacles; a green plus sign badge on each side; two thin arms, one holding an oil can and one a wrench; a navy stem with one small wheel.

Personality: fussy, caring old watchmaker.

Style: bright chunky toy design, like a premium collectible toy made of painted tin. Thick rounded edges, oversized bolts and rivets, clear dark navy seam lines (#141824) between parts, a big readable silhouette built from few large shapes with only a little small detail, head and eyes emphasized. Materials: matte painted tin, soft rubber, glossy glass eyes and a few small glowing parts; rust only as clean warm orange patches. Saturated cheerful colours, no grime, no noise textures. Soft studio light from the front left, gentle soft shading, no hard shadows. Friendly for children, never gory and never frightening. Do not use the bright warning red #FF463C anywhere.

Camera: exactly four views side by side, from left to right: front view, left side view, back view, three-quarter front view. The first three are strictly orthographic. All four show the identical design, stand on one shared ground line, at identical height and identical scale, with clear empty space between them.

Background: one plain flat light grey (#D9DDE3), no floor pattern, no scenery, no decoration.

No text, no letters, no numbers, no labels, no watermark, no logos, no extra characters, no extra objects, no cropping, no perspective distortion, no motion blur, no depth of field, no photorealism.
```

Reparatur, Ansichten passen nicht zusammen:

```text
The views do not match each other. Redraw all views as the exact same object rotated: same number of arms, badges and clock hands, same colours, same sizes, same ground line and same scale. Keep everything else.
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

- [ ] Grüne Lampe oben?
- [ ] Ölkanne und Schraubenschlüssel?
- [ ] Keine Zahlen auf der Uhr?
