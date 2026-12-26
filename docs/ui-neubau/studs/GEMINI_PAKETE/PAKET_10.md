# PAKET 10: Querformat-Karten und Schild-Zustaende

**Ziel:** (1) Karten im Querformat fuer die acht Titel im Stil-Fenster und aehnliche breite Karten (normal, gewaehlt, gesperrt). (2) Hochkant-Karten wie `karte_01`, aber mit dem goldenen Schild unten in vier Zustaenden, damit Talente und Dock-Karten ihren Zustand an der Farbe des Schilds zeigen (bereit gruen, gesperrt grau, erledigt Stahl).
**Erwartete Bilder:** 2
**Dateinamen (genau so speichern):** `studs_karten_quer_a.png`, `studs_karte_schild_a.png`
**Referenzbilder zum Hochladen:** keine (nur mein Text). Wenn Du Gemini die vorhandene Karte als Stimmung zeigen willst, nimm nur `docs\ui-neubau\studs\eingang\studs_karten_a.png` (das hat Gemini selbst erzeugt), NIE Bilder aus `001_studs-ui-pack-2`.

## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne im Browser gemini.google.com (Du bist dort schon eingeloggt). Klicke links oben auf "Neuer Chat".
2. Hier laedst Du nichts hoch, sondern fuegst nur den Text ein.
3. Kopiere den Text aus dem Block "PROMPT" von Bild 1 (alles zwischen den drei Backticks) und fuege ihn in das Textfeld ein. Druecke Enter.
4. Wenn das Bild fertig ist: Mit der Maus auf das Bild gehen, oben rechts auf den Pfeil nach unten (Herunterladen) klicken. Speichere die Datei in den Ordner `C:\Dev\Roblox\ScrapTitan\docs\ui-neubau\studs\eingang\` mit genau dem Dateinamen aus der Liste oben. Dann im selben Chat den Prompt von Bild 2 einfuegen und das Gleiche wiederholen.
5. Schreib mir "Paket 10 ist da". Wenn Gemini Text ins Bild schreibt oder die Groessen nicht passen, kopiere den Satz unter "Wenn es misslingt" und schicke ihn in denselben Chat.

## Bild 1: `studs_karten_quer_a.png` (3 Querformat-Karten, Seitenverhaeltnis 3:2)

PROMPT:
```
Create ONE image, 3:2 landscape, pure magenta #FF00FF background. Three EMPTY landscape cards stacked vertically with generous gaps, each exactly 6:5 (a little wider than high), identical size, chamfered 45-degree corners, steel frame with rivets and a thick dark outline, a flat dark interior field #1B2038 filling about 62 percent of the height in the upper part, and below it a wide empty brass plate strip (about 24 percent of the height, almost the full width of the card, with a rivet at each end) for a button. Frame edges perfectly straight and uniformly thick. Card 1 NORMAL: full colors. Card 2 SELECTED: gold #FFD23F frame, slightly brighter interior. Card 3 LOCKED: everything grey-blue #5A5F70, flat, no gloss, the brass strip dull grey. All three are completely empty: no text, no icon, no padlock.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Bild 2: `studs_karte_schild_a.png` (4 Hochkant-Karten, Seitenverhaeltnis 4:3)

PROMPT:
```
Create ONE image, 4:3 landscape, pure magenta #FF00FF background. Four EMPTY portrait cards in a row, each exactly 5:7, identical size, generous gaps, chamfered 45-degree corners, light steel frame with copper side tabs and brass corner plates, a flat dark interior field #1B2038 filling the upper 73 percent, and below it ONE wide empty plate strip (about 10 percent of the height, almost the full width, with a rivet at each end). The four cards are identical in every detail except the color of the plate strip: card 1 READY: green #43D959 plate with glossy top highlight. Card 2 NORMAL: brass gold #E3B04B plate. Card 3 LOCKED: dull grey-blue #5A5F70 plate, flat, no gloss, and the whole card slightly desaturated. Card 4 DONE: flat steel gray #8C97B0 plate with a thin lighter inner edge. All cards are completely empty: no text, no icon.

STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters.
```

## Annahme-Checkliste (ich messe mit Python, Beweisstufe C)
- Hintergrund #FF00FF (hoechstens 12 je Kanal, mehr als 98 Prozent).
- Bild 1: genau 3 Felder, gleich gross (hoechstens 3 Prozent), Breite zu Hoehe 1,2:1 (plus/minus 12 Prozent), Innenfeld #1B2038 (hoechstens 20 je Kanal), Rahmenfarbe von Karte 2 gold, Karte 3 Saettigung unter 35 Prozent der normalen.
- Bild 2: genau 4 Felder, gleich gross (hoechstens 3 Prozent), Breite zu Hoehe 5:7 (plus/minus 10 Prozent); Schild-Mittelfarben gruen, gold, grau-blau, stahlgrau (Farbabstand zur Soll-Farbe hoechstens 40); Schild-Ort in allen vier gleich (hoechstens 2 Prozent Abweichung).
- Kein Text, keine Symbole, keine Zahlen.

## Wenn es misslingt (Folge-Prompt, in denselben Chat)
> Fix: <Fehler>. All cards in the image must be exactly the same size, perfectly empty (no text, no icon, no padlock), with straight frame edges of uniform thickness. In image 2 only the color of the lower plate strip may differ between the four cards. Keep the background flat #FF00FF.
