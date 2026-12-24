window.MK_REVIEW = [
{ title: 'What was built (run A and run B)', text: `97 named parts, 7738 of 8000 triangles, 24 x 30 x 14 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, 5 damage states, state machine with cross fades, pooled particles, lava glob from the chimney, synthesised sound, spec check.
Triangles per part are listed in the Parts tab.` },
{ title: 'Three biggest deviations from the reference', text: `1. Lava seams: the reference has a fine branching net. The model has a few short, thick zigzags.
2. Torso: the reference is one tall round barrel with a soft cornered furnace frame. The model has a flatter chest and a frame built from straight bars.
3. Surface: the reference has drawn highlights, more rivets and shaped mitten hands. The model hands are knobbly rounded blocks.
Also: depth is 14 studs (side view), not the 24 of the brief. Weak cores sit on hatch, back and hat as on the model sheet. Two small exhaust pipes were added because the brief names them.` },
{ title: 'Flaws seen in renders: fixed and open', text: `Fixed and rendered again:
1. Over budget at first.
2. Pivots off their parts.
3. Eye highlights on the wrong side.
4. Small chest gear on the wrong side.
5. Flat chin.
6. Black furnace box from the side.
7. Hairline lava seams.
8. Hat gear invisible.
9. Side camera mirrored.
10. Nothing under removed plates.
11. Walk read like standing still.
12. Slam barely bent the body and one arm hid.
Still open:
13. Exhaust pipes look like two stray posts from the back.
14. Seams read as scratches from far away.
15. From the side the near hand hides the stepping leg.
16. Dropped plates shrink away on the ground instead of staying as debris.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, looks around, core pulses.
walk: heavy sway from foot to foot with a ground shake.
alert: short hop, hat pops up, wide eyes.
attack: both fists up, then a deep slam with a warning ring.
attack2: torso winds up, right fist sweeps, the chimney lobs lava.
hit: pushed back, hat jumps, numbers and sparks.
stun: wobbling head, half closed eyes.
stunned: sags and swings the doors open to show the core.
death: shakes, loses plates and hat, sits down, shrinks.
respawn: pops back with a small overshoot.
victory: two hops with raised fists and confetti.
taunt: drums on its furnace.
entrance: rises from a crouch and roars under a name banner.
phase2: the doors open.
phase3: shoulder and leg plates fly off.
enrage: fast shaking and dense smoke.
damage1 to damage5: plates fall group by group and the titan sags more.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 97 parts are many for a game; rivets and seams should be welded to their parent there.
3. It still reads more cute than massive.
4. Damage only removes plates and opens doors; there are no cracked variants.
5. No frame time graph, no roster view, no boss scale toggle, colour variants only as four palettes.
6. Not tried on a phone, not imported into Roblox, not seen in the game.` },
{ title: 'Next ideas', text: `1. A finer lava net with a travelling pulse.
2. A rounder one piece barrel torso.
3. Mitten hands with a clear thumb.
4. Plates that stay on the floor as debris.
5. Pupils that follow the player.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: states and damage table; part_test.js: the REQUIRED list.
4. patches.py: the effects tied to the new part names.
5. python make.py, node export.js to a folder until every line passes, then node build.js.` }
];
