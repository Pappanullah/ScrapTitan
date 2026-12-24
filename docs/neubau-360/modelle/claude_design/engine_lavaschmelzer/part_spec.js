/* LavaSchmelzer engine, body, animation and clips: spec, geometry kit, builder, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan13_LavaSchmelzer', name: 'LavaSchmelzer', type: 'TITAN', seed: 13,
  // width and height as briefed; depth follows the reference side view (brief guide value 24)
  size: [24, 30, 14], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0', lava: 'FF7A1A' },
  palette: { rust: 'A33D27', rustLight: 'AC422A', rustDark: '85301F', brass: 'D09A36', brassLight: 'E9BA55', brassDark: '9C6C28',
             stone: '5C5453', joint: '362E2F', iris: 'E8A21C', pupil: '3A1C10', white: 'FFFFFF' },
  personality: { speed: .7, bounce: .5, anticipation: 1.3, overshoot: .5 },
  sound: { hum: 44, clonk: 120, whine: 160 }
};
