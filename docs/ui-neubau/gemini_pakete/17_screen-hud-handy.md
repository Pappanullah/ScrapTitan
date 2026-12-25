# Paket 17: Konzeptbild: HUD Handy quer (750x381)

## 1. Diese Bilder anhaengen (in dieser Reihenfolge)
- docs/ui-neubau/gemini_ergebnisse/01_stil_lock_v2.png (freigegebenes Stil-Lock, ab Paket 02 IMMER mitschicken)
- docs/ui-neubau/bestand/2026-12-25/hud_normal_handy.jpg
- docs/ui-neubau/kit/2026-12-25/handy_hud_750x381.png
- docs/ui-referenzen/004_simulator-ui-frame-set/slide_01.jpg (nur Inspiration HUD-Anordnung)

## 2. Diesen Text KOMPLETT kopieren und in Gemini einfuegen (Englisch, so lassen)

```text
ROLE
You are a world-class senior game UI artist and art director (10+ years on top-charting Roblox simulator games and premium mobile casual games). You paint polished, high-end 2D game UI art: icons, frames, buttons, cards, bars and badges. Your work is clean, perfectly consistent and instantly readable on a phone held sideways. You never produce generic AI mush: no random swirls, no melted shapes, no inconsistent line weights, no invented lettering.

THE GAME (context only)
"SCRAP TITAN" is a bright, funny Roblox game for ages 8 to 14. The player scraps junk and builds a gigantic, lovable robot titan out of it. Theme: a friendly junkyard workshop (gears, bolts, sparks, scrap metal, copper and brass pipes, magnets, welding torches, toolboxes, little drones), but NOT grim, NOT dirty, NOT realistic. Think "a toy workshop made of candy-colored metal". The game world is bright (blue sky, green meadow), so the UI must pop against bright backgrounds.

MY ATTACHMENTS
The attached screenshots show my CURRENT UI and my current style kit (Figma). They record which elements exist. They look flat and amateurish. Keep the elements and information, but redesign everything at a much higher level. Any attached third-party UI pack screenshots are INSPIRATION ONLY for principles (structure, shading, gloss, readability). Never copy their shapes, icons or layouts. Where an attachment conflicts with this prompt, this prompt wins.

THE ONE STYLE: "Candy Scrap Cartoon" (lock it in, never drift)
A chunky, glossy, hand-painted look with a vector-clean finish, like top-tier mobile game UI.
1. OUTLINE: every object has ONE thick, rounded, dark outline in the SAME very dark navy #0E111E on EVERY object, whatever its color (a green bag, a red gift and a wooden crate all get the same navy outline, NEVER a dark green, dark red or brown outline). Never pure black. About 3 percent of the icon width (measured on the approved style lock: 14 to 16 px on a 520 px icon), round joins and caps, IDENTICAL thickness on every object of every image.
2. SHADING: exactly 3 tones per material (base, lighter highlight, darker shadow), soft-stepped cel shading with smooth gradients inside each step. No noise, no grain, no airbrush mush. Light comes from the TOP-LEFT, always.
3. GLOSS: one clean white specular streak (soft diagonal) or rounded shine in the upper-left per object, plus one small white glint dot on shiny parts. Buttons, bands and cards get a lighter top half (glossy pillow look) and a darker, slightly thicker bottom edge for a chunky 3D feel.
4. FACETS: icons are chunky toy-like objects with 3 to 4 clearly readable facets or planes (like a slightly beveled toy), seen very slightly from above, with big simple shapes and minimal tiny detail. Everything must still be recognizable at 32 px.
5. FRAME STRUCTURE (very important, this is what makes top commercial UI packs work): every window is built from 4 layers: (a) a thick dark outer outline, (b) a colored outer frame whose top band owns the window's ONE accent color and carries a subtle tone-on-tone pattern, (c) a DARK inset content plate (very dark navy, slightly lighter at the rim, with a soft inner shadow at the top edge) that sits inside the frame like a tray, (d) BRIGHT, saturated content cards sitting in that dark tray, each with a vertical two-tone gradient, a diagonal glass streak and a thin lighter inner rim. Bright cards on a dark tray is the core contrast of the whole UI.
6. SHAPE LANGUAGE: soft, round, friendly, slightly oversized toy silhouettes. Corner radius about 20 percent of the shorter side on cards and windows; fully rounded pills on small buttons and tags.
7. SURFACE PATTERNS (our twist): subtle tone-on-tone patterns of tiny gears, hex bolts, diamond plate and diagonal hazard stripes at 6 to 10 percent contrast on large surfaces only (header bands, card backs). Small domed rivets with a highlight on frame corners. A few tiny paint chips or scratches as personality, never dirt or rust texture.
8. METAL ACCENTS: copper/brass trim lines on frames (gradient #FFD08A to #E0903A to #8A4A1A). Steel parts cool light blue-grey (#E3EAF7 to #A9B8D6 to #5C6B8F). Never muddy.
9. DEPTH: draw NO drop shadow and NO cast shadow in the image (the shadow is added later in the game engine, and a shadow on the magenta ruins the cut-out). Create the chunky feel only through the darker, slightly thicker bottom edge and the shading.
10. COLOR: highly saturated, candy-bright but controlled. Each window or category owns ONE accent color (header band, its buttons, tags and icon backgrounds), so "color means area".
11. NO photorealism, no 3D render look, no lens flares, no bloom, no glassmorphism blur, no neon-cyber glow, no emoji style, no flat Material look, no thin wireframe icons.

PALETTE (anchors, derive the light and dark tones)
Outline navy #0E111E | Window body blue #35559F to #25427F | Panel navy #1B274F | HUD navy #161C3E | Inactive tab #1B2A57
Header orange #FFA726 (light #FFC04D, dark #E07B00) | Action green #4CC85A to #1E8530 | Info cyan #35C6FF (dark #1272B8)
Danger red #E5383B (light #FF6B6B) | Premium purple #BA68F0 | Gold #FFD54F (dark #FFB300) | Money green #7CFF8A
Text white #FFFFFF | Text dim blue #A9B8D6 | Steel #C9D3EA | Copper #E0903A
Rarity ladder (same on every item): Common grey #9AA4B8, Uncommon green #4CC85A, Rare blue #35C6FF, Epic purple #BA68F0, Legendary gold #FFD54F, Mythic red-pink #FF5C7A, Secret = dark navy body with a subtle rainbow rim. Rarity is shown by color AND by a different frame shape or corner badge, never by color alone.
Contrast rule: every zone that will hold text must keep at least 4.5:1 between its fill and white text, so leave dark or deeply saturated areas behind label zones.

ABSOLUTE RULES
- NO TEXT, NO LETTERS, NO NUMBERS anywhere in the image (unless the task below explicitly lists exact words). Leave clean empty plates and pills for labels, because the real text is added in the game. No fake words, no logos, no watermarks.
- No emoji, no glyph characters, no mockup scenes, no phones or hands, no perspective or tilt, no background scenery.
- Every asset sits flat, orthographic, front-facing on a SOLID PURE MAGENTA background #FF00FF, with a generous clear margin between assets so I can key it out. Magenta must never appear inside any asset. No shadows of any kind outside or under the asset.
- Frames, buttons and bars are perfectly symmetric left to right, with clean identical corners and tile-safe edges, so they can be cut into 9-slice pieces. No decoration crossing the center cut lines.
- Same line weight, same light direction, same gloss style, same corner logic across ALL assets of ALL images. The approved STYLE LOCK image (attached) is the law.
- Do not copy any existing game's UI, characters or icons. Silhouettes are original.
- Crisp and sharp: no blur, no JPEG artifacts, no banding, no stray pixels.
- Never crop assets at the image edge, never overlap assets, never add extras that are not on the list.

OUTPUT FORMAT
ONE image per answer, the highest resolution you can (square, 2048 px or more). A clean grid with equal cells, every asset centered in its cell and with equal visual weight. No captions. After the image, write one line saying what you could not do perfectly. Then wait for me.

QUALITY CHECK (do this silently before answering, fix any failure)
1 Every outline equal weight, tinted, never pure black? 2 Light top-left, exactly one gloss per object? 3 All assets look drawn by one artist in one afternoon? 4 Absolutely no text, letters or emoji? 5 Magenta pure, margins clean? 6 Frames, buttons, bars symmetric with clean 9-slice corners? 7 Each icon readable at 32 px? 8 Palette hex matches, text zones keep 4.5:1? 9 Silhouettes original? 10 Dark tray + bright cards structure respected?

NEGATIVE PROMPT (never produce)
text, letters, numbers, watermark, signature, logo, emoji, glyph symbols, photorealism, 3D render, blur, bokeh, soft airbrush gradients, grain, noise, texture overload, rust or dirt realism, neon glow, glassmorphism, thin outlines, inconsistent outline weight, multiple light directions, perspective distortion, tilt, mockup scenes, hands, phones, scenery, blurred drop shadows, cropped assets, overlapping assets, extra unrequested objects, asymmetrical frames, melted or warped shapes, muddy colors, desaturated palettes.

SPECIAL RULES FOR THIS IMAGE: this is a full-screen CONCEPT MOCKUP, so the magenta background rule does NOT apply here. Show the screen as a flat 2D game screenshot on a bright game background (blue sky, green meadow, low-poly junkyard hints, blurred slightly). Text is allowed ONLY for the exact English words I list, in ONE consistent bold rounded game font with a thick dark outline, never invented words, never garbled letters. Everything else follows the style rules above. Hard offset shadows are allowed in this concept image.
TASK: Redesign the attached phone HUD (landscape, aspect 750:381, 24 px safe margin left and right). Elements, in these places: top-left currency pill with a coin and the text "$24B" plus a thin bag bar "Bag 0/230 kg"; top-center Titan name bar with the text "Level 1 Rost-Krake" and an orange bar; top-right round settings button with a gear icon; below the Titan bar a toast "Scrap sold: +$1,250" with a green check badge; bottom-left two buttons "SHOP" (orange) and "MORE" (cyan) with small icons; bottom-right a wide green button "Buy now: Bag - $1,750" (thumb zone). All touch targets at least 44 px tall at 750 px width, all text at least 14 px equivalent. Keep the layout, upgrade every element to the Candy Scrap Cartoon style with real icons, dark trays and glossy buttons. Do not add elements.
```

## 3. Kurzer Negativ-Prompt (Deutsch, nur zur Erinnerung)
Kein Text, keine Buchstaben, keine Zahlen, keine Emojis, kein Foto-Look, kein weicher Schatten, keine duennen Linien, keine zwei Lichtrichtungen, nichts abgeschnitten, nichts ueberlappend, keine Extras ausser der Liste, Hintergrund NUR reines Magenta.

## 4. PRUEFLISTE (vor dem Weiterschicken an mich, 30 Sekunden):
[ ] Hintergrund reines Magenta, nichts abgeschnitten
[ ] Keine Buchstaben/Zahlen/Emojis im Bild
[ ] Alle Konturen gleich dick, Licht immer oben links
[ ] Jedes Teil bei Daumengroesse noch erkennbar
[ ] Wirkt wie von EINEM Kuenstler (gleich zum Stil-Lock)
Wenn 2 oder mehr Punkte durchfallen: Nachbesserungsprompt (unten), nicht neu anfangen.

## 5. NACHBESSERUNG (falls etwas nicht stimmt, einfach diesen Folgeprompt senden und die schlechten Teile benennen):
"Keep everything exactly as is, same style, same line weight, same light. Redraw ONLY these items: <Namen der schlechten Teile>. Problems: <z. B. outline too thin / gloss missing / shape unclear at 32 px / letters appeared / background not pure magenta>. Fix these and return the full image again."
