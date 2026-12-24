/* ---------- builder ---------- */
// z of a loft surface at (x, y), so cracks and rivets sit exactly on the curved armour
function surf(rings, e, x, y, sz) {
  let i = 0; while (i < rings.length - 2 && y > rings[i + 1][0]) i++;
  const a = rings[i], b = rings[i + 1], t = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0])));
  const L = k => (a[k] || 0) + ((b[k] || 0) - (a[k] || 0)) * t, w = L(1), d = L(2), z = L(3);
  return z + sz * d * Math.pow(Math.max(0, 1 - Math.pow(Math.min(1, Math.abs(x) / w), e)), 1 / e);
}
function prism(pts, d) { // convex outline in XY, extruded along Z
  const T = [], F = pts.map(p => [p[0], p[1], d / 2]), B = pts.map(p => [p[0], p[1], -d / 2]);
  for (let i = 1; i < pts.length - 1; i++) T.push([F[0], F[i], F[i + 1]], [B[0], B[i + 1], B[i]]);
  for (let i = 0; i < pts.length; i++) { const j = (i + 1) % pts.length; T.push(...quad(B[i], B[j], F[j], F[i])); }
  return orient(T, [pts.reduce((s, p) => s + p[0], 0) / pts.length, pts.reduce((s, p) => s + p[1], 0) / pts.length, 0]);
}
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X];
  // a glowing crack: a zigzag of thin square bars lying half sunk in the surface
  const crack = (p, pts, w) => { for (let i = 0; i < pts.length - 1; i++) { const a = pts[i], v = sub(pts[i + 1], a), L = len(v), y = norm(v), x = norm(cross(y, [0, 0, 1])), z = cross(x, y), m = mul(add(a, pts[i + 1]), .5);
    p.add(box((w || .2) * (i ? .9 : 1.1), L + .06, .18).map(t => t.map(q => add(m, add(add(mul(x, q[0]), mul(y, q[1])), mul(z, q[2])))))); } };
  const jag = a => a.map(v => [v[0] + (rand() - .5) * .14, v[1] + (rand() - .5) * .14]);

  /* ---- torso: huge dark rock chest on a narrow waist ---- */
  const chestR = [[6.2, 1.45, 1.05], [7.0, 1.85, 1.35], [8.8, 2.55, 1.6], [9.8, 2.4, 1.5], [10.45, 1.5, 1.05]];
  const body = P('body', null, C.rock, [0, 5.6, 0]);
  body.add(loft(chestR, 14, 3)).add(loft([[4.7, .9, .75], [5.2, 1.6, 1.1], [5.9, 1.65, 1.12], [6.35, 1.3, .9]], 12, 3));
  P('body_joints', 'body', C.iron, [0, 9.3, 0]).add(cyl(.6, .6, 5.2, 8), [0, 9.3, .1], side).add(cyl(.55, .55, 3.0, 6), [0, 5.1, 0], side)
    .add(cyl(.95, 1.05, .6, 8), [0, 10.45, -.1]);
  const cb = P('cracks_body', 'body', G_.lava, [0, 8.2, -1.6], true);
  for (const s of [-1, 1]) {
    crack(cb, jag([[1.35, 9.75], [1.75, 9.2], [1.55, 8.7], [2.05, 8.15]]).map(q => [s * q[0], q[1], surf(chestR, 3, q[0], q[1], -1) - .02]));
    crack(cb, jag([[1.75, 9.2], [2.2, 9.35]]).map(q => [s * q[0], q[1], surf(chestR, 3, q[0], q[1], -1) - .02]), .17);
    crack(cb, jag([[1.7, 9.6], [1.2, 9.0], [1.8, 8.4], [1.45, 7.6]]).map(q => [s * q[0], q[1], surf(chestR, 3, q[0], q[1], 1) + .02]));
  }

  /* ---- leather apron, belt, anvil ---- */
  P('apron_top', 'body', C.leather, [0, 8.55, -1.6]).add(prism([[-1.25, 6.25], [1.25, 6.25], [1.55, 7.3], [1.3, 8.75], [-1.3, 8.75], [-1.55, 7.3]], .3), [0, 0, -1.6]);
  P('apron_skirt', 'body', C.leather, [0, 6.2, -1.5])
    .add(prism([[-1.35, 6.2], [1.35, 6.2], [1.5, 3.55], [.75, 3.3], [-.75, 3.3], [-1.5, 3.55]].reverse(), .28), [0, 0, -1.6]);
  const seam = P('apron_rivets', 'body', C.brass, [0, 6.2, -1.75]);
  for (const s of [-1, 1]) for (const [x, y] of [[1.15, 8.5], [1.25, 7.35], [1.2, 4.75], [1.25, 3.85]]) seam.add(rivet([s * x, y, -1.74], [0, 0, -1], .13));
  const straps = P('apron_straps', 'body', C.belt, [0, 8.7, -1.6]);
  for (const s of [-1, 1]) crack(straps, [[s * 1.05, 8.5, -1.74], [s * 1.5, 9.95, -1.47], [s * 1.35, 10.5, -.4]], .32);
  P('belt', 'body', C.belt, [0, 6.2, 0]).add(loft([[5.98, 1.78, 1.55, -.14], [6.55, 1.8, 1.57, -.14]], 14, 3.4));
  P('belt_buckle', 'belt', C.brass, [0, 6.26, -1.75]).add(washer(.3, .56, .24, 4), [0, 6.26, -1.8], [0, 0, X / 2]).add(box(.18, .58, .2), [0, 6.26, -1.83]);
  const anvil = P('anvil', 'body', C.steel, [0, 7.5, -1.75]);
  anvil.add(bev(2.3, .55, .85, .12), [.12, 8.12, -2.12]).add(prism([[-1.02, 8.38], [-2.0, 8.3], [-1.02, 7.88]], .55), [0, 0, -2.12])
    .add(bev(.95, .6, .6, .12, 1.2), [.1, 7.62, -2.05]).add(bev(1.7, .36, .75, .1), [.1, 7.22, -2.08]);

  /* chest core: brass gear around a cyan weak point */
  P('chest_gear', 'body', C.brass, [0, 9.3, -1.7]).add(gear(.98, .76, .32, 7), [0, 9.3, -1.66]);
  P('weak_core_1', 'chest_gear', G_.core, [0, 9.3, -1.8], true).add(cyl(.56, .4, .46, 8), [0, 9.3, -1.94], front);

  /* ---- head: friendly face in an iron helmet with brass braces ---- */
  const hz = -.55, fz = hz - 1.06;
  P('head_or_core', 'body', C.skin, [0, 10.4, hz]).add(loft([[10.35, .8, .82, hz], [10.8, 1.08, 1.06, hz], [11.95, 1.1, 1.08, hz], [12.3, .9, .9, hz]], 14, 3.4))
    .add(bev(.34, .36, .3, .12), [0, 11.1, fz - .08]);
  const jaw = P('jaw', 'head_or_core', C.iron, [0, 10.9, hz]);
  jaw.add(loft([[10.0, .7, .72, hz - .1], [10.3, 1.05, 1.05, hz - .06], [10.55, 1.17, 1.13, hz]], 12, 3.4));
  for (const s of [-1, 1]) jaw.add(bev(.26, 1.1, .6, .09), [s * 1.14, 11.05, hz - .4]);
  P('mouth_inner', 'head_or_core', G_.mouth, [0, 10.86, fz - .1], true).add(prism([[-.56, 10.98], [-.34, 10.66], [.34, 10.66], [.56, 10.98]], .24), [0, 0, fz - .1]);
  P('teeth', 'mouth_inner', C.ivory, [0, 10.96, fz - .2]).add(box(.7, .15, .18), [0, 10.9, fz - .16]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .5, ey = 11.45;
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, fz], true).add(cyl(.38, .34, .22, 10), [ex, ey, fz - .06], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, fz - .17]).add(cyl(.2, .15, .16, 8), [ex - s * .03, ey - .02, fz - .22], front);
    P('brow_' + n, 'head_or_core', C.belt, [ex, 11.9, fz - .1]).add(bev(.62, .17, .22, .06), [ex, 11.9, fz - .1], [0, 0, s * .1]);
  }
  const helm = P('helmet', 'head_or_core', C.iron, [0, 12.1, hz]);
  helm.add(loft([[11.95, 1.24, 1.22, hz], [12.45, 1.2, 1.18, hz], [12.9, .88, .86, hz], [13.12, .36, .36, hz]], 12, 2.7)).add(box(2.3, 1.35, .46), [0, 11.4, hz + 1.0]);
  const hb = P('helmet_band', 'helmet', C.brass, [0, 12.05, hz]);
  hb.add(loft([[11.9, 1.32, 1.3, hz], [12.24, 1.33, 1.31, hz]], 12, 3))
    .add(tube([[0, 12.1, hz - 1.26], [0, 12.62, hz - 1.14], [0, 13.04, hz - .64], [0, 13.2, hz], [0, 13.04, hz + .64], [0, 12.62, hz + 1.14], [0, 12.1, hz + 1.26]], .17, 4))
    .add(prism([[-.08, 11.62], [.08, 11.62], [.2, 12.05], [-.2, 12.05]], .2), [0, 0, fz - .2]);
  for (const x of [-.8, .8]) hb.add(rivet([x, 12.07, surf([[11, 1.33, 1.31, hz], [13, 1.33, 1.31, hz]], 3, x, 12, -1)], [x * .2, 0, -1], .12));
  P('helmet_pipe', 'helmet', C.copper, [-.45, 12.9, .1]).add(tube([[-.45, 12.8, .0], [-.7, 13.25, .25], [-1.0, 13.45, .45]], .2, 5))
    .add(cyl(.27, .27, .18, 8), [-1.04, 13.48, .48], [.55, 0, .75]);

  for (const p of parts) if (/^(head_or_core|jaw|mouth_inner|teeth|eye|brow|helmet)/.test(p.name)) {
    const f = v => [v[0] * 1.16, 10.25 + (v[1] - 10.25) * 1.14, hz + (v[2] - hz) * 1.12]; p.tris = p.tris.map(t => t.map(f)); p.pivot = f(p.pivot); }
  /* ---- backpack: brick chimney with a furnace and its hinged door, big cyan gear ---- */
  const cx = -1.75, cz = 1.95;
  P('furnace_box', 'body', C.copper, [cx, 9.6, 1.5]).add(bev(1.75, 2.3, 1.2, .2), [cx, 9.6, cz]);
  P('weak_core_3', 'furnace_box', G_.lava, [cx, 9.5, 2.55], true).add(bev(1.0, 1.05, .26, .2), [cx, 9.5, cz + .64]);
  const door = P('furnace_door', 'furnace_box', C.brass, [cx - .66, 9.5, 2.72]);
  door.add(washer(.72, .92, .2, 4), [cx, 9.5, cz + .8], [0, 0, X / 2]).add(box(.17, 1.1, .17), [cx, 9.5, cz + .82]);
  P('chimney', 'furnace_box', C.copper, [cx, 10.7, cz]).add(cyl(.88, .76, 2.4, 10), [cx, 11.9, cz]);
  P('chimney_rings', 'chimney', C.iron, [cx, 13.05, cz]).add(cyl(1.0, 1.0, .36, 8), [cx, 13.22, cz]).add(cyl(.92, .92, .22, 8), [cx, 12.2, cz]).add(cyl(.95, .95, .26, 8), [cx, 11.0, cz]);
  const cg = P('chimney_fire', 'chimney', G_.lava, [cx, 11.6, cz - .86], true);
  cg.add(prism([[-.3, 11.15], [.3, 11.15], [.3, 11.6], [0, 12.0], [-.3, 11.6]], .24), [cx, 0, cz - .82]);
  P('back_gear', 'body', C.brass, [.45, 8.6, 1.7]).add(gear(1.15, .9, .34, 8), [.45, 8.6, 1.68]);
  P('weak_core_2', 'back_gear', G_.core, [.45, 8.6, 1.8], true).add(cyl(.64, .46, .44, 10), [.45, 8.6, 1.98], back);
  P('back_gear_small', 'body', C.brass, [1.75, 9.7, 1.55]).add(gear(.55, .4, .26, 5), [1.75, 9.7, 1.56]);

  /* ---- arms: round pauldrons with brass rims, banded rock forearms; right fist is a hammer ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const sh = [s * 2.55, 9.5, 0], el = [s * 3.35, 7.85, 0], wr = [s * 3.75, 5.75, -.35], sx = s * 3.05;
    const domeR = [[8.95, 1.22, 1.3], [9.55, 1.34, 1.42], [10.3, 1.05, 1.12], [10.72, .45, .5]];
    P('shoulder_' + n, 'body', C.rock, sh).add(loft(domeR, 14, 2.6), [sx, 0, 0]);
    const rim = P('shoulder_rim_' + n, 'shoulder_' + n, C.brass, [sx, 9.0, 0]);
    rim.add(loft([[8.68, 1.3, 1.38], [9.08, 1.38, 1.46]], 14, 2.6), [sx, 0, 0])
      .add(tube([[sx - s * .95, 10.18, -.55], [sx - s * .2, 10.55, -.72], [sx + s * .55, 10.35, -.82], [sx + s * 1.1, 9.55, -.82]], .17, 4));
    for (const dx of [-.62, .0, .62]) rim.add(rivet([sx + dx, 8.88, surf([[8, 1.38, 1.46], [10, 1.38, 1.46]], 2.6, dx, 9, -1)], [dx * .4, 0, -1], .15));
    P('shoulder_gear_' + n, 'shoulder_' + n, C.brass, [sx + s * 1.25, 9.7, 0]).add(gear(.64, .48, .26, 6), [sx + s * 1.32, 9.7, 0], [0, s * X, 0]);
    P('shoulder_light_' + n, 'shoulder_gear_' + n, G_.core, [sx + s * 1.4, 9.7, 0], true).add(cyl(.33, .24, .26, 8), [sx + s * 1.52, 9.7, 0], [0, 0, -s * X]);
    const cs = P('cracks_shoulder_' + n, 'shoulder_' + n, G_.lava, [sx, 9.6, -1.4], true);
    crack(cs, jag([[-.5, 10.05], [-.1, 9.65], [-.4, 9.25]]).map(q => [sx + q[0], q[1], surf(domeR, 2.6, q[0], q[1], -1) - .02]));
    crack(cs, jag([[-.1, 9.65], [.45, 9.45]]).map(q => [sx + q[0], q[1], surf(domeR, 2.6, q[0], q[1], -1) - .02]), .17);
    P('arm_' + n, 'body', C.iron, sh).add(beam(sh, el, .95, 1.0, .28));
    P('elbow_' + n, 'arm_' + n, C.brass, el).add(cyl(.68, .68, 1.25, 8), el, side).add(cyl(.34, .34, 1.5, 6), el, side);
    const faR = [[5.65, .92, .98, -.34], [6.15, 1.1, 1.16, -.3], [7.3, .94, 1.0, -.1], [7.7, .62, .66, -.02]];
    const fx = s * 3.65;
    P('forearm_' + n, 'arm_' + n, C.rock, el).add(loft(faR, 12, 3.4), [fx, 0, 0]);
    const bd = P('forearm_bands_' + n, 'forearm_' + n, C.brass, [fx, 6.5, -.3]);
    bd.add(loft([[5.75, 1.08, 1.14, -.33], [6.18, 1.18, 1.24, -.3]], 10, 3.4), [fx, 0, 0]).add(loft([[7.0, 1.05, 1.11, -.14], [7.36, 1.0, 1.06, -.1]], 10, 3.4), [fx, 0, 0]);
    for (const dx of [-.5, .5]) bd.add(rivet([fx + dx, 5.96, -1.53], [0, 0, -1], .14)).add(rivet([fx + dx, 7.17, -1.22], [0, 0, -1], .12));
    const cf = P('cracks_forearm_' + n, 'forearm_' + n, G_.lava, [fx, 6.6, -1.3], true);
    crack(cf, jag([[-.45, 6.9], [.05, 6.6], [-.2, 6.3], [.35, 6.15]]).map(q => [fx + q[0], q[1], surf(faR, 3.4, q[0], q[1], -1) - .02]));
    P('hose_' + n, 'arm_' + n, C.copper, [s * 3.3, 9.0, .9]).add(tube([[s * 2.7, 9.0, .9], [s * 3.9, 8.75, 1.15], [s * 4.45, 7.9, .95], [s * 4.45, 7.0, .45], [s * 4.1, 6.6, .1]], .25, 5))
      .add(cyl(.34, .34, .28, 6), [s * 4.36, 6.9, .4], [-.5, 0, s * .45]);
  }
  for (const p of parts) if (/^(shoulder|cracks_shoulder)/.test(p.name)) { const s = /_L$/.test(p.name) ? -1 : 1, c = [s * 3.05, 9.6, 0];
    const f = v => [c[0] + (v[0] - c[0]) * 1.1, c[1] + (v[1] - c[1]) * 1.1, c[2] + (v[2] - c[2]) * 1.08]; p.tris = p.tris.map(t => t.map(f)); p.pivot = f(p.pivot); }
  /* left hand: heavy iron gauntlet with curled fingers */
  const hand = P('hand_L', 'forearm_L', C.iron, [-3.75, 5.7, -.35]);
  hand.add(bev(1.45, 1.15, 1.35, .38), [-3.75, 4.95, -.45]);
  for (let i = 0; i < 3; i++) { const x = -3.75 - .46 + i * .46; hand.add(bev(.42, .78, .46, .15), [x, 4.55, -1.1], [.18, 0, 0]).add(box(.38, .34, .66), [x, 4.14, -.8]); }
  hand.add(bev(.46, .95, .52, .15), [-2.92, 4.75, -.75], [0, 0, .22]);
  /* right hand: the signature hammer block, exaggerated on purpose */
  const hm = [4.35, 4.2, -.55], tilt = [0, 0, .22];
  const T_ = v => add(rot(v, tilt), hm);
  P('hammer_neck', 'forearm_R', C.iron, [3.75, 5.75, -.35]).add(cyl(.66, .74, .95, 10), [3.85, 5.55, -.4], [0, 0, .15]);
  const ham = P('hammer_head', 'forearm_R', C.rock, [3.9, 5.5, -.4]);
  ham.add(bev(3.0, 2.35, 2.55, .42), hm, tilt);
  const hbd = P('hammer_bands', 'hammer_head', C.brass, [3.9, 5.3, -.5]);
  hbd.add(bev(3.14, .42, 2.69, .12), T_([0, .34, 0]), tilt);
  for (const x of [-.75, .75]) hbd.add(rivet(T_([x, .34, -1.34]), [0, 0, -1], .17));
  const ch = P('cracks_hammer', 'hammer_head', G_.lava, hm, true);
  for (const path of [[[-1.3, .85], [-.6, -.15], [-.75, -.35], [-.2, -.9]], [[-.6, -.15], [.15, -.3], [.55, -.2], [1.2, -.35]], [[.55, -.2], [.4, -.85]]]) crack(ch, jag(path).map(q => T_([q[0], q[1], -1.28])), .24);
  for (const path of [[[-.8, -.5], [-.1, 0], [.9, .4]]]) crack(ch, path.map(q => T_([1.51, q[1], q[0]])), .24);

  for (const p of parts) if (/^(hammer|cracks_hammer)/.test(p.name)) { const c = [3.9, 5.5, -.45];
    const f = v => [c[0] + (v[0] - c[0]) * 1.15, c[1] + (v[1] - c[1]) * 1.12, c[2] + (v[2] - c[2]) * 1.12]; p.tris = p.tris.map(t => t.map(f)); p.pivot = f(p.pivot); }
  /* ---- legs: stubby rock pillars with brass knee rings and cyan lights ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.1, 5.1, 0], knee = [s * 1.5, 3.3, -.05], ank = [s * 1.7, 1.25, -.1];
    P('leg_' + n, 'body', C.iron, hip).add(beam(hip, knee, 1.15, 1.25, .34, 1.1));
    P('knee_' + n, 'leg_' + n, C.brass, knee).add(cyl(.7, .7, 1.5, 8), knee, side);
    P('leg_light_' + n, 'leg_' + n, G_.core, [s * 2.3, 3.3, -.05], true).add(cyl(.4, .3, .24, 8), [s * 2.36, 3.3, -.05], [0, 0, -s * X]);
    const shR = [[1.15, 1.02, 1.1, -.15], [1.7, 1.05, 1.1, -.12], [2.75, .78, .86, -.08], [3.05, .6, .68, -.08]];
    const lx = s * 1.68;
    P('shin_' + n, 'leg_' + n, C.rock, knee).add(loft(shR, 12, 3.4), [lx, 0, 0]);
    const ksc = P('cracks_shin_' + n, 'shin_' + n, G_.lava, [lx, 2.0, -1.2], true);
    crack(ksc, jag([[-.3, 2.6], [.15, 2.2], [-.15, 1.9], [.2, 1.55]]).map(q => [lx + q[0], q[1], surf(shR, 3.4, q[0], q[1], -1) - .02]));
    const ft = P('foot_' + n, 'shin_' + n, C.iron, ank);
    ft.add(loft([[0, 1.15, 1.55, -.45], [.45, 1.2, 1.6, -.45], [1.0, 1.02, 1.25, -.28], [1.35, .8, .9, -.12]], 12, 3.6), [s * 1.75, 0, 0]);
    P('foot_band_' + n, 'foot_' + n, C.brass, [s * 1.75, 1.1, -.2]).add(loft([[.96, 1.1, 1.34, -.28], [1.2, .98, 1.16, -.21]], 12, 3.6), [s * 1.75, 0, 0]);
  }
  /* fit to the target box: footprint centred, feet on Y 0 */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k };
}
