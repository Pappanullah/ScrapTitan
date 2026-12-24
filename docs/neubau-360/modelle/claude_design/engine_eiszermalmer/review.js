window.MK_REVIEW = [
{ title: 'What was built (run A: body, run B: animation, effects, sound)', text: `89 named parts, 6320 of 8000 triangles, 24 x 30 x 14 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, state machine with cross fades, pooled particles, synthesised sound, spec check.
Triangles per part are listed in the Parts tab.` },
{ title: 'Three biggest deviations from the reference', text: `1. Surface: the reference is painted, glossy ice with cracks, frost and many rivets. The model has flat faceted colour areas and only a few rivets.
2. Mittens: the reference has shaped mittens with a clear thumb and a gear plate on top. The model mittens are round balls, the thumb is small and the gear sits diagonally.
3. Chest and scarf: the model has an octagonal hatch frame around the gear (asked for by the brief, not in the reference) and the scarf is two stiff rings instead of folded cloth.
Also: depth is 14 studs from the side view, not the 24 in the brief. The eyes carry the FFF0A0 glow only as a ring between blue rim and dark pupil.` },
{ title: 'Flaws seen in renders: fixed and open', text: `Fixed and rendered again:
1. Hatch frame read as a big white plate.
2. Ice was too pale.
3. Mouth hidden behind the scarf.
4. Scarf tail was a flat plank over the gear.
5. Thumbs were inside the mittens.
6. Eyes too small.
7. Eyelids showed as white brows.
8. Shoulder pads too small.
9. Damage smoke covered the face.
10. A hit during the entrance moved the whole model too far in one frame.
Still open:
11. From the side the scarf and belt look like stacked flat rings.
12. Head has little surface detail from the back.
13. In damage 5 the legs spread wide and the hips float.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, blinking, turning chest gears.
walk: heavy two step stomp with a drop on each landing.
alert: small hop, wide eyes, arms out, exclamation mark.
attack: both mittens go overhead, one foot stamps, both slam down.
attack2: torso winds back and sweeps one mitten across.
hit: short push back with ice shards and a number.
stun: head wobbles, eyes half shut.
stunned: slumps forward with bent legs.
death: shake, plates fall, the body collapses, bursts and shrinks, then respawns.
respawn: pops back with a small overshoot.
victory: two slow hops with mittens in the air.
taunt: claps the mittens.
entrance: falls from above, squashes, roars with arms spread.
phase2: chest hatch opens.
phase3: hatch open, belt and snow cap break off.
enrage: fast shaking and dense smoke.
damage1 to damage5: belt, back plate and snow cap, shoulder, hip plate and cuff, then everything falls off.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 89 parts are many for a game; the game should weld rivets, bolts and trims to their parent.
3. Surfaces look plainer than the reference.
4. No projectile with a trail; both attacks are body attacks.
5. No frame time graph, roster view or boss scale toggle; colour variants are four palettes.
6. Not tested on a phone, not imported into Roblox, not seen in the game.` },
{ title: 'Next ideas', text: `1. Shaped box mittens with a bigger thumb.
2. Painted frost edges as vertex colour on the ice plates.
3. A snowball projectile from the mittens.
4. A folded scarf that drags behind while walking.
5. Pupils that follow the player.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, dims, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: movements per state; part_test.js in engine_wolkenkite: the REQUIRED list.
4. python derive.py, node export.js out, every line PASS.
5. node build.js to make the page.` }
];
