/* GoldColossus engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_GoldColossus', name: 'GoldColossus', type: 'BOSS', seed: 7,
  // Height is the brief's 14. Width and depth follow the reference sheet (brief guide value was 12 x 14 x 12).
  size: [8.0, 14, 4.9], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', mouth: 'FF7A1A' },
  palette: { gold: 'E5A927', brass: 'A8661A', wood: '95532A', copper: 'B8682E', dark: '4E3A36', rivet: 'FFE483', ivory: 'F6EBCB', coin: 'FFD93B', iris: 'D2372A' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 55, clonk: 190, whine: 200 }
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

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const face = (t, at) => t.map(q => q.map(v => add(v, at)));
  const disc = (r0, r1, d, n) => cyl(r0, r1, d, n); // axis Y, turned with [-X,0,0] to face the front
  const front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X];
  const coin = (p, x, y, z, r, tx, tz) => p.add(cyl(r, r, .17, 6), [x, y, z], [tx || 0, rand() * 3, tz || 0]);

  /* ---- torso: wide barrel chest, narrow leather waist, gold hips ---- */
  const body = P('body', null, C.gold, [0, 5.5, 0]);
  body.add(loft([[6.95, 1.35, 1.05], [7.4, 1.75, 1.38, -.05], [8.4, 2.08, 1.55, -.08], [9.35, 1.95, 1.45], [9.9, 1.35, 1.05]], 18, 2.9))
    .add(loft([[4.95, .75, .7], [5.35, 1.38, 1.02], [5.95, 1.45, 1.05], [6.2, 1.15, .85]], 12, 3))
    .add(bev(.95, 1.0, .5, .16), [0, 6.35, -1.18]);
  P('body_waist', 'body', C.wood, [0, 6.1, 0]).add(loft([[5.95, 1.3, .98], [6.45, 1.52, 1.12], [7.05, 1.3, .98]], 12, 3.4));
  const joints = P('body_joints', 'body', C.dark, [0, 9.0, 0]);
  joints.add(cyl(.55, .55, 4.4, 7), [0, 9.0, .05], side).add(cyl(.5, .5, 2.7, 6), [0, 5.45, 0], side)
    .add(cyl(.85, .95, .5, 8), [0, 10.0, -.1]).add(box(.18, .34, .2), [0, 6.25, -1.46]).add(cyl(.14, .14, .2, 6), [0, 6.45, -1.45], front);
  /* brass: gear decals, gem frame, shoulder yoke */
  const trim = P('body_trim', 'body', C.brass, [0, 8.4, -1.5]);
  trim.add(washer(.55, .82, .34, 6), [0, 8.45, -1.66])
    .add(washer(.14, .34, .24, 6), [1.45, 7.55, -1.27], [0, -.42, 0]).add(washer(.12, .29, .24, 6), [-1.45, 7.45, -1.27], [0, .42, 0])
    .add(bev(2.3, .26, .5, .09), [0, 9.62, -1.18], [-.3, 0, 0]);
  P('chest_gear', 'body', C.brass, [-1.12, 8.4, -1.58]).add(gear(.86, .64, .3, 7), [-1.12, 8.4, -1.58]);
  P('back_gear', 'body', C.brass, [0, 8.45, 1.55]).add(gear(1.05, .82, .34, 8), [0, 8.45, 1.55]);
  const riv = P('body_rivets', 'body', C.rivet, [0, 8, -1.4]);
  for (const s of [-1, 1]) {
    for (const [x, y, z] of [[.5, 9.3, -1.54], [1.15, 9.2, -1.46], [1.72, 8.75, -1.36], [1.7, 7.85, -1.3], [1.0, 7.3, -1.36]]) riv.add(rivet([s * x, y + (rand() - .5) * .05, z], norm([s * x * .25, 0, -1]), .13));
    riv.add(rivet([s * 1.05, 5.5, -1.05], [0, 0, -1], .12));
  }
  /* weak points: front gem, front gear core, back core */
  P('weak_core_1', 'body', G_.core, [0, 8.45, -1.55], true).add(cyl(.6, .34, .46, 6), [0, 8.45, -1.82], front);
  P('weak_core_2', 'body', G_.core, [-1.12, 8.4, -1.6], true).add(cyl(.38, .24, .34, 10), [-1.12, 8.4, -1.86], front);
  P('weak_core_3', 'body', G_.core, [0, 8.45, 1.6], true).add(cyl(.56, .36, .42, 12), [0, 8.45, 1.84], back);

  /* ---- head: gold bucket face under an open treasure chest ---- */
  const hz = -.35, fz = hz - 1.22;
  P('head_or_core', 'body', C.gold, [0, 10.0, hz])
    .add(loft([[9.9, .95, .95, hz], [10.35, 1.2, 1.18, hz], [11.95, 1.27, 1.22, hz], [12.15, 1.2, 1.16, hz]], 14, 3.6))
    .add(bev(.34, .95, .34, .1, 1.15), [0, 11.3, fz - .06]).add(bev(2.0, .24, .3, .08), [0, 11.92, fz - .02]);
  P('head_band', 'head_or_core', C.brass, [0, 12.1, hz]).add(loft([[12.04, 1.36, 1.32, hz], [12.45, 1.4, 1.36, hz]], 14, 3.6));
  const hriv = P('head_rivets', 'head_or_core', C.rivet, [0, 12.25, fz]);
  for (let i = -2; i <= 2; i++) hriv.add(rivet([i * .5, 12.24, hz - 1.37], [0, 0, -1], .12));
  for (const s of [-1, 1]) { hriv.add(rivet([s * 1.27, 10.65, hz - .6], [s, 0, 0], .12)).add(rivet([s * 1.41, 12.24, hz], [s, 0, 0], .12)); }
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .63, ey = 11.45;
    P('eye_ring_' + n, 'head_or_core', C.brass, [ex, ey, fz]).add(washer(.37, .56, .3, 8), [ex, ey, fz - .08]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, fz], true).add(disc(.43, .38, .24, 10), [ex, ey, fz - .07], front);
    P('eye_pupil_' + n, 'eye_' + n, C.iris, [ex, ey, fz - .19]).add(disc(.27, .19, .16, 9), [ex, ey, fz - .24], front);
    P('eyelid_' + n, 'head_or_core', C.gold, [ex, 11.98, fz - .25]).add(box(.86, .18, .34), [ex, 11.93, fz - .2]);
  }
  P('mouth_inner', 'head_or_core', G_.mouth, [0, 10.6, fz], true).add(loft([[10.12, .5, .11, fz - .02], [10.4, .8, .11, fz - .02], [10.86, .9, .11, fz - .02]], 10, 3));
  P('teeth', 'head_or_core', C.ivory, [0, 10.75, fz]).add(box(1.52, .24, .2), [0, 10.73, fz - .12]);
  P('jaw', 'head_or_core', C.gold, [0, 10.55, hz - .85]).add(tube([[-.98, 10.82, fz - .08], [-.68, 10.18, fz - .13], [0, 10.02, fz - .14], [.68, 10.18, fz - .13], [.98, 10.82, fz - .08]], .13, 5));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('pipe_' + n, 'head_or_core', C.copper, [s * 1.15, 10.55, .25])
      .add(tube([[s * 1.1, 10.55, .25], [s * 1.75, 10.6, .4], [s * 1.95, 11.05, .55], [s * 1.98, 11.85, .7]], .29, 5))
      .add(cyl(.42, .42, .3, 6), [s * 1.99, 11.95, .7]).add(cyl(.32, .32, .22, 6), [s * 1.45, 10.57, .33], side);
  }
  /* chest lid hinged at the back rim, built closed and then tipped open */
  const hinge = [0, 12.5, hz + 1.15], tip = .62;
  const tipped = t => t.map(q => q.map(v => add(rot(sub(v, hinge), [tip, 0, 0]), hinge)));
  P('chest_lid', 'head_or_core', C.wood, hinge).add(tipped(halfBarrel(2.55, 1.05, 1.18, 6).map(q => q.map(v => add(v, [0, 12.55, hz])))));
  const bands = P('chest_lid_bands', 'chest_lid', C.gold, hinge);
  for (const x of [-1.2, 0, 1.2]) bands.add(tipped(halfBarrel(x ? .26 : .2, 1.13, 1.26, 5, x).map(q => q.map(v => add(v, [0, 12.53, hz])))));
  for (const x of [-1.2, 1.2]) bands.add(tipped(face(box(.2, .18, 2.2), [x, 12.53, hz])));
  bands.add(tipped(face(bev(2.75, .24, .26, .07), [0, 12.62, hz - 1.19]))).add(tipped(face(bev(.46, .5, .24, .1), [0, 12.55, hz - 1.3])));
  const coins = P('coins_head', 'head_or_core', C.coin, [0, 12.45, hz]);
  coins.add(loft([[12.3, 1.2, 1.14, hz], [12.72, .95, .9, hz], [13.0, .4, .4, hz]], 8, 2.4));
  for (let i = 0; i < 5; i++) { const x = -1.0 + (i % 5) * .5 + (i > 4 ? .25 : 0), z = i < 5 ? -.82 : -.3;
    coin(coins, x, 12.6 + (i > 4 ? .3 : 0) + rand() * .08, hz + z - .2, .31, (rand() - .5) * .5, (rand() - .5) * .5); }

  /* ---- arms: round treasure pauldrons, dark joints, oversized gauntlets ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const sh = [s * 2.25, 9.15, 0], el = [s * 2.72, 7.75, 0], wr = [s * 2.86, 5.45, -.3];
    const sx = s * 2.5;
    P('shoulder_' + n, 'body', C.gold, sh).add(loft([[8.85, 1.02, 1.12], [9.35, 1.14, 1.24], [9.95, .9, 1.0], [10.25, .46, .55]], 12, 2.7), [sx, 0, 0]);
    const st = P('shoulder_trim_' + n, 'shoulder_' + n, C.brass, [sx, 8.85, 0]);
    st.add(loft([[8.55, 1.08, 1.18], [8.92, 1.14, 1.24]], 12, 2.7), [sx, 0, 0]);
    for (const dx of [-.5, 0, .5]) st.add(rivet([sx + dx, 8.73, -1.23], [0, 0, -1], .17));
    const sc = P('coins_shoulder_' + n, 'shoulder_' + n, C.coin, [sx, 10.1, 0]);
    for (const [dx, dz, k] of [[-.32, -.4, 3], [.34, -.1, 3], [-.2, .42, 2]]) for (let i = 0; i < k; i++) sc.add(cyl(.4, .4, .17, 6), [sx + dx + (rand() - .5) * .1, 10.2 + i * .19, dz + (rand() - .5) * .07]);
    const arm = P('arm_' + n, 'body', C.dark, sh);
    arm.add(beam(sh, el, .95, 1.0, .25)).add(cyl(.66, .66, 1.0, 8), el, side);
    P('arm_light_' + n, 'arm_' + n, G_.core, el, true).add(cyl(.36, .29, .24, 7), [el[0] + s * .58, el[1], el[2]], [0, 0, -s * X]);
    const top = add(el, [0, -.15, -.02]);
    P('forearm_' + n, 'arm_' + n, C.gold, el).add(loft([[5.45, .78, .84, -.3], [6.0, .92, .98, -.25], [7.15, .8, .86, -.08], [7.5, .55, .6, -.02]], 12, 3.6), [s * 2.83, 0, 0]);
    P('forearm_cuff_' + n, 'forearm_' + n, C.wood, [s * 2.83, 7.3, 0]).add(loft([[7.15, .88, .94, -.08], [7.45, .82, .88, -.05]], 10, 3.6), [s * 2.83, 0, 0])
      .add(loft([[5.3, .72, .78, -.3], [5.62, .86, .92, -.3]], 10, 3.6), [s * 2.83, 0, 0]);
    const bars = P('forearm_bars_' + n, 'forearm_' + n, C.rivet, [s * 3.6, 6.4, -.3]);
    for (let i = 0; i < 3; i++) bars.add(i === 2 ? box(.44, .32, 1.55) : bev(.5, .37, 1.7 - i * .06, .12), [s * (3.62 - i * .02), 6.85 - i * .46, -.42 - i * .03]);
    const hand = P('hand_' + n, 'forearm_' + n, C.gold, wr), hx = s * 2.86;
    hand.add(bev(1.5, 1.15, 1.4, .34), [hx, 4.78, -.42]);
    for (let i = 0; i < 3; i++) hand.add(bev(.44, .84, .46, .14), [hx - s * .48 + s * i * .48, 4.5, -1.17]).add(box(.42, .34, .66), [hx - s * .48 + s * i * .48, 4.03, -.82]);
    hand.add(bev(.46, .9, .5, .14), [hx - s * .8, 4.62, -.7], [0, 0, -s * .12]);
  }

  /* ---- legs: short gold thighs, leather knees, flared boots ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', lx = s * 1.2, hip = [s * 1.0, 5.45, 0], knee = [s * 1.22, 3.75, -.05], ank = [s * 1.35, 1.25, -.1];
    P('leg_' + n, 'body', C.gold, hip).add(beam(hip, knee, 1.15, 1.25, .3, 1.08));
    P('knee_' + n, 'leg_' + n, C.wood, knee).add(cyl(.6, .6, 1.55, 8), knee, side).add(cyl(.36, .36, 1.85, 6), knee, side);
    P('leg_light_' + n, 'leg_' + n, G_.core, [s * 2.05, 3.75, -.05], true).add(cyl(.26, .2, .22, 7), [s * 2.18, 3.75, -.05], [0, 0, -s * X]);
    P('shin_' + n, 'leg_' + n, C.gold, knee)
      .add(loft([[1.28, .9, .98, -.12], [1.75, .84, .9, -.1], [3.0, .64, .72, -.08], [3.55, .6, .68, -.08]], 12, 3.6), [s * 1.32, 0, 0])
      .add(bev(.86, .7, .34, .14), [s * 1.25, 3.3, -.86]).add(cyl(.2, .14, .22, 7), [s * 1.25, 3.3, -1.08], front)
      .add(rivet([s * 2.12, 1.65, -.1], [s, 0, 0], .34));
    P('foot_' + n, 'shin_' + n, C.gold, ank)
      .add(loft([[0, .98, 1.4, -.45], [.38, 1.02, 1.45, -.45], [1.0, .84, 1.08, -.25], [1.38, .66, .76, -.12]], 12, 3.8), [s * 1.42, 0, 0])
      .add(bev(1.5, .46, .5, .17), [s * 1.42, .5, -1.82]);
  }

  for (const p of parts) if (/^(forearm|hand)/.test(p.name)) { const s = /_L$/.test(p.name) ? -1 : 1, c = [s * 2.83, 6.6, -.3];
    const f = v => [c[0] + (v[0] - c[0]) * 1.2 + s * .14, c[1] + (v[1] - c[1]) * 1.12, c[2] + (v[2] - c[2]) * 1.14]; p.tris = p.tris.map(t => t.map(f)); p.pivot = f(p.pivot); }
  /* fit to the target box: footprint centred, feet on Y 0 */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k };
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
// Lasting condition per phase: how far the chest lid stays open and which treasure has been shaken off.
const CONDITION = { phase2: { lid: .45, drop: [] }, phase3: { lid: .9, drop: ['coins_shoulder_L', 'coins_shoulder_R'] } };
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
  // body sinks while thigh and shin take the difference back, so the feet stay on the ground
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .45, 0); M('shin_' + n, 0, c * .55, -c * .15); }); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  let lid = 0, chest = 0, jaw = 0, look = [0, 0];
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b * bo, 1 + .03 * (b * .5 + .5) * bo, 1 + .012 * b * bo); M(head, 0, .05 * Math.sin(u * W - .8), 0);
    R(head, .025 * Math.sin(u * W - .9), .16 * Math.sin(u * W));
    both((n, s) => { R('arm_' + n, .06 * Math.sin(u * W - .6), 0, s * (.04 + .025 * b)); R('forearm_' + n, .07 * Math.sin(u * W - 1.2)); R('hand_' + n, .1 * Math.sin(u * W - 1.8)); M('shoulder_' + n, 0, .07 * Math.sin(u * W - .4), 0); });
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.08 * Math.sin(u * W), .04 * Math.sin(u * W * 2)];
    chest = .06 * Math.sin(u * W * 2); jaw = .05 * Math.max(0, b); cores(1 + .06 * Math.sin(u * W * 3));
  } else if (state === 'walk') {
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .3 * sw); M('leg_' + n, 0, .35 * lift, 0); R('shin_' + n, -.3 * lift); R('foot_' + n, .3 * lift - .12 * sw); R('arm_' + n, -.3 * sw); R('forearm_' + n, -.14 * Math.sin(ph - .7)); R('hand_' + n, -.14 * Math.sin(ph - 1.4)); M('shoulder_' + n, 0, .14 * Math.abs(Math.sin(ph - .9)), 0); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .28, (step - .7) * .32 * bo, 0); R('body', -.05, Math.sin(u * W) * .09, -Math.sin(u * W) * .045); R(head, .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .5) * .035);
    chest = .12 * Math.abs(Math.sin(u * W * 2 - .8)); lid = .12;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .5 * an); M(ROOT, 0, h * 1.0 * bo, 0); R(head, .16 * h * ov); both((n, s) => { R('arm_' + n, -.2 * h, 0, s * .3 * h); R('hand_' + n, -.3 * h); Sc('eye_' + n, 1 + .3 * h, 1 + .3 * h, 1); });
    lid = -.5 * h; chest = .6 * bump(.3, .55, 1.3, T); jaw = .5 * h;
  } else if (state === 'attack') { // double fist slam: slow raise, hang, smash, heave back
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.2, 1.38, T)), slam = sm(1.2, 1.45, T) * (1 - sm(1.85, 2.8, T));
    both((n, s) => { R('arm_' + n, 2.75 * wind + .5 * slam * ov, 0, s * .22 * wind + s * .06 * slam); R('forearm_' + n, .35 * wind + .3 * slam); R('hand_' + n, .3 * wind - .25 * slam); });
    R('body', .2 * wind * an - .6 * slam * ov); R(head, .12 * wind + .2 * slam); legs(.45 * wind + 2.3 * slam);
    chest = .5 * wind - .1 * slam; jaw = .6 * wind + .3 * slam; lid = .35 * (wind + slam); cores(1 + .3 * wind);
  } else if (state === 'attack2') { // coin cannon: lean back, chest charges, lid snaps open and fires
    const wind = sm(0, 1.1, T) * (1 - sm(1.3, 1.45, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.9, 3.0, T));
    R('body', .2 * wind * an - .26 * shot * ov); R(head, .22 * wind - .3 * shot); M(head, Math.sin(T * 30) * .05 * wind, 0, 0);
    both((n, s) => { R('arm_' + n, -.35 * wind + .25 * shot, 0, s * (.45 * wind + .2 * shot)); R('forearm_' + n, .7 * wind); });
    legs(.8 * wind + .3 * shot); chest = -.45 * wind + 1.1 * shot * ov; lid = .5 * wind; jaw = .7 * shot; cores(1 + .35 * wind);
    Sc('coins_head', 1 + .12 * wind * Math.abs(Math.sin(T * 14)), 1 + .3 * wind, 1);
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .12, 0, k * .45); R('body', k * .14, 0, j * .06); R(head, k * .2 * ov, 0, j * .14); both((n, s) => R('arm_' + n, -.2 * k, 0, s * .25 * k)); Sc('body', 1 + j * .06, 1 - j * .07, 1 + j * .06);
    lid = k; chest = .5 * Math.abs(j); jaw = .5 * k; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); both((n, s) => R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .1)); lid = .55; look = [.1 * Math.cos(u * W * 2), .08 * Math.sin(u * W * 2)]; jaw = .3;
  } else if (state === 'stunned') { // downed: weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.6 * k); R('body', -.3 * k); R(head, -.18 * k, 0, .18 * Math.sin(T * 3) * k); both((n, s) => { R('arm_' + n, .3 * k, 0, s * .14 * k); R('forearm_' + n, -.2 * k); }); lid = .75 * k; jaw = .6 * k; chest = .3 * k; cores(1 + (.35 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // shake and swell, then the treasure bursts apart
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .15 * shake, -3.9 * f + bnc * .6, 0); Sc('body', 1 + .12 * shake, 1 + .1 * shake, 1 + .12 * shake);
    R('body', .14 * f, 0, .08 * f); M(head, 0, 1.4 * bump(1.2, 1.55, 2.2, T), -.6 * f); R(head, -.35 * f, .5 * f, .3 * f);
    both((n, s) => { M('arm_' + n, s * 1.6 * f, -.6 * f + bnc, 0); R('arm_' + n, .4 * f, 0, s * .9 * f); M('shoulder_' + n, s * 1.2 * f, bump(1.2, 1.6, 2.4, T) * 2 - 3.2 * sm(1.6, 2.2, T), .8 * f); R('shoulder_' + n, f, 0, s * 1.4 * f);
      M('leg_' + n, s * .7 * f, 3.4 * f - bnc * .6, 0); R('leg_' + n, 1.35 * f, 0, s * .3 * f); M('coins_shoulder_' + n, s * 2 * f, bump(1.2, 1.55, 2.3, T) * 3 - 6 * sm(1.6, 2.3, T), -f); });
    chest = 1.6 * f; lid = sm(1.0, 1.6, T); jaw = sm(1.0, 1.5, T); cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); chest = .9 * bump(1.0, 1.3, 2.0, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * 6.283, 0);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.7 * dip * an); M(ROOT, 0, h * 1.1 * bo, 0); R('body', 0, Math.sin(T * 6) * .14 * up); both((n, s) => { R('arm_' + n, 2.5 * up, 0, s * .55 * up); R('forearm_' + n, .3 * up + .25 * Math.sin(T * 12) * up); }); R(head, .08 * up, 0, .14 * Math.sin(T * 6) * up); lid = -.2 * up; jaw = .8 * up; chest = (.6 + .25 * Math.sin(T * 12)) * up;
  } else if (state === 'taunt') { // signature gesture: bang the chest gem with both fists
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T));
    both((n, s) => { const d = Math.max(0, Math.sin(T * 11 + (s > 0 ? Math.PI : 0))); R('arm_' + n, .75 * k, s * .55 * k, -s * .05 * k); R('forearm_' + n, (.8 + .35 * d) * k, s * .65 * k, 0); }); R('body', .1 * k); R(head, .14 * k); lid = .25 * k; jaw = .5 * k; chest = .2 * k; cores(1 + .18 * k * Math.abs(Math.sin(T * 11)));
  } else if (state === 'entrance') { // rises from a treasure heap, then roars
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    legs(2.0 * (1 - rise)); R('body', -.3 * (1 - rise) + .16 * roar); R(head, -.3 * (1 - rise) + .18 * roar + sh * .02); both((n, s) => { R('arm_' + n, .25 * roar, 0, s * .95 * roar * ov); R('forearm_' + n, .6 * roar); R('hand_' + n, -.3 * roar); R('pipe_' + n, 0, 0, s * .15 * sh); });
    M('body', sh * .06, 0, 0); lid = 1 - sm(1.0, 1.5, T); jaw = roar; chest = .9 * roar;
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .12 * k, sh * .04, 0); R(head, .14 * k, sh * .08, 0); both((n, s) => { R('arm_' + n, .3 * k, 0, s * .85 * k); R('forearm_' + n, .5 * k); R('pipe_' + n, 0, 0, s * .22 * sh); M('shoulder_' + n, 0, .25 * Math.abs(sh), 0); });
    lid = state === 'enrage' ? -.3 * k + .45 * k : .3 * k; jaw = .9 * k; chest = .5 * k; cores(1 + .4 * k);
    if (state === 'phase3') both((n, s) => { const f = sm(.7, 1.7, T); M('coins_shoulder_' + n, s * 1.6 * f, bump(.7, 1.0, 1.7, T) * 1.4 - 7 * f * f, -.4 * f); R('coins_shoulder_' + n, 3 * f, 0, s * 2 * f); });
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    chest += c.lid * f;
    const gone = cond ? 1 : sm(1.6, 1.9, T);
    for (const n of c.drop) Sc(n, 1 - .999 * gone, 1 - .999 * gone, 1 - .999 * gone);
  }
  { const q = S.loop ? u * W : sm(0, S.d, T) * W * 2; R('chest_gear', 0, 0, state === 'idle' || state === 'stun' ? q / 7 * 2 : q); R('back_gear', 0, 0, state === 'idle' || state === 'stun' ? -q / 8 * 2 : -q); }
  R('chest_lid', Math.min(1.3, chest * .6)); M('coins_head', 0, Math.max(0, chest) * .12, 0);
  M('jaw', 0, -.22 * jaw, -.02 * jaw); Sc('mouth_inner', 1, 1 + .35 * jaw, 1);
  both(n => { M('eyelid_' + n, 0, Math.max(0, -lid) * .22 - Math.max(0, lid) * .34, 0); Sc('eyelid_' + n, 1, 1 + Math.max(0, lid) * 2.6, 1); M('eye_pupil_' + n, look[0], look[1], 0); });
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
const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eyelid', 'pipe', 'shoulder', 'shoulder_trim', 'coins_shoulder', 'arm', 'arm_light', 'forearm', 'forearm_cuff', 'forearm_bars', 'hand', 'leg', 'knee', 'leg_light', 'shin', 'foot'];
const REQUIRED = ['body', 'head_or_core', 'jaw', 'mouth_inner', 'chest_lid', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'chest_gear', 'back_gear', 'teeth'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /rivets|trim|bars|coins|light|cuff|bands|ring|eyelid/;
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
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -.5, 'eyes at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  T('Triangles per part', biggest[1] <= spec.partCap, 'largest is ' + biggest[0] + ' with ' + biggest[1] + ', cap ' + spec.partCap);
  const big = model.parts.filter(p => DECOR.test(p.name) && p.triCount > model.map.body.triCount);
  T('Decor cheaper than the body silhouette', !big.length, big.map(p => p.name).join(' ') || 'body has ' + model.map.body.triCount);
  T('Indexed triangles', indexed, 'all parts use index buffers');
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White base colour and COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'vertex colours carry the paint');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(', ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; for (const n of PAIRED) { const p = model.map[n + '_L'], q = model.map[n + '_R']; if (!p || !q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); }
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
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 16; f++) { const ps = pose(state, s.d * f / 16.5, S.personality); for (const [n, v] of Object.entries(ps)) if (n !== S.id && (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005))) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, CONDITION, ROOT, build, pose, glb, parse, selfTest, manifest, gameName, restT, rng, hex2 };
})(typeof window !== 'undefined' ? window : globalThis);
