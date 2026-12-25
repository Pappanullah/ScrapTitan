# PAKET 03: Knoepfe und Plaketten (normal, gedrueckt, gesperrt, erledigt)

**Ziel:** Knopfkoerper in fuenf Farben und vier Zustaenden sowie Plaketten (Zahlen-Pille, Etikett, Medaillon). Alle ohne Beschriftung und ohne Symbol.
**Erwartete Bilder:** 2
**Dateinamen (genau so speichern):** `studs_knopf_grid_a.png`, `studs_plakette_grid_a.png`
**Referenzbilder zum Hochladen:** optional, nur zum Bild 1: `C:\Dev\Roblox\ScrapTitan\docs\ui-referenzen\00_eigene-vorlagen\zellen\02_daily-rewards.png` (Claim-Knopf als Stimmung fuer Glanz)

## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne im Browser gemini.google.com (Du bist dort schon eingeloggt). Klicke links oben auf "Neuer Chat".
2. Klicke im Textfeld auf das Plus-Zeichen, waehle "Dateien hochladen" und waehle `docs\ui-referenzen\00_eigene-vorlagen\zellen\02_daily-rewards.png` (nur bei Bild 1). Fuege VOR dem Prompt diesen Satz ein: "The attached image is only a mood reference for the glossy top highlight on buttons. Do NOT copy its layout, colors, shapes, icons or text."
3. Kopiere den Text aus dem Block "PROMPT" (alles zwischen den drei Backticks) und fuege ihn in das Textfeld ein. Druecke Enter.
4. Wenn das Bild fertig ist: Mit der Maus auf das Bild gehen, oben rechts auf den Pfeil nach unten (Herunterladen) klicken. Speichere die Datei in den Ordner `C:\Dev\Roblox\ScrapTitan\docs\ui-neubau\studs\eingang\` und gib ihr genau den Dateinamen aus der Liste oben. Bei mehreren Bildern im selben Chat den naechsten Prompt einfuegen und das Gleiche wiederholen.
5. Schreib mir "Paket 03 ist da". Wenn Gemini ein Bild ablehnt oder Text ins Bild schreibt, kopiere den Satz unter "Wenn es misslingt" und schicke ihn in denselben Chat.

## Bild 1: `studs_knopf_grid_a.png` (4 Zustaende x 5 Farben, Seitenverhaeltnis 16:9)

PROMPT:
```
Create ONE image, 16:9 landscape. A clean grid of buttons on pure magenta #FF00FF: 4 columns by 5 rows, 20 buttons, all exactly the same size, shape 3 times wider than high (wide chamfered plate), generous magenta gaps. Each button is EMPTY: no text, no icon. Columns left to right are STATES: (1) NORMAL: full-color vertical gradient, glossy top highlight, thick dark outline, 4 px dark lip underneath. (2) PRESSED: 10 percent darker, no gloss, lip only 1 px, whole button 3 px lower. (3) LOCKED: desaturated dark gray-blue #5A5F70 version of the row color tint, no gloss, no lip highlight. (4) DONE: flat steel gray #8C97B0 with no gloss and a thin lighter inner edge. Rows top to bottom are COLORS for the normal state: (1) green #43D959, (2) violet #BC68FF, (3) gold #FFD23F, (4) red #FF483E, (5) steel gray #8A96AE. In the LOCKED and DONE columns all five rows look similar but keep a faint tint of the row color.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 2: `studs_plakette_grid_a.png` (12 Plaketten, Seitenverhaeltnis 4:3)

PROMPT:
```
Create ONE image, 4:3 landscape. A 4 by 3 grid of 12 EMPTY badges on pure magenta #FF00FF, equal cells, generous gaps. Row 1: four NUMBER PILLS (2.5 times wider than high): a dark inset plate #101326 with a thick colored rim in gold #FFD23F, green #43D959, cyan #1EC8FF, violet #BC68FF, chamfered ends. Row 2: four TAG LABELS shaped like a flag with a V-notch cut into the right end, in copper #D9833A, brass #E3B04B, red #FF483E, steel #8A96AE, with a small round rivet hole near the left end. Row 3: four round MEDALLIONS with a gear-toothed outer ring (12 teeth) and a flat center disc, in copper, brass, steel and violet, glossy top highlight. All badges are EMPTY with no text and no icon.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Annahme-Checkliste (ich messe mit Python, Beweisstufe C)
- Hintergrund #FF00FF (hoechstens 12 je Kanal, mehr als 98 Prozent).
- Knopfraster: 20 Felder, alle gleich gross (hoechstens 3 Prozent), Breite zu Hoehe 3:1 (plus/minus 15 Prozent).
- Zustandsregeln messbar: Helligkeit gedrueckt kleiner als normal (mindestens 6 Prozent), gesperrt Saettigung kleiner als 35 Prozent der normalen, erledigt Saettigung kleiner als 30 Prozent, Glanz (hellste 20 Prozent der oberen Zeile) nur bei normal.
- Plaketten: 12 Stueck, Zahlen-Pillen 2,5:1 (plus/minus 20 Prozent), Medaillons rund (Hoehe gleich Breite plus/minus 5 Prozent).
- Kein Text, keine Symbole, keine Zahlen.

## Wenn es misslingt (Folge-Prompt, in denselben Chat)
> Fix: <Fehler>. All buttons must be exactly the same size, perfectly empty (no text, no icon), with the pressed state darker and lower, the locked state desaturated gray, the done state flat steel gray. Keep the background flat #FF00FF.