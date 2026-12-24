/* BalloonBomber engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'BalloonBomber', name: 'Balloon Bomber', type: 'ENEMY', seed: 7,
  size: [5, 5.5, 7], budget: 2500, glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { red: 'D4523C', face: 'E4674A', gold: 'E0A458', grey: 'AEB2AC', lid: 'B73F33', finred: 'C4483A', brass: 'C99436', rivet: 'F2C766',
             basket: 'B7813A', rope: '9A6E34', dark: '5A2C28', iron: '8C8478', bomb: '5C5C62', pupil: '33201A', mouth: 'FF7A1A', teeth: 'FFF6DC' },
  dims: { balloonX: 1.62, balloonZ: 2.15, finX: 2.5, tailZ: 4.45, armX: 1.86, bombR: .76, bombZ: 1.0, eyeR: .35, eyeAngle: .3 },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 82, clonk: 190, whine: 240 }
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

/* ---------- builder ---------- */
function prism(pts, th, map) { // flat polygon extruded by th; map(u, v, w) places it in space
  const F = pts.map(p => map(p[0], p[1], th / 2)), B = pts.map(p => map(p[0], p[1], -th / 2)), T = [];
  for (let i = 1; i < pts.length - 1; i++) T.push([F[0], F[i], F[i + 1]], [B[0], B[i], B[i + 1]]);
  for (let i = 0; i < pts.length; i++) { const j = (i + 1) % pts.length; T.push(...quad(F[i], F[j], B[j], B[i])); }
  const c = mul(F.concat(B).reduce(add, [0, 0, 0]), 1 / (pts.length * 2));
  return orient(T, c);
}
const stud = (p, n, r, h) => { const u = norm(cross(n, Math.abs(n[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), v = cross(n, u), base = sub(p, mul(n, .02)), tip = add(p, mul(n, h));
  const q = [add(base, mul(u, r)), add(base, mul(v, r)), sub(base, mul(u, r)), sub(base, mul(v, r))];
  return orient([0, 1, 2, 3].map(i => [q[i], q[(i + 1) % 4], tip]), base); };

const gem = (p, r) => { const T = []; for (const x of [-1, 1]) for (const y of [-1, 1]) for (const z of [-1, 1]) T.push([[p[0] + x * r, p[1], p[2]], [p[0], p[1] + y * r, p[2]], [p[0], p[1], p[2] + z * r]]); return orient(T, p); };

function build(spec) {
  const C = spec.palette, D = spec.dims, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, mid = [0, 4.1, 0], N = 16, DA = Math.PI * 2 / N;
  const RX = D.balloonX, RZ = D.balloonZ;
  // balloon profile: [height, radius factor]; rows are the bands between two entries
  const RINGS = [[2.82, .3], [3.1, .56], [3.45, .78], [3.86, .94], [4.32, 1], [4.7, .95], [4.98, .8]];
  const at = (th, k, o) => [Math.sin(th) * RX * RINGS[k][1] * (o || 1), RINGS[k][0], -Math.cos(th) * RZ * RINGS[k][1] * (o || 1)];
  // surface point at any height, used to seat decals on the envelope
  const surf = (th, y, o) => { let k = 0; while (k < RINGS.length - 2 && y > RINGS[k + 1][0]) k++; const t = (y - RINGS[k][0]) / (RINGS[k + 1][0] - RINGS[k][0]), f = RINGS[k][1] + (RINGS[k + 1][1] - RINGS[k][1]) * t; return [Math.sin(th) * RX * f * o, y, -Math.cos(th) * RZ * f * o]; };
  const Y0 = RINGS[0][0], YT = RINGS[6][0], FT = RINGS[6][1];
  const out = p => norm([p[0] / (RX * RX), (p[1] - 4.2) / 2.4, p[2] / (RZ * RZ)]);
  const shell = (a, b, c, d) => quad(a, b, c, d).map(t => { const n = cross(sub(t[1], t[0]), sub(t[2], t[0])), m = mul(add(add(t[0], t[1]), t[2]), 1 / 3); return dot(n, sub(m, [0, m[1], 0])) < 0 ? [t[0], t[2], t[1]] : t; });

  const body = P('body', null, C.red, mid);
  const gold = P('patch_gold', 'body', C.gold, mid), grey = P('patch_grey', 'body', C.grey, mid);
  const head = P('head', 'body', C.face, mid);
  // patchwork map read from the front picture, column 0 is the front, positive columns are screen left
  const PATCH = { '-7': 'rrggrr', '-6': 'rrGGrr', '-5': 'rrGGrr', '-4': 'ggrrrr', '-3': 'ggrrrr', '-2': 'rrggGG', '-1': 'ggrrrr', 0: 'ggrrrr', 1: 'ggrrrr', 2: 'rrGGrr', 3: 'rrGGrr', 4: 'ggrrrr', 5: 'ggrrrr', 6: 'rrggrr', 7: 'rrggrr', 8: 'rrGGrr' };
  const isFace = (i, k) => Math.abs(i) <= 1 && k >= 1 && k <= 4;
  for (let i = -7; i <= 8; i++) for (let k = 0; k < 6; k++) {
    const a = (i - .5) * DA, b = (i + .5) * DA;
    if (isFace(i, k)) {
      const o = 1.07; head.add(shell(at(a, k, o), at(b, k, o), at(b, k + 1, o), at(a, k + 1, o)));
      // rim walls close the gap between the raised face plate and the hole in the envelope
      const wall = (p, q, r, s) => head.add(orient(quad(p, q, r, s), mid));
      if (i === -1) wall(at(a, k), at(a, k, o), at(a, k + 1, o), at(a, k + 1));
      if (i === 1) wall(at(b, k), at(b, k, o), at(b, k + 1, o), at(b, k + 1));
      if (k === 1) wall(at(a, k), at(b, k), at(b, k, o), at(a, k, o));
      if (k === 4) wall(at(a, k + 1), at(b, k + 1), at(b, k + 1, o), at(a, k + 1, o));
    } else {
      const c = PATCH[i][k], p = c === 'g' ? gold : c === 'G' ? grey : body;
      p.add(shell(at(a, k), at(b, k), at(b, k + 1), at(a, k + 1)));
    }
  }
  // closed neck, visible from below
  for (let i = 0; i < N; i++) body.add(orient([[[0, Y0, 0], at((i - .5) * DA, 0), at((i + .5) * DA, 0)]], mid));
  /* crown lid: opens during the telegraph */
  const lid = P('top_shell_or_petals', 'body', C.lid, [0, YT, RZ * FT]);
  const cap = (th, y, f) => [Math.sin(th) * RX * f, y, -Math.cos(th) * RZ * f];
  for (let i = 0; i < N; i++) { const a = (i - .5) * DA, b = (i + .5) * DA;
    lid.add(shell(cap(a, YT, FT), cap(b, YT, FT), cap(b, 5.3, .52), cap(a, 5.3, .52)));
    lid.add(orient([[cap(a, 5.3, .52), cap(b, 5.3, .52), [0, 5.52, 0]]], mid)); }
  /* brass bands that hide the seams */
  const band = (p, y0, y1, o, noUnder) => { for (let i = 0; i < N; i++) { const a = (i - .5) * DA, b = (i + .5) * DA, A = surf(a, y0, o), B = surf(b, y0, o), Cc = surf(b, y1, o), Dd = surf(a, y1, o);
    p.add(shell(A, B, Cc, Dd)); p.add(orient(quad(Dd, Cc, surf(b, y1, .97), surf(a, y1, .97)), [0, y1 - 1, 0])); if (!noUnder) p.add(orient(quad(A, B, surf(b, y0, .97), surf(a, y0, .97)), [0, y0 + 1, 0])); } };
  band(P('net_band', 'body', C.brass, mid), 3.27, 3.45, 1.09);
  band(P('top_collar', 'body', C.brass, [0, 4.94, 0]), 4.86, 5.06, 1.07, true);
  const riv = P('body_rivets', 'body', C.rivet, mid);
  for (let i = -6; i <= 5; i++) for (const k of [3, 4]) { const th = (i + .5) * DA; if (Math.abs(th) < .65) continue; const p = at(th + (rand() - .5) * .03, k, 1.005); riv.add(stud(p, out(p), .085, .09)); }
  /* ---------- face (added because the brief asks for one) ---------- */
  const rings = P('eye_rings', 'head', C.brass, surf(0, 4.35, 1.07));
  const brows = P('brows', 'head', C.dark, surf(0, 4.8, 1.1));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', th = s * D.eyeAngle, c = surf(th, 4.34, 1.075), yaw = -s * .2;
    const local = (tris, dz) => place(tris, add(c, rot([0, 0, dz], [0, yaw, 0])), [0, yaw, 0]);
    rings.add(local(washer(D.eyeR - .02, D.eyeR + .13, .26, 10), -.06));
    P('eye_' + n, 'head', spec.glow.eye, c, true).add(local(cyl(D.eyeR, D.eyeR * .8, .22, 12).map(t => t.map(v => rot(v, [-X, 0, 0]))), -.1));
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, add(c, [0, 0, -.2])).add(local(cyl(.19, .14, .14, 8).map(t => t.map(v => rot(v, [-X, 0, 0]))), -.27).map(t => t.map(v => add(v, [-s * .07, -.03, 0]))));
    brows.add(prism([[s * .05, 4.62], [s * .05, 4.8], [s * .6, 5.0], [s * .6, 4.84]], .2, (u, v, w) => [u, v, surf(.2, 4.78, 1.13)[2] + w]));
  }
  const mouth = P('mouth', 'head', C.mouth, surf(0, 3.74, 1.1));
  const mz = surf(.12, 3.72, 1.1)[2] - .02;
  mouth.add(prism([[-.56, 3.9], [.56, 3.9], [.34, 3.62], [0, 3.52], [-.34, 3.62]], .18, (u, v, w) => [u, v, mz + w]));
  const teeth = P('teeth', 'mouth', C.teeth, [0, 3.9, mz - .1]);
  for (const s of [-1, 1]) teeth.add(prism([[s * .1, 3.9], [s * .34, 3.9], [s * .22, 3.7]], .18, (u, v, w) => [u, v, mz - .08 + w]));
  /* ---------- gears ---------- */
  P('gear_back', 'body', C.brass, [0, 4.1, RZ * .99 + .08]).add(gear(.82, .62, .22, 8), [0, 4.1, RZ * .99 + .06]);
  P('gear_side', 'body', C.brass, [RX * .86 + .08, 3.62, .7]).add(gear(.44, .33, .2, 7), [RX * .86 + .08, 3.62, .7], [0, X, 0]);
  P('gear_small', 'body', C.rivet, [RX * .7 + .06, 3.22, .1]).add(gear(.27, .19, .18, 6), [RX * .7 + .06, 3.22, .1], [0, X, 0]);
  /* ---------- fins and tail: they give the depth the game size asks for ---------- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('side_fin_' + n, 'body', C.grey, [s * RX * .9, 4.1, .9]).add(cyl(.42, 0, D.finX - RX * .86, 8), [s * (RX * .86 + D.finX) / 2, 4.1, .9], [0, 0, -s * X]); }
  P('tail_cone', 'body', C.grey, [0, 4.1, RZ * .9]).add(cyl(.66, .2, 1.75, 10), [0, 4.1, RZ * .86 + .875], [X, 0, 0]);
  const fins = P('tail_fins', 'tail_cone', C.finred, [0, 4.1, 3.2]);
  const Z0 = RZ * .86 + .75, Z1 = D.tailZ;
  for (const [ax, sg] of [[0, 1], [0, -1], [1, 1], [1, -1]]) fins.add(prism([[.22, Z0], [.22, Z1 - .45], [1.02, Z1], [1.02, Z0 + .6]], .2, (u, v, w) => ax ? [w, 4.1 + sg * u, v] : [sg * u, 4.1 + w, v]));
  P('tail_rod', 'tail_cone', C.lid, [0, 4.1, 3.4]).add(bev(.26, .26, 1.3, .08), [0, 4.1, Z1 - .55]);
  /* ---------- basket, burner, flame ---------- */
  const base = P('base_or_stem', 'body', C.basket, [0, 2.25, 0]);
  base.add(cyl(.66, .78, .46, 12), [0, 1.98, 0]);
  P('basket_bands', 'base_or_stem', C.rivet, [0, 1.98, 0]).add(cyl(.84, .84, .14, 12), [0, 2.18, 0]).add(cyl(.72, .72, .13, 12), [0, 1.78, 0]);
  P('burner', 'base_or_stem', C.dark, [0, 2.2, 0]).add(cyl(.34, .28, .2, 8), [0, 2.31, 0]);
  const flame = P('swell_core', 'base_or_stem', spec.glow.core, [0, 2.4, 0], true);
  { const prof = [[2.36, .24], [2.6, .42], [2.9, .3], [3.2, .03]], n = 8, pt = (k, i) => { const a = i / n * Math.PI * 2; return [Math.cos(a) * prof[k][1], prof[k][0], Math.sin(a) * prof[k][1]]; };
    for (let k = 0; k < prof.length - 1; k++) for (let i = 0; i < n; i++) flame.add(orient(quad(pt(k, i), pt(k, i + 1), pt(k + 1, i + 1), pt(k + 1, i)), [0, (prof[k][0] + prof[k + 1][0]) / 2, 0])); }
  const ropes = P('ropes', 'body', C.rope, [0, 2.7, 0]), knots = P('rope_knots', 'body', C.rivet, [0, 3.36, 0]);
  for (const th of [-2.5, -1.45, -.6, .6, 1.45, 2.5]) { const top = surf(th, 3.36, 1.1), bot = [Math.sin(th) * .72, 2.2, -Math.cos(th) * .72];
    ropes.add(tube([bot, top], .085, 4)); knots.add(gem(surf(th, 3.36, 1.14), .18)); }
  /* ---------- bomb on two chains: one pendulum hinged under the basket ---------- */
  const by = D.bombR + .06, hang = [0, 1.76, 0];
  const bomb = P('bomb', 'base_or_stem', C.bomb, hang);
  { const n = 12, prof = [[-1, .0], [-.85, .52], [-.5, .87], [0, 1], [.5, .9], [.82, .62], [1, .2]], pt = (k, i) => { const a = i / n * Math.PI * 2; return [Math.cos(a) * D.bombR * prof[k][1], by + Math.sin(a) * D.bombR * prof[k][1], prof[k][0] * D.bombZ]; };
    for (let k = 0; k < prof.length - 1; k++) for (let i = 0; i < n; i++) { const a = pt(k, i), b = pt(k, i + 1), c = pt(k + 1, i + 1), d = pt(k + 1, i), mz = (prof[k][0] + prof[k + 1][0]) / 2 * D.bombZ;
      bomb.add(orient(k === 0 ? [[a, c, d]] : quad(a, b, c, d), [0, by, mz])); }
    for (let i = 1; i < n - 1; i++) bomb.add(orient([[pt(6, 0), pt(6, i), pt(6, i + 1)]], [0, by, 0])); }
  bomb.add(cyl(.26, .26, .24, 8), [0, by + D.bombR + .03, 0]);
  const br = D.bombR, sq = D.bombZ / D.bombR;
  P('bomb_band', 'bomb', C.finred, [0, by, 0]).add(washer(br - .05, br + .08, .3, 14).map(t => t.map(v => { const w = rot(v, [Math.PI / 2, 0, 0]); return [w[0], w[1] + by - .06, w[2] * sq]; })));
  const brv = P('bomb_rivets', 'bomb', C.rivet, [0, by, 0]);
  for (let i = 0; i < 10; i++) { const a = (i + .5) / 10 * Math.PI * 2, n = [Math.sin(a), 0, -Math.cos(a)]; brv.add(stud([n[0] * (br + .08), by - .06, n[2] * (br + .08) * sq], n, .1, .08)); }
  const bf = P('bomb_fins', 'bomb', C.finred, [0, by, D.bombZ * .8]);
  for (const [ax, sg] of [[0, 1], [0, -1], [1, -1]]) bf.add(prism([[.14, D.bombZ * .7], [.14, D.bombZ + .2], [.66, D.bombZ + .5], [.66, D.bombZ + .08]], .18, (u, v, w) => ax ? [w, by + sg * u, v] : [sg * u, by + w, v]));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', a = [s * .74, 1.8, 0], b = [s * (D.bombR * .88), by + D.bombR * .46, 0];
    const ch = P('chain_' + n, 'bomb', C.rope, a);
    for (let i = 0; i < 4; i++) { const p = add(a, mul(sub(b, a), i / 4)), q = add(a, mul(sub(b, a), (i + 1) / 4)); ch.add(tube([p, q], i % 2 ? .085 : .13, 5)); } }
  /* ---------- claw arms ---------- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', sh = [s * .7, 2.02, -.1], el = [s * 1.42, 2.36, -.3], wr = [s * D.armX, 1.84, -.42];
    const arm = P('arm_' + n, 'base_or_stem', C.brass, sh);
    arm.add(tube([sh, el], .11, 6)).add(tube([el, wr], .1, 6)).add(gem(el, .21));
    const claw = P('claw_' + n, 'arm_' + n, C.iron, wr);
    claw.add(gem(wr, .22));
    for (const d of [-1, 1]) claw.add(tube([wr, add(wr, [d * .3, -.2, 0]), add(wr, [d * .36, -.46, 0]), add(wr, [d * .2, -.66, 0])], .085, 4));
  }
  /* fit to the target box: per axis factor stays near 1, footprint centred, feet on Y 0 */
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
function finish(p) { // indexed buffers, flat normals, painted highlight as vertex colour
  const pos = [], nrm = [], col = [], idx = [], seen = new Map(), base = hex2(p.hex);
  let degenerate = 0;
  for (const t of p.tris) {
    const c = cross(sub(t[1], t[0]), sub(t[2], t[0]));
    if (len(c) < 1e-6) { degenerate++; continue; }
    const n = norm(c), shade = p.glow ? 1 : n[1] > .5 ? 1.1 : n[1] < -.5 ? .82 : 1;
    for (const v of t) {
      const r = sub(v, p.pivot), key = r.map(x => Math.round(x * 1e4)).join() + '|' + n.map(x => Math.round(x * 1e3)).join();
      let i = seen.get(key);
      if (i === undefined) { i = pos.length / 3; seen.set(key, i); pos.push(...r); nrm.push(...n); col.push(...base.map(x => Math.min(1, x * shade))); }
      idx.push(i);
    }
  }
  const b = bounds(p.tris);
  p.geo = { pos: new Float32Array(pos), nrm: new Float32Array(nrm), col: new Float32Array(col), idx: new Uint16Array(idx) };
  p.triCount = idx.length / 3; p.size = [0, 1, 2].map(i => b.max[i] - b.min[i]); p.bounds = b; p.degenerate = degenerate;
}

/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const STATES = {
  idle: { d: 3.0, loop: 1, w: 0, a: 3.0, r: 0 }, walk: { d: 1.6, loop: 1, w: 0, a: 1.6, r: 0 },
  alert: { d: 1.1, w: .2, a: .3, r: .6 }, attack: { d: 2.3, w: 1.2, a: .35, r: .75 }, attack2: { d: 2.2, w: .8, a: .45, r: .95 },
  hit: { d: .65, w: .08, a: .18, r: .39 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 },
  death: { d: 2.8, w: .9, a: 1.0, r: .9 }, respawn: { d: 1.4, w: .2, a: .7, r: .5 }, victory: { d: 2.4, w: .4, a: 1.5, r: .5 },
  taunt: { d: 2.0, w: .4, a: 1.1, r: .5 }
};
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);
const ROOT = 'BalloonBomber';

function pose(state, t, per) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  const puff = k => Sc('body', 1 + k, 1 + k * .75, 1 + k);           // the balloon swells, never only stretches
  const squash = k => Sc('body', 1 - k * .5, 1 + k, 1 - k * .5);     // volume keeping squash and stretch
  const eyes = k => both(n => Sc('eye_' + n, k, k, 1));
  const brow = (drop, up) => { M('brows', 0, up - drop, 0); };
  const grin = (x, y) => { Sc('mouth', x, y, 1); };
  let spin = 0, flame = 0, look = [0, 0], lidOpen = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    M(ROOT, 0, .16 * (1 + b) * bo, 0); puff(.018 * b * bo); R('body', 0, .08 * Math.sin(u * W), .025 * Math.sin(u * W - .8));
    R('bomb', .07 * Math.sin(u * W - 1.3), 0, .06 * Math.sin(u * W - 1.7));
    both((n, s) => { R('arm_' + n, 0, 0, s * .12 * Math.sin(u * W - .9)); R('claw_' + n, 0, 0, s * .16 * Math.sin(u * W - 1.6)); });
    const blink = Math.max(bump(.30, .33, .36, u), bump(.80, .83, .86, u)); both(n => Sc('eye_' + n, 1, 1 - .88 * blink, 1));
    look = [.09 * Math.sin(u * W), .045 * Math.sin(u * W * 2)]; flame = .1 * Math.sin(u * W * 6); spin = u * W; lidOpen = .03 * Math.max(0, b);
  } else if (state === 'walk') {
    const b = Math.sin(u * W * 2);
    M(ROOT, 0, .3 + .14 * b * bo, 0); R('body', .13, .07 * Math.sin(u * W), .07 * Math.sin(u * W)); squash(.025 * b * bo);
    R('bomb', -.2 + .16 * Math.sin(u * W * 2 - 1.2), 0, .1 * Math.sin(u * W - 1));
    both((n, s) => { R('arm_' + n, .25 * Math.sin(u * W + (s > 0 ? Math.PI : 0)), 0, s * .1 * b); R('claw_' + n, .2 * Math.sin(u * W * 2 - 1)); });
    brow(.04, 0); flame = .25 + .15 * Math.sin(u * W * 8); spin = u * W * 2;
  } else if (state === 'alert') {
    const j = bump(0, .2, .45, T), h = bump(.2, .42, 1.1, T);
    squash(-.16 * j * an + .14 * h * ov); M(ROOT, 0, -.0 + .75 * h * bo, 0); eyes(1 + .3 * h); brow(0, .2 * h); grin(1 - .3 * h, 1 + 1.6 * h);
    both((n, s) => R('arm_' + n, 0, 0, s * .6 * h)); R('bomb', .35 * h); flame = .8 * h; spin = sm(0, 1.1, T) * W * 2; lidOpen = .25 * h;
  } else if (state === 'attack') { // bloom: swell for 1.2 s, lid opens, then one pulse and a deflate
    const w = sm(0, 1.2, T), rel = sm(1.2, 1.36, T), back = sm(1.55, 2.3, T), hold = w * (1 - rel);
    const snap = bump(1.2, 1.4, 1.9, T), shake = Math.sin(T * 50) * sm(.6, 1.2, T) * (1 - rel);
    puff(.3 * hold * an - .1 * snap * ov); M(ROOT, shake * .06, .55 * hold + .15 * snap, 0); R('body', -.08 * hold, shake * .02, 0);
    lidOpen = hold + .5 * snap * (1 - back); flame = 1.6 * hold + .8 * snap;
    both((n, s) => { R('arm_' + n, 0, 0, s * (.75 * hold - .35 * snap)); R('claw_' + n, 0, 0, s * .45 * hold); });
    R('bomb', .22 * snap * Math.cos(T * 16)); brow(.14 * hold, .1 * snap); grin(1 - .25 * hold + .3 * snap, 1 - .4 * hold + 2.2 * snap); eyes(1 - .22 * hold + .2 * snap);
    spin = sm(0, 1.2, T) * W * 5 + rel * W;
  } else if (state === 'attack2') { // bomb swing: lean back, then whip the bomb forward
    const w = sm(0, .8, T) * (1 - sm(.8, 1.0, T)), sw = sm(.8, 1.1, T) * (1 - sm(1.35, 2.2, T));
    R('body', -.3 * w * an + .34 * sw * ov, 0, 0); M(ROOT, 0, .5 * w + .1 * sw, .5 * w - .7 * sw);
    R('bomb', -.8 * w * an + 1.35 * sw * ov); both((n, s) => { R('arm_' + n, .5 * w - .6 * sw, 0, s * .35 * (w + sw)); R('claw_' + n, -.4 * sw); });
    squash(-.08 * w + .1 * sw); brow(.13 * (w + sw), 0); grin(1.2, 1 + 1.2 * sw); flame = .9 * (w + sw); spin = sm(0, 1.3, T) * W * 3; lidOpen = .2 * sw;
  } else if (state === 'hit') {
    const k = bump(0, .08, .65, T), j = Math.sin(T * 36) * Math.exp(-T * 6);
    M(ROOT, j * .16, 0, k * .55); R('body', -.16 * k, 0, j * .14); squash(-.16 * j * ov);
    R('bomb', -.5 * j); both((n, s) => R('arm_' + n, 0, 0, s * .55 * k)); both(n => Sc('eye_' + n, 1 + .1 * k, 1 - .7 * k, 1)); grin(.6, 1 + 2 * k); brow(0, .14 * k); spin = T * 5;
  } else if (state === 'stun') {
    M(ROOT, .12 * Math.sin(u * W), 0, .12 * Math.cos(u * W)); R('body', .12 * Math.cos(u * W), 0, .18 * Math.sin(u * W));
    R('bomb', .2 * Math.sin(u * W - 1), 0, .2 * Math.cos(u * W - 1)); both((n, s) => R('arm_' + n, 0, 0, -s * .35));
    both(n => Sc('eye_' + n, 1, .45, 1)); look = [.1 * Math.cos(u * W * 2), .08 * Math.sin(u * W * 2)]; grin(.7, 1.4); brow(-.02, .03 * Math.sin(u * W * 2)); flame = -.4; spin = u * W;
  } else if (state === 'death') {
    const inflate = sm(0, .9, T), shake = Math.sin(T * 55) * inflate * (1 - sm(.9, 1.0, T)), pop = sm(.9, 1.15, T), fall = sm(1.0, 1.8, T);
    puff(.34 * inflate * (1 - pop) - .42 * pop); M(ROOT, shake * .1, .4 * inflate - .4 * pop, 0); R('body', .3 * fall, 1.4 * fall, .5 * fall);
    lidOpen = inflate + pop * 2; M('top_shell_or_petals', 0, 1.6 * bump(.9, 1.4, 2.4, T), 0); flame = 1.5 * inflate - 2.3 * pop;
    M('bomb', 0, -.2 * fall, -.9 * fall); R('bomb', 1.1 * fall, 0, .4 * fall);
    both((n, s) => { R('arm_' + n, 0, 0, s * (1.2 * inflate)); M('side_fin_' + n, s * 1.3 * pop, .5 * bump(.9, 1.3, 2.0, T) - .8 * fall, 0); R('side_fin_' + n, 1.5 * fall, 0, s * pop); });
    M('gear_side', 1.2 * pop, -1.6 * fall, 0); M('gear_small', .9 * pop, -1.2 * fall, -.5 * pop); M('gear_back', 0, -1.4 * fall, 1.0 * pop);
    both(n => Sc('eye_' + n, 1, 1 - .85 * sm(.9, 1.2, T), 1)); grin(.8, 1 + 2 * inflate); brow(-.1 * inflate, 0);
    const f = 1 - .99 * sm(2.2, 2.8, T); Sc(ROOT, f, f, f); spin = sm(0, 1.8, T) * 12;
  } else if (state === 'respawn') {
    const k = sm(.1, .75, T), pop = bump(.75, .95, 1.3, T) * .12 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .5, v + pop, v - pop * .5); eyes(1 + .15 * bump(.8, 1.0, 1.4, T)); grin(1.2, 1 + bump(.8, 1.0, 1.4, T)); flame = bump(.2, .7, 1.4, T); spin = T * 7;
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.1, T)) + hop(sm(1.2, 1.9, T)), up = sm(0, .4, T) * (1 - sm(1.9, 2.4, T)), dip = bump(0, .3, .45, T) + bump(1.0, 1.15, 1.3, T);
    squash(-.12 * dip * an + .08 * h * ov); M(ROOT, 0, .9 * h * bo, 0); R('body', 0, Math.sin(T * 7) * .3 * up, .12 * Math.sin(T * 7) * up);
    both((n, s) => { R('arm_' + n, 0, 0, s * (1.0 + .3 * Math.sin(T * 13)) * up); R('claw_' + n, 0, 0, s * .4 * up); }); R('bomb', .3 * Math.sin(T * 7 - 1) * up);
    both(n => Sc('eye_' + n, 1 + .1 * up, 1 - .4 * up, 1)); grin(1 + .3 * up, 1 + 1.8 * up); brow(0, .1 * up); flame = .9 * up; spin = T * 8; lidOpen = .5 * h;
  } else if (state === 'taunt') { // puffs cheeks twice and clacks both claws
    const k = sm(0, .4, T) * (1 - sm(1.5, 2.0, T)), p = Math.max(0, Math.sin(T * 9)) * k;
    puff(.12 * p); R('body', 0, .25 * Math.sin(T * 4.5) * k, 0); both((n, s) => { R('arm_' + n, -.5 * k, -s * .5 * k, s * .3 * k); R('claw_' + n, 0, 0, s * (.55 * p - .15 * k)); });
    brow(.08 * k, 0); grin(1.3, 1 + p); look = [.1 * Math.sin(T * 6) * k, 0]; flame = .8 * p; spin = T * 5; lidOpen = .35 * p;
  }
  M('top_shell_or_petals', 0, .06 * lidOpen, 0); R('top_shell_or_petals', .5 * Math.min(1.3, lidOpen));
  const f = Math.max(.15, 1 + flame * .55); Sc('swell_core', 1 + Math.max(0, flame) * .35, f, 1 + Math.max(0, flame) * .35);
  R('gear_side', spin); R('gear_small', -spin * 1.6); R('gear_back', 0, 0, spin * .5);
  M('eye_pupil_L', look[0], look[1], 0); M('eye_pupil_R', look[0], look[1], 0);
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
const REQUIRED = ['body', 'head', 'eye_L', 'eye_R', 'eye_pupil_L', 'eye_pupil_R', 'swell_core', 'top_shell_or_petals', 'base_or_stem'];
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn'];
function selfTest(model) {
  const bytes = glb(model), g = parse(bytes), J = g.json, rows = [], spec = model.spec;
  const T = (name, ok, info) => rows.push({ name, ok: !!ok, info: String(info) });
  const meshNodes = J.nodes.filter(n => n.mesh !== undefined), names = J.nodes.map(n => n.name);
  T('File length matches header', g.length === bytes.length, bytes.length + ' bytes');
  const missing = REQUIRED.filter(r => !names.includes(r));
  T('Required part names', !missing.length, missing.join(' ') || REQUIRED.length + ' present');
  T('Names unique', new Set(names).size === names.length, names.length + ' nodes');
  const parentOf = {}; J.nodes.forEach((n, i) => (n.children || []).forEach(c => parentOf[c] = i));
  const badTree = model.parts.filter(p => { const i = names.indexOf(p.name); return J.nodes[parentOf[i]].name !== (p.parent || spec.id); });
  T('Parent and child tree', !badTree.length && J.scenes[0].nodes.length === 1, 'one root, ' + meshNodes.length + ' parts');
  const clips = (J.animations || []).map(a => a.name), miss = NEEDCLIPS.filter(c => !clips.includes(c));
  T('Animation clips', !miss.length, clips.length + ' clips' + (miss.length ? ', missing ' + miss.join(' ') : ''));
  T('Extras on every part', meshNodes.every(n => n.extras && n.extras.part && n.extras.colour && typeof n.extras.glow === 'boolean'), meshNodes.length + ' parts');
  const world = i => i === undefined ? [0, 0, 0] : add(J.nodes[i].translation || [0, 0, 0], world(parentOf[i]));
  const mn = [1e9, 1e9, 1e9], mx = [-1e9, -1e9, -1e9]; let tri = 0, nan = 0, degen = 0, thin = [], oneMat = true, pivotBad = [];
  J.nodes.forEach((n, i) => { if (n.mesh === undefined) return; const prs = J.meshes[n.mesh].primitives; if (prs.length !== 1) oneMat = false;
    const pos = g.read(prs[0].attributes.POSITION), idx = g.read(prs[0].indices), w = world(i), a = [1e9, 1e9, 1e9], b = [-1e9, -1e9, -1e9];
    for (let v = 0; v < pos.length; v++) { const k = v % 3, x = pos[v] + w[k]; if (!isFinite(x)) nan++; a[k] = Math.min(a[k], x); b[k] = Math.max(b[k], x); }
    for (let k = 0; k < 3; k++) { mn[k] = Math.min(mn[k], a[k]); mx[k] = Math.max(mx[k], b[k]); }
    if (Math.min(b[0] - a[0], b[1] - a[1], b[2] - a[2]) < .15) thin.push(n.name);
    const size = len(sub(b, a)), out = len([0, 1, 2].map(k => Math.max(a[k] - w[k], 0, w[k] - b[k]))); if (out > Math.max(1.6, size * .25)) pivotBad.push(n.name);
    tri += idx.length / 3; });
  const box = [0, 1, 2].map(k => mx[k] - mn[k]), dev = box.map((v, k) => 100 * (v - spec.size[k]) / spec.size[k]);
  T('Bounding box within 2 percent', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs');
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const eye = world(names.indexOf('eye_L'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -1, 'eye at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part');
  T('Attack windup is 1.2 seconds', STATES.attack.w === 1.2, STATES.attack.w + ' s');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const sil = model.map.body.triCount + model.map.head.triCount;
  const big = model.parts.filter(p => /rivets|gear|chain|knots|teeth/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'limit ' + sil);
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; for (const p of model.parts) if (/_L$/.test(p.name) && !/rivets/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs over ' + pairs + ' pairs');
  return { rows, ok: rows.every(r => r.ok), tri, box, bytes, symmetry: sym };
}

/* ---------- manifest ---------- */
function manifest(model, test) {
  const S = model.spec, r3 = a => a.map(v => +v.toFixed(3));
  return { id: S.id, type: S.type, unit: '1 = 1 stud', front: '-Z', total_triangles: test.tri, budget: S.budget, bbox: r3(test.box), ground_offset: 0, symmetry_error: +test.symmetry.toFixed(3), fit_scale_per_axis: r3(model.fitScale),
    parts: model.parts.map(p => ({ name: p.name, game_name: gameName(model, p), triangles: p.triCount, vertices: p.geo.pos.length / 3, size: r3(p.size), pivot: r3(p.pivot), parent: p.parent || S.id, colour: '#' + p.hex, glow: p.glow, roblox_material: p.glow ? 'Neon' : 'SmoothPlastic' })),
    roblox_joints: model.parts.map(p => ({ name: 'j_' + p.name, part0: p.parent || S.id, part1: p.name, c0_offset: r3(restT(model, p)), c1_offset: [0, 0, 0] })),
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 12; f++) { const ps = pose(state, s.d * f / 12.5, S.personality); for (const [n, v] of Object.entries(ps)) if (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005)) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, ROOT, build, pose, glb, parse, selfTest, manifest, gameName, restT, rng, hex2 };
})(typeof window !== 'undefined' ? window : globalThis);
