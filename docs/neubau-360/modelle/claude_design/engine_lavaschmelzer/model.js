/* LavaSchmelzer engine, body, animation and clips: spec, geometry kit, builder, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Titan13_LavaSchmelzer', name: 'LavaSchmelzer', type: 'TITAN', seed: 13,
  // width and height as briefed; depth follows the reference side view (brief guide value 24)
  size: [24, 30, 14], guideSize: [24, 30, 24], budget: 8000, glow: { core: '7FE8FF', eye: 'FFF0A0', lava: 'FF7A1A' },
  palette: { rust: 'A33D27', rustLight: 'AC422A', rustDark: '85301F', brass: 'D09A36', brassLight: 'E9BA55', brassDark: '9C6C28',
             stone: '5C5453', joint: '362E2F', iris: 'E8A21C', pupil: '3A1C10', white: 'FFFFFF' },
  personality: { speed: .7, bounce: .5, anticipation: 1.3, overshoot: .5 },
  sound: { hum: 44, clonk: 120, whine: 160 }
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
  for (let i = 0; i < teeth; i++) for (const [o, r] of [[.05, ri], [.25, ro], [.62, ro]]) { const a = (i + o) / teeth * Math.PI * 2; pts.push([Math.cos(a) * r, Math.sin(a) * r]); }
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

/* ---------- rounded shapes (the reference is all soft, riveted domes) ---------- */
const sg = (v, e) => Math.sign(v) * Math.pow(Math.abs(v), e);
// superellipsoid; v0..v1 is the latitude range (-1 bottom, 1 top), open ends are capped
function blob(rx, ry, rz, n, m, e, v0, v1) {
  e = e || 1; v0 = v0 === undefined ? -1 : v0; v1 = v1 === undefined ? 1 : v1;
  const rings = [];
  for (let j = 0; j <= m; j++) { const v = (v0 + (v1 - v0) * j / m) * Math.PI / 2, cv = sg(Math.cos(v), e), sv = sg(Math.sin(v), e);
    rings.push(Array.from({ length: n }, (_, i) => { const u = (i + .5) / n * Math.PI * 2; return [rx * cv * sg(Math.cos(u), e), ry * sv, rz * cv * sg(Math.sin(u), e)]; })); }
  const c = [0, ry * Math.sin((v0 + v1) * Math.PI / 4) * .5, 0], T = [];
  const push = t => { if (len(cross(sub(t[1], t[0]), sub(t[2], t[0]))) > 1e-6) T.push(...orient([t], c)); };
  for (let j = 0; j < m; j++) for (let i = 0; i < n; i++) { const k = (i + 1) % n;
    push([rings[j][i], rings[j][k], rings[j + 1][k]]); push([rings[j][i], rings[j + 1][k], rings[j + 1][i]]); }
  for (const [end, r] of [[v0, rings[0]], [v1, rings[m]]]) if (Math.abs(end) < 1) for (let i = 1; i < n - 1; i++) push([r[0], r[i], r[i + 1]]);
  return T;
}
// a shell described by its centre, radii and roundness: used to lay plates, cracks and rivets on it
function surf(S, x, y, dir, off) { // dir -1 front, 1 back
  const k = 2 / S.e, q = 1 - Math.pow(Math.min(1, Math.abs((x - S.c[0]) / S.r[0])), k) - Math.pow(Math.min(1, Math.abs((y - S.c[1]) / S.r[1])), k);
  return [x, y, S.c[2] + dir * (S.r[2] * Math.pow(Math.max(q, .02), S.e / 2) + off)];
}
function patch(S, x0, x1, y0, y1, nx, ny, dir, off, depth) { // curved plate with side walls
  const F = [], B = [], T = [];
  for (let j = 0; j <= ny; j++) { F.push([]); B.push([]); for (let i = 0; i <= nx; i++) { const x = x0 + (x1 - x0) * i / nx, y = y0 + (y1 - y0) * j / ny;
    F[j].push(surf(S, x, y, dir, off)); B[j].push(surf(S, x, y, dir, off - depth)); } }
  const q = (a, b, c, d, ref) => T.push(...orient(quad(a, b, c, d), ref));
  const behind = p => [p[0], p[1], p[2] - dir * 3], ahead = p => [p[0], p[1], p[2] + dir * 3];
  const mid = F[ny >> 1][nx >> 1], core = [mid[0], mid[1], mid[2] - dir * depth];
  for (let j = 0; j < ny; j++) for (let i = 0; i < nx; i++) { q(F[j][i], F[j][i + 1], F[j + 1][i + 1], F[j + 1][i], behind(F[j][i])); q(B[j][i], B[j][i + 1], B[j + 1][i + 1], B[j + 1][i], ahead(B[j][i])); }
  for (let i = 0; i < nx; i++) { q(F[0][i], F[0][i + 1], B[0][i + 1], B[0][i], core); q(F[ny][i], F[ny][i + 1], B[ny][i + 1], B[ny][i], core); }
  for (let j = 0; j < ny; j++) { q(F[j][0], F[j + 1][0], B[j + 1][0], B[j][0], core); q(F[j][nx], F[j + 1][nx], B[j + 1][nx], B[j][nx], core); }
  return T;
}
function crack(S, pts, dir, off, w) { // glowing lava seam that follows the shell, narrowing to its ends
  const P = [];
  for (let i = 0; i < pts.length - 1; i++) P.push(pts[i]);
  P.push(pts[pts.length - 1]);
  const R = P.map((p, i) => { const a = P[Math.max(0, i - 1)], b = P[Math.min(P.length - 1, i + 1)], dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1;
    const h = (i === 0 || i === P.length - 1 ? .55 : 1) * w / 2, nx = -dy / l * h, ny = dx / l * h;
    return [surf(S, p[0] + nx, p[1] + ny, dir, off), surf(S, p[0] - nx, p[1] - ny, dir, off), surf(S, p[0] - nx, p[1] - ny, dir, off - .22), surf(S, p[0] + nx, p[1] + ny, dir, off - .22)]; });
  const T = [];
  for (let i = 0; i < R.length - 1; i++) { const c = mul(add(add(R[i][0], R[i][2]), add(R[i + 1][0], R[i + 1][2])), .25);
    for (const [a, b] of [[0, 1], [1, 2], [3, 0]]) T.push(...orient(quad(R[i][a], R[i][b], R[i + 1][b], R[i + 1][a]), c)); }
  T.push(...orient(quad(R[0][0], R[0][1], R[0][2], R[0][3]), R[1][0]), ...orient(quad(...R[R.length - 1]), R[R.length - 2][0]));
  return T;
}

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, LAVA = spec.glow.lava, CORE = spec.glow.core, EYE = spec.glow.eye;
  const side = f => { f('L', -1); f('R', 1); };
  const jit = () => (rand() - .5) * .12;
  const stud = (p, pos, n, r) => p.add(rivet([pos[0] + jit(), pos[1] + jit(), pos[2]], n, r || .3));
  const FRONT = [0, 0, -1], BACK = [0, 0, 1];

  const chest = { c: [0, 13.9, .2], r: [6.2, 3.85, 4.9], e: .6 };
  const hips = { c: [0, 8.0, .2], r: [5.3, 2.5, 4.3], e: .72 };
  const head = { c: [0, 20.3, 0], r: [4.45, 3.45, 4.5], e: .66 };

  /* torso */
  P('body', null, C.rust, [0, 9.6, .2]).add(blob(...chest.r, 18, 10, chest.e), chest.c);
  P('waist', 'body', C.stone, [0, 9.9, .2]).add(blob(4.9, 1.25, 4.0, 16, 4, .55), [0, 10.0, .2]);
  P('hips', 'body', C.rustDark, [0, 9.6, .2]).add(blob(...hips.r, 16, 6, hips.e), hips.c);
  P('neck', 'body', C.joint, [0, 17.4, 0]).add(cyl(2.9, 2.7, 1.3, 14), [0, 17.45, 0]);

  /* upper chest plates 1 and 2, with the gears they hide */
  side((n, s) => {
    const i = s < 0 ? 1 : 2, x0 = s < 0 ? -5.5 : .12, x1 = s < 0 ? -.12 : 5.5, piv = [s * 2.8, 17.1, -4.0];
    P('armor_plate_' + i, 'body', C.rustLight, piv).add(patch(chest, x0, x1, 14.35, 17.05, 6, 3, -1, .5, .42));
    P('wound_' + n, 'body', C.joint, [s * 2.8, 15.7, -4.6]).add(patch(chest, s < 0 ? -5.0 : .45, s < 0 ? -.45 : 5.0, 14.55, 16.85, 5, 2, -1, .08, .25));
    P('inner_gears_' + n, 'body', C.brassLight, [s * 3, 15.6, -4.6]).add(gear(1.1, .82, .3, 6), surf(chest, s * 3.6, 15.7, -1, .16)).add(gear(.7, .48, .3, 6), surf(chest, s * 1.9, 15.2, -1, .16), [0, 0, .25]);
  });
  const c1 = P('lava_cracks_chest_L', 'armor_plate_1', LAVA, [-3, 16, -4.8], true);
  for (const path of [[[-2.6, 16.95], [-3.1, 16.1], [-2.5, 15.2], [-2.9, 14.45]], [[-3.1, 16.1], [-4.4, 15.75], [-5.35, 16.2]], [[-2.5, 15.2], [-1.2, 14.9], [-.5, 14.45]]]) c1.add(crack(chest, path, -1, .64, .48));
  const c2 = P('lava_cracks_chest_R', 'armor_plate_2', LAVA, [3, 16, -4.8], true);
  for (const path of [[[2.2, 16.95], [1.9, 16.0], [2.7, 15.1], [2.4, 14.45]], [[2.7, 15.1], [4.2, 15.0], [5.3, 14.5]]]) c2.add(crack(chest, path, -1, .64, .48));
  const flank = P('lava_cracks_flanks', 'body', LAVA, [0, 12.5, -4], true);
  side((n, s) => flank.add(crack(chest, [[s * 5.5, 14.0], [s * 4.6, 13.0], [s * 5.0, 11.8], [s * 4.3, 10.8]], -1, .14, .52))
    .add(crack(chest, [[s * 4.6, 13.0], [s * 3.9, 13.6]], -1, .14, .4)));
  const cg = P('chest_gear', 'armor_plate_1', C.brass, surf(chest, -3.7, 15.6, -1, .6));
  cg.add(gear(1.05, .8, .4, 8), surf(chest, -3.7, 15.6, -1, .66)).add(washer(.28, .52, .3, 10), surf(chest, -3.7, 15.6, -1, .94));
  const br = P('body_rivets', 'body', C.brass, [0, 15.7, -4.8]);
  for (const y of [14.9, 15.7, 16.5]) stud(br, surf(chest, 0, y, -1, .05), FRONT, .26);

  /* furnace: recess, fire, two door halves and the chest core */
  P('furnace_mouth', 'body', C.joint, [0, 11, -4.6]).add(bev(6.6, 5.2, 1.2, .5), [0, 11.1, -4.75]);
  const fire = P('furnace_fire', 'furnace_mouth', LAVA, [0, 9, -5.4], true);
  fire.add(bev(5.0, 1.0, .3, .1), [0, 9.45, -5.42]);
  [[-1.9, 1.5], [-.95, 2.4], [.1, 1.7], [1.05, 2.6], [1.95, 1.4]].forEach(([x, h]) => fire.add(cyl(.55, 0, h, 6), [x, 9.8 + h / 2, -5.45]));
  side((n, s) => {
    const d = P('hatch_door_' + n, 'body', C.brass, [s * 3.75, 11.1, -5.6]);
    d.add(bev(.95, 5.9, 1.5, .25), [s * 3.15, 11.1, -5.4]).add(bev(2.68, .95, 1.5, .25), [s * 1.36, 13.58, -5.4]).add(bev(2.68, .95, 1.5, .25), [s * 1.36, 8.62, -5.4]);
    const h = P('hatch_hinges_' + n, 'hatch_door_' + n, C.brassLight, [s * 3.75, 11.1, -5.6]);
    for (const y of [9.6, 12.6]) h.add(cyl(.42, .42, 1.15, 8), [s * 3.85, y, -5.65]);
    for (const [x, y] of [[3.15, 13.55], [3.15, 8.65], [1.0, 13.6], [1.0, 8.6]]) stud(h, [s * x, y, -6.13], FRONT, .25);
  });
  P('core_stem', 'body', C.brassDark, [0, 11.2, -5.0]).add(cyl(.55, .55, 1.4, 8), [0, 11.15, -5.9], [X, 0, 0]);
  P('core_gear_front', 'core_stem', C.brass, [0, 11.15, -6.2]).add(gear(1.85, 1.45, .55, 9), [0, 11.15, -6.4]).add(washer(.95, 1.35, .3, 10), [0, 11.15, -6.72]);
  P('weak_core_1', 'core_gear_front', CORE, [0, 11.15, -6.6], true).add(blob(1.05, 1.05, .55, 12, 4, 1), [0, 11.15, -6.72]);

  /* back shell, seams and core */
  const bk = P('lava_cracks_back', 'body', LAVA, [0, 13.5, 4.8], true);
  side((n, s) => {
    for (const path of [[[s * 2.6, 17.1], [s * 3.1, 15.6], [s * 2.3, 14.3], [s * 3.0, 12.6], [s * 2.6, 11.2]], [[s * 3.1, 15.6], [s * 4.7, 15.2], [s * 5.5, 15.8]], [[s * 2.3, 14.3], [s * .7, 13.0], [s * .9, 11.4]], [[s * 3.0, 12.6], [s * 4.8, 12.2]]]) bk.add(crack(chest, path, 1, .14, .5));
    bk.add(crack(hips, [[s * 2.3, 9.7], [s * 2.6, 8.4], [s * 1.9, 7.1]], 1, .14, .48));
  });
  P('back_core_ring', 'body', C.brass, [0, 14.9, 5.2]).add(gear(2.35, 1.9, .8, 10), [0, 14.9, 5.55]).add(washer(1.3, 1.75, .4, 12), [0, 14.9, 6.05]);
  P('weak_core_2', 'back_core_ring', CORE, [0, 14.9, 5.9], true).add(blob(1.4, 1.4, .7, 12, 4, 1), [0, 14.9, 6.05]);
  side((n, s) => {
    const e = P('exhaust_pipe_' + n, 'body', C.brassDark, [s * 3.9, 16.2, 4.0]);
    e.add(tube([[s * 3.9, 16.2, 3.6], [s * 4.3, 16.6, 4.7], [s * 4.3, 18.2, 4.9]], .55, 7)).add(washer(.35, .8, .5, 8), [s * 4.3, 18.3, 4.9], [X, 0, 0]);
  });

  /* hips front: lava seams and two rivets */
  const hc = P('lava_cracks_hips', 'hips', LAVA, [0, 8, -4], true);
  side((n, s) => hc.add(crack(hips, [[s * 3.0, 9.4], [s * 2.5, 8.2], [s * 2.9, 7.0]], -1, .16, .46)));
  const hr = P('hip_rivets', 'hips', C.brass, [0, 8, -4]);
  side((n, s) => stud(hr, surf(hips, s * 3.9, 8.9, -1, .05), FRONT, .3));

  /* head */
  const H = [0, 17.6, 0];
  P('head', 'body', C.rust, H).add(blob(...head.r, 18, 10, head.e), head.c);
  const chin = { c: [0, 18.55, -2.9], r: [4.15, 1.3, 2.75], e: .62 };
  const jaw = P('jaw', 'head', C.rustDark, [0, 20.4, 0]);
  jaw.add(blob(...chin.r, 16, 6, chin.e), chin.c);
  side((n, s) => jaw.add(beam([s * 3.8, 18.6, -3.4], [s * 4.35, 20.3, -.6], .7, .8, .2)));
  P('mouth_line', 'jaw', C.joint, [0, 18.8, -5.6]).add(crack(chin, [[-2.5, 19.1], [-1.3, 18.75], [0, 18.65], [1.3, 18.75], [2.5, 19.1]], -1, .1, .26));
  const hrv = P('head_rivets', 'head', C.brass, [0, 20.3, 0]);
  side((n, s) => { stud(hrv, surf(chin, s * 3.2, 18.55, -1, .03), FRONT, .24); for (const y of [19.0, 21.6]) stud(hrv, surf(head, s * 1.4, y, 1, .03), BACK, .22); });
  side((n, s) => {
    const x = s * 2.15, y = 20.95, z = surf(head, x, y, -1, 0)[2];
    P('eye_ring_' + n, 'head', C.brass, [x, y, z]).add(washer(1.0, 1.42, .55, 12), [x, y, z - .1]);
    P('eye_' + n, 'head', EYE, [x, y, z], true).add(cyl(1.08, .98, .4, 12), [x, y, z - .12], [-X, 0, 0]);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [x, y, z - .3]).add(cyl(.74, .66, .24, 10), [x - s * .08, y - .05, z - .4], [-X, 0, 0]);
    P('eye_pupil_' + n, 'eye_iris_' + n, C.pupil, [x, y, z - .5]).add(cyl(.44, .38, .2, 8), [x - s * .12, y - .08, z - .56], [-X, 0, 0]);
    P('eye_shine_' + n, 'eye_iris_' + n, C.white, [x, y, z - .6]).add(blob(.2, .2, .12, 6, 2, 1), [x + .3, y + .26, z - .68]);
    P('ear_' + n, 'head', C.brass, [s * 4.3, 20.5, .2]).add(cyl(1.45, 1.45, .8, 14), [s * 4.6, 20.6, .2], [0, 0, X]);
    P('ear_cap_' + n, 'ear_' + n, C.brassLight, [s * 4.9, 20.6, .2]).add(cyl(.95, .75, .45, 12), [s * 5.1, 20.6, .2], [0, 0, -s * X]);
  });

  /* top hat chimney */
  P('hat_brim', 'head', C.rust, [0, 23.5, 0]).add(cyl(4.75, 4.45, .5, 16), [0, 23.72, 0]).add(cyl(4.45, 3.4, .45, 16), [0, 24.18, 0]);
  P('hat_band', 'hat_brim', C.brass, [0, 24.3, 0]).add(cyl(2.85, 2.75, 1.4, 14), [0, 25.0, 0]);
  P('chimney_pot', 'hat_band', C.brassLight, [0, 25.6, 0]).add(cyl(2.4, 2.55, 2.7, 14), [0, 26.95, 0]);
  P('chimney_rim', 'chimney_pot', C.brass, [0, 28.2, 0]).add(washer(2.1, 3.05, 1.7, 14), [0, 29.15, 0], [X, 0, 0]);
  P('chimney_hole', 'chimney_pot', C.joint, [0, 28.3, 0]).add(cyl(2.3, 2.3, .4, 14), [0, 28.5, 0]);
  const hv = P('hat_rivets', 'hat_band', C.brassDark, [0, 27, 0]);
  for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2 + .3, nrm = [Math.cos(a), 0, Math.sin(a)];
    if (nrm[2] > -.8) stud(hv, [nrm[0] * 2.84, 24.9, nrm[2] * 2.84], nrm, .26); stud(hv, [nrm[0] * 3.02, 29.3, nrm[2] * 3.02], nrm, .28); }
  P('hat_gear', 'hat_band', C.brassDark, [0, 25.3, -2.8]).add(gear(1.8, 1.38, .5, 9), [0, 25.3, -3.0]).add(washer(.85, 1.25, .25, 10), [0, 25.3, -3.32]);
  P('weak_core_3', 'hat_gear', CORE, [0, 25.3, -3.2], true).add(blob(.95, .95, .45, 10, 4, 1), [0, 25.3, -3.34]);

  /* arms */
  side((n, s) => {
    const sh = [s * 6.0, 16.2, 1.0], el = [s * 8.5, 12.7, 1.1], wr = [s * 9.3, 8.9, .7], k = s < 0 ? 3 : 4, f = s < 0 ? 5 : 6;
    P('arm_' + n, 'body', C.joint, sh).add(blob(1.7, 1.7, 1.8, 12, 6, 1), [s * 6.5, 16.0, 1.0]).add(tube([sh, [s * 8.0, 14.6, 1.1], el], .95, 8));
    P('upper_arm_' + n, 'arm_' + n, C.rust, [s * 7.4, 15.0, 1.1]).add(beam([s * 7.4, 15.0, 1.1], [s * 8.4, 13.2, 1.1], 2.6, 2.8, .7));
    P('armor_plate_' + k, 'arm_' + n, C.rustLight, sh).add(blob(2.75, 2.55, 2.95, 14, 5, .8, -.12, 1), [s * 7.75, 15.85, 1.1], [0, 0, -s * .38]);
    P('pauldron_rim_' + n, 'armor_plate_' + k, C.brass, sh).add(blob(2.95, .85, 3.15, 14, 2, .7), [s * 7.82, 15.45, 1.1], [0, 0, -s * .38]);
    stud(P('pauldron_rivet_' + n, 'pauldron_rim_' + n, C.brassLight, [s * 8.2, 16.6, -1.6]), [s * 8.0, 16.6, -1.66], FRONT, .5);
    P('elbow_' + n, 'arm_' + n, C.brass, el).add(cyl(1.0, 1.0, 3.0, 12), [s * 8.55, 12.65, 1.1], [0, 0, X]);
    P('forearm_' + n, 'arm_' + n, C.joint, el).add(tube([el, wr], 1.2, 8));
    P('armor_plate_' + f, 'forearm_' + n, C.rust, el).add(blob(2.05, 1.95, 2.2, 12, 5, .55), [s * 8.95, 10.8, .9], [0, 0, s * .2]);
    P('wrist_cuff_' + n, 'forearm_' + n, C.brass, wr).add(blob(2.45, .9, 2.55, 12, 3, .42), [s * 9.3, 9.0, .75], [0, 0, s * .16]);
    const wrv = P('arm_rivets_' + n, 'forearm_' + n, C.brassLight, [s * 9.3, 9.0, -1.7]);
    for (const x of [8.4, 10.2]) stud(wrv, [s * x, 9.02 + (x - 9.3) * .16, -1.78], FRONT, .3);
    const h = P('hand_' + n, 'forearm_' + n, C.stone, wr);
    h.add(blob(2.05, 2.1, 2.15, 12, 6, .78), [s * 9.45, 6.5, .4]).add(blob(1.0, 1.35, 1.15, 8, 4, .9), [s * 7.8, 6.2, -.5], [0, 0, -s * .4])
      .add(blob(1.75, .85, 1.85, 10, 3, .7), [s * 9.25, 4.95, .2]);
  });

  /* legs */
  side((n, s) => {
    const hip = [s * 3.0, 7.0, .2], kn = [s * 3.7, 4.4, .1], an = [s * 3.85, 2.0, 0], i = s < 0 ? 7 : 8;
    P('leg_' + n, 'body', C.rust, hip).add(blob(1.85, 1.9, 2.15, 12, 5, .7), [s * 3.35, 5.75, .2], [0, 0, s * .12]);
    P('knee_joint_' + n, 'leg_' + n, C.joint, kn).add(cyl(1.25, 1.25, 3.3, 10), [s * 3.7, 4.4, .2], [0, 0, X]);
    P('knee_cap_' + n, 'knee_joint_' + n, C.brass, [s * 3.8, 4.45, -1.8]).add(cyl(1.4, 1.15, .85, 14), [s * 3.8, 4.45, -2.0], [-X, 0, 0]).add(cyl(.62, .62, .55, 10), [s * 5.55, 4.4, .2], [0, 0, X]);
    const kr = P('knee_rivets_' + n, 'knee_cap_' + n, C.brassLight, [s * 3.8, 4.45, -2.4]);
    for (const [dx, dy] of [[-.62, .5], [.62, .5], [-.62, -.5], [.62, -.5]]) stud(kr, [s * 3.8 + dx, 4.45 + dy, -2.44], FRONT, .2);
    P('shin_' + n, 'knee_joint_' + n, C.joint, kn).add(cyl(1.3, 1.15, 2.6, 10), [s * 3.8, 3.0, .2]);
    P('armor_plate_' + i, 'shin_' + n, C.rustDark, kn).add(cyl(2.25, 1.8, 2.3, 14), [s * 3.85, 2.75, .2]);
    P('foot_' + n, 'shin_' + n, C.stone, an).add(blob(2.6, 2.05, 3.35, 14, 4, .72, 0, 1), [s * 3.9, .6, -.5]);
    P('foot_sole_' + n, 'foot_' + n, C.brass, an).add(blob(2.85, .42, 3.65, 14, 2, .6), [s * 3.9, .42, -.5]);
    P('ankle_pin_' + n, 'foot_' + n, C.brassLight, [s * 6.1, 1.75, .1]).add(cyl(.75, .75, .55, 10), [s * 6.2, 1.75, .1], [0, 0, X]);
  });

  /* fit to the target box: footprint centred, feet on Y 0 */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  for (let i = 1; i <= 8; i++) REST[i] = map['armor_plate_' + i].pivot[1];
  return { spec, parts, map, fitScale: k };
}
function bounds(tris) { const min = [1e9, 1e9, 1e9], max = [-1e9, -1e9, -1e9]; for (const t of tris) for (const v of t) for (let i = 0; i < 3; i++) { if (v[i] < min[i]) min[i] = v[i]; if (v[i] > max[i]) max[i] = v[i]; } return { min, max }; }
const hex2 = h => [0, 2, 4].map(i => parseInt(h.substr(i, 2), 16) / 255);
const lin = c => c <= .04045 ? c / 12.92 : Math.pow((c + .055) / 1.055, 2.4);
// indexed buffers; soft normals below a 50 degree crease, painted light from above as vertex colour
function finish(p) {
  const key = v => v.map(x => Math.round(x * 1e3)).join(), faces = [], at = new Map();
  let degenerate = 0;
  for (const t of p.tris) {
    const c = cross(sub(t[1], t[0]), sub(t[2], t[0]));
    if (len(c) < 1e-6) { degenerate++; continue; }
    const f = { t, c, n: norm(c) }; faces.push(f);
    for (const v of t) { const k = key(v); (at.get(k) || at.set(k, []).get(k)).push(f); }
  }
  const pos = [], nrm = [], col = [], idx = [], seen = new Map(), base = hex2(p.hex);
  for (const f of faces) for (const v of f.t) {
    let n = [0, 0, 0]; for (const g of at.get(key(v))) if (dot(g.n, f.n) > .64) n = add(n, g.c);
    n = norm(n);
    const r = sub(v, p.pivot), k = key(r) + '|' + key(n);
    let i = seen.get(k);
    if (i === undefined) { i = pos.length / 3; seen.set(k, i); pos.push(...r); nrm.push(...n); const shade = p.glow ? 1 : .96 + .14 * n[1]; col.push(...base.map(x => Math.min(1, x * shade))); }
    idx.push(i);
  }
  const b = bounds(p.tris);
  p.geo = { pos: new Float32Array(pos), nrm: new Float32Array(nrm), col: new Float32Array(col), idx: new Uint16Array(idx) };
  p.triCount = idx.length / 3; p.size = [0, 1, 2].map(i => b.max[i] - b.min[i]); p.bounds = b; p.degenerate = degenerate;
}

/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const ROOT = 'Titan13_LavaSchmelzer';
const STATES = {
  idle: { d: 4.8, loop: 1, w: 0, a: 4.8, r: 0 }, walk: { d: 3.0, loop: 1, w: 0, a: 3.0, r: 0 },
  alert: { d: 1.5, w: .3, a: .4, r: .8 }, attack: { d: 2.8, w: 1.1, a: .3, r: 1.4 }, attack2: { d: 2.7, w: 1.0, a: .5, r: 1.2 },
  hit: { d: .8, w: .08, a: .22, r: .5 }, stun: { d: 2.4, loop: 1, w: 0, a: 2.4, r: 0 }, stunned: { d: 3.4, w: .6, a: 2.0, r: .8 },
  death: { d: 3.6, w: 1.1, a: 1.4, r: 1.1 }, respawn: { d: 2.0, w: .25, a: 1.1, r: .65 }, victory: { d: 3.0, w: .45, a: 1.9, r: .65 },
  taunt: { d: 2.4, w: .45, a: 1.4, r: .55 }, entrance: { d: 4.0, w: 1.2, a: 1.7, r: 1.1 }, phase2: { d: 2.2, w: .5, a: .8, r: .9 },
  phase3: { d: 2.5, w: .6, a: .9, r: 1.0 }, enrage: { d: 2.4, w: .5, a: 1.4, r: .5 },
  damage1: { d: 1.2, w: .1, a: .6, r: .5 }, damage2: { d: 1.3, w: .1, a: .7, r: .5 }, damage3: { d: 1.4, w: .1, a: .8, r: .5 },
  damage4: { d: 1.5, w: .1, a: .8, r: .6 }, damage5: { d: 2.8, w: .4, a: 1.6, r: .8, hold: 1 }
};
// Lasting condition per damage state and phase: which armour is gone and how far the doors stand open.
const CONDITION = { damage1: { off: [1], hatch: 0 }, damage2: { off: [1, 4], hatch: 0 }, damage3: { off: [1, 4, 5, 8], hatch: .35 },
  damage4: { off: [1, 4, 5, 8, 2, 7], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [3, 6, 7], hatch: 1 } };
const REST = {}; // armour pivot heights, filled by build, so a dropped plate can reach the floor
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
  let lid = 0, wide = 0, look = [0, 0], jaw = 0, core = 0, gears = 0, fire = 0, door = 0;
  // legs hang from the body, so every body move is undone on the legs to keep the feet planted
  const crouch = c => { Mv('body', 0, -c, 0); both(n => { Mv('leg_' + n, 0, c, 0); R('knee_joint_' + n, -c * .05); R('foot_' + n, c * .05); }); };
  const lean = (x, z) => { R('body', x, 0, z || 0); both(n => R('leg_' + n, -x, 0, -(z || 0))); };
  const arms = (x, out, bend, hand) => both((n, s) => { R('arm_' + n, x, 0, s * out); R('forearm_' + n, bend || 0); R('hand_' + n, hand || 0); });
  if (state === 'idle') {
    const b = Math.sin(u * W * 2);
    Sc('body', 1 + .008 * b, 1 + .014 * b * bo, 1 + .008 * b); R('head', .03 * Math.sin(u * W * 2 - .9), .2 * Math.sin(u * W), .02 * Math.sin(u * W - .5));
    both((n, s) => { R('arm_' + n, .05 * Math.sin(u * W * 2 - .7), 0, s * (.03 + .025 * b)); R('forearm_' + n, .06 * Math.sin(u * W * 2 - 1.3)); R('hand_' + n, .08 * Math.sin(u * W * 2 - 2)); });
    lid = Math.max(bump(.22, .24, .27, u), bump(.71, .73, .76, u)); look = [.16 * Math.sin(u * W), .08 * Math.sin(u * W * 3)];
    core = .06 * Math.sin(u * W * 2); gears = u * W; fire = u * W * 9; jaw = .02 * (1 + b); R('hat_brim', .015 * Math.sin(u * W * 2 - 1.6), 0, .015 * Math.sin(u * W - 1.6));
  } else if (state === 'walk') { // slow heavy gait: the weight moves over the standing foot, then drops
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), lift = Math.max(0, Math.sin(ph));
      Mv('leg_' + n, 0, 2.1 * lift, -1.6 * Math.cos(ph)); R('leg_' + n, .3 * lift); R('foot_' + n, -.3 * lift);
      R('arm_' + n, -.55 * Math.cos(ph), 0, s * .12); R('forearm_' + n, .25 + .2 * Math.sin(ph - .9)); R('hand_' + n, .1 * Math.sin(ph - 1.6)); });
    const step = Math.abs(Math.sin(u * W));
    crouch((1 - step) * .9 * bo); Mv('body', -Math.sin(u * W) * 1.0, 0, 0); lean(-.07, Math.sin(u * W) * .09);
    R('head', .02 - .05 * (1 - step), Math.sin(u * W - .6) * .08, -Math.sin(u * W - .6) * .03); R('hat_brim', -.05 * (1 - step), 0, 0);
    gears = u * W * 2; fire = u * W * 6; jaw = .06 * (1 - step);
  } else if (state === 'alert') {
    const j = bump(0, .22 * an, .55, T), h = bump(.22, .5, 1.4, T);
    crouch(j * an); Mv(ROOT, 0, h * 1.2 * bo, 0); R('head', .2 * h * ov); arms(-.1 * h, .35 * h, .25 * h, -.3 * h);
    wide = .28 * h; jaw = .35 * h; look = [0, .1 * h]; core = .3 * h; fire = T * 14; Mv('hat_brim', 0, .8 * bump(.3, .55, .9, T) * ov, 0);
  } else if (state === 'attack') { // two fist slam: both arms high, then into the ground
    const wind = sm(0, 1.05, T) * (1 - sm(1.1, 1.3, T)), slam = sm(1.1, 1.32, T) * (1 - sm(1.7, 2.8, T));
    arms(2.5 * wind * an + .7 * slam, .7 * wind + .05 * slam, .35 * wind - .2 * slam, .2 * wind);
    lean(.24 * wind * an - .55 * slam * ov); R('head', -.05 * wind + .3 * slam); crouch(.5 * wind + 2.6 * slam);
    Mv('body', Math.sin(T * 42) * .09 * wind, 0, 0); lid = .5 * (wind + slam); jaw = .1 * wind + .4 * slam; core = .5 * wind; fire = T * 18; gears = sm(0, 1.3, T) * W * 2; door = .5 * slam;
  } else if (state === 'attack2') { // wind the whole torso and sweep the right fist, the chimney lobs lava
    const wind = sm(0, .95, T) * (1 - sm(.95, 1.2, T)), sw = sm(.95, 1.35, T) * (1 - sm(1.75, 2.7, T));
    R('body', 0, -.6 * wind * an + .75 * sw * ov, 0); both((n) => R('leg_' + n, 0, .6 * wind * an - .75 * sw * ov, 0));
    R('head', .18 * wind - .15 * sw, .4 * wind - .45 * sw, 0);
    R('arm_R', -.5 * wind + 1.5 * sw, -.4 * wind + .5 * sw, 1.15 * wind * an + .7 * sw); R('forearm_R', .7 * wind + .1 * sw); R('arm_L', .4 * sw, 0, -.5 * wind - .2 * sw); R('forearm_L', .5 * wind);
    crouch(.8 * wind + .4 * sw); Sc('chimney_pot', 1 + .18 * wind, 1 - .14 * wind + .2 * bump(1.0, 1.12, 1.45, T), 1 + .18 * wind); lid = .4 * (wind + sw); jaw = .3 * sw; core = .3 * wind; fire = T * 16;
  } else if (state === 'hit') {
    const k = bump(0, .1, .8, T), j = Math.sin(T * 30) * Math.exp(-T * 5.5);
    Mv('body', j * .3, 0, k * .9); both(n => Mv('leg_' + n, -j * .3, 0, -k * .9)); lean(k * .14, j * .05); R('head', k * .28 * ov, 0, j * .14);
    Sc('body', 1 + .05 * j, 1 - .05 * j, 1 + .05 * j); arms(-.2 * k, .3 * k, .2 * k); lid = k; jaw = .45 * k; core = .45 * k; fire = T * 20; Mv('hat_brim', 0, 1.0 * bump(.04, .2, .5, T), 0); R('hat_brim', .2 * j, 0, .2 * j);
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); lean(.04 * Math.cos(u * W), .05 * Math.sin(u * W)); arms(.08 * Math.sin(u * W), .1, .1);
    lid = .55; jaw = .22; look = [.18 * Math.cos(u * W * 2), .12 * Math.sin(u * W * 2)]; R('hat_brim', .1 * Math.sin(u * W * 2), 0, .1 * Math.cos(u * W * 2)); gears = u * W; fire = u * W * 3;
  } else if (state === 'stunned') { // sags, doors swing open: the chest core is exposed
    const k = sm(0, .6, T) * (1 - sm(2.6, 3.4, T));
    crouch(1.7 * k); lean(-.2 * k); R('head', -.3 * k, 0, .18 * Math.sin(T * 2.6) * k); arms(.25 * k, .05 * k, .15 * k, -.4 * k);
    lid = .65 * k; jaw = .4 * k; door = k; core = .25 * Math.sin(T * 8) * k; fire = T * 4;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .8, 1.1, T), fall = sm(1.1, 1.9, T), after = Math.max(0, T - 1.9), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.9 ? 1 : 0);
    const down = state === 'death' ? 1 : .55;
    Mv('body', Math.sin(T * 47) * .3 * shake, -5.0 * fall * down + bnc * .9, 0); Sc('body', 1 + .06 * shake, 1 + .06 * shake, 1 + .06 * shake);
    both((n, s) => { Mv('leg_' + n, s * 1.2 * fall * down, 3.9 * fall * down, -1.2 * fall * down); R('leg_' + n, 1.45 * fall * down, 0, s * .25 * fall); R('knee_joint_' + n, -.2 * fall * down);
      R('arm_' + n, .35 * fall, 0, s * .5 * fall * down); R('forearm_' + n, .7 * fall); });
    R('head', -.35 * fall, .3 * fall, .3 * fall); Mv('head', 0, 1.1 * bnc, 0);
    if (state === 'death') { const pop = sm(1.1, 2.0, T); Mv('hat_brim', 4.5 * pop, bump(1.1, 1.5, 2.3, T) * 3 - 6 * sm(1.5, 2.3, T), 1.5 * pop); R('hat_brim', 0, 0, -2.4 * pop); }
    lid = sm(1.0, 1.6, T); jaw = .5 * fall; door = fall; core = .5 * shake; fire = T * 30; gears = sm(0, 1.8, T) * 9;
  } else if (state === 'respawn') {
    const k = sm(.25, 1.1, T), pop = bump(1.1, 1.35, 1.9, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.1, 1.5, T); core = bump(1.1, 1.4, 1.9, T) * .4; fire = T * 12; gears = T * 3;
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.45, 1.3, T)) + hop(sm(1.45, 2.3, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .32, .52, T) + bump(1.25, 1.4, 1.55, T) + bump(2.25, 2.45, 2.8, T);
    crouch(1.0 * dip * an); Mv(ROOT, 0, h * 1.8 * bo, 0); arms(2.4 * up, .35 * up, .4 * up + .25 * Math.sin(T * 12) * up); R('head', .1 * up, 0, .12 * Math.sin(T * 6) * up);
    R('body', 0, .08 * Math.sin(T * 6) * up, 0); jaw = .45 * up; lid = .15 * up; Mv('hat_brim', 0, h * .7 * ov, 0); R('hat_brim', 0, T * 3 * up, 0); core = .2 * up; fire = T * 14; gears = T * 4;
  } else if (state === 'taunt') { // drums its furnace
    const k = sm(0, .45, T) * (1 - sm(1.85, 2.4, T));
    both((n, s) => { const d = Math.max(0, Math.sin(T * 10 + (s > 0 ? Math.PI : 0))); R('arm_' + n, (.85 + .25 * d) * k, -s * .55 * k, s * .1 * k); R('forearm_' + n, (.8 - .35 * d) * k, -s * .35 * k, 0); });
    lean(.08 * k); R('head', .15 * k, .1 * Math.sin(T * 5) * k); lid = .25 * k; jaw = .25 * k * Math.abs(Math.sin(T * 10)); core = .25 * k; fire = T * 12;
  } else if (state === 'entrance') {
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.7, T), sh = Math.sin(T * 38) * roar;
    crouch(2.4 * (1 - rise)); lean(-.25 * (1 - rise) + .12 * roar); R('head', -.35 * (1 - rise) + .28 * roar + sh * .02); arms(.2 * roar, .9 * roar * ov, .6 * roar, -.4 * roar);
    Mv('body', sh * .1, 0, 0); lid = 1 - sm(1.0, 1.5, T); jaw = .55 * roar; door = .9 * roar; core = .4 * roar; fire = T * (8 + 14 * roar); gears = sm(1.0, 3.8, T) * 12;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 34) * k;
    crouch(.8 * bump(0, .4, .9, T)); lean(.1 * k); R('body', 0, sh * .03, 0); R('head', .22 * k, sh * .06, 0); arms(.3 * k, .7 * k, .5 * k);
    both((n, s) => R('exhaust_pipe_' + n, 0, 0, s * .18 * sh)); lid = .45 * k; jaw = .5 * k; core = .35 * Math.abs(sh); fire = T * 24; gears = T * (state === 'enrage' ? 9 : 4);
    Mv('hat_brim', 0, Math.abs(sh) * .5, 0);
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .14, S.d, T), j = Math.sin(T * 26) * Math.exp(-T * 4) * lv * .4;
    lean(k * .04 * lv, j * .04); R('head', k * .1 * lv, 0, j * .08); Mv('body', j * .2, 0, 0); arms(-.05 * lv * k, .08 * lv * k); lid = .15 * lv * k; jaw = .1 * lv * k; core = .12 * lv * k; fire = T * 12;
  }
  // lasting damage / phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    for (const i of c.off) { const n = 'armor_plate_' + i, side = i % 2 ? -1 : 1, shrink = 1 - .999 * sm(.75, 1, f);
      Mv(n, side * (i > 6 ? 2.6 : 2.0) * f, bump(0, .25, .6, f) * 1.5 - Math.max(0, (REST[i] || 8) - 2.2) * f * f, -(i === 8 || i === 6 || i === 4 ? -1.2 : 2.6) * f); R(n, 1.9 * f, side * 1.1 * f, side * .8 * f); Sc(n, shrink, shrink, shrink); }
    door = Math.max(door, c.hatch * f);
    // the more plates are gone, the more it sags
    const w = Math.min(1, c.off.length / 7) * f;
    lean(-.09 * w, .03 * w); R('head', -.12 * w, 0, -.12 * w); R('arm_R', 0, 0, -.04 * w); R('hand_R', -.5 * w, 0, .2 * w); R('forearm_R', -.2 * w); lid += .35 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.9, 3.6, T); Sc(ROOT, f, f, f); }
  R('hatch_door_L', 0, 1.9 * door); R('hatch_door_R', 0, -1.9 * door);
  R('core_gear_front', 0, 0, gears); R('back_core_ring', 0, 0, -gears); R('chest_gear', 0, 0, gears * 2); both((n, s) => R('inner_gears_' + n, 0, 0, 0));
  R('jaw', -jaw * .55);
  const shut = Math.max(.12, 1 - Math.min(1, Math.max(0, lid))) * (1 + wide);
  both(n => { Sc('eye_' + n, 1 + wide, shut, 1); Mv('eye_iris_' + n, look[0], look[1], 0); });
  for (const i of [1, 2, 3]) Sc('weak_core_' + i, 1 + core, 1 + core, 1 + core * .4);
  Sc('furnace_fire', 1, 1 + .1 * Math.sin(fire) + Math.max(0, core) * .2, 1);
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
const REQUIRED = ['body', 'head', 'hatch_door_L', 'hatch_door_R', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'arm_L', 'arm_R', 'leg_L', 'leg_R', 'exhaust_pipe_L', 'exhaust_pipe_R', 'armor_plate_1', 'armor_plate_2', 'armor_plate_3', 'armor_plate_4', 'armor_plate_5', 'armor_plate_6', 'armor_plate_7', 'armor_plate_8'];
// lowest vertex over every clip, with the same transform order as the export (scale, rotate, move)
function lowest(model) {
  let y = 0, at = 'rest';
  for (const state of Object.keys(STATES)) for (let f = 0; f <= 24; f++) {
    const P = pose(state, STATES[state].d * f / 24.001, model.spec.personality);
    const apply = (q, v) => q ? add(rot([v[0] * q.s[0], v[1] * q.s[1], v[2] * q.s[2]], q.r), q.t) : v;
    for (const p of model.parts) { const chain = []; for (let c = p; c; c = c.parent ? model.map[c.parent] : null) chain.push(c);
      if (chain.some(c => P[c.name] && P[c.name].s[0] < .05) || (P[ROOT] && P[ROOT].s[0] < .5)) continue;
      for (let i = 0; i < p.geo.pos.length; i += 3) { let v = [p.geo.pos[i], p.geo.pos[i + 1], p.geo.pos[i + 2]];
        for (const c of chain) v = add(apply(P[c.name], v), restT(model, c));
        v = apply(P[ROOT], v); if (v[1] < y) { y = v[1]; at = state + ' ' + p.name; } } } }
  return { y, at };
}
function selfTest(model) {
  const bytes = glb(model), g = parse(bytes), J = g.json, rows = [], spec = model.spec;
  const T = (name, ok, info) => rows.push({ name, ok: !!ok, info: String(info) });
  const meshNodes = J.nodes.filter(n => n.mesh !== undefined), names = J.nodes.map(n => n.name);
  T('File length matches header', g.length === bytes.length, bytes.length + ' bytes');
  const missing = REQUIRED.filter(r => !names.includes(r));
  T('Exact part names from the brief', !missing.length, missing.join(' ') || REQUIRED.length + ' present');
  T('Names unique', new Set(names).size === names.length, names.length + ' nodes');
  const parentOf = {}; J.nodes.forEach((n, i) => (n.children || []).forEach(c => parentOf[c] = i));
  const badTree = model.parts.filter(p => J.nodes[parentOf[names.indexOf(p.name)]].name !== (p.parent || spec.id));
  T('Parent and child tree', !badTree.length && J.scenes[0].nodes.length === 1 && J.nodes[0].name === spec.id, 'one root ' + spec.id + ', ' + meshNodes.length + ' parts');
  const clips = (J.animations || []).map(a => a.name), miss = Object.keys(STATES).filter(c => !clips.includes(c));
  T('Animation clips', !miss.length && clips.length === Object.keys(STATES).length, clips.length + ' clips' + (miss.length ? ', missing ' + miss.join(' ') : ''));
  const low = lowest(model);
  T('No clip sinks the model into the floor by more than 1 stud', low.y > -1, 'lowest ' + low.y.toFixed(2) + ' studs (' + low.at + '); checked at 24 frames per clip');
  T('Extras on every part', meshNodes.every(n => n.extras && n.extras.part && n.extras.colour && typeof n.extras.glow === 'boolean'), meshNodes.length + ' parts carry glow and colour');
  const world = i => i === undefined ? [0, 0, 0] : add(J.nodes[i].translation || [0, 0, 0], world(parentOf[i]));
  const mn = [1e9, 1e9, 1e9], mx = [-1e9, -1e9, -1e9]; let tri = 0, nan = 0, oneMat = true, indexed = true; const thin = [], pivotBad = [];
  J.nodes.forEach((n, i) => { if (n.mesh === undefined) return; const prs = J.meshes[n.mesh].primitives; if (prs.length !== 1) oneMat = false; if (prs[0].indices === undefined) indexed = false;
    const pos = g.read(prs[0].attributes.POSITION), idx = g.read(prs[0].indices), w = world(i), a = [1e9, 1e9, 1e9], b = [-1e9, -1e9, -1e9];
    for (let v = 0; v < pos.length; v++) { const k = v % 3, x = pos[v] + w[k]; if (!isFinite(x)) nan++; a[k] = Math.min(a[k], x); b[k] = Math.max(b[k], x); }
    for (let k = 0; k < 3; k++) { mn[k] = Math.min(mn[k], a[k]); mx[k] = Math.max(mx[k], b[k]); }
    if (Math.min(b[0] - a[0], b[1] - a[1], b[2] - a[2]) < .15) thin.push(n.name);
    const out = len([0, 1, 2].map(k => Math.max(a[k] - w[k], 0, w[k] - b[k]))); if (out > Math.max(.8, len(sub(b, a)) * .25)) pivotBad.push(n.name);
    tri += idx.length / 3; });
  const box = [0, 1, 2].map(k => mx[k] - mn[k]), dev = box.map((v, k) => 100 * (v - spec.size[k]) / spec.size[k]);
  T('Bounding box within 2 percent of the reference box', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs; brief guide says ' + spec.guideSize.join(' x ') + ', depth NOT stretched');
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const eye = world(names.indexOf('eye_L'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -1, 'eyes at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part (checked by distance only)');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const sil = Math.max(model.map.body.triCount, model.map.head.triCount);
  const big = model.parts.filter(p => /rivets|rivet_|cracks|shine|hinges|pin_/.test(p.name) && p.triCount > sil);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name + ' ' + p.triCount).join(' ') || 'every decor part is under ' + sil);
  T('One material per part, indexed', oneMat && indexed && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White material, colour in COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'all white, all with COLOR_0');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(' ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  const dropped = model.parts.reduce((s, p) => s + p.degenerate, 0);
  T('No NaN, no degenerate triangles', !nan && !dropped, 'NaN ' + nan + ', dropped ' + dropped);
  let sym = 0, pairs = 0, worst = ''; for (const p of model.parts) if (/_L$/.test(p.name)) { const q = model.map[p.name.replace(/_L$/, '_R')]; if (!q || /cracks|rivets|shine/.test(p.name)) continue; pairs++;
    const d = Math.max(Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0]), Math.abs(p.bounds.min[1] - q.bounds.min[1])); if (d > sym) { sym = d; worst = p.name; } }
  T('Mirror symmetry L and R', sym < .2, 'worst ' + sym.toFixed(3) + ' studs ' + (worst ? '(' + worst + ') ' : '') + 'over ' + pairs + ' pairs; lava seams, rivets and eye highlights are meant to differ');
  return { rows, ok: rows.every(r => r.ok), tri, box, bytes, symmetry: sym };
}

/* ---------- manifest ---------- */
function manifest(model, test) {
  const S = model.spec, r3 = a => a.map(v => +v.toFixed(3));
  return { id: S.id, type: S.type, run: 'A+B', unit: '1 = 1 stud', front: '-Z', total_triangles: test.tri, budget: S.budget, bbox: r3(test.box), ground_offset: 0, symmetry_error: +test.symmetry.toFixed(3), fit_scale_per_axis: r3(model.fitScale),
    parts: model.parts.map(p => ({ name: p.name, game_name: gameName(model, p), triangles: p.triCount, vertices: p.geo.pos.length / 3, size: r3(p.size), pivot: r3(p.pivot), parent: p.parent || S.id, colour: '#' + p.hex, glow: p.glow, roblox_material: p.glow ? 'Neon' : 'SmoothPlastic' })),
    roblox_joints: model.parts.map(p => ({ name: 'j_' + p.name, part0: p.parent || S.id, part1: p.name, c0_offset: r3(restT(model, p)), c1_offset: [0, 0, 0] })),
    damage_states: [1, 2, 3, 4, 5].map(i => ({ state: i, removed: CONDITION['damage' + i].off.map(n => 'armor_plate_' + n), hatch_open: CONDITION['damage' + i].hatch })),
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 12; f++) { const ps = pose(state, s.d * f / 12.5, S.personality); for (const [n, v] of Object.entries(ps)) if (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005)) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, CONDITION, ROOT, pose, rng, build, glb, parse, selfTest, manifest, gameName, restT, hex2, REQUIRED };
})(typeof window !== 'undefined' ? window : globalThis);
