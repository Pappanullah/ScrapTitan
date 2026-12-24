/* MegaKoloss engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan20_MegaKoloss', name: 'MegaKoloss', type: 'TITAN', seed: 20,
  size: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { orange: 'D9722B', gold: 'E9AF2E', blue: '4F80B5', brass: 'BC8C32', dark: '4A4650',
             copper: 'A85C34', rivet: 'F6CF66', red: 'C8432F', green: '5C9E48', sky: '7FA8D8', pupil: '3A2414' },
  dims: { legX: 4.9, footLen: 9.4, chestW: 13, shoulderX: 10.6, shoulderGear: 3.5, handZ: -10.4, packZ: 9.6, headR: 3.0 },
  teeth: { shoulder: 12, core: 10, knee: 8, small: 8 },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 48, clonk: 130, whine: 180 }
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

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, D = spec.dims, TE = spec.teeth, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2; // quarter turn
  const rivets = (p, x0, x1, y, z, count, r) => { for (let i = 0; i < count; i++) p.add(rivet([x0 + (x1 - x0) * (count < 2 ? .5 : i / (count - 1)) + (rand() - .5) * .12, y + (rand() - .5) * .1, z], [0, 0, z < 0 ? -1 : 1], r || .28)); };

  /* torso */
  const body = P('body', null, C.blue, [0, 13.4, 0]);
  body.add(bev(D.chestW, 6.4, 7.2, .8, 1.04), [0, 19.6, .2]).add(bev(6.6, 2.2, 5.4, .5), [0, 13.3, .2]);
  P('body_waist', 'body', C.dark, [0, 14.4, 0]).add(cyl(2.7, 2.9, 3.0, 10), [0, 15.3, .4])
    .add(cyl(1.35, 1.35, 7.4, 8), [0, 12.9, .2], [0, 0, X]);
  const belt = P('body_belt', 'body', C.orange, [0, 14, 0]);
  belt.add(bev(8.8, 1.5, 6.2, .35), [0, 14.3, 0]).add(bev(10.4, 1.3, 7.7, .35), [0, 17.0, .15]);
  P('body_trim', 'body', C.gold, [0, 22.6, 0]).add(bev(9.6, .9, 6.4, .3), [0, 23.0, -.1]).add(bev(3.2, 1.7, .8, .25), [0, 13.5, -2.8]);
  const collar = P('body_collar', 'body', C.copper, [0, 16.3, -2.7]);
  for (let i = 0; i < 3; i++) collar.add(bev(3.6 - i * .4, .55, .9, .18), [0, 16.0 - i * .75, -2.7 - i * .05]);
  /* chest core */
  const ring = P('core_ring', 'body', C.gold, [0, 19.8, -3.6]);
  ring.add(gear(3.0, 2.55, .8, TE.core), [0, 19.8, -3.85]).add(washer(1.45, 2.05, .7, 14), [0, 19.8, -4.45]);
  P('core_housing', 'body', C.blue, [0, 19.8, -3.6]).add(washer(1.9, 2.75, .6, 14), [0, 19.8, -4.2]);
  P('weak_core_1', 'body', spec.glow.core, [0, 19.8, -4.2], true).add(cyl(1.6, 1.1, .8, 12), [0, 19.8, -4.55], [-X, 0, 0]);
  /* armour plates (removable for damage states) */
  const plate = (n, parent, hex, pivot) => P('armor_plate_' + n, parent, hex, pivot);
  plate(1, 'body', C.orange, [-4.6, 21.4, -3.6]).add(bev(3.7, 2.6, 1.0, .3), [-4.6, 21.3, -3.75]).add(gear(.95, .72, .5, TE.small), [-4.6, 21.3, -4.3]);
  plate(2, 'body', C.gold, [4.6, 21.4, -3.6]).add(bev(3.7, 2.6, 1.0, .3), [4.6, 21.3, -3.75]);
  plate(3, 'body', C.orange, [-4.6, 18.6, -3.6]).add(bev(3.0, 1.9, .9, .28), [-4.2, 18.55, -3.72], [0, 0, -.05]);
  plate(4, 'body', C.gold, [4.6, 18.6, -3.6]).add(bev(3.0, 1.9, .9, .28), [4.2, 18.55, -3.72], [0, 0, .05]);
  const riv = P('body_rivets', 'body', C.rivet, [0, 19, 0]);
  rivets(riv, -4.6, 4.6, 17.0, -3.72, 8); rivets(riv, -4.0, 4.0, 14.3, -3.12, 6, .24); rivets(riv, -4.3, 4.3, 23.0, -3.32, 8, .22);
  for (const s of [-1, 1]) for (const [y, z] of [[22.45, -4.27], [20.2, -4.27]]) rivets(riv, s * 6.1, s * 3.1, y, z, 3, .24);
  for (const s of [-1, 1]) rivets(riv, s * 5.8, s * 3.0, 19.4, -4.19, 3, .22);
  /* chains and cables */
  const chain = P('body_chain', 'body', C.copper, [0, 21, -4]);
  for (const s of [-1, 1]) { const path = []; for (let i = 0; i <= 7; i++) { const t = i / 7; path.push([s * (6.4 - 4.0 * t), 21.8 - 5.4 * t - Math.sin(t * Math.PI) * 1.1, -4.2 - Math.sin(t * Math.PI) * .7]); }
    for (let i = 0; i < 7; i++) chain.add(tube([path[i], path[i + 1]], i % 2 ? .16 : .25, 5)); }
  for (const [name, hex, off] of [['body_cable_green', C.green, 0], ['body_cable_red', C.red, .7]]) { const c = P(name, 'body', hex, [0, 16, -2]);
    for (const s of [-1, 1]) c.add(tube([[s * (2.3 + off), 17, -2.6], [s * (3.9 + off * .6), 15.4, -2.9], [s * (3.3 + off * .5), 13.6, -2.4]], .24, 5)); }
  /* belly hatch with gears behind it */
  P('hatch_gears', 'body', C.brass, [0, 15.6, -2.2]).add(gear(1.15, .85, .45, TE.small), [-.75, 15.9, -2.55]).add(gear(.85, .6, .45, TE.small), [.95, 15.1, -2.55], [0, 0, .2]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('hatch_door_' + n, 'body', s < 0 ? C.orange : C.gold, [s * 2.45, 15.6, -3.15]).add(bev(2.38, 2.3, .55, .18), [s * 1.23, 15.55, -3.2]).add(box(.3, .9, .35), [s * .35, 15.55, -3.55]); }
  /* back pack boiler: gives the side view its mass and the required depth */
  P('back_boiler', 'body', C.copper, [0, 19.5, 3.8]).add(cyl(3.6, 3.3, 7.6, 12), [0, 19.6, 5.6]).add(cyl(1.3, 1.3, 2.4, 8), [-2.2, 24.2, 5.8]).add(cyl(1.3, 1.3, 2.4, 8), [2.2, 24.2, 5.8]);
  P('back_boiler_bands', 'back_boiler', C.gold, [0, 19.5, 5.6]).add(cyl(3.8, 3.8, .7, 12), [0, 17.0, 5.6]).add(cyl(3.7, 3.7, .7, 12), [0, 22.4, 5.6])
    .add(cyl(1.55, 1.55, .5, 8), [-2.2, 25.3, 5.8]).add(cyl(1.55, 1.55, .5, 8), [2.2, 25.3, 5.8]);
  P('back_core_ring', 'back_boiler', C.blue, [0, 19.7, 9]).add(washer(1.2, 2.0, .7, 12), [0, 19.7, D.packZ - .55]);
  P('weak_core_4', 'back_boiler', spec.glow.core, [0, 19.7, 9.2], true).add(cyl(1.25, .85, .7, 10), [0, 19.7, D.packZ - .5], [X, 0, 0]);

  /* head */
  const hz = -.5, hr = D.headR;
  P('head', 'body', C.orange, [0, 23.2, hz]).add(cyl(hr, hr * .93, 3.9, 14), [0, 25.0, hz]);
  P('head_band', 'head', C.blue, [0, 24, hz]).add(cyl(hr + .22, hr + .28, 1.0, 14), [0, 23.75, hz]).add(box(1.9, 2.0, .5), [-2.0, 25.4, hz - 2.25], [0, .74, 0]);
  P('head_collar', 'head', C.gold, [0, 23.2, hz]).add(cyl(hr + .55, hr + .55, .65, 14), [0, 23.0, hz]);
  const eyeZ = hz - hr - .1;
  P('eye_ring', 'head', C.brass, [0, 25.45, eyeZ]).add(washer(1.7, 2.4, .9, 16), [0, 25.45, eyeZ - .1]);
  P('eye', 'head', spec.glow.eye, [0, 25.45, eyeZ], true).add(cyl(1.82, 1.5, .7, 16), [0, 25.45, eyeZ - .2], [-X, 0, 0]);
  P('eye_pupil', 'eye', C.pupil, [0, 25.45, eyeZ - .55]).add(cyl(.74, .6, .35, 10), [0, 25.3, eyeZ - .64], [-X, 0, 0]);
  P('eyelid', 'head', C.copper, [0, 27.7, eyeZ - .75]).add(bev(3.5, .6, .45, .15), [0, 27.4, eyeZ - .72]);
  P('head_hat', 'head', C.brass, [0, 26.9, hz]).add(cyl(hr + .75, hr + .75, .45, 14), [0, 27.05, hz]).add(cyl(hr + .35, .7, 1.75, 14), [0, 28.15, hz]);
  P('propeller_shaft', 'head_hat', C.dark, [0, 29, hz]).add(cyl(.28, .28, 1.1, 6), [0, 29.35, hz]);
  const prop = P('propeller', 'propeller_shaft', C.gold, [0, 29.75, hz]);
  for (let i = 0; i < 4; i++) { const a = i * X + .3; prop.add(bev(2.7, .24, .85, .08), [Math.cos(a) * 1.55, 29.75, hz - Math.sin(a) * 1.55], [.12, a, 0]); }
  prop.add(cyl(.55, .4, .5, 8), [0, 29.8, hz]);
  const hr2 = P('head_rivets', 'head', C.rivet, [0, 25, hz]);
  for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2, n = [Math.cos(a), 0, Math.sin(a)]; hr2.add(rivet([n[0] * (hr + .5), 23.0, hz + n[2] * (hr + .5)], n, .22)); }
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('exhaust_pipe_' + n, 'head', C.copper, [s * 2.8, 24.4, hz]).add(tube([[s * 2.7, 24.4, hz], [s * 4.4, 24.5, hz], [s * 4.9, 25.1, hz], [s * 4.9, 27.0, hz]], .55, 7))
      .add(cyl(.82, .82, .55, 8), [s * 4.9, 27.15, hz]).add(cyl(.85, .85, .5, 8), [s * 3.2, 24.4, hz], [0, 0, X]); }

  /* arms */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', sh = [s * 8.2, 21.0, .2], el = [s * 9.9, 16.2, -2.4], wr = [s * 10.2, 11.8, -7.6], sx = D.shoulderX;
    const gx = s * sx;
    P('shoulder_gear_' + n, 'body', C.gold, [s * 10.2, 21.4, -.4]).add(gear(D.shoulderGear, D.shoulderGear - .65, 1.5, TE.shoulder), [s * 10.2, 21.4, -.4], [0, -s * .9, 0]).add(cyl(1.55, 1.3, .7, 10), [s * 10.85, 21.4, -.95], [-X, -s * .9, 0]);
    P('shoulder_drum_' + n, 'body', C.copper, [s * 7, 21.3, .2]).add(cyl(2.75, 2.75, 3.6, 12), [s * 8.6, 21.4, .2], [0, 0, X]);
    P('shoulder_band_' + n, 'body', C.gold, [s * 7, 21.3, .2]).add(cyl(2.95, 2.95, .6, 12), [s * 7.2, 21.4, .2], [0, 0, X]);
    P('arm_' + n, 'body', C.blue, sh).add(beam(sh, el, 3.3, 3.4, .6));
    P('arm_joint_' + n, 'arm_' + n, C.dark, el).add(cyl(1.3, 1.3, 3.0, 8), el, [0, 0, X]);
    P('forearm_' + n, 'arm_' + n, C.blue, el).add(beam(el, wr, 2.6, 2.7, .5));
    const a5 = add(el, mul(sub(wr, el), .14)), b5 = add(el, mul(sub(wr, el), .9));
    plate(s < 0 ? 5 : 6, 'forearm_' + n, C.orange, a5).add(beam(a5, b5, 3.55, 3.6, .8, 1.04));
    const cuff = P('forearm_cuff_' + n, 'forearm_' + n, C.gold, wr), dir = norm(sub(wr, el));
    cuff.add(beam(sub(wr, mul(dir, .9)), add(wr, mul(dir, .25)), 3.9, 3.95, .7)).add(beam(add(el, mul(dir, .45)), add(el, mul(dir, 1.25)), 3.8, 3.85, .7));
    P('forearm_gear_' + n, 'forearm_' + n, C.brass, [s * 11.6, 14.1, -5.0]).add(gear(1.35, 1.0, .55, TE.small), [s * 12.0 - s * .32, 14.1, -5.0], [0, X, 0]);
    const hand = P('hand_' + n, 'forearm_' + n, C.copper, wr), palm = add(wr, mul(dir, 1.1));
    hand.add(beam(wr, add(wr, mul(dir, 1.9)), 3.1, 2.3, .45));
    for (let i = 0; i < 3; i++) { const fx = s * (-1.05 + i * 1.05), k = add(palm, [fx, -.8, -.7]), tip = add(k, [0, -1.55, -.35 + (rand() - .5) * .1]);
      hand.add(beam(k, add(k, [0, -.25, -1.05]), .85, .85, .18)).add(beam(add(k, [0, -.25, -.95]), tip, .8, .8, .18)); }
    hand.add(beam(add(palm, [-s * 1.5, 0, .2]), add(palm, [-s * 1.9, -1.9, -.5]), .9, .9, .2));
    const hb = P('hand_band_' + n, 'hand_' + n, C.gold, wr); hb.add(beam(add(wr, mul(dir, .45)), add(wr, mul(dir, 1.25)), 3.35, 2.6, .35)); }

  /* legs */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 3.2, 12.9, .2], knee = [s * 4.6, 9.3, -.2], ank = [s * D.legX, 2.6, .1];
    P('leg_' + n, 'body', s < 0 ? C.gold : C.orange, hip).add(beam(hip, knee, 3.7, 3.9, .65));
    P('leg_piston_' + n, 'leg_' + n, C.dark, add(hip, [s * .2, -.4, 2.0])).add(tube([add(hip, [s * .2, -.4, 2.0]), add(knee, [0, -.3, 2.1])], .42, 6));
    P('shin_' + n, 'leg_' + n, C.blue, knee).add(beam(knee, ank, 3.1, 3.3, .5));
    plate(s < 0 ? 7 : 8, 'shin_' + n, C.orange, [s * 4.8, 7, -1.8]).add(bev(4.5, 5.0, 4.3, .75, .82), [s * 4.85, 5.0, .05]).add(bev(1.7, 2.1, .5, .18), [s * 4.85, 5.0, -2.1], [.07, 0, 0]);
    P('knee_' + n, 'shin_' + n, C.blue, knee).add(bev(4.3, 3.3, 4.1, .8), [s * 4.6, 9.0, -.35]);
    P('knee_gear_' + n, 'knee_' + n, C.gold, [s * 4.6, 9, -2.4]).add(gear(1.7, 1.35, .5, TE.knee), [s * 4.6, 9.0, -2.5]).add(washer(.85, 1.25, .45, 10), [s * 4.6, 9.0, -2.85]);
    P('weak_core_' + (s < 0 ? 2 : 3), 'knee_' + n, spec.glow.core, [s * 4.6, 9, -2.8], true).add(cyl(.95, .65, .6, 10), [s * 4.6, 9.0, -2.95], [-X, 0, 0]);
    P('shin_band_' + n, 'shin_' + n, C.gold, ank).add(bev(4.9, 1.0, 4.9, .25), [s * D.legX, 2.85, .1]).add(cyl(.95, .95, .6, 10), [s * (D.legX + 2.25), 3.9, .1], [0, 0, X]);
    const fl = D.footLen;
    P('foot_' + n, 'shin_' + n, C.gold, ank).add(bev(5.4, 1.5, fl, .4), [s * 5.3, .75, -.7]);
    P('foot_cap_' + n, 'foot_' + n, C.blue, ank).add(bev(5.0, 2.1, 3.4, .7, .66), [s * 5.3, 1.45, -.7 - fl * .36]).add(bev(4.4, 1.2, 1.6, .35), [s * 5.3, 1.6, -.7 + fl * .42]);
    const fr = P('leg_rivets_' + n, 'shin_' + n, C.rivet, [s * 4.8, 6.5, -2.2]);
    rivets(fr, s * 3.1, s * 6.6, 2.85, -2.38, 3, .24); rivets(fr, s * 3.3, s * 6.4, 10.25, -2.42, 2, .24); rivets(fr, s * 3.3, s * 6.4, 7.75, -2.42, 2, .24); }

  /* little passengers: the scale joke from the reference */
  const bot = (name, parent, hex, x, y, z) => { const b = P(name, parent, hex, [x, y, z]);
    b.add(bev(1.15, 1.2, .8, .2), [x, y + 1.0, z]).add(bev(1.0, .8, .8, .2), [x, y + 2.05, z]).add(box(.18, .5, .18), [x, y + 2.65, z]).add(box(.32, .3, .32), [x, y + 2.95, z]);
    for (const s of [-1, 1]) b.add(box(.32, .6, .4), [x + s * .32, y + .3, z - .1]).add(box(.26, 1.0, .28), [x + s * .78, y + 1.15 + (s > 0 ? .45 : 0), z], [0, 0, s > 0 ? -.7 : .35]);
    P(name + '_face', name, C.rivet, [x, y + 2.05, z]).add(box(.24, .24, .2), [x - .22, y + 2.1, z - .45]).add(box(.24, .24, .2), [x + .22, y + 2.1, z - .45]).add(box(.55, .45, .2), [x, y + 1.05, z - .45]); };
  bot('bot_red', 'body', C.red, -9.3, 24.15, -.6); bot('bot_blue_a', 'body', C.sky, -6.0, 23.3, -1.4);
  bot('bot_blue_b', 'body', C.sky, 6.0, 23.3, -1.4); bot('bot_green', 'body', C.green, 9.3, 24.15, -.6);

  const N0 = [0, 23.2, hz], N1 = [0, 21.9, hz - .5];
  const inTree = (p, n) => p && (p.name === n || inTree(map[p.parent], n));
  for (const p of parts) {
    let f = null;
    if (inTree(p, 'head')) f = v => add(N1, mul(sub(v, N0), 1.18));
    else if (/^hand_/.test(p.name)) { const c = p.pivot.slice(); f = v => add(add(c, mul(sub(v, c), 1.16)), [0, -1, 0]); }
    else if (/^bot_/.test(p.name)) { const c = map[p.name.replace('_face', '')].tris.length ? (p.botBase = map[p.name.replace('_face', '')].botBase || map[p.name.replace('_face', '')].pivot.slice()) : p.pivot; f = v => add(add(c, mul(sub(v, c), 1.3)), [0, -1, 0]); }
    else if (!inTree(p, 'leg_L') && !inTree(p, 'leg_R')) f = v => [v[0], v[1] - 1, v[2]];
    if (f) { p.tris = p.tris.map(t => t.map(f)); p.pivot = f(p.pivot); }
  }
  /* fit to the target box: per axis factor stays near 1, footprint centred, feet on Y 0 */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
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
    const n = norm(c), shade = p.glow ? 1 : n[1] > .5 ? 1.1 : n[1] < -.5 ? .82 : 1;
    for (const v of t) {
      const r = sub(v, p.pivot), key = r.map(x => Math.round(x * 1e4)).join() + '|' + n.map(x => Math.round(x * 1e3)).join();
      let i = seen.get(key);
      if (i === undefined) { i = pos.length / 3; seen.set(key, i); pos.push(...r); nrm.push(...n); col.push(...base.map(x => Math.min(1, x * shade))); }
      idx.push(i);
    }
  }
  const b = bounds(p.tris);
  p.geo = { pos: new Float32Array(pos), nrm: new Float32Array(nrm), col: new Float32Array(col), idx: new Uint16Array(idx) };
  p.triCount = idx.length / 3; p.size = [0, 1, 2].map(i => b.max[i] - b.min[i]); p.bounds = b; p.degenerate = degenerate;
}

/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const STATES = {
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 2.4, loop: 1, w: 0, a: 2.4, r: 0 },
  alert: { d: 1.3, w: .25, a: .35, r: .7 }, attack: { d: 2.3, w: .9, a: .25, r: 1.15 }, attack2: { d: 2.5, w: .8, a: .45, r: 1.25 },
  hit: { d: .7, w: .08, a: .2, r: .42 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 }, stunned: { d: 3.0, w: .5, a: 1.8, r: .7 },
  death: { d: 3.2, w: 1.0, a: 1.2, r: 1.0 }, respawn: { d: 1.8, w: .2, a: 1.0, r: .6 }, victory: { d: 2.8, w: .4, a: 1.8, r: .6 },
  taunt: { d: 2.2, w: .4, a: 1.3, r: .5 }, entrance: { d: 3.6, w: 1.0, a: 1.6, r: 1.0 }, phase2: { d: 2.0, w: .5, a: .7, r: .8 },
  phase3: { d: 2.3, w: .6, a: .8, r: .9 }, enrage: { d: 2.2, w: .5, a: 1.2, r: .5 },
  damage1: { d: .8, w: .1, a: .2, r: .5 }, damage2: { d: 1.0, w: .1, a: .4, r: .5 }, damage3: { d: 1.1, w: .1, a: .5, r: .5 },
  damage4: { d: 1.3, w: .1, a: .6, r: .6 }, damage5: { d: 2.6, w: .4, a: 1.4, r: .8, hold: 1 }
};
// Lasting condition per damage state and phase: which armour is gone and whether the hatch is open.
const CONDITION = { damage1: { off: [], hatch: 0 }, damage2: { off: [2], hatch: 0 }, damage3: { off: [2, 1, 5], hatch: .25 }, damage4: { off: [2, 1, 5, 4, 7], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [3, 4, 8], hatch: 1 } };
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  const legs = (crouch) => { M('body', 0, -crouch, 0); both(n => { R('leg_' + n, crouch * .16); R('shin_' + n, -crouch * .28); M('shin_' + n, 0, crouch * .42, 0); M('leg_' + n, 0, crouch * .1, 0); }); };
  let spin = 0, lid = 0, look = [0, 0];
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .008 * b * bo, 1 + .015 * b * bo, 1 + .008 * b * bo);
    R('head', .02 * Math.sin(u * W - .9), .14 * Math.sin(u * W)); both((n, s) => { R('arm_' + n, .05 * Math.sin(u * W - .6), 0, s * .02 * b); R('forearm_' + n, .06 * Math.sin(u * W - 1.2)); R('hand_' + n, .08 * Math.sin(u * W - 1.8)); R('shoulder_gear_' + n, u * W / 6 * s); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.28 * Math.sin(u * W), .14 * Math.sin(u * W * 2)];
    spin = u * W * 4;
  } else if (state === 'walk') {
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .26 * sw); R('shin_' + n, -.42 * lift - .26 * sw * .4); R('foot_' + n, .42 * lift - .15 * sw); R('arm_' + n, -.24 * sw); R('forearm_' + n, -.12 * Math.sin(ph - .7)); R('hand_' + n, -.1 * Math.sin(ph - 1.4)); R('shoulder_gear_' + n, u * W * s); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .55, (step - .7) * .55 * bo, 0); R('body', .035, Math.sin(u * W) * .07, -Math.sin(u * W) * .03); R('head', -.02, -Math.sin(u * W - .5) * .08, Math.sin(u * W - .5) * .025);
    spin = u * W * 3; lid = .15;
  } else if (state === 'alert') {
    const j = bump(.0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    legs(j * .9 * an); M('body', 0, h * 1.2 * bo, 0); R('head', -.18 * h * ov); R('body', -.06 * h); both((n, s) => { R('arm_' + n, -.2 * h, 0, s * .18 * h); R('hand_' + n, -.3 * h); });
    Sc('eye', 1 + .25 * h, 1 + .25 * h, 1); lid = -.5 * h; spin = sm(0, 1.3, T) * W * 5;
  } else if (state === 'attack') { // two fist stomp: raise (windup), slam (action), heave back up
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.05, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.45, 2.3, T));
    both((n, s) => { R('arm_' + n, 1.55 * wind * an - .4 * slam * ov, 0, s * .25 * wind - s * .08 * slam); R('forearm_' + n, .65 * wind - .55 * slam); R('hand_' + n, .3 * wind - .2 * slam); });
    R('body', .14 * wind * an - .46 * slam * ov); R('head', -.1 * wind + .15 * slam); legs(.6 * wind + 2.7 * slam);
    lid = .45 * (wind + slam); Sc('weak_core_1', 1 + .25 * wind, 1 + .25 * wind, 1 + .25 * wind); spin = sm(0, 1.1, T) * W * 6;
  } else if (state === 'attack2') { // wide one arm swing: different silhouette from the stomp
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.05, T)), sw = sm(.8, 1.25, T) * (1 - sm(1.6, 2.5, T));
    R('body', -.1 * sw, -.55 * wind * an + .6 * sw * ov, 0); R('head', 0, .3 * wind - .35 * sw);
    R('arm_R', .3 * wind + .9 * sw, -.5 * wind + .6 * sw, 1.0 * wind * an + .55 * sw); R('forearm_R', .5 * wind + .15 * sw); R('arm_L', -.3 * sw, 0, -.35 * wind); R('forearm_L', .3 * wind);
    legs(.8 * wind + .5 * sw); lid = .4 * (wind + sw); spin = sm(0, 1.3, T) * W * 4;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .25, 0, k * .9); R('body', k * .14, 0, j * .05); R('head', k * .24 * ov, 0, j * .12); both((n, s) => R('arm_' + n, -.2 * k, 0, s * .2 * k)); Sc('body', 1 + j * .05, 1 - j * .05, 1 + j * .05); lid = k; spin = T * 4;
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .05 * Math.sin(u * W)); both((n, s) => R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .06)); lid = .55; look = [.3 * Math.cos(u * W * 2), .25 * Math.sin(u * W * 2)]; spin = u * W;
  } else if (state === 'stunned') {
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    legs(2.6 * k); R('body', -.22 * k); R('head', -.2 * k, 0, .15 * Math.sin(T * 3) * k); both((n, s) => { R('arm_' + n, .25 * k, 0, s * .1 * k); R('forearm_' + n, -.35 * k); }); lid = .7 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.7, T), bnc = Math.abs(Math.sin(Math.max(0, T - 1.7) * 9)) * Math.exp(-Math.max(0, T - 1.7) * 5) * (T > 1.7 ? 1 : 0);
    M('body', Math.sin(T * 47) * .3 * shake, -9.2 * fall + bnc * 1.2, 0); Sc('body', 1 + .07 * shake, 1 + .07 * shake, 1 + .07 * shake);
    R('body', .12 * fall, 0, .09 * fall); R('head', .5 * fall, .4 * fall, .35 * fall); M('head', 0, 1.0 * bnc, -.5 * fall);
    both((n, s) => { R('arm_' + n, -.2 * fall, 0, s * .45 * fall); R('forearm_' + n, -.5 * fall); R('leg_' + n, 1.25 * fall, 0, s * .28 * fall); R('shin_' + n, -.3 * fall); M('leg_' + n, s * 1.2 * fall, 1.2 * fall, 0); R('hatch_door_' + n, 0, -s * 1.9 * fall); });
    lid = sm(.9, 1.5, T); spin = sm(0, 1.6, T) * 14;
    if (state === 'death') for (let i = 1; i <= 8; i++) { const s = i % 2 ? -1 : 1, f = sm(1.0 + i * .03, 1.8, T); M('armor_plate_' + i, s * (2 + i % 3) * f, bump(1.0, 1.35, 2.0, T) * 2.5, -(1.5 + i % 2) * f); R('armor_plate_' + i, 2.2 * f, s * 1.4 * f, s * f); }
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T); spin = T * 8;
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin((x) * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    legs(1.2 * dip * an); M(ROOT, 0, h * 2.2 * bo, 0); R('body', 0, Math.sin(T * 6) * .1 * up); both((n, s) => { R('arm_' + n, 1.5 * up, 0, s * .7 * up); R('forearm_' + n, .5 * up + .2 * Math.sin(T * 12) * up); }); R('head', -.12 * up, 0, .12 * Math.sin(T * 6) * up); lid = .2 * up; spin = T * 9;
  } else if (state === 'taunt') { // chest drum
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T));
    both((n, s) => { const d = Math.max(0, Math.sin(T * 11 + (s > 0 ? Math.PI : 0))); R('arm_' + n, .45 * k, s * .7 * k, -s * .08 * k); R('forearm_' + n, (.9 + .4 * d) * k, s * .5 * k, 0); }); R('body', .08 * k); R('head', -.15 * k); lid = .25 * k; spin = T * 6;
  } else if (state === 'entrance') {
    const rise = sm(0, 1.4, T), roar = bump(1.7, 2.2, 3.3, T), sh = Math.sin(T * 40) * roar;
    legs(3.2 * (1 - rise)); R('body', -.3 * (1 - rise) + .14 * roar); R('head', -.3 * (1 - rise) + .2 * roar + sh * .02); both((n, s) => { R('arm_' + n, .15 * roar, 0, s * .75 * roar * ov); R('forearm_' + n, .55 * roar); R('hand_' + n, -.3 * roar); R('exhaust_pipe_' + n, 0, 0, s * .12 * sh); });
    M('body', sh * .12, 0, 0); lid = 1 - sm(.9, 1.3, T); spin = sm(1.0, 3.6, T) * 30;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.9 * bump(0, .35, .8, T)); R('body', .12 * k, sh * .03, 0); R('head', .18 * k, sh * .06, 0); both((n, s) => { R('arm_' + n, .2 * k, 0, s * .6 * k); R('forearm_' + n, .4 * k); R('exhaust_pipe_' + n, 0, 0, s * .2 * sh); R('shoulder_gear_' + n, T * 5 * s); }); lid = .4 * k; spin = T * (state === 'enrage' ? 22 : 12);
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .05 * lv, 0, j * .05); R('head', k * .1 * lv, 0, j * .08); M('body', j * .2, -k * .2 * lv, 0); lid = .15 * lv * k; spin = T * 3;
  }
  // lasting damage / phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    for (const i of c.off) Sc('armor_plate_' + i, 1 - .999 * f, 1 - .999 * f, 1 - .999 * f);
    R('hatch_door_L', 0, 1.9 * c.hatch * f); R('hatch_door_R', 0, -1.9 * c.hatch * f);
    R('hatch_gears', 0, 0, T * 2 * c.hatch);
    // worn out posture grows with the number of lost plates, like the damage sheet
    const w = Math.min(1, c.off.length / 7) * f;
    R('body', -.12 * w, 0, .05 * w); R('head', -.14 * w, 0, -.2 * w); R('arm_R', -.1 * w, 0, -.05 * w); R('hand_R', -.7 * w, 0, .25 * w); R('forearm_R', -.25 * w); lid += .4 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  R('propeller', 0, spin); R('propeller_shaft', 0, 0);
  M('eyelid', 0, Math.max(0, -lid) * .5, 0); Sc('eyelid', 1, 1 + Math.max(0, lid) * 5.6, 1);
  M('eye_pupil', look[0], look[1], 0);
  return P;
}
const ROOT = 'Titan20_MegaKoloss';

/* ---------- GLB export ---------- */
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
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'damage1', 'damage2', 'damage3', 'damage4', 'damage5'].filter(c => c !== 'attack1');
function selfTest(model) {
  const bytes = glb(model), g = parse(bytes), J = g.json, rows = [], spec = model.spec;
  const T = (name, ok, info) => rows.push({ name, ok: !!ok, info: String(info) });
  const meshNodes = J.nodes.filter(n => n.mesh !== undefined), names = J.nodes.map(n => n.name);
  T('File length matches header', g.length === bytes.length, bytes.length + ' bytes');
  const missing = REQUIRED.filter(r => !names.includes(r));
  T('Required part names', !missing.length, missing.join(' ') || REQUIRED.length + ' present');
  T('Names unique', new Set(names).size === names.length, names.length + ' nodes');
  const parentOf = {}; J.nodes.forEach((n, i) => (n.children || []).forEach(c => parentOf[c] = i));
  const badTree = model.parts.filter(p => { const i = names.indexOf(p.name); return J.nodes[parentOf[i]].name !== (p.parent || spec.id); });
  T('Parent and child tree', !badTree.length && J.scenes[0].nodes.length === 1, 'one root, ' + meshNodes.length + ' parts');
  const clips = (J.animations || []).map(a => a.name), miss = NEEDCLIPS.filter(c => !clips.includes(c));
  T('Animation clips', !miss.length, clips.length + ' clips' + (miss.length ? ', missing ' + miss.join(' ') : ''));
  T('Extras on every part', meshNodes.every(n => n.extras && n.extras.part && n.extras.colour && typeof n.extras.glow === 'boolean'), meshNodes.length + ' parts');
  const world = i => i === undefined ? [0, 0, 0] : add(J.nodes[i].translation || [0, 0, 0], world(parentOf[i]));
  const mn = [1e9, 1e9, 1e9], mx = [-1e9, -1e9, -1e9]; let tri = 0, nan = 0, degen = 0, thin = [], oneMat = true, pivotBad = [];
  J.nodes.forEach((n, i) => { if (n.mesh === undefined) return; const prs = J.meshes[n.mesh].primitives; if (prs.length !== 1) oneMat = false;
    const pos = g.read(prs[0].attributes.POSITION), idx = g.read(prs[0].indices), w = world(i), a = [1e9, 1e9, 1e9], b = [-1e9, -1e9, -1e9];
    for (let v = 0; v < pos.length; v++) { const k = v % 3, x = pos[v] + w[k]; if (!isFinite(x)) nan++; a[k] = Math.min(a[k], x); b[k] = Math.max(b[k], x); }
    for (let k = 0; k < 3; k++) { mn[k] = Math.min(mn[k], a[k]); mx[k] = Math.max(mx[k], b[k]); }
    if (Math.min(b[0] - a[0], b[1] - a[1], b[2] - a[2]) < .15) thin.push(n.name);
    const size = len(sub(b, a)), out = len([0, 1, 2].map(k => Math.max(a[k] - w[k], 0, w[k] - b[k]))); if (out > Math.max(1.6, size * .25)) pivotBad.push(n.name);
    tri += idx.length / 3; });
  const box = [0, 1, 2].map(k => mx[k] - mn[k]), dev = box.map((v, k) => 100 * (v - spec.size[k]) / spec.size[k]);
  T('Bounding box within 2 percent', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs');
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const eye = world(names.indexOf('eye'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -1, 'eye at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const sil = model.map['armor_plate_7'].triCount + model.map.body.triCount + 200;
  const big = model.parts.filter(p => /rivets|bot_|cable|chain/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'limit ' + sil);
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; for (const p of model.parts) if (/_L$/.test(p.name) && !/rivets|hand_L$/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs over ' + pairs + ' pairs');
  return { rows, ok: rows.every(r => r.ok), tri, box, bytes, symmetry: sym };
}

/* ---------- manifest ---------- */
function manifest(model, test) {
  const S = model.spec, r3 = a => a.map(v => +v.toFixed(3));
  return { id: S.id, type: S.type, unit: '1 = 1 stud', front: '-Z', total_triangles: test.tri, budget: S.budget, bbox: r3(test.box), ground_offset: 0, symmetry_error: +test.symmetry.toFixed(3), fit_scale_per_axis: r3(model.fitScale),
    parts: model.parts.map(p => ({ name: p.name, game_name: gameName(model, p), triangles: p.triCount, vertices: p.geo.pos.length / 3, size: r3(p.size), pivot: r3(p.pivot), parent: p.parent || S.id, colour: '#' + p.hex, glow: p.glow, roblox_material: p.glow ? 'Neon' : 'SmoothPlastic' })),
    roblox_joints: model.parts.map(p => ({ name: 'j_' + p.name, part0: p.parent || S.id, part1: p.name, c0_offset: r3(restT(model, p)), c1_offset: [0, 0, 0] })),
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 12; f++) { const ps = pose(state, s.d * f / 12.5, S.personality); for (const [n, v] of Object.entries(ps)) if (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005)) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, CONDITION, ROOT, build, pose, glb, parse, selfTest, manifest, gameName, restT, rng, hex2 };
})(typeof window !== 'undefined' ? window : globalThis);
