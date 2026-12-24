window.MK_REVIEW = [
 {
  "title": "Run, numbers and three biggest deviations from the reference",
  "text": "Run A (body) and run B (details, animation, effects) were done in one pass.\n4948 of 5000 triangles, 61 parts, bounding box 12 x 14 x 12 studs. Fit stretch per axis 0.965 / 0.983 / 0.970.\n1. Surface detail: the reference has many rivets, panel lines and brass trim on legs and body. The model has flat colour plates and few rivets.\n2. Headdress: the reference has a soft rounded hood with fine stripes and long smooth lappets. Mine has wider stripes and stacked block lappets, and from the side the head is flatter.\n3. Wings: the reference has two layers of rimmed feathers on a clear jointed strut. Mine is one layer of flat blades and the strut is mostly hidden in the front view.\nTriangles per part: body:116 body_bands:48 body_rivets:32 neck:36 chest_gear:176 back_ring:80 wing_arm_L:152 wing_arm_R:152 front_leg_L:120 front_leg_R:120 hind_leg_L:100 hind_leg_R:100 tail_1:56 weak_core_1:36 weak_core_2:36 head_or_core:52 wing_gear_L:116 wing_feathers_L:112 wing_gear_R:116 wing_feathers_R:112 front_gear_L:124 front_paw_L:112 front_gear_R:124 front_paw_R:112 hind_gear_L:116 hind_paw_L:92 hind_gear_R:116 hind_paw_R:92 tail_2:56 clock_bezel:112 clock_face:52 clock_face_rage:52 clock_numbers:168 eye_ring_L:80 eye_L:44 eye_lid_L:12 brow_L:24 eye_ring_R:80 eye_R:44 eye_lid_R:12 brow_R:24 mouth:40 headdress:176 headdress_stripes:168 head_knob_L:116 pipe_L:72 head_knob_R:116 pipe_R:72 crown_ring:76 wing_tips_L:84 wing_tips_R:84 tail_bell:116 hand_minute:20 hand_hour:20 clock_hub:28 eye_pupil_L:48 eye_pupil_R:48 mouth_inner:32 teeth:24 weak_core_3:36 bell_clapper:56"
 },
 {
  "title": "Flaws found in renders and what was fixed",
  "text": "Fixed and rendered again:\n1. Wings looked like two flowers. Feathers now sit along the arm.\n2. Wings vanished in the side view. They sweep back now.\n3. The dark neck read as a hole. Copper and wider.\n4. Headdress was narrow at the bottom. It flares now.\n5. Eyes were small and looked like glasses. Bigger eyes, thinner rings.\n6. Clock hands crossed the eyes. Hub moved up, hands shorter.\n7. Torso was too slim for a heavy boss. Widened.\n8. Paws and tail bell sank up to 0.9 studs into the floor in attack, stomp and walk. Now 0.22 at most.\n9. Wings fell through the floor in death. They now spread out above it.\n10. Triangle count was 5532. Reduced to 4948.\n11. Chest gear and clock numbers used more triangles than the silhouette parts. Reduced.\nStill open:\n12. The minute hand covers part of the 12.\n13. Knee and shoulder joints read as plain rods from the front.\n14. The phase 3 wing blur of the reference is only small wind puffs."
 },
 {
  "title": "One sentence per state (judged from still frames and timing, please watch it move)",
  "text": "idle: slow breathing, clock hand ticks in steps, gears click round, tail bell swings, blinks.\nwalk: diagonal paw pairs with a delayed head bob and dust.\nalert: small hop, wings flare, eyes widen, drawn exclamation mark.\nattack: 1.3 s windup with racing hands and a growing chest core, then a light ball at the ground ring.\nattack2: rears on its haunches with wings up, then slams both paws.\nhit: white flash, knock back, squeezed face, shards and a number.\nstun: wobbling head with half closed eyes and hanging wings.\nstunned: lies down while the three cores swell.\ndeath: shakes, wings, legs, pipes and knobs fly apart, coins, then respawns.\nrespawn: spins and grows back with an overshoot.\nvictory: two hops with beating wings and confetti.\ntaunt: lifts one paw and rings the tail bell.\nentrance: wakes from a crouch, spreads the wings, chimes, name banner.\nphase2: pipes rise, wings open wider, more steam.\nphase3: the clock face turns cyan and the wings beat.\nenrage: fast shaking with spread wings and racing hands."
 },
 {
  "title": "What I am still unhappy about (worst first)",
  "text": "1. Much less surface detail than the reference.\n2. Feathers and headdress are blockier than the drawing.\n3. Overlapping parts have hidden faces inside; the brief asked for none.\n4. 61 parts, far more than the 12 to 18 figure parts in the brief, because every colour area is its own part.\n5. Crouching slides leg pieces into each other instead of bending a knee.\n6. Mouth shapes are only stretch and squash of one mouth.\n7. Sound is synthesised and was not checked by ear or for peak level.\n8. No roster view and no 2.5x boss scale toggle.\n9. Toon light, outline and particle effects are viewer only and are not in the GLB.\n10. Tested on a PC only, not on a phone, and the GLB is not imported into Studio yet."
 },
 {
  "title": "Next ideas",
  "text": "1. Second feather layer with a lighter rim, paid for by simpler paw toes.\n2. Smooth one piece lappets with painted stripes.\n3. Two bone front legs with a real knee.\n4. A sand hourglass attack in phase 3.\n5. Twelve hour marks that light up one by one as the attack timer."
 },
 {
  "title": "Recipe for the next character",
  "text": "1. Brief fields ID, DISPLAY_NAME, TYPE, TARGET SIZE go to SPEC id, name, type, size, budget (splice.py).\n2. Brief COLOUR SCRIPT and GLOW PARTS go to SPEC palette and glow (allowed glow list only).\n3. Brief PERSONALITY goes to SPEC personality and sound; SPEC seed changes the irregularities.\n4. Brief BODY PARTS go to the part calls in part_build.js and the lists PAIRED and REQUIRED.\n5. Brief ATTACK STYLE goes to STATES, CONDITION and the branches in part_pose.js."
 }
];

/* ClockworkSphinx engine, part 1: spec, geometry kit, builder, poses, GLB export, self test.
   No DOM here so the same code runs in Node (export) and in the page (viewer). */
(function (G) {
'use strict';

/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_ClockworkSphinx', name: 'ClockworkSphinx', type: 'BOSS', seed: 12,
  size: [12, 14, 12], guideSize: [12, 14, 12], budget: 5000, partCap: 700,
  glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { gold: 'EDB436', copper: 'BE6A2C', cream: 'F7E9BE', brown: '70401F', white: 'FFFAEC', tongue: 'FF7A1A', pupil: '2B1A12' },
  personality: { speed: .9, bounce: 1, anticipation: 1, overshoot: 1.25 },
  sound: { hum: 62, clonk: 190, whine: 175 }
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

/* ---------- extra geometry for the GridWarden ---------- */
const loftRings = (rings, n, e) => { const k = 2 / (e || 3); return rings.map(q => Array.from({ length: n }, (_, i) => { const a = (i + .5) / n * Math.PI * 2, c = Math.cos(a), s = Math.sin(a);
  return [Math.sign(c) * Math.pow(Math.abs(c), k) * q[1], q[0], Math.sign(s) * Math.pow(Math.abs(s), k) * q[2] + (q[3] || 0)]; })); };
// one loft surface split into colour panels: each colour is its own part, the two never overlap
function shell(rings, n, e, pick, caps) {
  const R = loftRings(rings, n, e), T = [];
  for (let r = 0; r < R.length - 1; r++) for (let i = 0; i < n; i++) { const j = (i + 1) % n;
    if (pick(r, i, Math.cos((i + .5) / n * Math.PI * 2), Math.sin((i + .5) / n * Math.PI * 2))) T.push([R[r][i], R[r + 1][i], R[r + 1][j]], [R[r][i], R[r + 1][j], R[r][j]]); }
  const A = R[0], B = R[R.length - 1];
  if (caps) for (let i = 1; i < n - 1; i++) T.push([A[0], A[i], A[i + 1]], [B[0], B[i + 1], B[i]]);
  return T;
}
const ballRings = (cy, rx, ry, rz, lat) => lat.map(d => { const a = d * Math.PI / 180; return [cy + Math.sin(a) * ry, Math.cos(a) * rx, Math.cos(a) * rz]; });
// smooth path through control points (Catmull-Rom), used for the plug hoses
function spline(P, n) { const out = []; for (let s = 0; s < n; s++) { const u = s / (n - 1) * (P.length - 1), i = Math.min(P.length - 2, Math.floor(u)), t = u - i;
  const a = P[Math.max(0, i - 1)], b = P[i], c = P[i + 1], d = P[Math.min(P.length - 1, i + 2)];
  out.push([0, 1, 2].map(k => .5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t * t * t))); } return out; }
// corrugated hose: the radius alternates ring by ring, which reads as segments without extra parts
function hose(path, r0, r1, n) {
  const T = [], rings = path.map((p, i) => { const d = norm(sub(path[Math.min(i + 1, path.length - 1)], path[Math.max(i - 1, 0)]));
    const u = norm(cross(d, Math.abs(d[2]) < .9 ? [0, 0, 1] : [1, 0, 0])), v = cross(d, u), r = i % 2 ? r1 : r0;
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * r), mul(v, Math.sin(a) * r))); }); });
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [path.length - 1, path.length - 2]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q]));
  return T;
}

/* ---------- extra geometry for the StormAdmiral ---------- */
// cylinder between two points (the base kit only has axis aligned ones)
function cylAB(a, b, r0, r1, n) {
  const d = norm(sub(b, a)), u = norm(cross(d, Math.abs(d[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), v = cross(d, u);
  const ring = (c, r) => Array.from({ length: n }, (_, i) => { const t = i / n * Math.PI * 2; return add(c, add(mul(u, Math.cos(t) * r), mul(v, Math.sin(t) * r))); });
  const A = ring(a, r0), B = ring(b, r1), T = [];
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...quad(A[i], A[j], B[j], B[i])); }
  for (let i = 1; i < n - 1; i++) { T.push([A[0], A[i], A[i + 1]]); T.push([B[0], B[i], B[i + 1]]); }
  return orient(T, mul(add(a, b), .5));
}
// flat polygon in XY pushed to depth d, centred on z. The outline must be visible from its centre point.
function prism(pts, d, z) {
  let area = 0; for (let i = 0; i < pts.length; i++) { const a = pts[i], b = pts[(i + 1) % pts.length]; area += a[0] * b[1] - b[0] * a[1]; }
  const P = area < 0 ? pts.slice().reverse() : pts, c = P.reduce((s, p) => [s[0] + p[0] / P.length, s[1] + p[1] / P.length], [0, 0]), T = [];
  const F = p => [p[0], p[1], z + d / 2], B = p => [p[0], p[1], z - d / 2];
  for (let i = 0; i < P.length; i++) { const a = P[i], b = P[(i + 1) % P.length];
    T.push([F(c), F(a), F(b)], [B(c), B(b), B(a)], [B(a), B(b), F(b)], [B(a), F(b), F(a)]); }
  return T;
}
// ring shaped outline drawn as one closed strip
const torus = (cx, cy, cz, rx, rz, r, n, m) => { const path = Array.from({ length: n + 1 }, (_, i) => { const a = i / n * Math.PI * 2; return [cx + Math.cos(a) * rx, cy, cz + Math.sin(a) * rz]; }); return tube(path, r, m); };
// ship hull along Z: stations = [z, half width, deck height, keel height]; pick chooses which strakes belong to a part
function hull(st, pick, caps) {
  const R = st.map(([z, w, t, b]) => { const h = t - b; return [[-w, t, z], [-w * .97, t - h * .42, z], [-w * .62, b + h * .12, z], [0, b, z], [w * .62, b + h * .12, z], [w * .97, t - h * .42, z], [w, t, z]]; });
  const T = [], mid = i => [0, (st[i][2] + st[i][3] + st[i + 1][2] + st[i + 1][3]) / 4, (st[i][0] + st[i + 1][0]) / 2];
  for (let i = 0; i < R.length - 1; i++) for (let k = 0; k < 7; k++) { if (!pick(k)) continue; const l = (k + 1) % 7;
    T.push(...orient(quad(R[i][k], R[i][l], R[i + 1][l], R[i + 1][k]), mid(i))); }
  if (caps) for (const [e, q] of [[0, 1], [R.length - 1, R.length - 2]]) for (let k = 1; k < 6; k++) T.push(...orient([[R[e][0], R[e][k], R[e][k + 1]]], R[q][3].map((v, i) => i === 1 ? (st[q][2] + st[q][3]) / 2 : v)));
  return T;
}

/* ---------- extra geometry for the ClockworkSphinx ---------- */
// loft along Z (a lion torso lies flat): rings = [z, half width, half height, centre y]
function shellZ(rings, n, e, pick, caps) {
  const k = 2 / (e || 3), T = [];
  const R = rings.map(([z, w, h, yc]) => Array.from({ length: n }, (_, i) => { const a = (i + .5) / n * Math.PI * 2, c = Math.cos(a), s = Math.sin(a);
    return [Math.sign(c) * Math.pow(Math.abs(c), k) * w, yc + Math.sign(s) * Math.pow(Math.abs(s), k) * h, z]; }));
  for (let r = 0; r < R.length - 1; r++) { const mid = [0, (rings[r][3] + rings[r + 1][3]) / 2, (rings[r][0] + rings[r + 1][0]) / 2];
    for (let i = 0; i < n; i++) { const j = (i + 1) % n; if (pick(r, i)) T.push(...orient(quad(R[r][i], R[r][j], R[r + 1][j], R[r + 1][i]), mid)); } }
  if (caps) for (const [e_, q] of [[0, 1], [R.length - 1, R.length - 2]]) for (let i = 1; i < n - 1; i++) T.push(...orient([[R[e_][0], R[e_][i], R[e_][i + 1]]], [0, rings[q][3], rings[q][0]]));
  return T;
}
// straight stroke in the XY plane, used for clock digits and tick marks
const stroke = (x0, y0, x1, y1, w, d, z) => { const dx = x1 - x0, dy = y1 - y0, L = Math.hypot(dx, dy);
  return box(w, L + w * .6, d).map(t => t.map(v => { const c = dy / L, s = -dx / L; return [v[0] * c - v[1] * s + (x0 + x1) / 2, v[0] * s + v[1] * c + (y0 + y1) / 2, v[2] + z]; })); };

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], side = [0, 0, X], faceX = [0, X, 0];
  const jit = () => (rand() - .5) * .05;

  /* ---- lion torso: gold plates with two copper bands ---- */
  const BR = [[-4.1, 1.35, 1.3, 5.45], [-3.55, 2.25, 1.95, 5.3], [-2.4, 2.4, 1.95, 5.05], [-.9, 2.05, 1.65, 4.75], [.6, 2.15, 1.7, 4.7], [2.0, 2.3, 1.85, 4.8], [2.9, 1.45, 1.25, 4.8]];
  P('body', null, C.gold, [0, 4.7, 1.4]).add(shellZ(BR, 12, 2.6, r => r !== 2 && r !== 4, true));
  P('body_bands', 'body', C.copper, [0, 4.8, -.4]).add(shellZ(BR, 12, 2.6, r => r === 2 || r === 4, false));
  const rv = P('body_rivets', 'body', C.cream, [0, 5, -1]);
  for (const s of [-1, 1]) for (const [z, x, y] of [[-3.0, 1.98, 5.9], [-1.6, 1.82, 5.6], [-.1, 1.72, 5.35], [1.4, 1.82, 5.45]]) rv.add(rivet([s * x, y + jit(), z], [s * .95, .3, 0], .17));
  P('neck', 'body', C.copper, [0, 6.3, -3.0]).add(cylAB([0, 5.9, -2.8], [0, 8.9, -3.7], 1.8, 1.45, 10));

  /* weak point 1: the chest core in its gear */
  P('chest_gear', 'body', C.copper, [0, 5.4, -4.15]).add(gear(1.3, 1.08, .45, 7), [0, 5.4, -4.28]).add(washer(.66, .9, .3, 8), [0, 5.4, -4.55]);
  P('weak_core_1', 'chest_gear', G_.core, [0, 5.4, -4.4], true).add(cyl(.7, .5, .45, 10), [0, 5.4, -4.66], front);

  /* weak point 2: the back core, tilted up so players behind and above see it */
  P('back_ring', 'body', C.copper, [0, 6.0, 2.3]).add(washer(.62, .98, .5, 10), [0, 6.0, 2.45], [-.6, 0, 0]);
  P('weak_core_2', 'back_ring', G_.core, [0, 6.0, 2.45], true).add(cyl(.66, .46, .5, 10), [0, 6.1, 2.6], [X - .6, 0, 0]);

  /* ---- head: clock case, face, numbers, hands ---- */
  const cy = 10.25, H = [0, 8.7, -4.0];
  P('head_or_core', 'neck', C.gold, H).add(cyl(2.2, 2.2, 1.2, 14), [0, cy, -4.95], front);
  P('clock_bezel', 'head_or_core', C.gold, [0, cy, -5.6]).add(washer(1.97, 2.28, .5, 14), [0, cy, -5.62]);
  P('clock_face', 'head_or_core', C.cream, [0, cy, -5.6]).add(cyl(1.94, 1.94, .25, 14), [0, cy, -5.65], front);
  // hidden inside the case; phase 3 slides it forward over the face
  P('clock_face_rage', 'head_or_core', G_.core, [0, cy, -5.55], true).add(cyl(1.86, 1.86, .16, 14), [0, cy, -5.55], front);
  // screen coordinates (sx to the viewer's right); the world x axis runs the other way for the front camera
  const nm = P('clock_numbers', 'head_or_core', C.brown, [0, cy, -5.8]);
  const L = (sx0, sy0, sx1, sy1) => nm.add(stroke(-sx0 * .94, cy + sy0 * .94, -sx1 * .94, cy + sy1 * .94, .15, .2, -5.86));
  L(-.19, 1.72, -.19, 1.27);                                                                       // 1
  L(.02, 1.72, .28, 1.72); L(.28, 1.72, .28, 1.52); L(.28, 1.52, .02, 1.3); L(.02, 1.3, .3, 1.3);  // 2
  L(1.55, -.45, 1.3, -.78); L(1.3, -.78, 1.72, -.78); L(1.55, -.5, 1.55, -.98);                    // 4
  for (const y of [-.45, -.72, -.99]) L(-1.64, y, -1.38, y); L(-1.64, -.45, -1.64, -.99); L(-1.38, -.45, -1.38, -.99); // 8
  for (const h of [6]) { const a = h / 12 * Math.PI * 2; L(Math.sin(a) * 1.6, Math.cos(a) * 1.6, Math.sin(a) * 1.76, Math.cos(a) * 1.76); }
  const hub = [0, cy + .66, -6.05];
  P('hand_minute', 'clock_face', C.brown, hub).add(prism([[-.1, hub[1] - .15], [.1, hub[1] - .15], [.08, hub[1] + .58], [0, hub[1] + .76], [-.08, hub[1] + .58]], .16, -6.02));
  P('hand_hour', 'clock_face', C.copper, hub).add(prism([[-.13, hub[1] - .1], [.13, hub[1] - .1], [.11, hub[1] + .34], [0, hub[1] + .52], [-.11, hub[1] + .34]], .16, -6.11), [0, 0, 0]);
  map.hand_hour.tris = place(map.hand_hour.tris.map(t => t.map(v => sub(v, hub))), hub, [0, 0, 1.05]); // resting at two o'clock
  P('clock_hub', 'clock_face', C.gold, hub).add(cyl(.2, .14, .28, 8), [hub[0], hub[1], -6.16], front);

  /* ---- friendly face on the clock ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .8, ey = cy - .04;
    P('eye_ring_' + n, 'head_or_core', C.copper, [ex, ey, -5.8]).add(washer(.51, .61, .22, 10), [ex, ey, -5.84]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, -5.85], true).add(cyl(.54, .48, .3, 12), [ex, ey, -5.87], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, -6.02]).add(cyl(.37, .31, .18, 10), [ex - s * .03, ey - .02, -6.05], front).add(box(.17, .17, .15), [ex + .13, ey + .13, -6.13]);
    P('eye_lid_' + n, 'head_or_core', C.cream, [ex, ey + .6, -6.15]).add(box(1.16, .16, .2), [ex, ey + .66, -6.14]);
    P('brow_' + n, 'head_or_core', C.brown, [ex, ey + .7, -5.9]).add(stroke(ex - .36, ey + .8 - s * .04, ex + .02, ey + .92, .17, .24, -5.92)).add(stroke(ex - .02, ey + .92, ex + .36, ey + .8 + s * .04, .17, .24, -5.92));
  }
  const my = cy - .72;
  P('mouth', 'head_or_core', C.pupil, [0, my, -5.85]).add(prism([[-.86, my + .12], [-.4, my + .02], [0, my], [.4, my + .02], [.86, my + .12], [.66, my - .38], [.34, my - .64], [0, my - .72], [-.34, my - .64], [-.66, my - .38]], .2, -5.83));
  P('mouth_inner', 'mouth', C.tongue, [0, my - .4, -5.95]).add(prism([[-.46, my - .34], [-.2, my - .26], [0, my - .3], [.2, my - .26], [.46, my - .34], [.24, my - .56], [0, my - .62], [-.24, my - .56]], .18, -5.9));
  P('teeth', 'mouth', C.white, [0, my, -5.95]).add(prism([[-.66, my + .02], [0, my - .08], [.66, my + .02], [.58, my - .16], [0, my - .22], [-.58, my - .16]], .18, -5.91));

  /* ---- striped pharaoh headdress around the case ---- */
  const HR = [[7.35, 3.05, .6, -4.15], [8.15, 3.12, .9, -4.05], [8.95, 3.1, 1.2, -3.95], [9.75, 3.0, 1.35, -3.95], [10.55, 2.84, 1.35, -3.95], [11.3, 2.6, 1.33, -4.0], [11.95, 2.2, 1.2, -4.05], [12.5, 1.6, .9, -4.1], [12.85, .6, .4, -4.15]];
  const back = (r, i, c, s) => s > .55;
  P('headdress', 'head_or_core', C.gold, [0, 9, -3.8]).add(shell(HR, 14, 2.5, (r, i, c, s) => back(r, i, c, s) ? i % 2 === 0 : r % 2 === 0, true));
  P('headdress_stripes', 'head_or_core', C.copper, [0, 9, -3.8]).add(shell(HR, 14, 2.5, (r, i, c, s) => back(r, i, c, s) ? i % 2 === 1 : r % 2 === 1, false));
  for (const s of [-1, 1]) for (let k = 0; k < 4; k++) { const y = 7.95 - k * .5, x = s * (2.3 - k * .08), w = 1.3 - k * .1;
    map[k % 2 ? 'headdress_stripes' : 'headdress'].add(box(w, .55, .55), [x, y, -4.75 - k * .05]); }
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('head_knob_' + n, 'head_or_core', C.gold, [s * 2.62, cy, -5.0]).add(cyl(.56, .56, .6, 10), [s * 2.62, cy, -5.1], front).add(gear(.44, .3, .24, 5), [s * 2.62, cy, -5.46]);
    /* steam pipes */
    P('pipe_' + n, 'head_or_core', C.copper, [s * 1.1, 12.4, -4.1]).add(tube([[s * 1.05, 12.2, -4.1], [s * 1.16, 13.0, -4.1], [s * 1.34, 13.5, -4.1], [s * 1.66, 13.74, -4.1]], .24, 6)).add(cylAB([s * 1.58, 13.7, -4.1], [s * 2.0, 13.92, -4.1], .34, .36, 8));
  }

  /* weak point 3: the crown lamp */
  P('crown_ring', 'head_or_core', C.gold, [0, 12.4, -5.1]).add(washer(.4, .68, .5, 8), [0, 12.74, -5.3]).add(box(.5, .5, .7), [0, 12.2, -5.0]);
  P('weak_core_3', 'crown_ring', G_.core, [0, 12.74, -5.3], true).add(cyl(.45, .3, .45, 10), [0, 12.74, -5.5], front);

  /* ---- clockwork wings: feathers fan out along the whole arm and sweep back ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', root = [s * 2.1, 6.9, -2.3], el = [s * 3.55, 10.2, -2.3];
    P('wing_arm_' + n, 'body', C.copper, root).add(cylAB(root, [el[0], el[1] - .1, -2.45], .34, .28, 6)).add(cylAB([root[0] + s * .6, root[1] - .4, -2.3], [el[0] + s * .3, el[1] - .6, -2.3], .2, .18, 6)).add(gear(.8, .6, .4, 7), [root[0] + s * .25, root[1] + .25, -2.55]);
    P('wing_gear_' + n, 'wing_arm_' + n, C.gold, el).add(gear(.72, .52, .34, 6), [el[0], el[1], -2.72]).add(cyl(.24, .17, .2, 6), [el[0], el[1], -2.96], front);
    const gold = P('wing_feathers_' + n, 'wing_arm_' + n, C.gold, el), dark = P('wing_tips_' + n, 'wing_feathers_' + n, C.copper, el);
    [[1.0, 50, 2.4], [.9, 33, 3.0], [.76, 17, 3.15], [.62, 2, 3.0], [.48, -13, 2.7], [.34, -28, 2.3], [.2, -44, 1.9]].forEach(([at, deg, len_], i) => {
      const a = deg * Math.PI / 180, u = [s * Math.cos(a), Math.sin(a)], v = [-Math.sin(a) * s, Math.cos(a)], L_ = len_ + jit(), o = [root[0] + (el[0] - root[0]) * at, root[1] + (el[1] - root[1]) * at];
      const pt = (d, w) => [o[0] + u[0] * d + v[0] * w, o[1] + u[1] * d + v[1] * w];
      (i % 2 ? dark : gold).add(prism([pt(0, -.24), pt(L_ * .7, -.45), pt(L_ * .93, -.32), pt(L_, 0), pt(L_ * .93, .32), pt(L_ * .7, .45), pt(0, .24)], .22, -2.2 + i * .07));
    });
    for (const q of [map['wing_arm_' + n], map['wing_gear_' + n], gold, dark]) { const sweep = v => [v[0], v[1], v[2] + .55 * Math.max(0, Math.abs(v[0]) - 2.5)]; q.tris = q.tris.map(t => t.map(sweep)); q.pivot = sweep(q.pivot); }
  }

  /* ---- front legs: shoulder gear, piston, chunky paw ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', sh = [s * 1.85, 4.8, -3.0];
    P('front_leg_' + n, 'body', C.gold, sh).add(cyl(.95, .95, .8, 10), [s * 2.08, 4.8, -3.0], side)
      .add(cylAB([s * 2.15, 4.6, -3.05], [s * 2.2, 3.0, -3.45], .55, .5, 8)).add(loft([[1.05, .68, .66, -3.55], [2.2, .76, .76, -3.55], [2.85, .66, .66, -3.5]], 10, 2.6), [s * 2.2, 0, 0]);
    P('front_gear_' + n, 'front_leg_' + n, C.copper, [s * 2.55, 4.8, -3.0]).add(gear(.68, .5, .3, 6), [s * 2.6, 4.8, -3.0], faceX).add(cyl(.6, .6, .8, 8), [s * 2.2, 2.95, -3.5], side);
    const paw = P('front_paw_' + n, 'front_leg_' + n, C.gold, [s * 2.2, 1.15, -3.7]);
    paw.add(loft([[0, 1.0, 1.15, -3.95], [.55, 1.05, 1.2, -3.95], [1.05, .85, .9, -3.8], [1.3, .55, .6, -3.65]], 10, 2.8), [s * 2.2, 0, 0]);
    for (const k of [-1, 0, 1]) paw.add(box(.55, .55, .5), [s * 2.2 + k * .62, .3, -5.05]);
  }

  /* ---- hind legs: big haunch, bent shin, paw ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 2.0, 4.5, 1.5];
    P('hind_leg_' + n, 'body', C.gold, hip).add(cyl(1.4, 1.4, .9, 12), [s * 2.2, 4.3, 1.5], side)
      .add(cylAB([s * 2.3, 3.7, 1.6], [s * 2.35, 2.25, 2.65], .66, .55, 8)).add(cylAB([s * 2.35, 2.3, 2.62], [s * 2.35, .9, 1.55], .52, .6, 8));
    P('hind_gear_' + n, 'hind_leg_' + n, C.copper, [s * 2.75, 4.3, 1.5]).add(gear(1.0, .76, .32, 6), [s * 2.74, 4.3, 1.5], faceX).add(cyl(.62, .62, .9, 6), [s * 2.35, 2.25, 2.66], side);
    const paw = P('hind_paw_' + n, 'hind_leg_' + n, C.gold, [s * 2.35, 1.05, 1.55]);
    paw.add(loft([[0, .9, 1.1, 1.25], [.55, .95, 1.15, 1.25], [1.1, .7, .8, 1.4]], 10, 2.8), [s * 2.35, 0, 0]);
    for (const k of [-1, 0, 1]) paw.add(box(.5, .5, .45), [s * 2.35 + k * .56, .28, .2]);
  }

  /* ---- tail with bell ---- */
  P('tail_1', 'body', C.copper, [0, 4.9, 2.8]).add(cylAB([0, 4.9, 2.8], [0, 4.35, 4.2], .38, .3, 8)).add(cyl(.5, .5, .6, 8), [0, 4.35, 4.2], side);
  P('tail_2', 'tail_1', C.gold, [0, 4.35, 4.2]).add(cylAB([0, 4.35, 4.2], [0, 2.95, 5.05], .3, .26, 8)).add(cyl(.42, .42, .56, 8), [0, 2.95, 5.05], side);
  P('tail_bell', 'tail_2', C.gold, [0, 2.95, 5.05]).add(cylAB([0, 2.95, 5.05], [0, 2.4, 5.15], .2, .2, 6))
    .add(loft([[1.05, .92, .92, 5.15], [1.3, .86, .86, 5.15], [1.55, .62, .62, 5.15], [2.25, .54, .54, 5.15], [2.55, .28, .28, 5.15]], 10, 2));
  P('bell_clapper', 'tail_bell', C.brown, [0, 1.3, 5.15]).add(shell(ballRings(.9, .3, .3, .3, [-55, 0, 55]), 8, 2, () => true, true).map(t => t.map(v => [v[0], v[1], v[2] + 5.15]))).add(box(.18, .4, .18), [0, 1.15, 5.15]);

  // parents before children, because the exporter links each node to one that already exists
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));

  /* fit: the box of the brief exactly; the small per axis stretch is reported in the manifest */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = [0, 1, 2].map(i => spec.size[i] / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k, offset: off };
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
const CONDITION = { phase2: { open: .55 }, phase3: { open: 1 } };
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
  // the torso sinks while legs and paws take the difference back, so the paws stay on the ground
  const crouch = c => { M('body', 0, -c, 0); both(n => { for (const l of ['front', 'hind']) { M(l + '_leg_' + n, 0, c * .5, 0); M(l + '_paw_' + n, 0, c * .5, 0); } }); M('tail_1', 0, c * .7, 0); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  // wing: raise is positive upwards on both sides; fan spreads the feathers
  const wings = (raise, sweep, fan) => both((n, s) => { R('wing_arm_' + n, 0, s * (sweep || 0), s * raise); R('wing_feathers_' + n, 0, 0, s * (fan || 0)); R('wing_tips_' + n, 0, 0, s * (fan || 0) * .6); });
  const tail = (x, y) => { R('tail_1', -x, y * .5, 0); R('tail_2', x * -.8, y * .7, 0); R('tail_bell', x * .6, y * .5, y * .9); R('bell_clapper', 0, 0, -y * 1.6); };
  const tick = x => { const n = Math.floor(x), f = sm(0, .28, x - n); return n + f; }; // clock hands move in steps
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = proud frown, negative = raised
  let lid = 0, brow = 0, look = [0, 0], open = 0, minute = 0, hour = 0, grin = 1, gape = 1, gearSpin = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .008 * b * bo, 1 + .02 * (b * .5 + .5) * bo, 1);
    M(head, 0, .1 * Math.sin(u * W - .9) * bo, 0); R(head, .02 * Math.sin(u * W - 1), .1 * Math.sin(u * W), .025 * Math.sin(u * W * 2 - .4));
    wings(.07 * Math.sin(u * W - .5) * bo, .05 * Math.sin(u * W), .04 * Math.sin(u * W - 1.3));
    tail(.05 * Math.sin(u * W * 2), .22 * Math.sin(u * W - .8));
    minute = -W / 60 * tick(T) * 0 + W * tick(T) / 4; hour = W * u * 0;
    gearSpin = W * tick(T * 2) / 24;
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.07 * Math.sin(u * W), .03 * Math.sin(u * W * 2)];
    cores(1 + .07 * Math.sin(u * W * 2));
  } else if (state === 'walk') { // slow proud prowl: diagonal pairs, head lags the body
    const step = Math.abs(Math.cos(u * W));
    both((n, s) => { for (const [l, off] of [['front', s > 0 ? Math.PI : 0], ['hind', s > 0 ? 0 : Math.PI]]) { const ph = u * W + off, sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R(l + '_leg_' + n, .24 * sw); M(l + '_leg_' + n, 0, .5 * lift, 0); R(l + '_paw_' + n, -.24 * sw + .2 * lift); } });
    M('body', Math.sin(u * W) * .18, (step - .7) * .3 * bo, 0); both(n => { M('front_leg_' + n, 0, .21 * bo * (1 - step), 0); M('hind_leg_' + n, 0, .21 * bo * (1 - step), 0); }); R('body', 0, Math.sin(u * W) * .045, -Math.sin(u * W) * .035);
    M(head, 0, .18 * Math.abs(Math.sin(u * W - .7)), 0); R(head, .03, -Math.sin(u * W - .5) * .08, Math.sin(u * W - .5) * .05);
    wings(.1 * Math.sin(u * W * 2 - 1.2) * bo, .08, .05 * Math.sin(u * W * 2 - 2));
    tail(.08 * Math.sin(u * W * 2 - 1), .34 * Math.sin(u * W - 1.2));
    minute = W * tick(T / S.d * 8) / 8; gearSpin = W * u;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    crouch(j * .5 * an); M(ROOT, 0, h * .8 * bo, 0); M(head, 0, .4 * h * ov, 0); R(head, .1 * h);
    wings(.55 * h * ov, -.1 * h, .25 * h); tail(.5 * h, .2 * h);
    both(n => Sc('eye_' + n, 1 + .2 * h, 1 + .2 * h, 1));
    minute = W * 2 * sm(.2, .9, T); lid = -.5 * h; brow = -h; grin = 1 - .45 * h; gape = 1 + .8 * h; cores(1 + .3 * h);
  } else if (state === 'attack') { // chime beam: hands race, chest core charges, then fires
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.3, 1.42, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.8, 2.8, T));
    crouch(.75 * wind); R('body', .1 * wind * an - .07 * shot * ov, 0, 0); M('body', 0, 0, .5 * wind - .6 * shot * ov);
    R(head, .14 * wind - .2 * shot, 0, 0); M(head, 0, 0, .25 * wind - .45 * shot);
    wings(.45 * wind - .35 * shot * ov, .18 * wind - .25 * shot, .15 * shot); tail(.4 * wind, .15 * Math.sin(T * 14) * wind);
    Sc('weak_core_1', 1 + .45 * wind, 1 + .45 * wind, 1 + .45 * wind); Sc('chest_gear', 1 + .14 * wind, 1 + .14 * wind, 1);
    gearSpin = W * 2 * sm(0, 1.35, T); minute = W * 5 * sm(0, 1.3, T * 1); hour = W * sm(0, 1.3, T);
    lid = .34 * wind; brow = Math.max(wind, shot); grin = 1 + .1 * shot; gape = 1 - .5 * wind + .7 * shot;
  } else if (state === 'attack2') { // midnight stomp: rear up on the haunches, slam both paws
    const up = sm(.1, 1.1, T) * (1 - sm(1.25, 1.45, T)), slam = sm(1.25, 1.45, T) * (1 - sm(1.95, 3.0, T));
    crouch(.3 * bump(0, .25, .6, T) * an + .9 * slam);
    R('body', .5 * up - .12 * slam * ov, 0, 0); M('body', 0, .5 * up, 0);
    both((n, s) => { R('front_leg_' + n, -.75 * up, 0, s * .12 * up); R('front_paw_' + n, .5 * up); R('hind_leg_' + n, -.5 * up); });
    R(head, -.3 * up - .12 * slam, 0, 0); wings(.7 * up - .5 * slam * ov, 0, .25 * up); tail(.5 * up, 0);
    minute = W * 2 * sm(0, 1.45, T); gearSpin = W * 3 * sm(0, 2.0, T); cores(1 + .3 * up);
    lid = .3 * slam; brow = up + slam; gape = 1 + .7 * up - .6 * slam; open = .3 * up;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .14, 0, k * .5); R('body', k * .09, 0, j * .05); Sc('body', 1 + j * .05, 1 - j * .06, 1 + j * .05);
    R(head, k * .22 * ov, 0, j * .16); Sc(head, 1 + j * .06, 1 - j * .07, 1);
    wings(.4 * k + .2 * j, 0, .2 * j); tail(.5 * k, .5 * j);
    lid = k; brow = -.7 * k; grin = 1 - .5 * k; gape = 1 - .5 * k; minute = -W * .5 * k; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .08 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .02 * Math.cos(u * W), 0, .05 * Math.sin(u * W));
    wings(-.3 + .08 * Math.sin(u * W * 2), 0, -.12); tail(.05, .12 * Math.sin(u * W));
    minute = W * u; hour = -W * u; lid = .55; look = [.11 * Math.cos(u * W * 2), .09 * Math.sin(u * W * 2)]; brow = -.5; grin = .7;
  } else if (state === 'stunned') { // downed: lies on its belly, weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    crouch(1.45 * k); R(head, -.22 * k, 0, .18 * Math.sin(T * 3) * k); M(head, 0, -.3 * k, -.2 * k);
    wings(-.75 * k, -.1 * k, -.2 * k); tail(.08 * k, .1 * Math.sin(T * 3) * k);
    minute = -W * sm(0, 2.8, T); lid = .72 * k; brow = -.7 * k; grin = 1 - .4 * k; gape = 1 - .4 * k; cores(1 + (.4 + .14 * Math.sin(T * 8)) * k); open = .3 * k;
  } else if (state === 'death') { // wind down, shake, then the clockwork pops apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .16 * shake, -2.4 * f + bnc * .6, 0); Sc('body', 1 + .1 * shake, 1 + .09 * shake, 1 + .08 * shake);
    M(head, 0, 1.6 * bump(1.2, 1.55, 2.3, T) - .6 * f, -.8 * f); R(head, -.25 * f, .3 * f, .35 * f);
    both((n, s) => { M('wing_arm_' + n, s * 2.6 * f, 2.2 * bump(1.2, 1.55, 2.3, T) - 2.6 * sm(1.6, 2.3, T) + bnc, .8 * f); R('wing_arm_' + n, 0, 0, -s * .9 * f);
      for (const l of ['front', 'hind']) { M(l + '_leg_' + n, s * 1.1 * f, 2.0 * f - bnc * .5, 0); R(l + '_leg_' + n, 0, 0, s * .7 * f); }
      M('pipe_' + n, s * .8 * f, 1.5 * bump(1.2, 1.5, 2.2, T), 0); R('pipe_' + n, 0, 0, -s * 1.3 * f); M('head_knob_' + n, s * 1.6 * f, 0, 0); });
    tail(-.7 * f, .5 * shake); lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); gape = 1 + .6 * shake; minute = W * 6 * sm(0, 1.6, T); hour = W * 2 * sm(0, 1.6, T); gearSpin = W * 2 * sm(.3, 1.6, T); cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0);
    wings(.9 * bump(.9, 1.35, 2.0, T), 0, .25 * bump(1.0, 1.4, 1.9, T)); minute = -W * 3 * (1 - sm(.2, 1.6, T));
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    crouch(.6 * dip * an); M(ROOT, 0, h * 1.1 * bo, 0); R(head, .1 * up, 0, .16 * Math.sin(T * 6) * up);
    wings(.45 * up + .35 * Math.sin(T * 12) * up, 0, .2 * up); tail(.6 * up, .7 * Math.sin(T * 9) * up);
    minute = W * 4 * sm(.3, 2.6, T); gearSpin = W * 3 * sm(.3, 2.6, T); lid = .42 * up; brow = -.6 * up; gape = 1 + .7 * up; grin = 1 + .12 * up;
  } else if (state === 'taunt') { // signature gesture: lift a paw and ring the tail bell
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), ring = Math.sin(T * 13) * sm(.7, 1.0, T) * (1 - sm(2.0, 2.4, T));
    R('front_leg_R', -.95 * k, 0, .12 * k); R('front_paw_R', .7 * k + .15 * ring); R('body', .05 * k); R(head, .04 * k, -.16 * k, .1 * k);
    wings(.2 * k, 0, .12 * k); R('tail_1', .9 * k, 0, 0); R('tail_2', .5 * k, 0, 0); R('tail_bell', -.5 * k, 0, .6 * ring); R('bell_clapper', 0, 0, -1.0 * ring);
    minute = W * sm(.5, 2.0, T); hour = W / 12 * sm(1.7, 1.9, T) * (1 - sm(2.0, 2.4, T)); lid = .4 * k; grin = 1 + .12 * k; cores(1 + .15 * Math.abs(ring));
  } else if (state === 'entrance') { // wakes up: lying asleep, winds up, spreads wings, chimes
    const rise = sm(.3, 1.7, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    crouch(1.5 * (1 - rise)); R(head, -.3 * (1 - rise) + .18 * roar + sh * .02, 0, 0); M(head, 0, -.4 * (1 - rise) + .3 * roar, 0);
    wings(-.8 * (1 - rise) + .7 * roar * ov, 0, -.2 * (1 - rise) + .28 * roar + .05 * sh); tail(.4 * roar, .3 * sh);
    M('body', sh * .06, 0, 0); lid = 1 - sm(1.2, 1.7, T); brow = roar; gape = 1 + .9 * roar; minute = W * 4 * sm(.2, 1.9, T); gearSpin = W * 2 * sm(.3, 2.0, T); cores(1 + .4 * roar);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    crouch(.5 * bump(0, .4, .9, T)); R('body', .08 * k, sh * .03, 0); R(head, .12 * k, sh * .06, 0); M(head, 0, .25 * k, 0);
    wings(.65 * k + .08 * sh, 0, .28 * k); tail(.4 * k, .4 * sh);
    lid = state === 'enrage' ? .38 * k : -.3 * k; brow = k; gape = 1 + .7 * k; minute = W * 4 * sm(.2, S.d - .2, T); hour = -W * 2 * sm(.2, S.d - .2, T); gearSpin = W * 2 * sm(.2, S.d - .2, T); open = .2 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), o = c.open * f, full = sm(.6, 1, o);
    open += o;
    // phase 2: pipes rise and the wings open; phase 3: the clock face turns into the glowing rage face
    both((n, s) => { M('pipe_' + n, s * .12 * o, .35 * o, 0); R('wing_arm_' + n, 0, 0, s * .16 * o); R('wing_feathers_' + n, 0, 0, s * .1 * o); Sc('wing_feathers_' + n, 1 + .1 * o, 1 + .1 * o, 1); Sc('head_knob_' + n, 1 + .18 * o, 1 + .18 * o, 1); });
    M('clock_face_rage', 0, 0, -.21 * full);
    if (S.loop && full > 0) both((n, s) => R('wing_arm_' + n, 0, 0, s * .12 * full * Math.sin(u * W * 5)));
    if (S.loop) gearSpin += u * W * (o > .8 ? 2 : 1);
  }
  R('hand_minute', 0, 0, minute); R('hand_hour', 0, 0, hour);
  R('chest_gear', 0, 0, gearSpin);
  both((n, s) => { R('wing_gear_' + n, 0, 0, s * gearSpin); R('front_gear_' + n, gearSpin, 0, 0); R('hind_gear_' + n, -gearSpin, 0, 0); R('head_knob_' + n, 0, 0, -s * gearSpin); });
  // the weak points push out so they read as "open"
  M('weak_core_1', 0, 0, -.22 * open); M('chest_gear', 0, 0, -.08 * open); M('weak_core_2', 0, .1 * open, .14 * open); M('weak_core_3', 0, 0, -.18 * open);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.52 * Math.max(0, lid) - .08 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 3.0, 1);
    M('brow_' + n, 0, -.1 * brow, 0); R('brow_' + n, 0, 0, s * .26 * brow);
    M('eye_pupil_' + n, look[0], look[1], 0);
  });
  Sc('mouth', grin, gape, 1);
  // a torso that pitches forwards lifts the front legs by the same amount
  if (state !== 'death' && P.body && P.body.r[0] < 0) both(n => M('front_leg_' + n, 0, -P.body.r[0] * 4.6, 0));
  // hind hips cancel the lean of the torso so the back paws never slide into the floor
  if (state !== 'death' && P.body) both(n => { R('hind_leg_' + n, -P.body.r[0], 0, -P.body.r[2]); if (state !== 'attack2') R('front_leg_' + n, -P.body.r[0], 0, -P.body.r[2]); });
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
const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eye_lid', 'brow', 'head_knob', 'pipe', 'wing_arm', 'wing_gear', 'wing_feathers', 'wing_tips', 'front_leg', 'front_gear', 'front_paw', 'hind_leg', 'hind_gear', 'hind_paw'];
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'clock_face', 'clock_face_rage', 'clock_numbers', 'hand_hour', 'hand_minute', 'mouth', 'mouth_inner', 'teeth', 'headdress', 'headdress_stripes', 'chest_gear', 'tail_1', 'tail_2', 'tail_bell'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
const NEEDCLIPS = ['idle', 'walk', 'alert', 'attack', 'attack1', 'attack2', 'hit', 'stun', 'death', 'victory', 'respawn', 'phase2', 'phase3', 'enrage', 'stunned', 'entrance', 'taunt'];
const DECOR = /rivets|bands|numbers|hand_|gear|hub|clapper|teeth|mouth|lid|brow|ring/;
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
  T('Front faces -Z', J.nodes[0].extras.front === '-Z' && eye[2] < -.5, 'left eye at z ' + eye[2].toFixed(2));
  T('Pivot at or near the joint', !pivotBad.length, pivotBad.join(' ') || 'every pivot touches its part');
  T('Triangle total within budget', tri <= spec.budget, tri + ' of ' + spec.budget);
  T('Triangles per part', biggest[1] <= spec.partCap, 'largest is ' + biggest[0] + ' with ' + biggest[1] + ', cap ' + spec.partCap);
  const big = model.parts.filter(p => DECOR.test(p.name) && p.triCount > Math.max(...['body', 'headdress', 'headdress_stripes', 'wing_feathers_L'].map(n => model.map[n].triCount)));
  T('Decor cheaper than the silhouette parts', !big.length, big.map(p => p.name).join(' ') || 'largest silhouette part has ' + Math.max(...['body', 'headdress', 'headdress_stripes', 'wing_feathers_L'].map(n => model.map[n].triCount)));
  T('Indexed triangles', indexed, 'all parts use index buffers');
  T('One material per part', oneMat && J.materials.length === meshNodes.length, J.materials.length + ' materials');
  T('White base colour and COLOR_0', J.materials.every(m => m.pbrMetallicRoughness.baseColorFactor.join() === '1,1,1,1') && J.meshes.every(m => m.primitives[0].attributes.COLOR_0 !== undefined), 'vertex colours carry the paint');
  T('Every part at least 0.15 studs thick', !thin.length, thin.join(', ') || 'ok');
  T('Glow hex from allowed list', meshNodes.every(n => !n.extras.glow || HEXES.includes(n.extras.colour.slice(1))), meshNodes.filter(n => n.extras.glow).map(n => n.extras.part).join(' '));
  T('No NaN, no degenerate triangles', !nan && !model.parts.some(p => p.degenerate), 'NaN ' + nan + ', dropped ' + model.parts.reduce((s, p) => s + p.degenerate, 0));
  let sym = 0, pairs = 0; const cx = model.map.body.pivot[0]; for (const n of PAIRED) { const p = model.map[n + '_L'], q = model.map[n + '_R']; if (!p || !q) continue; pairs++;
    sym = Math.max(sym, Math.abs(p.bounds.min[0] + q.bounds.max[0] - 2 * cx), Math.abs(p.bounds.max[0] + q.bounds.min[0] - 2 * cx), Math.abs(p.bounds.min[1] - q.bounds.min[1]) * (/paw/.test(n) ? 1 : 0)); }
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
    animations: Object.entries(STATES).map(([state, s]) => { const names = new Set(); for (let f = 0; f <= 16; f++) { const ps = pose(state, s.d * f / 16.5, S.personality); for (const [n, v] of Object.entries(ps)) if (n !== S.id && model.map[n] && (v.r.some(x => Math.abs(x) > .01) || v.t.some(x => Math.abs(x) > .02) || v.s.some(x => Math.abs(x - 1) > .005))) names.add(n); }
      return { state, duration_s: s.d, loop: !!s.loop, windup_s: s.w, action_s: s.a, recovery_s: s.r, moving_parts: [...names] }; }) };
}

G.MKModel = { SPEC, STATES, CONDITION, ROOT, build, pose, glb, parse, selfTest, manifest, gameName, restT, rng, hex2 };
})(typeof window !== 'undefined' ? window : globalThis);

/* ClockworkSphinx engine, part 2: renderer, state machine, VFX, audio, camera, app API. */
(function (G) {
'use strict';
const M = G.MKModel, STATES = M.STATES, ROOT = M.ROOT;
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const srgb = h => M.hex2(h);
const PALETTES = { Original: {}, Ember: { gold: 'E0662C', copper: '8C2F24', cream: 'FFD9B0', brown: '4A1E1A' },
  Frost: { gold: 'B9D2E8', copper: '4F7CB0', cream: 'F2FAFF', brown: '27466B' },
  Jade: { gold: '63BC7C', copper: '2F7A68', cream: 'EAF7D0', brown: '1F4A3C' } };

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
        if (ch >= 3 && ch < 6) { d = Math.abs(Math.atan2(Math.sin(d), Math.cos(d))); if (!/hand_|gear|wing|knob|clapper/.test(c.names[(j / 9) | 0]) && d > maxR) { maxR = d; worst = c.names[(j / 9) | 0] + ' in ' + s; } }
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
    splash: p => { noise(.5, .35, 1400); tone(220 * p, 'sine', .3, .2, 70); },
    thunder: p => { noise(.9, .4, 420); tone(60 * p, 'sawtooth', .8, .22, 34); },
    tick: p => { tone(1700 * p, 'square', .03, .06); tone(900 * p, 'square', .03, .04, null, .02); },
    chime: p => [392, 494, 587].forEach((f, i) => { tone(f * p, 'sine', .9, .2, null, i * .16); tone(f * 2.76 * p, 'sine', .35, .05, null, i * .16); }),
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
const KINDS = { smoke: { c: [.95, .96, 1], sh: 0, g: -1.2, life: 1.3, size: .7 }, spark: { c: [1, .9, .35], sh: 1, g: 9, life: .55, size: .45 },
  star: { c: [1, 1, .85], sh: 1, g: 0, life: .55, size: 1.1 }, shard: { c: [.95, .72, .22], sh: 2, g: 16, life: 1.6, size: .6, bounce: .45 },
  coin: { c: [1, .8, .15], sh: 0, g: 16, life: 2.0, size: .55, bounce: .6 }, confetti: { c: null, sh: 2, g: 3.5, life: 2.4, size: .42 },
  charge: { c: [.5, .9, 1], sh: 0, g: 0, life: .5, size: .35 }, dust: { c: [.86, .8, .68], sh: 0, g: -.4, life: .7, size: 1.0 },
  ball: { c: [.55, .95, 1], sh: 0, g: 10, life: .62, size: 3.0 },
  water: { c: [.55, .86, 1], sh: 0, g: 13, life: .8, size: .75, bounce: .2 }, wind: { c: [.9, .98, 1], sh: 3, g: -.2, life: .8, size: 1.3 } };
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
    shoot(x, y, z, vx, vy, vz) { const b = names.indexOf('ball') * 24, i = b + (head.ball++ % 24); d.set([x, y, z, .55, .95, 1, 0, 0], i * 8); vel.set([vx, vy, vz], i * 3); life[i] = KINDS.ball.life; },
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
  const cam = { yaw: .45, pitch: .12, dist: 40, target: [0, 7, 0], shake: 0, punch: 0 };
  const PRESETS = { Front: [0, .06, 38], Side: [-Math.PI / 2, .06, 38], Back: [Math.PI, .06, 38], 'Three quarter': [.62, .14, 39], Top: [0, 1.45, 40], 'Game camera': [Math.PI - .3, .52, 50] };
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
    if (s === 'alert') { audio.play('alert'); nums.push({ x: 0, y: 15.2, z: -2, t: 1.2, text: '!', c: '#ff7a1a', big: 1 }); }
    if (s === 'victory') { audio.play('jingle'); parts.emit('confetti', 0, 15, -1.5, 8, 24); }
    if (s === 'attack') { audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -13; }
    if (s === 'attack2') { audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -5; }
    if (s === 'entrance') { audio.play('whine'); nums.push({ banner: 1, t: 3.6, text: model.spec.name.toUpperCase() }); }
    if (s === 'hit') doHit(); if (s === 'respawn') parts.clear();
    if (s === 'phase2' || s === 'phase3' || s === 'enrage') audio.play('roar');
  }
  function doHit() { flash = ui.reduce ? 0 : .085; cam.punch = ui.reduce ? 0 : 1; audio.play('clonk');
    const p = posOf('weak_core_1'); parts.emit('spark', p[0], p[1], p[2] - .6, 9, 16); parts.emit('star', p[0], p[1], p[2] - .8, 3, 3); parts.emit('shard', p[0], p[1], p[2] - .5, 6, 8);
    nums.push({ x: p[0] + (hitCount % 3 - 1) * 1.6, y: p[1] + 1.6, z: p[2] - 1, t: 1, text: String(120 + (hitCount * 37) % 80), c: '#fff' }); hitCount++; if (nums.length > 8) nums.shift(); }

  /* events that depend on animation time: footsteps, ticks, impacts, bursts */
  function burst(z, r, n) { for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; parts.emit('dust', Math.cos(a) * r, .35, z + Math.sin(a) * r, 5, 1); } }
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.65) || at(1.95))) { audio.play('step'); for (const n of at(.65) ? ['front_paw_L', 'hind_paw_R'] : ['front_paw_R', 'hind_paw_L']) { const f = posOf(n); parts.emit('dust', f[0], .3, f[2] - 1, 5, 6); } if (!ui.reduce) cam.shake = Math.max(cam.shake, .2); }
    if (s === 'idle' && (at(.02) || at(1) || at(2) || at(3))) audio.play('tick');
    if (s === 'attack' && at(1.38)) { audio.play('chime'); audio.play('swoosh'); cam.shake = .5; const c = posOf('weak_core_1'), d = .6, tz = -13, g = 10;
      ball = { x: c[0], y: c[1], z: c[2] - 1, vx: -c[0] / d, vy: (.4 - c[1] + .5 * g * d * d) / d, vz: (tz - c[2] + 1) / d, t: 0 }; parts.shoot(ball.x, ball.y, ball.z, ball.vx, ball.vy, ball.vz); parts.emit('star', ball.x, ball.y, ball.z, 5, 6); parts.emit('smoke', ball.x, ball.y, ball.z, 3, 8); }
    if (s === 'attack2' && at(1.42)) { audio.play('stomp'); audio.play('chime'); ring.on = 2; ring.t = 0; ring.z = -5; cam.shake = .8; burst(-5, 3.5, 24); parts.emit('spark', 0, .6, -6, 12, 16); parts.emit('star', 0, 1, -6, 4, 6); }
    if (s === 'death' && at(1.2)) { audio.play('pop'); audio.play('coins'); cam.shake = .8; parts.emit('shard', 0, 8, -2, 14, 24); parts.emit('smoke', 0, 6, 0, 6, 18); parts.emit('star', 0, 9, -4, 7, 10); parts.emit('coin', 0, 10, -2, 11, 24); }
    if (s === 'entrance' && at(1.9)) { audio.play('roar'); audio.play('chime'); cam.shake = .8; parts.emit('dust', 0, .4, 0, 15, 24); parts.emit('spark', 0, 10, -6, 12, 20); }
    if (s === 'respawn' && at(1.1)) { audio.play('jingle'); parts.emit('star', 0, 8, -4, 7, 14); }
    if ((s === 'phase2' && at(.8)) || (s === 'phase3' && at(.8))) { audio.play('clank'); audio.play('chime'); cam.shake = .6; parts.emit('spark', 0, 10, -6, 12, 20); parts.emit('dust', 0, .3, 0, 12, 18); if (s === 'phase3') parts.emit('star', 0, 10, -6, 9, 16); }
    if (s === 'enrage' && at(.8)) { cam.shake = .7; audio.play('chime'); parts.emit('spark', 0, 11, -6, 14, 24); }
    if (s === 'taunt' && (at(.9) || at(1.38) || at(1.86))) audio.play('chime');
    prevU = T;
  }
  function pipeTip(n) { const i = model.idx[n], p = model.parts[i], w = world[i], sx = /_L$/.test(n) ? -1 : 1,
    x = (sx < 0 ? p.bounds.min[0] + .2 : p.bounds.max[0] - .2) - p.pivot[0], y = p.bounds.max[1] - p.pivot[1], z = (p.bounds.min[2] + p.bounds.max[2]) / 2 - p.pivot[2];
    return [w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13], w[2] * x + w[6] * y + w[10] * z + w[14]]; }
  function ambient(dt) {
    if (ball) { ball.t += dt * ui.speed; const t = ball.t, x = ball.x + ball.vx * t, y = ball.y + ball.vy * t - 5 * t * t, z = ball.z + ball.vz * t;
      if (t >= .6) { parts.emit('spark', x, .6, z, 10, 20); parts.emit('dust', x, .3, z, 7, 14); parts.emit('star', x, 1, z, 6, 8); ring.on = 2; ring.t = 0; ring.z = z; audio.play('stomp'); cam.shake = .5; ball = null; }
      else parts.emit('charge', x, y, z, 1.2, 3); }
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3; emitT = hot ? .14 : ctrl.phase === 2 ? .22 : .4;
    if (ctrl.state !== 'death') for (const n of ['pipe_L', 'pipe_R']) { const q = pipeTip(n); if (Math.random() < (ctrl.phase > 1 ? 1 : .6)) parts.emit('smoke', q[0], q[1], q[2], ctrl.phase > 1 ? 1.4 : .6, ctrl.phase > 1 ? 2 : 1); }
    if (ctrl.state === 'idle' && Math.random() < .12) audio.play('psst');
    if (ctrl.phase > 1) { const c = posOf('weak_core_1'); parts.emit('star', c[0] + (Math.random() - .5) * 4, c[1] + (Math.random() - .5) * 3, c[2] - 1, .5, 1); }
    if (ctrl.phase === 3) for (const n of ['wing_tips_L', 'wing_tips_R']) { const w = posOf(n), sx = /_L$/.test(n) ? -1 : 1; for (let k = 0; k < 3; k++) { const a = clock * 9 + k * 2.1; parts.emit('wind', w[0] + sx * (1.6 + Math.cos(a) * .8), w[1] + Math.sin(a) * 1.8, w[2], 1, 1); } }
    if (ctrl.state === 'attack' && ctrl.t < 1.3) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - 1, 4, 6); }
    if (ctrl.state === 'attack2' && ctrl.t < 1.25) { const c = posOf('weak_core_3'); parts.emit('charge', c[0], c[1], c[2] - 1, 4.5, 6); }
  }

  const VP = new Float32Array(16), V = new Float32Array(16), PR = new Float32Array(16), eye = [0, 0, 0], tmp = new Float32Array(16), rootM = new Float32Array(16), I = new Float32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  const t3 = [0, 0, 0], r3 = [0, 0, 0], s3 = [1, 1, 1];
  function pose() {
    const a = ctrl.cur, ri = (ctrl.names.length - 1) * 9;
    t3[0] = a[ri]; t3[1] = a[ri + 1]; t3[2] = a[ri + 2]; r3[0] = a[ri + 3]; r3[1] = a[ri + 4]; r3[2] = a[ri + 5]; for (let k = 0; k < 3; k++) s3[k] = a[ri + 6 + k] * ui.size;
    mTRS(rootM, t3, r3, s3);
    model.parts.forEach((p, i) => { const o = i * 9, par = p.parent ? model.idx[p.parent] : -1, base = p.parent ? model.parts[par].pivot : [0, 0, 0];
      for (let k = 0; k < 3; k++) { t3[k] = p.pivot[k] - base[k] + a[o + k]; r3[k] = a[o + 3 + k]; s3[k] = a[o + 6 + k]; }
      if (/^eye_pupil_[LR]$/.test(p.name) && Math.cos(cam.yaw) > 0 && ctrl.state !== 'stun') { t3[0] += Math.sin(cam.yaw) * .06; t3[1] += clamp(cam.pitch, -.2, .6) * .09; }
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
      model.parts.forEach((p, i) => { if (ui.hidden[p.name]) return; if (line && /rivets|numbers|hand_|hub|mouth|teeth|pupil|lid|brow|rage/.test(p.name)) return;
        const hot = !line && md === 0 && ctrl.phase === 3 && /^eye_[LR]$/.test(p.name); if (p.name === 'clock_face_rage' && ctrl.phase !== 3 && !/phase3/.test(ctrl.state) && !ui.explode) return;
        gl.uniform1f(main.u.mode, line || hot ? 4 : md); if (hot) gl.uniform3f(main.u.tint, .9, 1, 1); else gl.uniform3f(main.u.tint, .16, .1, .12); gl.uniform1f(main.u.glow, p.glow ? 1 : 0); gl.uniform1f(main.u.flash, !line && flash > 0 && md === 0 ? .8 : 0);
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
    let g = 0; model.parts.forEach((p, i) => { if (!p.glow || !/^weak_core|^eye_[LR]$/.test(p.name) || ui.hidden[p.name] || g > 7) return; const w = world[i], eyeP = /^eye_[LR]$/.test(p.name), c = srgb(p.hex);
      glowData.set([w[12], w[13], w[14] + (p.name === 'weak_core_2' ? .8 : -.7), c[0], c[1], c[2], (eyeP ? (ctrl.phase === 3 ? 1.1 : .5) : ctrl.phase > 1 ? 2.8 : 1.5) * ui.size * (1 + .08 * Math.sin(clock * 3) + 0), 3], g * 8); g++; });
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
    reset() { demo = null; parts.clear(); nums.length = 0; ring.on = 0; ball = null; ctrl.phase = 1; ctrl.play('idle'); Object.assign(cam, { yaw: .45, pitch: .12, dist: 40 }); ui.explode = 0; ui.size = 1; ui.hidden = {}; ui.mode = 'toon'; ui.wire = false; ui.turntable = true; ui.paused = false; },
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
