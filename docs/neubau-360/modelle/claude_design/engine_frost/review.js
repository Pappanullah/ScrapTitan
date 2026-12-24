window.MK_REVIEW = [
{ title: 'Run', text: `The brief asks for two runs for a boss with more than 12 parts. Run A (body, export, self test) and run B (details, animation, effects) were both done in one session. Bonus items (roster view, 2.5x boss toggle) are not built.` },
{ title: 'Three biggest deviations from the reference', text: `1. Surface: the reference is a smooth, shaded drawing. The model is chunkier, with visible facets on head, belly and hands, and far fewer rivets and seam lines (4992 of 5000 triangles are used).
2. Ice hammer: the reference head is see-through ice with gears inside. Mine is solid pale blue with gears painted on as thin parts, because the game paints one colour per part.
3. Scarf: the reference is a soft knitted scarf with folds. Mine is a thick striped ring and a tail made of five stiff blocks.` },
{ title: 'Flaws found and what was fixed', text: `Fixed and checked in new renders:
1. Head read too small under the hat. Head group 16 percent bigger.
2. Scarf was a thin line. Made much thicker.
3. Whistle looked like a medal. Now a lying barrel with a mouthpiece and a thinner chain.
4. Hat snowflake looked like a gear. Now white and larger.
5. Hammer covered the face. Moved further out to the side.
6. Hammer slam ended in mid air. The head now lands on the floor, with the warning ring at that spot.
7. Feet sank into the floor in attack, death and breathing. Legs now counter the body lean and scale.
8. Raised windup was barely visible. Arm raised higher.
9. Brass soles looked like boards. Made thinner.
Still open:
10. Faceted shading on the big round shapes.
11. Scarf tail looks stiff and slightly detached from the chest.
12. Exhaust pipe is almost hidden from the front.
13. Eyes are pale yellow with dark rims, the reference eyes are pure white.
14. The hammer arm can cross the face in the whistle attack and in the three quarter view.` },
{ title: 'One sentence per state (judged from still frames, please watch it move)', text: `idle: slow breathing, head turns, whistle and scarf swing, blinks.
walk: heavy two beat gait with sway, dust and a small shake per step.
alert: short hop, wide eyes, drawn exclamation mark.
attack: long overhead windup with a ground ring, then a slam with ice splash.
attack2: chest puffs, whistle blows, three ice cubes fly and burst.
hit: white flash, jelly squash, shards and a number.
stun: wobbling head with stars.
stunned: sags, hammer drops to the floor, hat slips.
death: shakes, sits down with a bump, hat and cubes fly, coins, shrinks and respawns.
victory: two hops, raised arms, confetti.
taunt: taps his hard hat.
entrance: rises from a crouch and roars under a name banner.
phase2: ice cubes start to orbit him.
phase3: the hammer breaks into cubes, arms spread, chest core grows, snow falls.
enrage: fast shaking, spinning gears, dense steam.` },
{ title: 'Checks and measurements', text: `State fuzz: 1000 random switches, 20759 frames, largest step 0.29 rad and 0.26 studs.
Performance on the development PC only: death state 0.5 ms average per frame for update and draw calls, peak 85 particles. No phone was tested.
Silhouette: hammer, hard hat and wide shoulders stay readable at 64 px.
Audio: not listened to and peak level not measured.
The toon outline is a viewer effect and is not part of the GLB or the triangle count.
The mouth is dark instead of orange: a neon orange mouth would break the reference.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Facets on head and belly make him look less like a premium toy than the drawing.
2. Scarf is blocky.
3. Phase 3 changes are small apart from the missing hammer and the orbiting cubes.
4. Ice cubes, snow and coins are viewer effects: the game needs its own versions.
5. Sound was not checked by ear.
6. Not imported into Roblox Studio and not tested on a phone.` },
{ title: 'Next ideas', text: `1. More segments on head and belly if the game budget allows 6000.
2. A one piece curved scarf tail with its own swing joint.
3. Chest hatch that opens in phase 3.
4. Frost trail on the floor after the slam.
5. Pupils that follow the player.` },
{ title: 'Recipe for the next character', text: `1. In SPEC (model.js, also editable in the Spec tab) change id, name, type, size, budget and seed.
2. Change palette and glow hex values (allowed glow list only).
3. Change dims for a sibling; personality and sound for its character.
4. A new body plan needs new part calls in build(), new poses in pose() and a new REQUIRED list.
5. Run export.js and let every line turn PASS before downloading.` }
];
