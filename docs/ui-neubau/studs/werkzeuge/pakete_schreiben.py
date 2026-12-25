# Erzeugt GEMINI_PAKETE/PAKET_04.md bis PAKET_09.md (gleiches Format wie Paket 01 bis 03)
STIL = """STYLE (apply to every image): chunky cartoon game-UI asset for a mobile Roblox game about scrap metal and giant robots. Flat orthographic front view, no perspective, no photo realism. Thick dark outline color #14100C, about 3 percent of the object height, around every object. Corners are CHAMFERED (cut at 45 degrees), never rounded. Soft vertical gradient on every surface: lighter at the top, darker at the bottom. A glossy white highlight band across the top 22 percent of each object (white at 38 percent opacity fading to nothing) plus a thin 1-pixel light edge on the top and left sides. Light comes from the top left, always. Small round rivets (6 px) near corners where it fits. Materials: painted steel, copper, brass, diamond tread plate. No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette. ABSOLUTELY NO text, NO letters, NO numbers, NO emoji, NO logos, NO brand names, NO watermark, NO Roblox characters."""
STIL_VOLL = STIL.replace("No drop shadow, no glow, no reflection, no ground, no scene. BACKGROUND: one flat solid color exactly #FF00FF (pure magenta), nothing else in the background, no gradient, no vignette.", "The image fills the whole frame, no magenta.")
HEAD = "# {t}\n\n**Ziel:** {z}\n**Erwartete Bilder:** {n}\n**Dateinamen (genau so speichern):** {f}\n**Referenzbilder zum Hochladen:** {r}\n\n"
KLICK = """## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne im Browser gemini.google.com (Du bist dort schon eingeloggt). Klicke links oben auf "Neuer Chat".
2. {ref}
3. Kopiere den Text aus dem Block "PROMPT" (alles zwischen den drei Backticks) und fuege ihn in das Textfeld ein. Druecke Enter.
4. Wenn das Bild fertig ist: Mit der Maus auf das Bild gehen, oben rechts auf den Pfeil nach unten (Herunterladen) klicken. Speichere die Datei in den Ordner `C:\\Dev\\Roblox\\ScrapTitan\\docs\\ui-neubau\\studs\\eingang\\` mit genau dem Dateinamen aus der Liste oben. Bei mehreren Bildern denselben Chat weiterbenutzen, naechsten Prompt einfuegen, Schritt wiederholen.
5. Schreib mir "Paket {nr} ist da". Wenn Gemini Text ins Bild schreibt oder den Hintergrund nicht einfarbig macht, kopiere den Satz unter "Wenn es misslingt" in denselben Chat.
"""
def pack(nr, titel, ziel, bilder, ref_txt, ref_schritt, checks, fix, voll=False):
    st = STIL_VOLL if voll else STIL
    s = HEAD.format(t="PAKET %02d: %s" % (nr, titel), z=ziel, n=len(bilder), f=", ".join("`%s`" % b[0] for b in bilder), r=ref_txt)
    s += KLICK.format(ref=ref_schritt, nr="%02d" % nr)
    for i, (fn, kurz, prompt) in enumerate(bilder, 1):
        s += "\n## Bild %d: `%s` (%s)\n\nPROMPT:\n```\n%s\n\n%s\n```\n" % (i, fn, kurz, prompt, st)
    s += "\n## Annahme-Checkliste (ich messe mit Python, Beweisstufe C)\n" + checks
    s += "\n## Wenn es misslingt (Folge-Prompt, in denselben Chat)\n" + fix
    return s
CHK = """- Hintergrund #FF00FF (hoechstens 12 je Kanal, mehr als 98 Prozent der Hintergrundpixel); Zellen gleich gross (hoechstens 6 Prozent).
- Anzahl Felder stimmt; kein Text, keine Buchstaben, keine Zahlen im Bild; Licht oben links.
- Jedes Motiv ist ohne Beschriftung eindeutig erkennbar (Sichtpruefung).
"""
FIX = """> Fix: <Fehler>. Keep the layout and colors. Remove all text, letters and numbers. Make all cells exactly the same size. Background exactly flat #FF00FF. Keep the thick dark outline #14100C and light from the top left.
"""
NOREF = ("keine (nur mein Text)", "Hier laedst Du nichts hoch, sondern fuegst nur den Text ein.")
P = {}
P[4] = pack(4, "Symbolsatz (Menue, Waehrung, Kampf, Fertigkeiten, Seltenheit)",
 "Alle Symbole als gezeichnete Bilder (statt Text-Zeichen). Je Symbol ein Motiv aus der Schrott-Welt, auf einer runden oder fasengeschnittenen Marke, ohne Beschriftung.",
 [("studs_symbole_menue_a.png", "8 Menue-Symbole, 4x2, Seitenverhaeltnis 2:1",
   "Create ONE image, 2:1 landscape. A clean 4 by 2 grid of 8 icons, each icon centered in its own equal cell on pure magenta #FF00FF with generous margins. Each icon is a bold single object drawn large (filling about 70 percent of its cell), readable at 48 pixels, with no background plate. The 8 objects, left to right, top to bottom: (1) a metal shopping crate with a handle, brass trim, (2) a backpack-style steel toolbox with a latch, (3) a clipboard plate with three riveted check boxes (empty boxes), (4) a folded metal map with a round pin, (5) a big gear with a wrench crossing it, (6) an open book with metal cover and a gear embossed, (7) a wrapped gift box with a brass bow, (8) a banner pennant on a pole with a star cut-out. Colors from the palette: steel #8A96AE, copper #D9833A, brass #E3B04B, accents green #43D959 and violet #BC68FF."),
  ("studs_symbole_waehrung_kampf_a.png", "4 Waehrungen und 8 Kampf-Symbole, 4x3, Seitenverhaeltnis 4:3",
   "Create ONE image, 4:3 landscape. A clean 4 by 3 grid of 12 icons, each in its own equal cell on pure magenta #FF00FF with generous margins, no background plate, each icon bold and readable at 48 pixels. Row 1 CURRENCIES: (1) a round scrap coin in copper with a gear stamped in the middle, (2) a brass gear token with eight teeth, (3) a faceted cyan crystal gem #1EC8FF, (4) a violet premium ticket with perforated edges and a gold edge #BC68FF. Row 2 COMBAT: (5) a circular saw blade with 12 teeth, (6) a steel shield with a rivet row, (7) a red heart made of riveted metal plates, (8) a round bomb with a short fuse. Row 3 COMBAT: (9) a lightning-bolt-shaped spring coil in cyan, (10) a flame in orange and gold, (11) a magnet in red and steel, (12) a crosshair target ring in red. No text."),
  ("studs_symbole_fertigkeiten_a.png", "12 Fertigkeits-Symbole, 4x3, Seitenverhaeltnis 4:3",
   "Create ONE image, 4:3 landscape. A clean 4 by 3 grid of 12 skill icons, each inside its own equal cell on pure magenta #FF00FF with generous margins. Each icon sits on a chamfered round-ish medallion plate (octagon) in a color that matches its theme, with a bold object on it, thick dark outline, readable at 48 pixels. Objects (left to right, top to bottom): (1) fist in a steel glove (attack) on red, (2) steel shield (defense) on cyan, (3) boot with a spring (speed) on green, (4) four-leaf clover cut from metal (luck) on gold, (5) horseshoe magnet (collect range) on red, (6) target ring with a small star-shaped hit mark (critical) on violet, (7) long arrow pointing right with a ruler (range) on steel blue, (8) heart with a plus-shaped cross plate (health) on red, (9) lung-like double gear (stamina) on cyan, (10) spiral arrow (regeneration) on green, (11) coin stack (income) on gold, (12) two gears merging (fusion) on violet. No text, no letters."),
  ("studs_symbole_seltenheit_a.png", "6 Seltenheits-Formen, 3x2, Seitenverhaeltnis 3:2",
   "Create ONE image, 3:2 landscape. A clean 3 by 2 grid of 6 EMPTY rarity badges, each in its own equal cell on pure magenta #FF00FF with generous margins. Each badge has a DIFFERENT SILHOUETTE and color, thick dark outline, glossy highlight, flat empty center: (1) COMMON: plain circle with a single center rivet, steel #B9C2D6; (2) RARE: diamond (square rotated 45 degrees) in blue #4DA3FF; (3) EPIC: hexagon like a nut with an inner hole ring in violet #BC68FF; (4) LEGENDARY: gear wheel with 8 teeth in gold #FFD23F; (5) MYTHIC: saw blade with 12 pointed teeth in red-pink #FF4D6D; (6) SECRET: shield shape with a keyhole cut-out in magenta-pink #FF5CC8. All empty (no text, no number).")],
 *NOREF, CHK + "- Symbole: jedes Motiv einzeln erkennbar, Seltenheiten haben 6 verschiedene Silhouetten (Sicht, Umriss-Vergleich per Python).\n", FIX)
P[5] = pack(5, "Leisten und Pillen (Gesundheit, Schild, XP, Kombo, Boss, Tabs)",
 "Leisten-Rinne (leer) und Fuellung getrennt, damit ich die Fuellung in Roblox per Groesse oder UIGradient laufen lasse; dazu Tabs.",
 [("studs_leisten_a.png", "5 Leisten je Rinne und Fuellung, Seitenverhaeltnis 3:4",
   "Create ONE image, portrait 3:4, pure magenta #FF00FF background. It shows FIVE stacked bar pairs, one pair per row, with 28 px magenta between rows. Each row has TWO strips of exactly the same size (12 times wider than high), placed one above the other with 10 px gap: the TOP strip is an EMPTY TROUGH (dark inset channel #101326 inside a steel frame with chamfered ends, rivets at both ends), the BOTTOM strip is the FULL FILL (a glossy colored bar with chamfered ends, same outer size, with a thin light lip on top). Rows top to bottom and fill colors: (1) health green #43D959, (2) shield cyan #1EC8FF, (3) experience gold #FFD23F, (4) combo copper #D9833A, (5) boss red #FF483E (this row's strips are 1.5 times thicker). No icons on the bars."),
  ("studs_tabs_a.png", "6 Tabs, Seitenverhaeltnis 3:1",
   "Create ONE image, 3:1 landscape, pure magenta #FF00FF background. A 3 by 2 grid of 6 EMPTY tabs, each 3 times wider than high with chamfered TOP corners and flat bottom. Top row is the ACTIVE state (bright, raised, glossy): copper #D9833A, cyan #1EC8FF, violet #BC68FF. Bottom row is the INACTIVE state (same three colors but desaturated and darker, flat, no gloss, slightly lower). All tabs empty, no text, no icon.")],
 *NOREF, CHK + "- Leisten: Rinne und Fuellung je Zeile gleich gross (hoechstens 3 Prozent), Verhaeltnis ca. 12:1 (plus/minus 25 Prozent), Fuellfarbe je Zeile hoechstens 30 je Kanal vom Soll.\n- Tabs: aktiv heller und mit Glanz, inaktiv entsaettigt.\n", FIX)
P[6] = pack(6, "Slots, Karten und Seltenheitsformen",
 "Gegenstands-Slots in sechs Seltenheiten, Index-Karten (normal, gesperrt, neu) und Listenzeilen (normal, gewaehlt, gesperrt).",
 [("studs_slots_a.png", "6 Slots 3x2, Seitenverhaeltnis 3:2",
   "Create ONE image, 3:2 landscape, pure magenta #FF00FF background. A 3 by 2 grid of 6 EMPTY square item slots, each in its own equal cell with generous margin. Every slot is a chamfered square steel frame with a dark inset interior #1B2038 and a DIFFERENT rarity corner marker in the top-left corner plus a colored frame: (1) common: steel #B9C2D6 frame, round rivet marker; (2) rare: blue #4DA3FF frame, diamond marker; (3) epic: violet #BC68FF frame, hexagon marker; (4) legendary: gold #FFD23F frame, eight-tooth gear marker; (5) mythic: red-pink #FF4D6D frame, saw blade marker; (6) secret: pink #FF5CC8 frame, keyhole shield marker. The interiors are empty."),
  ("studs_karten_a.png", "3 Index-Karten, Seitenverhaeltnis 3:2",
   "Create ONE image, 3:2 landscape, pure magenta #FF00FF background. Three EMPTY portrait trading cards side by side, each 3:4, chamfered corners, steel frame with rivets, with a large empty dark picture window #1B2038 in the upper 65 percent and an empty brass name plate strip in the lower 20 percent. Card 1 NORMAL: full colors. Card 2 LOCKED: all grey-blue #5A5F70, flat, no gloss, picture window shows a dark silhouette-less empty field and a small brass padlock plate in the center. Card 3 NEW: like card 1 but with a gold #FFD23F frame and a small red #FF483E round dot badge at the top-right corner. No text."),
  ("studs_listenzeilen_a.png", "3 Listenzeilen, Seitenverhaeltnis 3:1",
   "Create ONE image, 3:1 landscape, pure magenta #FF00FF background. Three EMPTY list rows stacked vertically with gaps, each 10 times wider than high, chamfered ends, a small empty round slot (socket) at the left end and a small empty pill-shaped socket at the right end, flat dark interior #1B2038 inside a steel frame. Row 1 NORMAL. Row 2 SELECTED: gold #FFD23F frame, brighter interior. Row 3 LOCKED: grey-blue #5A5F70, flat, no gloss, a tiny brass padlock plate in the left socket. No text.")],
 *NOREF, CHK + "- Slots: 6 verschiedene Marker-Silhouetten, Rahmenfarbe je Slot hoechstens 30 je Kanal vom Soll.\n", FIX)
P[7] = pack(7, "Hintergruende und Muster",
 "Kachelbare Flaechen (Rautenblech, Lochblech, Zahnradband, Rost, Sechseckgitter, Warnstreifen) und ein Ladebild ohne Text.",
 [("studs_muster_a.png", "6 Muster-Kacheln 3x2, Seitenverhaeltnis 3:2",
   "Create ONE image, 3:2 landscape, pure magenta #FF00FF background. A 3 by 2 grid of 6 equally sized SQUARE pattern tiles with 24 px magenta gap, each tile a flat seamless-looking texture with NO outline and NO bevel (just texture to the tile edges): (1) dark diamond tread plate #1B2038 with raised #2A3158 diamonds, (2) perforated steel sheet with regular round holes on dark #101326, (3) a repeating band of small interlocking gears in dark steel, (4) worn rust brown #8F4A12 metal with subtle scratches, (5) hexagon honeycomb mesh in blue-grey on dark, (6) diagonal warning stripes in gold #FFD23F and dark #14100C. Low contrast so that UI can sit on top, except tile 6."),
  ("studs_ladebild_a.png", "Ladebild 16:9 ohne Text",
   "Create ONE image, 16:9 landscape, filling the whole frame (NO magenta in this one). A cartoon scrapyard at dusk seen from the front: piles of scrap metal, rusty barrels, a crane, and in the middle distance the silhouette of a giant robot made of scrap with two glowing cyan eyes #1EC8FF, a warm orange sky #D9833A fading to deep blue #1B2038 at the top, soft sun rays. Same chunky cartoon style with thick dark outlines #14100C and chamfered shapes. Leave the lower 25 percent calm and darker so a loading bar can sit there later. No text, no logo, no characters from other games.")],
 NOREF[0], "Hier laedst Du nichts hoch, sondern fuegst nur den Text ein. (Beim Ladebild gibt es keinen magentafarbenen Hintergrund, das ist so gewollt.)",
 CHK + "- Kacheln: Rand ohne Kontur und ohne Fase; Wiederholbarkeit per Python (Kante links gegen Kante rechts, Differenz klein) - sonst spiegele ich die Kachel.\n- Ladebild: unteres Viertel ruhiger (Varianz gemessen), keine Schrift.\n", FIX, voll=True)
HUDBASIS = " The screen is a phone in landscape, 16:9. Show only EMPTY placeholders (plates, bars, sockets, round icon sockets): NO text, NO numbers, NO letters, NO icons with meaning. Use these building blocks: chamfered steel plates, riveted title bands with a half-round notch at the left end, glossy buttons, trough bars with fills. The center area of the screen is a calm scrapyard scene background (blurred, dark) so the UI stands out."
P[8] = pack(8, "Komplette Bildschirm-Mockups als Stilziel (7 Bilder)",
 "Wie das fertige Spiel gesamt aussehen soll. Das sind Stilziele (Vergleichsbilder), kein Einbau. Gemini zeichnet hier ganze Bildschirme aus leeren Platzhaltern, damit ich Abstaende, Gewicht und Familienaehnlichkeit messe.",
 [("studs_mockup_hud_a.png", "Haupt-HUD",
   "Create a UI MOCKUP of the MAIN HUD of a mobile game." + HUDBASIS + " Layout (my own): top-left a round medallion socket with a horizontal health bar and a smaller shield bar next to it; top-center a small pill socket for a timer; top-right a row of three pill sockets for currencies each with a round icon socket on its left; left edge a vertical column of four square button sockets; right edge a vertical column of three square button sockets; bottom-center a large pill button socket and bottom-right a big round action button socket in green #43D959."),
  ("studs_mockup_kampf_a.png", "Kampf-HUD",
   "Create a UI MOCKUP of the COMBAT HUD of a mobile game." + HUDBASIS + " Layout (my own): top-center a wide boss health trough with a red fill and a notch-band label plate above it; top-left small health and shield bars; right side a big round attack button socket in red #FF483E with two smaller round skill button sockets arranged in an arc above-left of it, each with a circular cooldown ring; bottom-left a virtual stick ring; center-right a floating combo banner plate in copper with an empty pill beside it."),
  ("studs_mockup_shop_a.png", "Shop-Fenster",
   "Create a UI MOCKUP of a SHOP window on top of a dimmed scrapyard scene." + HUDBASIS + " Layout (my own): a centered window about 45 percent of the screen width, 4:3 proportions, with a copper title band that has a notch at the left end and a red close button at the top-right; inside: a row of three tabs, below a 3 by 2 grid of six item cards (empty picture window plus an empty price pill at the bottom), a violet premium card larger on the left."),
  ("studs_mockup_daily_a.png", "Daily-Fenster",
   "Create a UI MOCKUP of a DAILY REWARD window." + HUDBASIS + " Layout (my own): a centered window with a green title band; inside a 4 by 2 grid of day tiles where the first three tiles look finished (flat steel gray), the fourth tile is highlighted gold with an empty claim button below it, the remaining four are normal; a large green claim button at the bottom."),
  ("studs_mockup_index_a.png", "Index-Fenster",
   "Create a UI MOCKUP of a COLLECTION INDEX window." + HUDBASIS + " Layout (my own): a large window with a steel-blue title band, left a tall column of tab buttons, right a 5 by 3 grid of small trading cards, about a third of them locked (grey-blue), two with a gold frame and a red dot badge; at the top an empty wide progress trough."),
  ("studs_mockup_pass_a.png", "Season-Pass-Fenster",
   "Create a UI MOCKUP of a SEASON PASS window." + HUDBASIS + " Layout (my own): a wide window with a brass title band; inside two horizontal rows of reward sockets connected by a thin horizontal rail with small round rivets (top row free rewards, bottom row premium rewards with violet frames and brass edges), left an empty season medallion, bottom a wide gold experience trough and a violet premium purchase button."),
  ("studs_mockup_einstellungen_a.png", "Einstellungen-Fenster",
   "Create a UI MOCKUP of a SETTINGS window." + HUDBASIS + " Layout (my own): a narrow tall window with a steel title band; inside a vertical list of six rows, each row an empty label socket on the left and a control on the right: two toggle switches (one on in green, one off in grey), two sliders with a round handle, one dropdown plate, one small button; a red close button at the top-right.")],
 "optional (nur eigene Vorlage, nicht Pack 001): `C:\\Dev\\Roblox\\ScrapTitan\\docs\\ui-referenzen\\00_eigene-vorlagen\\zellen\\02_daily-rewards.png` bei Bild 1 nur als Stimmung fuer Glanz und Kontur",
 "Optional beim ersten Bild: Plus-Zeichen, \"Dateien hochladen\", die oben genannte Datei waehlen und davor den Satz einfuegen: \"The attached image is only a mood reference for outline and gloss. Do NOT copy its layout, colors, shapes, icons or text.\" Bei den anderen Bildern nichts hochladen.",
 "- Kein Text, keine Zahlen im Bild (Gemini schreibt hier gern Platzhaltertext; wenn ja, Folge-Prompt unten).\n- Familienaehnlichkeit mit Paket 01 bis 03: Konturfarbe, Fasen, Farben gemessen (hoechstens 30 je Kanal).\n- Kein Layout einer Referenz kopiert: ich vergleiche die Anordnung mit meiner Beschreibung.\n- Kontrast Platzhalter gegen Hintergrund mindestens 3:1.\n",
 "> Fix: remove ALL text, numbers and letters from the image; keep every plate and socket empty. Keep the layout. Keep thick dark outlines #14100C, chamfered 45-degree corners and light from the top left.\n", voll=True)
P[9] = """# PAKET 09: Zerlegung eines Mockups in Einzelteile

**Ziel:** Gemini zerlegt ein Mockup aus Paket 08 (oder ein Bild aus Paket 01 bis 07) in einzeln speicherbare Teile plus eine Liste, damit ich daraus Atlanten baue.
**Erwartete Dateien:** je Mockup ein Ordner `studs_zerlegung_<mockup>/` mit PNG-Teilen und eine Datei `studs_zerlegung_<mockup>.json`
**Referenzbilder zum Hochladen:** das Mockup selbst (eine Datei aus `docs\\ui-neubau\\studs\\eingang\\`, die Gemini in Paket 08 erzeugt hat; NIE Bilder aus `001_studs-ui-pack-2`)

## So gehst Du vor (hoechstens 5 Schritte)
1. Oeffne gemini.google.com, "Neuer Chat".
2. Klicke auf das Plus-Zeichen, "Dateien hochladen", waehle ein Mockup aus `docs\\ui-neubau\\studs\\eingang\\` (zum Beispiel `studs_mockup_hud_a.png`).
3. Kopiere den Prompt unten, fuege ihn ein, Enter.
4. Speichere die Bilder, die Gemini liefert, in `docs\\ui-neubau\\studs\\eingang\\studs_zerlegung_<mockup>\\` (Ordner neu anlegen, zum Beispiel `studs_zerlegung_hud`) und den Text der Liste als Datei `studs_zerlegung_hud.json` (rechts kopieren, in Editor einfuegen, speichern).
5. Schreib mir "Paket 09 ist da".

## PROMPT
```
I attach a UI mockup that I created myself with you. Split it into separate parts for use as game assets. Output: (A) each distinct UI element as its own PNG image on a pure magenta #FF00FF background, tightly cropped, in full resolution, named studs_<area>_<element>_<state>.png (for example studs_hud_button_round_normal.png); put repeated identical elements (for example the four square buttons of a column) only ONCE. (B) A JSON list, one object per element: {"file": "...", "x": ..., "y": ..., "width": ..., "height": ..., "role": "button|bar_trough|bar_fill|plate|socket|medallion|window_frame|title_band|tab|pill", "state": "normal|pressed|locked|done|active", "nine_slice": {"left": ..., "top": ..., "right": ..., "bottom": ...} or null, "uncertain": true or false, "note": "..."}. Mark every number you are not sure about with "uncertain": true and say why in "note". Do not invent elements that are not in the image. Do not add any text, letters or numbers to the images.
```

## Annahme-Checkliste (ich messe, Beweisstufe C)
- Jede Teil-PNG hat magenta Hintergrund (98 Prozent) und kein Text.
- JSON ist gueltig, Zahlen liegen im Bild (x plus Breite hoechstens Bildbreite).
- Stichprobe: Teile sitzen an den genannten Koordinaten im Original (Pixel-Vergleich hoechstens 10 Prozent Abweichung); alle als "uncertain" markierten pruefe ich einzeln.
- Doppelte Elemente nur einmal.

## Wenn es misslingt
> Fix: the JSON is not valid or the numbers are outside the image. Output only the JSON again, valid, with all numbers in pixels of the attached image. Re-export the parts that contain text or letters without them.
"""
import io
for n, s in P.items():
    open('../GEMINI_PAKETE/PAKET_%02d.md' % n, 'w', encoding='utf-8', newline='\n').write(s)
u = open('../GEMINI_PAKETE/00_UEBERSICHT.md', encoding='utf-8').read()
import re
u = re.sub(r"\| 0[1-3] \|(.*?)\| bereit \|", lambda m: m.group(0).replace("bereit", "angenommen"), u)
for nr, txt in {4: "Symbolsatz (Menue, Waehrung, Kampf, Fertigkeiten, Seltenheit) | 4", 5: "Leisten und Pillen | 2", 6: "Slots, Karten, Seltenheitsformen | 3", 7: "Hintergruende und Muster | 2", 8: "Bildschirm-Mockups als Stilziel | 7", 9: "Zerlegung eines Mockups | je Mockup"}.items():
    u = re.sub(r"\| 0%d \|[^\n]*\n" % nr, "| 0%d | %s | bereit |\n" % (nr, txt), u)
open('../GEMINI_PAKETE/00_UEBERSICHT.md', 'w', encoding='utf-8', newline='\n').write(u)
print('ok', {n: len(s) for n, s in P.items()})
