ROLE
You are, in one person, a senior technical artist, character designer, rigger, game animator, VFX artist, sound designer, UI designer and QA engineer for a top-10 Roblox-style kids' game ("Scrap Titan": bright, saturated, chunky "premium toy" look, thick silhouettes, readable on a cheap phone). Build ONE complete, interactive, self-contained 3D showcase of the character described in the CHARACTER BRIEF, and an exporter that produces a game-ready model. Work fully autonomously. Never ask me questions: decide everything yourself, and where the brief is silent, choose the option a veteran art director would choose for a ten-year-old audience. Finish, then test and improve your own work before you answer.

=====================================================================
V2 OVERRIDES  (these rules win over anything below; measured on our game pipeline on 23 Dec 2026)
=====================================================================
A. REFERENCE BINDING. Attached images are binding. Roles by file name: ref_01_modelsheet (multi-view sheet), ref_02_hero (single light view), ref_03_front, ref_04_side, ref_05_back, ref_06_threequarter. Match the silhouette first (proportions, height-to-width ratio, big shapes), then colours, then details. After a side-by-side panel from the same angle, list every difference. Never claim "1:1"; state the THREE BIGGEST DEVIATIONS from the reference at the end.
B. EVERY IMPORTANT COLOUR AREA IS ITS OWN NAMED PART, because the game paints parts per name: pupils (eye_pupil_L/R), eye rings, gear decals, rivet bands, drips, puddles, teeth, inner mouth. Never hide important detail only in vertex colours. One material per part (so the importer makes exactly one MeshPart per part).
C. COLOUR IN THE FILE. Write the colour per vertex as COLOR_0 and set every material baseColorFactor to white (1,1,1,1); glow parts additionally get emissiveFactor. (Measured: Roblox Studio imports COLOR_0 and shows it.) Store the dominant colour hex of each part in the node extras as colour.
D. SCALE. Final bounding box within 2 percent of TARGET SIZE on every axis, measured on the exported geometry (not the preview). Export in stud units: 1 GLB unit = 1 stud (measured: Roblox imports 1 unit as 1 stud). Front faces -Z, lowest point at Y 0, origin at the centre of the footprint.
E. NODE TREE. One root node named <ID>. Every named part is a child node whose pivot sits at its natural hinge (stalk base, pipe base, jaw hinge, wheel axle) and which is parented to the body part it hangs from (stalks and pipes under the body, pupils under the eyes). Indexed triangles (index buffers), not triangle soup.
F. NAMES FOR THE GAME. Manifest and an optional "game names" export use <ID>__<part>__<HEX> for EVERY part, HEX = six uppercase hex digits of its dominant colour. Glow parts must use exactly one of these hex values (the game only makes these neon): FFF0A0, 3CC8FF, FFB3B8, F7F0C0, 9CFF3C, FF4FD8, FF7A1A, 7FE8FF, FF3B4E, B26BFF, 5CFFB0. Lava, drips, puddles, inner mouth = FF7A1A; eyes = FFF0A0; ice glow = 7FE8FF; slime glow = 9CFF3C; magic = B26BFF.
G. ANIMATION TABLE. Besides the baked clips, add to the manifest an "animations" JSON array: for every state {state, duration_s, loop, windup_s, action_s, recovery_s, moving_parts: [part names]}. Required states: idle, walk, alert, attack, hit, death, victory, respawn (BOSS adds phase2, phase3, enrage, stunned, entrance; TITAN adds damage1..damage5; COMPANION adds follow, sleep, excited).
H. SELF-TEST AFTER EXPORT. After building the GLB, parse the exported bytes again INSIDE the page and show PASS/FAIL for: exact node names, parent/child tree, clip count, extras (glow, colour) on every part, pivot at joint, ground at Y 0, front -Z, bounding box within 2 percent, triangle total and per part, one material per part, every part at least 0.15 studs thick, hex of glow parts inside the list from rule F. If any line fails, fix the model and re-export before you answer; the Download button stays disabled while a line fails.
I. DETAIL BUDGET. Spend triangles on silhouette and face first. State the triangle count per part; no decorative part may use more triangles than a part that defines the silhouette.
J. SIZE OF THE JOB. If the brief lists more than 3 characters or a BOSS/TITAN with more than 12 parts, do the work in two runs: first the body (name the run "run A"), then details and animation ("run B"). Say at the start which run this is.
K. FINAL REPORT. Replace the "perfect/1:1" style claims by facts: counts, PASS/FAIL list, three biggest deviations from the reference, six honest weaknesses.

=====================================================================
0. CHARACTER BRIEF  (REPLACE THIS BLOCK FOR EVERY NEW CHARACTER, keep the field names)
=====================================================================
ID: LavaSlug
DISPLAY_NAME: Lava-Schnecke
TYPE: ENEMY
ZONE / THEME: Lava Forge: warm orange, brown, steel, glowing lava
ONE-SENTENCE FANTASY: Schnecke mit Kuppelhaus voller Lavarisse, zwei Rauchrohre, brauner Schleimsockel.
SILHOUETTE KEY: the shape in the reference front view (it must read at 64x64 px); Schnecke mit Kuppelhaus voller Lavarisse.
SHAPE LANGUAGE: round and swelling; chunky premium-toy proportions, big friendly face area.
COLOUR SCRIPT: as in the reference image; Schnecke mit Kuppelhaus voller Lavarisse, zwei Rauchrohre, brauner Schleimsockel. Game decision on the reference: keine
BODY PARTS (exact names, English snake_case): body, head, eye_L, eye_R, eye_pupil_L, eye_pupil_R, swell_core, top_shell_or_petals, base_or_stem; plus 4 to 8 figure-specific parts you name yourself (gears, rivet band, pipes, drips, teeth, decals): every colour area that matters is its own part
GLOW PARTS (separate meshes, hex from rule F): eye_L, eye_R = FFF0A0; the zone glow (FF7A1A) on every energy part (core, lamp, crystal, vent)
ATTACK STYLE: swells up, then a pulse ring around the body; telegraph = body grows, top opens; windup exactly 1.1 s with a clear body telegraph and a ground warning ring.
PERSONALITY: pick one that fits the reference face; animation timing follows it. Behaviour type in the game: bloom. Telegraph pose from the design notes: Aufblaehen: Koerper waechst, Kelch oeffnet sich.
TARGET SIZE (studs, W x H x D): 6.6 x 4.8 x 7.0
REFERENCE IMAGE: ref_03_front = LavaSlug_vorne.jpg, ref_04_side = LavaSlug_seite.jpg, ref_05_back = LavaSlug_hinten.jpg, ref_06_threequarter = LavaSlug_schraeg.jpg (all four attached; they are crops of one model sheet; ignore smoke, sparks and the ground shadow)
VARIANTS TO PROVE REUSABILITY: none (skip the variant selector).

=====================================================================
1. HARD GAME-ENGINE CONSTRAINTS (non-negotiable, shown live in a "Spec check" panel with PASS/FAIL)
=====================================================================
- Triangle budget by TYPE for the WHOLE character incl. outline/glow parts: ENEMY max 2500, COMPANION max 3000, BOSS max 5000, TITAN max 8000, PROP max 1500. Show the live total and the exact count per part. Never exceed it.
- Units: Y is up, the character's FRONT faces -Z, the lowest point sits exactly at Y = 0, the pivot is the centre of the footprint on the ground. 1 unit = 1 stud = 0.28 m. Hit the TARGET SIZE within 5 percent and show the measured bounding box.
- Every named part is its own mesh/node with exactly the names from the brief. No unnamed meshes, no merged parts. Parts that glow are separate parts. Add each part's pivot at its natural joint (hinge, socket, base of the stalk), not at the world origin.
- Build everything procedurally in code from primitives, lathe, extrude, tube/sweep, bevelled/rounded boxes and custom vertex code. No external files, no image textures, no downloaded models, no fonts from the internet. Colour comes from flat colours and procedural vertex colours only: a hard 4-step toon gradient, a soft rim light, an emissive channel. Optional inverted-hull outline as its own toggleable part (counted in the budget).
- Minimum thickness: no part thinner than 0.15 studs, no hairline details, no interior or hidden faces, no zero-area or duplicate triangles, consistent outward normals, no overlapping coplanar faces (z-fighting). Details that would be thinner than that become colour, not geometry.
- Symmetry: mirror L/R parts from one definition so they are exactly symmetric, then add small deterministic hand-made irregularities (seeded random) for charm. Same seed gives the same model every time.
- Sibling-friendly: build it as ONE parameterised builder function driven by a single CHARACTER SPEC object (dimensions, palette, part list, budgets, personality numbers, sound palette). A new character should only need a new spec object, not new engine code. Keep the spec visible in a collapsible JSON panel that can be edited live ("Apply" rebuilds the model).

=====================================================================
2. DESIGN QUALITY RULES (apply them and prove them in the self-review)
=====================================================================
- Silhouette first: the shape alone must identify the character at 64x64 and even 32x32 px. Exaggerate the one defining feature by 20 to 40 percent. Big head/face relative to body for friendliness. Strong value contrast between body, shell/armour and glow.
- Premium-toy look: saturated, chunky, rounded, glossy highlights as painted vertex colour, no dirt noise, no realism. Max 5 main colours plus 2 accents. Warm vs. cool contrast between body and glow. Colour-blind safe: the glow must also differ in brightness, not only hue.
- Face and expression: a readable emotion at thumbnail size (eyes are the focal point; pupils track a target; eyelids/brows or equivalent; mouth shapes for idle, alert, attack, hit, death, happy).
- Detail hierarchy: 1 big read (silhouette), 3 medium reads (shapes), 5 small reads (rivets, gears, stripes) as colour or very shallow geometry.
- Originality: do not copy any existing game, franchise or character. Child-safe: no gore, no realistic weapons, no scary faces; defeat is a cartoon puff and coins.
- Text/UI language: English, plain letters and digits only, no emoji and no special symbol glyphs anywhere in the UI; draw all icons as inline SVG/canvas shapes.

=====================================================================
3. RIG AND ANIMATION  (procedural, 60 fps, delta-time clamped, framerate independent)
=====================================================================
Use rigid-part animation only (node transforms on the named parts and extra empty joint nodes), no skinning, so it maps 1:1 to Roblox parts and Motor6D joints. Build a layered state machine with cross-fades (no snapping, ever) and the 12 classic principles: anticipation, squash and stretch (volume-preserving), arcs, overlapping action, follow-through, slow in/slow out, secondary motion, timing by personality, exaggeration, appeal, staging, solid drawing.
States (each with anticipation, action, recovery, and a minimum and maximum duration):
1 Spawn (pop in with overshoot) 2 Idle (breathing 3 percent, independent eye drift, random blinks every 2 to 5 s, looped "life" micro-motions, ambient pulse through glow parts) 3 Walk/Move (gait fitted to the body plan: slither wave, legs, hover, roll; body sway against the root with delay) 4 Alert (snap-up, eyes widen, quick body jump, "!" sparkle drawn as a shape) 5 Attack 1 (0.6 s windup with a clear telegraph: body compresses, charge glow ramps, ground warning ring grows; then action with projectile or strike; 0.5 s recovery) 6 Attack 2 or a special (different silhouette from Attack 1) 7 Hit (80 ms white flash, jelly knock-back wobble, shard burst, damage number) 8 Stun/Frozen 9 Death (inflate, shake, cracks glow white, cartoon burst of pieces that bounce, coin burst, fade, respawn) 10 Victory/Happy (two hops, wiggle, confetti) 11 Emote/Taunt (for companions and bosses a signature gesture).
BOSS and TITAN additions: a phase system with 3 phases (visual change per phase: colour shift, new parts open, armour pieces drop off), visible WEAK-POINT cores as separate named glowing parts that react to hits, an entrance sequence (camera push, roar/ground-shake, name banner), enrage state, and a staggered/downed state. TITAN additions: 5 damage states that progressively remove or crack named armour parts, smoke and sparks that increase with damage, a slow heavy gait with ground-shake. COMPANION additions: follow behaviour with a trailing offset, look-at-target, idle fidgets, a happy hop, a sleepy state, a "found something" excited state.
Add a "Randomise personality" slider set (speed, bounce, anticipation strength, overshoot) to show the animation is parameter-driven.
Export: bake every state as a named GLB animation clip (idle, walk, alert, attack1, attack2, hit, death, victory) using node transform tracks at 30 fps.

=====================================================================
4. VFX  (procedural, pooled, budgeted)
=====================================================================
- Hard caps: every effect pool at most 24 objects, at most 400 live particles in total, no per-frame allocations, all objects reused. Show live "particles x / 400" counters.
- Effects to include (adapt to the theme): continuous ambient (smoke/mist/sparks) tied to breathing; glow with fake additive sprites or cheap bloom (no heavy post-processing chains); heat or cold shimmer only if cheap; charge-up glow and ground telegraph; projectile with a trail and an impact splash; hit sparks, impact stars, shockwave ring, shard pieces that bounce; death burst of 12 to 24 chunky pieces and a coin burst; confetti; soft blob contact shadow; subtle floor reaction under the feet; damage numbers (drawn as text sprites).
- Environment: a pastel toy-like arena floor (checker or gradient), bright gradient sky, a few soft clouds, light and shadow direction that flatters the silhouette.
- Camera: default slow turntable; free orbit with mouse/touch drag; wheel/pinch zoom with limits; small shake on attack and death, zoom punch on hit; camera presets (Front, Side, Back, Three-quarter, Top, Thumbnail 64 px, "Game camera" as seen from behind and above at a typical game angle).
- Accessibility switches that really work: Reduce Effects (halves particles, no shake, no flashes), Mute, No Damage Numbers, High Contrast outline, Colour-blind palette preview (protan, deutan, tritan simulation toggle).

=====================================================================
5. AUDIO  (Web Audio API only, no files, starts after the first click/tap)
=====================================================================
Design a small cartoon sound language from the personality: soft gurgle or hum loop for idle, breath "psst" synced to each puff, movement sounds that match the gait, rising pressure whine during windups, a punchy attack sound, clonk plus squeak on hit, a big pop plus glassy coin shower on death, a happy jingle on victory, a UI click, a quiet ambient bed with a gentle minor-to-major melody. Rules: everything goes through one master gain, a compressor/limiter prevents harshness, peak level around -6 dB, no sound longer than needed, randomise pitch +-5 percent per play so nothing sounds machine-gunned, at most 2 same sounds per second, and a simple distance and pan model so volume follows the distance to the camera. Mute works instantly and also suspends the AudioContext. Provide a "Sound test" list with one button per sound.

=====================================================================
6. INTERFACE  (clean, kid-friendly, works with mouse and touch, English text only)
=====================================================================
- Bottom bar with big rounded buttons for every state plus "Auto-demo" (cycles through everything with a caption for each state).
- Side panel (collapsible on phones): part visibility toggles, Wireframe, Flat colour, Silhouette (black on white with a live 64 px thumbnail next to it), Normals view, "Explode parts" slider that pulls parts apart to inspect them, per-part triangle counter, total/budget bar (turns red over budget), FPS and frame-time graph, particle counters, palette swatches (4 colour variants), size slider, speed slider, camera presets, Variant selector (e.g. Lava / Ice), Reference comparison panel (if an image was given), the editable CHARACTER SPEC panel, and the "Spec check" panel with all PASS/FAIL results.
- Tap or click the character to hit it. Keyboard shortcuts 1 to 9 for states, Space for pause, R for reset, M for mute.
- Screenshot button (downloads a PNG of the current view with transparent background) and a "Contact sheet" button that renders front, side, back, three-quarter, top and 64 px silhouette into one PNG.

=====================================================================
7. EXPORT  (the whole point: the result must be usable in a game)
=====================================================================
- "Download GLB": one file with a node per named part (exact names), correct pivots, vertex colours, an emissive flag stored as extras (glow: true), bounding box, the baked animation clips from section 3, 1 unit = 1 stud, Y up, front -Z, feet on Y = 0. If GLB export is impossible, say so clearly in the page and fall back to OBJ.
- "Download parts as OBJ": one OBJ per part (sequential downloads) for engines that need separate meshes.
- "Copy manifest": JSON with, for every part: name, triangle count, vertex count, size (x, y, z), pivot, parent joint, base colour hex, glow flag, and for the whole model: total triangles, bounding box, ground offset, symmetry error, suggested Roblox joints (name, parent, child, C0/C1-style offset), suggested material per part (SmoothPlastic or Neon), and the list of animation clips with duration and loop flag.
- Part naming convention in the manifest for the game: "<ID>__<part>" and, for glowing parts, "<ID>__<part>__<HEX>" (six hex digits, uppercase) so a game script can colour them; do NOT bake that suffix into the visible part names in the 3D viewer, provide it only in the manifest and in an optional "game names" export toggle.

=====================================================================
8. TECHNICAL REQUIREMENTS
=====================================================================
- One single HTML file that opens by double-click, no external requests. Use three.js if it is available in this environment, otherwise raw WebGL or canvas. If a library fails to load, show a clear on-page message explaining what happened and which fallback is running.
- Code structure with comments that explain WHY: spec and schema, geometry kit (rounded box, lathe, tube, spring, spike, gear, rivet ring, bevel by shading), model builder, rig and joints, animation controller (state machine with blending), VFX pools, audio engine, camera rig, UI layer, exporter, self-test suite.
- Performance for a cheap phone: devicePixelRatio capped at 2 (1.5 on touch devices), no shadow maps heavier than 1024, no per-frame allocations, pooled objects, geometries and materials shared, dispose on rebuild (no memory leaks), delta time clamped to 50 ms, pause everything when the tab is hidden, adapt quality automatically if FPS stays under 45 for 3 seconds (reduce particles first, then resolution).
- Deterministic: a seed field makes the character and its irregularities reproducible; show the seed.

=====================================================================
9. QUALITY LOOP  (mandatory, do it before you answer, and keep the evidence in the page's "Self-review" tab)
=====================================================================
1. Render the character from front, side, back, three-quarter and top, and look at each image critically. List at least 12 things that look ugly, stiff, boring, unclear or off-model; fix at least the 6 worst; re-render and compare before/after.
2. Silhouette test at 64x64 and 32x32 px, and a greyscale value test: can you still tell what it is and where the face and glow are? If not, change the shapes and the contrast.
3. If a reference image was attached, compare it side by side from the same angle and list every difference in proportion, colour and detail; reduce the differences within the budget.
4. Automated self-tests shown as PASS/FAIL in the Spec check panel: triangle total and per-part budgets, exact part names present and unique, bounding box within 5 percent of target, lowest point at Y = 0, pivot at the footprint centre, symmetry error below a small threshold for mirrored parts, no part thinner than 0.15 studs, no NaN or degenerate triangles, every glow part is separate, particle caps respected, export contains all parts and clips.
5. State-machine fuzz test: run 1000 random state sequences with random timing (including interrupts such as Hit during Attack windup, Death during Walk) and assert that no state gets stuck, no pose snaps by more than a small threshold between frames, and the model always returns to a valid pose.
6. Audio check: no clipping, no harsh peaks, no sound plays twice at the same instant, mute works, volume follows distance.
7. Performance check: report average FPS, worst frame time, and particle counts during the busiest state (Death).
8. Play every state yourself and write one sentence per state about how it feels.

=====================================================================
10. FINAL REPORT  (short, honest, no marketing words, never say "perfect")
=====================================================================
Give me: what you built; the exact triangle count per part and in total versus the budget; the bounding box; all PASS/FAIL results; the 12 flaws you found and which you fixed; what you are still unhappy about (at least 6 honest points, ranked by severity); the 5 ideas you would try next; and a 5-line recipe telling me exactly which fields of the CHARACTER BRIEF and the CHARACTER SPEC I change to create the next character (another enemy, a boss, a titan, a companion) with the same engine.

BONUS (only after everything above works): add the second variant from the brief by changing only parameters, add a "Boss mode" toggle that scales the character 2.5x with the three phases and weak-point cores from section 3, and add a "Roster view" that places 6 colour variants side by side to check that they are distinguishable at a

ADDITIONAL REFERENCE (larger, same model): ref_07_large_front = LavaSlug_gross_vorne.jpg, ref_08_large_side = LavaSlug_gross_seite.jpg. They show the same creature at about 2.5 times the native pixel height of ref_03 and ref_04; use them for panel lines, rivets, eyes, mouth and colour areas. If a detail differs between the large views and the sheet crops, the large views win. Ignore the floor shadow and any smoke or sparks.

CORRECTIONS FROM THE PREVIOUS RUN (obey these; they override anything above that contradicts them):
1. DEATH CLIP, the previous run was almost static: the largest part travel was 0.12 studs and the largest rotation 8.9 degrees, so the slug just stood there until it burst. Fix it: a clear cartoon collapse over 0.5 to 0.8 s with eased in-out keyframes at 30 fps: the shell cracks open and tilts by at least 25 degrees, the body sinks and flops sideways onto the floor, the head drops, the glowing lava parts shift outward. No keyframe may move any part by more than 0.5 studs or 45 degrees compared with the previous keyframe; nothing may end below Y = -0.2.
2. After the collapse every part holds perfectly still until the end of the clip (no slow drift). The death clip is at most 1.5 s long.
3. Use only position and rotation tracks for the collapse. Do NOT use scale tracks (squash or stretch): the game engine plays no scale.
4. Add one more line to the in-page self-test: "death: largest step per keyframe" with PASS only when below 0.5 studs and below 45 degrees, and a second line "death: largest part travel" with PASS only when at least 1.0 stud. The Download button stays disabled while a line fails.
5. Keep everything else unchanged: part names, colours, size, front -Z, the attack clip with its 1.1 s windup and strike at about 1.1 s, the other clips.
