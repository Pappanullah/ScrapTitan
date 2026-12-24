window.MK_REVIEW = [
{ title: 'What was built (run A and run B)', text: `97 named parts, 7738 of 8000 triangles, 24 x 30 x 14 studs, 21 baked clips at 30 fps, game-name GLB, manifest with animation table, OBJ parts, 5 damage states, state machine with cross fades, pooled particles, lava glob from the chimney, synthesised sound, spec check.
Triangles per part are listed in the Parts tab.` },
{ title: 'Three biggest deviations from the reference', text: `1. Lava seams: the reference has a fine branching net. The model has a few short, thick zigzags.
2. Torso: the reference is one tall round barrel with a soft cornered furnace frame. The model has a flatter chest and a frame built from straight bars.
3. Surface: the reference has drawn highlights, more rivets and shaped mitten hands. The model hands are knobbly rounded blocks.
Also: depth is 14 studs (side view), not the 24 of the brief. Weak cores sit on hatch, back and hat as on the model sheet. Two small exhaust pipes were added because the brief names them.` },
{ title: 'Flaws seen in renders: fixed and open', text: `Fixed and rendered again:
1. Over budget at first.
2. Pivots off their parts.
3. Eye highlights on the wrong side.
4. Small chest gear on the wrong side.
5. Flat chin.
6. Black furnace box from the side.
7. Hairline lava seams.
8. Hat gear invisible.
9. Side camera mirrored.
10. Nothing under removed plates.
11. Walk read like standing still.
12. Slam barely bent the body and one arm hid.
Still open:
13. Exhaust pipes look like two stray posts from the back.
14. Seams read as scratches from far away.
15. From the side the near hand hides the stepping leg.
16. Dropped plates shrink away on the ground instead of staying as debris.` },
{ title: 'One sentence per state (judged from still frames and timing, please watch it move)', text: `idle: slow breathing, looks around, core pulses.
walk: heavy sway from foot to foot with a ground shake.
alert: short hop, hat pops up, wide eyes.
attack: both fists up, then a deep slam with a warning ring.
attack2: torso winds up, right fist sweeps, the chimney lobs lava.
hit: pushed back, hat jumps, numbers and sparks.
stun: wobbling head, half closed eyes.
stunned: sags and swings the doors open to show the core.
death: shakes, loses plates and hat, sits down, shrinks.
respawn: pops back with a small overshoot.
victory: two hops with raised fists and confetti.
taunt: drums on its furnace.
entrance: rises from a crouch and roars under a name banner.
phase2: the doors open.
phase3: shoulder and leg plates fly off.
enrage: fast shaking and dense smoke.
damage1 to damage5: plates fall group by group and the titan sags more.` },
{ title: 'Six honest weaknesses (worst first)', text: `1. Movement was checked with still frames, not watched over time, and sound was not checked by ear.
2. 97 parts are many for a game; rivets and seams should be welded to their parent there.
3. It still reads more cute than massive.
4. Damage only removes plates and opens doors; there are no cracked variants.
5. No frame time graph, no roster view, no boss scale toggle, colour variants only as four palettes.
6. Not tried on a phone, not imported into Roblox, not seen in the game.` },
{ title: 'Next ideas', text: `1. A finer lava net with a travelling pulse.
2. A rounder one piece barrel torso.
3. Mitten hands with a clear thumb.
4. Plates that stay on the floor as debris.
5. Pupils that follow the player.` },
{ title: 'Recipe for the next character', text: `1. part_spec.js: id, name, type, size, budget, seed, palette, sound.
2. part_build.js: body plan; keep the part names from the brief.
3. part_anim.js: states and damage table; part_test.js: the REQUIRED list.
4. patches.py: the effects tied to the new part names.
5. python make.py, node export.js to a folder until every line passes, then node build.js.` }
];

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

/* LavaSchmelzer engine, part 2: renderer, state machine, VFX, audio, camera, app API. */
(function (G) {
'use strict';
const M = G.MKModel, STATES = M.STATES, ROOT = M.ROOT;
const clamp = (x, a, b) => Math.max(a, Math.min(b, x));
const srgb = h => M.hex2(h);
const PALETTES = { Original: {}, Obsidian: { rust: '4A3F4E', rustLight: '574A5C', rustDark: '362E3A' }, Frost: { rust: '4F7FB0', rustLight: '5C90C2', rustDark: '3B6390' }, Toxic: { rust: '4F8A3A', rustLight: '5A9C42', rustDark: '3B6A2C' } };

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
      if (ch < 3 && plate[(i / 9) | 0]) { const m = 120 * dt; v = clamp(v, cur[i] - m, cur[i] + m); } // an interrupted plate still falls, it never teleports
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
        if (ch >= 3 && ch < 6) { d = Math.abs(Math.atan2(Math.sin(d), Math.cos(d))); if (!/gear|ring|hat_brim/.test(c.names[(j / 9) | 0]) && d > maxR) { maxR = d; worst = c.names[(j / 9) | 0] + ' in ' + s; } }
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
    click: p => tone(1000 * p, 'sine', .05, .15), bubble: p => tone(120 * p, 'sine', .16, .09, 320 * p),
    splash: p => { noise(.5, .35, 1400); tone(130 * p, 'sine', .3, .3, 40); }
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
const KINDS = { smoke: { c: [.95, .96, 1], sh: 0, g: -2.2, life: 1.8, size: 2.6 }, spark: { c: [1, .9, .35], sh: 1, g: 14, life: .55, size: .8 },
  star: { c: [1, 1, .85], sh: 1, g: 0, life: .5, size: 2.2 }, shard: { c: [.85, .55, .2], sh: 2, g: 24, life: 1.6, size: 1.2, bounce: .45 },
  coin: { c: [1, .8, .15], sh: 0, g: 24, life: 2.0, size: 1.0, bounce: .6 }, confetti: { c: null, sh: 2, g: 6, life: 2.4, size: .8 },
  charge: { c: [.5, .9, 1], sh: 0, g: 0, life: .5, size: .7 },   dust: { c: [.82, .76, .66], sh: 0, g: -.6, life: .7, size: 2.0 }, lava: { c: [1, .5, .08], sh: 0, g: 9, life: .7, size: 1.5 },
  ember: { c: [1, .66, .2], sh: 1, g: -1.6, life: 1.6, size: .55 } };
const CONF = [[1, .35, .4], [.3, .8, 1], [1, .85, .2], [.5, .9, .4], [.8, .5, 1]];
function Particles() {
  const names = Object.keys(KINDS), N = names.length * 24, d = new Float32Array(N * 8), vel = new Float32Array(N * 3), life = new Float32Array(N), head = {};
  names.forEach(k => head[k] = 0);
  return { data: d, N, count: 0, reduce: false,
    emit(kind, x, y, z, spread, n) { const K = KINDS[kind], b = names.indexOf(kind) * 24; if (this.reduce) n = Math.ceil(n / 2);
      for (let j = 0; j < Math.min(n, 24); j++) { const i = b + (head[kind]++ % 24), c = K.c || CONF[i % 5];
        d[i * 8] = x + (Math.random() - .5); d[i * 8 + 1] = y + (Math.random() - .5); d[i * 8 + 2] = z + (Math.random() - .5);
        vel[i * 3] = (Math.random() - .5) * spread; vel[i * 3 + 1] = kind === 'smoke' || kind === 'dust' ? Math.random() * 1.5 : Math.random() * spread * .9; vel[i * 3 + 2] = (Math.random() - .5) * spread;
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
  const cam = { yaw: .5, pitch: .1, dist: 76, target: [0, 14.8, 0], shake: 0, punch: 0 };
  const PRESETS = { Front: [0, .04, 72], Side: [-Math.PI / 2, .06, 72], Back: [Math.PI, .06, 72], 'Three quarter': [.62, .14, 74], Top: [0, 1.45, 80], 'Game camera': [Math.PI - .3, .52, 92] };
  const nums = [], ring = { t: 0, on: 0, r: 0 }, fps = { frames: new Float32Array(120), i: 0, avg: 60, worst: 0, low: 0, quality: 1 };
  const glob = { on: false, p: [0, 0, 0], v: [0, 0, 0] };
  function flyGlob(dt) { if (!glob.on) return; glob.v[1] -= 24 * dt; for (let a = 0; a < 3; a++) glob.p[a] += glob.v[a] * dt;
    parts.emit('lava', glob.p[0], glob.p[1], glob.p[2], 1.5, 2);
    if (glob.p[1] < .6) { glob.on = false; audio.play('splash'); cam.shake = Math.max(cam.shake, .8); ring.on = 2; ring.t = 0; ring.z = glob.p[2]; parts.emit('lava', glob.p[0], .8, glob.p[2], 20, 24); parts.emit('smoke', glob.p[0], 1, glob.p[2], 6, 8); parts.emit('star', glob.p[0], 2, glob.p[2], 8, 4); } }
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
    if (s === 'alert') { audio.play('alert'); nums.push({ x: 7, y: 31, z: -6, t: 1.2, text: '!', c: '#ff7a1a', big: 1 }); }
    if (s === 'victory') { audio.play('jingle'); parts.emit('confetti', 0, 31, -3, 16, 24); }
    if (s === 'attack' || s === 'attack2') { audio.play('whine'); if (s === 'attack') { ring.on = 1; ring.t = 0; ring.z = -11; } }
    if (s === 'entrance') { audio.play('whine'); nums.push({ banner: 1, t: 3.2, text: model.spec.name.toUpperCase() }); }
    if (s === 'hit') doHit(); if (s === 'respawn') { parts.clear(); glob.on = false; }
    if (s === 'phase2' || s === 'phase3' || s === 'enrage') audio.play('roar');
    if (/^damage/.test(s)) { audio.play('clank'); parts.emit('shard', 0, 20, -5, 14, 4 * +s.slice(6)); parts.emit('spark', 0, 19, -5, 16, 12); }
  }
  function doHit() { flash = ui.reduce ? 0 : .085; cam.punch = ui.reduce ? 0 : 1; audio.play('clonk');
    const p = posOf('weak_core_1'); parts.emit('spark', p[0], p[1], p[2] - 1, 18, 16); parts.emit('lava', p[0], p[1], p[2] - 1, 9, 8); parts.emit('star', p[0], p[1], p[2] - 1.5, 6, 3); parts.emit('shard', p[0], p[1], p[2] - 1, 12, 8);
    nums.push({ x: p[0] + (hitCount % 3 - 1) * 3, y: p[1] + 3, z: p[2] - 2, t: 1, text: String(120 + (hitCount * 37) % 80), c: '#fff' }); hitCount++; if (nums.length > 8) nums.shift(); }

  /* events that depend on animation time: footsteps, impacts, bursts */
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.05) || at(1.5))) { audio.play('step'); const f = posOf(at(1.5) ? 'foot_L' : 'foot_R'); parts.emit('dust', f[0], .6, f[2], 10, 8); if (!ui.reduce) cam.shake = Math.max(cam.shake, .6); }
    if (s === 'attack' && at(1.3)) { audio.play('stomp'); ring.on = 2; ring.t = 0; cam.shake = 1.3; parts.emit('dust', 0, .7, -12, 26, 24); parts.emit('shard', 0, 1, -13, 18, 16); parts.emit('star', 0, 2, -14, 8, 6); }
    if (s === 'attack2' && at(1.05)) { audio.play('swoosh'); cam.shake = .6; const h = posOf('chimney_rim'); glob.on = true; glob.p = [h[0], h[1] + 1, h[2]]; glob.v = [0, 15, -17]; parts.emit('lava', h[0], h[1] + 1, h[2], 10, 12); }
    if (s === 'attack2' && at(1.25)) { const h = posOf('hand_R'); parts.emit('star', h[0], h[1], h[2] - 2, 14, 8); parts.emit('spark', h[0], h[1], h[2] - 2, 20, 20); audio.play('clank'); }
    if ((s === 'death' || s === 'damage5') && at(1.1)) { audio.play('pop'); cam.shake = 1.2; parts.emit('shard', 0, 16, -2, 28, 24); parts.emit('smoke', 0, 12, 0, 12, 20); parts.emit('star', 0, 18, -5, 14, 10); if (s === 'death') parts.emit('coin', 0, 20, -3, 20, 24); }
    if (s === 'entrance' && at(1.9)) { audio.play('roar'); cam.shake = 1.2; parts.emit('dust', 0, .7, 0, 30, 24); }
    if (s === 'respawn' && at(1.0)) { audio.play('jingle'); parts.emit('star', 0, 15, -6, 14, 14); }
    if ((s === 'phase2' || s === 'phase3' || s === 'enrage') && at(.7)) { cam.shake = .9; parts.emit('spark', 0, 19, -6, 24, 24); }
    if (s === 'taunt' && (at(.6) || at(.9) || at(1.2))) audio.play('clonk');
    prevU = T;
  }
  function ambient(dt) {
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3 || ctrl.level >= 3; emitT = hot ? .16 : .38;
    for (const n of ['chimney_rim', 'exhaust_pipe_L', 'exhaust_pipe_R']) { const i = model.idx[n], p = model.parts[i], w = world[i];
      const x = (p.bounds.min[0] + p.bounds.max[0]) / 2 - p.pivot[0], y = p.bounds.max[1] - p.pivot[1];
      parts.emit('smoke', w[0] * x + w[4] * y + w[12], w[1] * x + w[5] * y + w[13], w[2] * x + w[6] * y + w[14], 1.2, 1); }
    if (ctrl.state === 'idle' && Math.random() < .15) audio.play('psst'); if (Math.random() < .1) audio.play('bubble');
    { const f = posOf('weak_core_1'); parts.emit('ember', (Math.random() - .5) * 14, 7 + Math.random() * 12, f[2] + Math.random() * 7, 1.5, 1); }
    if (ctrl.level >= 2) parts.emit('spark', (Math.random() - .5) * 10, 12 + Math.random() * 6, -6, 9, ctrl.level * 2);
    if (ctrl.level >= 3) parts.emit('smoke', (Math.random() - .5) * 9, 15, -5.5, 1, 1);
    if (/^attack/.test(ctrl.state) && ctrl.t < .9) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - 1.5, 7, 6); }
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
      model.parts.forEach((p, i) => { if (ui.hidden[p.name]) return; if (line && /rivets|rivet_|cracks|shine|pupil|iris|mouth|fire/.test(p.name)) return;
        gl.uniform1f(main.u.mode, line ? 4 : md); gl.uniform3f(main.u.tint, .16, .1, .12); gl.uniform1f(main.u.glow, p.glow ? 1 : 0); gl.uniform1f(main.u.flash, !line && flash > 0 && md === 0 ? .8 : 0);
        drawMesh(meshes[i], world[i]); });
      gl.disable(gl.CULL_FACE);
    }
    gl.uniform1f(main.u.outline, 0); gl.uniform1f(main.u.flash, 0); gl.uniform1f(main.u.glow, 0);
    if (ring.on && !view && md === 0) { const tele = ring.on === 1, r = tele ? 4 + sm(ring.t / 1.1) * 7 : 6 + ring.t * 34;
      tmp.set(I); tmp[0] = r; tmp[10] = r; tmp[13] = .15; tmp[14] = ring.z || -11;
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
    let g = 0; model.parts.forEach((p, i) => { if (!p.glow || !/weak_core|furnace_fire/.test(p.name) || ui.hidden[p.name] || g > 7) return; const w = world[i], x = w[12], y = w[13], z = w[14] + (p.name === 'weak_core_2' ? .9 : -.9), c = srgb(p.hex);
      glowData.set([x, y, z, c[0], c[1], c[2], (p.name === 'weak_core_1' ? 3.2 : p.name === 'furnace_fire' ? 4.2 : 2.4) * ui.size * (1 + .08 * Math.sin(clock * 3)), 3], g * 8); g++; });
    if (glob.on && g < 8) { glowData.set([glob.p[0], glob.p[1], glob.p[2], 1, .5, .08, 6.5, 3], g * 8); g++; }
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
      if (demo && demo.i < 0) demo.i = 0;
      ctrl.step(step); events(); flyGlob(step); parts.reduce = ui.reduce; parts.step(step);
      if (ring.on) { ring.t += step; if (ring.on === 2 && ring.t > .6 || ring.on === 1 && ring.t > 1.4) ring.on = 0; }
    }
    flash -= dt; cam.shake = Math.max(0, cam.shake - dt * 3); cam.punch = Math.max(0, cam.punch - dt * 5);
    if (ui.turntable && !drag) cam.yaw += dt * .12;
    audio.vol = clamp(76 / cam.dist, .5, 1.2); // farther camera, quieter titan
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
    reset() { demo = null; glob.on = false; parts.clear(); nums.length = 0; ring.on = 0; ctrl.level = 0; ctrl.phase = 1; ctrl.play('idle'); Object.assign(cam, { yaw: .5, pitch: .1, dist: 76 }); ui.explode = 0; ui.size = 1; ui.hidden = {}; ui.mode = 'toon'; ui.wire = false; ui.turntable = true; ui.paused = false; },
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
