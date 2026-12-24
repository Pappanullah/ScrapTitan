/* WolkenKite engine, run A: spec, geometry kit, builder, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan17_WolkenKite', name: 'WolkenKite', type: 'TITAN', seed: 17,
  // width and height as briefed; depth follows the reference side view (brief guide value 24)
  size: [24, 30, 14], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { gold: 'D9A030', goldLight: 'F0C24E', brass: 'B97F25', copper: 'B4582E', rivet: 'FFE08A', dark: '4C3A33',
             cream: 'F4EBD3', creamShade: 'D9D2C4', iris: '2887C4', pupil: '1D2340', white: 'FFFFFF',
             red: 'E8452E', orange: 'FF9B21', yellow: 'F9BE22', green: '4FBE46', blue: '259FD9', pink: 'E2459B', purple: 'A947B4' },
  dims: { kiteY: 20.15, kiteTop: 29.7, kiteBottom: 9.0, kiteHalf: 9.3, basketY: 15.1, basketZ: -3.5, coreDy: -.15,
          headY: 21.0, headZ: -3.3, headR: 3.05, eyeX: 1.18, propX: 10.3, legX: 3.15 },
  personality: { speed: 1, bounce: .8, anticipation: 1.2, overshoot: .7 },
  sound: { hum: 55, clonk: 170, whine: 220 }
};

