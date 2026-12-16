# Verkaufsstand

## 1. Name, ID, Zone, Aufgabe
Verkaufsstand · `GEB_verkaufsstand` · Heimatinsel · Hier wird Beute zu Geld; in den ersten 25 Sekunden wichtig.

## 2. Persönlichkeit
Der freundlichste Laden der Insel.

## 3. Maße (Spielfigur = 5 Studs hoch)
Höhe 12, Breite 14, Tiefe 9 Studs

## 4. Erkennungsmerkmal
Riesen-Münze auf dem Dach

## 5. Farben
60 % Holz #D89A5B, 30 % Grün #35C94A und Creme #EDE8DA, 10 % Gold #E2A030

## 6. Teile (beweglich / fest), Material lackiertes Blech
beweglich: Münze, Förderband, Waagen-Zeiger; fest: Stand

## 7. Drehpunkte
Münze um die Hochachse, Zeiger in der Mitte

## 8. Zustände und Varianten
Ausbaustufe 1 bis 5 (mehr Dach, Lichter, Münzberge); Tag und Nacht

## 9. Animationen
Münze dreht 6 s; Band läuft 1 s je Teil; Waage wippt 0,4 s beim Verkauf

## 10. Dreiecke und Anzahl (Zielwerte, noch nicht gemessen)
höchstens 8000 Dreiecke; 1 Stück

## 11. Gemini-Prompt (Datei `GEB_verkaufsstand_modell_v1`)

```text
Use the uploaded picture only as the style guide for colours, edges, rivets, seam lines, material and lighting. Do not copy the objects shown in it.

Image type: orthographic 3D model reference sheet of one single small game building, a scrap buying stall.

Size and proportions: about 2.5 times taller than a small toy person, a bit wider than tall, open at the front so the person can walk up to the counter.

From top to bottom: a large round golden coin (#E2A030) standing upright on the roof, with a plain raised ring and no symbols; a gently curved awning with seven broad stripes alternating money green (#35C94A) and cream (#EDE8DA), with a scalloped front edge; four thick wooden posts (#D89A5B) with navy caps and bolts.

Counter: a chest high wooden counter with a silver-blue top (#8FA0BD); on it on the left a big round weighing scale with a needle and no numbers, on the right an open tin till drawer filled with gold coins.

Front of the counter: a short conveyor belt with navy rubber that leads into a square chute in the counter. Right side: a stack of three small crates. Back wall: cream planks with one large cog mounted on it.

Signature detail: the giant coin on the roof. It must be readable from very far away as the place where you get money.

Style: bright chunky toy design, like a premium collectible toy made of painted tin. Thick rounded edges, oversized bolts and rivets, clear dark navy seam lines (#141824) between parts, a big readable silhouette built from few large shapes with only a little small detail, head and eyes emphasized. Materials: matte painted tin, soft rubber, glossy glass eyes and a few small glowing parts; rust only as clean warm orange patches. Saturated cheerful colours, no grime, no noise textures. Soft studio light from the front left, gentle soft shading, no hard shadows. Friendly for children, never gory and never frightening. Do not use the bright warning red #FF463C anywhere.

Camera: exactly four views side by side, from left to right: front view, left side view, back view, three-quarter front view. The first three are strictly orthographic. All four show the identical design, stand on one shared ground line, at identical height and identical scale, with clear empty space between them.

Background: one plain flat light grey (#D9DDE3), no floor pattern, no scenery, no decoration.

No text, no letters, no numbers, no labels, no watermark, no logos, no extra characters, no extra objects, no cropping, no perspective distortion, no motion blur, no depth of field, no photorealism.
```

Reparatur, Ansichten passen nicht zusammen:

```text
The views do not match each other. Redraw all views as the exact same object rotated: same number of awning stripes, posts, crates and counter objects, same colours, same sizes, same ground line and same scale. Keep everything else.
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

- [ ] Münze oben, ohne Zeichen?
- [ ] Sieben Streifen, grün und creme?
- [ ] Theke vorne offen?
- [ ] Kein Text?
