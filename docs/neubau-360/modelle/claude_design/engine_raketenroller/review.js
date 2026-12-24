window.MK_REVIEW = [
{ title: 'What was built (run A and run B together)', text: `72 named parts, 7642 of 8000 triangles, 19.2 x 30 x 14.2 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, state machine with cross fades, pooled particles, synthesised sound, spec check.
Triangles per part are in the Parts tab.
Brief names mapped onto your model sheet (it shows one eye, one wheel, one nozzle):
head = red nose cone. leg_L and leg_R = the two fork struts of the wheel.
exhaust_pipe_L and R = two feed pipes into the single back nozzle.
weak_core_1 = behind the front hatch. weak_core_2 = inside the nozzle. weak_core_3 = antenna ball.
armor_plate 1 collar, 2 lower band, 3 and 4 fins, 5 gear badge, 6 and 7 flame panels, 8 skirt.` },
{ title: 'Three biggest deviations from the reference', text: `1. Surface: the sheet has drawn highlights, dark ink lines and curved flame strokes. The model has flat colour areas and angular flames made of straight segments.
2. Size: 19.2 x 30 x 14.2 studs instead of the 24 x 30 x 24 guide value, because stretching would break the proportions of the sheet.
3. Additions the sheet does not show: a two door hatch with a chest core, two pipes into the nozzle, and the eye white is pale yellow (glow colour FFF0A0).` },
{ title: 'Fixed after looking at renders', text: `1. The view was black (a broken line in the glow pass).
2. Fins looked like thin sticks from the side: swept back.
3. Eye too small: about 11 percent bigger.
4. Hands too small.
5. Nozzle and its core too small.
6. Flames too thin.
7. Band rivets invisible: bigger.
8. Steam cloud covered the nozzle: smaller puffs further back.
9. Lost armour left a clean hull: dark openings and cogs added.
10. Eye highlight thinner than 0.15 studs.
11. Jumps and the death roll moved more than 3 studs in one frame: limited to 2.
12. Body pivot moved to the wheel axle so it leans like a unicycle.
Still open:
13. The hatch is hard to see while it is closed.
14. In stunned and death the lid ring over the eye reads like a second frame.
15. Fins are edge on when seen from straight above.` },
{ title: 'One sentence per state (judged from still frames, please watch it move)', text: `idle: balances on the wheel with small corrections, blinks, puffs steam.
walk: rolls with a forward lean and swinging arms, dips on each push.
alert: hops, nose cone pops up, eye widens.
attack: winds back with the hatch open, hops high and stomps down.
attack2: crouches, then the nozzle kicks it forward.
hit: rocks back, eye shuts, sparks and a number.
stun: circles on the spot with a loose head.
stunned: tips back onto the nozzle with the hatch open.
death: wheel pops loose, hull drops, puff, pieces and coins, then respawn.
respawn: pops back with a small overshoot.
victory: two hops and one turn with both arms up.
taunt: taps its hatch with alternating fists.
entrance: drops from the sky, squashes and roars under a name banner.
phase2: the hatch opens. phase3: collar and both fins break off. enrage: fast shaking and smoke.
damage1 to damage5: badge, collar, fin and flame panel, second side, then everything.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 72 parts are many for a game; rivets and pins should be welded to their parent.
3. It reads as cute and nimble, not heavy and massive as a titan should.
4. No projectile with a trail; both attacks are body attacks.
5. No frame time graph, no roster view, no boss scale toggle, colour variants only as four palettes.
6. Not tested on a phone, not imported into Roblox, not seen in the game.
Measured on a PC only: Death state, 180 frames, 0.8 ms average, 2.9 ms worst, 81 particles at peak.` },
{ title: 'Next ideas', text: `1. A spinning firework projectile thrown from the nozzle.
2. Curved flame strokes with a yellow tip.
3. Dents and crack stripes for damage 1 and 2.
4. Pupil that follows the player.
5. A round window in the hatch so the core can be seen when closed.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, dims, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: movements per state; part_test.js: the REQUIRED list.
4. python make.py, node export.js to a folder, every line PASS.
5. node build.js to make the page.` }
];
