window.MK_REVIEW = [
{ title: 'Run, numbers and the three biggest deviations from the reference', text: `Run A (body) and run B (details, animation, effects) were done in one pass.
4989 of 5000 triangles, 82 parts, 12.00 x 14.00 x 12.00 studs, seed 31. Triangles per part are listed in the Parts tab.
1. Depth: the side view of the reference is much narrower than 12 studs. To meet the briefed size the legs reach further front and back, and the depth is stretched by 11 percent.
2. Tentacles: the reference has smooth tight curls with two rows of round suction cups. The model has 6 and 7 sided tubes, looser curls and one row of small studs.
3. Surface: the reference has many panel lines and rivets on head, body and legs. The model has a few seams and rivets on the head and almost none on the legs.` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed and looked at again:
1. Rivets stuck out like spikes. Flattened.
2. Eyes read white. Golden iris added.
3. Goggles hid the mouth. Goggles raised, mouth enlarged.
4. Pressure gauge sat too low. Raised.
5. Head seams were sunk and invisible. Now stand proud.
6. Repair plate on the back was invisible. Larger, with four rivets.
7. Head chimney too small. Enlarged.
8. Propeller too short. Longer blades.
9. Tentacles and head looked faceted. Smooth shading.
10. Closed eyelids were square blocks. Now rounded.
11. Phase 2 looked like phase 1. More steam.
12. First build had 7021 triangles and uneven left and right legs. Cut to budget, mirrored.
Still open:
13. The closed mouth and open mouth differ only in height.
14. The elbow joints have no cyan light (the side view shows one).` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, legs ripple, propeller turns, blinks, puffs from both chimneys.
walk: the six legs lift one after another while the head rolls along.
alert: a hop, wide eyes, arms fly out and the needle jumps.
attack: 1.3 s inflate and aim with a warning ring, then a steam ball from the chest core.
attack2: arms and front legs rise, then slam into a splash ring.
hit: white flash, jelly wobble of the head, sparks and a number.
stun: the head circles and the needle spins.
stunned: sags to the floor, lids heavy, cores swell so players know to strike.
death: swells, comes apart, propeller flies off, coins, then respawns.
respawn: spins and grows back with an overshoot.
victory: two hops, waving arms, confetti.
taunt: waves and toots the chimney twice.
entrance: unfolds from a slump with a camera push and name banner.
phase2: steam rises and the leg lights grow.
phase3: eyes and gauge turn cyan, sparkles, faster propeller.
enrage: shakes hard with arms spread.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Less surface detail than the reference; the 5000 triangle limit is used up.
2. 82 parts, far more than the 12 to 18 figure parts in the brief, because every colour area and joint is its own part.
3. Overlapping pieces have hidden faces inside; the brief asked for none.
4. Legs move as two rigid pieces, so big poses show a kink at the knee.
5. Toon light, outline, cyan phase 3 eyes and all effects exist in the viewer only, not in the GLB.
6. Sound is synthesised and was not checked by ear or for peak level.
7. No roster view and no boss scale toggle.
8. Looked at on a PC only, not on a phone, and the GLB is not imported into Roblox Studio yet.` },
{ title: 'Next ideas', text: `1. Round suction cups on the curls, paid for by fewer head triangles.
2. A third tentacle joint for softer curls.
3. A cyan light on each elbow.
4. Real panel plates on the body in the darker copper.
5. A third attack in phase 3: propeller lift and body slam.` },
{ title: 'Recipe for the next character', text: `1. Brief fields ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (splice.py).
2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. Brief BODY PARTS go to the part calls in part_build.js and the lists PAIRED and REQUIRED.
5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in part_pose.js.` }
];
