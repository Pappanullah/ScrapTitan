window.MK_REVIEW = [
{ title: 'What was built', text: `128 named parts, 7928 of 8000 triangles, 24 x 30 x 24 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, state machine with cross fades, pooled particles, synthesised sound, spec check.
Triangles per part are listed in the Parts tab.` },
{ title: 'Three biggest deviations from the reference', text: `1. Legs: the reference legs are short, rounded and bent in several small segments. The model legs are straighter box segments with a copper spike, and from the exact side they look like a row of posts.
2. Surface: the reference has a smooth glossy shell with soft highlights and many gears and rivets. The model shell is faceted, with 6 gear decals and small rivets.
3. Face: the reference head is a flat rounded snout with eyes high on thin stalks. The model has a round muzzle with a front hatch (required by the brief) and eyes in gold cups, yellow (FFF0A0) instead of white.
Also new against the reference: two exhaust pipes and a third core behind the hatch (both required by the brief).` },
{ title: 'Flaws seen in renders: fixed and open', text: `Fixed and rendered again:
1. Claws were small balls without readable pincers.
2. The front hatch stuck out like a drawer.
3. Legs were vertical table legs.
4. Tail and lantern were too thin.
5. Exhaust pipes stood up like antennae.
6. The charging lantern turned into a white ball.
7. Lost armour was hard to see: the inner body is now dark.
8. Claws and feet sank up to 4.8 studs into the floor in attack, stunned, death and damage.
Still open:
9. In some states a foot or claw still dips up to 0.8 studs into the floor for a moment.
10. In death the tail hangs in front of the face.
11. The top core glows mostly from above; from the front it is small.
12. Inner machinery is only a dark dome, there are no inner gears (triangle budget).` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, tail sways, claws snap now and then.
walk: heavy gait, four legs carry while four swing.
alert: a short hop, claws up and jaws open, wide eyes.
attack: rears up with both claws high, then stomps them down with a ground ring.
attack2: the tail cocks back and stings over the head.
hit: short push back, flash, sparks and a number.
stun: wobbling head and eye stalks.
stunned: sinks onto spread legs.
death: shake, legs give way, parts burst, then respawns.
respawn: pops back with a small overshoot.
victory: two hops with snapping claws.
taunt: claw clacking.
entrance: rises out of the sand and roars under a name banner.
phase2: the front hatch opens and shows the third core.
phase3: three plates break off.
enrage: fast shaking, dense smoke.
damage1 to damage5: carapace plates fall off one group after another.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 128 parts are many for a game; the game should weld rivets and decals to their parent.
3. Legs are the weakest match to the reference.
4. No projectile with a trail; both attacks are body attacks.
5. No frame time graph, no roster view, no boss scale toggle, colour variants only as four palettes.
6. Not tested on a phone, not imported into Roblox, not seen in the game.` },
{ title: 'Next ideas', text: `1. A sand wave thrown by the stomp.
2. Rounder, three piece legs.
3. Inner gears that show when plates are lost.
4. Pupils that follow the player.
5. Dust trail behind the feet while walking.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, dims, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: movements per state; part_test.js: the REQUIRED list.
4. python patch_view.py, python make.py, node export.js to a folder, every line PASS.
5. node build.js to make the page.` }
];
