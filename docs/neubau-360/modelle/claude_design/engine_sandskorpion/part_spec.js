/* SandSkorpion engine: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan16_SandSkorpion', name: 'SandSkorpion', type: 'TITAN', seed: 16,
  size: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { gold: 'D9A23C', goldLight: 'EDBE55', brass: 'B07E30', copper: 'A2603A', brown: '5A3A22',
             slate: '47566B', inner: '7C4F2C', rivet: 'FFE29A', pupil: '1D1A22', white: 'FFFFFF' },
  dims: { shellX: 7.1, shellY: 5.7, shellZ: 6.7, clawR: 2.55, orbR: 3.0, eyeR: 2.0, legX: 11.6 },
  personality: { speed: 1, bounce: .7, anticipation: 1.2, overshoot: .7 },
  sound: { hum: 46, clonk: 130, whine: 170 }
};

