/* SlagHeart engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_SlagHeart', name: 'SlagHeart', type: 'BOSS', seed: 31,
  // Height is the brief's 14. Width and depth follow the reference (brief guide value was 12 x 14 x 12).
  size: [9.83, 14, 5.45], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { fire: 'FF7A1A', pale: 'F7F0C0', core: '7FE8FF', eye: 'FFF0A0' },
  palette: { red: 'CC432F', redDark: '962C25', orange: 'EC8B2D', face: 'F3A93A', gold: 'E5B244', copper: 'B8673A', brick: 'A8562F', brickDark: '7A3A24', dark: '4A4452', soot: '3A1C18', white: 'F4F1E8', shine: 'FFD9B0', pupil: '1E141A' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 48, clonk: 165, whine: 140 }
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
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X];
  const jit = () => (rand() - .5) * .06;

  /* ---- the heart furnace: one puffy heart, the shape that reads at 32 px ----
     outline = right half of the front silhouette (x, y), mirrored for the left half */
  const HALF = [[0, 11.15], [.65, 11.72], [1.45, 11.98], [2.3, 11.82], [2.92, 11.2], [3.14, 10.3], [3.06, 9.25], [2.72, 8.1], [2.42, 6.95], [1.95, 5.85], [1.4, 5.05], [.72, 4.58], [0, 4.45]];
  const OUT = HALF.concat(HALF.slice(1, -1).reverse().map(p => [-p[0], p[1]]));
  const CY = 8.7;
  // layers front to back: [z, how much of the outline is left]
  const LAYER = [[-2.4, .5], [-2.1, .79], [-1.4, .95], [-.55, 1], [.55, 1], [1.45, .89], [2.05, .52]];
  const ring = ([z, s]) => OUT.map(p => [p[0] * s, CY + (p[1] - CY) * s, z]);
  const heart = () => { const R = LAYER.map(ring), T = [];
    for (let l = 0; l < R.length - 1; l++) for (let i = 0; i < OUT.length; i++) { const j = (i + 1) % OUT.length;
      const c = [0, CY, (R[l][i][2] + R[l + 1][i][2]) / 2]; T.push(...orient(quad(R[l][i], R[l][j], R[l + 1][j], R[l + 1][i]), c)); }
    for (const l of [0, R.length - 1]) { const c = [0, CY, LAYER[l][0]];
      for (let i = 0; i < OUT.length; i++) { const j = (i + 1) % OUT.length; T.push(...orient([[c, R[l][i], R[l][j]]], [0, CY, 0])); } }
    return T; };
  // surface depth of the heart at (x, y), used to glue decals and rivets on it. g = -1 front, +1 back
  const zs = (x, y, g) => {
    const dx = x, dy = y - CY, d = Math.hypot(dx, dy) || .001; let hit = 1;
    for (let i = 0; i < OUT.length; i++) { const a = [OUT[i][0], OUT[i][1] - CY], b = [OUT[(i + 1) % OUT.length][0], OUT[(i + 1) % OUT.length][1] - CY];
      const ex = b[0] - a[0], ey = b[1] - a[1], den = dx * ey - dy * ex; if (Math.abs(den) < 1e-9) continue;
      const t = (a[0] * ey - a[1] * ex) / den, u = (a[0] * dy - a[1] * dx) / den; if (t > 0 && u >= -1e-6 && u <= 1 + 1e-6) { hit = t; break; } }
    const s = Math.min(1, 1 / hit), L = g < 0 ? LAYER.slice(0, 4).reverse() : LAYER.slice(4);
    for (let i = 0; i < L.length - 1; i++) if (s <= L[i][1] && s >= L[i + 1][1]) { const k = (L[i][1] - s) / (L[i][1] - L[i + 1][1] || 1); return L[i][0] + (L[i + 1][0] - L[i][0]) * k; }
    return L[L.length - 1][0];
  };
  const stud = (p, x, y, g, r) => p.add(rivet([x, y, zs(x, y, g)], [0, 0, g], r || .13));

  P('body', null, C.red, [0, 4.6, 0]).add(heart());
  const seam = P('body_seams', 'body', C.redDark, [0, CY, 0]);
  for (const s of [-1, 1]) {
    seam.add(tube([[s * 1.15, 11.4], [s * 2.0, 10.1], [s * 1.9, 8.0], [s * .9, 6.1], [s * .3, 5.2]].map(q => [q[0], q[1], zs(q[0], q[1], -1) - .02]), .1, 3));
  }
  P('body_collar', 'body', C.gold, [0, 10.42, -1.6]).add(tube([[-2.25, 11.55], [-1.15, 10.78], [0, 10.42], [1.15, 10.78], [2.25, 11.55]].map(q => [q[0], q[1], zs(q[0], q[1], -1) - .06]), .17, 3));
  const rv = P('body_rivets', 'body', C.gold, [0, CY, 0]);
  for (const s of [-1, 1]) {
    for (const [x, y] of [[2.55, 9.0], [1.3, 6.0]]) stud(rv, s * x + jit(), y + jit(), -1);
    for (const [x, y] of [[1.2, 11.35], [2.5, 10.3], [2.2, 8.0], [1.3, 6.2], [.35, 5.0]]) stud(rv, s * x + jit(), y + jit(), 1);
  }
  P('pelvis', 'body', C.dark, [0, 5.0, 0]).add(loft([[3.75, .75, .7], [4.25, 1.55, 1.05], [5.0, 1.15, .95]], 12, 3));

  /* ---- furnace window: the weak point and the one thing to remember, drawn oversized ---- */
  const wy = 8.55, wz = -2.28, R0 = 1.34, R1 = 1.8;
  const wr = P('window_rim', 'body', C.gold, [0, wy, wz]);
  wr.add(washer(R0, R1, .46, 14), [0, wy, wz]);
  for (let i = 0; i < 8; i++) { const a = (i + .5) / 8 * Math.PI * 2; wr.add(rivet([Math.cos(a) * 1.6, wy + Math.sin(a) * 1.6, wz - .23], [0, 0, -1], .12)); }
  P('furnace_back', 'body', C.soot, [0, wy, -2.1]).add(cyl(R0 + .03, R0 + .03, .25, 12), [0, wy, -2.18], front);
  const flame = (pts, d, z, k) => prism(pts.map(p => [p[0] * k, wy + p[1] * k]), d, z);
  P('weak_core_1', 'body', G_.fire, [0, wy - .5, -2.36], true)
    .add(flame([[-1.22, -.42], [-1.08, .3], [-.72, .02], [-.46, .9], [-.14, .24], [.14, 1.12], [.42, .3], [.74, .72], [.88, .06], [1.2, .26], [1.22, -.42], [.62, -1.14], [-.62, -1.14]], .2, -2.38, 1));
  P('fire_heart', 'weak_core_1', G_.pale, [0, wy - .6, -2.52], true)
    .add(flame([[-.8, -.62], [-.52, -.16], [-.26, -.34], [.06, .52], [.3, -.22], [.58, -.02], [.8, -.6], [.38, -1.0], [-.4, -1.0]], .18, -2.54, 1));
  const sh = P('window_shine', 'body', C.shine, [-.0, wy + .6, -2.6]);
  sh.add(tube([[.98, wy + .2, -2.56], [.82, wy + .66, -2.56], [.45, wy + .98, -2.56]], .09, 4)).add(cyl(.11, .11, .16, 6), [1.03, wy - .14, -2.56], front);

  /* chest fittings: pressure gauge on one side, glowing cog on the other */
  const gx = 1.82, gy = 10.55, gz = zs(gx, gy, -1) - .12;
  P('gauge_rim', 'body', C.gold, [gx, gy, gz]).add(washer(.3, .5, .34, 8), [gx, gy, gz]).add(cylAB([gx - .1, gy - .45, gz], [gx - .25, gy - 1.05, gz + .12], .12, .12, 5));
  P('gauge_face', 'gauge_rim', C.white, [gx, gy, gz]).add(cyl(.34, .34, .2, 8), [gx, gy, gz - .04], front);
  P('gauge_needle', 'gauge_rim', C.soot, [gx, gy, gz - .18]).add(box(.34, .17, .17), [gx + .11, gy + .1, gz - .18], [0, 0, .75]);
  const cx = -2.0, cy = 10.25, cz = zs(cx, cy, -1) - .1;
  P('chest_gear', 'body', C.gold, [cx, cy, cz]).add(gear(.74, .56, .34, 7), [cx, cy, cz]).add(washer(.3, .48, .2, 8), [cx, cy, cz - .2]);
  P('weak_core_3', 'chest_gear', G_.core, [cx, cy, cz], true).add(cyl(.34, .24, .34, 8), [cx, cy, cz - .25], front);

  /* cog on the back: third weak point */
  const bz = 2.05, by = 9.25;
  P('back_gear', 'body', C.gold, [0, by, bz]).add(gear(1.14, .9, .36, 8), [0, by, bz + .04]).add(washer(.5, .74, .28, 8), [0, by, bz + .28]);
  P('weak_core_2', 'back_gear', G_.core, [0, by, bz], true).add(cyl(.55, .4, .34, 8), [0, by, bz + .34], back);

  /* copper plumbing: back pipes, side loops under the arms */
  const bp = P('back_pipes', 'body', C.copper, [0, 9.0, 1.7]);
  for (const s of [-1, 1]) {
    bp.add(tube([[s * .95, by, 2.08], [s * 1.6, 9.3, 2.0], [s * 1.95, 9.9, 1.75], [s * 2.6, 10.3, 1.0]], .18, 3));
    bp.add(tube([[s * .7, 8.4, 2.05], [s * 1.4, 7.6, 1.85], [s * 2.3, 7.4, 1.05], [s * 2.9, 7.9, .3]], .18, 3));
  }
  const sp = P('side_pipes', 'body', C.copper, [0, 7.0, -.6]);
  for (const s of [-1, 1]) {
    sp.add(tube([[s * 1.85, 6.85, -1.2], [s * 2.65, 6.7, -1.1], [s * 3.15, 7.15, -.75], [s * 3.05, 8.3, -.45], [s * 2.6, 8.9, -.4]], .19, 4));
    sp.add(tube([[s * 1.55, 6.15, -1.05], [s * 2.35, 5.8, -.85], [s * 2.8, 6.25, -.35], [s * 2.35, 7.0, -.1]], .16, 3));
  }
  const pf = P('pipe_flanges', 'body', C.gold, [0, 7.0, -.6]);
  for (const s of [-1, 1]) pf.add(cylAB([s * 1.78, 6.87, -1.2], [s * 2.02, 6.83, -1.18], .31, .31, 6)).add(cylAB([s * 3.07, 7.6, -.62], [s * 3.06, 7.9, -.56], .31, .31, 6));

  for (const t of bp.tris) for (let i = 0; i < 3; i++) t[i] = [t[i][0], t[i][1], t[i][2] + .14];

  /* chimney behind one shoulder, brick with brass cap */
  const c0 = [-2.0, 10.4, 1.1], c1 = [-2.35, 14.05, 1.25], cl = k => add(c0, mul(sub(c1, c0), k));
  P('chimney', 'body', C.brick, c0).add(cylAB(c0, c1, .66, .66, 8));
  const cb = P('chimney_bricks', 'chimney', C.brickDark, cl(.6));
  for (const k of [.42, .6, .78]) cb.add(cylAB(cl(k), cl(k + .035), .71, .71, 6));
  P('chimney_cap', 'chimney', C.gold, c1).add(cylAB(cl(.92), cl(1.02), .86, .86, 10)).add(cylAB(cl(1.015), cl(1.1), .72, .72, 10));

  /* ---- head: small, friendly, red cap over an amber face ---- */
  P('neck', 'body', C.dark, [0, 11.0, -.2]).add(cyl(.62, .62, .75, 10), [0, 11.2, -.25]);
  P('head_or_core', 'body', C.face, [0, 11.25, -.25]).add(loft([[11.32, .66, .66, -.3], [11.55, .9, .86, -.3], [12.45, .96, .9, -.3], [12.95, .94, .88, -.28]], 12, 3));
  P('helmet', 'head_or_core', C.red, [0, 12.9, -.25]).add(loft([[12.86, 1.02, .96, -.28], [13.35, .98, .92, -.26], [13.72, .72, .68, -.25], [13.92, .3, .3, -.25]], 12, 2.4));
  const ht = P('helmet_trim', 'head_or_core', C.gold, [0, 12.9, -.25]);
  ht.add(torus(0, 12.9, -.28, 1.02, .96, .11, 12, 3)).add(rivet([0, 13.45, -1.13], [0, .2, -1], .13));
  const fz = -1.21;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .4, ey = 12.37;
    P('ear_bolt_' + n, 'head_or_core', C.gold, [s * .98, 12.2, -.25]).add(cyl(.34, .34, .3, 6), [s * 1.05, 12.2, -.25], side).add(cyl(.18, .18, .22, 4), [s * 1.27, 12.2, -.25], side);
    P('eye_ring_' + n, 'head_or_core', C.redDark, [ex, ey, fz]).add(washer(.29, .35, .2, 8), [ex, ey, fz]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, fz], true).add(cyl(.32, .27, .22, 10), [ex, ey, fz - .03], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, fz - .16]).add(cyl(.21, .18, .16, 6), [ex - s * .03, ey - .02, fz - .16], front).add(box(.15, .15, .15), [ex - s * .03 + .06, ey + .06, fz - .22]);
    // lid rests hidden above the eye and drops to blink or squint
    P('eye_lid_' + n, 'head_or_core', C.face, [ex, ey + .42, fz - .2]).add(box(.66, .16, .28), [ex, ey + .42, fz - .08]);
    P('brow_' + n, 'head_or_core', C.redDark, [ex, ey + .54, fz]).add(box(.62, .16, .22), [ex + s * .01, ey + .54, fz - .08], [0, 0, s * .12]);
  }
  // open smile: dark D shape, teeth on top, glowing tongue below
  P('mouth', 'head_or_core', C.soot, [0, 11.8, fz]).add(prism([[-.66, 12.0], [.66, 12.0], [.48, 11.66], [.22, 11.45], [-.22, 11.45], [-.48, 11.66]], .2, fz + .02));
  P('teeth', 'mouth', C.white, [0, 11.88, fz - .12]).add(box(1.0, .16, .15), [0, 11.91, fz - .1]);
  P('inner_mouth', 'mouth', G_.fire, [0, 11.6, fz - .12], true).add(prism([[-.26, 11.51], [.26, 11.51], [.15, 11.7], [-.15, 11.7]], .15, fz - .1));

  /* ---- shoulders and arms ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', px = s * 3.22;
    P('shoulder_vent_' + n, 'body', C.dark, [px, 10.6, 0]).add(cyl(.9, 1.0, .6, 8), [px, 10.55, 0]);
    const sho = P('shoulder_' + n, 'body', C.orange, [s * 2.6, 10.8, 0]);
    sho.add(loft([[10.62, 1.42, 1.48], [11.3, 1.5, 1.56], [12.0, 1.18, 1.24], [12.45, .62, .66]], 12, 2.3), [px, 0, 0]);
    P('shoulder_rim_' + n, 'shoulder_' + n, C.gold, [px, 10.65, 0]).add(torus(px, 10.66, 0, 1.45, 1.5, .2, 10, 3))
      .add(rivet([px + s * .75, 11.95, -.9], [s * .5, .6, -.6], .14)).add(rivet([px - s * .55, 12.0, -.9], [-s * .4, .6, -.7], .14)).add(rivet([px, 11.4, -1.52], [0, 0, -1], .13));
    const lz = -1.5, lx = px + s * .5, ly = 11.55;
    P('shoulder_gear_' + n, 'shoulder_' + n, C.gold, [lx, ly, lz]).add(gear(.66, .48, .3, 6), [lx, ly, lz + .06]);
    P('shoulder_light_' + n, 'shoulder_gear_' + n, G_.core, [lx, ly, lz], true).add(cyl(.33, .25, .26, 8), [lx, ly, lz - .14], front);

    const a0 = [s * 3.3, 10.5, 0], a1 = [s * 3.66, 8.75, 0];
    P('arm_' + n, 'body', C.orange, a0).add(cylAB(a0, a1, .82, .74, 8)).add(cyl(.74, .74, 1.1, 6), [s * 3.68, 8.6, 0], side);
    P('arm_band_' + n, 'arm_' + n, C.gold, [s * 3.45, 9.6, 0]).add(cylAB([s * 3.42, 9.9, 0], [s * 3.53, 9.4, 0], .94, .94, 8)).add(cyl(.34, .34, .3, 6), [s * 4.26, 8.6, 0], side);
    P('forearm_' + n, 'arm_' + n, C.orange, [s * 3.68, 8.6, 0]).add(cylAB([s * 3.72, 8.4, -.02], [s * 3.92, 6.3, -.16], .82, 1.06, 10));
    const cf = P('cuff_' + n, 'forearm_' + n, C.gold, [s * 3.85, 6.9, -.1]);
    cf.add(cylAB([s * 3.73, 8.25, -.04], [s * 3.76, 7.96, -.06], .98, .98, 8)).add(cylAB([s * 3.9, 6.55, -.15], [s * 3.93, 6.15, -.18], 1.22, 1.22, 10));
    cf.add(rivet([s * 3.9, 6.35, -1.29], [0, 0, -1], .13));
    P('wrist_light_' + n, 'forearm_' + n, G_.core, [s * 3.85, 7.3, -.95], true).add(cyl(.27, .22, .3, 6), [s * 3.85, 7.3, -.96], front);
    P('wrist_ring_' + n, 'forearm_' + n, C.gold, [s * 3.85, 7.3, -.9]).add(washer(.26, .42, .24, 6), [s * 3.85, 7.3, -.9]);
    const fi = P('fist_' + n, 'forearm_' + n, C.red, [s * 3.94, 6.1, -.18]);
    fi.add(bev(1.86, 1.45, 1.8, .46), [s * 3.98, 5.3, -.2]);
    for (let k = 0; k < 3; k++) fi.add(bev(.56, .72, .72, .18), [s * (3.98 - .6 + k * .6), 4.56, -.72]);
    fi.add(box(.46, .86, .66), [s * 3.02, 4.95, -.7], [0, 0, -s * .25]);
  }

  /* ---- legs: short and wide, so the heart sits low and heavy ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.15, 4.6, 0], kn = [s * 1.55, 3.2, 0], ank = [s * 1.65, 2.0, 0];
    P('leg_' + n, 'body', C.orange, hip).add(cylAB([s * 1.1, 4.7, 0], [s * 1.58, 3.45, 0], .78, .82, 8));
    P('shin_' + n, 'leg_' + n, C.orange, kn).add(loft([[1.9, .78, .8], [2.6, .72, .76], [3.55, .9, .9], [3.95, .72, .72]], 10, 3), [s * 1.6, 0, 0]);
    P('knee_' + n, 'shin_' + n, C.gold, [s * 1.6, 3.1, -.85]).add(cyl(.62, .52, .42, 8), [s * 1.6, 3.1, -.92], front).add(rivet([s * 1.6, 3.1, -1.13], [0, 0, -1], .18))
      .add(cyl(.34, .34, .3, 6), [s * 2.45, 3.1, 0], side);
    P('foot_' + n, 'shin_' + n, C.red, ank).add(loft([[.3, 1.08, 1.5, -.38], [.95, 1.04, 1.4, -.34], [1.5, .8, .95, -.12], [2.3, .74, .82, 0]], 10, 3), [s * 1.68, 0, 0]);
    const ft = P('foot_trim_' + n, 'foot_' + n, C.gold, ank);
    ft.add(loft([[0, 1.12, 1.55, -.38], [.36, 1.18, 1.61, -.38]], 10, 3), [s * 1.68, 0, 0]).add(torus(s * 1.68, 2.12, 0, .82, .9, .14, 8, 3));
    ft.add(tube([[s * 1.0, 1.0, -1.6], [s * 1.68, 1.16, -1.8], [s * 2.36, 1.0, -1.6]], .11, 3));
  }

  /* ---- lava of phases 2 and 3: hidden by the idle pose until the fight heats up ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', q = P('puddle_' + n, null, G_.fire, [s * 2.4, 0, -1.0], true);
    q.add(loft([[0, 1.25, 1.0, -1.6], [.2, 1.05, .82, -1.6]], 8, 2), [s * 2.3, 0, 0]).add(loft([[0, .46, .44, .2], [.18, .34, .32, .2]], 6, 2), [s * 3.6, 0, 0]).add(loft([[0, .34, .34, -2.6], [.17, .24, .24, -2.6]], 6, 2), [s * .75, 0, 0]);
  }
  const dr = P('lava_drips', 'body', G_.fire, [0, wy - R1, -2.3], true);
  for (const [x, len_, r] of [[-.75, .85, .17], [.05, 1.2, .21], [.8, .65, .15]]) {
    const top = wy - Math.sqrt(R1 * R1 - x * x) + .12;
    dr.add(cylAB([x, top, wz - .14], [x, top - len_, wz + .16], r * .7, r, 4)).add(cyl(r * 1.25, r * .5, r * 1.4, 5), [x, top - len_ - r * .4, wz + .16]);
  }

  const HEAD = /^(head_or_core|helmet|ear_bolt|eye_|brow_|mouth|teeth|inner_mouth)/, hk = 1.18, grow = v => [v[0] * hk, 11.2 + (v[1] - 11.2) * hk, -.25 + (v[2] + .25) * hk];
  for (const q of parts) if (HEAD.test(q.name)) { q.pivot = grow(q.pivot); q.tris = q.tris.map(t => t.map(grow)); }

  const WINDOW = /^(window_|furnace_back|weak_core_1|fire_heart|lava_drips)/;
  for (const q of parts) if (WINDOW.test(q.name)) { q.pivot[2] -= .35; q.tris = q.tris.map(t => t.map(v => [v[0], v[1], v[2] - .35])); }

  /* fit: one uniform scale so the height is exact and the proportions stay those of the reference */
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));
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
// Lasting condition per phase: open = armour lifts and vents, lava = puddles and drips appear
const CONDITION = { phase2: { open: .5, lava: 1 }, phase3: { open: 1, lava: 1 } };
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
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .5, 0); M('shin_' + n, 0, c * .5, 0); }); };
  // the fire grows upwards from its bed, the two cog cores pulse from their centres
  const fire = (k, h) => { Sc('weak_core_1', k, k * (h || 1), 1); Sc('fire_heart', k, h || 1, 1); };
  const cogs = k => { Sc('weak_core_2', k, k, k); Sc('weak_core_3', k, k, k); };
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = proud frown, negative = raised
  let lid = 0, brow = 0, look = [0, 0], open = 0, spin = 0, mouth = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b * bo, 1 + .026 * (b * .5 + .5) * bo, 1 + .018 * b * bo);
    R(head, .03 * Math.sin(u * W - .9), .18 * Math.sin(u * W), .03 * Math.sin(u * W * 2));
    both((n, s) => { R('arm_' + n, .05 * Math.sin(u * W - .6), 0, s * (.03 + .025 * b)); R('forearm_' + n, .06 * Math.sin(u * W - 1.3)); M('shoulder_' + n, 0, .1 * Math.sin(u * W - .4), 0); R('fist_' + n, .08 * Math.sin(u * W - 2)); });
    fire(1 + .045 * Math.sin(u * W * 5), 1 + .1 * Math.sin(u * W * 7)); cogs(1 + .06 * Math.sin(u * W * 3));
    Sc('chimney_cap', 1 + .05 * bump(.2, .25, .34, u), 1 + .12 * bump(.2, .25, .34, u), 1 + .05 * bump(.2, .25, .34, u));
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.07 * Math.sin(u * W), .03 * Math.sin(u * W * 2)];
    spin = W / 10 * Math.sin(u * W);
  } else if (state === 'walk') { // heavy, slow steps with a delayed sway
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .3 * sw); M('leg_' + n, 0, .45 * lift, 0); R('shin_' + n, -.2 * lift); R('foot_' + n, .2 * lift - .12 * sw);
      R('arm_' + n, -.3 * sw, 0, s * .06); R('forearm_' + n, -.18 * Math.sin(ph - 1)); R('fist_' + n, -.2 * Math.sin(ph - 1.6)); M('shoulder_' + n, 0, .16 * Math.abs(Math.sin(ph - .9)), 0); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .3, (step - .7) * .36 * bo, 0); R('body', -.04, Math.sin(u * W) * .1, -Math.sin(u * W) * .07); R(head, .03, -Math.sin(u * W - .5) * .12, Math.sin(u * W - .5) * .07);
    fire(1 + .05 * Math.sin(u * W * 4), 1 + .2 * step); R('chimney', .04 * Math.sin(u * W * 2 - 1.4), 0, .06 * Math.sin(u * W - 1.2));
    spin = W / 5 * sm(0, 1, u); lid = 0; brow = .2;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .55 * an); M(ROOT, 0, h * .9 * bo, 0); R(head, .14 * h * ov); M(head, 0, .25 * h * ov, 0);
    both((n, s) => { R('arm_' + n, -.2 * h, 0, s * .3 * h); Sc('eye_' + n, 1 + .22 * h, 1 + .22 * h, 1); M('shoulder_' + n, 0, .35 * bump(.3, .62, 1.2, T), 0); });
    fire(1 + .12 * h, 1 + .4 * h); cogs(1 + .35 * h); mouth = h; lid = -.5 * h; brow = -h;
  } else if (state === 'attack') { // furnace blast: lean back, the window swells, spit a fireball
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.25, 1.4, T)), shot = sm(1.25, 1.4, T) * (1 - sm(1.8, 2.8, T));
    legs(.5 * wind + .3 * shot); R('body', .2 * wind * an - .22 * shot * ov); M('body', 0, 0, -.5 * shot);
    Sc('body', 1 + .07 * wind - .04 * shot, 1 - .05 * wind + .05 * shot, 1 + .09 * wind - .05 * shot);
    both((n, s) => { R('arm_' + n, -.35 * wind + .3 * shot, 0, s * (.5 * wind + .15 * shot)); R('forearm_' + n, .2 * wind - .25 * shot); });
    R(head, -.12 * wind + .16 * shot);
    fire(1 + .08 * wind + .05 * shot + .03 * Math.sin(T * 40) * wind, 1 + .28 * wind + .2 * shot); cogs(1 + .4 * wind);
    const rim = 1 + .08 * wind + .12 * bump(1.25, 1.36, 1.7, T); Sc('window_rim', rim, rim, 1);
    mouth = Math.max(wind * .4, shot); brow = .8 * Math.max(wind, shot); lid = .35 * wind; spin = W * sm(0, 1.3, T);
  } else if (state === 'attack2') { // double slam: fists over the head, then both into the floor
    const wind = sm(0, 1.1, T) * (1 - sm(1.25, 1.42, T)), slam = sm(1.25, 1.45, T) * (1 - sm(1.95, 3.0, T));
    both((n, s) => { R('arm_' + n, 2.55 * wind + .75 * slam * ov, 0, s * (.3 * wind + .08 * slam)); R('forearm_' + n, .45 * wind - .1 * slam); R('fist_' + n, .3 * wind - .2 * slam); });
    M(ROOT, 0, .9 * bump(.9, 1.2, 1.42, T) * bo, 0);
    R('body', .2 * wind * an - .34 * slam * ov); R(head, .1 * wind + .16 * slam); legs(.35 * wind + 1.0 * slam);
    Sc('body', 1 - .04 * wind + .08 * slam, 1 + .07 * wind - .09 * slam, 1 - .02 * wind + .06 * slam);
    fire(1 + .1 * wind, 1 + .4 * wind); cogs(1 + .35 * wind); mouth = slam; brow = wind + slam; lid = .25 * slam; spin = W * sm(.2, 2.2, T);
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .14, 0, k * .5); R('body', k * .14, 0, j * .07); R(head, k * .22 * ov, 0, j * .14); Sc('body', 1 + j * .06, 1 - j * .07, 1 + j * .06);
    both((n, s) => { R('arm_' + n, -.22 * k, 0, s * .28 * k); M('shoulder_' + n, 0, .18 * Math.abs(j), 0); });
    fire(1 - .2 * k, 1 - .35 * k + .6 * Math.abs(j)); cogs(1 + .45 * k); R('chimney', 0, 0, j * .2);
    lid = k; brow = -.6 * k; mouth = k * .7; spin = j;
  } else if (state === 'stun') {
    R(head, .09 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W));
    both((n, s) => { R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .12); });
    fire(.85, .7 + .08 * Math.sin(u * W * 3)); lid = .55; look = [.09 * Math.cos(u * W * 2), .07 * Math.sin(u * W * 2)]; brow = -.5; mouth = .3; spin = W / 20 * Math.sin(u * W);
  } else if (state === 'stunned') { // downed: overheated, the weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.2 * k); R('body', -.2 * k); R(head, -.14 * k, 0, .16 * Math.sin(T * 3) * k);
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .2 * k); R('forearm_' + n, -.2 * k); M('shoulder_' + n, s * .25 * k, .3 * k, 0); });
    const p = (.28 + .12 * Math.sin(T * 8)) * k; fire(1 + p * .6, 1 + p); cogs(1 + p * 1.4); Sc('window_rim', 1 + .08 * k, 1 + .08 * k, 1);
    lid = .75 * k; brow = -.7 * k; mouth = .5 * k;
  } else if (state === 'death') { // overheat, pop, then the furnace comes apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .16 * shake, -2.9 * f + bnc * .6, 0); Sc('body', 1 + .12 * shake, 1 + .09 * shake, 1 + .14 * shake);
    R('body', .12 * f, 0, .1 * f); M(head, 0, 2.2 * bump(1.2, 1.55, 2.3, T), -.5 * f); R(head, -.35 * f, W * f, .3 * f);
    M('chimney', -1.6 * f, 1.6 * bump(1.2, 1.6, 2.4, T) - .6 * f, .4 * f); R('chimney', 0, 0, 1.3 * f);
    both((n, s) => { M('arm_' + n, s * 1.3 * f, -1.0 * f + bnc, 0); R('arm_' + n, .3 * f, 0, s * .9 * f); M('shoulder_' + n, s * 1.5 * f, bump(1.2, 1.6, 2.4, T) * 2.2 - 3.6 * sm(1.6, 2.2, T), .5 * f); R('shoulder_' + n, f * .6, 0, s * 1.3 * f);
      M('leg_' + n, s * .8 * f, 2.6 * f - bnc * .6, 0); R('leg_' + n, 0, 0, s * .35 * f); });
    fire(1 + .2 * shake - .75 * f, 1 + .6 * shake - .8 * f); cogs(1 + .5 * shake);
    lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); mouth = shake; spin = W * sm(.3, 1.6, T);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0);
    fire(.3 + .7 * sm(1.0, 1.6, T), .3 + .7 * sm(1.0, 1.6, T) + .5 * bump(1.2, 1.45, 1.9, T)); spin = W * sm(.2, 1.6, T);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.55 * dip * an); M(ROOT, 0, h * 1.0 * bo, 0); R('body', 0, Math.sin(T * 6) * .14 * up);
    both((n, s) => { R('arm_' + n, 2.5 * up, 0, s * .45 * up); R('forearm_' + n, .25 * Math.sin(T * 12 + s) * up); });
    R(head, .08 * up, 0, .14 * Math.sin(T * 6) * up); fire(1 + .1 * up, 1 + .5 * h); cogs(1 + .2 * up);
    lid = .35 * up; brow = -.6 * up; mouth = up; spin = W * sm(.3, 2.6, T);
  } else if (state === 'taunt') { // signature gesture: two proud thumps on the furnace, steam from the chimney
    const k = sm(0, .45, T) * (1 - sm(1.95, 2.4, T)), tap = Math.max(0, Math.sin((T - .6) * 9)) * sm(.6, .7, T) * (1 - sm(1.8, 1.9, T));
    both((n, s) => { R('arm_' + n, .7 * k, 0, -s * (.12 + .06 * tap) * k); R('forearm_' + n, .5 * k + .35 * tap, 0, -s * (.6 * k + .15 * tap)); });
    R('body', .1 * k); R(head, .12 * k); Sc('window_rim', 1 + .06 * tap, 1 + .06 * tap, 1); fire(1 + .08 * tap, 1 + .5 * tap);
    Sc('chimney_cap', 1 + .1 * tap, 1 + .25 * tap, 1 + .1 * tap); lid = .4 * k; brow = .3 * k; mouth = tap; spin = W / 5 * sm(.3, 2.2, T);
  } else if (state === 'entrance') { // wakes from a slump, the furnace lights, proud roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    legs(1.3 * (1 - rise)); R('body', -.2 * (1 - rise) + .14 * roar); R(head, -.3 * (1 - rise) + .18 * roar + sh * .02);
    both((n, s) => { R('arm_' + n, .25 * roar, 0, s * .8 * roar * ov); R('forearm_' + n, .3 * roar); M('shoulder_' + n, 0, .3 * Math.abs(sh), 0); });
    M('body', sh * .07, 0, 0); const lit = .15 + .85 * sm(1.1, 1.8, T); fire(lit + .12 * roar, lit + .7 * roar); cogs(1 + .4 * roar);
    lid = 1 - sm(1.0, 1.5, T); brow = roar; mouth = roar; spin = W * sm(1.7, 3.4, T);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .12 * k, sh * .035, 0); R(head, .14 * k, sh * .08, 0);
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .75 * k); R('forearm_' + n, .2 * Math.abs(sh)); M('shoulder_' + n, 0, .22 * Math.abs(sh), 0); });
    Sc('body', 1 + .05 * k, 1 + .03 * k, 1 + .07 * k); fire(1 + .14 * k, 1 + .6 * k + .15 * Math.abs(sh)); cogs(1 + .45 * k);
    Sc('window_rim', 1 + .07 * k, 1 + .07 * k, 1); lid = state === 'enrage' ? .35 * k : -.3 * k; brow = k; mouth = k; spin = W * 2 * sm(.2, S.d - .2, T);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  let lava = 0;
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f; lava = c.lava * f;
    both((n, s) => { M('shoulder_' + n, s * .22 * c.open * f, .5 * c.open * f, 0); R('shoulder_' + n, 0, 0, -s * .16 * c.open * f); });
    Sc('chimney_cap', 1 + .12 * c.open * f, 1 + .5 * c.open * f, 1 + .12 * c.open * f);
    Sc('fire_heart', 1 + .14 * c.open * f, 1 + .2 * c.open * f, 1);
  }
  const lv = Math.max(.001, lava), wob = S.loop ? 1 + .05 * Math.sin(u * W * 3) : 1;
  Sc('puddle_L', lv * wob, lv, lv * wob); Sc('puddle_R', lv * wob, lv, lv * wob); Sc('lava_drips', lv, lv * wob, lv);
  // cogs turn about their own axles; phases push the weak points out so they read as "open"
  R('back_gear', 0, 0, spin); R('chest_gear', 0, 0, -spin); R('shoulder_gear_L', 0, 0, spin); R('shoulder_gear_R', 0, 0, -spin);
  M('back_gear', 0, 0, .18 * open); M('weak_core_3', 0, 0, -.16 * open);
  Sc('inner_mouth', 1 + .3 * mouth, 1 + 1.1 * mouth, 1); Sc('mouth', 1 + .08 * mouth, 1 + .55 * mouth, 1); M('mouth', 0, -.07 * mouth, 0);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.45 * Math.max(0, lid) - .08 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 2.4, 1);
    M('brow_' + n, 0, -.08 * brow, 0); R('brow_' + n, 0, 0, s * .28 * brow);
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
const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eye_lid', 'brow', 'ear_bolt', 'shoulder', 'shoulder_rim', 'shoulder_gear', 'shoulder_light', 'arm', 'arm_band', 'forearm', 'cuff', 'wrist_light', 'fist', 'leg', 'shin', 'knee', 'foot', 'foot_trim', 'puddle'];
const REQUIRED = ['body', 'head_or_core', 'helmet', 'mouth', 'teeth', 'inner_mouth', 'window_rim', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'fire_heart', 'back_gear', 'body_collar', 'back_pipes', 'side_pipes', 'chimney', 'chimney_cap', 'gauge_rim', 'chest_gear', 'lava_drips'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /rivets|collar|seams|trim|gear|cuff|shine|light|ring|flanges|bolt|mouth|teeth|lid|brow|drips|puddle|gauge|bricks|band/;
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
  const big = model.parts.filter(p => DECOR.test(p.name) && p.triCount > Math.max(...['body', 'shoulder_L', 'fist_L', 'foot_L'].map(n => model.map[n].triCount)));
  T('Decor cheaper than the silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'largest silhouette part has ' + Math.max(...['body', 'shoulder_L', 'fist_L', 'foot_L'].map(n => model.map[n].triCount)));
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
  return { id: S.id, type: S.type, unit: '1 = 1 stud', front: '-Z', total_triangles: test.tri, budget: S.budget, bbox: r3(test.box), ground_offset: 0, symmetry_error: +test.symmetry.toFixed(3), fit_scale_per_axis: r3(model.fitScale), show_from_phase: { puddle_L: 2, puddle_R: 2, lava_drips: 2 },
    parts: model.parts.map(p => ({ name: p.name, game_name: gameName(model, p), triangles: p.triCount, vertices: p.geo.pos.length / 3, size: r3(p.size), pivot: r3(p.pivot), parent: p.parent || S.id, colour: '#' + p.hex, glow: p.glow, roblox_material: p.glow ? 'Neon' : 'SmoothPlastic' })),
    roblox_joints: model.parts.map(p => ({ name: 'j_' + p.name, part0: p.parent || S.id, part1: p.name, c0_offset: r3(restT(model, p)), c1_offset: [0, 0, 0] })),
    clips: Object.entries(STATES).map(([name, s]) => ({ name, duration_s: s.d, loop: !!s.loop })).concat([{ name: 'attack1', duration_s: STATES.attack.d, loop: false }]),
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 16; f++) { const ps = pose(state, s.d * f / 16.5, S.personality); for (const [n, v] of Object.entries(ps)) if (n !== S.id && model.map[n] && (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005))) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, CONDITION, ROOT, build, pose, glb, parse, selfTest, manifest, gameName, restT, rng, hex2 };
})(typeof window !== 'undefined' ? window : globalThis);
