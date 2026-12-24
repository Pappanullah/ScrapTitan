window.MK_REVIEW = [
{ title: 'Run and three biggest deviations from the reference', text: `Run A (body) and run B (details, animation, effects) were done in one pass.
1. Surface detail: the reference has many cracks, rivets, panel lines and worn stone plates. The model has flat colour areas, a few zigzag cracks and fewer rivets (4994 of 5000 triangles are used).
2. Face: the reference face is rounder, bigger and calmer with a soft smile. Mine has large ring eyes, an orange mouth (the game rule fixes inner mouth to FF7A1A) and boxy cheek guards.
3. Hammer and hands: the reference hammer is a rough stone block held by a thick banded gauntlet and the left hand has curled fingers. Mine is a smoother chamfered block and three block fingers.
Size: height 14 as briefed, width 12, depth 5.8. The guide depth of 12 would stretch the boss about twice too deep.` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed and looked at again:
1. Head sunk and small. Head and helmet made about a sixth bigger.
2. Nose guard covered the face. Narrower and shorter.
3. Mouth was a white bar. Wider smile, thinner teeth.
4. Back of the head was bare skin. Back plate added.
5. Chimney too tall and thin. Shorter and wider.
6. Pauldrons smaller than in the reference. Scaled up.
7. Hammer band looked like a tray lid. Moved to the middle.
8. Hammer too small. Scaled up.
9. Colours too dull. Brighter brass, copper, leather and rock.
10. Furnace window hidden behind its door. Door frame widened.
11. Shoulder gears came back after phase 3. They now stay off.
Still open:
12. Cracks look like applied zigzags, not breaks in the stone.
13. Brow and cheek guards are plain boxes.
14. Upper arms and thighs are plain dark beams.` },
{ title: 'One sentence per state (judged from still frames, please watch it move)', text: `idle: slow breathing, floating pauldrons, blinks, chimney smoke.
walk: heavy alternating steps with sway and dust.
alert: a small hop and a drawn exclamation mark.
attack: 1.2 s hammer raise with a warning ring, then a slam with lava drops.
attack2: 1.3 s charge, then a lava ball leaves the chimney and splashes.
hit: white flash, knock back, shards, sparks and a number.
stun: wobbling head with half closed eyes.
stunned: sags down while the weak points swell.
death: swells, bursts apart, coins, shrinks, then respawns.
respawn: spins and grows back with an overshoot.
victory: two hops with raised arms and confetti.
taunt: bangs its fists on the chest core.
entrance: rises from a crouch and roars under a name banner.
phase2: furnace door swings open and lava drips fly.
phase3: hammer glows orange, shoulder gears fall off, confetti.
enrage: fast shaking, dense smoke, arms spread.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Overlapping parts have hidden faces inside; the brief asked for none.
2. Much less stone texture and crack detail than the reference.
3. 75 parts, far more than the 12 to 18 figure parts in the brief, because every colour area is its own part.
4. Crouching hides the legs inside each other instead of bending the knees.
5. Sound is synthesised and was not checked by ear or for peak level.
6. No roster view and no boss scale toggle (bonus items).
7. Outline, toon light and the phase 3 hammer glow are viewer only; the game has to recolour hammer_head itself.
8. Not tested on a phone, and not imported into Studio yet.` },
{ title: 'Next ideas', text: `1. Break the armour into stone plates with cracks in the gaps.
2. Curled fingers and a rounder face.
3. Knee bend with two bone legs.
4. A visible hammer shock wave of rock shards.
5. A lava rain as a third attack in phase 3.` },
{ title: 'Recipe for the next character', text: `1. Brief fields ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (patch.py).
2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. Brief BODY PARTS go to the part calls in build_part.js and the lists PAIRED and REQUIRED.
5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in pose().` }
];
