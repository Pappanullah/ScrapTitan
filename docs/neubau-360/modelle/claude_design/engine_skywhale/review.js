window.MK_REVIEW = [
{ title: 'Run, numbers and three biggest deviations from the reference', text: `This boss has more than 12 parts, so the work is split: run A (body, export) and run B (details, animation, effects). Both were done in this one pass.
4918 of 5000 triangles, 67 parts, 12 x 14 x 12 studs, 17 clips.
1. Depth: the side view of the reference is about 15 studs deep for a 14 stud height. The brief says 12, so the whale and its tail are shorter.
2. Surface: the reference is a smooth round balloon with many rivets, stitches and fittings. The model is visibly faceted and has far less hardware.
3. Face: eyes are pale yellow glow and the tongue glows orange because the game rules fix those two glow colours. The reference has white eyes and a pink mouth, and thinner brows.` },
{ title: 'Flaws found in renders and what was changed', text: `1. 7204 triangles on the first build. Cut to the budget.
2. Flippers were a thin line from the front. Now broad blades.
3. Flippers made the box too wide and got squeezed. Span refitted.
4. White mouth rim looked like two horns. Now a thinner belly coloured lip and a deeper mouth.
5. Pupils too small. Enlarged.
6. Basket shallow and ropes long. Basket deepened.
7. Forehead stitches read as extra eyebrows. Reduced.
8. Chimneys too small. Enlarged.
9. Tail flukes too small. Enlarged.
10. Cheeks hardly visible. Enlarged.
11. Brows heavy and low. Raised and made thinner.
12. Rain in phase 2 hardly visible. Drops made bigger and darker.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: the balloon breathes and bobs, the basket swings late, propellers turn.
walk: flippers row, the tail pumps and the basket rolls behind.
alert: squash, big hop, wide eyes and a drawn exclamation mark.
attack: rears back and inflates for 1.3 s with a warning ring, then blows an air ball.
attack2: floats up, hangs, belly flops and sends out a wave.
hit: white flash, knock back, shards, sparks and a number.
stun: slow wobble with half closed eyes.
stunned: sinks and tips while the weak points swell.
death: swells, the gears and flippers fly off, coins, then respawns.
respawn: spins and grows back with an overshoot.
victory: two proud bobs with flapping flippers and confetti.
taunt: barrel nod and two tail slaps.
entrance: sinks in from above, settles, long call with a name banner.
phase2: wing joints light up, side gears move out, rain falls, chimneys smoke.
phase3: rainbow, sparkles, bigger chest core.
enrage: fast shaking and heavy smoke.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Faceted balloon instead of the smooth toy surface of the reference.
2. Much less brass hardware than the reference.
3. Expressions are subtle at game distance, the mouth changes little in the attack.
4. Overlapping parts have hidden faces inside; the brief asked for none.
5. 67 parts, far more than the 12 to 18 figure parts in the brief, because every colour area is its own part.
6. Sound is synthesised and was not checked by ear or for peak level.
7. No roster view and no boss scale toggle.
8. Outline, toon light, rainbow, rain and other effects are viewer only and are not in the GLB.
9. Tested on a PC only, not on a phone, and the GLB is not imported into Studio yet.` },
{ title: 'Next ideas', text: `1. Smoother balloon paid for with simpler porthole rings.
2. A second harness band with more rivets.
3. Eyes that close into happy arcs for victory.
4. A water spout attack from the chimneys.
5. Basket lanterns that swing on their own joints.` },
{ title: 'Recipe for the next character', text: `1. Brief ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (splice.py).
2. COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. BODY PARTS go to the part calls in part_build.js and the lists PAIRED and REQUIRED.
5. ATTACK STYLE goes to STATES, CONDITION and the branches in part_pose.js.` }
];
