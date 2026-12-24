window.MK_REVIEW = [
{ title: 'Three biggest deviations from the reference', text: `1. Weapon: the reference holds a rifle. As briefed (no realistic weapons) this is a fat toy pipe cannon. It is thicker and hides more of the chest and one leg from the front.
2. Eyes: the reference eyes are turquoise. The brief fixes warm yellow FFF0A0 for eyes, turquoise 7FE8FF is used for the energy parts.
3. Surface: the cloud is nine faceted balls, without the soft drawn outline and stitched seams. The robot has no rivets, scratches or layered shoulder plates (2489 of 2500 triangles are used).` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed (checked again in new renders):
1. Cloud looked like a smooth cake. Rebuilt from overlapping puffs, buried triangles removed.
2. Robot floated above the cloud. Cloud raised and seated.
3. 3364 triangles. Reduced to 2489.
4. Cannon covered the whole body from the front. Angled further sideways.
5. Mouth plate too small. Enlarged.
6. Puffs looked like faceted grapes. Softer normals.
7. Ram attack drove the cannon into the floor. Muzzle now stays up.
8. Stun looked like idle. Head roll and droop added.
9. A background tab switched the effects down. Throttled frames are ignored now.
10. Sounds were far too quiet (-21 dB). Master gain raised, level measured offline.
Still open:
11. Knee and elbow joints are hard to see at game distance.
12. The cannon points at the viewer in the front view, so the 32 px silhouette reads mostly as cloud plus lump.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: the cloud bobs, the robot breathes, looks around and blinks.
walk: the cloud leans forward and trails puffs while the legs dangle.
alert: a small hop, wide eyes and a drawn exclamation mark.
attack: one second with the barrel rising and the body leaning back under a ground ring, then a lobbed shot and a splash.
attack2: the cloud coils back and rams forward with the cannon swung across.
hit: white flash, jelly shove, sparks and a number.
stun: rolling head, circling pupils, drooping cannon.
death: it swells, pops into its pieces with coins, then shrinks away.
respawn: grows back with an overshoot.
victory: two hops with the cannon held high and confetti.
taunt: pulls its goggles over its eyes and nods.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Cloud is bumpier and harder edged than the drawing.
2. Cannon dominates the front view.
3. Forearms can drift a little from the hands while the cannon lifts, because the joints are rigid parts.
4. Death pieces move on fixed paths, they do not tumble or bounce by themselves.
5. Sound is synthesised and was not judged by ear.
6. The outline exists only in this preview, the game file has none.
7. Not tested on a real phone, and the Studio import of this file is not tested yet.` },
{ title: 'Next ideas', text: `1. A soft single surface cloud with painted seams.
2. Goggle glass that flashes in the alert state.
3. A charging dial on the back tank.
4. Rain drips under the cloud as separate parts.
5. A second cloud colour for a storm variant.` },
{ title: 'Recipe for the next character', text: `1. In SPEC (src_spec.js, also editable in the Spec tab) change id, name, type, size, budget and seed.
2. Change palette and glow hex values (allowed glow list only).
3. Change dims for a sibling, personality and sound for its character.
4. A new body plan needs new part calls in build() and new poses, plus the REQUIRED and MIRROR lists.
5. Run compose.py, export.js and build.js; download only when every Spec check line says PASS.` }
];
