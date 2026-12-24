/* CloudSniper engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer).
   Composed by compose.py from the src_*.js files and the shared geometry kit of engine_titan. */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'CloudSniper', name: 'Wolken-Schuetze', type: 'ENEMY', seed: 7,
  size: [5.0, 6.8, 7.5], budget: 2500, glow: { energy: '7FE8FF', eye: 'FFF0A0' },
  palette: { blue: '5D9DC6', deepblue: '3F729B', brass: 'C99440', tan: 'AD7C3A', steel: '59636F', dark: '3A3440', cloud: 'DFEAF2', glass: 'A9DEEA', mint: '9CCBB0' },
  dims: { headR: 1.12, eyeX: 0.48, barrelR: 0.4, muzzleR: 0.66, cloudNu: 18, cloudNv: 11 },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 110, clonk: 260, whine: 320 }
};
