/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X];
  const jit = () => (rand() - .5) * .06;

  /* ---- the heart furnace: one puffy heart, the shape that reads at 32 px ----
     outline = right half of the front silhouette (x, y), mirrored for the left half */
  const HALF = [[0, 11.15], [.65, 11.72], [1.45, 11.98], [2.3, 11.82], [2.92, 11.2], [3.14, 10.3], [3.06, 9.25], [2.72, 8.1], [2.42, 6.95], [1.95, 5.85], [1.4, 5.05], [.72, 4.58], [0, 4.45]];
  const OUT = HALF.concat(HALF.slice(1, -1).reverse().map(p => [-p[0], p[1]]));
  const CY = 8.7;
  // layers front to back: [z, how much of the outline is left]
  const LAYER = [[-2.4, .5], [-2.1, .79], [-1.4, .95], [-.55, 1], [.55, 1], [1.45, .89], [2.05, .52]];
  const ring = ([z, s]) => OUT.map(p => [p[0] * s, CY + (p[1] - CY) * s, z]);
  const heart = () => { const R = LAYER.map(ring), T = [];
    for (let l = 0; l < R.length - 1; l++) for (let i = 0; i < OUT.length; i++) { const j = (i + 1) % OUT.length;
      const c = [0, CY, (R[l][i][2] + R[l + 1][i][2]) / 2]; T.push(...orient(quad(R[l][i], R[l][j], R[l + 1][j], R[l + 1][i]), c)); }
    for (const l of [0, R.length - 1]) { const c = [0, CY, LAYER[l][0]];
      for (let i = 0; i < OUT.length; i++) { const j = (i + 1) % OUT.length; T.push(...orient([[c, R[l][i], R[l][j]]], [0, CY, 0])); } }
    return T; };
  // surface depth of the heart at (x, y), used to glue decals and rivets on it. g = -1 front, +1 back
  const zs = (x, y, g) => {
    const dx = x, dy = y - CY, d = Math.hypot(dx, dy) || .001; let hit = 1;
    for (let i = 0; i < OUT.length; i++) { const a = [OUT[i][0], OUT[i][1] - CY], b = [OUT[(i + 1) % OUT.length][0], OUT[(i + 1) % OUT.length][1] - CY];
      const ex = b[0] - a[0], ey = b[1] - a[1], den = dx * ey - dy * ex; if (Math.abs(den) < 1e-9) continue;
      const t = (a[0] * ey - a[1] * ex) / den, u = (a[0] * dy - a[1] * dx) / den; if (t > 0 && u >= -1e-6 && u <= 1 + 1e-6) { hit = t; break; } }
    const s = Math.min(1, 1 / hit), L = g < 0 ? LAYER.slice(0, 4).reverse() : LAYER.slice(4);
    for (let i = 0; i < L.length - 1; i++) if (s <= L[i][1] && s >= L[i + 1][1]) { const k = (L[i][1] - s) / (L[i][1] - L[i + 1][1] || 1); return L[i][0] + (L[i + 1][0] - L[i][0]) * k; }
    return L[L.length - 1][0];
  };
  const stud = (p, x, y, g, r) => p.add(rivet([x, y, zs(x, y, g)], [0, 0, g], r || .13));

  P('body', null, C.red, [0, 4.6, 0]).add(heart());
  const seam = P('body_seams', 'body', C.redDark, [0, CY, 0]);
  for (const s of [-1, 1]) {
    seam.add(tube([[s * 1.15, 11.4], [s * 2.0, 10.1], [s * 1.9, 8.0], [s * .9, 6.1], [s * .3, 5.2]].map(q => [q[0], q[1], zs(q[0], q[1], -1) - .02]), .1, 3));
  }
  P('body_collar', 'body', C.gold, [0, 10.42, -1.6]).add(tube([[-2.25, 11.55], [-1.15, 10.78], [0, 10.42], [1.15, 10.78], [2.25, 11.55]].map(q => [q[0], q[1], zs(q[0], q[1], -1) - .06]), .17, 3));
  const rv = P('body_rivets', 'body', C.gold, [0, CY, 0]);
  for (const s of [-1, 1]) {
    for (const [x, y] of [[2.55, 9.0], [1.3, 6.0]]) stud(rv, s * x + jit(), y + jit(), -1);
    for (const [x, y] of [[1.2, 11.35], [2.5, 10.3], [2.2, 8.0], [1.3, 6.2], [.35, 5.0]]) stud(rv, s * x + jit(), y + jit(), 1);
  }
  P('pelvis', 'body', C.dark, [0, 5.0, 0]).add(loft([[3.75, .75, .7], [4.25, 1.55, 1.05], [5.0, 1.15, .95]], 12, 3));

  /* ---- furnace window: the weak point and the one thing to remember, drawn oversized ---- */
  const wy = 8.55, wz = -2.28, R0 = 1.34, R1 = 1.8;
  const wr = P('window_rim', 'body', C.gold, [0, wy, wz]);
  wr.add(washer(R0, R1, .46, 14), [0, wy, wz]);
  for (let i = 0; i < 8; i++) { const a = (i + .5) / 8 * Math.PI * 2; wr.add(rivet([Math.cos(a) * 1.6, wy + Math.sin(a) * 1.6, wz - .23], [0, 0, -1], .12)); }
  P('furnace_back', 'body', C.soot, [0, wy, -2.1]).add(cyl(R0 + .03, R0 + .03, .25, 12), [0, wy, -2.18], front);
  const flame = (pts, d, z, k) => prism(pts.map(p => [p[0] * k, wy + p[1] * k]), d, z);
  P('weak_core_1', 'body', G_.fire, [0, wy - .5, -2.36], true)
    .add(flame([[-1.22, -.42], [-1.08, .3], [-.72, .02], [-.46, .9], [-.14, .24], [.14, 1.12], [.42, .3], [.74, .72], [.88, .06], [1.2, .26], [1.22, -.42], [.62, -1.14], [-.62, -1.14]], .2, -2.38, 1));
  P('fire_heart', 'weak_core_1', G_.pale, [0, wy - .6, -2.52], true)
    .add(flame([[-.8, -.62], [-.52, -.16], [-.26, -.34], [.06, .52], [.3, -.22], [.58, -.02], [.8, -.6], [.38, -1.0], [-.4, -1.0]], .18, -2.54, 1));
  const sh = P('window_shine', 'body', C.shine, [-.0, wy + .6, -2.6]);
  sh.add(tube([[.98, wy + .2, -2.56], [.82, wy + .66, -2.56], [.45, wy + .98, -2.56]], .09, 4)).add(cyl(.11, .11, .16, 6), [1.03, wy - .14, -2.56], front);

  /* chest fittings: pressure gauge on one side, glowing cog on the other */
  const gx = 1.82, gy = 10.55, gz = zs(gx, gy, -1) - .12;
  P('gauge_rim', 'body', C.gold, [gx, gy, gz]).add(washer(.3, .5, .34, 8), [gx, gy, gz]).add(cylAB([gx - .1, gy - .45, gz], [gx - .25, gy - 1.05, gz + .12], .12, .12, 5));
  P('gauge_face', 'gauge_rim', C.white, [gx, gy, gz]).add(cyl(.34, .34, .2, 8), [gx, gy, gz - .04], front);
  P('gauge_needle', 'gauge_rim', C.soot, [gx, gy, gz - .18]).add(box(.34, .17, .17), [gx + .11, gy + .1, gz - .18], [0, 0, .75]);
  const cx = -2.0, cy = 10.25, cz = zs(cx, cy, -1) - .1;
  P('chest_gear', 'body', C.gold, [cx, cy, cz]).add(gear(.74, .56, .34, 7), [cx, cy, cz]).add(washer(.3, .48, .2, 8), [cx, cy, cz - .2]);
  P('weak_core_3', 'chest_gear', G_.core, [cx, cy, cz], true).add(cyl(.34, .24, .34, 8), [cx, cy, cz - .25], front);

  /* cog on the back: third weak point */
  const bz = 2.05, by = 9.25;
  P('back_gear', 'body', C.gold, [0, by, bz]).add(gear(1.14, .9, .36, 8), [0, by, bz + .04]).add(washer(.5, .74, .28, 8), [0, by, bz + .28]);
  P('weak_core_2', 'back_gear', G_.core, [0, by, bz], true).add(cyl(.55, .4, .34, 8), [0, by, bz + .34], back);

  /* copper plumbing: back pipes, side loops under the arms */
  const bp = P('back_pipes', 'body', C.copper, [0, 9.0, 1.7]);
  for (const s of [-1, 1]) {
    bp.add(tube([[s * .95, by, 2.08], [s * 1.6, 9.3, 2.0], [s * 1.95, 9.9, 1.75], [s * 2.6, 10.3, 1.0]], .18, 3));
    bp.add(tube([[s * .7, 8.4, 2.05], [s * 1.4, 7.6, 1.85], [s * 2.3, 7.4, 1.05], [s * 2.9, 7.9, .3]], .18, 3));
  }
  const sp = P('side_pipes', 'body', C.copper, [0, 7.0, -.6]);
  for (const s of [-1, 1]) {
    sp.add(tube([[s * 1.85, 6.85, -1.2], [s * 2.65, 6.7, -1.1], [s * 3.15, 7.15, -.75], [s * 3.05, 8.3, -.45], [s * 2.6, 8.9, -.4]], .19, 4));
    sp.add(tube([[s * 1.55, 6.15, -1.05], [s * 2.35, 5.8, -.85], [s * 2.8, 6.25, -.35], [s * 2.35, 7.0, -.1]], .16, 3));
  }
  const pf = P('pipe_flanges', 'body', C.gold, [0, 7.0, -.6]);
  for (const s of [-1, 1]) pf.add(cylAB([s * 1.78, 6.87, -1.2], [s * 2.02, 6.83, -1.18], .31, .31, 6)).add(cylAB([s * 3.07, 7.6, -.62], [s * 3.06, 7.9, -.56], .31, .31, 6));

  for (const t of bp.tris) for (let i = 0; i < 3; i++) t[i] = [t[i][0], t[i][1], t[i][2] + .14];

  /* chimney behind one shoulder, brick with brass cap */
  const c0 = [-2.0, 10.4, 1.1], c1 = [-2.35, 14.05, 1.25], cl = k => add(c0, mul(sub(c1, c0), k));
  P('chimney', 'body', C.brick, c0).add(cylAB(c0, c1, .66, .66, 8));
  const cb = P('chimney_bricks', 'chimney', C.brickDark, cl(.6));
  for (const k of [.42, .6, .78]) cb.add(cylAB(cl(k), cl(k + .035), .71, .71, 6));
  P('chimney_cap', 'chimney', C.gold, c1).add(cylAB(cl(.92), cl(1.02), .86, .86, 10)).add(cylAB(cl(1.015), cl(1.1), .72, .72, 10));

  /* ---- head: small, friendly, red cap over an amber face ---- */
  P('neck', 'body', C.dark, [0, 11.0, -.2]).add(cyl(.62, .62, .75, 10), [0, 11.2, -.25]);
  P('head_or_core', 'body', C.face, [0, 11.25, -.25]).add(loft([[11.32, .66, .66, -.3], [11.55, .9, .86, -.3], [12.45, .96, .9, -.3], [12.95, .94, .88, -.28]], 12, 3));
  P('helmet', 'head_or_core', C.red, [0, 12.9, -.25]).add(loft([[12.86, 1.02, .96, -.28], [13.35, .98, .92, -.26], [13.72, .72, .68, -.25], [13.92, .3, .3, -.25]], 12, 2.4));
  const ht = P('helmet_trim', 'head_or_core', C.gold, [0, 12.9, -.25]);
  ht.add(torus(0, 12.9, -.28, 1.02, .96, .11, 12, 3)).add(rivet([0, 13.45, -1.13], [0, .2, -1], .13));
  const fz = -1.21;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .4, ey = 12.37;
    P('ear_bolt_' + n, 'head_or_core', C.gold, [s * .98, 12.2, -.25]).add(cyl(.34, .34, .3, 6), [s * 1.05, 12.2, -.25], side).add(cyl(.18, .18, .22, 4), [s * 1.27, 12.2, -.25], side);
    P('eye_ring_' + n, 'head_or_core', C.redDark, [ex, ey, fz]).add(washer(.29, .35, .2, 8), [ex, ey, fz]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, fz], true).add(cyl(.32, .27, .22, 10), [ex, ey, fz - .03], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, fz - .16]).add(cyl(.21, .18, .16, 6), [ex - s * .03, ey - .02, fz - .16], front).add(box(.15, .15, .15), [ex - s * .03 + .06, ey + .06, fz - .22]);
    // lid rests hidden above the eye and drops to blink or squint
    P('eye_lid_' + n, 'head_or_core', C.face, [ex, ey + .42, fz - .2]).add(box(.66, .16, .28), [ex, ey + .42, fz - .08]);
    P('brow_' + n, 'head_or_core', C.redDark, [ex, ey + .54, fz]).add(box(.62, .16, .22), [ex + s * .01, ey + .54, fz - .08], [0, 0, s * .12]);
  }
  // open smile: dark D shape, teeth on top, glowing tongue below
  P('mouth', 'head_or_core', C.soot, [0, 11.8, fz]).add(prism([[-.66, 12.0], [.66, 12.0], [.48, 11.66], [.22, 11.45], [-.22, 11.45], [-.48, 11.66]], .2, fz + .02));
  P('teeth', 'mouth', C.white, [0, 11.88, fz - .12]).add(box(1.0, .16, .15), [0, 11.91, fz - .1]);
  P('inner_mouth', 'mouth', G_.fire, [0, 11.6, fz - .12], true).add(prism([[-.26, 11.51], [.26, 11.51], [.15, 11.7], [-.15, 11.7]], .15, fz - .1));

  /* ---- shoulders and arms ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', px = s * 3.22;
    P('shoulder_vent_' + n, 'body', C.dark, [px, 10.6, 0]).add(cyl(.9, 1.0, .6, 8), [px, 10.55, 0]);
    const sho = P('shoulder_' + n, 'body', C.orange, [s * 2.6, 10.8, 0]);
    sho.add(loft([[10.62, 1.42, 1.48], [11.3, 1.5, 1.56], [12.0, 1.18, 1.24], [12.45, .62, .66]], 12, 2.3), [px, 0, 0]);
    P('shoulder_rim_' + n, 'shoulder_' + n, C.gold, [px, 10.65, 0]).add(torus(px, 10.66, 0, 1.45, 1.5, .2, 10, 3))
      .add(rivet([px + s * .75, 11.95, -.9], [s * .5, .6, -.6], .14)).add(rivet([px - s * .55, 12.0, -.9], [-s * .4, .6, -.7], .14)).add(rivet([px, 11.4, -1.52], [0, 0, -1], .13));
    const lz = -1.5, lx = px + s * .5, ly = 11.55;
    P('shoulder_gear_' + n, 'shoulder_' + n, C.gold, [lx, ly, lz]).add(gear(.66, .48, .3, 6), [lx, ly, lz + .06]);
    P('shoulder_light_' + n, 'shoulder_gear_' + n, G_.core, [lx, ly, lz], true).add(cyl(.33, .25, .26, 8), [lx, ly, lz - .14], front);

    const a0 = [s * 3.3, 10.5, 0], a1 = [s * 3.66, 8.75, 0];
    P('arm_' + n, 'body', C.orange, a0).add(cylAB(a0, a1, .82, .74, 8)).add(cyl(.74, .74, 1.1, 6), [s * 3.68, 8.6, 0], side);
    P('arm_band_' + n, 'arm_' + n, C.gold, [s * 3.45, 9.6, 0]).add(cylAB([s * 3.42, 9.9, 0], [s * 3.53, 9.4, 0], .94, .94, 8)).add(cyl(.34, .34, .3, 6), [s * 4.26, 8.6, 0], side);
    P('forearm_' + n, 'arm_' + n, C.orange, [s * 3.68, 8.6, 0]).add(cylAB([s * 3.72, 8.4, -.02], [s * 3.92, 6.3, -.16], .82, 1.06, 10));
    const cf = P('cuff_' + n, 'forearm_' + n, C.gold, [s * 3.85, 6.9, -.1]);
    cf.add(cylAB([s * 3.73, 8.25, -.04], [s * 3.76, 7.96, -.06], .98, .98, 8)).add(cylAB([s * 3.9, 6.55, -.15], [s * 3.93, 6.15, -.18], 1.22, 1.22, 10));
    cf.add(rivet([s * 3.9, 6.35, -1.29], [0, 0, -1], .13));
    P('wrist_light_' + n, 'forearm_' + n, G_.core, [s * 3.85, 7.3, -.95], true).add(cyl(.27, .22, .3, 6), [s * 3.85, 7.3, -.96], front);
    P('wrist_ring_' + n, 'forearm_' + n, C.gold, [s * 3.85, 7.3, -.9]).add(washer(.26, .42, .24, 6), [s * 3.85, 7.3, -.9]);
    const fi = P('fist_' + n, 'forearm_' + n, C.red, [s * 3.94, 6.1, -.18]);
    fi.add(bev(1.86, 1.45, 1.8, .46), [s * 3.98, 5.3, -.2]);
    for (let k = 0; k < 3; k++) fi.add(bev(.56, .72, .72, .18), [s * (3.98 - .6 + k * .6), 4.56, -.72]);
    fi.add(box(.46, .86, .66), [s * 3.02, 4.95, -.7], [0, 0, -s * .25]);
  }

  /* ---- legs: short and wide, so the heart sits low and heavy ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.15, 4.6, 0], kn = [s * 1.55, 3.2, 0], ank = [s * 1.65, 2.0, 0];
    P('leg_' + n, 'body', C.orange, hip).add(cylAB([s * 1.1, 4.7, 0], [s * 1.58, 3.45, 0], .78, .82, 8));
    P('shin_' + n, 'leg_' + n, C.orange, kn).add(loft([[1.9, .78, .8], [2.6, .72, .76], [3.55, .9, .9], [3.95, .72, .72]], 10, 3), [s * 1.6, 0, 0]);
    P('knee_' + n, 'shin_' + n, C.gold, [s * 1.6, 3.1, -.85]).add(cyl(.62, .52, .42, 8), [s * 1.6, 3.1, -.92], front).add(rivet([s * 1.6, 3.1, -1.13], [0, 0, -1], .18))
      .add(cyl(.34, .34, .3, 6), [s * 2.45, 3.1, 0], side);
    P('foot_' + n, 'shin_' + n, C.red, ank).add(loft([[.3, 1.08, 1.5, -.38], [.95, 1.04, 1.4, -.34], [1.5, .8, .95, -.12], [2.3, .74, .82, 0]], 10, 3), [s * 1.68, 0, 0]);
    const ft = P('foot_trim_' + n, 'foot_' + n, C.gold, ank);
    ft.add(loft([[0, 1.12, 1.55, -.38], [.36, 1.18, 1.61, -.38]], 10, 3), [s * 1.68, 0, 0]).add(torus(s * 1.68, 2.12, 0, .82, .9, .14, 8, 3));
    ft.add(tube([[s * 1.0, 1.0, -1.6], [s * 1.68, 1.16, -1.8], [s * 2.36, 1.0, -1.6]], .11, 3));
  }

  /* ---- lava of phases 2 and 3: hidden by the idle pose until the fight heats up ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', q = P('puddle_' + n, null, G_.fire, [s * 2.4, 0, -1.0], true);
    q.add(loft([[0, 1.25, 1.0, -1.6], [.2, 1.05, .82, -1.6]], 8, 2), [s * 2.3, 0, 0]).add(loft([[0, .46, .44, .2], [.18, .34, .32, .2]], 6, 2), [s * 3.6, 0, 0]).add(loft([[0, .34, .34, -2.6], [.17, .24, .24, -2.6]], 6, 2), [s * .75, 0, 0]);
  }
  const dr = P('lava_drips', 'body', G_.fire, [0, wy - R1, -2.3], true);
  for (const [x, len_, r] of [[-.75, .85, .17], [.05, 1.2, .21], [.8, .65, .15]]) {
    const top = wy - Math.sqrt(R1 * R1 - x * x) + .12;
    dr.add(cylAB([x, top, wz - .14], [x, top - len_, wz + .16], r * .7, r, 4)).add(cyl(r * 1.25, r * .5, r * 1.4, 5), [x, top - len_ - r * .4, wz + .16]);
  }

  const HEAD = /^(head_or_core|helmet|ear_bolt|eye_|brow_|mouth|teeth|inner_mouth)/, hk = 1.18, grow = v => [v[0] * hk, 11.2 + (v[1] - 11.2) * hk, -.25 + (v[2] + .25) * hk];
  for (const q of parts) if (HEAD.test(q.name)) { q.pivot = grow(q.pivot); q.tris = q.tris.map(t => t.map(grow)); }

  const WINDOW = /^(window_|furnace_back|weak_core_1|fire_heart|lava_drips)/;
  for (const q of parts) if (WINDOW.test(q.name)) { q.pivot[2] -= .35; q.tris = q.tris.map(t => t.map(v => [v[0], v[1], v[2] - .35])); }

  /* fit: one uniform scale so the height is exact and the proportions stay those of the reference */
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size[1] / (bb.max[1] - bb.min[1]);
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k, (v[1] - off[1]) * k, (v[2] - off[2]) * k];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: [k, k, k], offset: off };
}

