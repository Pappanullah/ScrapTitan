window.MK_REVIEW = [
{ title: 'Run and three biggest deviations from the reference', text: `Run A (body) and run B (details, animation, effects) were done in one pass.
1. Surface detail: the reference has many rivets, small gears, panel lines, leather straps and a faceted white gem. The model has flat colour areas, far fewer rivets and a simple cyan hexagon gem (4918 of 5000 triangles are used).
2. Arms and hands: the reference gauntlets are rounder, with curled fingers and ribbed black joints. Mine are smoother lofts, three block fingers and a plain dark upper arm.
3. Face and chest lid: the reference lid stands more upright with thick gold corners and a visible lock, and the mouth is a dark open smile. Mine is flatter, and the mouth is orange with a row of teeth because the game rule fixes inner mouth to FF7A1A.
Size: height is 14 as briefed. Width 8.0 and depth 4.9 follow the reference. The guide value 12 x 14 x 12 would stretch the boss 1.5 times wide and 2.4 times deep. To get it anyway, set size in the Spec tab and press Apply.` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed and looked at again:
1. Fists too small. Gauntlets scaled up and moved outward.
2. Shoulder coins invisible in the same gold. Lighter coin colour, bigger and higher stacks.
3. Head coins hidden under the rim. Heap raised above it.
4. Mouth read as a beak. Wider grin, lower jaw, teeth added.
5. Everything one yellow. Deeper gold, darker brass and toon shadow.
6. Highlights washed out to white. Weaker rim light and gloss.
7. Eyes too small. Ring and iris enlarged.
8. Pipes looked like antennae. Thickened.
9. Chest gear hidden behind its core. Gear enlarged.
10. Slam fists stayed at waist height. Deeper crouch and lean.
11. Alert mark flew out of the picture. Slower rise.
Still open:
12. The chest lid underside is a plain dark panel in the front view.
13. Upper arms look thin from the side.
14. Coins are hexagons when seen close up.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, floating pauldrons, blinks, steam puffs.
walk: heavy alternating steps with sway, dust and a small shake.
alert: a small hop, wide eyes and a drawn exclamation mark.
attack: 1.2 s double fist raise with a warning ring, then a slam that throws coins.
attack2: 1.3 s charge, then a coin ball is fired from the treasure chest and splashes.
hit: white flash, knock back, shards, sparks and a number.
stun: wobbling head with half closed eyes.
stunned: sags down while the weak points swell.
death: swells, bursts apart into coins, shrinks, then respawns.
respawn: spins and grows back with an overshoot.
victory: two hops with raised arms and confetti.
taunt: bangs on the chest gem.
entrance: rises from a crouch and roars under a name banner.
phase2: chest lid opens further and coins keep jumping out.
phase3: shoulder treasure falls off, cores turn pink, confetti and stars.
enrage: fast shaking, dense steam, big arm spread.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Overlapping parts have hidden faces inside; the brief asked for none.
2. Far less surface detail than the reference, and the gem is not faceted.
3. 57 parts, far more than the 12 to 18 figure parts in the brief, because every colour area is its own part.
4. Crouching hides the legs inside each other instead of bending the knees.
5. Sound is synthesised and was not checked by ear or for peak level.
6. No roster view and no boss scale toggle.
7. Outline, toon light and pink phase 3 colour are viewer only and are not in the GLB.
8. Not tested on a phone, and the GLB is not imported into Studio yet.` },
{ title: 'Next ideas', text: `1. Facet the gem and add leather straps with rivets.
2. Curled fingers and ribbed arm joints.
3. Knee bend with two bone legs.
4. Coins with a raised rim at the same triangle count.
5. A coin rain as a third attack in phase 3.` },
{ title: 'Recipe for the next character', text: `1. Brief fields ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (model.js).
2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. Brief BODY PARTS go to the part calls in build() and the lists PAIRED and REQUIRED.
5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in pose().` }
];
