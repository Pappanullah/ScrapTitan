# Frost-Vorarbeiter

## 1. Name, ID, Zone, Aufgabe
Frost-Vorarbeiter · `Boss_FrostForeman` · Eis-Fabrik · Großer Kampf am Ende der Zone; heute ein Stapel Klötze und Kugeln.

## 2. Persönlichkeit
Strenger Chef, der nie Feierabend macht.

## 3. Maße (Spielfigur = 5 Studs hoch)
Höhe 20, Breite 18 Studs

## 4. Erkennungsmerkmal
Ein breiter Eis-Golem mit Bauhelm und Riesenfäusten.

## 5. Farben
55 % Stahlblau #82A0C8, 25 % Eis-Cyan #5AE6FF

## 6. Teile (beweglich / fest), Material lackiertes Blech
beweglich: Arme, Beine, Kiefer, Helmlampe

## 7. Drehpunkte
an jedem sichtbaren Gelenk

## 8. Zustände und Varianten
ruht, holt aus, greift an, getroffen, zerlegt

## 9. Animationen
Ruhe 3 s, Ausholen 1 s, Schlag 0,3 s, Zerlegen 2 s

## 10. Dreiecke und Anzahl (Zielwerte, noch nicht gemessen)
höchstens 12000 Dreiecke; 1 gleichzeitig

## 11. Gemini-Prompt (Datei `Boss_FrostForeman_modell_v1`)

```text
Use the uploaded picture only as the style guide for colours, edges, rivets, seam lines, material and lighting. Do not copy the objects shown in it.

Image type: orthographic 3D model reference sheet of one single boss creature for a toy-like game, a big friendly-looking but challenging machine built from scrap.

A tall broad-shouldered worker golem in steel blue (#82A0C8) with a rounded hard hat with a lamp, a thick frosty moustache made of icicle shapes and small cyan eyes (#5AE6FF) under heavy brows.

Very large square fists, short legs with wide boots, a chest hatch with a cyan cold core, ice crystals growing on both shoulders and a clipboard plate strapped to the belt, without any writing.

It has a strong simple silhouette that is recognisable from far away, and the parts that move are clearly separate pieces.

Style: bright chunky toy design, like a premium collectible toy made of painted tin. Thick rounded edges, oversized bolts and rivets, clear dark navy seam lines (#141824) between parts, a big readable silhouette built from few large shapes with only a little small detail, head and eyes emphasized. Materials: matte painted tin, soft rubber, glossy glass eyes and a few small glowing parts; rust only as clean warm orange patches. Saturated cheerful colours, no grime, no noise textures. Soft studio light from the front left, gentle soft shading, no hard shadows. Friendly for children, never gory and never frightening. Do not use the bright warning red #FF463C anywhere.

Camera: exactly four views side by side, from left to right: front view, left side view, back view, three-quarter front view. The first three are strictly orthographic. All four show the identical design, stand on one shared ground line, at identical height and identical scale, with clear empty space between them.

Background: one plain flat light grey (#D9DDE3), no floor pattern, no scenery, no decoration.

No text, no letters, no numbers, no labels, no watermark, no logos, no extra characters, no extra objects, no cropping, no perspective distortion, no motion blur, no depth of field, no photorealism.
```

Reparatur, Ansichten passen nicht zusammen:

```text
The views do not match each other. Redraw all views as the exact same object rotated: same number of limbs, joints, rivets and plates, same colours, same sizes, same ground line and same scale. Keep everything else.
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

- [ ] In allen vier Ansichten dasselbe Wesen?
- [ ] Bewegliche Teile klar getrennt?
- [ ] Von weitem am Umriss erkennbar?
