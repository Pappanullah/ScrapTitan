window.MK_REVIEW = [
{ title: 'Three biggest deviations from the reference', text: `1. Depth: the game box is 7 studs deep and 5 wide, so the balloon is a short airship from the side. The picture shows a rounder balloon.
2. Face and glow: the picture has no eyes and an orange flame. The brief asks for eyes and the cyan zone glow, so both are added.
3. Surface: the picture has soft paint, seams and many small rivets. The model has flat blocky panels, fewer rivets and thicker gears.` },
{ title: 'Flaws found and what was fixed', text: `Fixed and checked in new renders:
1. Balloon looked like a flat pot. Rounder profile, narrower body.
2. Eyes far too big. Radius reduced.
3. Mouth read as a beak. Now a filled grin with two teeth.
4. Side fins looked like flat planks. Now pointed cones.
5. Gears covered the back. Made smaller.
6. Flame was hidden. Balloon raised, flame taller.
7. Patchwork was noisy. Bigger panels.
8. Claws looked like closed nuts. Opened.
9. Bomb read as a rocket nose. Horizontal rivet band as in the front picture.
10. Lid floated away during the attack. Now it stays on its hinge.
Still open:
11. The chains are hard to see from the front.
12. From above the lid can look like a bowl.
13. Smoke puffs look like white balls.
14. No seams or rust on the panels.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow bob with a swinging bomb and a blink.
walk: leans forward while the bomb trails behind.
alert: a short jump with wide eyes and a drawn exclamation mark.
attack: swells for 1.2 seconds with an orange ring, lid open, then one pulse.
attack2: leans back and whips the bomb forward.
hit: white flash, knock back, eyes squeezed, number.
stun: wobbles with half closed eyes.
death: inflates, bursts, pieces and coins, shrinks, respawns.
respawn: grows back with a small overshoot.
victory: two hops, waving claws, confetti.
taunt: two puffs and clacking claws.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. The side view is much longer than the picture.
2. Sound is synthesised and was not checked by ear or for peak level.
3. Not tested on a phone, and the game import is not tested.
4. The outline is a viewer effect and is not part of the GLB.
5. No roster view and no boss scale toggle.
6. Two part names from the brief (top_shell_or_petals, base_or_stem) are flagged as generic by our acceptance script.` },
{ title: 'Next ideas', text: `1. Painted seam strips between the balloon panels.
2. A small dropped bomb as a projectile.
3. Lid petals that open one by one.
4. Flame flicker with two shapes.
5. Pupils that follow the player.` },
{ title: 'Recipe for the next character', text: `1. In SPEC change id, name, type, size, budget and seed.
2. Change palette and glow hex values (allowed glow list only).
3. Change dims and personality for a sibling.
4. A new body plan needs new part calls in build() and a new REQUIRED list.
5. Run the export until every Spec check line is PASS.` }
];
