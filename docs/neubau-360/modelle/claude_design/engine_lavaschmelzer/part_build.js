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
