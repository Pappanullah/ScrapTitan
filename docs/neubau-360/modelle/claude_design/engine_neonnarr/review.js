window.MK_REVIEW = [
{ title: 'What was built (run A and run B in one pass)', text: `103 named parts, 7777 of 8000 triangles, 24 x 30 x 12 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, state machine with cross fades, pooled particles, synthesised sound, spec check.
Triangles per part are listed in the Parts tab.` },
{ title: 'Three biggest deviations from the reference', text: `1. Depth and side view: 12 studs instead of the 24 in the brief, because the reference side view is narrow. The reference shows one horn and bell to the front and one to the back; the model keeps left and right horns as in the front view.
2. Surface: the reference is smooth and glossy with outlined panels and many rivets. The model is faceted, has flat colour areas and only a few rivets.
3. Head and hands: the reference head is larger with a bigger smooth mask. The juggling gears are flat toothed discs in front of the palms, not glowing orbs resting on them.` },
{ title: 'Flaws seen in renders: fixed and open', text: `Fixed and rendered again:
1. Head too small.
2. Chimney too long, then hidden between the horns.
3. Hands hidden behind the gears.
4. Plain pink ball at the back of the head.
5. Narrow shoes.
6. Back pipes looked like long taps.
7. Horns flat and thin.
8. Triangle budget 11380, now 7777.
9. State switch could move the torso 2.7 studs in one frame.
Still open:
10. Back pipes still read as taps from the side.
11. Belly is busy: hatch, chest gears and belt gear sit close together.
12. Springs are stacked discs, not coils.
13. Upper arms look thin next to the forearms.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing bob, gears turning and bobbing in turns, blinks.
walk: two heavy steps with a dip, lifted knees and swinging bells.
alert: small jump, wide eyes, arms up, exclamation mark.
attack: both gears high over the head, then a slam forward with a ground ring.
attack2: juggle toss, both gears fly toward the player, cross and return.
hit: short push back, closed eyes, sparks and a number.
stun: wobbling head, half closed eyes.
stunned: sinks into bent spring legs.
death: shake, collapse, burst of shards and coins, shrink, respawn.
respawn: pops back with an overshoot and a jingle.
victory: two hops and a full turn with confetti.
taunt: a bow that shakes the bells.
entrance: drops from above, lands deep, spreads the arms under a name banner.
phase2: belly hatch opens. phase3: forehead band, belly plate and one shoulder break off. enrage: fast shaking and dense smoke.
damage1 to damage5: forehead band, hip plate, pauldron and gauntlet, chest plates fall off group by group.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 103 parts are many for a game; rivets, slats and eye layers should be welded to their parent.
3. The jester reads as cheerful and springy, not massive and heavy as the brief asks.
4. No frame time graph, no roster view, no boss scale toggle, colour variants only as four palettes.
5. Long cyan strips may not turn into neon in the game, which disables neon on large parts.
6. Not tested on a phone, not imported into Roblox, not seen in the game.` },
{ title: 'Next ideas', text: `1. Smooth shading for the horns and pauldrons.
2. Round glowing orbs inside the juggling gears.
3. Real helix springs for arms and legs.
4. Pupils that follow the player.
5. A third bell on a back horn for the side view.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, dims, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: movements per state.
4. python make.py, node export.js to a folder, every line PASS.
5. node build.js to make the page.` }
];
