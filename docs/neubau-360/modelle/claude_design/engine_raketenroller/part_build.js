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

