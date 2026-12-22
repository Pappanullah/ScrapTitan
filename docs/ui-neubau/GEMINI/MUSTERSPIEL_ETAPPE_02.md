# SCRAP TITAN, Musterspiel: Gemini-Prompt-Pakete, Etappe 2 (031 bis 070)

> **EINFACHSTER WEG:** Du musst die Prompts hier NICHT mehr von Hand kopieren. Lies `ANLEITUNG_IDIOTENSICHER.md` (gleicher Ordner) und doppelklicke dann `tools\gemini_alle.bat`. Der Rest dieser Datei ist nur noch Nachschlagewerk fuer Fortgeschrittene.


Thema: alle Gebiete als Panorama, Tageszeiten und Wetter je Gebiet, Ladebilder, Inselmodule, Gebaeude, Bruecken, Kraene, Schiffe, Deko, Schilder, Boden. Anker und N1 stehen in `MUSTERSPIEL_ETAPPE_01.md` (Abschnitte 1 und 2). **Setze vor jeden Prompt den Anker (oder die Kurzfassung) und hinter jeden die N1-Liste.** Zusatz-Negative stehen je Paket.

Kamera-Standard fuer alle Panoramen: Ansicht von der Spawn-Plattform des Gebiets, Augenhoehe des Helden, mittlere bis weite Entfernung, 21:9, 5040x2160.

---

# A. DIE GEBIETE (Tag)

## 031 Hafen, Panorama Tag
- **Zweck:** Look von Gebiet 2.
- **Datei:** `REF_ART_031_Hafen_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, bright daytime, a toy-like harbor zone. Center: a round cyan spawn platform on a wide wooden pier. Left: a big red-and-white striped lighthouse with a cheerful round lamp, small blue fishing boats with round hulls tied to bollards. Center distance: a chunky orange container ship with colorful crates, a tall yellow harbor crane lifting a crate with a hook. Right: a brass warehouse with a corrugated tin roof and a sign "HARBOR", barrels, rope coils, anchors, a small ticket booth. Water: bright turquoise with soft white foam rings and tiny gears floating as treasure. Seagulls as simple white shapes. Light from the upper left, warm, long soft shadows to the lower right, a few puffy clouds. Thick navy outlines, glossy plastic and brass, saturated colors (turquoise, red, yellow, white), cheerful kids-game mood, clean and readable, no realism.
```
- **Zusatz-Negativ:** polluted gray water, real ship brands.
- **Varianten:** Abend (041), Regen, Sturm mit hohen Wellen (freundlich).
- **Oft falsch:** Schiffsnamen unleserlich. **Nachbessern:** "Remove any ship names. Only the sign HARBOR on the warehouse."

## 032 Giesserei und Dock, Panorama Tag
- **Datei:** `REF_ART_032_Giesserei_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, bright daytime, a toy-like foundry zone. A round cyan spawn platform on an orange metal grating floor. Left: three big brick chimneys with white-and-gold steam puffs, a giant copper cauldron pouring bright orange liquid metal in a safe cartoon arc into a mold. Center: conveyor belts carrying shiny gears and ingots in yellow, red and blue, a brass control tower with a clock face. Right: a blue crane arm with a big magnet, stacks of golden ingots, a small market stall with a sign "FOUNDRY". Floor markings in yellow and black stripes (soft, rounded). Sky warm light blue with gentle orange haze from the furnaces. Light from the upper left, glowing orange accents, thick navy outlines, glossy plastic and brass and copper, saturated friendly colors, no soot, no gray, no danger feeling.
```
- **Zusatz-Negativ:** gritty industrial photo, smog.
- **Varianten:** Nacht (Ofenglut), Schicht-Ende, Event "Gold-Guss".
- **Oft falsch:** wird dunkel-industriell. **Nachbessern:** "Make everything bright, clean and toy-like; replace gray with warm orange and blue."

## 033 Magma-Schmiede, Panorama Tag
- **Datei:** `REF_ART_033_MagmaSchmiede_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, a toy-like lava forge zone under a bright amber sky. Round cyan spawn platform on a chunky basalt island with red-orange glowing cracks. Left: a giant anvil statue with a giant cartoon hammer stuck in it, sparks like glitter. Center: rivers of bright orange-yellow magma flowing in smooth round channels, safe wooden bridges with brass rails crossing them, small floating rock stepping stones. Right: a forge house made of dark red bricks and brass pipes with a huge glowing furnace mouth like a friendly smile, a sign "LAVA FORGE". Round volcano in the distance puffing fluffy orange smoke rings and tiny floating golden sparks. Light from the upper left, warm glow reflections, deep violet shadows, thick navy outlines, glossy plastic and copper, saturated reds, oranges, golds with cyan accent lights, adventurous but cheerful, kids-safe.
```
- **Zusatz-Negativ:** realistic lava texture, burning people, skulls.
- **Varianten:** Nacht (Lava leuchtet staerker), Lavaregen (042), Vulkanausbruch freundlich.
- **Oft falsch:** Lava sieht bedrohlich aus. **Nachbessern:** "Make the lava smooth, glossy, candy-like orange; add rounded edges."

## 034 Eisfabrik, Panorama Tag
- **Datei:** `REF_ART_034_Eisfabrik_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, a toy-like ice factory zone in bright daylight. Round cyan spawn platform on a glossy pale-blue ice floor. Left: big round snow-capped factory domes with frosty windows and steaming white pipes, a giant ice-cream-scoop shaped tank. Center: conveyor belts carrying ice cubes and glittering crystals, a gentle waterfall frozen into a blue crystal tower, rounded snowmen workers made of simple spheres wearing brass goggles. Right: a brass-and-ice gate with a sign "ICE FACTORY", a toy-like train with ice cube wagons. Pale pink and white sky, soft snowflakes, aurora hints in cyan and magenta at the top. Light from the upper left with sparkling highlights, soft blue-violet shadows, thick navy outlines, glossy plastic and brass accents, saturated cyan, white, pink, cozy and magical, no cold gloom.
```
- **Zusatz-Negativ:** realistic ice texture, bleak gray.
- **Varianten:** Abend mit Polarlicht (043), Schneesturm, Tauwetter.
- **Oft falsch:** wird kalt-grau. **Nachbessern:** "Warm up the palette with pink and yellow accents; keep the ice glossy and cheerful."

## 035 Himmels-Archipel, Panorama Tag
- **Datei:** `REF_ART_035_Himmel_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, a toy-like sky archipelago zone. Round cyan spawn platform on a small floating green island with a brass propeller below. Many small floating islands of different sizes connected by rope bridges with colorful flags and brass rings, a tall wind-turbine windmill, floating gardens with round trees and flowers, hot-air balloons in red, yellow and blue, a mini blimp. In the far distance a pale sun and a huge pastel sea of clouds with rainbow arcs. A sign hanging from a bridge: "SKY ARCHIPELAGO". Gentle golden light from the upper left, thin transparent cloud wisps, soft pastel violet shadows, thick navy outlines, glossy plastic, brass and copper, saturated sky blue, mint green, coral, gold, kids-adventure mood, light, airy, wide open, no fear of heights drawn (safe railings).
```
- **Zusatz-Negativ:** vertigo drop-down shots, storm darkness.
- **Varianten:** Sonnenaufgang (045), Sturmwind, Nacht mit Sternen.
- **Oft falsch:** Inseln ohne Verbindung. **Nachbessern:** "Add visible bridges, ropes and ramps between all islands."

## 036 Abgrund-Wrack, Panorama Tag
- **Datei:** `REF_ART_036_AbgrundWrack_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, a toy-like abyss wreck zone in a bright underwater-sky fantasy: a giant old ship wreck lies tilted on a coral-colored rocky plateau, but the water is clear turquoise and full of sunbeams. Round cyan spawn platform on a sand patch with starfish. Left: big round coral formations in orange, pink and purple, friendly big-eyed fish made of simple shapes. Center: the huge wrecked ship with round portholes glowing warm yellow, a big brass propeller, a mast with a flag, barnacle patches in cute pastel colors. Right: a treasure chest half-buried and a giant clam with a golden pearl, a sign "ABYSS WRECK" on a driftwood post. Bubbles, tiny golden gears drifting. Light shafts from the upper left through the water, soft aqua and violet shadows, thick navy outlines, glossy plastic and brass, saturated and cheerful, no dark deep sea fear.
```
- **Zusatz-Negativ:** scary sea monsters, skeletons, darkness.
- **Varianten:** Nacht (leuchtende Quallen), Gewitter oben, Gefundene-Schatz-Moment.
- **Oft falsch:** wird dunkel und gruselig. **Nachbessern:** "Raise brightness and add sunlit turquoise; replace any skeletons with friendly crabs."

## 037 Saeure-Moor, Panorama Tag
- **Datei:** `REF_ART_037_SaeureMoor_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, a toy-like acid swamp zone: toxic but cute. Round cyan spawn platform on a wooden dock in a neon-green bubbling swamp. Left: round mushroom-houses with spotted violet and magenta caps, hanging glowing moss lanterns. Center: a big rusty-copper pipe pouring bright lime slime into pools, stepping-stone lily pads with brass rims, round frog-robots with big eyes sitting on them. Right: a wooden shack on stilts with a sign "ACID SWAMP", glowing purple flowers, pink bubbles floating up. Sky teal with warm yellow-green clouds, fireflies. Light from the upper left, magenta-violet shadows, thick navy outlines, glossy plastic and copper, saturated lime, violet, magenta, teal, funny and mysterious but never creepy, the slime looks like glossy jelly candy, kids-safe.
```
- **Zusatz-Negativ:** real toxic waste barrels with skull symbols, dead animals.
- **Varianten:** Saeureregen (042b), Nebel, Nacht mit Leuchtpilzen.
- **Oft falsch:** Totenkopf-Symbole. **Nachbessern:** "Remove skull signs; use a friendly bubble symbol instead."

## 038 Neon-Spielplatz, Panorama Tag
- **Datei:** `REF_ART_038_NeonSpielplatz_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, a toy-like neon playground zone, evening-bright daylight with glowing neon. Round cyan spawn platform in the center of a giant colorful carnival floor with checker tiles. Left: a looping roller coaster with candy-colored cars, a spinning carousel with robot animals. Center: a huge Ferris wheel with glowing rim, bouncy trampolines in magenta and cyan, a giant arcade cabinet shaped building with a neon sign "NEON RUINS". Right: slides, a big ball pit in many colors, giant balloons and confetti cannons. Neon tubes in cyan, magenta and amber outline every building. Light from the upper left plus colorful glow, soft violet shadows, thick navy outlines, glossy plastic, brass trims, super saturated, party mood, safe for kids, no casino feeling.
```
- **Zusatz-Negativ:** slot machines, gambling signs, dim abandoned ruins.
- **Varianten:** Nacht (044), Feuerwerk-Event, Regen mit Spiegelungen.
- **Oft falsch:** wirkt wie Spielhalle. **Nachbessern:** "Replace arcade machines by toy rides. No slot machines."

## 039 Zahnrad-Wueste, Panorama Tag
- **Datei:** `REF_ART_039_ZahnradWueste_Tag.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, a toy-like gear desert zone at midday. Round cyan spawn platform on warm golden sand with wavy dune patterns. Left: giant half-buried copper and brass gears like ancient playground wheels, a round sandstone temple with a gear door. Center: a caravan of friendly robot camels made of brass barrels carrying crates, a tall wind-pump with a spinning rotor, round cacti with pink flowers. Right: a desert market tent in red and yellow stripes, a sign "GEAR DESERT" carved on a stone, a small oasis with a turquoise pond and palm trees. Sky bright blue with tiny white clouds and a big friendly sun. Sand dunes have soft rounded edges and glitter specks. Light from the upper left, warm orange shadows with violet tint, thick navy outlines, glossy plastic, copper and brass, saturated yellow, orange, turquoise, adventurous, cheerful.
```
- **Zusatz-Negativ:** realistic dusty brown, skeleton bones, harsh heat haze.
- **Varianten:** Sandsturm (042c), Nacht mit Sternen, Abend.
- **Oft falsch:** monotone braune Farben. **Nachbessern:** "Add turquoise, pink and red accents so it's colorful."

## 040 Reaktorkern, Panorama Tag
- **Datei:** `REF_ART_040_Reaktorkern.png`
- **Prompt:**
```
Wide panoramic game environment art, 21:9, 5040x2160, the final toy-like reactor core zone, a grand and friendly sci-fi hall. Round cyan spawn platform on a polished white-and-brass floor with glowing cyan lines. Center: a gigantic glowing cyan energy core floating in a huge brass ring, with spinning outer rings, thick cables, soft light beams rising up. Left and right: tall curved walls with round windows, gear-shaped doors, giant pistons moving, orbiting small robot drones with big friendly eyes. A sign "REACTOR CORE" in amber plastic letters above the entrance. Light mainly from the glowing core with highlights from the upper left, cyan and magenta glows, violet shadows, never black, thick navy outlines, glossy plastic, brass and copper, saturated cyan, magenta, gold on deep navy-violet, epic finale mood, still kids-friendly, no danger signs.
```
- **Zusatz-Negativ:** radiation symbols, hazard skulls, gloom.
- **Varianten:** Ueberladen (Boss-Phase), ruhig, Schluss-Szene.
- **Oft falsch:** Strahlungssymbol. **Nachbessern:** "Remove any radiation or hazard symbol."

---

# B. TAGESZEITEN UND WETTER JE GEBIET

## 041 Hafen Abend
- **Datei:** `REF_ART_041_Hafen_Abend.png`
- **Prompt:**
```
Same harbor scene and camera as the daytime harbor panorama, 21:9, 5040x2160, but at golden sunset: sky gradient amber to pink to violet, warm orange light from the upper left, the lighthouse lamp sweeping a soft yellow beam, ship deck lanterns and warehouse windows glowing, water reflecting pink and gold with little sparkles. Crates and the harbor crane in colorful silhouette-free soft shadows (violet, never black). Seagulls fly home. Same buildings in identical positions. Thick navy outlines, glossy plastic, brass, toy-like Roblox kids game art, saturated and warm, cozy, cheerful.
```
- **Zusatz-Negativ:** black silhouettes, gloom.
- **Oft falsch:** Layout weicht ab. **Nachbessern:** "Keep identical object positions as the day image."

## 042 Wetter-Blatt Gebiete: Lavaregen, Saeureregen, Sandsturm
- **Datei:** `REF_ART_042_Wetter_Gebiete.png`
- **Prompt:**
```
Three-panel weather sheet, three equal horizontal panels in a 16:9 image, 3840x2160, each panel labeled at the upper left with a small amber tag in bold clean font. Panel 1 "Lava Rain": lava forge zone, glowing orange sparks and candy-like fire drops falling softly, orange sky, the player's safe shield bubble in cyan around the hero. Panel 2 "Acid Rain": acid swamp zone, glossy lime and violet raindrops falling, puddles bubbling in pink, giant leaf umbrellas, the hero with a small cyan umbrella gadget. Panel 3 "Sandstorm": gear desert zone, swirling golden sand with gear shapes in the wind, the sun as a pale gold disc, the hero with brass goggles and a scarf. All hazards look playful and harmless, each panel has a small painted warning banner reading "Weather event" without exclamation characters. Bright saturated colors, thick navy outlines, glossy toy plastic, light from the upper left.
```
- **Zusatz-Negativ:** danger skull, realistic fire.
- **Varianten:** DE ("Lavaregen", "Saeureregen", "Sandsturm", "Wetter-Ereignis"), Reduzierte-Effekte-Version (nur sanfte Farbtoenung).
- **Oft falsch:** Panels unterschiedlich gross. **Nachbessern:** "Three equal width panels, same height."

## 043 Eisfabrik Abend mit Polarlicht
- **Datei:** `REF_ART_043_Eisfabrik_Abend.png`
- **Prompt:**
```
Same ice factory scene as the day panorama, same camera and layout, 21:9, 5040x2160, but at a magical dusk: deep blue-violet sky with huge flowing aurora ribbons in cyan, green and magenta, glittering stars, a big soft moon. The factory domes glow with warm yellow windows, ice crystals sparkle in cyan and pink, snowmen workers carry tiny lanterns, snowfall is soft and glowing. Light from the upper left (moon), colorful aurora glow on the snow, shadows deep blue not black. Thick navy outlines, glossy plastic, saturated and warm, cozy toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** freezing misery, gray fog.

## 044 Neon-Spielplatz Nacht
- **Datei:** `REF_ART_044_NeonSpielplatz_Nacht.png`
- **Prompt:**
```
Same neon playground zone and camera as the day panorama, 21:9, 5040x2160, at night: deep violet-navy sky with bright stars, everything outlined in glowing cyan, magenta and amber neon tubes, the roller coaster leaving light trails, the Ferris wheel rim blinking in rainbow colors, confetti cannons shooting glowing confetti, reflections on shiny tiles. The sign "NEON RUINS" glows in magenta. Crowd of small friendly robots dancing. Light from the upper left plus neon glow, shadows deep blue, thick navy outlines, glossy plastic, super saturated party mood, safe for kids.
```
- **Zusatz-Negativ:** nightclub vibe, alcohol, casino.

## 045 Himmels-Archipel Sonnenaufgang
- **Datei:** `REF_ART_045_Himmel_Sonnenaufgang.png`
- **Prompt:**
```
Same sky archipelago scene as the day panorama, 21:9, 5040x2160, at sunrise: an enormous glowing sun at the horizon behind the islands, sky gradient from peach and coral to light violet and mint, rays of light between clouds, floating islands in soft pink and gold light, hot-air balloons catching the first light, dew sparkles on flags. Light from the upper left, soft warm lavender shadows, thick navy outlines, glossy plastic, brass, saturated pastel colors, peaceful and hopeful, toy-like Roblox kids game art.
```
- **Zusatz-Negativ:** dark clouds, storm.

## 046 Gebiete-Kontaktbogen (Tag)
- **Datei:** `REF_ART_046_Gebiete_Kontaktbogen.png`
- **Prompt:**
```
Contact sheet, 16:9, 3840x2160, a clean grid of 11 equal rounded rectangle thumbnails (4, 4, 3) of the eleven zones of a toy-like Roblox game: start island, harbor, foundry, lava forge, ice factory, sky archipelago, abyss wreck, acid swamp, neon playground, gear desert, reactor core. Each thumbnail shows the zone's main landmark with its signature colors (green, turquoise, orange, red-orange, pale blue, pastel sky, aqua-coral, lime-violet, magenta-cyan, golden sand, cyan-gold). Under each thumbnail a small bold label: "Scrap Island", "Harbor", "Foundry", "Lava Forge", "Ice Factory", "Sky Archipelago", "Abyss Wreck", "Acid Swamp", "Neon Ruins", "Gear Desert", "Reactor Core". Thin navy gutters, same lighting from upper left, thick navy outlines, glossy toy plastic, consistent art style across all thumbnails.
```
- **Zusatz-Negativ:** different art styles between thumbnails.
- **Oft falsch:** Elf Felder werden zu zwoelf. **Nachbessern:** "Exactly eleven thumbnails; last row has three."

---

# C. LADEBILDER

## 047 Ladebild-Blatt aller Gebiete
- **Datei:** `REF_UI_047_Ladebilder_Gebiete_EN.png`
- **Prompt:**
```
Sheet of ten mobile game loading screens, 16:9 image 3840x2160 with a 5 by 2 grid of landscape 19.5:9 screens with thin gaps. Each screen: a colorful key illustration of one zone (harbor, foundry, lava forge, ice factory, sky archipelago, abyss wreck, acid swamp, neon playground, gear desert, reactor core) with the hero and a robot pet in the lower left, a navy rounded progress bar at the bottom center filled to different levels with a gold-amber fill, the word "Loading..." above it, a tip card under it, and the zone name at the top left in amber plastic letters ("Harbor", "Foundry", "Lava Forge", "Ice Factory", "Sky Archipelago", "Abyss Wreck", "Acid Swamp", "Neon Ruins", "Gear Desert", "Reactor Core"). Tips: short sentences, for example "Tip: Bring a full bag to the dock." Light from the upper left, thick navy outlines, painted icons only, saturated colors, toy-like Roblox kids game art.
```
- **Varianten:** DE, einzelne Vollbilder je Gebiet, Fehlerbild ("Connection lost").
- **Zusatz-Negativ:** different progress bar styles.
- **Oft falsch:** 10 Screens werden 9. **Nachbessern:** "Draw exactly ten screens, five columns, two rows."

---

# D. INSELMODULE, GEBAEUDE, BAUTEILE

## 048 Inselmodule-Blatt
- **Datei:** `REF_ART_048_Inselmodule.png`
- **Prompt:**
```
Isometric asset sheet on a neutral light background, 16:9, 3840x2160, a 4 by 3 grid of modular floating-island pieces for a toy-like game, each on a soft shadow: round grass plateau, square stone plateau, sand plateau, lava rock plateau, ice plateau, cloud puff platform, swamp mud plateau, neon tile platform, gear-shaped platform, corner piece with railing, half-pipe edge, large spawn plateau. Every piece has a thick navy outline, chunky rounded geometry, glossy plastic surfaces, brass trim, tiny rivets, edges with visible thickness and underside showing small rocks or pipes. Light from the upper left, consistent shadows to the lower right. Under each piece a small label in bold clean font ("Grass", "Stone", "Sand", "Lava", "Ice", "Cloud", "Swamp", "Neon", "Gear", "Corner", "Half-pipe", "Spawn"). Saturated colors, toy-like Roblox kids game art.
```
- **Oft falsch:** Teile ohne Dicke. **Nachbessern:** "Make every piece 3D with visible thickness and an underside."

## 049 Bruecken, Rampen, Rutschen
- **Datei:** `REF_ART_049_Bruecken_Rutschen.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, a 3 by 2 grid of traversal pieces in toy style: a wooden rope bridge with brass rings and colorful flags, a metal truss bridge painted amber with rivets, a long curvy water-slide tube in cyan with glossy highlights, a spiral slide in magenta and yellow, a steep ramp with yellow chevron stripes, a bouncy trampoline pad in green with a spring. Each piece shown from a three-quarter top view, on a soft neutral background with a shadow, with a tiny label in bold clean font: "Rope Bridge", "Truss Bridge", "Slide", "Spiral", "Ramp", "Spring Pad". Thick navy outlines, glossy plastic, brass, copper, light from the upper left, saturated, cheerful.
```
- **Zusatz-Negativ:** realistic wood grain, rust.

## 050 Kraene
- **Datei:** `REF_ART_050_Kraene.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, four toy-like cranes in a row on a pale background: a tall blue harbor crane with a hook, a yellow tower crane with a counterweight, a copper foundry crane with a magnet, a tiny brass desk crane. Each stands on a round base, three-quarter view, with cables, cabin windows in cyan, small flags. Under each a label in bold clean font: "Harbor", "Tower", "Magnet", "Mini". Next to each a small inset showing the working pose (arm raised, load lifted). Thick navy outlines, glossy plastic, brass rivets, light from the upper left, saturated friendly colors.
```
- **Oft falsch:** Kranarme zu duenn. **Nachbessern:** "Make all beams thick and chunky like toy blocks."

## 051 Schiffe
- **Datei:** `REF_ART_051_Schiffe.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, five toy-like ships on a turquoise water patch with foam rings: a round fishing boat, an orange container ship, a pirate-style scrap sail ship with patched sails (no skull flag; a gear flag), a steam paddle boat with a big brass wheel, a tiny rubber duck-shaped boat. Three-quarter view, thick navy outlines, glossy plastic, brass portholes, small waves. Labels: "Fisher", "Cargo", "Scrap Sail", "Paddle", "Duck". Light from the upper left, saturated colors, cheerful kids-game art.
```
- **Zusatz-Negativ:** skull and crossbones, cannons aimed at people.
- **Oft falsch:** Totenkopf-Flagge. **Nachbessern:** "Replace the flag with a gear symbol."

## 052 Luftschiffe
- **Datei:** `REF_ART_052_Luftschiffe.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, three toy-like airships floating on a sky-blue gradient with clouds: the main blimp "SCRAP TITAN" with a red balloon envelope, white text on its side, brass gondola and propellers; a small yellow delivery blimp with a crate; a purple sky yacht with a sail-shaped balloon. Each ship in three-quarter view with thick navy outlines, glossy plastic, rivets, little steam puffs, rope ladders. Labels under them in bold clean font: "Main", "Cargo", "Yacht". Light from the upper left, saturated, joyful.
```
- **Oft falsch:** Text auf dem Ballon falsch. **Nachbessern:** "Text on the blimp exactly SCRAP TITAN."

## 053 Werkstatt-Gebaeude (Aussen und Innen)
- **Datei:** `REF_ART_053_Werkstatt_Gebaeude.png`
- **Prompt:**
```
Split image, 16:9, 3840x2160. Left half: exterior of the player's workshop, a chunky red-roof building with a big brass gear above the door, a chimney with steam, a wooden sign "WORKSHOP", tools hanging at the wall, a glowing cyan upgrade pad in front. Right half: the interior in cutaway, a long workbench with a big gear press, a shelf with colorful parts, a hanging lamp, a small robot helper, a glowing anvil-like upgrade machine, a poster of a titan. Toy-like geometry, thick navy outlines, glossy plastic, brass and copper, warm lights, light from the upper left, saturated cheerful colors.
```
- **Zusatz-Negativ:** realistic dusty workshop.

## 054 Dock-, Fabrik- und Schmiede-Bauten
- **Datei:** `REF_ART_054_Bauten_Blatt.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, a 4 by 2 grid of toy-like buildings, each three-quarter view on a soft shadow disc: sell dock kiosk with awning, brick foundry with chimneys, forge house with furnace mouth, ice dome factory, sky watchtower on a cloud, lighthouse, desert tent, neon arcade-style carousel pavilion (no gambling). Under each a bold clean label: "Dock", "Foundry", "Forge", "Ice Dome", "Tower", "Lighthouse", "Tent", "Carousel". Thick navy outlines, glossy plastic, brass rivets, saturated, light from the upper left.
```
- **Zusatz-Negativ:** realistic architecture.

## 055 Haendler und Marktstaende
- **Datei:** `REF_ART_055_Haendler.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, five toy-like market stalls and friendly robot merchants side by side: a gear shop (brass robot with monocle), a potion stall (round green robot with bottles), a pet egg stall (little round white robot with an egg basket), a paint shop (rainbow robot with a brush), a map seller (tall thin robot with a rolled map). Each stall with a striped awning, a hanging sign with painted icon plus short text: "GEARS", "POTIONS", "EGGS", "PAINT", "MAPS". Thick navy outlines, glossy plastic, brass, light from the upper left, saturated friendly colors, cheerful.
```
- **Zusatz-Negativ:** loot-box slot style, gambling.

## 056 Spawn-Plattformen je Gebiet
- **Datei:** `REF_ART_056_Spawn_Plattformen.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, a 5 by 2 grid of round spawn platforms, one per zone, each in the same shape (round, glowing ring, bolts) but themed: scrap island (cyan and yellow), harbor (wooden planks with ropes), foundry (orange grate), lava forge (basalt with glowing cracks), ice factory (glossy ice), sky archipelago (cloud puff with propeller), abyss wreck (sand with starfish), acid swamp (lily pad), neon playground (checker tile with neon ring), gear desert (sandstone gear). Seen from a three-quarter top view, thick navy outlines, glossy plastic, light from the upper left, soft shadows, saturated colors.
```
- **Oft falsch:** Form wechselt. **Nachbessern:** "All ten platforms must have identical round shape; only the theme changes."

## 057 Pflanzen
- **Datei:** `REF_ART_057_Pflanzen.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, a 5 by 3 grid of toy-like plants and trees: round green tree, pastel pink blossom tree, tall palm tree, pine tree with snow cap, glowing swamp mushroom, round cactus with flower, sky clover on a cloud, coral branch, neon crystal flower, grass tufts, flowers in three colors, bush, reed, small lily pad, a giant sunflower. Chunky rounded geometry, thick navy outlines, glossy plastic leaves, light from the upper left, saturated friendly colors, on a soft neutral background with shadows.
```
- **Zusatz-Negativ:** realistic botanical textures.

## 058 Felsen, Kristalle, Erze
- **Datei:** `REF_ART_058_Felsen_Kristalle.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, a 4 by 3 grid of rounded toy-like rocks and crystals: gray-blue boulder, sandstone rock, lava rock with glowing cracks, ice crystal cluster, cyan energy crystal, magenta crystal, gold ore vein rock, copper ore, green moss rock, round pebbles, a rocky arch, a stack of balanced stones. Smooth chunky shapes, thick navy outlines, glossy highlights, light from the upper left, saturated friendly colors, neutral background with shadows.
```
- **Zusatz-Negativ:** realistic rock textures.

## 059 Zaeune, Schilder, Wegweiser
- **Datei:** `REF_ART_059_Zaeune_Schilder.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, toy-like world props: wooden picket fence, brass pipe railing, rope fence with posts, striped barrier, round lamp post, hanging lantern, and five signboards with painted icon and short bold text: "DOCK" with an arrow, "WORKSHOP", "MAP", "SHOP", "BOSS ARENA". Chunky shapes, thick navy outlines, glossy plastic and brass, light from the upper left, saturated colors, neutral background with shadows.
```
- **Zusatz-Negativ:** arrow glyph text characters; arrows must be painted shapes.

## 060 Schrott-Haufen und Deko
- **Datei:** `REF_ART_060_Schrott_Deko.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, a 4 by 3 grid of scrap decorations for a toy-like world: pile of gears, pile of colorful metal plates, broken robot arm, giant bolt and nut, barrels, crates with painted stripes, tires, pipes, a toy-like robot head statue, cables with sparks, a stack of coins, a small campfire with a pot. All in chunky toy-plastic style, thick navy outlines, light from the upper left, saturated colors, neutral background with shadows.
```
- **Zusatz-Negativ:** realistic rust, garbage, hazardous waste signs.

## 061 Riesenrad und Windrad
- **Datei:** `REF_ART_061_Riesenrad_Windrad.png`
- **Prompt:**
```
Two large landmarks side by side, 16:9, 3840x2160, three-quarter view. Left: a huge Ferris wheel with colorful round gondolas in red, yellow, cyan and green, a brass hub, string lights, a ticket booth, a sign "FERRIS WHEEL". Right: a big windmill with four wooden-and-brass blades, a stone base, a round window, a slowly turning sign "WINDMILL". Both on green grass with small flowers. Thick navy outlines, glossy plastic, light from the upper left, soft clouds, saturated cheerful colors.
```

## 062 Teamziel-Tafel
- **Datei:** `REF_UI_062_Teamziel_Tafel_EN.png`
- **Prompt:**
```
A wooden-and-brass notice board standing on the start island, close-up, 16:9, 3840x2160. Title in bold amber letters "TEAM GOAL". A big progress bar in navy with a gold fill at 70 percent. Text lines: "21 / 30 parts" and "Gold mine +$250". A painted gear icon at the left, small painted player heads below showing contributors. A small gold button "CONTRIBUTE". Warm light from the upper left, thick navy outlines, glossy plastic, brass rivets, toy-like Roblox kids game art. Optional second panel: the board when completed, with a glowing gold frame and the text "Goal reached!".
```
- **Zusatz-Negativ:** slashes replaced by odd glyphs; keep plain slash.
- **Varianten:** DE ("TEAMZIEL", "21 / 30 Teile", "Goldmine +$250", "Ziel erreicht!").

## 063 Hoverboard-Rampe und Sprungfedern
- **Datei:** `REF_ART_063_Rampe_Springfeder.png`
- **Prompt:**
```
Action scene, 16:9, 3840x2160, three-quarter camera: the hero on a glowing cyan hoverboard jumping off a yellow-and-black striped ramp, bright trail of cyan light, three big green spring pads in the foreground launching a small robot pet upward with a "boing" motion curve, speed lines, small golden gears. Background: sunny toy island. Thick navy outlines, glossy plastic, light from the upper left, saturated, fun.
```
- **Varianten:** Rutschen-Bahn, Trampolinfeld.

## 064 Portale und Teleporter
- **Datei:** `REF_ART_064_Portale.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, four toy-like teleporters side by side: a round brass ring portal with swirling cyan light, a gear-shaped portal with orange glow, a floating crystal arch in magenta, a ground teleport pad with spiral rays. Each with a small label in bold clean font: "Travel", "Gear Gate", "Crystal", "Pad". Thick navy outlines, glossy plastic and brass, light from the upper left, saturated, magical, friendly.
```

## 065 Geheime Orte
- **Datei:** `REF_ART_065_Geheime_Orte.png`
- **Prompt:**
```
Four-panel image, 2 by 2, 16:9, 3840x2160: secret places of a toy-like world. Panel 1: a hidden cave behind a waterfall with golden gear treasure. Panel 2: a tiny island in the clouds with a mystery chest. Panel 3: a hidden underwater air pocket with a statue of a robot. Panel 4: a secret rooftop with a telescope and a golden key. Each panel has a small sparkle hint and a tag in amber: "Secret 1" to "Secret 4". Thick navy outlines, glossy plastic, light from the upper left, saturated friendly colors, mysterious but cozy, kids-safe.
```

## 066 Gebiets-Schilder-Atlas
- **Datei:** `REF_UI_066_Gebietsschilder_EN.png`
- **Prompt:**
```
Sign atlas, 16:9, 3840x2160, eleven hanging signboards in a 4, 4, 3 grid, each with a small painted zone emblem and bold zone name: "Scrap Island", "Harbor", "Foundry", "Lava Forge", "Ice Factory", "Sky Archipelago", "Abyss Wreck", "Acid Swamp", "Neon Ruins", "Gear Desert", "Reactor Core". Each sign is a different shape (round, shield, gear, anchor, flame, snowflake, cloud, wave, bubble, star, ring) but the same material (brass-trimmed plastic), thick navy outline, light from the upper left, saturated colors.
```
- **Oft falsch:** Schilder gleichfoermig. **Nachbessern:** "Vary the shapes as listed."

## 067 Tutorial-Pfeile und Wegweiser (3D)
- **Datei:** `REF_UI_067_Pfeile_Wegweiser.png`
- **Prompt:**
```
Asset sheet, 16:9, 3840x2160, painted toy-like guidance markers: a big golden floor arrow trail with soft glow, a bouncing 3D yellow arrow above a target, a green light column for the sell pad, a blue light column for the workshop, a red-orange ring for danger zones, a pulsing white ring for interactions, dotted path markers, a hand pointer icon, a small compass. All markers are painted 3D toy shapes, no text characters. Short labels in bold clean font: "Path", "Target", "Sell", "Workshop", "Danger", "Use". Thick navy outlines, light from the upper left, saturated colors.
```
- **Zusatz-Negativ:** arrow text characters.

## 068 Boden-Materialien
- **Datei:** `REF_ART_068_Bodenmaterialien.png`
- **Prompt:**
```
Texture swatch sheet, 16:9, 3840x2160, a 5 by 3 grid of seamless toy-like ground materials in square tiles: bright grass, sandy path, wooden planks, brass grating, painted metal plates, ice, lava crust with glowing cracks, mud with bubbles, checker neon tiles, desert sand with ripples, cobblestone, cloud puff, snow, coral, clean white tile. Each tile has soft bevels and thick outlines, glossy plastic look, light from the upper left. Under each a tiny label in bold clean font. Saturated cheerful palette.
```
- **Oft falsch:** Kacheln nicht gleich gross. **Nachbessern:** "All tiles identical square size."

## 069 Himmel-Blatt (Skyboxen)
- **Datei:** `REF_ART_069_Himmel_Blatt.png`
- **Prompt:**
```
Sky sheet, 16:9, 3840x2160, six horizontal sky strips (21:9 each cropped) in a 2 by 3 grid: sunny day with puffy clouds, golden sunset, friendly starry night, pastel dawn, orange lava sky, aurora sky. No landscape, just sky and clouds, thick-outlined toy-like cloud shapes, light from the upper left, saturated friendly colors, each strip labeled in a small amber tag: "Day", "Sunset", "Night", "Dawn", "Lava", "Aurora".
```

## 070 Welt-Kontaktbogen (Etappe 2)
- **Datei:** `REF_ART_070_Welt_Kontaktbogen.png`
- **Prompt:**
```
Contact sheet, 16:9, 3840x2160, a 6 by 4 grid of small thumbnails summarizing the previous images: eleven zone panoramas, four weather scenes, three time-of-day variants, and six asset sheets (island modules, bridges, cranes, ships, buildings, plants). All thumbnails in the same toy-like Roblox kids game art style, thick navy outlines, upper-left light, saturated colors, with a tiny bold label under each one naming it in plain English words. A thin navy gutter, soft violet background.
```

---

# Tonkarten Etappe 2 (kurz)

| Bereich | Geraeusche | Musik / Stimmung |
|---|---|---|
| Hafen | Wellen, Schiffshorn (tief, freundlich), Moewen, Kran-Quietschen | Seemanns-Akkordeon und Ukulele, G-Dur, 105 BPM |
| Giesserei | Zischen, rhythmisches Hammern, Fliessband-Rattern | Big-Band-Blech, kurze Riffs, F-Dur, 115 BPM |
| Magma-Schmiede | Blubbern, Amboss-Klang, Funken-Knistern | Taiko-Trommeln mit Marimba, D-Moll aber hell, 120 BPM |
| Eisfabrik | Eis-Klirren, Schneegestoeber, Glocken | Celesta und Spieluhr, A-Dur, 90 BPM |
| Himmels-Archipel | Wind, Flaggen, Ballon-Brenner | Floete, Harfe, weite Akkorde, C-Dur, 85 BPM |
| Abgrund-Wrack | Blubbern, Walgesang (sanft), Metall-Knarren | Marimba mit tiefem Synthie-Teppich, E-Moll hell, 80 BPM |
| Saeure-Moor | Froesche (Roboter-Quaken), Blasen platzen, Schmatzen | Quirlige Bassklarinette, Pizzicato, B-Moll, 100 BPM |
| Neon-Spielplatz | Karussell-Musik, Achterbahn-Rattern, Konfetti-Knall | Elektro-Pop, Synthie-Arpeggios, A-Dur, 128 BPM |
| Zahnrad-Wueste | Wind, Sand-Rascheln, Zahnrad-Klacken | Oud und Handtrommel, D-Dorisch, 95 BPM |
| Reaktorkern | tiefes freundliches Brummen, Kern-Pulsieren, Kolben | Episches Orchester, Chor ohne Text, C-Moll hell, 110 BPM |

---

# Fertig in Etappe 2

Nummern **031 bis 070** (40 Pakete): zehn Gebiete bei Tag (031 bis 040), Abend, Nacht und Wetter (041 bis 046), Ladebilder (047), Inselmodule bis Kontaktbogen (048 bis 070).

# Selbstkritik zur Etappe

- **Am schwächsten:** Die Prompts der Asset-Blätter (048 bis 069) sind kürzer als die Panoramen. Gemini zeichnet bei Raster-Aufträgen gern zu viele oder zu wenige Felder; ich habe die Anzahl jeweils genannt, aber es bleibt anfällig. Besser: pro Blatt ein einzelnes Objekt nachbestellen, wenn es wichtig ist.
- **Es fehlt noch:** Tag-Nacht-Wetter für jedes Gebiet (ich habe 6 von je 4 mal 10 gebracht), Bosse und Titanen (Etappe 3 und 4), Begleiter und Beute.
- **Widerspruchsrisiko:** Das Gebiet heißt im Spiel „Neon Ruins“, im Prompt aber ein fröhlicher Spielplatz. Der Name bleibt, damit er zum Spiel passt. Sag Bescheid, wenn die Insel umbenannt werden soll.

Als Nächstes kommt Etappe 3 (071 bis 110: Titanen aller Arten, Schwachstellen, Schadensstufen, Absturz-Storyboards).
