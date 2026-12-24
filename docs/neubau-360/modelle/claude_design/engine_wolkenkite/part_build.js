/* ---------- builder ----------
   Reference mapping: front view of ref_01, 1 studs = 42.7 px of the 3x crop. Screen right is -X. */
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
function ribbon(path, w, th) { // flat band following a path, widths across X
  const T = [], R = path.map(p => [[p[0] - w / 2, p[1], p[2] - th / 2], [p[0] + w / 2, p[1], p[2] - th / 2], [p[0] + w / 2, p[1], p[2] + th / 2], [p[0] - w / 2, p[1], p[2] + th / 2]]);
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < 4; k++) { const l = (k + 1) % 4; T.push(...orient(quad(R[i][k], R[i][l], R[i + 1][l], R[i + 1][k]), c)); } }
  T.push(...orient(quad(...R[0]), path[1]), ...orient(quad(...R[path.length - 1]), path[path.length - 2]));
  return T;
}
function bez(a, b, c, d, n) { return Array.from({ length: n + 1 }, (_, i) => { const t = i / n, u = 1 - t;
  return [0, 1, 2].map(k => u * u * u * a[k] + 3 * u * u * t * b[k] + 3 * u * t * t * c[k] + t * t * t * d[k]); }); }

function build(spec) {
  const C = spec.palette, G0 = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // face towards -Z
  const dot4 = (p, z, x, y, r) => p.add(rivet([x + (rand() - .5) * .06, y + (rand() - .5) * .06, z], [0, 0, z < 0 ? -1 : 1], r));

  const D = spec.dims, KY = D.kiteY, TOP = [0, D.kiteTop], BOT = [0, D.kiteBottom], W = D.kiteHalf;
  const CEN = [0, KY];
  const mid = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t];
  const BZ = D.basketZ, BY = D.basketY;

  /* ---- basket (body) ---- */
  const body = P('body', null, C.brass, [0, BY, BZ]);
  const prof = [[1.9, -3.3], [2.7, -2.9], [3.25, -2.0], [3.55, -.8], [3.6, .4], [3.45, 1.5], [3.25, 2.2]];
  body.add(lathe(prof, 20, .95), [0, BY, BZ]).add(cyl(.5, .5, 2.4, 6), [0, BY, -1.2], [-X, 0, 0]);
  const radAt = y => { for (let i = 0; i < prof.length - 1; i++) if (y <= prof[i + 1][1]) return prof[i][0] + (prof[i + 1][0] - prof[i][0]) * (y - prof[i][1]) / (prof[i + 1][1] - prof[i][1]); return prof[prof.length - 1][0]; };
  const weave = P('basket_weave', 'body', C.goldLight, [0, BY, BZ]);
  [-2.35, -1.55, .15, .95, 1.7].forEach((y, row) => { const r = radAt(y) - .06;
    for (let i = 0; i < 8; i++) { const a = -X + (i - 3.75 + (row % 2) * .5) * .36; // bricks on the visible front half
      if (Math.abs(a + X) < .5 && Math.abs(y) < 1.6) continue; // hidden behind the gear hatch
      weave.add(box(.95, .52, .24), [Math.cos(a) * r, BY + y, BZ + Math.sin(a) * r * .95], [0, -a - X, 0]); } });
  P('basket_hole', 'body', C.dark, [0, BY + 2.2, BZ]).add(lathe([[2.9, -.1], [2.9, .12]], 20, .95), [0, BY + 2.25, BZ]);
  const rim = P('armor_plate_5', 'body', C.gold, [0, BY + 2.6, BZ]);
  rim.add(washerY(2.9, 3.7, .95, 26, .95), [0, BY + 2.65, BZ]);
  P('armor_plate_6', 'body', C.copper, [0, BY - .7, BZ]).add(washerY(3.3, 3.78, .65, 26, .95), [0, BY - .7, BZ]);
  P('armor_plate_8', 'body', C.gold, [0, BY - 3.1, BZ]).add(lathe([[.7, -.75], [1.7, -.45], [2.15, .05], [2.0, .25]], 18, .95), [0, BY - 3.2, BZ]);
  const rr = P('rim_rivets', 'armor_plate_5', C.rivet, [0, BY + 2.6, BZ]);
  for (let i = 0; i < 9; i++) { const a = -X + (i - 4) * .34, n = [Math.cos(a), 0, Math.sin(a) * .95]; rr.add(rivet([n[0] * 3.68, BY + 2.65, BZ + n[2] * 3.68], norm(n), .26)); }

  /* ---- hatch on the front with the chest core ---- */
  const fz = BZ - 3.55, cy = BY + D.coreDy;
  P('hatch_gears', 'body', C.copper, [0, cy, fz + .2]).add(gear(1.25, .95, .25, 10), [0, cy, fz + .22]).add(disc(.45, .45, .2, 8), [0, cy, fz + .05]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const door = P('hatch_door_' + n, 'body', C.gold, [s * 1.9, cy, fz - .2]);
    const teeth = 10, a0 = s < 0 ? X : -X, pt = (r, a) => [s * 0 + Math.cos(a) * r, cy + Math.sin(a) * r];
    for (let i = 0; i < 6; i++) { const a = a0 + i * Math.PI / 6, b = a + Math.PI / 6;
      door.add(prism([pt(1.12, a), pt(1.85, a), pt(1.85, b), pt(1.12, b)], fz - .5, fz + .05)); }
    for (let i = 0; i < teeth / 2; i++) { const a = a0 + (i + .5) * Math.PI / 5;
      door.add(box(.62, .55, .5), [Math.cos(a) * 2.02, cy + Math.sin(a) * 2.02, fz - .22], [0, 0, a - X]); }
    P('hatch_pin_' + n, 'hatch_door_' + n, C.rivet, [s * 1.5, cy, fz - .55]).add(rivet([s * 1.5, cy + .55, fz - .5], [0, 0, -1], .22)).add(rivet([s * 1.5, cy - .55, fz - .5], [0, 0, -1], .22));
  }
  P('weak_core_1', 'body', G0.core, [0, cy, fz - .3], true).add(disc(1.16, .85, .75, 16), [0, cy, fz - .42]);

  /* ---- neck and head ---- */
  const HY = D.headY, HZ = D.headZ, HR = D.headR;
  P('neck', 'body', C.dark, [0, BY + 2.4, HZ]).add(cyl(1.05, .95, 1.3, 10), [0, BY + 3.0, HZ]).add(cyl(1.35, 1.35, .35, 10), [0, BY + 2.6, HZ]);
  P('head', 'neck', C.gold, [0, HY - HR + .2, HZ]).add(sphereish(HR, HR * .97, HR * .93, 20, 10, -.93, .72), [0, HY, HZ]);
  P('armor_plate_7', 'head', C.goldLight, [0, HY + HR * .7, HZ]).add(sphereish(HR, HR * .97, HR * .93, 20, 3, .72, .995), [0, HY, HZ]);
  P('head_trim', 'head', C.copper, [0, HY + HR * .7, HZ]).add(washerY(HR * .66, HR * .74, .3, 20, .93), [0, HY + HR * .7, HZ]).add(bev(.3, 1.2, .25, .06), [0, HY + HR * .83, HZ - HR * .68], [-.75, 0, 0]);
  const fzH = HZ - HR * .93;
  const face = P('face_plate', 'head', C.cream, [0, HY, fzH]);
  face.add(sphereish(2.66, 2.05, 1.2, 18, 9), [0, HY + .02, fzH + .32]);
  P('jaw', 'face_plate', C.creamShade, [0, HY - 1.45, fzH + .4]).add(bev(4.1, 1.05, 1.4, .4, 1.1), [0, HY - 2.02, fzH + .05]);
  P('mouth', 'face_plate', C.pupil, [0, HY - 1.42, fzH - .3]).add(tube([[-1.55, HY - 1.3, fzH - .42], [-.8, HY - 1.48, fzH - .74], [0, HY - 1.55, fzH - .86], [.8, HY - 1.48, fzH - .74], [1.55, HY - 1.3, fzH - .42]], .13, 5));
  const ez = fzH - .86, ey = HY + .12;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * D.eyeX;
    P('eye_ring_' + n, 'head', C.pupil, [ex, ey, ez]).add(washer(.86, .98, .46, 18), [ex, ey, ez - .02]);
    P('eye_' + n, 'head', G0.eye, [ex, ey, ez], true).add(disc(.9, .83, .45, 18), [ex, ey, ez]);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [ex, ey, ez - .3]).add(disc(.71, .66, .2, 16), [ex, ey - .04, ez - .28]);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .45]).add(disc(.45, .4, .18, 12), [ex, ey - .08, ez - .42]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .55]).add(disc(.2, .17, .16, 8), [ex - s * .24, ey + .22, ez - .52]);
    P('eyelid_' + n, 'head', C.goldLight, [ex, ey + 1.1, ez - .2]).add(tube([[ex - .72, ey + 1.18, ez + .1], [ex, ey + 1.46, ez - .02], [ex + .72, ey + 1.18, ez + .1]], .16, 4));
    P('ear_' + n, 'head', C.brass, [s * HR, HY - .2, HZ]).add(cyl(1.05, 1.05, .7, 14), [s * (HR + .15), HY - .25, HZ], [0, 0, X]).add(washerX(.45, .78, .3, 14), [s * (HR + .6), HY - .25, HZ]);
    P('ear_lamp_' + n, 'ear_' + n, G0.core, [s * (HR + .5), HY - .25, HZ], true).add(cyl(.5, .5, .35, 10), [s * (HR + .65), HY - .25, HZ], [0, 0, X]);
  }
  const hriv = P('head_rivets', 'head', C.rivet, [0, HY + HR * .55, HZ - HR * .6]);
  for (const a of [-.95, -.5, .5, .95]) { const n = norm([Math.sin(a) * .9, .55, -Math.cos(a) * .9]); hriv.add(rivet([n[0] * HR, HY + n[1] * HR * .97, HZ + n[2] * HR * .93], n, .2)); }
  P('antenna', 'armor_plate_7', C.brass, [0, HY + HR * .95, HZ]).add(cyl(.75, .5, .4, 10), [0, HY + HR + .02, HZ]).add(cyl(.17, .17, 1.3, 6), [0, HY + HR + .7, HZ]);
  P('antenna_ball', 'antenna', C.gold, [0, HY + HR + 1.3, HZ]).add(sphereish(.5, .5, .5, 10, 6), [0, HY + HR + 1.45, HZ]);

  /* ---- kite: struts, panels, frame ---- */
  const hub = P('kite_cross', 'body', C.gold, [0, KY, 0]);
  const strut = (p, a, b, w, z) => p.add(beam([a[0], a[1], 0], [b[0], b[1], 0], w, z, .18));
  const L = [W, KY], R = [-W, KY]; // L is the viewer's left
  const EUL = mid(L, TOP, .5), EUR = mid(R, TOP, .5), ELL = mid(L, BOT, .5), ELR = mid(R, BOT, .5);
  strut(hub, TOP, BOT, 1.0, .9); strut(hub, L, R, .95, .96); strut(hub, CEN, EUL, .7, .76); strut(hub, CEN, EUR, .7, .76); strut(hub, CEN, ELL, .7, .7); strut(hub, CEN, ELR, .7, .7);
  const panel = {};
  for (const [name, hex] of [['kite_red', C.red], ['kite_orange', C.orange], ['kite_yellow', C.yellow], ['kite_green', C.green], ['kite_blue', C.blue], ['kite_pink', C.pink], ['kite_purple', C.purple]]) panel[name] = P(name, 'kite_cross', hex, [0, KY, 0]);
  const Z = .2;
  const ang = (name, a, b, t0, t1) => panel[name].add(prism([CEN, mid(a, b, t0), mid(a, b, t1)], -Z, Z)); // slice towards the edge a..b
  const band = (name, a, b, f0, f1) => panel[name].add(prism(f0 ? [mid(CEN, a, f0), mid(CEN, a, f1), mid(CEN, b, f1), mid(CEN, b, f0)] : [CEN, mid(CEN, a, f1), mid(CEN, b, f1)], -Z, Z));
  for (const [E, side, mir] of [[EUL, L, 0], [EUR, R, 1]]) {
    ang(mir ? 'kite_orange' : 'kite_red', TOP, E, 0, .5); ang('kite_yellow', TOP, E, .5, 1);
    ang('kite_green', E, side, 0, .52); ang('kite_blue', E, side, .52, 1);
  }
  for (const [E, side] of [[ELL, L], [ELR, R]]) {
    band('kite_green', side, E, 0, .46); band('kite_blue', side, E, .46, .7); band('kite_pink', side, E, .7, 1);
    band('kite_purple', E, BOT, 0, .5); band('kite_pink', E, BOT, .5, 1);
  }
  const frame = [[1, TOP, L], [2, TOP, R], [3, L, BOT], [4, R, BOT]];
  for (const [i, a, b] of frame) {
    const p = P('armor_plate_' + i, 'kite_cross', C.gold, [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0]);
    strut(p, a, b, 1.15, 1.2);
    p.add(bev(1.55, 1.55, 1.45, .3), [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0], [0, 0, Math.atan2(b[1] - a[1], b[0] - a[0])]);
    const rv = P('frame_rivets_' + i, 'armor_plate_' + i, C.rivet, p.pivot);
    for (const t of [.09, .24, .38, .62, .76, .91]) { const q = mid(a, b, t); dot4(rv, -.6, q[0], q[1], .24); }
    const m = mid(a, b, .5); dot4(rv, -.74, m[0], m[1], .34);
  }
  const caps = P('kite_corners', 'kite_cross', C.goldLight, [0, KY, 0]);
  for (const [c, r] of [[TOP, X / 2], [BOT, X / 2], [L, X / 2], [R, X / 2]]) caps.add(bev(1.5, 1.5, 1.55, .3), [c[0] * .97, c[1] + (c === TOP ? -.3 : c === BOT ? .3 : 0), 0], [0, 0, r]);
  const cr = P('corner_rivets', 'kite_corners', C.rivet, [0, KY, 0]);
  for (const c of [TOP, BOT, L, R]) dot4(cr, -.8, c[0] * .97, c[1] + (c === TOP ? -.3 : c === BOT ? .3 : 0), .36);
  for (const t of [.18, .4, .62, .84]) { dot4(cr, -.48, 0, KY + (D.kiteTop - KY) * t, .2); }
  for (const s of [-1, 1]) for (const t of [.45, .65, .85]) dot4(cr, -.5, s * W * t, KY, .2);
  const gears = P('gear_decals', 'kite_cross', C.goldLight, [0, KY, 0]);
  for (const [gx, gy, gr, tn] of [[4.25, 22.7, .82, 9], [6.6, 19.1, .75, 8], [-6.6, 19.1, .75, 8]])
    gears.add(gear(gr, gr * .74, .7, tn), [gx, gy, 0]);

  /* ---- side arms with propellers ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hx = s * D.propX, pz = -1.25;
    P('arm_' + n, 'kite_cross', C.brass, [s * 3.2, KY, -.85]).add(beam([s * 3.0, KY, -.85], [hx, KY, -.85], .75, .75, .18)).add(cyl(.6, .6, 1.0, 10), [s * (D.propX - 1.6), KY, -.85], [0, 0, X]);
    P('prop_hub_' + n, 'arm_' + n, C.gold, [hx, KY, pz]).add(disc(1.2, 1.1, 1.1, 14), [hx, KY, pz]).add(washer(.55, .85, .4, 14), [hx, KY, pz - .62]);
    const prop = P('prop_' + n, 'arm_' + n, C.goldLight, [hx, KY, pz]);
    for (const deg of (s > 0 ? [128, 232, 0] : [52, -52, 180])) { const a = deg * Math.PI / 180; // the viewer's frame: screen right is -X
      const dir = [-Math.cos(a), Math.sin(a)];
      const side = [-dir[1], dir[0]], at = (w, u) => [hx + dir[0] * u + side[0] * w, KY + dir[1] * u + side[1] * w];
      prop.add(prism([at(-.2, .9), at(.2, .9), at(.55, 1.65), at(.6, 2.2), at(.38, 2.62), at(0, 2.76), at(-.38, 2.62), at(-.6, 2.2), at(-.55, 1.65)], pz - .08, pz + .28)); }
    P('prop_lamp_' + n, 'prop_hub_' + n, G0.core, [hx, KY, pz - .7], true).add(disc(.6, .45, .45, 12), [hx, KY, pz - .78]);
  }

  /* ---- legs with wheels ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', lx = s * D.legX, hip = [s * 2.45, BY - 2.3, BZ], knee = [lx, BY - 3.4, BZ - .15];
    P('leg_' + n, 'body', C.brass, hip).add(beam(hip, knee, .72, .72, .18)).add(beam(knee, [lx, 10.2, BZ - .15], .72, .72, .18));
    P('leg_joint_' + n, 'leg_' + n, C.gold, knee).add(disc(.55, .55, .95, 10), knee).add(disc(.55, .55, .95, 10), hip);
    P('foot_' + n, 'leg_' + n, C.gold, [lx, 10.5, BZ - .15]).add(bev(1.75, 1.05, 1.8, .3, .7), [lx, 9.95, BZ - .2]).add(bev(1.9, .3, 1.9, .1), [lx, 9.45, BZ - .2]);
    P('wheel_' + n, 'foot_' + n, C.dark, [lx, 9.0, BZ - .2]).add(cyl(.72, .72, 1.05, 14), [lx, 8.92, BZ - .2], [0, 0, X]);
    P('wheel_hub_' + n, 'wheel_' + n, C.rivet, [lx, 9.0, BZ - .2]).add(cyl(.28, .28, 1.3, 8), [lx, 8.92, BZ - .2], [0, 0, X]);
  }

  /* ---- back pod with exhaust pipes and the second core ---- */
  P('back_pod', 'body', C.brass, [0, BY, .4]).add(lathe([[1.5, -2.6], [2.5, -1.7], [2.8, -.2], [2.55, 1.3], [2.1, 2.0]], 16, .9), [0, BY, 2.3]);
  P('back_band', 'back_pod', C.copper, [0, BY - .5, 2.3]).add(washerY(2.55, 2.98, .55, 20, .9), [0, BY - .5, 2.3]);
  P('back_dome', 'back_pod', C.gold, [0, BY + 2, 1.9]).add(sphereish(2.0, 2.0, 1.6, 14, 7), [0, BY + 3.4, 1.9]);
  const by2 = BY - .1;
  P('back_gear', 'back_pod', C.gold, [0, by2, 4.7]).add(gear(1.85, 1.45, .6, 10), [0, by2, 4.95]);
  P('weak_core_2', 'back_pod', G0.core, [0, by2, 5.0], true).add(disc(1.05, .78, .6, 14).map(t => t.map(v => [-v[0], v[1], -v[2]])), [0, by2, 5.4]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * 1.0;
    P('exhaust_pipe_' + n, 'back_dome', C.copper, [ex, BY + 4.8, 2.1]).add(cyl(.45, .45, 3.0, 10), [ex, 22.0, 2.3]).add(cyl(.65, .65, .45, 10), [ex, 23.55, 2.3]).add(cyl(.62, .62, .4, 10), [ex, 20.9, 2.3]);
  }

  /* ---- kite tail: ribbons, flags, bells, gear ---- */
  const root = [0, D.kiteBottom + .1, .1];
  const RB = (name, hex, a, b, c, d, w) => { const path = bez(a, b, c, d, 9); P(name, 'kite_cross', hex, a).add(ribbon(path, w, .24)); return path; };
  const R1 = RB('ribbon_orange', C.orange, [.25, root[1], .1], [-1.8, 6.6, 1.2], [1.2, 5.2, 3.0], [-2.7, 3.4, 4.2], 1.2);
  P('ribbon_orange_tip', 'ribbon_orange', C.yellow, R1[9]).add(ribbon(bez(R1[9], [-3.6, 2.8, 4.6], [-3.0, 2.1, 5.2], [-2.15, 1.6, 5.6], 6), 1.05, .24));
  RB('ribbon_blue', C.blue, [-.5, root[1], .3], [-1.6, 5.0, 2.0], [-7.6, 8.0, 2.8], [-6.6, 3.9, 4.0], 1.05);
  RB('ribbon_green', C.green, [.5, root[1], .9], [3.0, 7.0, 2.6], [1.0, 5.2, 4.6], [4.6, 4.1, 5.6], 1.0);
  RB('ribbon_pink', C.pink, [-.1, root[1], 1.2], [.2, 6.4, 3.8], [3.2, 5.6, 5.4], [1.4, 2.8, 6.2], .9);
  const sp = bez([.4, root[1], .35], [2.4, 5.2, 1.4], [-2.0, 4.6, 2.6], [-5.8, 2.9, 3.6], 12);
  P('tail_string', 'kite_cross', C.brass, sp[0]).add(tube(sp, .12, 4));
  const flag = (name, hex, i, side) => { const q = sp[i], f = P(name, 'tail_string', hex, q);
    f.add(prism([[q[0] - .75, q[1] + .05], [q[0] + .65, q[1] - .1], [q[0] + side * .35, q[1] - 1.6]], q[2] - .12, q[2] + .12)); };
  flag('flag_pink', C.pink, 2, .9); flag('flag_orange', C.orange, 4, 1); flag('flag_red', C.red, 8, -.5); flag('flag_green', C.green, 10, -.9);
  const bell = (name, q) => P(name, 'tail_string', C.gold, q).add(lathe([[.6, -1.15], [.46, -.9], [.38, -.45], [.16, -.2]], 10), q).add(cyl(.17, .17, .3, 6), [q[0], q[1] - .08, q[2]]);
  bell('bell_1', sp[6]); bell('bell_2', sp[12]);
  const tg = [-2.1, 1.25, 5.7];
  P('tail_gear', 'ribbon_orange', C.gold, [tg[0], tg[1] + .9, tg[2]]).add(gear(1.25, .98, .6, 10), tg);
  P('weak_core_3', 'tail_gear', G0.core, tg, true).add(disc(.68, .5, .9, 12), tg);

  for (const [n, c] of [['head', [0, HY, HZ]], ['armor_plate_7', [0, HY, HZ]], ['face_plate', [0, HY + .02, fzH + .32]], ['antenna_ball', [0, HY + HR + 1.45, HZ]], ['back_dome', [0, BY + 3.4, 1.9]]]) map[n].smooth = c;

  /* ---- fit to the reference box: factors stay near 1, footprint centred, feet on Y 0 ---- */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { if (p.smooth) p.smooth = fit(p.smooth); p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  for (const p of parts) REST[p.name] = p.pivot[1];
  return { spec, parts, map, fitScale: k };
}
