# PAKET 02: Rahmen und Baender je Fensterfarbe

**Ziel:** Fenster-Huelle (9-Slice), Titelbaender in acht Farben mit Kerbe fuer das Zahnrad-Medaillon, Schliessen-Knopf in drei Zustaenden.
**Erwartete Bilder:** 3
**Dateinamen (genau so speichern):** `studs_rahmen_baender_a.png`, `studs_rahmen_fenster_a.png`, `studs_rahmen_x_knopf_a.png`
**Referenzbilder zum Hochladen:** optional, hilft bei Konturstaerke und Glanz: `C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\00_eigene-vorlagen\zellen\02_daily-rewards.png` (nur zum ERSTEN Bild, nur als Stimmungsvorlage)

## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne im Browser gemini.google.com (Du bist dort schon eingeloggt). Klicke links oben auf "Neuer Chat".
2. Klicke im Textfeld auf das Plus-Zeichen, waehle "Dateien hochladen" und waehle `docs\ui-referenzen\00_eigene-vorlagen\zellen\02_daily-rewards.png` (nur beim Bild 1; bei Bild 2 und 3 nichts hochladen). Fuege VOR dem Prompt bei Bild 1 diesen Satz ein: "The attached image is only a mood reference for outline thickness and the glossy top highlight. Do NOT copy its layout, colors, shapes, icons or text."
3. Kopiere den Text aus dem Block "PROMPT" (alles zwischen den drei Backticks) und fuege ihn in das Textfeld ein. Druecke Enter.
4. Wenn das Bild fertig ist: Mit der Maus auf das Bild gehen, oben rechts auf den Pfeil nach unten (Herunterladen) klicken. Speichere die Datei in den Ordner `C:\Dev\Roblox\ScrapTitan\docs\ui-neubau\studs\eingang\` und gib ihr genau den Dateinamen aus der Liste oben. Bei mehreren Bildern im selben Chat den naechsten Prompt einfuegen und das Gleiche wiederholen.
5. Schreib mir "Paket 02 ist da". Wenn Gemini ein Bild ablehnt oder Text ins Bild schreibt, kopiere den Satz unter "Wenn es misslingt" und schicke ihn in denselben Chat.

## Bild 1: `studs_rahmen_baender_a.png` (8 Titelbaender untereinander, Seitenverhaeltnis 3:4)

PROMPT:
```
Create ONE image, portrait 3:4. It contains EIGHT horizontal window title bands stacked vertically with 28 px of pure magenta #FF00FF between them, each band 8 times wider than high, all exactly the same size and shape, centered, filling about 90 percent of the image width. Each band is a riveted metal strip: top corners chamfered at 45 degrees, thick dark outline, a half-circular notch cut into the LEFT end (the notch is empty magenta, about as high as the band, so a round medallion can overlap it later), a row of small round rivets along the bottom edge, a thin darker lip at the bottom, the glossy top highlight, and very subtle diamond tread texture at 8 percent opacity. Do NOT put any symbol, icon or button on the bands, keep them empty. The eight colors, top to bottom: (1) copper #D9833A, (2) cyan #1EC8FF, (3) steel blue #4B7BC8, (4) brass #E3B04B, (5) signal red #FF483E, (6) violet #BC68FF, (7) green #43D959, (8) steel gray #8A96AE.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 2: `studs_rahmen_fenster_a.png` (4 leere Fensterkoerper, Seitenverhaeltnis 4:3)

PROMPT:
```
Create ONE image, 4:3 landscape. A 2 by 2 grid of 4 EMPTY window bodies on pure magenta #FF00FF, each in its own equal cell with generous margin. All four have the same construction: a thick steel frame with a thick dark outer outline, chamfered 45-degree corners, a thin light inner edge on the top and left, four round rivets one near each corner, and a flat dark interior #1B2038 with a very subtle diamond tread texture at 10 percent opacity. Frame edges must be perfectly straight with uniform thickness, so the frame can be cut into nine slices. Variants: (1) large main window 4:3 with a steel-gray empty title band on top (no notch needed), (2) small square dialog window with a steel-gray title band, (3) tall narrow side panel without band, (4) small card frame without band, just frame and interior. The interior of every window is empty.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 3: `studs_rahmen_x_knopf_a.png` (3 Schliessen-Knoepfe, Seitenverhaeltnis 3:1)

PROMPT:
```
Create ONE image, 3:1 landscape. Three square close buttons side by side on pure magenta #FF00FF, equal size, with generous space between. Each button is a chamfered square red plate #FF483E with thick dark outline, glossy top highlight, and a bold white cross made of two crossing bars (a plain geometric cross mark, not a letter) in the center with a thin dark outline. State 1 NORMAL: standard look. State 2 PRESSED: darker red #D8352C, sits 4 px lower, no gloss, shadow smaller. State 3 LOCKED: desaturated gray-red #6B5A5A, no gloss, cross at 50 percent opacity.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Annahme-Checkliste (ich messe mit Python, Beweisstufe C)
- Hintergrund #FF00FF (Abweichung hoechstens 12 je Kanal, mehr als 98 Prozent der Hintergrundpixel).
- Baender: genau 8, gleich gross (hoechstens 3 Prozent), Breite zu Hoehe 8:1 (plus/minus 15 Prozent), Kerbe links vorhanden (magenta Flaeche am linken Rand, die in das Band hineinragt), Mittelfarbe je Band hoechstens 30 pro Kanal von Soll.
- Fensterkoerper: 4 Stueck, Rahmendicke ueberall gleich (Messung entlang der vier Kanten, Abweichung hoechstens 15 Prozent), Innenflaeche Mittelfarbe nahe #1B2038 (hoechstens 25 pro Kanal).
- X-Knoepfe: 3 gleich gross, Zustand 2 dunkler als Zustand 1, Zustand 3 weniger gesaettigt.
- Kein Text, keine Buchstaben, keine Zahlen, kein Symbol auf den Baendern.

## Wenn es misslingt (Folge-Prompt, in denselben Chat)
> Fix: <Fehler>. Keep the layout and colors, but make the frame edges perfectly straight with equal thickness, remove any text, symbols or icons from the title bands, and keep the background exactly flat #FF00FF. The left notch in each title band must be an empty half-circle cut.