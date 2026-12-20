# Erzeugt docs/ui-neubau/03_gemini/*.md aus der UI-Bibel (docs/ui-neubau/02_bibel/UI_BIBEL.md).
# Aufruf: python3 -X utf8 tools/ui_prompts_bauen.py
# Prompt-Texte sind Englisch (Bildmodelle), Erklaerungen Deutsch. Keine Marken, Spiele, Studios, Kuenstler.
import os

OUT = "docs/ui-neubau/03_gemini/"
os.makedirs(OUT, exist_ok=True)

STYLE_LOCK = (
    "STYLE LOCK: chunky toy-like scrapyard game UI art, bright and friendly. "
    "Outer outline: very dark navy #0E111E, 6 px at 512 px canvas (about 1.2 percent of the shorter side), same weight on every shape. "
    "Inner highlight: 2 px white line at 35 percent opacity along the top edge of every shape. "
    "Light comes from the top-left; every shape has a soft lighter top and a darker bottom lip 4 percent of its height. "
    "Corner radius about 14 percent of the shorter side of each shape. "
    "Materials: glossy colored plastic with small copper #D9833A and brass #E3B04B rivets, bolts or gear details as accents. "
    "Flat vector-like shading with 2 to 3 tones per color plus one white specular dot, no photorealism, no noise. "
    "Palette only: white #FFFFFF, soft blue-grey #C4CEE8, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, dark navy #0E111E to #2C365F, copper #D9833A, brass #E3B04B."
)

REF = ("Use the attached reference sheet ONLY for rendering quality, proportions and layering logic. "
       "Do not copy any shapes, characters, logos or text from it. Keep identical line weight, identical palette, "
       "identical light direction from top-left and identical corner radius ratio across all outputs.")

NEG = ("NEGATIVE: no text unless requested, no watermark, no signature, no logos, no real brands, no copyrighted characters, "
       "no photorealism, no 3D render look, no gradients outside the palette, no white halo around edges, "
       "no checkerboard pattern, no magenta or pink inside the artwork, no cropped edges, no blur, no noise, no extra elements, "
       "no hands or people unless requested, no emoji, no operating-system or game interface chrome, "
       "no unreadable pseudo-text, no mirrored or warped symbols.")

OUTFMT = "OUTPUT: one PNG, sRGB, a perfectly flat, solid pure magenta background (#FF00FF) with no texture, no gradient, no noise, no shadow on the background and no glow outside the shapes, {canvas}, 4 px safe margin on every side. Never use magenta or pink inside the artwork itself."

CHECK = [
    "Maße stimmen mit der Angabe überein?",
    "Hintergrund wirklich einfarbig pink (#FF00FF), ohne Muster?",
    "Keine Textreste, keine Buchstaben im Bild (außer verlangt)?",
    "Kontur gleich dick wie im Stilblatt?",
    "Nur Farben aus der Palette?",
    "Bei 32 px Höhe noch erkennbar?",
    "Kein fremdes Logo, keine bekannte Figur?",
    "Rahmen: lässt sich als 9-Slice dehnen (Mitte leer, Ecken gleich)?",
]


def prompt(role, subject, canvas, palette_note, details, avoid, name, extra=""):
    return f"""### {name}
**Dateiname zum Speichern:** `{name}.png`  |  **Maße:** {canvas}

```
[ROLE] You are a senior game UI artist drawing production-ready interface art for a children's game.
[STYLE LOCK] {STYLE_LOCK}
{REF}
[SUBJECT] {subject}
[COMPOSITION & CANVAS] {canvas}. {extra}Centered, symmetric unless stated, 4 px safe margin, perfectly flat solid pure magenta #FF00FF background.
[PALETTE (HEX)] {palette_note}
[LINEWORK & LIGHT] Outline #0E111E 6 px at 512 px; inner top highlight 2 px white 35 percent; light from top-left; bottom lip 4 percent.
[DETAILS TO INCLUDE] {details}
[DETAILS TO AVOID] {avoid}
[OUTPUT FORMAT] {OUTFMT.format(canvas=canvas)}
[NEGATIVE PROMPT] {NEG}
```
"""


def sheet(role, subject_list, cols, rows, cell, name, palette_note, details):
    n = cols * rows
    items = "; ".join(f"{i+1}. {s}" for i, s in enumerate(subject_list))
    canvas = f"{cols*cell}x{rows*cell} px"
    return f"""### {name} (Raster-Sheet)
**Dateiname:** `{name}.png` | **Maße:** {canvas} | **Raster:** {cols} Spalten x {rows} Zeilen, Zelle {cell}x{cell}
Danach das Blatt in {n} Einzelbilder schneiden (Zelle fuer Zelle).

```
[ROLE] You are a senior game UI artist drawing a consistent icon sheet for a children's game.
[STYLE LOCK] {STYLE_LOCK}
{REF}
[SUBJECT] A sheet of exactly {len(subject_list)} icons, arranged in a {rows} rows x {cols} columns grid, equal cell size {cell}x{cell} px, identical scale, identical margins, no labels. In reading order (left to right, top to bottom): {items}.
[COMPOSITION & CANVAS] {canvas}, each icon centered in its cell, fills 80 percent of the cell, 10 percent empty margin on every side, perfectly flat solid pure magenta #FF00FF background.
[PALETTE (HEX)] {palette_note}
[LINEWORK & LIGHT] Outline color is a very dark shade of each icon's main color (not pure black), 6 to 8 percent of icon size, one white specular highlight top-left, 2 to 3 tones per color, seen slightly from above.
[DETAILS TO INCLUDE] {details}
[DETAILS TO AVOID] letters, numbers, drop shadows on the ground, borders between cells, any icon repeated, any known brand symbol.
[OUTPUT FORMAT] {OUTFMT.format(canvas=canvas)} Exactly {len(subject_list)} icons.
[NEGATIVE PROMPT] {NEG}
```
"""


def header(title, zweck, reihenfolge, upload):
    return f"""# {title}
**Zweck:** {zweck}
**Reihenfolge:** {reihenfolge}
**Hochladen in Gemini:** {upload}
**Regel:** Immer im selben Chat bleiben (Stilkonstanz). Passt ein Ergebnis nicht: "Variation 2" schreiben. Höchstens 3 Runden je Motiv, danach in `24_QUALITAETSPRUEFUNG.md` unter "Abweichungen" eintragen.
**Ergebnisprüfung je Bild (Ja/Nein):** siehe `24_QUALITAETSPRUEFUNG.md`.

"""


def write(name, text):
    with open(OUT + name, "w", encoding="utf-8") as f:
        f.write(text)


# ---------------------------------------------------------------- 00
write("00_ANLEITUNG.md", """# 00 Anleitung (höchstens 5 Schritte)
1. **Gemini öffnen** (gemini.google.com) und einen **neuen Chat** starten. In diesem Chat bleiben, bis das Paket fertig ist.
2. **Referenzsammlung hochladen:** die Bilder aus `03_REFERENZBLATT_ANLEITUNG.md` (6 bis 10 Dateien) in den Chat ziehen.
3. **Master-Prompt einfügen:** den Block aus `01_STIL_ANKER.md` kopieren, abschicken, erst weitermachen wenn Gemini bestätigt.
4. **Einzel-Prompt einfügen:** aus den Dateien 10 bis 23 einen Prompt-Block (zwischen den ```-Zeichen) kopieren und abschicken.
5. **Bild speichern:** Ergebnis als PNG herunterladen und unter dem genannten Dateinamen in `docs/ui-neubau/04_ergebnisse/<bereich>/` legen. Dann Claude sagen: "Ergebnisse liegen da".

**Hinweise:** Gemini hat Tageslimits für Bilder. Ist das Limit erreicht, morgen weitermachen; die Reihenfolge der Dateien ist nach Wichtigkeit (zuerst Stilblatt, Rahmen, Knöpfe). Keine Bezahlfunktion nötig. Nichts hochladen zu Roblox, bevor Du es mir erlaubst.
**Zuerst:** `03_REFERENZBLATT_ANLEITUNG.md` Schritt 1 (Stilblatt erzeugen und von Dir abnehmen lassen). Ohne abgenommenes Stilblatt keine weiteren Prompts.
""")

# ---------------------------------------------------------------- 01
write("01_STIL_ANKER.md", f"""# 01 Master-Prompt (Stil-Anker)
**Zweck:** legt den Stil für das ganze Paket fest. Einmal am Anfang des Chats abschicken.
**Hochladen:** zuerst die Referenzbilder (siehe 03).

## Master-Prompt (kopieren)
```
You will create game UI art for a children's scrapyard game. Memorize the following style and apply it to every later request in this chat without exceptions.
{STYLE_LOCK}
{REF}
Confirm with the single word READY and a list of the 12 palette colors. Do not generate images yet.
```

## Der feste Satz, der in JEDEN Einzel-Prompt kopiert wird
```
{STYLE_LOCK}
```

## Messwerte, auf die Gemini sich beziehen soll (aus der UI-Bibel)
- Kontur dunkel #0E111E, 6 px bei 512 px Kantenlänge (ca. 1,2 %).
- Innenglanz 2 px weiß 35 % oben.
- Eckenradius ca. 14 % der kürzeren Seite.
- Licht von oben links, dunkle Lippe unten 4 % der Höhe.
- 4 Schichten je Rahmen: Außenkontur, Farbrand, helle Innenkante, Glanz.
""")

# ---------------------------------------------------------------- 02
write("02_NEGATIV.md", f"""# 02 Pflicht-Negativliste
In JEDEN Prompt am Ende einfügen (in den Einzel-Prompts schon enthalten).
```
{NEG}
```
Zusätzlich verboten in allen Prompts: Namen fremder Spiele, Studios, Künstler, Marken, Franchises, auch nicht als "im Stil von". Stile werden nur durch Form, Farbe, Material, Licht und Linie beschrieben.
""")

# ---------------------------------------------------------------- 03
write("03_REFERENZBLATT_ANLEITUNG.md", """# 03 Referenzblatt und eigenes Stilblatt
## Welche Bilder Du hochlädst (6 bis 10, nur als Qualitäts-Vorbild; Gemini soll nichts kopieren)
| Gruppe | Datei |
|---|---|
| Rahmen/Fenster | `docs/ui-referenzen/009_bright-simulator-ui-kit/slide_01.jpg` |
| Rahmen/Fenster | `docs/ui-referenzen/001_studs-ui-pack-2/slide_02.jpg` |
| Knöpfe (3 Zustände) | `docs/ui-referenzen/013_ultra-ui-pack/slide_01.jpg` |
| Icons | `docs/ui-referenzen/012_guesster-icon-pack/slide_02.jpg` |
| Karten/Seltenheit | `docs/ui-referenzen/003_anime-ui-pack-24-screens/slide_03.jpg` |
| Inventar/Handel | `docs/ui-referenzen/005_pet-simulator-ui-pack-28-menus/slide_03.jpg` |
| Geschenke/Timer | `docs/ui-referenzen/008_stud-retention-rewards-suite/slide_01.jpg` |
| Index/Fortschritt | `docs/ui-referenzen/004_simulator-ui-frame-set/slide_03.jpg` |
Hinweis: Das sind Studienbilder fremder Hersteller. Sie dienen nur als Qualitätsvorbild im Chat; kein Motiv, keine Form daraus ins Spiel übernehmen.

## Ablauf Stilblatt
1. **Stilblatt erzeugen:** Master-Prompt (01) senden, dann diesen Prompt:
```
Create one style sheet, 2048x1024 px, perfectly flat solid #FF00FF background, showing in two rows exactly: row 1 = a medium window frame with title band, a close button, a primary green button, a secondary cyan button, a violet premium button, a red danger button; row 2 = a gear icon, a coin icon, a gem icon, a crate icon, a bolt icon, a key icon, a progress bar half full, a rarity card frame. All pieces equal weight, same outline, same light. No text.
```
2. **Von Dir abnehmen lassen:** Du sagst "ok" oder was falsch ist (zu dünn, zu dunkel ...). Bis zu 3 Runden.
3. **Als Anker mitgeben:** Das abgenommene Stilblatt als `04_ergebnisse/00_stilblatt/UI_Stil_Stilblatt_01_2048.png` speichern und bei jedem neuen Chat zusätzlich hochladen.
""")

# ---------------------------------------------------------------- 10 Rahmen
frames = [
    ("Fenster klein", "empty window frame, small, with title band on top and empty inner panel, 9-slice friendly", "420x300 px", "Inner panel flat #2C365F, frame color amber #FFB020 band"),
    ("Fenster mittel", "empty window frame, medium, title band on top, empty inner panel, 9-slice friendly", "640x420 px", "Inner panel #2C365F, band amber #FFB020"),
    ("Fenster gross", "empty window frame, large, title band on top, empty inner panel, 9-slice friendly", "860x540 px", "Inner panel #2C365F, band amber #FFB020"),
    ("Titelband Amber", "horizontal title band, amber #FFB020 with diagonal warning-stripe edge on the bottom, left end with empty round socket for an icon", "640x80 px", "amber"),
    ("Titelband Gruen", "title band green #43D959, same construction", "640x80 px", "green"),
    ("Titelband Cyan", "title band cyan #1EC8FF, same construction", "640x80 px", "cyan"),
    ("Titelband Violett", "title band violet #BC68FF, same construction", "640x80 px", "violet"),
    ("Titelband Rot", "title band red #FF483E, same construction", "640x80 px", "red"),
    ("Schliessen Normal", "square close button, red #FF483E, with a bold white X drawn as two thick crossing bars (a drawn symbol, not a letter), rivet in each corner", "128x128 px", "red, white"),
    ("Schliessen Hover", "same close button but 12 percent lighter red and slightly larger glow", "128x128 px", "lighter red"),
    ("Schliessen Gedrueckt", "same close button pressed: 10 percent darker, bottom lip removed, shifted down 4 px", "128x128 px", "darker red"),
    ("Fussleiste", "empty footer bar for a window, dark navy #2C365F with a thin copper top edge, 9-slice friendly", "640x72 px", "navy, copper"),
    ("Dialog-Rahmen", "small confirm-dialog frame, centered, empty inside, bolts in corners", "400x260 px", "navy, brass"),
    ("Tooltip-Rahmen", "small speech-bubble style tooltip frame with a short pointer at the bottom center, empty inside", "256x128 px", "navy, white edge"),
    ("Toast Erfolg", "wide toast plate, green #43D959, left round socket for an icon, empty text area", "512x96 px", "green"),
    ("Toast Info", "toast plate cyan #1EC8FF, same construction", "512x96 px", "cyan"),
    ("Toast Warnung", "toast plate amber #FFB020 with hazard stripe on the left edge", "512x96 px", "amber"),
    ("Toast Fehler", "toast plate red #FF483E, same construction", "512x96 px", "red"),
    ("Toast Belohnung", "toast plate gold #FFD23F with small star-shaped sparkle shapes (drawn, no text) at the corners", "512x96 px", "gold"),
    ("Banner Event", "wide event banner ribbon, gold, with folded ends, empty center", "1024x160 px", "gold, amber"),
    ("Banner Boss", "wide boss banner ribbon, red, with jagged gear-teeth edge top and bottom, empty center", "1024x160 px", "red, dark navy"),
    ("Banner Sieg", "victory banner ribbon, green and gold, folded ends, empty center", "1024x160 px", "green, gold"),
    ("Banner Niederlage", "defeat banner ribbon, dark violet with cracked edge, empty center", "1024x160 px", "violet, navy"),
    ("Ueberschrift-Schild", "hanging sign plate on two short chains, empty face for a title", "512x160 px", "amber, steel"),
    ("Banderole", "small curved ribbon label, empty, for rank titles", "384x96 px", "cyan, white"),
    ("Trennlinie", "horizontal divider line with a gear in the middle and rivets at both ends", "512x32 px", "copper, brass"),
    ("Ecke Niete", "single corner ornament: round brass rivet on a small copper plate", "128x128 px", "brass, copper"),
    ("Ecke Zahnrad", "single corner ornament: small gear, half hidden behind the corner", "128x128 px", "steel, brass"),
    ("Ecke Schraube", "single corner ornament: slotted bolt head on a square plate", "128x128 px", "steel, brass"),
    ("Warnstreifen-Rand", "tileable horizontal border of diagonal yellow #FFD23F and dark navy #0E111E stripes, 32 px high", "256x32 px", "yellow, navy"),
    ("Scrollleiste", "vertical scroll bar: groove track plus separate round-capped handle, two layers side by side", "64x256 px", "navy, cyan"),
    ("Auswahl-Rahmen", "selection frame: bright gold #FFD23F rounded square outline, 8 px, with 4 small corner rivets, empty center", "128x128 px", "gold"),
    ("Fokus-Rahmen", "controller focus frame: cyan #1EC8FF rounded square outline, 6 px, soft outer glow, empty center", "128x128 px", "cyan"),
]
t = header("10 Rahmen und Fenster", "Alle Fenster-, Band-, Dialog- und Randteile.", "Fenster zuerst, dann Titelbänder, Schließen-Knöpfe, Rest.", "Master-Prompt aus 01 ist schon im Chat; Stilblatt als Anker.")
for nme, subj, canvas, pal in frames:
    safe = nme.replace(" ", "")
    t += prompt("ui", f"{subj}. Frame only, no text.", canvas, pal,
                "9-slice friendly: corners identical, straight edges, flat middle; four layers (outer outline, color rim, light inner edge, gloss strip in the title band); rivets in copper and brass",
                "any text, any letters, any icon inside the frame, perspective tilt, drop shadow outside the shape",
                f"UI_Rahmen_{safe}_01_{canvas.split(' ')[0]}", "Symmetric left-right. ")
    t += f"**9-Slice-Werte (Entwurf):** Rand je Seite ca. 24 px bei 640 px Breite. **Prüfung:** Ecken gleich, Mitte flach.\n\n"
write("10_RAHMEN_UND_FENSTER.md", t)

# ---------------------------------------------------------------- 11 Knoepfe
kn = [
    ("Primaer Gruen", "primary action button, green #43D959"),
    ("Sekundaer Cyan", "secondary button, cyan #1EC8FF"),
    ("Gefahr Rot", "danger button, red #FF483E"),
    ("Premium Violett", "premium button, violet #BC68FF with a small gold sparkle shape on the top-right corner"),
    ("Gold-Kauf", "gold purchase button, gold #FFD23F, left socket for a currency icon, empty text area"),
    ("Pille", "pill-shaped button (fully rounded ends), amber #FFB020"),
    ("Rund", "round icon button, 1:1, cyan #1EC8FF, empty center for an icon"),
    ("Pfeil Links", "round button with a bold left arrow drawn as a symbol, amber"),
    ("Pfeil Rechts", "round button with a bold right arrow drawn as a symbol, amber"),
    ("Plus", "small square button with a bold plus drawn as two crossing bars, green"),
    ("Minus", "small square button with a bold minus drawn as one bar, red"),
    ("Tab Aktiv", "tab button active: slightly larger, brighter, amber #FFB020, flat bottom to merge with panel"),
    ("Tab Inaktiv", "tab button inactive: darker navy #2C365F with cyan outline"),
    ("Umschalter An", "toggle switch ON: green track, round white knob on the right"),
    ("Umschalter Aus", "toggle switch OFF: dark grey-blue track, round white knob on the left"),
    ("Kontrollkaestchen", "checkbox square, empty, with a bold check mark variant drawn as a symbol (provide 2 versions side by side)"),
    ("Radio", "radio button round, two versions side by side (off, on with filled center)"),
    ("Max", "short wide button for maximum value, gold, empty text area"),
    ("Alles Einsammeln", "wide collect-all button, green, with small crate shape on the left, empty text area"),
    ("Verkaufen", "sell button, amber with coin shape on the left, empty text area"),
    ("Aufwerten", "upgrade button, cyan with up-arrow shape on the left, empty text area"),
    ("Ausruesten", "equip button, green, empty text area"),
    ("Entsperren", "unlock button, gold with open padlock shape on the left, empty text area"),
    ("Rebirth", "rebirth button, violet with circular spiral arrow shape on the left, empty text area"),
]
zust = [("Normal", "normal state"), ("Hover", "hover state: 12 percent lighter, 4 px glow"), ("Gedrueckt", "pressed state: 8 percent darker, lip removed, shifted 4 px down"), ("Gesperrt", "locked state: desaturated grey-blue, padlock shape on the left"), ("Aktiv", "active state: gold selection ring around the button")]
t = header("11 Knöpfe", "Alle Knopfarten in 5 Zuständen.", "Primär zuerst, dann Sekundär, Gefahr, Premium, Rest.", "Stilblatt als Anker.")
t += "**Wichtig:** Pro Knopfart 5 Bilder (Normal, Hover, Gedrückt, Gesperrt, Aktiv). Gemini soll sie im selben Chat nacheinander mit den Zusatzzeilen erzeugen.\n\n"
for nme, subj in kn:
    safe = nme.replace(" ", "")
    wide = "wide" in subj or "Pille" in nme or "Max" in nme or "Alles" in nme or "Verkaufen" in nme or "Aufwerten" in nme or "Ausruesten" in nme or "Entsperren" in nme or "Rebirth" in nme or "Primaer" in nme or "Sekundaer" in nme or "Gefahr" in nme or "Premium" in nme or "Gold" in nme
    canvas = "384x112 px" if wide else "128x128 px"
    t += prompt("ui", f"{subj}. Button blank, no text, readable shape. Draw states: " + "; ".join(z[1] for z in zust) + ". Place the 5 states stacked vertically with equal spacing.",
                f"{canvas.split('x')[0]}x{int(canvas.split('x')[1].split(' ')[0])*5+40} px (5 states stacked)", "see subject",
                "flat glossy top half lighter than bottom half, dark bottom lip, 4 rivets or none, identical size in all 5 states",
                "text, letters, hand cursors, shadows on the ground, different sizes between states",
                f"UI_Knopf_{safe}_5Zustaende")
write("11_KNOEPFE.md", t)

# ---------------------------------------------------------------- 12 Karten
karten = [
    ("Slot Gewoehnlich", "rarity slot frame, common: steel-grey #B9C2D6, round corners, no extra ornament"),
    ("Slot Selten", "rarity slot frame, rare: cyan #1EC8FF, four small corner rivets"),
    ("Slot Episch", "rarity slot frame, epic: violet #BC68FF, zig-zag decorative edge"),
    ("Slot Legendaer", "rarity slot frame, legendary: gold #FFD23F, crown-like notch in the top edge"),
    ("Slot Mythisch", "rarity slot frame, mythic: red #FF483E, flame-shaped edge on top"),
    ("Slot Geheim", "rarity slot frame, secret: dark navy with a rainbow stripe border"),
    ("Slot Leer", "empty slot: dark navy #2C365F, dashed lighter outline, small plus-shaped notch"),
    ("Slot Gesperrt", "locked slot: dimmed, padlock shape in the center (drawn)"),
    ("Neu-Markierung", "small corner sticker, red, star-burst shape, empty center, for the word NEW added later"),
    ("Zaehler-Plakette", "small round-rect count plate, dark navy with white edge, empty"),
    ("Sternreihe", "row of 5 star shapes, 3 filled gold and 2 empty outline (drawn symbols)"),
    ("Mutations-Abzeichen", "small round badge with a molecule-like swirl shape, violet"),
    ("Inventar-Slot", "square inventory slot, dark navy inner area, light outer rim"),
    ("Ausruestungs-Slot Kopf", "equipment slot with helmet silhouette watermark"),
    ("Ausruestungs-Slot Koerper", "equipment slot with vest silhouette watermark"),
    ("Ausruestungs-Slot Werkzeug", "equipment slot with cutter-tool silhouette watermark"),
    ("Ausruestungs-Slot Rucksack", "equipment slot with backpack silhouette watermark"),
    ("Ausruestungs-Slot Begleiter", "equipment slot with small robot-head silhouette watermark"),
    ("Boss-Karte", "tall boss card frame 2:3, red top band with gear teeth, empty portrait window, empty name plate at the bottom"),
    ("Zonen-Karte", "wide zone card frame 3:2, island silhouette backdrop shapes, empty name plate"),
    ("Quest-Karte", "wide quest card, left round socket for icon, middle empty text area, right empty reward box"),
    ("Shop-Angebot Normal", "shop offer card, tall, blue-cyan, empty picture area, empty price plate at the bottom"),
    ("Shop-Angebot Beste-Wahl", "shop offer card, tall, gold, small ribbon on the top-left corner for a BEST label (empty), empty picture, empty price plate"),
    ("Shop-Angebot Limitiert", "shop offer card, tall, violet with sparkle shapes, empty picture, empty price plate; NO fake countdown element"),
    ("Gamepass-Karte", "wide pass card, magenta-violet, empty icon socket on the left, empty text area, empty price plate on the right"),
    ("Saison-Stufe Frei", "season pass tier cell, free track, green, empty reward area, small number plate on top"),
    ("Saison-Stufe Premium", "season pass tier cell, premium track, gold, empty reward area, small number plate on top"),
    ("Rang-Plakette", "rank plate, shield shape, 5 colour variants side by side (steel, cyan, violet, gold, red)"),
    ("Rangliste Platz 1", "leaderboard row, wide, gold, left round socket, empty text area"),
    ("Rangliste Platz 2", "leaderboard row, wide, silver-blue, same construction"),
    ("Rangliste Platz 3", "leaderboard row, wide, copper, same construction"),
    ("Rangliste Andere", "leaderboard row, wide, dark navy, same construction"),
]
t = header("12 Karten und Slots", "Slots, Seltenheits-Rahmen, Karten, Angebote.", "Seltenheits-Rahmen zuerst (6), dann Leer/Gesperrt, dann Karten.", "Stilblatt als Anker.")
for nme, subj in karten:
    safe = nme.replace(" ", "").replace("-", "")
    canvas = "256x256 px"
    if "Karte" in nme and "Boss" in nme: canvas = "256x384 px"
    elif "Angebot" in nme: canvas = "256x384 px"
    elif "Zonen" in nme or "Quest" in nme or "Gamepass" in nme or "Rangliste" in nme: canvas = "512x160 px"
    elif "Sternreihe" in nme: canvas = "320x64 px"
    t += prompt("ui", subj + ". Empty frame, no text, no picture inside.", canvas, "rarity colors: common #B9C2D6, rare #1EC8FF, epic #BC68FF, legendary #FFD23F, mythic #FF483E, secret rainbow stripes",
                "four layers (outline, color rim, light inner edge, gloss); rarity must also be readable from the shape of the edge, not only color",
                "text, numbers, characters, creatures, picture content",
                f"UI_Karte_{safe}_01_{canvas.split(' ')[0]}")
write("12_KARTEN_SLOTS.md", t)

# ---------------------------------------------------------------- 13 Leisten
leisten = [
    ("Balken Leer", "empty progress bar groove, long, dark navy, light rim, with 4 px inner shadow at the top", "512x48 px"),
    ("Fuellung Gruen", "progress bar fill piece, green #43D959, glossy top, round right end", "512x40 px"),
    ("Fuellung Gelb", "progress bar fill, gold #FFD23F, same construction", "512x40 px"),
    ("Fuellung Cyan", "progress bar fill, cyan #1EC8FF", "512x40 px"),
    ("Fuellung Rot", "progress bar fill, red #FF483E", "512x40 px"),
    ("Fuellung Violett", "progress bar fill, violet #BC68FF", "512x40 px"),
    ("Fuellung Amber", "progress bar fill, amber #FFB020", "512x40 px"),
    ("Leben", "player health bar frame with a small heart-shaped socket on the left, empty groove", "512x56 px"),
    ("Titan-Leben", "large titan health bar frame, 3 phase marker notches along the groove, big gear socket on the left", "1024x96 px"),
    ("Boss-Leiste", "boss bar frame with 3 phase segments separated by rivets, red top plate for a name", "1024x112 px"),
    ("XP-Leiste", "experience bar frame with a round level badge socket on the left", "768x56 px"),
    ("Ladebalken", "loading bar frame, rounded, with diamond-shaped end caps", "768x48 px"),
    ("Beutel-Gewicht", "backpack weight bar frame with three color zones green to yellow to red already painted in the groove", "512x48 px"),
    ("Waehrung Geld", "currency pill, gold, left socket overlapping the pill edge, empty text area", "320x72 px"),
    ("Waehrung Edelsteine", "currency pill, cyan, same construction", "320x72 px"),
    ("Waehrung Marken", "currency pill, amber, same construction", "320x72 px"),
    ("Waehrung Splitter", "currency pill, violet, same construction", "320x72 px"),
    ("Timer-Pille", "timer pill with a small clock-shaped socket on the left, dark navy", "256x64 px"),
    ("Multiplikator x2", "round-rect multiplier plate, gold, empty center", "192x96 px"),
    ("Multiplikator x3", "round-rect multiplier plate, orange-red, flame-shaped top edge, empty center", "192x96 px"),
    ("Combo-Zaehler", "combo counter plate, violet, burst-shaped edge, empty center", "256x128 px"),
    ("Schadenszahl Hintergrund", "damage number backdrop: soft white burst shape, no text", "256x128 px"),
    ("Kritisch Burst", "critical hit burst: jagged gold star-burst shape behind a number, no text", "256x256 px"),
]
t = header("13 Leisten und Zähler", "Fortschritt, Leben, Währungs-Pillen, Plaketten.", "Balken leer + Füllungen zuerst, dann Boss/Titan.", "Stilblatt als Anker.")
for nme, subj, canvas in leisten:
    t += prompt("ui", subj + ". No text, no numbers.", canvas, "bar groove #2C365F, fills as named, outline #0E111E",
                "fill pieces stretchable horizontally (flat middle), gloss strip along the top third of fills",
                "text, digits, percent signs, perspective",
                f"UI_Leiste_{nme.replace(' ', '')}_01_{canvas.split(' ')[0]}")
write("13_LEISTEN_ZAEHLER.md", t)

# ---------------------------------------------------------------- Icons 14-19
P = "see per-icon color in the list; palette: white #FFFFFF, amber #FFB020, gold #FFD23F, cyan #1EC8FF, red #FF483E, green #43D959, violet #BC68FF, copper #D9833A, brass #E3B04B, steel #B9C2D6"
DET = "simple strong silhouette readable at 32 px, one clear subject per icon, thick dark outline in a dark shade of the icon color, one specular highlight, 2 to 3 tones"

sets = {}

sets["14_ICONS_SET_A_WAEHRUNG_UND_RESSOURCEN"] = ("A Währung und Ressourcen", [
    ("Geld-Buendel", "a bundle of green banknotes tied with a band", "green"),
    ("Muenze", "one thick gold coin seen slightly from above with a gear stamped in the middle", "gold"),
    ("Goldbarren", "one stacked gold ingot bar", "gold"),
    ("Edelstein Cyan", "faceted gem, cyan", "cyan"),
    ("Edelstein Gruen", "faceted gem, green", "green"),
    ("Edelstein Violett", "faceted gem, violet", "violet"),
    ("Edelstein Rot", "faceted gem, red", "red"),
    ("Edelstein Gold", "faceted gem, gold", "gold"),
    ("Schrott-Marke", "round metal token with a bent wrench shape stamped", "amber"),
    ("Zahnrad-Ressource", "one chunky cog with 8 teeth", "steel"),
    ("Kupfer", "a coil of copper wire", "copper"),
    ("Stahl", "a steel beam piece", "steel"),
    ("Messing", "a brass plate with two bolts", "brass"),
    ("Kristall", "a cluster of three crystals", "cyan"),
    ("Oel", "a black oil drop with a white highlight on an amber barrel base", "dark amber"),
    ("Batterie", "a fat battery with a green charge strip", "green"),
    ("Titan-Kern", "a glowing round core with a ring and three prongs", "cyan"),
    ("Boss-Splitter", "a jagged shard that glows red inside", "red"),
    ("Moor-Material", "a clump of green moss and slime", "green"),
    ("Sand-Material", "a small pile of sand with a shovel tip", "amber"),
    ("Gear-Material", "two meshing cogs", "steel"),
    ("Eis-Splitter", "an icicle shard", "cyan"),
    ("Magma-Splitter", "a rock shard with glowing orange cracks", "red"),
    ("Energie-Kugel", "a glowing orb with a spark", "violet"),
    ("Schluessel", "a chunky key with a gear-shaped bow", "gold"),
    ("Ticket", "a notched ticket", "amber"),
    ("Kupon", "a coupon with a scissor-dash edge and a star shape", "green"),
    ("Papierrolle", "a rolled paper scroll with a ribbon", "steel"),
    ("Karte", "a folded map with a pin shape", "cyan"),
])
sets["15_ICONS_SET_B_WERKZEUGE_UND_AUSRUESTUNG"] = ("B Werkzeuge und Ausrüstung", [
    *[(f"Cutter Stufe {i}", f"a handheld scrap cutter, tier {i} of 10: tier 1 a simple blade, each tier adds one more part (guard, motor, second blade, glow core), tier 10 has a golden glowing core", c) for i, c in zip(range(1, 11), ["steel", "steel", "green", "green", "cyan", "cyan", "violet", "violet", "gold", "gold"])],
    ("Saege", "a circular saw blade with big teeth", "steel"),
    ("Laser", "a laser cutter pointing right with a cyan beam stub", "cyan"),
    ("Plasma", "a plasma torch with violet flame", "violet"),
    ("Hammer", "a chunky hammer", "steel"),
    ("Zange", "pliers", "red"),
    ("Bohrer", "a power drill", "amber"),
    ("Magnet", "a horseshoe magnet with red and white tips", "red"),
    *[(f"Rucksack Stufe {i}", f"a backpack tier {i} of 4, tier 1 small and plain, each tier bigger with more pockets, tier 4 with golden buckles", c) for i, c in zip(range(1, 5), ["steel", "green", "violet", "gold"])],
    ("Helm", "a safety helmet with a lamp", "amber"),
    ("Weste", "a high-visibility vest", "amber"),
    ("Stiefel", "one heavy work boot", "copper"),
    ("Handschuhe", "a pair of work gloves", "amber"),
    ("Jetpack", "a twin-tank jetpack with flames", "red"),
    ("Drohne", "a small round drone with 4 rotors", "cyan"),
    *[(f"Begleiter {i}", f"a cute robot companion head, variant {i} of 8, different antenna and eye shape each", c) for i, c in zip(range(1, 9), ["cyan", "green", "amber", "violet", "red", "gold", "steel", "copper"])],
    ("Schild", "a round shield with a rivet ring", "cyan"),
    ("Radar", "a radar dish with a green sweep arc", "green"),
    ("Kompass", "a compass with a bold needle", "gold"),
    ("Fernglas", "binoculars", "steel"),
    ("Taschenlampe", "a flashlight with a yellow beam stub", "amber"),
])
zonen = ["Hafen", "Wueste", "Moor", "Eis", "Magma", "Himmel", "Abgrund-Wrack", "Schrottinsel", "Dock", "Spielplatz"]
sets["16_ICONS_SET_C_AKTIONEN_UND_NAVIGATION"] = ("C Aktionen und Navigation", [
    ("Home", "a small house with a gear on the roof", "cyan"),
    ("Karte", "an island map with a dashed path", "green"),
    *[(f"Zone {z}", f"a round badge with a tiny scene for the zone {z}", c) for z, c in zip(zonen, ["cyan", "amber", "green", "cyan", "red", "violet", "steel", "gold", "amber", "green"])],
    *[(f"Pfeil {d}", f"a bold arrow pointing {d}", "amber") for d in ["up", "up-right", "right", "down-right", "down", "down-left", "left", "up-left"]],
    ("Zurueck", "a curved back arrow", "amber"),
    ("Weiter", "a bold forward chevron pair", "amber"),
    ("Schliessen", "a bold cross made of two crossing bars (drawn symbol)", "red"),
    ("Haken", "a bold check mark (drawn symbol)", "green"),
    ("Kreuz", "a bold cross mark (drawn symbol), slimmer than Schliessen", "red"),
    ("Plus", "a bold plus sign", "green"),
    ("Minus", "a bold minus bar", "red"),
    ("Suche", "a magnifying glass", "cyan"),
    ("Filter", "a funnel", "cyan"),
    ("Sortieren", "three bars of different lengths with a down arrow", "cyan"),
    ("Einstellungen", "a gear with 8 teeth and a round hole", "steel"),
    ("Ton an", "a speaker with two sound waves", "cyan"),
    ("Ton aus", "a speaker with a red slash bar", "red"),
    ("Musik", "a double musical note", "violet"),
    ("Vibration", "a phone silhouette with zig-zag lines", "violet"),
    ("Sprache", "a speech bubble with two small lines", "cyan"),
    ("Hilfe", "a round badge with a bold question mark (drawn symbol)", "cyan"),
    ("Info", "a round badge with a bold small i (drawn symbol)", "cyan"),
    ("Warnung", "a triangle warning sign with an exclamation bar (drawn symbol)", "amber"),
    ("Schloss", "a closed padlock", "steel"),
    ("Entsperrt", "an open padlock", "green"),
    ("Wiederholen", "a circular double arrow", "cyan"),
    ("Teilen", "a share symbol of three connected dots", "cyan"),
    ("Kopieren", "two overlapping sheets", "steel"),
    ("Muelleimer", "a trash bin with lid", "steel"),
    ("Stift", "a pencil", "amber"),
    ("Lupe", "a lens with a plus", "cyan"),
    ("Pin", "a map pin", "red"),
    ("Flagge", "a small flag on a pole", "red"),
])
sets["17_ICONS_SET_D_BELOHNUNG_UND_SOZIALES"] = ("D Belohnung und Soziales", [
    ("Geschenk", "a gift box with a bow", "red"),
    *[(f"Truhe Stufe {i} geschlossen", f"a treasure chest tier {i} of 5, closed; tier 1 wood and steel, tier 5 gold with gems", c) for i, c in zip(range(1, 6), ["copper", "steel", "cyan", "violet", "gold"])],
    *[(f"Truhe Stufe {i} offen", f"the same chest tier {i} of 5, open, with glow rising", c) for i, c in zip(range(1, 6), ["copper", "steel", "cyan", "violet", "gold"])],
    ("Gluecksrad", "a colorful fortune wheel with a pointer", "violet"),
    ("Sternregen", "five falling stars", "gold"),
    ("Krone", "a chunky crown with three gems", "gold"),
    ("Pokal", "a trophy cup", "gold"),
    ("Medaille Gold", "a gold medal on a ribbon", "gold"),
    ("Medaille Silber", "a silver medal on a ribbon", "steel"),
    ("Medaille Bronze", "a bronze medal on a ribbon", "copper"),
    *[(f"Rang-Abzeichen {i}", f"a rank shield badge, rank {i} of 10, each rank adds one more chevron stripe, from steel up to gold", "gold") for i in range(1, 11)],
    ("Saison-Ticket", "a season pass ticket with a star cut-out", "gold"),
    ("Tages-Kalender", "a wall calendar with a bold marked day square", "red"),
    ("Uhr", "an alarm clock", "amber"),
    ("Sanduhr", "an hourglass with sand", "amber"),
    ("Serie", "a flame drawn as a picture (streak), not a text character", "red"),
    ("Freunde", "two friendly figure silhouettes shaking hands, faceless", "cyan"),
    ("Gruppe", "three faceless figure silhouettes", "cyan"),
    ("Handel", "two arrows swapping direction", "green"),
    ("Chat", "a speech bubble with three dots", "cyan"),
    ("Einladung", "an envelope with a plus badge", "green"),
    ("Herz", "a glossy heart", "red"),
    ("Daumen", "a thumbs-up hand silhouette", "amber"),
    ("Rangliste", "a podium with three steps", "gold"),
    ("Abzeichen Neu", "a burst badge, red, empty center", "red"),
    ("Abzeichen Heiss", "a burst badge, orange with flame edge, empty center", "amber"),
    ("Abzeichen Rabatt", "a burst badge, green, empty center for a percent label", "green"),
    ("Abzeichen Limitiert", "a burst badge, violet with sparkle shapes, empty center", "violet"),
    ("Abzeichen Beliebt", "a burst badge, cyan with small heart shape, empty center", "cyan"),
    ("Abzeichen VIP", "a burst badge, gold with crown notch, empty center", "gold"),
])
bosse = ["Krake", "Sphinx", "Moor-Mutter", "Frost-Vorarbeiter", "Magma-Schmied", "Sturm-Admiral", "Glocke", "Netz-Waechter", "Kern-Herrscher", "Himmelswal", "Gold-Koloss", "Schlacken-Herz", "Hafenkrabbe"]
sets["18_ICONS_SET_E_KAMPF_UND_BOSS"] = ("E Kampf und Boss", [
    ("Titan Silhouette 1", "a giant scrap robot silhouette, tall, with a crane arm", "steel"),
    ("Titan Silhouette 2", "a giant scrap robot silhouette, wide, with drill arm", "steel"),
    ("Titan Silhouette 3", "a giant scrap robot silhouette, floating, with ring halo", "steel"),
    *[(f"Boss-Kopf {b}", f"a round portrait badge with the head of the boss called {b}: an original scrap-toy design, chunky, friendly but menacing", c) for b, c in zip(bosse, ["red", "gold", "green", "cyan", "red", "cyan", "amber", "violet", "cyan", "cyan", "gold", "red", "red"])],
    ("Schwachstelle", "a target ring with a bright glowing center dot", "red"),
    ("Phase 1", "a badge with one bold bar (drawn, no digit)", "cyan"),
    ("Phase 2", "a badge with two bold bars", "amber"),
    ("Phase 3", "a badge with three bold bars", "red"),
    ("Schaden", "a sword-slash shape", "red"),
    ("Ruestung", "a chest plate", "steel"),
    ("Tempo", "a winged boot", "cyan"),
    ("Glueck", "a four-leaf clover", "green"),
    ("Kritisch", "a burst star with a bolt", "gold"),
    ("Feuer", "a flame", "red"),
    ("Eis", "a snowflake-like ice crystal", "cyan"),
    ("Saeure", "a dripping green drop", "green"),
    ("Elektro", "a lightning bolt in a ring", "cyan"),
    ("Gift", "a purple bubbling drop", "violet"),
    ("Totenkopf", "a friendly toy-like skull drawn as a picture", "steel"),
    ("Fadenkreuz", "a crosshair ring with four ticks", "red"),
    ("Explosion", "a cartoon blast cloud", "amber"),
    ("Treffer-Funke", "a spark with four rays", "gold"),
])
sets["19_ICONS_SET_F_FORTSCHRITT_UND_SYSTEME"] = ("F Fortschritt und Systeme", [
    ("Upgrade-Pfeil", "a thick green up arrow", "green"),
    ("Skill-Knoten gesperrt", "a round skill node, grey with padlock", "steel"),
    ("Skill-Knoten verfuegbar", "a round skill node, cyan, glowing rim", "cyan"),
    ("Skill-Knoten erlernt", "a round skill node, gold, with check mark", "gold"),
    ("Rebirth", "a spiral of two arrows", "violet"),
    ("Fusion", "two blobs merging into one", "violet"),
    ("Index-Buch", "a thick book with a bookmark", "cyan"),
    ("Sammlung", "a shelf with three small figures", "amber"),
    ("Mutation", "a double-helix twisting shape", "green"),
    ("Dock", "a dock platform with crane", "cyan"),
    ("Skin", "a paint roller with color strip", "violet"),
    ("Quest Ausrufezeichen", "a golden exclamation bar in a round badge (drawn symbol)", "gold"),
    ("Quest Fragezeichen", "a grey question mark in a round badge (drawn symbol)", "steel"),
    ("Tutorial-Hand", "a pointing hand silhouette, faceless, with a tap ring", "amber"),
    ("Offline-Mond", "a crescent moon with two stars", "violet"),
    ("Codes", "a ticket with a key-shaped cut-out", "green"),
    ("Update-Notiz", "a notepad with a ribbon", "amber"),
    ("Admin-Schluessel", "a big wrench with a gold head", "gold"),
    ("Hafenkrabbe", "a friendly toy crab with big claws", "red"),
    ("Goldschraube", "a shiny golden bolt", "gold"),
    ("Spielzeit", "a gift box with a small clock", "green"),
    ("Aufgabenliste", "a clipboard with three lines", "green"),
])

sets["14_ICONS_SET_A_WAEHRUNG_UND_RESSOURCEN"][1].extend([
    ("Schraube", "one big bolt with hex head", "steel"), ("Mutter", "one big hex nut", "steel"), ("Draht", "a spool of thin wire", "copper"),
    ("Gummi", "a rubber tire piece", "steel"), ("Glas", "a glass shard bottle neck", "cyan"), ("Plastik", "a plastic crate piece", "amber"),
    ("Holz", "a plank with nails", "copper"), ("Seil", "a coil of rope", "amber"), ("Farbe", "a paint bucket with a drip", "violet"), ("Chip", "a circuit chip with pins", "green"),
])
sets["15_ICONS_SET_B_WERKZEUGE_UND_AUSRUESTUNG"][1].extend([
    ("Schweissbrenner", "a welding torch with blue flame", "cyan"), ("Schraubenschluessel", "a big wrench", "steel"), ("Kranhaken", "a crane hook on a chain", "amber"),
    ("Seilwinde", "a winch with rope", "steel"), ("Rakete", "a small rocket with fins", "red"), ("Skateboard", "a hoverboard with glow strips", "cyan"),
    ("Lupe-Scanner", "a handheld scanner with screen", "green"), ("Werkzeugkasten", "a toolbox with handle", "red"),
])
sets["19_ICONS_SET_F_FORTSCHRITT_UND_SYSTEME"][1].extend([
    ("Statistik", "three bars in a chart", "cyan"), ("Bonus-Plus", "a plus badge with sparkles", "green"), ("Zeitlimit", "a stopwatch", "amber"),
    ("Neustart-Pfeil", "a restart arrow", "violet"), ("Speichern", "a floppy-like save badge drawn as a picture", "cyan"), ("Laden", "a progress ring", "cyan"),
    ("Benachrichtigung", "a bell with a red dot", "amber"), ("Postfach", "an inbox tray", "steel"), ("Tagebuch", "a diary with a lock", "violet"), ("Wetter", "a sun peeking from a cloud", "amber"),
])
sets["16_ICONS_SET_C_AKTIONEN_UND_NAVIGATION"][1].extend([
    ("Menue", "three horizontal bars", "steel"), ("Mehr", "three dots in a round badge", "steel"), ("Download-frei", "a down arrow into a tray", "cyan"),
    ("Kamera", "a camera", "steel"), ("Mikrofon", "a microphone", "steel"), ("Gamepad", "a game controller", "violet"),
])

total = 0
for fname, (title, items) in sets.items():
    total += len(items)
    t = header(f"{fname[:2]} Icon-Satz {title}", f"{len(items)} Symbole als Raster-Blätter (5x5) und Einzel-Vorlage.", "Blatt für Blatt; danach schneiden.", "Stilblatt als Anker.")
    t += "## Motivliste (je Motiv: Satz, Form, Farbe, Erkennbarkeit, Verbot)\n| Nr | Motiv | Beschreibung (EN) | Farbe | Erkennbar bei 32 px weil | Verboten |\n|---|---|---|---|---|---|\n"
    for i, (n, d, c) in enumerate(items, 1):
        t += f"| {i} | {n} | {d} | {c} | große einfache Silhouette, eine Hauptform | Buchstaben, bekannte Marken/Figuren, Textzeichen als Symbol |\n"
    t += "\n## Raster-Sheet-Prompts (je 25 Symbole)\n"
    chunk = 25
    for s in range(0, len(items), chunk):
        sub = items[s:s+chunk]
        n = len(sub)
        cols = 5
        rows = (n + cols - 1) // cols
        desc = [f"{a} ({b}, {c})" for a, b, c in sub]
        t += sheet("ui", desc, cols, rows, 256, f"UI_Icons_{fname[:2]}_Blatt{s//chunk+1:02d}_{cols*256}x{rows*256}", P, DET)
    t += "\n## Einzel-Prompt-Vorlage\n```\n[ROLE] senior game UI artist\n[STYLE LOCK] (aus 01)\n[SUBJECT] <Beschreibung EN aus der Tabelle>\n[COMPOSITION & CANVAS] 256x256 px, centered, fills 80 percent, transparent\n[PALETTE (HEX)] Farbe aus der Tabelle\n[LINEWORK & LIGHT] dark outline in a dark shade of the main color 6 to 8 percent, one highlight top-left\n[DETAILS TO INCLUDE] " + DET + "\n[DETAILS TO AVOID] letters, brands, ground shadow\n[OUTPUT FORMAT] PNG sRGB transparent 256x256\n[NEGATIVE PROMPT] (aus 02)\n```\n"
    write(fname + ".md", t)

# ---------------------------------------------------------------- 20 Hintergruende
bg = [
    ("Wolken kachelbar", "soft cartoon clouds on light blue sky, seamless tile", "512x512 px"),
    ("Warnstreifen kachelbar", "diagonal yellow and dark navy hazard stripes, seamless tile", "256x256 px"),
    ("Wellblech kachelbar", "corrugated metal sheet seen from the front, light steel, seamless tile", "512x512 px"),
    ("Lochblech kachelbar", "perforated metal plate with round holes, seamless tile", "256x256 px"),
    ("Karomuster kachelbar", "soft two-tone check pattern in blue-grey, seamless tile", "256x256 px"),
    ("Zahnrad-Rapport kachelbar", "repeating pattern of small gears, very low contrast, seamless tile", "512x512 px"),
    ("Nieten-Platte kachelbar", "metal plate with a regular rivet grid, seamless tile", "256x256 px"),
    ("Papier kachelbar", "cream paper with faint fibers, seamless tile", "512x512 px"),
    ("Stoff kachelbar", "coarse canvas weave in soft beige, seamless tile", "256x256 px"),
    ("Holzbrett kachelbar", "painted wooden planks with visible bolts, seamless tile", "512x512 px"),
    ("Wasserwellen kachelbar", "stylized water waves in cyan, seamless tile", "512x512 px"),
    ("Funken kachelbar", "scattered tiny sparks and dots on transparent background, seamless tile", "512x512 px"),
    ("Sunburst kachelbar", "radial rays from the center in two close tones, seamless as a 1024 square (not a tile)", "1024x1024 px"),
    ("Fenster-Hintergrund Hafen", "window inner background, harbor theme: wooden planks, rope and crate silhouettes, low contrast", "1024x640 px"),
    ("Fenster-Hintergrund Wueste", "window inner background, desert theme: sand dunes and cactus silhouettes, low contrast", "1024x640 px"),
    ("Fenster-Hintergrund Moor", "window inner background, bog theme: reeds and bubbles, low contrast", "1024x640 px"),
    ("Fenster-Hintergrund Eis", "window inner background, ice theme: crystals and snow flakes, low contrast", "1024x640 px"),
    ("Fenster-Hintergrund Magma", "window inner background, magma theme: rocks with glowing cracks, low contrast", "1024x640 px"),
    ("Fenster-Hintergrund Himmel", "window inner background, sky theme: clouds and small floating platforms, low contrast", "1024x640 px"),
    ("Fenster-Hintergrund Wrack", "window inner background, wreck theme: ribs of a ship and gears, low contrast", "1024x640 px"),
    ("Menue-Hintergrund", "main menu backdrop: sunny scrapyard hill with towers of colorful scrap and a crane, no text", "1024x576 px"),
    ("Ladebildschirm 1", "loading backdrop 1: a giant friendly scrap robot silhouette on a hill at sunrise, no text", "1024x576 px"),
    ("Ladebildschirm 2", "loading backdrop 2: harbor with cranes and crates in warm light, no text", "1024x576 px"),
    ("Ladebildschirm 3", "loading backdrop 3: floating islands connected by chains, no text", "1024x576 px"),
    ("Boss-Intro-Hintergrund", "boss intro backdrop: dark red radial rays and gear silhouettes, no text", "1024x576 px"),
    ("Sieg-Hintergrund", "victory backdrop: golden rays, confetti shapes, no text", "1024x576 px"),
    ("Vignetten-Overlay", "dark soft vignette overlay, transparent center, 40 percent opacity edges", "1024x576 px"),
    ("Glanz-Overlay diagonal", "diagonal white gloss streak overlay, transparent otherwise, 25 percent opacity", "512x512 px"),
    ("Glitzer-Overlay", "sparse white sparkle shapes overlay, transparent otherwise", "512x512 px"),
]
t = header("20 Hintergründe und Texturen", "Kachelbare Muster und Hintergründe.", "Kachelmuster zuerst, Zonen danach.", "Stilblatt als Anker.")
t += "**Kachel-Test (Ja/Nein):** Bild in einem Grafikprogramm 2x2 nebeneinander legen und die Naht ansehen. Sichtbare Naht = Nein = Variation 2.\n\n"
for nme, subj, canvas in bg:
    tile = "kachelbar" in nme
    t += prompt("ui", subj, canvas, "soft low-contrast tones from the palette, no pure black",
                "seamless on all four edges (left edge continues the right edge, top continues bottom)" if tile else "calm composition with empty center so UI can sit on it",
                "text, logos, sharp high-contrast details in the center, visible seams",
                f"UI_Hintergrund_{nme.replace(' ', '')}_01_{canvas.split(' ')[0]}",
                "Tiling texture. " if tile else "")
write("20_HINTERGRUENDE_TEXTUREN.md", t)

# ---------------------------------------------------------------- 21 Logo
logos = [
    ("Spiel-Logo Variante A", "game logo: the words SCRAP TITAN in thick rounded toy letters made of bent metal, with a gear replacing the A, copper and amber, no other text", "1024x512 px"),
    ("Spiel-Logo Variante B", "game logo: compact stacked words SCRAP over TITAN, TITAN larger, a small robot head above, amber and cyan", "768x768 px"),
    ("Titel-Schriftzug", "title lettering SCRAP TITAN only, wide, thick outline, brass rivets in the letters", "1536x384 px"),
    ("Zonen-Namensschild", "empty hanging name plate for zone titles, with two bolts", "512x128 px"),
    ("Boss-Namensplatte", "empty boss name plate, red, gear-teeth edge", "768x128 px"),
    ("Neu-Sticker", "round sticker with the word NEU in bold letters, red, slightly tilted", "256x256 px"),
]
for w in ["Shop", "Gear", "Index", "Rebirth", "Quests", "Upgrades", "Dock", "Karte", "Einstellungen", "Handel"]:
    logos.append((f"Fenster-Schild {w}", f"hanging window title sign with the single word {w.upper()} in thick rounded letters (use exactly these letters, correct German spelling)", "512x160 px"))
for r in ["Schrottsammler", "Zerleger", "Titanjaeger", "Legende"]:
    logos.append((f"Rang-Banderole {r}", f"small ribbon banner with the word {r.upper()} (exact letters)", "384x96 px"))
t = header("21 Logo und Schriftzüge", "Logo, Schilder, Banderolen. Hier steht ausnahmsweise Text im Bild; Rechtschreibung prüfen!", "Logo zuerst, nur nach Deiner Abnahme weiter.", "Stilblatt als Anker.")
t += "**Wichtig:** Schrift im Bild wird von Gemini oft falsch geschrieben. Jeden Buchstaben prüfen. Bei Fehlern: Schild leer erzeugen und die Schrift im Spiel als echten Text darüberlegen.\n\n"
for nme, subj, canvas in logos:
    t += prompt("ui", subj, canvas, "amber #FFB020, copper #D9833A, cyan #1EC8FF, navy #0E111E", "thick outline, rivets, readable letters",
                "extra words, misspellings, any real-world brand, existing logos", f"UI_Logo_{nme.replace(' ', '')}_01_{canvas.split(' ')[0]}")
write("21_LOGO_UND_SCHRIFTZUEGE.md", t)

# ---------------------------------------------------------------- 22 Thumbnail
th = [
    ("Spielicon", "game icon, square, a big friendly scrap-toy titan robot head with a cutter beam, bold shapes, amber and cyan, centered, readable at stamp size", "512x512 px"),
    ("Thumbnail A", "game thumbnail, 16:9, a small player figure (faceless toy) cutting a giant colorful scrap titan, big sparks, bright sky, strong focal point on the left third", "1920x1080 px"),
    ("Thumbnail B", "game thumbnail, 16:9, harbor with cranes, a giant crab boss in the middle, golden sparkles, bright", "1920x1080 px"),
    ("Thumbnail C", "game thumbnail, 16:9, floating islands, a flying whale boss, player on a hoverboard, bright", "1920x1080 px"),
]
t = header("22 Thumbnail und Spielicon", "Prompts für Icon und 3 Thumbnails. **Hochladen/Veröffentlichen nur nach Deinem Ja.**", "Icon zuerst.", "Stilblatt als Anker.")
t += "**Lesbarkeit in Briefmarkengröße:** Bild auf 96x96 verkleinern: Ist das Motiv noch klar? Nein = Variation.\n**Hinweis:** Hier ist der Hintergrund NICHT transparent, sondern voll gemalt.\n\n"
for nme, subj, canvas in th:
    t += prompt("ui", subj, canvas, "full palette", "one clear focal point, high contrast, thick outline", "text, logos of others, tiny details, real people",
                f"UI_Thumb_{nme.replace(' ', '')}_01_{canvas.split(' ')[0]}").replace("a perfectly flat, solid pure magenta background (#FF00FF) with no texture, no gradient, no noise, no shadow on the background and no glow outside the shapes", "a fully painted background filling the whole frame").replace("transparent background.", "painted background.")
write("22_THUMBNAIL_UND_SPIELICON.md", t)

# ---------------------------------------------------------------- 23 Effekte
fx = ["Funken", "Sterne", "Konfetti", "Glanzstrahlen", "Rauch", "Dampf", "Treffer-Burst", "Muenzregen", "Blitz", "Kreis-Welle", "Pfeil-Puls", "Herz-Splitter"]
t = header("23 Effekt-Sprites", "Partikel-Sprites für UI (ImageLabel-Animation).", "Sprite-Sheets 4x4 (16 Frames) und 6x6 (36 Frames).", "Stilblatt als Anker.")
for f_ in fx:
    for cols, cell in ((4, 128), (6, 128)):
        n = cols * cols
        canvas = f"{cols*cell}x{cols*cell} px"
        t += prompt("fx", f"a sprite sheet animation of {f_.lower()}: exactly {n} frames in a {cols}x{cols} grid, equal cell {cell}x{cell}, frame 1 is empty or tiny, grows to a peak around the middle, fades to nearly nothing at the last frame, same center point in every cell",
                    canvas, "white core, gold #FFD23F, amber #FFB020, cyan #1EC8FF accents", "soft round shapes with thin dark outline, additive-friendly bright centers", "text, grid lines, background, frame numbers",
                    f"UI_Effekt_{f_}_Sheet{cols}x{cols}_{canvas.split(' ')[0]}")
write("23_EFFEKT_SPRITES.md", t)

# ---------------------------------------------------------------- 24 Pruefung
write("24_QUALITAETSPRUEFUNG.md", "# 24 Qualitätsprüfung\n## Checkliste je Bild (alle Ja?)\n" + "\n".join(f"- [ ] {c}" for c in CHECK) + """

## Wiederholungs-Regel
Höchstens 3 Runden je Motiv. Danach die Abweichung unten eintragen und mit dem besten Stand weitermachen.

## Abweichungsliste
| Datei | Runde | Was weicht ab | Entscheidung |
|---|---|---|---|
| | | | |

## Nahtlos-Test (nur Kachelmuster)
Bild 2x2 kacheln, Naht ansehen: sichtbar = Nein.
""")
print("Icons gesamt:", total)
