/* SandSkorpion engine: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan16_SandSkorpion', name: 'SandSkorpion', type: 'TITAN', seed: 16,
  size: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { gold: 'D9A23C', goldLight: 'EDBE55', brass: 'B07E30', copper: 'A2603A', brown: '5A3A22',
             slate: '47566B', inner: '7C4F2C', rivet: 'FFE29A', pupil: '1D1A22', white: 'FFFFFF' },
  dims: { shellX: 7.1, shellY: 5.7, shellZ: 6.7, clawR: 2.55, orbR: 3.0, eyeR: 2.0, legX: 11.6 },
  personality: { speed: 1, bounce: .7, anticipation: 1.2, overshoot: .7 },
  sound: { hum: 46, clonk: 130, whine: 170 }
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
   ref_01 is binding: Front, Side and Top view of a golden scorpion. Front is -Z, L is negative X. */
function orientDir(t, d) { const n = cross(sub(t[1], t[0]), sub(t[2], t[0])); return dot(n, d) < 0 ? [t[0], t[2], t[1]] : t; }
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
function lathe(profile, seg) { // profile: [radius, y] from bottom to top, closed with caps
  const T = [], V = (i, k) => { const a = i / seg * Math.PI * 2; return [Math.cos(a) * profile[k][0], profile[k][1], Math.sin(a) * profile[k][0]]; };
  const top = profile.length - 1;
  for (let k = 0; k < top; k++) { const c = [0, (profile[k][1] + profile[k + 1][1]) / 2, 0];
    for (let i = 0; i < seg; i++) T.push(...orient(quad(V(i, k), V(i + 1, k), V(i + 1, k + 1), V(i, k + 1)), c)); }
  for (const [k, s] of [[0, 1], [top, -1]]) for (let i = 0; i < seg; i++)
    T.push(...orient([[[0, profile[k][1], 0], V(i, k), V(i + 1, k)]], [0, profile[k][1] + s, 0]));
  return T;
}
function bez(a, b, c, d, n) { return Array.from({ length: n + 1 }, (_, i) => { const t = i / n, u = 1 - t;
  return [0, 1, 2].map(k => u * u * u * a[k] + 3 * u * u * t * b[k] + 3 * u * t * t * c[k] + t * t * t * d[k]); }); }
const frameOf = y => { const x = norm(cross(y, Math.abs(y[2]) < .85 ? [0, 0, 1] : [1, 0, 0])); return [x, cross(x, y)]; };
function limb(a, b, w, d, bv, taper) { // chamfered box from a to b, safe for any direction
  const v = sub(b, a), y = norm(v), [x, z] = frameOf(y), m = mul(add(a, b), .5);
  return bev(w, len(v), d, bv, taper).map(t => t.map(p => add(m, add(add(mul(x, p[0]), mul(y, p[1])), mul(z, p[2])))));
}
function horn(path, r0, r1, n) { // tube whose radius shrinks from r0 to r1, closed at both ends
  const T = [], rings = path.map((p, i) => { const dir = norm(sub(path[Math.min(i + 1, path.length - 1)], path[Math.max(i - 1, 0)])), [u, v] = frameOf(dir), r = r0 + (r1 - r0) * i / (path.length - 1);
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * r), mul(v, Math.sin(a) * r))); }); });
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [path.length - 1, path.length - 2]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q]));
  return T;
}
// a flat shape made along +Z, laid onto a surface point p with normal n
function onFace(tris, p, n) { const u = norm(cross(Math.abs(n[1]) < .9 ? [0, 1, 0] : [1, 0, 0], n)), v = cross(n, u);
  return tris.map(t => t.map(q => add(p, add(add(mul(u, q[0]), mul(v, q[1])), mul(n, q[2]))))); }
// thick curved plate cut out of an ellipsoid; angles in degrees, lon -90 is the front
function patch(c, R, lon0, lon1, lat0, lat1, th, nx, ny) {
  const D = Math.PI / 180, V = (i, j, k) => { const lo = (lon0 + (lon1 - lon0) * i / nx) * D, la = (lat0 + (lat1 - lat0) * j / ny) * D, s = 1 - k * th / R[0];
    return [c[0] + Math.cos(la) * Math.cos(lo) * R[0] * s, c[1] + Math.sin(la) * R[1] * s, c[2] + Math.cos(la) * Math.sin(lo) * R[2] * s]; };
  const T = [], put = (a, b, cc, d, dir) => T.push(...quad(a, b, cc, d).map(t => orientDir(t, dir)));
  const mid = V(nx / 2, ny / 2, .5);
  for (let i = 0; i < nx; i++) for (let j = 0; j < ny; j++) for (const k of [0, 1]) {
    const q = [V(i, j, k), V(i + 1, j, k), V(i + 1, j + 1, k), V(i, j + 1, k)], out = sub(mul(add(q[0], q[2]), .5), c);
    put(...q, k ? mul(out, -1) : out); }
  for (let i = 0; i < nx; i++) for (const j of [0, ny]) { const q = [V(i, j, 0), V(i + 1, j, 0), V(i + 1, j, 1), V(i, j, 1)]; put(...q, sub(mul(add(q[0], q[2]), .5), mid)); }
  for (let j = 0; j < ny; j++) for (const i of [0, nx]) { const q = [V(i, j, 0), V(i, j + 1, 0), V(i, j + 1, 1), V(i, j, 1)]; put(...q, sub(mul(add(q[0], q[2]), .5), mid)); }
  return T;
}

function build(spec) {
  const C = spec.palette, G0 = spec.glow, D = spec.dims, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, DEG = Math.PI / 180, jit = () => (rand() - .5) * .06;
  const smooth = [];

  /* ---- body: the dark inner dome that shows when armour is lost ---- */
  const BC = [0, 9.6, 1.2], R = [D.shellX, D.shellY, D.shellZ];
  const surf = (lon, lat, s) => { const lo = lon * DEG, la = lat * DEG, k = s || 1; const p = [Math.cos(la) * Math.cos(lo) * R[0] * k, Math.sin(la) * R[1] * k, Math.cos(la) * Math.sin(lo) * R[2] * k];
    return { p: add(BC, p), n: norm([p[0] / (R[0] * R[0]), p[1] / (R[1] * R[1]), p[2] / (R[2] * R[2])]) }; };
  P('body', null, C.inner, BC).add(sphereish(R[0] - .42, R[1] - .42, R[2] - .42, 16, 8, -.82, .985), BC); smooth.push(['body', BC]);
  P('belly_plate', 'body', C.copper, [0, 5.4, 1.2]).add(lathe([[2.6, -.9], [4.3, -.35], [4.8, .5]], 14), [0, 5.2, 1.2]);
  P('shell_rim', 'body', C.goldLight, [0, 9.0, 1.2]).add(washerY(R[0] - .9, R[0] + .35, .85, 30, R[2] / R[0]), [0, 9.0, 1.2]);

  /* ---- eight removable carapace plates with seams between them ---- */
  const PL = [ // number, lon0, lon1, lat0, lat1, hex
    [1, 182, 268, 14, 64, C.gold], [2, 272, 358, 14, 64, C.gold], [3, 92, 178, 14, 64, C.gold], [4, 2, 88, 14, 64, C.gold],
    [5, 137, 223, -2, 11, C.goldLight], [6, -43, 43, -2, 11, C.goldLight], [7, 228, 312, -2, 11, C.goldLight], [8, 48, 132, -2, 11, C.goldLight]];
  for (const [i, a, b, c, d, hex] of PL) {
    const mid = surf((a + b) / 2, (c + d) / 2), name = 'armor_plate_' + i;
    P(name, 'body', hex, mid.p).add(patch(BC, R, a, b, c, d, .42, i < 5 ? 6 : 5, i < 5 ? 4 : 1));
    const rv = P('plate_rivets_' + i, name, C.rivet, mid.p);
    const dot4 = (lon, lat) => { const q = surf(lon + jit(), lat + jit()); rv.add(rivet(q.p, q.n, .27)); };
    if (i < 5) { for (const lon of [a + 8, (a + b) / 2, b - 8]) dot4(lon, c + 6); for (const lat of [c + 22, c + 38]) { dot4(a + 6, lat); dot4(b - 6, lat); } }
    else for (const t of [.14, .38, .62, .86]) dot4(a + (b - a) * t, (c + d) / 2);
    if (i < 5) { const q = surf((a + b) / 2 + (i < 3 ? (i === 1 ? -8 : 8) : 0), i < 3 ? 34 : 36);
      P('gear_decal_' + i, name, C.copper, q.p).add(onFace(gear(1.45, 1.08, .36, 7), q.p, q.n)).add(onFace(box(.8, .8, .62), q.p, q.n)); }
    if (i === 5 || i === 6) { const q = surf((a + b) / 2, 5);
      P('gear_decal_' + i, name, C.copper, q.p).add(onFace(gear(1.05, .78, .4, 7), add(q.p, mul(q.n, .1)), q.n)); }
  }

  /* ---- core ring on top of the shell ---- */
  const top = [0, BC[1] + R[1], BC[2]];
  P('core_gear', 'body', C.goldLight, top).add(gear(3.05, 2.45, .75, 10), [0, top[1] - .15, top[2]], [-X, 0, 0]);
  P('core_bezel', 'core_gear', C.brass, top).add(washerY(1.55, 2.15, .75, 14, 1), [0, top[1] + .35, top[2]]);
  P('weak_core_1', 'body', G0.core, [0, top[1] + .2, top[2]], true).add(sphereish(1.6, 1.7, 1.6, 12, 3, 0, 1), [0, top[1] + .35, top[2]]); smooth.push(['weak_core_1', [0, top[1] + .35, top[2]]]);

  /* ---- head with mouth, front hatch and third core ---- */
  const HC = [0, 7.5, -6.0];
  P('head', 'body', C.gold, [0, 7.8, -4.2]).add(sphereish(4.3, 3.1, 3.3, 16, 8, -.93, .93), HC); smooth.push(['head', HC]);
  P('head_brow', 'head', C.goldLight, [0, 10.2, -6.4]).add(horn(bez([-3.3, 9.3, -7.6], [-1.6, 10.3, -9.2], [1.6, 10.3, -9.2], [3.3, 9.3, -7.6], 6), .34, .34, 4));
  P('mouth', 'head', C.brown, [0, 8.2, -9.1]).add(horn(bez([-2.7, 8.7, -8.55], [-1.3, 8.05, -9.55], [1.3, 8.05, -9.55], [2.7, 8.7, -8.55], 6), .2, .2, 4));
  const hz = -9.05, hy = 6.2;
  P('hatch_frame', 'head', C.brass, [0, hy, hz]).add(washer(1.5, 1.85, .4, 15), [0, hy, hz]);
  P('weak_core_3', 'head', G0.core, [0, hy, hz], true).add(cyl(1.05, .85, .4, 14), [0, hy, hz + .02], [-X, 0, 0]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('hatch_door_' + n, 'head', C.goldLight, [s * 1.3, hy, hz - .3]).add(bev(1.24, 1.5, .3, .12), [s * .66, hy, hz - .33]);
    P('hatch_knob_' + n, 'hatch_door_' + n, C.brown, [s * .35, hy, hz - .55]).add(cyl(.22, .17, .24, 8), [s * .32, hy, hz - .55], [-X, 0, 0]);
  }
  const hr = P('head_rivets', 'head', C.rivet, HC);
  for (const [a, b] of [[-3.55, 6.6], [3.55, 6.6], [-3.3, 8.4], [3.3, 8.4], [-2.6, 5.2], [2.6, 5.2]]) {
    const dx = a / 4.3, dy = (b - HC[1]) / 3.1, z = HC[2] - 3.3 * Math.sqrt(Math.max(.02, 1 - dx * dx - dy * dy));
    hr.add(rivet([a, b, z], norm([a / 18.5, (b - HC[1]) / 9.6, (z - HC[2]) / 10.9]), .25)); }

  /* ---- stalk eyes ---- */
  const er = D.eyeR;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', base = [s * 1.7, 9.6, -7.0], c = [s * 2.15, 12.1, -8.0];
    P('eye_stalk_' + n, 'head', C.gold, base).add(limb(base, [c[0], c[1] - .9, c[2] + .2], 1.15, 1.15, .3));
    P('eye_cup_' + n, 'eye_stalk_' + n, C.goldLight, c).add(sphereish(er + .3, er + .3, er + .3, 12, 3, -.96, -.12), [c[0], c[1], c[2] + .12]);
    P('eye_' + n, 'eye_stalk_' + n, G0.eye, c, true).add(sphereish(er, er, er, 12, 8), c); smooth.push(['eye_' + n, c]);
    const fz = c[2] - er;
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [c[0], c[1], fz]).add(cyl(.9, .72, .42, 12), [c[0] - s * .12, c[1] - .05, fz + .02], [-X, 0, 0]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, [c[0], c[1], fz - .25]).add(cyl(.29, .22, .2, 8), [c[0] - s * .45, c[1] + .32, fz - .24], [-X, 0, 0]);
    P('eyelid_' + n, 'eye_stalk_' + n, C.brass, [c[0], c[1] + er, c[2] - .5]).add(horn(bez([c[0] - 1.45, c[1] + 1.15, c[2] - .7], [c[0] - .8, c[1] + 2.15, c[2] - 1.35], [c[0] + .8, c[1] + 2.15, c[2] - 1.35], [c[0] + 1.45, c[1] + 1.15, c[2] - .7], 4), .24, .24, 4));
  }

  /* ---- claw arms: the big front silhouette ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const sh = [s * 4.2, 6.6, -3.4], el = [s * 8.7, 7.0, -5.3], wr = [s * 7.5, 4.6, -7.2], hc = [s * 7.0, 4.1, -8.7], cr = D.clawR;
    P('arm_' + n, 'body', C.gold, sh).add(limb(sh, el, 2.4, 2.4, .6));
    P('arm_joint_' + n, 'arm_' + n, C.copper, el).add(cyl(1.35, 1.35, 2.2, 10), el);
    P('claw_core_' + n, 'arm_' + n, G0.core, [el[0], el[1] + 1.1, el[2]], true).add(sphereish(.92, .8, .92, 10, 3, 0, 1), [el[0], el[1] + 1.1, el[2]]);
    P('claw_core_ring_' + n, 'arm_' + n, C.brass, [el[0], el[1] + 1.1, el[2]]).add(washerY(.85, 1.25, .35, 12, 1), [el[0], el[1] + 1.12, el[2]]);
    P('forearm_' + n, 'arm_' + n, C.goldLight, el).add(limb(el, wr, 2.5, 2.5, .6, 1.2));
    P('claw_' + n, 'forearm_' + n, C.gold, wr).add(sphereish(cr, cr * .95, cr * 1.2, 14, 7), hc); smooth.push(['claw_' + n, hc]);
    P('claw_band_' + n, 'claw_' + n, C.copper, [hc[0], hc[1], hc[2] + 1.6]).add(washer(cr - .75, cr - .05, .6, 13), [hc[0], hc[1], hc[2] + 1.55]);
    const rv = P('claw_rivets_' + n, 'claw_' + n, C.rivet, hc);
    for (const [ax, ay] of [[0, 1], [.75, .65], [-.75, .65], [1, 0], [-1, 0]]) { const m = norm([ax * .8, ay * .8, -.45]); rv.add(rivet(add(hc, [m[0] * cr, m[1] * cr * .95, m[2] * cr * 1.2]), m, .28)); }
    // outer pincer (fixed) and inner jaw (moves), both curving towards each other
    P('claw_tip_' + n, 'claw_' + n, C.slate, [s * 8.4, 4.3, -10.6]).add(horn(bez([s * 8.1, 4.5, -10.4], [s * 10.8, 5.2, -13.0], [s * 9.0, 4.6, -15.6], [s * 6.2, 3.3, -14.8], 6), 1.7, .24, 7));
    P('claw_jaw_' + n, 'claw_' + n, C.slate, [s * 5.8, 3.1, -10.6]).add(horn(bez([s * 5.9, 3.2, -10.4], [s * 3.6, 1.7, -12.0], [s * 3.8, 1.2, -13.9], [s * 5.9, 1.9, -14.6], 5), 1.3, .24, 7));
  }

  /* ---- eight walking legs ---- */
  const LZ = [-1.6, 1.0, 3.6, 6.0];
  for (const s of [-1, 1]) for (let i = 0; i < 4; i++) { const n = (i ? (i + 1) + '_' : '') + (s < 0 ? 'L' : 'R');
    const z = LZ[i], dz = (i - 1.35) * 1.25 + (rand() - .5) * .12, hip = [s * 5.6, 6.4, z], knee = [s * 10.3, 8.1, z + dz * 1.5], ank = [s * 9.7, 3.4, z + dz * 2.1], tip = [s * D.legX, 0, z + dz * 2.7];
    P('leg_' + n, 'body', C.gold, hip).add(limb(hip, knee, 1.55, 1.55, .4));
    P('leg_joint_' + n, 'leg_' + n, C.copper, knee).add(cyl(1.15, 1.15, 1.75, 9), knee, [X, 0, 0]);
    P('shin_' + n, 'leg_' + n, C.goldLight, knee).add(limb(knee, ank, 1.45, 1.45, .36, 1.2));
    P('foot_' + n, 'shin_' + n, C.copper, ank).add(horn([ank, add(mul(add(ank, tip), .5), [s * .25, .25, 0]), tip], 1.0, .28, 7));
  }

  /* ---- segmented tail with the caged lantern, the defining feature ---- */
  const TP = [[0, 11.0, 6.6], [0, 13.9, 9.3], [0, 17.3, 10.4], [0, 20.8, 10.0], [0, 23.9, 8.6], [0, 26.0, 6.4], [0, 26.8, 3.6]];
  for (let i = 0; i < 6; i++) { const a = TP[i], b = TP[i + 1], v = sub(b, a), L = len(v), ang = Math.atan2(v[2], v[1]), m = mul(add(a, b), .5), r = 2.25 - i * .15;
    const parent = i ? 'tail_' + i : 'body';
    P('tail_' + (i + 1), parent, i % 2 ? C.goldLight : C.gold, a).add(lathe([[r * .62, -L * .52], [r, -L * .3], [r * 1.04, L * .2], [r * .72, L * .46]], 9), m, [ang, 0, 0]);
    P('tail_joint_' + (i + 1), 'tail_' + (i + 1), C.copper, a).add(cyl(r * .86, r * .86, .7, 10), a, [ang, 0, 0]);
    const rv = P('tail_rivets_' + (i + 1), 'tail_' + (i + 1), C.rivet, m);
    for (const s of [-1, 1]) rv.add(rivet([s * r, m[1], m[2]], [s, 0, 0], .26));
  }
  const OC = [0, 26.9, 1.55], or = D.orbR;
  P('tail_socket', 'tail_6', C.brass, [0, 26.8, 3.6]).add(cyl(1.0, 1.55, 1.3, 12), [0, 26.8, 3.75], [-X, 0, 0]);
  P('weak_core_2', 'tail_socket', G0.core, OC, true).add(sphereish(or - .18, or - .18, or - .18, 12, 8), OC); smooth.push(['weak_core_2', OC]);
  const cage = P('tail_cage', 'tail_socket', C.brass, OC);
  for (let k = 0; k < 6; k++) { const a = k * Math.PI / 3 + Math.PI / 6;
    cage.add(horn(Array.from({ length: 6 }, (_, j) => { const la = (-80 + j * 160 / 5) * DEG; return [OC[0] + Math.cos(a) * Math.cos(la) * or, OC[1] + Math.sin(la) * or, OC[2] + Math.sin(a) * Math.cos(la) * or]; }), .2, .2, 4)); }
  cage.add(washerY(or - .16, or + .26, .42, 14, 1), OC);
  P('tail_cap', 'tail_cage', C.gold, [0, OC[1] + or, OC[2]]).add(cyl(1.15, .85, .7, 12), [0, OC[1] + or + .05, OC[2]]).add(cyl(1.2, 1.2, .5, 12), [0, OC[1] - or + .05, OC[2]]).add(sphereish(.55, .55, .55, 8, 5), [0, OC[1] + or + .75, OC[2]]);

  /* ---- two exhaust pipes at the back of the shell ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', a = [s * 3.6, 11.8, 5.2], b = [s * 4.5, 13.6, 7.6], c = [s * 4.7, 15.0, 8.1];
    P('exhaust_pipe_' + n, 'body', C.copper, a).add(horn([a, b, c], .72, .72, 8));
    P('exhaust_rim_' + n, 'exhaust_pipe_' + n, C.brown, c).add(washerY(.55, 1.02, .55, 9, 1), c);
  }

  for (const [n, c] of smooth) map[n].smooth = c;

  // pull claws back and the tail in, so the depth fit stays near 1 and round things stay round
  const slide = (re, dz) => { const mv = v => [v[0], v[1], v[2] + dz]; for (const p of parts) if (re.test(p.name)) { p.tris = p.tris.map(t => t.map(mv)); p.pivot = mv(p.pivot); if (p.smooth) p.smooth = mv(p.smooth); } };
  slide(/^(arm|claw|forearm)/, 1.5); slide(/^(tail_[1-6]$|tail_joint|tail_rivets)/, -.5); slide(/^(tail_socket|tail_cage|tail_cap|weak_core_2)/, -.5);

  /* ---- fit to the target box: factors stay near 1, footprint centred, feet on Y 0 ---- */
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
const ROOT = 'Titan16_SandSkorpion';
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
const CONDITION = { damage1: { off: [7], hatch: 0 }, damage2: { off: [7, 1], hatch: 0 }, damage3: { off: [7, 1, 4, 5], hatch: .3 },
  damage4: { off: [7, 1, 4, 5, 2, 6], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [1, 4, 6], hatch: 1 } };
// rest heights of the armour pivots, so a dropped plate can fall to the floor (filled by build)
const REST = {};
// where a lost plate flies: [sideways, front or back]
const FALL = { 1: [-1, -.6], 2: [1, -.6], 3: [-1, .6], 4: [1, .6], 5: [-1, 0], 6: [1, 0], 7: [0, -1], 8: [0, 1] };
const LEGS = []; for (const s of [-1, 1]) for (let i = 0; i < 4; i++) LEGS.push([(i ? (i + 1) + '_' : '') + (s < 0 ? 'L' : 'R'), s, i]);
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
  let lid = 0, wide = 0, look = [0, 0], glow = 0, gear = 0;
  const squash = k => Sc('body', 1 + .05 * k, 1 - .07 * k, 1 + .05 * k);
  // tail(x, y): every segment turns a little, so the whole tail curls (x below 0 = towards the front)
  const tail = (x, y, wave, ph) => { for (let i = 1; i <= 6; i++) R('tail_' + i, x + (wave || 0) * Math.sin((ph || 0) - i * .8), y || 0, 0); };
  // splay lifts the leg tips when the body sinks, so feet do not go through the floor
  const splay = k => LEGS.forEach(([n, s]) => { R('leg_' + n, 0, 0, s * .42 * k); R('shin_' + n, 0, 0, s * .22 * k); });
  // claws: lift = up, spread = outwards, open = jaw gap
  const claw = (n, s, lift, spread, open) => { R('arm_' + n, lift, -s * spread, 0); R('forearm_' + n, lift * .5, 0, 0); R('claw_jaw_' + n, 0, s * open, 0); };
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Mv('body', 0, .32 * b * bo, 0); R('head', .03 * Math.sin(u * W - .9), .07 * Math.sin(u * W), 0);
    tail(.012 * Math.sin(u * W - .6), .02 * Math.sin(u * W), .025, u * W);
    both((n, s) => { claw(n, s, .04 * Math.sin(u * W - 1), .02 * b, .1 + .3 * bump(.55 + s * .08, .62 + s * .08, .7 + s * .08, u)); R('eye_stalk_' + n, .07 * Math.sin(u * W * 2 + s), 0, .06 * Math.sin(u * W + s * 2)); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.2 * Math.sin(u * W), .1 * Math.sin(u * W * 2)];
    glow = .04 * Math.sin(u * W * 2); gear = u * W / 12;
  } else if (state === 'walk') { // heavy tetrapod gait: four legs carry while four swing
    Mv('body', Math.sin(u * W) * .3, Math.abs(Math.sin(u * W)) * .55 * bo - .25, 0); R('body', 0, Math.sin(u * W) * .045, Math.sin(u * W) * .025);
    LEGS.forEach(([n, s, i]) => { const ph = u * W + ((i + (s > 0 ? 1 : 0)) % 2) * Math.PI, up = Math.max(0, Math.cos(ph));
      R('leg_' + n, 0, s * .24 * Math.sin(ph), s * .28 * up); R('shin_' + n, 0, 0, -s * .1 * up); });
    R('head', .02 * Math.sin(u * W * 2), -Math.sin(u * W - .5) * .06, 0); tail(0, Math.sin(u * W - 1) * .045, .045, u * W * 2);
    both((n, s) => { claw(n, s, .1 * Math.sin(u * W + s), 0, .12); R('eye_stalk_' + n, .1 * Math.sin(u * W * 2 - 1), 0, 0); }); gear = u * W / 6;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); Mv('body', 0, h * 1.5 * bo - j * .5, 0); R('head', .12 * h * ov); tail(-.05 * h, 0);
    both((n, s) => { claw(n, s, .45 * h, .12 * h, .7 * h); R('eye_stalk_' + n, -.3 * h * ov, 0, -s * .1 * h); }); wide = .25 * h; lid = -.6 * h; splay(-.2 * h);
  } else if (state === 'attack') { // rear up with both claws high, then stomp them into the ground
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.05, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.45, 2.3, T));
    Mv('body', Math.sin(T * 40) * .1 * wind, 1.5 * wind * an - 1.7 * slam, 1.0 * wind - 1.0 * slam);
    R('body', .24 * wind * an - .15 * slam * ov); R('head', .1 * wind - .12 * slam); squash(-.4 * wind + 1.1 * bump(1.1, 1.2, 1.6, T));
    both((n, s) => claw(n, s, .85 * wind * an + .3 * slam, .3 * wind - .12 * slam, .8 * wind));
    tail(.1 * wind - .08 * slam, 0); splay(.95 * slam); glow = .3 * wind; lid = .45 * (wind + slam); gear = sm(0, 1.2, T) * 4;
  } else if (state === 'attack2') { // tail sting over the head, a very different shape from the stomp
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.0, T)), sting = sm(.85, 1.1, T) * (1 - sm(1.5, 2.5, T));
    tail(.13 * wind * an - .2 * sting * ov, .03 * Math.sin(T * 30) * wind);
    Mv('body', 0, -.8 * wind, .9 * wind - 1.4 * sting); R('body', .08 * wind - .2 * sting); R('head', -.1 * sting);
    both((n, s) => claw(n, s, .25 * wind + .24 * sting, .35 * sting, .6 * sting)); splay(.45 * wind + .4 * sting); glow = .35 * (wind + sting); lid = .4 * (wind + sting); gear = sm(0, 2, T) * 5;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    Mv('body', j * .35, 0, k * 1.1); R('body', k * .1, 0, j * .06); R('head', k * .2 * ov, 0, j * .12); tail(k * .05 * ov, j * .05);
    squash(j * .8); lid = k; splay(.4 * k); both((n, s) => R('eye_stalk_' + n, .4 * k, 0, s * .25 * j));
  } else if (state === 'stun') {
    R('head', .06 * Math.sin(u * W), 0, .14 * Math.cos(u * W)); R('body', .02 * Math.cos(u * W), 0, .045 * Math.sin(u * W)); Mv('body', 0, -.4 + .2 * Math.sin(u * W * 2), 0);
    tail(.02 * Math.sin(u * W), .07 * Math.cos(u * W)); both((n, s) => R('eye_stalk_' + n, .25 * Math.sin(u * W * 2 + s), 0, .25 * Math.cos(u * W * 2 + s))); lid = .5; look = [.2 * Math.cos(u * W * 2), .14 * Math.sin(u * W * 2)]; splay(.3);
  } else if (state === 'stunned') {
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    Mv('body', 0, -3.0 * k, 0); R('body', -.05 * k, 0, .07 * k); R('head', -.15 * k, 0, .1 * Math.sin(T * 3) * k); splay(k);
    tail(-.1 * k, .02 * k); both((n, s) => { claw(n, s, .3 * k, .2 * k, .4 * k); R('eye_stalk_' + n, .5 * k, 0, s * .4 * k); }); lid = .65 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    Mv('body', Math.sin(T * 47) * .3 * shake, -3.7 * fall + bnc * 1.1, 0); Sc('body', 1 + .05 * shake, 1 + .05 * shake, 1 + .05 * shake);
    R('body', 0, 0, .06 * fall); R('head', -.16 * fall, .2 * fall, .25 * fall); splay(1.45 * fall); tail(-.2 * fall, .07 * fall);
    both((n, s) => { claw(n, s, .34 * fall, .35 * fall, .7 * fall); R('hatch_door_' + n, 0, -s * 1.7 * fall, 0); R('eye_stalk_' + n, .5 * fall, 0, s * .6 * fall); });
    lid = sm(.9, 1.5, T); glow = .35 * shake;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T);
  } else if (state === 'victory') { // two hops, claws snapping, tail waving
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .8); Mv('body', 0, h * 2.2 * bo - dip * .5, 0); R('body', 0, Math.sin(T * 5) * .18 * up, Math.sin(T * 7) * .06 * up);
    both((n, s) => claw(n, s, .7 * up, .2 * up, .5 * up * (1 + Math.sin(T * 14)))); tail(0, Math.sin(T * 8) * .08 * up); splay(-.25 * h + .5 * dip); R('head', .12 * up, 0, .1 * Math.sin(T * 6) * up); lid = .25 * up;
  } else if (state === 'taunt') { // claw clacking, the signature gesture
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 10);
    both((n, s) => claw(n, s, .5 * k, -.12 * k * Math.abs(w), .45 * k * (1 + w))); R('body', .08 * k, .1 * Math.sin(T * 4) * k, 0); tail(-.03 * k, .06 * Math.sin(T * 6) * k); R('head', .1 * k, -.12 * Math.sin(T * 5) * k, 0); lid = .3 * k; gear = T * 2 * k;
  } else if (state === 'entrance') { // digs out of the sand, then roars
    const up = sm(0, 1.6, T), roar = bump(1.7, 2.2, 3.3, T), sh = Math.sin(T * 40) * roar;
    Mv(ROOT, Math.sin(T * 33) * .2 * (1 - up), -14 * (1 - up), 0); R('body', .2 * roar); R('head', .2 * roar + sh * .02);
    both((n, s) => { claw(n, s, .6 * roar * ov, .25 * roar, .8 * roar); R('exhaust_pipe_' + n, 0, 0, s * .1 * sh); R('eye_stalk_' + n, -.25 * roar, 0, 0); });
    tail(-.06 * roar + .1 * (1 - up), sh * .02); squash(.8 * bump(1.5, 1.7, 2.1, T)); lid = 1 - sm(1.2, 1.6, T); wide = .2 * roar; glow = .3 * roar;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 2 : 1;
    squash(.7 * bump(0, .35, .8, T)); Mv('body', sh * .09 * fast, .9 * k, 0); R('body', .1 * k, sh * .03 * fast, 0); R('head', .14 * k, sh * .05, 0);
    both((n, s) => { claw(n, s, .45 * k, .25 * k, .7 * k); R('exhaust_pipe_' + n, 0, 0, s * .16 * sh); }); tail(-.08 * k * (fast - .5), sh * .03 * fast); lid = .4 * k; glow = .3 * k * fast; gear = sm(0, S.d, T) * 6 * fast;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .03 * lv, 0, j * .05); R('head', k * .06 * lv, 0, j * .08); Mv('body', j * .3, -k * .25 * lv, 0); splay(k * .17 * lv); tail(-k * .012 * lv, j * .03); lid = .2 * lv * k;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i;
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, d = FALL[i], gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, d[0] * 3.2 * k, -((REST[n] || 10) - 1) * k * k * .9 + Math.sin(k * Math.PI) * 2.5, d[1] * 3.2 * k); R(n, d[1] * 1.8 * k, d[0] * k, -d[0] * 2.0 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, 1.8 * c.hatch * f, 0); R('hatch_door_R', 0, -1.8 * c.hatch * f, 0);
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', 0, 0, .05 * w); Mv('body', 0, state === 'damage5' ? 0 : -1.1 * w, 0); splay(.6 * w); R('head', -.06 * w, 0, -.1 * w); R('arm_L', .16 * w, 0, 0); R('arm_R', .1 * w, 0, 0); tail(-.025 * w, .012 * w); lid += .35 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  R('core_gear', 0, gear, 0);
  for (const n of ['weak_core_1', 'weak_core_3', 'claw_core_L', 'claw_core_R']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  Sc('weak_core_2', 1 + glow * .2, 1 + glow * .2, 1 + glow * .2); // the lantern must stay inside its cage
  const shut = Math.max(0, Math.min(1, lid)), open = Math.max(.1, 1 - shut * .9);
  both(n => { Sc('eye_' + n, 1 + wide * .4, (1 + wide) * open, 1 + wide * .4); Mv('eyelid_' + n, 0, -shut * 1.9 + Math.max(0, -lid) * .5, -shut * .1); Mv('eye_pupil_' + n, look[0], look[1], 0); });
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
  T('Bounding box within 2 percent of the target size', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs; target ' + spec.size.join(' x '));
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const eye = world(names.indexOf('eye_L'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -1, 'eyes at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part (checked by distance only)');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const sil = Math.max(model.map.body.triCount, model.map.head.triCount);
  const big = model.parts.filter(p => /rivets|decal|shine|knob|mouth|brow/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name + ' ' + p.triCount).join(' ') || 'every decor part is under ' + sil);
  T('One material per part, indexed', oneMat && indexed && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White material, colour in COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'all white, all with COLOR_0');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  const dropped = model.parts.reduce((s, p) => s + p.degenerate, 0);
  T('No NaN, no degenerate triangles', !nan && !dropped, 'NaN ' + nan + ', dropped ' + dropped);
  let sym = 0, pairs = 0, worst = ''; for (const p of model.parts) if (/_L$/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
    const d = Math.max(Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); if (d > sym) { sym = d; worst = p.name; } }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs (' + worst + ') over ' + pairs + ' pairs');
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
