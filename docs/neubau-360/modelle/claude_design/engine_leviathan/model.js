/* LeviathanBell engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_LeviathanBell', name: 'LeviathanBell', type: 'BOSS', seed: 11,
  // Height is the brief's 14. Width and depth follow the reference sheet (brief guide value was 12 x 14 x 12).
  size: [8.0, 14, 11.0], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', mouth: 'FF7A1A' },
  palette: { teal: '2F7480', tealDark: '245662', copper: 'C98A3C', brass: 'E0AC48', brassDark: '9A6A2A', cream: 'E8BF80', creamDark: 'B08552', dark: '2F3A40', rivet: 'F6D27A', pupil: '241812', white: 'FFFFFF', pink: 'E07BB4', green: '8FCB7E' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 48, clonk: 165, whine: 150 }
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
/* superellipse loft along Y: the chunky rounded volume used for torso, head, limbs.
   rings = [y, half width, half depth, z offset]; e 2 = round, 4 = soft box */
function loft(rings, n, e) {
  const k = 2 / (e || 3), T = [];
  const R = rings.map(q => Array.from({ length: n }, (_, i) => { const a = (i + .5) / n * Math.PI * 2, c = Math.cos(a), s = Math.sin(a);
    return [Math.sign(c) * Math.pow(Math.abs(c), k) * q[1], q[0], Math.sign(s) * Math.pow(Math.abs(s), k) * q[2] + (q[3] || 0)]; }));
  for (let r = 0; r < R.length - 1; r++) for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push([R[r][i], R[r + 1][i], R[r + 1][j]], [R[r][i], R[r + 1][j], R[r][j]]); }
  const A = R[0], B = R[R.length - 1];
  for (let i = 1; i < n - 1; i++) T.push([A[0], A[i], A[i + 1]], [B[0], B[i + 1], B[i]]);
  return T;
}
/* half barrel lid along X, flat side down */
function halfBarrel(w, r, rz, n, x0) {
  const T = [], P = (x, i) => { const a = i / n * Math.PI; return [x + (x0 || 0), Math.sin(a) * r, -Math.cos(a) * rz]; }, h = w / 2, c = [(x0 || 0), r * .4, 0];
  for (let i = 0; i < n; i++) { T.push(...quad(P(-h, i), P(h, i), P(h, i + 1), P(-h, i + 1))); }
  T.push(...quad(P(-h, 0), P(h, 0), P(h, n), P(-h, n)));
  for (const x of [-h, h]) for (let i = 1; i < n; i++) T.push([P(x, 0), P(x, i), P(x, i + 1)]);
  return orient(T, c);
}

/* ---------- builder ---------- */
// loft with a free centre line, used for the bent tail: rings = [centre, radius]
function hose(path, n) {
  const T = [], rings = path.map(([p, r], i) => { const d = norm(sub(path[Math.min(i + 1, path.length - 1)][0], path[Math.max(i - 1, 0)][0]));
    const u = norm(cross(d, [1, 0, 0])), v = cross(d, u);
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * r), mul(v, Math.sin(a) * r))); }); });
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i][0], path[i + 1][0]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [path.length - 1, path.length - 2]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q][0]));
  return T;
}
function prism(pts, y0, y1) { // convex outline in x,z extruded along y
  const T = [], A = pts.map(p => [p[0], y0, p[1]]), B = pts.map(p => [p[0], y1, p[1]]), n = pts.length;
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...quad(A[i], A[j], B[j], B[i])); }
  for (let i = 1; i < n - 1; i++) T.push([A[0], A[i], A[i + 1]], [B[0], B[i + 1], B[i]]);
  const c = [pts.reduce((s, p) => s + p[0], 0) / n, (y0 + y1) / 2, pts.reduce((s, p) => s + p[1], 0) / n];
  return orient(T, c);
}
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X];
  // superellipsoid radius of a loft ring, used to sit details exactly on a surface
  const surfZ = (x, a, b, zc, e, dir) => zc + dir * b * Math.pow(Math.max(0, 1 - Math.pow(Math.min(1, Math.abs(x / a)), e)), 1 / e);
  // a part built facing -Z at the origin, then turned by yaw and moved
  const facing = (t, at, yaw) => t.map(q => q.map(v => add(rot(v, [0, yaw, 0]), at)));

  /* ---- torso: teal riveted barrel ---- */
  const body = P('body', null, C.teal, [0, 4.6, 0]);
  body.add(loft([[4.0, 1.15, 1.25, .1], [4.7, 1.85, 2.05, 0], [6.1, 2.35, 2.6, -.2], [7.6, 2.45, 2.7, -.3], [8.7, 2.2, 2.4, -.55], [9.5, 1.65, 1.85, -.9]], 16, 2.6));
  const seams = P('body_seams', 'body', C.tealDark, [0, 6.9, -2.8]);
  const bz = (x, y) => { const t = y < 6.1 ? [2.05 + .55 * (y - 4.7) / 1.4, 0 - .2 * (y - 4.7) / 1.4, 1.85 + .5 * (y - 4.7) / 1.4] : y < 7.6 ? [2.6 + .1 * (y - 6.1) / 1.5, -.2 - .1 * (y - 6.1) / 1.5, 2.35 + .1 * (y - 6.1) / 1.5] : [2.7 - .3 * (y - 7.6) / 1.1, -.3 - .25 * (y - 7.6) / 1.1, 2.45 - .25 * (y - 7.6) / 1.1]; return { b: t[0], zc: t[1], a: t[2], x }; };
  const zf = (x, y) => { const q = bz(x, y); return surfZ(x, q.a, q.b, q.zc, 2.6, -1); }, zb = (x, y) => { const q = bz(x, y); return surfZ(x, q.a, q.b, q.zc, 2.6, 1); };
  for (const x of [-1.15, 1.15]) seams.add(tube([[x, 5.0, zf(x, 5.0)], [x, 6.1, zf(x, 6.1)], [x, 7.6, zf(x, 7.6)], [x, 8.9, zf(x, 8.7) + .15]], .09, 4));
  seams.add(tube([[-1.9, 5.25, zf(1.9, 5.25)], [-.8, 5.15, zf(.8, 5.15)], [.8, 5.15, zf(.8, 5.15)], [1.9, 5.25, zf(1.9, 5.25)]], .09, 4));
  seams.add(tube([[0, 4.9, zb(0, 4.9)], [0, 6.3, zb(0, 6.3)]], .09, 4));
  const collar = P('collar', 'body', C.brass, [0, 9.3, -1.2]);
  collar.add(loft([[9.02, 2.14, 2.34, -.75], [9.3, 2.24, 2.46, -.85], [9.55, 2.0, 2.2, -.95]], 12, 2.6));
  const riv = P('body_rivets', 'body', C.rivet, [0, 7, -2.6]);
  for (const s of [-1, 1]) {
    for (const y of [5.6, 6.5, 7.45, 8.4]) riv.add(rivet([s * 1.42, y, zf(1.42, y)], norm([s * .35, 0, -1]), .13));
    for (const y of [5.3, 8.1]) riv.add(rivet([s * .5, y, zb(.5, y)], [0, 0, 1], .13));
  }
  for (const x of [-1.55, -.8, 0, .8, 1.55]) riv.add(rivet([x, 9.28, surfZ(x, 2.24, 2.46, -.85, 2.6, -1)], norm([x * .4, 0, -1]), .13));

  /* chest gear and weak points */
  const cgz = zf(0, 6.9) - .12;
  P('chest_gear', 'body', C.brass, [0, 6.9, cgz]).add(gear(1.32, 1.02, .34, 7), [0, 6.9, cgz]);
  P('chest_ring', 'body', C.brassDark, [0, 6.9, cgz]).add(washer(.68, .9, .34, 8), [0, 6.9, cgz - .12]);
  P('weak_core_1', 'body', G_.core, [0, 6.9, cgz], true).add(cyl(.72, .46, .46, 10), [0, 6.9, cgz - .24], front);
  const bgz = zb(0, 7.9) + .12;
  P('back_gear', 'body', C.brass, [0, 7.9, bgz]).add(gear(1.18, .9, .34, 7), [0, 7.9, bgz]);
  P('weak_core_2', 'body', G_.core, [0, 7.9, bgz], true).add(cyl(.66, .42, .44, 10), [0, 7.9, bgz + .24], back);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', x = s * 1.66, y = 8.0, z = zf(1.66, 8.0);
    P('porthole_' + n, 'body', C.brass, [x, y, z]).add(facing(washer(.34, .55, .3, 7), [x, y, z - .03], -s * .5));
    P('porthole_glass_' + n, 'porthole_' + n, C.dark, [x, y, z]).add(facing(place(cyl(.4, .34, .2, 7), [0, 0, 0], front), [x, y, z], -s * .5));
  }
  /* barnacles: deterministic scatter, little six sided cups */
  const bp = P('barnacles_pink', 'body', C.pink, [0, 7, 0]), bg = P('barnacles_green', 'body', C.green, [0, 7, 0]);
  const barn = (p, x, y, dir, r) => { const z = dir < 0 ? zf(Math.abs(x), y) : zb(Math.abs(x), y), yaw = dir < 0 ? -x * .22 : Math.PI + x * .22;
    p.add(facing(place(cyl(r, r * .55, .24, 5), [0, 0, 0], front), [x, y, z], yaw)); };
  barn(bp, -1.95, 6.55, -1, .24); barn(bp, -1.7, 6.2, -1, .17); barn(bp, 1.85, 5.6, -1, .2); barn(bp, 1.6, 6.9, 1, .26);
  barn(bg, 1.9, 6.55, -1, .24); barn(bg, 1.62, 6.2, -1, .16); barn(bg, -1.75, 5.2, -1, .17); barn(bg, -1.55, 7.7, 1, .24);

  /* ---- head: copper whale head pushed forward ---- */
  const hz = -2.15, HR = [[10.3, 1.95, 2.4, -2.25], [10.95, 2.3, 2.8, -2.25], [11.7, 2.3, 2.75, -2.1], [12.4, 2.0, 2.3, -1.8], [12.95, 1.45, 1.65, -1.55], [13.2, .7, .85, -1.45]];
  P('head_or_core', 'body', C.copper, [0, 9.7, -1.0]).add(loft(HR, 18, 2.2));
  const headZ = (x, y) => { let i = 0; while (i < HR.length - 2 && y > HR[i + 1][0]) i++; const a = HR[i], b = HR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))), m = j => a[j] + (b[j] - a[j]) * k; return surfZ(x, m(1), m(2), m(3), 2.2, -1); };
  const headX = y => { let i = 0; while (i < HR.length - 2 && y > HR[i + 1][0]) i++; const a = HR[i], b = HR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))); return a[1] + (b[1] - a[1]) * k; };
  const hseam = P('head_bands', 'head_or_core', C.brassDark, [0, 12.6, -2.2]);
  hseam.add(tube([[0, 11.3, headZ(0, 11.3)], [0, 11.9, headZ(0, 11.9)], [0, 12.4, headZ(0, 12.4)], [0, 12.95, headZ(0, 12.95)], [0, 13.2, -1.6]], .11, 4));
  for (const s of [-1, 1]) hseam.add(tube([[s * headX(10.9) * .99, 12.3, -1.3], [s * 1.9, 12.45, -1.5], [s * 1.35, 12.97, -1.5], [0, 13.24, -1.45]], .1, 4));
  const hriv = P('head_rivets', 'head_or_core', C.rivet, [0, 12.4, -3.6]);
  for (const y of [11.55, 12.1, 12.65]) for (const s of [-1, 1]) hriv.add(rivet([s * .32, y, headZ(.32, y)], norm([0, .35, -1]), .12));
  for (const s of [-1, 1]) for (const [y, z] of [[11.4, -.9], [12.1, -.9], [10.95, -.6]]) hriv.add(rivet([s * headX(y) * .95, y, z], [s, 0, 0], .14));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const gx = s * (headX(11.6) - .02);
    P('head_gear_' + n, 'head_or_core', C.brass, [gx, 11.75, -1.75]).add(gear(.55, .4, .26, 5).map(t => t.map(v => add(rot(v, [0, X, 0]), [gx, 11.75, -1.75]))));
    const ex = s * 1.2, ey = 11.55, ez = headZ(1.2, 11.55) - .02, yaw = -s * .32, at = [ex, ey, ez];
    P('eye_ring_' + n, 'head_or_core', C.brassDark, at).add(facing(washer(.5, .72, .3, 8), add(at, rot([0, 0, -.02], [0, yaw, 0])), yaw));
    P('eye_' + n, 'head_or_core', G_.eye, at, true).add(facing(place(cyl(.56, .46, .28, 10), [0, 0, -.08], front), at, yaw));
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, add(at, rot([0, 0, -.22], [0, yaw, 0]))).add(facing(place(cyl(.34, .24, .18, 10), [-s * .04, -.02, -.27], front), at, yaw));
    P('eye_glint_' + n, 'eye_pupil_' + n, C.white, add(at, rot([0, 0, -.36], [0, yaw, 0]))).add(facing(place(cyl(.11, .08, .16, 6), [-.1, .12, -.37], front), at, yaw));
    P('eyelid_' + n, 'head_or_core', C.copper, [ex, 12.5, ez - .1]).add(facing(bev(.94, .16, .4, .05), [ex, 12.42, ez - .02], yaw));
  }
  /* pipes: two short nozzles per side on top */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const p = P('pipe_' + n, 'head_or_core', C.brassDark, [s * 1.0, 12.6, -1.5]);
    for (const [a, b, r] of [[[s * .82, 12.55, -1.65], [s * 1.08, 13.7, -1.65], .28], [[s * 1.42, 12.25, -1.05], [s * 1.95, 13.25, -.95], .26]]) {
      const d = norm(sub(b, a));
      p.add(tube([a, b], r, 5)).add(tube([sub(b, mul(d, .22)), add(b, mul(d, .02))], r * 1.35, 5)).add(tube([add(a, mul(d, .28)), add(a, mul(d, .48))], r * 1.4, 5));
    }
    P('pipe_tip_' + n, 'pipe_' + n, C.copper, [s * 1.1, 13.75, -1.65]).add(cyl(.26, 0, .34, 6), [s * 1.11, 13.93, -1.65], [0, 0, -s * .19])
      .add(cyl(.24, 0, .3, 6), [s * 2.02, 13.44, -.93], [0, 0, -s * .46]);
  }
  /* mouth: orange inside, cream bell shaped lower jaw with grooves, copper lip */
  const JR = [[9.2, 1.1, 1.45, -2.0], [9.45, 1.75, 2.2, -2.15], [9.85, 2.1, 2.62, -2.25], [10.34, 2.1, 2.62, -2.27]];
  P('jaw', 'head_or_core', C.cream, [0, 10.15, -.5]).add(loft(JR, 16, 2.2));
  const jz = (x, y) => { let i = 0; while (i < JR.length - 2 && y > JR[i + 1][0]) i++; const a = JR[i], b = JR[i + 1], k = (y - a[0]) / (b[0] - a[0]), m = j => a[j] + (b[j] - a[j]) * k; return surfZ(x, m(1), m(2), m(3), 2.2, -1); };
  const jl = P('jaw_lines', 'jaw', C.creamDark, [0, 9.7, -4.6]);
  for (const x of [-.9, 0, .9]) jl.add(tube([[x * .7, 9.28, jz(x * .7, 9.28)], [x * .9, 9.5, jz(x * .9, 9.5)], [x, 9.8, jz(x, 9.8)]], .09, 4));
  // smile: a crescent mouth on the front, copper upper lip and cream lower lip that drops with the jaw
  const MW = 1.75, mt = x => 10.8 + .34 * (x / MW) * (x / MW), mb = x => 10.02 + 1.06 * (x / MW) * (x / MW);
  const mz = (x, y) => Math.min(headZ(x, y), jz(x, Math.min(y, 10.3))) - .1, XS = [-1.75, -1.25, -.65, 0, .65, 1.25, 1.75];
  const mouth = P('mouth_inner', 'head_or_core', G_.mouth, [0, 10.8, mz(0, 10.6) + .3], true);
  for (let i = 0; i < XS.length - 1; i++) { const a = XS[i], b = XS[i + 1];
    const q = x => [[x, mt(x), mz(x, mt(x))], [x, mb(x), mz(x, mb(x))], [x, mt(x), mz(x, mt(x)) + .34], [x, mb(x), mz(x, mb(x)) + .34]];
    const [A, B, C2, D] = q(a), [E, F, G2, H] = q(b);
    mouth.add(orient([...quad(A, E, F, B), ...quad(C2, G2, H, D), ...quad(A, E, G2, C2), ...quad(B, F, H, D)], [(a + b) / 2, (mt(a) + mb(b)) / 2, mz((a + b) / 2, 10.6) + .17])); }
  const lip = P('smile_lip', 'head_or_core', C.copper, [0, 10.8, mz(0, 10.8)]);
  lip.add(tube([-2.0, -1.4, -.7, 0, .7, 1.4, 2.0].map(x => [x, mt(x) + .05, mz(x, mt(x)) - .02]), .14, 4));
  map.jaw.add(tube([-1.75, -1.2, -.6, 0, .6, 1.2, 1.75].map(x => [x, mb(x) - .05, mz(x, mb(x)) - .02]), .15, 4));

  /* ---- arms: round pauldrons, brass piston arm, big teal gauntlets ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const sh = [s * 2.6, 8.35, -.4], el = [s * 3.12, 6.3, -.35], wr = [s * 3.2, 4.15, -.5], sx = s * 2.85;
    P('shoulder_' + n, 'body', C.teal, sh).add(loft([[7.75, .92, 1.08, -.4], [8.3, 1.08, 1.24, -.4], [8.9, .92, 1.02, -.4], [9.25, .45, .52, -.4]], 12, 2.3), [sx, 0, 0]);
    const st = P('shoulder_trim_' + n, 'shoulder_' + n, C.brass, [sx, 7.75, -.4]);
    st.add(loft([[7.55, .96, 1.12, -.4], [7.84, 1.03, 1.19, -.4]], 12, 2.3), [sx, 0, 0]);
    st.add(cyl(.46, .46, .3, 7).map(t => t.map(v => rot(v, [X, 0, 0]))).map(t => t.map(v => add(rot(v, [0, X, 0]), [s * 3.86, 8.3, -.4]))));
    const arm = P('arm_' + n, 'body', C.brassDark, sh);
    arm.add(tube([sh, el], .48, 6)).add(cyl(.56, .56, .95, 8), el, side);
    P('forearm_' + n, 'arm_' + n, C.teal, el).add(loft([[4.3, .64, .74, -.45], [4.7, .84, .96, -.45], [5.55, .8, .9, -.42], [6.05, .52, .6, -.36]], 12, 2.8), [s * 3.2, 0, 0]);
    const ft = P('forearm_trim_' + n, 'forearm_' + n, C.brass, [s * 3.2, 4.4, -.45]);
    ft.add(loft([[4.24, .72, .82, -.45], [4.54, .88, 1.0, -.45]], 10, 2.8), [s * 3.2, 0, 0]).add(loft([[5.68, .76, .86, -.42], [5.9, .68, .78, -.4]], 10, 2.8), [s * 3.2, 0, 0]);
    P('forearm_ring_' + n, 'forearm_' + n, C.brass, [s * 3.2, 5.12, -1.4]).add(washer(.36, .58, .26, 8), [s * 3.2, 5.12, -1.38]);
    P('arm_light_' + n, 'forearm_' + n, G_.core, [s * 3.2, 5.12, -1.4], true).add(cyl(.42, .28, .26, 8), [s * 3.2, 5.12, -1.44], front);
    const hand = P('hand_' + n, 'forearm_' + n, C.teal, wr), hx = s * 3.2;
    hand.add(bev(1.24, .95, 1.3, .34), [hx, 3.72, -.5]);
    for (let i = 0; i < 3; i++) hand.add(box(.34, .8, .44), [hx - s * .4 + s * i * .4, 3.22, -1.08], [.12, 0, 0]).add(box(.32, .3, .5), [hx - s * .4 + s * i * .4, 2.83, -.86]);
    hand.add(bev(.4, .84, .46, .14), [hx - s * .68, 3.5, -.66], [0, 0, -s * .2]);
    const kn = P('knuckles_' + n, 'hand_' + n, C.brass, [hx, 3.95, -1.1]);
    kn.add(box(1.2, .24, .4), [hx, 3.98, -1.08]);
    P('wrist_' + n, 'forearm_' + n, C.dark, wr).add(cyl(.5, .5, .42, 7), wr);
  }

  /* ---- legs: brass ball hips, disc knees, flared teal boots ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', lx = s * 1.55, hip = [s * 1.45, 4.35, 0], knee = [s * 1.62, 2.75, -.1], ank = [s * 1.68, 1.1, -.1];
    P('leg_' + n, 'body', C.brassDark, hip).add(loft([[3.75, .42, .42], [4.05, .66, .68], [4.55, .66, .68], [4.85, .42, .42]], 8, 2), [s * 1.55, 0, 0]).add(tube([hip, knee], .38, 6));
    P('knee_' + n, 'leg_' + n, C.brass, knee).add(cyl(.56, .56, 1.3, 8), knee, side).add(cyl(.28, .28, 1.56, 5), knee, side);
    P('shin_' + n, 'leg_' + n, C.teal, knee).add(loft([[1.0, .84, .96, -.15], [1.4, .8, .9, -.12], [2.15, .56, .64, -.1], [2.55, .5, .56, -.1]], 12, 2.8), [s * 1.66, 0, 0]);
    P('shin_trim_' + n, 'shin_' + n, C.brass, [s * 1.66, 1.2, -.1]).add(loft([[.94, .9, 1.02, -.15], [1.22, .92, 1.04, -.15]], 10, 2.8), [s * 1.66, 0, 0]);
    P('foot_' + n, 'shin_' + n, C.teal, ank).add(loft([[0, .98, 1.3, -.3], [.4, 1.02, 1.36, -.3], [1.0, .62, .78, -.14]], 12, 3), [s * 1.72, 0, 0]);
    P('foot_trim_' + n, 'foot_' + n, C.brass, [s * 1.72, .3, -1.6]).add(box(1.5, .5, .48), [s * 1.72, .3, -1.6]).add(rivet([s * 2.72, .5, -.3], [s, 0, 0], .28));
  }

  /* ---- tail: tapering hose, two flukes, brass propeller ---- */
  P('tail', 'body', C.teal, [0, 4.9, 1.6]).add(hose([[[0, 5.2, 1.4], 1.45], [[0, 4.45, 2.8], 1.18], [[-.25, 4.1, 3.9], .86], [[-.55, 4.4, 4.7], .6], [[-.75, 5.1, 5.15], .44]], 10));
  P('tail_band', 'tail', C.brass, [-.4, 4.25, 4.3]).add(hose([[[-.38, 4.2, 4.2], .84], [[-.47, 4.32, 4.5], .76]], 12));
  const fin = P('tail_fin', 'tail', C.tealDark, [-.3, 4.1, 4.0]);
  fin.add(prism([[-.6, 3.5], [-2.7, 4.5], [-2.85, 5.35], [-1.9, 5.0], [-.55, 4.5]], 3.95, 4.25)).add(prism([[.1, 3.5], [1.7, 4.3], [1.85, 5.1], [1.0, 4.85], [-.1, 4.5]], 3.95, 4.25));
  P('tail_pipe', 'tail', C.copper, [0, 5.3, 3.2]).add(tube([[0, 5.2, 3.1], [0, 6.05, 3.3], [.05, 6.4, 3.65]], .22, 6)).add(tube([[.02, 6.28, 3.53], [.06, 6.46, 3.72]], .32, 6));
  const hub = [-.82, 5.45, 5.5];
  const prop = P('propeller', 'tail', C.brass, hub);
  for (let i = 0; i < 3; i++) { const a = i * Math.PI * 2 / 3 + .5;
    prop.add(loft([[.3, .14, .1], [.9, .46, .11], [1.45, .5, .11], [1.8, .24, .09]], 8, 2.2).map(t => t.map(v => add(rot(rot(v, [0, .35, 0]), [0, 0, a]), hub)))); }
  P('propeller_hub', 'tail', C.brassDark, hub).add(cyl(.46, .46, .5, 8), [hub[0], hub[1], hub[2] - .08], back);
  P('weak_core_3', 'tail', G_.core, [hub[0], hub[1], hub[2] + .2], true).add(cyl(.34, .18, .4, 8), [hub[0], hub[1], hub[2] + .34], back);

  /* fit to the target box: footprint centred, feet on Y 0 */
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
/* indexed buffers; normals are smoothed below a 46 degree crease so chamfers read as round toy plastic;
   the painted light from above lives in the vertex colour so it survives the game import */
function finish(p) {
  const pos = [], nrm = [], col = [], idx = [], seen = new Map(), base = hex2(p.hex), faces = [], at = new Map();
  const key = v => Math.round(v[0] * 1e4) + ',' + Math.round(v[1] * 1e4) + ',' + Math.round(v[2] * 1e4);
  let degenerate = 0;
  for (const t of p.tris) { const c = cross(sub(t[1], t[0]), sub(t[2], t[0]));
    if (len(c) < 1e-6) { degenerate++; continue; }
    const f = { t, c, n: norm(c) }; faces.push(f); for (const v of t) { const k = key(v); (at.get(k) || at.set(k, []).get(k)).push(f); } }
  const b = bounds(p.tris), h = Math.max(.001, b.max[1] - b.min[1]);
  for (const f of faces) for (const v of f.t) {
    let n = [0, 0, 0]; for (const g of at.get(key(v))) if (dot(g.n, f.n) > .69) n = add(n, g.c); n = norm(n);
    const r = sub(v, p.pivot), k = key(r) + '|' + n.map(x => Math.round(x * 100)).join();
    let i = seen.get(k);
    if (i === undefined) { i = pos.length / 3; seen.set(k, i); pos.push(...r); nrm.push(...n);
      const shade = p.glow ? 1 : 1 + (n[1] > 0 ? .12 : .2) * n[1] + .1 * ((v[1] - b.min[1]) / h - .5);
      for (const x of base) col.push(Math.max(0, Math.min(1, x * shade))); }
    idx.push(i);
  }
  p.geo = { pos: new Float32Array(pos), nrm: new Float32Array(nrm), col: new Float32Array(col), idx: new Uint16Array(idx) };
  p.triCount = idx.length / 3; p.size = [0, 1, 2].map(i => b.max[i] - b.min[i]); p.bounds = b; p.degenerate = degenerate;
}

/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const STATES = {
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 2.6, loop: 1, w: 0, a: 2.6, r: 0 },
  alert: { d: 1.4, w: .3, a: .4, r: .7 }, attack: { d: 2.8, w: 1.2, a: .35, r: 1.25 }, attack2: { d: 3.0, w: 1.3, a: .5, r: 1.2 },
  hit: { d: .7, w: .08, a: .2, r: .42 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 }, stunned: { d: 3.2, w: .6, a: 1.9, r: .7 },
  death: { d: 3.6, w: 1.2, a: 1.4, r: 1.0 }, respawn: { d: 2.0, w: .2, a: 1.1, r: .7 }, victory: { d: 3.0, w: .5, a: 1.9, r: .6 },
  taunt: { d: 2.4, w: .5, a: 1.4, r: .5 }, entrance: { d: 4.0, w: 1.4, a: 1.6, r: 1.0 }, phase2: { d: 2.2, w: .6, a: .8, r: .8 },
  phase3: { d: 2.6, w: .7, a: 1.0, r: .9 }, enrage: { d: 2.4, w: .6, a: 1.2, r: .6 }
};
// Lasting condition per phase: phase 2 opens the mouth and raises the pipes, phase 3 adds a faster propeller.
const CONDITION = { phase2: { open: .35, rise: .18, drop: [] }, phase3: { open: .55, rise: .34, drop: [] } };
const ROOT = SPEC.id;
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce, head = 'head_or_core';
  // body sinks while thigh and shin take the difference back, so the feet stay on the ground
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .45, 0); M('shin_' + n, 0, c * .55, -c * .12); }); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  const tail = (yaw, pitch) => { R('tail', pitch || 0, yaw, 0); R('tail_fin', (pitch || 0) * .6, yaw * .5, 0); };
  let lid = 0, jaw = 0, steam = 0, look = [0, 0];
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b * bo, 1 + .03 * (b * .5 + .5) * bo, 1 + .012 * b * bo);
    R(head, .03 * Math.sin(u * W - .9), .12 * Math.sin(u * W)); M(head, 0, .06 * Math.sin(u * W - .8), 0);
    both((n, s) => { R('arm_' + n, .05 * Math.sin(u * W - .6), 0, s * (.04 + .025 * b)); R('forearm_' + n, .07 * Math.sin(u * W - 1.2)); R('hand_' + n, .1 * Math.sin(u * W - 1.8)); M('shoulder_' + n, 0, .07 * Math.sin(u * W - .4), 0); });
    tail(.16 * Math.sin(u * W - 1.4), .05 * Math.sin(u * W * 2));
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.09 * Math.sin(u * W), .05 * Math.sin(u * W * 2)];
    steam = .18 * Math.max(0, Math.sin(u * W * 2)); jaw = .08 * Math.max(0, b); cores(1 + .06 * Math.sin(u * W * 3));
  } else if (state === 'walk') {
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .3 * sw); M('leg_' + n, 0, .34 * lift, 0); R('shin_' + n, -.3 * lift); R('foot_' + n, .3 * lift - .12 * sw); R('arm_' + n, -.3 * sw); R('forearm_' + n, -.14 * Math.sin(ph - .7)); R('hand_' + n, -.14 * Math.sin(ph - 1.4)); M('shoulder_' + n, 0, .14 * Math.abs(Math.sin(ph - .9)), 0); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .26, (step - .7) * .32 * bo, 0); R('body', -.05, Math.sin(u * W) * .09, -Math.sin(u * W) * .045); R(head, .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .5) * .035);
    tail(.3 * Math.sin(u * W - 1.2), .06 * Math.sin(u * W * 2 - 1)); steam = .2 * step; lid = .1;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .5 * an); M(ROOT, 0, h * 1.0 * bo, 0); R(head, .16 * h * ov); both((n, s) => { R('arm_' + n, -.2 * h, 0, s * .3 * h); R('hand_' + n, -.3 * h); Sc('eye_' + n, 1 + .25 * h, 1 + .25 * h, 1); });
    tail(0, -.4 * h); lid = -.6 * h; steam = h; jaw = .5 * h;
  } else if (state === 'attack') { // double fist slam: slow raise, hang, smash, heave back
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.2, 1.38, T)), slam = sm(1.2, 1.45, T) * (1 - sm(1.85, 2.8, T));
    both((n, s) => { R('arm_' + n, 2.6 * wind + .55 * slam * ov, 0, s * .2 * wind + s * .06 * slam); R('forearm_' + n, .35 * wind + .3 * slam); R('hand_' + n, .3 * wind - .25 * slam); });
    R('body', .2 * wind * an - .55 * slam * ov); R(head, .14 * wind + .2 * slam); legs(.4 * wind + 1.5 * slam);
    tail(0, -.3 * wind + .35 * slam); steam = wind; jaw = .6 * wind + .3 * slam; lid = .35 * (wind + slam); cores(1 + .3 * wind);
  } else if (state === 'attack2') { // bell call: deep breath, then a ringing bellow from the mouth
    const wind = sm(0, 1.15, T) * (1 - sm(1.3, 1.45, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.9, 3.0, T));
    R('body', .22 * wind * an - .2 * shot * ov); R(head, .3 * wind - .24 * shot, 0, Math.sin(T * 30) * .04 * shot); Sc('body', 1 + .08 * wind, 1 + .06 * wind, 1 + .08 * wind);
    both((n, s) => { R('arm_' + n, -.35 * wind + .25 * shot, 0, s * (.45 * wind + .3 * shot)); R('forearm_' + n, .6 * wind); });
    legs(.6 * wind + .3 * shot); tail(Math.sin(T * 9) * .25 * shot, -.3 * wind); lid = .6 * wind - .4 * shot; jaw = .2 * wind + 1.5 * shot * ov; steam = .7 * wind + 1.2 * shot; cores(1 + .35 * wind);
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .12, 0, k * .45); R('body', k * .14, 0, j * .06); R(head, k * .2 * ov, 0, j * .14); both((n, s) => R('arm_' + n, -.2 * k, 0, s * .25 * k)); Sc('body', 1 + j * .06, 1 - j * .07, 1 + j * .06);
    tail(j * .4, -.2 * k); lid = k; steam = Math.abs(j); jaw = .6 * k; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); both((n, s) => R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .1)); tail(.1 * Math.sin(u * W), .2); lid = .55; look = [.1 * Math.cos(u * W * 2), .08 * Math.sin(u * W * 2)]; jaw = .3;
  } else if (state === 'stunned') { // downed: weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.3 * k); R('body', -.28 * k); R(head, -.18 * k, 0, .18 * Math.sin(T * 3) * k); both((n, s) => { R('arm_' + n, .3 * k, 0, s * .14 * k); R('forearm_' + n, -.2 * k); }); tail(0, .4 * k); lid = .75 * k; jaw = .7 * k; cores(1 + (.35 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // shake and swell, then burst apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .15 * shake, -3.4 * f + bnc * .6, 0); Sc('body', 1 + .12 * shake, 1 + .1 * shake, 1 + .12 * shake);
    R('body', .14 * f, 0, .08 * f); M(head, 0, 1.4 * bump(1.2, 1.55, 2.2, T), -.6 * f); R(head, -.35 * f, .5 * f, .3 * f);
    both((n, s) => { M('arm_' + n, s * 1.6 * f, -.6 * f + bnc, 0); R('arm_' + n, .4 * f, 0, s * .9 * f); M('shoulder_' + n, s * 1.2 * f, bump(1.2, 1.6, 2.4, T) * 2 - 3.2 * sm(1.6, 2.2, T), .8 * f); R('shoulder_' + n, f, 0, s * 1.4 * f);
      M('leg_' + n, s * .7 * f, 3.0 * f - bnc * .6, 0); R('leg_' + n, 1.35 * f, 0, s * .3 * f); M('pipe_' + n, s * 1.5 * f, bump(1.2, 1.55, 2.3, T) * 2, 0); });
    M('propeller', 0, bump(1.2, 1.5, 2.2, T) * 1.5, 1.8 * f); tail(.5 * f, .2 * f); lid = sm(1.0, 1.6, T); jaw = sm(1.0, 1.5, T) * 1.2; steam = shake * 1.2; cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); steam = bump(1.0, 1.3, 2.0, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * 6.283, 0);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.7 * dip * an); M(ROOT, 0, h * 1.1 * bo, 0); R('body', 0, Math.sin(T * 6) * .14 * up); both((n, s) => { R('arm_' + n, 2.4 * up, 0, s * .55 * up); R('forearm_' + n, .3 * up + .25 * Math.sin(T * 12) * up); }); R(head, .08 * up, 0, .14 * Math.sin(T * 6) * up);
    tail(.45 * Math.sin(T * 10) * up, -.25 * up); lid = -.2 * up; jaw = .8 * up; steam = (.6 + .4 * Math.sin(T * 12)) * up;
  } else if (state === 'taunt') { // signature gesture: beats the chest core like a drum
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T));
    both((n, s) => { const d = Math.max(0, Math.sin(T * 11 + (s > 0 ? Math.PI : 0))); R('arm_' + n, .7 * k, s * .55 * k, -s * .05 * k); R('forearm_' + n, (.8 + .35 * d) * k, s * .65 * k, 0); }); R('body', .1 * k); R(head, .14 * k); tail(.2 * Math.sin(T * 11) * k); lid = .25 * k; jaw = .5 * k; cores(1 + .18 * k * Math.abs(Math.sin(T * 11)));
  } else if (state === 'entrance') { // rises from a crouch, then rings out a roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    legs(1.5 * (1 - rise)); R('body', -.3 * (1 - rise) + .16 * roar); R(head, -.3 * (1 - rise) + .24 * roar + sh * .02); both((n, s) => { R('arm_' + n, .25 * roar, 0, s * .95 * roar * ov); R('forearm_' + n, .6 * roar); R('hand_' + n, -.3 * roar); });
    M('body', sh * .06, 0, 0); tail(.3 * sh, -.3 * roar); lid = 1 - sm(1.0, 1.5, T); jaw = 1.4 * roar; steam = 1.2 * roar;
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .12 * k, sh * .04, 0); R(head, .18 * k, sh * .08, 0); both((n, s) => { R('arm_' + n, .3 * k, 0, s * .85 * k); R('forearm_' + n, .5 * k); M('shoulder_' + n, 0, .25 * Math.abs(sh), 0); });
    tail(sh * .5, -.3 * k); lid = state === 'enrage' ? .35 * k : -.3 * k; jaw = 1.1 * k; steam = 1.2 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') { const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T); jaw += c.open * f; steam += c.rise * 2 * f; }
  // gears turn in whole teeth, the propeller in whole turns, so loops close without a jump
  { const q = S.loop ? u * W : sm(0, S.d, T) * W * 2, calm = state === 'idle' || state === 'stun';
    R('chest_gear', 0, 0, calm ? q / 7 * 2 : q); R('back_gear', 0, 0, calm ? -q / 7 * 2 : -q);
    both((n, s) => R('head_gear_' + n, s * q * (calm ? 1 / 7 * 2 : 1), 0, 0));
    R('propeller', 0, 0, q * (calm ? 1 : state === 'death' ? 0 : cond && cond.rise > .2 ? 5 : 3)); }
  both(n => { M('pipe_' + n, 0, Math.min(1.6, steam) * .18, 0); });
  M('jaw', 0, -.18 * jaw, 0); R('jaw', -.1 * jaw); Sc('mouth_inner', 1, 1 + .32 * jaw, 1);
  both(n => { M('eyelid_' + n, 0, Math.max(0, -lid) * .2 - Math.max(0, lid) * .82, 0); Sc('eyelid_' + n, 1, 1 + Math.max(0, lid) * 4.4, 1); M('eye_pupil_' + n, look[0], look[1], 0); });
  // hips cancel the lean of the torso so the boots never slide into the floor
  if (state !== 'death' && P.body) both(n => R('leg_' + n, -P.body.r[0], 0, -P.body.r[2]));
  return P;
}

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
  const a1 = animations.find(a => a.name === 'attack'); animations.push({ name: 'attack1', samplers: a1.samplers, channels: a1.channels });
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
const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eyelid', 'pipe', 'pipe_tip', 'head_gear', 'porthole', 'porthole_glass', 'shoulder', 'shoulder_trim', 'arm', 'forearm', 'forearm_trim', 'forearm_ring', 'arm_light', 'hand', 'knuckles', 'wrist', 'leg', 'knee', 'shin', 'shin_trim', 'foot', 'foot_trim'];
const REQUIRED = ['body', 'head_or_core', 'jaw', 'mouth_inner', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'chest_gear', 'back_gear', 'collar', 'tail', 'tail_fin', 'propeller'].concat(['eye_glint_L', 'eye_glint_R'], ...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /rivets|trim|barnacles|light|seams|lines|bands|ring|eyelid|glint|knuckles/;
function selfTest(model) {
  const bytes = glb(model), g = parse(bytes), J = g.json, rows = [], spec = model.spec;
  const T = (name, ok, info) => rows.push({ name, ok: !!ok, info: String(info) });
  const meshNodes = J.nodes.filter(n => n.mesh !== undefined), names = J.nodes.map(n => n.name);
  T('File length matches header', g.length === bytes.length, bytes.length + ' bytes');
  const missing = REQUIRED.filter(r => !names.includes(r));
  T('Exact part names', !missing.length, missing.join(' ') || REQUIRED.length + ' required names present');
  T('Names unique', new Set(names).size === names.length, names.length + ' nodes');
  const parentOf = {}; J.nodes.forEach((n, i) => (n.children || []).forEach(c => parentOf[c] = i));
  const badTree = model.parts.filter(p => { const i = names.indexOf(p.name); return J.nodes[parentOf[i]].name !== (p.parent || spec.id); });
  T('Parent and child tree', !badTree.length && J.scenes[0].nodes.length === 1, 'one root ' + J.nodes[0].name + ', ' + meshNodes.length + ' parts');
  const clips = (J.animations || []).map(a => a.name), miss = NEEDCLIPS.filter(c => !clips.includes(c));
  T('Animation clips', !miss.length && clips.length === Object.keys(STATES).length + 1, clips.length + ' clips' + (miss.length ? ', missing ' + miss.join(' ') : ''));
  T('Extras on every part', meshNodes.every(n => n.extras && n.extras.part && n.extras.colour && typeof n.extras.glow === 'boolean'), meshNodes.length + ' parts');
  const world = i => i === undefined ? [0, 0, 0] : add(J.nodes[i].translation || [0, 0, 0], world(parentOf[i]));
  const mn = [1e9, 1e9, 1e9], mx = [-1e9, -1e9, -1e9]; let tri = 0, nan = 0, thin = [], oneMat = true, pivotBad = [], indexed = true, biggest = ['', 0];
  J.nodes.forEach((n, i) => { if (n.mesh === undefined) return; const prs = J.meshes[n.mesh].primitives; if (prs.length !== 1) oneMat = false;
    if (prs[0].indices === undefined) indexed = false;
    const pos = g.read(prs[0].attributes.POSITION), idx = g.read(prs[0].indices), w = world(i), a = [1e9, 1e9, 1e9], b = [-1e9, -1e9, -1e9];
    for (let v = 0; v < pos.length; v++) { const k = v % 3, x = pos[v] + w[k]; if (!isFinite(x)) nan++; a[k] = Math.min(a[k], x); b[k] = Math.max(b[k], x); }
    for (let k = 0; k < 3; k++) { mn[k] = Math.min(mn[k], a[k]); mx[k] = Math.max(mx[k], b[k]); }
    if (Math.min(b[0] - a[0], b[1] - a[1], b[2] - a[2]) < .15) thin.push(n.name + ' ' + Math.min(b[0] - a[0], b[1] - a[1], b[2] - a[2]).toFixed(2));
    const size = len(sub(b, a)), out = len([0, 1, 2].map(k => Math.max(a[k] - w[k], 0, w[k] - b[k]))); if (out > Math.max(.6, size * .25) * Math.max(1, ...model.fitScale)) pivotBad.push(n.name);
    tri += idx.length / 3; if (idx.length / 3 > biggest[1]) biggest = [n.name, idx.length / 3]; });
  const box = [0, 1, 2].map(k => mx[k] - mn[k]), dev = box.map((v, k) => 100 * (v - spec.size[k]) / spec.size[k]);
  T('Bounding box within 2 percent of spec size', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs (guide in brief: ' + spec.guideSize.join(' x ') + ')');
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const eye = world(names.indexOf('eye_L'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -.5, 'eyes at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  T('Triangles per part', biggest[1] <= spec.partCap, 'largest is ' + biggest[0] + ' with ' + biggest[1] + ', cap ' + spec.partCap);
  const big = model.parts.filter(p => DECOR.test(p.name) && p.triCount > model.map.body.triCount);
  T('Decor cheaper than the body silhouette', !big.length, big.map(p => p.name).join(' ') || 'body has ' + model.map.body.triCount);
  T('Indexed triangles', indexed, 'all parts use index buffers');
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White base colour and COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'vertex colours carry the paint');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(', ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; for (const n of PAIRED) { const p = model.map[n + '_L'], q = model.map[n + '_R']; if (!p || !q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); }
  T('Mirror symmetry L and R', sym < .15, 'worst ' + sym.toFixed(3) + ' studs over ' + pairs + ' pairs');
  return { rows, ok: rows.every(r => r.ok), tri, box, bytes, symmetry: sym };
}

/* ---------- manifest ---------- */
function manifest(model, test) {
  const S = model.spec, r3 = a => a.map(v => +v.toFixed(3));
  return { id: S.id, type: S.type, unit: '1 = 1 stud', front: '-Z', total_triangles: test.tri, budget: S.budget, bbox: r3(test.box), ground_offset: 0, symmetry_error: +test.symmetry.toFixed(3), fit_scale_per_axis: r3(model.fitScale),
    parts: model.parts.map(p => ({ name: p.name, game_name: gameName(model, p), triangles: p.triCount, vertices: p.geo.pos.length / 3, size: r3(p.size), pivot: r3(p.pivot), parent: p.parent || S.id, colour: '#' + p.hex, glow: p.glow, roblox_material: p.glow ? 'Neon' : 'SmoothPlastic' })),
    roblox_joints: model.parts.map(p => ({ name: 'j_' + p.name, part0: p.parent || S.id, part1: p.name, c0_offset: r3(restT(model, p)), c1_offset: [0, 0, 0] })),
    clips: Object.entries(STATES).map(([name, s]) => ({ name, duration_s: s.d, loop: !!s.loop })).concat([{ name: 'attack1', duration_s: STATES.attack.d, loop: false }]),
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 16; f++) { const ps = pose(state, s.d * f / 16.5, S.personality); for (const [n, v] of Object.entries(ps)) if (n !== S.id && (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005))) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, CONDITION, ROOT, build, pose, glb, parse, selfTest, manifest, gameName, restT, rng, hex2 };
})(typeof window !== 'undefined' ? window : globalThis);
