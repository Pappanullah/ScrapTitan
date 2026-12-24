/* RaketenRoller engine: spec, geometry kit, builder, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan11_RaketenRoller', name: 'RaketenRoller', type: 'TITAN', seed: 11,
  // width and depth follow the reference views; the brief's guide value was 24 x 30 x 24
  size: [19.2, 30, 14.2], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { white: 'F4F5F7', seam: 'BFC5CF', red: 'E2462F', redDark: 'B8301F', orange: 'FF9A2B', gold: 'E0A52E', goldLight: 'F6C95A', brass: 'B9822A', copper: 'B9693A',
             tyre: '2E323C', tread: '474D5A', iris: '2F6FB0', pupil: '17203A', shine: 'FFFFFF', cyan: '8ADCE8', teal: '49BFD0', dark: '3D3440' },
  dims: { axleY: 3.75, wheelR: 3.75, eyeY: 16.7, eyeR: 1.95, legX: 2.9, wingX: 9.6 },
  personality: { speed: 1, bounce: .8, anticipation: 1.2, overshoot: .7 },
  sound: { hum: 62, clonk: 180, whine: 210 }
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
   Reference mapping: front view of ref_01, 15.9 px = 1 stud. Front is -Z, the character's left is -X. */
function sphereish(rx, ry, rz, seg, rings) {
  const T = [];
  const V = (i, j) => { const la = -Math.PI / 2 + Math.PI * j / rings, lo = i / seg * Math.PI * 2; return [Math.cos(la) * Math.cos(lo) * rx, Math.sin(la) * ry, Math.cos(la) * Math.sin(lo) * rz]; };
  for (let j = 0; j < rings; j++) for (let i = 0; i < seg; i++) {
    const a = V(i, j), b = V(i + 1, j), c = V(i + 1, j + 1), d = V(i, j + 1);
    if (len(sub(a, b)) > 1e-3) T.push([a, b, c]); if (len(sub(c, d)) > 1e-3) T.push([a, c, d]);
  }
  return orient(T, [0, 0, 0]);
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
function prism(pts, z0, z1) { // convex polygon in XY, extruded along Z
  const T = [], n = pts.length, F = pts.map(p => [p[0], p[1], z0]), B = pts.map(p => [p[0], p[1], z1]);
  for (let i = 1; i < n - 1; i++) T.push([F[0], F[i], F[i + 1]], [B[0], B[i], B[i + 1]]);
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...quad(F[i], F[j], B[j], B[i])); }
  const c = pts.reduce((s, p) => [s[0] + p[0] / n, s[1] + p[1] / n], [0, 0]);
  return orient(T, [c[0], c[1], (z0 + z1) / 2]);
}
const HULL = [[3.9, 9.2], [4.65, 10.3], [5.2, 11.7], [5.48, 13.4], [5.55, 15.2], [5.4, 17.4], [5.05, 19.4], [4.6, 21.2], [4.25, 22.3]];
const NOSE = [[4.35, 22.2], [3.8, 23.6], [2.95, 25.0], [1.95, 26.2], [.95, 27.0]];
const radOf = prof => y => { if (y <= prof[0][1]) return prof[0][0]; for (let i = 0; i < prof.length - 1; i++) if (y <= prof[i + 1][1]) return prof[i][0] + (prof[i + 1][0] - prof[i][0]) * (y - prof[i][1]) / (prof[i + 1][1] - prof[i][1]); return prof[prof.length - 1][0]; };
const hullR = radOf(HULL), noseR = radOf(NOSE);
/* a curved plate lying on the hull: rows of [y, uFrom, uTo] in studs of arc around angle a0 (0 = front),
   mirrored by s, standing from o0 to o1 above the surface. Only the outer skin and the rim are built. */
function shell(a0, s, rows, o0, o1, n) {
  const T = [], at = (j, i, o) => { const [y, u0, u1] = rows[j], r = hullR(y), a = s * (a0 + (u0 + (u1 - u0) * i / n) / r); return [Math.sin(a) * (r + o), y, -Math.cos(a) * (r + o)]; };
  const face = (a, b, c, d, inside) => T.push(...orient(quad(a, b, c, d), inside));
  for (let j = 0; j < rows.length - 1; j++) for (let i = 0; i < n; i++) {
    const m = mul(add(add(at(j, i, o0), at(j + 1, i + 1, o1)), add(at(j, i + 1, o1), at(j + 1, i, o0))), .25);
    face(at(j, i, o1), at(j, i + 1, o1), at(j + 1, i + 1, o1), at(j + 1, i, o1), m);
    if (i === 0) face(at(j, 0, o0), at(j, 0, o1), at(j + 1, 0, o1), at(j + 1, 0, o0), m);
    if (i === n - 1) face(at(j, n, o0), at(j, n, o1), at(j + 1, n, o1), at(j + 1, n, o0), m);
    if (j === 0) face(at(0, i, o0), at(0, i + 1, o0), at(0, i + 1, o1), at(0, i, o1), m);
    if (j === rows.length - 2) face(at(j + 1, i, o0), at(j + 1, i + 1, o0), at(j + 1, i + 1, o1), at(j + 1, i, o1), m);
  }
  return T;
}

function build(spec) {
  const C = spec.palette, G0 = spec.glow, D = spec.dims, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, AY = D.axleY;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // face towards -Z
  const jit = () => (rand() - .5) * .07;
  // rivets on a surface of revolution, angle 0 = front
  const ringRivets = (p, y, rad, angles, size) => { for (const a of angles) { const n = [Math.sin(a), 0, -Math.cos(a)], yy = y + jit(); p.add(rivet([n[0] * rad, yy, n[2] * rad], n, size)); } };
  const around = (n, off) => Array.from({ length: n }, (_, i) => i / n * Math.PI * 2 + (off || 0));

  /* ---- hull (body): pivots on the wheel axle so it can lean like a unicycle ---- */
  P('body', null, C.white, [0, AY, 0]).add(lathe(HULL, 24));
  const seams = P('hull_seams', 'body', C.seam, [0, 15.5, 0]);
  for (const y of [13.9, 19.3]) seams.add(washerY(hullR(y) - .12, hullR(y) + .07, .18, 24), [0, y, 0]);
  const hr = P('hull_rivets', 'body', C.goldLight, [0, 15.5, 0]);
  ringRivets(hr, 19.8, hullR(19.8), around(14, .22), .2);
  ringRivets(hr, 14.4, hullR(14.4), around(14, 0).filter(a => Math.cos(a) < .75), .2);

  /* ---- nose cone (head), antenna and the top core ---- */
  P('head', 'body', C.red, [0, 22.3, 0]).add(lathe(NOSE, 24));
  P('head_cap', 'head', C.gold, [0, 27.0, 0]).add(lathe([[1.15, 26.8], [1.05, 27.15], [.55, 27.5], [.35, 27.6]], 12));
  const nr = P('head_rivets', 'head', C.goldLight, [0, 23.2, 0]);
  ringRivets(nr, 23.1, noseR(23.1), around(12, .26), .18);
  P('antenna', 'head_cap', C.brass, [0, 27.5, 0]).add(cyl(.19, .17, 1.7, 6), [0, 28.2, 0]).add(cyl(.38, .38, .28, 8), [0, 28.9, 0]);
  P('weak_core_3', 'antenna', G0.core, [0, 29.0, 0], true).add(sphereish(.66, .66, .66, 10, 8), [0, 29.55, 0]);
  const gy = 24.7, gz = -noseR(gy);
  P('armor_plate_5', 'head', C.gold, [0, gy, gz]).add(gear(1.3, 1.02, .7, 9), [0, gy, gz - .05], [.5, 0, 0]);
  P('badge_lens', 'armor_plate_5', C.cyan, [0, gy, gz - .4]).add(disc(.66, .56, .42, 12), [0, gy, gz - .35], [.5, 0, 0]);

  /* ---- the one big eye in its porthole ---- */
  const EY = D.eyeY, ER = D.eyeR, ez = -5.55;
  P('eye_frame', 'body', C.gold, [0, EY, -5.4]).add(washer(ER + .2, ER + 1.1, 1.6, 22), [0, EY, ez + .2]);
  const er = P('eye_frame_rivets', 'eye_frame', C.brass, [0, EY, -6.2]);
  for (const a of around(10, .31)) er.add(rivet([Math.cos(a) * (ER + .66), EY + Math.sin(a) * (ER + .66), ez - .6], [0, 0, -1], .2));
  P('eye_halo', 'eye_frame', C.cyan, [0, EY, -6.1]).add(washer(ER - .08, ER + .24, .36, 22), [0, EY, -6.1]);
  P('eye', 'body', G0.eye, [0, EY, -5.95], true).add(disc(ER, ER - .08, .46, 22), [0, EY, -5.95]);
  P('eye_iris', 'eye', C.iris, [0, EY, -6.2]).add(disc(1.12, 1.05, .2, 18), [0, EY - .06, -6.24]);
  P('eye_pupil', 'eye', C.pupil, [0, EY, -6.35]).add(disc(.68, .62, .18, 14), [0, EY - .1, -6.38]);
  P('eye_shine', 'eye_pupil', C.shine, [0, EY, -6.5]).add(disc(.3, .26, .2, 10), [-.34, EY + .3, -6.5]).add(disc(.15, .13, .2, 8), [.36, EY - .42, -6.5]);
  const lid = []; for (let i = 0; i <= 8; i++) { const a = X + (i - 4) * .26; lid.push([Math.cos(a) * (ER + .5), EY + Math.sin(a) * (ER + .5), -6.45]); }
  P('eyelid', 'body', C.goldLight, [0, EY + ER + .5, -6.45]).add(tube(lid, .26, 5));

  /* ---- front hatch with inner gears and the chest core ---- */
  const HY0 = 10.95, HY1 = 13.65, HM = (HY0 + HY1) / 2, ys = [HY0, 11.85, 12.75, HY1], hz = -hullR(HM);
  P('hatch_hole', 'body', C.dark, [0, HM, hz]).add(shell(0, 1, ys.map(y => [y, -2.1, 2.1]), -.05, .14, 6));
  P('inner_gears', 'body', C.brass, [0, HM, hz - .25]).add(gear(.85, .62, .24, 9), [-1.35, HM + .35, hz + .08]).add(gear(.85, .62, .24, 9), [1.35, HM - .35, hz + .08]);
  P('weak_core_1', 'body', G0.core, [0, HM, hz - .2], true).add(disc(.98, .7, .42, 14), [0, HM, hz - .2]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    // s mirrors the angle: L sits at -X, hinged on its outer edge
    const hinge = s * 2.3 / hullR(HM), hp = [Math.sin(hinge) * (hullR(HM) + .5), HM, -Math.cos(hinge) * (hullR(HM) + .5)];
    P('hatch_door_' + n, 'body', C.white, hp).add(shell(0, s, ys.map(y => [y, .05, 2.3]), .46, .72, 4));
    const dr = P('hatch_rivets_' + n, 'hatch_door_' + n, C.goldLight, hp);
    for (const [u, y] of [[.4, HY0 + .35], [1.95, HY0 + .35], [.4, HY1 - .35], [1.95, HY1 - .35]]) { const r = hullR(y), a = s * u / r, nn = [Math.sin(a), 0, -Math.cos(a)]; dr.add(rivet([nn[0] * (r + .72), y, nn[2] * (r + .72)], nn, .17)); }
  }

  /* ---- armour bands and the red skirt ---- */
  P('armor_plate_1', 'body', C.gold, [0, 21.7, 0]).add(washerY(4.1, 4.92, 1.15, 24), [0, 21.75, 0]);
  ringRivets(P('band_rivets_1', 'armor_plate_1', C.goldLight, [0, 21.7, 0]), 21.75, 4.9, around(14, .1), .32);
  P('armor_plate_2', 'body', C.gold, [0, 10.3, 0]).add(washerY(4.3, 5.12, 1.0, 24), [0, 10.3, 0]);
  ringRivets(P('band_rivets_2', 'armor_plate_2', C.goldLight, [0, 10.3, 0]), 10.3, 5.1, around(14, .1), .32);
  P('armor_plate_8', 'body', C.red, [0, 9.3, 0]).add(lathe([[2.4, 8.25], [3.9, 8.7], [4.6, 9.5], [4.35, 9.95]], 22));

  /* ---- fins and flame panels, mirrored from one definition ---- */
  for (const [s, n, wi, fi] of [[-1, 'L', 3, 6], [1, 'R', 4, 7]]) {
    const m = pts => pts.map(p => [p[0] * s, p[1]]);
    const wing = P('armor_plate_' + wi, 'body', C.red, [s * 4.9, 19, 0]);
    const sweep = t => t.map(tr => tr.map(v => add(rot(sub(v, [s * 4.5, 0, 0]), [0, -s * .62, 0]), [s * 4.5, 0, 0])));
    wing.add(sweep(prism(m([[4.2, 21.5], [9.8, 21.1], [10.5, 20.2], [5.0, 16.0]]), -.45, .45))).add(sweep(prism(m([[4.9, 16.2], [10.5, 20.2], [11.2, 14.4], [10.5, 13.8]]), -.45, .45)));
    P('fin_inlay_' + n, 'armor_plate_' + wi, C.white, [s * 6.5, 19, 0]).add(sweep(prism(m([[4.7, 20.4], [9.3, 20.15], [9.8, 19.5], [5.0, 17.2]]), -.58, .58)));
    const flame = P('armor_plate_' + fi, 'body', C.red, [s * 4.6, 12.5, -2.6]);
    const core = P('flame_core_' + n, 'armor_plate_' + fi, C.orange, [s * 4.6, 12.0, -2.6]);
    for (const [a0, k] of [[.86, 1], [2.3, -1]]) { // one group on the front, one on the back
      const R = rows => rows.map(([y, u0, u1]) => k > 0 ? [y, u0, u1] : [y, -u1, -u0]);
      flame.add(shell(a0, s, R([[10.7, -1.8, 1.7], [11.8, -2.1, 2.3], [12.8, -.5, 2.45]]), -.05, .2, 4));
      flame.add(shell(a0, s, R([[12.8, .7, 2.45], [14.2, .85, 2.3], [15.6, .45, 1.65], [16.9, 1.1, 1.3]]), -.05, .2, 2)); // tall outer tongue
      flame.add(shell(a0, s, R([[12.8, -.5, .7], [13.9, -.75, .15], [15.1, -.25, -.05]]), -.05, .2, 2));
      flame.add(shell(a0, s, R([[11.6, -2.1, -.9], [12.9, -2.3, -1.6], [14.0, -1.7, -1.5]]), -.05, .19, 1));
      core.add(shell(a0, s, R([[11.0, -.8, 1.15], [12.0, -.75, 1.6], [13.1, .5, 1.62]]), .1, .3, 3));
      core.add(shell(a0, s, R([[13.1, .95, 1.62], [14.3, 1.05, 1.45], [15.2, .95, 1.1]]), .1, .3, 1));
      core.add(shell(a0, s, R([[13.1, -.05, .5], [14.0, -.1, .08]]), .1, .29, 1));
    }
  }

  /* ---- what shows once armour is gone: dark openings with brass cogs, flush under the plates ---- */
  P('gap_collar', 'body', C.dark, [0, 21.7, 0]).add(washerY(hullR(21.7) - .15, hullR(21.7) + .12, .7, 24), [0, 21.75, 0]);
  for (const [st, n] of [[-1, 'L'], [1, 'R']]) {
    P('gap_side_' + n, 'body', C.dark, [st * 4.6, 11.7, -2.6]).add(shell(.86, st, [[10.9, -1.3, 1.1], [11.7, -1.6, 1.5], [12.6, -.9, 1.3]], -.05, .12, 4));
    const a = st * .86, r = hullR(11.7) + .1, c = [Math.sin(a) * r, 11.7, -Math.cos(a) * r];
    P('gap_gear_' + n, 'gap_side_' + n, C.brass, c).add(gear(.72, .52, .18, 8), c, [0, -a, 0]);
  }
  P('gap_nose', 'head', C.dark, [0, gy, gz]).add(disc(.82, .82, .3, 12), [0, gy, gz + .05], [.5, 0, 0]);

  /* ---- arms: shoulder disc, two segments, red cuff, three finger hand ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', sh = [s * 5.5, 12.9, -.4], el = [s * 7.15, 11.25, -.75], wr = [s * 7.3, 9.3, -.9];
    P('arm_' + n, 'body', C.gold, sh).add(cyl(1.05, 1.05, .9, 14), sh, [0, 0, X]).add(beam(sh, el, .72, .72, .2)).add(sphereish(.58, .58, .58, 8, 6), el).add(beam(el, wr, .68, .68, .2));
    P('arm_pin_' + n, 'arm_' + n, C.brass, sh).add(cyl(.45, .45, .4, 10), [s * 6.05, 12.9, -.4], [0, 0, X]).add(cyl(.3, .3, 1.35, 8), el, [X, 0, 0]);
    P('cuff_' + n, 'arm_' + n, C.red, [s * 7.3, 9.6, -.9]).add(lathe([[.95, -.9], [1.2, -.65], [1.2, .65], [.9, .9]], 12), [s * 7.3, 8.9, -.9]);
    P('cuff_ring_' + n, 'cuff_' + n, C.goldLight, [s * 7.3, 8.9, -.9]).add(washerY(1.12, 1.32, .26, 12), [s * 7.3, 8.25, -.9]);
    const hand = P('hand_' + n, 'cuff_' + n, C.gold, [s * 7.3, 8.0, -.9]);
    hand.add(bev(1.85, 1.2, 1.65, .35), [s * 7.3, 7.45, -.9]);
    for (const [dx, dz, len_] of [[-.62, -.42, 1.4], [.62, -.42, 1.4], [0, .68, 1.15]]) hand.add(beam([s * 7.3 + dx, 7.2, -.9 + dz], [s * 7.3 + dx * 1.15, 7.2 - len_, -.9 + dz * .75], .54, .54, .16));
  }

  /* ---- fork legs down to the axle ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', lx = s * D.legX, top = [s * 2.9, 9.8, 0], knee = [s * 3.15, 7.6, 0], ax = [lx, AY, 0];
    P('leg_' + n, 'body', C.gold, top).add(beam(top, knee, .8, .85, .2)).add(sphereish(.6, .6, .6, 8, 6), knee).add(beam(knee, ax, .68, .8, .2)).add(cyl(1.15, 1.15, .7, 14), [s * 3.0, AY, 0], [0, 0, X]);
    P('leg_cap_' + n, 'leg_' + n, C.goldLight, ax).add(cyl(.62, .5, .5, 10), [s * 3.5, AY, 0], [0, 0, s < 0 ? X : -X]);
    P('leg_lamp_' + n, 'leg_' + n, C.cyan, [s * 3.7, AY, 0]).add(sphereish(.34, .34, .34, 8, 6), [s * 3.8, AY, 0]);
  }

  /* ---- the single wheel: hangs on the root, not on the leaning body ---- */
  const R0 = D.wheelR, across = t => t.map(tr => tr.map(v => [v[1], v[0], v[2]])).map(tr => [tr[0], tr[2], tr[1]]);
  P('wheel', null, C.tyre, [0, AY, 0]).add(across(lathe([[2.55, -2.05], [3.3, -2.25], [R0 - .14, -1.55], [R0 - .14, 1.55], [3.3, 2.25], [2.55, 2.05]], 24)), [0, AY, 0]);
  const tread = P('wheel_tread', 'wheel', C.tread, [0, AY, 0]);
  for (let i = 0; i < 14; i++) { const a = i / 14 * Math.PI * 2; for (const s of [-1, 1]) tread.add(box(1.75, .34, .62).map(t => t.map(v => rot(v, [0, s * .42, 0]))), [s * .82, AY + Math.cos(a) * (R0 - .17), Math.sin(a) * (R0 - .17)], [a, 0, 0]); }
  P('wheel_rim', 'wheel', C.gold, [0, AY, 0]).add(cyl(2.42, 2.42, 4.5, 20), [0, AY, 0], [0, 0, X]);
  const wg = P('wheel_gear', 'wheel', C.teal, [0, AY, 0]), wr = P('wheel_rivets', 'wheel_rim', C.goldLight, [0, AY, 0]);
  for (const s of [-1, 1]) { wg.add(gear(1.05, .8, .36, 9).map(t => t.map(v => [v[2], v[1], -v[0]])), [s * 2.34, AY, 0]);
    for (const a of around(8, .2)) wr.add(rivet([s * 2.25, AY + Math.sin(a) * 1.85, Math.cos(a) * 1.85], [s, 0, 0], .22)); }

  /* ---- thruster on the back with the second core, fed by the two exhaust pipes ---- */
  const tilt = 1.99, dir = [0, Math.cos(tilt), Math.sin(tilt)], base = [0, 11.55, 4.35], along = k => add(base, mul(dir, k));
  const tl = (t, k) => place(t, along(k), [tilt, 0, 0]);
  P('thruster', 'body', C.copper, base).add(tl(lathe([[1.5, -.6], [1.45, .7], [2.05, 2.0], [2.55, 3.0]], 18), 0));
  P('thruster_collar', 'thruster', C.gold, along(.6)).add(tl(washerY(1.2, 1.85, .55, 16), .55));
  P('thruster_lip', 'thruster', C.gold, along(3)).add(tl(washerY(1.95, 2.8, .6, 20), 3.1));
  const lr = P('lip_rivets', 'thruster_lip', C.goldLight, along(3.1));
  for (const a of around(8, .4)) { const q = rot([Math.cos(a) * 2.37, 0, Math.sin(a) * 2.37], [tilt, 0, 0]); lr.add(rivet(add(along(3.38), q), dir, .2)); }
  P('weak_core_2', 'thruster', G0.core, along(3.05), true).add(tl(lathe([[2.0, -.18], [1.8, .14], [.95, .38]], 16), 3.1));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('exhaust_pipe_' + n, 'body', C.gold, [s * 4.6, 13.0, 2.4]).add(tube([[s * 4.3, 13.1, 2.3], [s * 4.3, 13.0, 4.1], [s * 3.4, 12.2, 5.1], [s * 1.6, 11.1, 5.3]], .5, 7)).add(cyl(.78, .78, .4, 10), [s * 4.35, 13.1, 3.0], [X, 0, 0]);
  }

  for (const [n, c] of [['body', [0, 15.4, 0]], ['head', [0, 23, 0]], ['weak_core_3', [0, 29.55, 0]]]) map[n].smooth = c;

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
const ROOT = 'Titan11_RaketenRoller';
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
const CONDITION = { damage1: { off: [5], hatch: 0 }, damage2: { off: [5, 1], hatch: .15 }, damage3: { off: [5, 1, 3, 6], hatch: .4 },
  damage4: { off: [5, 1, 3, 6, 4, 7], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [1, 3, 4], hatch: 1 } };
// rest heights of the armour pivots, so a dropped plate can fall to the floor (filled by build)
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
  const jump = (y, x, z) => Mv(ROOT, x || 0, y, z || 0); // hops move wheel and hull together
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  // lean < 0 tips the hull forwards, arm x > 0 swings the arm forwards, hatch 0..1 opens the front like a mouth
  let wheel = 0, lid = 0, wide = 0, look = [0, 0], glow = 0, hatch = 0, wob = 0, spin = 0;
  const squash = k => Sc('body', 1 + .05 * k, 1 - .07 * k, 1 + .05 * k);
  const arm = (x, out, y) => both((n, s) => R('arm_' + n, x, s * (y || 0), s * out));
  const hands = k => both((n, s) => R('hand_' + n, k, 0, 0));
  if (state === 'idle') { // balancing on one wheel: small corrections of wheel and hull
    const b = Math.sin(u * W);
    R('body', .025 * Math.sin(u * W * 2), 0, .025 * Math.sin(u * W - .6)); Mv('body', 0, .28 * b * bo, 0); squash(.25 * b);
    wheel = .12 * Math.sin(u * W * 2 + 1); R('head', .012 * Math.sin(u * W - 1), 0, .025 * Math.sin(u * W - 1.1));
    both((n, s) => { R('arm_' + n, .09 * Math.sin(u * W + (s > 0 ? 1.4 : 0)), 0, s * (.05 + .05 * b)); R('hand_' + n, .1 * Math.sin(u * W * 2 - 1), 0, 0); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.3 * Math.sin(u * W), .14 * Math.sin(u * W * 2)];
    wob = .09; glow = .04 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // heavy roll: two pushes per loop, hull dips into each one
    const step = Math.abs(Math.sin(u * W));
    wheel = -u * W * 2; R('body', -.13 - .05 * step, Math.sin(u * W) * .1, Math.sin(u * W) * .07); Mv('body', 0, -.35 * step * bo, 0); squash(.55 * (1 - step));
    R('head', .04 * step, 0, -Math.sin(u * W - .6) * .05); both((n, s) => { R('arm_' + n, s * .55 * Math.sin(u * W), 0, s * .1); R('hand_' + n, s * .2 * Math.sin(u * W - .8), 0, 0); });
    look = [.1 * Math.sin(u * W), 0]; wob = .16;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); jump(h * 1.9 * bo); R('body', .12 * h); R('head', -.06 * h * ov, 0, 0); Mv('head', 0, .8 * bump(.25, .45, .9, T) * ov, 0);
    arm(.3 * h, .7 * h); wide = .22 * h; lid = -.6 * h; wheel = sm(0, .6, T) * -.8; hatch = .25 * h; wob = .25 * h;
  } else if (state === 'attack') { // wind back, hop high, stomp the wheel down with both fists
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.05, T)), hop = bump(.75, .98, 1.12, T), slam = sm(.98, 1.12, T) * (1 - sm(1.45, 2.3, T));
    jump(3.6 * hop * an); R('body', .24 * wind * an - .36 * slam * ov, 0, Math.sin(T * 34) * .02 * wind);
    squash(.9 * wind + 1.6 * bump(1.1, 1.2, 1.6, T) - .5 * hop); arm(-.7 * wind + 1.05 * slam + 2.2 * hop, .75 * wind + .25 * slam);
    hands(-.4 * slam); glow = .4 * wind; lid = .55 * (wind + slam); hatch = .8 * wind; wheel = .5 * wind; wob = .2 * slam;
  } else if (state === 'attack2') { // rocket dash: crouch, then the thruster kicks the whole titan forwards
    const wind = sm(0, .8, T) * (1 - sm(.8, .95, T)), go = sm(.8, 1.1, T) * (1 - sm(1.5, 2.5, T)), brake = bump(1.45, 1.75, 2.3, T);
    jump(0, Math.sin(T * 44) * .14 * wind, 1.2 * wind - 5.5 * go); R('body', .3 * wind * an - .55 * go + .3 * brake * ov);
    squash(1.1 * wind - .7 * go + .8 * brake); arm(-.9 * wind - 1.3 * go + .9 * brake, .35 * go + .3 * brake);
    wheel = .9 * wind - 9 * sm(.8, 1.6, T) - .4 * sm(1.6, 2.5, T); glow = .5 * wind + .45 * go; lid = .45 * (wind + go); hatch = .3 * go; wob = .3 * go; spin = go;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    jump(0, j * .3, k * 1.2); R('body', k * .24, 0, j * .1); R('head', k * .08 * ov, 0, j * .12); squash(j); lid = k; arm(.5 * k, .5 * k); wheel = .6 * k; hatch = .35 * k; wob = .4 * k;
  } else if (state === 'stun') { // circles on the spot, loose arms
    R('body', .11 * Math.sin(u * W), 0, .14 * Math.cos(u * W)); R('head', 0, 0, .1 * Math.cos(u * W - .7)); arm(0, .25); both((n, s) => R('arm_' + n, .3 * Math.sin(u * W + s), 0, 0));
    lid = .5; look = [.35 * Math.cos(u * W * 2), .25 * Math.sin(u * W * 2)]; wheel = .25 * Math.sin(u * W); wob = .12;
  } else if (state === 'stunned') { // tips over backwards onto its thruster side and sits
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    R('body', .5 * k, 0, .12 * k); Mv('body', 0, -.6 * k, 0); R('head', .1 * k, 0, .14 * Math.sin(T * 3) * k); arm(.7 * k, -.1 * k);
    lid = .68 * k; wheel = 1.2 * k; hatch = .9 * k; wob = .06;
  } else if (state === 'death' || state === 'damage5') { // shake, wheel pops loose, hull drops
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    jump(0, Math.sin(T * 47) * .3 * shake); Sc('body', 1 + .06 * shake, 1 + .06 * shake, 1 + .06 * shake);
    Mv('body', 0, -6.6 * fall + bnc * 1.3, 0); R('body', .3 * fall, 0, .2 * fall);
    Mv('wheel', 7.5 * fall, -1.5 * fall, -1.5 * fall); R('wheel', 0, 0, -1.25 * fall); wheel = -4 * fall;
    Mv('head', -2.0 * fall, 2.2 * bnc + 1.2 * fall, 0); R('head', 0, 0, .75 * fall);
    arm(.5 * fall, .9 * fall); both((n, s) => R('leg_' + n, 0, 0, s * 1.0 * fall));
    lid = sm(.9, 1.5, T); hatch = fall; glow = .45 * shake; wob = .5 * shake;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T); wheel = -sm(0, 1.8, T) * W;
  } else if (state === 'victory') { // two hops and one full turn
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .9); jump(h * 3.0 * bo); R(ROOT, 0, W * sm(1.35, 2.15, T), 0); R('body', 0, 0, Math.sin(T * 8) * .08 * up);
    arm(2.4 * up, .35 * up + .15 * Math.sin(T * 12) * up); hands(.5 * Math.sin(T * 12) * up); lid = .3 * up; wide = .08 * up; wheel = -sm(.3, 2.3, T) * W * 2; hatch = .6 * up; wob = .3 * up;
  } else if (state === 'taunt') { // honk: taps its front hatch with alternating fists
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 10.5);
    R('body', .06 * k, .18 * w * k, .07 * w * k); both((n, s) => R('arm_' + n, (.95 + .35 * s * w) * k, -s * .55 * k, s * .25 * k)); R('head', 0, 0, -.09 * w * k); lid = .35 * k; hatch = .5 * Math.abs(w) * k; wheel = .3 * w * k; wob = .15 * k;
  } else if (state === 'entrance') { // drops from the sky, bounces, roars
    const down = sm(0, 1.4, T), land = bump(1.35, 1.55, 2.0, T), roar = bump(1.8, 2.25, 3.35, T), sh = Math.sin(T * 40) * roar;
    jump(16 * (1 - down * down), sh * .12); squash(1.7 * land - .5 * (1 - down)); R('body', -.1 * (1 - down) + .18 * roar);
    Mv('head', 0, .9 * roar * ov, 0); arm(1.0 * roar + .4 * (1 - down), 1.0 * roar + .9 * (1 - down));
    lid = 1 - sm(.9, 1.3, T); wide = .16 * roar; wheel = -sm(0, 1.4, T) * W * 3; hatch = roar; glow = .35 * roar; wob = .35 * land;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), fast = state === 'enrage' ? 2 : 1, sh = Math.sin(T * 36) * k;
    squash(.9 * bump(0, .35, .8, T)); jump(1.3 * k, sh * .12 * fast); R('body', .14 * k, sh * .05 * fast, 0); Mv('head', 0, .7 * k + .2 * Math.abs(sh), 0);
    arm(.4 * k, .9 * k); hands(sh * .3); lid = .45 * k; wheel = -sm(0, S.d, T) * W * fast; glow = .35 * k * fast; wob = .3 * k; hatch = .5 * k;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .06 * lv, 0, j * .07); Mv('head', 0, k * .25 * lv, 0); jump(0, j * .25); lid = .2 * lv * k; arm(.1 * lv * k, .08 * lv * k); wob = .08 * lv;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i;
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = i === 3 || i === 6 ? -1 : 1, gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.4 * k, -((REST[n] || 15) - 1) * k * k * .9, -2.0 * k); R(n, 1.8 * k, side * k, side * 2.2 * k); Sc(n, gone, gone, gone); }
    hatch = Math.max(hatch, c.hatch * f); R('gap_gear_L', 0, 0, T * 1.5); R('gap_gear_R', 0, 0, -T * 1.5);
    const w = Math.min(1, c.off.length / 6) * f; // worn out posture grows with lost plates
    R('body', -.07 * w, 0, .08 * w); R('head', 0, 0, -.09 * w); R('arm_R', 0, 0, -.2 * w); R('arm_L', .25 * w, 0, 0); lid += .3 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  R('wheel', wheel, 0, 0); R('hatch_door_L', 0, 1.9 * hatch, 0); R('hatch_door_R', 0, -1.9 * hatch, 0);
  R('antenna', wob * Math.sin(T * 9), 0, wob * 1.5 * Math.sin(T * 7 + 1));
  both((n, s) => R('leg_' + n, 0, 0, s * wob * .06 * Math.sin(T * 8)));
  Sc('thruster', 1 + spin * .12 * Math.abs(Math.sin(T * 25)), 1 + spin * .12 * Math.abs(Math.sin(T * 25)), 1);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  Sc('eye', 1 + wide * .4, (1 + wide) * open, 1); Mv('eyelid', 0, -Math.max(0, Math.min(1, lid)) * 2.1 + Math.max(0, -lid) * .5, 0); Mv('eye_pupil', look[0], look[1], 0); Mv('eye_iris', look[0] * .6, look[1] * .6, 0);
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
    const out = len([0, 1, 2].map(k => Math.max(a[k] - w[k], 0, w[k] - b[k]))); if (n.name !== 'body' && out > Math.max(.8, len(sub(b, a)) * .25)) pivotBad.push(n.name);
    tri += idx.length / 3; });
  const box = [0, 1, 2].map(k => mx[k] - mn[k]), dev = box.map((v, k) => 100 * (v - spec.size[k]) / spec.size[k]);
  T('Bounding box within 2 percent of the reference box', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs; brief says ' + spec.guideSize.join(' x ') + ', width and depth follow the reference, not stretched');
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const eye = world(names.indexOf('eye'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -1, 'eye at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part (checked by distance only); body is exempt: it leans around the wheel axle below it');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const sil = Math.max(model.map.body.triCount, model.map.head.triCount);
  const big = model.parts.filter(p => /rivets|seams|shine|lamp|inlay|pin/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name + ' ' + p.triCount).join(' ') || 'every decor part is under ' + sil);
  T('One material per part, indexed', oneMat && indexed && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White material, colour in COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'all white, all with COLOR_0');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  const dropped = model.parts.reduce((s, p) => s + p.degenerate, 0);
  T('No NaN, no degenerate triangles', !nan && !dropped, 'NaN ' + nan + ', dropped ' + dropped);
  let sym = 0, pairs = 0, worst = ''; for (const p of model.parts) if (/_L$/.test(p.name) ) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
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
