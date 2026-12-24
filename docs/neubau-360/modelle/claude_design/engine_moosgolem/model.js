/* MoosGolem engine: spec, geometry kit, builder, animation, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan14_MoosGolem', name: 'MoosGolem', type: 'TITAN', seed: 14,
  // height as briefed; width and depth follow the reference views (brief value 24 x 30 x 24 is a guide)
  size: [22, 30, 18.4], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0', slime: '9CFF3C' },
  palette: { metal: '6E9E38', metalDark: '4F7A2C', moss: '93C43C', brass: 'C8912F', brassLight: 'E9BC55', brown: '8A5630', rust: 'A2702C',
             dark: '3B3A27', cap: '74B83A', spot: '9A55C2', rib: '45B5DC', iris: '46BE38', pupil: '15301B', white: 'FFFFFF',
             pink: 'E4579E', yellow: 'F6C333', frog: '62B83C', frogBelly: 'EFE7AE', leaf: '3F9A35' },
  dims: { capR: 9.2, capY: 23.9, headY: 21.0, eyeX: 2.1, coreY: 11.6, armX: 8.6, legX: 3.7 },
  personality: { speed: .9, bounce: .7, anticipation: 1.2, overshoot: .6 },
  sound: { hum: 48, clonk: 130, whine: 150 }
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
   Reference mapping: front view of ref_01, 15.4 px = 1 stud. The character faces -Z, so screen right is -X = its own left (L). */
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

function build(spec) {
  const C = spec.palette, G0 = spec.glow, D = spec.dims, rand = rng(spec.seed), parts = [], map = {}, smooth = [];
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // axis Z, narrow end to -Z
  const flip = t => t.map(tr => tr.map(v => [-v[0], v[1], -v[2]]));
  const jit = () => (rand() - .5) * .14;
  const riv = (p, at, n, r) => p.add(rivet([at[0] + jit(), at[1] + jit(), at[2]], norm(n), r));
  const drip = (p, x, y, z, l0, r0) => { const l = l0 * .68, r = r0 * 1.28; p.add(cyl(r * .55, r, l, 5), [x, y - l / 2, z]).add(sphereish(r * 1.15, r * 1.3, r * 1.15, 5, 3), [x, y - l, z]); };

  /* ---- torso ---- */
  const body = P('body', null, C.metal, [0, 9, 0]);
  const prof = [[2.8, 8.3], [4.3, 9.3], [4.95, 10.9], [4.6, 12.6], [5.0, 13.8], [5.8, 15.6], [5.6, 17.0], [4.2, 18.3], [2.2, 18.9]];
  body.add(lathe(prof, 18, .8));
  P('pelvis', 'body', C.dark, [0, 8.5, 0]).add(bev(6.6, 1.9, 4.8, .6), [0, 8.0, 0]);
  const hose = P('waist_hoses', 'body', C.brown, [0, 9.1, 0]);
  hose.add(washerY(3.6, 4.65, .55, 14, .8), [0, 9.2, 0]).add(washerY(4.4, 5.25, .5, 14, .8), [0, 12.9, 0]);
  P('collar', 'body', C.brass, [0, 18.4, 0]).add(washerY(2.2, 4.4, .55, 16, .82), [0, 18.35, 0]);
  const br = P('body_rivets', 'body', C.brassLight, [0, 14, 0]);
  for (const a of [-.95, -.62, .62, .95]) for (const [y, r] of [[10.4, 4.88], [13.9, 5.08], [17.0, 5.64]]) riv(br, [Math.sin(a) * r, y, -Math.cos(a) * r * .8], [Math.sin(a), 0, -Math.cos(a)], .24);
  const patch = P('rust_patches', 'body', C.rust, [0, 13, 0]);
  for (const [a, y, r, s] of [[-.8, 11.6, 4.75, .75], [.95, 14.6, 5.3, .6], [2.3, 11.0, 4.8, .9], [-2.5, 17.0, 5.5, .7]])
    patch.add(sphereish(s, s * .8, .28, 5, 3), [Math.sin(a) * r, y, -Math.cos(a) * r * .8], [0, -a, 0]);

  /* ---- chest plate, back plate and the gears they hide ---- */
  P('inner_gears', 'body', C.brown, [0, 15.9, -4.35]).add(gear(1.35, 1.05, .5, 8), [-1.5, 15.9, -4.35]).add(gear(.95, .72, .5, 6), [.9, 15.4, -4.35]).add(gear(.7, .52, .5, 6), [2.3, 16.6, -4.2]);
  P('armor_plate_5', 'body', C.metal, [0, 17.3, -4.6]).add(bev(6.6, 2.7, 1.0, .9), [0, 15.9, -4.6]);
  const cr = P('chest_rivets', 'armor_plate_5', C.brassLight, [0, 17.3, -5.1]);
  for (const x of [-2.6, -.9, .9, 2.6]) for (const y of [15.0, 16.8]) riv(cr, [x, y, -5.1], [0, 0, -1], .2);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('gear_decals_' + n, 'armor_plate_5', C.brassLight, [s * 2.55, 15.9, -5.2]).add(gear(.85, .62, .35, 7), [s * 2.55, 15.9, -5.2]).add(disc(.28, .28, .3, 6), [s * 2.55, 15.9, -5.4]); }
  P('armor_plate_6', 'body', C.metalDark, [0, 17.2, 4.5]).add(bev(8.2, 5.2, 1.1, .5), [0, 14.8, 4.35]);
  const bkr = P('back_rivets', 'armor_plate_6', C.brassLight, [0, 17.2, 4.9]);
  for (const x of [-3.5, -1.3, 1.3, 3.5]) for (const y of [12.8, 16.8]) riv(bkr, [x, y, 4.9], [0, 0, 1], .22);

  /* ---- belly hatch with the chest core ---- */
  const cy = D.coreY, fz = -4.05;
  P('hatch_frame', 'body', C.brass, [0, cy, fz]).add(washer(2.55, 3.05, .7, 20), [0, cy, fz + .05]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', a0 = s < 0 ? X : -X, pt = (r, a) => [Math.cos(a) * r, cy + Math.sin(a) * r];
    const door = P('hatch_door_' + n, 'body', C.brassLight, [s * 2.55, cy, fz - .3]);
    for (let i = 0; i < 5; i++) { const a = a0 + i * Math.PI / 5, b = a + Math.PI / 5; door.add(prism([pt(1.2, a), pt(2.15, a), pt(2.15, b), pt(1.2, b)], fz - .65, fz - .15)); }
    for (let i = 0; i < 4; i++) { const a = a0 + (i + .5) * Math.PI / 4; door.add(box(.66, .58, .5), [Math.cos(a) * 2.32, cy + Math.sin(a) * 2.32, fz - .42], [0, 0, a - X]); }
    P('hatch_pin_' + n, 'hatch_door_' + n, C.brown, [s * 1.7, cy, fz - .7]).add(rivet([s * 1.7, cy + .65, fz - .65], [0, 0, -1], .24)).add(rivet([s * 1.7, cy - .65, fz - .65], [0, 0, -1], .24));
  }
  P('weak_core_1', 'body', G0.core, [0, cy, fz - .2], true).add(disc(1.75, 1.3, .7, 18), [0, cy, fz - .2]);

  /* ---- back core ---- */
  P('back_gear', 'body', C.brass, [0, 14.8, 5.0]).add(gear(2.5, 2.0, .55, 9), [0, 14.8, 5.05]);
  P('weak_core_2', 'body', G0.core, [0, 14.8, 5.3], true).add(flip(disc(1.45, 1.05, .65, 16)), [0, 14.8, 5.5]);

  /* ---- head ---- */
  const HY = D.headY, fzH = -3.6;
  P('neck', 'body', C.brown, [0, 18.6, 0]).add(cyl(2.1, 1.9, 1.1, 10), [0, 18.9, 0]);
  P('head', 'neck', C.metal, [0, 19.1, 0]).add(bev(8.8, 4.7, 6.8, 1.25), [0, HY + .1, -.2]);
  P('jaw', 'head', C.metalDark, [0, 20.1, fzH + .3]).add(bev(7.2, 1.5, 1.0, .4), [0, 19.5, fzH]);
  P('mouth', 'jaw', C.pupil, [0, 19.6, fzH - .5]).add(tube([[-1.7, 19.85, fzH - .52], [-.85, 19.55, fzH - .6], [0, 19.45, fzH - .62], [.85, 19.55, fzH - .6], [1.7, 19.85, fzH - .52]], .14, 5));
  const jr = P('jaw_rivets', 'jaw', C.brassLight, [0, 19.5, fzH - .5]);
  for (const x of [-3.0, -2.35, 2.35, 3.0]) riv(jr, [x, 19.45, fzH - .5], [0, 0, -1], .18);
  const ey = 21.25, ez = fzH - .15, ex0 = D.eyeX;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * ex0;
    P('eye_ring_' + n, 'head', C.brass, [ex, ey, ez]).add(washer(1.3, 1.62, .55, 14), [ex, ey, ez - .05]);
    P('eye_' + n, 'head', G0.eye, [ex, ey, ez], true).add(disc(1.36, 1.24, .45, 18), [ex, ey, ez]);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [ex, ey, ez - .25]).add(disc(1.08, 1.0, .2, 16), [ex - s * .06, ey - .03, ez - .26]);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .4]).add(disc(.62, .56, .18, 12), [ex - s * .1, ey - .05, ez - .38]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .5]).add(disc(.26, .22, .16, 8), [ex - s * .1 + .28, ey + .3, ez - .48]);
    P('eyelid_' + n, 'head', C.metalDark, [ex, ey + 1.55, ez - .3]).add(tube([[ex - 1.15, ey + 1.42, ez - .1], [ex, ey + 1.86, ez - .28], [ex + 1.15, ey + 1.42, ez - .1]], .24, 4));
    P('ear_' + n, 'head', C.brass, [s * 4.4, 21, 0]).add(cyl(1.3, 1.3, .8, 14), [s * 4.6, 21, 0], [0, 0, X]).add(washerX(.6, 1.0, .35, 9), [s * 5.05, 21, 0]);
    P('ear_slot_' + n, 'ear_' + n, C.brown, [s * 5.1, 21, 0]).add(box(.35, .28, 1.5), [s * 5.1, 21, 0], [s * .6, 0, 0]);
  }

  /* ---- mushroom cap: the one feature that is exaggerated ---- */
  const CR = D.capR, CY = D.capY;
  const cp = [[CR * .9, CY - .35], [CR, CY + .3], [CR * .975, CY + 1.4], [CR * .86, CY + 3.0], [CR * .66, CY + 4.5], [CR * .38, CY + 5.45], [CR * .07, CY + 5.8]];
  const cap = P('cap', 'head', C.cap, [0, CY, 0]); cap.add(lathe(cp, 22));
  P('cap_gills', 'cap', G0.core, [0, CY - .3, 0], true).add(lathe([[CR * .42, CY - 1.3], [CR * .9, CY - .6], [CR * .91, CY - .3]], 20));
  const rib = P('gill_ribs', 'cap', C.rib, [0, CY - .5, 0]);
  for (let i = 0; i < 14; i++) { const a = i / 14 * Math.PI * 2; rib.add(box(.24, .2, CR * .44), [Math.cos(a) * CR * .645, CY - 1.02, Math.sin(a) * CR * .645], [-.16, X - a, 0]); }
  const capAt = (phi, y) => { let i = 1; while (i < cp.length - 2 && y > cp[i + 1][1]) i++; const [r0, y0] = cp[i], [r1, y1] = cp[i + 1], k = (y - y0) / (y1 - y0), r = r0 + (r1 - r0) * k;
    const n = norm([Math.sin(phi) * (y1 - y0), r0 - r1, Math.cos(phi) * (y1 - y0)]); return { p: [Math.sin(phi) * r, y, Math.cos(phi) * r], n }; };
  const spots = P('cap_spots', 'cap', C.spot, [0, CY + 3, 0]);
  for (const [phi, y, r] of [[3.14, 25.6, 1.35], [2.45, 24.3, .85], [3.85, 24.6, 1.1], [1.75, 26.4, 1.0], [4.6, 26.0, 1.25], [.3, 25.3, 1.4], [-.75, 24.5, .9], [1.0, 24.4, .75], [2.6, 27.7, .75], [4.1, 28.0, .8], [.9, 27.6, .9], [5.6, 27.5, .7]]) {
    const q = capAt(phi, y), th = Math.acos(q.n[1]), ph = Math.atan2(q.n[0], q.n[2]);
    spots.add(sphereish(r, .34, r, 7, 2, -.3, 1), add(q.p, mul(q.n, .02)), [th, ph, 0]); }
  const leaves = P('cap_leaves', 'cap', C.leaf, [0, CY + 1, 0]);
  const leaf = (at, r) => leaves.add(prism([[-.75, 0], [-.3, .5], [.95, .2], [.3, -.4]], -.1, .1), at, r);
  for (const [phi, y] of [[1.45, 24.1], [-1.5, 24.3], [2.3, 27.0], [-2.9, 28.4], [.2, 28.2]]) { const q = capAt(phi, y), at = add(q.p, mul(q.n, .2));
    leaf(at, [0, phi - X, .7]); leaf(at, [0, phi - X, 2.2]); }
  // the big brass chimney of the reference (L) and a small second vent for the brief (R)
  for (const [n, x, y, z, h, r, lean] of [['L', -4.3, 28.35, -.4, 2.5, .75, .2], ['R', 4.6, 27.7, 2.6, 1.5, .55, -.25]]) {
    const up = [Math.sin(lean), Math.cos(lean), 0], at = k => add([x, y - .6, z], mul(up, k));
    P('exhaust_pipe_' + n, 'cap', C.brass, [x, y - .5, z]).add(cyl(r, r, h, 10), at(h / 2), [0, 0, -lean]).add(cyl(r * 1.4, r * 1.4, .45, 10), at(h), [0, 0, -lean]);
    P('pipe_band_' + n, 'exhaust_pipe_' + n, C.brown, at(h * .4)).add(cyl(r * 1.28, r * 1.28, .35, 10), at(h * .4), [0, 0, -lean]);
  }

  /* ---- arms, shoulder armour, moss, flowers ---- */
  const AX = D.armX;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', sh = [s * 5.6, 16.7, 0], el = [s * (AX - .5), 13.2, 0];
    P('arm_' + n, 'body', C.metalDark, sh).add(beam(sh, el, 2.0, 2.2, .5)).add(bev(2.9, 3.4, 3.3, .8), [s * (AX - .1), 11.5, 0]);
    P('arm_rings_' + n, 'arm_' + n, C.brass, el).add(cyl(1.45, 1.45, .7, 12), [s * (AX - .45), 13.35, 0]).add(cyl(1.55, 1.55, .6, 12), [s * AX, 9.7, 0]);
    P('hand_' + n, 'arm_' + n, C.metal, [s * AX, 9.5, 0]).add(bev(3.2, 2.2, 3.4, .75), [s * (AX + .1), 8.35, 0]);
    const f = P('fingers_' + n, 'hand_' + n, C.brass, [s * (AX + .1), 7.6, 0]);
    for (const z of [-1.1, 0, 1.1]) f.add(bev(1.5, 1.7, .9, .3), [s * (AX + .35), 6.75, z], [0, 0, -s * .18]);
    f.add(bev(.9, 1.6, 1.0, .3), [s * (AX - 1.35), 7.3, -1.0], [0, 0, s * .45]);
    const pad = P('armor_plate_' + (s < 0 ? 1 : 2), 'arm_' + n, C.metal, [s * 6.4, 17.2, 0]);
    pad.add(sphereish(2.9, 2.6, 3.2, 12, 5, -.25, 1), [s * 7.5, 16.6, 0]);
    P('pad_rim_' + n, pad.name, C.brass, [s * 7.5, 16.1, 0]).add(washerY(2.35, 3.15, .55, 14, 1.08), [s * 7.5, 16.0, 0]);
    const pr = P('pad_rivets_' + n, pad.name, C.brassLight, [s * 7.5, 17, -3]);
    for (const a of [-.7, 0, .7]) riv(pr, [s * 7.5 + Math.sin(a) * 2.75, 17.1, -Math.cos(a) * 3.05], [Math.sin(a), .25, -Math.cos(a)], .22);
    P('moss_' + n, pad.name, C.moss, [s * 7.4, 18.8, 0]).add(sphereish(2.3, .9, 2.5, 10, 4), [s * 7.35, 18.85, 0]).add(sphereish(1.2, .7, 1.2, 7, 3), [s * 8.5, 18.4, -1.3]);
    const sl = P('slime_' + n, pad.name, G0.slime, [s * 7.4, 18.6, -2.6], true);
    drip(sl, s * 6.4, 18.5, -2.6, 1.7, .3); drip(sl, s * 7.6, 18.7, -2.95, 2.8, .36); drip(sl, s * 8.9, 18.3, -2.35, 1.2, .28); drip(sl, s * 9.9, 18.3, .6, 1.9, .3);
    const gd = P('forearm_slime_' + n, 'arm_' + n, G0.slime, [s * AX, 12.8, -1.7], true);
    drip(gd, s * (AX - .6), 12.9, -1.7, 1.1, .26); drip(gd, s * (AX + .4), 12.6, -1.72, 1.9, .3);
    const guard = P('armor_plate_' + (s < 0 ? 3 : 4), 'arm_' + n, C.metal, [s * (AX + 1.35), 12.8, 0]);
    guard.add(bev(1.0, 3.0, 3.7, .35), [s * (AX + 1.55), 11.4, 0]).add(gear(.95, .72, .4, 7), [s * (AX + 2.15), 11.4, 0], [0, X, 0]);
    const petals = (name, hex, x, y, z, r) => { const p = P(name, pad.name, hex, [x, y - 1, z]);
      for (let i = 0; i < 5; i++) { const a = i / 5 * Math.PI * 2 + .3; p.add(bev(r, r * .62, .3, .12), [x + Math.cos(a) * r * .72, y + Math.sin(a) * r * .72, z], [0, 0, a]); }
      p.add(cyl(.14, .14, 1.3, 5), [x, y - .75, z + .1]);
      P(name.replace(/_(L|R)$/, '_heart_$1'), name, hex === C.yellow ? C.brown : C.yellow, [x, y, z - .2]).add(disc(r * .42, r * .34, .35, 8), [x, y, z - .22]); };
    petals('flower_pink_' + n, C.pink, s * 8.2, 20.2, -1.0, .8);
    petals('flower_yellow_' + n, C.yellow, s * 9.45, 19.5, .2, .6);
  }

  /* ---- frogs: one looks forward on the left shoulder, one looks back on the right ---- */
  for (const [n, x, y, z, dir, plate] of [['L', -6.0, 20.3, -.3, -1, 'armor_plate_1'], ['R', 2.4, 19.0, 4.2, 1, 'body']]) {
    const F = (v) => [x + v[0], y + v[1], z + dir * v[2]];
    const fr = P('frog_' + n, plate, C.frog, F([0, -1, 0]));
    fr.add(sphereish(1.15, 1.0, .95, 9, 5), F([0, 0, 0])).add(sphereish(1.25, .72, .9, 9, 4), F([0, .85, .15]));
    for (const s of [-1, 1]) fr.add(bev(.6, .55, 1.3, .2), F([s * 1.05, -.72, .25]), [0, s * dir * .35, 0]).add(bev(.4, 1.1, .4, .14), F([s * .55, -.62, .8]));
    const bel = P('frog_belly_' + n, 'frog_' + n, C.frogBelly, F([0, -.2, .8])); bel.add(sphereish(.78, .76, .3, 7, 4), F([0, -.16, .78]));
    const ew = P('frog_eyes_' + n, 'frog_' + n, C.white, F([0, 1.4, .4]));
    const fp = P('frog_pupils_' + n, 'frog_eyes_' + n, C.pupil, F([0, 1.42, .9]));
    for (const s of [-1, 1]) { ew.add(sphereish(.48, .5, .4, 6, 4), F([s * .66, 1.45, .55])); fp.add(sphereish(.25, .28, .15, 5, 3), F([s * .66, 1.45, .93])); }
    P('frog_mouth_' + n, 'frog_' + n, C.pupil, F([0, .72, 1.0])).add(tube([F([-.6, .82, .98]), F([0, .62, 1.06]), F([.6, .82, .98])], .09, 4));
  }

  /* ---- body slime ---- */
  const bs = P('body_slime', 'body', G0.slime, [0, 14, -4.6], true);
  drip(bs, -3.7, 14.3, -3.7, 1.8, .3); drip(bs, 3.2, 13.9, -3.9, 1.0, .26); drip(bs, -2.6, 9.9, -3.75, 1.0, .28); drip(bs, 3.9, 10.6, -3.25, 1.4, .3);

  /* ---- legs ---- */
  const LX = D.legX;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', x = s * LX, hip = [s * 2.8, 8.0, 0];
    P('leg_' + n, 'body', C.metalDark, hip).add(beam(hip, [x, 5.6, 0], 2.3, 2.4, .6)).add(bev(3.4, 3.6, 3.7, .9, 1.08), [x, 3.9, 0]);
    P('knee_' + n, 'leg_' + n, C.brass, [x, 5.9, -1.6]).add(disc(1.25, 1.05, .8, 12), [x, 5.9, -1.75]).add(cyl(.75, .75, 3.9, 10), [x, 5.9, 0], [0, 0, X]).add(cyl(1.6, 1.6, .5, 12), [x, 6.9, 0]);
    P('foot_' + n, 'leg_' + n, C.metal, [x, 2.4, 0]).add(bev(4.3, 2.0, 5.2, .8), [x, 1.55, -.6]);
    P('sole_' + n, 'foot_' + n, C.brass, [x, .6, -.6]).add(bev(4.55, .75, 5.5, .28), [x, .38, -.6]).add(bev(4.0, .45, .5, .15), [x, 2.35, -2.55]);
    P('armor_plate_' + (s < 0 ? 7 : 8), 'leg_' + n, C.metal, [x, 5.0, -2.1]).add(bev(3.0, 2.3, .7, .28), [x, 3.85, -2.1]).add(rivet([x - .9, 4.5, -2.45], [0, 0, -1], .2)).add(rivet([x + .9, 4.5, -2.45], [0, 0, -1], .2)).add(rivet([x, 3.2, -2.45], [0, 0, -1], .2));
  }
  P('weak_core_3', 'knee_R', G0.core, [LX, 5.9, -2.1], true).add(disc(.85, .65, .65, 14), [LX, 5.9, -2.3]);

  for (const [n, c] of [['body', [0, 13.5, 0]], ['cap', [0, CY + .5, 0]], ['cap_gills', [0, CY + 9, 0]], ['moss_L', [-7.5, 17.5, 0]], ['moss_R', [7.5, 17.5, 0]], ['armor_plate_1', [-7.5, 16.6, 0]], ['armor_plate_2', [7.5, 16.6, 0]]]) if (n !== 'cap_gills') map[n].smooth = c;

  /* ---- fit to the reference box: factors stay near 1, footprint centred, feet on Y 0 ---- */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { if (p.smooth) p.smooth = fit(p.smooth); p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  for (const p of parts) REST[p.name] = p.pivot;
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
const ROOT = 'Titan14_MoosGolem';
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
// rest pivots, so a dropped armour plate knows its side and can fall to the floor (filled by build)
const REST = {};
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
  // s * angle on Z swings an arm outwards; a positive X angle swings arm or leg forward
  let lid = 0, wide = 0, look = [0, 0], glow = 0, capX = 0, capZ = 0, frog = 0, jaw = 0, planted = true;
  const squash = k => { Sc('body', 1 + .05 * k, 1 - .07 * k, 1 + .05 * k); };
  const sit = k => { planted = false; Mv('body', 0, -5.9 * k, 0); both((n, s) => { R('leg_' + n, 1.45 * k, 0, s * .22 * k); }); };
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b, 1 + .018 * b, 1 + .02 * b); Mv('head', 0, .18 * b * bo, 0); R('head', .03 * Math.sin(u * W - .9), .14 * Math.sin(u * W), 0);
    capX = .025 * Math.sin(u * W - 1.4); capZ = .03 * Math.sin(u * W * 2 - 1);
    both((n, s) => { R('arm_' + n, .06 * Math.sin(u * W - .7), 0, s * (.03 + .03 * b)); R('hand_' + n, .08 * Math.sin(u * W - 1.3)); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.2 * Math.sin(u * W), .1 * Math.sin(u * W * 2)];
    frog = Math.max(0, Math.sin((u - .5) * W * 3)) * (u > .5 && u < .667 ? 1 : 0); glow = .05 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // slow heavy stomp with a dip on each step
    const step = Math.abs(Math.cos(u * W));
    Mv('body', Math.sin(u * W) * .55, -.55 * step * bo + .15, 0); R('body', -.07, Math.sin(u * W) * .1, -Math.sin(u * W) * .07);
    R('head', .05 - .04 * step, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .6) * .04);
    capX = .06 * Math.sin(u * W * 2 - 1.6); capZ = .07 * Math.sin(u * W - 1.3);
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0); R('leg_' + n, .38 * Math.sin(ph)); Mv('leg_' + n, 0, 1.0 * Math.max(0, Math.cos(ph)), 0); R('foot_' + n, -.38 * Math.sin(ph));
      R('arm_' + n, -.34 * Math.sin(ph - .25), 0, s * .06); R('hand_' + n, -.2 * Math.sin(ph - .9)); });
    frog = Math.abs(Math.sin(u * W * 2 - .8)) * .4;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an * 1.3); Mv('body', 0, h * 1.3 * bo - j * .4, 0); R('head', -.16 * h * ov);
    both((n, s) => R('arm_' + n, .25 * h, 0, s * .35 * h)); wide = .25 * h; lid = -.6 * h; frog = h; capX = -.14 * bump(.35, .7, 1.2, T); jaw = .4 * h;
  } else if (state === 'attack') { // the stomp: raise one leg high, hold, then drive it into the floor
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.08, T)), slam = sm(.9, 1.12, T) * (1 - sm(1.5, 2.3, T)), hitk = bump(1.08, 1.2, 1.7, T);
    Mv('body', Math.sin(T * 40) * .08 * wind - 1.0 * wind, .6 * wind - .9 * slam, -.8 * slam); R('body', .12 * wind * an - .26 * slam * ov, 0, .14 * wind); squash(1.5 * hitk);
    R('leg_R', 1.0 * wind * an); Mv('leg_R', 0, 1.6 * wind, 0); R('foot_R', -.6 * wind);
    both((n, s) => R('arm_' + n, -.5 * wind + .7 * slam, 0, s * (.55 * wind + .15 * slam)));
    R('head', -.1 * wind + .18 * slam); glow = .3 * wind; lid = .5 * (wind + slam); capX = .12 * wind - .18 * hitk; frog = hitk * 1.6;
  } else if (state === 'attack2') { // two fisted swing: both arms overhead, then down and forward
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.02, T)), swing = sm(.8, 1.1, T) * (1 - sm(1.6, 2.5, T));
    R('body', .2 * wind * an - .36 * swing * ov); Mv('body', 0, .4 * wind - .7 * swing, -.9 * swing); squash(1.2 * bump(1.05, 1.2, 1.7, T) - .5 * wind);
    both((n, s) => { R('arm_' + n, 2.75 * wind * an + 1.05 * swing, 0, s * (.5 * wind - .12 * swing)); R('hand_' + n, .5 * wind - .3 * swing); });
    R('head', .18 * wind - .06 * swing); glow = .25 * wind; lid = .5 * (wind + swing); jaw = .8 * swing; capX = .16 * wind - .2 * swing; frog = swing * .7;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 30) * Math.exp(-T * 6);
    Mv('body', j * .3, 0, k * .9); R('body', k * .12, 0, j * .06); R('head', k * .22 * ov, 0, j * .12); squash(j * .9); lid = k; capX = .22 * k; capZ = j * .2; frog = k; jaw = .5 * k;
    both((n, s) => R('arm_' + n, -.2 * k, 0, s * .28 * k));
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .04 * Math.cos(u * W), 0, .07 * Math.sin(u * W)); Mv('body', 0, -.35, 0);
    lid = .5; look = [.22 * Math.cos(u * W * 2), .16 * Math.sin(u * W * 2)]; capZ = .12 * Math.sin(u * W - 1); both((n, s) => R('arm_' + n, .12 * Math.sin(u * W + s), 0, s * .06));
  } else if (state === 'stunned') { // downed: sits down hard, core side open to the player
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    sit(k); R('body', .1 * k, 0, .05 * k); R('head', .24 * k, 0, .2 * Math.sin(T * 3) * k); both((n, s) => R('arm_' + n, .35 * k, 0, s * .25 * k));
    lid = .65 * k; capX = .08 * k; jaw = .4 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    sit(fall); Mv('body', Math.sin(T * 47) * .3 * shake, bnc * .9, 0); Sc('body', 1 + .05 * shake, 1 + .05 * shake, 1 + .05 * shake);
    R('body', .12 * fall, 0, .1 * fall); R('head', .14 * fall, .3 * fall, .28 * fall); Mv('head', 0, .8 * bnc, 0);
    both((n, s) => { R('arm_' + n, .5 * fall, 0, s * .5 * fall); R('hatch_door_' + n, 0, -s * 1.8 * fall, 0); });
    lid = sm(.9, 1.5, T); glow = .35 * shake; capZ = .2 * fall + .05 * Math.sin(T * 20) * shake; capX = -.1 * fall; frog = bnc * 2; jaw = fall;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .07 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T);
  } else if (state === 'victory') { // two small heavy hops with fists up
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an); Mv('body', 0, h * 2.0 * bo - dip * .6, 0); R('body', 0, .22 * Math.sin(T * 5) * up, .06 * Math.sin(T * 6) * up);
    both((n, s) => R('arm_' + n, .15 * up, 0, s * (2.2 + .25 * Math.sin(T * 10)) * up)); R('head', -.1 * up, 0, .12 * Math.sin(T * 6) * up); lid = .3 * up; capZ = .12 * Math.sin(T * 6 - 1) * up; frog = h; jaw = .6 * up;
  } else if (state === 'taunt') { // drums on its belly hatch
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 10.5);
    both((n, s) => { R('arm_' + n, (.9 + .25 * s * w) * k, 0, -s * .22 * k); R('hand_' + n, .4 * k); }); R('head', -.12 * k, .1 * w * k, 0); R('body', .08 * k, .06 * w * k, 0); squash(.3 * Math.abs(w) * k); lid = .3 * k; jaw = .7 * Math.abs(w) * k; capZ = .06 * w * k;
  } else if (state === 'entrance') { // drops in, lands, roars
    const down = sm(.1, 1.3, T), land = bump(1.3, 1.5, 2.0, T), roar = bump(1.8, 2.3, 3.4, T), sh = Math.sin(T * 40) * roar;
    Mv('body', sh * .12, 14 * (1 - down * down) - 1.0 * land, 0); if (T < 1.2) planted = false; squash(1.6 * land); R('body', .14 * roar); R('head', .2 * roar + sh * .02);
    both((n, s) => R('arm_' + n, .4 * roar, 0, s * (.9 * roar * ov + .7 * (1 - down)))); lid = -.4 * roar; wide = .2 * roar; glow = .3 * roar; capX = -.2 * land + .1 * roar; frog = land * 2; jaw = roar;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 2 : 1;
    squash(1.0 * bump(0, .35, .8, T)); Mv('body', sh * .08 * fast, .5 * k, 0); R('body', .1 * k, sh * .03 * fast, 0); R('head', .16 * k, sh * .06, 0);
    both((n, s) => { R('arm_' + n, (state === 'enrage' ? .8 * Math.abs(Math.sin(T * 9 + s)) : .25) * k, 0, s * .75 * k); R('exhaust_pipe_' + n, 0, 0, s * .12 * sh); }); lid = .45 * k; glow = .25 * k * fast; capZ = .05 * sh * fast; jaw = k; frog = .5 * Math.abs(sh);
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .03 * lv, 0, j * .05); R('head', k * .07 * lv, 0, j * .08); Mv('body', j * .25, -k * .2 * lv, 0); lid = .2 * lv * k; capZ = j * .15; frog = k;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i, at = REST[n] || [1, 15, 0];
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = at[0] < 0 ? -1 : 1, gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.4 * k, -(at[1] - 1) * k * k * .9, (at[2] > 1 ? 2.4 : -2.4) * k); R(n, 1.8 * k, side * k, side * 2.2 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, 1.9 * c.hatch * f, 0); R('hatch_door_R', 0, -1.9 * c.hatch * f, 0); Sc('weak_core_1', 1 + .12 * c.hatch * f, 1 + .12 * c.hatch * f, 1);
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', -.07 * w, 0, .05 * w); R('head', -.1 * w, 0, -.12 * w); R('arm_R', .15 * w, 0, .05 * w); lid += .35 * w; capZ += .08 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* feet stay on the floor whatever the torso does */
  if (planted && P.body) { const b = P.body; both(n => { R('leg_' + n, -b.r[0], 0, -b.r[2]); if (b.t[1] < 0) Mv('leg_' + n, 0, -b.t[1], 0); }); }
  /* shared secondary motion */
  R('cap', capX, 0, capZ);
  both((n, s) => { R('flower_pink_' + n, capX * 2, 0, capZ * 2 + s * frog * .15); R('flower_yellow_' + n, capX * 2.6, 0, capZ * 2.4 - s * frog * .2);
    Mv('frog_' + n, 0, frog * .9, 0); Sc('frog_' + n, 1 + .08 * frog, 1 - .06 * frog, 1); });
  R('jaw', jaw * .22); Mv('jaw', 0, -jaw * .35, 0);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  both(n => { Sc('eye_' + n, 1 + wide * .3, (1 + wide) * open, 1); Mv('eyelid_' + n, 0, -Math.max(0, lid) * 1.5 + Math.max(0, -lid) * .5, 0); Mv('eye_pupil_' + n, look[0], look[1], 0); });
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
  T('Bounding box within 2 percent of the reference box', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs; brief says ' + spec.guideSize.join(' x ') + ', width and depth follow the reference, not stretched');
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const eye = world(names.indexOf('eye_L'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -1, 'eyes at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part (checked by distance only)');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const sil = Math.max(model.map.body.triCount, model.map.head.triCount);
  const big = model.parts.filter(p => /rivets|decals|flower|frog_|shine|patch|ribs/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name + ' ' + p.triCount).join(' ') || 'every decor part is under ' + sil);
  T('One material per part, indexed', oneMat && indexed && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White material, colour in COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'all white, all with COLOR_0');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  const dropped = model.parts.reduce((s, p) => s + p.degenerate, 0);
  T('No NaN, no degenerate triangles', !nan && !dropped, 'NaN ' + nan + ', dropped ' + dropped);
  let sym = 0, pairs = 0, worst = ''; for (const p of model.parts) if (/_L$/.test(p.name) && !/^(frog|exhaust|pipe_band|eye_shine|eye_pupil|eye_iris)/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
    const d = Math.max(Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); if (d > sym) { sym = d; worst = p.name; } }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs (' + worst + ') over ' + pairs + ' pairs; frogs and vents are placed differently on purpose, eye highlights point the same way');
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
