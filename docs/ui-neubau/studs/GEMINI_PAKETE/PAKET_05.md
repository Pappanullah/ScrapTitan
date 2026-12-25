# PAKET 05: Leisten und Pillen (Gesundheit, Schild, XP, Kombo, Boss, Tabs)

**Ziel:** Leisten-Rinne (leer) und Fuellung getrennt, damit ich die Fuellung in Roblox per Groesse oder UIGradient laufen lasse; dazu Tabs.
**Erwartete Bilder:** 2
**Dateinamen (genau so speichern):** `studs_leisten_a.png`, `studs_tabs_a.png`
**Referenzbilder zum Hochladen:** keine (nur mein Text)

## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne im Browser gemini.google.com (Du bist dort schon eingeloggt). Klicke links oben auf "Neuer Chat".
2. Hier laedst Du nichts hoch, sondern fuegst nur den Text ein.
3. Kopiere den Text aus dem Block "PROMPT" (alles zwischen den drei Backticks) und fuege ihn in das Textfeld ein. Druecke Enter.
4. Wenn das Bild fertig ist: Mit der Maus auf das Bild gehen, oben rechts auf den Pfeil nach unten (Herunterladen) klicken. Speichere die Datei in den Ordner `C:\Dev\Roblox\ScrapTitan\docs\ui-neubau\studs\eingang\` mit genau dem Dateinamen aus der Liste oben. Bei mehreren Bildern denselben Chat weiterbenutzen, naechsten Prompt einfuegen, Schritt wiederholen.
5. Schreib mir "Paket 05 ist da". Wenn Gemini Text ins Bild schreibt oder den Hintergrund nicht einfarbig macht, kopiere den Satz unter "Wenn es misslingt" in denselben Chat.

## Bild 1: `studs_leisten_a.png` (5 Leisten je Rinne und Fuellung, Seitenverhaeltnis 3:4)

PROMPT:
```
Create ONE image, portrait 3:4, pure magenta #FF00FF background. It shows FIVE stacked bar pairs, one pair per row, with 28 px magenta between rows. Each row has TWO strips of exactly the same size (12 times wider than high), placed one above the other with 10 px gap: the TOP strip is an EMPTY TROUGH (dark inset channel #101326 inside a steel frame with chamfered ends, rivets at both ends), the BOTTOM strip is the FULL FILL (a glossy colored bar with chamfered ends, same outer size, with a thin light lip on top). Rows top to bottom and fill colors: (1) health green #43D959, (2) shield cyan #1EC8FF, (3) experience gold #FFD23F, (4) combo copper #D9833A, (5) boss red #FF483E (this row's strips are 1.5 times thicker). No icons on the bars.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 2: `studs_tabs_a.png` (6 Tabs, Seitenverhaeltnis 3:1)

PROMPT:
```
Create ONE image, 3:1 landscape, pure magenta #FF00FF background. A 3 by 2 grid of 6 EMPTY tabs, each 3 times wider than high with chamfered TOP corners and flat bottom. Top row is the ACTIVE state (bright, raised, glossy): copper #D9833A, cyan #1EC8FF, violet #BC68FF. Bottom row is the INACTIVE state (same three colors but desaturated and darker, flat, no gloss, slightly lower). All tabs empty, no text, no icon.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Annahme-Checkliste (ich messe mit Python, Beweisstufe C)
- Hintergrund #FF00FF (hoechstens 12 je Kanal, mehr als 98 Prozent der Hintergrundpixel); Zellen gleich gross (hoechstens 6 Prozent).
- Anzahl Felder stimmt; kein Text, keine Buchstaben, keine Zahlen im Bild; Licht oben links.
- Jedes Motiv ist ohne Beschriftung eindeutig erkennbar (Sichtpruefung).
- Leisten: Rinne und Fuellung je Zeile gleich gross (hoechstens 3 Prozent), Verhaeltnis ca. 12:1 (plus/minus 25 Prozent), Fuellfarbe je Zeile hoechstens 30 je Kanal vom Soll.
- Tabs: aktiv heller und mit Glanz, inaktiv entsaettigt.

## Wenn es misslingt (Folge-Prompt, in denselben Chat)
> Fix: <Fehler>. Keep the layout and colors. Remove all text, letters and numbers. Make all cells exactly the same size. Background exactly flat #FF00FF. Keep the thick dark outline #14100C and light from the top left.
