/* ---------- builder ----------
   Reference mapping: front view of ref_01, 15.4 px = 1 stud. The character faces -Z, so screen right is -X = its own left (L). */
function sphereish(rx, ry, rz, seg, rings, y0, y1) { // squashed sphere or a band of it (y0..y1 in -1..1)
  const T = [], a0 = Math.asin(y0 === undefined ? -1 : y0), a1 = Math.asin(y1 === undefined ? 1 : y1);
  const V = (i, j) => { const la = a0 + (a1 - a0) * j / rings, lo = i / seg * Math.PI * 2; return [Math.cos(la) * Math.cos(lo) * rx, Math.sin(la) * ry, Math.cos(la) * Math.sin(lo) * rz]; };
  for (let j = 0; j < rings; j++) for (let i = 0; i < seg; i++) {
    const a = V(i, j), b = V(i + 1, j), c = V(i + 1, j + 1), d = V(i, j + 1);
    if (len(sub(a, b)) > 1e-3) T.push([a, b, c]); if (len(sub(c, d)) > 1e-3) T.push([a, c, d]);
  }
  for (const [j, s] of [[0, -1], [rings, 1]]) { const y = V(0, j)[1]; if (len(sub(V(0, j), V(1, j))) < 1e-3) continue;
    for (let i = 0; i < seg; i++) T.push(...orient([[[0, y, 0], V(i, j), V(i + 1, j)]], [0, y - s, 0])); }
  return orient(T, [0, (Math.sin(a0) + Math.sin(a1)) * ry / 2, 0]);
}
function lathe(profile, seg, zs) { // profile: [radius, y] from bottom to top, closed with caps
  const T = [], V = (i, k) => { const a = i / seg * Math.PI * 2; return [Math.cos(a) * profile[k][0], profile[k][1], Math.sin(a) * profile[k][0] * (zs || 1)]; };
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

function build(spec) {
  const C = spec.palette, G0 = spec.glow, D = spec.dims, rand = rng(spec.seed), parts = [], map = {}, smooth = [];
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // axis Z, narrow end to -Z
  const flip = t => t.map(tr => tr.map(v => [-v[0], v[1], -v[2]]));
  const jit = () => (rand() - .5) * .14;
  const riv = (p, at, n, r) => p.add(rivet([at[0] + jit(), at[1] + jit(), at[2]], norm(n), r));
  const drip = (p, x, y, z, l0, r0) => { const l = l0 * .68, r = r0 * 1.28; p.add(cyl(r * .55, r, l, 5), [x, y - l / 2, z]).add(sphereish(r * 1.15, r * 1.3, r * 1.15, 5, 3), [x, y - l, z]); };

  /* ---- torso ---- */
  const body = P('body', null, C.metal, [0, 9, 0]);
  const prof = [[2.8, 8.3], [4.3, 9.3], [4.95, 10.9], [4.6, 12.6], [5.0, 13.8], [5.8, 15.6], [5.6, 17.0], [4.2, 18.3], [2.2, 18.9]];
  body.add(lathe(prof, 18, .8));
  P('pelvis', 'body', C.dark, [0, 8.5, 0]).add(bev(6.6, 1.9, 4.8, .6), [0, 8.0, 0]);
  const hose = P('waist_hoses', 'body', C.brown, [0, 9.1, 0]);
  hose.add(washerY(3.6, 4.65, .55, 14, .8), [0, 9.2, 0]).add(washerY(4.4, 5.25, .5, 14, .8), [0, 12.9, 0]);
  P('collar', 'body', C.brass, [0, 18.4, 0]).add(washerY(2.2, 4.4, .55, 16, .82), [0, 18.35, 0]);
  const br = P('body_rivets', 'body', C.brassLight, [0, 14, 0]);
  for (const a of [-.95, -.62, .62, .95]) for (const [y, r] of [[10.4, 4.88], [13.9, 5.08], [17.0, 5.64]]) riv(br, [Math.sin(a) * r, y, -Math.cos(a) * r * .8], [Math.sin(a), 0, -Math.cos(a)], .24);
  const patch = P('rust_patches', 'body', C.rust, [0, 13, 0]);
  for (const [a, y, r, s] of [[-.8, 11.6, 4.75, .75], [.95, 14.6, 5.3, .6], [2.3, 11.0, 4.8, .9], [-2.5, 17.0, 5.5, .7]])
    patch.add(sphereish(s, s * .8, .28, 5, 3), [Math.sin(a) * r, y, -Math.cos(a) * r * .8], [0, -a, 0]);

  /* ---- chest plate, back plate and the gears they hide ---- */
  P('inner_gears', 'body', C.brown, [0, 15.9, -4.35]).add(gear(1.35, 1.05, .5, 8), [-1.5, 15.9, -4.35]).add(gear(.95, .72, .5, 6), [.9, 15.4, -4.35]).add(gear(.7, .52, .5, 6), [2.3, 16.6, -4.2]);
  P('armor_plate_5', 'body', C.metal, [0, 17.3, -4.6]).add(bev(6.6, 2.7, 1.0, .9), [0, 15.9, -4.6]);
  const cr = P('chest_rivets', 'armor_plate_5', C.brassLight, [0, 17.3, -5.1]);
  for (const x of [-2.6, -.9, .9, 2.6]) for (const y of [15.0, 16.8]) riv(cr, [x, y, -5.1], [0, 0, -1], .2);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('gear_decals_' + n, 'armor_plate_5', C.brassLight, [s * 2.55, 15.9, -5.2]).add(gear(.85, .62, .35, 7), [s * 2.55, 15.9, -5.2]).add(disc(.28, .28, .3, 6), [s * 2.55, 15.9, -5.4]); }
  P('armor_plate_6', 'body', C.metalDark, [0, 17.2, 4.5]).add(bev(8.2, 5.2, 1.1, .5), [0, 14.8, 4.35]);
  const bkr = P('back_rivets', 'armor_plate_6', C.brassLight, [0, 17.2, 4.9]);
  for (const x of [-3.5, -1.3, 1.3, 3.5]) for (const y of [12.8, 16.8]) riv(bkr, [x, y, 4.9], [0, 0, 1], .22);

  /* ---- belly hatch with the chest core ---- */
  const cy = D.coreY, fz = -4.05;
  P('hatch_frame', 'body', C.brass, [0, cy, fz]).add(washer(2.55, 3.05, .7, 20), [0, cy, fz + .05]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', a0 = s < 0 ? X : -X, pt = (r, a) => [Math.cos(a) * r, cy + Math.sin(a) * r];
    const door = P('hatch_door_' + n, 'body', C.brassLight, [s * 2.55, cy, fz - .3]);
    for (let i = 0; i < 5; i++) { const a = a0 + i * Math.PI / 5, b = a + Math.PI / 5; door.add(prism([pt(1.2, a), pt(2.15, a), pt(2.15, b), pt(1.2, b)], fz - .65, fz - .15)); }
    for (let i = 0; i < 4; i++) { const a = a0 + (i + .5) * Math.PI / 4; door.add(box(.66, .58, .5), [Math.cos(a) * 2.32, cy + Math.sin(a) * 2.32, fz - .42], [0, 0, a - X]); }
    P('hatch_pin_' + n, 'hatch_door_' + n, C.brown, [s * 1.7, cy, fz - .7]).add(rivet([s * 1.7, cy + .65, fz - .65], [0, 0, -1], .24)).add(rivet([s * 1.7, cy - .65, fz - .65], [0, 0, -1], .24));
  }
  P('weak_core_1', 'body', G0.core, [0, cy, fz - .2], true).add(disc(1.75, 1.3, .7, 18), [0, cy, fz - .2]);

  /* ---- back core ---- */
  P('back_gear', 'body', C.brass, [0, 14.8, 5.0]).add(gear(2.5, 2.0, .55, 9), [0, 14.8, 5.05]);
  P('weak_core_2', 'body', G0.core, [0, 14.8, 5.3], true).add(flip(disc(1.45, 1.05, .65, 16)), [0, 14.8, 5.5]);

  /* ---- head ---- */
  const HY = D.headY, fzH = -3.6;
  P('neck', 'body', C.brown, [0, 18.6, 0]).add(cyl(2.1, 1.9, 1.1, 10), [0, 18.9, 0]);
  P('head', 'neck', C.metal, [0, 19.1, 0]).add(bev(8.8, 4.7, 6.8, 1.25), [0, HY + .1, -.2]);
  P('jaw', 'head', C.metalDark, [0, 20.1, fzH + .3]).add(bev(7.2, 1.5, 1.0, .4), [0, 19.5, fzH]);
  P('mouth', 'jaw', C.pupil, [0, 19.6, fzH - .5]).add(tube([[-1.7, 19.85, fzH - .52], [-.85, 19.55, fzH - .6], [0, 19.45, fzH - .62], [.85, 19.55, fzH - .6], [1.7, 19.85, fzH - .52]], .14, 5));
  const jr = P('jaw_rivets', 'jaw', C.brassLight, [0, 19.5, fzH - .5]);
  for (const x of [-3.0, -2.35, 2.35, 3.0]) riv(jr, [x, 19.45, fzH - .5], [0, 0, -1], .18);
  const ey = 21.25, ez = fzH - .15, ex0 = D.eyeX;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * ex0;
    P('eye_ring_' + n, 'head', C.brass, [ex, ey, ez]).add(washer(1.3, 1.62, .55, 14), [ex, ey, ez - .05]);
    P('eye_' + n, 'head', G0.eye, [ex, ey, ez], true).add(disc(1.36, 1.24, .45, 18), [ex, ey, ez]);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [ex, ey, ez - .25]).add(disc(1.08, 1.0, .2, 16), [ex - s * .06, ey - .03, ez - .26]);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .4]).add(disc(.62, .56, .18, 12), [ex - s * .1, ey - .05, ez - .38]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .5]).add(disc(.26, .22, .16, 8), [ex - s * .1 + .28, ey + .3, ez - .48]);
    P('eyelid_' + n, 'head', C.metalDark, [ex, ey + 1.55, ez - .3]).add(tube([[ex - 1.15, ey + 1.42, ez - .1], [ex, ey + 1.86, ez - .28], [ex + 1.15, ey + 1.42, ez - .1]], .24, 4));
    P('ear_' + n, 'head', C.brass, [s * 4.4, 21, 0]).add(cyl(1.3, 1.3, .8, 14), [s * 4.6, 21, 0], [0, 0, X]).add(washerX(.6, 1.0, .35, 9), [s * 5.05, 21, 0]);
    P('ear_slot_' + n, 'ear_' + n, C.brown, [s * 5.1, 21, 0]).add(box(.35, .28, 1.5), [s * 5.1, 21, 0], [s * .6, 0, 0]);
  }

  /* ---- mushroom cap: the one feature that is exaggerated ---- */
  const CR = D.capR, CY = D.capY;
  const cp = [[CR * .9, CY - .35], [CR, CY + .3], [CR * .975, CY + 1.4], [CR * .86, CY + 3.0], [CR * .66, CY + 4.5], [CR * .38, CY + 5.45], [CR * .07, CY + 5.8]];
  const cap = P('cap', 'head', C.cap, [0, CY, 0]); cap.add(lathe(cp, 22));
  P('cap_gills', 'cap', G0.core, [0, CY - .3, 0], true).add(lathe([[CR * .42, CY - 1.3], [CR * .9, CY - .6], [CR * .91, CY - .3]], 20));
  const rib = P('gill_ribs', 'cap', C.rib, [0, CY - .5, 0]);
  for (let i = 0; i < 14; i++) { const a = i / 14 * Math.PI * 2; rib.add(box(.24, .2, CR * .44), [Math.cos(a) * CR * .645, CY - 1.02, Math.sin(a) * CR * .645], [-.16, X - a, 0]); }
  const capAt = (phi, y) => { let i = 1; while (i < cp.length - 2 && y > cp[i + 1][1]) i++; const [r0, y0] = cp[i], [r1, y1] = cp[i + 1], k = (y - y0) / (y1 - y0), r = r0 + (r1 - r0) * k;
    const n = norm([Math.sin(phi) * (y1 - y0), r0 - r1, Math.cos(phi) * (y1 - y0)]); return { p: [Math.sin(phi) * r, y, Math.cos(phi) * r], n }; };
  const spots = P('cap_spots', 'cap', C.spot, [0, CY + 3, 0]);
  for (const [phi, y, r] of [[3.14, 25.6, 1.35], [2.45, 24.3, .85], [3.85, 24.6, 1.1], [1.75, 26.4, 1.0], [4.6, 26.0, 1.25], [.3, 25.3, 1.4], [-.75, 24.5, .9], [1.0, 24.4, .75], [2.6, 27.7, .75], [4.1, 28.0, .8], [.9, 27.6, .9], [5.6, 27.5, .7]]) {
    const q = capAt(phi, y), th = Math.acos(q.n[1]), ph = Math.atan2(q.n[0], q.n[2]);
    spots.add(sphereish(r, .34, r, 7, 2, -.3, 1), add(q.p, mul(q.n, .02)), [th, ph, 0]); }
  const leaves = P('cap_leaves', 'cap', C.leaf, [0, CY + 1, 0]);
  const leaf = (at, r) => leaves.add(prism([[-.75, 0], [-.3, .5], [.95, .2], [.3, -.4]], -.1, .1), at, r);
  for (const [phi, y] of [[1.45, 24.1], [-1.5, 24.3], [2.3, 27.0], [-2.9, 28.4], [.2, 28.2]]) { const q = capAt(phi, y), at = add(q.p, mul(q.n, .2));
    leaf(at, [0, phi - X, .7]); leaf(at, [0, phi - X, 2.2]); }
  // the big brass chimney of the reference (L) and a small second vent for the brief (R)
  for (const [n, x, y, z, h, r, lean] of [['L', -4.3, 28.35, -.4, 2.5, .75, .2], ['R', 4.6, 27.7, 2.6, 1.5, .55, -.25]]) {
    const up = [Math.sin(lean), Math.cos(lean), 0], at = k => add([x, y - .6, z], mul(up, k));
    P('exhaust_pipe_' + n, 'cap', C.brass, [x, y - .5, z]).add(cyl(r, r, h, 10), at(h / 2), [0, 0, -lean]).add(cyl(r * 1.4, r * 1.4, .45, 10), at(h), [0, 0, -lean]);
    P('pipe_band_' + n, 'exhaust_pipe_' + n, C.brown, at(h * .4)).add(cyl(r * 1.28, r * 1.28, .35, 10), at(h * .4), [0, 0, -lean]);
  }

  /* ---- arms, shoulder armour, moss, flowers ---- */
  const AX = D.armX;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', sh = [s * 5.6, 16.7, 0], el = [s * (AX - .5), 13.2, 0];
    P('arm_' + n, 'body', C.metalDark, sh).add(beam(sh, el, 2.0, 2.2, .5)).add(bev(2.9, 3.4, 3.3, .8), [s * (AX - .1), 11.5, 0]);
    P('arm_rings_' + n, 'arm_' + n, C.brass, el).add(cyl(1.45, 1.45, .7, 12), [s * (AX - .45), 13.35, 0]).add(cyl(1.55, 1.55, .6, 12), [s * AX, 9.7, 0]);
    P('hand_' + n, 'arm_' + n, C.metal, [s * AX, 9.5, 0]).add(bev(3.2, 2.2, 3.4, .75), [s * (AX + .1), 8.35, 0]);
    const f = P('fingers_' + n, 'hand_' + n, C.brass, [s * (AX + .1), 7.6, 0]);
    for (const z of [-1.1, 0, 1.1]) f.add(bev(1.5, 1.7, .9, .3), [s * (AX + .35), 6.75, z], [0, 0, -s * .18]);
    f.add(bev(.9, 1.6, 1.0, .3), [s * (AX - 1.35), 7.3, -1.0], [0, 0, s * .45]);
    const pad = P('armor_plate_' + (s < 0 ? 1 : 2), 'arm_' + n, C.metal, [s * 6.4, 17.2, 0]);
    pad.add(sphereish(2.9, 2.6, 3.2, 12, 5, -.25, 1), [s * 7.5, 16.6, 0]);
    P('pad_rim_' + n, pad.name, C.brass, [s * 7.5, 16.1, 0]).add(washerY(2.35, 3.15, .55, 14, 1.08), [s * 7.5, 16.0, 0]);
    const pr = P('pad_rivets_' + n, pad.name, C.brassLight, [s * 7.5, 17, -3]);
    for (const a of [-.7, 0, .7]) riv(pr, [s * 7.5 + Math.sin(a) * 2.75, 17.1, -Math.cos(a) * 3.05], [Math.sin(a), .25, -Math.cos(a)], .22);
    P('moss_' + n, pad.name, C.moss, [s * 7.4, 18.8, 0]).add(sphereish(2.3, .9, 2.5, 10, 4), [s * 7.35, 18.85, 0]).add(sphereish(1.2, .7, 1.2, 7, 3), [s * 8.5, 18.4, -1.3]);
    const sl = P('slime_' + n, pad.name, G0.slime, [s * 7.4, 18.6, -2.6], true);
    drip(sl, s * 6.4, 18.5, -2.6, 1.7, .3); drip(sl, s * 7.6, 18.7, -2.95, 2.8, .36); drip(sl, s * 8.9, 18.3, -2.35, 1.2, .28); drip(sl, s * 9.9, 18.3, .6, 1.9, .3);
    const gd = P('forearm_slime_' + n, 'arm_' + n, G0.slime, [s * AX, 12.8, -1.7], true);
    drip(gd, s * (AX - .6), 12.9, -1.7, 1.1, .26); drip(gd, s * (AX + .4), 12.6, -1.72, 1.9, .3);
    const guard = P('armor_plate_' + (s < 0 ? 3 : 4), 'arm_' + n, C.metal, [s * (AX + 1.35), 12.8, 0]);
    guard.add(bev(1.0, 3.0, 3.7, .35), [s * (AX + 1.55), 11.4, 0]).add(gear(.95, .72, .4, 7), [s * (AX + 2.15), 11.4, 0], [0, X, 0]);
    const petals = (name, hex, x, y, z, r) => { const p = P(name, pad.name, hex, [x, y - 1, z]);
      for (let i = 0; i < 5; i++) { const a = i / 5 * Math.PI * 2 + .3; p.add(bev(r, r * .62, .3, .12), [x + Math.cos(a) * r * .72, y + Math.sin(a) * r * .72, z], [0, 0, a]); }
      p.add(cyl(.14, .14, 1.3, 5), [x, y - .75, z + .1]);
      P(name.replace(/_(L|R)$/, '_heart_$1'), name, hex === C.yellow ? C.brown : C.yellow, [x, y, z - .2]).add(disc(r * .42, r * .34, .35, 8), [x, y, z - .22]); };
    petals('flower_pink_' + n, C.pink, s * 8.2, 20.2, -1.0, .8);
    petals('flower_yellow_' + n, C.yellow, s * 9.45, 19.5, .2, .6);
  }

  /* ---- frogs: one looks forward on the left shoulder, one looks back on the right ---- */
  for (const [n, x, y, z, dir, plate] of [['L', -6.0, 20.3, -.3, -1, 'armor_plate_1'], ['R', 2.4, 19.0, 4.2, 1, 'body']]) {
    const F = (v) => [x + v[0], y + v[1], z + dir * v[2]];
    const fr = P('frog_' + n, plate, C.frog, F([0, -1, 0]));
    fr.add(sphereish(1.15, 1.0, .95, 9, 5), F([0, 0, 0])).add(sphereish(1.25, .72, .9, 9, 4), F([0, .85, .15]));
    for (const s of [-1, 1]) fr.add(bev(.6, .55, 1.3, .2), F([s * 1.05, -.72, .25]), [0, s * dir * .35, 0]).add(bev(.4, 1.1, .4, .14), F([s * .55, -.62, .8]));
    const bel = P('frog_belly_' + n, 'frog_' + n, C.frogBelly, F([0, -.2, .8])); bel.add(sphereish(.78, .76, .3, 7, 4), F([0, -.16, .78]));
    const ew = P('frog_eyes_' + n, 'frog_' + n, C.white, F([0, 1.4, .4]));
    const fp = P('frog_pupils_' + n, 'frog_eyes_' + n, C.pupil, F([0, 1.42, .9]));
    for (const s of [-1, 1]) { ew.add(sphereish(.48, .5, .4, 6, 4), F([s * .66, 1.45, .55])); fp.add(sphereish(.25, .28, .15, 5, 3), F([s * .66, 1.45, .93])); }
    P('frog_mouth_' + n, 'frog_' + n, C.pupil, F([0, .72, 1.0])).add(tube([F([-.6, .82, .98]), F([0, .62, 1.06]), F([.6, .82, .98])], .09, 4));
  }

  /* ---- body slime ---- */
  const bs = P('body_slime', 'body', G0.slime, [0, 14, -4.6], true);
  drip(bs, -3.7, 14.3, -3.7, 1.8, .3); drip(bs, 3.2, 13.9, -3.9, 1.0, .26); drip(bs, -2.6, 9.9, -3.75, 1.0, .28); drip(bs, 3.9, 10.6, -3.25, 1.4, .3);

  /* ---- legs ---- */
  const LX = D.legX;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', x = s * LX, hip = [s * 2.8, 8.0, 0];
    P('leg_' + n, 'body', C.metalDark, hip).add(beam(hip, [x, 5.6, 0], 2.3, 2.4, .6)).add(bev(3.4, 3.6, 3.7, .9, 1.08), [x, 3.9, 0]);
    P('knee_' + n, 'leg_' + n, C.brass, [x, 5.9, -1.6]).add(disc(1.25, 1.05, .8, 12), [x, 5.9, -1.75]).add(cyl(.75, .75, 3.9, 10), [x, 5.9, 0], [0, 0, X]).add(cyl(1.6, 1.6, .5, 12), [x, 6.9, 0]);
    P('foot_' + n, 'leg_' + n, C.metal, [x, 2.4, 0]).add(bev(4.3, 2.0, 5.2, .8), [x, 1.55, -.6]);
    P('sole_' + n, 'foot_' + n, C.brass, [x, .6, -.6]).add(bev(4.55, .75, 5.5, .28), [x, .38, -.6]).add(bev(4.0, .45, .5, .15), [x, 2.35, -2.55]);
    P('armor_plate_' + (s < 0 ? 7 : 8), 'leg_' + n, C.metal, [x, 5.0, -2.1]).add(bev(3.0, 2.3, .7, .28), [x, 3.85, -2.1]).add(rivet([x - .9, 4.5, -2.45], [0, 0, -1], .2)).add(rivet([x + .9, 4.5, -2.45], [0, 0, -1], .2)).add(rivet([x, 3.2, -2.45], [0, 0, -1], .2));
  }
  P('weak_core_3', 'knee_R', G0.core, [LX, 5.9, -2.1], true).add(disc(.85, .65, .65, 14), [LX, 5.9, -2.3]);

  for (const [n, c] of [['body', [0, 13.5, 0]], ['cap', [0, CY + .5, 0]], ['cap_gills', [0, CY + 9, 0]], ['moss_L', [-7.5, 17.5, 0]], ['moss_R', [7.5, 17.5, 0]], ['armor_plate_1', [-7.5, 16.6, 0]], ['armor_plate_2', [7.5, 16.6, 0]]]) if (n !== 'cap_gills') map[n].smooth = c;

  /* ---- fit to the reference box: factors stay near 1, footprint centred, feet on Y 0 ---- */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { if (p.smooth) p.smooth = fit(p.smooth); p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  for (const p of parts) REST[p.name] = p.pivot;
  return { spec, parts, map, fitScale: k };
}
