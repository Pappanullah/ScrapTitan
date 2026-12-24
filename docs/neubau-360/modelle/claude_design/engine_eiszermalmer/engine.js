window.MK_REVIEW = [
{ title: 'What was built (run A: body, run B: animation, effects, sound)', text: `89 named parts, 6320 of 8000 triangles, 24 x 30 x 14 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, state machine with cross fades, pooled particles, synthesised sound, spec check.
Triangles per part are listed in the Parts tab.` },
{ title: 'Three biggest deviations from the reference', text: `1. Surface: the reference is painted, glossy ice with cracks, frost and many rivets. The model has flat faceted colour areas and only a few rivets.
2. Mittens: the reference has shaped mittens with a clear thumb and a gear plate on top. The model mittens are round balls, the thumb is small and the gear sits diagonally.
3. Chest and scarf: the model has an octagonal hatch frame around the gear (asked for by the brief, not in the reference) and the scarf is two stiff rings instead of folded cloth.
Also: depth is 14 studs from the side view, not the 24 in the brief. The eyes carry the FFF0A0 glow only as a ring between blue rim and dark pupil.` },
{ title: 'Flaws seen in renders: fixed and open', text: `Fixed and rendered again:
1. Hatch frame read as a big white plate.
2. Ice was too pale.
3. Mouth hidden behind the scarf.
4. Scarf tail was a flat plank over the gear.
5. Thumbs were inside the mittens.
6. Eyes too small.
7. Eyelids showed as white brows.
8. Shoulder pads too small.
9. Damage smoke covered the face.
10. A hit during the entrance moved the whole model too far in one frame.
Still open:
11. From the side the scarf and belt look like stacked flat rings.
12. Head has little surface detail from the back.
13. In damage 5 the legs spread wide and the hips float.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, blinking, turning chest gears.
walk: heavy two step stomp with a drop on each landing.
alert: small hop, wide eyes, arms out, exclamation mark.
attack: both mittens go overhead, one foot stamps, both slam down.
attack2: torso winds back and sweeps one mitten across.
hit: short push back with ice shards and a number.
stun: head wobbles, eyes half shut.
stunned: slumps forward with bent legs.
death: shake, plates fall, the body collapses, bursts and shrinks, then respawns.
respawn: pops back with a small overshoot.
victory: two slow hops with mittens in the air.
taunt: claps the mittens.
entrance: falls from above, squashes, roars with arms spread.
phase2: chest hatch opens.
phase3: hatch open, belt and snow cap break off.
enrage: fast shaking and dense smoke.
damage1 to damage5: belt, back plate and snow cap, shoulder, hip plate and cuff, then everything falls off.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 89 parts are many for a game; the game should weld rivets, bolts and trims to their parent.
3. Surfaces look plainer than the reference.
4. No projectile with a trail; both attacks are body attacks.
5. No frame time graph, roster view or boss scale toggle; colour variants are four palettes.
6. Not tested on a phone, not imported into Roblox, not seen in the game.` },
{ title: 'Next ideas', text: `1. Shaped box mittens with a bigger thumb.
2. Painted frost edges as vertex colour on the ice plates.
3. A snowball projectile from the mittens.
4. A folded scarf that drags behind while walking.
5. Pupils that follow the player.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, dims, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: movements per state; part_test.js in engine_wolkenkite: the REQUIRED list.
4. python derive.py, node export.js out, every line PASS.
5. node build.js to make the page.` }
];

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

/* ---------- small maths ---------- */
const add = (a, b) => [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const mul = (a, s) => [a[0] * s, a[1] * s, a[2] * s];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const len = a => Math.hypot(a[0], a[1], a[2]);
const norm = a => { const l = len(a) || 1; return [a[0] / l, a[1] / l, a[2] / l]; };
function rng(seed) { let s = seed >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }
function rot(p, r) { // order: z, then x, then y (matches quaternion qy*qx*qz used in export)
  let [x, y, z] = p, c, s, t;
  c = Math.cos(r[2]); s = Math.sin(r[2]); t = x * c - y * s; y = x * s + y * c; x = t;
  c = Math.cos(r[0]); s = Math.sin(r[0]); t = y * c - z * s; z = y * s + z * c; y = t;
  c = Math.cos(r[1]); s = Math.sin(r[1]); t = x * c + z * s; z = -x * s + z * c; x = t;
  return [x, y, z];
}
const place = (tris, p, r) => tris.map(t => t.map(v => add(r ? rot(v, r) : v, p)));

/* ---------- geometry kit: every primitive is a list of outward facing triangles ---------- */
// Convex shapes can be oriented automatically, which removes a whole class of winding bugs.
function orient(tris, c) {
  return tris.map(t => { const n = cross(sub(t[1], t[0]), sub(t[2], t[0]));
    const m = mul(add(add(t[0], t[1]), t[2]), 1 / 3); return dot(n, sub(m, c)) < 0 ? [t[0], t[2], t[1]] : t; });
}
const quad = (a, b, c, d) => [[a, b, c], [a, c, d]];
function bev(w, h, d, b, taperTop) { // chamfered box, 44 triangles
  const H = [w / 2, h / 2, d / 2]; b = Math.min(b, H[0] * .45, H[1] * .45, H[2] * .45);
  const P = (s, ax) => [0, 1, 2].map(i => s[i] * (i === ax ? H[i] : H[i] - b));
  let T = [];
  for (let ax = 0; ax < 3; ax++) for (const g of [-1, 1]) {
    const u = (ax + 1) % 3, v = (ax + 2) % 3, c = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(k => { const s = [0, 0, 0]; s[ax] = g; s[u] = k[0]; s[v] = k[1]; return P(s, ax); });
    T.push(...quad(...c));
  }
  for (let ax = 0; ax < 3; ax++) { const u = (ax + 1) % 3, v = (ax + 2) % 3;
    for (const a of [-1, 1]) for (const c of [-1, 1]) { const s0 = [0, 0, 0], s1 = [0, 0, 0]; s0[u] = s1[u] = a; s0[v] = s1[v] = c; s0[ax] = -1; s1[ax] = 1;
      T.push(...quad(P(s0, u), P(s1, u), P(s1, v), P(s0, v))); } }
  for (const x of [-1, 1]) for (const y of [-1, 1]) for (const z of [-1, 1]) { const s = [x, y, z]; T.push([P(s, 0), P(s, 1), P(s, 2)]); }
  T = orient(T, [0, 0, 0]);
  if (taperTop) T = T.map(t => t.map(p => { const k = 1 + (taperTop - 1) * (p[1] / h + .5); return [p[0] * k, p[1], p[2] * k]; }));
  return T;
}
function box(w, h, d) { const x = w / 2, y = h / 2, z = d / 2, T = [];
  const V = (a, b, c) => [a * x, b * y, c * z];
  T.push(...quad(V(-1,-1,1), V(1,-1,1), V(1,1,1), V(-1,1,1)), ...quad(V(-1,-1,-1), V(1,-1,-1), V(1,1,-1), V(-1,1,-1)),
    ...quad(V(1,-1,-1), V(1,-1,1), V(1,1,1), V(1,1,-1)), ...quad(V(-1,-1,-1), V(-1,-1,1), V(-1,1,1), V(-1,1,-1)),
    ...quad(V(-1,1,-1), V(1,1,-1), V(1,1,1), V(-1,1,1)), ...quad(V(-1,-1,-1), V(1,-1,-1), V(1,-1,1), V(-1,-1,1)));
  return orient(T, [0, 0, 0]);
}
function cyl(r0, r1, h, n) { // axis Y
  if (n > 10) n = Math.max(10, Math.round(n * .85));
  const T = [], ring = (r, y) => Array.from({ length: n }, (_, i) => { const a = i / n * Math.PI * 2; return [Math.cos(a) * r, y, Math.sin(a) * r]; });
  const A = ring(r0, -h / 2), B = ring(Math.max(r1, .001), h / 2);
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; if (r1 > .01) T.push(...quad(A[i], A[j], B[j], B[i])); else T.push([A[i], A[j], [0, h / 2, 0]]); }
  for (let i = 1; i < n - 1; i++) { T.push([A[0], A[i], A[i + 1]]); if (r1 > .01) T.push([B[0], B[i], B[i + 1]]); }
  return orient(T, [0, 0, 0]);
}
function gear(ro, ri, d, teeth) { // axis Z, star shaped outline so a centre fan is valid
  const pts = [], T = [];
  for (let i = 0; i < teeth; i++) for (const [o, r] of [[.04, ri], [.22, ro], [.55, ro], [.73, ri]]) { const a = (i + o) / teeth * Math.PI * 2; pts.push([Math.cos(a) * r, Math.sin(a) * r]); }
  const F = pts.map(p => [p[0], p[1], d / 2]), B = pts.map(p => [p[0], p[1], -d / 2]);
  for (let i = 0; i < pts.length; i++) { const j = (i + 1) % pts.length;
    T.push([[0, 0, d / 2], F[i], F[j]], [[0, 0, -d / 2], B[j], B[i]], [B[i], B[j], F[j]], [B[i], F[j], F[i]]); }
  return T;
}
function washer(r0, r1, d, n) { // axis Z
  const T = [], R = (r, z) => Array.from({ length: n }, (_, i) => { const a = i / n * Math.PI * 2; return [Math.cos(a) * r, Math.sin(a) * r, z]; });
  const oF = R(r1, d / 2), oB = R(r1, -d / 2), iF = R(r0, d / 2), iB = R(r0, -d / 2);
  for (let i = 0; i < n; i++) { const j = (i + 1) % n;
    T.push(...quad(iF[i], oF[i], oF[j], iF[j]), ...quad(iB[j], oB[j], oB[i], iB[i]), ...quad(oB[i], oB[j], oF[j], oF[i]), ...quad(iF[i], iF[j], iB[j], iB[i])); }
  return T;
}
function tube(path, r, n) {
  const T = [], rings = path.map((p, i) => { const d = norm(sub(path[Math.min(i + 1, path.length - 1)], path[Math.max(i - 1, 0)]));
    const u = norm(cross(d, Math.abs(d[2]) < .9 ? [0, 0, 1] : [1, 0, 0])), v = cross(d, u);
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * r), mul(v, Math.sin(a) * r))); }); });
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [path.length - 1, path.length - 2]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q]));
  return T;
}
function beam(a, b, w, d, bv, taper) { // chamfered box stretched from point a to point b
  const v = sub(b, a), L = len(v), y = norm(v), x = norm(cross(y, [0, 0, 1])), z = cross(x, y), m = mul(add(a, b), .5);
  return bev(w, L, d, bv, taper).map(t => t.map(p => add(m, add(add(mul(x, p[0]), mul(y, p[1])), mul(z, p[2])))));
}
const rivet = (p, n, r) => { // 4 triangles, sunk slightly into the surface
  const u = norm(cross(n, Math.abs(n[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), v = cross(n, u), base = sub(p, mul(n, .06)), tip = add(p, mul(n, .22));
  const q = [add(base, mul(u, r)), add(base, mul(v, r)), sub(base, mul(u, r)), sub(base, mul(v, r))];
  return orient([0, 1, 2, 3].map(i => [q[i], q[(i + 1) % 4], tip]), base);
};


function washerY(r0, r1, h, n, zs) { return washer(r0, r1, h, n).map(t => t.map(v => [v[0], v[2], v[1] * (zs || 1)])).map(t => [t[0], t[2], t[1]]); }
/* ---------- builder ----------
   Reference mapping: front view of ref_01, 29.5 px of the 2x crop = 1 stud. Screen right is -X, side L is -X. */
function sphereish(rx, ry, rz, seg, rings, y0, y1) { // squashed sphere or a band of it (y0..y1 in -1..1)
  const T = [], a0 = Math.asin(y0 === undefined ? -1 : y0), a1 = Math.asin(y1 === undefined ? 1 : y1);
  const V = (i, j) => { const la = a0 + (a1 - a0) * j / rings, lo = i / seg * Math.PI * 2; return [Math.cos(la) * Math.cos(lo) * rx, Math.sin(la) * ry, Math.cos(la) * Math.sin(lo) * rz]; };
  for (let j = 0; j < rings; j++) for (let i = 0; i < seg; i++) {
    const a = V(i, j), b = V(i + 1, j), c = V(i + 1, j + 1), d = V(i, j + 1);
    if (len(sub(a, b)) > 1e-3) T.push([a, b, c]); if (len(sub(c, d)) > 1e-3) T.push([a, c, d]);
  }
  for (const [j, s] of [[0, -1], [rings, 1]]) { const y = V(0, j)[1]; if (len(sub(V(0, j), V(1, j))) < 1e-3) continue;
    for (let i = 0; i < seg; i++) T.push(...orient([[[0, y, 0], V(i, j), V(i + 1, j)]], [0, y - s, 0])); }
  return orient(T, [0, (Math.sin(a0) + Math.sin(a1)) * ry / 2, 0]);
}
function lathe(profile, seg, zs) { // profile: [radius, y] from bottom to top, closed with caps
  const T = [], V = (i, k) => { const a = i / seg * Math.PI * 2; return [Math.cos(a) * profile[k][0], profile[k][1], Math.sin(a) * profile[k][0] * (zs || 1)]; };
  const top = profile.length - 1;
  for (let k = 0; k < top; k++) { const c = [0, (profile[k][1] + profile[k + 1][1]) / 2, 0];
    for (let i = 0; i < seg; i++) T.push(...orient(quad(V(i, k), V(i + 1, k), V(i + 1, k + 1), V(i, k + 1)), c)); }
  for (const [k, s] of [[0, 1], [top, -1]]) for (let i = 0; i < seg; i++)
    T.push(...orient([[[0, profile[k][1], 0], V(i, k), V(i + 1, k)]], [0, profile[k][1] + s, 0]));
  return T;
}
function prism(pts, z0, z1) { // convex polygon in XY, extruded along Z
  const T = [], n = pts.length, F = pts.map(p => [p[0], p[1], z0]), B = pts.map(p => [p[0], p[1], z1]);
  for (let i = 1; i < n - 1; i++) T.push([F[0], F[i], F[i + 1]], [B[0], B[i], B[i + 1]]);
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...quad(F[i], F[j], B[j], B[i])); }
  const c = pts.reduce((s, p) => [s[0] + p[0] / n, s[1] + p[1] / n], [0, 0]);
  return orient(T, [c[0], c[1], (z0 + z1) / 2]);
}
// snow lumps depend only on the position, so shared vertices stay shared and the surface stays closed
const lumpy = (tris, amp) => tris.map(t => t.map(v => { const k = 1 + amp * Math.sin(1.9 * v[0] + 1.3 * v[1]) * Math.sin(2.1 * v[2] + .9 * v[1] + 1); return [v[0] * k, v[1] * k, v[2] * k]; }));

function build(spec) {
  const C = spec.palette, G0 = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, D = spec.dims;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // face towards -Z
  const discX = (r, h, n) => cyl(r, r, h, n).map(t => t.map(v => rot(v, [0, 0, X])));
  const jit = () => (rand() - .5) * .08;

  /* ---- hips (the walking base) and torso ---- */
  P('hips', null, C.iceLight, [0, 9.4, 0]).add(lathe([[2.2, -2.1], [3.9, -1.2], [4.6, .5], [4.3, 1.3]], 10, .78), [0, 9.3, 0]);
  const body = P('body', 'hips', C.ice, [0, 11.2, 0]);
  body.add(lathe([[3.6, 11.6], [5.05, 12.7], [5.65, 15.5], [5.15, 18], [3.2, 19.6]], 10, .84));
  P('waist', 'body', C.dark, [0, 11.2, 0]).add(cyl(3.3, 3.3, 1.5, 10), [0, 11.2, 0]);
  P('neck', 'body', C.dark, [0, 19.8, 0]).add(cyl(2.6, 2.6, 1.2, 10), [0, 19.9, 0]);

  /* ---- chest: cavity, two hatch doors, gear and core ---- */
  const cy = 15.3;
  P('hatch_cavity', 'body', C.dark, [0, cy, -4.4]).add(disc(3.25, 3.25, .3, 12), [0, cy, -4.52]);
  P('hatch_gears', 'body', C.goldDark, [0, cy, -4.7]).add(gear(1.0, .72, .24, 8), [-1.7, cy - 1.75, -4.72]).add(gear(.85, .6, .24, 8), [1.85, cy + 1.6, -4.72]).add(gear(.7, .5, .24, 8), [1.9, cy - 1.7, -4.72]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const door = P('hatch_door_' + n, 'body', C.ice, [s * 3.35, cy, -4.9]);
    const pt = (r, a) => [Math.cos(a) * r, cy + Math.sin(a) * r], a0 = s < 0 ? X : -X;
    for (let i = 0; i < 4; i++) { const a = a0 + i * Math.PI / 4, b = a + Math.PI / 4;
      door.add(prism([pt(2.05, a), pt(3.0, a), pt(3.0, b), pt(2.05, b)], -5.1, -4.8)); }
    P('hatch_bolt_' + n, 'hatch_door_' + n, C.gold, [s * 2.5, cy, -5.1]).add(rivet([s * 1.75, cy + 1.75, -5.1], [0, 0, -1], .26)).add(rivet([s * 1.75, cy - 1.75, -5.1], [0, 0, -1], .26)).add(rivet([s * 2.5, cy, -5.1], [0, 0, -1], .26));
  }
  P('gear_chest', 'body', C.gold, [0, cy, -5.2]).add(gear(2.0, 1.6, .7, 9), [0, cy, -5.2]);
  P('core_ring_chest', 'gear_chest', C.goldDark, [0, cy, -5.6]).add(washer(1.05, 1.4, .3, 14), [0, cy, -5.62]);
  P('weak_core_1', 'gear_chest', G0.core, [0, cy, -5.6], true).add(disc(1.1, .8, .7, 14), [0, cy, -5.75]);

  /* ---- chest trim, back core ---- */
  const belt = P('armor_plate_3', 'body', C.pink, [0, 12.6, 0]);
  belt.add(lathe([[5.1, -.42], [5.42, .42]], 10, .86), [0, 12.55, 0]);
  const br = P('belt_buckles', 'armor_plate_3', C.pinkDeep, [0, 12.6, -4.5]);
  for (const s of [-1, 1]) br.add(bev(1.15, 2.0, .45, .15), [s * 2.75, 13.1, -4.52], [0, -s * .12, 0]);
  const brr = P('belt_rivets', 'belt_buckles', C.gold, [0, 13.4, -4.8]);
  for (const s of [-1, 1]) brr.add(rivet([s * 2.75, 13.55, -4.76], [0, 0, -1], .3));
  P('chest_strap', 'body', C.pink, [3.7, 17.6, -4.1]).add(bev(1.0, 2.1, .5, .15), [3.6, 17.4, -4.1], [-.18, -.4, 0]);
  P('gear_back', 'body', C.gold, [0, 16, 4.7]).add(gear(1.75, 1.38, .6, 9), [0, 16, 4.85]);
  P('weak_core_2', 'gear_back', G0.core, [0, 16, 5.2], true).add(disc(.8, 1.0, .65, 14), [0, 16, 5.35]);
  P('armor_plate_8', 'body', C.iceDeep, [0, 13, 4.6]).add(bev(6.2, 2.6, 1.1, .4, .85), [0, 12.9, 4.55]);
  const hr = P('hip_rivets', 'hips', C.silver, [0, 10.2, -3.6]);
  for (const x of [-2.6, -.9, .9, 2.6]) hr.add(rivet([x + jit(), 10.05, -Math.sqrt(1 - x * x / 20) * 3.55], [x / 8, 0, -1], .24));
  P('armor_plate_4', 'hips', C.ice, [0, 9.6, -3.4]).add(prism([[-2.9, 10.1], [2.9, 10.1], [1.6, 7.6], [-1.6, 7.6]], -3.95, -3.2));

  /* ---- scarf ---- */
  const loop = (y, r, zr, phase, amp) => Array.from({ length: 15 }, (_, i) => { const a = i / 14 * Math.PI * 2; return [Math.cos(a) * r, y + Math.sin(a * 2 + phase) * amp, Math.sin(a) * zr]; });
  P('scarf', 'body', C.scarf, [0, 19.9, 0]).add(tube(loop(19.05, 4.45, 4.35, 0, .3), 1.05, 7)).add(tube(loop(20.0, 3.95, 3.8, 2, .22), .72, 6));
  const tail = P('scarf_tail', 'scarf', C.scarfDark, [-2.9, 19.1, -4.7]);
  tail.add(beam([-2.7, 19.3, -5.0], [-3.55, 17.2, -5.55], 1.75, .65, .2)).add(beam([-3.55, 17.35, -5.55], [-3.75, 14.9, -5.45], 1.9, .55, .18));
  const fr = P('scarf_fringe', 'scarf_tail', C.scarf, [-3.75, 14.9, -5.45]);
  for (let i = 0; i < 4; i++) fr.add(box(.34, 1.0, .34), [-4.47 + i * .48, 14.45 + jit(), -5.45]);
  P('scarf_snow', 'scarf', C.snow, [0, 20.6, -3.9]).add(lumpy(sphereish(1.5, .5, .8, 8, 4), .12), [1.6, 20.75, -4.35]);

  /* ---- snow head ---- */
  const HY = D.headY, RX = D.headRX, RY = D.headRY, RZ = D.headRZ;
  const surf = (x, y) => -RZ * Math.sqrt(Math.max(.05, 1 - (x / RX) * (x / RX) - ((y - HY) / RY) * ((y - HY) / RY)));
  const head = P('head', 'body', C.snow, [0, 20.4, 0]); head.add(lumpy(sphereish(RX, RY, RZ, 22, 13), .035), [0, HY, 0]);
  const cap = P('armor_plate_7', 'head', C.snowShade, [0, HY + 3, .6]); cap.add(lumpy(sphereish(RX * 1.04, RY * 1.05, RZ * 1.04, 16, 3, .66, .97), .05), [0, HY, .25]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', a = -s * .43, ex = s * D.eyeX, ey = D.eyeY;
    const out = [-Math.sin(a), 0, -Math.cos(a)], base = [ex, ey, surf(ex, ey) - .05];
    const at = k => add(base, mul(out, k));
    P('eye_ring_' + n, 'head', C.blue, at(0)).add(disc(1.36, 1.2, .5, 16), at(0), [0, a, 0]);
    P('eye_' + n, 'head', G0.eye, at(.3), true).add(disc(.95, .88, .24, 14), at(.3), [0, a, 0]);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, at(.46)).add(disc(.74, .63, .24, 12), at(.46), [0, a, 0]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, at(.62)).add(disc(.26, .2, .18, 8), add(at(.62), [-.25, .3, 0]), [0, a, 0]);
    P('eyelid_' + n, 'head', C.snow, [ex, ey + 1.55, base[2]]).add(bev(2.3, .7, .9, .2), add(at(-.85), [0, 1.6, 0]), [0, a, 0]);
  }
  P('nose', 'head', C.carrot, [0, 22.55, -4.6]).add(disc(.98, .1, 3.7, 12), [0, 22.55, -6.3]);
  P('nose_ring', 'nose', C.carrotDark, [0, 22.55, -5.6]).add(washer(.55, .76, .18, 10), [0, 22.55, -5.75]);
  P('mouth', 'head', C.pupil, [0, 21.25, -4.1]).add(tube([[-1.15, 21.55, surf(-1.15, 21.55) - .1], [-.55, 21.22, surf(-.55, 21.22) - .16], [0, 21.12, surf(0, 21.12) - .18], [.55, 21.22, surf(.55, 21.22) - .16], [1.15, 21.55, surf(1.15, 21.55) - .1]], .15, 5));

  /* ---- head chimneys: open pipe on +X, screw knob on -X, mirrored mounts ---- */
  const px = 2.95;
  const pr = P('exhaust_pipe_R', 'head', C.gold, [px, 27.4, 0]);
  pr.add(cyl(.62, .62, 2.3, 10), [px, 28.3, 0]).add(cyl(.95, .95, .85, 12), [px, 29.6, 0]).add(cyl(.85, .85, .35, 10), [px, 27.6, 0]);
  P('pipe_hole', 'exhaust_pipe_R', C.dark, [px, 29.95, 0]).add(cyl(.6, .6, .2, 10), [px, 29.98, 0]);
  const pl = P('exhaust_pipe_L', 'head', C.gold, [-px, 27.4, 0]);
  pl.add(cyl(.34, .34, 2.3, 8), [-px, 28.3, 0]).add(disc(.95, .95, .55, 12), [-px, 29.05, 0]).add(cyl(.85, .85, .35, 10), [-px, 27.6, 0]);
  P('knob_cross', 'exhaust_pipe_L', C.goldDark, [-px, 29.05, -.3]).add(box(1.15, .26, .2), [-px, 29.05, -.34]).add(box(.26, 1.15, .2), [-px, 29.05, -.34]);

  /* ---- arms, shoulder pads, mittens ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ax = D.armX;
    const arm = P('arm_' + n, 'body', C.iceLight, [s * 6.0, 17.9, 0]);
    arm.add(beam([s * 6.4, 17.6, 0], [s * 7.9, 14.3, 0], 2.5, 2.7, .5)).add(beam([s * 8.15, 13.9, 0], [s * ax, 11.3, 0], 3.3, 3.5, .7));
    P('joint_shoulder_' + n, 'arm_' + n, C.dark, [s * 5.9, 17.9, 0]).add(discX(1.45, 1.7, 10), [s * 5.7, 17.7, 0]);
    P('elbow_' + n, 'arm_' + n, C.gold, [s * 8.0, 14.1, 0]).add(discX(1.05, 3.3, 10), [s * 8.05, 14.1, 0]);
    const pad = P('armor_plate_' + (s < 0 ? 1 : 2), 'arm_' + n, C.ice, [s * 6.9, 18, 0]);
    pad.add(bev(4.4, 3.7, 5.6, 1.2, .68), [s * 7.0, 18.35, 0], [0, 0, -s * .16]);
    P('shoulder_trim_' + n, pad.name, C.pink, [s * 7.2, 17, 0]).add(bev(4.55, .9, 5.8, .3), [s * 7.3, 16.7, 0], [0, 0, -s * .16]);
    P('shoulder_snow_' + n, pad.name, C.snow, [s * 6.8, 19.8, 0]).add(lumpy(sphereish(1.8, .65, 2.3, 9, 4), .1), [s * 6.8, 20.1, 0], [0, 0, -s * .16]);
    P('shoulder_rivets_' + n, 'shoulder_trim_' + n, C.gold, [s * 8.5, 16.55, -2.93]).add(rivet([s * 8.5, 16.55, -2.93], [0, 0, -1], .32));
    const cuff = P('armor_plate_' + (s < 0 ? 5 : 6), 'arm_' + n, C.snow, [s * ax, 11, 0]);
    cuff.add(lumpy(lathe([[2.3, -.9], [2.9, -.35], [2.9, .35], [2.35, .9]], 12), .04), [s * ax, 10.85, -.1]);
    const mc = [s * ax, 7.9, -.2];
    const m = P('mitten_' + n, 'arm_' + n, C.pink, [s * ax, 10.6, 0]); m.add(sphereish(2.95, 2.9, 3.15, 14, 9), mc); m.smooth = mc;
    const th = [s * (ax - 2.95), 8.5, -1.7];
    P('thumb_' + n, 'mitten_' + n, C.pinkDeep, [s * (ax - 2), 8, -.8]).add(sphereish(1.15, 1.65, 1.2, 9, 5), th, [0, 0, -s * .35]);
    P('mitten_band_' + n, 'mitten_' + n, C.silver, [s * ax, 6.6, -.2]).add(lathe([[2.52, -.38], [2.8, .38]], 12, 1.06), [s * ax, 6.65, -.2]);
    const a = -s * Math.PI / 4.6, dir = [-Math.sin(a), 0, -Math.cos(a)], g = add([mc[0], 8.45, mc[2]], mul(dir, 2.9));
    P('mitten_gear_' + n, 'mitten_' + n, C.gold, g).add(gear(1.35, 1.05, .5, 8), g, [0, a, 0]);
    P('mitten_core_' + n, 'mitten_gear_' + n, G0.core, add(g, mul(dir, .35)), true).add(disc(.72, .55, .4, 10), add(g, mul(dir, .34)), [0, a, 0]);
  }

  /* ---- legs ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', lx = D.legX, fx = D.footX;
    const leg = P('leg_' + n, 'hips', C.ice, [s * 2.9, 8.8, 0]);
    leg.add(beam([s * 2.8, 9.0, 0], [s * lx, 5.8, 0], 3.0, 3.3, .6)).add(bev(3.9, 3.6, 4.1, .8, .76), [s * (lx + .35), 3.7, .1]);
    P('joint_hip_' + n, 'leg_' + n, C.dark, [s * 2.9, 8.6, 0]).add(discX(1.2, 2.9, 10), [s * 2.9, 8.4, 0]);
    P('knee_' + n, 'leg_' + n, C.iceLight, [s * lx, 5.6, -1.4]).add(bev(2.9, 2.2, 1.3, .5, .85), [s * lx, 5.4, -1.85]);
    P('knee_disc_' + n, 'leg_' + n, C.gold, [s * (lx + 1.7), 5.4, -.6]).add(discX(.85, .8, 10), [s * (lx + 1.65), 5.4, -.6]);
    const ft = P('foot_' + n, 'leg_' + n, C.ice, [s * fx, 2.3, .2]);
    ft.add(bev(5.1, 2.1, 7.1, .8, .8), [s * fx, 1.55, -.2]);
    P('sole_' + n, 'foot_' + n, C.iceDeep, [s * fx, .6, -.2]).add(bev(5.3, .75, 7.35, .25), [s * fx, .38, -.2]);
    P('foot_trim_' + n, 'foot_' + n, C.pink, [s * fx, 2.4, .2]).add(bev(4.5, .55, 4.9, .2), [s * fx, 2.55, .15]);
    P('ankle_disc_' + n, 'foot_' + n, C.gold, [s * (fx + 2.2), 2.3, .1]).add(discX(.85, .7, 10), [s * (fx + 2.3), 2.25, .1]);
  }
  P('weak_core_ring_3', 'knee_R', C.gold, [D.legX, 5.4, -2.5]).add(gear(1.25, 1.0, .35, 8), [D.legX, 5.4, -2.58]);
  P('weak_core_3', 'weak_core_ring_3', G0.core, [D.legX, 5.4, -2.8], true).add(disc(.75, .55, .45, 12), [D.legX, 5.4, -2.9]);

  map.head.smooth = [0, HY, 0]; map.armor_plate_7.smooth = [0, HY, .25];

  /* ---- fit to the reference box: factors stay near 1, footprint centred, feet on Y 0 ---- */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { if (p.smooth) p.smooth = fit(p.smooth); p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  for (const p of parts) REST[p.name] = p.pivot.slice();
  return { spec, parts, map, fitScale: k };
}
function bounds(tris) { const min = [1e9, 1e9, 1e9], max = [-1e9, -1e9, -1e9]; for (const t of tris) for (const v of t) for (let i = 0; i < 3; i++) { if (v[i] < min[i]) min[i] = v[i]; if (v[i] > max[i]) max[i] = v[i]; } return { min, max }; }
const hex2 = h => [0, 2, 4].map(i => parseInt(h.substr(i, 2), 16) / 255);
const lin = c => c <= .04045 ? c / 12.92 : Math.pow((c + .055) / 1.055, 2.4);
function finish(p) { // indexed buffers, flat normals, painted highlight as vertex colour
  const pos = [], nrm = [], col = [], idx = [], seen = new Map(), base = hex2(p.hex);
  let degenerate = 0;
  for (const t of p.tris) {
    const c = cross(sub(t[1], t[0]), sub(t[2], t[0]));
    if (len(c) < 1e-6) { degenerate++; continue; }
    const n = norm(c), shade = p.glow || p.smooth ? 1 : n[1] > .5 ? 1.1 : n[1] < -.5 ? .82 : 1;
    for (const v of t) {
      const nv = p.smooth ? norm(sub(v, p.smooth)) : n;
      const r = sub(v, p.pivot), key = r.map(x => Math.round(x * 1e4)).join() + '|' + nv.map(x => Math.round(x * 1e3)).join();
      let i = seen.get(key);
      if (i === undefined) { i = pos.length / 3; seen.set(key, i); pos.push(...r); nrm.push(...nv); col.push(...base.map(x => Math.min(1, x * shade))); }
      idx.push(i);
    }
  }
  const b = bounds(p.tris);
  p.geo = { pos: new Float32Array(pos), nrm: new Float32Array(nrm), col: new Float32Array(col), idx: new Uint16Array(idx) };
  p.triCount = idx.length / 3; p.size = [0, 1, 2].map(i => b.max[i] - b.min[i]); p.bounds = b; p.degenerate = degenerate;
}


/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const ROOT = 'Titan12_EisZermalmer';
const STATES = {
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 2.4, loop: 1, w: 0, a: 2.4, r: 0 },
  alert: { d: 1.3, w: .25, a: .35, r: .7 }, attack: { d: 2.3, w: .9, a: .25, r: 1.15 }, attack2: { d: 2.5, w: .8, a: .7, r: 1.0 },
  hit: { d: .7, w: .08, a: .2, r: .42 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 }, stunned: { d: 3.0, w: .5, a: 1.8, r: .7 },
  death: { d: 3.2, w: 1.0, a: 1.2, r: 1.0 }, respawn: { d: 1.8, w: .2, a: 1.0, r: .6 }, victory: { d: 2.8, w: .4, a: 1.8, r: .6 },
  taunt: { d: 2.2, w: .4, a: 1.3, r: .5 }, entrance: { d: 3.6, w: 1.0, a: 1.6, r: 1.0 }, phase2: { d: 2.0, w: .5, a: .7, r: .8 },
  phase3: { d: 2.3, w: .6, a: .8, r: .9 }, enrage: { d: 2.2, w: .5, a: 1.2, r: .5 },
  damage1: { d: 1.2, w: .1, a: .6, r: .5 }, damage2: { d: 1.3, w: .1, a: .7, r: .5 }, damage3: { d: 1.4, w: .1, a: .8, r: .5 },
  damage4: { d: 1.5, w: .1, a: .8, r: .6 }, damage5: { d: 2.6, w: .4, a: 1.4, r: .8, hold: 1 }
};
// Lasting condition per damage state and phase: which armour is gone and how far the hatch stands open.
const CONDITION = { damage1: { off: [3], hatch: 0 }, damage2: { off: [3, 8, 7], hatch: 0 }, damage3: { off: [3, 8, 7, 1], hatch: .35 },
  damage4: { off: [3, 8, 7, 1, 4, 5], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [3, 7], hatch: 1 } };
// rest pivots, so a dropped plate can fall to the floor (filled by build)
const REST = {};
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const Mv = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  // arm: f swings forward and up, o lifts out to the side
  const arms = (f, o) => both((n, s) => R('arm_' + n, f, 0, s * (o || 0)));
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  let lid = 0, wide = 0, look = [0, 0], glow = 0, flap = .06, phase = T * 2, gears = T * .6;
  const squash = k => Sc('body', 1 + .05 * k, 1 - .07 * k, 1 + .05 * k);
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Mv('body', 0, .22 * b * bo, 0); Sc('body', 1 + .012 * b, 1 - .012 * b, 1 + .012 * b);
    R('head', .025 * Math.sin(u * W - .9), .12 * Math.sin(u * W), .02 * Math.sin(u * W - 1.4));
    both((n, s) => { R('arm_' + n, .04 * Math.sin(u * W - 1.1), 0, s * .03 * Math.sin(u * W - .6)); R('mitten_' + n, .06 * Math.sin(u * W - 1.8), 0, 0); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.18 * Math.sin(u * W), .08 * Math.sin(u * W * 2)];
    phase = u * W * 2; gears = u * W; glow = .05 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // slow heavy stomp: the hips drop on each landing
    const a = u * W, land = bump(.5, .54, .72, u) + bump(0, .04, .22, u);
    Mv('hips', Math.sin(a) * .45, .25 * Math.abs(Math.sin(a)) * bo - .35 * land, 0); R('hips', 0, Math.sin(a) * .05, -Math.sin(a) * .035);
    squash(.5 * land); R('body', -.06, -Math.sin(a) * .08, Math.sin(a - .4) * .03); R('head', .05 * land - .02, Math.sin(a - .6) * .07, -Math.sin(a - .8) * .025);
    both((n, s) => { const ph = a + (s > 0 ? Math.PI : 0), up = Math.max(0, Math.sin(ph));
      R('leg_' + n, .46 * Math.sin(ph - 1.2)); Mv('leg_' + n, 0, 1.4 * up, 0); R('foot_' + n, -.42 * Math.sin(ph - 1.2));
      R('arm_' + n, -.3 * Math.sin(ph - 1.5), 0, s * .05); R('mitten_' + n, -.12 * Math.sin(ph - 2.1)); });
    flap = .22; phase = a * 2; gears = a * 2;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); Mv('hips', 0, h * 1.6 * bo, 0); R('head', -.16 * h * ov); arms(.25 * h, .42 * h);
    wide = .3 * h; lid = -.6 * h; flap = .1 + .3 * h; phase = T * 9; glow = .15 * h;
  } else if (state === 'attack') { // both mittens up overhead, then one heavy slam with a stomp
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.15, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.5, 2.3, T));
    arms(2.75 * wind * (.85 + .15 * an) + .85 * slam, .12 * wind); both((n) => R('mitten_' + n, .35 * wind - .25 * slam));
    R('body', .2 * wind * an - .34 * slam * ov, 0, 0); R('head', -.1 * wind + .22 * slam); squash(-.5 * wind + 1.2 * bump(1.1, 1.22, 1.7, T));
    Mv('hips', Math.sin(T * 38) * .1 * wind, .35 * wind - .5 * slam, -.8 * slam); Mv('leg_R', 0, 1.3 * bump(.3, .8, 1.12, T), 0); R('leg_R', -.3 * bump(.3, .8, 1.12, T));
    glow = .3 * wind; lid = .5 * (wind + slam); flap = .1 + .3 * slam; phase = T * 9; gears = T * 3;
  } else if (state === 'attack2') { // haymaker: wind the torso back, sweep one mitten across
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.15, T)), sweep = sm(.8, 1.15, T) * (1 - sm(1.6, 2.5, T));
    R('body', -.08 * sweep, -.6 * wind * an + .75 * sweep * ov, 0); R('hips', 0, -.15 * wind + .2 * sweep, 0); R('head', 0, .4 * wind - .45 * sweep, 0);
    R('arm_R', -.7 * wind + 1.7 * sweep, 0, .5 * wind + .35 * sweep); R('arm_L', .4 * sweep - .2 * wind, 0, -.35 * sweep);
    R('mitten_R', -.3 * wind + .3 * sweep); glow = .25 * wind; lid = .4 * (wind + sweep); flap = .15 + .3 * sweep; phase = T * 11; gears = T * 3;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 32) * Math.exp(-T * 6);
    Mv('body', j * .25, 0, k * .8); R('body', k * .14, 0, j * .06); R('head', k * .22 * ov, 0, j * .12); arms(-.3 * k, .25 * k);
    squash(j * .8); lid = k; flap = .1 + .3 * k; phase = T * 14;
  } else if (state === 'stun') {
    R('head', .09 * Math.sin(u * W), 0, .18 * Math.cos(u * W)); R('body', .04 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); Mv('body', 0, -.25 + .12 * Math.sin(u * W * 2), 0);
    arms(.1 * Math.sin(u * W), .08); lid = .5; look = [.18 * Math.cos(u * W * 2), .14 * Math.sin(u * W * 2)]; phase = u * W; gears = 0;
  } else if (state === 'stunned') {
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    Mv('hips', 0, -1.2 * k, 0); Mv('body', 0, -.7 * k, 0); R('body', -.34 * k, 0, .1 * k); R('head', -.25 * k, 0, .16 * Math.sin(T * 3) * k); arms(.55 * k, .2 * k);
    both((n, s) => { Mv('leg_' + n, 0, 1.2 * k, 0); R('leg_' + n, 0, 0, s * .2 * k); }); lid = .65 * k; flap = .06; glow = .3 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    Mv('hips', Math.sin(T * 45) * .3 * shake, -5.6 * fall + bnc, 0); Sc('body', 1 + .05 * shake, 1 + .05 * shake, 1 + .05 * shake);
    R('body', .22 * fall, 0, .16 * fall); R('head', .3 * fall, .3 * fall, .42 * fall); Mv('head', 1.2 * fall, -.8 * fall + 1.3 * bnc, 0);
    arms(.3 * fall, 1.0 * fall); both((n, s) => { R('leg_' + n, -.25 * fall, 0, s * .7 * fall); Mv('leg_' + n, s * 1.2 * fall, 3.6 * fall, 0); R('foot_' + n, 0, 0, -s * .7 * fall); });
    lid = sm(.9, 1.5, T); flap = .3 * shake; phase = T * 20; glow = .45 * shake; gears = T * 5 * (1 - fall);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T);
  } else if (state === 'victory') { // two slow hops with mittens in the air
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .8); Mv('hips', 0, h * 2.6 * bo, 0); arms(.3 * up, 2.2 * up + .15 * Math.sin(T * 10) * up);
    R('head', -.12 * up, 0, .12 * Math.sin(T * 6) * up); lid = .25 * up; wide = .1 * up; flap = .28; phase = T * 9; gears = T * 3;
  } else if (state === 'taunt') { // clap the mittens twice
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), c = Math.abs(Math.sin(T * 7));
    both((n, s) => R('arm_' + n, 1.35 * k, -s * (.15 + .45 * c) * k, 0)); R('head', -.08 * k, 0, .14 * Math.sin(T * 4) * k); R('body', 0, .1 * Math.sin(T * 5) * k, 0); lid = .35 * k; flap = .2; phase = T * 9;
  } else if (state === 'entrance') { // falls from the sky, lands, roars with arms spread
    const down = sm(0, 1.4, T), roar = bump(1.7, 2.2, 3.3, T), sh = Math.sin(T * 36) * roar;
    Mv(ROOT, sh * .12, 11 * (1 - down * down), 0); squash(1.3 * bump(1.3, 1.55, 2.0, T)); Mv('body', 0, -.9 * bump(1.35, 1.6, 2.1, T), 0);
    R('body', .14 * roar); R('head', .2 * roar + sh * .02); arms(.35 * roar, 1.3 * roar * ov); lid = 1 - sm(.9, 1.3, T); wide = .2 * roar; flap = .25; phase = T * 9; glow = .3 * roar;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 34) * k, fast = state === 'enrage' ? 2 : 1;
    squash(.8 * bump(0, .35, .8, T)); Mv('body', sh * .08 * fast, .5 * k, 0); R('body', .14 * k, sh * .03 * fast, 0); R('head', .16 * k, sh * .06, 0);
    arms(.2 * k, .75 * k); both((n, s) => R('exhaust_pipe_' + n, 0, 0, s * .16 * sh)); lid = .4 * k; flap = .3 * k + .1; phase = T * 14; glow = .3 * k * fast; gears = T * 4 * fast;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .045 * lv, 0, j * .05); R('head', k * .08 * lv, 0, j * .08); Mv('body', j * .2, -k * .2 * lv, 0); lid = .2 * lv * k; flap = .08 + .06 * lv; phase = T * 10;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i, rest = REST[n] || [0, 15, 0];
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = rest[0] < -.5 ? -1 : rest[0] > .5 ? 1 : (i % 2 ? -1 : 1), gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.6 * k, -(rest[1] - 1) * k * k * .9, (rest[2] > 1 ? 2.2 : -2.2) * k); R(n, 1.8 * k, side * k, side * 2.0 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, -1.9 * c.hatch * f, 0); R('hatch_door_R', 0, 1.9 * c.hatch * f, 0); gears += T * 2 * c.hatch;
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', -.1 * w, 0, .06 * w); R('head', -.1 * w, 0, -.14 * w); R('arm_R', 0, 0, -.12 * w); lid += .35 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  R('scarf_tail', -flap * (1.1 + Math.sin(phase - 1)), 0, flap * .7 * Math.sin(phase - 1.8));
  R('hatch_gears', 0, 0, 0); R('gear_chest', 0, 0, gears); R('gear_back', 0, 0, -gears);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3', 'mitten_core_L', 'mitten_core_R']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  both(n => { Sc('eye_ring_' + n, 1 + wide * .25, (1 + wide * .5) * Math.max(.25, open), 1); Sc('eye_' + n, 1 + wide * .25, (1 + wide * .5) * open, 1);
    Mv('eyelid_' + n, 0, -Math.max(0, lid) * 1.2 + Math.max(0, -lid) * .5, -Math.max(0, lid) * 1.0); Mv('eye_pupil_' + n, look[0], look[1], 0); });
  return P;
}
const quat = r => { const h = r.map(x => x / 2), qx = [Math.sin(h[0]), 0, 0, Math.cos(h[0])], qy = [0, Math.sin(h[1]), 0, Math.cos(h[1])], qz = [0, 0, Math.sin(h[2]), Math.cos(h[2])];
  const m = (a, b) => [a[3] * b[0] + a[0] * b[3] + a[1] * b[2] - a[2] * b[1], a[3] * b[1] - a[0] * b[2] + a[1] * b[3] + a[2] * b[0], a[3] * b[2] + a[0] * b[1] - a[1] * b[0] + a[2] * b[3], a[3] * b[3] - a[0] * b[0] - a[1] * b[1] - a[2] * b[2]];
  return m(m(qy, qx), qz); };
const gameName = (m, p) => m.spec.id + '__' + p.name + '__' + p.hex;
const restT = (m, p) => sub(p.pivot, p.parent ? m.map[p.parent].pivot : [0, 0, 0]);
function glb(model, gameNames) {
  const chunks = [], views = [], acc = []; let size = 0;
  const push = (arr, type, ct, target, minmax) => { const bytes = new Uint8Array(arr.buffer.slice(arr.byteOffset, arr.byteOffset + arr.byteLength));
    const v = { buffer: 0, byteOffset: size, byteLength: bytes.length }; if (target) v.target = target; views.push(v);
    const pad = (4 - bytes.length % 4) % 4; chunks.push(bytes, new Uint8Array(pad)); size += bytes.length + pad;
    const n = { SCALAR: 1, VEC3: 3, VEC4: 4 }[type], a = { bufferView: views.length - 1, componentType: ct, count: arr.length / n, type };
    if (minmax) { a.min = Array(n).fill(1e9); a.max = Array(n).fill(-1e9); for (let i = 0; i < arr.length; i++) { const k = i % n; a.min[k] = Math.min(a.min[k], arr[i]); a.max[k] = Math.max(a.max[k], arr[i]); } }
    acc.push(a); return acc.length - 1; };
  const nm = p => gameNames ? gameName(model, p) : p.name, meshes = [], materials = [], nodes = [], index = {};
  const spec = model.spec;
  nodes.push({ name: spec.id, children: [], extras: { id: spec.id, type: spec.type, front: '-Z', unit: '1 = 1 stud', bbox: spec.size } });
  for (const p of model.parts) {
    const g = p.geo, col = new Float32Array(g.col.length); for (let i = 0; i < col.length; i++) col[i] = lin(g.col[i]);
    const mat = { name: 'mat_' + p.name, pbrMetallicRoughness: { baseColorFactor: [1, 1, 1, 1], metallicFactor: 0, roughnessFactor: .55 } };
    if (p.glow) mat.emissiveFactor = hex2(p.hex).map(lin);
    materials.push(mat);
    meshes.push({ name: nm(p), primitives: [{ attributes: { POSITION: push(g.pos, 'VEC3', 5126, 34962, true), NORMAL: push(g.nrm, 'VEC3', 5126, 34962), COLOR_0: push(col, 'VEC3', 5126, 34962) }, indices: push(g.idx, 'SCALAR', 5123, 34963), material: materials.length - 1 }] });
    index[p.name] = nodes.length;
    nodes.push({ name: nm(p), mesh: meshes.length - 1, translation: restT(model, p), extras: { part: p.name, colour: '#' + p.hex, glow: p.glow } });
    const par = p.parent ? nodes[index[p.parent]] : nodes[0]; (par.children || (par.children = [])).push(index[p.name]);
  }
  index[ROOT] = 0;
  const animations = Object.keys(STATES).map(state => {
    const S = STATES[state], N = Math.round(S.d * 30), times = new Float32Array(N + 1), frames = [];
    for (let f = 0; f <= N; f++) { times[f] = f / 30; frames.push(pose(state, S.loop && f === N ? 0 : f / 30, spec.personality)); }
    const input = push(times, 'SCALAR', 5126, 0, true), samplers = [], channels = [], names = new Set();
    frames.forEach(fr => Object.keys(fr).forEach(k => names.add(k)));
    for (const name of names) {
      const ni = name === ROOT ? 0 : index[name]; if (ni === undefined) continue;
      const rest = name === ROOT ? [0, 0, 0] : restT(model, model.map[name]);
      for (const [path, key, idv] of [['translation', 't', [0, 0, 0]], ['rotation', 'r', [0, 0, 0]], ['scale', 's', [1, 1, 1]]]) {
        if (!frames.some(fr => fr[name] && fr[name][key].some((v, i) => Math.abs(v - idv[i]) > 1e-4))) continue;
        const n = path === 'rotation' ? 4 : 3, out = new Float32Array((N + 1) * n);
        frames.forEach((fr, f) => { const v = fr[name] ? fr[name][key] : idv; out.set(path === 'rotation' ? quat(v) : path === 'translation' ? add(rest, v) : v, f * n); });
        samplers.push({ input, output: push(out, n === 4 ? 'VEC4' : 'VEC3', 5126), interpolation: 'LINEAR' });
        channels.push({ sampler: samplers.length - 1, target: { node: ni, path } });
      }
    }
    return { name: state, samplers, channels };
  });
  const json = { asset: { version: '2.0', generator: 'ScrapTitan showcase', extras: { glow: 'see node extras', loop: Object.keys(STATES).filter(k => STATES[k].loop) } }, scene: 0, scenes: [{ nodes: [0] }], nodes, meshes, materials, accessors: acc, bufferViews: views, buffers: [{ byteLength: size }], animations };
  let js = new TextEncoder().encode(JSON.stringify(json)); const jp = (4 - js.length % 4) % 4;
  const total = 12 + 8 + js.length + jp + 8 + size, out = new Uint8Array(total), dv = new DataView(out.buffer);
  dv.setUint32(0, 0x46546C67, true); dv.setUint32(4, 2, true); dv.setUint32(8, total, true);
  dv.setUint32(12, js.length + jp, true); dv.setUint32(16, 0x4E4F534A, true); out.set(js, 20); out.fill(32, 20 + js.length, 20 + js.length + jp);
  let o = 20 + js.length + jp; dv.setUint32(o, size, true); dv.setUint32(o + 4, 0x004E4942, true); o += 8;
  for (const c of chunks) { out.set(c, o); o += c.length; }
  return out;
}
function parse(bytes) {
  const dv = new DataView(bytes.buffer, bytes.byteOffset), jl = dv.getUint32(12, true);
  const json = JSON.parse(new TextDecoder().decode(bytes.subarray(20, 20 + jl))), bo = 28 + jl;
  const read = i => { const a = json.accessors[i], v = json.bufferViews[a.bufferView], n = { SCALAR: 1, VEC3: 3, VEC4: 4 }[a.type], C = a.componentType === 5126 ? Float32Array : Uint16Array;
    return new C(bytes.slice(bo + v.byteOffset, bo + v.byteOffset + a.count * n * C.BYTES_PER_ELEMENT).buffer); };
  return { json, read, length: dv.getUint32(8, true) };
}


/* ---------- self test: reads the exported bytes back ---------- */
const HEXES = ['FFF0A0', '3CC8FF', 'FFB3B8', 'F7F0C0', '9CFF3C', 'FF4FD8', 'FF7A1A', '7FE8FF', 'FF3B4E', 'B26BFF', '5CFFB0'];
const REQUIRED = ['body', 'head', 'hatch_door_L', 'hatch_door_R', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'arm_L', 'arm_R', 'leg_L', 'leg_R', 'exhaust_pipe_L', 'exhaust_pipe_R', 'armor_plate_1', 'armor_plate_2', 'armor_plate_3', 'armor_plate_4', 'armor_plate_5', 'armor_plate_6', 'armor_plate_7', 'armor_plate_8'];
function selfTest(model) {
  const bytes = glb(model), g = parse(bytes), J = g.json, rows = [], spec = model.spec;
  const T = (name, ok, info) => rows.push({ name, ok: !!ok, info: String(info) });
  const meshNodes = J.nodes.filter(n => n.mesh !== undefined), names = J.nodes.map(n => n.name);
  T('File length matches header', g.length === bytes.length, bytes.length + ' bytes');
  const missing = REQUIRED.filter(r => !names.includes(r));
  T('Exact part names from the brief', !missing.length, missing.join(' ') || REQUIRED.length + ' present');
  T('Names unique', new Set(names).size === names.length, names.length + ' nodes');
  const parentOf = {}; J.nodes.forEach((n, i) => (n.children || []).forEach(c => parentOf[c] = i));
  const badTree = model.parts.filter(p => { const i = names.indexOf(p.name); return J.nodes[parentOf[i]].name !== (p.parent || spec.id); });
  T('Parent and child tree', !badTree.length && J.scenes[0].nodes.length === 1 && J.nodes[0].name === spec.id, 'one root ' + spec.id + ', ' + meshNodes.length + ' parts');
  const clips = (J.animations || []).map(a => a.name), miss = Object.keys(STATES).filter(c => !clips.includes(c));
  T('Animation clips', !miss.length && clips.length === Object.keys(STATES).length, clips.length + ' clips' + (miss.length ? ', missing ' + miss.join(' ') : ''));
  T('Extras on every part', meshNodes.every(n => n.extras && n.extras.part && n.extras.colour && typeof n.extras.glow === 'boolean'), meshNodes.length + ' parts carry glow and colour');
  const world = i => i === undefined ? [0, 0, 0] : add(J.nodes[i].translation || [0, 0, 0], world(parentOf[i]));
  const mn = [1e9, 1e9, 1e9], mx = [-1e9, -1e9, -1e9]; let tri = 0, nan = 0, thin = [], oneMat = true, pivotBad = [], indexed = true;
  J.nodes.forEach((n, i) => { if (n.mesh === undefined) return; const prs = J.meshes[n.mesh].primitives; if (prs.length !== 1) oneMat = false; if (prs[0].indices === undefined) indexed = false;
    const pos = g.read(prs[0].attributes.POSITION), idx = g.read(prs[0].indices), w = world(i), a = [1e9, 1e9, 1e9], b = [-1e9, -1e9, -1e9];
    for (let v = 0; v < pos.length; v++) { const k = v % 3, x = pos[v] + w[k]; if (!isFinite(x)) nan++; a[k] = Math.min(a[k], x); b[k] = Math.max(b[k], x); }
    for (let k = 0; k < 3; k++) { mn[k] = Math.min(mn[k], a[k]); mx[k] = Math.max(mx[k], b[k]); }
    if (Math.min(b[0] - a[0], b[1] - a[1], b[2] - a[2]) < .15) thin.push(n.name);
    const out = len([0, 1, 2].map(k => Math.max(a[k] - w[k], 0, w[k] - b[k]))); if (out > Math.max(.8, len(sub(b, a)) * .25)) pivotBad.push(n.name);
    tri += idx.length / 3; });
  const box = [0, 1, 2].map(k => mx[k] - mn[k]), dev = box.map((v, k) => 100 * (v - spec.size[k]) / spec.size[k]);
  T('Bounding box within 2 percent of the reference box', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs; brief says ' + spec.guideSize.join(' x ') + ', the depth was NOT stretched');
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const eye = world(names.indexOf('eye_L'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -1, 'eyes at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part (checked by distance only)');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const sil = Math.max(model.map.body.triCount, model.map.head.triCount);
  const big = model.parts.filter(p => /rivets|bolt|shine|trim|disc|fringe|cross|hole/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name + ' ' + p.triCount).join(' ') || 'every decor part is under ' + sil);
  T('One material per part, indexed', oneMat && indexed && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White material, colour in COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'all white, all with COLOR_0');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  const dropped = model.parts.reduce((s, p) => s + p.degenerate, 0);
  T('No NaN, no degenerate triangles', !nan && !dropped, 'NaN ' + nan + ', dropped ' + dropped);
  let sym = 0, pairs = 0, worst = ''; for (const p of model.parts) if (/_L$/.test(p.name) && !/^(exhaust_pipe|eye_shine)_/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
    const d = Math.max(Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); if (d > sym) { sym = d; worst = p.name; } }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs (' + worst + ') over ' + pairs + ' pairs; the head chimneys differ and both eye highlights sit on the same side, on purpose');
  return { rows, ok: rows.every(r => r.ok), tri, box, bytes, symmetry: sym };
}

/* ---------- manifest ---------- */
function manifest(model, test) {
  const S = model.spec, r3 = a => a.map(v => +v.toFixed(3));
  return { id: S.id, type: S.type, run: 'A+B', unit: '1 = 1 stud', front: '-Z', total_triangles: test.tri, budget: S.budget, bbox: r3(test.box), ground_offset: 0, symmetry_error: +test.symmetry.toFixed(3), fit_scale_per_axis: r3(model.fitScale),
    parts: model.parts.map(p => ({ name: p.name, game_name: gameName(model, p), triangles: p.triCount, vertices: p.geo.pos.length / 3, size: r3(p.size), pivot: r3(p.pivot), parent: p.parent || S.id, colour: '#' + p.hex, glow: p.glow, roblox_material: p.glow ? 'Neon' : 'SmoothPlastic' })),
    roblox_joints: model.parts.map(p => ({ name: 'j_' + p.name, part0: p.parent || S.id, part1: p.name, c0_offset: r3(restT(model, p)), c1_offset: [0, 0, 0] })),
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 12; f++) { const ps = pose(state, s.d * f / 12.5, S.personality); for (const [n, v] of Object.entries(ps)) if (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005)) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, CONDITION, ROOT, pose, build, glb, parse, selfTest, manifest, gameName, restT, rng, hex2, REQUIRED };
})(typeof window !== 'undefined' ? window : globalThis);

/* EisZermalmer engine, part 2: renderer, state machine, VFX, audio, camera, app API. */
(function (G) {
'use strict';
const M = G.MKModel, STATES = M.STATES, ROOT = M.ROOT;
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const srgb = h => M.hex2(h);
const PALETTES = { Original: {}, Mint: { ice: 'A8EBCF', iceLight: 'D8F8EA', iceDeep: '6FC3A4', pink: '7A5BD0', pinkDeep: '5B3FA8' },
  Sunset: { ice: 'FFC79A', iceLight: 'FFE4C9', iceDeep: 'E08E62', pink: '8E3FA0', pinkDeep: '6C2A80' }, Night: { ice: '5E7FC0', iceLight: '8FA9DD', iceDeep: '40598F', pink: 'F0A52C', pinkDeep: 'C07C14' } };

/* ---------- matrices (column major) ---------- */
function mMul(o, a, b) { for (let c = 0; c < 4; c++) for (let r = 0; r < 4; r++) o[c * 4 + r] = a[r] * b[c * 4] + a[4 + r] * b[c * 4 + 1] + a[8 + r] * b[c * 4 + 2] + a[12 + r] * b[c * 4 + 3]; return o; }
function mTRS(o, t, r, s) { const cx = Math.cos(r[0]), sx = Math.sin(r[0]), cy = Math.cos(r[1]), sy = Math.sin(r[1]), cz = Math.cos(r[2]), sz = Math.sin(r[2]);
  // Ry * Rx * Rz, then scale
  o[0] = (cy * cz + sy * sx * sz) * s[0]; o[1] = (cx * sz) * s[0]; o[2] = (-sy * cz + cy * sx * sz) * s[0]; o[3] = 0;
  o[4] = (-cy * sz + sy * sx * cz) * s[1]; o[5] = (cx * cz) * s[1]; o[6] = (sy * sz + cy * sx * cz) * s[1]; o[7] = 0;
  o[8] = (sy * cx) * s[2]; o[9] = (-sx) * s[2]; o[10] = (cy * cx) * s[2]; o[11] = 0;
  o[12] = t[0]; o[13] = t[1]; o[14] = t[2]; o[15] = 1; return o; }
function mPersp(o, fov, asp, n, f) { const k = 1 / Math.tan(fov / 2); o.fill(0); o[0] = k / asp; o[5] = k; o[10] = (f + n) / (n - f); o[11] = -1; o[14] = 2 * f * n / (n - f); return o; }
function mLook(o, e, c) { let z = [e[0] - c[0], e[1] - c[1], e[2] - c[2]]; const l = Math.hypot(...z); z = z.map(v => v / l);
  let x = [z[2], 0, -z[0]]; const lx = Math.hypot(...x) || 1; x = x.map(v => v / lx); const y = [z[1] * x[2] - z[2] * x[1], z[2] * x[0] - z[0] * x[2], z[0] * x[1] - z[1] * x[0]];
  o.set([x[0], y[0], z[0], 0, x[1], y[1], z[1], 0, x[2], y[2], z[2], 0, -(x[0] * e[0] + x[1] * e[1] + x[2] * e[2]), -(y[0] * e[0] + y[1] * e[1] + y[2] * e[2]), -(z[0] * e[0] + z[1] * e[1] + z[2] * e[2]), 1]); return o; }

/* ---------- animation controller: cross fade from a snapshot, so no transition can snap ---------- */
function Controller(model, per) {
  const names = model.parts.map(p => p.name).concat(ROOT), n = names.length;
  const cur = new Float32Array(n * 9), from = new Float32Array(n * 9), target = new Float32Array(n * 9);
  const c = { state: 'idle', t: 0, fade: 1, fadeLen: .25, per, cur, names, cond: null, level: 0, phase: 1 };
  const plate = names.map(x => /^armor_plate_/.test(x));
  const reset = a => { for (let i = 0; i < n; i++) { a.fill(0, i * 9, i * 9 + 6); a.fill(1, i * 9 + 6, i * 9 + 9); } };
  reset(cur); reset(from);
  c.play = s => { if (!STATES[s]) return; from.set(cur); c.state = s; c.t = 0; c.fade = 0; c.fadeLen = s === 'hit' ? .12 : .3;
    if (/^damage/.test(s)) c.level = +s.slice(6); if (/^phase/.test(s)) c.phase = +s.slice(5);
    if (s === 'respawn' || s === 'entrance') { c.level = 0; c.phase = 1; } };
  c.condition = () => { const off = new Set(); let hatch = 0;
    for (const key of [c.level ? 'damage' + c.level : null, c.phase > 1 ? 'phase' + c.phase : null]) if (key) { M.CONDITION[key].off.forEach(i => off.add(i)); hatch = Math.max(hatch, M.CONDITION[key].hatch); }
    return off.size || hatch ? { off: [...off], hatch } : null; };
  c.step = dt => {
    const S = STATES[c.state]; c.t += dt;
    if (!S.loop && !S.hold && c.t >= S.d) c.play(c.state === 'death' ? 'respawn' : 'idle');
    // the state that causes a condition fades it in itself; afterwards it persists
    const own = M.CONDITION[c.state] && c.t < STATES[c.state].d;
    const p = M.pose(c.state, c.t, c.per, own ? undefined : c.condition());
    reset(target);
    for (let i = 0; i < n; i++) { const q = p[names[i]]; if (q) { target.set(q.t, i * 9); target.set(q.r, i * 9 + 3); target.set(q.s, i * 9 + 6); } }
    c.fade = Math.min(1, c.fade + dt / c.fadeLen); const k = c.fade * c.fade * (3 - 2 * c.fade);
    for (let i = 0; i < n * 9; i++) { let a = from[i]; const ch = i % 9; const b = target[i];
      if (ch >= 3 && ch < 6) a = b - Math.atan2(Math.sin(b - a), Math.cos(b - a)); // shortest way round for spinning parts
      let v = a + (b - a) * k;
      if (ch < 3 && plate[(i / 9) | 0]) { const m = 120 * dt; v = clamp(v, cur[i] - m, cur[i] + m); } // an interrupted plate still falls, it never teleports
      cur[i] = v; }
  };
  return c;
}
/* state machine fuzz: random states and interrupts, measures the largest per frame jump */
function fuzz(model, per, count) {
  const c = Controller(model, per), rand = M.rng(7), keys = Object.keys(STATES), prev = new Float32Array(c.cur.length);
  let maxR = 0, maxT = 0, bad = 0, worst = '', frames = 0;
  c.step(1 / 60); prev.set(c.cur);
  for (let i = 0; i < count; i++) {
    const s = keys[Math.floor(rand() * keys.length)]; c.play(s);
    const k = 1 + Math.floor(rand() * 40);
    for (let f = 0; f < k; f++) { c.step(1 / 60); frames++;
      for (let j = 0; j < c.cur.length; j++) { const ch = j % 9, v = c.cur[j]; if (!isFinite(v)) bad++; let d = Math.abs(v - prev[j]);
        if (ch >= 3 && ch < 6) { d = Math.abs(Math.atan2(Math.sin(d), Math.cos(d))); if (!/wheel|gear/.test(c.names[(j / 9) | 0]) && d > maxR) { maxR = d; worst = c.names[(j / 9) | 0] + ' in ' + s; } }
        else if (ch < 3 && d > maxT) maxT = d; }
      prev.set(c.cur); }
  }
  c.play('idle'); for (let f = 0; f < 400; f++) c.step(1 / 60);
  return { count, frames, maxR, maxT, bad, worst, end: c.state };
}

/* ---------- audio ---------- */
function Audio(spec) {
  let ac, master, comp, hum, humGain, timer, muted = false, beat = 0; const last = {}, log = [];
  const api = { vol: 1, pan: 0, get muted() { return muted; }, played: 0, blocked: 0, peak: -6 };
  function start() { if (ac || muted) return; const C = G.AudioContext || G.webkitAudioContext; if (!C) return;
    ac = new C(); comp = ac.createDynamicsCompressor(); comp.threshold.value = -12; comp.ratio.value = 12; comp.attack.value = .003;
    master = ac.createGain(); master.gain.value = .5; master.connect(comp); comp.connect(ac.destination);
    hum = ac.createOscillator(); hum.type = 'triangle'; hum.frequency.value = spec.sound.hum; humGain = ac.createGain(); humGain.gain.value = .07; hum.connect(humGain); humGain.connect(master); hum.start();
    const tune = [220, 261.6, 329.6, 261.6, 220, 277.2, 329.6, 440]; // minor turns major at the end of the phrase
    timer = setInterval(() => { if (ac.state === 'running') tone(tune[beat++ % tune.length], 'sine', .7, .045); }, 900); }
  function out() { const g = ac.createGain(), p = ac.createStereoPanner ? ac.createStereoPanner() : null; g.gain.value = api.vol; if (p) { p.pan.value = api.pan; g.connect(p); p.connect(master); } else g.connect(master); return g; }
  function tone(f, type, dur, vol, to, when) { const t = ac.currentTime + (when || 0), o = ac.createOscillator(), g = ac.createGain(); o.type = type; o.frequency.setValueAtTime(f, t); if (to) o.frequency.exponentialRampToValueAtTime(to, t + dur);
    g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(vol, t + .012); g.gain.exponentialRampToValueAtTime(.001, t + dur); o.connect(g); g.connect(out()); o.start(t); o.stop(t + dur + .05); }
  let noiseBuf;
  function noise(dur, vol, freq, when) { if (!noiseBuf) { noiseBuf = ac.createBuffer(1, ac.sampleRate, ac.sampleRate); const d = noiseBuf.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; }
    const t = ac.currentTime + (when || 0), s = ac.createBufferSource(), f = ac.createBiquadFilter(), g = ac.createGain(); s.buffer = noiseBuf; f.type = 'lowpass'; f.frequency.value = freq; g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(.001, t + dur); s.connect(f); f.connect(g); g.connect(out()); s.start(t); s.stop(t + dur); }
  const c = spec.sound.clonk, w = spec.sound.whine;
  const SOUNDS = {
    step: p => { tone(70 * p, 'sine', .22, .5, 38); noise(.18, .25, 500); }, psst: () => noise(.3, .12, 3500),
    whine: p => tone(w * p, 'sawtooth', .85, .12, w * 3.4), stomp: p => { tone(95 * p, 'sine', .5, .7, 30); noise(.45, .45, 900); },
    swoosh: () => noise(.4, .3, 1800), clonk: p => { tone(c * p, 'square', .16, .25, c * .5); tone(900 * p, 'sine', .14, .14, 1500, .07); },
    pop: p => { tone(300 * p, 'square', .18, .3, 60); noise(.35, .4, 2500); for (let i = 0; i < 6; i++) tone(1400 + i * 190, 'sine', .18, .09, null, .18 + i * .07); },
    jingle: p => [523, 659, 784, 1047].forEach((f, i) => tone(f * p, 'triangle', .24, .22, null, i * .12)),
    alert: p => { tone(440 * p, 'square', .09, .18); tone(660 * p, 'square', .14, .18, null, .1); },
    roar: p => { tone(80 * p, 'sawtooth', 1.3, .3, 52); noise(1.2, .2, 700); }, clank: p => { tone(210 * p, 'square', .2, .2, 90); noise(.12, .25, 4000); },
    click: p => tone(1000 * p, 'sine', .05, .15)
  };
  api.names = Object.keys(SOUNDS);
  api.unlock = () => { start(); if (ac && ac.state === 'suspended' && !muted) ac.resume(); };
  api.play = name => { if (!ac || muted || !SOUNDS[name]) return false; const now = ac.currentTime, h = (last[name] || []).filter(t => now - t < 1);
    if (h.length >= 2 || (h.length && now - h[h.length - 1] < .05)) { api.blocked++; return false; }
    h.push(now); last[name] = h; api.played++; SOUNDS[name](1 + (Math.random() - .5) * .1); return true; };
  api.mute = m => { muted = m; if (!ac) return; master.gain.value = m ? 0 : .5; m ? ac.suspend() : ac.resume(); };
  api.dispose = () => { clearInterval(timer); if (ac) ac.close(); ac = null; };
  return api;
}

/* ---------- particles: fixed pools of at most 24, no allocation after start ---------- */
const KINDS = { smoke: { c: [.95, .96, 1], sh: 0, g: -2.2, life: 1.8, size: 1.8 }, spark: { c: [1, .9, .35], sh: 1, g: 14, life: .55, size: .8 },
  star: { c: [1, 1, .85], sh: 1, g: 0, life: .5, size: 2.2 }, shard: { c: [.72, .92, 1], sh: 2, g: 24, life: 1.6, size: 1.2, bounce: .45 },
  coin: { c: [1, .8, .15], sh: 0, g: 24, life: 2.0, size: 1.0, bounce: .6 }, confetti: { c: null, sh: 2, g: 6, life: 2.4, size: .8 },
  charge: { c: [.5, .9, 1], sh: 0, g: 0, life: .5, size: .7 }, dust: { c: [.82, .76, .66], sh: 0, g: -.6, life: .7, size: 2.0 } };
const CONF = [[1, .35, .4], [.3, .8, 1], [1, .85, .2], [.5, .9, .4], [.8, .5, 1]];
function Particles() {
  const names = Object.keys(KINDS), N = names.length * 24, d = new Float32Array(N * 8), vel = new Float32Array(N * 3), life = new Float32Array(N), head = {};
  names.forEach(k => head[k] = 0);
  return { data: d, N, count: 0, reduce: false,
    emit(kind, x, y, z, spread, n) { const K = KINDS[kind], b = names.indexOf(kind) * 24; if (this.reduce) n = Math.ceil(n / 2);
      for (let j = 0; j < Math.min(n, 24); j++) { const i = b + (head[kind]++ % 24), c = K.c || CONF[i % 5];
        d[i * 8] = x + (Math.random() - .5); d[i * 8 + 1] = y + (Math.random() - .5); d[i * 8 + 2] = z + (Math.random() - .5);
        vel[i * 3] = (Math.random() - .5) * spread; vel[i * 3 + 1] = kind === 'smoke' || kind === 'dust' ? Math.random() * 1.5 : Math.random() * spread * .9; vel[i * 3 + 2] = (Math.random() - .5) * spread;
        d[i * 8 + 3] = c[0]; d[i * 8 + 4] = c[1]; d[i * 8 + 5] = c[2]; d[i * 8 + 7] = K.sh; life[i] = K.life * (.7 + Math.random() * .3); } },
    step(dt) { let live = 0; for (let i = 0; i < N; i++) { const K = KINDS[names[(i / 24) | 0]];
        if (life[i] <= 0) { d[i * 8 + 6] = 0; continue; } life[i] -= dt; live++;
        vel[i * 3 + 1] -= K.g * dt; for (let a = 0; a < 3; a++) d[i * 8 + a] += vel[i * 3 + a] * dt;
        if (K.bounce && d[i * 8 + 1] < .4) { d[i * 8 + 1] = .4; vel[i * 3 + 1] = Math.abs(vel[i * 3 + 1]) * K.bounce; vel[i * 3] *= .8; vel[i * 3 + 2] *= .8; }
        d[i * 8 + 6] = life[i] <= 0 ? 0 : K.size * Math.min(1, life[i] * 3) * (K.g < 0 ? 1 + (K.life - life[i]) * .5 : 1); }
      this.count = live; },
    clear() { life.fill(0); d.fill(0); this.count = 0; } };
}

/* ---------- renderer ---------- */
const VS = `attribute vec3 p,n,c;uniform mat4 vp,m;uniform float outline;varying vec3 vn,vc,vw;
void main(){vec3 q=p+n*outline;vec4 w=m*vec4(q,1.);vw=w.xyz;vn=mat3(m)*n;vc=c;gl_Position=vp*w;}`;
const FS = `precision mediump float;varying vec3 vn,vc,vw;uniform vec3 eye,tint,light;uniform float mode,glow,flash,pulse,alpha;uniform mat3 cb;
void main(){vec3 n=normalize(vn),v=normalize(eye-vw),col;
if(mode==1.){col=vec3(0.);}else if(mode==2.){col=n*.5+.5;}else if(mode==3.){col=vc;}else if(mode==4.){col=tint;}
else if(mode==5.){float g=mod(floor(vw.x/6.)+floor(vw.z/6.),2.);col=mix(vec3(.66,.86,.55),vec3(.74,.91,.62),g);
 float r=length(vw.xz);col*=1.-.38*smoothstep(13.,4.,r);col=mix(col,vec3(.80,.92,.86),smoothstep(60.,95.,r));}
else{if(glow>.5){col=vc*(1.05+.18*pulse)+vec3(.18)*pow(max(dot(n,v),0.),3.);}
else{float d=dot(n,light);float s=d>.65?1.12:d>.25?.94:d>-.2?.74:.58;col=vc*s;
 col+=vec3(.55,.75,1.)*pow(1.-max(dot(n,v),0.),3.)*.35;col+=vec3(1.,.95,.8)*pow(max(dot(n,normalize(light+v)),0.),24.)*.3;}}
col=mix(col,vec3(1.),flash);if(mode!=1.)col=clamp(cb*col,0.,1.);gl_FragColor=vec4(col*alpha,alpha);}`;
const PVS = `attribute vec3 p,c;attribute float s,h;uniform mat4 vp;uniform float px;varying vec3 vc;varying float vh;
void main(){gl_Position=vp*vec4(p,1.);gl_PointSize=s*px/max(gl_Position.w,1.);vc=c;vh=h;if(s<=0.)gl_Position=vec4(2.,2.,2.,1.);}`;
const PFS = `precision mediump float;varying vec3 vc;varying float vh;void main(){vec2 q=gl_PointCoord*2.-1.;float a=1.;
if(vh<.5){a=1.-smoothstep(.75,1.,length(q));}else if(vh<1.5){a=step(abs(q.x*q.y),.08)*(1.-step(1.,length(q)));}else if(vh<2.5){a=step(abs(q.x),.7)*step(abs(q.y),.5);}
else{a=max(0.,1.-length(q));a*=a*.55;}if(a<.02)discard;gl_FragColor=vec4(vc*a,a);}`;
const CB = { none: [1,0,0, 0,1,0, 0,0,1], protan: [.567,.558,0, .433,.442,.242, 0,0,.758], deutan: [.625,.7,0, .375,.3,.3, 0,0,.7], tritan: [.95,0,0, .05,.433,.475, 0,.567,.525] };

function createApp(canvas, overlay, opts) {
  const gl = canvas.getContext('webgl', { alpha: true, antialias: true, preserveDrawingBuffer: true, premultipliedAlpha: true });
  if (!gl) return { error: 'WebGL is not available on this device. The model cannot be drawn here; the GLB export still works.' };
  const prog = (v, f, attrs) => { const p = gl.createProgram(); for (const [t, s] of [[gl.VERTEX_SHADER, v], [gl.FRAGMENT_SHADER, f]]) { const sh = gl.createShader(t); gl.shaderSource(sh, s); gl.compileShader(sh); if (!gl.getShaderParameter(sh, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(sh)); gl.attachShader(p, sh); } attrs.forEach((a, i) => gl.bindAttribLocation(p, i, a)); gl.linkProgram(p); const u = {}; const n = gl.getProgramParameter(p, gl.ACTIVE_UNIFORMS); for (let i = 0; i < n; i++) { const nm = gl.getActiveUniform(p, i).name; u[nm] = gl.getUniformLocation(p, nm); } return { p, u }; };
  const main = prog(VS, FS, ['p', 'n', 'c']), pts = prog(PVS, PFS, ['p', 'c', 's', 'h']);
  const buf = (data, target) => { const b = gl.createBuffer(); gl.bindBuffer(target || gl.ARRAY_BUFFER, b); gl.bufferData(target || gl.ARRAY_BUFFER, data, gl.STATIC_DRAW); return b; };
  const mesh = (pos, nrm, col, idx) => ({ p: buf(pos), n: buf(nrm), c: buf(col), i: buf(idx, gl.ELEMENT_ARRAY_BUFFER), count: idx.length });
  const flat = (verts, idx, color) => mesh(new Float32Array(verts), new Float32Array(verts.map((v, i) => i % 3 === 1 ? 1 : 0)), new Float32Array(verts.map((v, i) => color[i % 3])), new Uint16Array(idx));
  const floor = flat([-100, -.05, -100, 100, -.05, -100, 100, -.05, 100, -100, -.05, 100], [0, 2, 1, 0, 3, 2], [1, 1, 1]);
  const ringMesh = (() => { const v = [], ix = []; for (let i = 0; i <= 40; i++) { const a = i / 40 * Math.PI * 2; v.push(Math.cos(a), 0, Math.sin(a), Math.cos(a) * .86, 0, Math.sin(a) * .86); if (i < 40) { const k = i * 2; ix.push(k, k + 1, k + 2, k + 1, k + 3, k + 2); } } return flat(v, ix, [1, .45, .15]); })();

  const spec = JSON.parse(JSON.stringify(opts.spec || M.SPEC));
  let model, meshes = [], ctrl, mats = [], world = [], parts = Particles(), audio = Audio(spec), test, fz;
  const ui = { wire: false, mode: 'toon', outline: true, explode: 0, size: 1, speed: 1, paused: false, reduce: false, noNumbers: false, hidden: {}, cb: 'none', palette: 'Original', turntable: true, floor: true };
  const cam = { yaw: .45, pitch: .12, dist: 74, target: [0, 14.5, 0], shake: 0, punch: 0 };
  const PRESETS = { Front: [0, .04, 72], Side: [Math.PI / 2, .06, 72], Back: [Math.PI, .06, 72], 'Three quarter': [.62, .14, 74], Top: [0, 1.45, 80], 'Game camera': [Math.PI - .3, .52, 92] };
  const nums = [], ring = { t: 0, on: 0, r: 0 }, fps = { frames: new Float32Array(120), i: 0, avg: 60, worst: 0, low: 0, quality: 1 };
  let flash = 0, hitCount = 0, lastT = 0, raf = 0, dead = false, demo = null, clock = 0, emitT = 0, prevU = 0, lastState = '';

  function rebuild() {
    for (const m of meshes) for (const k of ['p', 'n', 'c', 'i']) gl.deleteBuffer(m[k]); // dispose: no leaks on rebuild
    const pal = Object.assign({}, spec.palette, PALETTES[ui.palette]); const s2 = Object.assign({}, spec, { palette: pal });
    model = M.build(s2); meshes = model.parts.map(p => mesh(p.geo.pos, p.geo.nrm, p.geo.col, p.geo.idx));
    ctrl = Controller(model, spec.personality);
    mats = model.parts.map(() => new Float32Array(16)); world = model.parts.map(() => new Float32Array(16));
    model.idx = {}; model.parts.forEach((p, i) => model.idx[p.name] = i);
    // export and tests always use the original palette
    const base = ui.palette === 'Original' ? model : M.build(spec);
    test = M.selfTest(base); test.model = base; fz = fuzz(base, spec.personality, 1000);
    test.rows.push({ name: 'State fuzz, 1000 random switches', ok: !fz.bad && fz.maxR < .6 && fz.maxT < 2.5 && fz.end === 'idle', info: fz.frames + ' frames, largest step ' + fz.maxR.toFixed(2) + ' rad / ' + fz.maxT.toFixed(2) + ' studs, ends ' + fz.end });
    test.rows.push({ name: 'Particle caps', ok: parts.N <= 400, info: 'pools of 24, ' + parts.N + ' max of 400' });
    test.ok = test.rows.every(r => r.ok);
  }
  const posOf = name => { const i = model.idx[name]; return i === undefined ? [0, 15, 0] : [world[i][12], world[i][13], world[i][14]]; };

  function setState(s, fromDemo) {
    if (!fromDemo) demo = null;
    audio.unlock(); ctrl.play(s); prevU = 0;
    if (s === 'alert') { audio.play('alert'); nums.push({ x: 4, y: 31, z: -6, t: 1.2, text: '!', c: '#ff7a1a', big: 1 }); }
    if (s === 'victory') { audio.play('jingle'); parts.emit('confetti', 0, 31, -3, 16, 24); }
    if (s === 'attack' || s === 'attack2') { audio.play('whine'); if (s === 'attack') { ring.on = 1; ring.t = 0; } }
    if (s === 'entrance') { audio.play('whine'); nums.push({ banner: 1, t: 3.2, text: model.spec.name.toUpperCase() }); }
    if (s === 'hit') doHit(); if (s === 'respawn') parts.clear();
    if (s === 'phase2' || s === 'phase3' || s === 'enrage') audio.play('roar');
    if (/^damage/.test(s)) { audio.play('clank'); parts.emit('shard', 0, 20, -5, 14, 4 * +s.slice(6)); parts.emit('spark', 0, 19, -5, 16, 12); }
  }
  function doHit() { flash = ui.reduce ? 0 : .085; cam.punch = ui.reduce ? 0 : 1; audio.play('clonk');
    const p = posOf('weak_core_1'); parts.emit('spark', p[0], p[1], p[2] - 1, 18, 16); parts.emit('star', p[0], p[1], p[2] - 1.5, 6, 3); parts.emit('shard', p[0], p[1], p[2] - 1, 12, 8);
    nums.push({ x: p[0] + (hitCount % 3 - 1) * 3, y: p[1] + 3, z: p[2] - 2, t: 1, text: String(120 + (hitCount * 37) % 80), c: '#fff' }); hitCount++; if (nums.length > 8) nums.shift(); }

  /* events that depend on animation time: footsteps, impacts, bursts */
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(1.2) || at(2.38))) { audio.play('step'); const f = posOf(at(1.2) ? 'foot_L' : 'foot_R'); parts.emit('dust', f[0], .6, f[2], 10, 8); if (!ui.reduce) cam.shake = Math.max(cam.shake, .35); }
    if (s === 'attack' && at(1.12)) { audio.play('stomp'); ring.on = 2; ring.t = 0; cam.shake = 1.3; parts.emit('dust', 0, .7, -12, 26, 24); parts.emit('shard', 0, 1, -13, 18, 16); parts.emit('star', 0, 2, -14, 8, 6); }
    if (s === 'attack2' && at(.95)) { audio.play('swoosh'); cam.shake = .6; } if (s === 'attack2' && at(1.15)) { const h = posOf('mitten_R'); parts.emit('star', h[0], h[1], h[2] - 2, 14, 8); parts.emit('spark', h[0], h[1], h[2] - 2, 20, 20); audio.play('clank'); }
    if ((s === 'death' || s === 'damage5') && at(1.0)) { audio.play('pop'); cam.shake = 1.2; parts.emit('shard', 0, 16, -2, 28, 24); parts.emit('smoke', 0, 12, 0, 12, 20); parts.emit('star', 0, 18, -5, 14, 10); if (s === 'death') parts.emit('coin', 0, 20, -3, 20, 24); }
    if (s === 'entrance' && at(1.7)) { audio.play('roar'); cam.shake = 1.2; parts.emit('dust', 0, .7, 0, 30, 24); }
    if (s === 'respawn' && at(1.0)) { audio.play('jingle'); parts.emit('star', 0, 15, -6, 14, 14); }
    if ((s === 'phase2' || s === 'phase3' || s === 'enrage') && at(.7)) { cam.shake = .9; parts.emit('spark', 0, 19, -6, 24, 24); }
    if (s === 'taunt' && (at(.6) || at(.9) || at(1.2))) audio.play('clonk');
    prevU = T;
  }
  function ambient(dt) {
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3 || ctrl.level >= 3; emitT = hot ? .16 : .38;
    for (const n of ['exhaust_pipe_L', 'exhaust_pipe_R']) { const i = model.idx[n], p = model.parts[i], w = world[i];
      const x = (p.bounds.min[0] + p.bounds.max[0]) / 2 - p.pivot[0], y = p.bounds.max[1] - p.pivot[1];
      parts.emit('smoke', w[0] * x + w[4] * y + w[12], w[1] * x + w[5] * y + w[13], w[2] * x + w[6] * y + w[14], 1.2, 1); }
    if (ctrl.state === 'idle' && Math.random() < .15) audio.play('psst');
    if (ctrl.level >= 2) parts.emit('spark', (Math.random() - .5) * 10, 16 + Math.random() * 6, -4.5, 9, ctrl.level * 2);
    if (ctrl.level >= 3) parts.emit('smoke', (Math.random() - .5) * 9, 18, 5, 1, 1);
    if (/^attack/.test(ctrl.state) && ctrl.t < .9) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - 1.5, 7, 6); }
  }

  const VP = new Float32Array(16), V = new Float32Array(16), PR = new Float32Array(16), eye = [0, 0, 0], tmp = new Float32Array(16), rootM = new Float32Array(16), I = new Float32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  const t3 = [0, 0, 0], r3 = [0, 0, 0], s3 = [1, 1, 1];
  function pose() {
    const a = ctrl.cur, ri = (ctrl.names.length - 1) * 9;
    t3[0] = a[ri]; t3[1] = a[ri + 1]; t3[2] = a[ri + 2]; r3[0] = a[ri + 3]; r3[1] = a[ri + 4]; r3[2] = a[ri + 5]; for (let k = 0; k < 3; k++) s3[k] = a[ri + 6 + k] * ui.size;
    mTRS(rootM, t3, r3, s3);
    model.parts.forEach((p, i) => { const o = i * 9, par = p.parent ? model.idx[p.parent] : -1, base = p.parent ? model.parts[par].pivot : [0, 0, 0];
      for (let k = 0; k < 3; k++) { t3[k] = p.pivot[k] - base[k] + a[o + k]; r3[k] = a[o + 3 + k]; s3[k] = a[o + 6 + k]; }
      if (ui.explode) { const c = [0, 1, 2].map(k => (p.bounds.min[k] + p.bounds.max[k]) / 2); t3[0] += c[0] * ui.explode * .35; t3[1] += (c[1] - 15) * ui.explode * .25; t3[2] += c[2] * ui.explode * .8; }
      mTRS(mats[i], t3, r3, s3); mMul(world[i], par < 0 ? rootM : world[par], mats[i]); });
  }
  function drawMesh(m, matrix) {
    gl.uniformMatrix4fv(main.u.m, false, matrix);
    [m.p, m.n, m.c].forEach((b, i) => { gl.bindBuffer(gl.ARRAY_BUFFER, b); gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, 3, gl.FLOAT, false, 0, 0); });
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, m.i);
    gl.drawElements(ui.wire && !m.solid ? gl.LINES : gl.TRIANGLES, m.count, gl.UNSIGNED_SHORT, 0);
  }
  const MODES = { toon: 0, silhouette: 1, normals: 2, flat: 3 };
  function render(view, noFloor, mode) {
    const w = gl.drawingBufferWidth, h = gl.drawingBufferHeight;
    gl.viewport(0, 0, w, h); gl.clearColor(0, 0, 0, 0); if (mode === 'silhouette') gl.clearColor(1, 1, 1, 1); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    const c = view || cam, asp = w / h, dist = c.dist * ui.size * (asp < 1 ? 1 / Math.max(asp, .55) : 1) * (1 - cam.punch * .035), sh = view || ui.reduce ? 0 : cam.shake * .5;
    const tg = [c.target[0] + (Math.random() - .5) * sh, c.target[1] * ui.size + (Math.random() - .5) * sh, c.target[2]];
    // yaw 0 looks at the front, so the camera sits on the -Z side
    eye[0] = tg[0] + Math.sin(c.yaw) * Math.cos(c.pitch) * dist; eye[1] = tg[1] + Math.sin(c.pitch) * dist; eye[2] = tg[2] - Math.cos(c.yaw) * Math.cos(c.pitch) * dist;
    mPersp(PR, .5, asp, 1, 400); mLook(V, eye, tg); mMul(VP, PR, V);
    gl.enable(gl.DEPTH_TEST); gl.disable(gl.BLEND); gl.useProgram(main.p); gl.disableVertexAttribArray(3);
    gl.uniformMatrix4fv(main.u.vp, false, VP); gl.uniform3fv(main.u.eye, eye);
    // light follows the camera a little so the silhouette stays readable from every side
    const ly = c.yaw - .6; gl.uniform3f(main.u.light, Math.sin(ly) * .6, .66, -Math.cos(ly) * .6);
    gl.uniformMatrix3fv(main.u.cb, false, CB[ui.cb]); gl.uniform1f(main.u.outline, 0); gl.uniform1f(main.u.flash, 0); gl.uniform1f(main.u.alpha, 1); gl.uniform1f(main.u.glow, 0);
    const md = MODES[mode];
    if (ui.floor && !noFloor && md === 0) { gl.uniform1f(main.u.mode, 5); floor.solid = 1; drawMesh(floor, I); }
    const pulse = Math.sin(clock * 3) + (/^attack|enrage/.test(ctrl.state) ? 1.5 : 0);
    gl.uniform1f(main.u.pulse, pulse);
    const passes = ui.outline && md === 0 && !ui.wire ? 2 : 1;
    for (let pass = 0; pass < passes; pass++) {
      const line = pass === 1; if (line) { gl.enable(gl.CULL_FACE); gl.cullFace(gl.FRONT); gl.uniform1f(main.u.outline, ui.contrast ? .24 : .09); }
      model.parts.forEach((p, i) => { if (ui.hidden[p.name]) return; if (line && /rivets|shine|pupil|bolt/.test(p.name)) return;
        gl.uniform1f(main.u.mode, line ? 4 : md); gl.uniform3f(main.u.tint, .16, .1, .12); gl.uniform1f(main.u.glow, p.glow ? 1 : 0); gl.uniform1f(main.u.flash, !line && flash > 0 && md === 0 ? .8 : 0);
        drawMesh(meshes[i], world[i]); });
      gl.disable(gl.CULL_FACE);
    }
    gl.uniform1f(main.u.outline, 0); gl.uniform1f(main.u.flash, 0); gl.uniform1f(main.u.glow, 0);
    if (ring.on && !view && md === 0) { const tele = ring.on === 1, r = tele ? 4 + sm(ring.t / 1.1) * 7 : 6 + ring.t * 34;
      tmp.set(I); tmp[0] = r; tmp[10] = r; tmp[13] = .15; tmp[14] = -11;
      gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.uniform1f(main.u.mode, 3); gl.uniform1f(main.u.alpha, tele ? .55 + .3 * Math.sin(ring.t * 18) : Math.max(0, 1 - ring.t * 1.8)); ringMesh.solid = 1; drawMesh(ringMesh, tmp); }
    if (md === 0 && !view) drawParticles(h);
    return { w, h };
  }
  const sm = x => { x = clamp(x, 0, 1); return x * x * (3 - 2 * x); };
  const pbuf = gl.createBuffer(), glowData = new Float32Array(8 * 8);
  function drawParticles(h) {
    gl.useProgram(pts.p); gl.uniformMatrix4fv(pts.u.vp, false, VP); gl.uniform1f(pts.u.px, h / (2 * Math.tan(.25)));
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.depthMask(false);
    const draw = (data, n) => { gl.bindBuffer(gl.ARRAY_BUFFER, pbuf); gl.bufferData(gl.ARRAY_BUFFER, data, gl.DYNAMIC_DRAW);
      [[0, 3, 0], [1, 3, 12], [2, 1, 24], [3, 1, 28]].forEach(([i, s, o]) => { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, s, gl.FLOAT, false, 32, o); }); gl.drawArrays(gl.POINTS, 0, n); };
    // fake bloom: one additive sprite in front of each glow part
    let g = 0; model.parts.forEach((p, i) => { if (!p.glow || !/weak_core|mitten_core/.test(p.name) || ui.hidden[p.name] || g > 7) return; const w = world[i], x = w[12], y = w[13], z = w[14] + (p.name === 'weak_core_2' ? .9 : -.9), c = srgb(p.hex);
      glowData.set([x, y, z, c[0], c[1], c[2], (p.name === 'weak_core_1' ? 3.4 : 2.0) * ui.size * (1 + .08 * Math.sin(clock * 3)), 3], g * 8); g++; });
    gl.blendFunc(gl.ONE, gl.ONE); draw(glowData, g); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); draw(parts.data, parts.N);
    gl.depthMask(true); gl.disableVertexAttribArray(3);
  }
  function drawOverlay(dt) {
    const x = overlay.getContext('2d'), w = overlay.width, h = overlay.height; x.clearRect(0, 0, w, h);
    for (let i = nums.length - 1; i >= 0; i--) { const n = nums[i]; n.t -= dt; if (n.t <= 0) { nums.splice(i, 1); continue; }
      x.textAlign = 'center'; x.lineJoin = 'round'; x.strokeStyle = '#2a1a20'; x.globalAlpha = Math.min(1, n.t * 3);
      if (n.banner) { const s = Math.round(w / 14); x.fillStyle = 'rgba(42,26,32,.82)'; x.fillRect(0, h * .08, w, s * 1.7); x.font = '900 ' + s + 'px system-ui,sans-serif'; x.fillStyle = '#ffd34d'; x.fillText(n.text, w / 2, h * .08 + s * 1.2); }
      else if (!ui.noNumbers || n.big) { n.y += dt * 5; const px = VP[0] * n.x + VP[4] * n.y + VP[8] * n.z + VP[12], py = VP[1] * n.x + VP[5] * n.y + VP[9] * n.z + VP[13], pw = VP[3] * n.x + VP[7] * n.y + VP[11] * n.z + VP[15];
        if (pw > 0) { const s = Math.round(h / (n.big ? 9 : 19)); x.font = '900 ' + s + 'px system-ui,sans-serif'; x.lineWidth = s / 5; const sx = (px / pw * .5 + .5) * w, sy = (.5 - py / pw * .5) * h; x.strokeText(n.text, sx, sy); x.fillStyle = n.c; x.fillText(n.text, sx, sy); } }
      x.globalAlpha = 1; }
  }
  function resize() { const dpr = Math.min(G.devicePixelRatio || 1, ('ontouchstart' in G) ? 1.5 : 2) * fps.quality, w = Math.round(canvas.clientWidth * dpr), h = Math.round(canvas.clientHeight * dpr);
    if (w && h && (canvas.width !== w || canvas.height !== h)) { canvas.width = w; canvas.height = h; overlay.width = w; overlay.height = h; } }

  const DEMO = ['entrance', 'idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'damage2', 'damage3', 'damage4', 'phase2', 'phase3', 'enrage', 'stun', 'stunned', 'taunt', 'victory', 'death', 'respawn'];
  function tick(dt) {
    clock += dt; resize();
    if (!ui.paused) {
      const step = dt * ui.speed * spec.personality.speed;
      if (demo) { demo.t -= dt; if (demo.t <= 0) { demo.i = (demo.i + 1) % DEMO.length; const s = DEMO[demo.i]; setState(s, true); demo.t = Math.max(STATES[s].d, 2.2) + .4; } }
      ctrl.step(step); events(); parts.reduce = ui.reduce; parts.step(step);
      if (ring.on) { ring.t += step; if (ring.on === 2 && ring.t > .6 || ring.on === 1 && ring.t > 1.4) ring.on = 0; }
    }
    flash -= dt; cam.shake = Math.max(0, cam.shake - dt * 3); cam.punch = Math.max(0, cam.punch - dt * 5);
    if (ui.turntable && !drag) cam.yaw += dt * .12;
    audio.vol = clamp(74 / cam.dist, .5, 1.2); // farther camera, quieter titan
    pose(); if (!ui.paused) ambient(dt);
    render(null, false, ui.mode); drawOverlay(dt);
  }
  function loop(t) {
    if (dead) return; raf = requestAnimationFrame(loop);
    if (document.hidden) { lastT = 0; return; }
    const raw = lastT ? (t - lastT) / 1000 : 1 / 60; lastT = t;
    fps.frames[fps.i++ % 120] = raw * 1000;
    if (fps.i % 30 === 0) { let s = 0, mx = 0, n = Math.min(fps.i, 120); for (let i = 0; i < n; i++) { s += fps.frames[i]; mx = Math.max(mx, fps.frames[i]); } fps.avg = 1000 / (s / n); fps.worst = mx;
      fps.low = fps.avg < 45 ? fps.low + 1 : 0; if (fps.low >= 6) { if (!ui.reduce && !fps.stage) { ui.reduce = true; fps.stage = 1; } else fps.quality = Math.max(.6, fps.quality - .2); fps.low = 0; } }
    tick(Math.min(raw, .05));
  }

  /* ---------- camera input on the canvas only ---------- */
  let drag = null, pinch = 0; const touches = new Map();
  const on = (el, ev, fn, o) => el.addEventListener(ev, fn, o);
  canvas.style.touchAction = 'none'; canvas.tabIndex = 0;
  on(canvas, 'pointerdown', e => { audio.unlock(); touches.set(e.pointerId, e); canvas.setPointerCapture(e.pointerId); drag = { x: e.clientX, y: e.clientY, moved: 0 }; canvas.focus({ preventScroll: true }); });
  on(canvas, 'pointermove', e => { if (!touches.has(e.pointerId)) return; touches.set(e.pointerId, e);
    if (touches.size === 2) { const [a, b] = [...touches.values()], d = Math.hypot(a.clientX - b.clientX, a.clientY - b.clientY); if (pinch) cam.dist = clamp(cam.dist * pinch / d, 40, 140); pinch = d; return; }
    const dx = e.clientX - drag.x, dy = e.clientY - drag.y; drag.x = e.clientX; drag.y = e.clientY; drag.moved += Math.abs(dx) + Math.abs(dy); cam.yaw += dx * .008; cam.pitch = clamp(cam.pitch + dy * .006, -.05, 1.45); });
  const up = e => { touches.delete(e.pointerId); pinch = 0; if (drag && drag.moved < 6 && e.type === 'pointerup') { if (ctrl.state === 'death') setState('respawn'); else setState('hit'); } drag = null; };
  on(canvas, 'pointerup', up); on(canvas, 'pointercancel', up);
  on(canvas, 'wheel', e => { e.preventDefault(); cam.dist = clamp(cam.dist * (1 + e.deltaY * .001), 40, 140); }, { passive: false });
  const KEYS = ['idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'death', 'victory'];
  on(canvas, 'keydown', e => { if (e.key >= '1' && e.key <= '9') setState(KEYS[e.key - 1]); else if (e.key === ' ') { ui.paused = !ui.paused; e.preventDefault(); } else if (e.key === 'r') api.reset(); else if (e.key === 'm') audio.mute(!audio.muted); });
  on(document, 'visibilitychange', () => { if (document.hidden) audio.mute(true), api.autoMuted = true; else if (api.autoMuted) { audio.mute(false); api.autoMuted = false; } });

  /* ---------- pictures ---------- */
  const shot = (view, mode, floorOff) => { pose(); render(view, floorOff, mode); const c = document.createElement('canvas'); c.width = canvas.width; c.height = canvas.height; c.getContext('2d').drawImage(canvas, 0, 0); return c; };
  const viewOf = name => { const p = PRESETS[name]; return { yaw: p[0], pitch: p[1], dist: p[2], target: [0, 14.8, 0] }; };
  function thumb(size, mode) { const c = document.createElement('canvas'); c.width = c.height = size; const sw = canvas.width, sh = canvas.height, o = ui.outline; canvas.width = canvas.height = size * 4; ui.outline = mode !== 'silhouette';
    const s = shot(viewOf('Front'), mode || 'toon', true); canvas.width = sw; canvas.height = sh; ui.outline = o;
    const x = c.getContext('2d'); x.fillStyle = mode === 'silhouette' ? '#fff' : '#9fd8ff'; x.fillRect(0, 0, size, size); x.imageSmoothingQuality = 'high'; x.drawImage(s, 0, 0, size, size); return c; }
  function contactSheet() { const c = document.createElement('canvas'); c.width = 1500; c.height = 1000; const x = c.getContext('2d'); x.fillStyle = '#cfeaff'; x.fillRect(0, 0, 1500, 1000);
    const sw = canvas.width, sh = canvas.height; canvas.width = canvas.height = 500;
    ['Front', 'Side', 'Back', 'Three quarter', 'Top'].forEach((n, i) => { x.drawImage(shot(viewOf(n), 'toon', true), (i % 3) * 500, Math.floor(i / 3) * 500); x.fillStyle = '#2a1a20'; x.font = '700 24px system-ui'; x.fillText(n, (i % 3) * 500 + 16, Math.floor(i / 3) * 500 + 34); });
    canvas.width = sw; canvas.height = sh; x.drawImage(thumb(64, 'silhouette'), 1180, 640); x.drawImage(thumb(32, 'silhouette'), 1300, 656); x.drawImage(thumb(64), 1180, 760); x.drawImage(thumb(32), 1300, 776);
    x.fillStyle = '#2a1a20'; x.fillText('64 px and 32 px', 1180, 620); return c; }

  /* ---------- files ---------- */
  function zip(files) { // stored zip, because the artifact download prompt does not accept .glb
    const crcT = new Uint32Array(256).map((_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xEDB88320 ^ (n >>> 1) : n >>> 1; return n >>> 0; });
    const crc = d => { let c = -1; for (let i = 0; i < d.length; i++) c = crcT[(c ^ d[i]) & 255] ^ (c >>> 8); return (c ^ -1) >>> 0; };
    const enc = new TextEncoder(), out = [], cen = []; let off = 0;
    for (const [name, data] of files) { const n = enc.encode(name), c = crc(data), h = new DataView(new ArrayBuffer(30)), e = new DataView(new ArrayBuffer(46));
      h.setUint32(0, 0x04034b50, true); h.setUint16(4, 20, true); h.setUint32(14, c, true); h.setUint32(18, data.length, true); h.setUint32(22, data.length, true); h.setUint16(26, n.length, true);
      e.setUint32(0, 0x02014b50, true); e.setUint16(4, 20, true); e.setUint16(6, 20, true); e.setUint32(16, c, true); e.setUint32(20, data.length, true); e.setUint32(24, data.length, true); e.setUint16(28, n.length, true); e.setUint32(42, off, true);
      out.push(new Uint8Array(h.buffer), n, data); cen.push(new Uint8Array(e.buffer), n); off += 30 + n.length + data.length; }
    const cl = cen.reduce((s, a) => s + a.length, 0), end = new DataView(new ArrayBuffer(22)); end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true); end.setUint32(12, cl, true); end.setUint32(16, off, true);
    return new Blob([...out, ...cen, new Uint8Array(end.buffer)], { type: 'application/zip' }); }
  async function save(filename, blob) {
    try { const dl = G.claude && G.claude.use ? await G.claude.use('downloads') : null;
      if (dl) { await dl.save({ filename, data: blob }); return filename + ' saved'; }
      const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = filename; a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 4000); return filename + ' sent to the browser downloads';
    } catch (e) { return 'Not saved: ' + (e.code || e.message); } }
  const png = c => new Promise(r => c.toBlob(r, 'image/png'));
  function obj(p) { const g = p.geo; let s = '# ' + p.name + '\no ' + p.name + '\n'; for (let i = 0; i < g.pos.length; i += 3) s += 'v ' + [0, 1, 2].map(k => (g.pos[i + k] + p.pivot[k]).toFixed(4)).join(' ') + ' ' + [0, 1, 2].map(k => g.col[i + k].toFixed(3)).join(' ') + '\n';
    for (let i = 0; i < g.idx.length; i += 3) s += 'f ' + (g.idx[i] + 1) + ' ' + (g.idx[i + 1] + 1) + ' ' + (g.idx[i + 2] + 1) + '\n'; return s; }

  const api = {
    ui, cam, audio, parts, fps, PRESETS: Object.keys(PRESETS), PALETTES: Object.keys(PALETTES), STATES: Object.keys(STATES), spec,
    get model() { return model; }, get test() { return test; }, get state() { return ctrl.state; }, get fuzz() { return fz; }, get demo() { return !!demo; }, get drawn() { return model.parts.reduce((s, p) => s + p.triCount, 0); },
    setState, tick, rebuild, thumb, contactSheet,
    autoDemo() { audio.unlock(); demo = demo ? null : { i: -1, t: 0 }; },
    preset(n) { const p = PRESETS[n]; cam.yaw = p[0]; cam.pitch = p[1]; cam.dist = p[2]; ui.turntable = false; },
    palette(n) { ui.palette = n; rebuild(); },
    applySpec(text) { try { const s = JSON.parse(text); const old = Object.assign({}, spec); Object.assign(spec, s); try { rebuild(); } catch (e) { Object.assign(spec, old); rebuild(); return 'Could not build: ' + e.message; } return 'Rebuilt'; } catch (e) { return 'JSON error: ' + e.message; } },
    reset() { demo = null; parts.clear(); nums.length = 0; ring.on = 0; ctrl.level = 0; ctrl.phase = 1; ctrl.play('idle'); Object.assign(cam, { yaw: .45, pitch: .12, dist: 74 }); ui.explode = 0; ui.size = 1; ui.hidden = {}; ui.mode = 'toon'; ui.wire = false; ui.turntable = true; ui.paused = false; },
    randomPersonality() { const r = () => +(0.6 + Math.random() * .9).toFixed(2); Object.assign(spec.personality, { speed: r(), bounce: r(), anticipation: r(), overshoot: r() }); },
    screenshot: async () => { const o = ui.floor; const c = shot(null, ui.mode, true); ui.floor = o; return save(model.spec.id + '.png', await png(c)); },
    sheet: async () => save(model.spec.id + '_sheet.png', await png(contactSheet())),
    downloadGLB: async () => { if (!test.ok) return 'Download is blocked while a Spec check line fails'; const m = test.model, enc = new TextEncoder(), id = m.spec.id;
      return save(id + '_export.zip', zip([[id + '.glb', test.bytes], [id + '_spielnamen.glb', M.glb(m, true)], [id + '_manifest.json', enc.encode(JSON.stringify(M.manifest(m, test), null, 1))]])); },
    downloadOBJ: async () => save(model.spec.id + '_obj_parts.zip', zip(test.model.parts.map(p => [p.name + '.obj', new TextEncoder().encode(obj(p))]))),
    manifestText: () => JSON.stringify(M.manifest(test.model, test), null, 1),
    perf: () => { const keep = ctrl.state; setState('death'); let worst = 0, peak = 0, sum = 0; for (let i = 0; i < 180; i++) { const a = performance.now(); tick(1 / 60); gl.finish(); const d = performance.now() - a; sum += d; worst = Math.max(worst, d); peak = Math.max(peak, parts.count); } setState(keep === 'death' ? 'idle' : keep); return { avgMs: sum / 180, worstMs: worst, peak }; },
    dispose() { dead = true; cancelAnimationFrame(raf); audio.dispose(); }
  };
  rebuild(); raf = requestAnimationFrame(loop);
  return api;
}
G.MK = { createApp, Controller, fuzz, PALETTES };
})(window);
