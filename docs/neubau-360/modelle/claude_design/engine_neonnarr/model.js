/* NeonNarr engine: spec, geometry kit, builder, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan15_NeonNarr', name: 'NeonNarr', type: 'TITAN', seed: 15,
  // width and height as briefed; depth follows the reference side view (brief guide value 24)
  size: [24, 30, 12], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0', mouth: 'FF7A1A' },
  palette: { pink: 'D93F8C', pinkLight: 'EC62A8', purple: '8A44B8', gold: 'F2BC3A', goldDark: 'BD8426', copper: 'B4672F',
             cream: 'F6E6BE', dark: '4A3236', leather: '7C4A2C', teal: '35A6C4', iris: '2887C4', pupil: '1D2340', white: 'FFFFFF', rivet: 'FFE08A' },
  dims: { headY: 21.1, headR: 3.6, eyeX: 1.35, bellX: 6.6, bellY: 22.3, handX: 10.0, legX: 2.9 },
  personality: { speed: .9, bounce: .9, anticipation: 1.2, overshoot: .8 },
  sound: { hum: 52, clonk: 180, whine: 240 }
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
  if (!taperTop && Math.max(w, h, d) < 1.2) return box(w, h, d);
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
  if (n > 8) n = Math.max(8, Math.round(n * .8));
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


function washerY(r0, r1, h, n, zs) { return washer(r0, r1, h, n).map(t => t.map(v => [v[0], v[2], v[1] * (zs || 1)])).map(t => [t[0], t[2], t[1]]); }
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
function lathe(profile, seg, zs) { // profile: [radius, y] from bottom to top, closed with caps
  const T = [], V = (i, k) => { const a = i / seg * Math.PI * 2; return [Math.cos(a) * profile[k][0], profile[k][1], Math.sin(a) * profile[k][0] * (zs || 1)]; };
  const top = profile.length - 1;
  for (let k = 0; k < top; k++) { const c = [0, (profile[k][1] + profile[k + 1][1]) / 2, 0];
    for (let i = 0; i < seg; i++) T.push(...orient(quad(V(i, k), V(i + 1, k), V(i + 1, k + 1), V(i, k + 1)), c)); }
  for (const [k, s] of [[0, 1], [top, -1]]) for (let i = 0; i < seg; i++)
    T.push(...orient([[[0, profile[k][1], 0], V(i, k), V(i + 1, k)]], [0, profile[k][1] + s, 0]));
  return T;
}
function prism(pts, z0, z1) { // convex polygon in XY, extruded along Z
  const T = [], n = pts.length, F = pts.map(p => [p[0], p[1], z0]), B = pts.map(p => [p[0], p[1], z1]);
  for (let i = 1; i < n - 1; i++) T.push([F[0], F[i], F[i + 1]], [B[0], B[i], B[i + 1]]);
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...quad(F[i], F[j], B[j], B[i])); }
  const c = pts.reduce((s, p) => [s[0] + p[0] / n, s[1] + p[1] / n], [0, 0]);
  return orient(T, [c[0], c[1], (z0 + z1) / 2]);
}
function ribbon(path, w, th) { // flat band following a path, widths across X
  const T = [], R = path.map(p => [[p[0] - w / 2, p[1], p[2] - th / 2], [p[0] + w / 2, p[1], p[2] - th / 2], [p[0] + w / 2, p[1], p[2] + th / 2], [p[0] - w / 2, p[1], p[2] + th / 2]]);
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < 4; k++) { const l = (k + 1) % 4; T.push(...orient(quad(R[i][k], R[i][l], R[i + 1][l], R[i + 1][k]), c)); } }
  T.push(...orient(quad(...R[0]), path[1]), ...orient(quad(...R[path.length - 1]), path[path.length - 2]));
  return T;
}
function bez(a, b, c, d, n) { return Array.from({ length: n + 1 }, (_, i) => { const t = i / n, u = 1 - t;
  return [0, 1, 2].map(k => u * u * u * a[k] + 3 * u * u * t * b[k] + 3 * u * t * t * c[k] + t * t * t * d[k]); }); }

/* ---------- builder ----------
   Reference mapping: front view of ref_01, 1 stud = 14.7 px, feet line = Y 0. Screen right is -X. */
function ringAt(c, dir, r0, r1, h, n) { // washer whose axis follows dir
  const d = norm(dir), u = norm(cross(d, Math.abs(d[2]) < .9 ? [0, 0, 1] : [1, 0, 0])), v = cross(d, u);
  return washer(r0, r1, h, n).map(t => t.map(p => add(c, add(add(mul(u, p[0]), mul(v, p[1])), mul(d, p[2])))));
}
function cylAt(a, b, r0, r1, n) { // cylinder from point a (radius r0) to point b (radius r1)
  const d = norm(sub(b, a)), u = norm(cross(d, Math.abs(d[2]) < .9 ? [0, 0, 1] : [1, 0, 0])), v = cross(d, u), m = mul(add(a, b), .5), L = len(sub(b, a));
  const T = cyl(r0, r1, L, n).map(t => t.map(p => add(m, add(add(mul(u, p[0]), mul(d, p[1])), mul(v, p[2])))));
  return orient(T, m);
}
function horn(path, r0, r1, n) { // tube that tapers from r0 to r1
  const T = [], N = path.length - 1, rings = path.map((p, i) => { const d = norm(sub(path[Math.min(i + 1, N)], path[Math.max(i - 1, 0)])), r = r0 + (r1 - r0) * i / N;
    const u = norm(cross(d, [0, 0, 1])), v = cross(d, u);
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * r), mul(v, Math.sin(a) * r))); }); });
  for (let i = 0; i < N; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [N, N - 1]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q]));
  return T;
}

function build(spec) {
  const C = spec.palette, G0 = spec.glow, D = spec.dims, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // face towards -Z
  const back = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [X, 0, 0]))); // face towards +Z
  const jit = () => (rand() - .5) * .08;
  const stud = (p, q, n, r) => p.add(rivet([q[0] + jit(), q[1] + jit(), q[2]], n, r));

  /* ---- torso ---- */
  const body = P('body', null, C.pink, [0, 10.8, 0]);
  body.add(lathe([[1.9, 8.9], [2.9, 9.8], [3.05, 11.0], [2.65, 12.4], [3.15, 13.6], [3.75, 15.4], [3.5, 16.5], [1.7, 17.3]], 14, .72));
  P('collar', 'body', C.gold, [0, 17.1, 0]).add(washerY(1.3, 2.75, .55, 12, .82), [0, 17.05, 0]);
  P('belt', 'body', C.leather, [0, 12.3, 0]).add(washerY(2.6, 3.25, .95, 14, .76), [0, 12.3, 0]);
  P('belt_gear', 'belt', C.gold, [0, 12.3, -2.5]).add(gear(1.8, 1.4, .5, 9), [0, 12.3, -2.65]);
  P('weak_core_1', 'belt_gear', G0.core, [0, 12.3, -2.9], true).add(disc(1.0, .75, .55, 14), [0, 12.3, -3.0]);
  P('armor_plate_8', 'body', C.purple, [0, 10.2, 0]).add(lathe([[2.05, 8.75], [3.0, 9.75], [3.2, 11.0], [2.95, 11.85]], 14, .76));
  const hips = P('neon_hips', 'armor_plate_8', G0.core, [0, 10.2, -2.2], true);
  for (const s of [-1, 1]) hips.add(tube([[s * 2.75, 11.75, -1.45], [s * 2.35, 10.5, -1.85], [s * 1.55, 9.45, -1.85], [s * .5, 8.95, -1.6]], .16, 4));
  /* belly hatch */
  P('hatch_gears', 'body', C.copper, [0, 14.1, -2.3]).add(gear(.95, .7, .2, 6), [-.75, 14.3, -2.45]).add(gear(.7, .5, .2, 6), [.8, 13.8, -2.45]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const door = P('hatch_door_' + n, 'body', C.gold, [s * 1.95, 14.1, -2.7]);
    door.add(bev(1.9, 1.9, .35, .15), [s * .98, 14.1, -2.83]);
    P('hatch_slats_' + n, 'hatch_door_' + n, C.goldDark, [s * 1.0, 14.1, -3.0]).add(box(1.5, .18, .16), [s * .98, 14.55, -3.06]).add(box(1.5, .18, .16), [s * .98, 13.65, -3.06]);
  }
  /* chest plates with small gears */
  for (const s of [-1, 1]) { const i = s < 0 ? 3 : 4, n = s < 0 ? 'L' : 'R';
    const pl = P('armor_plate_' + i, 'body', C.pinkLight, [s * 1.7, 15.9, -2.6]);
    pl.add(bev(2.7, 1.9, .7, .3), [s * 1.65, 15.85, -2.65], [0, -s * .22, 0]);
    P('chest_gear_' + n, 'armor_plate_' + i, C.gold, [s * 1.9, 16.0, -3.1]).add(gear(.62, .46, .3, 6), [s * 1.9, 16.0, -3.1]);
  }
  const nt = P('neon_torso', 'body', G0.core, [0, 15, -2.6], true);
  for (const s of [-1, 1]) nt.add(tube([[s * .35, 16.7, -2.95], [s * .45, 15.2, -3.0], [s * 1.5, 14.95, -3.02], [s * 2.75, 15.2, -2.6], [s * 3.45, 15.9, -1.6]], .15, 4));
  const br = P('body_rivets', 'body', C.rivet, [0, 14, -2.5]);
  for (const s of [-1, 1]) { stud(br, [s * 2.6, 13.4, -1.75], norm([s * .6, 0, -.8]), .2); stud(br, [s * 2.55, 11.0, -2.05], norm([s * .55, 0, -.8]), .2); stud(br, [s * 1.2, 9.9, -2.3], norm([s * .3, 0, -1]), .2); }
  /* back: gear with the second core, neon seam, exhaust pipes */
  P('back_gear', 'body', C.gold, [0, 14.7, 2.6]).add(gear(1.65, 1.3, .5, 8), [0, 14.7, 2.75]);
  P('weak_core_2', 'back_gear', G0.core, [0, 14.7, 3.0], true).add(back(.95, .7, .55, 14), [0, 14.7, 3.1]);
  P('neon_back', 'body', G0.core, [0, 13, 2.3], true).add(tube([[-3.2, 15.8, 1.55], [-2.2, 13.4, 2.0], [0, 12.95, 2.3], [2.2, 13.4, 2.0], [3.2, 15.8, 1.55]], .15, 4));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const pipe = P('exhaust_pipe_' + n, 'body', C.copper, [s * 1.7, 15.8, 2.2]);
    pipe.add(tube([[s * 1.7, 15.2, 2.0], [s * 2.3, 15.8, 3.5], [s * 2.55, 16.9, 4.1], [s * 2.6, 18.3, 4.2]], .6, 6)).add(cyl(.88, .88, .5, 8), [s * 2.6, 18.4, 4.2]);
  }

  /* ---- neck, head, face ---- */
  const HY = D.headY, HR = D.headR, hc = [0, HY, 0];
  P('neck', 'body', C.dark, [0, 17.2, 0]).add(cyl(1.15, 1.05, 1.6, 10), [0, 17.9, 0]).add(cyl(1.5, 1.5, .28, 8), [0, 17.55, 0]).add(cyl(1.42, 1.42, .28, 8), [0, 18.1, 0]);
  P('head', 'neck', C.pink, [0, 18.3, 0]).add(sphereish(HR, HR * .96, HR * .93, 14, 7, -1, .75), hc);
  P('head_nape', 'head', C.purple, hc).add(sphereish(HR * 1.025, HR * .99, HR * .955, 14, 3, -.86, -.3).filter(t => (t[0][2] + t[1][2] + t[2][2]) / 3 > -.4), hc);
  P('neon_nape', 'head', G0.core, [0, HY - 1, HR * .93], true).add(tube(Array.from({ length: 7 }, (_, i) => { const a = (i - 3) * .42; return [Math.sin(a) * HR * .985, HY - .95 - Math.cos(a) * .45, Math.cos(a) * HR * .92]; }), .17, 4));
  const FY = HY - .25, FZ = -2.6;
  P('face_plate', 'head', C.cream, [0, FY, FZ]).add(sphereish(3.05, 2.65, 1.42, 16, 7), [0, FY, FZ]);
  const ez = -4.08, ey = HY + .22;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * D.eyeX;
    P('eye_ring_' + n, 'head', C.dark, [ex, ey, ez]).add(washer(.98, 1.14, .42, 12), [ex, ey, ez + .08]);
    P('eye_' + n, 'head', G0.eye, [ex, ey, ez], true).add(disc(1.02, .96, .42, 16), [ex, ey, ez + .05]);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [ex, ey, ez - .25]).add(disc(.82, .76, .2, 14), [ex, ey - .03, ez - .2]);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .38]).add(disc(.5, .44, .18, 12), [ex, ey - .06, ez - .34]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .48]).add(disc(.23, .2, .16, 8), [ex - s * .26, ey + .26, ez - .45]);
    P('eyelid_' + n, 'head', C.gold, [ex, ey + 1.25, ez]).add(tube([[ex - .8, ey + 1.12, ez + .2], [ex, ey + 1.42, ez + .06], [ex + .8, ey + 1.12, ez + .2]], .17, 5));
  }
  const smile = (w, h, y0, z, n) => { const pts = []; for (let i = 0; i <= n; i++) { const a = Math.PI + i / n * Math.PI; pts.push([Math.cos(a) * w, y0 + Math.sin(a) * h]); } return prism(pts, z - .18, z + .18); };
  P('mouth', 'face_plate', C.pupil, [0, HY - 1.35, -3.9]).add(smile(1.45, 1.25, HY - 1.3, -3.88, 10));
  P('inner_mouth', 'mouth', G0.mouth, [0, HY - 2.2, -4.0], true).add(smile(.75, .42, HY - 1.95, -4.02, 6));
  P('nose', 'face_plate', C.goldDark, [0, HY - .7, -4.0]).add(sphereish(.34, .3, .3, 6, 3), [0, HY - .7, -4.0]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('ear_' + n, 'head', C.gold, [s * HR, HY - .2, 0]).add(gear(1.25, .98, .55, 8), [s * (HR + .18), HY - .25, 0], [0, X, 0]).add(cylAt([s * (HR + .1), HY - .25, 0], [s * (HR + .75), HY - .25, 0], .75, .65, 8));
    P('ear_lamp_' + n, 'ear_' + n, G0.core, [s * (HR + .75), HY - .25, 0], true).add(cylAt([s * (HR + .65), HY - .25, 0], [s * (HR + .98), HY - .25, 0], .45, .36, 10));
  }

  /* ---- jester hat ---- */
  P('hat', 'head', C.pink, [0, HY + 2, 0]).add(sphereish(3.85, 3.9, 3.62, 14, 5, .34, .995), [0, HY + .55, 0]);
  P('armor_plate_7', 'hat', C.gold, [0, HY + 2.0, 0]).add(washerY(3.35, 3.98, .85, 18, .93), [0, HY + 1.97, 0])
    .add(prism([[-1.25, HY + 2.3], [0, HY + 1.05], [1.25, HY + 2.3]], -3.98, -3.55));
  const hr = P('hat_rivets', 'armor_plate_7', C.rivet, [0, HY + 2.0, -3.6]);
  for (const a of [-1.05, -.62, .62, 1.05]) { const n = norm([Math.sin(a), 0, -Math.cos(a) * .93]); hr.add(rivet([n[0] * 3.95, HY + 1.97, n[2] * 3.95], n, .2)); }
  P('hat_seam', 'hat', C.purple, [0, HY + 3.4, 0]).add(tube([[0, HY + 2.45, -3.55], [0, HY + 3.7, -2.75], [0, HY + 4.45, -.9]], .22, 4)).add(tube([[0, HY + 4.45, .9], [0, HY + 3.7, 2.75], [0, HY + 2.3, 3.55]], .22, 4));
  P('hat_chimney', 'hat', C.copper, [0, HY + 4.2, 0]).add(cyl(.78, .72, 2.8, 10), [0, HY + 5.7, 0]).add(cyl(1.25, 1.25, .7, 10), [0, HY + 7.2, 0]).add(cyl(1.05, .9, .6, 12), [0, HY + 4.45, 0]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const path = bez([s * 1.5, 24.6, 0], [s * 3.4, 27.9, 1.6], [s * 6.8, 27.8, 1.8], [s * D.bellX, 23.5, .2], 8);
    P('horn_' + n, 'hat', C.purple, path[0]).add(horn(path, 1.9, .65, 8));
    P('horn_cuff_' + n, 'horn_' + n, C.pink, path[0]).add(horn(path.slice(0, 4), 2.0, 1.62, 8));
    const np = path.map((p, i) => [p[0], p[1], p[2] - (1.9 + (.65 - 1.9) * i / 8) * .97 - (i < 4 ? .12 : 0)]);
    P('neon_horn_' + n, 'horn_' + n, G0.core, np[0], true).add(tube(np.slice(1), .17, 4));
    const bx = s * D.bellX, by = D.bellY;
    const bell = P('bell_' + n, 'horn_' + n, C.gold, [bx, 23.5, 0]);
    bell.add(sphereish(1.32, 1.3, 1.32, 10, 6), [bx, by, 0]).add(cyl(1.45, 1.45, .3, 10), [bx, by - .15, 0]).add(cyl(.55, .4, .5, 8), [bx, by + 1.3, 0]);
    P('bell_slit_' + n, 'bell_' + n, C.dark, [bx, by - .8, -1.1]).add(box(.24, .75, .24), [bx, by - .78, -1.08], [.55, 0, 0]).add(disc(.24, .2, .2, 8), [bx, by - .42, -1.3]);
  }

  /* ---- arms, hands, juggling gears ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', i = s < 0 ? 1 : 2;
    const sh = [s * 4.3, 15.9, 0], el = [s * 6.6, 13.3, 0], wr = [s * 9.2, 11.3, -1.2], H = [s * D.handX, 10.15, -1.65];
    const coil = (p, a, b, count, r0, r1) => { for (let k = 0; k < count; k++) { const c = add(a, mul(sub(b, a), (k + .5) / count)), h = mul(norm(sub(b, a)), len(sub(b, a)) / count * .33); p.add(cylAt(sub(c, h), add(c, h), r1, r1, 8)); } };
    const arm = P('arm_' + n, 'body', C.copper, sh); arm.add(sphereish(1.15, 1.15, 1.15, 8, 4), sh).add(cylAt(sh, el, .45, .45, 6)); coil(arm, add(sh, mul(sub(el, sh), .28)), el, 3, .4, .92);
    const pa = P('armor_plate_' + i, 'arm_' + n, C.pink, [s * 4.8, 16.2, 0]);
    pa.add(sphereish(1.95, 1.75, 1.9, 10, 5, -.3, 1), [s * 5.0, 16.15, 0]).add(cyl(2.05, 2.05, .4, 10), [s * 5.0, 15.6, 0]);
    P('shoulder_gear_' + n, 'armor_plate_' + i, C.gold, [s * 5.1, 16.6, -1.75]).add(gear(.72, .54, .35, 6), [s * 5.1, 16.55, -1.8]);
    P('shoulder_lamp_' + n, 'shoulder_gear_' + n, G0.core, [s * 5.1, 16.55, -2.0], true).add(disc(.33, .26, .3, 8), [s * 5.1, 16.55, -2.05]);
    const fo = P('forearm_' + n, 'arm_' + n, C.copper, el); fo.add(sphereish(.8, .8, .8, 6, 4), el).add(cylAt(el, wr, .5, .5, 6));
    const ga = P('armor_plate_' + (i + 4), 'forearm_' + n, C.pink, add(el, mul(sub(wr, el), .2)));
    ga.add(cylAt(add(el, mul(sub(wr, el), .22)), add(el, mul(sub(wr, el), .92)), 1.05, 1.4, 12));
    const cf = P('cuff_' + n, 'armor_plate_' + (i + 4), C.gold, wr);
    for (const [t, r] of [[.26, 1.22], [.9, 1.52]]) { const c = add(el, mul(sub(wr, el), t)), h = mul(norm(sub(wr, el)), .24); cf.add(cylAt(sub(c, h), add(c, h), r, r, 10)); }
    const hand = P('hand_' + n, 'forearm_' + n, C.teal, wr);
    hand.add(sphereish(1.35, 1.0, 1.3, 9, 5), H);
    for (let f = 0; f < 3; f++) hand.add(bev(.62, .62, 1.15, .18), [H[0] + s * (f - 1) * .68, H[1] + .15 + jit(), H[2] - 1.25], [-.35, 0, 0]);
    hand.add(bev(.6, .9, .6, .18), [H[0] - s * 1.3, H[1] + .45, H[2] - .35], [0, 0, s * .4]);
    const g = [s * 10.35, 13.15, -2.0];
    P('juggle_gear_' + n, 'hand_' + n, C.gold, g).add(gear(1.7, 1.32, .65, 8), g);
    P('juggle_core_' + n, 'juggle_gear_' + n, G0.core, g, true).add(disc(.88, .66, .95, 12), g);
  }

  /* ---- spring legs and curled shoes ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.9, 9.3, 0], knee = [s * 2.45, 6.0, 0], ank = [s * D.legX, 2.7, 0];
    const coil = (p, a, b, count) => { for (let k = 0; k < count; k++) { const c = add(a, mul(sub(b, a), (k + .5) / count)), h = mul(norm(sub(b, a)), len(sub(b, a)) / count * .32); p.add(cylAt(sub(c, h), add(c, h), 1.15, 1.15, 8)); } };
    const leg = P('leg_' + n, 'body', C.copper, hip); leg.add(cylAt(hip, knee, .55, .55, 6)); coil(leg, hip, knee, 3);
    P('knee_' + n, 'leg_' + n, C.gold, knee).add(cylAt([knee[0] - 1.15, knee[1], 0], [knee[0] + 1.15, knee[1], 0], .7, .7, 10));
    const shin = P('shin_' + n, 'leg_' + n, C.copper, knee); shin.add(cylAt(knee, ank, .55, .55, 6)); coil(shin, add(knee, mul(sub(ank, knee), .14)), add(knee, mul(sub(ank, knee), .86)), 3);
    P('ankle_cuff_' + n, 'shin_' + n, C.gold, ank).add(cyl(1.3, 1.45, .75, 12), [ank[0], 2.85, 0]);
    const x = ank[0] + s * .15;
    const foot = P('foot_' + n, 'shin_' + n, C.pink, ank);
    foot.add(bev(3.5, 2.05, 4.0, .8, .8), [x, 1.55, -.45]).add(bev(2.5, 1.35, 1.7, .5), [x + s * .2, 1.2, -2.6]);
    P('sole_' + n, 'foot_' + n, C.goldDark, [x, .3, -.6]).add(bev(3.75, .55, 4.5, .2), [x, .275, -.75]).add(bev(2.6, .55, 1.8, .2), [x + s * .2, .275, -2.8]);
    const curl = bez([x + s * .2, 1.25, -2.9], [x + s * 1.1, .2, -5.0], [x + s * 2.7, .9, -5.7], [x + s * 2.35, 2.9, -4.5], 8);
    P('toe_curl_' + n, 'foot_' + n, C.purple, curl[0]).add(horn(curl, 1.0, .3, 6));
    P('toe_bell_' + n, 'toe_curl_' + n, C.gold, curl[8]).add(sphereish(.48, .48, .48, 6, 3), curl[8]);
    P('shoe_cap_' + n, 'foot_' + n, C.purple, [x, 2.2, .7]).add(bev(3.55, 1.05, 1.45, .35), [x, 2.15, .95]);
    const sr = P('shoe_rivets_' + n, 'foot_' + n, C.rivet, [x + s * 1.68, 1.2, -.4]);
    for (const z of [-1.6, -.4, .8]) sr.add(rivet([x + s * 1.68, 1.2, z], [s, 0, 0], .2));
  }
  P('weak_core_3', 'leg_L', G0.core, [-2.45, 6.0, -.9], true).add(disc(.82, .62, .6, 12), [-2.45, 6.0, -1.05]);

  const HS = 1.13, big = v => [v[0] * HS, 18.2 + (v[1] - 18.2) * HS, v[2] * HS];
  const onHead = p => !!p && (p.name === 'head' || onHead(map[p.parent]));
  for (const p of parts) if (onHead(p)) { p.pivot = big(p.pivot); p.tris = p.tris.map(t => t.map(big)); }
  for (const [name, c] of [['head', hc], ['face_plate', [0, FY, FZ]], ['hat', [0, HY + .55, 0]], ['bell_L', [-D.bellX, D.bellY, 0]], ['bell_R', [D.bellX, D.bellY, 0]]]) map[name].smooth = big(c);

  /* ---- fit to the reference box: factors stay near 1, footprint centred, feet on Y 0 ---- */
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
const ROOT = 'Titan15_NeonNarr';
const STATES = {
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 3.2, loop: 1, w: 0, a: 3.2, r: 0 },
  alert: { d: 1.3, w: .25, a: .35, r: .7 }, attack: { d: 2.3, w: .9, a: .25, r: 1.15 }, attack2: { d: 2.5, w: .8, a: .7, r: 1.0 },
  hit: { d: .7, w: .08, a: .2, r: .42 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 }, stunned: { d: 3.0, w: .5, a: 1.8, r: .7 },
  death: { d: 3.2, w: 1.0, a: 1.2, r: 1.0 }, respawn: { d: 1.8, w: .2, a: 1.0, r: .6 }, victory: { d: 2.8, w: .4, a: 1.8, r: .6 },
  taunt: { d: 2.2, w: .4, a: 1.3, r: .5 }, entrance: { d: 3.6, w: 1.0, a: 1.6, r: 1.0 }, phase2: { d: 2.0, w: .5, a: .7, r: .8 },
  phase3: { d: 2.3, w: .6, a: .8, r: .9 }, enrage: { d: 2.2, w: .5, a: 1.2, r: .5 },
  damage1: { d: 1.2, w: .1, a: .6, r: .5 }, damage2: { d: 1.3, w: .1, a: .7, r: .5 }, damage3: { d: 1.4, w: .1, a: .8, r: .5 },
  damage4: { d: 1.5, w: .1, a: .8, r: .6 }, damage5: { d: 2.6, w: .4, a: 1.4, r: .8, hold: 1 }
};
// Lasting condition per damage state and phase: which armour is gone and how far the hatch stands open.
const CONDITION = { damage1: { off: [7], hatch: 0 }, damage2: { off: [7, 8], hatch: 0 }, damage3: { off: [7, 8, 2, 6], hatch: .3 },
  damage4: { off: [7, 8, 2, 6, 3, 5], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [1, 4, 8], hatch: 1 } };
// rest heights of the armour pivots, so a dropped plate can fall to the floor (filled by build)
const REST = {};
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);
const PLATE_SIDE = [0, -1, 1, -1, 1, -1, 1, -1, 1];

// Signs: arm R z = s * angle raises sideways, arm R x = +angle swings forward, body R x = -angle leans forward.
function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const Mv = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  let lid = 0, wide = 0, look = [0, 0], glow = 0, spin = 0, mouth = 1, grin = 1, jingle = 0, phase = T * 3, plant = 1, bodyY = 0;
  const hop = (dx, dy, dz) => { Mv('body', dx, dy, dz || 0); bodyY += dy; };
  const squash = k => { Sc('body', 1 + .04 * k, 1 - .05 * k, 1 + .04 * k); };
  const arm = (n, x, y, z) => R('arm_' + n, x, y, z), fore = (n, x, y, z) => R('forearm_' + n, x, y, z);
  const knees = k => both(n => { R('leg_' + n, k * .55); R('shin_' + n, -k); R('foot_' + n, k * .45); });
  if (state === 'idle') {
    const b = Math.sin(u * W);
    hop(0, .3 * b * bo); R('head', .03 * Math.sin(u * W - .9), .14 * Math.sin(u * W), .05 * Math.sin(u * W * 2 - .4));
    both((n, s) => { arm(n, .05 * Math.sin(u * W - 1), 0, s * .04 * Math.sin(u * W - .7)); Mv('juggle_gear_' + n, 0, .55 * Math.sin(u * W * 2 + (s > 0 ? Math.PI : 0)), 0); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.16 * Math.sin(u * W), .08 * Math.sin(u * W * 2)];
    spin = u * W; jingle = .09; phase = u * W * 2; glow = .05 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // two slow, heavy steps with a dip at each footfall
    const st = Math.abs(Math.sin(u * W));
    hop(Math.sin(u * W) * .55, st * .75 * bo - .45); R('body', -.05, Math.sin(u * W) * .09, -Math.sin(u * W) * .05);
    R('head', .05 - .06 * st, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .7) * .06);
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .38 * Math.sin(ph) + .3 * lift); R('shin_' + n, -.6 * lift); R('foot_' + n, -.18 * Math.sin(ph) + .25 * lift); Mv('leg_' + n, 0, .5 * lift, 0);
      arm(n, -.3 * Math.sin(ph), 0, 0); });
    spin = u * W * 2; jingle = .28; phase = u * W * 2;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); hop(0, h * 1.6 * bo - j * .6); knees(j * .5); plant = 1 - h;
    R('head', -.16 * h * ov); both((n, s) => { arm(n, .2 * h, 0, s * .5 * h); fore(n, .2 * h); });
    wide = .25 * h; lid = -.6 * h; mouth = 1 + .5 * h; grin = 1 - .25 * h; jingle = .3 * h; phase = T * 9; spin = T * 3;
  } else if (state === 'attack') { // both gears high over the head, then a slow heavy slam in front
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.1, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.5, 2.3, T));
    hop(Math.sin(T * 40) * .1 * wind, .9 * wind - 1.4 * slam, -1.2 * slam); R('body', .18 * wind * an - .36 * slam * ov); R('head', -.1 * wind + .18 * slam);
    both((n, s) => { arm(n, .5 * wind + .95 * slam, -s * .2 * slam, s * (1.35 * wind * an - .45 * slam)); fore(n, .25 * wind, 0, s * .5 * wind); });
    knees(.45 * slam + .15 * wind); glow = .35 * wind; lid = .45 * (wind + slam); mouth = 1 + .7 * slam; spin = sm(0, 1.2, T) * W * 4; jingle = .35 * slam; phase = T * 10;
  } else if (state === 'attack2') { // juggle toss: both gears fly out in an arc, cross and come back
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.0, T)), f = sm(.8, 2.0, T), arc = Math.sin(f * Math.PI), follow = bump(.8, 1.05, 2.0, T);
    R('body', .1 * wind - .14 * follow, 0, 0); hop(0, -.6 * wind + .4 * follow);
    both((n, s) => { arm(n, -.45 * wind + .8 * follow, 0, s * .2 * wind); fore(n, .3 * wind + .25 * follow);
      Mv('juggle_gear_' + n, -s * 7 * arc * arc, (s > 0 ? 6 : 3.5) * arc, -(s > 0 ? 13 : 10) * arc); Sc('juggle_gear_' + n, 1 + .45 * arc, 1 + .45 * arc, 1 + .45 * arc); });
    knees(.3 * wind); glow = .3 * wind; lid = .35 * wind; mouth = 1 + .5 * follow; look = [0, .1 * arc]; spin = sm(0, 2.0, T) * W * 6; jingle = .25 * follow; phase = T * 12;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    hop(j * .3, 0, k * .9); R('body', k * .12, 0, j * .06); R('head', k * .22 * ov, 0, j * .16); squash(j * .9);
    both((n, s) => arm(n, -.3 * k, 0, s * .35 * k)); lid = k; mouth = 1 - .6 * k; grin = 1 - .4 * k; jingle = .5 * k; phase = T * 14;
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .22 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); hop(0, -.5 + .15 * Math.sin(u * W * 2)); knees(.25);
    both((n, s) => arm(n, .1 * Math.sin(u * W), 0, -s * .3)); lid = .5; look = [.16 * Math.cos(u * W * 2), .12 * Math.sin(u * W * 2)]; mouth = .5; jingle = .2; phase = u * W; spin = u * W;
  } else if (state === 'stunned') { // sits down, head hanging
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    hop(0, -3.4 * k, 0); R('body', -.14 * k, 0, .08 * k); R('head', -.3 * k, 0, .2 * Math.sin(T * 3) * k); knees(1.15 * k);
    both((n, s) => { arm(n, .2 * k, 0, -s * .55 * k); fore(n, .2 * k); }); lid = .65 * k; mouth = 1 - .7 * k; grin = 1 - .4 * k; jingle = .15 * k; phase = T * 3;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    hop(Math.sin(T * 47) * .3 * shake, -6.4 * fall + bnc * 1.2); Sc('body', 1 + .05 * shake, 1 + .05 * shake, 1 + .05 * shake);
    R('body', -.25 * fall, 0, .12 * fall); R('head', -.3 * fall, .35 * fall, .38 * fall); Mv('head', 0, 1.0 * bnc, 0);
    both((n, s) => { arm(n, .3 * fall, 0, -s * .5 * fall); R('hatch_door_' + n, 0, -s * 1.8 * fall, 0); R('leg_' + n, 1.2 * fall, 0, s * .55 * fall); R('shin_' + n, -1.3 * fall); R('foot_' + n, .5 * fall); });
    plant = 1 - fall; lid = sm(.9, 1.5, T); mouth = 1 - .8 * fall; grin = 1 - .5 * fall; glow = .4 * shake; jingle = .6 * shake; phase = T * 20; spin = sm(0, 1.6, T) * 14;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T); spin = T * 8; jingle = .5 * (1 - sm(1.1, 1.8, T)); phase = T * 14;
  } else if (state === 'victory') { // two hops and one full turn
    const h1 = x => Math.max(0, Math.sin(x * Math.PI)), h = h1(sm(.4, 1.2, T)) + h1(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .8); hop(0, h * 2.6 * bo - dip * .5); plant = 1 - Math.min(1, h); knees(dip * .35); R('body', 0, W * sm(1.35, 2.15, T), 0);
    both((n, s) => { arm(n, .2 * up, 0, s * 1.0 * up); fore(n, 0, 0, s * .5 * up); }); R('head', -.12 * up, 0, .16 * Math.sin(T * 6) * up); lid = .35 * up; mouth = 1 + .5 * up; grin = 1 + .12 * up; jingle = .5 * up; phase = T * 11; spin = T * 8;
  } else if (state === 'taunt') { // bow and shake the bells
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 11);
    R('body', -.25 * k, 0, 0); R('head', .1 * k, .2 * w * k, .28 * w * k); both((n, s) => { arm(n, -.2 * k, 0, s * .65 * k); fore(n, 0, 0, -s * .3 * w * k); });
    knees(.2 * k); lid = .4 * k; grin = 1 + .1 * k; jingle = .7 * k; phase = T * 13; spin = T * 6;
  } else if (state === 'entrance') { // drops from the sky, lands deep, then spreads the gears
    const down = sm(0, 1.3, T), land = bump(1.25, 1.5, 2.1, T), show = bump(1.8, 2.3, 3.4, T), sh = Math.sin(T * 40) * show;
    hop(sh * .08, 14 * (1 - down * down) - 1.6 * land); plant = sm(1.2, 1.35, T); knees(.8 * land); squash(.9 * land); R('head', .2 * show + sh * .02);
    both((n, s) => { arm(n, .3 * show, 0, s * (.9 * show * ov + .6 * (1 - down))); R('exhaust_pipe_' + n, 0, 0, s * .1 * sh); });
    lid = 1 - sm(.9, 1.3, T); wide = .2 * show; mouth = 1 + .6 * show; glow = .3 * show; jingle = .6 * land + .3 * show; phase = T * 10; spin = sm(0, 3.6, T) * 30;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 2 : 1;
    squash(.8 * bump(0, .35, .8, T)); hop(sh * .08 * fast, .7 * k); R('body', .1 * k, sh * .04 * fast, 0); R('head', .16 * k, sh * .09, 0);
    both((n, s) => { arm(n, .3 * k, 0, s * .85 * k); fore(n, .3 * k); R('exhaust_pipe_' + n, 0, 0, s * .16 * sh); }); lid = .4 * k; mouth = 1 + .7 * k; glow = .3 * k * fast; jingle = .3 * k * fast; phase = T * 14; spin = T * 7 * fast;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .04 * lv, 0, j * .05); R('head', k * .08 * lv, 0, j * .08); hop(j * .25, -k * .25 * lv); lid = .2 * lv * k; mouth = 1 - .2 * lv * k; jingle = .1 * lv * k; phase = T * 10;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i;
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = PLATE_SIDE[i], gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.4 * k, -((REST[n] || 15) - 1) * k * k * .9, -2.0 * k); R(n, 1.8 * k, side * k, side * 2.2 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, 1.9 * c.hatch * f, 0); R('hatch_door_R', 0, -1.9 * c.hatch * f, 0); R('hatch_gears', 0, 0, 0);
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', -.07 * w, 0, .05 * w); R('head', -.1 * w, 0, -.16 * w); arm('R', 0, 0, -.22 * w); lid += .35 * w; grin -= .25 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  both((n, s) => {
    Mv('leg_' + n, 0, -bodyY * plant, 0); // feet stay on the floor while the torso bobs
    R('juggle_gear_' + n, 0, 0, s * spin);
    R('bell_' + n, jingle * Math.sin(phase * 2 - s), 0, jingle * 1.3 * Math.sin(phase * 2 + s * 1.2));
    R('horn_' + n, 0, 0, s * jingle * .22 * Math.sin(phase - .8));
  });
  R('belt_gear', 0, 0, spin * .25); R('back_gear', 0, 0, -spin * .25);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  both(n => { Sc('eye_' + n, 1 + wide * .4, (1 + wide) * open, 1); Mv('eyelid_' + n, 0, -Math.max(0, lid) * 1.0 + Math.max(0, -lid) * .45, 0); Mv('eye_pupil_' + n, look[0], look[1], 0); });
  Sc('mouth', Math.max(.4, grin), Math.max(.15, mouth), 1);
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
  T('Bounding box within 2 percent of the reference box', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs; brief says ' + spec.guideSize.join(' x ') + ', the depth was NOT stretched');
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const eye = world(names.indexOf('eye_L'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -1, 'eyes at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part (checked by distance only)');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const sil = Math.max(model.map.body.triCount, model.map.head.triCount);
  const big = model.parts.filter(p => /rivets|slit|slats|shine|toe_bell/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name + ' ' + p.triCount).join(' ') || 'every decor part is under ' + sil);
  T('One material per part, indexed', oneMat && indexed && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White material, colour in COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'all white, all with COLOR_0');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  const dropped = model.parts.reduce((s, p) => s + p.degenerate, 0);
  T('No NaN, no degenerate triangles', !nan && !dropped, 'NaN ' + nan + ', dropped ' + dropped);
  let sym = 0, pairs = 0, worst = ''; for (const p of model.parts) if (/_L$/.test(p.name) && !/^prop_/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
    const d = Math.max(Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); if (d > sym) { sym = d; worst = p.name; } }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs (' + worst + ') over ' + pairs + ' pairs; all mirrored pairs checked');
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
