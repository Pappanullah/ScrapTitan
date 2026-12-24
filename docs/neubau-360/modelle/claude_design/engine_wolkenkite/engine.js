window.MK_REVIEW = [
{ title: 'What was built (run A and run B)', text: `97 named parts, 7770 of 8000 triangles, 24 x 30 x 14 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, state machine with cross fades, pooled particles, synthesised sound, spec check.
Triangles per part are listed in the Parts tab.` },
{ title: 'Three biggest deviations from the reference', text: `1. Surface: the reference has drawn wicker weave, glossy highlights on the cloth, hundreds of rivets and curved colour stripes. The model has flat colour areas, 32 weave blocks and straight stripes.
2. Face: the reference face is one large smooth cream mask with soft eyes. The model face is smaller, partly under the gold head shell, and the eyes read like goggles.
3. Tail: the reference ribbons are long, wide S shapes spread sideways with clear flags. The model ribbons are shorter, narrower, overlapping and sweep backwards.
Also: eyes are yellow (FFF0A0) only as a thin ring around a blue iris; the back has its own pod with two exhaust pipes instead of one chimney; depth is 14 studs from the side view, not the 24 in the brief.` },
{ title: 'Flaws seen in renders: fixed and open', text: `Fixed and rendered again:
1. Square propeller paddles are now rounded blades.
2. The cream face sank into the head.
3. Heavy eye rings.
4. Faceted head and face.
5. Ribbons were thin lines.
6. Weave blocks stuck out past the basket.
7. Oversized edge plates on the kite frame.
8. Ribbons hung on a frame plate and would have fallen off with it.
9. A hit during a falling plate made the plate teleport.
Still open:
10. Orange ribbon looks brown where it turns away from the light.
11. Flags, bells and string overlap from the front.
12. From the exact side the kite is a plain gold bar.
13. In death and damage 5 the tail can dip into the floor.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow hover with turning propellers and waving ribbons.
walk: a swaying two step hover with rolling wheels.
alert: a small jump with wide eyes and an exclamation mark.
attack: rear back and rise, then slam down toward the player.
attack2: the whole kite whirls once like a saw.
hit: short push back with sparks and a number.
stun: a wobbling head and half closed eyes.
stunned: sinks and hangs with a drooping tail.
death: shake, plates fall, the kite drops, shrinks, then respawns.
respawn: pops back with a small overshoot.
victory: two hops and one turn with confetti.
taunt: rocks side to side and claps its arms.
entrance: drops from the sky and flares under a name banner.
phase2: the chest hatch opens.
phase3: two frame edges and the basket bottom break off.
enrage: fast shaking, fast propellers, dense smoke.
damage1 to damage5: crown, basket bottom, frame edges and belts fall off one group after another.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 97 parts are many for a game; the game should weld rivets and decals to their parent.
3. It reads as cute and light, not heavy and massive as the brief asks.
4. No projectile with a trail; both attacks are body attacks.
5. No frame time graph, no roster view, no boss scale toggle, colour variants only as four palettes.
6. Not tested on a phone, not imported into Roblox, not seen in the game.` },
{ title: 'Next ideas', text: `1. A wind gust projectile thrown by the propellers.
2. Longer two bend ribbons that drag behind while walking.
3. Curved colour stripes on the cloth.
4. Torn cloth panels in damage 4 and 5.
5. Pupils that follow the player.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, dims, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: movements per state; part_test.js: the REQUIRED list.
4. python make.py, node export.js to a folder, every line PASS.
5. node build.js to make the page.` }
];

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
function bev(w, h, d, b, taperTop) { // chamfered box, 44 triangles; small ones stay plain
  if (!taperTop && Math.max(w, h, d) < 1.95) return box(w, h, d);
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
  if (n > 8) n = Math.max(8, Math.round(n * .7));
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
  if (n > 9) n = Math.max(9, Math.round(n * .66));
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
function washerX(r0, r1, d, n) { return washer(r0, r1, d, n).map(t => t.map(v => [v[2], v[1], -v[0]])); }
/* ---------- builder ----------
   Reference mapping: front view of ref_01, 1 studs = 42.7 px of the 3x crop. Screen right is -X. */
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
function ribbon(path, w, th) { // flat band following a path, widths across X
  const T = [], R = path.map(p => [[p[0] - w / 2, p[1], p[2] - th / 2], [p[0] + w / 2, p[1], p[2] - th / 2], [p[0] + w / 2, p[1], p[2] + th / 2], [p[0] - w / 2, p[1], p[2] + th / 2]]);
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < 4; k++) { const l = (k + 1) % 4; T.push(...orient(quad(R[i][k], R[i][l], R[i + 1][l], R[i + 1][k]), c)); } }
  T.push(...orient(quad(...R[0]), path[1]), ...orient(quad(...R[path.length - 1]), path[path.length - 2]));
  return T;
}
function bez(a, b, c, d, n) { return Array.from({ length: n + 1 }, (_, i) => { const t = i / n, u = 1 - t;
  return [0, 1, 2].map(k => u * u * u * a[k] + 3 * u * u * t * b[k] + 3 * u * t * t * c[k] + t * t * t * d[k]); }); }

function build(spec) {
  const C = spec.palette, G0 = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // face towards -Z
  const dot4 = (p, z, x, y, r) => p.add(rivet([x + (rand() - .5) * .06, y + (rand() - .5) * .06, z], [0, 0, z < 0 ? -1 : 1], r));

  const D = spec.dims, KY = D.kiteY, TOP = [0, D.kiteTop], BOT = [0, D.kiteBottom], W = D.kiteHalf;
  const CEN = [0, KY];
  const mid = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t];
  const BZ = D.basketZ, BY = D.basketY;

  /* ---- basket (body) ---- */
  const body = P('body', null, C.brass, [0, BY, BZ]);
  const prof = [[1.9, -3.3], [2.7, -2.9], [3.25, -2.0], [3.55, -.8], [3.6, .4], [3.45, 1.5], [3.25, 2.2]];
  body.add(lathe(prof, 20, .95), [0, BY, BZ]).add(cyl(.5, .5, 2.4, 6), [0, BY, -1.2], [-X, 0, 0]);
  const radAt = y => { for (let i = 0; i < prof.length - 1; i++) if (y <= prof[i + 1][1]) return prof[i][0] + (prof[i + 1][0] - prof[i][0]) * (y - prof[i][1]) / (prof[i + 1][1] - prof[i][1]); return prof[prof.length - 1][0]; };
  const weave = P('basket_weave', 'body', C.goldLight, [0, BY, BZ]);
  [-2.35, -1.55, .15, .95, 1.7].forEach((y, row) => { const r = radAt(y) - .06;
    for (let i = 0; i < 8; i++) { const a = -X + (i - 3.75 + (row % 2) * .5) * .36; // bricks on the visible front half
      if (Math.abs(a + X) < .5 && Math.abs(y) < 1.6) continue; // hidden behind the gear hatch
      weave.add(box(.95, .52, .24), [Math.cos(a) * r, BY + y, BZ + Math.sin(a) * r * .95], [0, -a - X, 0]); } });
  P('basket_hole', 'body', C.dark, [0, BY + 2.2, BZ]).add(lathe([[2.9, -.1], [2.9, .12]], 20, .95), [0, BY + 2.25, BZ]);
  const rim = P('armor_plate_5', 'body', C.gold, [0, BY + 2.6, BZ]);
  rim.add(washerY(2.9, 3.7, .95, 26, .95), [0, BY + 2.65, BZ]);
  P('armor_plate_6', 'body', C.copper, [0, BY - .7, BZ]).add(washerY(3.3, 3.78, .65, 26, .95), [0, BY - .7, BZ]);
  P('armor_plate_8', 'body', C.gold, [0, BY - 3.1, BZ]).add(lathe([[.7, -.75], [1.7, -.45], [2.15, .05], [2.0, .25]], 18, .95), [0, BY - 3.2, BZ]);
  const rr = P('rim_rivets', 'armor_plate_5', C.rivet, [0, BY + 2.6, BZ]);
  for (let i = 0; i < 9; i++) { const a = -X + (i - 4) * .34, n = [Math.cos(a), 0, Math.sin(a) * .95]; rr.add(rivet([n[0] * 3.68, BY + 2.65, BZ + n[2] * 3.68], norm(n), .26)); }

  /* ---- hatch on the front with the chest core ---- */
  const fz = BZ - 3.55, cy = BY + D.coreDy;
  P('hatch_gears', 'body', C.copper, [0, cy, fz + .2]).add(gear(1.25, .95, .25, 10), [0, cy, fz + .22]).add(disc(.45, .45, .2, 8), [0, cy, fz + .05]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const door = P('hatch_door_' + n, 'body', C.gold, [s * 1.9, cy, fz - .2]);
    const teeth = 10, a0 = s < 0 ? X : -X, pt = (r, a) => [s * 0 + Math.cos(a) * r, cy + Math.sin(a) * r];
    for (let i = 0; i < 6; i++) { const a = a0 + i * Math.PI / 6, b = a + Math.PI / 6;
      door.add(prism([pt(1.12, a), pt(1.85, a), pt(1.85, b), pt(1.12, b)], fz - .5, fz + .05)); }
    for (let i = 0; i < teeth / 2; i++) { const a = a0 + (i + .5) * Math.PI / 5;
      door.add(box(.62, .55, .5), [Math.cos(a) * 2.02, cy + Math.sin(a) * 2.02, fz - .22], [0, 0, a - X]); }
    P('hatch_pin_' + n, 'hatch_door_' + n, C.rivet, [s * 1.5, cy, fz - .55]).add(rivet([s * 1.5, cy + .55, fz - .5], [0, 0, -1], .22)).add(rivet([s * 1.5, cy - .55, fz - .5], [0, 0, -1], .22));
  }
  P('weak_core_1', 'body', G0.core, [0, cy, fz - .3], true).add(disc(1.16, .85, .75, 16), [0, cy, fz - .42]);

  /* ---- neck and head ---- */
  const HY = D.headY, HZ = D.headZ, HR = D.headR;
  P('neck', 'body', C.dark, [0, BY + 2.4, HZ]).add(cyl(1.05, .95, 1.3, 10), [0, BY + 3.0, HZ]).add(cyl(1.35, 1.35, .35, 10), [0, BY + 2.6, HZ]);
  P('head', 'neck', C.gold, [0, HY - HR + .2, HZ]).add(sphereish(HR, HR * .97, HR * .93, 20, 10, -.93, .72), [0, HY, HZ]);
  P('armor_plate_7', 'head', C.goldLight, [0, HY + HR * .7, HZ]).add(sphereish(HR, HR * .97, HR * .93, 20, 3, .72, .995), [0, HY, HZ]);
  P('head_trim', 'head', C.copper, [0, HY + HR * .7, HZ]).add(washerY(HR * .66, HR * .74, .3, 20, .93), [0, HY + HR * .7, HZ]).add(bev(.3, 1.2, .25, .06), [0, HY + HR * .83, HZ - HR * .68], [-.75, 0, 0]);
  const fzH = HZ - HR * .93;
  const face = P('face_plate', 'head', C.cream, [0, HY, fzH]);
  face.add(sphereish(2.66, 2.05, 1.2, 18, 9), [0, HY + .02, fzH + .32]);
  P('jaw', 'face_plate', C.creamShade, [0, HY - 1.45, fzH + .4]).add(bev(4.1, 1.05, 1.4, .4, 1.1), [0, HY - 2.02, fzH + .05]);
  P('mouth', 'face_plate', C.pupil, [0, HY - 1.42, fzH - .3]).add(tube([[-1.55, HY - 1.3, fzH - .42], [-.8, HY - 1.48, fzH - .74], [0, HY - 1.55, fzH - .86], [.8, HY - 1.48, fzH - .74], [1.55, HY - 1.3, fzH - .42]], .13, 5));
  const ez = fzH - .86, ey = HY + .12;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * D.eyeX;
    P('eye_ring_' + n, 'head', C.pupil, [ex, ey, ez]).add(washer(.86, .98, .46, 18), [ex, ey, ez - .02]);
    P('eye_' + n, 'head', G0.eye, [ex, ey, ez], true).add(disc(.9, .83, .45, 18), [ex, ey, ez]);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [ex, ey, ez - .3]).add(disc(.71, .66, .2, 16), [ex, ey - .04, ez - .28]);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .45]).add(disc(.45, .4, .18, 12), [ex, ey - .08, ez - .42]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .55]).add(disc(.2, .17, .16, 8), [ex - s * .24, ey + .22, ez - .52]);
    P('eyelid_' + n, 'head', C.goldLight, [ex, ey + 1.1, ez - .2]).add(tube([[ex - .72, ey + 1.18, ez + .1], [ex, ey + 1.46, ez - .02], [ex + .72, ey + 1.18, ez + .1]], .16, 4));
    P('ear_' + n, 'head', C.brass, [s * HR, HY - .2, HZ]).add(cyl(1.05, 1.05, .7, 14), [s * (HR + .15), HY - .25, HZ], [0, 0, X]).add(washerX(.45, .78, .3, 14), [s * (HR + .6), HY - .25, HZ]);
    P('ear_lamp_' + n, 'ear_' + n, G0.core, [s * (HR + .5), HY - .25, HZ], true).add(cyl(.5, .5, .35, 10), [s * (HR + .65), HY - .25, HZ], [0, 0, X]);
  }
  const hriv = P('head_rivets', 'head', C.rivet, [0, HY + HR * .55, HZ - HR * .6]);
  for (const a of [-.95, -.5, .5, .95]) { const n = norm([Math.sin(a) * .9, .55, -Math.cos(a) * .9]); hriv.add(rivet([n[0] * HR, HY + n[1] * HR * .97, HZ + n[2] * HR * .93], n, .2)); }
  P('antenna', 'armor_plate_7', C.brass, [0, HY + HR * .95, HZ]).add(cyl(.75, .5, .4, 10), [0, HY + HR + .02, HZ]).add(cyl(.17, .17, 1.3, 6), [0, HY + HR + .7, HZ]);
  P('antenna_ball', 'antenna', C.gold, [0, HY + HR + 1.3, HZ]).add(sphereish(.5, .5, .5, 10, 6), [0, HY + HR + 1.45, HZ]);

  /* ---- kite: struts, panels, frame ---- */
  const hub = P('kite_cross', 'body', C.gold, [0, KY, 0]);
  const strut = (p, a, b, w, z) => p.add(beam([a[0], a[1], 0], [b[0], b[1], 0], w, z, .18));
  const L = [W, KY], R = [-W, KY]; // L is the viewer's left
  const EUL = mid(L, TOP, .5), EUR = mid(R, TOP, .5), ELL = mid(L, BOT, .5), ELR = mid(R, BOT, .5);
  strut(hub, TOP, BOT, 1.0, .9); strut(hub, L, R, .95, .96); strut(hub, CEN, EUL, .7, .76); strut(hub, CEN, EUR, .7, .76); strut(hub, CEN, ELL, .7, .7); strut(hub, CEN, ELR, .7, .7);
  const panel = {};
  for (const [name, hex] of [['kite_red', C.red], ['kite_orange', C.orange], ['kite_yellow', C.yellow], ['kite_green', C.green], ['kite_blue', C.blue], ['kite_pink', C.pink], ['kite_purple', C.purple]]) panel[name] = P(name, 'kite_cross', hex, [0, KY, 0]);
  const Z = .2;
  const ang = (name, a, b, t0, t1) => panel[name].add(prism([CEN, mid(a, b, t0), mid(a, b, t1)], -Z, Z)); // slice towards the edge a..b
  const band = (name, a, b, f0, f1) => panel[name].add(prism(f0 ? [mid(CEN, a, f0), mid(CEN, a, f1), mid(CEN, b, f1), mid(CEN, b, f0)] : [CEN, mid(CEN, a, f1), mid(CEN, b, f1)], -Z, Z));
  for (const [E, side, mir] of [[EUL, L, 0], [EUR, R, 1]]) {
    ang(mir ? 'kite_orange' : 'kite_red', TOP, E, 0, .5); ang('kite_yellow', TOP, E, .5, 1);
    ang('kite_green', E, side, 0, .52); ang('kite_blue', E, side, .52, 1);
  }
  for (const [E, side] of [[ELL, L], [ELR, R]]) {
    band('kite_green', side, E, 0, .46); band('kite_blue', side, E, .46, .7); band('kite_pink', side, E, .7, 1);
    band('kite_purple', E, BOT, 0, .5); band('kite_pink', E, BOT, .5, 1);
  }
  const frame = [[1, TOP, L], [2, TOP, R], [3, L, BOT], [4, R, BOT]];
  for (const [i, a, b] of frame) {
    const p = P('armor_plate_' + i, 'kite_cross', C.gold, [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0]);
    strut(p, a, b, 1.15, 1.2);
    p.add(bev(1.55, 1.55, 1.45, .3), [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0], [0, 0, Math.atan2(b[1] - a[1], b[0] - a[0])]);
    const rv = P('frame_rivets_' + i, 'armor_plate_' + i, C.rivet, p.pivot);
    for (const t of [.09, .24, .38, .62, .76, .91]) { const q = mid(a, b, t); dot4(rv, -.6, q[0], q[1], .24); }
    const m = mid(a, b, .5); dot4(rv, -.74, m[0], m[1], .34);
  }
  const caps = P('kite_corners', 'kite_cross', C.goldLight, [0, KY, 0]);
  for (const [c, r] of [[TOP, X / 2], [BOT, X / 2], [L, X / 2], [R, X / 2]]) caps.add(bev(1.5, 1.5, 1.55, .3), [c[0] * .97, c[1] + (c === TOP ? -.3 : c === BOT ? .3 : 0), 0], [0, 0, r]);
  const cr = P('corner_rivets', 'kite_corners', C.rivet, [0, KY, 0]);
  for (const c of [TOP, BOT, L, R]) dot4(cr, -.8, c[0] * .97, c[1] + (c === TOP ? -.3 : c === BOT ? .3 : 0), .36);
  for (const t of [.18, .4, .62, .84]) { dot4(cr, -.48, 0, KY + (D.kiteTop - KY) * t, .2); }
  for (const s of [-1, 1]) for (const t of [.45, .65, .85]) dot4(cr, -.5, s * W * t, KY, .2);
  const gears = P('gear_decals', 'kite_cross', C.goldLight, [0, KY, 0]);
  for (const [gx, gy, gr, tn] of [[4.25, 22.7, .82, 9], [6.6, 19.1, .75, 8], [-6.6, 19.1, .75, 8]])
    gears.add(gear(gr, gr * .74, .7, tn), [gx, gy, 0]);

  /* ---- side arms with propellers ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hx = s * D.propX, pz = -1.25;
    P('arm_' + n, 'kite_cross', C.brass, [s * 3.2, KY, -.85]).add(beam([s * 3.0, KY, -.85], [hx, KY, -.85], .75, .75, .18)).add(cyl(.6, .6, 1.0, 10), [s * (D.propX - 1.6), KY, -.85], [0, 0, X]);
    P('prop_hub_' + n, 'arm_' + n, C.gold, [hx, KY, pz]).add(disc(1.2, 1.1, 1.1, 14), [hx, KY, pz]).add(washer(.55, .85, .4, 14), [hx, KY, pz - .62]);
    const prop = P('prop_' + n, 'arm_' + n, C.goldLight, [hx, KY, pz]);
    for (const deg of (s > 0 ? [128, 232, 0] : [52, -52, 180])) { const a = deg * Math.PI / 180; // the viewer's frame: screen right is -X
      const dir = [-Math.cos(a), Math.sin(a)];
      const side = [-dir[1], dir[0]], at = (w, u) => [hx + dir[0] * u + side[0] * w, KY + dir[1] * u + side[1] * w];
      prop.add(prism([at(-.2, .9), at(.2, .9), at(.55, 1.65), at(.6, 2.2), at(.38, 2.62), at(0, 2.76), at(-.38, 2.62), at(-.6, 2.2), at(-.55, 1.65)], pz - .08, pz + .28)); }
    P('prop_lamp_' + n, 'prop_hub_' + n, G0.core, [hx, KY, pz - .7], true).add(disc(.6, .45, .45, 12), [hx, KY, pz - .78]);
  }

  /* ---- legs with wheels ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', lx = s * D.legX, hip = [s * 2.45, BY - 2.3, BZ], knee = [lx, BY - 3.4, BZ - .15];
    P('leg_' + n, 'body', C.brass, hip).add(beam(hip, knee, .72, .72, .18)).add(beam(knee, [lx, 10.2, BZ - .15], .72, .72, .18));
    P('leg_joint_' + n, 'leg_' + n, C.gold, knee).add(disc(.55, .55, .95, 10), knee).add(disc(.55, .55, .95, 10), hip);
    P('foot_' + n, 'leg_' + n, C.gold, [lx, 10.5, BZ - .15]).add(bev(1.75, 1.05, 1.8, .3, .7), [lx, 9.95, BZ - .2]).add(bev(1.9, .3, 1.9, .1), [lx, 9.45, BZ - .2]);
    P('wheel_' + n, 'foot_' + n, C.dark, [lx, 9.0, BZ - .2]).add(cyl(.72, .72, 1.05, 14), [lx, 8.92, BZ - .2], [0, 0, X]);
    P('wheel_hub_' + n, 'wheel_' + n, C.rivet, [lx, 9.0, BZ - .2]).add(cyl(.28, .28, 1.3, 8), [lx, 8.92, BZ - .2], [0, 0, X]);
  }

  /* ---- back pod with exhaust pipes and the second core ---- */
  P('back_pod', 'body', C.brass, [0, BY, .4]).add(lathe([[1.5, -2.6], [2.5, -1.7], [2.8, -.2], [2.55, 1.3], [2.1, 2.0]], 16, .9), [0, BY, 2.3]);
  P('back_band', 'back_pod', C.copper, [0, BY - .5, 2.3]).add(washerY(2.55, 2.98, .55, 20, .9), [0, BY - .5, 2.3]);
  P('back_dome', 'back_pod', C.gold, [0, BY + 2, 1.9]).add(sphereish(2.0, 2.0, 1.6, 14, 7), [0, BY + 3.4, 1.9]);
  const by2 = BY - .1;
  P('back_gear', 'back_pod', C.gold, [0, by2, 4.7]).add(gear(1.85, 1.45, .6, 10), [0, by2, 4.95]);
  P('weak_core_2', 'back_pod', G0.core, [0, by2, 5.0], true).add(disc(1.05, .78, .6, 14).map(t => t.map(v => [-v[0], v[1], -v[2]])), [0, by2, 5.4]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * 1.0;
    P('exhaust_pipe_' + n, 'back_dome', C.copper, [ex, BY + 4.8, 2.1]).add(cyl(.45, .45, 3.0, 10), [ex, 22.0, 2.3]).add(cyl(.65, .65, .45, 10), [ex, 23.55, 2.3]).add(cyl(.62, .62, .4, 10), [ex, 20.9, 2.3]);
  }

  /* ---- kite tail: ribbons, flags, bells, gear ---- */
  const root = [0, D.kiteBottom + .1, .1];
  const RB = (name, hex, a, b, c, d, w) => { const path = bez(a, b, c, d, 9); P(name, 'kite_cross', hex, a).add(ribbon(path, w, .24)); return path; };
  const R1 = RB('ribbon_orange', C.orange, [.25, root[1], .1], [-1.8, 6.6, 1.2], [1.2, 5.2, 3.0], [-2.7, 3.4, 4.2], 1.2);
  P('ribbon_orange_tip', 'ribbon_orange', C.yellow, R1[9]).add(ribbon(bez(R1[9], [-3.6, 2.8, 4.6], [-3.0, 2.1, 5.2], [-2.15, 1.6, 5.6], 6), 1.05, .24));
  RB('ribbon_blue', C.blue, [-.5, root[1], .3], [-1.6, 5.0, 2.0], [-7.6, 8.0, 2.8], [-6.6, 3.9, 4.0], 1.05);
  RB('ribbon_green', C.green, [.5, root[1], .9], [3.0, 7.0, 2.6], [1.0, 5.2, 4.6], [4.6, 4.1, 5.6], 1.0);
  RB('ribbon_pink', C.pink, [-.1, root[1], 1.2], [.2, 6.4, 3.8], [3.2, 5.6, 5.4], [1.4, 2.8, 6.2], .9);
  const sp = bez([.4, root[1], .35], [2.4, 5.2, 1.4], [-2.0, 4.6, 2.6], [-5.8, 2.9, 3.6], 12);
  P('tail_string', 'kite_cross', C.brass, sp[0]).add(tube(sp, .12, 4));
  const flag = (name, hex, i, side) => { const q = sp[i], f = P(name, 'tail_string', hex, q);
    f.add(prism([[q[0] - .75, q[1] + .05], [q[0] + .65, q[1] - .1], [q[0] + side * .35, q[1] - 1.6]], q[2] - .12, q[2] + .12)); };
  flag('flag_pink', C.pink, 2, .9); flag('flag_orange', C.orange, 4, 1); flag('flag_red', C.red, 8, -.5); flag('flag_green', C.green, 10, -.9);
  const bell = (name, q) => P(name, 'tail_string', C.gold, q).add(lathe([[.6, -1.15], [.46, -.9], [.38, -.45], [.16, -.2]], 10), q).add(cyl(.17, .17, .3, 6), [q[0], q[1] - .08, q[2]]);
  bell('bell_1', sp[6]); bell('bell_2', sp[12]);
  const tg = [-2.1, 1.25, 5.7];
  P('tail_gear', 'ribbon_orange', C.gold, [tg[0], tg[1] + .9, tg[2]]).add(gear(1.25, .98, .6, 10), tg);
  P('weak_core_3', 'tail_gear', G0.core, tg, true).add(disc(.68, .5, .9, 12), tg);

  for (const [n, c] of [['head', [0, HY, HZ]], ['armor_plate_7', [0, HY, HZ]], ['face_plate', [0, HY + .02, fzH + .32]], ['antenna_ball', [0, HY + HR + 1.45, HZ]], ['back_dome', [0, BY + 3.4, 1.9]]]) map[n].smooth = c;

  /* ---- fit to the reference box: factors stay near 1, footprint centred, feet on Y 0 ---- */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { if (p.smooth) p.smooth = fit(p.smooth); p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  for (const p of parts) REST[p.name] = p.pivot[1];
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
const ROOT = 'Titan17_WolkenKite';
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
const CONDITION = { damage1: { off: [7], hatch: 0 }, damage2: { off: [7, 8], hatch: 0 }, damage3: { off: [7, 8, 2, 6], hatch: .3 },
  damage4: { off: [7, 8, 2, 6, 3, 5], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [1, 4, 8], hatch: 1 } };
// rest heights of the armour pivots, so a dropped plate can fall to the floor (filled by build)
const REST = {};
const RIBBONS = ['ribbon_orange', 'ribbon_blue', 'ribbon_green', 'ribbon_pink', 'tail_string'];
const FLAGS = ['flag_pink', 'flag_orange', 'flag_red', 'flag_green', 'bell_1', 'bell_2'];
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const Mv = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  let prop = 0, wheel = 0, lid = 0, wide = 0, look = [0, 0], glow = 0, flap = .1, phase = T * 3, trail = 0;
  const squash = k => { Sc('body', 1 + .06 * k, 1 - .08 * k, 1 + .06 * k); };
  const dangle = k => both(n => { R('leg_' + n, k); R('foot_' + n, -k * .5); });
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Mv('body', 0, .45 * b * bo, 0); R('kite_cross', .02 * Math.sin(u * W - 1.2), 0, .03 * Math.sin(u * W - .6));
    R('head', .03 * Math.sin(u * W - .9), .16 * Math.sin(u * W), 0); dangle(.1 * Math.sin(u * W - .8));
    both((n, s) => R('arm_' + n, 0, 0, s * .025 * Math.sin(u * W - 1)));
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.14 * Math.sin(u * W), .07 * Math.sin(u * W * 2)];
    prop = u * W * 6; flap = .12; phase = u * W * 2; glow = .04 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // heavy hover-stomp: two slow steps with a dip on each
    const step = Math.abs(Math.sin(u * W));
    Mv('body', Math.sin(u * W) * .7, step * .9 * bo - .3, 0); R('body', -.08, Math.sin(u * W) * .08, -Math.sin(u * W) * .045);
    R('head', .06 - .03 * step, -Math.sin(u * W - .5) * .09, 0); R('kite_cross', -.03, 0, Math.sin(u * W - .8) * .05);
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0); R('leg_' + n, .45 * Math.sin(ph)); Mv('leg_' + n, 0, .7 * Math.max(0, Math.cos(ph)), 0); R('foot_' + n, -.3 * Math.sin(ph - .5)); R('arm_' + n, 0, .1 * Math.sin(ph), 0); });
    wheel = u * W * 3; prop = u * W * 9; flap = .24; phase = u * W * 3; trail = .25;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); Mv('body', 0, h * 1.8 * bo - j * .5, 0); R('head', -.2 * h * ov); R('kite_cross', .08 * h);
    both((n, s) => R('arm_' + n, 0, 0, s * .22 * h)); wide = .3 * h; lid = -.6 * h; prop = sm(0, 1.3, T) * W * 8; flap = .1 + .3 * h; phase = T * 9;
  } else if (state === 'attack') { // rear back and rise, then slam down and forward
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.05, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.45, 2.3, T));
    Mv('body', Math.sin(T * 40) * .12 * wind, 2.6 * wind * an - 4.2 * slam, 1.6 * wind - 2.6 * slam);
    R('body', .3 * wind * an - .42 * slam * ov); R('head', -.12 * wind + .2 * slam); squash(-.6 * wind + 1.2 * bump(1.1, 1.2, 1.6, T));
    both((n, s) => R('arm_' + n, 0, -s * .5 * wind + s * .65 * slam, s * .2 * wind)); dangle(-.5 * wind + .7 * slam);
    glow = .35 * wind; lid = .5 * (wind + slam); prop = sm(0, 1.2, T) * W * 14; flap = .15 + .35 * slam; phase = T * 10; trail = .5 * slam;
  } else if (state === 'attack2') { // saw spin: the whole kite whirls once, a very different shape from the slam
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.0, T)), turn = sm(.8, 1.7, T), out = bump(.8, 1.2, 1.9, T);
    R('body', 0, 0, -.55 * wind * an + W * turn); Mv('body', 0, -1.0 * wind + 1.5 * out, -2.2 * out);
    R('head', 0, .3 * wind, 0); both((n, s) => { R('arm_' + n, 0, 0, s * .15 * out); Sc('prop_' + n, 1 + .35 * out, 1 + .35 * out, 1); });
    glow = .25 * wind; lid = .4 * (wind + out); prop = sm(0, 2.0, T) * W * 12; flap = .15 + .3 * out; phase = T * 12;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    Mv('body', j * .35, 0, k * 1.3); R('body', k * .16, 0, j * .07); R('head', k * .26 * ov, 0, j * .14); R('kite_cross', k * .1, 0, -j * .1);
    squash(j * .9); lid = k; dangle(.4 * k); prop = T * 6; flap = .1 + .3 * k; phase = T * 14;
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .22 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); Mv('body', 0, -.5 + .2 * Math.sin(u * W * 2), 0);
    lid = .5; look = [.14 * Math.cos(u * W * 2), .1 * Math.sin(u * W * 2)]; prop = u * W; dangle(.15 * Math.sin(u * W)); flap = .08; phase = u * W;
  } else if (state === 'stunned') {
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    Mv('body', 0, -4.5 * k, 0); R('body', -.2 * k, 0, .12 * k); R('head', -.3 * k, 0, .18 * Math.sin(T * 3) * k); both((n, s) => R('arm_' + n, 0, 0, -s * .3 * k));
    lid = .65 * k; dangle(.9 * k); prop = T * 1.2; flap = .06; trail = .9 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    Mv('body', Math.sin(T * 47) * .35 * shake, -7.6 * fall + bnc * 1.4, 0); Sc('body', 1 + .06 * shake, 1 + .06 * shake, 1 + .06 * shake);
    R('body', .2 * fall, 0, .22 * fall); R('head', .35 * fall, .4 * fall, .4 * fall); Mv('head', 0, 1.2 * bnc, 0);
    both((n, s) => { R('arm_' + n, 0, s * .4 * fall, -s * .35 * fall); R('hatch_door_' + n, 0, -s * 1.8 * fall, 0); }); dangle(1.3 * fall);
    lid = sm(.9, 1.5, T); prop = sm(0, 1.6, T) * 20; flap = .3 * shake; phase = T * 20; trail = 1.25 * fall; glow = .4 * shake;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T); prop = T * 10;
  } else if (state === 'victory') { // two loops of joy
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .8); Mv('body', 0, h * 3.0 * bo - dip * .6, 0); R('body', 0, W * sm(1.35, 2.15, T), Math.sin(T * 6) * .12 * up);
    both((n, s) => R('arm_' + n, 0, 0, s * .4 * up)); R('head', -.14 * up, 0, .14 * Math.sin(T * 6) * up); lid = .25 * up; wide = .1 * up; prop = T * 16; flap = .28; phase = T * 9;
  } else if (state === 'taunt') { // wing wag: rock the kite side to side and clap the arms forward
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 9);
    R('body', 0, .25 * w * k, .2 * w * k); both((n, s) => R('arm_' + n, 0, s * (.35 + .3 * Math.abs(w)) * k, 0)); R('head', -.1 * k, -.25 * w * k, 0); lid = .3 * k; prop = T * 14; flap = .2; phase = T * 9;
  } else if (state === 'entrance') { // sinks in from the sky, then flares
    const down = sm(0, 1.5, T), roar = bump(1.7, 2.2, 3.3, T), sh = Math.sin(T * 40) * roar;
    Mv('body', sh * .15, 12 * (1 - down) - 1.2 * bump(1.4, 1.65, 2.0, T), 0); R('body', .3 * (1 - down) + .16 * roar); R('head', -.25 * (1 - down) + .22 * roar + sh * .02);
    both((n, s) => { R('arm_' + n, 0, -s * .3 * roar, s * .45 * roar * ov); R('exhaust_pipe_' + n, 0, 0, s * .1 * sh); }); squash(.9 * bump(1.4, 1.6, 2.0, T));
    lid = 1 - sm(.9, 1.3, T); wide = .2 * roar; prop = sm(0, 3.6, T) * 70; flap = .25; phase = T * 8; trail = -.3 * (1 - down); glow = .3 * roar;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 2 : 1;
    squash(.8 * bump(0, .35, .8, T)); Mv('body', sh * .1 * fast, 1.2 * k, 0); R('body', .14 * k, sh * .04 * fast, 0); R('head', .2 * k, sh * .07, 0);
    both((n, s) => { R('arm_' + n, 0, -s * .2 * k, s * .5 * k); R('exhaust_pipe_' + n, 0, 0, s * .18 * sh); }); lid = .4 * k; prop = T * 12 * fast; flap = .3 * k + .1; phase = T * 14; glow = .3 * k * fast;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .05 * lv, 0, j * .06); R('head', k * .1 * lv, 0, j * .09); Mv('body', j * .3, -k * .3 * lv, 0); lid = .2 * lv * k; prop = T * 4; flap = .1 + .08 * lv; phase = T * 10;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i;
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = i === 2 || i === 4 ? -1 : 1, gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.4 * k, -((REST[n] || 15) - 1) * k * k * .9, -2.0 * k); R(n, 1.8 * k, side * k, side * 2.2 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, 1.9 * c.hatch * f, 0); R('hatch_door_R', 0, -1.9 * c.hatch * f, 0); R('hatch_gears', 0, 0, T * 2 * c.hatch);
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', -.08 * w, 0, .09 * w); R('head', -.12 * w, 0, -.18 * w); R('arm_R', 0, 0, -.3 * w); lid += .35 * w; trail += .3 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  both((n, s) => { R('prop_' + n, 0, 0, s * prop); R('wheel_' + n, wheel, 0, 0); Sc('weak_core_1', 1, 1, 1); });
  RIBBONS.forEach((n, i) => R(n, flap * Math.sin(phase - i * 1.3) - trail, 0, flap * .6 * Math.sin(phase - i * .9 - .7)));
  FLAGS.forEach((n, i) => R(n, flap * 1.6 * Math.sin(phase * 2 - i), 0, flap * .7 * Math.sin(phase - i * .8)));
  R('tail_gear', 0, 0, prop * .25);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  both(n => { Sc('eye_' + n, 1 + wide * .4, (1 + wide) * open, 1); Mv('eyelid_' + n, 0, -Math.max(0, lid) * .9 + Math.max(0, -lid) * .5, 0); Mv('eye_pupil_' + n, look[0], look[1], 0); });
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
  const big = model.parts.filter(p => /rivets|weave|decals|flag|bell|shine/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name + ' ' + p.triCount).join(' ') || 'every decor part is under ' + sil);
  T('One material per part, indexed', oneMat && indexed && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White material, colour in COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'all white, all with COLOR_0');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  const dropped = model.parts.reduce((s, p) => s + p.degenerate, 0);
  T('No NaN, no degenerate triangles', !nan && !dropped, 'NaN ' + nan + ', dropped ' + dropped);
  let sym = 0, pairs = 0, worst = ''; for (const p of model.parts) if (/_L$/.test(p.name) && !/^prop_/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
    const d = Math.max(Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); if (d > sym) { sym = d; worst = p.name; } }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs (' + worst + ') over ' + pairs + ' pairs; propeller blades mirrored by angle, not checked');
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

/* WolkenKite engine, part 2: renderer, state machine, VFX, audio, camera, app API. */
(function (G) {
'use strict';
const M = G.MKModel, STATES = M.STATES, ROOT = M.ROOT;
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const srgb = h => M.hex2(h);
const PALETTES = { Original: {}, Frost: { gold: '7FA8D8', goldLight: 'C4DCF0', brass: '54799F', copper: '46609A' },
  Lava: { gold: 'D2561F', goldLight: 'FF9A2E', brass: '8F3320', copper: '6A2A22' }, Toxic: { gold: '7FB23A', goldLight: 'C9E04A', brass: '4F7F34', copper: '5A4A86' } };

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
        if (ch >= 3 && ch < 6) { d = Math.abs(Math.atan2(Math.sin(d), Math.cos(d))); if (!/^prop_|wheel|gear/.test(c.names[(j / 9) | 0]) && d > maxR) { maxR = d; worst = c.names[(j / 9) | 0] + ' in ' + s; } }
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
const KINDS = { smoke: { c: [.95, .96, 1], sh: 0, g: -2.2, life: 1.8, size: 2.6 }, spark: { c: [1, .9, .35], sh: 1, g: 14, life: .55, size: .8 },
  star: { c: [1, 1, .85], sh: 1, g: 0, life: .5, size: 2.2 }, shard: { c: [.85, .55, .2], sh: 2, g: 24, life: 1.6, size: 1.2, bounce: .45 },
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
    if (s === 'alert') { audio.play('alert'); nums.push({ x: 4, y: 29, z: -6, t: 1.2, text: '!', c: '#ff7a1a', big: 1 }); }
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
    if (s === 'walk' && (at(.6) || at(1.8))) { audio.play('step'); const f = posOf(at(.6) ? 'wheel_L' : 'wheel_R'); parts.emit('dust', f[0], .6, f[2], 10, 8); if (!ui.reduce) cam.shake = Math.max(cam.shake, .35); }
    if (s === 'attack' && at(1.12)) { audio.play('stomp'); ring.on = 2; ring.t = 0; cam.shake = 1.3; parts.emit('dust', 0, .7, -12, 26, 24); parts.emit('shard', 0, 1, -13, 18, 16); parts.emit('star', 0, 2, -14, 8, 6); }
    if (s === 'attack2' && at(.95)) { audio.play('swoosh'); cam.shake = .6; } if (s === 'attack2' && at(1.15)) { const h = posOf('prop_hub_R'); parts.emit('star', h[0], h[1], h[2] - 2, 14, 8); parts.emit('spark', h[0], h[1], h[2] - 2, 20, 20); audio.play('clank'); }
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
    if (ctrl.level >= 3) parts.emit('smoke', (Math.random() - .5) * 9, 18, -4, 1, 1);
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
      model.parts.forEach((p, i) => { if (ui.hidden[p.name]) return; if (line && /rivets|shine|pupil/.test(p.name)) return;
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
    let g = 0; model.parts.forEach((p, i) => { if (!p.glow || !/weak_core|prop_lamp/.test(p.name) || ui.hidden[p.name] || g > 7) return; const w = world[i], x = w[12], y = w[13], z = w[14] + (p.name === 'weak_core_4' ? .8 : -.9), c = srgb(p.hex);
      glowData.set([x, y, z, c[0], c[1], c[2], (p.name === 'weak_core_1' ? 3.6 : 2.4) * ui.size * (1 + .08 * Math.sin(clock * 3)), 3], g * 8); g++; });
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
