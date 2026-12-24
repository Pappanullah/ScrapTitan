/* CoreSovereign engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_CoreSovereign', name: 'CoreSovereign', type: 'BOSS', seed: 24,
  // Height is the brief's 14. Width and depth follow the reference (brief guide value was 12 x 14 x 12).
  size: [8.85, 14, 5.11], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { navy: '4A4180', navyDark: '342E62', gold: 'EDB94A', goldDeep: 'C9862C', pink: 'D9428C', magenta: '8E2D6B', brown: '9C5B3C', copper: 'B8693C', blush: 'E0699E', white: 'F6F4FF', pupil: '1D1934' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 48, clonk: 175, whine: 150 }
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

/* ---------- extra geometry for the CoreSovereign ---------- */
// cylinder between two points (the base kit only has axis aligned ones)
function cylAB(a, b, r0, r1, n) {
  const d = norm(sub(b, a)), u = norm(cross(d, Math.abs(d[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), v = cross(d, u);
  const ring = (c, r) => Array.from({ length: n }, (_, i) => { const t = i / n * Math.PI * 2; return add(c, add(mul(u, Math.cos(t) * r), mul(v, Math.sin(t) * r))); });
  const A = ring(a, r0), B = ring(b, r1), T = [];
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...quad(A[i], A[j], B[j], B[i])); }
  for (let i = 1; i < n - 1; i++) { T.push([A[0], A[i], A[i + 1]]); T.push([B[0], B[i], B[i + 1]]); }
  return orient(T, mul(add(a, b), .5));
}
// ring shaped outline drawn as one closed strip
const torus = (cx, cy, cz, rx, rz, r, n, m) => { const path = Array.from({ length: n + 1 }, (_, i) => { const a = i / n * Math.PI * 2; return [cx + Math.cos(a) * rx, cy, cz + Math.sin(a) * rz]; }); return tube(path, r, m); };
// thick braided rope: two strands twisting around one smooth path, which reads as a braid at any distance
function braid(ctrl, r, twist, n, turns, phase, sides) {
  const path = spline(ctrl, n);
  return tube(path.map((p, i) => { const d = norm(sub(path[Math.min(i + 1, n - 1)], path[Math.max(i - 1, 0)])), u = norm(cross(d, [1, 0, 0])), v = cross(d, u), a = i / (n - 1) * turns * Math.PI * 2 + phase;
    return add(p, add(mul(u, Math.cos(a) * twist), mul(v, Math.sin(a) * twist))); }), r, sides || 4);
}
// thick curved cloth: rows = [y, half width, z]; the sides bend forward so it wraps the back
function sheet(rows, cols, th) {
  const F = rows.map(([y, w, z]) => Array.from({ length: cols }, (_, i) => { const u = i / (cols - 1) * 2 - 1; return [u * w, y + (Math.abs(u) < .01 ? 0 : 0), z - .55 * u * u + .12 * Math.cos(u * Math.PI * 3)]; }));
  const B = F.map(r => r.map(v => [v[0], v[1], v[2] + th])), T = [];
  for (let r = 0; r < rows.length - 1; r++) for (let i = 0; i < cols - 1; i++) {
    T.push(...quad(F[r][i], F[r][i + 1], F[r + 1][i + 1], F[r + 1][i]));
    T.push(...quad(B[r][i], B[r + 1][i], B[r + 1][i + 1], B[r][i + 1])); }
  const edge = (a, b, c, d) => T.push(...quad(a, b, c, d));
  for (let i = 0; i < cols - 1; i++) { edge(F[0][i], B[0][i], B[0][i + 1], F[0][i + 1]); const l = rows.length - 1; edge(F[l][i], F[l][i + 1], B[l][i + 1], B[l][i]); }
  for (let r = 0; r < rows.length - 1; r++) { edge(F[r][0], F[r + 1][0], B[r + 1][0], B[r][0]); const l = cols - 1; edge(F[r][l], B[r][l], B[r + 1][l], F[r + 1][l]); }
  return T;
}

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X], alongX = [0, X, 0];
  const jit = () => (rand() - .5) * .05;
  // surface depth of the barrel chest at (x, y): used to glue decals and rivets onto it
  const TR = [[6.2, 1.3, 1.15], [7.0, 1.85, 1.55], [8.2, 2.35, 1.75], [9.1, 2.3, 1.62], [9.75, 1.75, 1.2], [10.05, .98, .78]];
  const zs = (x, y, g) => { let i = 0; while (i < TR.length - 2 && TR[i + 1][0] < y) i++; const a = TR[i], b = TR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))), rx = a[1] + (b[1] - a[1]) * k, rz = a[2] + (b[2] - a[2]) * k;
    return g * rz * Math.pow(Math.max(0, 1 - Math.pow(Math.abs(x) / rx, 2.8)), 1 / 2.8); };

  /* ---- torso ---- */
  P('body', null, C.navy, [0, 5.9, 0]).add(shell(TR, 14, 2.8, () => true, true));
  const trim = P('chest_trim', 'body', C.gold, [0, 8.6, 0]);
  trim.add(tube([[-1.75, 9.05, zs(1.75, 9.05, -1) - .02], [-1.1, 8.95, zs(1.1, 8.95, -1) - .02], [0, 9.25, zs(0, 9.25, -1) - .02], [1.1, 8.95, zs(1.1, 8.95, -1) - .02], [1.75, 9.05, zs(1.75, 9.05, -1) - .02]], .11, 3));
  for (const s of [-1, 1]) for (const [x, y] of [[1.55, 8.4], [1.35, 7.35], [.95, 6.75]]) trim.add(rivet([s * x, y + jit(), zs(x, y, -1)], [0, 0, -1], .14));
  for (const s of [-1, 1]) for (const [x, y] of [[1.2, 7.2]]) trim.add(rivet([s * x, y + jit(), zs(x, y, 1)], [0, 0, 1], .14));

  /* weak point 1: the big gear on the chest, the second defining shape after the crown */
  const gy = 7.95, gz = zs(0, gy, -1) - .02;
  P('chest_gear', 'body', C.gold, [0, gy, gz]).add(gear(1.1, .86, .3, 8), [0, gy, gz], [0, 0, .18]).add(washer(.52, .72, .28, 8), [0, gy, gz - .17]);
  P('weak_core_1', 'chest_gear', G_.core, [0, gy, gz - .2], true).add(cyl(.56, .4, .36, 9), [0, gy, gz - .24], front);

  /* ---- waist, belt, hips ---- */
  P('waist', 'body', C.brown, [0, 5.9, 0]).add(cyl(1.15, 1.25, .34, 8), [0, 6.1, 0]).add(cyl(1.0, 1.1, .3, 8), [0, 5.8, 0]);
  P('belt', 'body', C.pink, [0, 5.35, 0]).add(loft([[5.05, 1.6, 1.22], [5.35, 1.72, 1.32], [5.68, 1.5, 1.14]], 14, 2.8));
  const bt = P('belt_trim', 'belt', C.gold, [0, 5.36, -1.3]);
  for (const s of [-1, 1]) for (const x of [.4, 1.05]) bt.add(rivet([s * x, 5.36, -1.32 + (x > 1 ? .08 : 0)], [0, 0, -1], .15));
  P('pelvis', 'body', C.navyDark, [0, 4.8, 0]).add(loft([[4.15, .55, .7], [4.55, 1.2, .98], [5.1, 1.35, 1.05]], 10, 3));
  P('neck', 'body', C.brown, [0, 9.9, 0]).add(cyl(.82, .78, .5, 8), [0, 10.1, 0]);
  P('collar', 'body', C.gold, [0, 9.95, 0]).add(torus(0, 9.93, 0, 1.12, .92, .16, 10, 3));

  /* ---- head ---- */
  P('head_or_core', 'body', C.navy, [0, 10.15, 0]).add(shell([[10.15, .9, .85], [10.55, 1.18, 1.06], [11.45, 1.24, 1.12], [12.05, 1.14, 1.04], [12.35, .85, .8]], 14, 2.7, () => true, true));
  // gold jaw guard frames the face from ear to ear
  P('jaw_guard', 'head_or_core', C.gold, [0, 10.4, 0])
    .add(tube([[-1.25, 11.45, -.35], [-1.2, 10.75, -.75], [-.82, 10.34, -1.06], [0, 10.24, -1.16], [.82, 10.34, -1.06], [1.2, 10.75, -.75], [1.25, 11.45, -.35]], .21, 4))
    .add(bev(1.2, .5, .34, .14), [0, 10.27, -1.12]);
  P('mouth', 'head_or_core', C.pupil, [0, 10.72, -1.12]).add(tube([[-.36, 10.82, -1.1], [-.18, 10.7, -1.15], [0, 10.66, -1.16], [.18, 10.7, -1.15], [.36, 10.82, -1.1]], .08, 4));
  const ch = P('cheeks', 'head_or_core', C.blush, [0, 10.95, -1.05]);
  for (const s of [-1, 1]) ch.add(cyl(.2, .16, .16, 6), [s * .86, 10.9, -1.04], [-X, s * -.22, 0]);
  const ey = 11.33;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .5, ez = -1.12;
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, ez], true).add(cyl(.37, .31, .22, 10), [ex, ey, ez - .03], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .16]).add(cyl(.22, .18, .16, 8), [ex - s * .05, ey - .01, ez - .16], front);
    P('eye_glint_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .25]).add(box(.16, .16, .16), [ex - s * .05 + .08, ey + .08, ez - .2]);
    P('eye_lid_' + n, 'head_or_core', C.navy, [ex, ey + .42, ez - .16]).add(box(.8, .16, .3), [ex, ey + .45, ez - .07]);
    P('brow_' + n, 'head_or_core', C.navyDark, [ex, ey + .58, ez]).add(cylAB([s * .2, ey + .52, ez - .06], [s * .52, ey + .64, ez - .06], .11, .11, 4)).add(cylAB([s * .48, ey + .64, ez - .06], [s * .86, ey + .53, ez + .04], .11, .09, 4));
    P('ear_gear_' + n, 'head_or_core', C.gold, [s * 1.24, 11.25, 0]).add(washer(.24, .52, .26, 8), [s * 1.33, 11.25, 0], alongX).add(cyl(.28, .28, .3, 6), [s * 1.52, 11.25, 0], side);
    // exhaust horns: up and out, this is what puffs steam
    P('pipe_' + n, 'head_or_core', C.copper, [s * 1.3, 11.4, .15]).add(tube([[s * 1.2, 11.35, .2], [s * 1.75, 11.35, .2], [s * 2.02, 11.6, .2], [s * 2.05, 12.15, .2]], .2, 6));
    P('pipe_rim_' + n, 'pipe_' + n, C.gold, [s * 2.05, 12.1, .2]).add(cyl(.28, .3, .26, 8), [s * 2.05, 12.2, .2]);
  }

  /* ---- crown: the defining feature, deliberately oversized ---- */
  const cy = 12.42;
  const cr = P('crown', 'head_or_core', C.gold, [0, 12.2, 0]);
  cr.add(cyl(1.08, 1.2, .62, 12), [0, cy, 0]);
  for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2 + Math.PI / 2, c = Math.cos(a), s = Math.sin(a), hi = i % 3 === 0 ? 14.02 : 13.72;
    cr.add(cylAB([c * 1.02, cy + .2, s * 1.02], [c * 1.22, hi - .24, s * 1.22], .42, .1, 4));
    cr.add(box(.3, .3, .3), [c * 1.24, hi - .16, s * 1.24], [0, -a + Math.PI / 4, 0]); }
  cr.add(torus(0, cy - .3, 0, 1.2, 1.2, .11, 10, 3));
  const cg = P('crown_gears', 'crown', C.goldDeep, [0, cy, -1.15]);
  cg.add(gear(.38, .28, .18, 6), [0, cy + .04, -1.19]);
  for (const s of [-1, 1]) cg.add(washer(.08, .24, .18, 6), [s * .72, cy + .03, -.93], [0, -s * .66, 0]);
  P('weak_core_3', 'crown', G_.core, [0, cy + .04, -1.25], true).add(cyl(.18, .12, .2, 8), [0, cy + .04, -1.35], front);

  /* ---- shoulders, arms, hands ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', px = s * 2.5;
    P('pauldron_' + n, 'body', C.navy, [s * 1.9, 9.1, 0]).add(shell(ballRings(8.95, 1.4, 1.28, 1.36, [-12, 22, 52, 78]), 12, 2.3, () => true, true), [px, 0, 0]);
    P('pauldron_rim_' + n, 'pauldron_' + n, C.gold, [px, 8.8, 0]).add(torus(px, 8.72, 0, 1.39, 1.35, .17, 12, 3));
    P('pauldron_gear_' + n, 'pauldron_' + n, C.goldDeep, [s * 2.55, 9.2, -1.25]).add(washer(.16, .42, .24, 8), [s * 2.55, 9.18, -1.28]);
    P('shoulder_light_' + n, 'pauldron_' + n, G_.core, [s * 3.7, 9.15, 0], true).add(cyl(.36, .22, .3, 8), [s * 3.8, 9.15, 0], [0, 0, -s * X]);
    P('arm_' + n, 'body', C.brown, [s * 2.3, 8.7, 0]).add(cylAB([s * 2.35, 8.75, 0], [s * 2.78, 7.0, 0], .52, .48, 8)).add(cyl(.56, .56, .8, 8), [s * 2.8, 6.9, 0], side);
    P('elbow_light_' + n, 'arm_' + n, G_.core, [s * 3.28, 6.9, 0], true).add(cyl(.34, .22, .26, 8), [s * 3.3, 6.9, 0], [0, 0, -s * X]);
    P('forearm_' + n, 'arm_' + n, C.navy, [s * 2.8, 6.9, 0]).add(cylAB([s * 2.82, 6.8, 0], [s * 3.04, 5.35, -.12], .72, .95, 9));
    P('cuff_' + n, 'forearm_' + n, C.gold, [s * 2.95, 5.9, -.08]).add(cylAB([s * 2.86, 6.52, -.02], [s * 2.9, 6.24, -.05], .9, .9, 8)).add(cylAB([s * 3.0, 5.62, -.1], [s * 3.06, 5.24, -.14], 1.08, 1.08, 8)).add(cyl(.26, .26, .2, 6), [s * 2.95, 5.9, -.95], front);
    const hd = P('hand_' + n, 'forearm_' + n, C.gold, [s * 3.06, 5.2, -.14]);
    hd.add(bev(1.2, .74, 1.06, .22), [s * 3.1, 4.86, -.16]);
    for (const dx of [-.33, 0, .33]) hd.add(cylAB([s * 3.1 + dx, 4.65, -.34], [s * 3.12 + dx, 3.98, -.5], .19, .15, 5));
    hd.add(cylAB([s * 2.66, 5.02, -.34], [s * 2.42, 4.4, -.62], .2, .15, 5));
  }

  /* ---- braided ropes from the collar over the shoulders and down the back ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const A = [[s * .62, 8.95, -1.5], [s * 1.2, 9.75, -1.05], [s * 1.45, 10.2, .1], [s * 1.25, 9.35, 1.55], [s * 1.05, 6.6, 2.1], [s * 1.2, 3.1, 2.45]];
    const B = [[s * 1.55, 9.9, .75], [s * 1.9, 8.6, 1.6], [s * 2.25, 6.0, 2.0], [s * 2.55, 2.7, 2.2]];
    const rp = P('rope_' + n, 'body', C.pink, [s * 1.4, 9.9, .2]);
    for (const ph of [0, Math.PI]) rp.add(braid(A, .21, .15, 10, 3, ph)).add(braid(B, .2, .14, 6, 2, ph, 3));
    P('rope_tips_' + n, 'rope_' + n, C.gold, [s * 1.8, 3.0, 2.35]).add(cylAB([s * 1.2, 3.2, 2.45], [s * 1.23, 2.45, 2.52], .42, .45, 8)).add(cylAB([s * 2.55, 2.8, 2.2], [s * 2.62, 2.05, 2.25], .4, .43, 8));
  }
  const cape = P('cape', 'body', C.magenta, [0, 9.5, 1.1]);
  const PAN = [[9.55, .9, 1.7, 1.3], [7.6, 1.0, 2.5, 1.9], [5.0, .8, 2.65, 1.98], [2.3, .7, 3.0, 2.1]];
  for (const s of [-1, 1]) { const V = PAN.map(([y, a, b, z]) => [[s * a, y, z], [s * (a + b) / 2, y, z - .06], [s * b, y, z - .5]]), Bk = V.map(row => row.map(v => [v[0], v[1], v[2] + .2]));
    const q = (a, b, c, d) => cape.add(s > 0 ? quad(a, b, c, d) : quad(a, d, c, b));
    for (let i = 0; i < 3; i++) for (let k = 0; k < 2; k++) { q(V[i][k], V[i][k + 1], V[i + 1][k + 1], V[i + 1][k]); q(Bk[i][k], Bk[i + 1][k], Bk[i + 1][k + 1], Bk[i][k + 1]); }
    for (let k = 0; k < 2; k++) { q(V[0][k], Bk[0][k], Bk[0][k + 1], V[0][k + 1]); q(V[3][k], V[3][k + 1], Bk[3][k + 1], Bk[3][k]); }
    for (let i = 0; i < 3; i++) { q(V[i][0], V[i + 1][0], Bk[i + 1][0], Bk[i][0]); q(V[i][2], Bk[i][2], Bk[i + 1][2], V[i + 1][2]); } }

  /* weak point 2: glowing gear on the back */
  P('back_gear', 'body', C.gold, [0, 8.1, 1.75]).add(gear(.98, .76, .32, 7), [0, 8.1, 1.82]).add(washer(.46, .64, .24, 6), [0, 8.1, 2.02]);
  P('weak_core_2', 'back_gear', G_.core, [0, 8.1, 2.0], true).add(cyl(.5, .34, .34, 8), [0, 8.1, 2.12], back);

  /* ---- legs ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * .85, 4.5, 0], knee = [s * 1.05, 2.8, 0];
    P('leg_' + n, 'body', C.navy, hip).add(cylAB([s * .82, 4.6, 0], [s * 1.05, 2.9, 0], .62, .66, 10));
    P('knee_' + n, 'leg_' + n, C.gold, [s * 1.1, 2.72, -.72]).add(washer(.4, .64, .34, 8), [s * 1.1, 2.72, -.88]);
    P('knee_light_' + n, 'knee_' + n, G_.core, [s * 1.1, 2.72, -.92], true).add(cyl(.42, .28, .3, 10), [s * 1.1, 2.72, -.96], front);
    P('shin_' + n, 'leg_' + n, C.navy, knee).add(beam([s * 1.08, 2.95, .02], [s * 1.18, .9, 0], 1.55, 1.6, .42, 1.0));
    P('foot_' + n, 'shin_' + n, C.navyDark, [s * 1.15, .95, 0]).add(loft([[.3, 1.02, 1.42, -.3], [.78, .99, 1.34, -.26], [1.2, .78, .95, -.07]], 10, 3), [s * 1.24, 0, 0]);
    P('foot_trim_' + n, 'foot_' + n, C.pink, [s * 1.15, .3, 0]).add(loft([[0, 1.06, 1.47, -.3], [.34, 1.1, 1.5, -.3]], 12, 3), [s * 1.24, 0, 0]);
  }

  /* ---- four little planets floating around the head ---- */
  const ORB = [[-3.75, 10.9, -.2], [3.75, 10.9, -.2], [-3.2, 12.8, .3], [3.2, 12.8, .3]];
  ORB.forEach(([x, y, z], i) => { const k = i < 2 ? 1 : .86, tilt = [.38, 0, (x < 0 ? 1 : -1) * .45];
    P('orb_' + (i + 1), null, G_.core, [x, y, z], true).add(shell(ballRings(0, .44 * k, .44 * k, .44 * k, [-60, -20, 20, 60]), 8, 2, () => true, true), [x, y, z]);
    P('orb_ring_' + (i + 1), 'orb_' + (i + 1), C.gold, [x, y, z]).add(torus(0, 0, 0, .72 * k, .72 * k, .085, 8, 3), [x, y, z], tilt);
  });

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
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 3.0, loop: 1, w: 0, a: 3.0, r: 0 },
  alert: { d: 1.4, w: .3, a: .4, r: .7 }, attack: { d: 3.0, w: 1.4, a: .3, r: 1.3 }, attack2: { d: 3.2, w: 1.5, a: .5, r: 1.2 },
  hit: { d: .7, w: .08, a: .2, r: .42 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 }, stunned: { d: 3.2, w: .6, a: 1.9, r: .7 },
  death: { d: 3.6, w: 1.2, a: 1.4, r: 1.0 }, respawn: { d: 2.0, w: .2, a: 1.1, r: .7 }, victory: { d: 3.0, w: .5, a: 1.9, r: .6 },
  taunt: { d: 2.4, w: .5, a: 1.4, r: .5 }, entrance: { d: 4.0, w: 1.4, a: 1.6, r: 1.0 }, phase2: { d: 2.2, w: .6, a: .8, r: .8 },
  phase3: { d: 2.6, w: .7, a: 1.0, r: .9 }, enrage: { d: 2.4, w: .6, a: 1.2, r: .6 }
};
// Lasting condition per phase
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
  const lights = k => both(n => { Sc('knee_light_' + n, k, k, k); Sc('elbow_light_' + n, k, k, k); Sc('shoulder_light_' + n, k, k, k); });
  const orbs = f => { for (let i = 1; i <= 4; i++) f('orb_' + i, i % 2 ? -1 : 1, i > 2 ? 1 : 0, i); };
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = proud frown, negative = raised
  let lid = 0, brow = 0, look = [0, 0], open = 0, spin = 0, crown = 0, cape = 0, mouth = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .008 * b * bo, 1 + .024 * (b * .5 + .5) * bo, 1 + .008 * b * bo);
    R(head, .02 * Math.sin(u * W - .9), .14 * Math.sin(u * W), .02 * Math.sin(u * W * 2)); crown = .04 * Math.sin(u * W * 2 - 1.3); cape = .025 * Math.sin(u * W - 1.4);
    both((n, s) => { R('arm_' + n, .04 * Math.sin(u * W - .6), 0, s * (.03 + .025 * b)); M('pauldron_' + n, 0, .07 * Math.sin(u * W - .4), 0); R('forearm_' + n, .07 * Math.sin(u * W - 1.3)); R('hand_' + n, .06 * Math.sin(u * W - 2)); R('rope_' + n, .02 * Math.sin(u * W - 1.7), 0, 0); });
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.07 * Math.sin(u * W), .035 * Math.sin(u * W * 2)];
    orbs((n, s, hi, i) => { M(n, .12 * Math.sin(u * W + i), .28 * Math.sin(u * W * (hi ? 2 : 1) + i * 1.9), .1 * Math.cos(u * W + i)); R(n, 0, W * u * s, 0); });
    spin = .16 * Math.sin(u * W); cores(1 + .06 * Math.sin(u * W * 3)); lights(1 + .06 * Math.sin(u * W * 3 - 1));
  } else if (state === 'walk') { // slow, heavy, proud steps; ropes and cape arrive late
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .32 * sw); M('leg_' + n, 0, .34 * lift, 0); R('shin_' + n, -.26 * lift); R('foot_' + n, .26 * lift - .12 * sw); R('arm_' + n, -.26 * sw, 0, s * .05); R('forearm_' + n, -.14 * Math.sin(ph - .8)); M('pauldron_' + n, 0, .13 * Math.abs(Math.sin(ph - .9)), 0); R('rope_' + n, .09 * Math.sin(u * W * 2 - 1.8), 0, s * .04 * Math.sin(u * W - 1.6)); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .26, (step - .7) * .34 * bo, 0); R('body', -.03, Math.sin(u * W) * .08, -Math.sin(u * W) * .05); R(head, .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .5) * .05); crown = .07 * Math.sin(u * W * 2 - 1.4); cape = .1 + .08 * Math.sin(u * W * 2 - 2);
    orbs((n, s, hi, i) => { M(n, .08 * Math.sin(u * W * 2 + i), .24 * Math.sin(u * W * 2 + i * 2), .3); R(n, 0, W * u * s, 0); });
    spin = .5 * Math.sin(u * W - 1); lid = .12; brow = .2;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .5 * an); M(ROOT, 0, h * .8 * bo, 0); R(head, .12 * h * ov); crown = .5 * bump(.3, .62, 1.2, T) * ov; cape = .2 * h;
    both((n, s) => { R('arm_' + n, -.16 * h, 0, s * .26 * h); Sc('eye_' + n, 1 + .2 * h, 1 + .2 * h, 1); M('pauldron_' + n, 0, .18 * h, 0); });
    orbs((n, s) => M(n, s * .5 * h, .6 * h, 0));
    lid = -.5 * h; brow = -h; cores(1 + .3 * h); mouth = h;
  } else if (state === 'attack') { // royal hammer: both fists rise slowly, then slam the floor
    const wind = sm(0, 1.3 * Math.min(1.08, an), T) * (1 - sm(1.4, 1.58, T)), slam = sm(1.4, 1.62, T) * (1 - sm(2.0, 2.95, T));
    both((n, s) => { R('arm_' + n, 2.55 * wind + .75 * slam, 0, s * (.3 * wind + .05 * slam)); R('forearm_' + n, .4 * wind - .25 * slam * ov); R('hand_' + n, .3 * wind - .2 * slam); M('pauldron_' + n, 0, .35 * wind, 0); R('rope_' + n, -.12 * slam, 0, 0); });
    R('body', .16 * wind * an - .3 * slam * ov); R(head, .1 * wind + .16 * slam); legs(-.0 + .55 * wind * an + 1.0 * slam); Sc('body', 1 + .05 * slam, 1 - .06 * slam + .04 * wind, 1 + .05 * slam);
    crown = .5 * slam; cape = .3 * slam - .05 * wind; orbs((n, s, hi) => M(n, s * (-.5 * wind + .9 * slam), .9 * wind - .8 * slam, 0));
    lid = .3 * wind; brow = wind + .6 * slam; spin = W * .5 * sm(0, 1.4, T); cores(1 + .4 * wind); lights(1 + .5 * wind); mouth = slam;
  } else if (state === 'attack2') { // planet volley: orbs gather at the chest core, then fire
    const gather = sm(0, 1.45, T) * (1 - sm(1.55, 1.75, T)), shot = sm(1.5, 1.68, T) * (1 - sm(2.1, 3.1, T));
    both((n, s) => { R('arm_' + n, -.15 * gather + .2 * shot, 0, s * (.65 * gather + .4 * shot)); R('forearm_' + n, 1.1 * gather + .5 * shot); });
    R('body', .12 * gather * an + .18 * shot * ov); R(head, .06 * gather - .1 * shot); legs(.45 * gather + .3 * shot); crown = .3 * shot; cape = .25 * shot;
    const HOME = [[-3.75, 10.9, -.2], [3.75, 10.9, -.2], [-3.2, 12.8, .3], [3.2, 12.8, .3]];
    orbs((n, s, hi, i) => { const h = HOME[i - 1], a = T * 7 + i * W / 4, tx = Math.cos(a) * 2.3 - h[0], ty = 8.0 + Math.sin(a) * 2.3 - h[1], tz = -3.4 - h[2];
      M(n, tx * gather + s * 1.2 * shot, ty * gather + .5 * shot, tz * gather); R(n, 0, W * 2 * sm(0, 2.4, T) * s, 0); });
    Sc('chest_gear', 1 + .14 * gather, 1 + .14 * gather, 1); spin = W * 3 * sm(0, 2.3, T); brow = gather; lid = .35 * gather; cores(1 + .45 * gather); mouth = shot;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 30) * Math.exp(-T * 6);
    M('body', j * .12, 0, k * .42); R('body', k * .12, 0, j * .06); R(head, k * .18 * ov, 0, j * .12); crown = k * .55 + j * .2; Sc('body', 1 + j * .05, 1 - j * .06, 1 + j * .05); cape = -.12 * k;
    both((n, s) => { R('arm_' + n, -.2 * k, 0, s * .25 * k); M('pauldron_' + n, s * .12 * k, .1 * j, 0); });
    orbs((n, s) => M(n, s * .6 * k, .3 * j, 0));
    lid = k; brow = -.6 * k; spin = j; cores(1 + .4 * k); mouth = k;
  } else if (state === 'stun') {
    R(head, .08 * Math.sin(u * W), 0, .17 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); crown = .2 * Math.sin(u * W * 2);
    both((n, s) => R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .1));
    orbs((n, s, hi, i) => { const a = u * W + i * W / 4; M(n, 1.1 * Math.cos(a), -.3 + .25 * Math.sin(u * W * 2), 1.1 * Math.sin(a)); });
    lid = .55; look = [.09 * Math.cos(u * W * 2), .07 * Math.sin(u * W * 2)]; brow = -.5; spin = .3 * Math.sin(u * W);
  } else if (state === 'stunned') { // downed: kneels and the weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.2 * k); R('body', -.26 * k); R(head, -.18 * k, 0, .14 * Math.sin(T * 3) * k); crown = -.35 * k; cape = -.08 * k;
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .12 * k); R('forearm_' + n, -.2 * k); });
    orbs((n, s, hi, i) => M(n, 0, -(hi ? 5.5 : 3.5) * k + .15 * Math.sin(T * 5 + i) * k, 0));
    lid = .75 * k; brow = -.7 * k; cores(1 + (.4 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // shake and swell, then the king comes apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .14 * shake, -2.6 * f + bnc * .6, 0); Sc('body', 1 + .1 * shake, 1 + .08 * shake, 1 + .1 * shake);
    R('body', .12 * f, 0, .1 * f); M(head, 0, 1.8 * bump(1.2, 1.55, 2.2, T), -.4 * f); R(head, -.25 * f, .5 * f, .3 * f);
    M('crown', 2.4 * f, 3.2 * bump(1.2, 1.7, 2.8, T) - 3.0 * sm(2.0, 2.6, T), 0); R('crown', 0, W * f, -.7 * f); R('cape', .5 * f);
    both((n, s) => { M('arm_' + n, s * 1.2 * f, -.9 * f + bnc, 0); R('arm_' + n, .4 * f, 0, s * .8 * f); M('pauldron_' + n, s * 1.4 * f, bump(1.2, 1.6, 2.4, T) * 2 - 4.2 * sm(1.6, 2.2, T), .4 * f); R('pauldron_' + n, f, 0, s * 1.4 * f);
      M('leg_' + n, s * .7 * f, 2.2 * f - bnc * .6, 0); R('leg_' + n, 1.3 * f, 0, s * .3 * f); R('rope_' + n, .3 * f, 0, s * .5 * f); });
    orbs((n, s, hi) => { const fall = sm(1.0, 2.1, T); M(n, s * 1.6 * fall, -(hi ? 11.6 : 9.6) * fall * fall, 0); });
    lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); spin = W * 2 * sm(.3, 1.6, T); cores(1 + .5 * shake); mouth = shake;
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0); crown = .6 * bump(1.0, 1.4, 1.9, T);
    orbs((n, s) => M(n, s * 2.5 * (1 - sm(.9, 1.7, T)), 0, 0));
    spin = W * sm(.2, 1.6, T);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.55 * dip * an); M(ROOT, 0, h * .9 * bo, 0); R('body', 0, Math.sin(T * 6) * .12 * up);
    both((n, s) => { R('arm_' + n, 2.5 * up, 0, s * .45 * up); R('forearm_' + n, .2 * Math.sin(T * 11 + s) * up); });
    R(head, .08 * up, 0, .12 * Math.sin(T * 6) * up); crown = h * .7 * ov; cape = .22 * h;
    orbs((n, s, hi, i) => { M(n, 0, .7 * Math.abs(Math.sin(T * 6 + i)) * up, 0); R(n, 0, W * 2 * sm(.3, 2.6, T), 0); });
    lid = .35 * up; brow = -.6 * up; spin = W * 2 * sm(.3, 2.6, T); mouth = up;
  } else if (state === 'taunt') { // signature gesture: polishes the chest core, then points at the crown
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), rub = Math.sin(T * 10) * bump(.5, .8, 1.3, T), pt = sm(1.2, 1.6, T) * (1 - sm(1.9, 2.4, T));
    R('arm_R', .9 * k + 1.7 * pt, 0, -.25 * k + .5 * pt); R('forearm_R', 1.0 * k + .12 * rub, 0, -.55 * k); R('arm_L', .15 * k, 0, -.3 * k); R(head, -.05 * k, -.1 * k, .06 * pt); R('body', .08 * pt);
    crown = .35 * pt * ov; spin = 1.2 * sm(1.0, 2.2, T); orbs((n, s, hi, i) => M(n, 0, .35 * Math.abs(Math.sin(T * 8 + i)) * k, 0));
    lid = .45 * k; brow = .3 * k; cores(1 + .2 * Math.abs(rub)); mouth = pt;
  } else if (state === 'entrance') { // rises from a kneel, planets fly in, proud roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 36) * roar;
    legs(1.3 * (1 - rise)); R('body', -.26 * (1 - rise) + .12 * roar); R(head, -.3 * (1 - rise) + .16 * roar + sh * .02); crown = .35 * roar + .08 * sh; cape = .3 * roar;
    both((n, s) => { R('arm_' + n, .2 * roar, 0, s * .75 * roar * ov); M('pauldron_' + n, 0, .2 * Math.abs(sh), 0); });
    orbs((n, s, hi, i) => { const k = sm(.5 + i * .15, 1.6 + i * .15, T); M(n, s * 5 * (1 - k), 4 * (1 - k) + .5 * roar, 0); Sc(n, 1 + .4 * roar, 1 + .4 * roar, 1 + .4 * roar); });
    M('body', sh * .05, 0, 0); lid = 1 - sm(1.0, 1.5, T); brow = roar; spin = W * sm(1.7, 3.4, T); cores(1 + .45 * roar); mouth = roar;
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 34) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .1 * k, sh * .035, 0); R(head, .12 * k, sh * .06, 0); crown = .3 * Math.abs(sh); cape = .3 * k;
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .7 * k); M('pauldron_' + n, 0, .2 * Math.abs(sh), 0); });
    orbs((n, s, hi, i) => { const a = T * 6 + i * W / 4; M(n, Math.cos(a) * 1.2 * k, Math.sin(a) * .9 * k, Math.sin(a) * 1.0 * k); });
    lid = state === 'enrage' ? .35 * k : -.3 * k; brow = k; spin = W * 2 * sm(.2, S.d - .2, T); open = .2 * k; cores(1 + .4 * k); lights(1 + .4 * k); mouth = k;
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f;
    both((n, s) => { M('pauldron_' + n, s * .22 * c.open * f, .34 * c.open * f, 0); R('pauldron_' + n, 0, 0, s * .14 * c.open * f); });
    orbs((n, s, hi) => { M(n, s * .5 * c.open * f, .3 * c.open * f, 0); Sc(n, 1 + .3 * c.open * f, 1 + .3 * c.open * f, 1 + .3 * c.open * f); });
    cores(1 + .2 * c.open * f); lights(1 + .3 * c.open * f);
    M('crown', 0, .28 * c.open * f, 0);
  }
  // the chest gear turns about its own axle; phases push it and the weak points out so they read as "open"
  R('chest_gear', 0, 0, spin + (c && S.loop ? u * W / 9 * 2 : 0));
  R('back_gear', 0, 0, -spin);
  M('chest_gear', 0, 0, -.24 * open); M('back_gear', 0, 0, .18 * open); M('weak_core_3', 0, 0, -.14 * open); both(n => M('knee_light_' + n, 0, 0, -.1 * open));
  R('crown', crown * .3, 0, 0); M('crown', 0, Math.abs(crown) * .45, 0);
  R('cape', cape, 0, 0);
  Sc('mouth', 1 - .25 * mouth, 1 + 1.6 * mouth, 1);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.46 * Math.max(0, lid) - .08 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 2.4, 1);
    M('brow_' + n, 0, -.09 * brow, 0); R('brow_' + n, 0, 0, s * .28 * brow);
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
const PAIRED = ['eye', 'eye_pupil', 'eye_lid', 'brow', 'ear_gear', 'pipe', 'pipe_rim', 'pauldron', 'pauldron_rim', 'pauldron_gear', 'shoulder_light', 'arm', 'elbow_light', 'forearm', 'cuff', 'hand', 'rope', 'rope_tips', 'leg', 'knee', 'knee_light', 'shin', 'foot', 'foot_trim'];
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'chest_gear', 'back_gear', 'crown', 'crown_gears', 'jaw_guard', 'mouth', 'cheeks', 'belt', 'cape', 'orb_1', 'orb_2', 'orb_3', 'orb_4', 'eye_glint_L', 'eye_glint_R'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /trim|gear|cuff|light|ring|rim|tips|glint|mouth|cheeks|lid|brow/;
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
  const big = model.parts.filter(p => DECOR.test(p.name) && p.triCount > Math.max(...['body', 'head_or_core', 'crown', 'rope_L'].map(n => model.map[n].triCount)));
  T('Decor cheaper than the silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'largest silhouette part has ' + Math.max(...['body', 'head_or_core', 'crown', 'rope_L'].map(n => model.map[n].triCount)));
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
