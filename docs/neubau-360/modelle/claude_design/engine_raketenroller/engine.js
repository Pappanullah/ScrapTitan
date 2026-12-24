window.MK_REVIEW = [
{ title: 'What was built (run A and run B together)', text: `72 named parts, 7642 of 8000 triangles, 19.2 x 30 x 14.2 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, state machine with cross fades, pooled particles, synthesised sound, spec check.
Triangles per part are in the Parts tab.
Brief names mapped onto your model sheet (it shows one eye, one wheel, one nozzle):
head = red nose cone. leg_L and leg_R = the two fork struts of the wheel.
exhaust_pipe_L and R = two feed pipes into the single back nozzle.
weak_core_1 = behind the front hatch. weak_core_2 = inside the nozzle. weak_core_3 = antenna ball.
armor_plate 1 collar, 2 lower band, 3 and 4 fins, 5 gear badge, 6 and 7 flame panels, 8 skirt.` },
{ title: 'Three biggest deviations from the reference', text: `1. Surface: the sheet has drawn highlights, dark ink lines and curved flame strokes. The model has flat colour areas and angular flames made of straight segments.
2. Size: 19.2 x 30 x 14.2 studs instead of the 24 x 30 x 24 guide value, because stretching would break the proportions of the sheet.
3. Additions the sheet does not show: a two door hatch with a chest core, two pipes into the nozzle, and the eye white is pale yellow (glow colour FFF0A0).` },
{ title: 'Fixed after looking at renders', text: `1. The view was black (a broken line in the glow pass).
2. Fins looked like thin sticks from the side: swept back.
3. Eye too small: about 11 percent bigger.
4. Hands too small.
5. Nozzle and its core too small.
6. Flames too thin.
7. Band rivets invisible: bigger.
8. Steam cloud covered the nozzle: smaller puffs further back.
9. Lost armour left a clean hull: dark openings and cogs added.
10. Eye highlight thinner than 0.15 studs.
11. Jumps and the death roll moved more than 3 studs in one frame: limited to 2.
12. Body pivot moved to the wheel axle so it leans like a unicycle.
Still open:
13. The hatch is hard to see while it is closed.
14. In stunned and death the lid ring over the eye reads like a second frame.
15. Fins are edge on when seen from straight above.` },
{ title: 'One sentence per state (judged from still frames, please watch it move)', text: `idle: balances on the wheel with small corrections, blinks, puffs steam.
walk: rolls with a forward lean and swinging arms, dips on each push.
alert: hops, nose cone pops up, eye widens.
attack: winds back with the hatch open, hops high and stomps down.
attack2: crouches, then the nozzle kicks it forward.
hit: rocks back, eye shuts, sparks and a number.
stun: circles on the spot with a loose head.
stunned: tips back onto the nozzle with the hatch open.
death: wheel pops loose, hull drops, puff, pieces and coins, then respawn.
respawn: pops back with a small overshoot.
victory: two hops and one turn with both arms up.
taunt: taps its hatch with alternating fists.
entrance: drops from the sky, squashes and roars under a name banner.
phase2: the hatch opens. phase3: collar and both fins break off. enrage: fast shaking and smoke.
damage1 to damage5: badge, collar, fin and flame panel, second side, then everything.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 72 parts are many for a game; rivets and pins should be welded to their parent.
3. It reads as cute and nimble, not heavy and massive as a titan should.
4. No projectile with a trail; both attacks are body attacks.
5. No frame time graph, no roster view, no boss scale toggle, colour variants only as four palettes.
6. Not tested on a phone, not imported into Roblox, not seen in the game.
Measured on a PC only: Death state, 180 frames, 0.8 ms average, 2.9 ms worst, 81 particles at peak.` },
{ title: 'Next ideas', text: `1. A spinning firework projectile thrown from the nozzle.
2. Curved flame strokes with a yellow tip.
3. Dents and crack stripes for damage 1 and 2.
4. Pupil that follows the player.
5. A round window in the hatch so the core can be seen when closed.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, dims, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: movements per state; part_test.js: the REQUIRED list.
4. python make.py, node export.js to a folder, every line PASS.
5. node build.js to make the page.` }
];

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

/* RaketenRoller engine, part 2: renderer, state machine, VFX, audio, camera, app API. */
(function (G) {
'use strict';
const M = G.MKModel, STATES = M.STATES, ROOT = M.ROOT;
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const srgb = h => M.hex2(h);
const PALETTES = { Original: {}, Frost: { red: '3A8FD8', redDark: '2465A8', orange: '9CE4FF', gold: 'AFC3D6', goldLight: 'E3EEF8', copper: '6E86A8' },
  Lava: { white: '4A4450', seam: '6B6472', red: 'FF6A1F', orange: 'FFC93C', gold: 'B8532A', goldLight: 'F08A3C', copper: '7A2E22' }, Toxic: { red: '6FAF2F', redDark: '4B7F22', orange: 'D8F04A', gold: '8E6BC2', goldLight: 'C3A6F0', copper: '5A4A86' } };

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
  const plate = names.map(x => /^armor_plate_/.test(x));
  const reset = a => { for (let i = 0; i < n; i++) { a.fill(0, i * 9, i * 9 + 6); a.fill(1, i * 9 + 6, i * 9 + 9); } };
  reset(cur); reset(from);
  c.play = s => { if (!STATES[s]) return; from.set(cur); c.state = s; c.t = 0; c.fade = 0; c.fadeLen = s === 'hit' ? .12 : .3;
    if (/^damage/.test(s)) c.level = +s.slice(6); if (/^phase/.test(s)) c.phase = +s.slice(5);
    if (s === 'respawn' || s === 'entrance') { c.level = 0; c.phase = 1; } };
  c.condition = () => { const off = new Set(); let hatch = 0;
    for (const key of [c.level ? 'damage' + c.level : null, c.phase > 1 ? 'phase' + c.phase : null]) if (key) { M.CONDITION[key].off.forEach(i => off.add(i)); hatch = Math.max(hatch, M.CONDITION[key].hatch); }
    return off.size || hatch ? { off: [...off], hatch } : null; };
  c.step = dt => {
    const S = STATES[c.state]; c.t += dt;
    if (!S.loop && !S.hold && c.t >= S.d) c.play(c.state === 'death' ? 'respawn' : 'idle');
    // the state that causes a condition fades it in itself; afterwards it persists
    const own = M.CONDITION[c.state] && c.t < STATES[c.state].d;
    const p = M.pose(c.state, c.t, c.per, own ? undefined : c.condition());
    reset(target);
    for (let i = 0; i < n; i++) { const q = p[names[i]]; if (q) { target.set(q.t, i * 9); target.set(q.r, i * 9 + 3); target.set(q.s, i * 9 + 6); } }
    c.fade = Math.min(1, c.fade + dt / c.fadeLen); const k = c.fade * c.fade * (3 - 2 * c.fade);
    for (let i = 0; i < n * 9; i++) { let a = from[i]; const ch = i % 9; const b = target[i];
      if (ch >= 3 && ch < 6) a = b - Math.atan2(Math.sin(b - a), Math.cos(b - a)); // shortest way round for spinning parts
      let v = a + (b - a) * k;
      if (ch < 3) { const m = 120 * dt; v = clamp(v, cur[i] - m, cur[i] + m); } // an interrupted plate or jump still moves at a limited speed, it never teleports
      cur[i] = v; }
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
        if (ch >= 3 && ch < 6) { d = Math.abs(Math.atan2(Math.sin(d), Math.cos(d))); if (!/wheel|gear|^Titan/.test(c.names[(j / 9) | 0]) && d > maxR) { maxR = d; worst = c.names[(j / 9) | 0] + ' in ' + s; } }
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
    click: p => tone(1000 * p, 'sine', .05, .15)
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
const KINDS = { puff: { c: [.95, .96, 1], sh: 0, g: -2.0, life: 1.1, size: 1.3 }, smoke: { c: [.95, .96, 1], sh: 0, g: -2.2, life: 1.8, size: 2.6 }, spark: { c: [1, .9, .35], sh: 1, g: 14, life: .55, size: .8 },
  star: { c: [1, 1, .85], sh: 1, g: 0, life: .5, size: 2.2 }, shard: { c: [.85, .55, .2], sh: 2, g: 24, life: 1.6, size: 1.2, bounce: .45 },
  coin: { c: [1, .8, .15], sh: 0, g: 24, life: 2.0, size: 1.0, bounce: .6 }, confetti: { c: null, sh: 2, g: 6, life: 2.4, size: .8 },
  charge: { c: [.5, .9, 1], sh: 0, g: 0, life: .5, size: .7 }, dust: { c: [.82, .76, .66], sh: 0, g: -.6, life: .7, size: 2.0 } };
const CONF = [[1, .35, .4], [.3, .8, 1], [1, .85, .2], [.5, .9, .4], [.8, .5, 1]];
function Particles() {
  const names = Object.keys(KINDS), N = names.length * 24, d = new Float32Array(N * 8), vel = new Float32Array(N * 3), life = new Float32Array(N), head = {};
  names.forEach(k => head[k] = 0);
  return { data: d, N, count: 0, reduce: false,
    emit(kind, x, y, z, spread, n) { const K = KINDS[kind], b = names.indexOf(kind) * 24; if (this.reduce) n = Math.ceil(n / 2);
      for (let j = 0; j < Math.min(n, 24); j++) { const i = b + (head[kind]++ % 24), c = K.c || CONF[i % 5];
        d[i * 8] = x + (Math.random() - .5); d[i * 8 + 1] = y + (Math.random() - .5); d[i * 8 + 2] = z + (Math.random() - .5);
        vel[i * 3] = (Math.random() - .5) * spread; vel[i * 3 + 1] = kind === 'smoke' || kind === 'dust' || kind === 'puff' ? Math.random() * 1.5 : Math.random() * spread * .9; vel[i * 3 + 2] = (Math.random() - .5) * spread;
        d[i * 8 + 3] = c[0]; d[i * 8 + 4] = c[1]; d[i * 8 + 5] = c[2]; d[i * 8 + 7] = K.sh; life[i] = K.life * (.7 + Math.random() * .3); } },
    step(dt) { let live = 0; for (let i = 0; i < N; i++) { const K = KINDS[names[(i / 24) | 0]];
        if (life[i] <= 0) { d[i * 8 + 6] = 0; continue; } life[i] -= dt; live++;
        vel[i * 3 + 1] -= K.g * dt; for (let a = 0; a < 3; a++) d[i * 8 + a] += vel[i * 3 + a] * dt;
        if (K.bounce && d[i * 8 + 1] < .4) { d[i * 8 + 1] = .4; vel[i * 3 + 1] = Math.abs(vel[i * 3 + 1]) * K.bounce; vel[i * 3] *= .8; vel[i * 3 + 2] *= .8; }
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
else if(mode==5.){float g=mod(floor(vw.x/6.)+floor(vw.z/6.),2.);col=mix(vec3(.66,.86,.55),vec3(.74,.91,.62),g);
 float r=length(vw.xz);col*=1.-.38*smoothstep(13.,4.,r);col=mix(col,vec3(.80,.92,.86),smoothstep(60.,95.,r));}
else{if(glow>.5){col=vc*(1.05+.18*pulse)+vec3(.18)*pow(max(dot(n,v),0.),3.);}
else{float d=dot(n,light);float s=d>.65?1.12:d>.25?.94:d>-.2?.74:.58;col=vc*s;
 col+=vec3(.55,.75,1.)*pow(1.-max(dot(n,v),0.),3.)*.35;col+=vec3(1.,.95,.8)*pow(max(dot(n,normalize(light+v)),0.),24.)*.3;}}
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
  const cam = { yaw: .45, pitch: .12, dist: 74, target: [0, 14.5, 0], shake: 0, punch: 0 };
  const PRESETS = { Front: [0, .04, 72], Side: [Math.PI / 2, .06, 72], Back: [Math.PI, .06, 72], 'Three quarter': [.62, .14, 74], Top: [0, 1.45, 80], 'Game camera': [Math.PI - .3, .52, 92] };
  const nums = [], ring = { t: 0, on: 0, r: 0 }, fps = { frames: new Float32Array(120), i: 0, avg: 60, worst: 0, low: 0, quality: 1 };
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
    test.rows.push({ name: 'State fuzz, 1000 random switches', ok: !fz.bad && fz.maxR < .6 && fz.maxT < 2.5 && fz.end === 'idle', info: fz.frames + ' frames, largest step ' + fz.maxR.toFixed(2) + ' rad / ' + fz.maxT.toFixed(2) + ' studs, ends ' + fz.end });
    test.rows.push({ name: 'Particle caps', ok: parts.N <= 400, info: 'pools of 24, ' + parts.N + ' max of 400' });
    test.ok = test.rows.every(r => r.ok);
  }
  const posOf = name => { const i = model.idx[name]; return i === undefined ? [0, 15, 0] : [world[i][12], world[i][13], world[i][14]]; };

  function setState(s, fromDemo) {
    if (!fromDemo) demo = null;
    audio.unlock(); ctrl.play(s); prevU = 0;
    if (s === 'alert') { audio.play('alert'); nums.push({ x: 5, y: 30, z: -6, t: 1.2, text: '!', c: '#ff7a1a', big: 1 }); }
    if (s === 'victory') { audio.play('jingle'); parts.emit('confetti', 0, 32, -3, 16, 24); }
    if (s === 'attack' || s === 'attack2') { audio.play('whine'); if (s === 'attack') { ring.on = 1; ring.t = 0; } }
    if (s === 'entrance') { audio.play('whine'); nums.push({ banner: 1, t: 3.2, text: model.spec.name.toUpperCase() }); }
    if (s === 'hit') doHit(); if (s === 'respawn') parts.clear();
    if (s === 'phase2' || s === 'phase3' || s === 'enrage') audio.play('roar');
    if (/^damage/.test(s)) { audio.play('clank'); parts.emit('shard', 0, 20, -5, 14, 4 * +s.slice(6)); parts.emit('spark', 0, 19, -5, 16, 12); }
  }
  function doHit() { flash = ui.reduce ? 0 : .085; cam.punch = ui.reduce ? 0 : 1; audio.play('clonk');
    const p = posOf('eye'); parts.emit('spark', p[0], p[1], p[2] - 1, 18, 16); parts.emit('star', p[0], p[1], p[2] - 1.5, 6, 3); parts.emit('shard', p[0], p[1], p[2] - 1, 12, 8);
    nums.push({ x: p[0] + (hitCount % 3 - 1) * 3, y: p[1] + 3, z: p[2] - 2, t: 1, text: String(120 + (hitCount * 37) % 80), c: '#fff' }); hitCount++; if (nums.length > 8) nums.shift(); }

  /* events that depend on animation time: footsteps, impacts, bursts */
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.6) || at(1.8))) { audio.play('step'); const f = posOf('wheel'); parts.emit('dust', f[0] + (at(.6) ? -2 : 2), .6, f[2] + 2, 10, 8); if (!ui.reduce) cam.shake = Math.max(cam.shake, .35); }
    if (s === 'attack' && at(1.12)) { audio.play('stomp'); ring.on = 2; ring.t = 0; cam.shake = 1.3; parts.emit('dust', 0, .7, -12, 26, 24); parts.emit('shard', 0, 1, -13, 18, 16); parts.emit('star', 0, 2, -14, 8, 6); }
    if (s === 'attack2' && at(.95)) { audio.play('swoosh'); cam.shake = .6; } if (s === 'attack2' && at(1.15)) { const h = posOf('weak_core_2'); parts.emit('smoke', h[0], h[1], h[2] + 2, 6, 16); parts.emit('spark', h[0], h[1], h[2] + 1, 20, 20); parts.emit('dust', 0, .7, -6, 22, 20); audio.play('stomp'); }
    if ((s === 'death' || s === 'damage5') && at(1.0)) { audio.play('pop'); cam.shake = 1.2; parts.emit('shard', 0, 16, -2, 28, 24); parts.emit('smoke', 0, 12, 0, 12, 20); parts.emit('star', 0, 18, -5, 14, 10); if (s === 'death') parts.emit('coin', 0, 20, -3, 20, 24); }
    if (s === 'entrance' && at(1.7)) { audio.play('roar'); cam.shake = 1.2; parts.emit('dust', 0, .7, 0, 30, 24); }
    if (s === 'respawn' && at(1.0)) { audio.play('jingle'); parts.emit('star', 0, 15, -6, 14, 14); }
    if ((s === 'phase2' || s === 'phase3' || s === 'enrage') && at(.7)) { cam.shake = .9; parts.emit('spark', 0, 19, -6, 24, 24); }
    if (s === 'taunt' && (at(.6) || at(.9) || at(1.2))) audio.play('clonk');
    prevU = T;
  }
  function ambient(dt) {
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3 || ctrl.level >= 3; emitT = hot ? .16 : .38;
    const th = posOf('weak_core_2'); parts.emit('puff', th[0], th[1] - 1, th[2] + 2.2, 1.2, hot ? 3 : 1); // steam puffs from the thruster, as in the reference
    if (ctrl.state === 'idle' && Math.random() < .15) audio.play('psst');
    if (ctrl.level >= 2) parts.emit('spark', (Math.random() - .5) * 10, 16 + Math.random() * 6, -4.5, 9, ctrl.level * 2);
    if (ctrl.level >= 3) parts.emit('smoke', (Math.random() - .5) * 9, 18, -4, 1, 1);
    if (/^attack/.test(ctrl.state) && ctrl.t < .9) { const c = posOf(ctrl.state === 'attack2' ? 'weak_core_2' : 'weak_core_1'); parts.emit('charge', c[0], c[1], c[2] + (ctrl.state === 'attack2' ? 1.5 : -1.5), 7, 6); }
  }

  const VP = new Float32Array(16), V = new Float32Array(16), PR = new Float32Array(16), eye = [0, 0, 0], tmp = new Float32Array(16), rootM = new Float32Array(16), I = new Float32Array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]);
  const t3 = [0, 0, 0], r3 = [0, 0, 0], s3 = [1, 1, 1];
  function pose() {
    const a = ctrl.cur, ri = (ctrl.names.length - 1) * 9;
    t3[0] = a[ri]; t3[1] = a[ri + 1]; t3[2] = a[ri + 2]; r3[0] = a[ri + 3]; r3[1] = a[ri + 4]; r3[2] = a[ri + 5]; for (let k = 0; k < 3; k++) s3[k] = a[ri + 6 + k] * ui.size;
    mTRS(rootM, t3, r3, s3);
    model.parts.forEach((p, i) => { const o = i * 9, par = p.parent ? model.idx[p.parent] : -1, base = p.parent ? model.parts[par].pivot : [0, 0, 0];
      for (let k = 0; k < 3; k++) { t3[k] = p.pivot[k] - base[k] + a[o + k]; r3[k] = a[o + 3 + k]; s3[k] = a[o + 6 + k]; }
      if (ui.explode) { const c = [0, 1, 2].map(k => (p.bounds.min[k] + p.bounds.max[k]) / 2); t3[0] += c[0] * ui.explode * .35; t3[1] += (c[1] - 15) * ui.explode * .25; t3[2] += c[2] * ui.explode * .8; }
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
      const line = pass === 1; if (line) { gl.enable(gl.CULL_FACE); gl.cullFace(gl.FRONT); gl.uniform1f(main.u.outline, ui.contrast ? .24 : .09); }
      model.parts.forEach((p, i) => { if (ui.hidden[p.name]) return; if (line && /rivets|shine|pupil|seams/.test(p.name)) return;
        gl.uniform1f(main.u.mode, line ? 4 : md); gl.uniform3f(main.u.tint, .16, .1, .12); gl.uniform1f(main.u.glow, p.glow ? 1 : 0); gl.uniform1f(main.u.flash, !line && flash > 0 && md === 0 ? .8 : 0);
        drawMesh(meshes[i], world[i]); });
      gl.disable(gl.CULL_FACE);
    }
    gl.uniform1f(main.u.outline, 0); gl.uniform1f(main.u.flash, 0); gl.uniform1f(main.u.glow, 0);
    if (ring.on && !view && md === 0) { const tele = ring.on === 1, r = tele ? 4 + sm(ring.t / 1.1) * 7 : 6 + ring.t * 34;
      tmp.set(I); tmp[0] = r; tmp[10] = r; tmp[13] = .15; tmp[14] = -11;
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
    let g = 0; model.parts.forEach((p, i) => { if (!p.glow || !/weak_core/.test(p.name) || ui.hidden[p.name] || g > 7) return;
      if (p.name === 'weak_core_1' && ctrl.cur[model.idx.hatch_door_L * 9 + 4] < .5) return; /* no bloom through the closed hatch */ const w = world[i], x = w[12], y = w[13], z = w[14] + (p.name === 'weak_core_2' ? .9 : p.name === 'weak_core_3' ? 0 : -.9), c = srgb(p.hex);
      glowData.set([x, y, z, c[0], c[1], c[2], (p.name === 'weak_core_3' ? 2.4 : 3.2) * ui.size * (1 + .08 * Math.sin(clock * 3)), 3], g * 8); g++; });
    gl.blendFunc(gl.ONE, gl.ONE); draw(glowData, g); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); draw(parts.data, parts.N);
    gl.depthMask(true); gl.disableVertexAttribArray(3);
  }
  function drawOverlay(dt) {
    const x = overlay.getContext('2d'), w = overlay.width, h = overlay.height; x.clearRect(0, 0, w, h);
    for (let i = nums.length - 1; i >= 0; i--) { const n = nums[i]; n.t -= dt; if (n.t <= 0) { nums.splice(i, 1); continue; }
      x.textAlign = 'center'; x.lineJoin = 'round'; x.strokeStyle = '#2a1a20'; x.globalAlpha = Math.min(1, n.t * 3);
      if (n.banner) { const s = Math.round(w / 14); x.fillStyle = 'rgba(42,26,32,.82)'; x.fillRect(0, h * .08, w, s * 1.7); x.font = '900 ' + s + 'px system-ui,sans-serif'; x.fillStyle = '#ffd34d'; x.fillText(n.text, w / 2, h * .08 + s * 1.2); }
      else if (!ui.noNumbers || n.big) { n.y += dt * 5; const px = VP[0] * n.x + VP[4] * n.y + VP[8] * n.z + VP[12], py = VP[1] * n.x + VP[5] * n.y + VP[9] * n.z + VP[13], pw = VP[3] * n.x + VP[7] * n.y + VP[11] * n.z + VP[15];
        if (pw > 0) { const s = Math.round(h / (n.big ? 9 : 19)); x.font = '900 ' + s + 'px system-ui,sans-serif'; x.lineWidth = s / 5; const sx = (px / pw * .5 + .5) * w, sy = (.5 - py / pw * .5) * h; x.strokeText(n.text, sx, sy); x.fillStyle = n.c; x.fillText(n.text, sx, sy); } }
      x.globalAlpha = 1; }
  }
  function resize() { const dpr = Math.min(G.devicePixelRatio || 1, ('ontouchstart' in G) ? 1.5 : 2) * fps.quality, w = Math.round(canvas.clientWidth * dpr), h = Math.round(canvas.clientHeight * dpr);
    if (w && h && (canvas.width !== w || canvas.height !== h)) { canvas.width = w; canvas.height = h; overlay.width = w; overlay.height = h; } }

  const DEMO = ['entrance', 'idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'damage2', 'damage3', 'damage4', 'phase2', 'phase3', 'enrage', 'stun', 'stunned', 'taunt', 'victory', 'death', 'respawn'];
  function tick(dt) {
    clock += dt; resize();
    if (!ui.paused) {
      const step = dt * ui.speed * spec.personality.speed;
      if (demo) { demo.t -= dt; if (demo.t <= 0) { demo.i = (demo.i + 1) % DEMO.length; const s = DEMO[demo.i]; setState(s, true); demo.t = Math.max(STATES[s].d, 2.2) + .4; } }
      ctrl.step(step); events(); parts.reduce = ui.reduce; parts.step(step);
      if (ring.on) { ring.t += step; if (ring.on === 2 && ring.t > .6 || ring.on === 1 && ring.t > 1.4) ring.on = 0; }
    }
    flash -= dt; cam.shake = Math.max(0, cam.shake - dt * 3); cam.punch = Math.max(0, cam.punch - dt * 5);
    if (ui.turntable && !drag) cam.yaw += dt * .12;
    audio.vol = clamp(74 / cam.dist, .5, 1.2); // farther camera, quieter titan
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
    if (touches.size === 2) { const [a, b] = [...touches.values()], d = Math.hypot(a.clientX - b.clientX, a.clientY - b.clientY); if (pinch) cam.dist = clamp(cam.dist * pinch / d, 40, 140); pinch = d; return; }
    const dx = e.clientX - drag.x, dy = e.clientY - drag.y; drag.x = e.clientX; drag.y = e.clientY; drag.moved += Math.abs(dx) + Math.abs(dy); cam.yaw += dx * .008; cam.pitch = clamp(cam.pitch + dy * .006, -.05, 1.45); });
  const up = e => { touches.delete(e.pointerId); pinch = 0; if (drag && drag.moved < 6 && e.type === 'pointerup') { if (ctrl.state === 'death') setState('respawn'); else setState('hit'); } drag = null; };
  on(canvas, 'pointerup', up); on(canvas, 'pointercancel', up);
  on(canvas, 'wheel', e => { e.preventDefault(); cam.dist = clamp(cam.dist * (1 + e.deltaY * .001), 40, 140); }, { passive: false });
  const KEYS = ['idle', 'walk', 'alert', 'attack', 'attack2', 'hit', 'stun', 'death', 'victory'];
  on(canvas, 'keydown', e => { if (e.key >= '1' && e.key <= '9') setState(KEYS[e.key - 1]); else if (e.key === ' ') { ui.paused = !ui.paused; e.preventDefault(); } else if (e.key === 'r') api.reset(); else if (e.key === 'm') audio.mute(!audio.muted); });
  on(document, 'visibilitychange', () => { if (document.hidden) audio.mute(true), api.autoMuted = true; else if (api.autoMuted) { audio.mute(false); api.autoMuted = false; } });

  /* ---------- pictures ---------- */
  const shot = (view, mode, floorOff) => { pose(); render(view, floorOff, mode); const c = document.createElement('canvas'); c.width = canvas.width; c.height = canvas.height; c.getContext('2d').drawImage(canvas, 0, 0); return c; };
  const viewOf = name => { const p = PRESETS[name]; return { yaw: p[0], pitch: p[1], dist: p[2], target: [0, 14.8, 0] }; };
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
    reset() { demo = null; parts.clear(); nums.length = 0; ring.on = 0; ctrl.level = 0; ctrl.phase = 1; ctrl.play('idle'); Object.assign(cam, { yaw: .45, pitch: .12, dist: 74 }); ui.explode = 0; ui.size = 1; ui.hidden = {}; ui.mode = 'toon'; ui.wire = false; ui.turntable = true; ui.paused = false; },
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
