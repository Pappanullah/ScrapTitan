/* StormAdmiral engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_StormAdmiral', name: 'StormAdmiral', type: 'BOSS', seed: 23,
  // Height is the brief's 14. Width and depth follow the reference (brief guide value was 12 x 14 x 12).
  size: [10.74, 14, 7.46], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', lens: '3CC8FF' },
  palette: { teal: '2F6E7C', navy: '23385C', gold: 'EAB440', copper: 'BC6C40', white: 'EEF3F9', yellow: 'FFD838', dark: '33415A', glass: '9FD8EE', pupil: '18202E' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 55, clonk: 205, whine: 190 }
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

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X], alongX = [0, X, 0];
  const jit = () => (rand() - .5) * .05;
  const ball = (x, y, z, r, n) => shell(ballRings(y, r, r, r, [-62, 0, 62]), n || 8, 2, () => true, true).map(t => t.map(v => [v[0] + x, v[1], v[2] + z]));
  // surface depth of the barrel torso at (x, y): used to glue decals and rivets onto it
  const TR = [[6.4, 1.65, 1.3], [7.3, 2.18, 1.66], [8.5, 2.34, 1.74], [9.7, 2.24, 1.6], [10.45, 1.75, 1.24], [10.75, 1.0, .86]];
  const zs = (x, y, g) => { let i = 0; while (i < TR.length - 2 && TR[i + 1][0] < y) i++; const a = TR[i], b = TR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))), rx = a[1] + (b[1] - a[1]) * k, rz = a[2] + (b[2] - a[2]) * k;
    return g * rz * Math.pow(Math.max(0, 1 - Math.pow(Math.abs(x) / rx, 2.6)), 1 / 2.6); };

  /* ---- torso: teal riveted barrel ---- */
  P('body', null, C.teal, [0, 6.4, 0]).add(shell(TR, 14, 2.6, () => true, true));
  const bt = P('body_bands', 'body', C.gold, [0, 9, 0]);
  bt.add(torus(0, 9.82, 0, 2.25, 1.6, .12, 12, 3));
  const rv = P('body_rivets', 'body', C.gold, [0, 8.6, 0]);
  for (const s of [-1, 1]) for (const g of [-1, 1]) for (const [x, y] of [[.6, 10.1], [1.7, 8.0]])
    rv.add(rivet([s * x, y + jit(), zs(x, y, g)], [0, 0, g], .13));
  P('body_waist', 'body', C.dark, [0, 6.4, 0]).add(cyl(1.15, 1.3, .5, 8), [0, 6.1, 0]).add(cyl(.95, 1.1, .5, 6), [0, 5.65, 0]);
  P('pelvis', 'body', C.teal, [0, 5.6, 0]).add(loft([[4.55, .7, .65], [4.95, 1.35, .95], [5.55, 1.2, .9]], 10, 3));
  P('neck', 'body', C.dark, [0, 10.6, 0]).add(cyl(.85, .8, .6, 8), [0, 10.82, 0]);
  P('collar', 'body', C.gold, [0, 10.8, 0]).add(loft([[10.62, 1.28, 1.14], [10.9, 1.4, 1.27], [11.2, 1.23, 1.12]], 10, 2.3)).add(rivet([0, 10.9, -1.27], [0, 0, -1], .15)).add(rivet([-.75, 10.9, -1.08], [-.55, 0, -.83], .13)).add(rivet([.75, 10.9, -1.08], [.55, 0, -.83], .13));

  /* ---- ship hull around the hips: the side view's big shape, narrow from the front ---- */
  const ST = [[-3.95, .14, 7.3, 6.8], [-2.95, 1.05, 7.0, 6.15], [-1.5, 2.05, 6.86, 5.75], [0, 2.4, 6.9, 5.7], [1.55, 2.34, 7.12, 5.85], [3.45, 1.55, 7.75, 6.6]];
  P('hull_upper', 'body', C.teal, [0, 6.6, 0]).add(hull(ST, k => k === 0 || k === 5 || k === 6, true));
  P('hull_keel', 'body', C.copper, [0, 6.2, 0]).add(hull(ST, k => k >= 1 && k <= 4, false));
  const rail = P('hull_rail', 'body', C.gold, [0, 7.1, 0]);
  for (const s of [-1, 1]) { rail.add(tube(ST.map(([z, w, t]) => [s * w, t, z]), .16, 3));
    for (const [z, w, t] of [[1.55, 2.34, 7.12], [3.45, 1.55, 7.75]]) rail.add(box(.2, .7, .2), [s * w, t + .34, z]);
    rail.add(tube([[s * 2.34, 7.8, 1.55], [s * 1.86, 8.1, 2.5], [s * 1.55, 8.4, 3.45]], .12, 3)); }
  rail.add(tube([[-1.55, 8.4, 3.45], [0, 8.46, 3.55], [1.55, 8.4, 3.45]], .12, 3));
  rail.add(box(.3, .5, .3), [0, 7.3, -3.92]);
  const port = P('hull_portholes', 'body', C.gold, [0, 6.5, 0]), glass = P('hull_glass', 'hull_portholes', C.glass, [0, 6.5, 0]);
  for (const s of [-1, 1]) for (const [x, z, yaw] of [[1.95, -1.7, .45], [2.37, .4, 0]]) {
    port.add(washer(.22, .38, .24, 6), [s * x, 6.55, z], [0, -s * (X - yaw), 0]);
    glass.add(cyl(.25, .25, .2, 6), [s * x, 6.55, z], [0, 0, s * X]); }

  /* weak point 3: round lamp under the bow */
  P('bow_ring', 'body', C.gold, [0, 6.6, -2.9]).add(washer(.34, .56, .4, 7), [0, 6.55, -2.98]);
  P('weak_core_3', 'bow_ring', G_.core, [0, 6.55, -3.0], true).add(cyl(.38, .24, .36, 8), [0, 6.55, -3.14], front);

  /* ---- ship wheel on the chest: the one defining feature, drawn oversized ---- */
  const wy = 8.55, wz = -1.98, wh = P('wheel', 'body', C.gold, [0, wy, wz]);
  wh.add(washer(.98, 1.3, .32, 11), [0, wy, wz]).add(washer(.36, .6, .42, 8), [0, wy, wz - .03]);
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2 + Math.PI / 8 * 0, c = Math.cos(a), s = Math.sin(a), at = r => [c * r, wy + s * r, wz];
    wh.add(cylAB(at(.5), at(1.72), .14, .14, 4)).add(cylAB(at(1.46), at(1.86), .22, .17, 4)); }
  P('weak_core_1', 'wheel', G_.core, [0, wy, wz], true).add(cyl(.42, .28, .4, 10), [0, wy, wz - .28], front);

  /* chest decals: gear on the right hand side of the boss, anchor on the left */
  P('chest_gear', 'body', C.gold, [1.2, 9.45, zs(1.2, 9.45, -1)]).add(gear(.46, .32, .24, 6), [1.2, 9.45, zs(1.2, 9.45, -1) - .06]);
  const ax = -1.18, ay = 9.4, az = zs(ax, ay, -1) - .08;
  P('anchor_decal', 'body', C.dark, [ax, ay, az]).add(box(.17, .86, .24), [ax, ay, az]).add(box(.52, .16, .24), [ax, ay + .24, az - .02]).add(washer(.08, .22, .24, 5), [ax, ay + .56, az])
    .add(box(.46, .17, .24), [ax - .18, ay - .34, az], [0, 0, -.6]).add(box(.46, .17, .24), [ax + .18, ay - .34, az], [0, 0, .6]);

  /* weak point 2: glowing gear on the back */
  const bz = 1.72;
  P('back_gear', 'body', C.gold, [0, 8.9, bz]).add(gear(.98, .76, .34, 6), [0, 8.9, bz + .06]);
  P('weak_core_2', 'back_gear', G_.core, [0, 8.9, bz], true).add(cyl(.55, .36, .4, 10), [0, 8.9, bz + .34], back);
  const bp = P('back_pipes', 'body', C.copper, [0, 9.6, 1.4]);
  for (const s of [-1, 1]) bp.add(tube([[s * .7, 8.9, 1.5], [s * 1.3, 9.5, 1.75], [s * 1.62, 10.6, 1.5], [s * 1.66, 11.45, 1.15], [s * 1.9, 11.95, .95]], .24, 4))
    .add(cylAB([s * 1.84, 11.85, 1.0], [s * 2.02, 12.2, .86], .34, .36, 6));

  /* ---- head ---- */
  const hy = 11.95;
  P('head_or_core', 'body', C.teal, [0, 11.0, 0]).add(shell([[11.0, .9, .85], [11.45, 1.2, 1.06], [12.25, 1.22, 1.08], [12.85, 1.02, .92], [13.1, .6, .55]], 12, 2.5, () => true, true));
  P('mouth', 'head_or_core', C.dark, [0, 11.42, -1.05]).add(tube([[-.48, 11.52, -1.0], [-.24, 11.37, -1.08], [0, 11.32, -1.1], [.24, 11.37, -1.08], [.48, 11.52, -1.0]], .09, 4));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .5, ez = -1.08;
    P('eye_ring_' + n, 'head_or_core', C.gold, [ex, hy, ez]).add(washer(.37, .5, .24, 8), [ex, hy, ez - .02]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, hy, ez], true).add(cyl(.4, .33, .24, 10), [ex, hy, ez - .06], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, hy, ez - .2]).add(cyl(.2, .16, .18, 8), [ex - s * .04, hy - .01, ez - .2], front).add(box(.15, .15, .15), [ex - s * .04 + .07, hy + .07, ez - .27]);
    // lid rests hidden above the eye and drops to blink or squint
    P('eye_lid_' + n, 'head_or_core', C.teal, [ex, hy + .44, ez - .2]).add(box(.86, .16, .3), [ex, hy + .47, ez - .12]);
    P('brow_' + n, 'head_or_core', C.gold, [ex, hy + .62, ez]).add(beam([s * .12, hy + .56, ez - .12], [s * .55, hy + .73, ez - .12], .2, .28, .07)).add(beam([s * .5, hy + .73, ez - .12], [s * .98, hy + .58, ez + .02], .18, .26, .06));
    P('ear_bolt_' + n, 'head_or_core', C.gold, [s * 1.2, 11.85, 0]).add(cyl(.34, .34, .28, 6), [s * 1.3, 11.85, 0], side).add(cyl(.18, .18, .24, 4), [s * 1.5, 11.85, 0], side);
  }

  /* ---- tricorn hat ---- */
  P('hat', 'head_or_core', C.navy, [0, 12.75, 0])
    .add(shell([[12.55, 1.34, 1.18], [12.95, 1.3, 1.14], [13.45, 1.05, .95], [13.8, .55, .52]], 10, 2.4, () => true, true))
    .add(prism([[-2.3, 13.28], [-1.5, 12.62], [0, 12.55], [1.5, 12.62], [2.3, 13.28], [1.45, 13.22], [.75, 13.75], [0, 13.95], [-.75, 13.75], [-1.45, 13.22]], .36, -1.02))
    .add(prism([[-1.45, 13.25], [-1.0, 12.62], [0, 12.5], [1.0, 12.62], [1.45, 13.25], [.8, 13.2], [0, 13.7], [-.8, 13.2]], .36, 1.0));
  for (const s of [-1, 1]) map.hat.add(beam([s * 2.2, 13.2, -1.0], [s * 1.36, 13.18, 1.05], .34, .34, .08));
  const ht = P('hat_trim', 'hat', C.gold, [0, 13.2, -1.0]);
  ht.add(tube([[-2.3, 13.28, -1.2], [-1.45, 13.22, -1.2], [-.75, 13.75, -1.2], [0, 13.95, -1.2], [.75, 13.75, -1.2], [1.45, 13.22, -1.2], [2.3, 13.28, -1.2]], .12, 3));
  ht.add(tube([[-2.3, 13.28, -1.18], [-1.5, 12.62, -1.18], [0, 12.55, -1.18], [1.5, 12.62, -1.18], [2.3, 13.28, -1.18]], .11, 3));
  ht.add(tube([[-1.45, 13.25, 1.18], [-.8, 13.2, 1.18], [0, 13.7, 1.18], [.8, 13.2, 1.18], [1.45, 13.25, 1.18]], .1, 3));
  P('hat_badge', 'hat', C.gold, [0, 13.2, -1.26]).add(prism([[-.42, 13.58], [.42, 13.58], [.4, 13.05], [0, 12.72], [-.4, 13.05]], .2, -1.3));
  P('hat_bolt', 'hat_badge', C.yellow, [0, 13.2, -1.44]).add(prism([[-.02, 13.52], [.2, 13.52], [.04, 13.22], [-.16, 13.2]], .16, -1.45)).add(prism([[-.1, 13.28], [.17, 13.3], [-.14, 12.86]], .16, -1.46));
  P('hat_pipe', 'hat', C.copper, [-1.3, 13.2, 0]).add(tube([[-1.15, 13.1, .1], [-1.6, 13.6, .1], [-2.05, 13.72, .1], [-2.45, 13.45, .1]], .17, 4)).add(cylAB([-2.35, 13.52, .1], [-2.6, 13.3, .1], .25, .25, 6));

  /* ---- epaulettes, shoulders, upper arms ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('shoulder_' + n, 'body', C.teal, [s * 2.2, 9.7, 0]).add(ball(s * 2.45, 9.62, 0, .82, 10));
    const ep = P('epaulette_' + n, 'shoulder_' + n, C.gold, [s * 2.6, 10.4, 0]);
    ep.add(loft([[10.22, 1.0, 1.02], [10.46, 1.04, 1.06], [10.66, .7, .74]], 10, 2.4), [s * 2.72, 0, 0]);
    for (let i = 0; i < 5; i++) { const a = -1.4 + i * .7; ep.add(box(.3, .62, .26), [s * (2.72 + Math.cos(a) * 1.0), 9.98 + jit(), Math.sin(a) * 1.02], [0, -s * a, 0]); }
    P('arm_' + n, 'body', C.dark, [s * 2.55, 9.55, 0]).add(cylAB([s * 2.7, 9.4, 0], [s * 3.4, 8.0, 0], .62, .56, 8)).add(cyl(.66, .66, 1.1, 8), [s * 3.45, 7.85, 0], side);
    P('arm_band_' + n, 'arm_' + n, C.gold, [s * 3.05, 8.7, 0]).add(cylAB([s * 2.92, 8.96, 0], [s * 3.17, 8.46, 0], .8, .8, 8));
  }
  /* right arm: teal forearm with three copper fingers */
  P('forearm_R', 'arm_R', C.teal, [3.45, 7.85, 0]).add(cylAB([3.45, 7.8, 0], [3.82, 6.2, -.25], .76, .94, 10));
  const cf = P('cuff_R', 'forearm_R', C.gold, [3.7, 6.7, -.15]);
  cf.add(cylAB([3.6, 7.16, -.09], [3.66, 6.9, -.13], .96, .96, 10)).add(cylAB([3.8, 6.3, -.23], [3.86, 6.02, -.28], 1.1, 1.1, 10)).add(washer(.18, .38, .24, 6), [3.72, 6.7, -.98]);
  const fg = P('fingers_R', 'forearm_R', C.copper, [3.85, 6.0, -.3]);
  fg.add(cyl(.62, .62, .4, 6), [3.86, 5.86, -.3]);
  for (const [dx, dz] of [[-.45, -.2], [.05, -.52], [.48, -.08]]) fg.add(cylAB([3.86 + dx * .7, 5.85, -.3 + dz * .7], [3.9 + dx, 5.15, -.34 + dz], .24, .22, 5)).add(cylAB([3.9 + dx, 5.2, -.34 + dz], [3.86 + dx * .5, 4.68, -.36 + dz * .7], .21, .15, 5));
  /* left arm: the spyglass cannon */
  const s0 = [-3.45, 7.85, 0], sd = norm([-.42, -.72, -.55]), sp = k => add(s0, mul(sd, k));
  P('spyglass_L', 'arm_L', C.copper, s0).add(cylAB(sp(0), sp(1.3), .62, .68, 10)).add(cylAB(sp(1.2), sp(2.55), .86, .9, 10));
  const sb = P('spyglass_bands', 'spyglass_L', C.gold, sp(1.3));
  for (const [a, b, r] of [[.05, .36, .8], [1.08, 1.42, 1.04], [2.4, 2.78, 1.08]]) sb.add(cylAB(sp(a), sp(b), r, r, 8));
  sb.add(tube([sp(.2), add(sp(.2), [-.9, .3, .3]), add(sp(1.2), [-1.0, .1, .2])], .15, 3));
  P('spyglass_lens', 'spyglass_L', G_.lens, sp(2.7), true).add(cylAB(sp(2.68), sp(2.94), .74, .58, 10));

  /* ---- legs ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.05, 5.15, 0], knee = [s * 1.45, 4.3, 0], ank = [s * 1.55, 2.3, 0];
    P('leg_' + n, 'body', C.gold, hip).add(cylAB([s * 1.0, 5.2, 0], [s * 1.45, 4.3, 0], .66, .68, 8));
    P('knee_' + n, 'leg_' + n, C.teal, knee).add(cyl(.82, .82, 1.2, 10), [s * 1.5, 4.3, 0], back);
    P('knee_ring_' + n, 'knee_' + n, C.gold, [s * 1.5, 4.3, -.62]).add(washer(.46, .68, .24, 8), [s * 1.5, 4.3, -.66]);
    P('knee_light_' + n, 'knee_' + n, G_.core, [s * 1.5, 4.3, -.66], true).add(cyl(.48, .32, .3, 8), [s * 1.5, 4.3, -.74], front);
    P('shin_' + n, 'leg_' + n, C.gold, knee).add(beam([s * 1.48, 3.85, 0], [s * 1.55, 2.2, 0], 1.34, 1.4, .36)).add(cylAB([s * 2.26, 3.9, .2], [s * 2.28, 2.2, .15], .17, .17, 6));
    P('foot_' + n, 'shin_' + n, C.teal, ank).add(loft([[.3, 1.14, 1.55, -.32], [.95, 1.08, 1.46, -.3], [1.45, .86, 1.0, -.1], [2.35, .76, .84, 0]], 10, 3), [s * 1.6, 0, 0]);
    const ft = P('foot_trim_' + n, 'foot_' + n, C.gold, ank);
    ft.add(loft([[0, 1.18, 1.6, -.32], [.34, 1.24, 1.66, -.32]], 10, 3), [s * 1.6, 0, 0]).add(cyl(.9, .9, .3, 8), [s * 1.6, 2.32, 0]);
    ft.add(box(1.5, .24, .3), [s * 1.6, 1.3, -1.36]);
  }

  /* ---- storm clouds with lightning, floating beside the shoulders ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', cx = s * 4.5, cy = 11.55;
    P('cloud_' + n, null, C.white, [cx, cy, .3]).add(ball(cx, cy, .3, .66, 7)).add(ball(cx + s * .66, cy - .15, .3, .46, 6)).add(ball(cx - s * .62, cy - .18, .3, .44, 6));
    P('bolt_' + n, 'cloud_' + n, C.yellow, [cx, cy - .55, .3]).add(prism([[cx - .02, cy - .5], [cx + .36, cy - .5], [cx + .06, cy - 1.12], [cx - .24, cy - 1.1]], .22, .3)).add(prism([[cx - .2, cy - .96], [cx + .28, cy - .94], [cx - .24, cy - 1.72]], .22, .3));
  }

  /* parts that never move against each other and share a colour become one MeshPart */
  for (const [name, from] of [['body_trim', ['body_bands', 'body_rivets', 'chest_gear']], ['hull_rail', ['hull_rail', 'hull_portholes', 'bow_ring']]]) {
    const src = from.map(n => map[n]), p = { name, parent: 'body', hex: src[0].hex, pivot: src[0].pivot.slice(), glow: false, tris: [].concat(...src.map(q => q.tris)) };
    for (const n of from) { parts.splice(parts.indexOf(map[n]), 1); delete map[n]; }
    parts.push(p); map[name] = p;
    for (const q of parts) if (from.includes(q.parent)) q.parent = name;
  }
  const HEAD = /^(head_or_core|mouth|eye_|brow_|ear_bolt|hat)/, hk = 1.16, grow = v => [v[0] * hk, 11.0 + (v[1] - 11.0) * hk, v[2] * hk];
  for (const p of parts) if (HEAD.test(p.name)) { p.pivot = grow(p.pivot); p.tris = p.tris.map(t => t.map(grow)); }
  // parents before children, because the exporter links each node to one that already exists
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));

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
  // body sinks while thigh and shin take the difference back, so the boots stay on the ground
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .45, 0); M('shin_' + n, 0, c * .55, 0); }); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  const clouds = f => both((n, s) => f('cloud_' + n, 'bolt_' + n, s));
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = proud frown, negative = raised
  let lid = 0, brow = 0, look = [0, 0], open = 0, spin = 0, hat = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .008 * b * bo, 1 + .022 * (b * .5 + .5) * bo, 1 + .008 * b * bo);
    R(head, .025 * Math.sin(u * W - .9), .16 * Math.sin(u * W), .025 * Math.sin(u * W * 2)); hat = .05 * Math.sin(u * W * 2 - 1.3);
    both((n, s) => { R('arm_' + n, .05 * Math.sin(u * W - .6), 0, s * (.03 + .025 * b)); M('shoulder_' + n, 0, .08 * Math.sin(u * W - .4), 0); R('epaulette_' + n, 0, 0, s * .06 * Math.sin(u * W - 1.2)); });
    R('forearm_R', .09 * Math.sin(u * W - 1.6)); R('fingers_R', 0, .2 * Math.sin(u * W * 2), 0); R('spyglass_L', .07 * Math.sin(u * W - 1.4));
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.08 * Math.sin(u * W), .04 * Math.sin(u * W * 2)];
    clouds((c, z, s) => { M(c, .15 * Math.sin(u * W + s), .24 * Math.sin(u * W * 2 + s * 1.6), 0); Sc(z, 1, 1 + .16 * Math.sin(u * W * 3 + s), 1); });
    spin = .22 * Math.sin(u * W); cores(1 + .06 * Math.sin(u * W * 3));
  } else if (state === 'walk') { // heavy, slow steps with a delayed sway
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .3 * sw); M('leg_' + n, 0, .4 * lift, 0); R('shin_' + n, -.24 * lift); R('foot_' + n, .24 * lift - .14 * sw); R('arm_' + n, -.24 * sw, 0, s * .04); M('shoulder_' + n, 0, .14 * Math.abs(Math.sin(ph - .9)), 0); R('epaulette_' + n, 0, 0, s * .14 * Math.sin(ph * 2 - 1.2)); });
    R('forearm_R', -.16 * Math.sin(u * W + Math.PI - 1)); R('spyglass_L', -.14 * Math.sin(u * W - 1));
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .3, (step - .7) * .34 * bo, 0); R('body', -.04, Math.sin(u * W) * .08, -Math.sin(u * W) * .05); R(head, .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .5) * .05); hat = .09 * Math.sin(u * W * 2 - 1.4);
    clouds((c, z, s) => { M(c, .1 * Math.sin(u * W * 2), .3 * Math.sin(u * W * 2 + s * 2), .3); });
    spin = .5 * Math.sin(u * W - 1);
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .5 * an); M(ROOT, 0, h * .9 * bo, 0); R(head, .12 * h * ov); hat = .35 * bump(.3, .62, 1.2, T) * ov;
    both((n, s) => { R('arm_' + n, -.18 * h, 0, s * .26 * h); Sc('eye_' + n, 1 + .2 * h, 1 + .2 * h, 1); R('epaulette_' + n, 0, 0, -s * .25 * h); });
    clouds((c, z, s) => { M(c, s * .4 * h, .5 * h, 0); Sc(z, 1 + .3 * h, 1 + .5 * h, 1); });
    lid = -.5 * h; brow = -h; cores(1 + .3 * h);
  } else if (state === 'attack') { // broadside: raise the spyglass, aim, fire, recoil
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.3, 1.45, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.8, 2.8, T)), aim = Math.max(wind, shot);
    R('arm_L', .42 * aim + .35 * shot * ov, 0, -.2 * aim); R('spyglass_L', .28 * aim + .1 * shot); M('spyglass_L', 0, 0, .35 * shot);
    Sc('spyglass_lens', 1 + .18 * wind, 1 + .18 * wind, 1 + .18 * wind);
    R('arm_R', -.35 * wind + .2 * shot, 0, .3 * aim); R('body', .08 * wind * an + .16 * shot * ov, -.22 * aim, 0); R(head, .06 * wind, .16 * aim, 0); legs(.45 * wind + .3 * shot); hat = .3 * shot;
    clouds((c, z, s) => { M(c, s * .3 * wind, .35 * wind, 0); Sc(z, 1, 1 + .5 * shot, 1); });
    lid = .35 * wind; brow = .8 * aim; spin = 1.6 * sm(0, 1.3, T); cores(1 + .3 * wind);
  } else if (state === 'attack2') { // hurricane helm: fists up, wheel races, slam sends out a wave
    const wind = sm(0, 1.1, T) * (1 - sm(1.25, 1.42, T)), slam = sm(1.25, 1.45, T) * (1 - sm(1.95, 3.0, T));
    both((n, s) => { R('arm_' + n, 2.3 * wind + .55 * slam * ov, 0, s * (.45 * wind + .1 * slam)); R('epaulette_' + n, 0, 0, -s * .2 * wind); });
    R('forearm_R', .4 * wind - .2 * slam); R('spyglass_L', .3 * wind - .15 * slam);
    R('body', .18 * wind * an - .34 * slam * ov); R(head, .12 * wind + .18 * slam); legs(.4 * wind + 1.1 * slam); hat = .4 * slam;
    clouds((c, z, s) => { M(c, s * (.2 * wind + 1.0 * slam), .8 * wind, -.6 * slam); Sc(c, 1 + .3 * wind, 1 + .3 * wind, 1 + .3 * wind); });
    spin = W * 3 * sm(0, 2.2, T); Sc('wheel', 1 + .14 * wind, 1 + .14 * wind, 1); brow = wind; lid = .25 * slam; open = .35 * wind; cores(1 + .35 * wind);
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .12, 0, k * .45); R('body', k * .13, 0, j * .06); R(head, k * .2 * ov, 0, j * .12); hat = k * .45 + j * .2; Sc('body', 1 + j * .05, 1 - j * .06, 1 + j * .05);
    both((n, s) => { R('arm_' + n, -.2 * k, 0, s * .25 * k); R('epaulette_' + n, 0, 0, s * .35 * j); });
    clouds((c, z, s) => M(c, s * .5 * k, .25 * j, 0));
    lid = k; brow = -.6 * k; spin = j; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .09 * Math.sin(u * W), 0, .18 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); hat = .18 * Math.sin(u * W * 2);
    both((n, s) => { R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .1); });
    clouds((c, z, s) => M(c, .5 * Math.cos(u * W + s * 1.57), -.4 + .25 * Math.sin(u * W * 2), .5 * Math.sin(u * W + s * 1.57)));
    lid = .55; look = [.1 * Math.cos(u * W * 2), .08 * Math.sin(u * W * 2)]; brow = -.5; spin = .3 * Math.sin(u * W);
  } else if (state === 'stunned') { // downed: weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.25 * k); R('body', -.24 * k); R(head, -.16 * k, 0, .16 * Math.sin(T * 3) * k); hat = -.3 * k;
    both((n, s) => { R('arm_' + n, .25 * k, 0, s * .14 * k); }); R('forearm_R', -.25 * k); R('spyglass_L', -.3 * k);
    clouds((c, z, s) => { M(c, 0, -1.6 * k + .15 * Math.sin(T * 5 + s) * k, 0); Sc(z, 1, 1 - .5 * k, 1); });
    lid = .75 * k; brow = -.7 * k; cores(1 + (.35 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // shake and swell, then the admiral comes apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .15 * shake, -3.2 * f + bnc * .6, 0); Sc('body', 1 + .1 * shake, 1 + .08 * shake, 1 + .1 * shake);
    R('body', .14 * f, 0, .1 * f); M(head, 0, 1.8 * bump(1.2, 1.55, 2.2, T), -.4 * f); R(head, -.3 * f, .5 * f, .3 * f);
    M('hat', 2.2 * f, 3.4 * bump(1.2, 1.7, 2.8, T) - 1.0 * f, 0); R('hat', 0, W * f, -.6 * f);
    both((n, s) => { M('arm_' + n, s * 1.2 * f, -.9 * f + bnc, 0); R('arm_' + n, .4 * f, 0, s * .8 * f); M('shoulder_' + n, s * 1.3 * f, bump(1.2, 1.6, 2.4, T) * 2 - 3.4 * sm(1.6, 2.2, T), .6 * f); R('shoulder_' + n, f, 0, s * 1.4 * f);
      M('leg_' + n, s * .7 * f, 2.8 * f - bnc * .6, 0); R('leg_' + n, 1.3 * f, 0, s * .3 * f); });
    clouds((c, z, s) => { const fall = sm(1.0, 2.1, T); M(c, s * 1.2 * fall, -9 * fall * fall, 0); });
    lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); spin = W * 2 * sm(.3, 1.6, T); cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0); hat = .5 * bump(1.0, 1.4, 1.9, T);
    clouds((c, z, s) => M(c, s * 2.5 * (1 - sm(.9, 1.7, T)), 0, 0));
    spin = W * sm(.2, 1.6, T);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.6 * dip * an); M(ROOT, 0, h * 1.0 * bo, 0); R('body', 0, Math.sin(T * 6) * .12 * up);
    R('arm_R', 2.5 * up, 0, .4 * up); R('forearm_R', .25 * Math.sin(T * 12) * up); R('arm_L', .4 * up, 0, -.45 * up); R(head, .08 * up, 0, .14 * Math.sin(T * 6) * up);
    hat = h * .5 * ov; clouds((c, z, s) => { M(c, 0, .7 * Math.abs(Math.sin(T * 6 + s)) * up, 0); R(c, 0, W * sm(.5, 2.2, T), 0); });
    lid = .35 * up; brow = -.6 * up; spin = W * 2 * sm(.3, 2.6, T);
  } else if (state === 'taunt') { // signature gesture: salute, then tap the wheel
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), tap = Math.max(0, Math.sin(T * 11)) * sm(1.1, 1.3, T);
    R('arm_R', 2.0 * k, 0, -.25 * k); R('forearm_R', .85 * k + .1 * tap, 0, -.6 * k); R(head, -.06 * k, -.12 * k, .06 * k); R('body', .07 * k);
    R('arm_L', .1 * k, 0, -.2 * k); hat = .1 * Math.sin(T * 6) * k; spin = 1.2 * sm(1.0, 2.2, T);
    clouds((c, z, s) => M(c, 0, .35 * Math.abs(Math.sin(T * 8 + s)) * k, 0));
    lid = .4 * k; brow = .3 * k; cores(1 + .18 * tap);
  } else if (state === 'entrance') { // rises from a slump, clouds roll in, proud roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    legs(1.4 * (1 - rise)); R('body', -.24 * (1 - rise) + .12 * roar); R(head, -.3 * (1 - rise) + .16 * roar + sh * .02); hat = .25 * roar + .08 * sh;
    both((n, s) => { R('arm_' + n, .2 * roar, 0, s * .7 * roar * ov); R('epaulette_' + n, 0, 0, s * .18 * sh); });
    clouds((c, z, s) => { const in_ = sm(.6, 1.9, T); M(c, s * 4 * (1 - in_), 3 * (1 - in_) + .4 * roar, 0); Sc(z, 1, 1 + .6 * roar, 1); });
    M('body', sh * .06, 0, 0); lid = 1 - sm(1.0, 1.5, T); brow = roar; spin = W * sm(1.7, 3.4, T); cores(1 + .4 * roar);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .1 * k, sh * .035, 0); R(head, .12 * k, sh * .07, 0); hat = .2 * Math.abs(sh);
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .7 * k); M('shoulder_' + n, 0, .2 * Math.abs(sh), 0); R('epaulette_' + n, 0, 0, s * .2 * sh); });
    clouds((c, z, s) => { M(c, s * .6 * k, .5 * k * Math.sin(T * 9 + s), 0); Sc(c, 1 + .3 * k, 1 + .3 * k, 1 + .3 * k); });
    lid = state === 'enrage' ? .35 * k : -.3 * k; brow = k; spin = W * 2 * sm(.2, S.d - .2, T); open = .2 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f;
    both((n, s) => { M('epaulette_' + n, s * .16 * c.open * f, .3 * c.open * f, 0); M('cloud_' + n, 0, .4 * c.open * f, 0); Sc('cloud_' + n, 1 + .25 * c.open * f, 1 + .25 * c.open * f, 1 + .25 * c.open * f); });
    both((n) => Sc('bolt_' + n, 1 + .35 * c.open * f, 1 + .7 * c.open * f, 1));
  }
  // the wheel turns about its own axle; phases push it and the weak points out so they read as "open"
  R('wheel', 0, 0, spin + (c && S.loop ? u * W / 8 * 2 : 0));
  R('back_gear', 0, 0, -spin);
  M('wheel', 0, 0, -.2 * open); M('weak_core_1', 0, 0, -.22 * open); M('back_gear', 0, 0, .14 * open); both(n => M('knee_light_' + n, 0, 0, -.12 * open));
  R('hat', hat * .4, 0, 0); M('hat', 0, Math.abs(hat) * .5, 0);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.5 * Math.max(0, lid) - .08 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 2.6, 1);
    M('brow_' + n, 0, -.1 * brow, 0); R('brow_' + n, 0, 0, s * .28 * brow);
    M('eye_pupil_' + n, look[0], look[1], 0);
  });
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
const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eye_lid', 'brow', 'shoulder', 'epaulette', 'arm', 'leg', 'knee', 'knee_light', 'shin', 'foot', 'foot_trim', 'cloud'];
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'wheel', 'back_gear', 'hat', 'hat_bolt', 'spyglass_L', 'spyglass_lens', 'forearm_R', 'fingers_R', 'hull_upper', 'hull_keel', 'anchor_decal'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /rivets|bands|trim|gear|cuff|glass|porthole|light|ring|decal|bolt|badge|mouth|lid|brow/;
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
  const big = model.parts.filter(p => DECOR.test(p.name) && p.triCount > Math.max(...['body', 'head_or_core', 'hat', 'wheel'].map(n => model.map[n].triCount)));
  T('Decor cheaper than the silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'largest silhouette part has ' + Math.max(...['body', 'head_or_core', 'hat', 'wheel'].map(n => model.map[n].triCount)));
  T('Indexed triangles', indexed, 'all parts use index buffers');
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White base colour and COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'vertex colours carry the paint');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(', ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; const cx = model.map.body.pivot[0]; for (const n of PAIRED) { const p = model.map[n + '_L'], q = model.map[n + '_R']; if (!p || !q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0] - 2 * cx), Math.abs(p.bounds.max[0] + q.bounds.min[0] - 2 * cx), Math.abs(p.bounds.min[1] - q.bounds.min[1]) * (n === 'foot' || n === 'leg' ? 1 : 0)); }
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
