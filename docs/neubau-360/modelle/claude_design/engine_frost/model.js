/* FrostForeman engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_FrostForeman', name: 'FrostForeman', type: 'BOSS', seed: 7,
  size: [12, 14, 12], budget: 5000, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { white: 'E4EEF6', blue: '98C8E4', brass: 'BE8C3C', gold: 'EDB62E', yellow: 'F6C83A', dark: '4E5A72',
             stripe: '56C2DC', wood: '9C5B33', ice: 'A6E0F4', icegear: '5B8FB6', pupil: '1C2740', copper: 'B8723F' },
  dims: { headR: 1.95, hammer: 3.1, footW: 2.5, footLen: 3.5 },
  teeth: { gear: 6 },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 58, clonk: 190, whine: 220 }
};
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
/* round shapes: the reference is soft and toy like, so balls and lathe bodies carry the silhouette */
function lathe(prof, n, sx, sz) { // prof = [[y, r], ...] from bottom to top, capped
  const R = prof.map(([y, r]) => Array.from({ length: n }, (_, i) => { const a = i / n * Math.PI * 2; return [Math.cos(a) * r * (sx || 1), y, Math.sin(a) * r * (sz || 1)]; })), T = [];
  for (let k = 0; k < prof.length - 1; k++) for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push([R[k][i], R[k + 1][i], R[k + 1][j]], [R[k][i], R[k + 1][j], R[k][j]]); }
  const b = prof[0][0], t = prof[prof.length - 1][0], L = R[R.length - 1];
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push([[0, b, 0], R[0][i], R[0][j]], [[0, t, 0], L[j], L[i]]); }
  return T;
}
function ball(rx, ry, rz, n, m) { const prof = []; for (let i = 0; i <= m; i++) { const a = -1.36 + 2.72 * i / m; prof.push([Math.sin(a) * ry, Math.cos(a)]); } return lathe(prof, n, rx, rz); }
function ringArc(rx, rz, r, a0, a1, steps, n) { // thick open arc in the XZ plane, angle 0 = front (-Z)
  const rings = []; for (let i = 0; i <= steps; i++) { const a = a0 + (a1 - a0) * i / steps, c = [Math.sin(a) * rx, 0, -Math.cos(a) * rz], o = norm([Math.sin(a) / rx, 0, -Math.cos(a) / rz]);
    rings.push(Array.from({ length: n }, (_, k) => { const b = k / n * Math.PI * 2; return add(c, add(mul(o, Math.cos(b) * r), [0, Math.sin(b) * r, 0])); })); }
  const T = []; for (let i = 0; i < steps; i++) { const am = a0 + (a1 - a0) * (i + .5) / steps, c = [Math.sin(am) * rx, 0, -Math.cos(am) * rz];
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  return T;
}
function strip(xs, top, bot, front, depth) { // curved band that hugs the head (mouth, teeth)
  const T = [], v = (x, y, back) => [x, y, front(x, y) + (back ? depth : 0)];
  for (let i = 0; i < xs.length - 1; i++) { const a = xs[i], b = xs[i + 1], at = top(a), ab = bot(a), bt = top(b), bb = bot(b), c = [(a + b) / 2, (at + ab + bt + bb) / 4, front((a + b) / 2, (at + bb) / 2) + depth / 2];
    const F = [v(a, at), v(b, bt), v(b, bb), v(a, ab)], K = [v(a, at, 1), v(b, bt, 1), v(b, bb, 1), v(a, ab, 1)];
    T.push(...orient([...quad(...F), ...quad(...K), ...quad(F[0], F[1], K[1], K[0]), ...quad(F[3], F[2], K[2], K[3])], c)); }
  for (const i of [0, xs.length - 1]) { const x = xs[i], inner = xs[i ? i - 1 : 1];
    T.push(...orient(quad(v(x, top(x)), v(x, bot(x)), v(x, bot(x), 1), v(x, top(x), 1)), [inner, (top(x) + bot(x)) / 2, front(x, top(x)) + depth / 2])); }
  return T;
}

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, D = spec.dims, TG = spec.teeth.gear, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, ICE = spec.glow.core;
  const disc = (p, r0, r1, d, n, at, ry) => p.add(cyl(r0, r1, d, n), at, [-X, ry || 0, 0]); // faces -Z
  const stud = (p, pos, n, r) => p.add(rivet([pos[0] + (rand() - .5) * .04, pos[1] + (rand() - .5) * .04, pos[2]], norm(n), r || .2));

  /* torso: one fat barrel, the biggest read after the head */
  const body = P('body', null, C.white, [0, 4.6, 0]);
  body.add(lathe([[4.5, 1.7], [5.0, 2.35], [6.0, 2.8], [7.3, 2.95], [8.4, 2.65], [9.0, 2.1], [9.35, 1.2]], 16, 1, .86));
  P('hip', 'body', C.blue, [0, 4.6, 0]).add(lathe([[3.75, 1.35], [4.15, 1.9], [4.65, 1.95]], 12, 1.05, .9)).add(cyl(.7, .7, 4.2, 8), [0, 4.2, 0], [0, 0, X]);
  const trim = P('body_trim', 'body', C.brass, [0, 4.9, 0]);
  trim.add(ringArc(2.3, 1.98, .24, -Math.PI, Math.PI, 16, 4), [0, 4.95, 0]);
  const riv = P('body_rivets', 'body', C.brass, [0, 6.5, -2.4]);
  for (const s of [-1, 1]) for (const [x, y] of [[1.95, 6.0], [2.2, 7.0], [1.0, 5.55]]) { const z = -.86 * 2.85 * Math.sqrt(Math.max(.05, 1 - (x / 2.85) ** 2)); stud(riv, [s * x, y, z], [s * x / 8.1, 0, z / 6], .2); }

  /* chest and back emblems: gold gear with a glowing weak core */
  const emblem = (gn, cn, x, y, z, r, back) => { const f = back ? -1 : 1;
    P(gn, 'body', C.gold, [x, y, z]).add(gear(r, r * .76, .4, TG), [x, y, z]).add(washer(r * .42, r * .66, .3, 8), [x, y, z - .3 * f]);
    disc(P(cn, gn, ICE, [x, y, z - .3 * f], true), r * .45, r * .33, .4, 10, [x, y, z - .36 * f], back ? Math.PI : 0); };
  emblem('chest_gear', 'weak_core_1', 1.45, 7.75, -2.45, .78, false);
  emblem('back_gear', 'weak_core_2', 0, 6.9, 2.5, 1.35, true);

  /* whistle on a gold chain: the foreman read */
  const chain = P('chain', 'body', C.gold, [0, 8.9, -2.1]);
  for (const s of [-1, 1]) chain.add(tube([[s * 1.25, 9.05, -2.05], [s * .85, 8.2, -2.5], [s * .2, 7.2, -2.72]], .11, 5));
  P('whistle', 'chain', C.gold, [0, 7.2, -2.72]).add(cyl(.46, .46, .72, 8), [-.15, 6.62, -2.92], [0, 0, X]).add(bev(.85, .36, .62, .1), [.55, 6.84, -2.92], [0, 0, .08]).add(washer(.12, .32, .25, 6), [0, 7.1, -2.78]);

  /* striped scarf: two colour parts, because the game paints per part */
  const sc = P('scarf', 'body', C.white, [0, 9.2, 0]), st = P('scarf_stripes', 'scarf', C.stripe, [0, 9.2, 0]);
  for (let i = 0; i < 12; i++) { const a = i / 12 * Math.PI * 2 - .26; (i % 2 ? st : sc).add(ringArc(1.8, 1.7, .62, a, a + Math.PI / 6, 2, 6), [0, 9.12, -.05]); }
  const tl = P('scarf_tail', 'scarf', C.white, [-1.75, 9.0, -1.95]), tls = P('scarf_tail_stripes', 'scarf_tail', C.stripe, [-1.75, 9.0, -1.95]);
  for (let i = 0; i < 5; i++) (i % 2 ? tls : tl).add(i % 2 ? box(1.0, .66, .4) : bev(1.0, .66, .4, .1), [-1.95 - i * .06, 8.7 - i * .56, -2.2 - .55 * Math.sin((i + .5) / 5 * 2.4)], [.05, .12, -.08]);
  for (let i = -1; i <= 1; i++) tl.add(box(.22, .5, .24), [-2.22 + i * .3, 5.95, -2.52]);

  /* exhaust pipe on the left of the back */
  P('exhaust_pipe', 'body', C.copper, [-1.9, 7.5, 2.0]).add(tube([[-1.7, 7.4, 2.0], [-2.45, 7.85, 2.7], [-2.75, 8.9, 3.0], [-2.75, 10.7, 3.0]], .46, 7)).add(cyl(.66, .66, .5, 10), [-2.75, 10.85, 3.0]);
  P('exhaust_bands', 'exhaust_pipe', C.brass, [-2.75, 9.0, 3.0]).add(cyl(.6, .6, .34, 10), [-2.75, 9.0, 3.0]).add(cyl(.62, .62, .34, 10), [-2.2, 7.8, 2.6], [.9, 0, .7]);

  /* head: big white ball with a huge friendly face */
  const HC = [0, 11.05, -.1], HR = [D.headR, 1.68, 1.82];
  const front = (x, y) => HC[2] - HR[2] * Math.sqrt(Math.max(.04, 1 - (x / HR[0]) ** 2 - ((y - HC[1]) / HR[1]) ** 2));
  P('head', 'body', C.white, [0, 9.3, -.1]).add(ball(HR[0], HR[1], HR[2], 16, 9), HC);
  const ear = P('head_bolts', 'head', C.blue, [0, 10.9, 0]);
  for (const s of [-1, 1]) ear.add(cyl(.55, .55, .35, 6), [s * 1.97, 10.85, -.1], [0, 0, X]).add(cyl(.26, .26, .3, 6), [s * 2.2, 10.85, -.1], [0, 0, X]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', x = s * .78, y = 11.18, z = front(x, y);
    disc(P('eye_ring_' + n, 'head', C.dark, [x, y, z]), .63, .63, .34, 12, [x, y, z - .02]);
    disc(P('eye_' + n, 'head', spec.glow.eye, [x, y, z - .15], true), .55, .48, .3, 12, [x, y, z - .2]);
    disc(P('eye_pupil_' + n, 'eye_' + n, C.pupil, [x, y, z - .35]), .29, .24, .2, 10, [x - s * .05, y - .02, z - .4]).add(box(.15, .15, .15), [x + .02 - s * .05, y + .1, z - .5]);
    P('eyelid_' + n, 'head', C.white, [x, y + .74, z - .45]).add(box(1.3, .2, .24), [x, y + .66, z - .3]); }
  const mx = [-.98, -.74, -.5, -.25, 0, .25, .5, .74, .98];
  const mtop = x => 10.3 + .2 * (x / .98) ** 2, mbot = x => 9.66 + .8 * (x / .98) ** 2;
  P('mouth', 'head', C.pupil, [0, 10.25, front(0, 10.1)]).add(strip(mx, mtop, mbot, (x, y) => front(x, y) - .08, .24));
  P('teeth', 'mouth', 'F8FBFF', [0, 10.25, front(0, 10.1)]).add(strip(mx.slice(1, -1), x => mtop(x) - .07, x => Math.max(mbot(x) + .08, mtop(x) - .34), (x, y) => front(x, y) - .17, .17));
  /* hard hat */
  const hat = P('hat', 'head', C.yellow, [0, 12.1, -.1]);
  hat.add(lathe([[11.86, 2.42], [12.12, 2.4]], 14, 1, 1.02), [0, 0, -.1]).add(lathe([[12.08, 2.1], [12.65, 2.02], [13.25, 1.7], [13.68, 1.15], [13.9, .45]], 14, 1, 1), [0, 0, -.1]);
  hat.add(bev(.55, .3, 2.0, .1), [0, 13.85, .05]);
  const flake = P('hat_snowflake', 'hat', 'F4FDFF', [0, 12.85, -2.05]);
  for (let i = 0; i < 3; i++) flake.add(box(.16, 1.3, .2), [0, 12.85, -2.04 - i * .012], [0, 0, i * Math.PI / 3]);
  flake.add(washer(.2, .3, .24, 6), [0, 12.85, -2.08]);
  disc(P('weak_core_3', 'hat', ICE, [0, 12.85, -2.15], true), .23, .17, .24, 8, [0, 12.85, -2.18]);

  /* shoulders (mirrored), arms (the hammer arm is bent forward like the reference) */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', c = [s * 3.3, 8.25, 0];
    P('shoulder_pad_' + n, 'body', C.blue, [s * 2.7, 8.2, 0]).add(ball(1.28, 1.18, 1.38, 10, 5), c);
    const gp = [s * 3.55, 8.35, -1.3];
    P('shoulder_gear_' + n, 'shoulder_pad_' + n, C.gold, gp).add(gear(.82, .62, .34, TG), gp, [0, -s * .35, 0]);
    disc(P('shoulder_gem_' + n, 'shoulder_gear_' + n, ICE, [gp[0] + s * .07, gp[1], gp[2] - .2], true), .37, .27, .3, 8, [gp[0] + s * .08, gp[1], gp[2] - .24], -s * .35);
    const hold = s > 0, sh = [s * 3.1, 8.0, .1], el = hold ? [3.95, 6.55, -2.05] : [-4.1, 6.4, .05], wr = hold ? [4.45, 6.4, -4.45] : [-4.35, 4.85, -.45];
    P('upper_arm_' + n, 'body', C.dark, sh).add(tube([sh, el], .52, 8)).add(cyl(.72, .72, 1.25, 10), el, [0, 0, X]);
    const dir = norm(sub(wr, el)), L = t => add(el, mul(sub(wr, el), t));
    P('forearm_' + n, 'upper_arm_' + n, C.white, el).add(beam(L(.14), L(.94), 1.55, 1.6, .45, 1.14));
    P('forearm_band_' + n, 'forearm_' + n, C.brass, wr).add(tube([L(.78), L(1.02)], 1.02, 8)).add(tube([L(.14), L(.3)], .9, 8));
    const hc = hold ? [4.62, 6.4, -5.2] : add(wr, mul(dir, .85)), hand = P('hand_' + n, 'forearm_' + n, C.blue, wr);
    if (hold) { hand.add(bev(1.5, 1.45, 1.5, .4), [hc[0] + .15, hc[1], hc[2] + .15]);
      for (let i = 0; i < 3; i++) hand.add(box(1.05, .4, .62), [hc[0] - .2, hc[1] + .46 - i * .46, hc[2] - .72]);
      hand.add(box(.55, .5, 1.1), [hc[0] - .72, hc[1] + .55, hc[2] - .05]); }
    else { hand.add(bev(1.5, 1.35, 1.65, .42), hc);
      for (let i = 0; i < 3; i++) hand.add(box(.46, .95, .55), [hc[0] + (i - 1) * .48, hc[1] - .78, hc[2] - .45]);
      hand.add(box(.5, .85, .55), [hc[0] + .85, hc[1] - .25, hc[2] - .35], [0, 0, .25]); } }

  /* ice hammer, carried by the right hand */
  const grip = [4.62, 6.4, -5.2], low = [4.3, 3.55, -4.6], high = [5.5, 10.3, -5.5];
  P('hammer_handle', 'hand_R', C.wood, grip).add(tube([low, high], .34, 8));
  const caps = P('hammer_caps', 'hammer_handle', C.brass, grip);
  for (const [a, b, r] of [[0, .08, .52], [.27, .31, .42], [.6, .64, .42], [.86, .96, .55]]) { const q = t => add(low, mul(sub(high, low), t)); caps.add(tube([q(a), q(b)], r, 6)); }
  const hh = [5.6, 11.3, -5.65], W = D.hammer, hr = [0, .1, -.08];
  const onHead = v => add(rot(v, hr), hh);
  P('hammer_head', 'hammer_handle', C.ice, [5.5, 10.3, -5.5]).add(bev(W, 2.7, 3.3, .5), hh, hr);
  const hg = P('hammer_gears', 'hammer_head', C.icegear, hh);
  hg.add(gear(.72, .53, .2, TG), onHead([-.4, -.2, -1.67]), hr).add(gear(.48, .34, .2, TG), onHead([.62, .5, -1.67]), hr);
  hg.add(gear(.78, .57, .2, TG), onHead([-W / 2 - .02, -.05, .2]), [0, -X + .1, -.08]);
  const shine = P('hammer_shine', 'hammer_head', 'E8FAFF', onHead([-.9, .6, -1.68]));
  shine.add(box(.2, 1.5, .18), onHead([-1.12, .15, -1.68]), hr).add(box(.9, .18, .2), onHead([-.62, .98, -1.69]), hr);

  /* legs: short and thick */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.45, 4.4, 0], knee = [s * 1.8, 2.75, 0], ank = [s * 2.0, 1.15, 0];
    P('leg_' + n, 'body', C.white, hip).add(beam(hip, knee, 1.55, 1.7, .48, .9));
    P('knee_joint_' + n, 'leg_' + n, C.dark, knee).add(cyl(.66, .66, 2.0, 8), knee, [0, 0, X]);
    P('shin_' + n, 'leg_' + n, C.white, knee).add(beam(knee, ank, 2.05, 2.1, .6, .86));
    const k = [s * 1.95, 2.35, -1.18];
    P('knee_gear_' + n, 'shin_' + n, C.gold, k).add(gear(.78, .58, .34, TG), k);
    disc(P('knee_gem_' + n, 'knee_gear_' + n, ICE, [k[0], k[1], k[2] - .2], true), .36, .26, .3, 8, [k[0], k[1], k[2] - .24]);
    P('foot_' + n, 'shin_' + n, C.white, ank).add(bev(D.footW, 1.05, D.footLen, .45), [s * 2.15, .85, -.35]);
    P('foot_toe_' + n, 'foot_' + n, C.blue, ank).add(bev(D.footW * .86, .75, 1.3, .32), [s * 2.15, 1.05, -.35 - D.footLen * .37]);
    P('sole_' + n, 'foot_' + n, C.brass, ank).add(box(D.footW + .16, .3, D.footLen + .18), [s * 2.15, .15, -.35]); }

  const N0 = [0, 9.3, -.1], inHead = p => p && (p.name === 'head' || inHead(map[p.parent]));
  for (const p of parts) if (inHead(p)) { const f = v => add(N0, mul(sub(v, N0), 1.16)); p.tris = p.tris.map(t => t.map(f)); p.pivot = f(p.pivot); }
  /* fit to the target box: per axis factor stays near 1, footprint centred, feet on Y 0 */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const fb = bounds(parts.filter(p => /^sole_/.test(p.name)).flatMap(p => p.tris));
  const off = [(fb.min[0] + fb.max[0]) / 2, bb.min[1], (fb.min[2] + fb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k };
}
function bounds(tris) { const min = [1e9, 1e9, 1e9], max = [-1e9, -1e9, -1e9]; for (const t of tris) for (const v of t) for (let i = 0; i < 3; i++) { if (v[i] < min[i]) min[i] = v[i]; if (v[i] > max[i]) max[i] = v[i]; } return { min, max }; }
const hex2 = h => [0, 2, 4].map(i => parseInt(h.substr(i, 2), 16) / 255);
const lin = c => c <= .04045 ? c / 12.92 : Math.pow((c + .055) / 1.055, 2.4);
/* indexed buffers. Normals are smoothed across soft edges (under 44 degrees) so the toy shapes read round,
   and the vertex colour carries a painted top light and a cool underside. */
function finish(p) {
  const base = hex2(p.hex), at = new Map(), faces = []; let degenerate = 0;
  const vk = v => Math.round(v[0] * 1e3) + ',' + Math.round(v[1] * 1e3) + ',' + Math.round(v[2] * 1e3);
  for (const t of p.tris) { const c = cross(sub(t[1], t[0]), sub(t[2], t[0])); if (len(c) < 1e-6) { degenerate++; continue; }
    const f = { t, c, n: norm(c) }; faces.push(f); for (const v of t) { const k = vk(v); (at.get(k) || at.set(k, []).get(k)).push(f); } }
  const b = bounds(p.tris), h = b.max[1] - b.min[1] || 1;
  const pos = [], nrm = [], col = [], idx = [], seen = new Map();
  for (const f of faces) for (const v of f.t) {
    let n = [0, 0, 0]; for (const g of at.get(vk(v))) if (dot(g.n, f.n) > .72) n = add(n, g.c); n = norm(n);
    const r = sub(v, p.pivot), key = vk(r) + '|' + n.map(x => Math.round(x * 100)).join();
    let i = seen.get(key);
    if (i === undefined) { i = pos.length / 3; seen.set(key, i); pos.push(...r); nrm.push(...n);
      const u = (v[1] - b.min[1]) / h, s = p.glow ? 1 : .9 + .14 * u, cool = p.glow ? 0 : Math.max(0, -n[1]) * .12;
      col.push(Math.min(1, base[0] * (s - cool)), Math.min(1, base[1] * (s - cool * .6)), Math.min(1, base[2] * (s - cool * .2))); }
    idx.push(i);
  }
  p.geo = { pos: new Float32Array(pos), nrm: new Float32Array(nrm), col: new Float32Array(col), idx: new Uint16Array(idx) };
  p.triCount = idx.length / 3; p.size = [0, 1, 2].map(i => b.max[i] - b.min[i]); p.bounds = b; p.degenerate = degenerate;
}
/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const STATES = {
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 },
  alert: { d: 1.3, w: .25, a: .35, r: .7 }, attack: { d: 2.7, w: 1.3, a: .3, r: 1.1 }, attack2: { d: 2.6, w: 1.1, a: .45, r: 1.05 },
  hit: { d: .7, w: .08, a: .2, r: .42 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 }, stunned: { d: 3.0, w: .5, a: 1.8, r: .7 },
  death: { d: 3.2, w: 1.0, a: 1.2, r: 1.0 }, respawn: { d: 1.8, w: .2, a: 1.0, r: .6 }, victory: { d: 2.8, w: .4, a: 1.8, r: .6 },
  taunt: { d: 2.2, w: .4, a: 1.3, r: .5 }, entrance: { d: 3.6, w: 1.0, a: 1.6, r: 1.0 }, phase2: { d: 2.0, w: .5, a: .7, r: .8 },
  phase3: { d: 2.3, w: .6, a: .8, r: .9 }, enrage: { d: 2.2, w: .5, a: 1.2, r: .5 }
};
// Lasting condition per phase: phase 3 drops the hammer and swells the chest core.
const CONDITION = { phase2: { drop: 0, core: 1.25 }, phase3: { drop: 1, core: 1.7 } };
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
  // crouch: the body sinks while legs and shins move back up, so the feet stay planted
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .5, 0); M('shin_' + n, 0, c * .5, 0); R('leg_' + n, c * .22); R('shin_' + n, -c * .44); R('foot_' + n, c * .22); }); };
  const mouth = (x, y) => Sc('mouth', x, y, 1);
  let lid = 0, look = [0, 0], scarf = 0, spin = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .015 * b * bo, 1 + .03 * b * bo, 1 + .015 * b * bo); Sc('head', 1 - .012 * b, 1 - .025 * b, 1 - .012 * b);
    R('head', .03 * Math.sin(u * W - .9), .16 * Math.sin(u * W), .03 * Math.sin(u * W - .4));
    both((n, s) => { R('upper_arm_' + n, .04 * Math.sin(u * W - .6), 0, s * .03 * b); R('forearm_' + n, .05 * Math.sin(u * W - 1.2)); });
    R('hand_R', .05 * Math.sin(u * W - 1.8)); R('whistle', .1 * Math.sin(u * W - 1.4), 0, .16 * Math.sin(u * W - .7)); scarf = .09 * Math.sin(u * W - 1.0);
    lid = Math.max(bump(.30, .33, .36, u), bump(.79, .815, .84, u)); look = [.11 * Math.sin(u * W), .07 * Math.sin(u * W * 2)]; spin = u * W / 8;
  } else if (state === 'walk') {
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .34 * sw); R('shin_' + n, -.45 * lift - .1 * sw); R('foot_' + n, .45 * lift - .24 * sw); M('leg_' + n, 0, lift * .25, 0);
      R('upper_arm_' + n, (s > 0 ? -.1 : -.34) * sw); R('forearm_' + n, -.14 * Math.sin(ph - .7)); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .3, (step - .65) * .45 * bo, 0); R('body', -.04, Math.sin(u * W) * .09, -Math.sin(u * W) * .05);
    R('head', .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .6) * .06); R('hand_R', .06 * Math.sin(u * W * 2 - .8));
    R('whistle', .2 * Math.sin(u * W * 2 - .9), 0, .25 * Math.sin(u * W - .8)); scarf = .22 * Math.sin(u * W * 2 - 1.2); lid = .08; spin = u * W / 4;
  } else if (state === 'alert') {
    const j = bump(.0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    legs(j * .5 * an); M('body', 0, h * .8 * bo, 0); R('head', .16 * h * ov); both((n, s) => R('upper_arm_' + n, .1 * h, 0, s * .28 * h));
    both((n) => { Sc('eye_' + n, 1 + .25 * h, 1 + .25 * h, 1); }); lid = -.6 * h; mouth(1 - .3 * h, 1 + .5 * h); scarf = -.4 * h; R('whistle', -.7 * h);
  } else if (state === 'attack') { // two handed hammer slam: long, readable windup
    const wind = sm(0, 1.15, T) * (1 - sm(1.3, 1.48, T)), slam = sm(1.3, 1.52, T) * (1 - sm(1.85, 2.7, T)), hold = bump(.7, 1.2, 1.32, T);
    R('upper_arm_R', 1.6 * wind * an + .3 * slam, 0, .2 * wind); R('forearm_R', .7 * wind); R('hand_R', .15 * wind * an - 1.85 * slam * ov);
    R('upper_arm_L', 1.35 * wind + 1.05 * slam, 0, .55 * wind + .5 * slam); R('forearm_L', .7 * wind + .55 * slam);
    R('body', .2 * wind * an - .34 * slam * ov, -.18 * wind + .1 * slam, 0); R('head', -.1 * wind + .2 * slam);
    legs(.35 * wind + .85 * slam); lid = .35 * wind; mouth(1 - .2 * wind + .15 * slam, 1 + .7 * slam - .4 * wind);
    Sc('weak_core_1', 1 + .5 * wind, 1 + .5 * wind, 1 + .5 * wind); M('head', Math.sin(T * 40) * .05 * hold, 0, 0); scarf = -.35 * wind + .6 * slam; spin = sm(0, 1.3, T) * W;
  } else if (state === 'attack2') { // whistle blow: chest puffs, ice cubes fly. Very different outline from the slam
    const wind = sm(0, .9, T) * (1 - sm(1.1, 1.25, T)), blow = sm(1.1, 1.3, T) * (1 - sm(1.9, 2.5, T));
    Sc('body', 1 + .1 * wind * an - .04 * blow, 1 + .08 * wind - .06 * blow, 1 + .12 * wind * an - .05 * blow);
    R('body', .12 * wind - .18 * blow * ov); R('head', .22 * wind - .12 * blow); Sc('head', 1 + .05 * wind, 1 - .03 * wind, 1 + .05 * wind);
    R('upper_arm_L', 1.45 * wind + 1.7 * blow, 0, -.5 * wind + .2 * blow); R('forearm_L', .9 * wind - .2 * blow);
    R('upper_arm_R', -.15 * wind, 0, .8 * wind + .75 * blow); M('whistle', 0, 1.6 * (wind + blow), -.5 * (wind + blow)); Sc('whistle', 1 + .25 * blow, 1 + .25 * blow, 1 + .25 * blow);
    mouth(1 - .45 * blow - .2 * wind, 1 + .9 * blow); lid = .55 * wind; legs(.4 * wind + .25 * blow); scarf = -.2 * wind + .7 * blow;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .2, 0, k * .7); R('body', k * .16, 0, j * .06); R('head', k * .28 * ov, 0, j * .16); both((n, s) => R('upper_arm_' + n, -.2 * k, 0, s * .22 * k));
    Sc('body', 1 + j * .09, 1 - j * .09, 1 + j * .09); lid = k; mouth(1 - .45 * k, 1 + .6 * k); scarf = -.5 * j;
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .04 * Math.cos(u * W), 0, .06 * Math.sin(u * W));
    both((n, s) => R('upper_arm_' + n, .08 * Math.sin(u * W + s), 0, s * .06)); lid = .5; look = [.1 * Math.cos(u * W * 2), .1 * Math.sin(u * W * 2)]; mouth(.8, .7); spin = u * W;
  } else if (state === 'stunned') {
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    legs(1.0 * k); R('body', -.24 * k); R('head', -.18 * k, 0, .2 * Math.sin(T * 3) * k); R('upper_arm_L', .2 * k, 0, -.15 * k); R('forearm_L', -.2 * k);
    R('upper_arm_R', -.15 * k, 0, .1 * k); R('hand_R', -.9 * k); lid = .75 * k; mouth(1 - .3 * k, 1 - .4 * k); R('hat', 0, 0, .18 * k);
  } else if (state === 'death') { // shake, puff up, sit down with a bump, everything goes flying, pop
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.55, T), after = Math.max(0, T - 1.55), bnc = T > 1.55 ? Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) : 0;
    M('body', Math.sin(T * 47) * .22 * shake, -1.5 * fall + bnc * .8, .4 * fall); Sc('body', 1 + .13 * shake, 1 + .1 * shake, 1 + .13 * shake);
    R('body', .2 * fall, 0, .1 * fall); R('head', .25 * fall, .4 * fall, .3 * fall);
    both((n, s) => { R('upper_arm_' + n, -.15 * fall, 0, s * .55 * fall); R('forearm_' + n, -.3 * fall); R('leg_' + n, 1.0 * fall, 0, s * .4 * fall); R('foot_' + n, -.5 * fall); });
    const hatUp = bump(1.0, 1.4, 2.1, T); M('hat', -1.2 * sm(1.0, 1.9, T), hatUp * 2.4, 0); R('hat', 0, 0, 1.0 * sm(1.0, 1.9, T));
    M('hammer_handle', 1.0 * fall, -.6 * fall, 0); R('hammer_handle', -.4 * fall, 0, -.9 * fall);
    lid = sm(.9, 1.4, T); mouth(1 - .3 * shake, 1 + .5 * shake - .65 * fall); scarf = .5 * fall;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .1 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    legs(.55 * dip * an); M(ROOT, 0, h * 1.6 * bo, 0); R('body', 0, Math.sin(T * 6) * .14 * up);
    R('upper_arm_L', .3 * up, 0, -1.9 * up); R('forearm_L', .7 * up + .3 * Math.sin(T * 12) * up); R('upper_arm_R', .85 * up, 0, .25 * up); R('hand_R', .25 * up + .2 * Math.sin(T * 12) * up);
    R('head', .1 * up, 0, .15 * Math.sin(T * 6) * up); mouth(1 + .15 * up, 1 + .5 * up); lid = .25 * up; scarf = -.6 * h; R('whistle', -.5 * h, 0, .4 * Math.sin(T * 9) * up);
  } else if (state === 'taunt') { // signature: taps the hard hat with a proud nod
    const k = sm(0, .5, T) * (1 - sm(1.7, 2.2, T)), tap = Math.max(0, Math.sin(T * 12)) * bump(.5, .8, 1.7, T);
    R('upper_arm_L', 1.1 * k, 0, -1.6 * k); R('forearm_L', (1.3 + .3 * tap) * k, 0, -.5 * k); R('head', -.1 * k - .08 * tap, 0, -.12 * k);
    M('hat', 0, -.12 * tap, 0); R('body', .1 * k); lid = .35 * k; mouth(1 + .2 * k, 1 + .2 * k);
  } else if (state === 'entrance') {
    const rise = sm(0, 1.4, T), roar = bump(1.7, 2.2, 3.3, T), sh = Math.sin(T * 40) * roar;
    legs(1.1 * (1 - rise)); R('body', -.35 * (1 - rise) + .14 * roar); R('head', -.3 * (1 - rise) + .18 * roar + sh * .025);
    R('upper_arm_L', .2 * roar, 0, -1.0 * roar * ov); R('forearm_L', .5 * roar); R('upper_arm_R', .8 * roar, 0, .25 * roar); R('hand_R', .3 * roar);
    M('body', sh * .1, 0, 0); lid = 1 - sm(.9, 1.3, T); mouth(1 + .1 * roar, 1 + .9 * roar); scarf = -.6 * roar + sh * .1;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 1.4 : 1;
    legs(.4 * bump(0, .35, .8, T)); Sc('body', 1 + .08 * k, 1 + .06 * k, 1 + .08 * k); R('body', .12 * k, sh * .04 * fast, 0); R('head', .18 * k, sh * .08 * fast, 0);
    R('upper_arm_L', .25 * k, 0, -.95 * k); R('forearm_L', .55 * k); R('upper_arm_R', .6 * k, 0, .35 * k); R('exhaust_pipe', 0, 0, .14 * sh); lid = .45 * k; mouth(1, 1 + .7 * k); scarf = -.4 * k + sh * .1; spin = sm(0, S.d, T) * W * (state === 'enrage' ? 4 : 2);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    if (c.drop) Sc('hammer_handle', 1 - .999 * f, 1 - .999 * f, 1 - .999 * f);
    if (c.drop) { R('upper_arm_L', 0, 0, -.55 * f); R('upper_arm_R', .2 * f, 0, .55 * f); R('forearm_L', .45 * f); R('forearm_R', .1 * f); }
    Sc('weak_core_1', 1 + (c.core - 1) * f, 1 + (c.core - 1) * f, 1 + (c.core - 1) * f);
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  // feet stay planted: legs counter the lean of the body they hang from
  if (P.body && state !== 'death') { const b = P.body.r; both(n => R('leg_' + n, -b[0], -b[1], -b[2])); }
  if (P.body) { const k = P.body.s; both(n => Sc('leg_' + n, 1 / k[0], 1 / k[1], 1 / k[2])); }
  R('chest_gear', 0, 0, spin); R('back_gear', 0, 0, -spin);
  R('scarf_tail', scarf, 0, scarf * .25);
  both(n => { M('eyelid_' + n, 0, Math.max(0, -lid) * .3, 0); Sc('eyelid_' + n, 1, 1 + Math.max(0, lid) * 6.2, 1); M('eye_pupil_' + n, look[0], look[1], -Math.max(0, lid) * 0); });
  return P;
}
const ROOT = 'Boss_FrostForeman';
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
const REQUIRED = ['body', 'head', 'eye_L', 'eye_R', 'eye_pupil_L', 'eye_pupil_R', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'hat', 'scarf', 'whistle', 'teeth', 'mouth', 'upper_arm_L', 'upper_arm_R', 'forearm_L', 'forearm_R', 'hand_L', 'hand_R', 'hammer_handle', 'hammer_head', 'leg_L', 'leg_R', 'foot_L', 'foot_R', 'exhaust_pipe'];
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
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
  const sl = ['sole_L', 'sole_R'].map(n => { const i = names.indexOf(n), pos = g.read(J.meshes[J.nodes[i].mesh].primitives[0].attributes.POSITION), w = world(i), a = [1e9, 1e9], b = [-1e9, -1e9];
    for (let v = 0; v < pos.length; v += 3) [0, 2].forEach((k, j) => { a[j] = Math.min(a[j], pos[v + k] + w[k]); b[j] = Math.max(b[j], pos[v + k] + w[k]); }); return { a, b }; });
  const fc = [0, 1].map(j => (Math.min(sl[0].a[j], sl[1].a[j]) + Math.max(sl[0].b[j], sl[1].b[j])) / 2);
  T('Origin at footprint centre (feet)', Math.abs(fc[0]) < .05 && Math.abs(fc[1]) < .05, fc[0].toFixed(3) + ' / ' + fc[1].toFixed(3));
  const eye = world(names.indexOf('eye_L')), bk = world(names.indexOf('back_gear'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < bk[2] - 1, 'eye z ' + eye[2].toFixed(2) + ', back emblem z ' + bk[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const sil = Math.max(...['body', 'head', 'hat'].map(n => model.map[n].triCount));
  const big = model.parts.filter(p => /rivets|stripes|shine|bands|band_|gears|bolts|snowflake|teeth/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than the biggest silhouette part', !big.length, big.map(p => p.name + ' ' + p.triCount).join(' ') || 'limit ' + sil);
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; const mid = (model.map.head.bounds.min[0] + model.map.head.bounds.max[0]) / 2; for (const p of model.parts) if (/_L$/.test(p.name) && !/arm|hand|forearm/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0] - 2 * mid), Math.abs(p.bounds.max[0] + q.bounds.min[0] - 2 * mid), Math.abs(p.bounds.min[1] - q.bounds.min[1])); }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs over ' + pairs + ' pairs, arms left out: the hammer arm is bent as in the reference');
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
