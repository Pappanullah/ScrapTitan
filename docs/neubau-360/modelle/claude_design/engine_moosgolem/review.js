window.MK_REVIEW = [
{ title: 'What was built (run A: body, run B: details and animation)', text: `103 named parts, 7954 of 8000 triangles, 22 x 30 x 18.4 studs, 21 baked clips at 30 fps, GLB, game-name GLB, manifest with animation table and joints, OBJ parts, state machine with cross fades, pooled particles, synthesised sound, spec check.
The outline is a render pass of the viewer only. It is not in the exported file. Triangles per part: Parts tab.` },
{ title: 'Three biggest deviations from the reference', text: `1. Surface: the reference has painted moss and rust mottling, outlines around every plate and many small rivets. The model has flat colour areas and four rust patches.
2. Shapes: head, hands, feet and chest plate are boxier than the soft rounded drawing, and the belly core ring is larger. The mushroom cap is flatter.
3. Slime and frogs: slime is separate pegs with round ends instead of flowing edges. One frog looks forward and one back; the reference back view shows two frogs side by side.
Also: two vents instead of one chimney (brief), eyes are FFF0A0 glow behind a green iris, size is 22 x 30 x 18.4 from the reference instead of the guide value 24 x 30 x 24.` },
{ title: 'Flaws seen in renders: fixed and open', text: `Fixed and rendered again:
1. The cap rim hid the eyes.
2. The blue gills were barely visible.
3. The chest plate read as a hard sign (now smaller, softer corners).
4. Slime drips read as exclamation marks.
5. The back frog was hidden at the side.
6. Triangle count was 9678, now 7954.
7. A raised arm jumped when a clip was interrupted.
8. A hit during the entrance made the body jump 2.8 studs.
9. The cap covered the face when the golem sat down.
10. Damage smoke puffed over the face.
Still open:
11. Slime still looks like pegs.
12. When sitting, the legs show their flat soles and read as two blocks.
13. From the exact side the arm, pad and frog overlap into one mass.
14. Small chest gears look like stickers.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, cap wobble, blinks, the frog hops once per loop.
walk: heavy two step stomp with arm swing and a late cap.
alert: a short jump with wide eyes and an exclamation mark.
attack: lifts one leg high, then stomps; ring warning first.
attack2: both fists overhead, slam, a moss ball flies forward and splashes.
hit: short push back, squint, sparks and a number.
stun: wobbling head, half closed eyes.
stunned: sits down hard.
death: shake, sit, shrink, coins and shards, then respawn.
respawn: pops back with a small overshoot.
victory: two hops with fists up and confetti.
taunt: drums on its belly.
entrance: drops in, lands, roars under a name banner.
phase2: the belly hatch swings open around a bigger core.
phase3: a pad and both shin plates or chest plates drop off.
enrage: arms out, fast shake, dense smoke.
damage1 to damage5: shin plates, then pad and back plate, then arm guard and chest plate, then everything.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 103 parts are many for a game; rivets, decals and flower parts should be welded to their parent there.
3. The look is cleaner and blockier than the drawing (no mottling, hard edges).
4. Weight: the steps have a dip and a shake, but no squash in the rigid legs, so they can read as sliding.
5. No frame time graph, no roster view, no boss scale toggle; variants only as four palettes.
6. Not tested on a phone, not imported into Roblox, not seen in the game.` },
{ title: 'Next ideas', text: `1. One connected slime edge per pad instead of single drips.
2. Painted moss and rust as vertex colour on body, pads and feet.
3. A knee joint so the sit and the stomp read better.
4. Frogs that jump off when a pad breaks.
5. Pupils that follow the player.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, dims, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: movements per state; part_test.js: the REQUIRED list.
4. python make.py, node export.js out, every line PASS.
5. node build.js to make the page.` }
];
