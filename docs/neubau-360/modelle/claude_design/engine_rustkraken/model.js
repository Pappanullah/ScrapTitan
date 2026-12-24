/* RustKraken engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_RustKraken', name: 'RustKraken', type: 'BOSS', seed: 31,
  size: [12, 14, 12], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', mouth: 'FF7A1A' },
  palette: { orange: 'D96A28', rust: 'A9491F', brass: 'D79E38', gold: 'E8B84A', sucker: 'EDBB7C', cream: 'FBEFD0', red: 'C8372B', iris: 'F5B81F', dark: '3B2228', white: 'FFFFFF' },
  personality: { speed: .9, bounce: 1.1, anticipation: 1.1, overshoot: 1.3 },
  sound: { hum: 48, clonk: 175, whine: 160 }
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
  const u = norm(cross(n, Math.abs(n[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), v = cross(n, u), base = sub(p, mul(n, .06)), tip = add(p, mul(n, .11));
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
// tube with a radius that shrinks from r0 to r1: the tentacles
function taper(path, r0, r1, n) {
  const T = [], R = i => r0 + (r1 - r0) * i / (path.length - 1);
  const rings = path.map((p, i) => { const d = norm(sub(path[Math.min(i + 1, path.length - 1)], path[Math.max(i - 1, 0)]));
    const u = norm(cross(d, Math.abs(d[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), v = cross(d, u);
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * R(i)), mul(v, Math.sin(a) * R(i)))); }); });
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [path.length - 1, path.length - 2]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q]));
  return T;
}

function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.soft = () => { p.smooth = true; return p; };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X];
  const jit = () => (rand() - .5) * .05;

  /* ---- head: the oversized diving-bell ---- */
  const HC = [0, 9.7, 0], HR = [3.2, 2.95, 2.95];
  // point on the head shell: lon 0 = front, positive toward +X; lat up
  const hp = (lon, lat, out) => { const k = 1 + (out || 0) / 3; return [HC[0] + Math.sin(lon) * Math.cos(lat) * HR[0] * k, HC[1] + Math.sin(lat) * HR[1] * k, HC[2] - Math.cos(lon) * Math.cos(lat) * HR[2] * k]; };
  // z of the shell at (x, y), g = -1 front, 1 back
  const hz = (x, y, g) => g * HR[2] * Math.sqrt(Math.max(0, 1 - Math.pow((x - HC[0]) / HR[0], 2) - Math.pow((y - HC[1]) / HR[1], 2)));
  const hnorm = p => norm([(p[0] - HC[0]) / (HR[0] * HR[0]), (p[1] - HC[1]) / (HR[1] * HR[1]), (p[2] - HC[2]) / (HR[2] * HR[2])]);
  // flat outline wrapped onto the front or back of the shell, standing proud by `out`
  const decal = (pts, out, g) => { const c = pts.reduce((s, p) => [s[0] + p[0] / pts.length, s[1] + p[1] / pts.length], [0, 0]), T = [];
    const F = p => [p[0], p[1], hz(p[0], p[1], g) + g * out], B = p => [p[0], p[1], hz(p[0], p[1], g) - g * .1];
    for (let i = 0; i < pts.length; i++) { const a = pts[i], b = pts[(i + 1) % pts.length];
      T.push(...orient([[F(c), F(a), F(b)]], [c[0], c[1], hz(c[0], c[1], g) - g * 2]), ...orient(quad(B(a), B(b), F(b), F(a)), [c[0], c[1], hz(c[0], c[1], g)])); }
    return T; };

  P('head_or_core', 'body', C.orange, [0, 6.9, 0]).soft().add(shell(ballRings(HC[1], HR[0], HR[1], HR[2], [-78, -60, -38, -12, 14, 40, 65, 83]), 16, 2, () => true, true));
  const seam = P('head_seams', 'head_or_core', C.rust, HC);
  for (const lon of [-1.12, 1.12, Math.PI]) seam.add(tube(Array.from({ length: 5 }, (_, i) => hp(lon, -1.0 + i * .56, .07)), .09, 3));
  for (const [a, b, lat] of [[1.25, Math.PI * 2 - 1.25, -.12]]) seam.add(tube(Array.from({ length: 10 }, (_, i) => hp(a + (b - a) * i / 9, lat, .07)), .09, 3));
  const riv = P('head_rivets', 'head_or_core', C.brass, HC);
  for (const [lon, lat] of [[-1.3, .62], [-1.3, .25], [-1.3, -.42], [-.95, .62], [1.3, .62], [1.3, .25], [1.3, -.42], [.95, .62], [2.2, -.3], [-2.2, -.3], ]) { const p = hp(lon, lat + jit()); riv.add(rivet(p, hnorm(p), .17)); }
  // riveted repair plate on the back, upper right of the boss
  P('head_patch', 'head_or_core', C.rust, [1.3, 10.9, 2.4]).add(decal([[.35, 11.8], [2.05, 11.6], [2.2, 10.25], [.5, 10.3]], .2, 1));

  for (const [x, y] of [[.55, 11.55], [1.9, 11.4], [2.0, 10.5], [.7, 10.5]]) riv.add(rivet([x, y, hz(x, y, 1) + .2], [0, 0, 1], .14));

  /* goggles, eyes and face */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * 1.38, ey = 9.3, z = -2.72;
    P('eye_ring_' + n, 'head_or_core', C.brass, [ex, ey, z]).add(washer(.9, 1.28, .72, 10), [ex, ey, z]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, z], true).add(cyl(.96, .88, .34, 12), [ex, ey, z - .1], front);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [ex, ey, z - .26]).add(cyl(.66, .6, .2, 9), [ex - s * .12, ey - .03, z - .24], front);
    P('eye_pupil_' + n, 'eye_iris_' + n, C.dark, [ex, ey, z - .34]).add(cyl(.42, .34, .2, 10), [ex - s * .12, ey - .03, z - .36], front);
    P('eye_glint_' + n, 'eye_pupil_' + n, C.white, [ex, ey, z - .5]).add(box(.24, .24, .2), [ex - s * .12 + .18, ey + .19, z - .48]);
    // lid hangs on the top edge of the goggle and grows downward to blink or squint
    P('eye_lid_' + n, 'head_or_core', C.orange, [ex, ey + 1.03, z - .3]).add(prism([[ex - .62, ey + 1.05], [ex + .62, ey + 1.05], [ex + .9, ey + .95], [ex + .52, ey + .83], [ex, ey + .8], [ex - .52, ey + .83], [ex - .9, ey + .95]], .22, z - .36));
    P('goggle_knob_' + n, 'head_or_core', C.brass, [s * 2.7, 9.3, -1.6]).add(cyl(.5, .5, .5, 7), [s * 2.9, 9.3, -1.45], [0, -s * .9, X * s]).add(cyl(.22, .22, .3, 4), [s * 3.14, 9.3, -1.64], [0, -s * .9, X * s]);
  }
  P('goggle_bridge', 'head_or_core', C.brass, [0, 9.55, -2.9]).add(box(.34, .28, .4), [0, 9.55, -2.9]);
  const mp = [[-1.2, 8.1], [-.6, 7.96], [0, 7.92], [.6, 7.96], [1.2, 8.1], [.85, 7.45], [.42, 7.12], [0, 7.04], [-.42, 7.12], [-.85, 7.45]];
  P('mouth', 'head_or_core', C.dark, [0, 7.7, -2.2]).add(decal(mp, .2, -1));
  P('mouth_inner', 'mouth', G_.mouth, [0, 7.2, -2.2], true).add(decal([[-.55, 7.4], [0, 7.6], [.55, 7.4], [.3, 7.18], [-.3, 7.18]], .3, -1));

  /* pressure gauge on the forehead; weak point 3 waits behind its face until phase 3 */
  const gy = 11.6, gz = -2.42;
  P('gauge_ring', 'head_or_core', C.brass, [0, gy, gz]).add(washer(.66, .96, .5, 9), [0, gy, gz]);
  P('gauge_face', 'gauge_ring', C.cream, [0, gy, gz]).add(cyl(.72, .72, .24, 10), [0, gy, gz - .08], front);
  P('gauge_needle', 'gauge_face', C.red, [0, gy, gz - .26]).add(box(.16, .56, .16), [.17, gy + .2, gz - .26], [0, 0, -.7]).add(box(.26, .26, .2), [0, gy, gz - .26]);
  P('weak_core_3', 'gauge_ring', G_.core, [0, gy, gz], true).add(cyl(.62, .62, .2, 9), [0, gy, gz + .02], front);

  /* propeller */
  P('prop_shaft', 'head_or_core', C.brass, [0, 12.55, 0]).add(cyl(.62, .5, .3, 10), [0, 12.68, 0]).add(cyl(.2, .2, .9, 8), [0, 13.15, 0]);
  const pr = P('propeller', 'prop_shaft', C.gold, [0, 13.55, 0]);
  pr.add(cyl(.36, .36, .36, 8), [0, 13.55, 0]).add(cyl(.2, .08, .3, 6), [0, 13.86, 0]);
  for (const s of [-1, 1]) pr.add(loft([[13.44, .72, .3], [13.55, .9, .4], [13.66, .72, .3]], 8, 2), [s * 1.35, 0, 0]).add(box(.7, .2, .28), [s * .42, 13.55, 0]);

  /* chimney on the head */
  P('head_pipe', 'head_or_core', C.rust, [-2.1, 11.5, .6]).add(cylAB([-2.0, 11.45, .55], [-3.0, 12.4, .75], .42, .42, 8)).add(cylAB([-2.85, 12.25, .73], [-3.25, 12.65, .8], .62, .68, 8));

  /* ---- neck collar and barrel body ---- */
  P('collar', 'body', C.brass, [0, 6.6, 0]).add(loft([[6.28, 1.5, 1.45], [6.55, 1.78, 1.72], [6.95, 1.6, 1.55]], 12, 2));
  const TR = [[2.75, 1.0, .95], [3.2, 1.65, 1.55], [4.3, 2.05, 1.95], [5.4, 1.9, 1.8], [6.35, 1.35, 1.3]];
  const bz = (x, y, g) => { let i = 0; while (i < TR.length - 2 && TR[i + 1][0] < y) i++; const a = TR[i], b = TR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))), rx = a[1] + (b[1] - a[1]) * k, rz = a[2] + (b[2] - a[2]) * k;
    return g * rz * Math.sqrt(Math.max(0, 1 - Math.pow(x / rx, 2))); };
  P('body', null, C.orange, [0, 3.4, 0]).soft().add(shell(TR, 14, 2, () => true, true));
  const bb_ = P('body_bands', 'body', C.brass, [0, 4.5, 0]);
  bb_.add(torus(0, 3.25, 0, 1.68, 1.6, .15, 12, 3));
  for (const g of [-1, 1]) for (const [x, y] of [[1.45, 4.9]]) for (const s of [-1, 1]) bb_.add(rivet([s * x, y, bz(s * x, y, g)], norm([s * x * .5, 0, g * 1.6]), .15));
  // front core in a cog, back core in a second cog
  for (const [g, gear_, core, yy] of [[-1, 'chest_gear', 'weak_core_1', 4.7], [1, 'back_gear', 'weak_core_2', 4.6]]) {
    const z = bz(0, yy, g);
    P(gear_, 'body', C.brass, [0, yy, z]).add(gear(1.22, .98, .36, 7), [0, yy, z + g * .02]);
    P(core, gear_, G_.core, [0, yy, z], true).add(cyl(.72, .54, .42, 10), [0, yy, z + g * .24], g < 0 ? front : back);
  }
  P('back_pipe', 'body', C.rust, [-1.0, 5.3, 1.5]).add(tube([[-.9, 4.9, 1.5], [-1.55, 5.1, 2.15], [-1.95, 5.7, 2.3], [-2.0, 6.7, 2.3]], .34, 6)).add(cylAB([-2.0, 6.55, 2.3], [-2.0, 7.0, 2.3], .5, .52, 7));

  /* ---- eight tentacles: two raised arms, six legs ---- */
  // a = angle from straight ahead; r = distance from the middle axis
  const polar = (s, a, r, y) => [s * r * Math.sin(a), y, -r * Math.cos(a)];
  const suckers = (p, pts, rad) => { for (const [q, k] of pts) p.add(cyl(rad * k, rad * k * .7, .2, 5), q); };
  const LEGS = [['front', .46, 1.02], ['side', 1.38, 1.0], ['back', 2.48, .98]].map(q => [q[0], q[1] + jit(), q[2]]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    for (const [key, a0, reach] of LEGS) {
      const a = a0, name = 'leg_' + key + '_' + n, tip = 'tip_' + key + '_' + n, at = (r, y) => polar(s, a, r * reach, y);
      const root = at(1.1, 3.35), knee = at(3.9, 1.5);
      P(name, 'body', C.orange, root).soft().add(taper(spline([root, at(2.4, 3.55), at(3.3, 2.7), knee], 6), .68, .52, 7));
      // glowing porthole on the outer side of the knee, facing outward and a little up
      const out = norm(add(polar(s, a, 1, 0), [0, .35, 0])), c = add(at(3.55, 2.25), mul(out, .42));
      P('leg_ring_' + key + '_' + n, name, C.brass, c).add(cylAB(sub(c, mul(out, .22)), add(c, mul(out, .2)), .56, .56, 10));
      P('leg_light_' + key + '_' + n, 'leg_ring_' + key + '_' + n, G_.core, c, true).add(cylAB(add(c, mul(out, .08)), add(c, mul(out, .36)), .36, .3, 8));
      // the curl: down to the floor, along it and up into a hook
      const path = spline([knee, at(4.3, .6), at(5.05, .42), at(5.85, .6), at(6.15, 1.35), at(5.7, 1.95), at(5.1, 1.75), at(5.2, 1.3)], 11);
      P(tip, name, C.orange, knee).soft().add(taper(path, .53, .18, 6));
      const b = P('knee_band_' + key + '_' + n, name, C.brass, knee);
      b.add(cylAB(path[0], add(path[0], mul(norm(sub(path[0], at(3.3, 2.7))), .3)), .66, .66, 7));
      const sk = P('suckers_' + key + '_' + n, tip, C.sucker, knee);
      suckers(sk, [2, 4, 6, 8].map((i, k) => [add(path[i], [0, .43 - k * .06, 0]), 1 - k * .1]), .28);
    }
    // raised arms
    const sh = [s * 1.75, 5.35, 0], el = [s * 3.75, 4.55, -.25];
    P('arm_' + n, 'body', C.orange, sh).soft().add(taper(spline([sh, [s * 2.7, 5.45, -.05], [s * 3.3, 5.05, -.2], el], 6), .62, .52, 7));
    P('shoulder_' + n, 'body', C.brass, sh).add(cylAB([s * 1.7, 5.36, 0], [s * 2.3, 5.42, -.02], .82, .82, 8));
    P('elbow_' + n, 'arm_' + n, C.brass, el).add(cylAB([el[0], el[1], el[2] - .72], [el[0], el[1], el[2] + .72], .7, .7, 8)).add(cyl(.3, .3, .2, 5), [el[0], el[1], el[2] - .76], front);
    const fp = spline([el, [s * 4.6, 4.6, -.35], [s * 5.4, 5.45, -.35], [s * 5.55, 6.6, -.35], [s * 4.95, 7.35, -.35], [s * 4.25, 7.15, -.35], [s * 4.3, 6.55, -.35]], 12);
    P('forearm_' + n, 'arm_' + n, C.orange, el).soft().add(taper(fp, .52, .17, 6));
    suckers(P('suckers_arm_' + n, 'forearm_' + n, C.sucker, el), [3, 6, 9].map((i, k) => [add(fp[i], [0, 0, -.42 + k * .06]), 1 - k * .1]), .28);
  }
  // suckers on the arms face forward, so turn those discs toward the camera
  for (const n of ['L', 'R']) { const p = map['suckers_arm_' + n], s = n === 'L' ? -1 : 1; p.tris = [];
    const el = [s * 3.75, 4.55, -.25], fp = spline([el, [s * 4.6, 4.6, -.35], [s * 5.4, 5.45, -.35], [s * 5.55, 6.6, -.35], [s * 4.95, 7.35, -.35], [s * 4.25, 7.15, -.35], [s * 4.3, 6.55, -.35]], 12);
    [3, 6, 9].forEach((i, k) => p.add(cyl(.28 * (1 - k * .1), .2 * (1 - k * .1), .2, 5), add(fp[i], [0, 0, -.45 + k * .06]), front)); }

  // parents before children, because the exporter links each node to one that already exists
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));

  /* fit: a small per axis correction brings the box to the briefed size */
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
    let n = [0, 0, 0]; for (const g of at.get(key(v))) if (dot(g.n, f.n) > (p.smooth ? .3 : .69)) n = add(n, g.c); n = norm(n);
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
// Lasting condition per phase
const CONDITION = { phase2: { open: .55 }, phase3: { open: 1 } };
const ROOT = SPEC.id;
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);
const LEGKEYS = [['front', .46, 0], ['side', 1.38, 2.1], ['back', 2.48, 4.2]];

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce, head = 'head_or_core';
  // lift > 0 raises the outer end of a tentacle that points at angle a
  const lift = (n, s, a, k) => R(n, Math.cos(a) * k, 0, s * Math.sin(a) * k);
  const legs = f => both((n, s) => LEGKEYS.forEach(([key, a, ph]) => f('leg_' + key + '_' + n, 'tip_' + key + '_' + n, s, a, ph + (s > 0 ? Math.PI : 0), key)));
  const arms = f => both((n, s) => f('arm_' + n, 'forearm_' + n, s, n));
  // the body sinks while the legs move up by the same amount, so the curls stay on the floor
  const squat = c => { M('body', 0, -c, 0); legs(l => M(l, 0, c, 0)); };
  const cores = k => { for (let i = 1; i <= 2; i++) Sc('weak_core_' + i, k, k, k); };
  // lid 0 open .. 1 shut; negative = surprised
  let lid = 0, look = [0, 0], turns = 0, needle = 0, open = 0, mouth = 1;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b * bo, 1 + .025 * (b * .5 + .5) * bo, 1 + .012 * b * bo);
    R(head, .03 * Math.sin(u * W - .9), .14 * Math.sin(u * W), .03 * Math.sin(u * W * 2)); M(head, 0, .1 * Math.sin(u * W - .5) * bo, 0);
    legs((l, tp, s, a, ph) => { lift(l, s, a, .035 * Math.sin(u * W + ph)); lift(tp, s, a, .09 * (Math.sin(u * W * 2 + ph - 1) * .5 + .5)); });
    arms((ar, fa, s) => { R(ar, 0, 0, s * .1 * Math.sin(u * W + s)); R(fa, 0, 0, s * .18 * Math.sin(u * W - 1 + s)); });
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.1 * Math.sin(u * W), .05 * Math.sin(u * W * 2)];
    turns = 4 * u; needle = .25 * Math.sin(u * W * 3); cores(1 + .06 * Math.sin(u * W * 3)); mouth = 1 + .08 * b;
  } else if (state === 'walk') { // eight legs ripple one after another
    const step = Math.abs(Math.sin(u * W * 2));
    M('body', Math.sin(u * W) * .22, step * .28 * bo, 0); R('body', -.03, Math.sin(u * W) * .07, -Math.sin(u * W) * .05);
    R(head, .03 * Math.sin(u * W * 2 - 1), -Math.sin(u * W - .5) * .1, Math.sin(u * W - .7) * .07);
    legs((l, tp, s, a, ph) => { const w = u * W * 2 + ph, up = Math.max(0, Math.sin(w)); M(l, 0, up * .45 - step * .28 * bo, 0); R(l, 0, s * .12 * Math.cos(w), 0); lift(l, s, a, .05 * up); lift(tp, s, a, .2 * up); });
    arms((ar, fa, s) => { const w = u * W + (s > 0 ? Math.PI : 0); R(ar, .2 * Math.sin(w), 0, s * .06 * Math.sin(w * 2)); R(fa, .12 * Math.sin(w - 1), 0, s * .16 * Math.sin(w * 2 - 1)); });
    turns = 4 * u; needle = .4 * Math.sin(u * W * 4);
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    squat(j * .45 * an); M(ROOT, 0, h * .9 * bo, 0); R(head, .14 * h * ov);
    both(n => { Sc('eye_' + n, 1 + .2 * h, 1 + .2 * h, 1); });
    arms((ar, fa, s) => { R(ar, 0, 0, s * .4 * h); R(fa, 0, 0, s * .35 * h); });
    legs((l, tp, s, a) => lift(tp, s, a, .3 * h));
    turns = 3 * sm(.1, 1.3, T); needle = 1.6 * h; mouth = 1 + .6 * h; lid = -.4 * h; cores(1 + .3 * h);
  } else if (state === 'attack') { // steam cannon: inflate, aim the chest core, fire, recoil
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.3, 1.45, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.8, 2.8, T));
    squat(.5 * wind + .3 * shot); Sc(head, 1 + .09 * wind, 1 + .09 * wind - .05 * shot, 1 + .09 * wind);
    R('body', .1 * wind * an + .2 * shot * ov, 0, 0); M('body', 0, 0, .5 * shot * ov); R(head, .1 * wind + .1 * shot, 0, .04 * Math.sin(T * 40) * wind);
    arms((ar, fa, s) => { R(ar, 0, 0, s * (.35 * wind - .2 * shot)); R(fa, 0, 0, s * (.45 * wind - .3 * shot)); });
    legs((l, tp, s, a) => lift(tp, s, a, .2 * wind));
    Sc('weak_core_1', 1 + .45 * wind, 1 + .45 * wind, 1 + .45 * wind); M('weak_core_1', 0, 0, -.15 * wind);
    lid = .4 * wind; turns = 5 * sm(0, 2.8, T); needle = 4.2 * wind; mouth = 1 - .5 * wind + .8 * shot;
  } else if (state === 'attack2') { // tentacle slam: everything in front rises, then crashes down
    const wind = sm(0, 1.1, T) * (1 - sm(1.25, 1.42, T)), slam = sm(1.25, 1.45, T) * (1 - sm(1.95, 3.0, T));
    arms((ar, fa, s) => { R(ar, -.3 * wind - .7 * slam, 0, s * (.75 * wind - .25 * slam * ov)); R(fa, -.6 * slam, 0, s * (.3 * wind - .7 * slam)); });
    R('body', .2 * wind * an - .28 * slam * ov, 0, 0); R(head, .1 * wind + .14 * slam); squat(.3 * wind + .8 * slam);
    legs((l, tp, s, a, ph, key) => { if (key !== 'front') return; lift(l, s, a, .55 * wind - .05 * slam); lift(tp, s, a, .4 * wind - .1 * slam); });
    Sc(head, 1 + .08 * slam, 1 - .1 * slam, 1 + .08 * slam);
    turns = 6 * sm(0, 2.8, T); needle = 3 * wind; lid = .25 * slam; open = .35 * wind; cores(1 + .35 * wind); mouth = 1 + .9 * slam;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .14, 0, k * .5); R('body', k * .12, 0, j * .07); R(head, k * .18 * ov, 0, j * .14); Sc(head, 1 + j * .08, 1 - j * .09, 1 + j * .08);
    arms((ar, fa, s) => { R(ar, 0, 0, s * .35 * k); R(fa, 0, 0, s * .45 * j); }); legs((l, tp, s, a) => lift(tp, s, a, .25 * j));
    lid = k; turns = .5 * sm(0, .7, T) * 2; needle = 2 * j; mouth = 1 - .6 * k; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .09 * Math.sin(u * W), 0, .18 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W));
    arms((ar, fa, s) => { R(ar, .1 * Math.sin(u * W + s), 0, -s * .15); R(fa, 0, 0, -s * .2 + .15 * Math.sin(u * W * 2 + s)); });
    lid = .55; look = [.16 * Math.cos(u * W * 2), .12 * Math.sin(u * W * 2)]; turns = u; needle = W * u; mouth = .6;
  } else if (state === 'stunned') { // downed: the cores swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    squat(1.1 * k); R('body', -.2 * k); R(head, -.2 * k, 0, .16 * Math.sin(T * 3) * k); M(head, 0, -.2 * k, -.25 * k);
    arms((ar, fa, s) => { R(ar, 0, 0, -s * .2 * k); R(fa, 0, 0, -s * .9 * k); }); legs((l, tp, s, a) => lift(tp, s, a, -.06 * k));
    lid = .75 * k; turns = 1.5 * sm(0, 3.2, T); needle = -1.4 * k; mouth = 1 - .6 * k; cores(1 + (.35 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // swell and shake, then the machine comes apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .15 * shake, -2.6 * f + bnc * .5, 0); Sc('body', 1 + .1 * shake, 1 + .08 * shake, 1 + .1 * shake);
    Sc(head, 1 + .12 * shake, 1 + .12 * shake, 1 + .12 * shake); M(head, 0, 2.2 * bump(1.2, 1.6, 2.3, T) - 1.6 * sm(1.9, 2.3, T), -1.2 * f); R(head, -.4 * f, .5 * f, .45 * f);
    M('prop_shaft', -2.4 * f, 4 * bump(1.2, 1.8, 3.0, T), 0); R('prop_shaft', 0, 0, 1.6 * f);
    arms((ar, fa, s) => { M(ar, s * 1.3 * f, -1.2 * f + bnc, 0); R(ar, .4 * f, 0, -s * .5 * f); M(fa, s * .6 * f, 0, -.5 * f); });
    legs((l, tp, s, a) => { M(l, s * Math.sin(a) * 1.4 * f, 2.6 * f - bnc * .4, -Math.cos(a) * 1.4 * f); M(tp, s * Math.sin(a) * .6 * f, 0, -Math.cos(a) * .6 * f); });
    lid = sm(1.0, 1.6, T); turns = 5 * sm(.3, 2.6, T); needle = 6 * sm(0, 1.2, T); mouth = 1 - .7 * f; cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0);
    turns = 5 * sm(.2, 2.0, T); arms((ar, fa, s) => R(fa, 0, 0, s * .5 * bump(1.0, 1.4, 1.9, T)));
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    squat(.5 * dip * an); M(ROOT, 0, h * 1.0 * bo, 0); R('body', 0, Math.sin(T * 6) * .14 * up); R(head, .08 * up, 0, .14 * Math.sin(T * 6) * up);
    arms((ar, fa, s) => { R(ar, 0, 0, s * .6 * up); R(fa, 0, 0, s * (.2 + .5 * Math.sin(T * 12)) * up); }); legs((l, tp, s, a) => lift(tp, s, a, .35 * h));
    lid = .4 * up; turns = 8 * sm(.2, 2.8, T); needle = 3 * up; mouth = 1 + .5 * up;
  } else if (state === 'taunt') { // signature gesture: wave with one arm and toot the chimney
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), toot = bump(1.2, 1.36, 1.5, T) + bump(1.75, 1.93, 2.1, T);
    R('arm_R', 0, 0, .65 * k); R('forearm_R', 0, 0, (.25 + .5 * Math.sin(T * 12)) * k); R('arm_L', 0, 0, .25 * k);
    R(head, -.05 * k, -.1 * k, .12 * k); Sc(head, 1 + .05 * toot, 1 - .07 * toot, 1 + .05 * toot); Sc('head_pipe', 1 + .3 * toot, 1 + .3 * toot, 1 + .3 * toot);
    lid = .45 * k; turns = 3 * sm(.2, 2.2, T); needle = 2.4 * toot; mouth = 1 + .5 * k; cores(1 + .18 * toot);
  } else if (state === 'entrance') { // unfolds from a slump, propeller spins up, proud roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    squat(1.5 * (1 - rise)); R('body', -.2 * (1 - rise) + .1 * roar); R(head, -.3 * (1 - rise) + .18 * roar + sh * .02);
    arms((ar, fa, s) => { R(ar, 0, 0, s * (-.45 * (1 - rise) + .6 * roar * ov)); R(fa, 0, 0, s * (-1.1 * (1 - rise) + .3 * sh * .3 + .4 * roar)); });
    legs((l, tp, s, a) => { lift(tp, s, a, .4 * roar + sh * .05); });
    M('body', sh * .07, 0, 0); lid = 1 - sm(1.0, 1.5, T); turns = 8 * sm(.8, 4.0, T); needle = 4 * roar; mouth = 1 + 1.2 * roar; cores(1 + .4 * roar);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    squat(.4 * bump(0, .4, .9, T)); R('body', .1 * k, sh * .035, 0); R(head, .12 * k, sh * .07, 0); Sc(head, 1 + .04 * sh, 1 - .04 * sh, 1 + .04 * sh);
    arms((ar, fa, s) => { R(ar, 0, 0, s * .65 * k); R(fa, 0, 0, s * (.4 * k + .18 * sh)); }); legs((l, tp, s, a, ph) => lift(tp, s, a, .2 * k + .1 * Math.sin(T * 30 + ph) * k));
    lid = state === 'enrage' ? .4 * k : -.3 * k; turns = Math.round(S.d * 4) * sm(0, S.d, T); needle = 4 * k + sh; mouth = 1 + .9 * k; open = .2 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  let hot = 0;
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f; hot = c.open * f;
    legs((l, tp, s, a) => { lift(tp, s, a, .08 * c.open * f); Sc('leg_light_' + l.slice(4), 1 + .3 * c.open * f, 1 + .3 * c.open * f, 1 + .3 * c.open * f); });
    // phase 2 and later: the propeller runs faster, whole turns so loops stay seamless
    if (cond && S.loop) turns += u * Math.round(S.d * (c.open > .9 ? 5 : 2));
  }
  R('propeller', 0, turns * W, 0);
  R('gauge_needle', 0, 0, -needle);
  // phase 3: the hidden gauge core pushes out through the dial
  const g3 = sm(.6, 1, hot);
  M('weak_core_3', 0, 0, -.42 * g3); M('gauge_needle', 0, 0, -.2 * g3); if (g3) Sc('weak_core_3', 1 + .1 * g3, 1 + .1 * g3, 1);
  M('weak_core_1', 0, 0, -.22 * open); M('chest_gear', 0, 0, -.1 * open); M('weak_core_2', 0, 0, .22 * open);
  R('chest_gear', 0, 0, turns * W / 9 * .5); R('back_gear', 0, 0, -turns * W / 9 * .5);
  Sc('mouth', 1, Math.max(.25, mouth), 1);
  both(n => {
    Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 7.6, 1); M('eye_lid_' + n, 0, -.3 * Math.min(0, lid), -.06 * Math.max(0, Math.min(1, lid * 3)));
    M('eye_iris_' + n, look[0], look[1], 0);
  });
  // legs cancel the lean of the body so the curls never slide into the floor
  if (state !== 'death' && P.body) legs(l => R(l, -P.body.r[0], 0, -P.body.r[2]));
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
const LEGPARTS = ['leg', 'leg_ring', 'leg_light', 'tip', 'knee_band', 'suckers'];
const PAIRED = ['eye', 'eye_iris', 'eye_pupil', 'eye_glint', 'eye_ring', 'eye_lid', 'goggle_knob', 'arm', 'forearm', 'shoulder', 'elbow', 'suckers_arm'].concat(...['front', 'side', 'back'].map(k => LEGPARTS.map(p => p + '_' + k)));
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'propeller', 'prop_shaft', 'head_pipe', 'back_pipe', 'gauge_ring', 'gauge_face', 'gauge_needle', 'chest_gear', 'back_gear', 'collar', 'mouth', 'mouth_inner'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /rivets|bands|seams|gear|light|ring|knob|glint|lid|mouth|needle|patch|suckers|band/;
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
  const big = model.parts.filter(p => DECOR.test(p.name) && p.triCount > Math.max(...['body', 'head_or_core', 'forearm_L', 'tip_side_L'].map(n => model.map[n].triCount)));
  T('Decor cheaper than the silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'largest silhouette part has ' + Math.max(...['body', 'head_or_core', 'forearm_L', 'tip_side_L'].map(n => model.map[n].triCount)));
  T('Indexed triangles', indexed, 'all parts use index buffers');
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White base colour and COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'vertex colours carry the paint');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(', ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; const cx = model.map.body.pivot[0]; for (const n of PAIRED) { const p = model.map[n + '_L'], q = model.map[n + '_R']; if (!p || !q || n === 'eye_glint') continue; pairs++;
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
