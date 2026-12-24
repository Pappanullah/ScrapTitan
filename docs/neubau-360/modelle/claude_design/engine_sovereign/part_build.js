/* ---------- extra geometry for the CoreSovereign ---------- */
// cylinder between two points (the base kit only has axis aligned ones)
function cylAB(a, b, r0, r1, n) {
  const d = norm(sub(b, a)), u = norm(cross(d, Math.abs(d[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), v = cross(d, u);
  const ring = (c, r) => Array.from({ length: n }, (_, i) => { const t = i / n * Math.PI * 2; return add(c, add(mul(u, Math.cos(t) * r), mul(v, Math.sin(t) * r))); });
  const A = ring(a, r0), B = ring(b, r1), T = [];
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...quad(A[i], A[j], B[j], B[i])); }
  for (let i = 1; i < n - 1; i++) { T.push([A[0], A[i], A[i + 1]]); T.push([B[0], B[i], B[i + 1]]); }
  return orient(T, mul(add(a, b), .5));
}
// ring shaped outline drawn as one closed strip
const torus = (cx, cy, cz, rx, rz, r, n, m) => { const path = Array.from({ length: n + 1 }, (_, i) => { const a = i / n * Math.PI * 2; return [cx + Math.cos(a) * rx, cy, cz + Math.sin(a) * rz]; }); return tube(path, r, m); };
// thick braided rope: two strands twisting around one smooth path, which reads as a braid at any distance
function braid(ctrl, r, twist, n, turns, phase, sides) {
  const path = spline(ctrl, n);
  return tube(path.map((p, i) => { const d = norm(sub(path[Math.min(i + 1, n - 1)], path[Math.max(i - 1, 0)])), u = norm(cross(d, [1, 0, 0])), v = cross(d, u), a = i / (n - 1) * turns * Math.PI * 2 + phase;
    return add(p, add(mul(u, Math.cos(a) * twist), mul(v, Math.sin(a) * twist))); }), r, sides || 4);
}
// thick curved cloth: rows = [y, half width, z]; the sides bend forward so it wraps the back
function sheet(rows, cols, th) {
  const F = rows.map(([y, w, z]) => Array.from({ length: cols }, (_, i) => { const u = i / (cols - 1) * 2 - 1; return [u * w, y + (Math.abs(u) < .01 ? 0 : 0), z - .55 * u * u + .12 * Math.cos(u * Math.PI * 3)]; }));
  const B = F.map(r => r.map(v => [v[0], v[1], v[2] + th])), T = [];
  for (let r = 0; r < rows.length - 1; r++) for (let i = 0; i < cols - 1; i++) {
    T.push(...quad(F[r][i], F[r][i + 1], F[r + 1][i + 1], F[r + 1][i]));
    T.push(...quad(B[r][i], B[r + 1][i], B[r + 1][i + 1], B[r][i + 1])); }
  const edge = (a, b, c, d) => T.push(...quad(a, b, c, d));
  for (let i = 0; i < cols - 1; i++) { edge(F[0][i], B[0][i], B[0][i + 1], F[0][i + 1]); const l = rows.length - 1; edge(F[l][i], F[l][i + 1], B[l][i + 1], B[l][i]); }
  for (let r = 0; r < rows.length - 1; r++) { edge(F[r][0], F[r + 1][0], B[r + 1][0], B[r][0]); const l = cols - 1; edge(F[r][l], B[r][l], B[r + 1][l], F[r + 1][l]); }
  return T;
}

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X], alongX = [0, X, 0];
  const jit = () => (rand() - .5) * .05;
  // surface depth of the barrel chest at (x, y): used to glue decals and rivets onto it
  const TR = [[6.2, 1.3, 1.15], [7.0, 1.85, 1.55], [8.2, 2.35, 1.75], [9.1, 2.3, 1.62], [9.75, 1.75, 1.2], [10.05, .98, .78]];
  const zs = (x, y, g) => { let i = 0; while (i < TR.length - 2 && TR[i + 1][0] < y) i++; const a = TR[i], b = TR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))), rx = a[1] + (b[1] - a[1]) * k, rz = a[2] + (b[2] - a[2]) * k;
    return g * rz * Math.pow(Math.max(0, 1 - Math.pow(Math.abs(x) / rx, 2.8)), 1 / 2.8); };

  /* ---- torso ---- */
  P('body', null, C.navy, [0, 5.9, 0]).add(shell(TR, 14, 2.8, () => true, true));
  const trim = P('chest_trim', 'body', C.gold, [0, 8.6, 0]);
  trim.add(tube([[-1.75, 9.05, zs(1.75, 9.05, -1) - .02], [-1.1, 8.95, zs(1.1, 8.95, -1) - .02], [0, 9.25, zs(0, 9.25, -1) - .02], [1.1, 8.95, zs(1.1, 8.95, -1) - .02], [1.75, 9.05, zs(1.75, 9.05, -1) - .02]], .11, 3));
  for (const s of [-1, 1]) for (const [x, y] of [[1.55, 8.4], [1.35, 7.35], [.95, 6.75]]) trim.add(rivet([s * x, y + jit(), zs(x, y, -1)], [0, 0, -1], .14));
  for (const s of [-1, 1]) for (const [x, y] of [[1.2, 7.2]]) trim.add(rivet([s * x, y + jit(), zs(x, y, 1)], [0, 0, 1], .14));

  /* weak point 1: the big gear on the chest, the second defining shape after the crown */
  const gy = 7.95, gz = zs(0, gy, -1) - .02;
  P('chest_gear', 'body', C.gold, [0, gy, gz]).add(gear(1.1, .86, .3, 8), [0, gy, gz], [0, 0, .18]).add(washer(.52, .72, .28, 8), [0, gy, gz - .17]);
  P('weak_core_1', 'chest_gear', G_.core, [0, gy, gz - .2], true).add(cyl(.56, .4, .36, 9), [0, gy, gz - .24], front);

  /* ---- waist, belt, hips ---- */
  P('waist', 'body', C.brown, [0, 5.9, 0]).add(cyl(1.15, 1.25, .34, 8), [0, 6.1, 0]).add(cyl(1.0, 1.1, .3, 8), [0, 5.8, 0]);
  P('belt', 'body', C.pink, [0, 5.35, 0]).add(loft([[5.05, 1.6, 1.22], [5.35, 1.72, 1.32], [5.68, 1.5, 1.14]], 14, 2.8));
  const bt = P('belt_trim', 'belt', C.gold, [0, 5.36, -1.3]);
  for (const s of [-1, 1]) for (const x of [.4, 1.05]) bt.add(rivet([s * x, 5.36, -1.32 + (x > 1 ? .08 : 0)], [0, 0, -1], .15));
  P('pelvis', 'body', C.navyDark, [0, 4.8, 0]).add(loft([[4.15, .55, .7], [4.55, 1.2, .98], [5.1, 1.35, 1.05]], 10, 3));
  P('neck', 'body', C.brown, [0, 9.9, 0]).add(cyl(.82, .78, .5, 8), [0, 10.1, 0]);
  P('collar', 'body', C.gold, [0, 9.95, 0]).add(torus(0, 9.93, 0, 1.12, .92, .16, 10, 3));

  /* ---- head ---- */
  P('head_or_core', 'body', C.navy, [0, 10.15, 0]).add(shell([[10.15, .9, .85], [10.55, 1.18, 1.06], [11.45, 1.24, 1.12], [12.05, 1.14, 1.04], [12.35, .85, .8]], 14, 2.7, () => true, true));
  // gold jaw guard frames the face from ear to ear
  P('jaw_guard', 'head_or_core', C.gold, [0, 10.4, 0])
    .add(tube([[-1.25, 11.45, -.35], [-1.2, 10.75, -.75], [-.82, 10.34, -1.06], [0, 10.24, -1.16], [.82, 10.34, -1.06], [1.2, 10.75, -.75], [1.25, 11.45, -.35]], .21, 4))
    .add(bev(1.2, .5, .34, .14), [0, 10.27, -1.12]);
  P('mouth', 'head_or_core', C.pupil, [0, 10.72, -1.12]).add(tube([[-.36, 10.82, -1.1], [-.18, 10.7, -1.15], [0, 10.66, -1.16], [.18, 10.7, -1.15], [.36, 10.82, -1.1]], .08, 4));
  const ch = P('cheeks', 'head_or_core', C.blush, [0, 10.95, -1.05]);
  for (const s of [-1, 1]) ch.add(cyl(.2, .16, .16, 6), [s * .86, 10.9, -1.04], [-X, s * -.22, 0]);
  const ey = 11.33;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .5, ez = -1.12;
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, ez], true).add(cyl(.37, .31, .22, 10), [ex, ey, ez - .03], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .16]).add(cyl(.22, .18, .16, 8), [ex - s * .05, ey - .01, ez - .16], front);
    P('eye_glint_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .25]).add(box(.16, .16, .16), [ex - s * .05 + .08, ey + .08, ez - .2]);
    P('eye_lid_' + n, 'head_or_core', C.navy, [ex, ey + .42, ez - .16]).add(box(.8, .16, .3), [ex, ey + .45, ez - .07]);
    P('brow_' + n, 'head_or_core', C.navyDark, [ex, ey + .58, ez]).add(cylAB([s * .2, ey + .52, ez - .06], [s * .52, ey + .64, ez - .06], .11, .11, 4)).add(cylAB([s * .48, ey + .64, ez - .06], [s * .86, ey + .53, ez + .04], .11, .09, 4));
    P('ear_gear_' + n, 'head_or_core', C.gold, [s * 1.24, 11.25, 0]).add(washer(.24, .52, .26, 8), [s * 1.33, 11.25, 0], alongX).add(cyl(.28, .28, .3, 6), [s * 1.52, 11.25, 0], side);
    // exhaust horns: up and out, this is what puffs steam
    P('pipe_' + n, 'head_or_core', C.copper, [s * 1.3, 11.4, .15]).add(tube([[s * 1.2, 11.35, .2], [s * 1.75, 11.35, .2], [s * 2.02, 11.6, .2], [s * 2.05, 12.15, .2]], .2, 6));
    P('pipe_rim_' + n, 'pipe_' + n, C.gold, [s * 2.05, 12.1, .2]).add(cyl(.28, .3, .26, 8), [s * 2.05, 12.2, .2]);
  }

  /* ---- crown: the defining feature, deliberately oversized ---- */
  const cy = 12.42;
  const cr = P('crown', 'head_or_core', C.gold, [0, 12.2, 0]);
  cr.add(cyl(1.08, 1.2, .62, 12), [0, cy, 0]);
  for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2 + Math.PI / 2, c = Math.cos(a), s = Math.sin(a), hi = i % 3 === 0 ? 14.02 : 13.72;
    cr.add(cylAB([c * 1.02, cy + .2, s * 1.02], [c * 1.22, hi - .24, s * 1.22], .42, .1, 4));
    cr.add(box(.3, .3, .3), [c * 1.24, hi - .16, s * 1.24], [0, -a + Math.PI / 4, 0]); }
  cr.add(torus(0, cy - .3, 0, 1.2, 1.2, .11, 10, 3));
  const cg = P('crown_gears', 'crown', C.goldDeep, [0, cy, -1.15]);
  cg.add(gear(.38, .28, .18, 6), [0, cy + .04, -1.19]);
  for (const s of [-1, 1]) cg.add(washer(.08, .24, .18, 6), [s * .72, cy + .03, -.93], [0, -s * .66, 0]);
  P('weak_core_3', 'crown', G_.core, [0, cy + .04, -1.25], true).add(cyl(.18, .12, .2, 8), [0, cy + .04, -1.35], front);

  /* ---- shoulders, arms, hands ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', px = s * 2.5;
    P('pauldron_' + n, 'body', C.navy, [s * 1.9, 9.1, 0]).add(shell(ballRings(8.95, 1.4, 1.28, 1.36, [-12, 22, 52, 78]), 12, 2.3, () => true, true), [px, 0, 0]);
    P('pauldron_rim_' + n, 'pauldron_' + n, C.gold, [px, 8.8, 0]).add(torus(px, 8.72, 0, 1.39, 1.35, .17, 12, 3));
    P('pauldron_gear_' + n, 'pauldron_' + n, C.goldDeep, [s * 2.55, 9.2, -1.25]).add(washer(.16, .42, .24, 8), [s * 2.55, 9.18, -1.28]);
    P('shoulder_light_' + n, 'pauldron_' + n, G_.core, [s * 3.7, 9.15, 0], true).add(cyl(.36, .22, .3, 8), [s * 3.8, 9.15, 0], [0, 0, -s * X]);
    P('arm_' + n, 'body', C.brown, [s * 2.3, 8.7, 0]).add(cylAB([s * 2.35, 8.75, 0], [s * 2.78, 7.0, 0], .52, .48, 8)).add(cyl(.56, .56, .8, 8), [s * 2.8, 6.9, 0], side);
    P('elbow_light_' + n, 'arm_' + n, G_.core, [s * 3.28, 6.9, 0], true).add(cyl(.34, .22, .26, 8), [s * 3.3, 6.9, 0], [0, 0, -s * X]);
    P('forearm_' + n, 'arm_' + n, C.navy, [s * 2.8, 6.9, 0]).add(cylAB([s * 2.82, 6.8, 0], [s * 3.04, 5.35, -.12], .72, .95, 9));
    P('cuff_' + n, 'forearm_' + n, C.gold, [s * 2.95, 5.9, -.08]).add(cylAB([s * 2.86, 6.52, -.02], [s * 2.9, 6.24, -.05], .9, .9, 8)).add(cylAB([s * 3.0, 5.62, -.1], [s * 3.06, 5.24, -.14], 1.08, 1.08, 8)).add(cyl(.26, .26, .2, 6), [s * 2.95, 5.9, -.95], front);
    const hd = P('hand_' + n, 'forearm_' + n, C.gold, [s * 3.06, 5.2, -.14]);
    hd.add(bev(1.2, .74, 1.06, .22), [s * 3.1, 4.86, -.16]);
    for (const dx of [-.33, 0, .33]) hd.add(cylAB([s * 3.1 + dx, 4.65, -.34], [s * 3.12 + dx, 3.98, -.5], .19, .15, 5));
    hd.add(cylAB([s * 2.66, 5.02, -.34], [s * 2.42, 4.4, -.62], .2, .15, 5));
  }

  /* ---- braided ropes from the collar over the shoulders and down the back ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const A = [[s * .62, 8.95, -1.5], [s * 1.2, 9.75, -1.05], [s * 1.45, 10.2, .1], [s * 1.25, 9.35, 1.55], [s * 1.05, 6.6, 2.1], [s * 1.2, 3.1, 2.45]];
    const B = [[s * 1.55, 9.9, .75], [s * 1.9, 8.6, 1.6], [s * 2.25, 6.0, 2.0], [s * 2.55, 2.7, 2.2]];
    const rp = P('rope_' + n, 'body', C.pink, [s * 1.4, 9.9, .2]);
    for (const ph of [0, Math.PI]) rp.add(braid(A, .21, .15, 10, 3, ph)).add(braid(B, .2, .14, 6, 2, ph, 3));
    P('rope_tips_' + n, 'rope_' + n, C.gold, [s * 1.8, 3.0, 2.35]).add(cylAB([s * 1.2, 3.2, 2.45], [s * 1.23, 2.45, 2.52], .42, .45, 8)).add(cylAB([s * 2.55, 2.8, 2.2], [s * 2.62, 2.05, 2.25], .4, .43, 8));
  }
  const cape = P('cape', 'body', C.magenta, [0, 9.5, 1.1]);
  const PAN = [[9.55, .9, 1.7, 1.3], [7.6, 1.0, 2.5, 1.9], [5.0, .8, 2.65, 1.98], [2.3, .7, 3.0, 2.1]];
  for (const s of [-1, 1]) { const V = PAN.map(([y, a, b, z]) => [[s * a, y, z], [s * (a + b) / 2, y, z - .06], [s * b, y, z - .5]]), Bk = V.map(row => row.map(v => [v[0], v[1], v[2] + .2]));
    const q = (a, b, c, d) => cape.add(s > 0 ? quad(a, b, c, d) : quad(a, d, c, b));
    for (let i = 0; i < 3; i++) for (let k = 0; k < 2; k++) { q(V[i][k], V[i][k + 1], V[i + 1][k + 1], V[i + 1][k]); q(Bk[i][k], Bk[i + 1][k], Bk[i + 1][k + 1], Bk[i][k + 1]); }
    for (let k = 0; k < 2; k++) { q(V[0][k], Bk[0][k], Bk[0][k + 1], V[0][k + 1]); q(V[3][k], V[3][k + 1], Bk[3][k + 1], Bk[3][k]); }
    for (let i = 0; i < 3; i++) { q(V[i][0], V[i + 1][0], Bk[i + 1][0], Bk[i][0]); q(V[i][2], Bk[i][2], Bk[i + 1][2], V[i + 1][2]); } }

  /* weak point 2: glowing gear on the back */
  P('back_gear', 'body', C.gold, [0, 8.1, 1.75]).add(gear(.98, .76, .32, 7), [0, 8.1, 1.82]).add(washer(.46, .64, .24, 6), [0, 8.1, 2.02]);
  P('weak_core_2', 'back_gear', G_.core, [0, 8.1, 2.0], true).add(cyl(.5, .34, .34, 8), [0, 8.1, 2.12], back);

  /* ---- legs ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * .85, 4.5, 0], knee = [s * 1.05, 2.8, 0];
    P('leg_' + n, 'body', C.navy, hip).add(cylAB([s * .82, 4.6, 0], [s * 1.05, 2.9, 0], .62, .66, 10));
    P('knee_' + n, 'leg_' + n, C.gold, [s * 1.1, 2.72, -.72]).add(washer(.4, .64, .34, 8), [s * 1.1, 2.72, -.88]);
    P('knee_light_' + n, 'knee_' + n, G_.core, [s * 1.1, 2.72, -.92], true).add(cyl(.42, .28, .3, 10), [s * 1.1, 2.72, -.96], front);
    P('shin_' + n, 'leg_' + n, C.navy, knee).add(beam([s * 1.08, 2.95, .02], [s * 1.18, .9, 0], 1.55, 1.6, .42, 1.0));
    P('foot_' + n, 'shin_' + n, C.navyDark, [s * 1.15, .95, 0]).add(loft([[.3, 1.02, 1.42, -.3], [.78, .99, 1.34, -.26], [1.2, .78, .95, -.07]], 10, 3), [s * 1.24, 0, 0]);
    P('foot_trim_' + n, 'foot_' + n, C.pink, [s * 1.15, .3, 0]).add(loft([[0, 1.06, 1.47, -.3], [.34, 1.1, 1.5, -.3]], 12, 3), [s * 1.24, 0, 0]);
  }

  /* ---- four little planets floating around the head ---- */
  const ORB = [[-3.75, 10.9, -.2], [3.75, 10.9, -.2], [-3.2, 12.8, .3], [3.2, 12.8, .3]];
  ORB.forEach(([x, y, z], i) => { const k = i < 2 ? 1 : .86, tilt = [.38, 0, (x < 0 ? 1 : -1) * .45];
    P('orb_' + (i + 1), null, G_.core, [x, y, z], true).add(shell(ballRings(0, .44 * k, .44 * k, .44 * k, [-60, -20, 20, 60]), 8, 2, () => true, true), [x, y, z]);
    P('orb_ring_' + (i + 1), 'orb_' + (i + 1), C.gold, [x, y, z]).add(torus(0, 0, 0, .72 * k, .72 * k, .085, 8, 3), [x, y, z], tilt);
  });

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
