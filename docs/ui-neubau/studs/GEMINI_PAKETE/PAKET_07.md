# PAKET 07: Hintergruende und Muster

**Ziel:** Kachelbare Flaechen (Rautenblech, Lochblech, Zahnradband, Rost, Sechseckgitter, Warnstreifen) und ein Ladebild ohne Text.
**Erwartete Bilder:** 2
**Dateinamen (genau so speichern):** `studs_muster_a.png`, `studs_ladebild_a.png`
**Referenzbilder zum Hochladen:** keine (nur mein Text)

## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne im Browser gemini.google.com (Du bist dort schon eingeloggt). Klicke links oben auf "Neuer Chat".
2. Hier laedst Du nichts hoch, sondern fuegst nur den Text ein. (Beim Ladebild gibt es keinen magentafarbenen Hintergrund, das ist so gewollt.)
3. Kopiere den Text aus dem Block "PROMPT" (alles zwischen den drei Backticks) und fuege ihn in das Textfeld ein. Druecke Enter.
4. Wenn das Bild fertig ist: Mit der Maus auf das Bild gehen, oben rechts auf den Pfeil nach unten (Herunterladen) klicken. Speichere die Datei in den Ordner `C:\Dev\Roblox\ScrapTitan\docs\ui-neubau\studs\eingang\` mit genau dem Dateinamen aus der Liste oben. Bei mehreren Bildern denselben Chat weiterbenutzen, naechsten Prompt einfuegen, Schritt wiederholen.
5. Schreib mir "Paket 07 ist da". Wenn Gemini Text ins Bild schreibt oder den Hintergrund nicht einfarbig macht, kopiere den Satz unter "Wenn es misslingt" in denselben Chat.

## Bild 1: `studs_muster_a.png` (6 Muster-Kacheln 3x2, Seitenverhaeltnis 3:2)

PROMPT:
```
Create ONE image, 3:2 landscape, pure magenta #FF00FF background. A 3 by 2 grid of 6 equally sized SQUARE pattern tiles with 24 px magenta gap, each tile a flat seamless-looking texture with NO outline and NO bevel (just texture to the tile edges): (1) dark diamond tread plate #1B2038 with raised #2A3158 diamonds, (2) perforated steel sheet with regular round holes on dark #101326, (3) a repeating band of small interlocking gears in dark steel, (4) worn rust brown #8F4A12 metal with subtle scratches, (5) hexagon honeycomb mesh in blue-grey on dark, (6) diagonal warning stripes in gold #FFD23F and dark #14100C. Low contrast so that UI can sit on top, except tile 6.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. The image fills the whole frame, no magenta. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 2: `studs_ladebild_a.png` (Ladebild 16:9 ohne Text)

PROMPT:
```
Create ONE image, 16:9 landscape, filling the whole frame (NO magenta in this one). A cartoon scrapyard at dusk seen from the front: piles of scrap metal, rusty barrels, a crane, and in the middle distance the silhouette of a giant robot made of scrap with two glowing cyan eyes #1EC8FF, a warm orange sky #D9833A fading to deep blue #1B2038 at the top, soft sun rays. Same chunky cartoon style with thick dark outlines #14100C and chamfered shapes. Leave the lower 25 percent calm and darker so a loading bar can sit there later. No text, no logo, no characters from other games.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. The image fills the whole frame, no magenta. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Annahme-Checkliste (ich messe mit Python, Beweisstufe C)
- Hintergrund #FF00FF (hoechstens 12 je Kanal, mehr als 98 Prozent der Hintergrundpixel); Zellen gleich gross (hoechstens 6 Prozent).
- Anzahl Felder stimmt; kein Text, keine Buchstaben, keine Zahlen im Bild; Licht oben links.
- Jedes Motiv ist ohne Beschriftung eindeutig erkennbar (Sichtpruefung).
- Kacheln: Rand ohne Kontur und ohne Fase; Wiederholbarkeit per Python (Kante links gegen Kante rechts, Differenz klein) - sonst spiegele ich die Kachel.
- Ladebild: unteres Viertel ruhiger (Varianz gemessen), keine Schrift.

## Wenn es misslingt (Folge-Prompt, in denselben Chat)
> Fix: <Fehler>. Keep the layout and colors. Remove all text, letters and numbers. Make all cells exactly the same size. Background exactly flat #FF00FF. Keep the thick dark outline #14100C and light from the top left.
