window.MK_REVIEW = [
{ title: 'Three biggest deviations from the reference', text: `1. Depth: the reference is a front view. To reach 24 studs of depth I invented a boiler backpack, reached the arms forward and stretched depth by 1.18. The side view is my design, not the reference.
2. Surface: the reference has rust, patchwork panels, many small gears, hoses and hundreds of rivets. The model has flat colour areas and far fewer details (7860 of 8000 triangles are used).
3. Mass of the lower body: the reference legs are very wide, layered and splayed. Mine are narrower, with simpler shins and three block fingers per hand.` },
{ title: 'Flaws found and what was fixed', text: `Fixed (checked again in new renders):
1. Eyelid block covered the eye. It now hinges at the top rim.
2. Head too small and buried behind the chest. Head 18 percent bigger, torso lowered.
3. Eye too small to read at thumbnail size. Ring and eye enlarged.
4. Shoulder gears only showed their edge from the front. Turned toward the viewer.
5. Chest was one yellow and orange mass. Plates made smaller so blue shows between them.
6. Upper arms were thin sticks, fists small. Both thickened.
7. Feet were flat blue slabs. Now gold feet with blue toes.
8. Chains looked like solid bars. Made thinner.
9. Stomp fists stayed high. Deeper crouch and lean.
10. Damage states were hard to tell apart. Added a worn out posture that grows with lost plates.
Still open:
11. The passengers are very small and easy to miss.
12. Damage is mostly missing plates and posture, without real cracks.
13. The pupil drifts but does not follow the camera.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: calm breathing with a slowly turning shoulder gear.
walk: a slow alternating gait with sway, dust and a small shake per step.
alert: a short hop with a wide eye and a drawn exclamation mark.
attack: both fists go up, an orange ring warns, then a deep slam.
attack2: a one arm sweep that looks clearly different from the stomp.
hit: white flash, short push back, sparks and a number.
stun: a wobbling head and half closed eye.
stunned: a sag onto both legs.
death: shake, plates fly, collapse, shrink, then respawn.
respawn: grows back with a small overshoot.
victory: two hops with raised arms and confetti.
taunt: a chest drum.
entrance: rises from a crouch and roars under a name banner.
phase2: the belly hatch opens.
phase3: three more plates drop.
enrage: fast shaking, spinning gears, dense smoke.
damage1 to damage5: plates disappear, sparks and smoke grow, damage5 collapses.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Removed armour shrinks away instead of falling to the ground.
2. No projectile with a trail: both attacks are melee.
3. The forward arms look odd from the exact side.
4. Sound is synthesised and was not checked by ear or for peak level.
5. No frame time graph, no roster view, no boss scale toggle.
6. Colour areas: more than five main colours, because the reference uses them.
7. Not tested on a real phone, and the game import is not tested yet.` },
{ title: 'Next ideas', text: `1. Let dropped plates tumble to the floor as physics pieces.
2. Painted rust patches as separate thin parts if the budget rises.
3. Passengers that wave and jump off at phase 3.
4. A thrown gear as third attack.
5. Pupil that follows the player.` },
{ title: 'Recipe for the next character', text: `1. In SPEC (model.js, also editable in the Spec tab) change id, name, type, size, budget and seed.
2. Change palette and glow hex values (only the allowed glow list).
3. Change dims and teeth for a sibling; personality and sound for its character.
4. A new body plan needs new part calls in build() and, for new part names, a new list in REQUIRED.
5. Run the export and let every Spec check line turn PASS before downloading.` }
];
