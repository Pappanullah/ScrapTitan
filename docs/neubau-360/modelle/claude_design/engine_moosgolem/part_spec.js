/* MoosGolem engine: spec, geometry kit, builder, animation, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan14_MoosGolem', name: 'MoosGolem', type: 'TITAN', seed: 14,
  // height as briefed; width and depth follow the reference views (brief value 24 x 30 x 24 is a guide)
  size: [22, 30, 18.4], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0', slime: '9CFF3C' },
  palette: { metal: '6E9E38', metalDark: '4F7A2C', moss: '93C43C', brass: 'C8912F', brassLight: 'E9BC55', brown: '8A5630', rust: 'A2702C',
             dark: '3B3A27', cap: '74B83A', spot: '9A55C2', rib: '45B5DC', iris: '46BE38', pupil: '15301B', white: 'FFFFFF',
             pink: 'E4579E', yellow: 'F6C333', frog: '62B83C', frogBelly: 'EFE7AE', leaf: '3F9A35' },
  dims: { capR: 9.2, capY: 23.9, headY: 21.0, eyeX: 2.1, coreY: 11.6, armX: 8.6, legX: 3.7 },
  personality: { speed: .9, bounce: .7, anticipation: 1.2, overshoot: .6 },
  sound: { hum: 48, clonk: 130, whine: 150 }
};

