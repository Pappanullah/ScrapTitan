/* WolkenKite engine, run A: spec, geometry kit, builder, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan17_WolkenKite', name: 'WolkenKite', type: 'TITAN', seed: 17,
  // width and height as briefed; depth follows the reference side view (brief guide value 24)
  size: [24, 30, 14], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { gold: 'D9A030', goldLight: 'F0C24E', brass: 'B97F25', copper: 'B4582E', rivet: 'FFE08A', dark: '4C3A33',
             cream: 'F4EBD3', creamShade: 'D9D2C4', iris: '2887C4', pupil: '1D2340', white: 'FFFFFF',
             red: 'E8452E', orange: 'FF9B21', yellow: 'F9BE22', green: '4FBE46', blue: '259FD9', pink: 'E2459B', purple: 'A947B4' },
  dims: { kiteY: 20.15, kiteTop: 29.7, kiteBottom: 9.0, kiteHalf: 9.3, basketY: 15.1, basketZ: -3.5, coreDy: -.15,
          headY: 21.0, headZ: -3.3, headR: 3.05, eyeX: 1.18, propX: 10.3, legX: 3.15 },
  personality: { speed: 1, bounce: .8, anticipation: 1.2, overshoot: .7 },
  sound: { hum: 55, clonk: 170, whine: 220 }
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
   Reference mapping: front view of ref_01, 1 studs = 42.7 px of the 3x crop. Screen right is -X. */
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

function build(spec) {
  const C = spec.palette, G0 = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // face towards -Z
  const dot4 = (p, z, x, y, r) => p.add(rivet([x + (rand() - .5) * .06, y + (rand() - .5) * .06, z], [0, 0, z < 0 ? -1 : 1], r));

  const D = spec.dims, KY = D.kiteY, TOP = [0, D.kiteTop], BOT = [0, D.kiteBottom], W = D.kiteHalf;
  const CEN = [0, KY];
  const mid = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t];
  const BZ = D.basketZ, BY = D.basketY;

  /* ---- basket (body) ---- */
  const body = P('body', null, C.brass, [0, BY, BZ]);
  const prof = [[1.9, -3.3], [2.7, -2.9], [3.25, -2.0], [3.55, -.8], [3.6, .4], [3.45, 1.5], [3.25, 2.2]];
  body.add(lathe(prof, 20, .95), [0, BY, BZ]).add(cyl(.5, .5, 2.4, 6), [0, BY, -1.2], [-X, 0, 0]);
  const radAt = y => { for (let i = 0; i < prof.length - 1; i++) if (y <= prof[i + 1][1]) return prof[i][0] + (prof[i + 1][0] - prof[i][0]) * (y - prof[i][1]) / (prof[i + 1][1] - prof[i][1]); return prof[prof.length - 1][0]; };
  const weave = P('basket_weave', 'body', C.goldLight, [0, BY, BZ]);
  [-2.35, -1.55, .15, .95, 1.7].forEach((y, row) => { const r = radAt(y) - .06;
    for (let i = 0; i < 8; i++) { const a = -X + (i - 3.75 + (row % 2) * .5) * .36; // bricks on the visible front half
      if (Math.abs(a + X) < .5 && Math.abs(y) < 1.6) continue; // hidden behind the gear hatch
      weave.add(box(.95, .52, .24), [Math.cos(a) * r, BY + y, BZ + Math.sin(a) * r * .95], [0, -a - X, 0]); } });
  P('basket_hole', 'body', C.dark, [0, BY + 2.2, BZ]).add(lathe([[2.9, -.1], [2.9, .12]], 20, .95), [0, BY + 2.25, BZ]);
  const rim = P('armor_plate_5', 'body', C.gold, [0, BY + 2.6, BZ]);
  rim.add(washerY(2.9, 3.7, .95, 26, .95), [0, BY + 2.65, BZ]);
  P('armor_plate_6', 'body', C.copper, [0, BY - .7, BZ]).add(washerY(3.3, 3.78, .65, 26, .95), [0, BY - .7, BZ]);
  P('armor_plate_8', 'body', C.gold, [0, BY - 3.1, BZ]).add(lathe([[.7, -.75], [1.7, -.45], [2.15, .05], [2.0, .25]], 18, .95), [0, BY - 3.2, BZ]);
  const rr = P('rim_rivets', 'armor_plate_5', C.rivet, [0, BY + 2.6, BZ]);
  for (let i = 0; i < 9; i++) { const a = -X + (i - 4) * .34, n = [Math.cos(a), 0, Math.sin(a) * .95]; rr.add(rivet([n[0] * 3.68, BY + 2.65, BZ + n[2] * 3.68], norm(n), .26)); }

  /* ---- hatch on the front with the chest core ---- */
  const fz = BZ - 3.55, cy = BY + D.coreDy;
  P('hatch_gears', 'body', C.copper, [0, cy, fz + .2]).add(gear(1.25, .95, .25, 10), [0, cy, fz + .22]).add(disc(.45, .45, .2, 8), [0, cy, fz + .05]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const door = P('hatch_door_' + n, 'body', C.gold, [s * 1.9, cy, fz - .2]);
    const teeth = 10, a0 = s < 0 ? X : -X, pt = (r, a) => [s * 0 + Math.cos(a) * r, cy + Math.sin(a) * r];
    for (let i = 0; i < 6; i++) { const a = a0 + i * Math.PI / 6, b = a + Math.PI / 6;
      door.add(prism([pt(1.12, a), pt(1.85, a), pt(1.85, b), pt(1.12, b)], fz - .5, fz + .05)); }
    for (let i = 0; i < teeth / 2; i++) { const a = a0 + (i + .5) * Math.PI / 5;
      door.add(box(.62, .55, .5), [Math.cos(a) * 2.02, cy + Math.sin(a) * 2.02, fz - .22], [0, 0, a - X]); }
    P('hatch_pin_' + n, 'hatch_door_' + n, C.rivet, [s * 1.5, cy, fz - .55]).add(rivet([s * 1.5, cy + .55, fz - .5], [0, 0, -1], .22)).add(rivet([s * 1.5, cy - .55, fz - .5], [0, 0, -1], .22));
  }
  P('weak_core_1', 'body', G0.core, [0, cy, fz - .3], true).add(disc(1.16, .85, .75, 16), [0, cy, fz - .42]);

  /* ---- neck and head ---- */
  const HY = D.headY, HZ = D.headZ, HR = D.headR;
  P('neck', 'body', C.dark, [0, BY + 2.4, HZ]).add(cyl(1.05, .95, 1.3, 10), [0, BY + 3.0, HZ]).add(cyl(1.35, 1.35, .35, 10), [0, BY + 2.6, HZ]);
  P('head', 'neck', C.gold, [0, HY - HR + .2, HZ]).add(sphereish(HR, HR * .97, HR * .93, 20, 10, -.93, .72), [0, HY, HZ]);
  P('armor_plate_7', 'head', C.goldLight, [0, HY + HR * .7, HZ]).add(sphereish(HR, HR * .97, HR * .93, 20, 3, .72, .995), [0, HY, HZ]);
  P('head_trim', 'head', C.copper, [0, HY + HR * .7, HZ]).add(washerY(HR * .66, HR * .74, .3, 20, .93), [0, HY + HR * .7, HZ]).add(bev(.3, 1.2, .25, .06), [0, HY + HR * .83, HZ - HR * .68], [-.75, 0, 0]);
  const fzH = HZ - HR * .93;
  const face = P('face_plate', 'head', C.cream, [0, HY, fzH]);
  face.add(sphereish(2.66, 2.05, 1.2, 18, 9), [0, HY + .02, fzH + .32]);
  P('jaw', 'face_plate', C.creamShade, [0, HY - 1.45, fzH + .4]).add(bev(4.1, 1.05, 1.4, .4, 1.1), [0, HY - 2.02, fzH + .05]);
  P('mouth', 'face_plate', C.pupil, [0, HY - 1.42, fzH - .3]).add(tube([[-1.55, HY - 1.3, fzH - .42], [-.8, HY - 1.48, fzH - .74], [0, HY - 1.55, fzH - .86], [.8, HY - 1.48, fzH - .74], [1.55, HY - 1.3, fzH - .42]], .13, 5));
  const ez = fzH - .86, ey = HY + .12;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * D.eyeX;
    P('eye_ring_' + n, 'head', C.pupil, [ex, ey, ez]).add(washer(.86, .98, .46, 18), [ex, ey, ez - .02]);
    P('eye_' + n, 'head', G0.eye, [ex, ey, ez], true).add(disc(.9, .83, .45, 18), [ex, ey, ez]);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [ex, ey, ez - .3]).add(disc(.71, .66, .2, 16), [ex, ey - .04, ez - .28]);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .45]).add(disc(.45, .4, .18, 12), [ex, ey - .08, ez - .42]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .55]).add(disc(.2, .17, .16, 8), [ex - s * .24, ey + .22, ez - .52]);
    P('eyelid_' + n, 'head', C.goldLight, [ex, ey + 1.1, ez - .2]).add(tube([[ex - .72, ey + 1.18, ez + .1], [ex, ey + 1.46, ez - .02], [ex + .72, ey + 1.18, ez + .1]], .16, 4));
    P('ear_' + n, 'head', C.brass, [s * HR, HY - .2, HZ]).add(cyl(1.05, 1.05, .7, 14), [s * (HR + .15), HY - .25, HZ], [0, 0, X]).add(washerX(.45, .78, .3, 14), [s * (HR + .6), HY - .25, HZ]);
    P('ear_lamp_' + n, 'ear_' + n, G0.core, [s * (HR + .5), HY - .25, HZ], true).add(cyl(.5, .5, .35, 10), [s * (HR + .65), HY - .25, HZ], [0, 0, X]);
  }
  const hriv = P('head_rivets', 'head', C.rivet, [0, HY + HR * .55, HZ - HR * .6]);
  for (const a of [-.95, -.5, .5, .95]) { const n = norm([Math.sin(a) * .9, .55, -Math.cos(a) * .9]); hriv.add(rivet([n[0] * HR, HY + n[1] * HR * .97, HZ + n[2] * HR * .93], n, .2)); }
  P('antenna', 'armor_plate_7', C.brass, [0, HY + HR * .95, HZ]).add(cyl(.75, .5, .4, 10), [0, HY + HR + .02, HZ]).add(cyl(.17, .17, 1.3, 6), [0, HY + HR + .7, HZ]);
  P('antenna_ball', 'antenna', C.gold, [0, HY + HR + 1.3, HZ]).add(sphereish(.5, .5, .5, 10, 6), [0, HY + HR + 1.45, HZ]);

  /* ---- kite: struts, panels, frame ---- */
  const hub = P('kite_cross', 'body', C.gold, [0, KY, 0]);
  const strut = (p, a, b, w, z) => p.add(beam([a[0], a[1], 0], [b[0], b[1], 0], w, z, .18));
  const L = [W, KY], R = [-W, KY]; // L is the viewer's left
  const EUL = mid(L, TOP, .5), EUR = mid(R, TOP, .5), ELL = mid(L, BOT, .5), ELR = mid(R, BOT, .5);
  strut(hub, TOP, BOT, 1.0, .9); strut(hub, L, R, .95, .96); strut(hub, CEN, EUL, .7, .76); strut(hub, CEN, EUR, .7, .76); strut(hub, CEN, ELL, .7, .7); strut(hub, CEN, ELR, .7, .7);
  const panel = {};
  for (const [name, hex] of [['kite_red', C.red], ['kite_orange', C.orange], ['kite_yellow', C.yellow], ['kite_green', C.green], ['kite_blue', C.blue], ['kite_pink', C.pink], ['kite_purple', C.purple]]) panel[name] = P(name, 'kite_cross', hex, [0, KY, 0]);
  const Z = .2;
  const ang = (name, a, b, t0, t1) => panel[name].add(prism([CEN, mid(a, b, t0), mid(a, b, t1)], -Z, Z)); // slice towards the edge a..b
  const band = (name, a, b, f0, f1) => panel[name].add(prism(f0 ? [mid(CEN, a, f0), mid(CEN, a, f1), mid(CEN, b, f1), mid(CEN, b, f0)] : [CEN, mid(CEN, a, f1), mid(CEN, b, f1)], -Z, Z));
  for (const [E, side, mir] of [[EUL, L, 0], [EUR, R, 1]]) {
    ang(mir ? 'kite_orange' : 'kite_red', TOP, E, 0, .5); ang('kite_yellow', TOP, E, .5, 1);
    ang('kite_green', E, side, 0, .52); ang('kite_blue', E, side, .52, 1);
  }
  for (const [E, side] of [[ELL, L], [ELR, R]]) {
    band('kite_green', side, E, 0, .46); band('kite_blue', side, E, .46, .7); band('kite_pink', side, E, .7, 1);
    band('kite_purple', E, BOT, 0, .5); band('kite_pink', E, BOT, .5, 1);
  }
  const frame = [[1, TOP, L], [2, TOP, R], [3, L, BOT], [4, R, BOT]];
  for (const [i, a, b] of frame) {
    const p = P('armor_plate_' + i, 'kite_cross', C.gold, [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0]);
    strut(p, a, b, 1.15, 1.2);
    p.add(bev(1.55, 1.55, 1.45, .3), [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0], [0, 0, Math.atan2(b[1] - a[1], b[0] - a[0])]);
    const rv = P('frame_rivets_' + i, 'armor_plate_' + i, C.rivet, p.pivot);
    for (const t of [.09, .24, .38, .62, .76, .91]) { const q = mid(a, b, t); dot4(rv, -.6, q[0], q[1], .24); }
    const m = mid(a, b, .5); dot4(rv, -.74, m[0], m[1], .34);
  }
  const caps = P('kite_corners', 'kite_cross', C.goldLight, [0, KY, 0]);
  for (const [c, r] of [[TOP, X / 2], [BOT, X / 2], [L, X / 2], [R, X / 2]]) caps.add(bev(1.5, 1.5, 1.55, .3), [c[0] * .97, c[1] + (c === TOP ? -.3 : c === BOT ? .3 : 0), 0], [0, 0, r]);
  const cr = P('corner_rivets', 'kite_corners', C.rivet, [0, KY, 0]);
  for (const c of [TOP, BOT, L, R]) dot4(cr, -.8, c[0] * .97, c[1] + (c === TOP ? -.3 : c === BOT ? .3 : 0), .36);
  for (const t of [.18, .4, .62, .84]) { dot4(cr, -.48, 0, KY + (D.kiteTop - KY) * t, .2); }
  for (const s of [-1, 1]) for (const t of [.45, .65, .85]) dot4(cr, -.5, s * W * t, KY, .2);
  const gears = P('gear_decals', 'kite_cross', C.goldLight, [0, KY, 0]);
  for (const [gx, gy, gr, tn] of [[4.25, 22.7, .82, 9], [6.6, 19.1, .75, 8], [-6.6, 19.1, .75, 8]])
    gears.add(gear(gr, gr * .74, .7, tn), [gx, gy, 0]);

  /* ---- side arms with propellers ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hx = s * D.propX, pz = -1.25;
    P('arm_' + n, 'kite_cross', C.brass, [s * 3.2, KY, -.85]).add(beam([s * 3.0, KY, -.85], [hx, KY, -.85], .75, .75, .18)).add(cyl(.6, .6, 1.0, 10), [s * (D.propX - 1.6), KY, -.85], [0, 0, X]);
    P('prop_hub_' + n, 'arm_' + n, C.gold, [hx, KY, pz]).add(disc(1.2, 1.1, 1.1, 14), [hx, KY, pz]).add(washer(.55, .85, .4, 14), [hx, KY, pz - .62]);
    const prop = P('prop_' + n, 'arm_' + n, C.goldLight, [hx, KY, pz]);
    for (const deg of (s > 0 ? [128, 232, 0] : [52, -52, 180])) { const a = deg * Math.PI / 180; // the viewer's frame: screen right is -X
      const dir = [-Math.cos(a), Math.sin(a)];
      const side = [-dir[1], dir[0]], at = (w, u) => [hx + dir[0] * u + side[0] * w, KY + dir[1] * u + side[1] * w];
      prop.add(prism([at(-.2, .9), at(.2, .9), at(.55, 1.65), at(.6, 2.2), at(.38, 2.62), at(0, 2.76), at(-.38, 2.62), at(-.6, 2.2), at(-.55, 1.65)], pz - .08, pz + .28)); }
    P('prop_lamp_' + n, 'prop_hub_' + n, G0.core, [hx, KY, pz - .7], true).add(disc(.6, .45, .45, 12), [hx, KY, pz - .78]);
  }

  /* ---- legs with wheels ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', lx = s * D.legX, hip = [s * 2.45, BY - 2.3, BZ], knee = [lx, BY - 3.4, BZ - .15];
    P('leg_' + n, 'body', C.brass, hip).add(beam(hip, knee, .72, .72, .18)).add(beam(knee, [lx, 10.2, BZ - .15], .72, .72, .18));
    P('leg_joint_' + n, 'leg_' + n, C.gold, knee).add(disc(.55, .55, .95, 10), knee).add(disc(.55, .55, .95, 10), hip);
    P('foot_' + n, 'leg_' + n, C.gold, [lx, 10.5, BZ - .15]).add(bev(1.75, 1.05, 1.8, .3, .7), [lx, 9.95, BZ - .2]).add(bev(1.9, .3, 1.9, .1), [lx, 9.45, BZ - .2]);
    P('wheel_' + n, 'foot_' + n, C.dark, [lx, 9.0, BZ - .2]).add(cyl(.72, .72, 1.05, 14), [lx, 8.92, BZ - .2], [0, 0, X]);
    P('wheel_hub_' + n, 'wheel_' + n, C.rivet, [lx, 9.0, BZ - .2]).add(cyl(.28, .28, 1.3, 8), [lx, 8.92, BZ - .2], [0, 0, X]);
  }

  /* ---- back pod with exhaust pipes and the second core ---- */
  P('back_pod', 'body', C.brass, [0, BY, .4]).add(lathe([[1.5, -2.6], [2.5, -1.7], [2.8, -.2], [2.55, 1.3], [2.1, 2.0]], 16, .9), [0, BY, 2.3]);
  P('back_band', 'back_pod', C.copper, [0, BY - .5, 2.3]).add(washerY(2.55, 2.98, .55, 20, .9), [0, BY - .5, 2.3]);
  P('back_dome', 'back_pod', C.gold, [0, BY + 2, 1.9]).add(sphereish(2.0, 2.0, 1.6, 14, 7), [0, BY + 3.4, 1.9]);
  const by2 = BY - .1;
  P('back_gear', 'back_pod', C.gold, [0, by2, 4.7]).add(gear(1.85, 1.45, .6, 10), [0, by2, 4.95]);
  P('weak_core_2', 'back_pod', G0.core, [0, by2, 5.0], true).add(disc(1.05, .78, .6, 14).map(t => t.map(v => [-v[0], v[1], -v[2]])), [0, by2, 5.4]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * 1.0;
    P('exhaust_pipe_' + n, 'back_dome', C.copper, [ex, BY + 4.8, 2.1]).add(cyl(.45, .45, 3.0, 10), [ex, 22.0, 2.3]).add(cyl(.65, .65, .45, 10), [ex, 23.55, 2.3]).add(cyl(.62, .62, .4, 10), [ex, 20.9, 2.3]);
  }

  /* ---- kite tail: ribbons, flags, bells, gear ---- */
  const root = [0, D.kiteBottom + .1, .1];
  const RB = (name, hex, a, b, c, d, w) => { const path = bez(a, b, c, d, 9); P(name, 'kite_cross', hex, a).add(ribbon(path, w, .24)); return path; };
  const R1 = RB('ribbon_orange', C.orange, [.25, root[1], .1], [-1.8, 6.6, 1.2], [1.2, 5.2, 3.0], [-2.7, 3.4, 4.2], 1.2);
  P('ribbon_orange_tip', 'ribbon_orange', C.yellow, R1[9]).add(ribbon(bez(R1[9], [-3.6, 2.8, 4.6], [-3.0, 2.1, 5.2], [-2.15, 1.6, 5.6], 6), 1.05, .24));
  RB('ribbon_blue', C.blue, [-.5, root[1], .3], [-1.6, 5.0, 2.0], [-7.6, 8.0, 2.8], [-6.6, 3.9, 4.0], 1.05);
  RB('ribbon_green', C.green, [.5, root[1], .9], [3.0, 7.0, 2.6], [1.0, 5.2, 4.6], [4.6, 4.1, 5.6], 1.0);
  RB('ribbon_pink', C.pink, [-.1, root[1], 1.2], [.2, 6.4, 3.8], [3.2, 5.6, 5.4], [1.4, 2.8, 6.2], .9);
  const sp = bez([.4, root[1], .35], [2.4, 5.2, 1.4], [-2.0, 4.6, 2.6], [-5.8, 2.9, 3.6], 12);
  P('tail_string', 'kite_cross', C.brass, sp[0]).add(tube(sp, .12, 4));
  const flag = (name, hex, i, side) => { const q = sp[i], f = P(name, 'tail_string', hex, q);
    f.add(prism([[q[0] - .75, q[1] + .05], [q[0] + .65, q[1] - .1], [q[0] + side * .35, q[1] - 1.6]], q[2] - .12, q[2] + .12)); };
  flag('flag_pink', C.pink, 2, .9); flag('flag_orange', C.orange, 4, 1); flag('flag_red', C.red, 8, -.5); flag('flag_green', C.green, 10, -.9);
  const bell = (name, q) => P(name, 'tail_string', C.gold, q).add(lathe([[.6, -1.15], [.46, -.9], [.38, -.45], [.16, -.2]], 10), q).add(cyl(.17, .17, .3, 6), [q[0], q[1] - .08, q[2]]);
  bell('bell_1', sp[6]); bell('bell_2', sp[12]);
  const tg = [-2.1, 1.25, 5.7];
  P('tail_gear', 'ribbon_orange', C.gold, [tg[0], tg[1] + .9, tg[2]]).add(gear(1.25, .98, .6, 10), tg);
  P('weak_core_3', 'tail_gear', G0.core, tg, true).add(disc(.68, .5, .9, 12), tg);

  for (const [n, c] of [['head', [0, HY, HZ]], ['armor_plate_7', [0, HY, HZ]], ['face_plate', [0, HY + .02, fzH + .32]], ['antenna_ball', [0, HY + HR + 1.45, HZ]], ['back_dome', [0, BY + 3.4, 1.9]]]) map[n].smooth = c;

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
const ROOT = 'Titan17_WolkenKite';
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
const CONDITION = { damage1: { off: [7], hatch: 0 }, damage2: { off: [7, 8], hatch: 0 }, damage3: { off: [7, 8, 2, 6], hatch: .3 },
  damage4: { off: [7, 8, 2, 6, 3, 5], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [1, 4, 8], hatch: 1 } };
// rest heights of the armour pivots, so a dropped plate can fall to the floor (filled by build)
const REST = {};
const RIBBONS = ['ribbon_orange', 'ribbon_blue', 'ribbon_green', 'ribbon_pink', 'tail_string'];
const FLAGS = ['flag_pink', 'flag_orange', 'flag_red', 'flag_green', 'bell_1', 'bell_2'];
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
  let prop = 0, wheel = 0, lid = 0, wide = 0, look = [0, 0], glow = 0, flap = .1, phase = T * 3, trail = 0;
  const squash = k => { Sc('body', 1 + .06 * k, 1 - .08 * k, 1 + .06 * k); };
  const dangle = k => both(n => { R('leg_' + n, k); R('foot_' + n, -k * .5); });
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Mv('body', 0, .45 * b * bo, 0); R('kite_cross', .02 * Math.sin(u * W - 1.2), 0, .03 * Math.sin(u * W - .6));
    R('head', .03 * Math.sin(u * W - .9), .16 * Math.sin(u * W), 0); dangle(.1 * Math.sin(u * W - .8));
    both((n, s) => R('arm_' + n, 0, 0, s * .025 * Math.sin(u * W - 1)));
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.14 * Math.sin(u * W), .07 * Math.sin(u * W * 2)];
    prop = u * W * 6; flap = .12; phase = u * W * 2; glow = .04 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // heavy hover-stomp: two slow steps with a dip on each
    const step = Math.abs(Math.sin(u * W));
    Mv('body', Math.sin(u * W) * .7, step * .9 * bo - .3, 0); R('body', -.08, Math.sin(u * W) * .08, -Math.sin(u * W) * .045);
    R('head', .06 - .03 * step, -Math.sin(u * W - .5) * .09, 0); R('kite_cross', -.03, 0, Math.sin(u * W - .8) * .05);
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0); R('leg_' + n, .45 * Math.sin(ph)); Mv('leg_' + n, 0, .7 * Math.max(0, Math.cos(ph)), 0); R('foot_' + n, -.3 * Math.sin(ph - .5)); R('arm_' + n, 0, .1 * Math.sin(ph), 0); });
    wheel = u * W * 3; prop = u * W * 9; flap = .24; phase = u * W * 3; trail = .25;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); Mv('body', 0, h * 1.8 * bo - j * .5, 0); R('head', -.2 * h * ov); R('kite_cross', .08 * h);
    both((n, s) => R('arm_' + n, 0, 0, s * .22 * h)); wide = .3 * h; lid = -.6 * h; prop = sm(0, 1.3, T) * W * 8; flap = .1 + .3 * h; phase = T * 9;
  } else if (state === 'attack') { // rear back and rise, then slam down and forward
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.05, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.45, 2.3, T));
    Mv('body', Math.sin(T * 40) * .12 * wind, 2.6 * wind * an - 4.2 * slam, 1.6 * wind - 2.6 * slam);
    R('body', .3 * wind * an - .42 * slam * ov); R('head', -.12 * wind + .2 * slam); squash(-.6 * wind + 1.2 * bump(1.1, 1.2, 1.6, T));
    both((n, s) => R('arm_' + n, 0, -s * .5 * wind + s * .65 * slam, s * .2 * wind)); dangle(-.5 * wind + .7 * slam);
    glow = .35 * wind; lid = .5 * (wind + slam); prop = sm(0, 1.2, T) * W * 14; flap = .15 + .35 * slam; phase = T * 10; trail = .5 * slam;
  } else if (state === 'attack2') { // saw spin: the whole kite whirls once, a very different shape from the slam
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.0, T)), turn = sm(.8, 1.7, T), out = bump(.8, 1.2, 1.9, T);
    R('body', 0, 0, -.55 * wind * an + W * turn); Mv('body', 0, -1.0 * wind + 1.5 * out, -2.2 * out);
    R('head', 0, .3 * wind, 0); both((n, s) => { R('arm_' + n, 0, 0, s * .15 * out); Sc('prop_' + n, 1 + .35 * out, 1 + .35 * out, 1); });
    glow = .25 * wind; lid = .4 * (wind + out); prop = sm(0, 2.0, T) * W * 12; flap = .15 + .3 * out; phase = T * 12;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    Mv('body', j * .35, 0, k * 1.3); R('body', k * .16, 0, j * .07); R('head', k * .26 * ov, 0, j * .14); R('kite_cross', k * .1, 0, -j * .1);
    squash(j * .9); lid = k; dangle(.4 * k); prop = T * 6; flap = .1 + .3 * k; phase = T * 14;
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .22 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); Mv('body', 0, -.5 + .2 * Math.sin(u * W * 2), 0);
    lid = .5; look = [.14 * Math.cos(u * W * 2), .1 * Math.sin(u * W * 2)]; prop = u * W; dangle(.15 * Math.sin(u * W)); flap = .08; phase = u * W;
  } else if (state === 'stunned') {
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    Mv('body', 0, -4.5 * k, 0); R('body', -.2 * k, 0, .12 * k); R('head', -.3 * k, 0, .18 * Math.sin(T * 3) * k); both((n, s) => R('arm_' + n, 0, 0, -s * .3 * k));
    lid = .65 * k; dangle(.9 * k); prop = T * 1.2; flap = .06; trail = .9 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    Mv('body', Math.sin(T * 47) * .35 * shake, -7.6 * fall + bnc * 1.4, 0); Sc('body', 1 + .06 * shake, 1 + .06 * shake, 1 + .06 * shake);
    R('body', .2 * fall, 0, .22 * fall); R('head', .35 * fall, .4 * fall, .4 * fall); Mv('head', 0, 1.2 * bnc, 0);
    both((n, s) => { R('arm_' + n, 0, s * .4 * fall, -s * .35 * fall); R('hatch_door_' + n, 0, -s * 1.8 * fall, 0); }); dangle(1.3 * fall);
    lid = sm(.9, 1.5, T); prop = sm(0, 1.6, T) * 20; flap = .3 * shake; phase = T * 20; trail = 1.25 * fall; glow = .4 * shake;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T); prop = T * 10;
  } else if (state === 'victory') { // two loops of joy
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .8); Mv('body', 0, h * 3.0 * bo - dip * .6, 0); R('body', 0, W * sm(1.35, 2.15, T), Math.sin(T * 6) * .12 * up);
    both((n, s) => R('arm_' + n, 0, 0, s * .4 * up)); R('head', -.14 * up, 0, .14 * Math.sin(T * 6) * up); lid = .25 * up; wide = .1 * up; prop = T * 16; flap = .28; phase = T * 9;
  } else if (state === 'taunt') { // wing wag: rock the kite side to side and clap the arms forward
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 9);
    R('body', 0, .25 * w * k, .2 * w * k); both((n, s) => R('arm_' + n, 0, s * (.35 + .3 * Math.abs(w)) * k, 0)); R('head', -.1 * k, -.25 * w * k, 0); lid = .3 * k; prop = T * 14; flap = .2; phase = T * 9;
  } else if (state === 'entrance') { // sinks in from the sky, then flares
    const down = sm(0, 1.5, T), roar = bump(1.7, 2.2, 3.3, T), sh = Math.sin(T * 40) * roar;
    Mv('body', sh * .15, 12 * (1 - down) - 1.2 * bump(1.4, 1.65, 2.0, T), 0); R('body', .3 * (1 - down) + .16 * roar); R('head', -.25 * (1 - down) + .22 * roar + sh * .02);
    both((n, s) => { R('arm_' + n, 0, -s * .3 * roar, s * .45 * roar * ov); R('exhaust_pipe_' + n, 0, 0, s * .1 * sh); }); squash(.9 * bump(1.4, 1.6, 2.0, T));
    lid = 1 - sm(.9, 1.3, T); wide = .2 * roar; prop = sm(0, 3.6, T) * 70; flap = .25; phase = T * 8; trail = -.3 * (1 - down); glow = .3 * roar;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 2 : 1;
    squash(.8 * bump(0, .35, .8, T)); Mv('body', sh * .1 * fast, 1.2 * k, 0); R('body', .14 * k, sh * .04 * fast, 0); R('head', .2 * k, sh * .07, 0);
    both((n, s) => { R('arm_' + n, 0, -s * .2 * k, s * .5 * k); R('exhaust_pipe_' + n, 0, 0, s * .18 * sh); }); lid = .4 * k; prop = T * 12 * fast; flap = .3 * k + .1; phase = T * 14; glow = .3 * k * fast;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .05 * lv, 0, j * .06); R('head', k * .1 * lv, 0, j * .09); Mv('body', j * .3, -k * .3 * lv, 0); lid = .2 * lv * k; prop = T * 4; flap = .1 + .08 * lv; phase = T * 10;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i;
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = i === 2 || i === 4 ? -1 : 1, gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.4 * k, -((REST[n] || 15) - 1) * k * k * .9, -2.0 * k); R(n, 1.8 * k, side * k, side * 2.2 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, 1.9 * c.hatch * f, 0); R('hatch_door_R', 0, -1.9 * c.hatch * f, 0); R('hatch_gears', 0, 0, T * 2 * c.hatch);
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', -.08 * w, 0, .09 * w); R('head', -.12 * w, 0, -.18 * w); R('arm_R', 0, 0, -.3 * w); lid += .35 * w; trail += .3 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  both((n, s) => { R('prop_' + n, 0, 0, s * prop); R('wheel_' + n, wheel, 0, 0); Sc('weak_core_1', 1, 1, 1); });
  RIBBONS.forEach((n, i) => R(n, flap * Math.sin(phase - i * 1.3) - trail, 0, flap * .6 * Math.sin(phase - i * .9 - .7)));
  FLAGS.forEach((n, i) => R(n, flap * 1.6 * Math.sin(phase * 2 - i), 0, flap * .7 * Math.sin(phase - i * .8)));
  R('tail_gear', 0, 0, prop * .25);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  both(n => { Sc('eye_' + n, 1 + wide * .4, (1 + wide) * open, 1); Mv('eyelid_' + n, 0, -Math.max(0, lid) * .9 + Math.max(0, -lid) * .5, 0); Mv('eye_pupil_' + n, look[0], look[1], 0); });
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
  const big = model.parts.filter(p => /rivets|weave|decals|flag|bell|shine/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name + ' ' + p.triCount).join(' ') || 'every decor part is under ' + sil);
  T('One material per part, indexed', oneMat && indexed && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White material, colour in COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'all white, all with COLOR_0');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  const dropped = model.parts.reduce((s, p) => s + p.degenerate, 0);
  T('No NaN, no degenerate triangles', !nan && !dropped, 'NaN ' + nan + ', dropped ' + dropped);
  let sym = 0, pairs = 0, worst = ''; for (const p of model.parts) if (/_L$/.test(p.name) && !/^prop_/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
    const d = Math.max(Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); if (d > sym) { sym = d; worst = p.name; } }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs (' + worst + ') over ' + pairs + ' pairs; propeller blades mirrored by angle, not checked');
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
