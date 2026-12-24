window.MK_REVIEW = [
{ title: 'Three biggest deviations from the reference', text: `1. Weapon: the reference holds a rifle. As briefed (no realistic weapons) this is a fat toy pipe cannon. It is thicker and hides more of the chest and one leg from the front.
2. Eyes: the reference eyes are turquoise. The brief fixes warm yellow FFF0A0 for eyes, turquoise 7FE8FF is used for the energy parts.
3. Surface: the cloud is nine faceted balls, without the soft drawn outline and stitched seams. The robot has no rivets, scratches or layered shoulder plates (2489 of 2500 triangles are used).` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed (checked again in new renders):
1. Cloud looked like a smooth cake. Rebuilt from overlapping puffs, buried triangles removed.
2. Robot floated above the cloud. Cloud raised and seated.
3. 3364 triangles. Reduced to 2489.
4. Cannon covered the whole body from the front. Angled further sideways.
5. Mouth plate too small. Enlarged.
6. Puffs looked like faceted grapes. Softer normals.
7. Ram attack drove the cannon into the floor. Muzzle now stays up.
8. Stun looked like idle. Head roll and droop added.
9. A background tab switched the effects down. Throttled frames are ignored now.
10. Sounds were far too quiet (-21 dB). Master gain raised, level measured offline.
Still open:
11. Knee and elbow joints are hard to see at game distance.
12. The cannon points at the viewer in the front view, so the 32 px silhouette reads mostly as cloud plus lump.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: the cloud bobs, the robot breathes, looks around and blinks.
walk: the cloud leans forward and trails puffs while the legs dangle.
alert: a small hop, wide eyes and a drawn exclamation mark.
attack: one second with the barrel rising and the body leaning back under a ground ring, then a lobbed shot and a splash.
attack2: the cloud coils back and rams forward with the cannon swung across.
hit: white flash, jelly shove, sparks and a number.
stun: rolling head, circling pupils, drooping cannon.
death: it swells, pops into its pieces with coins, then shrinks away.
respawn: grows back with an overshoot.
victory: two hops with the cannon held high and confetti.
taunt: pulls its goggles over its eyes and nods.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Cloud is bumpier and harder edged than the drawing.
2. Cannon dominates the front view.
3. Forearms can drift a little from the hands while the cannon lifts, because the joints are rigid parts.
4. Death pieces move on fixed paths, they do not tumble or bounce by themselves.
5. Sound is synthesised and was not judged by ear.
6. The outline exists only in this preview, the game file has none.
7. Not tested on a real phone, and the Studio import of this file is not tested yet.` },
{ title: 'Next ideas', text: `1. A soft single surface cloud with painted seams.
2. Goggle glass that flashes in the alert state.
3. A charging dial on the back tank.
4. Rain drips under the cloud as separate parts.
5. A second cloud colour for a storm variant.` },
{ title: 'Recipe for the next character', text: `1. In SPEC (src_spec.js, also editable in the Spec tab) change id, name, type, size, budget and seed.
2. Change palette and glow hex values (allowed glow list only).
3. Change dims for a sibling, personality and sound for its character.
4. A new body plan needs new part calls in build() and new poses, plus the REQUIRED and MIRROR lists.
5. Run compose.py, export.js and build.js; download only when every Spec check line says PASS.` }
];

/* CloudSniper engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer).
   Composed by compose.py from the src_*.js files and the shared geometry kit of engine_titan. */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'CloudSniper', name: 'Wolken-Schuetze', type: 'ENEMY', seed: 7,
  size: [5.0, 6.8, 7.5], budget: 2500, glow: { energy: '7FE8FF', eye: 'FFF0A0' },
  palette: { blue: '5D9DC6', deepblue: '3F729B', brass: 'C99440', tan: 'AD7C3A', steel: '59636F', dark: '3A3440', cloud: 'DFEAF2', glass: 'A9DEEA', mint: '9CCBB0' },
  dims: { headR: 1.12, eyeX: 0.48, barrelR: 0.4, muzzleR: 0.66, cloudNu: 18, cloudNv: 11 },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 110, clonk: 260, whine: 320 }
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


/* ---------- extra primitives ---------- */
function ball(rx, ry, rz, nu, nv) { // ellipsoid, poles on Y
  const T = [], at = (i, j) => { const a = i / nu * Math.PI * 2, b = j / nv * Math.PI - Math.PI / 2; return [Math.cos(a) * Math.cos(b) * rx, Math.sin(b) * ry, Math.sin(a) * Math.cos(b) * rz]; };
  for (let i = 0; i < nu; i++) for (let j = 0; j < nv; j++) {
    const a = at(i, j), b = at(i + 1, j), c = at(i + 1, j + 1), d = at(i, j + 1);
    if (j === 0) T.push([a, c, d]); else if (j === nv - 1) T.push([a, b, d]); else T.push(...quad(a, b, c, d));
  }
  return orient(T, [0, 0, 0]);
}
/* local +Z becomes dir, local +Y stays as upright as possible: used for everything on the cannon axis */
function aim(tris, origin, dir) {
  const z = norm(dir), x = norm(cross([0, 1, 0], z)), y = cross(z, x);
  return tris.map(t => t.map(p => add(origin, add(add(mul(x, p[0]), mul(y, p[1])), mul(z, p[2])))));
}
const rodZ = (r0, r1, z0, z1, n) => cyl(r0, r1, z1 - z0, n).map(t => { const m = t.map(p => [p[0], -p[2], p[1] + (z0 + z1) / 2]); return m; });
/* puffy cloud: overlapping low poly balls (crisp creases between them), triangles buried in a neighbour are removed */
function cloudPuffs(puffs) {
  const T = [], inside = (v, i) => puffs.some(([c, r], j) => j !== i && len(sub(sub(v, c), [0, .13, 0])) < r * .95);
  puffs.forEach(([c, r], i) => {
    for (const t of ball(r, r * 1.1, r, i ? 7 : 9, 5).map(t => t.map(v => { const p = add(add(v, c), [0, .13, 0]); p[1] = Math.max(0, p[1]); return p; }))) {
      const mid = mul(add(add(t[0], t[1]), t[2]), 1 / 3);
      if (len(cross(sub(t[1], t[0]), sub(t[2], t[0]))) > 1e-3 && !(t.every(v => inside(v, i)) && inside(mid, i))) T.push(t);
    }
  });
  return T;
}

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, D = spec.dims, GL = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const jit = a => (rand() - .5) * a; // seeded hand made irregularity
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const sides = f => { f('L', -1); f('R', 1); };

  /* cloud: the hover base, root of the whole body */
  const puffs = [[[0, 1.05, .3], 1.35], [[-1.62, .95, -.05], .92], [[1.62, .95, -.05], .92], [[-1.02, .8, -1.22], .84], [[1.02, .8, -1.22], .84], [[0, .72, -1.4], .8],
    [[-1.15, 1.05, 1.3], 1.02], [[1.15, 1.05, 1.3], 1.02], [[0, 1.0, 1.78], .94]].map(([c, r], i) => [[c[0] + jit(.1), c[1], c[2] + jit(.1)], r + (i ? jit(.07) : 0)]);
  P('cloud', null, C.cloud, [0, 1.1, .3]).add(cloudPuffs(puffs)).crease = .3; // soft puffs, crisp only where two balls meet
  const nzA = [1.3, .78, -1.35], nzD = norm([.42, -.22, -.88]);
  P('cloud_nozzle', 'cloud', C.brass, nzA).add(aim(rodZ(.3, .38, 0, .95, 8), nzA, nzD)).add(aim(washer(.24, .47, .24, 8), add(nzA, mul(nzD, 1.02)), nzD));
  P('cloud_vent', 'cloud_nozzle', GL.energy, add(nzA, mul(nzD, 1.0)), true).add(aim(rodZ(.27, .2, -.08, .14, 8), add(nzA, mul(nzD, 1.0)), nzD));

  /* torso */
  P('body', 'cloud', C.blue, [0, 2.55, .35]).add(ball(.92, 1.02, .76, 9, 5), [0, 3.5, .35]);
  P('body_trim', 'body', C.brass, [0, 3.0, .35]).add(cyl(.9, .93, .3, 8), [0, 2.95, .35]).add(box(.72, .55, .22), [0, 3.55, -.4]);

  /* back pack with its panel, lamp and hose */
  P('tank_back', 'body', C.tan, [0, 3.5, .95]).add(bev(1.55, 1.7, .9, .22), [0, 3.65, 1.42]);
  P('tank_panel', 'tank_back', C.dark, [0, 3.6, 1.85]).add(box(.34, .72, .18), [.36, 3.75, 1.9]).add(box(.5, .28, .18), [-.3, 3.35, 1.9]);
  P('tank_stripe', 'tank_back', C.mint, [-.3, 4.05, 1.85]).add(box(.55, .2, .18), [-.3, 4.05, 1.9]);
  P('tank_lamp', 'tank_back', GL.energy, [-.3, 3.72, 1.85], true).add(rodZ(.19, .13, -.06, .14, 8), [-.3, 3.72, 1.9]);
  P('tank_pipe', 'tank_back', C.brass, [.55, 4.4, 1.35]).add(tube([[.55, 4.35, 1.35], [.95, 4.85, 1.3], [.85, 5.2, 1.05], [.5, 5.15, .85]], .15, 5));

  /* head */
  const hy = 5.2, hz = .1, hr = D.headR;
  P('head', 'body', C.blue, [0, 4.35, .2]).add(ball(hr, hr * .93, hr * .93, 12, 8), [0, hy, hz]);
  P('head_trim', 'head', C.brass, [0, 5.4, 1.0]).add(box(.8, .95, .2), [0, 5.45, hz + hr * .9], [.22, 0, 0]);
  P('ear_caps', 'head', C.brass, [0, 5.1, hz]).add(cyl(.4, .4, .3, 8), [-hr - .03, 5.1, hz], [0, 0, X]).add(cyl(.4, .4, .3, 8), [hr + .03, 5.1, hz], [0, 0, X]);
  P('face_plate', 'head', C.brass, [0, 4.65, -.8]).add(bev(1.3, .62, .46, .18), [0, 4.62, hz - .78]).add(box(.24, .42, .3), [0, 5.0, hz - .9]);
  P('mouth_slot', 'face_plate', C.dark, [0, 4.56, -1.05]).add(box(.5, .16, .16), [0, 4.55, hz - 1.0]);
  const ex = D.eyeX, ez = hz - hr * .84;
  sides((n, s) => {
    P('eye_ring_' + n, 'head', C.brass, [s * ex, 5.2, ez]).add(washer(.3, .47, .3, 8), [s * ex, 5.2, ez - .08]);
    P('eye_' + n, 'head', GL.eye, [s * ex, 5.2, ez - .05], true).add(rodZ(.25, .33, -.3, -.02, 10), [s * ex, 5.2, ez]);
    P('eye_pupil_' + n, 'eye_' + n, C.dark, [s * ex, 5.2, ez - .32]).add(rodZ(.11, .15, -.42, -.26, 8), [s * ex, 5.2, ez]);
  });
  const gd = [0, .52, -.855];
  const gog = P('goggles', 'head', C.tan, [0, 5.85, -.35]), glass = P('goggle_glass', 'goggles', C.glass, [0, 6.02, -.7]);
  for (const s of [-1, 1]) { const c = [s * .48, 6.0, hz - .72];
    gog.add(aim(washer(.25, .42, .28, 8), c, gd)); glass.add(aim(rodZ(.27, .2, -.04, .14, 7), c, gd)); }
  gog.add(box(.3, .16, .16), [0, 6.02, hz - .74]);
  P('antenna', 'head', C.tan, [hr, 5.45, hz]).add(tube([[hr + .02, 5.35, hz], [hr + .2, 5.8, hz + .02], [hr + .24, 6.55, hz + .02]], .09, 5));
  P('antenna_tip', 'antenna', C.brass, [hr + .24, 6.55, hz]).add(ball(.19, .19, .19, 6, 4), [hr + .24, 6.66, hz + .02]);

  /* cannon: one axis from the rear grip to the muzzle */
  const A = [.95, 3.72, .05], M = [-2.0, 3.35, -4.5], L = len(sub(M, A)), d = norm(sub(M, A));
  const at = (t, up) => add(add(A, mul(d, t)), [0, up || 0, 0]);
  P('cannon_base', 'body', C.tan, at(1.0)).add(aim(bev(.66, .74, 2.1, .2), at(1.15), d)).add(aim(box(.46, .62, .9), at(-.05, -.14), d))
    .add(aim(box(.24, .7, .32), at(.95, -.55), d));
  P('cannon_barrel', 'cannon_base', C.steel, at(2.15)).add(aim(rodZ(D.barrelR * 1.05, D.barrelR, 2.1, L - .35, 10), A, d));
  P('cannon_rings', 'cannon_barrel', C.brass, at(L - .2)).add(aim(washer(.31, D.muzzleR, .62, 8), at(L), d)).add(aim(washer(.34, .53, .36, 8), at(2.45), d));
  P('cannon_core', 'cannon_barrel', GL.energy, at(L), true).add(aim(rodZ(.3, .36, -.1, .22, 8), at(L), d));
  P('cannon_sight', 'cannon_base', C.brass, at(1.55, .4)).add(aim(rodZ(.2, .24, .75, 2.4, 8), add(A, [0, .66, 0]), d)).add(aim(bev(.2, .34, .5, .06), at(1.45, .42), d));
  P('sight_lens', 'cannon_sight', GL.energy, at(2.4, .66), true).add(aim(rodZ(.2, .15, -.04, .14, 8), at(2.42, .66), d));

  /* arms: the upper arms mirror exactly, forearms and hands follow the cannon grips */
  const grip = { R: at(.95, -.55), L: at(2.35, -.42) };
  sides((n, s) => {
    const sh = [s * 1.0, 3.95, .3], el = [s * 1.42, 3.12, -.15], wr = grip[n];
    P('arm_' + n, 'body', C.blue, sh).add(ball(.42, .4, .42, 6, 4), sh).add(tube([sh, el], .27, 6));
    P('arm_joint_' + n, 'arm_' + n, C.brass, el).add(ball(.3, .3, .3, 5, 4), el);
    P('forearm_' + n, 'arm_' + n, C.deepblue, el).add(tube([el, add(el, mul(sub(wr, el), .92))], .23, 6));
    P('hand_' + n, 'cannon_base', C.dark, wr).add(aim(box(.48, .4, .48), wr, d)).add(aim(box(.18, .5, .34), add(wr, [-s * .2, .22, 0]), d));
  });

  /* seated legs */
  sides((n, s) => {
    const hip = [s * .55, 2.75, .05], knee = [s * .95 + jit(.04), 2.98, -1.05], ank = [s * 1.02, 2.2, -1.7];
    P('leg_' + n, 'body', C.blue, hip).add(tube([hip, knee], .3, 6));
    P('leg_joint_' + n, 'leg_' + n, C.brass, knee).add(ball(.42, .42, .42, 5, 4), knee);
    P('shin_' + n, 'leg_' + n, C.blue, knee).add(tube([knee, ank], .29, 6)).add(bev(.76, .48, 1.0, .18), [s * 1.02, 2.02, -1.92]);
  });

  /* fit to the target box: per axis factor stays near 1, footprint centred, lowest point on Y 0 */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k, muzzle: fit(at(L + .3)), nozzle: fit(add(nzA, mul(nzD, 1.25))) };
}
function bounds(tris) { const min = [1e9, 1e9, 1e9], max = [-1e9, -1e9, -1e9]; for (const t of tris) for (const v of t) for (let i = 0; i < 3; i++) { if (v[i] < min[i]) min[i] = v[i]; if (v[i] > max[i]) max[i] = v[i]; } return { min, max }; }
const hex2 = h => [0, 2, 4].map(i => parseInt(h.substr(i, 2), 16) / 255);
const lin = c => c <= .04045 ? c / 12.92 : Math.pow((c + .055) / 1.055, 2.4);
/* indexed buffers; normals are smoothed up to a 50 degree crease (soft toy shapes, crisp bevels);
   the painted gradient lives in the vertex colour so the game shows it too */
function finish(p) {
  const pos = [], nrm = [], col = [], idx = [], seen = new Map(), base = hex2(p.hex), at = new Map(), faces = [];
  const K = v => v.map(x => Math.round(x * 1e4)).join();
  let degenerate = 0;
  for (const t of p.tris) {
    const c = cross(sub(t[1], t[0]), sub(t[2], t[0]));
    if (len(c) < 1e-6) { degenerate++; continue; }
    const f = { t, n: norm(c) }; faces.push(f);
    for (const v of t) { const k = K(v); (at.get(k) || at.set(k, []).get(k)).push(f); }
  }
  const b = bounds(p.tris), hgt = Math.max(.001, b.max[1] - b.min[1]);
  for (const f of faces) for (const v of f.t) {
    let sum = [0, 0, 0]; for (const g of at.get(K(v))) if (dot(g.n, f.n) > (p.crease || .64)) sum = add(sum, g.n);
    const n = norm(sum), r = sub(v, p.pivot), key = K(r) + '|' + n.map(x => Math.round(x * 100)).join();
    let i = seen.get(key);
    if (i === undefined) {
      i = pos.length / 3; seen.set(key, i); pos.push(...r); nrm.push(...n);
      const h = (v[1] - b.min[1]) / hgt, shade = p.glow ? 1 : .84 + .16 * h + .1 * Math.max(0, n[1]) - .06 * Math.max(0, -n[1]);
      const tint = p.glow ? [1, 1, 1] : [1 - .05 * (1 - h), 1 - .02 * (1 - h), 1]; // cooler at the bottom
      col.push(...base.map((x, k) => Math.min(1, x * shade * tint[k])));
    }
    idx.push(i);
  }
  p.geo = { pos: new Float32Array(pos), nrm: new Float32Array(nrm), col: new Float32Array(col), idx: new Uint16Array(idx) };
  p.triCount = idx.length / 3; p.size = [0, 1, 2].map(i => b.max[i] - b.min[i]); p.bounds = b; p.degenerate = degenerate;
}

/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const STATES = {
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 1.6, loop: 1, w: 0, a: 1.6, r: 0 },
  alert: { d: 1.2, w: .2, a: .35, r: .65 }, attack: { d: 2.1, w: 1.0, a: .35, r: .75 }, attack2: { d: 2.0, w: .7, a: .45, r: .85 },
  hit: { d: .7, w: .08, a: .2, r: .42 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 },
  death: { d: 2.8, w: .7, a: 1.3, r: .8 }, respawn: { d: 1.4, w: .2, a: .7, r: .5 }, victory: { d: 2.6, w: .4, a: 1.7, r: .5 },
  taunt: { d: 2.4, w: .5, a: 1.3, r: .6 }
};
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);
const ROOT = 'CloudSniper';

function pose(state, t, per) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  const eyes = (sx, sy) => both(n => Sc('eye_' + n, sx, sy, 1));
  const pupils = (x, y) => both(n => M('eye_pupil_' + n, x, y, 0));
  const lift = a => { R('cannon_base', a); both(n => R('arm_' + n, a * .6)); }; // cannon and arms move as one
  const squash = v => Sc('cloud', 1 + v * .6, 1 - v, 1 + v * .6); // volume roughly kept
  const blink = () => bump(.31, .335, .36, u) + bump(.79, .815, .84, u);
  if (state === 'idle') {
    const b = Math.sin(u * W * 2);
    M('cloud', 0, (.09 + .09 * Math.sin(u * W * 2 - .6)) * bo, 0); squash(.02 * Math.sin(u * W * 2) * bo);
    Sc('body', 1 - .015 * b, 1 + .03 * b, 1 - .015 * b);
    R('head', .03 * Math.sin(u * W * 2 - .9), .2 * Math.sin(u * W), .04 * Math.sin(u * W - .5));
    R('antenna', .06 * Math.sin(u * W * 4 - 1), 0, .1 * Math.sin(u * W * 3));
    lift(.035 * Math.sin(u * W * 2 - 1.2));
    both((n, s) => { R('shin_' + n, .1 * Math.sin(u * W * 3 + (s > 0 ? 1.6 : 0))); });
    pupils(.07 * Math.sin(u * W), .05 * Math.sin(u * W * 2)); eyes(1, 1 - .9 * blink());
  } else if (state === 'walk') {
    const b = Math.sin(u * W * 2);
    M('cloud', .14 * Math.sin(u * W), (.2 + .16 * b) * bo, 0); R('cloud', -.09, 0, .07 * Math.sin(u * W - .4)); squash(.05 * Math.cos(u * W * 2) * bo);
    R('body', -.1 + .03 * Math.sin(u * W * 2 - .8), 0, .06 * Math.sin(u * W - 1.0)); R('head', .07, .06 * Math.sin(u * W - 1.4), -.05 * Math.sin(u * W - 1.6));
    R('antenna', .25 + .1 * Math.sin(u * W * 2 - 1.5)); R('tank_back', .03 * Math.sin(u * W * 2 - 1.2));
    both((n, s) => { R('leg_' + n, .1 * Math.sin(u * W * 2 - 1.3)); R('shin_' + n, .22 * Math.sin(u * W * 2 - 2 + (s > 0 ? .6 : 0))); });
    lift(.04 * Math.sin(u * W * 2 - 1.5));
  } else if (state === 'alert') {
    const dip = bump(0, .15, .3, T), h = bump(.18, .42, 1.15, T);
    squash(.14 * dip * an - .08 * h * ov); M('cloud', 0, h * .8 * bo, 0); R('head', -.14 * h * ov); R('body', .08 * h);
    R('antenna', 0, 0, .5 * Math.sin(T * 30) * Math.exp(-T * 2.5)); M('goggles', 0, .16 * h, 0); eyes(1 + .28 * h, 1 + .28 * h); both((n, s) => Sc('eye_pupil_' + n, 1 - .35 * h, 1 - .35 * h, 1));
    lift(.14 * h); both((n, s) => R('shin_' + n, .5 * h));
  } else if (state === 'attack') { // 1.0 s windup: barrel lifts, body leans back; then one lobbed shot with recoil
    const wind = sm(0, .85, T) * (1 - sm(1.0, 1.12, T)), kick = bump(1.0, 1.1, 1.75, T), shake = Math.sin(T * 50) * sm(.5, 1.0, T) * (T < 1 ? 1 : 0);
    lift(.46 * wind * an + .12 * kick * ov); R('body', .26 * wind * an - .1 * kick); R('head', -.1 * wind - .06 * kick);
    squash(.13 * wind * an - .09 * kick); M('cloud', shake * .03, .15 * wind, .7 * kick * ov);
    M('cannon_barrel', 0, 0, .5 * kick * ov); Sc('cannon_core', 1 + .45 * wind, 1 + .45 * wind, 1 + .45 * wind); Sc('cannon_barrel', 1 + .1 * wind, 1 + .1 * wind, 1 - .04 * wind);
    R('antenna', .5 * kick); eyes(1 + .06 * wind, 1 - .45 * wind + .15 * kick); both(n => R('shin_' + n, -.25 * wind + .4 * kick));
  } else if (state === 'attack2') { // cloud ram: coil back, dash forward with the cannon tucked
    const wind = sm(0, .65, T) * (1 - sm(.7, .85, T)), dash = sm(.7, .95, T) * (1 - sm(1.25, 2.0, T));
    M('cloud', 0, .2 * wind + .5 * dash, .9 * wind * an - 2.2 * dash * ov); R('cloud', .2 * wind - .28 * dash); squash(.18 * wind - .12 * dash);
    R('body', .2 * wind - .4 * dash); R('head', -.1 * wind + .35 * dash); lift(-.2 * wind + .38 * dash); R('cannon_base', 0, -.45 * wind - .45 * dash);
    R('antenna', -.3 * wind + .8 * dash); eyes(1, 1 - .4 * (wind + dash)); both(n => { R('leg_' + n, .35 * wind - .2 * dash); R('shin_' + n, -.4 * dash); });
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('cloud', j * .2, 0, k * .55); squash(.12 * j); R('body', k * .2, 0, j * .1); R('head', k * .26 * ov, 0, j * .2); Sc('body', 1 + j * .09, 1 - j * .09, 1 + j * .09);
    R('antenna', 0, 0, j * .9); lift(.18 * k); eyes(1 + .2 * k, 1 - .82 * k); M('goggles', 0, .2 * k, 0);
  } else if (state === 'stun') {
    R('head', .12 * Math.sin(u * W), 0, .24 * Math.cos(u * W)); R('body', .05 * Math.cos(u * W), 0, .08 * Math.sin(u * W)); R('cloud', 0, .12 * Math.sin(u * W), .05 * Math.sin(u * W * 2));
    both((n, s) => M('eye_pupil_' + n, .1 * Math.cos(u * W * 2 + s), .1 * Math.sin(u * W * 2 + s), 0)); eyes(1, .6); lift(-.45); R('head', .16 * Math.sin(u * W * 2), 0, .14 * Math.sin(u * W)); R('antenna', 0, 0, .35 * Math.sin(u * W * 2));
  } else if (state === 'death') { // inflate, shake, then the toy pops into its pieces and shrinks away
    const puff = sm(0, .65, T) * (1 - sm(.7, .8, T)), shake = Math.sin(T * 55) * bump(0, .6, .75, T), f = sm(.7, 1.6, T), hop = bump(.7, 1.05, 1.75, T);
    Sc(ROOT, 1 + .14 * puff, 1 + .14 * puff, 1 + .14 * puff); M(ROOT, shake * .12, 0, 0); squash(.4 * sm(.75, 1.2, T));
    M('head', 1.0 * f, hop * 1.8 - 3.0 * sm(1.1, 1.6, T), -.6 * f); R('head', 1.1 * f, .9 * f, .8 * f);
    M('cannon_base', -.9 * f, hop * .9 - 1.7 * sm(1.1, 1.6, T), -.5 * f); R('cannon_base', -.3 * f, .7 * f, .9 * f);
    M('tank_back', .5 * f, hop - 1.8 * f, 1.1 * f); R('tank_back', -1.3 * f);
    both((n, s) => { M('arm_' + n, s * 1.1 * f, hop * .7 - 1.5 * f, 0); R('arm_' + n, 0, 0, s * 1.4 * f); M('leg_' + n, s * .8 * f, hop * .4 - 1.1 * f, -.4 * f); R('leg_' + n, -.6 * f, 0, s * .8 * f); });
    M('goggles', -.7 * f, 1.2 * hop, -.4 * f); R('goggles', 0, 0, 2.2 * f); eyes(1, 1 - .85 * f);
    const gone = 1 - .985 * sm(2.0, 2.75, T); Sc(ROOT, gone, gone, gone);
  } else if (state === 'respawn') {
    const k = sm(.1, .7, T), pop = bump(.7, .9, 1.3, T) * .12 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .7, v + pop, v - pop * .7); eyes(1, 1 - .9 * (1 - sm(.8, 1.05, T))); R('antenna', 0, 0, .5 * Math.sin(T * 22) * Math.exp(-T * 2));
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.1, T)) + hop(sm(1.25, 1.95, T)), up = sm(0, .45, T) * (1 - sm(2.1, 2.6, T)), dip = bump(0, .3, .45, T) + bump(1.08, 1.2, 1.32, T) + bump(1.95, 2.1, 2.4, T);
    squash(.15 * dip * an - .07 * h); M('cloud', 0, h * 1.3 * bo, 0); R('cloud', 0, Math.sin(T * 9) * .25 * up, 0);
    lift(.8 * up); R('head', -.15 * up, 0, .2 * Math.sin(T * 9) * up); R('antenna', 0, 0, .4 * Math.sin(T * 14) * up);
    eyes(1 + .1 * up, 1 - .55 * up); both((n, s) => R('shin_' + n, (.45 + .3 * Math.sin(T * 13 + s)) * up));
  } else if (state === 'taunt') { // signature gesture: pulls the goggles down over its eyes, then a proud nod
    const down = sm(0, .5, T) * (1 - sm(1.8, 2.4, T)), nod = Math.max(0, Math.sin((T - .7) * 9)) * bump(.7, 1.1, 1.6, T);
    M('goggles', 0, -.8 * down, -.34 * down); R('goggles', -.5 * down); R('head', -.22 * nod - .05 * down, .25 * down); lift(.22 * down); R('antenna', 0, 0, .25 * nod);
    M('cloud', 0, .25 * down, 0); eyes(1, 1 - .5 * down);
  }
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
  const json = { asset: { version: '2.0', generator: 'ScrapTitan CloudSniper', extras: { glow: 'see node extras', loop: Object.keys(STATES).filter(k => STATES[k].loop) } }, scene: 0, scenes: [{ nodes: [0] }], nodes, meshes, materials, accessors: acc, bufferViews: views, buffers: [{ byteLength: size }], animations };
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
const REQUIRED = ['body', 'head', 'eye_L', 'eye_R', 'eye_pupil_L', 'eye_pupil_R', 'cannon_barrel', 'cannon_base', 'tank_back'];
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn'];
const MIRROR = ['eye_ring', 'eye', 'eye_pupil', 'arm', 'arm_joint', 'leg'];
function selfTest(model) {
  const bytes = glb(model), g = parse(bytes), J = g.json, rows = [], spec = model.spec;
  const T = (name, ok, info) => rows.push({ name, ok: !!ok, info: String(info) });
  const meshNodes = J.nodes.filter(n => n.mesh !== undefined), names = J.nodes.map(n => n.name);
  T('File length matches header', g.length === bytes.length, bytes.length + ' bytes');
  const missing = REQUIRED.filter(r => !names.includes(r));
  T('Required part names', !missing.length, missing.join(' ') || REQUIRED.length + ' of ' + REQUIRED.length + ' present');
  T('Names unique', new Set(names).size === names.length, names.length + ' nodes');
  const parentOf = {}; J.nodes.forEach((n, i) => (n.children || []).forEach(c => parentOf[c] = i));
  const badTree = model.parts.filter(p => J.nodes[parentOf[names.indexOf(p.name)]].name !== (p.parent || spec.id));
  T('Parent and child tree', !badTree.length && J.scenes[0].nodes.length === 1, 'one root, ' + meshNodes.length + ' parts');
  const clips = (J.animations || []).map(a => a.name), miss = NEEDCLIPS.filter(c => !clips.includes(c));
  T('Animation clips', !miss.length && clips.length === Object.keys(STATES).length, clips.length + ' clips: ' + clips.join(' '));
  T('Extras on every part', meshNodes.every(n => n.extras && n.extras.part && n.extras.colour && typeof n.extras.glow === 'boolean'), meshNodes.length + ' parts');
  T('Vertex colours and white base colour', J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined && m.primitives[0].indices !== undefined) && J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.every(v => v === 1)), 'indexed, COLOR_0, factor 1 1 1 1');
  const world = i => i === undefined ? [0, 0, 0] : add(J.nodes[i].translation || [0, 0, 0], world(parentOf[i]));
  const mn = [1e9, 1e9, 1e9], mx = [-1e9, -1e9, -1e9]; let tri = 0, nan = 0, oneMat = true; const thin = [], pivotBad = [];
  J.nodes.forEach((n, i) => { if (n.mesh === undefined) return; const prs = J.meshes[n.mesh].primitives; if (prs.length !== 1) oneMat = false;
    const pos = g.read(prs[0].attributes.POSITION), idx = g.read(prs[0].indices), w = world(i), a = [1e9, 1e9, 1e9], b = [-1e9, -1e9, -1e9];
    for (let v = 0; v < pos.length; v++) { const k = v % 3, x = pos[v] + w[k]; if (!isFinite(x)) nan++; a[k] = Math.min(a[k], x); b[k] = Math.max(b[k], x); }
    for (let k = 0; k < 3; k++) { mn[k] = Math.min(mn[k], a[k]); mx[k] = Math.max(mx[k], b[k]); }
    if (Math.min(b[0] - a[0], b[1] - a[1], b[2] - a[2]) < .15) thin.push(n.name + ' ' + Math.min(b[0] - a[0], b[1] - a[1], b[2] - a[2]).toFixed(2));
    const out = len([0, 1, 2].map(k => Math.max(a[k] - w[k], 0, w[k] - b[k]))); if (out > .6) pivotBad.push(n.name + ' ' + out.toFixed(2));
    tri += idx.length / 3; });
  const box = [0, 1, 2].map(k => mx[k] - mn[k]), dev = box.map((v, k) => 100 * (v - spec.size[k]) / spec.size[k]);
  T('Bounding box within 2 percent', dev.every(d => Math.abs(d) <= 2), box.map(v => v.toFixed(2)).join(' x ') + ' studs');
  T('Per axis fit factor within 12 percent', model.fitScale.every(k => Math.abs(k - 1) <= .12), model.fitScale.map(v => v.toFixed(3)).join(' '));
  T('Lowest point at Y 0', Math.abs(mn[1]) < .01, mn[1].toFixed(4));
  T('Origin at footprint centre', Math.abs(mn[0] + mx[0]) < .05 && Math.abs(mn[2] + mx[2]) < .05, ((mn[0] + mx[0]) / 2).toFixed(3) + ' / ' + ((mn[2] + mx[2]) / 2).toFixed(3));
  const head = world(names.indexOf('head')), eye = world(names.indexOf('eye_L')), muz = world(names.indexOf('cannon_core'));
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < head[2] - .5 && muz[2] < eye[2], 'head at z ' + head[2].toFixed(2) + ', eye at z ' + eye[2].toFixed(2) + ', muzzle at z ' + muz[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(', ') || 'every pivot within 0.6 studs of its part');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  const big = model.parts.filter(p => /trim|panel|stripe|pipe|lamp|mouth|antenna|nozzle|vent/.test(p.name) && p.triCount >= model.map.cloud.triCount / 2);
  T('Decor cheaper than silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'every decor part under half of the cloud (' + model.map.cloud.triCount + ')');
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(', ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part + ' ' + n.extras.colour).join(', '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; const cx = model.map.body.pivot[0]; /* mirror plane is the body, not the box centre: the cannon sticks out to one side */ for (const base of MIRROR) { const p = model.map[base + '_L'], q = model.map[base + '_R']; if (!p || !q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0] - 2 * cx), Math.abs(p.bounds.max[0] + q.bounds.min[0] - 2 * cx), Math.abs(p.bounds.min[1] - q.bounds.min[1]), Math.abs(p.bounds.min[2] - q.bounds.min[2])); }
  T('Mirror symmetry L and R', sym < .12, 'worst ' + sym.toFixed(3) + ' studs over ' + pairs + ' pairs (forearms, hands, shins hold the cannon or carry seeded jitter)');
  return { rows, ok: rows.every(r => r.ok), tri, box, bytes, symmetry: sym };
}

/* ---------- manifest ---------- */
function manifest(model, test) {
  const S = model.spec, r3 = a => a.map(v => +v.toFixed(3));
  return { id: S.id, type: S.type, unit: '1 = 1 stud', front: '-Z', total_triangles: test.tri, budget: S.budget, bbox: r3(test.box), ground_offset: 0, symmetry_error: +test.symmetry.toFixed(3), fit_scale_per_axis: r3(model.fitScale),
    parts: model.parts.map(p => ({ name: p.name, game_name: gameName(model, p), triangles: p.triCount, vertices: p.geo.pos.length / 3, size: r3(p.size), pivot: r3(p.pivot), parent: p.parent || S.id, colour: '#' + p.hex, glow: p.glow, roblox_material: p.glow ? 'Neon' : 'SmoothPlastic' })),
    roblox_joints: model.parts.map(p => ({ name: 'j_' + p.name, part0: p.parent || S.id, part1: p.name, c0_offset: r3(restT(model, p)), c1_offset: [0, 0, 0] })),
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 24; f++) { const ps = pose(state, s.d * f / 24.5, S.personality); for (const [n, v] of Object.entries(ps)) if (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005)) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, ROOT, build, pose, glb, parse, selfTest, manifest, gameName, restT, rng, hex2 };
})(typeof window !== 'undefined' ? window : globalThis);

/* CloudSniper engine, part 2: renderer, state machine, VFX, audio, camera, app API. */
(function (G) {
'use strict';
const M = G.MKModel, STATES = M.STATES, ROOT = M.ROOT;
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const srgb = h => M.hex2(h);
const PALETTES = { Original: {}, Sunset: { blue: 'D9776A', deepblue: 'A8506A', brass: 'E3B23C', tan: 'B8782E', cloud: 'F6E3D6' },
  Storm: { blue: '6C6FB0', deepblue: '474A86', brass: 'B9C2CC', tan: '8C97A6', cloud: 'AEB7C6' }, Mint: { blue: '4FA58A', deepblue: '2F7A66', brass: 'D9A24A', tan: 'A8742F', cloud: 'E4F4EC' } };

/* ---------- matrices (column major) ---------- */
function mMul(o, a, b) { for (let c = 0; c < 4; c++) for (let r = 0; r < 4; r++) o[c * 4 + r] = a[r] * b[c * 4] + a[4 + r] * b[c * 4 + 1] + a[8 + r] * b[c * 4 + 2] + a[12 + r] * b[c * 4 + 3]; return o; }
function mTRS(o, t, r, s) { const cx = Math.cos(r[0]), sx = Math.sin(r[0]), cy = Math.cos(r[1]), sy = Math.sin(r[1]), cz = Math.cos(r[2]), sz = Math.sin(r[2]);
  // Ry * Rx * Rz, then scale
  o[0] = (cy * cz + sy * sx * sz) * s[0]; o[1] = (cx * sz) * s[0]; o[2] = (-sy * cz + cy * sx * sz) * s[0]; o[3] = 0;
  o[4] = (-cy * sz + sy * sx * cz) * s[1]; o[5] = (cx * cz) * s[1]; o[6] = (sy * sz + cy * sx * cz) * s[1]; o[7] = 0;
  o[8] = (sy * cx) * s[2]; o[9] = (-sx) * s[2]; o[10] = (cy * cx) * s[2]; o[11] = 0;
  o[12] = t[0]; o[13] = t[1]; o[14] = t[2]; o[15] = 1; return o; }
function mPersp(o, fov, asp, n, f) { const k = 1 / Math.tan(fov / 2); o.fill(0); o[0] = k / asp; o[5] = k; o[10] = (f + n) / (n - f); o[11] = -1; o[14] = 2 * f * n / (n - f); return o; }
function mLook(o, e, c) { let z = [e[0] - c[0], e[1] - c[1], e[2] - c[2]]; const l = Math.hypot(...z); z = z.map(v => v / l);
  let x = [z[2], 0, -z[0]]; const lx = Math.hypot(...x) || 1; x = x.map(v => v / lx); const y = [z[1] * x[2] - z[2] * x[1], z[2] * x[0] - z[0] * x[2], z[0] * x[1] - z[1] * x[0]];
  o.set([x[0], y[0], z[0], 0, x[1], y[1], z[1], 0, x[2], y[2], z[2], 0, -(x[0] * e[0] + x[1] * e[1] + x[2] * e[2]), -(y[0] * e[0] + y[1] * e[1] + y[2] * e[2]), -(z[0] * e[0] + z[1] * e[1] + z[2] * e[2]), 1]); return o; }

/* ---------- animation controller: cross fade from a snapshot, so no transition can snap ---------- */
function Controller(model, per) {
  const names = model.parts.map(p => p.name).concat(ROOT), n = names.length;
  const cur = new Float32Array(n * 9), from = new Float32Array(n * 9), target = new Float32Array(n * 9);
  const c = { state: 'idle', t: 0, fade: 1, fadeLen: .25, per, cur, names, cond: null, level: 0, phase: 1 };
  const reset = a => { for (let i = 0; i < n; i++) { a.fill(0, i * 9, i * 9 + 6); a.fill(1, i * 9 + 6, i * 9 + 9); } };
  reset(cur); reset(from);
  c.play = s => { if (!STATES[s]) return; from.set(cur); c.state = s; c.t = 0; c.fade = 0; c.fadeLen = s === 'hit' ? .12 : .3; };
  c.step = dt => {
    const S = STATES[c.state]; c.t += dt;
    if (!S.loop && !S.hold && c.t >= S.d) c.play(c.state === 'death' ? 'respawn' : 'idle');
    const p = M.pose(c.state, c.t, c.per);
    reset(target);
    for (let i = 0; i < n; i++) { const q = p[names[i]]; if (q) { target.set(q.t, i * 9); target.set(q.r, i * 9 + 3); target.set(q.s, i * 9 + 6); } }
    c.fade = Math.min(1, c.fade + dt / c.fadeLen); const k = c.fade * c.fade * (3 - 2 * c.fade);
    for (let i = 0; i < n * 9; i++) { let a = from[i]; const ch = i % 9; const b = target[i];
      if (ch >= 3 && ch < 6) a = b - Math.atan2(Math.sin(b - a), Math.cos(b - a)); // shortest way round for spinning parts
      cur[i] = a + (b - a) * k; }
  };
  return c;
}
/* state machine fuzz: random states and interrupts, measures the largest per frame jump */
function fuzz(model, per, count) {
  const c = Controller(model, per), rand = M.rng(7), keys = Object.keys(STATES), prev = new Float32Array(c.cur.length);
  let maxR = 0, maxT = 0, bad = 0, worst = '', frames = 0;
  c.step(1 / 60); prev.set(c.cur);
  for (let i = 0; i < count; i++) {
    const s = keys[Math.floor(rand() * keys.length)]; c.play(s);
    const k = 1 + Math.floor(rand() * 40);
    for (let f = 0; f < k; f++) { c.step(1 / 60); frames++;
      for (let j = 0; j < c.cur.length; j++) { const ch = j % 9, v = c.cur[j]; if (!isFinite(v)) bad++; let d = Math.abs(v - prev[j]);
        if (ch >= 3 && ch < 6) { d = Math.abs(Math.atan2(Math.sin(d), Math.cos(d))); if (d > maxR) { maxR = d; worst = c.names[(j / 9) | 0] + ' in ' + s; } }
        else if (ch < 3 && d > maxT) maxT = d; }
      prev.set(c.cur); }
  }
  c.play('idle'); for (let f = 0; f < 400; f++) c.step(1 / 60);
  return { count, frames, maxR, maxT, bad, worst, end: c.state };
}

/* ---------- audio ---------- */
const GAIN = 2.4;
function Audio(spec) {
  let ac, master, comp, hum, humGain, timer, muted = false, beat = 0; const last = {}, log = [];
  const api = { vol: 1, pan: 0, get muted() { return muted; }, played: 0, blocked: 0, peak: -6 };
  function start() { if (ac || muted) return; const C = G.AudioContext || G.webkitAudioContext; if (!C) return;
    ac = new C(); comp = ac.createDynamicsCompressor(); comp.threshold.value = -12; comp.ratio.value = 12; comp.attack.value = .003;
    master = ac.createGain(); master.gain.value = GAIN; master.connect(comp); comp.connect(ac.destination);
    hum = ac.createOscillator(); hum.type = 'sine'; hum.frequency.value = spec.sound.hum; humGain = ac.createGain(); humGain.gain.value = .05; hum.connect(humGain); humGain.connect(master); hum.start();
    const tune = [220, 261.6, 329.6, 261.6, 220, 277.2, 329.6, 440]; // quiet bed under everything // minor turns major at the end of the phrase
    timer = setInterval(() => { if (ac && ac.state === 'running') tone(tune[beat++ % tune.length], 'sine', .7, .045); }, 900); }
  function out() { const g = ac.createGain(), p = ac.createStereoPanner ? ac.createStereoPanner() : null; g.gain.value = api.vol; if (p) { p.pan.value = api.pan; g.connect(p); p.connect(master); } else g.connect(master); return g; }
  function tone(f, type, dur, vol, to, when) { const t = ac.currentTime + (when || 0), o = ac.createOscillator(), g = ac.createGain(); o.type = type; o.frequency.setValueAtTime(f, t); if (to) o.frequency.exponentialRampToValueAtTime(to, t + dur);
    g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(vol, t + .012); g.gain.exponentialRampToValueAtTime(.001, t + dur); o.connect(g); g.connect(out()); o.start(t); o.stop(t + dur + .05); }
  let noiseBuf;
  function noise(dur, vol, freq, when) { if (!noiseBuf) { noiseBuf = ac.createBuffer(1, ac.sampleRate, ac.sampleRate); const d = noiseBuf.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; }
    const t = ac.currentTime + (when || 0), s = ac.createBufferSource(), f = ac.createBiquadFilter(), g = ac.createGain(); s.buffer = noiseBuf; f.type = 'lowpass'; f.frequency.value = freq; g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(.001, t + dur); s.connect(f); f.connect(g); g.connect(out()); s.start(t); s.stop(t + dur); }
  const c = spec.sound.clonk, w = spec.sound.whine;
  const SOUNDS = {
    step: p => noise(.26, .22, 900 * p), psst: () => noise(.24, .1, 4200),
    whine: p => tone(w * p, 'triangle', 1.0, .22, w * 3), fire: p => { tone(170 * p, 'sine', .3, .6, 55); noise(.22, .35, 1500); },
    splash: p => { noise(.4, .35, 2600); tone(520 * p, 'sine', .25, .2, 180); }, swoosh: () => noise(.45, .26, 1700),
    clonk: p => { tone(c * p, 'square', .14, .2, c * .5); tone(900 * p, 'sine', .14, .14, 1600, .07); },
    pop: p => { tone(320 * p, 'square', .18, .26, 60); noise(.3, .35, 2500); }, coins: p => { for (let i = 0; i < 6; i++) tone((1400 + i * 190) * p, 'sine', .18, .09, null, .1 + i * .07); },
    jingle: p => [523, 659, 784, 1047].forEach((f, i) => tone(f * p, 'triangle', .24, .2, null, i * .12)),
    alert: p => { tone(440 * p, 'square', .09, .15); tone(760 * p, 'square', .14, .15, null, .1); },
    stun: p => [600, 500, 600, 500].forEach((f, i) => tone(f * p, 'sine', .16, .16, f * .8, i * .16)), click: p => tone(1000 * p, 'sine', .05, .15)
  };
  /* renders every sound through the same gain and compressor offline and reports the loudest peak */
  api.measure = async () => { const O = G.OfflineAudioContext || G.webkitOfflineAudioContext; if (!O) return null; let worst = { name: '', peak: -99 };
    for (const name of Object.keys(SOUNDS)) { const off = new O(1, 44100 * 1.4, 44100), k = off.createDynamicsCompressor(); k.threshold.value = -12; k.ratio.value = 12; k.attack.value = .003;
      const m = off.createGain(); m.gain.value = GAIN; m.connect(k); k.connect(off.destination);
      const keep = [ac, master, noiseBuf, api.vol, api.pan]; ac = off; master = m; noiseBuf = null; api.vol = 1.2; api.pan = 0; SOUNDS[name](1.05); [ac, master, noiseBuf, api.vol, api.pan] = keep;
      const data = (await off.startRendering()).getChannelData(0); let pk = 0; for (let i = 0; i < data.length; i++) pk = Math.max(pk, Math.abs(data[i]));
      const db = 20 * Math.log10(pk || 1e-5); if (db > worst.peak) worst = { name, peak: db }; }
    return worst; };
  api.names = Object.keys(SOUNDS);
  api.unlock = () => { start(); if (ac && ac.state === 'suspended' && !muted) ac.resume(); };
  api.play = name => { if (!ac || muted || !SOUNDS[name]) return false; const now = ac.currentTime, h = (last[name] || []).filter(t => now - t < 1);
    if (h.length >= 2 || (h.length && now - h[h.length - 1] < .05)) { api.blocked++; return false; }
    h.push(now); last[name] = h; api.played++; SOUNDS[name](1 + (Math.random() - .5) * .1); return true; };
  api.mute = m => { muted = m; if (!ac) return; master.gain.value = m ? 0 : GAIN; m ? ac.suspend() : ac.resume(); };
  api.dispose = () => { clearInterval(timer); if (ac) ac.close(); ac = null; };
  return api;
}

/* ---------- particles: fixed pools of at most 24, no allocation after start ---------- */
const KINDS = { smoke: { c: [.96, .97, 1], sh: 0, g: -.5, life: 1.4, size: .5 }, spark: { c: [1, .9, .35], sh: 1, g: 7, life: .5, size: .3 },
  star: { c: [1, 1, .8], sh: 1, g: 0, life: .5, size: .7 }, shard: { c: [.4, .65, .82], sh: 2, g: 14, life: 1.5, size: .36, bounce: .45 },
  coin: { c: [1, .8, .15], sh: 0, g: 14, life: 1.9, size: .34, bounce: .6 }, confetti: { c: null, sh: 2, g: 3, life: 2.4, size: .24 },
  charge: { c: [.5, .92, 1], sh: 0, g: 0, life: .4, size: .24 }, trail: { c: [.6, .95, 1], sh: 0, g: 0, life: .35, size: .42 }, dust: { c: [.9, .93, .97], sh: 0, g: -.2, life: .6, size: .55 } };
const CONF = [[1, .35, .4], [.3, .8, 1], [1, .85, .2], [.5, .9, .4], [.8, .5, 1]];
function Particles() {
  const names = Object.keys(KINDS), N = names.length * 24, d = new Float32Array(N * 8), vel = new Float32Array(N * 3), life = new Float32Array(N), head = {};
  names.forEach(k => head[k] = 0);
  return { data: d, N, max: 24, count: 0, reduce: false,
    emit(kind, x, y, z, spread, n) { const K = KINDS[kind], b = names.indexOf(kind) * 24; if (this.reduce) n = Math.ceil(n / 2);
      for (let j = 0; j < Math.min(n, 24); j++) { const i = b + (head[kind]++ % 24), c = K.c || CONF[i % 5];
        d[i * 8] = x + (Math.random() - .5) * .3; d[i * 8 + 1] = y + (Math.random() - .5) * .3; d[i * 8 + 2] = z + (Math.random() - .5) * .3;
        vel[i * 3] = (Math.random() - .5) * spread; vel[i * 3 + 1] = kind === 'smoke' || kind === 'dust' ? Math.random() * .4 : Math.random() * spread * .9; vel[i * 3 + 2] = (Math.random() - .5) * spread;
        d[i * 8 + 3] = c[0]; d[i * 8 + 4] = c[1]; d[i * 8 + 5] = c[2]; d[i * 8 + 7] = K.sh; life[i] = K.life * (.7 + Math.random() * .3); } },
    step(dt) { let live = 0; for (let i = 0; i < N; i++) { const K = KINDS[names[(i / 24) | 0]];
        if (life[i] <= 0) { d[i * 8 + 6] = 0; continue; } life[i] -= dt; live++;
        vel[i * 3 + 1] -= K.g * dt; for (let a = 0; a < 3; a++) d[i * 8 + a] += vel[i * 3 + a] * dt;
        if (K.bounce && d[i * 8 + 1] < .12) { d[i * 8 + 1] = .12; vel[i * 3 + 1] = Math.abs(vel[i * 3 + 1]) * K.bounce; vel[i * 3] *= .8; vel[i * 3 + 2] *= .8; }
        d[i * 8 + 6] = life[i] <= 0 ? 0 : K.size * Math.min(1, life[i] * 3) * (K.g < 0 ? 1 + (K.life - life[i]) * .5 : 1); }
      this.count = live; },
    clear() { life.fill(0); d.fill(0); this.count = 0; } };
}

/* ---------- renderer ---------- */
const VS = `attribute vec3 p,n,c;uniform mat4 vp,m;uniform float outline;varying vec3 vn,vc,vw;
void main(){vec3 q=p+n*outline;vec4 w=m*vec4(q,1.);vw=w.xyz;vn=mat3(m)*n;vc=c;gl_Position=vp*w;}`;
const FS = `precision mediump float;varying vec3 vn,vc,vw;uniform vec3 eye,tint,light;uniform float mode,glow,flash,pulse,alpha;uniform mat3 cb;
void main(){vec3 n=normalize(vn),v=normalize(eye-vw),col;
if(mode==1.){col=vec3(0.);}else if(mode==2.){col=n*.5+.5;}else if(mode==3.){col=vc;}else if(mode==4.){col=tint;}
else if(mode==5.){float g=mod(floor(vw.x/1.6)+floor(vw.z/1.6),2.);col=mix(vec3(.74,.86,.95),vec3(.83,.92,.98),g);
 float r=length(vw.xz);col*=1.-.3*smoothstep(3.6,.8,r);col=mix(col,vec3(.82,.93,1.),smoothstep(18.,34.,r));}
else{if(glow>.5){col=vc*(1.05+.18*pulse)+vec3(.18)*pow(max(dot(n,v),0.),3.);}
else{float d=dot(n,light);float s=d>.65?1.12:d>.25?.94:d>-.2?.74:.58;col=vc*s;
 col+=vec3(.55,.75,1.)*pow(1.-max(dot(n,v),0.),3.)*.35;col+=vec3(1.,.95,.8)*pow(max(dot(n,normalize(light+v)),0.),24.)*.3;}}
col=mix(col,vec3(1.),flash);if(mode!=1.)col=clamp(cb*col,0.,1.);gl_FragColor=vec4(col*alpha,alpha);}`;
const PVS = `attribute vec3 p,c;attribute float s,h;uniform mat4 vp;uniform float px;varying vec3 vc;varying float vh;
void main(){gl_Position=vp*vec4(p,1.);gl_PointSize=s*px/max(gl_Position.w,1.);vc=c;vh=h;if(s<=0.)gl_Position=vec4(2.,2.,2.,1.);}`;
const PFS = `precision mediump float;varying vec3 vc;varying float vh;void main(){vec2 q=gl_PointCoord*2.-1.;float a=1.;
if(vh<.5){a=1.-smoothstep(.75,1.,length(q));}else if(vh<1.5){a=step(abs(q.x*q.y),.08)*(1.-step(1.,length(q)));}else if(vh<2.5){a=step(abs(q.x),.7)*step(abs(q.y),.5);}
else{a=max(0.,1.-length(q));a*=a*.55;}if(a<.02)discard;gl_FragColor=vec4(vc*a,a);}`;
const CB = { none: [1,0,0, 0,1,0, 0,0,1], grey: [.2126,.2126,.2126, .7152,.7152,.7152, .0722,.0722,.0722], protan: [.567,.558,0, .433,.442,.242, 0,0,.758], deutan: [.625,.7,0, .375,.3,.3, 0,0,.7], tritan: [.95,0,0, .05,.433,.475, 0,.567,.525] };

function createApp(canvas, overlay, opts) {
  const gl = canvas.getContext('webgl', { alpha: true, antialias: true, preserveDrawingBuffer: true, premultipliedAlpha: true });
  if (!gl) return { error: 'WebGL is not available on this device. The model cannot be drawn here; the GLB export still works.' };
  const prog = (v, f, attrs) => { const p = gl.createProgram(); for (const [t, s] of [[gl.VERTEX_SHADER, v], [gl.FRAGMENT_SHADER, f]]) { const sh = gl.createShader(t); gl.shaderSource(sh, s); gl.compileShader(sh); if (!gl.getShaderParameter(sh, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(sh)); gl.attachShader(p, sh); } attrs.forEach((a, i) => gl.bindAttribLocation(p, i, a)); gl.linkProgram(p); const u = {}; const n = gl.getProgramParameter(p, gl.ACTIVE_UNIFORMS); for (let i = 0; i < n; i++) { const nm = gl.getActiveUniform(p, i).name; u[nm] = gl.getUniformLocation(p, nm); } return { p, u }; };
  const main = prog(VS, FS, ['p', 'n', 'c']), pts = prog(PVS, PFS, ['p', 'c', 's', 'h']);
  const buf = (data, target) => { const b = gl.createBuffer(); gl.bindBuffer(target || gl.ARRAY_BUFFER, b); gl.bufferData(target || gl.ARRAY_BUFFER, data, gl.STATIC_DRAW); return b; };
  const mesh = (pos, nrm, col, idx) => ({ p: buf(pos), n: buf(nrm), c: buf(col), i: buf(idx, gl.ELEMENT_ARRAY_BUFFER), count: idx.length });
  const flat = (verts, idx, color) => mesh(new Float32Array(verts), new Float32Array(verts.map((v, i) => i % 3 === 1 ? 1 : 0)), new Float32Array(verts.map((v, i) => color[i % 3])), new Uint16Array(idx));
  const floor = flat([-40, -.03, -40, 40, -.03, -40, 40, -.03, 40, -40, -.03, 40], [0, 2, 1, 0, 3, 2], [1, 1, 1]);
  const ball = (() => { const v = [], c = [], ix = []; for (let j = 0; j <= 6; j++) for (let i = 0; i <= 8; i++) { const a = i / 8 * Math.PI * 2, b = j / 6 * Math.PI - Math.PI / 2; v.push(Math.cos(a) * Math.cos(b) * .34, Math.sin(b) * .34, Math.sin(a) * Math.cos(b) * .34); c.push(.5, .91, 1); }
    for (let j = 0; j < 6; j++) for (let i = 0; i < 8; i++) { const k = j * 9 + i; ix.push(k, k + 9, k + 1, k + 1, k + 9, k + 10); } return mesh(new Float32Array(v), new Float32Array(v), new Float32Array(c), new Uint16Array(ix)); })();
  const ringMesh = (() => { const v = [], ix = []; for (let i = 0; i <= 40; i++) { const a = i / 40 * Math.PI * 2; v.push(Math.cos(a), 0, Math.sin(a), Math.cos(a) * .86, 0, Math.sin(a) * .86); if (i < 40) { const k = i * 2; ix.push(k, k + 1, k + 2, k + 1, k + 3, k + 2); } } return flat(v, ix, [1, .45, .15]); })();

  const spec = JSON.parse(JSON.stringify(opts.spec || M.SPEC));
  let model, meshes = [], ctrl, mats = [], world = [], parts = Particles(), audio = Audio(spec), test, fz;
  const ui = { wire: false, mode: 'toon', outline: true, explode: 0, size: 1, speed: 1, paused: false, reduce: false, noNumbers: false, hidden: {}, cb: 'none', palette: 'Original', turntable: true, floor: true };
  const cam = { yaw: .5, pitch: .14, dist: 21, target: [0, 3.5, 0], shake: 0, punch: 0 };
  const PRESETS = { Front: [0, .06, 19], Side: [Math.PI / 2, .06, 21], Back: [Math.PI, .06, 19], 'Three quarter': [.62, .2, 21], Top: [0, 1.45, 23], 'Game camera': [Math.PI - .4, .5, 30] };
  const proj = { on: false }, nums = [], ring = { t: 0, on: 0, x: 0, z: 0 }, fps = { frames: new Float32Array(120), i: 0, avg: 60, worst: 0, low: 0, quality: 1 };
  let flash = 0, hitCount = 0, lastT = 0, raf = 0, dead = false, demo = null, clock = 0, emitT = 0, prevU = 0, lastState = '';

  function rebuild() {
    for (const m of meshes) for (const k of ['p', 'n', 'c', 'i']) gl.deleteBuffer(m[k]); // dispose: no leaks on rebuild
    const pal = Object.assign({}, spec.palette, PALETTES[ui.palette]); const s2 = Object.assign({}, spec, { palette: pal });
    model = M.build(s2); meshes = model.parts.map(p => mesh(p.geo.pos, p.geo.nrm, p.geo.col, p.geo.idx));
    ctrl = Controller(model, spec.personality);
    mats = model.parts.map(() => new Float32Array(16)); world = model.parts.map(() => new Float32Array(16));
    model.idx = {}; model.parts.forEach((p, i) => model.idx[p.name] = i);
    // export and tests always use the original palette
    const base = ui.palette === 'Original' ? model : M.build(spec);
    test = M.selfTest(base); test.model = base; fz = fuzz(base, spec.personality, 1000);
    test.rows.push({ name: 'State fuzz, 1000 random switches', ok: !fz.bad && fz.maxR < .6 && fz.maxT < 1.2 && fz.end === 'idle', info: fz.frames + ' frames, largest step ' + fz.maxR.toFixed(2) + ' rad / ' + fz.maxT.toFixed(2) + ' studs, ends ' + fz.end });
    test.rows.push({ name: 'Particle caps', ok: parts.N <= 400 && parts.max <= 24, info: 'pools of ' + parts.max + ', ' + parts.N + ' max of 400' });
    test.ok = test.rows.every(r => r.ok);
    audio.measure().then(r => { if (!r || dead) return; test.rows.push({ name: 'Sound peak below -3 dB (rendered offline)', ok: r.peak < -3, info: 'loudest: ' + r.name + ' at ' + r.peak.toFixed(1) + ' dB' }); test.ok = test.rows.every(x => x.ok); });
  }
  const posOf = name => { const i = model.idx[name]; return i === undefined ? [0, 3, 0] : [world[i][12], world[i][13], world[i][14]]; };
  const mid = name => { const i = model.idx[name], p = model.parts[i], w = world[i]; const x = (p.bounds.min[0] + p.bounds.max[0]) / 2 - p.pivot[0], y = (p.bounds.min[1] + p.bounds.max[1]) / 2 - p.pivot[1], z = (p.bounds.min[2] + p.bounds.max[2]) / 2 - p.pivot[2];
    return [w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13], w[2] * x + w[6] * y + w[10] * z + w[14]]; };
  const landing = () => [model.muzzle[0] - 2.6, .15, model.muzzle[2] - 5.0];

  function setState(s, fromDemo) {
    if (!fromDemo) demo = null;
    audio.unlock(); ctrl.play(s); prevU = 0; proj.on = false;
    ring.on = 0;
    if (s === 'alert') { audio.play('alert'); nums.push({ x: 0, y: 7.6, z: 0, t: 1.1, text: '!', c: '#ff7a1a', big: 1 }); }
    if (s === 'victory') { audio.play('jingle'); parts.emit('confetti', 0, 7, 0, 7, 24); }
    if (s === 'attack') { audio.play('whine'); ring.on = 1; ring.t = 0; const t = landing(); ring.x = t[0]; ring.z = t[2]; }
    if (s === 'attack2') audio.play('swoosh');
    if (s === 'stun') audio.play('stun');
    if (s === 'hit') doHit(); if (s === 'respawn') parts.clear();
    if (s === 'taunt') audio.play('click');
  }
  function doHit() { flash = ui.reduce ? 0 : .08; cam.punch = ui.reduce ? 0 : 1; audio.play('clonk');
    const p = mid('body'); parts.emit('spark', p[0], p[1], p[2] - 1.2, 5, 14); parts.emit('star', p[0], p[1] + .6, p[2] - 1.4, 2, 3); parts.emit('shard', p[0], p[1], p[2] - 1, 4, 8);
    nums.push({ x: p[0] + (hitCount % 3 - 1) * .9, y: p[1] + 2.2, z: p[2] - 1, t: 1, text: String(12 + (hitCount * 7) % 9), c: '#fff' }); hitCount++; if (nums.length > 8) nums.shift(); }

  /* events that depend on animation time: shots, impacts, bursts */
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.4) || at(1.2))) { audio.play('step'); parts.emit('smoke', (Math.random() - .5) * 2, .5, 2.2, 1, 3); }
    if (s === 'attack' && at(1.0)) { audio.play('fire'); ring.on = 1; const m = mid('cannon_core'), t = landing(); Object.assign(proj, { on: true, t: 0, fx: m[0], fy: m[1], fz: m[2] - .4, tx: t[0], tz: t[2] }); cam.shake = .5; parts.emit('smoke', m[0], m[1], m[2] - .4, 2, 8); parts.emit('star', m[0], m[1], m[2] - .8, 2, 4); }
    if (s === 'attack2' && at(.75)) { audio.play('swoosh'); cam.shake = .5; parts.emit('smoke', 0, 1, 2.4, 3, 14); }
    if (s === 'attack2' && at(.98)) { audio.play('splash'); parts.emit('star', 0, 1.6, -4.6, 5, 8); parts.emit('dust', 0, .3, -4, 6, 12); cam.shake = .8; }
    if (s === 'death' && at(.7)) { audio.play('pop'); cam.shake = 1; const c = mid('body'); parts.emit('shard', c[0], c[1], c[2], 9, 24); parts.emit('smoke', c[0], c[1] - 1, c[2], 4, 20); parts.emit('star', c[0], c[1] + 1, c[2] - 1, 5, 8); parts.emit('coin', c[0], c[1] + .5, c[2], 7, 24); audio.play('coins'); }
    if (s === 'respawn' && at(.7)) { audio.play('jingle'); parts.emit('star', 0, 4, -1.5, 5, 12); }
    if (s === 'victory' && (at(1.1) || at(1.95))) { audio.play('step'); parts.emit('dust', 0, .3, 0, 7, 12); }
    prevU = T;
  }
  function stepShot(dt) {
    if (!proj.on) return; proj.t += dt; const u = Math.min(1, proj.t / .85);
    proj.x = proj.fx + (proj.tx - proj.fx) * u; proj.z = proj.fz + (proj.tz - proj.fz) * u; proj.y = proj.fy * (1 - u) + .35 * u + 3.6 * u * (1 - u);
    parts.emit('trail', proj.x, proj.y, proj.z, .3, 1);
    if (u >= 1) { proj.on = false; ring.on = 2; ring.t = 0; ring.x = proj.tx; ring.z = proj.tz; audio.play('splash'); cam.shake = .6;
      parts.emit('charge', proj.tx, .6, proj.tz, 7, 20); parts.emit('star', proj.tx, 1, proj.tz, 3, 6); parts.emit('dust', proj.tx, .3, proj.tz, 6, 14); parts.emit('shard', proj.tx, .5, proj.tz, 5, 10); }
  }
  function ambient(dt) {
    emitT -= dt; if (emitT > 0) return;
    emitT = .42;
    const i = model.idx.cloud_vent, w = world[i];
    parts.emit('smoke', w[12] + .1, w[13] - .1, w[14] - .35, .5, 1);
    if (ctrl.state === 'idle' && Math.random() < .2) audio.play('psst');
    if (ctrl.state === 'walk') parts.emit('smoke', (Math.random() - .5) * 2.5, .5, 2.4, .6, 1);
    if (ctrl.state === 'stun') { const h = mid('head'); parts.emit('star', h[0] + Math.sin(clock * 5), h[1] + 1.3, h[2] + Math.cos(clock * 5), .2, 1); }
    if (ctrl.state === 'attack' && ctrl.t < 1) { const c = mid('cannon_core'); parts.emit('charge', c[0], c[1], c[2] - .5, 1.6, 6); emitT = .09; }
  }

  const VP = new Float32Array(16), V = new Float32Array(16), PR = new Float32Array(16), eye = [0, 0, 0], tmp = new Float32Array(16), rootM = new Float32Array(16), I = new Float32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  const t3 = [0, 0, 0], r3 = [0, 0, 0], s3 = [1, 1, 1];
  function pose() {
    const a = ctrl.cur, ri = (ctrl.names.length - 1) * 9;
    t3[0] = a[ri]; t3[1] = a[ri + 1]; t3[2] = a[ri + 2]; r3[0] = a[ri + 3]; r3[1] = a[ri + 4]; r3[2] = a[ri + 5]; for (let k = 0; k < 3; k++) s3[k] = a[ri + 6 + k] * ui.size;
    mTRS(rootM, t3, r3, s3);
    model.parts.forEach((p, i) => { const o = i * 9, par = p.parent ? model.idx[p.parent] : -1, base = p.parent ? model.parts[par].pivot : [0, 0, 0];
      for (let k = 0; k < 3; k++) { t3[k] = p.pivot[k] - base[k] + a[o + k]; r3[k] = a[o + 3 + k]; s3[k] = a[o + 6 + k]; }
      if (ui.explode) { const c = [0, 1, 2].map(k => (p.bounds.min[k] + p.bounds.max[k]) / 2); t3[0] += c[0] * ui.explode * .35; t3[1] += (c[1] - 3) * ui.explode * .35; t3[2] += c[2] * ui.explode * .4; }
      mTRS(mats[i], t3, r3, s3); mMul(world[i], par < 0 ? rootM : world[par], mats[i]); });
  }
  function drawMesh(m, matrix) {
    gl.uniformMatrix4fv(main.u.m, false, matrix);
    [m.p, m.n, m.c].forEach((b, i) => { gl.bindBuffer(gl.ARRAY_BUFFER, b); gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, 3, gl.FLOAT, false, 0, 0); });
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, m.i);
    gl.drawElements(ui.wire && !m.solid ? gl.LINES : gl.TRIANGLES, m.count, gl.UNSIGNED_SHORT, 0);
  }
  const MODES = { toon: 0, silhouette: 1, normals: 2, flat: 3 };
  function render(view, noFloor, mode) {
    const w = gl.drawingBufferWidth, h = gl.drawingBufferHeight;
    gl.viewport(0, 0, w, h); gl.clearColor(0, 0, 0, 0); if (mode === 'silhouette') gl.clearColor(1, 1, 1, 1); gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    const c = view || cam, asp = w / h, dist = c.dist * ui.size * (asp < 1 ? 1 / Math.max(asp, .55) : 1) * (1 - cam.punch * .035), sh = view || ui.reduce ? 0 : cam.shake * .5;
    const tg = [c.target[0] + (Math.random() - .5) * sh * .3, c.target[1] * ui.size + (Math.random() - .5) * sh * .3, c.target[2]];
    // yaw 0 looks at the front, so the camera sits on the -Z side
    eye[0] = tg[0] + Math.sin(c.yaw) * Math.cos(c.pitch) * dist; eye[1] = tg[1] + Math.sin(c.pitch) * dist; eye[2] = tg[2] - Math.cos(c.yaw) * Math.cos(c.pitch) * dist;
    mPersp(PR, .5, asp, .5, 200); mLook(V, eye, tg); mMul(VP, PR, V);
    gl.enable(gl.DEPTH_TEST); gl.disable(gl.BLEND); gl.useProgram(main.p); gl.disableVertexAttribArray(3);
    gl.uniformMatrix4fv(main.u.vp, false, VP); gl.uniform3fv(main.u.eye, eye);
    // light follows the camera a little so the silhouette stays readable from every side
    const ly = c.yaw - .6; gl.uniform3f(main.u.light, Math.sin(ly) * .6, .66, -Math.cos(ly) * .6);
    gl.uniformMatrix3fv(main.u.cb, false, CB[ui.cb]); gl.uniform1f(main.u.outline, 0); gl.uniform1f(main.u.flash, 0); gl.uniform1f(main.u.alpha, 1); gl.uniform1f(main.u.glow, 0);
    const md = MODES[mode];
    if (ui.floor && !noFloor && md === 0) { gl.uniform1f(main.u.mode, 5); floor.solid = 1; drawMesh(floor, I); }
    const pulse = Math.sin(clock * 3) + (/^attack|enrage/.test(ctrl.state) ? 1.5 : 0);
    gl.uniform1f(main.u.pulse, pulse);
    const passes = ui.outline && md === 0 && !ui.wire ? 2 : 1;
    for (let pass = 0; pass < passes; pass++) {
      const line = pass === 1; if (line) { gl.enable(gl.CULL_FACE); gl.cullFace(gl.FRONT); gl.uniform1f(main.u.outline, ui.contrast ? .09 : .035); }
      model.parts.forEach((p, i) => { if (ui.hidden[p.name]) return; if (line && p.glow) return;
        gl.uniform1f(main.u.mode, line ? 4 : md); gl.uniform3f(main.u.tint, .16, .1, .12); gl.uniform1f(main.u.glow, p.glow ? 1 : 0); gl.uniform1f(main.u.flash, !line && flash > 0 && md === 0 ? .8 : 0);
        drawMesh(meshes[i], world[i]); });
      gl.disable(gl.CULL_FACE);
    }
    gl.uniform1f(main.u.outline, 0); gl.uniform1f(main.u.flash, 0); gl.uniform1f(main.u.glow, 0);
    if (ring.on && !view && md === 0) { const tele = ring.on === 1, r = tele ? .7 + sm(ring.t / 1.0) * 1.1 : 1.6 + ring.t * 5;
      tmp.set(I); tmp[0] = r; tmp[10] = r; tmp[12] = ring.x; tmp[13] = .04; tmp[14] = ring.z;
      gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.uniform1f(main.u.mode, 3); gl.uniform1f(main.u.alpha, tele ? .7 + .3 * Math.sin(ring.t * 18) : Math.max(0, 1 - ring.t * 1.8)); ringMesh.solid = 1; drawMesh(ringMesh, tmp); gl.disable(gl.BLEND); gl.uniform1f(main.u.alpha, 1); }
    if (proj.on && !view && md === 0) { tmp.set(I); tmp[12] = proj.x; tmp[13] = proj.y; tmp[14] = proj.z; gl.uniform1f(main.u.mode, 0); gl.uniform1f(main.u.glow, 1); ball.solid = 1; drawMesh(ball, tmp); gl.uniform1f(main.u.glow, 0); }
    if (md === 0 && !view) drawParticles(h);
    return { w, h };
  }
  const sm = x => { x = clamp(x, 0, 1); return x * x * (3 - 2 * x); };
  const pbuf = gl.createBuffer(), glowData = new Float32Array(8 * 8);
  function drawParticles(h) {
    gl.useProgram(pts.p); gl.uniformMatrix4fv(pts.u.vp, false, VP); gl.uniform1f(pts.u.px, h / (2 * Math.tan(.25)));
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.depthMask(false);
    const draw = (data, n) => { gl.bindBuffer(gl.ARRAY_BUFFER, pbuf); gl.bufferData(gl.ARRAY_BUFFER, data, gl.DYNAMIC_DRAW);
      [[0, 3, 0], [1, 3, 12], [2, 1, 24], [3, 1, 28]].forEach(([i, s, o]) => { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, s, gl.FLOAT, false, 32, o); }); gl.drawArrays(gl.POINTS, 0, n); };
    // fake bloom: one additive sprite in front of each glow part
    let g = 0; model.parts.forEach((p, i) => { if (!p.glow || ui.hidden[p.name] || g > 7) return; const q = mid(p.name), x = q[0], y = q[1], z = q[2] + (p.name === 'tank_lamp' ? .2 : -.2), c = srgb(p.hex);
      glowData.set([x, y, z, c[0], c[1], c[2], (/^eye/.test(p.name) ? 1.0 : p.name === 'cannon_core' ? 1.4 + (ctrl.state === 'attack' && ctrl.t < 1 ? ctrl.t * 1.4 : 0) : .7) * ui.size * (1 + .08 * Math.sin(clock * 3)), 3], g * 8); g++; });
    gl.blendFunc(gl.ONE, gl.ONE); draw(glowData, g); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); draw(parts.data, parts.N);
    gl.depthMask(true); gl.disableVertexAttribArray(3);
  }
  function drawOverlay(dt) {
    const x = overlay.getContext('2d'), w = overlay.width, h = overlay.height; x.clearRect(0, 0, w, h);
    for (let i = nums.length - 1; i >= 0; i--) { const n = nums[i]; n.t -= dt; if (n.t <= 0) { nums.splice(i, 1); continue; }
      x.textAlign = 'center'; x.lineJoin = 'round'; x.strokeStyle = '#2a1a20'; x.globalAlpha = Math.min(1, n.t * 3);
      if (n.banner) { const s = Math.round(w / 14); x.fillStyle = 'rgba(42,26,32,.82)'; x.fillRect(0, h * .08, w, s * 1.7); x.font = '900 ' + s + 'px system-ui,sans-serif'; x.fillStyle = '#ffd34d'; x.fillText(n.text, w / 2, h * .08 + s * 1.2); }
      else if (!ui.noNumbers || n.big) { n.y += dt * 1.4; const px = VP[0] * n.x + VP[4] * n.y + VP[8] * n.z + VP[12], py = VP[1] * n.x + VP[5] * n.y + VP[9] * n.z + VP[13], pw = VP[3] * n.x + VP[7] * n.y + VP[11] * n.z + VP[15];
        if (pw > 0) { const s = Math.round(h / (n.big ? 9 : 19)); x.font = '900 ' + s + 'px system-ui,sans-serif'; x.lineWidth = s / 5; const sx = (px / pw * .5 + .5) * w, sy = (.5 - py / pw * .5) * h; x.strokeText(n.text, sx, sy); x.fillStyle = n.c; x.fillText(n.text, sx, sy); } }
      x.globalAlpha = 1; }
  }
  function resize() { const dpr = Math.min(G.devicePixelRatio || 1, ('ontouchstart' in G) ? 1.5 : 2) * fps.quality, w = Math.round(canvas.clientWidth * dpr), h = Math.round(canvas.clientHeight * dpr);
    if (w && h && (canvas.width !== w || canvas.height !== h)) { canvas.width = w; canvas.height = h; overlay.width = w; overlay.height = h; } }

  const DEMO = ['respawn', 'idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'taunt', 'victory', 'death'];
  function tick(dt) {
    clock += dt; resize();
    if (!ui.paused) {
      const step = dt * ui.speed * spec.personality.speed;
      if (demo) { demo.t -= dt; if (demo.t <= 0) { demo.i = (demo.i + 1) % DEMO.length; const s = DEMO[demo.i]; setState(s, true); demo.t = Math.max(STATES[s].d, 2.2) + .4; } }
      ctrl.step(step); events(); stepShot(step); parts.reduce = ui.reduce; parts.step(step);
      if (ring.on) { ring.t += step; if (ring.on === 2 && ring.t > .6 || ring.on === 1 && ring.t > 2.0) ring.on = 0; }
    }
    flash -= dt; cam.shake = Math.max(0, cam.shake - dt * 3); cam.punch = Math.max(0, cam.punch - dt * 5);
    if (ui.turntable && !drag) cam.yaw += dt * .12;
    audio.vol = clamp(21 / cam.dist, .5, 1.2); audio.pan = clamp(Math.sin(cam.yaw) * .25, -.3, .3); // farther camera, quieter
    pose(); if (!ui.paused) ambient(dt);
    render(null, false, ui.mode); drawOverlay(dt);
  }
  function loop(t) {
    if (dead) return; raf = requestAnimationFrame(loop);
    if (document.hidden) { lastT = 0; return; }
    const raw = lastT ? (t - lastT) / 1000 : 1 / 60; lastT = t;
    if (raw > .25) return tick(.05); // a throttled background tab must not switch the effects down
    fps.frames[fps.i++ % 120] = raw * 1000;
    if (fps.i % 30 === 0) { let s = 0, mx = 0, n = Math.min(fps.i, 120); for (let i = 0; i < n; i++) { s += fps.frames[i]; mx = Math.max(mx, fps.frames[i]); } fps.avg = 1000 / (s / n); fps.worst = mx;
      fps.low = fps.avg < 45 ? fps.low + 1 : 0; if (fps.low >= 6) { if (!ui.reduce && !fps.stage) { ui.reduce = true; fps.stage = 1; } else fps.quality = Math.max(.6, fps.quality - .2); fps.low = 0; } }
    tick(Math.min(raw, .05));
  }

  /* ---------- camera input on the canvas only ---------- */
  let drag = null, pinch = 0; const touches = new Map();
  const on = (el, ev, fn, o) => el.addEventListener(ev, fn, o);
  canvas.style.touchAction = 'none'; canvas.tabIndex = 0;
  on(canvas, 'pointerdown', e => { audio.unlock(); touches.set(e.pointerId, e); canvas.setPointerCapture(e.pointerId); drag = { x: e.clientX, y: e.clientY, moved: 0 }; canvas.focus({ preventScroll: true }); });
  on(canvas, 'pointermove', e => { if (!touches.has(e.pointerId)) return; touches.set(e.pointerId, e);
    if (touches.size === 2) { const [a, b] = [...touches.values()], d = Math.hypot(a.clientX - b.clientX, a.clientY - b.clientY); if (pinch) cam.dist = clamp(cam.dist * pinch / d, 9, 45); pinch = d; return; }
    const dx = e.clientX - drag.x, dy = e.clientY - drag.y; drag.x = e.clientX; drag.y = e.clientY; drag.moved += Math.abs(dx) + Math.abs(dy); cam.yaw += dx * .008; cam.pitch = clamp(cam.pitch + dy * .006, -.05, 1.45); });
  const up = e => { touches.delete(e.pointerId); pinch = 0; if (drag && drag.moved < 6 && e.type === 'pointerup') { if (ctrl.state === 'death') setState('respawn'); else setState('hit'); } drag = null; };
  on(canvas, 'pointerup', up); on(canvas, 'pointercancel', up);
  on(canvas, 'wheel', e => { e.preventDefault(); cam.dist = clamp(cam.dist * (1 + e.deltaY * .001), 9, 45); }, { passive: false });
  const KEYS = ['idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'death', 'victory'];
  on(canvas, 'keydown', e => { if (e.key >= '1' && e.key <= '9') setState(KEYS[e.key - 1]); else if (e.key === ' ') { ui.paused = !ui.paused; e.preventDefault(); } else if (e.key === 'r') api.reset(); else if (e.key === 'm') audio.mute(!audio.muted); });
  on(document, 'visibilitychange', () => { if (document.hidden) audio.mute(true), api.autoMuted = true; else if (api.autoMuted) { audio.mute(false); api.autoMuted = false; } });

  /* ---------- pictures ---------- */
  const shot = (view, mode, floorOff) => { pose(); render(view, floorOff, mode); const c = document.createElement('canvas'); c.width = canvas.width; c.height = canvas.height; c.getContext('2d').drawImage(canvas, 0, 0); return c; };
  const viewOf = name => { const p = PRESETS[name]; return { yaw: p[0], pitch: p[1], dist: p[2], target: [0, 3.4, 0] }; };
  function thumb(size, mode) { const c = document.createElement('canvas'); c.width = c.height = size; pose(); const sw = canvas.width, sh = canvas.height, o = ui.outline; canvas.width = canvas.height = size * 4; ui.outline = mode !== 'silhouette';
    const s = shot(viewOf('Front'), mode || 'toon', true); canvas.width = sw; canvas.height = sh; ui.outline = o;
    const x = c.getContext('2d'); x.fillStyle = mode === 'silhouette' ? '#fff' : '#aab4b8'; x.fillRect(0, 0, size, size); x.imageSmoothingQuality = 'high'; x.drawImage(s, 0, 0, size, size); return c; }
  function contactSheet() { const c = document.createElement('canvas'); c.width = 1500; c.height = 1000; const x = c.getContext('2d'); x.fillStyle = '#cfeaff'; x.fillRect(0, 0, 1500, 1000);
    const sw = canvas.width, sh = canvas.height; canvas.width = canvas.height = 500;
    ['Front', 'Side', 'Back', 'Three quarter', 'Top'].forEach((n, i) => { x.drawImage(shot(viewOf(n), 'toon', true), (i % 3) * 500, Math.floor(i / 3) * 500); x.fillStyle = '#2a1a20'; x.font = '700 24px system-ui'; x.fillText(n, (i % 3) * 500 + 16, Math.floor(i / 3) * 500 + 34); });
    canvas.width = sw; canvas.height = sh; x.drawImage(thumb(64, 'silhouette'), 1180, 640); x.drawImage(thumb(32, 'silhouette'), 1300, 656); x.drawImage(thumb(64), 1180, 760); x.drawImage(thumb(32), 1300, 776);
    x.fillStyle = '#2a1a20'; x.fillText('64 px and 32 px', 1180, 620); return c; }

  /* ---------- files ---------- */
  function zip(files) { // stored zip, because the artifact download prompt does not accept .glb
    const crcT = new Uint32Array(256).map((_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xEDB88320 ^ (n >>> 1) : n >>> 1; return n >>> 0; });
    const crc = d => { let c = -1; for (let i = 0; i < d.length; i++) c = crcT[(c ^ d[i]) & 255] ^ (c >>> 8); return (c ^ -1) >>> 0; };
    const enc = new TextEncoder(), out = [], cen = []; let off = 0;
    for (const [name, data] of files) { const n = enc.encode(name), c = crc(data), h = new DataView(new ArrayBuffer(30)), e = new DataView(new ArrayBuffer(46));
      h.setUint32(0, 0x04034b50, true); h.setUint16(4, 20, true); h.setUint32(14, c, true); h.setUint32(18, data.length, true); h.setUint32(22, data.length, true); h.setUint16(26, n.length, true);
      e.setUint32(0, 0x02014b50, true); e.setUint16(4, 20, true); e.setUint16(6, 20, true); e.setUint32(16, c, true); e.setUint32(20, data.length, true); e.setUint32(24, data.length, true); e.setUint16(28, n.length, true); e.setUint32(42, off, true);
      out.push(new Uint8Array(h.buffer), n, data); cen.push(new Uint8Array(e.buffer), n); off += 30 + n.length + data.length; }
    const cl = cen.reduce((s, a) => s + a.length, 0), end = new DataView(new ArrayBuffer(22)); end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true); end.setUint32(12, cl, true); end.setUint32(16, off, true);
    return new Blob([...out, ...cen, new Uint8Array(end.buffer)], { type: 'application/zip' }); }
  async function save(filename, blob) {
    try { const dl = G.claude && G.claude.use ? await G.claude.use('downloads') : null;
      if (dl) { await dl.save({ filename, data: blob }); return filename + ' saved'; }
      const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = filename; a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 4000); return filename + ' sent to the browser downloads';
    } catch (e) { return 'Not saved: ' + (e.code || e.message); } }
  const png = c => new Promise(r => c.toBlob(r, 'image/png'));
  function obj(p) { const g = p.geo; let s = '# ' + p.name + '\no ' + p.name + '\n'; for (let i = 0; i < g.pos.length; i += 3) s += 'v ' + [0, 1, 2].map(k => (g.pos[i + k] + p.pivot[k]).toFixed(4)).join(' ') + ' ' + [0, 1, 2].map(k => g.col[i + k].toFixed(3)).join(' ') + '\n';
    for (let i = 0; i < g.idx.length; i += 3) s += 'f ' + (g.idx[i] + 1) + ' ' + (g.idx[i + 1] + 1) + ' ' + (g.idx[i + 2] + 1) + '\n'; return s; }

  const api = {
    ui, cam, audio, parts, fps, PRESETS: Object.keys(PRESETS), PALETTES: Object.keys(PALETTES), STATES: Object.keys(STATES), spec,
    get model() { return model; }, get test() { return test; }, get state() { return ctrl.state; }, get fuzz() { return fz; }, get demo() { return !!demo; }, get drawn() { return model.parts.reduce((s, p) => s + p.triCount, 0); },
    setState, tick, rebuild, thumb, contactSheet,
    autoDemo() { audio.unlock(); demo = demo ? null : { i: -1, t: 0 }; },
    preset(n) { const p = PRESETS[n]; cam.yaw = p[0]; cam.pitch = p[1]; cam.dist = p[2]; ui.turntable = false; },
    palette(n) { ui.palette = n; rebuild(); },
    applySpec(text) { try { const s = JSON.parse(text); const old = Object.assign({}, spec); Object.assign(spec, s); try { rebuild(); } catch (e) { Object.assign(spec, old); rebuild(); return 'Could not build: ' + e.message; } return 'Rebuilt'; } catch (e) { return 'JSON error: ' + e.message; } },
    reset() { demo = null; parts.clear(); nums.length = 0; ring.on = 0; proj.on = false; ctrl.play('idle'); Object.assign(cam, { yaw: .5, pitch: .14, dist: 21 }); ui.explode = 0; ui.size = 1; ui.hidden = {}; ui.mode = 'toon'; ui.wire = false; ui.turntable = true; ui.paused = false; },
    randomPersonality() { const r = () => +(0.6 + Math.random() * .9).toFixed(2); Object.assign(spec.personality, { speed: r(), bounce: r(), anticipation: r(), overshoot: r() }); },
    screenshot: async () => { const o = ui.floor; const c = shot(null, ui.mode, true); ui.floor = o; return save(model.spec.id + '.png', await png(c)); },
    sheet: async () => save(model.spec.id + '_sheet.png', await png(contactSheet())),
    downloadGLB: async () => { if (!test.ok) return 'Download is blocked while a Spec check line fails'; const m = test.model, enc = new TextEncoder(), id = m.spec.id;
      if (!(G.claude && G.claude.use)) return save(id + '.glb', new Blob([test.bytes], { type: 'model/gltf-binary' })); // opened as a plain file: the GLB itself
      return save(id + '_export.zip', zip([[id + '.glb', test.bytes], [id + '_spielnamen.glb', M.glb(m, true)], [id + '_manifest.json', enc.encode(JSON.stringify(M.manifest(m, test), null, 1))]])); },
    downloadOBJ: async () => save(model.spec.id + '_obj_parts.zip', zip(test.model.parts.map(p => [p.name + '.obj', new TextEncoder().encode(obj(p))]))),
    manifestText: () => JSON.stringify(M.manifest(test.model, test), null, 1),
    perf: () => { const keep = ctrl.state; setState('death'); let worst = 0, peak = 0, sum = 0; for (let i = 0; i < 180; i++) { const a = performance.now(); tick(1 / 60); gl.finish(); const d = performance.now() - a; sum += d; worst = Math.max(worst, d); peak = Math.max(peak, parts.count); } setState(keep === 'death' ? 'idle' : keep); return { avgMs: sum / 180, worstMs: worst, peak }; },
    dispose() { dead = true; cancelAnimationFrame(raf); audio.dispose(); }
  };
  rebuild(); raf = requestAnimationFrame(loop);
  return api;
}
G.MK = { createApp, Controller, fuzz, PALETTES };
})(window);
