window.MK_REVIEW = [
{ title: 'Run and three biggest deviations from the reference', text: `Run A (body) and run B (details, animation, effects) were done in one pass.
1. Surface detail: the sheet has panel lines all over, many rivets and small gears on shoulders, arms and knees. The model has a few seam lines, few small rivets and fewer gears. All 5000 triangles are used.
2. Colours of the small lights: the side head lamps are pale yellow (the game rule fixes eyes to FFF0A0), the sheet shows them cyan.
3. Arms and drones: the hoses are 7 sided and their rings read weaker than on the sheet, drone wings are flat plates, not feathered wings.
Size: height 14 as briefed, width 12.6, depth 6.4. The depth follows the side view of the sheet. The guide value of 12 deep would stretch the boss to about twice its depth.` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed and looked at again:
1. 9072 triangles. Cut to 5000.
2. Some pivots sat away from their joint. Moved.
3. Hip joints stuck out as grey blocks. Made smaller.
4. Thighs looked thin. Thickened.
5. Plate under the plug hands was too wide. Narrowed.
6. Drone faces looked flat. Added a smile.
7. Side camera showed the other side than the sheet. Turned round.
8. Neck collar too thin. Made thicker.
9. Steam puffs too big. Made smaller.
Still open:
10. Rivets are hard to see at game distance.
11. Torso is rounder and less boxy than on the sheet.
12. Steam puffs are flat discs.
13. The tail hangs as in the front view; the back view of the sheet shows it on the other side.
14. Small gears on the lower torso are plain hexagons.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, the drone swarm bobs, the lens wanders and the shutter blinks.
walk: heavy alternating steps with sway, drones trail, the tail swings.
alert: a small hop, the lens narrows and the drones pop up.
attack: 1.2 s double plug raise with a warning ring, then a slam.
attack2: 1.3 s charge while the drones gather, then a cyan bolt from the lens.
hit: white flash, knock back, shards, sparks and a number.
stun: wobbling head, drones circle loosely.
stunned: sags, drones droop and the weak points swell.
death: swells, comes apart, drones fall, then respawns.
respawn: spins and grows back while the drones return.
victory: two hops with raised arms, an orbiting swarm and confetti.
taunt: knocks both plugs together in front of the gem.
entrance: boots up from a slump while the drones fly in, name banner.
phase2: chest gem pushes forward, shoulders open, sparks on the floor.
phase3: hovers, lens and gems turn pink, two see-through afterimages.
enrage: shaking, wide arms, frowning shutter.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Merged to one part per joint and colour. Lost for that: single drone motion (the four now move as one swarm), spinning rotors, antenna wobble, shoulder bob, ankle roll and the spin of the back gear.
2. Overlapping parts have hidden faces inside; the brief asked for none.
3. Still more parts than the 12 to 18 in the brief, because every colour area and every joint needs its own part.
4. Crouching pushes the legs into each other instead of bending the knees.
5. Sound is synthesised and was not checked by ear or for peak level.
6. No roster view and no boss scale toggle.
7. Outline, toon light, pink phase 3 colour and afterimages are viewer only and are not in the GLB.
8. Not tested on a phone, and the GLB is not imported into Studio yet.` },
{ title: 'Next ideas', text: `1. Import into Studio and measure the frame rate on a phone.
2. Ribbed hoses with darker rings.
3. Feathered drone wings.
4. Knee bend in the crouch.
5. Electric arcs between drones and gem in phase 2.` },
{ title: 'Recipe for the next character', text: `1. Brief ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (model.js).
2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. Brief BODY PARTS go to the part calls in build() and the lists PAIRED and REQUIRED.
5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in pose().` }
];
