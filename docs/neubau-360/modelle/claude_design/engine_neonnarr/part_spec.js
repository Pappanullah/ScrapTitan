/* NeonNarr engine: spec, geometry kit, builder, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan15_NeonNarr', name: 'NeonNarr', type: 'TITAN', seed: 15,
  // width and height as briefed; depth follows the reference side view (brief guide value 24)
  size: [24, 30, 12], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0', mouth: 'FF7A1A' },
  palette: { pink: 'D93F8C', pinkLight: 'EC62A8', purple: '8A44B8', gold: 'F2BC3A', goldDark: 'BD8426', copper: 'B4672F',
             cream: 'F6E6BE', dark: '4A3236', leather: '7C4A2C', teal: '35A6C4', iris: '2887C4', pupil: '1D2340', white: 'FFFFFF', rivet: 'FFE08A' },
  dims: { headY: 21.1, headR: 3.6, eyeX: 1.35, bellX: 6.6, bellY: 22.3, handX: 10.0, legX: 2.9 },
  personality: { speed: .9, bounce: .9, anticipation: 1.2, overshoot: .8 },
  sound: { hum: 52, clonk: 180, whine: 240 }
};

