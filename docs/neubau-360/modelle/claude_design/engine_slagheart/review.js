window.MK_REVIEW = [
{ title: 'Run, numbers and three biggest deviations from the reference', text: `Run A (body) and run B (details, animation, effects) were done in one pass.
4988 of 5000 triangles, 79 parts, 9.83 x 14 x 5.45 studs.
1. Surface detail: the reference has many panel lines, rows of rivets on every brass band, hex bolts and hose clamps. The model has flat faceted colour areas and few rivets.
2. Face: the reference face is round and soft with white eyes and a wide open smile. Mine is a blockier mask with ringed eyes and a flat row of teeth.
3. Plumbing and belly: the copper hoses are thinner and more angular, and the glass of the furnace window is flat where the reference has a bulging glass dome.
Size: height is 14 as briefed. Width and depth follow the reference. The guide value 12 x 14 x 12 would stretch the boss more than twice as deep. To get it anyway, change size in the Spec tab and press Apply.` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed and looked at again:
1. Head too small. Scaled up by 18 percent.
2. Dark eye rings read as goggles. Rings thinner and red, pupils bigger.
3. Mouth read as a frown. Wider smile.
4. Chimney too thin. Widened and raised.
5. Thighs looked missing. Orange and thicker.
6. Upper arms and forearms too thin. Thickened.
7. Fire too small in the window. Enlarged.
8. Heart too pointed at the bottom and too flat from the side. Rounded and deepened.
9. Attack flash covered the face. Softened.
10. Triangle count was 6964. Reduced to 4988.
11. Gold collar of the reference was missing. Added.
Still open:
12. Back hoses are partly hidden in the body.
13. Brows sit close on the eyes and weaken the friendly look.
14. Lava drips in phase 2 look like straight bars.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, flickering fire, blinks, chimney puffs.
walk: heavy alternating steps with body sway and dust.
alert: small hop, shoulders pop up, wide eyes, drawn exclamation mark.
attack: 1.25 s lean back while the window glows, warning ring, then a fireball.
attack2: both fists overhead, then a floor slam with shockwave ring and shards.
hit: white flash, knock back, fire ducks, shards and a number.
stun: wobbling head, half closed eyes, weak fire.
stunned: sags down while the three weak points swell.
death: overheats, comes apart like a toy, coins, then respawns.
respawn: spins and grows back, fire relights.
victory: two hops with both fists up and confetti.
taunt: two thumps toward the furnace with steam puffs.
entrance: wakes from a crouch, fire lights, roar and name banner.
phase2: shoulders lift and vent steam, lava drips and puddles appear.
phase3: shoulders lift further, white hot fire, ring at the feet, sparks.
enrage: fast shaking, arms spread, chimney blows.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Much less surface detail than the reference.
2. The face has less charm than the reference.
3. Overlapping parts have hidden faces inside; the brief asked for none.
4. 79 parts, far more than the 12 to 18 figure parts in the brief, because every colour area is its own part.
5. Crouching slides leg pieces into each other instead of bending the knees.
6. Sound is synthesised and was not checked by ear or for peak level.
7. No roster view and no boss scale toggle.
8. Toon light, outline, glow sprites and effects are viewer only and are not in the GLB.
9. Lava puddles and drips are visible in the GLB at rest; the game must hide them in phase 1 (see show_from_phase in the manifest).
10. Tested on a PC only, not on a phone, and the GLB is not imported into Studio yet.` },
{ title: 'Next ideas', text: `1. A rounder face with a curved smile, paid for by fewer collar and hose segments.
2. A glass dome over the furnace window.
3. Real knee bend with two bone legs.
4. Curved lava drips that stretch and drop.
5. A third attack in phase 3: chimney ember rain.` },
{ title: 'Recipe for the next character', text: `1. Brief fields ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (splice.py).
2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. Brief BODY PARTS go to the part calls in part_build.js and the lists PAIRED and REQUIRED.
5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in part_pose.js.` }
];
