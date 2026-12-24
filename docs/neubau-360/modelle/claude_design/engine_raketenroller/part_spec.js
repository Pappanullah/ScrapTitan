/* RaketenRoller engine: spec, geometry kit, builder, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan11_RaketenRoller', name: 'RaketenRoller', type: 'TITAN', seed: 11,
  // width and depth follow the reference views; the brief's guide value was 24 x 30 x 24
  size: [19.2, 30, 14.2], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { white: 'F4F5F7', seam: 'BFC5CF', red: 'E2462F', redDark: 'B8301F', orange: 'FF9A2B', gold: 'E0A52E', goldLight: 'F6C95A', brass: 'B9822A', copper: 'B9693A',
             tyre: '2E323C', tread: '474D5A', iris: '2F6FB0', pupil: '17203A', shine: 'FFFFFF', cyan: '8ADCE8', teal: '49BFD0', dark: '3D3440' },
  dims: { axleY: 3.75, wheelR: 3.75, eyeY: 16.7, eyeR: 1.95, legX: 2.9, wingX: 9.6 },
  personality: { speed: 1, bounce: .8, anticipation: 1.2, overshoot: .7 },
  sound: { hum: 62, clonk: 180, whine: 210 }
};

