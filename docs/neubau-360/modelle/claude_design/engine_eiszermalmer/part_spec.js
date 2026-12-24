/* EisZermalmer engine: spec, geometry kit, builder, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). Built by derive.py. */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan12_EisZermalmer', name: 'EisZermalmer', type: 'TITAN', seed: 12,
  // width and height as briefed; depth follows the reference side view (brief guide value 24)
  size: [24, 30, 14], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { snow: 'F4F8FF', snowShade: 'CBDDF3', ice: '8CCBEC', iceLight: 'BCE4F8', iceDeep: '5C9CCB', pink: 'D9498F', pinkDeep: 'B03572',
             gold: 'CB9A4B', goldDark: '98682E', scarf: 'D2A45C', scarfDark: 'B5863F', dark: '4A5568', silver: 'C9D6E4',
             carrot: 'FF8A24', carrotDark: 'E06A14', blue: '2596D9', pupil: '17224A', white: 'FFFFFF' },
  dims: { headY: 24.2, headRX: 5.15, headRY: 4.3, headRZ: 5.0, eyeX: 2.3, eyeY: 23.9, armX: 8.7, legX: 3.2, footX: 3.9 },
  personality: { speed: 1, bounce: .7, anticipation: 1.2, overshoot: .7 },
  sound: { hum: 49, clonk: 190, whine: 190 }
};

