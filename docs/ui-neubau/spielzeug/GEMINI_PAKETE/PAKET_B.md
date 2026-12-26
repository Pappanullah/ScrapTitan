# PAKET B: Rahmen und Titelleisten je Fensterfarbe (Spielzeug-Stil, 9-Slice)

**Zweck:** Fensterkoerper in sechs Farben, die ich in neun Teile schneide (feste Ecken, gedehnte Mitte), damit sie in jeder Groesse ohne Verzerrung sitzen. Dazu Pop-up-Fenster und Flaechen (Brunnen, Karten, gewaehlte Karten) in vier Seitenverhaeltnissen.
**Erwartete Bilder:** 3
**Dateinamen:** `spielzeug_fenster_a.png`, `spielzeug_popup_a.png`, `spielzeug_flaechen_a.png`
**Speicherort:** `C:\Dev\Roblox\ScrapTitan\docs\ui-neubau\spielzeug\eingang\`
**Referenzbilder:** keine, nur Text. Nichts hochladen.
**Lehre aus Paket A:** Gemini traf Farben, Verlauf und Lippe sehr genau (Abstand 4 bis 9), aber Seitenverhaeltnis (2,55 statt 3,0) und Kontur (4,3 statt 6 Prozent) ungenau. Darum sind die Soll-Werte hier mit Toleranz gemessen: Seitenverhaeltnis plus/minus 20 Prozent, Kontur plus/minus 40 Prozent. Genaue Masse setze ich spaeter selbst im Code.

## So gehst Du vor (hoechstens 5 Schritte)
1. Neuer Chat in gemini.google.com.
2. Prompt von Bild 1 kopieren, absenden, warten.
3. Im selben Chat Prompt 2 und dann Prompt 3 absenden.
4. Alle drei Bilder herunterladen (Pfeil nach unten am Bild).
5. Mir die drei Bilder in einer Nachricht schicken, Reihenfolge 1, 2, 3.

## Bild 1: `spielzeug_fenster_a.png` (6 Fenster, 16:9)

PROMPT:
```
Create ONE image, 16:9 landscape. A grid of 6 EMPTY game windows on pure magenta #FF00FF: 3 columns by 2 rows, all exactly the same size, each window 4:3 (a little wider than high), generous magenta gaps. Each window is built the same way and is completely EMPTY: (1) a thin navy outline #141330 (about 1.5 percent of the window height) around the whole window, (2) inside it a colored frame ring about 4 percent of the window height thick with a soft vertical gradient (light tone at the top, mid tone in the middle, deeper tone at the bottom) and a thin lighter inner edge along the top and left, (3) a title band across the top, in the same colors as the frame, about 17.6 percent of the window height tall, completely smooth with only a vertical gradient and one thin white highlight line along its top edge, (4) a thin navy line, then the window body: a perfectly flat solid deep indigo field #2A3170 with NO pattern, NO texture, NO gradient, NO glossy highlight, NO rivets. The window has small softly rounded outer corners (about 1.5 percent of the window height). No close button, no icon, no text. Window colors for frame and band (light tone, mid tone, deep tone): row 1: red #F86250 #E4422E #8D1F11, orange #FFA341 #F08A1E #955007, violet #C551FD #AC2FE9 #671290. Row 2: blue #41B5FF #1D9DEF #065D94, green #6CDB55 #50C738 #297B19, cyan #74D5FF #55BFED #297393.

STYLE (apply to every image): glossy toy-like cartoon game-UI asset for a bright, colorful mobile Roblox game. Material: smooth inflated glossy plastic and soft rubber, never metal, never rust, never scratches, never rivets. Flat orthographic front view, slightly puffy volume, no perspective. Thick dark navy outline color #141330 around every object, the same thickness on the inside edge and the outside edge. Corners are small and softly rounded, never chamfered. All straight edges are perfectly straight, perfectly horizontal or vertical, with uniform thickness along the whole edge (the frames will be cut into nine slices). Light always comes from the upper left. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO characters, NO icons. Original design: do not imitate any existing game, brand or icon pack.
```

## Bild 2: `spielzeug_popup_a.png` (6 Pop-ups, 16:9)

PROMPT:
```
Create ONE image, 16:9 landscape. A grid of 6 EMPTY small pop-up windows on pure magenta #FF00FF: 3 columns by 2 rows, all exactly the same size, each pop-up square (1:1), generous magenta gaps. Each pop-up is built like a game window but chunkier and friendlier: a thin navy outline #141330 (about 1.5 percent of the height), a colored frame ring about 5 percent of the height thick with a vertical gradient (light tone top, mid tone middle, deep tone bottom), a title band across the top about 22 percent of the height tall, smooth with only a vertical gradient and one thin white highlight line along its top edge, a thin navy line, then a perfectly flat solid light cream field #FFF3D6 as the body with NO pattern, NO texture, NO gradient, NO highlight. Softly rounded outer corners (about 3 percent of the height). Completely empty: no close button, no icon, no text. Colors (light tone, mid tone, deep tone): row 1: gold #FFD240 #F0BE1D #957306, pink #FF78A6 #EB598A #922C4E, lime #A0E85F #86D441 #4E831E. Row 2: red #F86250 #E4422E #8D1F11, cyan #74D5FF #55BFED #297393, violet #C551FD #AC2FE9 #671290.

STYLE (apply to every image): glossy toy-like cartoon game-UI asset for a bright, colorful mobile Roblox game. Material: smooth inflated glossy plastic and soft rubber, never metal, never rust, never scratches, never rivets. Flat orthographic front view, slightly puffy volume, no perspective. Thick dark navy outline color #141330 around every object, the same thickness on the inside edge and the outside edge. Corners are small and softly rounded, never chamfered. All straight edges are perfectly straight, perfectly horizontal or vertical, with uniform thickness along the whole edge (the frames will be cut into nine slices). Light always comes from the upper left. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO characters, NO icons. Original design: do not imitate any existing game, brand or icon pack.
```

## Bild 3: `spielzeug_flaechen_a.png` (12 Flaechen, 16:9)

PROMPT:
```
Create ONE image, 16:9 landscape. A grid of 12 EMPTY flat UI panels on pure magenta #FF00FF: 4 columns by 3 rows, generous magenta gaps, each panel centered in its own equal cell. The four columns are four different shapes: column 1 wide 4:3, column 2 square 1:1, column 3 very wide 3:1, column 4 tall 1:2 (all four fit inside the cell with the same margin). Row 1: DARK WELLS: a very dark navy #1B2250 inset field with a thin navy outline #141330 and a thin lighter inner rim along the bottom and right (it looks pressed in), completely flat inside, no gloss. Row 2: LIGHT CARD PLATES: a flat near-white #F3F6FF field with a thin navy outline #141330 and a thin light gray inner edge, completely flat inside, one thin white highlight line along the top, nothing else. Row 3: SELECTED CARD PLATES: like row 2 but with a thick gold #F0BE1D frame ring (about 6 percent of the shorter side) with a vertical gradient from #FFD240 at the top to #957306 at the bottom, still flat near-white inside. All panels have small softly rounded corners (about 6 percent of the shorter side), perfectly straight edges, and are completely empty.

STYLE (apply to every image): glossy toy-like cartoon game-UI asset for a bright, colorful mobile Roblox game. Material: smooth inflated glossy plastic and soft rubber, never metal, never rust, never scratches, never rivets. Flat orthographic front view, slightly puffy volume, no perspective. Thick dark navy outline color #141330 around every object, the same thickness on the inside edge and the outside edge. Corners are small and softly rounded, never chamfered. All straight edges are perfectly straight, perfectly horizontal or vertical, with uniform thickness along the whole edge (the frames will be cut into nine slices). Light always comes from the upper left. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO characters, NO icons. Original design: do not imitate any existing game, brand or icon pack.
```

## Annahme-Checkliste (ich messe, Beweisstufe C, danach Sichtpruefung)
- Hintergrund #FF00FF, mindestens 98 Prozent des Hintergrunds; Feldzahl 6, 6, 12; gleich grosse Felder (hoechstens 3 Prozent).
- Bild 1: Fenster 4:3 plus/minus 20 Prozent; Titelband 14 bis 22 Prozent der Fensterhoehe; Rahmenring gleich dick links, rechts und unten (hoechstens 25 Prozent Abweichung); Aussenkante gerade (Abweichung der Kante hoechstens 1,5 Prozent der Breite); Fensterkoerper flach (Streuung der Farbe hoechstens 12) und nahe #2A3170 (Abstand hoechstens 25); Frame-Mittelfarbe hoechstens 40 vom Soll.
- Bild 2: Pop-up 1:1 plus/minus 10 Prozent, Band 18 bis 27 Prozent, Koerper flach und nahe #FFF3D6 (Abstand hoechstens 25).
- Bild 3: Seitenverhaeltnisse je Spalte 1,33 / 1,0 / 3,0 / 0,5 (plus/minus 20 Prozent), Brunnen dunkler als 0,25 Helligkeit, Karten heller als 0,90, ausgewaehlte Rahmen goldfarben (Abstand hoechstens 50 von #F0BE1D).
- Kein Text, keine Symbole, kein Metall, keine Nieten, keine Muster im Koerper und im Band.

## Wenn es misslingt (Folge-Prompt, in denselben Chat)
> Fix: <Fehler>. Keep the same layout. Every window must be completely empty (no text, no icon, no close button), with perfectly straight edges of uniform thickness, a smooth title band without any pattern, and a perfectly flat body field without pattern or highlight. Keep the exact hex colors from the first prompt. No metal, no rivets, no chamfered corners. Keep the background flat #FF00FF.
