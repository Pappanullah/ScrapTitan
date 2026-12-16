# Spielfigur mit Ausrüstung

## 1. Name, ID, Zone, Aufgabe
Spielfigur mit Ausrüstung · `FIG_spieler` · überall · Maßstab für alles; zeigt, was man trägt.

## 2. Persönlichkeit
Eifriger Bastler, der sich auf jeden Schrottberg freut.

## 3. Maße (Spielfigur = 5 Studs hoch)
Höhe 5, Breite 3, Tiefe 2 (Maßeinheit: 1)

## 4. Erkennungsmerkmal
orange Helm mit Lampe

## 5. Farben
60 % Blau #1EA7FF, 30 % Orange #FF8A1F, 10 % Messing #E2A030

## 6. Teile (beweglich / fest), Material lackiertes Blech
beweglich: Arme, Beine, Kopf (Roblox-Avatar), Schneider-Düse; fest: Helm, Rucksack, Gürtel

## 7. Drehpunkte
Ausrüstung haengt an Kopf, Rücken, Hüfte und rechter Hand des Avatars

## 8. Zustände und Varianten
Rucksack leer, halb, voll, überquellend; 5 Ausrüstungsstufen

## 9. Animationen
Rucksack wippt beim Laufen 0,4 s; Schneider zittert beim Schneiden 0,1 s

## 10. Dreiecke und Anzahl (Zielwerte, noch nicht gemessen)
Ausrüstung zusammen höchstens 3000 Dreiecke; bis 12 Spieler sichtbar

## 11. Gemini-Prompt (Datei `FIG_spieler_modell_v1`)

```text
Use the uploaded picture only as the style guide for colours, edges, rivets, seam lines, material and lighting. Do not copy the objects shown in it.

Image type: orthographic 3D model reference sheet of one single character, a young scrap salvager.

Size and proportions: a simple blocky toy figure, total height 5 units; the rounded square head is 1.3 units, the torso 2 units tall and 2 units wide, the legs 1.7 units; arms and legs are straight rounded blocks, held slightly away from the body so nothing covers anything.

From top to bottom: a rounded orange work helmet (#FF8A1F) with a navy rim (#141824) and a small round headlamp glowing cream (#EDE8DA) on the front; round brass goggles (#E2A030) pushed up on the helmet; a friendly face with two large simple eyes and a small smile; a bright blue work jacket (#1EA7FF) with two chest pockets and four big silver-blue buttons (#8FA0BD); thick tan work gloves (#D89A5B); a wide navy belt with one square brass buckle; navy work trousers with orange knee patches; chunky brown boots with rounded steel toe caps.

On the back: a rounded boxy backpack in warm tan (#D89A5B) with two straps, a roll-top lid, and exactly three pieces of scrap sticking out: one brass cog, one silver pipe, one blue coil.

In the right hand: a short handheld cutting torch with a rust orange body (#C45A32), a brass ring (#D49B4B), a stubby nozzle and a small orange glowing tip (#FF8C2A).

Signature detail: the orange helmet with the headlamp. Personality: eager, cheerful, capable.

Style: bright chunky toy design, like a premium collectible toy made of painted tin. Thick rounded edges, oversized bolts and rivets, clear dark navy seam lines (#141824) between parts, a big readable silhouette built from few large shapes with only a little small detail, head and eyes emphasized. Materials: matte painted tin, soft rubber, glossy glass eyes and a few small glowing parts; rust only as clean warm orange patches. Saturated cheerful colours, no grime, no noise textures. Soft studio light from the front left, gentle soft shading, no hard shadows. Friendly for children, never gory and never frightening. Do not use the bright warning red #FF463C anywhere.

Camera: exactly four views side by side, from left to right: front view, left side view, back view, three-quarter front view. The first three are strictly orthographic. All four show the identical design, stand on one shared ground line, at identical height and identical scale, with clear empty space between them. The figure stands with arms slightly spread in every view.

Background: one plain flat light grey (#D9DDE3), no floor pattern, no scenery, no decoration.

No text, no letters, no numbers, no labels, no watermark, no logos, no extra characters, no extra objects, no cropping, no perspective distortion, no motion blur, no depth of field, no photorealism.
```

Reparatur, Ansichten passen nicht zusammen:

```text
The views do not match each other. Redraw all views as the exact same object rotated: same number of pockets, buttons, scrap pieces and straps, same colours, same sizes, same ground line and same scale. Keep everything else.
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

- [ ] Vier Ansichten, gleiche Höhe?
- [ ] Helm, Lampe, Rucksack mit genau drei Teilen, Schneider da?
- [ ] Sieht die Figur an keiner Stelle wie eine bekannte Figur aus?
- [ ] Arme verdecken nichts?
