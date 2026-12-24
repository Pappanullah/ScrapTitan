window.MK_REVIEW = [
{ title: 'Run and three biggest deviations from the reference', text: `Run A (body) and run B (details, animation, effects) were done in one pass.
1. Surface detail: the reference has many panel lines, rivet rows, small gears and larger barnacles. The model has flat colour areas, few rivets and barnacles that are hard to see (the budget is used up: 5000 of 5000 triangles).
2. Head and mouth: the reference head is one smooth whale dome with a dark open mouth. Mine has a visible seam between head and lower jaw, and the mouth is orange because the game rule fixes the inner mouth to FF7A1A.
3. Tail: in the reference front view the fluke shows clearly beside the legs. Mine is mostly hidden behind the body from the front, and the propeller reads small from the side.
Size: height is 14 as briefed. Width 8 and depth 11 follow the reference. The guide value 12 x 14 x 12 would stretch the boss 1.5 times wide. To get it anyway, set size in the Spec tab and press Apply.` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed and looked at again:
1. Mouth looked like a grey collar. Lower jaw made cream and lowered.
2. Then the mouth looked like an orange neck band. Replaced by a smile shaped crescent with two lips.
3. Eyelids read as angry brows. Raised and thinned.
4. Pipes looked like antennae. Made thicker.
5. Upper arms looked like sticks. Made thicker.
6. Triangle count was 6548. Reduced to 5000.
Still open:
7. Eyelids still read a little like brows.
8. Seam between head and jaw is visible from the side.
9. Tail hidden in the front view.
10. Barnacles and side gears are barely visible.
11. Weak core 3 sits on the propeller hub, which the reference does not show.
12. At 32 px it reads as a robot, the whale head is weak.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, floating shoulders, blinks, steam puffs, slow propeller.
walk: heavy alternating steps with body sway and a swinging tail.
alert: a small hop, wide eyes and a drawn exclamation mark.
attack: 1.2 s double fist raise with a warning ring, then a slam.
attack2: 1.3 s deep breath, then a water ball is shot from the mouth and splashes.
hit: white flash, knock back, shards, sparks and a number.
stun: wobbling head with half closed eyes.
stunned: sags down while the weak points swell.
death: swells, bursts apart, shrinks, then respawns.
respawn: spins and grows back with an overshoot.
victory: two hops with raised arms and confetti.
taunt: drums on the chest core.
entrance: rises from a crouch and roars under a name banner.
phase2: mouth opens wider, water splashes at the feet.
phase3: head glows gold, cores turn pink, stars and confetti.
enrage: fast shaking, dense steam, arms spread.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Far less surface detail than the reference.
2. Overlapping parts have hidden faces inside; the brief asked for none.
3. 77 parts, far more than the 12 to 18 figure parts in the brief, because every colour area is its own part.
4. Crouching slides the legs into each other instead of bending the knees.
5. Sound is synthesised and was not checked by ear or for peak level.
6. No roster view and no boss scale toggle.
7. Toon light, outline, gold head and pink cores in phase 3 are viewer only and are not in the GLB.
8. Measured on a PC only, not on a phone, and the GLB is not imported into Studio yet.` },
{ title: 'Next ideas', text: `1. One smooth head shell with the jaw cut into it.
2. Bigger barnacles and a few panel lines instead of small rivets.
3. Curl the tail so the fluke shows from the front.
4. Knee bend with two bone legs.
5. A water spout from the pipes as a third attack in phase 3.` },
{ title: 'Recipe for the next character', text: `1. Brief fields ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (model.js).
2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. Brief BODY PARTS go to the part calls in build() and the lists PAIRED and REQUIRED.
5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in pose().` }
];
