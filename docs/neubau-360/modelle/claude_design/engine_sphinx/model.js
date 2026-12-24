/* ClockworkSphinx engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_ClockworkSphinx', name: 'ClockworkSphinx', type: 'BOSS', seed: 12,
  size: [12, 14, 12], guideSize: [12, 14, 12], budget: 5000, partCap: 700,
  glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { gold: 'EDB436', copper: 'BE6A2C', cream: 'F7E9BE', brown: '70401F', white: 'FFFAEC', tongue: 'FF7A1A', pupil: '2B1A12' },
  personality: { speed: .9, bounce: 1, anticipation: 1, overshoot: 1.25 },
  sound: { hum: 62, clonk: 190, whine: 175 }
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

/* ---------- extra geometry for the StormAdmiral ---------- */
// cylinder between two points (the base kit only has axis aligned ones)
function cylAB(a, b, r0, r1, n) {
  const d = norm(sub(b, a)), u = norm(cross(d, Math.abs(d[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), v = cross(d, u);
  const ring = (c, r) => Array.from({ length: n }, (_, i) => { const t = i / n * Math.PI * 2; return add(c, add(mul(u, Math.cos(t) * r), mul(v, Math.sin(t) * r))); });
  const A = ring(a, r0), B = ring(b, r1), T = [];
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...quad(A[i], A[j], B[j], B[i])); }
  for (let i = 1; i < n - 1; i++) { T.push([A[0], A[i], A[i + 1]]); T.push([B[0], B[i], B[i + 1]]); }
  return orient(T, mul(add(a, b), .5));
}
// flat polygon in XY pushed to depth d, centred on z. The outline must be visible from its centre point.
function prism(pts, d, z) {
  let area = 0; for (let i = 0; i < pts.length; i++) { const a = pts[i], b = pts[(i + 1) % pts.length]; area += a[0] * b[1] - b[0] * a[1]; }
  const P = area < 0 ? pts.slice().reverse() : pts, c = P.reduce((s, p) => [s[0] + p[0] / P.length, s[1] + p[1] / P.length], [0, 0]), T = [];
  const F = p => [p[0], p[1], z + d / 2], B = p => [p[0], p[1], z - d / 2];
  for (let i = 0; i < P.length; i++) { const a = P[i], b = P[(i + 1) % P.length];
    T.push([F(c), F(a), F(b)], [B(c), B(b), B(a)], [B(a), B(b), F(b)], [B(a), F(b), F(a)]); }
  return T;
}
// ring shaped outline drawn as one closed strip
const torus = (cx, cy, cz, rx, rz, r, n, m) => { const path = Array.from({ length: n + 1 }, (_, i) => { const a = i / n * Math.PI * 2; return [cx + Math.cos(a) * rx, cy, cz + Math.sin(a) * rz]; }); return tube(path, r, m); };
// ship hull along Z: stations = [z, half width, deck height, keel height]; pick chooses which strakes belong to a part
function hull(st, pick, caps) {
  const R = st.map(([z, w, t, b]) => { const h = t - b; return [[-w, t, z], [-w * .97, t - h * .42, z], [-w * .62, b + h * .12, z], [0, b, z], [w * .62, b + h * .12, z], [w * .97, t - h * .42, z], [w, t, z]]; });
  const T = [], mid = i => [0, (st[i][2] + st[i][3] + st[i + 1][2] + st[i + 1][3]) / 4, (st[i][0] + st[i + 1][0]) / 2];
  for (let i = 0; i < R.length - 1; i++) for (let k = 0; k < 7; k++) { if (!pick(k)) continue; const l = (k + 1) % 7;
    T.push(...orient(quad(R[i][k], R[i][l], R[i + 1][l], R[i + 1][k]), mid(i))); }
  if (caps) for (const [e, q] of [[0, 1], [R.length - 1, R.length - 2]]) for (let k = 1; k < 6; k++) T.push(...orient([[R[e][0], R[e][k], R[e][k + 1]]], R[q][3].map((v, i) => i === 1 ? (st[q][2] + st[q][3]) / 2 : v)));
  return T;
}

/* ---------- extra geometry for the ClockworkSphinx ---------- */
// loft along Z (a lion torso lies flat): rings = [z, half width, half height, centre y]
function shellZ(rings, n, e, pick, caps) {
  const k = 2 / (e || 3), T = [];
  const R = rings.map(([z, w, h, yc]) => Array.from({ length: n }, (_, i) => { const a = (i + .5) / n * Math.PI * 2, c = Math.cos(a), s = Math.sin(a);
    return [Math.sign(c) * Math.pow(Math.abs(c), k) * w, yc + Math.sign(s) * Math.pow(Math.abs(s), k) * h, z]; }));
  for (let r = 0; r < R.length - 1; r++) { const mid = [0, (rings[r][3] + rings[r + 1][3]) / 2, (rings[r][0] + rings[r + 1][0]) / 2];
    for (let i = 0; i < n; i++) { const j = (i + 1) % n; if (pick(r, i)) T.push(...orient(quad(R[r][i], R[r][j], R[r + 1][j], R[r + 1][i]), mid)); } }
  if (caps) for (const [e_, q] of [[0, 1], [R.length - 1, R.length - 2]]) for (let i = 1; i < n - 1; i++) T.push(...orient([[R[e_][0], R[e_][i], R[e_][i + 1]]], [0, rings[q][3], rings[q][0]]));
  return T;
}
// straight stroke in the XY plane, used for clock digits and tick marks
const stroke = (x0, y0, x1, y1, w, d, z) => { const dx = x1 - x0, dy = y1 - y0, L = Math.hypot(dx, dy);
  return box(w, L + w * .6, d).map(t => t.map(v => { const c = dy / L, s = -dx / L; return [v[0] * c - v[1] * s + (x0 + x1) / 2, v[0] * s + v[1] * c + (y0 + y1) / 2, v[2] + z]; })); };

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], side = [0, 0, X], faceX = [0, X, 0];
  const jit = () => (rand() - .5) * .05;

  /* ---- lion torso: gold plates with two copper bands ---- */
  const BR = [[-4.1, 1.35, 1.3, 5.45], [-3.55, 2.25, 1.95, 5.3], [-2.4, 2.4, 1.95, 5.05], [-.9, 2.05, 1.65, 4.75], [.6, 2.15, 1.7, 4.7], [2.0, 2.3, 1.85, 4.8], [2.9, 1.45, 1.25, 4.8]];
  P('body', null, C.gold, [0, 4.7, 1.4]).add(shellZ(BR, 12, 2.6, r => r !== 2 && r !== 4, true));
  P('body_bands', 'body', C.copper, [0, 4.8, -.4]).add(shellZ(BR, 12, 2.6, r => r === 2 || r === 4, false));
  const rv = P('body_rivets', 'body', C.cream, [0, 5, -1]);
  for (const s of [-1, 1]) for (const [z, x, y] of [[-3.0, 1.98, 5.9], [-1.6, 1.82, 5.6], [-.1, 1.72, 5.35], [1.4, 1.82, 5.45]]) rv.add(rivet([s * x, y + jit(), z], [s * .95, .3, 0], .17));
  P('neck', 'body', C.copper, [0, 6.3, -3.0]).add(cylAB([0, 5.9, -2.8], [0, 8.9, -3.7], 1.8, 1.45, 10));

  /* weak point 1: the chest core in its gear */
  P('chest_gear', 'body', C.copper, [0, 5.4, -4.15]).add(gear(1.3, 1.08, .45, 7), [0, 5.4, -4.28]).add(washer(.66, .9, .3, 8), [0, 5.4, -4.55]);
  P('weak_core_1', 'chest_gear', G_.core, [0, 5.4, -4.4], true).add(cyl(.7, .5, .45, 10), [0, 5.4, -4.66], front);

  /* weak point 2: the back core, tilted up so players behind and above see it */
  P('back_ring', 'body', C.copper, [0, 6.0, 2.3]).add(washer(.62, .98, .5, 10), [0, 6.0, 2.45], [-.6, 0, 0]);
  P('weak_core_2', 'back_ring', G_.core, [0, 6.0, 2.45], true).add(cyl(.66, .46, .5, 10), [0, 6.1, 2.6], [X - .6, 0, 0]);

  /* ---- head: clock case, face, numbers, hands ---- */
  const cy = 10.25, H = [0, 8.7, -4.0];
  P('head_or_core', 'neck', C.gold, H).add(cyl(2.2, 2.2, 1.2, 14), [0, cy, -4.95], front);
  P('clock_bezel', 'head_or_core', C.gold, [0, cy, -5.6]).add(washer(1.97, 2.28, .5, 14), [0, cy, -5.62]);
  P('clock_face', 'head_or_core', C.cream, [0, cy, -5.6]).add(cyl(1.94, 1.94, .25, 14), [0, cy, -5.65], front);
  // hidden inside the case; phase 3 slides it forward over the face
  P('clock_face_rage', 'head_or_core', G_.core, [0, cy, -5.55], true).add(cyl(1.86, 1.86, .16, 14), [0, cy, -5.55], front);
  // screen coordinates (sx to the viewer's right); the world x axis runs the other way for the front camera
  const nm = P('clock_numbers', 'head_or_core', C.brown, [0, cy, -5.8]);
  const L = (sx0, sy0, sx1, sy1) => nm.add(stroke(-sx0 * .94, cy + sy0 * .94, -sx1 * .94, cy + sy1 * .94, .15, .2, -5.86));
  L(-.19, 1.72, -.19, 1.27);                                                                       // 1
  L(.02, 1.72, .28, 1.72); L(.28, 1.72, .28, 1.52); L(.28, 1.52, .02, 1.3); L(.02, 1.3, .3, 1.3);  // 2
  L(1.55, -.45, 1.3, -.78); L(1.3, -.78, 1.72, -.78); L(1.55, -.5, 1.55, -.98);                    // 4
  for (const y of [-.45, -.72, -.99]) L(-1.64, y, -1.38, y); L(-1.64, -.45, -1.64, -.99); L(-1.38, -.45, -1.38, -.99); // 8
  for (const h of [6]) { const a = h / 12 * Math.PI * 2; L(Math.sin(a) * 1.6, Math.cos(a) * 1.6, Math.sin(a) * 1.76, Math.cos(a) * 1.76); }
  const hub = [0, cy + .66, -6.05];
  P('hand_minute', 'clock_face', C.brown, hub).add(prism([[-.1, hub[1] - .15], [.1, hub[1] - .15], [.08, hub[1] + .58], [0, hub[1] + .76], [-.08, hub[1] + .58]], .16, -6.02));
  P('hand_hour', 'clock_face', C.copper, hub).add(prism([[-.13, hub[1] - .1], [.13, hub[1] - .1], [.11, hub[1] + .34], [0, hub[1] + .52], [-.11, hub[1] + .34]], .16, -6.11), [0, 0, 0]);
  map.hand_hour.tris = place(map.hand_hour.tris.map(t => t.map(v => sub(v, hub))), hub, [0, 0, 1.05]); // resting at two o'clock
  P('clock_hub', 'clock_face', C.gold, hub).add(cyl(.2, .14, .28, 8), [hub[0], hub[1], -6.16], front);

  /* ---- friendly face on the clock ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .8, ey = cy - .04;
    P('eye_ring_' + n, 'head_or_core', C.copper, [ex, ey, -5.8]).add(washer(.51, .61, .22, 10), [ex, ey, -5.84]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, -5.85], true).add(cyl(.54, .48, .3, 12), [ex, ey, -5.87], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, -6.02]).add(cyl(.37, .31, .18, 10), [ex - s * .03, ey - .02, -6.05], front).add(box(.17, .17, .15), [ex + .13, ey + .13, -6.13]);
    P('eye_lid_' + n, 'head_or_core', C.cream, [ex, ey + .6, -6.15]).add(box(1.16, .16, .2), [ex, ey + .66, -6.14]);
    P('brow_' + n, 'head_or_core', C.brown, [ex, ey + .7, -5.9]).add(stroke(ex - .36, ey + .8 - s * .04, ex + .02, ey + .92, .17, .24, -5.92)).add(stroke(ex - .02, ey + .92, ex + .36, ey + .8 + s * .04, .17, .24, -5.92));
  }
  const my = cy - .72;
  P('mouth', 'head_or_core', C.pupil, [0, my, -5.85]).add(prism([[-.86, my + .12], [-.4, my + .02], [0, my], [.4, my + .02], [.86, my + .12], [.66, my - .38], [.34, my - .64], [0, my - .72], [-.34, my - .64], [-.66, my - .38]], .2, -5.83));
  P('mouth_inner', 'mouth', C.tongue, [0, my - .4, -5.95]).add(prism([[-.46, my - .34], [-.2, my - .26], [0, my - .3], [.2, my - .26], [.46, my - .34], [.24, my - .56], [0, my - .62], [-.24, my - .56]], .18, -5.9));
  P('teeth', 'mouth', C.white, [0, my, -5.95]).add(prism([[-.66, my + .02], [0, my - .08], [.66, my + .02], [.58, my - .16], [0, my - .22], [-.58, my - .16]], .18, -5.91));

  /* ---- striped pharaoh headdress around the case ---- */
  const HR = [[7.35, 3.05, .6, -4.15], [8.15, 3.12, .9, -4.05], [8.95, 3.1, 1.2, -3.95], [9.75, 3.0, 1.35, -3.95], [10.55, 2.84, 1.35, -3.95], [11.3, 2.6, 1.33, -4.0], [11.95, 2.2, 1.2, -4.05], [12.5, 1.6, .9, -4.1], [12.85, .6, .4, -4.15]];
  const back = (r, i, c, s) => s > .55;
  P('headdress', 'head_or_core', C.gold, [0, 9, -3.8]).add(shell(HR, 14, 2.5, (r, i, c, s) => back(r, i, c, s) ? i % 2 === 0 : r % 2 === 0, true));
  P('headdress_stripes', 'head_or_core', C.copper, [0, 9, -3.8]).add(shell(HR, 14, 2.5, (r, i, c, s) => back(r, i, c, s) ? i % 2 === 1 : r % 2 === 1, false));
  for (const s of [-1, 1]) for (let k = 0; k < 4; k++) { const y = 7.95 - k * .5, x = s * (2.3 - k * .08), w = 1.3 - k * .1;
    map[k % 2 ? 'headdress_stripes' : 'headdress'].add(box(w, .55, .55), [x, y, -4.75 - k * .05]); }
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('head_knob_' + n, 'head_or_core', C.gold, [s * 2.62, cy, -5.0]).add(cyl(.56, .56, .6, 10), [s * 2.62, cy, -5.1], front).add(gear(.44, .3, .24, 5), [s * 2.62, cy, -5.46]);
    /* steam pipes */
    P('pipe_' + n, 'head_or_core', C.copper, [s * 1.1, 12.4, -4.1]).add(tube([[s * 1.05, 12.2, -4.1], [s * 1.16, 13.0, -4.1], [s * 1.34, 13.5, -4.1], [s * 1.66, 13.74, -4.1]], .24, 6)).add(cylAB([s * 1.58, 13.7, -4.1], [s * 2.0, 13.92, -4.1], .34, .36, 8));
  }

  /* weak point 3: the crown lamp */
  P('crown_ring', 'head_or_core', C.gold, [0, 12.4, -5.1]).add(washer(.4, .68, .5, 8), [0, 12.74, -5.3]).add(box(.5, .5, .7), [0, 12.2, -5.0]);
  P('weak_core_3', 'crown_ring', G_.core, [0, 12.74, -5.3], true).add(cyl(.45, .3, .45, 10), [0, 12.74, -5.5], front);

  /* ---- clockwork wings: feathers fan out along the whole arm and sweep back ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', root = [s * 2.1, 6.9, -2.3], el = [s * 3.55, 10.2, -2.3];
    P('wing_arm_' + n, 'body', C.copper, root).add(cylAB(root, [el[0], el[1] - .1, -2.45], .34, .28, 6)).add(cylAB([root[0] + s * .6, root[1] - .4, -2.3], [el[0] + s * .3, el[1] - .6, -2.3], .2, .18, 6)).add(gear(.8, .6, .4, 7), [root[0] + s * .25, root[1] + .25, -2.55]);
    P('wing_gear_' + n, 'wing_arm_' + n, C.gold, el).add(gear(.72, .52, .34, 6), [el[0], el[1], -2.72]).add(cyl(.24, .17, .2, 6), [el[0], el[1], -2.96], front);
    const gold = P('wing_feathers_' + n, 'wing_arm_' + n, C.gold, el), dark = P('wing_tips_' + n, 'wing_feathers_' + n, C.copper, el);
    [[1.0, 50, 2.4], [.9, 33, 3.0], [.76, 17, 3.15], [.62, 2, 3.0], [.48, -13, 2.7], [.34, -28, 2.3], [.2, -44, 1.9]].forEach(([at, deg, len_], i) => {
      const a = deg * Math.PI / 180, u = [s * Math.cos(a), Math.sin(a)], v = [-Math.sin(a) * s, Math.cos(a)], L_ = len_ + jit(), o = [root[0] + (el[0] - root[0]) * at, root[1] + (el[1] - root[1]) * at];
      const pt = (d, w) => [o[0] + u[0] * d + v[0] * w, o[1] + u[1] * d + v[1] * w];
      (i % 2 ? dark : gold).add(prism([pt(0, -.24), pt(L_ * .7, -.45), pt(L_ * .93, -.32), pt(L_, 0), pt(L_ * .93, .32), pt(L_ * .7, .45), pt(0, .24)], .22, -2.2 + i * .07));
    });
    for (const q of [map['wing_arm_' + n], map['wing_gear_' + n], gold, dark]) { const sweep = v => [v[0], v[1], v[2] + .55 * Math.max(0, Math.abs(v[0]) - 2.5)]; q.tris = q.tris.map(t => t.map(sweep)); q.pivot = sweep(q.pivot); }
  }

  /* ---- front legs: shoulder gear, piston, chunky paw ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', sh = [s * 1.85, 4.8, -3.0];
    P('front_leg_' + n, 'body', C.gold, sh).add(cyl(.95, .95, .8, 10), [s * 2.08, 4.8, -3.0], side)
      .add(cylAB([s * 2.15, 4.6, -3.05], [s * 2.2, 3.0, -3.45], .55, .5, 8)).add(loft([[1.05, .68, .66, -3.55], [2.2, .76, .76, -3.55], [2.85, .66, .66, -3.5]], 10, 2.6), [s * 2.2, 0, 0]);
    P('front_gear_' + n, 'front_leg_' + n, C.copper, [s * 2.55, 4.8, -3.0]).add(gear(.68, .5, .3, 6), [s * 2.6, 4.8, -3.0], faceX).add(cyl(.6, .6, .8, 8), [s * 2.2, 2.95, -3.5], side);
    const paw = P('front_paw_' + n, 'front_leg_' + n, C.gold, [s * 2.2, 1.15, -3.7]);
    paw.add(loft([[0, 1.0, 1.15, -3.95], [.55, 1.05, 1.2, -3.95], [1.05, .85, .9, -3.8], [1.3, .55, .6, -3.65]], 10, 2.8), [s * 2.2, 0, 0]);
    for (const k of [-1, 0, 1]) paw.add(box(.55, .55, .5), [s * 2.2 + k * .62, .3, -5.05]);
  }

  /* ---- hind legs: big haunch, bent shin, paw ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 2.0, 4.5, 1.5];
    P('hind_leg_' + n, 'body', C.gold, hip).add(cyl(1.4, 1.4, .9, 12), [s * 2.2, 4.3, 1.5], side)
      .add(cylAB([s * 2.3, 3.7, 1.6], [s * 2.35, 2.25, 2.65], .66, .55, 8)).add(cylAB([s * 2.35, 2.3, 2.62], [s * 2.35, .9, 1.55], .52, .6, 8));
    P('hind_gear_' + n, 'hind_leg_' + n, C.copper, [s * 2.75, 4.3, 1.5]).add(gear(1.0, .76, .32, 6), [s * 2.74, 4.3, 1.5], faceX).add(cyl(.62, .62, .9, 6), [s * 2.35, 2.25, 2.66], side);
    const paw = P('hind_paw_' + n, 'hind_leg_' + n, C.gold, [s * 2.35, 1.05, 1.55]);
    paw.add(loft([[0, .9, 1.1, 1.25], [.55, .95, 1.15, 1.25], [1.1, .7, .8, 1.4]], 10, 2.8), [s * 2.35, 0, 0]);
    for (const k of [-1, 0, 1]) paw.add(box(.5, .5, .45), [s * 2.35 + k * .56, .28, .2]);
  }

  /* ---- tail with bell ---- */
  P('tail_1', 'body', C.copper, [0, 4.9, 2.8]).add(cylAB([0, 4.9, 2.8], [0, 4.35, 4.2], .38, .3, 8)).add(cyl(.5, .5, .6, 8), [0, 4.35, 4.2], side);
  P('tail_2', 'tail_1', C.gold, [0, 4.35, 4.2]).add(cylAB([0, 4.35, 4.2], [0, 2.95, 5.05], .3, .26, 8)).add(cyl(.42, .42, .56, 8), [0, 2.95, 5.05], side);
  P('tail_bell', 'tail_2', C.gold, [0, 2.95, 5.05]).add(cylAB([0, 2.95, 5.05], [0, 2.4, 5.15], .2, .2, 6))
    .add(loft([[1.05, .92, .92, 5.15], [1.3, .86, .86, 5.15], [1.55, .62, .62, 5.15], [2.25, .54, .54, 5.15], [2.55, .28, .28, 5.15]], 10, 2));
  P('bell_clapper', 'tail_bell', C.brown, [0, 1.3, 5.15]).add(shell(ballRings(.9, .3, .3, .3, [-55, 0, 55]), 8, 2, () => true, true).map(t => t.map(v => [v[0], v[1], v[2] + 5.15]))).add(box(.18, .4, .18), [0, 1.15, 5.15]);

  // parents before children, because the exporter links each node to one that already exists
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));

  /* fit: the box of the brief exactly; the small per axis stretch is reported in the manifest */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = [0, 1, 2].map(i => spec.size[i] / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k, offset: off };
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
const CONDITION = { phase2: { open: .55 }, phase3: { open: 1 } };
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
  // the torso sinks while legs and paws take the difference back, so the paws stay on the ground
  const crouch = c => { M('body', 0, -c, 0); both(n => { for (const l of ['front', 'hind']) { M(l + '_leg_' + n, 0, c * .5, 0); M(l + '_paw_' + n, 0, c * .5, 0); } }); M('tail_1', 0, c * .7, 0); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  // wing: raise is positive upwards on both sides; fan spreads the feathers
  const wings = (raise, sweep, fan) => both((n, s) => { R('wing_arm_' + n, 0, s * (sweep || 0), s * raise); R('wing_feathers_' + n, 0, 0, s * (fan || 0)); R('wing_tips_' + n, 0, 0, s * (fan || 0) * .6); });
  const tail = (x, y) => { R('tail_1', -x, y * .5, 0); R('tail_2', x * -.8, y * .7, 0); R('tail_bell', x * .6, y * .5, y * .9); R('bell_clapper', 0, 0, -y * 1.6); };
  const tick = x => { const n = Math.floor(x), f = sm(0, .28, x - n); return n + f; }; // clock hands move in steps
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = proud frown, negative = raised
  let lid = 0, brow = 0, look = [0, 0], open = 0, minute = 0, hour = 0, grin = 1, gape = 1, gearSpin = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .008 * b * bo, 1 + .02 * (b * .5 + .5) * bo, 1);
    M(head, 0, .1 * Math.sin(u * W - .9) * bo, 0); R(head, .02 * Math.sin(u * W - 1), .1 * Math.sin(u * W), .025 * Math.sin(u * W * 2 - .4));
    wings(.07 * Math.sin(u * W - .5) * bo, .05 * Math.sin(u * W), .04 * Math.sin(u * W - 1.3));
    tail(.05 * Math.sin(u * W * 2), .22 * Math.sin(u * W - .8));
    minute = -W / 60 * tick(T) * 0 + W * tick(T) / 4; hour = W * u * 0;
    gearSpin = W * tick(T * 2) / 24;
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.07 * Math.sin(u * W), .03 * Math.sin(u * W * 2)];
    cores(1 + .07 * Math.sin(u * W * 2));
  } else if (state === 'walk') { // slow proud prowl: diagonal pairs, head lags the body
    const step = Math.abs(Math.cos(u * W));
    both((n, s) => { for (const [l, off] of [['front', s > 0 ? Math.PI : 0], ['hind', s > 0 ? 0 : Math.PI]]) { const ph = u * W + off, sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R(l + '_leg_' + n, .24 * sw); M(l + '_leg_' + n, 0, .5 * lift, 0); R(l + '_paw_' + n, -.24 * sw + .2 * lift); } });
    M('body', Math.sin(u * W) * .18, (step - .7) * .3 * bo, 0); both(n => { M('front_leg_' + n, 0, .21 * bo * (1 - step), 0); M('hind_leg_' + n, 0, .21 * bo * (1 - step), 0); }); R('body', 0, Math.sin(u * W) * .045, -Math.sin(u * W) * .035);
    M(head, 0, .18 * Math.abs(Math.sin(u * W - .7)), 0); R(head, .03, -Math.sin(u * W - .5) * .08, Math.sin(u * W - .5) * .05);
    wings(.1 * Math.sin(u * W * 2 - 1.2) * bo, .08, .05 * Math.sin(u * W * 2 - 2));
    tail(.08 * Math.sin(u * W * 2 - 1), .34 * Math.sin(u * W - 1.2));
    minute = W * tick(T / S.d * 8) / 8; gearSpin = W * u;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    crouch(j * .5 * an); M(ROOT, 0, h * .8 * bo, 0); M(head, 0, .4 * h * ov, 0); R(head, .1 * h);
    wings(.55 * h * ov, -.1 * h, .25 * h); tail(.5 * h, .2 * h);
    both(n => Sc('eye_' + n, 1 + .2 * h, 1 + .2 * h, 1));
    minute = W * 2 * sm(.2, .9, T); lid = -.5 * h; brow = -h; grin = 1 - .45 * h; gape = 1 + .8 * h; cores(1 + .3 * h);
  } else if (state === 'attack') { // chime beam: hands race, chest core charges, then fires
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.3, 1.42, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.8, 2.8, T));
    crouch(.75 * wind); R('body', .1 * wind * an - .07 * shot * ov, 0, 0); M('body', 0, 0, .5 * wind - .6 * shot * ov);
    R(head, .14 * wind - .2 * shot, 0, 0); M(head, 0, 0, .25 * wind - .45 * shot);
    wings(.45 * wind - .35 * shot * ov, .18 * wind - .25 * shot, .15 * shot); tail(.4 * wind, .15 * Math.sin(T * 14) * wind);
    Sc('weak_core_1', 1 + .45 * wind, 1 + .45 * wind, 1 + .45 * wind); Sc('chest_gear', 1 + .14 * wind, 1 + .14 * wind, 1);
    gearSpin = W * 2 * sm(0, 1.35, T); minute = W * 5 * sm(0, 1.3, T * 1); hour = W * sm(0, 1.3, T);
    lid = .34 * wind; brow = Math.max(wind, shot); grin = 1 + .1 * shot; gape = 1 - .5 * wind + .7 * shot;
  } else if (state === 'attack2') { // midnight stomp: rear up on the haunches, slam both paws
    const up = sm(.1, 1.1, T) * (1 - sm(1.25, 1.45, T)), slam = sm(1.25, 1.45, T) * (1 - sm(1.95, 3.0, T));
    crouch(.3 * bump(0, .25, .6, T) * an + .9 * slam);
    R('body', .5 * up - .12 * slam * ov, 0, 0); M('body', 0, .5 * up, 0);
    both((n, s) => { R('front_leg_' + n, -.75 * up, 0, s * .12 * up); R('front_paw_' + n, .5 * up); R('hind_leg_' + n, -.5 * up); });
    R(head, -.3 * up - .12 * slam, 0, 0); wings(.7 * up - .5 * slam * ov, 0, .25 * up); tail(.5 * up, 0);
    minute = W * 2 * sm(0, 1.45, T); gearSpin = W * 3 * sm(0, 2.0, T); cores(1 + .3 * up);
    lid = .3 * slam; brow = up + slam; gape = 1 + .7 * up - .6 * slam; open = .3 * up;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .14, 0, k * .5); R('body', k * .09, 0, j * .05); Sc('body', 1 + j * .05, 1 - j * .06, 1 + j * .05);
    R(head, k * .22 * ov, 0, j * .16); Sc(head, 1 + j * .06, 1 - j * .07, 1);
    wings(.4 * k + .2 * j, 0, .2 * j); tail(.5 * k, .5 * j);
    lid = k; brow = -.7 * k; grin = 1 - .5 * k; gape = 1 - .5 * k; minute = -W * .5 * k; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .08 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .02 * Math.cos(u * W), 0, .05 * Math.sin(u * W));
    wings(-.3 + .08 * Math.sin(u * W * 2), 0, -.12); tail(.05, .12 * Math.sin(u * W));
    minute = W * u; hour = -W * u; lid = .55; look = [.11 * Math.cos(u * W * 2), .09 * Math.sin(u * W * 2)]; brow = -.5; grin = .7;
  } else if (state === 'stunned') { // downed: lies on its belly, weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    crouch(1.45 * k); R(head, -.22 * k, 0, .18 * Math.sin(T * 3) * k); M(head, 0, -.3 * k, -.2 * k);
    wings(-.75 * k, -.1 * k, -.2 * k); tail(.08 * k, .1 * Math.sin(T * 3) * k);
    minute = -W * sm(0, 2.8, T); lid = .72 * k; brow = -.7 * k; grin = 1 - .4 * k; gape = 1 - .4 * k; cores(1 + (.4 + .14 * Math.sin(T * 8)) * k); open = .3 * k;
  } else if (state === 'death') { // wind down, shake, then the clockwork pops apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .16 * shake, -2.4 * f + bnc * .6, 0); Sc('body', 1 + .1 * shake, 1 + .09 * shake, 1 + .08 * shake);
    M(head, 0, 1.6 * bump(1.2, 1.55, 2.3, T) - .6 * f, -.8 * f); R(head, -.25 * f, .3 * f, .35 * f);
    both((n, s) => { M('wing_arm_' + n, s * 2.6 * f, 2.2 * bump(1.2, 1.55, 2.3, T) - 2.6 * sm(1.6, 2.3, T) + bnc, .8 * f); R('wing_arm_' + n, 0, 0, -s * .9 * f);
      for (const l of ['front', 'hind']) { M(l + '_leg_' + n, s * 1.1 * f, 2.0 * f - bnc * .5, 0); R(l + '_leg_' + n, 0, 0, s * .7 * f); }
      M('pipe_' + n, s * .8 * f, 1.5 * bump(1.2, 1.5, 2.2, T), 0); R('pipe_' + n, 0, 0, -s * 1.3 * f); M('head_knob_' + n, s * 1.6 * f, 0, 0); });
    tail(-.7 * f, .5 * shake); lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); gape = 1 + .6 * shake; minute = W * 6 * sm(0, 1.6, T); hour = W * 2 * sm(0, 1.6, T); gearSpin = W * 2 * sm(.3, 1.6, T); cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0);
    wings(.9 * bump(.9, 1.35, 2.0, T), 0, .25 * bump(1.0, 1.4, 1.9, T)); minute = -W * 3 * (1 - sm(.2, 1.6, T));
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    crouch(.6 * dip * an); M(ROOT, 0, h * 1.1 * bo, 0); R(head, .1 * up, 0, .16 * Math.sin(T * 6) * up);
    wings(.45 * up + .35 * Math.sin(T * 12) * up, 0, .2 * up); tail(.6 * up, .7 * Math.sin(T * 9) * up);
    minute = W * 4 * sm(.3, 2.6, T); gearSpin = W * 3 * sm(.3, 2.6, T); lid = .42 * up; brow = -.6 * up; gape = 1 + .7 * up; grin = 1 + .12 * up;
  } else if (state === 'taunt') { // signature gesture: lift a paw and ring the tail bell
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), ring = Math.sin(T * 13) * sm(.7, 1.0, T) * (1 - sm(2.0, 2.4, T));
    R('front_leg_R', -.95 * k, 0, .12 * k); R('front_paw_R', .7 * k + .15 * ring); R('body', .05 * k); R(head, .04 * k, -.16 * k, .1 * k);
    wings(.2 * k, 0, .12 * k); R('tail_1', .9 * k, 0, 0); R('tail_2', .5 * k, 0, 0); R('tail_bell', -.5 * k, 0, .6 * ring); R('bell_clapper', 0, 0, -1.0 * ring);
    minute = W * sm(.5, 2.0, T); hour = W / 12 * sm(1.7, 1.9, T) * (1 - sm(2.0, 2.4, T)); lid = .4 * k; grin = 1 + .12 * k; cores(1 + .15 * Math.abs(ring));
  } else if (state === 'entrance') { // wakes up: lying asleep, winds up, spreads wings, chimes
    const rise = sm(.3, 1.7, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    crouch(1.5 * (1 - rise)); R(head, -.3 * (1 - rise) + .18 * roar + sh * .02, 0, 0); M(head, 0, -.4 * (1 - rise) + .3 * roar, 0);
    wings(-.8 * (1 - rise) + .7 * roar * ov, 0, -.2 * (1 - rise) + .28 * roar + .05 * sh); tail(.4 * roar, .3 * sh);
    M('body', sh * .06, 0, 0); lid = 1 - sm(1.2, 1.7, T); brow = roar; gape = 1 + .9 * roar; minute = W * 4 * sm(.2, 1.9, T); gearSpin = W * 2 * sm(.3, 2.0, T); cores(1 + .4 * roar);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    crouch(.5 * bump(0, .4, .9, T)); R('body', .08 * k, sh * .03, 0); R(head, .12 * k, sh * .06, 0); M(head, 0, .25 * k, 0);
    wings(.65 * k + .08 * sh, 0, .28 * k); tail(.4 * k, .4 * sh);
    lid = state === 'enrage' ? .38 * k : -.3 * k; brow = k; gape = 1 + .7 * k; minute = W * 4 * sm(.2, S.d - .2, T); hour = -W * 2 * sm(.2, S.d - .2, T); gearSpin = W * 2 * sm(.2, S.d - .2, T); open = .2 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), o = c.open * f, full = sm(.6, 1, o);
    open += o;
    // phase 2: pipes rise and the wings open; phase 3: the clock face turns into the glowing rage face
    both((n, s) => { M('pipe_' + n, s * .12 * o, .35 * o, 0); R('wing_arm_' + n, 0, 0, s * .16 * o); R('wing_feathers_' + n, 0, 0, s * .1 * o); Sc('wing_feathers_' + n, 1 + .1 * o, 1 + .1 * o, 1); Sc('head_knob_' + n, 1 + .18 * o, 1 + .18 * o, 1); });
    M('clock_face_rage', 0, 0, -.21 * full);
    if (S.loop && full > 0) both((n, s) => R('wing_arm_' + n, 0, 0, s * .12 * full * Math.sin(u * W * 5)));
    if (S.loop) gearSpin += u * W * (o > .8 ? 2 : 1);
  }
  R('hand_minute', 0, 0, minute); R('hand_hour', 0, 0, hour);
  R('chest_gear', 0, 0, gearSpin);
  both((n, s) => { R('wing_gear_' + n, 0, 0, s * gearSpin); R('front_gear_' + n, gearSpin, 0, 0); R('hind_gear_' + n, -gearSpin, 0, 0); R('head_knob_' + n, 0, 0, -s * gearSpin); });
  // the weak points push out so they read as "open"
  M('weak_core_1', 0, 0, -.22 * open); M('chest_gear', 0, 0, -.08 * open); M('weak_core_2', 0, .1 * open, .14 * open); M('weak_core_3', 0, 0, -.18 * open);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.52 * Math.max(0, lid) - .08 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 3.0, 1);
    M('brow_' + n, 0, -.1 * brow, 0); R('brow_' + n, 0, 0, s * .26 * brow);
    M('eye_pupil_' + n, look[0], look[1], 0);
  });
  Sc('mouth', grin, gape, 1);
  // a torso that pitches forwards lifts the front legs by the same amount
  if (state !== 'death' && P.body && P.body.r[0] < 0) both(n => M('front_leg_' + n, 0, -P.body.r[0] * 4.6, 0));
  // hind hips cancel the lean of the torso so the back paws never slide into the floor
  if (state !== 'death' && P.body) both(n => { R('hind_leg_' + n, -P.body.r[0], 0, -P.body.r[2]); if (state !== 'attack2') R('front_leg_' + n, -P.body.r[0], 0, -P.body.r[2]); });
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
const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eye_lid', 'brow', 'head_knob', 'pipe', 'wing_arm', 'wing_gear', 'wing_feathers', 'wing_tips', 'front_leg', 'front_gear', 'front_paw', 'hind_leg', 'hind_gear', 'hind_paw'];
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'clock_face', 'clock_face_rage', 'clock_numbers', 'hand_hour', 'hand_minute', 'mouth', 'mouth_inner', 'teeth', 'headdress', 'headdress_stripes', 'chest_gear', 'tail_1', 'tail_2', 'tail_bell'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /rivets|bands|numbers|hand_|gear|hub|clapper|teeth|mouth|lid|brow|ring/;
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
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -.5, 'left eye at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  T('Triangles per part', biggest[1] <= spec.partCap, 'largest is ' + biggest[0] + ' with ' + biggest[1] + ', cap ' + spec.partCap);
  const big = model.parts.filter(p => DECOR.test(p.name) && p.triCount > Math.max(...['body', 'headdress', 'headdress_stripes', 'wing_feathers_L'].map(n => model.map[n].triCount)));
  T('Decor cheaper than the silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'largest silhouette part has ' + Math.max(...['body', 'headdress', 'headdress_stripes', 'wing_feathers_L'].map(n => model.map[n].triCount)));
  T('Indexed triangles', indexed, 'all parts use index buffers');
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White base colour and COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'vertex colours carry the paint');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(', ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; const cx = model.map.body.pivot[0]; for (const n of PAIRED) { const p = model.map[n + '_L'], q = model.map[n + '_R']; if (!p || !q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0] - 2 * cx), Math.abs(p.bounds.max[0] + q.bounds.min[0] - 2 * cx), Math.abs(p.bounds.min[1] - q.bounds.min[1]) * (/paw/.test(n) ? 1 : 0)); }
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
