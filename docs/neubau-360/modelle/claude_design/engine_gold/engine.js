window.MK_REVIEW = [
{ title: 'Run and three biggest deviations from the reference', text: `Run A (body) and run B (details, animation, effects) were done in one pass.
1. Surface detail: the reference has many rivets, small gears, panel lines, leather straps and a faceted white gem. The model has flat colour areas, far fewer rivets and a simple cyan hexagon gem (4918 of 5000 triangles are used).
2. Arms and hands: the reference gauntlets are rounder, with curled fingers and ribbed black joints. Mine are smoother lofts, three block fingers and a plain dark upper arm.
3. Face and chest lid: the reference lid stands more upright with thick gold corners and a visible lock, and the mouth is a dark open smile. Mine is flatter, and the mouth is orange with a row of teeth because the game rule fixes inner mouth to FF7A1A.
Size: height is 14 as briefed. Width 8.0 and depth 4.9 follow the reference. The guide value 12 x 14 x 12 would stretch the boss 1.5 times wide and 2.4 times deep. To get it anyway, set size in the Spec tab and press Apply.` },
{ title: 'Flaws found in renders and what was fixed', text: `Fixed and looked at again:
1. Fists too small. Gauntlets scaled up and moved outward.
2. Shoulder coins invisible in the same gold. Lighter coin colour, bigger and higher stacks.
3. Head coins hidden under the rim. Heap raised above it.
4. Mouth read as a beak. Wider grin, lower jaw, teeth added.
5. Everything one yellow. Deeper gold, darker brass and toon shadow.
6. Highlights washed out to white. Weaker rim light and gloss.
7. Eyes too small. Ring and iris enlarged.
8. Pipes looked like antennae. Thickened.
9. Chest gear hidden behind its core. Gear enlarged.
10. Slam fists stayed at waist height. Deeper crouch and lean.
11. Alert mark flew out of the picture. Slower rise.
Still open:
12. The chest lid underside is a plain dark panel in the front view.
13. Upper arms look thin from the side.
14. Coins are hexagons when seen close up.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, floating pauldrons, blinks, steam puffs.
walk: heavy alternating steps with sway, dust and a small shake.
alert: a small hop, wide eyes and a drawn exclamation mark.
attack: 1.2 s double fist raise with a warning ring, then a slam that throws coins.
attack2: 1.3 s charge, then a coin ball is fired from the treasure chest and splashes.
hit: white flash, knock back, shards, sparks and a number.
stun: wobbling head with half closed eyes.
stunned: sags down while the weak points swell.
death: swells, bursts apart into coins, shrinks, then respawns.
respawn: spins and grows back with an overshoot.
victory: two hops with raised arms and confetti.
taunt: bangs on the chest gem.
entrance: rises from a crouch and roars under a name banner.
phase2: chest lid opens further and coins keep jumping out.
phase3: shoulder treasure falls off, cores turn pink, confetti and stars.
enrage: fast shaking, dense steam, big arm spread.` },
{ title: 'What I am still unhappy about (worst first)', text: `1. Overlapping parts have hidden faces inside; the brief asked for none.
2. Far less surface detail than the reference, and the gem is not faceted.
3. 57 parts, far more than the 12 to 18 figure parts in the brief, because every colour area is its own part.
4. Crouching hides the legs inside each other instead of bending the knees.
5. Sound is synthesised and was not checked by ear or for peak level.
6. No roster view and no boss scale toggle.
7. Outline, toon light and pink phase 3 colour are viewer only and are not in the GLB.
8. Not tested on a phone, and the GLB is not imported into Studio yet.` },
{ title: 'Next ideas', text: `1. Facet the gem and add leather straps with rivets.
2. Curled fingers and ribbed arm joints.
3. Knee bend with two bone legs.
4. Coins with a raised rim at the same triangle count.
5. A coin rain as a third attack in phase 3.` },
{ title: 'Recipe for the next character', text: `1. Brief fields ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (model.js).
2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).
3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.
4. Brief BODY PARTS go to the part calls in build() and the lists PAIRED and REQUIRED.
5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in pose().` }
];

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

/* GoldColossus engine, part 2: renderer, state machine, VFX, audio, camera, app API. */
(function (G) {
'use strict';
const M = G.MKModel, STATES = M.STATES, ROOT = M.ROOT;
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const srgb = h => M.hex2(h);
const PALETTES = { Original: {}, Frost: { gold: 'A9D4EE', brass: '5B8CC0', wood: '3F5E96', copper: '6C86A8', rivet: 'E4F4FF', coin: 'D5EEFF', iris: '2B59C3' },
  Lava: { gold: 'E0621F', brass: '9E3418', wood: '5A2A22', copper: '8F2F22', rivet: 'FFB13B', coin: 'FFC23A', iris: 'FFE14D' }, Midnight: { gold: '7E6BC4', brass: '4C3C8C', wood: '2E2A52', copper: '5B4A90', rivet: 'C9B6FF', coin: 'E6D27A', iris: 'FF4F8B' } };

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
  c.play = s => { if (!STATES[s]) return; from.set(cur); c.state = s; c.t = 0; c.fade = 0; c.fadeLen = s === 'hit' ? .12 : .3;
    if (/^phase/.test(s)) c.phase = +s.slice(5);
    if (s === 'respawn' || s === 'entrance' || s === 'death') c.phase = 1; };
  c.condition = () => c.phase > 1 ? M.CONDITION['phase' + c.phase] : null;
  c.step = dt => {
    const S = STATES[c.state]; c.t += dt;
    if (!S.loop && c.t >= S.d) c.play(c.state === 'death' ? 'respawn' : 'idle');
    // the state that causes a condition fades it in itself; afterwards it persists
    const own = M.CONDITION[c.state] && c.t < STATES[c.state].d;
    const p = M.pose(c.state, c.t, c.per, own ? undefined : c.condition());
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
        if (ch >= 3 && ch < 6) { d = Math.abs(Math.atan2(Math.sin(d), Math.cos(d))); if (!/chest_gear|back_gear/.test(c.names[(j / 9) | 0]) && d > maxR) { maxR = d; worst = c.names[(j / 9) | 0] + ' in ' + s; } }
        else if (ch < 3 && d > maxT) maxT = d; }
      prev.set(c.cur); }
  }
  c.play('idle'); for (let f = 0; f < 400; f++) c.step(1 / 60);
  return { count, frames, maxR, maxT, bad, worst, end: c.state };
}

/* ---------- audio ---------- */
function Audio(spec) {
  let ac, master, comp, hum, humGain, timer, muted = false, beat = 0; const last = {}, log = [];
  const api = { vol: 1, pan: 0, get muted() { return muted; }, played: 0, blocked: 0, peak: -6 };
  function start() { if (ac || muted) return; const C = G.AudioContext || G.webkitAudioContext; if (!C) return;
    ac = new C(); comp = ac.createDynamicsCompressor(); comp.threshold.value = -12; comp.ratio.value = 12; comp.attack.value = .003;
    master = ac.createGain(); master.gain.value = .5; master.connect(comp); comp.connect(ac.destination);
    hum = ac.createOscillator(); hum.type = 'triangle'; hum.frequency.value = spec.sound.hum; humGain = ac.createGain(); humGain.gain.value = .07; hum.connect(humGain); humGain.connect(master); hum.start();
    const tune = [220, 261.6, 329.6, 261.6, 220, 277.2, 329.6, 440]; // minor turns major at the end of the phrase
    timer = setInterval(() => { if (ac.state === 'running') tone(tune[beat++ % tune.length], 'sine', .7, .045); }, 900); }
  function out() { const g = ac.createGain(), p = ac.createStereoPanner ? ac.createStereoPanner() : null; g.gain.value = api.vol; if (p) { p.pan.value = api.pan; g.connect(p); p.connect(master); } else g.connect(master); return g; }
  function tone(f, type, dur, vol, to, when) { const t = ac.currentTime + (when || 0), o = ac.createOscillator(), g = ac.createGain(); o.type = type; o.frequency.setValueAtTime(f, t); if (to) o.frequency.exponentialRampToValueAtTime(to, t + dur);
    g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(vol, t + .012); g.gain.exponentialRampToValueAtTime(.001, t + dur); o.connect(g); g.connect(out()); o.start(t); o.stop(t + dur + .05); }
  let noiseBuf;
  function noise(dur, vol, freq, when) { if (!noiseBuf) { noiseBuf = ac.createBuffer(1, ac.sampleRate, ac.sampleRate); const d = noiseBuf.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; }
    const t = ac.currentTime + (when || 0), s = ac.createBufferSource(), f = ac.createBiquadFilter(), g = ac.createGain(); s.buffer = noiseBuf; f.type = 'lowpass'; f.frequency.value = freq; g.gain.setValueAtTime(vol, t); g.gain.exponentialRampToValueAtTime(.001, t + dur); s.connect(f); f.connect(g); g.connect(out()); s.start(t); s.stop(t + dur); }
  const c = spec.sound.clonk, w = spec.sound.whine;
  const SOUNDS = {
    step: p => { tone(70 * p, 'sine', .22, .5, 38); noise(.18, .25, 500); }, psst: () => noise(.3, .12, 3500),
    whine: p => tone(w * p, 'sawtooth', .85, .12, w * 3.4), stomp: p => { tone(95 * p, 'sine', .5, .7, 30); noise(.45, .45, 900); },
    swoosh: () => noise(.4, .3, 1800), clonk: p => { tone(c * p, 'square', .16, .25, c * .5); tone(900 * p, 'sine', .14, .14, 1500, .07); },
    pop: p => { tone(300 * p, 'square', .18, .3, 60); noise(.35, .4, 2500); for (let i = 0; i < 6; i++) tone(1400 + i * 190, 'sine', .18, .09, null, .18 + i * .07); },
    jingle: p => [523, 659, 784, 1047].forEach((f, i) => tone(f * p, 'triangle', .24, .22, null, i * .12)),
    alert: p => { tone(440 * p, 'square', .09, .18); tone(660 * p, 'square', .14, .18, null, .1); },
    roar: p => { tone(80 * p, 'sawtooth', 1.3, .3, 52); noise(1.2, .2, 700); }, clank: p => { tone(210 * p, 'square', .2, .2, 90); noise(.12, .25, 4000); },
    click: p => tone(1000 * p, 'sine', .05, .15),
    coins: p => { for (let i = 0; i < 7; i++) tone((1500 + (i % 3) * 420 + i * 60) * p, 'triangle', .14, .1, null, i * .055); }
  };
  api.names = Object.keys(SOUNDS);
  api.unlock = () => { start(); if (ac && ac.state === 'suspended' && !muted) ac.resume(); };
  api.play = name => { if (!ac || muted || !SOUNDS[name]) return false; const now = ac.currentTime, h = (last[name] || []).filter(t => now - t < 1);
    if (h.length >= 2 || (h.length && now - h[h.length - 1] < .05)) { api.blocked++; return false; }
    h.push(now); last[name] = h; api.played++; SOUNDS[name](1 + (Math.random() - .5) * .1); return true; };
  api.mute = m => { muted = m; if (!ac) return; master.gain.value = m ? 0 : .5; m ? ac.suspend() : ac.resume(); };
  api.dispose = () => { clearInterval(timer); if (ac) ac.close(); ac = null; };
  return api;
}

/* ---------- particles: fixed pools of at most 24, no allocation after start ---------- */
const KINDS = { smoke: { c: [.95, .96, 1], sh: 0, g: -1.2, life: 1.6, size: 1.1 }, spark: { c: [1, .9, .35], sh: 1, g: 9, life: .55, size: .45 },
  star: { c: [1, 1, .85], sh: 1, g: 0, life: .55, size: 1.1 }, shard: { c: [.92, .66, .18], sh: 2, g: 16, life: 1.6, size: .6, bounce: .45 },
  coin: { c: [1, .8, .15], sh: 0, g: 16, life: 2.0, size: .55, bounce: .6 }, confetti: { c: null, sh: 2, g: 3.5, life: 2.4, size: .42 },
  charge: { c: [.5, .9, 1], sh: 0, g: 0, life: .5, size: .35 }, dust: { c: [.86, .8, .68], sh: 0, g: -.4, life: .7, size: 1.0 },
  ball: { c: [1, .78, .1], sh: 0, g: 10, life: .62, size: 3.0 } };
const CONF = [[1, .35, .4], [.3, .8, 1], [1, .85, .2], [.5, .9, .4], [.8, .5, 1]];
function Particles() {
  const names = Object.keys(KINDS), N = names.length * 24, d = new Float32Array(N * 8), vel = new Float32Array(N * 3), life = new Float32Array(N), head = {};
  names.forEach(k => head[k] = 0);
  return { data: d, N, count: 0, reduce: false,
    emit(kind, x, y, z, spread, n) { const K = KINDS[kind], b = names.indexOf(kind) * 24; if (this.reduce) n = Math.ceil(n / 2);
      for (let j = 0; j < Math.min(n, 24); j++) { const i = b + (head[kind]++ % 24), c = K.c || CONF[i % 5];
        d[i * 8] = x + (Math.random() - .5); d[i * 8 + 1] = y + (Math.random() - .5); d[i * 8 + 2] = z + (Math.random() - .5);
        vel[i * 3] = (Math.random() - .5) * spread; vel[i * 3 + 1] = kind === 'smoke' || kind === 'dust' ? Math.random() : Math.random() * spread * .9; vel[i * 3 + 2] = (Math.random() - .5) * spread;
        d[i * 8 + 3] = c[0]; d[i * 8 + 4] = c[1]; d[i * 8 + 5] = c[2]; d[i * 8 + 7] = K.sh; life[i] = K.life * (.7 + Math.random() * .3); } },
    shoot(x, y, z, vx, vy, vz) { const b = names.indexOf('ball') * 24, i = b + (head.ball++ % 24); d.set([x, y, z, 1, .78, .1, 0, 0], i * 8); vel.set([vx, vy, vz], i * 3); life[i] = KINDS.ball.life; },
    step(dt) { let live = 0; for (let i = 0; i < N; i++) { const K = KINDS[names[(i / 24) | 0]];
        if (life[i] <= 0) { d[i * 8 + 6] = 0; continue; } life[i] -= dt; live++;
        vel[i * 3 + 1] -= K.g * dt; for (let a = 0; a < 3; a++) d[i * 8 + a] += vel[i * 3 + a] * dt;
        if (K.bounce && d[i * 8 + 1] < .22) { d[i * 8 + 1] = .22; vel[i * 3 + 1] = Math.abs(vel[i * 3 + 1]) * K.bounce; vel[i * 3] *= .8; vel[i * 3 + 2] *= .8; }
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
else if(mode==5.){float g=mod(floor(vw.x/3.)+floor(vw.z/3.),2.);col=mix(vec3(.66,.86,.55),vec3(.74,.91,.62),g);
 float r=length(vw.xz);col*=1.-.38*smoothstep(6.,1.5,r);col=mix(col,vec3(.80,.92,.86),smoothstep(30.,55.,r));}
else{if(glow>.5){col=vc*(1.05+.18*pulse)+vec3(.18)*pow(max(dot(n,v),0.),3.);}
else{float d=dot(n,light);float s=d>.65?1.05:d>.25?.9:d>-.2?.7:.54;col=vc*s;
 col+=vec3(.55,.75,1.)*pow(1.-max(dot(n,v),0.),3.)*.2;col+=vec3(1.,.95,.8)*pow(max(dot(n,normalize(light+v)),0.),32.)*.28;}}
col=mix(col,vec3(1.),flash);if(mode!=1.)col=clamp(cb*col,0.,1.);gl_FragColor=vec4(col*alpha,alpha);}`;
const PVS = `attribute vec3 p,c;attribute float s,h;uniform mat4 vp;uniform float px;varying vec3 vc;varying float vh;
void main(){gl_Position=vp*vec4(p,1.);gl_PointSize=s*px/max(gl_Position.w,1.);vc=c;vh=h;if(s<=0.)gl_Position=vec4(2.,2.,2.,1.);}`;
const PFS = `precision mediump float;varying vec3 vc;varying float vh;void main(){vec2 q=gl_PointCoord*2.-1.;float a=1.;
if(vh<.5){a=1.-smoothstep(.75,1.,length(q));}else if(vh<1.5){a=step(abs(q.x*q.y),.08)*(1.-step(1.,length(q)));}else if(vh<2.5){a=step(abs(q.x),.7)*step(abs(q.y),.5);}
else{a=max(0.,1.-length(q));a*=a*.55;}if(a<.02)discard;gl_FragColor=vec4(vc*a,a);}`;
const CB = { none: [1,0,0, 0,1,0, 0,0,1], protan: [.567,.558,0, .433,.442,.242, 0,0,.758], deutan: [.625,.7,0, .375,.3,.3, 0,0,.7], tritan: [.95,0,0, .05,.433,.475, 0,.567,.525] };

function createApp(canvas, overlay, opts) {
  const gl = canvas.getContext('webgl', { alpha: true, antialias: true, preserveDrawingBuffer: true, premultipliedAlpha: true });
  if (!gl) return { error: 'WebGL is not available on this device. The model cannot be drawn here; the GLB export still works.' };
  const prog = (v, f, attrs) => { const p = gl.createProgram(); for (const [t, s] of [[gl.VERTEX_SHADER, v], [gl.FRAGMENT_SHADER, f]]) { const sh = gl.createShader(t); gl.shaderSource(sh, s); gl.compileShader(sh); if (!gl.getShaderParameter(sh, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(sh)); gl.attachShader(p, sh); } attrs.forEach((a, i) => gl.bindAttribLocation(p, i, a)); gl.linkProgram(p); const u = {}; const n = gl.getProgramParameter(p, gl.ACTIVE_UNIFORMS); for (let i = 0; i < n; i++) { const nm = gl.getActiveUniform(p, i).name; u[nm] = gl.getUniformLocation(p, nm); } return { p, u }; };
  const main = prog(VS, FS, ['p', 'n', 'c']), pts = prog(PVS, PFS, ['p', 'c', 's', 'h']);
  const buf = (data, target) => { const b = gl.createBuffer(); gl.bindBuffer(target || gl.ARRAY_BUFFER, b); gl.bufferData(target || gl.ARRAY_BUFFER, data, gl.STATIC_DRAW); return b; };
  const mesh = (pos, nrm, col, idx) => ({ p: buf(pos), n: buf(nrm), c: buf(col), i: buf(idx, gl.ELEMENT_ARRAY_BUFFER), count: idx.length });
  const flat = (verts, idx, color) => mesh(new Float32Array(verts), new Float32Array(verts.map((v, i) => i % 3 === 1 ? 1 : 0)), new Float32Array(verts.map((v, i) => color[i % 3])), new Uint16Array(idx));
  const floor = flat([-100, -.05, -100, 100, -.05, -100, 100, -.05, 100, -100, -.05, 100], [0, 2, 1, 0, 3, 2], [1, 1, 1]);
  const ringMesh = (() => { const v = [], ix = []; for (let i = 0; i <= 40; i++) { const a = i / 40 * Math.PI * 2; v.push(Math.cos(a), 0, Math.sin(a), Math.cos(a) * .86, 0, Math.sin(a) * .86); if (i < 40) { const k = i * 2; ix.push(k, k + 1, k + 2, k + 1, k + 3, k + 2); } } return flat(v, ix, [1, .45, .15]); })();

  const spec = JSON.parse(JSON.stringify(opts.spec || M.SPEC));
  let model, meshes = [], ctrl, mats = [], world = [], parts = Particles(), audio = Audio(spec), test, fz;
  const ui = { wire: false, mode: 'toon', outline: true, explode: 0, size: 1, speed: 1, paused: false, reduce: false, noNumbers: false, hidden: {}, cb: 'none', palette: 'Original', turntable: true, floor: true };
  const cam = { yaw: .45, pitch: .12, dist: 36, target: [0, 7, 0], shake: 0, punch: 0 };
  const PRESETS = { Front: [0, .06, 34], Side: [Math.PI / 2, .06, 34], Back: [Math.PI, .06, 34], 'Three quarter': [.62, .14, 35], Top: [0, 1.45, 36], 'Game camera': [Math.PI - .3, .52, 46] };
  const nums = [], ring = { t: 0, on: 0, z: -3 }, fps = { frames: new Float32Array(120), i: 0, avg: 60, worst: 0, low: 0, quality: 1 };
  let ball = null, flash = 0, hitCount = 0, lastT = 0, raf = 0, dead = false, demo = null, clock = 0, emitT = 0, prevU = 0, lastState = '';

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
    test.rows.push({ name: 'State fuzz, 1000 random switches', ok: !fz.bad && fz.maxR < .6 && fz.maxT < 2.5 && fz.end === 'idle', info: fz.frames + ' frames, largest step ' + fz.maxR.toFixed(2) + ' rad / ' + fz.maxT.toFixed(2) + ' studs, ends ' + fz.end });
    test.rows.push({ name: 'Particle caps', ok: parts.N <= 400, info: 'pools of 24, ' + parts.N + ' max of 400' });
    test.ok = test.rows.every(r => r.ok);
  }
  const posOf = name => { const i = model.idx[name]; return i === undefined ? [0, 7, 0] : [world[i][12], world[i][13], world[i][14]]; };

  function setState(s, fromDemo) {
    if (!fromDemo) demo = null;
    audio.unlock(); ctrl.play(s); prevU = 0; ball = null;
    if (s === 'alert') { audio.play('alert'); nums.push({ x: 0, y: 14.6, z: -2, t: 1.2, text: '!', c: '#ff7a1a', big: 1 }); }
    if (s === 'victory') { audio.play('jingle'); parts.emit('confetti', 0, 15, -1.5, 8, 24); }
    if (s === 'attack') { audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -3.2; }
    if (s === 'attack2') { audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -10; }
    if (s === 'entrance') { audio.play('whine'); nums.push({ banner: 1, t: 3.6, text: model.spec.name.toUpperCase() }); }
    if (s === 'hit') doHit(); if (s === 'respawn') parts.clear();
    if (s === 'phase2' || s === 'phase3' || s === 'enrage') audio.play('roar');
  }
  function doHit() { flash = ui.reduce ? 0 : .085; cam.punch = ui.reduce ? 0 : 1; audio.play('clonk');
    const p = posOf('weak_core_1'); parts.emit('spark', p[0], p[1], p[2] - .6, 9, 16); parts.emit('star', p[0], p[1], p[2] - .8, 3, 3); parts.emit('shard', p[0], p[1], p[2] - .5, 6, 8);
    nums.push({ x: p[0] + (hitCount % 3 - 1) * 1.6, y: p[1] + 1.6, z: p[2] - 1, t: 1, text: String(120 + (hitCount * 37) % 80), c: '#fff' }); hitCount++; if (nums.length > 8) nums.shift(); }

  /* events that depend on animation time: footsteps, impacts, bursts */
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.65) || at(1.95))) { audio.play('step'); const f = posOf(at(.65) ? 'foot_L' : 'foot_R'); parts.emit('dust', f[0], .3, f[2] - 1, 5, 8); if (!ui.reduce) cam.shake = Math.max(cam.shake, .2); }
    if (s === 'attack' && at(1.4)) { audio.play('stomp'); audio.play('coins'); ring.on = 2; ring.t = 0; cam.shake = .8; parts.emit('dust', 0, .4, -3.2, 13, 24); parts.emit('coin', 0, 1, -3.4, 10, 16); parts.emit('star', 0, 1, -3.8, 4, 6); }
    if (s === 'attack2' && at(1.38)) { audio.play('swoosh'); cam.shake = .4; const c = posOf('coins_head'), t = .6, tz = -10, g = 10;
      ball = { x: c[0], y: c[1] + .8, z: c[2] - .8, vx: -c[0] / t, vy: (.4 - c[1] - .8 + .5 * g * t * t) / t, vz: (tz - c[2] + .8) / t, t: 0 }; parts.shoot(ball.x, ball.y, ball.z, ball.vx, ball.vy, ball.vz); parts.emit('star', ball.x, ball.y, ball.z, 5, 6); }
    if (s === 'death' && at(1.2)) { audio.play('pop'); audio.play('coins'); cam.shake = .8; parts.emit('shard', 0, 8, -1, 14, 24); parts.emit('smoke', 0, 6, 0, 6, 18); parts.emit('star', 0, 9, -2.5, 7, 10); parts.emit('coin', 0, 10, -1.5, 11, 24); }
    if (s === 'entrance' && at(1.9)) { audio.play('roar'); cam.shake = .8; parts.emit('dust', 0, .4, 0, 15, 24); parts.emit('coin', 0, 12, 0, 9, 18); }
    if (s === 'respawn' && at(1.1)) { audio.play('jingle'); parts.emit('star', 0, 8, -3, 7, 14); }
    if ((s === 'phase2' && at(.8)) || (s === 'phase3' && at(.8))) { audio.play('coins'); cam.shake = .6; parts.emit('coin', 0, 13, -.5, 12, 24); parts.emit('spark', 0, 8.4, -2.6, 12, 20); if (s === 'phase3') { parts.emit('confetti', 0, 14, -1.5, 9, 24); parts.emit('star', 0, 8.5, -2.6, 8, 10); } }
    if (s === 'enrage' && at(.8)) { cam.shake = .7; parts.emit('spark', 0, 9, -2.6, 14, 24); }
    if (s === 'taunt' && (at(.6) || at(.9) || at(1.2))) audio.play('clonk');
    prevU = T;
  }
  function ambient(dt) {
    if (ball) { ball.t += dt * ui.speed; const t = ball.t, x = ball.x + ball.vx * t, y = ball.y + ball.vy * t - 5 * t * t, z = ball.z + ball.vz * t;
      if (t >= .6) { parts.emit('coin', x, .4, z, 9, 18); parts.emit('spark', x, .6, z, 10, 14); parts.emit('dust', x, .3, z, 7, 10); ring.on = 2; ring.t = 0; ring.z = z; audio.play('clank'); cam.shake = .5; ball = null; }
      else parts.emit('spark', x, y, z, 1.5, 2); }
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3; emitT = hot ? .16 : .42;
    for (const n of ['pipe_L', 'pipe_R']) { const i = model.idx[n], p = model.parts[i], w = world[i];
      const x = (n.endsWith('L') ? p.bounds.min[0] + .3 : p.bounds.max[0] - .3) - p.pivot[0], y = p.bounds.max[1] - p.pivot[1], z = p.bounds.max[2] - .4 - p.pivot[2];
      parts.emit('smoke', w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13], w[2] * x + w[6] * y + w[10] * z + w[14], .6, 1); }
    if (ctrl.state === 'idle' && Math.random() < .15) audio.play('psst');
    if (ctrl.phase >= 2) parts.emit('coin', (Math.random() - .5) * 3, 13.6, -.6, 3, ctrl.phase - 1);
    if (ctrl.phase === 3) parts.emit('star', (Math.random() - .5) * 8, 4 + Math.random() * 8, -2.6, .5, 1);
    if (ctrl.state === 'attack' && ctrl.t < 1.2 || ctrl.state === 'attack2' && ctrl.t < 1.3) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - .9, 3.5, 6); }
  }

  const VP = new Float32Array(16), V = new Float32Array(16), PR = new Float32Array(16), eye = [0, 0, 0], tmp = new Float32Array(16), rootM = new Float32Array(16), I = new Float32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  const t3 = [0, 0, 0], r3 = [0, 0, 0], s3 = [1, 1, 1];
  function pose() {
    const a = ctrl.cur, ri = (ctrl.names.length - 1) * 9;
    t3[0] = a[ri]; t3[1] = a[ri + 1]; t3[2] = a[ri + 2]; r3[0] = a[ri + 3]; r3[1] = a[ri + 4]; r3[2] = a[ri + 5]; for (let k = 0; k < 3; k++) s3[k] = a[ri + 6 + k] * ui.size;
    mTRS(rootM, t3, r3, s3);
    model.parts.forEach((p, i) => { const o = i * 9, par = p.parent ? model.idx[p.parent] : -1, base = p.parent ? model.parts[par].pivot : [0, 0, 0];
      for (let k = 0; k < 3; k++) { t3[k] = p.pivot[k] - base[k] + a[o + k]; r3[k] = a[o + 3 + k]; s3[k] = a[o + 6 + k]; }
      if (/^eye_pupil/.test(p.name) && Math.cos(cam.yaw) > 0 && ctrl.state !== 'stun') { t3[0] += Math.sin(cam.yaw) * .09; t3[1] += clamp(cam.pitch, -.2, .6) * .09; }
      if (ui.explode) { const c = [0, 1, 2].map(k => (p.bounds.min[k] + p.bounds.max[k]) / 2); t3[0] += c[0] * ui.explode * .35; t3[1] += (c[1] - 7) * ui.explode * .25; t3[2] += c[2] * ui.explode * .8; }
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
    const tg = [c.target[0] + (Math.random() - .5) * sh, c.target[1] * ui.size + (Math.random() - .5) * sh, c.target[2]];
    // yaw 0 looks at the front, so the camera sits on the -Z side
    eye[0] = tg[0] + Math.sin(c.yaw) * Math.cos(c.pitch) * dist; eye[1] = tg[1] + Math.sin(c.pitch) * dist; eye[2] = tg[2] - Math.cos(c.yaw) * Math.cos(c.pitch) * dist;
    mPersp(PR, .5, asp, 1, 400); mLook(V, eye, tg); mMul(VP, PR, V);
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
      const line = pass === 1; if (line) { gl.enable(gl.CULL_FACE); gl.cullFace(gl.FRONT); gl.uniform1f(main.u.outline, ui.contrast ? .12 : .05); }
      model.parts.forEach((p, i) => { if (ui.hidden[p.name]) return; if (line && /rivets|glint/.test(p.name)) return;
        const hot = !line && md === 0 && ctrl.phase === 3 && /^weak_core/.test(p.name);
        gl.uniform1f(main.u.mode, line || hot ? 4 : md); if (hot) gl.uniform3f(main.u.tint, 1, .56 + .12 * Math.sin(clock * 6), .92); else gl.uniform3f(main.u.tint, .16, .1, .12); gl.uniform1f(main.u.glow, p.glow ? 1 : 0); gl.uniform1f(main.u.flash, !line && flash > 0 && md === 0 ? .8 : 0);
        drawMesh(meshes[i], world[i]); });
      gl.disable(gl.CULL_FACE);
    }
    gl.uniform1f(main.u.outline, 0); gl.uniform1f(main.u.flash, 0); gl.uniform1f(main.u.glow, 0);
    if (ring.on && !view && md === 0) { const tele = ring.on === 1, r = tele ? 1.5 + sm(ring.t / 1.2) * 2.6 : 2.5 + ring.t * 14;
      tmp.set(I); tmp[0] = r; tmp[10] = r; tmp[13] = .08; tmp[14] = ring.z;
      gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.uniform1f(main.u.mode, 3); gl.uniform1f(main.u.alpha, tele ? .55 + .3 * Math.sin(ring.t * 18) : Math.max(0, 1 - ring.t * 1.8)); ringMesh.solid = 1; drawMesh(ringMesh, tmp); }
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
    let g = 0; model.parts.forEach((p, i) => { if (!p.glow || !/^weak_core|^eye_[LR]$/.test(p.name) || ui.hidden[p.name] || g > 7) return; const w = world[i], eyeP = p.name[0] === 'e', c = srgb(ctrl.phase === 3 && !eyeP ? 'FF8FEB' : p.hex);
      glowData.set([w[12], w[13], w[14] + (p.name === 'weak_core_3' ? .9 : -.75), c[0], c[1], c[2], (eyeP ? 1.0 : 2.0) * ui.size * (1 + .08 * Math.sin(clock * 3) + (ctrl.phase > 1 && !eyeP ? .35 : 0)), 3], g * 8); g++; });
    gl.blendFunc(gl.ONE, gl.ONE); draw(glowData, g); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); draw(parts.data, parts.N);
    gl.depthMask(true); gl.disableVertexAttribArray(3);
  }
  function drawOverlay(dt) {
    const x = overlay.getContext('2d'), w = overlay.width, h = overlay.height; x.clearRect(0, 0, w, h);
    for (let i = nums.length - 1; i >= 0; i--) { const n = nums[i]; n.t -= dt; if (n.t <= 0) { nums.splice(i, 1); continue; }
      x.textAlign = 'center'; x.lineJoin = 'round'; x.strokeStyle = '#2a1a20'; x.globalAlpha = Math.min(1, n.t * 3);
      if (n.banner) { const s = Math.round(w / 14); x.fillStyle = 'rgba(42,26,32,.82)'; x.fillRect(0, h * .08, w, s * 1.7); x.font = '900 ' + s + 'px system-ui,sans-serif'; x.fillStyle = '#ffd34d'; x.fillText(n.text, w / 2, h * .08 + s * 1.2); }
      else if (!ui.noNumbers || n.big) { n.y += dt * (n.big ? .8 : 3); const px = VP[0] * n.x + VP[4] * n.y + VP[8] * n.z + VP[12], py = VP[1] * n.x + VP[5] * n.y + VP[9] * n.z + VP[13], pw = VP[3] * n.x + VP[7] * n.y + VP[11] * n.z + VP[15];
        if (pw > 0) { const s = Math.round(h / (n.big ? 9 : 19)); x.font = '900 ' + s + 'px system-ui,sans-serif'; x.lineWidth = s / 5; const sx = (px / pw * .5 + .5) * w, sy = (.5 - py / pw * .5) * h; x.strokeText(n.text, sx, sy); x.fillStyle = n.c; x.fillText(n.text, sx, sy); } }
      x.globalAlpha = 1; }
    const u = Math.max(1, Math.round(w / 700)), by = h - 8 * u; x.fillStyle = 'rgba(255,255,255,.75)'; x.fillRect(8 * u, by - 34 * u, 124 * u, 34 * u);
    for (let i = 0; i < 120; i++) { const ms = fps.frames[(fps.i + i) % 120]; x.fillStyle = ms > 33 ? '#c2271f' : ms > 20 ? '#d98a12' : '#2f8f3a'; x.fillRect(10 * u + i * u, by - Math.min(32, ms) * u, u, Math.min(32, ms) * u); }
  }
  function resize() { const dpr = Math.min(G.devicePixelRatio || 1, ('ontouchstart' in G) ? 1.5 : 2) * fps.quality, w = Math.round(canvas.clientWidth * dpr), h = Math.round(canvas.clientHeight * dpr);
    if (w && h && (canvas.width !== w || canvas.height !== h)) { canvas.width = w; canvas.height = h; overlay.width = w; overlay.height = h; } }

  const DEMO = ['entrance', 'idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'phase2', 'phase3', 'enrage', 'stun', 'stunned', 'taunt', 'victory', 'death', 'respawn'];
  function tick(dt) {
    clock += dt; resize();
    if (!ui.paused) {
      const step = dt * ui.speed * spec.personality.speed;
      if (demo) { demo.t -= dt; if (demo.t <= 0) { demo.i = (demo.i + 1) % DEMO.length; const s = DEMO[demo.i]; setState(s, true); demo.t = Math.max(STATES[s].d, 2.2) + .4; } }
      ctrl.step(step); events(); parts.reduce = ui.reduce; parts.step(step);
      if (ring.on) { ring.t += step; if (ring.on === 2 && ring.t > .6 || ring.on === 1 && ring.t > 2.0) ring.on = 0; }
    }
    flash -= dt; cam.shake = Math.max(0, cam.shake - dt * 3); cam.punch = Math.max(0, cam.punch - dt * 5);
    if (ui.turntable && !drag) cam.yaw += dt * .12;
    audio.vol = clamp(36 / cam.dist, .5, 1.2); audio.pan = clamp(-Math.sin(cam.yaw) * .25, -1, 1); // farther camera, quieter boss
    pose(); if (!ui.paused) ambient(dt);
    render(null, false, ui.mode); drawOverlay(dt);
  }
  function loop(t) {
    if (dead) return; raf = requestAnimationFrame(loop);
    if (document.hidden) { lastT = 0; return; }
    const raw = lastT ? (t - lastT) / 1000 : 1 / 60; lastT = t;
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
    if (touches.size === 2) { const [a, b] = [...touches.values()], d = Math.hypot(a.clientX - b.clientX, a.clientY - b.clientY); if (pinch) cam.dist = clamp(cam.dist * pinch / d, 18, 80); pinch = d; return; }
    const dx = e.clientX - drag.x, dy = e.clientY - drag.y; drag.x = e.clientX; drag.y = e.clientY; drag.moved += Math.abs(dx) + Math.abs(dy); cam.yaw += dx * .008; cam.pitch = clamp(cam.pitch + dy * .006, -.05, 1.45); });
  const up = e => { touches.delete(e.pointerId); pinch = 0; if (drag && drag.moved < 6 && e.type === 'pointerup') { if (ctrl.state === 'death') setState('respawn'); else setState('hit'); } drag = null; };
  on(canvas, 'pointerup', up); on(canvas, 'pointercancel', up);
  on(canvas, 'wheel', e => { e.preventDefault(); cam.dist = clamp(cam.dist * (1 + e.deltaY * .001), 18, 80); }, { passive: false });
  const KEYS = ['idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'death', 'victory'];
  on(canvas, 'keydown', e => { if (e.key >= '1' && e.key <= '9') setState(KEYS[e.key - 1]); else if (e.key === ' ') { ui.paused = !ui.paused; e.preventDefault(); } else if (e.key === 'r') api.reset(); else if (e.key === 'm') audio.mute(!audio.muted); });
  on(document, 'visibilitychange', () => { if (document.hidden) audio.mute(true), api.autoMuted = true; else if (api.autoMuted) { audio.mute(false); api.autoMuted = false; } });

  /* ---------- pictures ---------- */
  const shot = (view, mode, floorOff) => { pose(); render(view, floorOff, mode); const c = document.createElement('canvas'); c.width = canvas.width; c.height = canvas.height; c.getContext('2d').drawImage(canvas, 0, 0); return c; };
  const viewOf = name => { const p = PRESETS[name]; return { yaw: p[0], pitch: p[1], dist: p[2], target: [0, 7, 0] }; };
  function thumb(size, mode) { const c = document.createElement('canvas'); c.width = c.height = size; const sw = canvas.width, sh = canvas.height, o = ui.outline; canvas.width = canvas.height = size * 4; ui.outline = mode !== 'silhouette';
    const s = shot(viewOf('Front'), mode || 'toon', true); canvas.width = sw; canvas.height = sh; ui.outline = o;
    const x = c.getContext('2d'); x.fillStyle = mode === 'silhouette' ? '#fff' : '#9fd8ff'; x.fillRect(0, 0, size, size); x.imageSmoothingQuality = 'high'; x.drawImage(s, 0, 0, size, size); return c; }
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
    reset() { demo = null; parts.clear(); nums.length = 0; ring.on = 0; ball = null; ctrl.phase = 1; ctrl.play('idle'); Object.assign(cam, { yaw: .45, pitch: .12, dist: 36 }); ui.explode = 0; ui.size = 1; ui.hidden = {}; ui.mode = 'toon'; ui.wire = false; ui.turntable = true; ui.paused = false; },
    randomPersonality() { const r = () => +(0.6 + Math.random() * .9).toFixed(2); Object.assign(spec.personality, { speed: r(), bounce: r(), anticipation: r(), overshoot: r() }); },
    screenshot: async () => { const o = ui.floor; const c = shot(null, ui.mode, true); ui.floor = o; return save(model.spec.id + '.png', await png(c)); },
    sheet: async () => save(model.spec.id + '_sheet.png', await png(contactSheet())),
    downloadGLB: async () => { if (!test.ok) return 'Download is blocked while a Spec check line fails'; const m = test.model, enc = new TextEncoder(), id = m.spec.id;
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
