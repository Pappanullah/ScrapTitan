/* GridWarden engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_GridWarden', name: 'GridWarden', type: 'BOSS', seed: 11,
  // Height is the brief's 14. Width and depth follow the reference sheet (brief guide value was 12 x 14 x 12).
  size: [12.61, 14, 6.42], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', lens: '3CC8FF' },
  palette: { white: 'DCE6EF', cyan: '2BBBD6', hose: '3FD0E6', seam: '8CA6BF', gold: 'EDB93A', brass: 'B9842A', rivet: 'FFD769', copper: 'C26F3D', dark: '465368', iris: '1C74C9', pupil: '10254A', glint: 'FFFFFF', screen: '24405F', plug: 'E6C470' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 62, clonk: 230, whine: 240 }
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

/* ---------- extra geometry for the GridWarden ---------- */
const loftRings = (rings, n, e) => { const k = 2 / (e || 3); return rings.map(q => Array.from({ length: n }, (_, i) => { const a = (i + .5) / n * Math.PI * 2, c = Math.cos(a), s = Math.sin(a);
  return [Math.sign(c) * Math.pow(Math.abs(c), k) * q[1], q[0], Math.sign(s) * Math.pow(Math.abs(s), k) * q[2] + (q[3] || 0)]; })); };
// one loft surface split into colour panels: each colour is its own part, the two never overlap
function shell(rings, n, e, pick, caps) {
  const R = loftRings(rings, n, e), T = [];
  for (let r = 0; r < R.length - 1; r++) for (let i = 0; i < n; i++) { const j = (i + 1) % n;
    if (pick(r, i, Math.cos((i + .5) / n * Math.PI * 2), Math.sin((i + .5) / n * Math.PI * 2))) T.push([R[r][i], R[r + 1][i], R[r + 1][j]], [R[r][i], R[r + 1][j], R[r][j]]); }
  const A = R[0], B = R[R.length - 1];
  if (caps) for (let i = 1; i < n - 1; i++) T.push([A[0], A[i], A[i + 1]], [B[0], B[i + 1], B[i]]);
  return T;
}
const ballRings = (cy, rx, ry, rz, lat) => lat.map(d => { const a = d * Math.PI / 180; return [cy + Math.sin(a) * ry, Math.cos(a) * rx, Math.cos(a) * rz]; });
// smooth path through control points (Catmull-Rom), used for the plug hoses
function spline(P, n) { const out = []; for (let s = 0; s < n; s++) { const u = s / (n - 1) * (P.length - 1), i = Math.min(P.length - 2, Math.floor(u)), t = u - i;
  const a = P[Math.max(0, i - 1)], b = P[i], c = P[i + 1], d = P[Math.min(P.length - 1, i + 2)];
  out.push([0, 1, 2].map(k => .5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t * t * t))); } return out; }
// corrugated hose: the radius alternates ring by ring, which reads as segments without extra parts
function hose(path, r0, r1, n) {
  const T = [], rings = path.map((p, i) => { const d = norm(sub(path[Math.min(i + 1, path.length - 1)], path[Math.max(i - 1, 0)]));
    const u = norm(cross(d, Math.abs(d[2]) < .9 ? [0, 0, 1] : [1, 0, 0])), v = cross(d, u), r = i % 2 ? r1 : r0;
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * r), mul(v, Math.sin(a) * r))); }); });
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [path.length - 1, path.length - 2]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q]));
  return T;
}

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X], alongX = [0, X, 0], flatY = [X, 0, 0];
  const jit = () => (rand() - .5) * .04;

  /* ---- torso: chunky white drum with cyan corner panels ---- */
  const TR = [[6.75, 1.45, 1.05], [7.15, 1.95, 1.42], [8.35, 2.15, 1.6], [9.55, 2.1, 1.52], [10.1, 1.65, 1.2], [10.35, 1.1, .82]];
  const cyanT = (r, i, c) => (r === 2 || r === 3) && Math.abs(c) > .55;
  P('body', null, C.white, [0, 6.6, 0]).add(shell(TR, 16, 3.2, (r, i, c) => !cyanT(r, i, c), true));
  P('body_panels', 'body', C.cyan, [0, 9, 0]).add(shell(TR, 16, 3.2, cyanT, false));
  const seams = P('body_seams', 'body', C.seam, [0, 8.35, 0]);
  const mid = loftRings([[8.35, 2.15, 1.6]], 16, 3.2)[0];
  seams.add(tube(mid.concat([mid[0]]), .085, 4));
  const zAt = (x, q, g) => [x, q[0], g * q[2] * Math.pow(Math.max(0, 1 - Math.pow(Math.abs(x) / q[1], 3.2)), 1 / 3.2)];
  for (const x of [-1.12, 1.12]) for (const g of [-1]) seams.add(tube([TR[1], TR[2], TR[4]].map(q => zAt(x, q, g)), .085, 4));
  P('body_neck', 'body', C.dark, [0, 10.3, 0]).add(cyl(.82, .72, .75, 8), [0, 10.55, 0]);
  P('body_collar', 'body', C.gold, [0, 10.35, 0]).add(washer(.78, 1.4, .34, 8), [0, 10.44, 0], flatY);
  P('body_waist', 'body', C.dark, [0, 6.6, 0]).add(cyl(1.05, 1.2, .34, 8), [0, 6.64, 0]).add(cyl(.86, 1.02, .46, 8), [0, 6.28, 0]);
  const riv = P('body_rivets', 'body', C.rivet, [0, 8.4, 0]);
  for (const s of [-1, 1]) for (const g of [-1, 1]) for (const [x, y] of [[.82, 9.6], [1.45, 9.6], [1.45, 8.62], [1.5, 7.9], [.82, 7.38]]) {
    const q = y > 9 ? TR[3] : y > 8 ? TR[2] : [y, 2.02, 1.48], p = zAt(x, q, g); riv.add(rivet([s * x, y + jit(), p[2]], [0, 0, g], .12)); }

  /* weak points: chest gem in a gear, back gem in a gear, hip gem */
  P('chest_gear', 'body', C.gold, [0, 8.4, -1.6]).add(gear(1.02, .82, .32, 8), [0, 8.4, -1.68]);
  P('weak_core_1', 'body', G_.core, [0, 8.4, -1.8], true).add(cyl(.58, .34, .42, 8), [0, 8.4, -2.0], front);
  P('back_gear', 'body', C.gold, [0, 8.4, 1.6]).add(gear(.95, .76, .32, 6), [0, 8.4, 1.68]);
  P('weak_core_2', 'body', G_.core, [0, 8.4, 1.8], true).add(cyl(.52, .32, .4, 8), [0, 8.4, 1.99], back);
  const sg = P('body_gears', 'body', C.brass, [0, 7.4, -1.4]);
  for (const s of [-1, 1]) sg.add(cyl(.34, .28, .24, 6), [s * 1.35, 7.42, -1.47], [-X, -s * .22, 0]);

  /* ---- hips ---- */
  P('pelvis', 'body', C.cyan, [0, 6.1, 0]).add(loft([[4.85, .55, .6], [5.3, 1.35, 1.05], [5.9, 1.55, 1.18], [6.12, 1.22, .95]], 12, 3));
  P('pelvis_ring', 'pelvis', C.gold, [0, 5.55, -1.15]).add(washer(.3, .52, .3, 6), [0, 5.55, -1.17]);
  P('weak_core_3', 'pelvis', G_.core, [0, 5.55, -1.2], true).add(cyl(.32, .2, .3, 6), [0, 5.55, -1.32], front);

  /* ---- head: big round dome with one camera eye ---- */
  const hy = 11.85, HR = ballRings(hy, 1.55, 1.44, 1.45, [-72, -46, -16, 16, 46, 70, 84]);
  P('head_or_core', 'body', C.white, [0, 10.6, 0]).add(shell(HR, 14, 2.15, () => true, true));
  const hs = P('head_seams', 'head_or_core', C.seam, [0, hy, 0]);
  const hm = loftRings(ballRings(hy, 1.545, 1.44, 1.445, [-16]), 10, 2.15)[0]; hs.add(tube(hm.concat([hm[0]]), .08, 4));
  const arc = g => [-16, 16, 46, 70, 84].map(d => { const a = d * Math.PI / 180; return [0, hy + Math.sin(a) * 1.45, g * Math.cos(a) * 1.44]; });
  hs.add(tube(arc(1), .08, 4));
  const fz = -1.34;
  P('eye_ring', 'head_or_core', C.gold, [0, hy, fz]).add(washer(.8, 1.1, .5, 10), [0, hy, fz - .08]);
  P('eye_bezel', 'eye_ring', C.dark, [0, hy, fz]).add(washer(.66, .82, .42, 9), [0, hy, fz - .16]);
  P('eye_lens', 'head_or_core', G_.lens, [0, hy, fz], true).add(cyl(.72, .54, .4, 12), [0, hy, fz - .22], front);
  P('eye_iris', 'eye_lens', C.iris, [0, hy, fz - .4]).add(washer(.34, .5, .16, 8), [0, hy, fz - .44]);
  P('eye_pupil', 'eye_lens', C.pupil, [0, hy, fz - .42]).add(cyl(.34, .24, .22, 9), [0, hy, fz - .48], front);
  P('eye_glint', 'eye_pupil', C.glint, [.22, hy + .24, fz - .6]).add(cyl(.17, .12, .16, 5), [.24, hy + .26, fz - .62], front).add(box(.18, .18, .16), [-.2, hy - .22, fz - .6], front);
  P('eye_shutter', 'head_or_core', C.cyan, [0, hy + .95, fz - .35]).add(box(1.25, .22, .34), [0, hy + .93, fz - .36]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('ear_ring_' + n, 'head_or_core', C.gold, [s * 1.45, hy, 0]).add(washer(.34, .62, .34, 6), [s * 1.55, hy, 0], alongX);
    P('eye_' + n, 'head_or_core', G_.eye, [s * 1.5, hy, 0], true).add(cyl(.38, .26, .36, 8), [s * 1.68, hy, 0], [0, 0, -s * X]);
    P('antenna_' + n, 'head_or_core', C.gold, [s * .7, 13.0, 0]).add(tube([[s * .68, 12.95, 0], [s * .98, 13.82, 0]], .09, 4))
      .add(shell(ballRings(13.84, .23, .23, .23, [-50, 0, 50]), 6, 2, () => true, true), [s * .99, 0, 0]);
    P('pipe_' + n, 'head_or_core', C.copper, [s * .9, 12.75, .8])
      .add(tube([[s * .9, 12.72, .78], [s * 1.33, 13.3, 1.28]], .2, 5)).add(cyl(.29, .29, .2, 6), [s * 1.34, 13.32, 1.29], [.7, 0, -s * .55]);
    P('back_pipe_' + n, 'body', C.copper, [s * 1.2, 9.95, 1.15])
      .add(tube([[s * 1.2, 9.95, 1.12], [s * 1.45, 10.7, 1.68]], .24, 5)).add(cyl(.33, .33, .22, 6), [s * 1.46, 10.73, 1.7], [.75, 0, -s * .3]);
  }

  /* ---- arms: cyan shoulder domes, corrugated cable arms, plug hands ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const sh = [s * 2.6, 9.45, 0];
    P('shoulder_' + n, 'body', C.cyan, sh).add(shell(ballRings(9.45, .92, .95, 1.02, [-55, -18, 22, 66]), 10, 2.4, () => true, true), [s * 2.65, 0, 0]);
    P('shoulder_trim_' + n, 'shoulder_' + n, C.gold, [s * 3.45, 9.45, 0]).add(washer(.4, .76, .3, 8), [s * 3.48, 9.45, 0], alongX);
    P('arm_joint_' + n, 'shoulder_' + n, C.dark, [s * 3.45, 9.45, 0]).add(cyl(.34, .34, .46, 6), [s * 3.56, 9.45, 0], side);
    P('arm_' + n, 'body', C.hose, sh).add(hose(spline([[s * 2.9, 9.2, 0], [s * 3.78, 8.95, -.12], [s * 4.38, 8.05, -.35], [s * 4.58, 7.0, -.62], [s * 4.62, 6.1, -.8]], 11), .5, .39, 7));
    const wr = [s * 4.62, 6.05, -.8];
    P('hand_' + n, 'arm_' + n, C.cyan, wr).add(bev(1.78, 1.42, 1.66, .46, 1), [s * 4.66, 5.14, -.82]).add(cyl(.58, .48, .4, 8), [s * 4.64, 5.9, -.82]);
    P('hand_cuff_' + n, 'hand_' + n, C.gold, wr).add(cyl(.72, .72, .24, 8), [s * 4.62, 6.02, -.82])
      .add(box(1.62, .22, 1.5), [s * 4.66, 4.42, -.82]);
    const pr = P('hand_prong_' + n, 'hand_' + n, C.gold, [s * 4.66, 4.4, -.82]);
    for (const d of [-1, 1]) pr.add(box(.36, 1.18, .66), [s * 4.66 + d * .44, 3.84, -.82]);
    P('hand_gear_' + n, 'hand_' + n, C.gold, [s * 4.66, 5.15, -1.65]).add(gear(.44, .31, .22, 5), [s * 4.66, 5.15, -1.7]);
  }

  /* ---- legs: white armour, gold knees with a light, big boots ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.0, 5.1, 0], knee = [s * 1.5, 3.5, 0], ank = [s * 1.68, .95, 0];
    P('hip_joint_' + n, 'body', C.dark, hip).add(cyl(.44, .44, .6, 7), [s * 1.2, 5.0, 0], side);
    P('leg_' + n, 'body', C.white, hip).add(beam([s * 1.15, 5.08, 0], [s * 1.5, 3.65, 0], 1.12, 1.2, .36, 1.06)).add(box(.66, .8, .34), [s * 1.3, 4.42, -.6]);
    P('knee_' + n, 'leg_' + n, C.gold, knee).add(cyl(.62, .62, 1.3, 8), [s * 1.55, 3.45, 0], side).add(washer(.3, .5, .2, 6), [s * 2.24, 3.45, 0], alongX);
    P('knee_cap_' + n, 'leg_' + n, C.cyan, knee).add(bev(.82, .84, .44, .2), [s * 1.55, 3.45, -.7]);
    P('knee_light_' + n, 'leg_' + n, G_.core, [s * 2.24, 3.45, 0], true).add(cyl(.33, .22, .26, 6), [s * 2.34, 3.45, 0], [0, 0, -s * X]);
    const SR = [[.98, .86, .92, -.08], [1.45, .93, 1.0, -.1], [2.55, .76, .84, -.06], [3.12, .6, .66, 0]];
    P('shin_' + n, 'leg_' + n, C.white, knee).add(shell(SR, 10, 3.4, (r, i, c, z) => !(z < -.7 && r === 1), true), [s * 1.66, 0, 0]);
    P('shin_plate_' + n, 'shin_' + n, C.cyan, [s * 1.66, 2.7, -.8]).add(bev(.92, 1.34, .34, .14, .86), [s * 1.66, 2.12, -.93], [.12, 0, 0]);
    const sr = P('shin_rivets_' + n, 'shin_' + n, C.rivet, [s * 2.45, 2.1, -.1]);
    for (const y of [1.55, 2.55]) sr.add(rivet([s * (y < 2 ? 2.57 : 2.42), y, -.1], [s, 0, 0], .15));
    P('foot_' + n, 'shin_' + n, C.white, ank).add(loft([[.26, 1.04, 1.48, -.36], [.62, .98, 1.38, -.34], [1.02, .7, .86, -.12], [1.16, .5, .55, 0]], 10, 3.2), [s * 1.72, 0, 0]);
    P('foot_sole_' + n, 'foot_' + n, C.seam, ank).add(loft([[0, 1.04, 1.5, -.36], [.28, 1.12, 1.56, -.36]], 10, 3.2), [s * 1.72, 0, 0]);
    P('foot_trim_' + n, 'foot_' + n, C.cyan, ank).add(cyl(.74, .68, .24, 8), [s * 1.69, 1.08, -.03]);
  }

  /* ---- tail cable with its wall plug ---- */
  P('tail_cable', 'pelvis', C.hose, [0, 5.5, 1.0]).add(hose(spline([[0, 5.55, .95], [-.25, 4.5, 2.2], [-1.2, 2.75, 2.95], [-2.55, 2.1, 3.35], [-3.55, 2.55, 3.6]], 11), .35, .27, 6));
  const tp = [-3.55, 2.55, 3.6], tilt = [0, .25, -.38], at = (x, y, z) => add(tp, rot([x, y, z], tilt));
  P('tail_plug', 'tail_cable', C.plug, tp).add(bev(1.05, .92, .82, .24), at(-.52, 0, 0), tilt).add(cyl(.3, .4, .34, 6), at(.08, 0, 0), [0, .25, X - .38]);
  const tpp = P('tail_prongs', 'tail_plug', C.gold, at(-1.0, 0, 0));
  for (const d of [-1, 1]) tpp.add(box(.7, .18, .3), at(-1.36, d * .22, 0), tilt);

  /* ---- four helper drones ---- */
  [[-5.15, 10.45, 1.0], [-4.2, 12.5, 2.3], [4.2, 12.5, 2.3], [5.15, 10.55, 1.0]].forEach((d, i) => {
    const n = 'drone_' + (i + 1), [x, y, z] = d;
    P(n, null, C.white, [x, y, z]).add(bev(1.12, 1.02, .98, .26), [x, y, z]);
    P(n + '_screen', n, C.screen, [x, y, z - .5]).add(box(.82, .68, .24), [x, y - .02, z - .5]);
    const face = P(n + '_face', n, G_.core, [x, y, z - .6], true);
    for (const e of [-1, 1]) face.add(box(.16, .2, .16), [x + e * .18, y + .08, z - .62]);
    for (const e of [-1, 1]) face.add(box(.24, .16, .16), [x + e * .09, y - .18, z - .62], [0, 0, e * .45]);
    const w = P(n + '_wings', n, C.gold, [x, y, z]);
    for (const e of [-1, 1]) w.add(box(.66, .22, .46), [x + e * .82, y + .18, z + .1], [0, 0, e * .5]);
    P(n + '_rotor', n, C.gold, [x, y + .55, z]).add(cyl(.11, .11, .42, 5), [x, y + .66, z]).add(box(1.36, .16, .24), [x, y + .9, z]).add(box(.24, .16, .8), [x, y + .92, z]);
  });

  /* Merge for the game: every part becomes a MeshPart, so parts that never move against each other and share
     a colour become one. Table rows: new name, parent, colour, pivot (null = keep), source parts. */
  const MERGE = [
    ['body', null, C.white, null, ['body']],
    ['body_panels', 'body', C.cyan, null, ['body_panels', 'pelvis', 'shoulder_L', 'shoulder_R']],
    ['body_joints', 'body', C.dark, [0, 6.6, 0], ['body_neck', 'body_waist', 'hip_joint_L', 'hip_joint_R']],
    ['body_trim', 'body', C.gold, [0, 8.4, 0], ['body_collar', 'pelvis_ring', 'body_gears', 'body_rivets']],
    ['back_trim', 'body', C.gold, [0, 8.8, 1.2], ['back_gear', 'shoulder_trim_L', 'shoulder_trim_R', 'arm_joint_L', 'arm_joint_R']],
    ['back_pipes', 'body', C.copper, [0, 10.3, 1.4], ['back_pipe_L', 'back_pipe_R']],
    ['head_or_core', 'body', C.white, null, ['head_or_core', 'eye_glint']],
    ['head_trim', 'head_or_core', C.gold, [0, 11.85, 0], ['eye_ring', 'ear_ring_L', 'ear_ring_R', 'antenna_L', 'antenna_R']],
    ['head_pipes', 'head_or_core', C.copper, [0, 12.9, 1.0], ['pipe_L', 'pipe_R']],
    ['tail_plug', 'tail_cable', C.plug, null, ['tail_plug', 'tail_prongs']]];
  for (const s of ['L', 'R']) MERGE.push(
    ['hand_trim_' + s, 'hand_' + s, C.gold, null, ['hand_cuff_' + s, 'hand_prong_' + s, 'hand_gear_' + s]],
    ['shin_' + s, 'leg_' + s, C.white, null, ['shin_' + s, 'foot_' + s, 'foot_sole_' + s]],
    ['shin_plate_' + s, 'shin_' + s, C.cyan, null, ['shin_plate_' + s, 'knee_cap_' + s, 'foot_trim_' + s]]);
  { const all = x => [1, 2, 3, 4].map(i => 'drone_' + i + x), mid = [0, 1, 2].map(i => [1, 2, 3, 4].reduce((s, k) => s + map['drone_' + k].pivot[i], 0) / 4);
    MERGE.push(['drones', null, C.white, mid, all('')], ['drones_screen', 'drones', C.screen, mid, all('_screen')], ['drones_face', 'drones', G_.core, mid, all('_face')],
      ['drones_trim', 'drones', C.gold, mid, all('_wings').concat(all('_rotor'))]); }
  const drop = new Set(['shin_rivets_L', 'shin_rivets_R']);
  for (const [name, parent, hex, pivot, from] of MERGE) {
    const src = from.map(n => map[n]);
    const p = { name, parent, hex: hex.toUpperCase(), pivot: (pivot || src[0].pivot).slice(), glow: src[0].glow, tris: [].concat(...src.map(q => q.tris)) };
    from.forEach(n => drop.add(n)); map[name] = p;
  }
  const made = new Set(MERGE.map(r => r[0])), keep = Object.values(map).filter(p => made.has(p.name) || !drop.has(p.name));
  // children of a merged-away part hang on what carried it
  const REHANG = { pelvis: 'body', eye_ring: 'head_or_core' };
  for (const p of keep) if (REHANG[p.parent]) p.parent = REHANG[p.parent];
  // parents before children, because the exporter links each node to one that already exists
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.length = 0; parts.push(...keep.sort((a, b) => depth(a) - depth(b)));
  for (const k of Object.keys(map)) if (!parts.includes(map[k])) delete map[k];

  /* fit: one uniform scale so the height is exact and the proportions stay those of the reference */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size[1] / (bb.max[1] - bb.min[1]);
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k, (v[1] - off[1]) * k, (v[2] - off[2]) * k];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: [k, k, k], offset: off };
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
// Lasting condition per phase: how far the chest gem pushes out and how high the boss hovers.
const CONDITION = { phase2: { open: .55, hover: 0 }, phase3: { open: 1, hover: .9 } };
const ROOT = SPEC.id;
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);
const DRONES = [['drones', 0, 0]];

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const drones = f => DRONES.forEach(([n, s, k]) => f(n, s, k));
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce, head = 'head_or_core';
  // body sinks while thigh and shin take the difference back, so the feet stay on the ground
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .45, 0); M('shin_' + n, 0, c * .55, -c * .15); }); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  // blink: 0 open .. 1 shut, negative = wide eyed. pupil: size of the camera aperture
  let lid = 0, open = 0, pupil = 1, look = [0, 0], cable = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .01 * b * bo, 1 + .025 * (b * .5 + .5) * bo, 1 + .01 * b * bo); M(head, 0, .06 * Math.sin(u * W - .8), 0);
    R(head, .025 * Math.sin(u * W - .9), .2 * Math.sin(u * W), .03 * Math.sin(u * W * 2));
    both((n, s) => { R('arm_' + n, .06 * Math.sin(u * W - .6), 0, s * (.03 + .03 * b)); R('hand_' + n, .12 * Math.sin(u * W - 1.6), 0, .06 * s * Math.sin(u * W - 1.2)); M('shoulder_' + n, 0, .07 * Math.sin(u * W - .4), 0); R('antenna_' + n, .1 * Math.sin(u * W * 2 - 1), 0, s * .1 * Math.sin(u * W * 2 - 1.4)); });
    drones((n, s, k) => M(n, .14 * Math.sin(u * W + k * 1.7), .28 * Math.sin(u * W * 2 + k * 2.1), .12 * Math.cos(u * W + k)));
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.14 * Math.sin(u * W), .07 * Math.sin(u * W * 2)];
    cable = .14 * Math.sin(u * W - 1); cores(1 + .06 * Math.sin(u * W * 3));
  } else if (state === 'walk') {
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .3 * sw); M('leg_' + n, 0, .35 * lift, 0); R('shin_' + n, -.3 * lift); R('foot_' + n, .3 * lift - .12 * sw); R('arm_' + n, -.28 * sw); R('hand_' + n, -.2 * Math.sin(ph - 1.1)); M('shoulder_' + n, 0, .14 * Math.abs(Math.sin(ph - .9)), 0); R('antenna_' + n, .16 * Math.sin(ph * 2 - 1.2)); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .28, (step - .7) * .32 * bo, 0); R('body', -.05, Math.sin(u * W) * .09, -Math.sin(u * W) * .045); R(head, .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .5) * .04);
    drones((n, s, k) => { M(n, .12 * Math.sin(u * W * 2 + k), .3 * Math.sin(u * W * 2 + k * 2), .25); R(n, -.15, 0, -.08 * Math.sin(u * W + k)); });
    cable = .4 * Math.sin(u * W - 1.3);
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .5 * an); M(ROOT, 0, h * 1.0 * bo, 0); R(head, .14 * h * ov); both((n, s) => { R('arm_' + n, -.2 * h, 0, s * .28 * h); R('hand_' + n, -.3 * h); Sc('eye_' + n, 1 + .3 * h, 1 + .3 * h, 1 + .3 * h); R('antenna_' + n, 0, 0, -s * .3 * h); });
    drones((n, s, k) => M(n, s * .4 * h, .7 * bump(.2, .45 + k * .05, 1.2, T), -.3 * h));
    lid = -.6 * h; pupil = 1 - .45 * h; cores(1 + .3 * h);
  } else if (state === 'attack') { // plug slam: both fists up, hang, smash, heave back
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.2, 1.38, T)), slam = sm(1.2, 1.45, T) * (1 - sm(1.85, 2.8, T));
    both((n, s) => { R('arm_' + n, 2.7 * wind + .55 * slam * ov, 0, s * .16 * wind + s * .06 * slam); R('hand_' + n, .45 * wind - .3 * slam); });
    R('body', .2 * wind * an - .55 * slam * ov); R(head, .12 * wind + .2 * slam); legs(.45 * wind + 2.0 * slam);
    drones((n, s, k) => M(n, s * (.5 * wind + .9 * slam), .5 * wind + .6 * slam, .6 * wind));
    lid = .3 * slam; pupil = 1 - .35 * wind; cable = -.5 * slam; cores(1 + .3 * wind);
  } else if (state === 'attack2') { // grid beam: drones gather, the lens charges, then fires
    const wind = sm(0, 1.1, T) * (1 - sm(1.3, 1.45, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.9, 3.0, T));
    R('body', .16 * wind * an - .22 * shot * ov); R(head, .2 * wind - .26 * shot); M(head, Math.sin(T * 30) * .05 * wind, 0, -.25 * shot);
    both((n, s) => { R('arm_' + n, -.35 * wind + .25 * shot, 0, s * (.42 * wind + .2 * shot)); R('hand_' + n, .5 * wind); });
    legs(.7 * wind + .3 * shot); Sc('eye_lens', 1 + .22 * wind + .12 * shot, 1 + .22 * wind + .12 * shot, 1 + .5 * shot);
    drones((n, s, k) => { M(n, 0, .5 * wind, -1.9 * wind - .6 * shot); });
    pupil = 1 - .5 * wind + .5 * shot; open = .4 * wind; cores(1 + .35 * wind);
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .12, 0, k * .45); R('body', k * .14, 0, j * .06); R(head, k * .2 * ov, 0, j * .14); both((n, s) => { R('arm_' + n, -.2 * k, 0, s * .25 * k); R('antenna_' + n, -.4 * j, 0, s * .3 * j); }); Sc('body', 1 + j * .06, 1 - j * .07, 1 + j * .06);
    drones((n, s, kk) => M(n, s * .5 * k, .3 * j, .3 * k));
    lid = k; pupil = 1 - .5 * k; cable = .5 * j; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); both((n, s) => { R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .1); R('antenna_' + n, .25 * Math.sin(u * W * 3 + s)); });
    drones((n, s, k) => { M(n, .5 * Math.cos(u * W + k * 1.57), -.5 + .25 * Math.sin(u * W * 2 + k), .5 * Math.sin(u * W + k * 1.57)); R(n, 0, .4 * Math.sin(u * W), .12 * Math.sin(u * W + k)); });
    lid = .55; look = [.16 * Math.cos(u * W * 2), .12 * Math.sin(u * W * 2)]; pupil = .7;
  } else if (state === 'stunned') { // downed: weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.5 * k); R('body', -.3 * k); R(head, -.18 * k, 0, .18 * Math.sin(T * 3) * k); both((n, s) => { R('arm_' + n, .28 * k, 0, s * .12 * k); R('hand_' + n, -.25 * k); });
    drones((n, s, kk) => { M(n, 0, -2.2 * k + .2 * Math.sin(T * 5 + kk) * k, 0); R(n, 0, 0, s * .35 * k); });
    lid = .8 * k; pupil = 1 - .4 * k; cores(1 + (.35 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // shake and swell, then the machine pops apart
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .15 * shake, -3.6 * f + bnc * .6, 0); Sc('body', 1 + .12 * shake, 1 + .1 * shake, 1 + .12 * shake);
    R('body', .14 * f, 0, .08 * f); M(head, 0, 2.2 * bump(1.2, 1.55, 2.2, T), -.5 * f); R(head, -.35 * f, .5 * f, .3 * f);
    both((n, s) => { M('arm_' + n, s * 1.3 * f, -.8 * f + bnc, 0); R('arm_' + n, .4 * f, 0, s * .8 * f); M('shoulder_' + n, s * 1.3 * f, bump(1.2, 1.6, 2.4, T) * 2 - 3.6 * sm(1.6, 2.2, T), .6 * f); R('shoulder_' + n, f, 0, s * 1.4 * f);
      M('leg_' + n, s * .6 * f, 3.2 * f - bnc * .6, 0); R('leg_' + n, 1.35 * f, 0, s * .3 * f); });
    drones((n, s, k) => { const fall = sm(1.0 + k * .1, 2.0 + k * .1, T); M(n, s * 1.2 * fall + Math.sin(T * 40 + k) * .1 * shake, -8.4 * fall * fall, 0); R(n, 0, 0, .2 * fall); });
    lid = sm(1.0, 1.6, T); pupil = 1 - .6 * sm(.5, 1.2, T); cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); pupil = .4 + .6 * sm(1.1, 1.6, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * 6.283, 0);
    drones((n, s, k2) => M(n, s * 3 * (1 - sm(.9 + k2 * .1, 1.6 + k2 * .1, T)), 0, 0));
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.7 * dip * an); M(ROOT, 0, h * 1.1 * bo, 0); R('body', 0, Math.sin(T * 6) * .14 * up); both((n, s) => { R('arm_' + n, 2.4 * up, 0, s * .45 * up); R('hand_' + n, .25 * Math.sin(T * 12) * up); }); R(head, .08 * up, 0, .16 * Math.sin(T * 6) * up);
    drones((n, s, k) => { M(n, .5 * Math.sin(T * 5 + k * 1.57) * up, .8 * Math.abs(Math.sin(T * 6 + k)) * up, 0); R(n, 0, W * sm(.5 + k * .15, 1.7 + k * .15, T), 0); });
    lid = .35 * up; pupil = 1 + .25 * up; cable = .6 * Math.sin(T * 9) * up;
  } else if (state === 'taunt') { // signature gesture: knock the plugs together in front of the gem
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T));
    both((n, s) => { const d = Math.max(0, Math.sin(T * 11)); R('arm_' + n, 1.05 * k, 0, -s * (.34 + .14 * d) * k); R('hand_' + n, .2 * k, 0, -s * .3 * d * k); }); R('body', .08 * k); R(head, -.1 * k, 0, .1 * Math.sin(T * 5.5) * k);
    drones((n, s, kk) => M(n, 0, .4 * Math.abs(Math.sin(T * 11 + kk)) * k, 0));
    lid = .4 * k; pupil = 1 + .2 * k; cores(1 + .18 * k * Math.abs(Math.sin(T * 11)));
  } else if (state === 'entrance') { // boots up from a slump while the drones fly in
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    legs(1.8 * (1 - rise)); R('body', -.3 * (1 - rise) + .14 * roar); R(head, -.34 * (1 - rise) + .16 * roar + sh * .02); both((n, s) => { R('arm_' + n, .2 * roar, 0, s * .8 * roar * ov); R('hand_' + n, -.3 * roar); R('antenna_' + n, 0, 0, s * .2 * sh); });
    drones((n, s, k) => { const in_ = sm(.6 + k * .15, 1.7 + k * .15, T); M(n, s * 5 * (1 - in_), 4 * (1 - in_) + .4 * roar, 0); });
    M('body', sh * .06, 0, 0); lid = 1 - sm(1.0, 1.5, T); pupil = .3 + .7 * sm(1.2, 1.9, T) + .3 * roar; cores(1 + .4 * roar);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .1 * k, sh * .04, 0); R(head, .12 * k, sh * .08, 0); both((n, s) => { R('arm_' + n, .3 * k, 0, s * .75 * k); R('hand_' + n, .3 * sh); M('shoulder_' + n, 0, .25 * Math.abs(sh), 0); R('antenna_' + n, 0, 0, s * .25 * sh); });
    drones((n, s, kk) => { M(n, s * .7 * k, .6 * k * Math.sin(T * 9 + kk * 1.57), 0); R(n, 0, W * sm(.2, S.d - .3, T), 0); });
    lid = state === 'enrage' ? .42 * k : -.4 * k; pupil = 1 - .4 * k; open = .25 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f;
    M('body', 0, c.hover * f, 0); drones(n => M(n, 0, c.hover * f * .6, 0));
  }
  // gears and rotors: whole turns per loop so the clips join without a jump
  const spin = S.loop ? u * W : sm(0, S.d, T) * W * 2;
  R('chest_gear', 0, 0, state === 'idle' || state === 'stun' ? spin / 8 * 2 : spin); R('back_gear', 0, 0, state === 'idle' || state === 'stun' ? -spin / 8 * 2 : -spin);
  M('chest_gear', 0, 0, -.2 * open); M('weak_core_1', 0, 0, -.3 * open); both((n, s) => M('shoulder_' + n, s * .14 * open, .12 * open, 0));
  // shutter drops over the lens to blink or frown; wide eyes lift it
  M('eye_shutter', 0, -.62 * Math.max(0, lid) - .12 * Math.min(0, lid), 0); Sc('eye_shutter', 1, 1 + Math.max(0, lid) * 4.2, 1);
  Sc('eye_pupil', pupil, pupil, 1); M('eye_pupil', look[0], look[1], 0); M('eye_iris', look[0] * .6, look[1] * .6, 0);
  R('tail_cable', 0, cable * .5, cable * .2); R('tail_plug', 0, cable * .4, cable * .5);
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
const PAIRED = ['eye', 'arm', 'hand', 'hand_trim', 'leg', 'knee', 'knee_light', 'shin', 'shin_plate'];
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'chest_gear', 'eye_lens', 'eye_pupil', 'eye_shutter', 'head_trim', 'tail_cable', 'tail_plug', 'drones', 'drones_face'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /rivets|trim|seams|gear|cuff|bezel|glint|iris|light|face|rotor|wings|screen|ring|shutter/;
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
  const eye = world(names.indexOf('eye_lens'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -.5, 'eye lens at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  T('Triangles per part', biggest[1] <= spec.partCap, 'largest is ' + biggest[0] + ' with ' + biggest[1] + ', cap ' + spec.partCap);
  const big = model.parts.filter(p => DECOR.test(p.name) && p.triCount > Math.max(model.map.head_or_core.triCount, model.map.body_panels.triCount));
  T('Decor cheaper than the silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'largest silhouette part has ' + Math.max(model.map.head_or_core.triCount, model.map.body_panels.triCount));
  T('Indexed triangles', indexed, 'all parts use index buffers');
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White base colour and COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'vertex colours carry the paint');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(', ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; const cx = model.map.body.pivot[0]; for (const n of PAIRED) { const p = model.map[n + '_L'], q = model.map[n + '_R']; if (!p || !q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0] - 2 * cx), Math.abs(p.bounds.max[0] + q.bounds.min[0] - 2 * cx), Math.abs(p.bounds.min[1] - q.bounds.min[1])); }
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
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 16; f++) { const ps = pose(state, s.d * f / 16.5, S.personality); for (const [n, v] of Object.entries(ps)) if (n !== S.id && model.map[n] && (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005))) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, CONDITION, ROOT, build, pose, glb, parse, selfTest, manifest, gameName, restT, rng, hex2 };
})(typeof window !== 'undefined' ? window : globalThis);
