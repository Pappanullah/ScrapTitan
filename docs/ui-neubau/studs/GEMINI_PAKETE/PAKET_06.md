# PAKET 06: Slots, Karten und Seltenheitsformen

**Ziel:** Gegenstands-Slots in sechs Seltenheiten, Index-Karten (normal, gesperrt, neu) und Listenzeilen (normal, gewaehlt, gesperrt).
**Erwartete Bilder:** 3
**Dateinamen (genau so speichern):** `studs_slots_a.png`, `studs_karten_a.png`, `studs_listenzeilen_a.png`
**Referenzbilder zum Hochladen:** keine (nur mein Text)

## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne im Browser gemini.google.com (Du bist dort schon eingeloggt). Klicke links oben auf "Neuer Chat".
2. Hier laedst Du nichts hoch, sondern fuegst nur den Text ein.
3. Kopiere den Text aus dem Block "PROMPT" (alles zwischen den drei Backticks) und fuege ihn in das Textfeld ein. Druecke Enter.
4. Wenn das Bild fertig ist: Mit der Maus auf das Bild gehen, oben rechts auf den Pfeil nach unten (Herunterladen) klicken. Speichere die Datei in den Ordner `C:\Dev\Roblox\ScrapTitan\docs\ui-neubau\studs\eingang\` mit genau dem Dateinamen aus der Liste oben. Bei mehreren Bildern denselben Chat weiterbenutzen, naechsten Prompt einfuegen, Schritt wiederholen.
5. Schreib mir "Paket 06 ist da". Wenn Gemini Text ins Bild schreibt oder den Hintergrund nicht einfarbig macht, kopiere den Satz unter "Wenn es misslingt" in denselben Chat.

## Bild 1: `studs_slots_a.png` (6 Slots 3x2, Seitenverhaeltnis 3:2)

PROMPT:
```
Create ONE image, 3:2 landscape, pure magenta #FF00FF background. A 3 by 2 grid of 6 EMPTY square item slots, each in its own equal cell with generous margin. Every slot is a chamfered square steel frame with a dark inset interior #1B2038 and a DIFFERENT rarity corner marker in the top-left corner plus a colored frame: (1) common: steel #B9C2D6 frame, round rivet marker; (2) rare: blue #4DA3FF frame, diamond marker; (3) epic: violet #BC68FF frame, hexagon marker; (4) legendary: gold #FFD23F frame, eight-tooth gear marker; (5) mythic: red-pink #FF4D6D frame, saw blade marker; (6) secret: pink #FF5CC8 frame, keyhole shield marker. The interiors are empty.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 2: `studs_karten_a.png` (3 Index-Karten, Seitenverhaeltnis 3:2)

PROMPT:
```
Create ONE image, 3:2 landscape, pure magenta #FF00FF background. Three EMPTY portrait trading cards side by side, each 3:4, chamfered corners, steel frame with rivets, with a large empty dark picture window #1B2038 in the upper 65 percent and an empty brass name plate strip in the lower 20 percent. Card 1 NORMAL: full colors. Card 2 LOCKED: all grey-blue #5A5F70, flat, no gloss, picture window shows a dark silhouette-less empty field and a small brass padlock plate in the center. Card 3 NEW: like card 1 but with a gold #FFD23F frame and a small red #FF483E round dot badge at the top-right corner. No text.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 3: `studs_listenzeilen_a.png` (3 Listenzeilen, Seitenverhaeltnis 3:1)

PROMPT:
```
Create ONE image, 3:1 landscape, pure magenta #FF00FF background. Three EMPTY list rows stacked vertically with gaps, each 10 times wider than high, chamfered ends, a small empty round slot (socket) at the left end and a small empty pill-shaped socket at the right end, flat dark interior #1B2038 inside a steel frame. Row 1 NORMAL. Row 2 SELECTED: gold #FFD23F frame, brighter interior. Row 3 LOCKED: grey-blue #5A5F70, flat, no gloss, a tiny brass padlock plate in the left socket. No text.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Annahme-Checkliste (ich messe mit Python, Beweisstufe C)
- Hintergrund #FF00FF (hoechstens 12 je Kanal, mehr als 98 Prozent der Hintergrundpixel); Zellen gleich gross (hoechstens 6 Prozent).
- Anzahl Felder stimmt; kein Text, keine Buchstaben, keine Zahlen im Bild; Licht oben links.
- Jedes Motiv ist ohne Beschriftung eindeutig erkennbar (Sichtpruefung).
- Slots: 6 verschiedene Marker-Silhouetten, Rahmenfarbe je Slot hoechstens 30 je Kanal vom Soll.

## Wenn es misslingt (Folge-Prompt, in denselben Chat)
> Fix: <Fehler>. Keep the layout and colors. Remove all text, letters and numbers. Make all cells exactly the same size. Background exactly flat #FF00FF. Keep the thick dark outline #14100C and light from the top left.
