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

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X], alongX = [0, X, 0];
  const jit = () => (rand() - .5) * .05;
  const ball = (x, y, z, r, n) => shell(ballRings(y, r, r, r, [-62, 0, 62]), n || 8, 2, () => true, true).map(t => t.map(v => [v[0] + x, v[1], v[2] + z]));
  // surface depth of the barrel torso at (x, y): used to glue decals and rivets onto it
  const TR = [[6.4, 1.65, 1.3], [7.3, 2.18, 1.66], [8.5, 2.34, 1.74], [9.7, 2.24, 1.6], [10.45, 1.75, 1.24], [10.75, 1.0, .86]];
  const zs = (x, y, g) => { let i = 0; while (i < TR.length - 2 && TR[i + 1][0] < y) i++; const a = TR[i], b = TR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))), rx = a[1] + (b[1] - a[1]) * k, rz = a[2] + (b[2] - a[2]) * k;
    return g * rz * Math.pow(Math.max(0, 1 - Math.pow(Math.abs(x) / rx, 2.6)), 1 / 2.6); };

  /* ---- torso: teal riveted barrel ---- */
  P('body', null, C.teal, [0, 6.4, 0]).add(shell(TR, 14, 2.6, () => true, true));
  const bt = P('body_bands', 'body', C.gold, [0, 9, 0]);
  bt.add(torus(0, 9.82, 0, 2.25, 1.6, .12, 12, 3));
  const rv = P('body_rivets', 'body', C.gold, [0, 8.6, 0]);
  for (const s of [-1, 1]) for (const g of [-1, 1]) for (const [x, y] of [[.6, 10.1], [1.7, 8.0]])
    rv.add(rivet([s * x, y + jit(), zs(x, y, g)], [0, 0, g], .13));
  P('body_waist', 'body', C.dark, [0, 6.4, 0]).add(cyl(1.15, 1.3, .5, 8), [0, 6.1, 0]).add(cyl(.95, 1.1, .5, 6), [0, 5.65, 0]);
  P('pelvis', 'body', C.teal, [0, 5.6, 0]).add(loft([[4.55, .7, .65], [4.95, 1.35, .95], [5.55, 1.2, .9]], 10, 3));
  P('neck', 'body', C.dark, [0, 10.6, 0]).add(cyl(.85, .8, .6, 8), [0, 10.82, 0]);
  P('collar', 'body', C.gold, [0, 10.8, 0]).add(loft([[10.62, 1.28, 1.14], [10.9, 1.4, 1.27], [11.2, 1.23, 1.12]], 10, 2.3)).add(rivet([0, 10.9, -1.27], [0, 0, -1], .15)).add(rivet([-.75, 10.9, -1.08], [-.55, 0, -.83], .13)).add(rivet([.75, 10.9, -1.08], [.55, 0, -.83], .13));

  /* ---- ship hull around the hips: the side view's big shape, narrow from the front ---- */
  const ST = [[-3.95, .14, 7.3, 6.8], [-2.95, 1.05, 7.0, 6.15], [-1.5, 2.05, 6.86, 5.75], [0, 2.4, 6.9, 5.7], [1.55, 2.34, 7.12, 5.85], [3.45, 1.55, 7.75, 6.6]];
  P('hull_upper', 'body', C.teal, [0, 6.6, 0]).add(hull(ST, k => k === 0 || k === 5 || k === 6, true));
  P('hull_keel', 'body', C.copper, [0, 6.2, 0]).add(hull(ST, k => k >= 1 && k <= 4, false));
  const rail = P('hull_rail', 'body', C.gold, [0, 7.1, 0]);
  for (const s of [-1, 1]) { rail.add(tube(ST.map(([z, w, t]) => [s * w, t, z]), .16, 3));
    for (const [z, w, t] of [[1.55, 2.34, 7.12], [3.45, 1.55, 7.75]]) rail.add(box(.2, .7, .2), [s * w, t + .34, z]);
    rail.add(tube([[s * 2.34, 7.8, 1.55], [s * 1.86, 8.1, 2.5], [s * 1.55, 8.4, 3.45]], .12, 3)); }
  rail.add(tube([[-1.55, 8.4, 3.45], [0, 8.46, 3.55], [1.55, 8.4, 3.45]], .12, 3));
  rail.add(box(.3, .5, .3), [0, 7.3, -3.92]);
  const port = P('hull_portholes', 'body', C.gold, [0, 6.5, 0]), glass = P('hull_glass', 'hull_portholes', C.glass, [0, 6.5, 0]);
  for (const s of [-1, 1]) for (const [x, z, yaw] of [[1.95, -1.7, .45], [2.37, .4, 0]]) {
    port.add(washer(.22, .38, .24, 6), [s * x, 6.55, z], [0, -s * (X - yaw), 0]);
    glass.add(cyl(.25, .25, .2, 6), [s * x, 6.55, z], [0, 0, s * X]); }

  /* weak point 3: round lamp under the bow */
  P('bow_ring', 'body', C.gold, [0, 6.6, -2.9]).add(washer(.34, .56, .4, 7), [0, 6.55, -2.98]);
  P('weak_core_3', 'bow_ring', G_.core, [0, 6.55, -3.0], true).add(cyl(.38, .24, .36, 8), [0, 6.55, -3.14], front);

  /* ---- ship wheel on the chest: the one defining feature, drawn oversized ---- */
  const wy = 8.55, wz = -1.98, wh = P('wheel', 'body', C.gold, [0, wy, wz]);
  wh.add(washer(.98, 1.3, .32, 11), [0, wy, wz]).add(washer(.36, .6, .42, 8), [0, wy, wz - .03]);
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2 + Math.PI / 8 * 0, c = Math.cos(a), s = Math.sin(a), at = r => [c * r, wy + s * r, wz];
    wh.add(cylAB(at(.5), at(1.72), .14, .14, 4)).add(cylAB(at(1.46), at(1.86), .22, .17, 4)); }
  P('weak_core_1', 'wheel', G_.core, [0, wy, wz], true).add(cyl(.42, .28, .4, 10), [0, wy, wz - .28], front);

  /* chest decals: gear on the right hand side of the boss, anchor on the left */
  P('chest_gear', 'body', C.gold, [1.2, 9.45, zs(1.2, 9.45, -1)]).add(gear(.46, .32, .24, 6), [1.2, 9.45, zs(1.2, 9.45, -1) - .06]);
  const ax = -1.18, ay = 9.4, az = zs(ax, ay, -1) - .08;
  P('anchor_decal', 'body', C.dark, [ax, ay, az]).add(box(.17, .86, .24), [ax, ay, az]).add(box(.52, .16, .24), [ax, ay + .24, az - .02]).add(washer(.08, .22, .24, 5), [ax, ay + .56, az])
    .add(box(.46, .17, .24), [ax - .18, ay - .34, az], [0, 0, -.6]).add(box(.46, .17, .24), [ax + .18, ay - .34, az], [0, 0, .6]);

  /* weak point 2: glowing gear on the back */
  const bz = 1.72;
  P('back_gear', 'body', C.gold, [0, 8.9, bz]).add(gear(.98, .76, .34, 6), [0, 8.9, bz + .06]);
  P('weak_core_2', 'back_gear', G_.core, [0, 8.9, bz], true).add(cyl(.55, .36, .4, 10), [0, 8.9, bz + .34], back);
  const bp = P('back_pipes', 'body', C.copper, [0, 9.6, 1.4]);
  for (const s of [-1, 1]) bp.add(tube([[s * .7, 8.9, 1.5], [s * 1.3, 9.5, 1.75], [s * 1.62, 10.6, 1.5], [s * 1.66, 11.45, 1.15], [s * 1.9, 11.95, .95]], .24, 4))
    .add(cylAB([s * 1.84, 11.85, 1.0], [s * 2.02, 12.2, .86], .34, .36, 6));

  /* ---- head ---- */
  const hy = 11.95;
  P('head_or_core', 'body', C.teal, [0, 11.0, 0]).add(shell([[11.0, .9, .85], [11.45, 1.2, 1.06], [12.25, 1.22, 1.08], [12.85, 1.02, .92], [13.1, .6, .55]], 12, 2.5, () => true, true));
  P('mouth', 'head_or_core', C.dark, [0, 11.42, -1.05]).add(tube([[-.48, 11.52, -1.0], [-.24, 11.37, -1.08], [0, 11.32, -1.1], [.24, 11.37, -1.08], [.48, 11.52, -1.0]], .09, 4));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .5, ez = -1.08;
    P('eye_ring_' + n, 'head_or_core', C.gold, [ex, hy, ez]).add(washer(.37, .5, .24, 8), [ex, hy, ez - .02]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, hy, ez], true).add(cyl(.4, .33, .24, 10), [ex, hy, ez - .06], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, hy, ez - .2]).add(cyl(.2, .16, .18, 8), [ex - s * .04, hy - .01, ez - .2], front).add(box(.15, .15, .15), [ex - s * .04 + .07, hy + .07, ez - .27]);
    // lid rests hidden above the eye and drops to blink or squint
    P('eye_lid_' + n, 'head_or_core', C.teal, [ex, hy + .44, ez - .2]).add(box(.86, .16, .3), [ex, hy + .47, ez - .12]);
    P('brow_' + n, 'head_or_core', C.gold, [ex, hy + .62, ez]).add(beam([s * .12, hy + .56, ez - .12], [s * .55, hy + .73, ez - .12], .2, .28, .07)).add(beam([s * .5, hy + .73, ez - .12], [s * .98, hy + .58, ez + .02], .18, .26, .06));
    P('ear_bolt_' + n, 'head_or_core', C.gold, [s * 1.2, 11.85, 0]).add(cyl(.34, .34, .28, 6), [s * 1.3, 11.85, 0], side).add(cyl(.18, .18, .24, 4), [s * 1.5, 11.85, 0], side);
  }

  /* ---- tricorn hat ---- */
  P('hat', 'head_or_core', C.navy, [0, 12.75, 0])
    .add(shell([[12.55, 1.34, 1.18], [12.95, 1.3, 1.14], [13.45, 1.05, .95], [13.8, .55, .52]], 10, 2.4, () => true, true))
    .add(prism([[-2.3, 13.28], [-1.5, 12.62], [0, 12.55], [1.5, 12.62], [2.3, 13.28], [1.45, 13.22], [.75, 13.75], [0, 13.95], [-.75, 13.75], [-1.45, 13.22]], .36, -1.02))
    .add(prism([[-1.45, 13.25], [-1.0, 12.62], [0, 12.5], [1.0, 12.62], [1.45, 13.25], [.8, 13.2], [0, 13.7], [-.8, 13.2]], .36, 1.0));
  for (const s of [-1, 1]) map.hat.add(beam([s * 2.2, 13.2, -1.0], [s * 1.36, 13.18, 1.05], .34, .34, .08));
  const ht = P('hat_trim', 'hat', C.gold, [0, 13.2, -1.0]);
  ht.add(tube([[-2.3, 13.28, -1.2], [-1.45, 13.22, -1.2], [-.75, 13.75, -1.2], [0, 13.95, -1.2], [.75, 13.75, -1.2], [1.45, 13.22, -1.2], [2.3, 13.28, -1.2]], .12, 3));
  ht.add(tube([[-2.3, 13.28, -1.18], [-1.5, 12.62, -1.18], [0, 12.55, -1.18], [1.5, 12.62, -1.18], [2.3, 13.28, -1.18]], .11, 3));
  ht.add(tube([[-1.45, 13.25, 1.18], [-.8, 13.2, 1.18], [0, 13.7, 1.18], [.8, 13.2, 1.18], [1.45, 13.25, 1.18]], .1, 3));
  P('hat_badge', 'hat', C.gold, [0, 13.2, -1.26]).add(prism([[-.42, 13.58], [.42, 13.58], [.4, 13.05], [0, 12.72], [-.4, 13.05]], .2, -1.3));
  P('hat_bolt', 'hat_badge', C.yellow, [0, 13.2, -1.44]).add(prism([[-.02, 13.52], [.2, 13.52], [.04, 13.22], [-.16, 13.2]], .16, -1.45)).add(prism([[-.1, 13.28], [.17, 13.3], [-.14, 12.86]], .16, -1.46));
  P('hat_pipe', 'hat', C.copper, [-1.3, 13.2, 0]).add(tube([[-1.15, 13.1, .1], [-1.6, 13.6, .1], [-2.05, 13.72, .1], [-2.45, 13.45, .1]], .17, 4)).add(cylAB([-2.35, 13.52, .1], [-2.6, 13.3, .1], .25, .25, 6));

  /* ---- epaulettes, shoulders, upper arms ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('shoulder_' + n, 'body', C.teal, [s * 2.2, 9.7, 0]).add(ball(s * 2.45, 9.62, 0, .82, 10));
    const ep = P('epaulette_' + n, 'shoulder_' + n, C.gold, [s * 2.6, 10.4, 0]);
    ep.add(loft([[10.22, 1.0, 1.02], [10.46, 1.04, 1.06], [10.66, .7, .74]], 10, 2.4), [s * 2.72, 0, 0]);
    for (let i = 0; i < 5; i++) { const a = -1.4 + i * .7; ep.add(box(.3, .62, .26), [s * (2.72 + Math.cos(a) * 1.0), 9.98 + jit(), Math.sin(a) * 1.02], [0, -s * a, 0]); }
    P('arm_' + n, 'body', C.dark, [s * 2.55, 9.55, 0]).add(cylAB([s * 2.7, 9.4, 0], [s * 3.4, 8.0, 0], .62, .56, 8)).add(cyl(.66, .66, 1.1, 8), [s * 3.45, 7.85, 0], side);
    P('arm_band_' + n, 'arm_' + n, C.gold, [s * 3.05, 8.7, 0]).add(cylAB([s * 2.92, 8.96, 0], [s * 3.17, 8.46, 0], .8, .8, 8));
  }
  /* right arm: teal forearm with three copper fingers */
  P('forearm_R', 'arm_R', C.teal, [3.45, 7.85, 0]).add(cylAB([3.45, 7.8, 0], [3.82, 6.2, -.25], .76, .94, 10));
  const cf = P('cuff_R', 'forearm_R', C.gold, [3.7, 6.7, -.15]);
  cf.add(cylAB([3.6, 7.16, -.09], [3.66, 6.9, -.13], .96, .96, 10)).add(cylAB([3.8, 6.3, -.23], [3.86, 6.02, -.28], 1.1, 1.1, 10)).add(washer(.18, .38, .24, 6), [3.72, 6.7, -.98]);
  const fg = P('fingers_R', 'forearm_R', C.copper, [3.85, 6.0, -.3]);
  fg.add(cyl(.62, .62, .4, 6), [3.86, 5.86, -.3]);
  for (const [dx, dz] of [[-.45, -.2], [.05, -.52], [.48, -.08]]) fg.add(cylAB([3.86 + dx * .7, 5.85, -.3 + dz * .7], [3.9 + dx, 5.15, -.34 + dz], .24, .22, 5)).add(cylAB([3.9 + dx, 5.2, -.34 + dz], [3.86 + dx * .5, 4.68, -.36 + dz * .7], .21, .15, 5));
  /* left arm: the spyglass cannon */
  const s0 = [-3.45, 7.85, 0], sd = norm([-.42, -.72, -.55]), sp = k => add(s0, mul(sd, k));
  P('spyglass_L', 'arm_L', C.copper, s0).add(cylAB(sp(0), sp(1.3), .62, .68, 10)).add(cylAB(sp(1.2), sp(2.55), .86, .9, 10));
  const sb = P('spyglass_bands', 'spyglass_L', C.gold, sp(1.3));
  for (const [a, b, r] of [[.05, .36, .8], [1.08, 1.42, 1.04], [2.4, 2.78, 1.08]]) sb.add(cylAB(sp(a), sp(b), r, r, 8));
  sb.add(tube([sp(.2), add(sp(.2), [-.9, .3, .3]), add(sp(1.2), [-1.0, .1, .2])], .15, 3));
  P('spyglass_lens', 'spyglass_L', G_.lens, sp(2.7), true).add(cylAB(sp(2.68), sp(2.94), .74, .58, 10));

  /* ---- legs ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.05, 5.15, 0], knee = [s * 1.45, 4.3, 0], ank = [s * 1.55, 2.3, 0];
    P('leg_' + n, 'body', C.gold, hip).add(cylAB([s * 1.0, 5.2, 0], [s * 1.45, 4.3, 0], .66, .68, 8));
    P('knee_' + n, 'leg_' + n, C.teal, knee).add(cyl(.82, .82, 1.2, 10), [s * 1.5, 4.3, 0], back);
    P('knee_ring_' + n, 'knee_' + n, C.gold, [s * 1.5, 4.3, -.62]).add(washer(.46, .68, .24, 8), [s * 1.5, 4.3, -.66]);
    P('knee_light_' + n, 'knee_' + n, G_.core, [s * 1.5, 4.3, -.66], true).add(cyl(.48, .32, .3, 8), [s * 1.5, 4.3, -.74], front);
    P('shin_' + n, 'leg_' + n, C.gold, knee).add(beam([s * 1.48, 3.85, 0], [s * 1.55, 2.2, 0], 1.34, 1.4, .36)).add(cylAB([s * 2.26, 3.9, .2], [s * 2.28, 2.2, .15], .17, .17, 6));
    P('foot_' + n, 'shin_' + n, C.teal, ank).add(loft([[.3, 1.14, 1.55, -.32], [.95, 1.08, 1.46, -.3], [1.45, .86, 1.0, -.1], [2.35, .76, .84, 0]], 10, 3), [s * 1.6, 0, 0]);
    const ft = P('foot_trim_' + n, 'foot_' + n, C.gold, ank);
    ft.add(loft([[0, 1.18, 1.6, -.32], [.34, 1.24, 1.66, -.32]], 10, 3), [s * 1.6, 0, 0]).add(cyl(.9, .9, .3, 8), [s * 1.6, 2.32, 0]);
    ft.add(box(1.5, .24, .3), [s * 1.6, 1.3, -1.36]);
  }

  /* ---- storm clouds with lightning, floating beside the shoulders ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', cx = s * 4.5, cy = 11.55;
    P('cloud_' + n, null, C.white, [cx, cy, .3]).add(ball(cx, cy, .3, .66, 7)).add(ball(cx + s * .66, cy - .15, .3, .46, 6)).add(ball(cx - s * .62, cy - .18, .3, .44, 6));
    P('bolt_' + n, 'cloud_' + n, C.yellow, [cx, cy - .55, .3]).add(prism([[cx - .02, cy - .5], [cx + .36, cy - .5], [cx + .06, cy - 1.12], [cx - .24, cy - 1.1]], .22, .3)).add(prism([[cx - .2, cy - .96], [cx + .28, cy - .94], [cx - .24, cy - 1.72]], .22, .3));
  }

  /* parts that never move against each other and share a colour become one MeshPart */
  for (const [name, from] of [['body_trim', ['body_bands', 'body_rivets', 'chest_gear']], ['hull_rail', ['hull_rail', 'hull_portholes', 'bow_ring']]]) {
    const src = from.map(n => map[n]), p = { name, parent: 'body', hex: src[0].hex, pivot: src[0].pivot.slice(), glow: false, tris: [].concat(...src.map(q => q.tris)) };
    for (const n of from) { parts.splice(parts.indexOf(map[n]), 1); delete map[n]; }
    parts.push(p); map[name] = p;
    for (const q of parts) if (from.includes(q.parent)) q.parent = name;
  }
  const HEAD = /^(head_or_core|mouth|eye_|brow_|ear_bolt|hat)/, hk = 1.16, grow = v => [v[0] * hk, 11.0 + (v[1] - 11.0) * hk, v[2] * hk];
  for (const p of parts) if (HEAD.test(p.name)) { p.pivot = grow(p.pivot); p.tris = p.tris.map(t => t.map(grow)); }
  // parents before children, because the exporter links each node to one that already exists
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));

  /* fit: one uniform scale so the height is exact and the proportions stay those of the reference */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size[1] / (bb.max[1] - bb.min[1]);
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k, (v[1] - off[1]) * k, (v[2] - off[2]) * k];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: [k, k, k], offset: off };
}
