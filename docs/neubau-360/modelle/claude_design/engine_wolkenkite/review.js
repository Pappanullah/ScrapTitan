window.MK_REVIEW = [
{ title: 'What was built (run A and run B)', text: `97 named parts, 7770 of 8000 triangles, 24 x 30 x 14 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, state machine with cross fades, pooled particles, synthesised sound, spec check.
Triangles per part are listed in the Parts tab.` },
{ title: 'Three biggest deviations from the reference', text: `1. Surface: the reference has drawn wicker weave, glossy highlights on the cloth, hundreds of rivets and curved colour stripes. The model has flat colour areas, 32 weave blocks and straight stripes.
2. Face: the reference face is one large smooth cream mask with soft eyes. The model face is smaller, partly under the gold head shell, and the eyes read like goggles.
3. Tail: the reference ribbons are long, wide S shapes spread sideways with clear flags. The model ribbons are shorter, narrower, overlapping and sweep backwards.
Also: eyes are yellow (FFF0A0) only as a thin ring around a blue iris; the back has its own pod with two exhaust pipes instead of one chimney; depth is 14 studs from the side view, not the 24 in the brief.` },
{ title: 'Flaws seen in renders: fixed and open', text: `Fixed and rendered again:
1. Square propeller paddles are now rounded blades.
2. The cream face sank into the head.
3. Heavy eye rings.
4. Faceted head and face.
5. Ribbons were thin lines.
6. Weave blocks stuck out past the basket.
7. Oversized edge plates on the kite frame.
8. Ribbons hung on a frame plate and would have fallen off with it.
9. A hit during a falling plate made the plate teleport.
Still open:
10. Orange ribbon looks brown where it turns away from the light.
11. Flags, bells and string overlap from the front.
12. From the exact side the kite is a plain gold bar.
13. In death and damage 5 the tail can dip into the floor.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow hover with turning propellers and waving ribbons.
walk: a swaying two step hover with rolling wheels.
alert: a small jump with wide eyes and an exclamation mark.
attack: rear back and rise, then slam down toward the player.
attack2: the whole kite whirls once like a saw.
hit: short push back with sparks and a number.
stun: a wobbling head and half closed eyes.
stunned: sinks and hangs with a drooping tail.
death: shake, plates fall, the kite drops, shrinks, then respawns.
respawn: pops back with a small overshoot.
victory: two hops and one turn with confetti.
taunt: rocks side to side and claps its arms.
entrance: drops from the sky and flares under a name banner.
phase2: the chest hatch opens.
phase3: two frame edges and the basket bottom break off.
enrage: fast shaking, fast propellers, dense smoke.
damage1 to damage5: crown, basket bottom, frame edges and belts fall off one group after another.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 97 parts are many for a game; the game should weld rivets and decals to their parent.
3. It reads as cute and light, not heavy and massive as the brief asks.
4. No projectile with a trail; both attacks are body attacks.
5. No frame time graph, no roster view, no boss scale toggle, colour variants only as four palettes.
6. Not tested on a phone, not imported into Roblox, not seen in the game.` },
{ title: 'Next ideas', text: `1. A wind gust projectile thrown by the propellers.
2. Longer two bend ribbons that drag behind while walking.
3. Curved colour stripes on the cloth.
4. Torn cloth panels in damage 4 and 5.
5. Pupils that follow the player.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, dims, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: movements per state; part_test.js: the REQUIRED list.
4. python make.py, node export.js to a folder, every line PASS.
5. node build.js to make the page.` }
];
