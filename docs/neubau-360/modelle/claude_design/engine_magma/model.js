/* MagmaSmith engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_MagmaSmith', name: 'MagmaSmith', type: 'BOSS', seed: 11,
  // Height is the brief's 14. Width and depth follow the reference sheet (brief guide value was 12 x 14 x 12).
  size: [12.0, 14, 5.8], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', mouth: 'FF7A1A', lava: 'FF7A1A' },
  palette: { rock: '6E6878', iron: '514B5C', brass: 'FFC445', leather: 'C0713A', belt: '8A4C2A', steel: '8C95AA', copper: 'D2703C', skin: 'F4C9A0', ivory: 'F6EBCB', pupil: '2A2030' },
  personality: { speed: .9, bounce: 1, anticipation: 1.15, overshoot: 1.2 },
  sound: { hum: 48, clonk: 170, whine: 170 }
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
// z of a loft surface at (x, y), so cracks and rivets sit exactly on the curved armour
function surf(rings, e, x, y, sz) {
  let i = 0; while (i < rings.length - 2 && y > rings[i + 1][0]) i++;
  const a = rings[i], b = rings[i + 1], t = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0])));
  const L = k => (a[k] || 0) + ((b[k] || 0) - (a[k] || 0)) * t, w = L(1), d = L(2), z = L(3);
  return z + sz * d * Math.pow(Math.max(0, 1 - Math.pow(Math.min(1, Math.abs(x) / w), e)), 1 / e);
}
function prism(pts, d) { // convex outline in XY, extruded along Z
  const T = [], F = pts.map(p => [p[0], p[1], d / 2]), B = pts.map(p => [p[0], p[1], -d / 2]);
  for (let i = 1; i < pts.length - 1; i++) T.push([F[0], F[i], F[i + 1]], [B[0], B[i + 1], B[i]]);
  for (let i = 0; i < pts.length; i++) { const j = (i + 1) % pts.length; T.push(...quad(B[i], B[j], F[j], F[i])); }
  return orient(T, [pts.reduce((s, p) => s + p[0], 0) / pts.length, pts.reduce((s, p) => s + p[1], 0) / pts.length, 0]);
}
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X];
  // a glowing crack: a zigzag of thin square bars lying half sunk in the surface
  const crack = (p, pts, w) => { for (let i = 0; i < pts.length - 1; i++) { const a = pts[i], v = sub(pts[i + 1], a), L = len(v), y = norm(v), x = norm(cross(y, [0, 0, 1])), z = cross(x, y), m = mul(add(a, pts[i + 1]), .5);
    p.add(box((w || .2) * (i ? .9 : 1.1), L + .06, .18).map(t => t.map(q => add(m, add(add(mul(x, q[0]), mul(y, q[1])), mul(z, q[2])))))); } };
  const jag = a => a.map(v => [v[0] + (rand() - .5) * .14, v[1] + (rand() - .5) * .14]);

  /* ---- torso: huge dark rock chest on a narrow waist ---- */
  const chestR = [[6.2, 1.45, 1.05], [7.0, 1.85, 1.35], [8.8, 2.55, 1.6], [9.8, 2.4, 1.5], [10.45, 1.5, 1.05]];
  const body = P('body', null, C.rock, [0, 5.6, 0]);
  body.add(loft(chestR, 14, 3)).add(loft([[4.7, .9, .75], [5.2, 1.6, 1.1], [5.9, 1.65, 1.12], [6.35, 1.3, .9]], 12, 3));
  P('body_joints', 'body', C.iron, [0, 9.3, 0]).add(cyl(.6, .6, 5.2, 8), [0, 9.3, .1], side).add(cyl(.55, .55, 3.0, 6), [0, 5.1, 0], side)
    .add(cyl(.95, 1.05, .6, 8), [0, 10.45, -.1]);
  const cb = P('cracks_body', 'body', G_.lava, [0, 8.2, -1.6], true);
  for (const s of [-1, 1]) {
    crack(cb, jag([[1.35, 9.75], [1.75, 9.2], [1.55, 8.7], [2.05, 8.15]]).map(q => [s * q[0], q[1], surf(chestR, 3, q[0], q[1], -1) - .02]));
    crack(cb, jag([[1.75, 9.2], [2.2, 9.35]]).map(q => [s * q[0], q[1], surf(chestR, 3, q[0], q[1], -1) - .02]), .17);
    crack(cb, jag([[1.7, 9.6], [1.2, 9.0], [1.8, 8.4], [1.45, 7.6]]).map(q => [s * q[0], q[1], surf(chestR, 3, q[0], q[1], 1) + .02]));
  }

  /* ---- leather apron, belt, anvil ---- */
  P('apron_top', 'body', C.leather, [0, 8.55, -1.6]).add(prism([[-1.25, 6.25], [1.25, 6.25], [1.55, 7.3], [1.3, 8.75], [-1.3, 8.75], [-1.55, 7.3]], .3), [0, 0, -1.6]);
  P('apron_skirt', 'body', C.leather, [0, 6.2, -1.5])
    .add(prism([[-1.35, 6.2], [1.35, 6.2], [1.5, 3.55], [.75, 3.3], [-.75, 3.3], [-1.5, 3.55]].reverse(), .28), [0, 0, -1.6]);
  const seam = P('apron_rivets', 'body', C.brass, [0, 6.2, -1.75]);
  for (const s of [-1, 1]) for (const [x, y] of [[1.15, 8.5], [1.25, 7.35], [1.2, 4.75], [1.25, 3.85]]) seam.add(rivet([s * x, y, -1.74], [0, 0, -1], .13));
  const straps = P('apron_straps', 'body', C.belt, [0, 8.7, -1.6]);
  for (const s of [-1, 1]) crack(straps, [[s * 1.05, 8.5, -1.74], [s * 1.5, 9.95, -1.47], [s * 1.35, 10.5, -.4]], .32);
  P('belt', 'body', C.belt, [0, 6.2, 0]).add(loft([[5.98, 1.78, 1.55, -.14], [6.55, 1.8, 1.57, -.14]], 14, 3.4));
  P('belt_buckle', 'belt', C.brass, [0, 6.26, -1.75]).add(washer(.3, .56, .24, 4), [0, 6.26, -1.8], [0, 0, X / 2]).add(box(.18, .58, .2), [0, 6.26, -1.83]);
  const anvil = P('anvil', 'body', C.steel, [0, 7.5, -1.75]);
  anvil.add(bev(2.3, .55, .85, .12), [.12, 8.12, -2.12]).add(prism([[-1.02, 8.38], [-2.0, 8.3], [-1.02, 7.88]], .55), [0, 0, -2.12])
    .add(bev(.95, .6, .6, .12, 1.2), [.1, 7.62, -2.05]).add(bev(1.7, .36, .75, .1), [.1, 7.22, -2.08]);

  /* chest core: brass gear around a cyan weak point */
  P('chest_gear', 'body', C.brass, [0, 9.3, -1.7]).add(gear(.98, .76, .32, 7), [0, 9.3, -1.66]);
  P('weak_core_1', 'chest_gear', G_.core, [0, 9.3, -1.8], true).add(cyl(.56, .4, .46, 8), [0, 9.3, -1.94], front);

  /* ---- head: friendly face in an iron helmet with brass braces ---- */
  const hz = -.55, fz = hz - 1.06;
  P('head_or_core', 'body', C.skin, [0, 10.4, hz]).add(loft([[10.35, .8, .82, hz], [10.8, 1.08, 1.06, hz], [11.95, 1.1, 1.08, hz], [12.3, .9, .9, hz]], 14, 3.4))
    .add(bev(.34, .36, .3, .12), [0, 11.1, fz - .08]);
  const jaw = P('jaw', 'head_or_core', C.iron, [0, 10.9, hz]);
  jaw.add(loft([[10.0, .7, .72, hz - .1], [10.3, 1.05, 1.05, hz - .06], [10.55, 1.17, 1.13, hz]], 12, 3.4));
  for (const s of [-1, 1]) jaw.add(bev(.26, 1.1, .6, .09), [s * 1.14, 11.05, hz - .4]);
  P('mouth_inner', 'head_or_core', G_.mouth, [0, 10.86, fz - .1], true).add(prism([[-.56, 10.98], [-.34, 10.66], [.34, 10.66], [.56, 10.98]], .24), [0, 0, fz - .1]);
  P('teeth', 'mouth_inner', C.ivory, [0, 10.96, fz - .2]).add(box(.7, .15, .18), [0, 10.9, fz - .16]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .5, ey = 11.45;
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, fz], true).add(cyl(.38, .34, .22, 10), [ex, ey, fz - .06], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, fz - .17]).add(cyl(.2, .15, .16, 8), [ex - s * .03, ey - .02, fz - .22], front);
    P('brow_' + n, 'head_or_core', C.belt, [ex, 11.9, fz - .1]).add(bev(.62, .17, .22, .06), [ex, 11.9, fz - .1], [0, 0, s * .1]);
  }
  const helm = P('helmet', 'head_or_core', C.iron, [0, 12.1, hz]);
  helm.add(loft([[11.95, 1.24, 1.22, hz], [12.45, 1.2, 1.18, hz], [12.9, .88, .86, hz], [13.12, .36, .36, hz]], 12, 2.7)).add(box(2.3, 1.35, .46), [0, 11.4, hz + 1.0]);
  const hb = P('helmet_band', 'helmet', C.brass, [0, 12.05, hz]);
  hb.add(loft([[11.9, 1.32, 1.3, hz], [12.24, 1.33, 1.31, hz]], 12, 3))
    .add(tube([[0, 12.1, hz - 1.26], [0, 12.62, hz - 1.14], [0, 13.04, hz - .64], [0, 13.2, hz], [0, 13.04, hz + .64], [0, 12.62, hz + 1.14], [0, 12.1, hz + 1.26]], .17, 4))
    .add(prism([[-.08, 11.62], [.08, 11.62], [.2, 12.05], [-.2, 12.05]], .2), [0, 0, fz - .2]);
  for (const x of [-.8, .8]) hb.add(rivet([x, 12.07, surf([[11, 1.33, 1.31, hz], [13, 1.33, 1.31, hz]], 3, x, 12, -1)], [x * .2, 0, -1], .12));
  P('helmet_pipe', 'helmet', C.copper, [-.45, 12.9, .1]).add(tube([[-.45, 12.8, .0], [-.7, 13.25, .25], [-1.0, 13.45, .45]], .2, 5))
    .add(cyl(.27, .27, .18, 8), [-1.04, 13.48, .48], [.55, 0, .75]);

  for (const p of parts) if (/^(head_or_core|jaw|mouth_inner|teeth|eye|brow|helmet)/.test(p.name)) {
    const f = v => [v[0] * 1.16, 10.25 + (v[1] - 10.25) * 1.14, hz + (v[2] - hz) * 1.12]; p.tris = p.tris.map(t => t.map(f)); p.pivot = f(p.pivot); }
  /* ---- backpack: brick chimney with a furnace and its hinged door, big cyan gear ---- */
  const cx = -1.75, cz = 1.95;
  P('furnace_box', 'body', C.copper, [cx, 9.6, 1.5]).add(bev(1.75, 2.3, 1.2, .2), [cx, 9.6, cz]);
  P('weak_core_3', 'furnace_box', G_.lava, [cx, 9.5, 2.55], true).add(bev(1.0, 1.05, .26, .2), [cx, 9.5, cz + .64]);
  const door = P('furnace_door', 'furnace_box', C.brass, [cx - .66, 9.5, 2.72]);
  door.add(washer(.72, .92, .2, 4), [cx, 9.5, cz + .8], [0, 0, X / 2]).add(box(.17, 1.1, .17), [cx, 9.5, cz + .82]);
  P('chimney', 'furnace_box', C.copper, [cx, 10.7, cz]).add(cyl(.88, .76, 2.4, 10), [cx, 11.9, cz]);
  P('chimney_rings', 'chimney', C.iron, [cx, 13.05, cz]).add(cyl(1.0, 1.0, .36, 8), [cx, 13.22, cz]).add(cyl(.92, .92, .22, 8), [cx, 12.2, cz]).add(cyl(.95, .95, .26, 8), [cx, 11.0, cz]);
  const cg = P('chimney_fire', 'chimney', G_.lava, [cx, 11.6, cz - .86], true);
  cg.add(prism([[-.3, 11.15], [.3, 11.15], [.3, 11.6], [0, 12.0], [-.3, 11.6]], .24), [cx, 0, cz - .82]);
  P('back_gear', 'body', C.brass, [.45, 8.6, 1.7]).add(gear(1.15, .9, .34, 8), [.45, 8.6, 1.68]);
  P('weak_core_2', 'back_gear', G_.core, [.45, 8.6, 1.8], true).add(cyl(.64, .46, .44, 10), [.45, 8.6, 1.98], back);
  P('back_gear_small', 'body', C.brass, [1.75, 9.7, 1.55]).add(gear(.55, .4, .26, 5), [1.75, 9.7, 1.56]);

  /* ---- arms: round pauldrons with brass rims, banded rock forearms; right fist is a hammer ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const sh = [s * 2.55, 9.5, 0], el = [s * 3.35, 7.85, 0], wr = [s * 3.75, 5.75, -.35], sx = s * 3.05;
    const domeR = [[8.95, 1.22, 1.3], [9.55, 1.34, 1.42], [10.3, 1.05, 1.12], [10.72, .45, .5]];
    P('shoulder_' + n, 'body', C.rock, sh).add(loft(domeR, 14, 2.6), [sx, 0, 0]);
    const rim = P('shoulder_rim_' + n, 'shoulder_' + n, C.brass, [sx, 9.0, 0]);
    rim.add(loft([[8.68, 1.3, 1.38], [9.08, 1.38, 1.46]], 14, 2.6), [sx, 0, 0])
      .add(tube([[sx - s * .95, 10.18, -.55], [sx - s * .2, 10.55, -.72], [sx + s * .55, 10.35, -.82], [sx + s * 1.1, 9.55, -.82]], .17, 4));
    for (const dx of [-.62, .0, .62]) rim.add(rivet([sx + dx, 8.88, surf([[8, 1.38, 1.46], [10, 1.38, 1.46]], 2.6, dx, 9, -1)], [dx * .4, 0, -1], .15));
    P('shoulder_gear_' + n, 'shoulder_' + n, C.brass, [sx + s * 1.25, 9.7, 0]).add(gear(.64, .48, .26, 6), [sx + s * 1.32, 9.7, 0], [0, s * X, 0]);
    P('shoulder_light_' + n, 'shoulder_gear_' + n, G_.core, [sx + s * 1.4, 9.7, 0], true).add(cyl(.33, .24, .26, 8), [sx + s * 1.52, 9.7, 0], [0, 0, -s * X]);
    const cs = P('cracks_shoulder_' + n, 'shoulder_' + n, G_.lava, [sx, 9.6, -1.4], true);
    crack(cs, jag([[-.5, 10.05], [-.1, 9.65], [-.4, 9.25]]).map(q => [sx + q[0], q[1], surf(domeR, 2.6, q[0], q[1], -1) - .02]));
    crack(cs, jag([[-.1, 9.65], [.45, 9.45]]).map(q => [sx + q[0], q[1], surf(domeR, 2.6, q[0], q[1], -1) - .02]), .17);
    P('arm_' + n, 'body', C.iron, sh).add(beam(sh, el, .95, 1.0, .28));
    P('elbow_' + n, 'arm_' + n, C.brass, el).add(cyl(.68, .68, 1.25, 8), el, side).add(cyl(.34, .34, 1.5, 6), el, side);
    const faR = [[5.65, .92, .98, -.34], [6.15, 1.1, 1.16, -.3], [7.3, .94, 1.0, -.1], [7.7, .62, .66, -.02]];
    const fx = s * 3.65;
    P('forearm_' + n, 'arm_' + n, C.rock, el).add(loft(faR, 12, 3.4), [fx, 0, 0]);
    const bd = P('forearm_bands_' + n, 'forearm_' + n, C.brass, [fx, 6.5, -.3]);
    bd.add(loft([[5.75, 1.08, 1.14, -.33], [6.18, 1.18, 1.24, -.3]], 10, 3.4), [fx, 0, 0]).add(loft([[7.0, 1.05, 1.11, -.14], [7.36, 1.0, 1.06, -.1]], 10, 3.4), [fx, 0, 0]);
    for (const dx of [-.5, .5]) bd.add(rivet([fx + dx, 5.96, -1.53], [0, 0, -1], .14)).add(rivet([fx + dx, 7.17, -1.22], [0, 0, -1], .12));
    const cf = P('cracks_forearm_' + n, 'forearm_' + n, G_.lava, [fx, 6.6, -1.3], true);
    crack(cf, jag([[-.45, 6.9], [.05, 6.6], [-.2, 6.3], [.35, 6.15]]).map(q => [fx + q[0], q[1], surf(faR, 3.4, q[0], q[1], -1) - .02]));
    P('hose_' + n, 'arm_' + n, C.copper, [s * 3.3, 9.0, .9]).add(tube([[s * 2.7, 9.0, .9], [s * 3.9, 8.75, 1.15], [s * 4.45, 7.9, .95], [s * 4.45, 7.0, .45], [s * 4.1, 6.6, .1]], .25, 5))
      .add(cyl(.34, .34, .28, 6), [s * 4.36, 6.9, .4], [-.5, 0, s * .45]);
  }
  for (const p of parts) if (/^(shoulder|cracks_shoulder)/.test(p.name)) { const s = /_L$/.test(p.name) ? -1 : 1, c = [s * 3.05, 9.6, 0];
    const f = v => [c[0] + (v[0] - c[0]) * 1.1, c[1] + (v[1] - c[1]) * 1.1, c[2] + (v[2] - c[2]) * 1.08]; p.tris = p.tris.map(t => t.map(f)); p.pivot = f(p.pivot); }
  /* left hand: heavy iron gauntlet with curled fingers */
  const hand = P('hand_L', 'forearm_L', C.iron, [-3.75, 5.7, -.35]);
  hand.add(bev(1.45, 1.15, 1.35, .38), [-3.75, 4.95, -.45]);
  for (let i = 0; i < 3; i++) { const x = -3.75 - .46 + i * .46; hand.add(bev(.42, .78, .46, .15), [x, 4.55, -1.1], [.18, 0, 0]).add(box(.38, .34, .66), [x, 4.14, -.8]); }
  hand.add(bev(.46, .95, .52, .15), [-2.92, 4.75, -.75], [0, 0, .22]);
  /* right hand: the signature hammer block, exaggerated on purpose */
  const hm = [4.35, 4.2, -.55], tilt = [0, 0, .22];
  const T_ = v => add(rot(v, tilt), hm);
  P('hammer_neck', 'forearm_R', C.iron, [3.75, 5.75, -.35]).add(cyl(.66, .74, .95, 10), [3.85, 5.55, -.4], [0, 0, .15]);
  const ham = P('hammer_head', 'forearm_R', C.rock, [3.9, 5.5, -.4]);
  ham.add(bev(3.0, 2.35, 2.55, .42), hm, tilt);
  const hbd = P('hammer_bands', 'hammer_head', C.brass, [3.9, 5.3, -.5]);
  hbd.add(bev(3.14, .42, 2.69, .12), T_([0, .34, 0]), tilt);
  for (const x of [-.75, .75]) hbd.add(rivet(T_([x, .34, -1.34]), [0, 0, -1], .17));
  const ch = P('cracks_hammer', 'hammer_head', G_.lava, hm, true);
  for (const path of [[[-1.3, .85], [-.6, -.15], [-.75, -.35], [-.2, -.9]], [[-.6, -.15], [.15, -.3], [.55, -.2], [1.2, -.35]], [[.55, -.2], [.4, -.85]]]) crack(ch, jag(path).map(q => T_([q[0], q[1], -1.28])), .24);
  for (const path of [[[-.8, -.5], [-.1, 0], [.9, .4]]]) crack(ch, path.map(q => T_([1.51, q[1], q[0]])), .24);

  for (const p of parts) if (/^(hammer|cracks_hammer)/.test(p.name)) { const c = [3.9, 5.5, -.45];
    const f = v => [c[0] + (v[0] - c[0]) * 1.15, c[1] + (v[1] - c[1]) * 1.12, c[2] + (v[2] - c[2]) * 1.12]; p.tris = p.tris.map(t => t.map(f)); p.pivot = f(p.pivot); }
  /* ---- legs: stubby rock pillars with brass knee rings and cyan lights ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.1, 5.1, 0], knee = [s * 1.5, 3.3, -.05], ank = [s * 1.7, 1.25, -.1];
    P('leg_' + n, 'body', C.iron, hip).add(beam(hip, knee, 1.15, 1.25, .34, 1.1));
    P('knee_' + n, 'leg_' + n, C.brass, knee).add(cyl(.7, .7, 1.5, 8), knee, side);
    P('leg_light_' + n, 'leg_' + n, G_.core, [s * 2.3, 3.3, -.05], true).add(cyl(.4, .3, .24, 8), [s * 2.36, 3.3, -.05], [0, 0, -s * X]);
    const shR = [[1.15, 1.02, 1.1, -.15], [1.7, 1.05, 1.1, -.12], [2.75, .78, .86, -.08], [3.05, .6, .68, -.08]];
    const lx = s * 1.68;
    P('shin_' + n, 'leg_' + n, C.rock, knee).add(loft(shR, 12, 3.4), [lx, 0, 0]);
    const ksc = P('cracks_shin_' + n, 'shin_' + n, G_.lava, [lx, 2.0, -1.2], true);
    crack(ksc, jag([[-.3, 2.6], [.15, 2.2], [-.15, 1.9], [.2, 1.55]]).map(q => [lx + q[0], q[1], surf(shR, 3.4, q[0], q[1], -1) - .02]));
    const ft = P('foot_' + n, 'shin_' + n, C.iron, ank);
    ft.add(loft([[0, 1.15, 1.55, -.45], [.45, 1.2, 1.6, -.45], [1.0, 1.02, 1.25, -.28], [1.35, .8, .9, -.12]], 12, 3.6), [s * 1.75, 0, 0]);
    P('foot_band_' + n, 'foot_' + n, C.brass, [s * 1.75, 1.1, -.2]).add(loft([[.96, 1.1, 1.34, -.28], [1.2, .98, 1.16, -.21]], 12, 3.6), [s * 1.75, 0, 0]);
  }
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
// Lasting condition per phase: how far the furnace door stays open.
const CONDITION = { phase2: { lid: .75, drop: [] }, phase3: { lid: 1.25, drop: ['shoulder_gear_L', 'shoulder_gear_R'] } };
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
  const HAND = n => n === 'R' ? 'hammer_head' : 'hand_L';
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce, head = 'head_or_core';
  // body sinks while thigh and shin take the difference back, so the feet stay on the ground
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .45, 0); M('shin_' + n, 0, c * .55, -c * .15); }); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  let lid = 0, chest = 0, jaw = 0, look = [0, 0];
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b * bo, 1 + .03 * (b * .5 + .5) * bo, 1 + .012 * b * bo); M(head, 0, .05 * Math.sin(u * W - .8), 0);
    R(head, .025 * Math.sin(u * W - .9), .16 * Math.sin(u * W));
    both((n, s) => { R('arm_' + n, .06 * Math.sin(u * W - .6), 0, s * (.04 + .025 * b)); R('forearm_' + n, .07 * Math.sin(u * W - 1.2)); R(HAND(n), .1 * Math.sin(u * W - 1.8)); M('shoulder_' + n, 0, .07 * Math.sin(u * W - .4), 0); });
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.08 * Math.sin(u * W), .04 * Math.sin(u * W * 2)];
    chest = .06 * Math.sin(u * W * 2); jaw = .05 * Math.max(0, b); cores(1 + .06 * Math.sin(u * W * 3));
  } else if (state === 'walk') {
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .3 * sw); M('leg_' + n, 0, .35 * lift, 0); R('shin_' + n, -.3 * lift); R('foot_' + n, .3 * lift - .12 * sw); R('arm_' + n, -.3 * sw); R('forearm_' + n, -.14 * Math.sin(ph - .7)); R(HAND(n), -.14 * Math.sin(ph - 1.4)); M('shoulder_' + n, 0, .14 * Math.abs(Math.sin(ph - .9)), 0); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .28, (step - .7) * .32 * bo, 0); R('body', -.05, Math.sin(u * W) * .09, -Math.sin(u * W) * .045); R(head, .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .5) * .035);
    chest = .12 * Math.abs(Math.sin(u * W * 2 - .8)); lid = .12;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .5 * an); M(ROOT, 0, h * 1.0 * bo, 0); R(head, .16 * h * ov); both((n, s) => { R('arm_' + n, -.2 * h, 0, s * .3 * h); R(HAND(n), -.3 * h); Sc('eye_' + n, 1 + .3 * h, 1 + .3 * h, 1); });
    lid = -.5 * h; chest = .6 * bump(.3, .55, 1.3, T); jaw = .5 * h;
  } else if (state === 'attack') { // double fist slam: slow raise, hang, smash, heave back
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.2, 1.38, T)), slam = sm(1.2, 1.45, T) * (1 - sm(1.85, 2.8, T));
    R('arm_R', 2.7 * wind + .75 * slam * ov, 0, .3 * wind + .08 * slam); R('forearm_R', .45 * wind + .25 * slam); R('hammer_head', .3 * wind - .2 * slam);
    R('arm_L', -.45 * wind + .35 * slam, 0, -.4 * wind - .2 * slam); R('forearm_L', .5 * wind);
    R('body', .2 * wind * an - .5 * slam * ov, -.34 * wind + .2 * slam); R(head, .12 * wind + .2 * slam); legs(.45 * wind + 2.3 * slam);
    chest = .5 * wind - .1 * slam; jaw = .6 * wind + .3 * slam; lid = .35 * (wind + slam); cores(1 + .3 * wind);
  } else if (state === 'attack2') { // lava mortar: lean forward, the chimney swells and fires
    const wind = sm(0, 1.1, T) * (1 - sm(1.3, 1.45, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.9, 3.0, T));
    R('body', -.3 * wind * an + .2 * shot * ov); R(head, .22 * wind - .2 * shot); M(head, Math.sin(T * 30) * .05 * wind, 0, 0);
    both((n, s) => { R('arm_' + n, -.35 * wind + .25 * shot, 0, s * (.45 * wind + .2 * shot)); R('forearm_' + n, .7 * wind); });
    legs(.8 * wind + .3 * shot); chest = -.45 * wind + 1.1 * shot * ov; lid = .5 * wind; jaw = .7 * shot; cores(1 + .35 * wind);
    Sc('chimney', 1 + .12 * wind * Math.abs(Math.sin(T * 14)), 1 + .3 * wind, 1);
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
      M('leg_' + n, s * .7 * f, 3.4 * f - bnc * .6, 0); R('leg_' + n, 1.35 * f, 0, s * .3 * f); M('shoulder_gear_' + n, s * 2 * f, bump(1.2, 1.55, 2.3, T) * 3 - 6 * sm(1.6, 2.3, T), -f); });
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
    legs(2.0 * (1 - rise)); R('body', -.3 * (1 - rise) + .16 * roar); R(head, -.3 * (1 - rise) + .18 * roar + sh * .02); both((n, s) => { R('arm_' + n, .25 * roar, 0, s * .95 * roar * ov); R('forearm_' + n, .6 * roar); R(HAND(n), -.3 * roar); R('hose_' + n, 0, 0, s * .15 * sh); });
    M('body', sh * .06, 0, 0); lid = 1 - sm(1.0, 1.5, T); jaw = roar; chest = .9 * roar;
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .12 * k, sh * .04, 0); R(head, .14 * k, sh * .08, 0); both((n, s) => { R('arm_' + n, .3 * k, 0, s * .85 * k); R('forearm_' + n, .5 * k); R('hose_' + n, 0, 0, s * .22 * sh); M('shoulder_' + n, 0, .25 * Math.abs(sh), 0); });
    lid = state === 'enrage' ? -.3 * k + .45 * k : .3 * k; jaw = .9 * k; chest = .5 * k; cores(1 + .4 * k);
    if (state === 'phase3') both((n, s) => { const f = sm(.7, 1.7, T); M('shoulder_gear_' + n, s * 1.6 * f, bump(.7, 1.0, 1.7, T) * 1.4 - 7 * f * f, -.4 * f); R('shoulder_gear_' + n, 3 * f, 0, s * 2 * f); });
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
  R('furnace_door', 0, -Math.max(0, Math.min(1.9, chest * 1.5)), 0); M('chimney', 0, Math.max(0, chest) * .08, 0);
  { const q = S.loop ? u * W : sm(0, S.d, T) * W * 2; R('back_gear_small', 0, 0, state === 'idle' || state === 'stun' ? q / 7 * 2 : q); }
  M('jaw', 0, -.17 * jaw, -.02 * jaw); Sc('mouth_inner', 1 + .08 * jaw, 1 + .7 * jaw, 1);
  both(n => { const shut = Math.max(0, lid); M('brow_' + n, 0, Math.max(0, -lid) * .18 - shut * .2, 0); Sc('eye_' + n, 1, 1 - .85 * Math.min(1, shut), 1); M('eye_pupil_' + n, look[0], look[1], 0); });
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
const PAIRED = ['eye', 'eye_pupil', 'brow', 'shoulder', 'shoulder_rim', 'shoulder_gear', 'shoulder_light', 'arm', 'elbow', 'forearm', 'forearm_bands', 'hose', 'leg', 'knee', 'leg_light', 'shin', 'foot', 'foot_band'];
const REQUIRED = ['body', 'head_or_core', 'jaw', 'mouth_inner', 'teeth', 'helmet', 'anvil', 'apron_top', 'apron_skirt', 'hammer_head', 'hand_L', 'chimney', 'furnace_door', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'chest_gear', 'back_gear'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /rivets|cracks|bands|light|rim|rings|straps|brow/;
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
  let sym = 0, pairs = 0; const axis2 = model.map.body.bounds.min[0] + model.map.body.bounds.max[0]; for (const n of PAIRED) { const p = model.map[n + '_L'], q = model.map[n + '_R']; if (!p || !q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0] - axis2), Math.abs(p.bounds.max[0] + q.bounds.min[0] - axis2), Math.abs(p.bounds.min[1] - q.bounds.min[1])); }
  T('Mirror symmetry L and R', sym < .15, 'worst ' + sym.toFixed(3) + ' studs over ' + pairs + ' pairs');
  return { rows, ok: rows.every(r => r.ok), tri, box, bytes, symmetry: sym };
}

/* ---------- manifest ---------- */
function manifest(model, test) {
  const S = model.spec, r3 = a => a.map(v => +v.toFixed(3));
  return { id: S.id, type: S.type, unit: '1 = 1 stud', front: '-Z', total_triangles: test.tri, budget: S.budget, bbox: r3(test.box), ground_offset: 0, symmetry_error: +test.symmetry.toFixed(3), fit_scale_per_axis: r3(model.fitScale),
    parts: model.parts.map(p => ({ name: p.name, game_name: gameName(model, p), triangles: p.triCount, vertices: p.geo.pos.length / 3, size: r3(p.size), pivot: r3(p.pivot), parent: p.parent || S.id, colour: '#' + p.hex, glow: p.glow, roblox_material: p.glow ? 'Neon' : 'SmoothPlastic' })),
    roblox_joints: model.parts.map(p => ({ name: 'j_' + p.name, part0: p.parent || S.id, part1: p.name, c0_offset: r3(restT(model, p)), c1_offset: [0, 0, 0] })),
    phases: [{ phase: 1, note: 'as exported' }, { phase: 2, note: 'furnace_door open, lava drips' }, { phase: 3, note: 'game recolours hammer_head to Neon FF7A1A, furnace_door fully open, confetti' }],
    clips: Object.entries(STATES).map(([name, s]) => ({ name, duration_s: s.d, loop: !!s.loop })).concat([{ name: 'attack1', duration_s: STATES.attack.d, loop: false }]),
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 16; f++) { const ps = pose(state, s.d * f / 16.5, S.personality); for (const [n, v] of Object.entries(ps)) if (n !== S.id && (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005))) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, CONDITION, ROOT, build, pose, glb, parse, selfTest, manifest, gameName, restT, rng, hex2 };
})(typeof window !== 'undefined' ? window : globalThis);
