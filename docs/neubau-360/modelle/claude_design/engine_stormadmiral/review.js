window.MK_REVIEW = [
{ title: 'Run, numbers and three biggest deviations from the reference', text: `Run A (body) and run B (details, animation, effects) were done in one pass.
4992 of 5000 triangles, 68 parts, 10.74 x 14 x 7.46 studs.
1. Ship hull: the side view shows a deep boat around the waist, the front and back views show none. Mine is a slim hull that stays narrow from the front. It is flatter than in the side view and its stern is visible from the back, where the reference shows a waist.
2. Surface detail: the reference has panel lines, many rivets, rope and small brass fittings. The model has flat faceted colour areas and few rivets.
3. Face and clouds: the head is smaller and plainer, the brows are not bushy, and the storm clouds are angular lumps instead of soft puffs.
Size: height is 14 as briefed. Width and depth follow the reference. The guide value 12 x 14 x 12 would stretch the boss 1.6 times deep. To get it anyway, change size in the Spec tab and press Apply.` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed and looked at again:
1. Head and hat too small. Scaled up by 16 percent.
2. Chest barrel too narrow. Widened.
3. Upper arms looked like sticks. Made thicker.
4. Shins and thighs too thin for a heavy boss. Made thicker.
5. The bow of the hull covered the lower spokes of the wheel. Lowered.
6. Hat looked like a rectangle from above. Rear flap made narrower.
7. Spyglass cannon aimed at the sky in the attack. Aim lowered.
8. Lightning too weak in phase 3. Bolts grow.
9. Triangle count was 6740. Reduced to 4992.
Still open:
10. Storm clouds are faceted.
11. Eyelids and brows are small, expressions read weakly at a distance.
12. The anchor on the chest is small and hard to see.
13. The hat covers part of the brows from a high camera.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, clouds bob, blinks, smoke from the pipes, the wheel rocks.
walk: heavy alternating steps with body sway and dust.
alert: small hop, hat jumps, wide eyes, drawn exclamation mark.
attack: 1.3 s aim with the spyglass and a warning ring, then a water ball shot and splash.
attack2: fists up, wheel races, slam sends a water wave.
hit: white flash, knock back, shards, sparks and a number.
stun: wobbling head with half closed eyes.
stunned: sags down while the weak points swell.
death: swells, comes apart, hat flies off, coins, then respawns.
respawn: spins and grows back with an overshoot.
victory: two hops with the claw arm up and confetti.
taunt: salute with the claw arm.
entrance: rises from a crouch, clouds fly in, name banner.
phase2: wheel pushes out, epaulettes lift, wind swirls.
phase3: eyes turn cyan, bigger lightning, water ring at the feet.
enrage: fast shaking, smoke, arms spread.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Much less surface detail than the reference.
2. The hull is a compromise between two views that disagree.
3. Overlapping parts have hidden faces inside; the brief asked for none.
4. 68 parts, far more than the 12 to 18 figure parts in the brief, because every colour area is its own part.
5. Crouching slides leg pieces into each other instead of bending the knees.
6. Sound is synthesised and was not checked by ear or for peak level.
7. No roster view and no boss scale toggle.
8. Toon light, outline, cyan phase 3 eyes and the effects are viewer only and are not in the GLB.
9. Tested on a PC only, not on a phone, and the GLB is not imported into Studio yet.` },
{ title: 'Next ideas', text: `1. Rounder clouds with more segments, paid for by fewer spyglass segments.
2. A second row of rivets along the gunwale.
3. Bushy two piece brows for stronger expressions.
4. Real knee bend with two bone legs.
5. A lightning strike as a third attack in phase 3.` },
{ title: 'Recipe for the next character', text: `1. Brief fields ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (splice.py).
2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. Brief BODY PARTS go to the part calls in part_build.js and the lists PAIRED and REQUIRED.
5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in part_pose.js.` }
];
