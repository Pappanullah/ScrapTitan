window.MK_REVIEW = [
{ title: 'Run, numbers and three biggest deviations from the reference', text: `Run A (body) and run B (details, animation, effects) were done in one pass.
4994 of 5000 triangles, 78 parts, 8.85 x 14 x 5.11 studs.
1. Ropes: the reference has tight, fat braided cords. Mine are two twisted tubes with few segments, so up close they read as pink ribbons, not as braid.
2. Surface detail: the reference has panel lines, rivet bands, gear inlays on shoulders, hands and ears, and a ribbed waist. The model has flat faceted colour areas and few rivets.
3. Back and cape: the reference shows a purple cloak that fills the space between arm and leg with a soft curve. Mine is two flat side panels, and from the side it looks like a straight slab.
Size: height is 14 as briefed. Width and depth follow the reference. The guide value 12 x 14 x 12 would stretch the boss about 1.4 times wide and 2.3 times deep. To get it anyway, change size in the Spec tab and press Apply.` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed and looked at again:
1. Chest too narrow and flat. Widened and deepened.
2. Shoulder domes too small. Enlarged.
3. Forearms and hands thin for a heavy boss. Thickened.
4. Feet and shins narrow. Widened.
5. Cape covered the whole armoured back. Split into two side panels.
6. Planets looked like flat coins. Bigger balls, more latitude rings, thinner tilted rings.
7. Planets vanished inside the chest core during the volley. Circle widened.
8. Triangle count was 7138. Reduced to 4994.
Still open:
9. Braided ropes read as ribbons.
10. Eyebrows and eyelids are small, expressions are weak from far away.
11. The crown is square edged from above.
12. Shoulder gear inlays read as washers, not gears.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, planets bob and turn, blinks, steam from both pipes.
walk: heavy alternating steps with body sway, ropes and cape lag behind.
alert: small hop, crown jumps, wide eyes, drawn exclamation mark.
attack: 1.4 s slow raise of both fists with a warning ring, then a floor slam with dust.
attack2: planets circle the chest core while it charges, then a core shot.
hit: white flash, knock back, shards, sparks and a number.
stun: wobbling head, planets circle wide, half closed eyes.
stunned: kneels, planets drop, weak points swell.
death: swells, comes apart, crown flies off, coins, then respawns.
respawn: spins and grows back with an overshoot.
victory: two hops with both fists up and confetti.
taunt: polishes the chest core, then points at the crown.
entrance: rises from a kneel, planets fly in, name banner.
phase2: shoulders lift and open, planets grow, wind swirls.
phase3: eyes turn cyan, crown lifts with sparkles, knee lights flare.
enrage: fast shaking, arms spread, planets race.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Much less surface detail than the reference.
2. Ropes do not read as braided.
3. 78 parts, far more than the 12 to 18 figure parts in the brief, because every colour area is its own part.
4. Overlapping parts have hidden faces inside; the brief asked for none.
5. Crouching slides leg pieces into each other instead of bending the knees.
6. Sound is synthesised and was not checked by ear or for peak level.
7. No roster view and no boss scale toggle.
8. Toon light, outline, cyan phase 3 eyes and the effects are viewer only and are not in the GLB.
9. Looked at on a PC only, not on a phone, and the GLB is not imported into Studio yet.` },
{ title: 'Next ideas', text: `1. Ropes as a chain of short thick beads, paid for by fewer crown triangles.
2. A rivet band across the chest and belt.
3. Real gear teeth on the shoulder inlays.
4. Real knee bend with two bone legs.
5. A planet ring stomp as a third attack in phase 3.` },
{ title: 'Recipe for the next character', text: `1. Brief fields ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (splice.py).
2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. Brief BODY PARTS go to the part calls in part_build.js and the lists PAIRED and REQUIRED.
5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in part_pose.js.` }
];
