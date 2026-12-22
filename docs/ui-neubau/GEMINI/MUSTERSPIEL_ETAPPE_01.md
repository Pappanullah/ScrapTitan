# SCRAP TITAN, Musterspiel: Gemini-Prompt-Pakete, Etappe 1 (001 bis 030)

> **EINFACHSTER WEG:** Du musst die Prompts hier NICHT mehr von Hand kopieren. Lies `ANLEITUNG_IDIOTENSICHER.md` (gleicher Ordner) und doppelklicke dann `tools\gemini_alle.bat`. Der Rest dieser Datei ist nur noch Nachschlagewerk fuer Fortgeschrittene.


Alle Prompts sind Englisch (Gemini versteht sie so am besten), alles andere Deutsch. Dateinamen-Regel steht ganz unten.

## 0. So benutzt Du das

1. Erst den **KONSISTENZ-ANKER** (Abschnitt 1) in Gemini einfuegen, dann den Prompt des Pakets. Bei jedem Paket den Anker oder die Kurzfassung davor setzen.
2. **N1** (Standard-Negativliste, Abschnitt 2) hinter jeden Prompt setzen. Pakete mit Zusatz-Negativen nennen sie extra.
3. Ein Bild pro Anfrage. Gefaellt es nicht: Nachbesserungs-Satz aus dem Paket benutzen, nicht alles neu schreiben.
4. Speichere jedes Bild mit dem Dateinamen aus dem Paket.

## 1. KONSISTENZ-ANKER (lang, einmal ganz oben einfuegen)

```
STYLE ANCHOR "SCRAP TITAN": bright, cheerful, toy-like Roblox game art in the style of a premium kids' mobile game. Chunky rounded-square shapes with soft bevels, thick dark navy outlines (about 4 percent of object height, same weight everywhere), glossy plastic surfaces combined with polished brass and warm copper metal, visible rivets, small gears, steam puffs. Light always comes from the upper left, with a soft white highlight on the upper-left edges and a gentle darker-navy shadow on the lower-right edges. Saturated colors: amber orange (#F5A623), gold (#FFD24A), cyan (#27D3E6), magenta (#E23FA8), danger red (#E5483B), success green (#3FCB6B), on deep navy (#141B3A) and violet (#2A1F5C) backgrounds for interface; sunny sky blue and fresh green for the world. Never dark, never gray, never gritty. Characters are small friendly robots and chunky blocky humans with big heads, simple faces, no realistic proportions. Giant enemies are huge scrap-metal colossi that look imposing but goofy and friendly, never scary, no blood, no gore. All interface elements use the same corner radius (large, about 20 percent of button height), the same outline weight, and the same upper-left lighting. Rarity is never shown by color alone: Common has a plain round frame, Rare a frame with small corner studs, Epic a frame with a gear-toothed edge, Legendary a frame with a crown-shaped top and sparkle. Text in images is short, clean, bold rounded sans-serif (like Fredoka), perfectly spelled, only letters, digits and ordinary punctuation. Absolutely no emoji, no glyph symbols, no text characters used as icons; every icon is a painted picture in the same toy style. Everything is original; no known brands, characters or logos.
```

**Kurzfassung (fuer lange Prompts):**
```
Style anchor SCRAP TITAN: bright toy-like Roblox kids game art, chunky rounded shapes, thick navy outlines, glossy plastic with brass and copper, rivets and gears, light from upper left, saturated amber/gold/cyan/magenta/red/green on navy and violet, friendly never scary, clean bold rounded font, no emoji, no glyph symbols, all icons painted.
```

## 2. N1: Standard-Negativliste (hinter jeden Prompt)

```
NEGATIVE: emoji, glyph symbols, unicode icons, watermark, signature, blurry or distorted or misspelled text, extra letters, photorealism, 3D render with realistic textures, gray or desaturated palette, dark gloomy mood, horror, blood, gore, weapons pointed at people, real brand logos, copyrighted characters, existing game UI copies, cropped edges, UI elements cut off, tiny unreadable text.
```

## 3. Selbstkritik zu dieser Etappe (drei Zeilen)

- Am schwaechsten: Pakete 018 bis 027 (erste fuenf Minuten) haengen am gleichen Handy-Bildaufbau; Gemini kann die Reihenfolge der HUD-Teile verschieben, daher immer das feste Layout aus Paket 028 mitgeben.
- Es fehlt noch: Tablet-, Ultrawide- und Klein-Handy-Varianten der Fenster (Etappe 5 und folgende), Tonkarten sind hier nur kurz je Paket.
- Widerspruchsrisiko: Schriftgroesse 14 px ist in Bildern nicht messbar; ich beschreibe sie als "large, readable". Spaeter beim Nachbau gegen echte Pixel pruefen.

---

# A. GESAMTBILD UND WELT

## 001 Key-Art: Der erste Titan faellt

- **Zweck:** Referenz fuer Titelbild, Store-Seite und die gesamte Stimmung.
- **Dateiname:** `REF_ART_001_KeyArt_Titanfall.png`
- **Prompt:**
```
Wide cinematic key art, 16:9, 3840x2160. A huge friendly scrap-metal colossus robot (rusty orange and brass body, one big round yellow eye, rivets, a propeller on its head, smoke puffs) is falling from a bright blue sky with white fluffy clouds toward a small colorful toy-like island. Foreground bottom left: a chunky blocky player hero in an amber vest, brass backpack and goggles, standing on a round cyan spawn platform, holding a glowing cyan cutter tool and looking up with excitement, seen from slightly below, medium-wide camera distance. Foreground bottom right: a small friendly robot pet (round copper body, big blue eyes) jumping with joy. The island has a green hill, a red-roof workshop, a brass dock with a crane, a small Ferris wheel, a windmill and a blimp in the sky with the text "SCRAP TITAN" on its side. Golden gears and coins sparkle in the air, impact shock rings are hinted on the island ground below the falling titan. Warm sunlight from the upper left, long soft shadows to the lower right. Colors: sunny sky blue, fresh green, amber, gold, copper, cyan accents. Mood: exciting, adventurous, funny, safe for ages 8 and up. Leave the top center free for a logo. Ultra clean game-art finish, crisp outlines, high detail, 4K.
```
- **Zusatz-Negativ:** scary eyes, fire destroying the island, people in danger.
- **Varianten:** Abend-Version (orange Sonnenuntergang), Hochformat 9:16 fuer Handy-Store, Version ohne Text.
- **Gemini macht oft falsch:** Titan wirkt bedrohlich oder zu realistisch; Blimp-Text wird zu "SCRAP TITANS". **Nachbessern:** "Make the colossus goofy and friendly with a big round eye. The blimp text must read exactly SCRAP TITAN, two words, no S at the end."

## 002 Logo, Hauptvariante

- **Zweck:** Das eine verbindliche Logo.
- **Dateiname:** `REF_ART_002_Logo_Haupt.png`
- **Prompt:**
```
Game logo on a plain flat soft navy background, 16:9, 3000x1688, centered, no scene. The text "SCRAP TITAN" in two stacked lines: "SCRAP" on top, "TITAN" below slightly larger. Letters are extra-bold, chunky, rounded blocky capitals made of glossy amber-orange plastic with a thick dark navy outline, a gold highlight on the upper-left edges, and brass rivets in the corners of letters. Behind the letters sits a large copper gear partly hidden, with a smaller brass gear to the right, both with thick outlines. A small cyan spark and two steam puffs near the letter T. The letter O in "TITAN" does not exist, so keep the spelling exactly T I T A N. A thin brass banner ribbon under the text is empty (no text). Lighting from the upper left, soft shadow to the lower right, subtle bevel. Flat vector-like toy-game finish, crisp, very readable even at 10 percent size. Colors: amber, gold, copper, brass, cyan accent, navy outline. Style anchor SCRAP TITAN: bright toy-like Roblox kids game art, thick navy outlines, glossy plastic with brass and copper, rivets and gears, light from upper left. 4K.
```
- **Zusatz-Negativ:** extra words, tagline text, shadows that blur the letters.
- **Varianten:** hell auf dunkel, dunkel auf hell, einzeilig quer, nur Zahnrad-Zeichen.
- **Oft falsch:** Buchstaben vertauscht ("SRCAP"). **Nachbessern:** "Spell exactly S C R A P on the first line and T I T A N on the second line. No other text."

## 003 Logo-Blatt: alle Varianten

- **Zweck:** Zeigt, wie das Logo in jeder Groesse und Farbe benutzt wird.
- **Dateiname:** `REF_ART_003_Logo_Varianten.png`
- **Prompt:**
```
Logo sheet, 16:9, 3840x2160, neutral light-gray-blue background, a clean 3 by 2 grid with thin dividers. Each cell shows the same game logo "SCRAP TITAN" (chunky amber plastic capitals, thick navy outline, copper and brass gears behind, rivets). Cell 1: stacked two-line logo on navy. Cell 2: one-line wide logo "SCRAP TITAN" on white. Cell 3: square emblem only, a copper gear with a small friendly robot eye in the middle, no text. Cell 4: small version at 64 pixels height shown next to a 256 pixels version to prove readability. Cell 5: monochrome white logo on solid violet. Cell 6: logo with a golden anniversary ribbon reading "NEW". Under each cell a tiny label in clean sans-serif: "Haupt", "Quer", "Zeichen", "Klein", "Weiss", "Neu". Consistent upper-left lighting, same outline weight in every cell, toy-like Roblox kids game art, brass and copper metals, saturated colors, perfectly spelled text, 4K.
```
- **Zusatz-Negativ:** different fonts between cells, missing outline.
- **Varianten:** Englische Labels ("Main", "Wide", "Mark", "Small", "White", "New").
- **Oft falsch:** Zellen unterschiedlich gross. **Nachbessern:** "All six cells must be exactly the same size, same margins, same outline thickness."

## 004 App-Icon

- **Zweck:** Das Spiel-Icon (Roblox-Erlebnis-Symbol).
- **Dateiname:** `REF_ART_004_AppIcon.png`
- **Prompt:**
```
Square game icon, 1:1, 1024x1024, no rounded mask applied (full bleed square so the platform can crop it). Center: the friendly face of a goofy scrap-metal colossus robot, front view, close-up, one large round yellow glowing eye and one smaller brass eye with a rivet, a little propeller on top, orange and copper plates, a tiny smile made of bolts. Behind it a bright sunburst in gold and amber, cyan sky at the top corners, green island strip at the bottom. A small cyan cutter beam sparks at the lower right and three golden gears float at the left. Thick navy outline, glossy plastic highlights from the upper left, strong silhouette that is readable at 64 pixels. Optional small text only: none. Saturated colors, cheerful, kids game, premium mobile-game polish.
```
- **Zusatz-Negativ:** any text, border frame, logo letters.
- **Varianten:** Winter (Schnee-Muetze), Halloween-frei (kein Gruseln, nur Kuerbis-Muetze), Jubilaeum (Goldrahmen).
- **Oft falsch:** Gemini schreibt Text hinein. **Nachbessern:** "Remove all text. The image has no letters at all."

## 005 Thumbnail Action

- **Zweck:** Referenz fuer die Roblox-Thumbnails.
- **Dateiname:** `REF_ART_005_Thumbnail_Action.png`
- **Prompt:**
```
Roblox experience thumbnail, 16:9, 1920x1080. Dramatic close action: the chunky hero in amber vest and goggles, medium close-up from slightly below, swinging a glowing cyan cutter into the leg of a giant orange scrap robot; a big burst of sparks, golden gears and coins flying toward the camera. The robot fills the right half, the hero the lower left. Behind them a bright sky with a Ferris wheel and a blimp. Text in the upper left in thick amber plastic letters with navy outline: "CUT GIANTS!" and below it smaller "Earn. Upgrade. Repeat." Exaggerated toy-like perspective, strong depth, bright saturated colors, light from upper left, clear focal point, high contrast, readable at small size. Style anchor SCRAP TITAN: bright toy-like Roblox kids game art, thick navy outlines, glossy plastic with brass and copper, no emoji, no glyph symbols.
```
- **Zusatz-Negativ:** realistic sparks that look like fire damage, blood.
- **Varianten:** deutsch ("RIESEN ZERLEGEN!", "Verdienen. Aufwerten. Nochmal."), Nacht-Variante.
- **Oft falsch:** Punkte im englischen Untertitel verschwinden. **Nachbessern:** "Keep the periods: Earn. Upgrade. Repeat."

## 006 Hauptmenue Handy quer

- **Zweck:** Das Startbild vor dem Spiel (Play, Optionen, Sprache).
- **Dateiname:** `REF_UI_006_Hauptmenue_Handy_EN.png`
- **Prompt:**
```
Mobile game main menu screenshot, landscape 19.5:9, 2532x1170, as a real game interface, hero scene in the background: blurred sunny toy island with the colossus falling in the far distance. Left third: the game logo "SCRAP TITAN" stacked in amber plastic letters. Center left below the logo: one very large primary button, green with gold rim and brass rivets, reading "PLAY", about 300 pixels wide and 90 pixels high, clearly in the thumb zone. Under it two smaller secondary buttons side by side, cyan, reading "SETTINGS" and "LANGUAGE", each at least 150 by 60 pixels. Right third: the hero character in a happy idle pose next to a small robot pet. Top right corner: a small round gear button for options and a small round button with a painted gift icon. Bottom center: small clean text "Version 1.0". Bottom left: a tiny painted sound-on speaker icon in a round button. Dark navy translucent panel behind the buttons for contrast. Large readable text, bold rounded font, all icons painted pictures, 14 pixel minimum text size equivalent, consistent corner radii and upper-left light. Toy-like Roblox kids game art, brass and copper, saturated colors.
```
- **Zusatz-Negativ:** text characters used as icons, ASCII arrows.
- **Varianten:** DE ("SPIELEN", "OPTIONEN", "SPRACHE"), Tablet, Klein-Handy, gesperrt-Zustand ("Loading").
- **Oft falsch:** Knoepfe zu klein, Schrift schwimmt. **Nachbessern:** "Make the PLAY button twice as large and the text inside it centered and very bold."

## 007 Weltkarte aus der Luft

- **Zweck:** Wie die Welt als Ganzes aussieht, mit allen 11 Gebieten und ihrer Lage.
- **Dateiname:** `REF_ART_007_Weltkarte_Luft.png`
- **Prompt:**
```
Top-down isometric aerial overview of a whole toy-like game world, 16:9, 3840x2160. Eleven floating islands connected by brass bridges, rail rides and sky ramps, arranged in a loose ring around a glowing center. Start island in the lower center: green, small, with a red-roof workshop, round cyan spawn platform and a brass dock. Next to it: a sunny harbor with ships and cranes; a foundry island with chimneys and glowing orange furnaces; a lava forge island with red rock and magma rivers (still friendly, no danger); an ice factory island with white and cyan crystals; a sky archipelago of small islands with clouds; an abyss wreck island with a sunken big ship; an acid swamp island in toxic-but-cute green and purple; a neon playground island with colorful lights and a roller coaster; a gear desert island with sand and huge copper gears; and in the upper center a reactor core island with a glowing cyan ring. Each island has a small floating name flag in clean bold font: "Scrap Island", "Harbor", "Foundry", "Lava Forge", "Ice Factory", "Sky Archipelago", "Abyss Wreck", "Acid Swamp", "Neon Playground", "Gear Desert", "Reactor Core". Bright daylight from the upper left, soft clouds at the edges, saturated cheerful colors, extremely clean readable layout, thick navy outlines, toy-like.
```
- **Zusatz-Negativ:** dead dark wasteland, misspelled flag text.
- **Varianten:** Abend, Nacht (Lichter an), deutsche Flaggen ("Schrottinsel", "Hafen", "Giesserei", "Magma-Schmiede", "Eisfabrik", "Himmels-Archipel", "Abgrund-Wrack", "Saeure-Moor", "Neon-Spielplatz", "Zahnrad-Wueste", "Reaktorkern").
- **Oft falsch:** falsche Zahl Inseln, Texte vermischt. **Nachbessern:** "Draw exactly eleven islands and one flag per island. Check each flag spelling."

## 008 Karten-Fenster im Spiel (Handy quer)

- **Zweck:** Referenz fuer das MAP-Fenster mit Gebietsbildern.
- **Dateiname:** `REF_UI_008_Karte_Fenster_Handy_EN.png`
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170. In the background the blurred game world; in the center a large rounded window with a thick brass and navy frame and a cyan title bar reading "MAP" with a small painted map icon at the left and a large red round close button with a painted white cross at the top right. Inside the window a grid of eleven zone cards in three rows (4, 4, 3 cards). Each card is a rounded rectangle at least 150 by 70 pixels with a small painted round zone picture on the left (island, harbor, furnace, lava, ice, clouds, shipwreck, swamp, neon, gear desert, reactor) and bold text: "Scrap Island", "Harbor", "Foundry", "Lava Forge", "Ice Factory", "Sky Archipelago", "Abyss Wreck", "Acid Swamp", "Neon Ruins", "Gear Desert", "Reactor Core". The current zone card has an amber glow and the small text "You are here". Unlocked cards are saturated; locked cards are dimmed with a painted padlock and the small text "Locked". At the bottom a text line "Tap an island." Light from upper left, thick outlines, rarity-free, painted icons only, toy-like Roblox kids game art.
```
- **Varianten:** DE ("KARTE", "Du bist hier", "Gesperrt", "Tippe auf eine Insel."), Klein-Handy, Tablet, Zustand "alles frei".
- **Zusatz-Negativ:** text characters as icons.
- **Oft falsch:** Karten abgeschnitten. **Nachbessern:** "Keep all eleven cards fully inside the window with equal margins."

## 009 Schrottinsel Panorama, Tag

- **Zweck:** Look der Startinsel am Tag.
- **Dateiname:** `REF_ART_009_Schrottinsel_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, daytime. The start island seen from the spawn platform at eye height, medium-wide camera. Center: a round cyan and yellow spawn platform with a soft glow ring and a cream-colored path leading forward. Left: a red-roof workshop with a brick chimney and steam, a wooden notice board "TEAM GOAL" with a progress bar. Center distance: a Ferris wheel with colorful gondolas and a big orange scrap titan standing far away like a statue-toy. Right: a brass dock with a blue crane, shipping crates, a tin-roof market stall with a striped awning. Between: lush green grass patches, round pastel trees, little flowers, small scrap piles with gears. Bright blue sky, fluffy clouds, a blimp reading "SCRAP TITAN" high above. Light from upper left with soft long shadows. Chunky toy-like geometry, thick navy outlines, glossy plastic, brass and copper accents, saturated colors, joyful atmosphere, kids game, very clean.
```
- **Zusatz-Negativ:** realistic grass textures, gray concrete.
- **Varianten:** Handy-Hochformat-Ausschnitt, Kamera naeher (28 studs) und weiter.
- **Oft falsch:** Zu viel Detail, wird fotorealistisch. **Nachbessern:** "Simplify surfaces, make shapes chunkier and flatter like toy blocks."

## 010 Schrottinsel Abend

- **Zweck:** Abendstimmung, gleiche Szene.
- **Dateiname:** `REF_ART_010_Schrottinsel_Abend.png`
- **Prompt:**
```
Exact same island scene and camera as the daytime start island panorama (spawn platform center, red-roof workshop left, brass dock with crane right, Ferris wheel in the distance), 21:9, 5040x2160, but at golden sunset. Sky gradient from warm amber to pink and violet, long orange light from the upper left, soft magenta shadows to the lower right. The Ferris wheel lights are on in warm yellow, workshop windows glow amber, the dock lamps are lit, the spawn platform glows brighter in cyan. Steam from the chimney glows gold. Small fireflies as soft yellow dots. Colors stay saturated and friendly, no dark gloom; shadows are colorful violet, not black. Thick navy outlines, glossy plastic highlights, brass and copper, toy-like Roblox kids game art, cinematic yet cheerful.
```
- **Zusatz-Negativ:** dark shadows, black areas, horror silhouettes.
- **Varianten:** Nacht (Paket 011), Sonnenaufgang.
- **Oft falsch:** Szene weicht von der Tagesversion ab. **Nachbessern:** "Keep all buildings in exactly the same positions as the day image; only change lighting and sky."

## 011 Schrottinsel Nacht

- **Zweck:** Nacht ohne Duesternis.
- **Dateiname:** `REF_ART_011_Schrottinsel_Nacht.png`
- **Prompt:**
```
Same island scene and camera as the day panorama, 21:9, 5040x2160, but at a bright, friendly night. Deep navy-violet sky full of big soft stars and a huge friendly crescent moon at the upper left, light cyan moonlight from the upper left. The island glows: string lights across the dock in warm yellow, neon-cyan edge lights on the spawn platform, lit windows in the workshop, the Ferris wheel with colorful glowing gondolas, little floating golden gear sparkles. Shadows are deep blue, never black. Colors stay saturated: cyan, magenta, amber highlights against navy and violet. Atmosphere cozy and magical, like a toy at night, safe for kids ages 8 and up. Thick outlines, glossy toy-plastic, brass and copper, clean game art.
```
- **Zusatz-Negativ:** scary fog, creepy trees, black shadows.
- **Varianten:** mit Nebel, mit Schnee, mit Feuerwerk.
- **Oft falsch:** Wird zu dunkel. **Nachbessern:** "Increase brightness and saturation, lift all shadows to blue, add more glowing lights."

## 012 Schrottinsel Wetter: Regen und Sturm

- **Zweck:** Wetter-Look ohne Duesternis.
- **Dateiname:** `REF_ART_012_Schrottinsel_Wetter.png`
- **Prompt:**
```
Four-panel weather sheet, 2 by 2 grid, 16:9 overall, 3840x2160, each panel the same start island scene from the spawn platform, same camera. Panel 1 top left, label "Rain": thick friendly raindrops as long blue streaks, shiny wet grass, puddles reflecting colors, a rainbow tint, soft gray-blue clouds that are still bright. Panel 2 top right, label "Storm": strong wind bending round trees, flying leaves and a few flying gears, orange-violet clouds with cyan lightning bolts far away, the blimp tilting. Panel 3 bottom left, label "Fog": soft white-pink fog layers around buildings, glowing lamps. Panel 4 bottom right, label "Snow": soft big snowflakes, white caps on roofs, cheerful. All panels keep saturated colors, thick navy outlines, toy-like plastic look, light from upper left, kids-friendly, labels in clean bold rounded font in a small amber tag at each panel top left.
```
- **Zusatz-Negativ:** dangerous looking tornado, dark thunderstorm.
- **Varianten:** Saeureregen (gruen-lila), Lavaregen (orange Funken, harmlos), DE-Labels ("Regen", "Sturm", "Nebel", "Schnee").
- **Oft falsch:** Panels haben verschiedene Szenen. **Nachbessern:** "Use the identical island layout in all four panels."

## 013 Spawn-Plattform und Dock nah

- **Zweck:** Wichtigste Orte der Kernschleife in der Naehe: Spawn, Dock-Verkauf.
- **Dateiname:** `REF_ART_013_Spawn_Dock_Nah.png`
- **Prompt:**
```
Close-up game environment art, 16:9, 3840x2160, camera at hero eye height, near distance. Left: the round cyan spawn platform with a glowing yellow ring, small brass bolts around its rim. Right: the sell dock station, a chunky brass kiosk with a striped amber awning, a large round glowing sell pad on the floor with a painted gold coin on it, a sign above the kiosk "SELL HERE" in amber plastic letters, a small robot cashier with a round head and a cap behind the counter, a conveyor of crates in the back, a blue crane arm above. A trail of golden gears on the floor leads from the left to the right. Soft white-yellow glow around the sell pad to attract attention. Light from the upper left, thick navy outlines, saturated amber, gold and cyan, glossy plastic and brass, toy-like Roblox kids game art, clean and readable.
```
- **Zusatz-Negativ:** realistic dock, rust horror.
- **Varianten:** voller Rucksack-Variante mit Pfeil ueber der Verkaufsflaeche, DE ("HIER VERKAUFEN").
- **Oft falsch:** Text unsauber. **Nachbessern:** "The sign text must be exactly SELL HERE."

---

# C. SPIELFIGUR UND AUSRUESTUNG (Start)

## 014 Spielfigur neutral, Drei-Ansichten

- **Zweck:** Verbindliches Aussehen der Hauptfigur.
- **Dateiname:** `REF_CHAR_014_Figur_Neutral_3Ansichten.png`
- **Prompt:**
```
Character turnaround sheet on a plain light-gray-blue background, 16:9, 3840x2160. One chunky, blocky toy-like hero with a big head, simple friendly face with two round eyes and a small smile, tan skin, short brown hair, protective brass goggles pushed up on the forehead. Amber orange vest with a gold zipper, light blue shirt, dark navy trousers with copper knee pads, brown boots with brass buckles, a brass backpack with two copper tanks and a green fill-level gauge, a belt with a small cyan cutter tool. Three views left to right: front, side, back, full body, standing neutral pose, equal height, same scale, lined up on a thin floor line. Under the sheet three small labels in bold clean font: "Front", "Side", "Back". Light from the upper left, thick navy outline, glossy plastic, brass and copper metal, rivets, toy-like Roblox kids game art. Palette swatches (five small circles: amber, gold, cyan, navy, copper) at the right edge without any text.
```
- **Zusatz-Negativ:** realistic anatomy, weapons that look like guns.
- **Varianten:** Maennlich (Paket 015), Weiblich (016), mit Hut, Laufen/Springen/Schneiden-Pose.
- **Oft falsch:** Die drei Ansichten sind drei verschiedene Figuren. **Nachbessern:** "Draw the same character three times from three sides; identical colors and proportions."

## 015 Spielfigur maennlich

- **Zweck:** Maennliche Variante, gleicher Stil.
- **Dateiname:** `REF_CHAR_015_Figur_Maennlich.png`
- **Prompt:**
```
Character art on a soft sunny gradient background, 3:4, 1536x2048, full body, slight low camera, medium distance. A chunky blocky toy-style young man hero: slightly broader shoulders, short spiky dark hair, a small cap with brass goggles on top, friendly grin with a small gap tooth. Amber orange work vest with gold zipper, light blue sleeves, navy cargo trousers with copper knee pads, brown boots with brass buckles, brass backpack with two copper tanks and a green gauge, a belt with a cyan cutter tool. Dynamic pose: one foot forward, the cutter held ready with a soft cyan glow, other hand open. A small cyan spark trail. Shapes are rounded blocks, thick navy outline, glossy plastic highlights from the upper left, soft shadow to the lower right. Same style as the neutral hero turnaround: bright, toy-like Roblox kids game art, brass and copper, saturated colors, friendly and heroic, no realism.
```
- **Zusatz-Negativ:** muscle realism, beard stubble, scars.
- **Varianten:** Ausruestungsstufen 1 bis 10 (siehe Etappe 3), Farbvarianten Cyan, Magenta, Gruen.
- **Oft falsch:** Wird fotorealistisch. **Nachbessern:** "Flatten the face and make it more toy-like with simple dot eyes."

## 016 Spielfigur weiblich

- **Zweck:** Weibliche Variante, gleiche Ausruestung.
- **Dateiname:** `REF_CHAR_016_Figur_Weiblich.png`
- **Prompt:**
```
Character art on a soft sunny gradient background, 3:4, 1536x2048, full body, slight low camera, medium distance. A chunky blocky toy-style young woman hero with a big head, a high ponytail of dark purple hair tied with a brass ring, brass goggles on the forehead, friendly smile. Amber orange work vest with gold zipper, light blue sleeves, navy shorts over striped leggings with copper knee pads, brown boots with brass buckles, brass backpack with two copper tanks and a green gauge, a belt with a cyan cutter tool. Dynamic pose: leaning forward, cutter ready with a soft cyan glow, one hand giving a thumbs-up. Same proportions and same equipment as the male hero, only the hair and clothing details differ. Thick navy outline, glossy plastic highlights from the upper left, soft shadow lower right, toy-like Roblox kids game art, brass and copper, saturated colors, friendly and heroic.
```
- **Zusatz-Negativ:** realistic body shape, sexualized pose.
- **Varianten:** Neutral (kurze Haare, Weste), Pose Springen.
- **Oft falsch:** Ausruestung unterscheidet sich zur maennlichen Figur. **Nachbessern:** "Keep exactly the same backpack, vest colors, tool and boots as the male hero."

## 017 Startausruestung Stufe 1, Blatt

- **Zweck:** Wie die erste Ausruestung aussieht (Klinge, Packriemen, Stiefel, Helm).
- **Dateiname:** `REF_ITEM_017_Startausruestung_Stufe1.png`
- **Prompt:**
```
Equipment icon sheet on a neutral light navy background, 16:9, 3840x2160, a 4 by 2 grid of round-cornered cards, each card a painted item on a soft glow circle with a short bold label under it. Card 1 "Blade": a simple stubby cyan energy cutter with a brass handle. Card 2 "Pack Strap": brass backpack with two small copper tanks. Card 3 "Boots": brown boots with brass buckles and tiny copper springs. Card 4 "Helmet": a round amber helmet with a clear visor and a small gear on top. Card 5 "Gloves": gray work gloves with brass studs. Card 6 "Jetpack": a small copper jetpack with a tiny blue flame. Card 7 "Hoverboard": a cyan flat board with two small brass thrusters. Card 8 "Magnet": a red and silver U magnet with a gold ring. All items are level 1 (plain, few details), plastic and brass, consistent upper-left light, thick navy outlines, rarity frames all "Common" (plain round frame). Icons only as painted pictures, no text characters used as symbols. Toy-like Roblox kids game art, saturated colors.
```
- **Zusatz-Negativ:** realistic weapons, laser guns.
- **Varianten:** Stufen 2 bis 10 (Etappe 3), Zustand gesperrt (Schloss).
- **Oft falsch:** Ein Item fehlt. **Nachbessern:** "Draw exactly eight cards: Blade, Pack Strap, Boots, Helmet, Gloves, Jetpack, Hoverboard, Magnet."

---

# E. OBERFLAECHE: ERSTE FUENF MINUTEN (Schritt fuer Schritt)

**Fester Layout-Baustein fuer ALLE HUD-Prompts (immer mitgeben):** Handy quer, 19.5:9. Oben mittig: Level-Leiste mit Text "Level 1 Scrap Kraken, 100 percent, 3:40 min". Oben links: Geld-Feld "$4,980" mit gemaltem Rucksack-Symbol und darunter "Bag 0/42 kg" mit Fuell-Balken. Oben rechts: rundes Zahnrad-Knopf (Optionen) und darunter eine Bonus-Pille "Bonus 4:40" mit gemaltem Geschenk. Links unten: Knopfreihe "SHOP [B]" (amber) und "MORE [N]" (cyan, mit roter Hinweis-Kugel), darunter drei kleine Knoepfe "MAP" (cyan), "GEAR" (amber), "BOOK" (violett). Unten mittig: gruene Kaufleiste "Buy now: Power". Unten rechts: grosser runder Sprungknopf und kleiner Schnitt-Knopf "CUT [E]" in Amber. Links unten ein Bewegungs-Stick als halbtransparenter Kreis. Alle Knoepfe mindestens 48 px.

## 018 Schritt 1: Ankunft (0 bis 3 Sekunden)

- **Zweck:** Erster Eindruck: sofort klar, was zu tun ist.
- **Dateiname:** `REF_UI_018_Erste5min_01_Ankunft_EN.png`
- **Prompt:**
```
Mobile game screenshot, landscape 19.5:9, 2532x1170, the moment the player arrives. The hero stands on the cyan spawn platform in the middle, small toy island around, a big friendly orange scrap titan far in the sky above like a stage prop. Interface layout: top center a rounded level bar with the text "Level 1 Scrap Kraken - 100% - 3:40 min"; top left a dark navy money panel "$0" with a painted backpack and a small fill bar "Bag 0/42 kg"; top right a round gear options button and a bonus pill "Bonus 4:40" with a painted gift. Bottom left a start menu row of two buttons: amber "SHOP [B]" with a painted coin stack and cyan "MORE [N]". Bottom center a large friendly speech banner in amber and navy reading "Wait for the Titan - then CUT it!" with a big painted yellow arrow pointing up. Bottom right a large round jump button and a CUT button "CUT [E]". Left bottom a transparent movement stick. All buttons at least 48 pixels, readable bold rounded font, painted icons only, light from upper left, toy-like Roblox kids game art, bright and clear.
```
- **Zusatz-Negativ:** crowded interface, tiny text.
- **Varianten:** DE ("Warte auf den Titan - dann SCHNEIDE!"), Klein-Handy, Tablet.
- **Oft falsch:** Zu viele Elemente. **Nachbessern:** "Remove all elements not listed. Only the listed buttons and banner."

## 019 Schritt 2: Der Titan faellt (3 bis 8 Sekunden)

- **Dateiname:** `REF_UI_019_Erste5min_02_Titanfall_EN.png`
- **Zweck:** Warnung und Spannung, ohne Menu-Chaos.
- **Prompt:**
```
Mobile game screenshot, landscape 19.5:9, 2532x1170. The huge orange scrap titan is falling toward the island, big in the upper center with motion streaks and puffs of steam, the sky glowing amber around it. On the ground a large red-orange warning circle shows the impact zone with the painted text "LANDING ZONE" at its edge, thick dashed border, safe distance indicated by a green circle ring around the hero. The hero runs toward the safe ring, camera behind and slightly above, medium distance. The interface: same layout as the arrival screen (level bar, money panel, bonus pill, start menu, jump and cut buttons). In the upper middle under the level bar a big banner in danger red and navy: "Titan incoming!" with a painted exclamation mark in a red triangle. Light from upper left, strong motion feel, saturated friendly colors, thick navy outlines, toy-like Roblox kids game art. A small painted siren icon at the left of the banner.
```
- **Zusatz-Negativ:** realistic explosions, fire destroying houses.
- **Varianten:** DE ("Titan im Anflug!", "LANDEZONE"), Einschlag-Frame, Zeitlupen-Frame.
- **Oft falsch:** Ausrufezeichen als Textzeichen. **Nachbessern:** "The exclamation mark must be a painted icon inside a red triangle, not a text character."

## 020 Schritt 3: Der erste Schnitt (unter 10 Sekunden)

- **Dateiname:** `REF_UI_020_Erste5min_03_ErsterSchnitt_EN.png`
- **Zweck:** Der Schnitt-Moment: Funken, Trefferanzeige.
- **Prompt:**
```
Mobile game screenshot, landscape 19.5:9, 2532x1170. The titan has landed and stands in the center. The hero in front of its leg, close camera slightly above and behind, swings the glowing cyan cutter into an orange armor plate, sparks and small golden gears burst out, a bright white-cyan impact flash. Above the hit spot a floating damage number in white with a navy outline "+120" and smaller yellow "x2". The titan has a big painted health bar over its head in green and red with the text "Scrap Colossus - 94%". The interface keeps the standard layout. Bottom center a pulsing green hint banner "Hold CUT to keep cutting" with a painted hand icon, bottom right the CUT button glows amber and is slightly pressed, bright halo around it. Light from upper left, thick navy outlines, plastic and brass, toy-like Roblox kids game art, energetic but not violent.
```
- **Zusatz-Negativ:** blood, realistic metal destruction, screams.
- **Varianten:** DE ("Halte SCHNEIDEN gedrueckt"), Schadensstufen, kritischer Treffer (Gold).
- **Oft falsch:** Zahlen mit Sonderzeichen. **Nachbessern:** "Use only plus sign, digits and the letter x; no special symbols."

## 021 Schritt 4: Beute einsammeln (unter 25 Sekunden)

- **Dateiname:** `REF_UI_021_Erste5min_04_Beute_EN.png`
- **Zweck:** Erste Belohnung sichtbar und greifbar.
- **Prompt:**
```
Mobile game screenshot, landscape 19.5:9, 2532x1170. A freshly cut titan leg lies on the ground bursting open, many glowing scrap pieces, golden gears and a few coins fly in arcs toward the hero's backpack (magnet effect with thin golden trails). Floating pickup text rises: "+$160" in green and "Scrap x3" in white. In the top left the money panel counts up to "$160" with a little bounce, the bag bar shows "Bag 6/42 kg" with a green fill. A small painted toast slides in on the right: a rounded navy panel with a painted gear icon and the text "First scrap!" in amber. Hero mid-run collecting, camera medium close. The rest of the standard HUD is visible. Light from upper left, warm gold glow, thick outlines, saturated friendly colors, toy-like Roblox kids game art.
```
- **Varianten:** DE ("Erster Schrott!"), seltene Beute (Rahmen mit Zacken und "Rare"), Kern-Beute.
- **Zusatz-Negativ:** cash notes as emoji, glyph coins.
- **Oft falsch:** Muenzen als Textzeichen. **Nachbessern:** "Draw painted gold coins, not coin symbols."

## 022 Schritt 5: Rucksack fast voll (30 bis 60 Sekunden)

- **Dateiname:** `REF_UI_022_Erste5min_05_RucksackVoll_EN.png`
- **Zweck:** Rucksack-Fuellstand und Hinweis zum Dock.
- **Prompt:**
```
Mobile game screenshot, landscape 19.5:9, 2532x1170. The hero walks on the island with a heavy brass backpack that glows amber at the tanks. The top left bag bar is almost full in orange and red, text "Bag 40/42 kg", with a little shaking animation hinted by two small motion lines. A big friendly banner at the top center in amber and navy: "Bag almost full - go to the Dock!" with a painted arrow icon pointing right and a small painted dock icon. In the world a bright golden floor arrow trail leads from the hero to the dock in the distance, which glows with a light column. The standard HUD layout stays. Light from upper left, thick navy outlines, saturated colors, toy-like Roblox kids game art, clear and helpful, nothing crowded.
```
- **Varianten:** Voll ("Bag full!") mit roter Leiste, DE ("Rucksack fast voll - ab zum Dock!").
- **Zusatz-Negativ:** warning text in red caps overload, arrows as text characters.
- **Oft falsch:** Pfeil als Textzeichen. **Nachbessern:** "The arrows are painted, thick, 3D toy arrows."

## 023 Schritt 6: Am Dock verkaufen

- **Dateiname:** `REF_UI_023_Erste5min_06_Verkaufen_EN.png`
- **Zweck:** Der Verkaufs-Moment mit Muenzregen.
- **Prompt:**
```
Mobile game screenshot, landscape 19.5:9, 2532x1170. The hero stands on the glowing sell pad at the dock, the robot cashier behind the counter holds up a coin bag. A burst of golden coins rains upward and falls in a fountain, a sparkling light column rises from the pad. Giant floating text in gold with navy outline "+$1,250" above the hero and a small line "Sold 12 items". The top left money panel jumps to "$1,410" with a glowing outline; the bag bar empties to "Bag 0/42 kg". A banner appears at the bottom center in green: "Sold! Buy your first upgrade!" with a painted hand pointing at the SHOP button at the lower left, which pulses amber. Standard HUD around. Light from upper left, joyful, thick outlines, toy-like Roblox kids game art.
```
- **Varianten:** DE ("Verkauft! Kaufe Dein erstes Upgrade!"), grosser Verkauf (1,5K, 15,3K).
- **Zusatz-Negativ:** dollar sign text characters in large decorative style, casino look.
- **Oft falsch:** Casino-Optik, Spielautomat. **Nachbessern:** "No slot machine look. Keep it a toy market stall with coins."

## 024 Schritt 7: Erste Aufwertung per Schnell-Kauf (unter 60 Sekunden)

- **Dateiname:** `REF_UI_024_Erste5min_07_SchnellKauf_EN.png`
- **Zweck:** Der Kaufleisten-Moment, ohne Fenster.
- **Prompt:**
```
Mobile game screenshot, landscape 19.5:9, 2532x1170. At the bottom center a wide rounded green bar with a gold rim and a painted cutter icon at the left reads "Buy now: Power", brightly pulsing with a soft white halo. Above the hero a small floating label "$1,410" in green. The hero looks at the viewer and a painted thumbs-up pops up in a round amber bubble. On the right side a small cyan tooltip bubble: "Tap to upgrade your cutter". Next screen state shown as a small inset in the lower right corner: the same bar after purchase, now dimmed with the text "Power 2" and tiny stars bursting from the cutter in the hero's hand, which glows brighter. The rest of the HUD standard. Light from upper left, thick navy outlines, saturated colors, toy-like Roblox kids game art, clear and simple.
```
- **Zusatz-Negativ:** pop-up confirmation dialogs (no purchase confirmation window).
- **Varianten:** DE ("Jetzt kaufen: Kraft", "Tippe zum Aufwerten Deiner Klinge"), nicht leistbar (flacher dunkler Knopf), Level 3.
- **Oft falsch:** Gemini baut ein Bestaetigungsfenster ein. **Nachbessern:** "No dialog window. Only the green bar and the small inset."

## 025 Schritt 8: Werkstatt (Ausruestung kaufen)

- **Dateiname:** `REF_UI_025_Erste5min_08_Werkstatt_EN.png`
- **Zweck:** Das GEAR-Fenster mit Material-Symbolen.
- **Prompt:**
```
Mobile game UI screenshot, landscape 19.5:9, 2532x1170. A large rounded window in navy with a thick brass frame and amber title bar "WORKSHOP" with a painted gear icon at the left and a red round close button at the top right. Under the title a stock row of four chips, each a painted material icon with a count: gear "2", sand "2", moss "0", red crystal "0". Below, a vertical list of five equipment rows, each a rounded dark-navy card about 70 pixels high: left a painted item icon (blade, pack strap, boots, helmet, gloves), center bold name and a small line "Next: Cut power +6%", "Next: Carry +6 kg", "Next: Walk speed +1", right a price button in green with "$2,000" on top and a smaller line "5 Gears, 3 Desert Steel". One row's button is dim flat dark (not affordable, no padlock). A small amber down-arrow at the bottom shows the list scrolls. Light from upper left, thick outlines, painted icons only, toy-like Roblox kids game art, high readability.
```
- **Varianten:** DE ("WERKSTATT", "Naechste: Schnittkraft +6%", "5 Zahnraeder, 3 Wuestenstahl"), Tablet, voller Zustand ("MAX").
- **Zusatz-Negativ:** text characters as icons.
- **Oft falsch:** Schloss auf nicht leistbaren Knoepfen. **Nachbessern:** "Unaffordable buttons are flat dark with no padlock."

## 026 Schritt 9: Level-Up

- **Dateiname:** `REF_UI_026_Erste5min_09_LevelUp_EN.png`
- **Zweck:** Das Level-Up-Gefuehl.
- **Prompt:**
```
Mobile game screenshot, landscape 19.5:9, 2532x1170. The hero in the center with arms raised in a golden shockwave ring and a pillar of light, golden stars and confetti ribbons bursting in all directions, a bright flash. At the top center the level bar is full and glowing, the number turns into "Level 2". A large celebration banner at the center top in amber with a gold crown-shaped rim: "LEVEL UP!" and below in smaller text "New zone soon: Harbor". On the right a painted reward card in a gear-toothed Epic frame showing a painted chest with the text "Reward: Chest". The standard HUD is dimmed slightly except the level bar. Light from upper left, warm gold glow, thick navy outlines, toy-like Roblox kids game art, joyful and not overwhelming, text readable.
```
- **Varianten:** DE ("LEVEL GESCHAFFT!", "Bald neues Gebiet: Hafen", "Belohnung: Truhe"), Level 10, Reduzierte-Bewegung-Version (ohne Konfetti).
- **Zusatz-Negativ:** slot machine, spinning wheel, gambling look.
- **Oft falsch:** Zufallsrad-Optik. **Nachbessern:** "No wheel. The reward is a plain chest card."

## 027 Schritt 10: Blechflitzer-Ereignis (Ansage)

- **Dateiname:** `REF_UI_027_Erste5min_10_Blechflitzer_EN.png`
- **Zweck:** Ansage-Platte lesbar am Handy.
- **Prompt:**
```
Mobile game screenshot, landscape 19.5:9, 2532x1170. A tiny golden tin robot with legs and a big key on its back is running fast across the arena floor, leaving golden gear sparks; the hero chases from behind, medium camera. At the top center directly under the level bar a two-line announcement plate in navy with a brass frame, about 600 pixels wide and 110 pixels high: first line "A tin sprinter!", second line "Catch it in the arena!" in large amber bold text, with a small painted golden robot icon at the left. The plate does not overlap other elements. A small timer chip under it reads "0:30". Standard HUD around. Light from upper left, thick navy outlines, saturated colors, toy-like Roblox kids game art, high readability even on a small phone.
```
- **Varianten:** DE ("Ein Blechflitzer!", "Fang ihn in der Arena!"), Erwischt ("Caught! +$500"), entwischt ("It got away.").
- **Zusatz-Negativ:** tiny text, text over the player's head.
- **Oft falsch:** Text zu klein. **Nachbessern:** "Make the two text lines twice as large; the plate may grow."

## 028 HUD in Ruhe, Klein-Handy 667x375

- **Dateiname:** `REF_UI_028_HUD_Ruhe_KleinHandy_EN.png`
- **Zweck:** HUD auf dem kleinsten Geraet, alle Mindestgroessen eingehalten.
- **Prompt:**
```
Mobile game screenshot of a small phone, landscape, 667x375 pixels exactly (aspect ratio 16:9 approx), HUD at rest. Level bar top center "Level 1 Scrap Kraken - 100%". Money panel top left "$4,980" with a painted backpack and "Bag 0/42 kg" with bar. Round gear button top right and under it "Bonus 4:40". Bottom left: "SHOP [B]" amber and "MORE [N]" cyan, both at least 48 pixels high, above them three small buttons "MAP", "GEAR", "BOOK" each at least 48 pixels wide and high; bottom center green bar "Buy now: Power"; bottom right large round jump button and the "CUT [E]" button. Behind: the sunny toy start island with the hero in the center. The UI uses only the minimum number of elements and none overlap; all text is bold, rounded, at least 14 pixels in real size. Light from upper left, thick navy outlines, painted icons only, toy-like Roblox kids game art.
```
- **Varianten:** DE, Zahlen-Extremwerte ($999,999 / $1.2B / $0), Boss-Leiste aktiv.
- **Zusatz-Negativ:** overlapping buttons, tiny text.
- **Oft falsch:** Elemente ueberlappen. **Nachbessern:** "Increase spacing, ensure no overlaps, reduce decoration."

## 029 HUD in Ruhe, Tablet und PC breit

- **Dateiname:** `REF_UI_029_HUD_Ruhe_Tablet_PC_EN.png`
- **Zweck:** Wie das HUD auf breiten Bildschirmen aussieht, ohne zu stark zu wachsen.
- **Prompt:**
```
Two stacked panels in one image, 16:9 overall, 3840x2160. Top panel: tablet 4:3 aspect screenshot of the game HUD at rest. Bottom panel: PC ultrawide 21:9 screenshot of the same HUD. Both show the sunny toy start island with the hero in the center, and the same interface: top center level bar "Level 1 Scrap Kraken - 100%", top left money "$4,980" with bag bar, top right gear button and "Bonus 4:40", bottom left "SHOP [B]", "MORE [N]", "MAP", "GEAR", "BOOK", bottom center green bar "Buy now: Power", bottom right "CUT [E]". On PC the elements stay anchored in the corners and do not stretch; empty space in the middle shows the scene. Small labels above each panel in bold font: "Tablet" and "PC wide". Light from upper left, thick navy outlines, painted icons only, toy-like Roblox kids game art, clean.
```
- **Varianten:** Ultrawide 32:9, Hochformat-Tablet.
- **Zusatz-Negativ:** stretched or deformed buttons.
- **Oft falsch:** Elemente werden riesig. **Nachbessern:** "Keep buttons the same size as on the phone; only the world view widens."

## 030 Ladebildschirm Schrottinsel

- **Dateiname:** `REF_UI_030_Ladebild_Schrottinsel_EN.png`
- **Zweck:** Ladebild mit Tipp und Fortschritt.
- **Prompt:**
```
Mobile game loading screen, landscape 19.5:9, 2532x1170. Full-bleed colorful illustration: the start island under a bright sky, the colossus half-visible above, the hero and a small robot pet waving happily at the left, a Ferris wheel and workshop in the middle distance. Center bottom: a wide rounded progress bar in navy with a gold-and-amber fill at 65 percent, a small painted gear that spins at the left end, the text "Loading..." above in bold white with a navy outline. Under the bar one tip card in a rounded navy panel with a painted lightbulb icon: "Tip: Sell at the Dock to buy upgrades." Top left small game logo "SCRAP TITAN" in amber plastic letters. Bottom right tiny text "Version 1.0". Light from upper left, saturated friendly colors, thick navy outlines, toy-like Roblox kids game art, clean and readable.
```
- **Varianten:** DE ("Laedt...", "Tipp: Verkaufe am Dock, um Upgrades zu kaufen."), je Gebiet anderes Motiv (Etappe 2), Fehler-Zustand ("Connection lost. Retry").
- **Zusatz-Negativ:** crowded text, multiple tips.
- **Oft falsch:** Doppelte Texte. **Nachbessern:** "Only one tip and one progress bar; nothing else."

---

# 4. Fertig in Etappe 1

Nummern **001 bis 030**: Key-Art, Logo, App-Icon, Thumbnail, Hauptmenue, Weltkarte (Luft und Fenster), Schrottinsel (Tag, Abend, Nacht, Wetter, Spawn und Dock), Spielfigur (neutral, maennlich, weiblich, Startausruestung), erste fuenf Minuten (018 bis 027), HUD Klein-Handy und Tablet/PC, Ladebild.

## Zuerst erzeugen (aus Etappe 1)

1. 028, 018, 019, 020, 021, 023, 024, 026, 027, 025 (Kernschleife und HUD)
2. 014, 015, 016, 017 (Figur und Ausruestung)
3. 001, 002, 004, 006, 008, 030 (Gesamteindruck)

## Dateinamen-Regel

`REF_<BEREICH>_<NUMMER>_<Titel>_<Geraet>_<Sprache>.png`
Bereiche: ART, UI, CHAR, ITEM, BOSS, VFX, SND. Geraete: Handy, KleinHandy, Tablet, PC, Ultrawide. Sprachen: DE, EN. Beispiel: `REF_UI_025_Werkstatt_Handy_DE.png`. Bei Zustaenden anhaengen: `_gesperrt`, `_leer`, `_voll`, `_aktiv`, `_fehler`.

## Tonkarten dieser Etappe (kurz)

| Paket | Geraeusche | Musik / Stimmung |
|---|---|---|
| 006 Menue | weiche Klicks, kurzes Metall-Klingeln bei PLAY | froehliche Marimba-Melodie, C-Dur, 110 BPM, leise |
| 009 bis 013 Insel | Wind, Moewen, entferntes Zahnrad-Klackern, Dampf-Zischen | Ukulele und Pizzicato, C-Dur, 100 BPM, Tag; Abend ruhiger, Nacht mit Spieluhr-Glocken |
| 019 Titanfall | tiefes Windpfeifen, wachsendes Brummen, Warn-Sirene (kurz, freundlich) | Trommel-Wirbel steigend, keine Bedrohung |
| 020 bis 021 Schnitt, Beute | Schneiden: helles Zischen mit Funken-Knistern; Beute: Muenzklingeln, Zahnrad-Klick | rhythmische Percussion, Tempo steigt mit Treffern |
| 023 Verkauf | Registrierkasse-Ding, Muenzregen | kurzer Sieges-Jingle (3 Toene, aufwaerts) |
| 026 Level-Up | Fanfare, Glitzer-Glockenspiel | Blechbläser-Fanfare in C-Dur, 2 Sekunden |
| 027 Blechflitzer | schnelles Trippeln, Spielzeug-Aufziehschluessel | hastige Xylophon-Laeufe |

Weiter mit Etappe 2 (031 bis 070: Gebiete als Panoramen, Wetter je Gebiet, Insel-Module, Gebaeude), sobald Du "Weiter" sagst.
