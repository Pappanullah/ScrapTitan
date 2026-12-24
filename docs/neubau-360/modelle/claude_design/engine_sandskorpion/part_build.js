/* ---------- builder ----------
   ref_01 is binding: Front, Side and Top view of a golden scorpion. Front is -Z, L is negative X. */
function orientDir(t, d) { const n = cross(sub(t[1], t[0]), sub(t[2], t[0])); return dot(n, d) < 0 ? [t[0], t[2], t[1]] : t; }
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
function lathe(profile, seg) { // profile: [radius, y] from bottom to top, closed with caps
  const T = [], V = (i, k) => { const a = i / seg * Math.PI * 2; return [Math.cos(a) * profile[k][0], profile[k][1], Math.sin(a) * profile[k][0]]; };
  const top = profile.length - 1;
  for (let k = 0; k < top; k++) { const c = [0, (profile[k][1] + profile[k + 1][1]) / 2, 0];
    for (let i = 0; i < seg; i++) T.push(...orient(quad(V(i, k), V(i + 1, k), V(i + 1, k + 1), V(i, k + 1)), c)); }
  for (const [k, s] of [[0, 1], [top, -1]]) for (let i = 0; i < seg; i++)
    T.push(...orient([[[0, profile[k][1], 0], V(i, k), V(i + 1, k)]], [0, profile[k][1] + s, 0]));
  return T;
}
function bez(a, b, c, d, n) { return Array.from({ length: n + 1 }, (_, i) => { const t = i / n, u = 1 - t;
  return [0, 1, 2].map(k => u * u * u * a[k] + 3 * u * u * t * b[k] + 3 * u * t * t * c[k] + t * t * t * d[k]); }); }
const frameOf = y => { const x = norm(cross(y, Math.abs(y[2]) < .85 ? [0, 0, 1] : [1, 0, 0])); return [x, cross(x, y)]; };
function limb(a, b, w, d, bv, taper) { // chamfered box from a to b, safe for any direction
  const v = sub(b, a), y = norm(v), [x, z] = frameOf(y), m = mul(add(a, b), .5);
  return bev(w, len(v), d, bv, taper).map(t => t.map(p => add(m, add(add(mul(x, p[0]), mul(y, p[1])), mul(z, p[2])))));
}
function horn(path, r0, r1, n) { // tube whose radius shrinks from r0 to r1, closed at both ends
  const T = [], rings = path.map((p, i) => { const dir = norm(sub(path[Math.min(i + 1, path.length - 1)], path[Math.max(i - 1, 0)])), [u, v] = frameOf(dir), r = r0 + (r1 - r0) * i / (path.length - 1);
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * r), mul(v, Math.sin(a) * r))); }); });
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [path.length - 1, path.length - 2]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q]));
  return T;
}
// a flat shape made along +Z, laid onto a surface point p with normal n
function onFace(tris, p, n) { const u = norm(cross(Math.abs(n[1]) < .9 ? [0, 1, 0] : [1, 0, 0], n)), v = cross(n, u);
  return tris.map(t => t.map(q => add(p, add(add(mul(u, q[0]), mul(v, q[1])), mul(n, q[2]))))); }
// thick curved plate cut out of an ellipsoid; angles in degrees, lon -90 is the front
function patch(c, R, lon0, lon1, lat0, lat1, th, nx, ny) {
  const D = Math.PI / 180, V = (i, j, k) => { const lo = (lon0 + (lon1 - lon0) * i / nx) * D, la = (lat0 + (lat1 - lat0) * j / ny) * D, s = 1 - k * th / R[0];
    return [c[0] + Math.cos(la) * Math.cos(lo) * R[0] * s, c[1] + Math.sin(la) * R[1] * s, c[2] + Math.cos(la) * Math.sin(lo) * R[2] * s]; };
  const T = [], put = (a, b, cc, d, dir) => T.push(...quad(a, b, cc, d).map(t => orientDir(t, dir)));
  const mid = V(nx / 2, ny / 2, .5);
  for (let i = 0; i < nx; i++) for (let j = 0; j < ny; j++) for (const k of [0, 1]) {
    const q = [V(i, j, k), V(i + 1, j, k), V(i + 1, j + 1, k), V(i, j + 1, k)], out = sub(mul(add(q[0], q[2]), .5), c);
    put(...q, k ? mul(out, -1) : out); }
  for (let i = 0; i < nx; i++) for (const j of [0, ny]) { const q = [V(i, j, 0), V(i + 1, j, 0), V(i + 1, j, 1), V(i, j, 1)]; put(...q, sub(mul(add(q[0], q[2]), .5), mid)); }
  for (let j = 0; j < ny; j++) for (const i of [0, nx]) { const q = [V(i, j, 0), V(i, j + 1, 0), V(i, j + 1, 1), V(i, j, 1)]; put(...q, sub(mul(add(q[0], q[2]), .5), mid)); }
  return T;
}

function build(spec) {
  const C = spec.palette, G0 = spec.glow, D = spec.dims, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, DEG = Math.PI / 180, jit = () => (rand() - .5) * .06;
  const smooth = [];

  /* ---- body: the dark inner dome that shows when armour is lost ---- */
  const BC = [0, 9.6, 1.2], R = [D.shellX, D.shellY, D.shellZ];
  const surf = (lon, lat, s) => { const lo = lon * DEG, la = lat * DEG, k = s || 1; const p = [Math.cos(la) * Math.cos(lo) * R[0] * k, Math.sin(la) * R[1] * k, Math.cos(la) * Math.sin(lo) * R[2] * k];
    return { p: add(BC, p), n: norm([p[0] / (R[0] * R[0]), p[1] / (R[1] * R[1]), p[2] / (R[2] * R[2])]) }; };
  P('body', null, C.inner, BC).add(sphereish(R[0] - .42, R[1] - .42, R[2] - .42, 16, 8, -.82, .985), BC); smooth.push(['body', BC]);
  P('belly_plate', 'body', C.copper, [0, 5.4, 1.2]).add(lathe([[2.6, -.9], [4.3, -.35], [4.8, .5]], 14), [0, 5.2, 1.2]);
  P('shell_rim', 'body', C.goldLight, [0, 9.0, 1.2]).add(washerY(R[0] - .9, R[0] + .35, .85, 30, R[2] / R[0]), [0, 9.0, 1.2]);

  /* ---- eight removable carapace plates with seams between them ---- */
  const PL = [ // number, lon0, lon1, lat0, lat1, hex
    [1, 182, 268, 14, 64, C.gold], [2, 272, 358, 14, 64, C.gold], [3, 92, 178, 14, 64, C.gold], [4, 2, 88, 14, 64, C.gold],
    [5, 137, 223, -2, 11, C.goldLight], [6, -43, 43, -2, 11, C.goldLight], [7, 228, 312, -2, 11, C.goldLight], [8, 48, 132, -2, 11, C.goldLight]];
  for (const [i, a, b, c, d, hex] of PL) {
    const mid = surf((a + b) / 2, (c + d) / 2), name = 'armor_plate_' + i;
    P(name, 'body', hex, mid.p).add(patch(BC, R, a, b, c, d, .42, i < 5 ? 6 : 5, i < 5 ? 4 : 1));
    const rv = P('plate_rivets_' + i, name, C.rivet, mid.p);
    const dot4 = (lon, lat) => { const q = surf(lon + jit(), lat + jit()); rv.add(rivet(q.p, q.n, .27)); };
    if (i < 5) { for (const lon of [a + 8, (a + b) / 2, b - 8]) dot4(lon, c + 6); for (const lat of [c + 22, c + 38]) { dot4(a + 6, lat); dot4(b - 6, lat); } }
    else for (const t of [.14, .38, .62, .86]) dot4(a + (b - a) * t, (c + d) / 2);
    if (i < 5) { const q = surf((a + b) / 2 + (i < 3 ? (i === 1 ? -8 : 8) : 0), i < 3 ? 34 : 36);
      P('gear_decal_' + i, name, C.copper, q.p).add(onFace(gear(1.45, 1.08, .36, 7), q.p, q.n)).add(onFace(box(.8, .8, .62), q.p, q.n)); }
    if (i === 5 || i === 6) { const q = surf((a + b) / 2, 5);
      P('gear_decal_' + i, name, C.copper, q.p).add(onFace(gear(1.05, .78, .4, 7), add(q.p, mul(q.n, .1)), q.n)); }
  }

  /* ---- core ring on top of the shell ---- */
  const top = [0, BC[1] + R[1], BC[2]];
  P('core_gear', 'body', C.goldLight, top).add(gear(3.05, 2.45, .75, 10), [0, top[1] - .15, top[2]], [-X, 0, 0]);
  P('core_bezel', 'core_gear', C.brass, top).add(washerY(1.55, 2.15, .75, 14, 1), [0, top[1] + .35, top[2]]);
  P('weak_core_1', 'body', G0.core, [0, top[1] + .2, top[2]], true).add(sphereish(1.6, 1.7, 1.6, 12, 3, 0, 1), [0, top[1] + .35, top[2]]); smooth.push(['weak_core_1', [0, top[1] + .35, top[2]]]);

  /* ---- head with mouth, front hatch and third core ---- */
  const HC = [0, 7.5, -6.0];
  P('head', 'body', C.gold, [0, 7.8, -4.2]).add(sphereish(4.3, 3.1, 3.3, 16, 8, -.93, .93), HC); smooth.push(['head', HC]);
  P('head_brow', 'head', C.goldLight, [0, 10.2, -6.4]).add(horn(bez([-3.3, 9.3, -7.6], [-1.6, 10.3, -9.2], [1.6, 10.3, -9.2], [3.3, 9.3, -7.6], 6), .34, .34, 4));
  P('mouth', 'head', C.brown, [0, 8.2, -9.1]).add(horn(bez([-2.7, 8.7, -8.55], [-1.3, 8.05, -9.55], [1.3, 8.05, -9.55], [2.7, 8.7, -8.55], 6), .2, .2, 4));
  const hz = -9.05, hy = 6.2;
  P('hatch_frame', 'head', C.brass, [0, hy, hz]).add(washer(1.5, 1.85, .4, 15), [0, hy, hz]);
  P('weak_core_3', 'head', G0.core, [0, hy, hz], true).add(cyl(1.05, .85, .4, 14), [0, hy, hz + .02], [-X, 0, 0]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('hatch_door_' + n, 'head', C.goldLight, [s * 1.3, hy, hz - .3]).add(bev(1.24, 1.5, .3, .12), [s * .66, hy, hz - .33]);
    P('hatch_knob_' + n, 'hatch_door_' + n, C.brown, [s * .35, hy, hz - .55]).add(cyl(.22, .17, .24, 8), [s * .32, hy, hz - .55], [-X, 0, 0]);
  }
  const hr = P('head_rivets', 'head', C.rivet, HC);
  for (const [a, b] of [[-3.55, 6.6], [3.55, 6.6], [-3.3, 8.4], [3.3, 8.4], [-2.6, 5.2], [2.6, 5.2]]) {
    const dx = a / 4.3, dy = (b - HC[1]) / 3.1, z = HC[2] - 3.3 * Math.sqrt(Math.max(.02, 1 - dx * dx - dy * dy));
    hr.add(rivet([a, b, z], norm([a / 18.5, (b - HC[1]) / 9.6, (z - HC[2]) / 10.9]), .25)); }

  /* ---- stalk eyes ---- */
  const er = D.eyeR;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', base = [s * 1.7, 9.6, -7.0], c = [s * 2.15, 12.1, -8.0];
    P('eye_stalk_' + n, 'head', C.gold, base).add(limb(base, [c[0], c[1] - .9, c[2] + .2], 1.15, 1.15, .3));
    P('eye_cup_' + n, 'eye_stalk_' + n, C.goldLight, c).add(sphereish(er + .3, er + .3, er + .3, 12, 3, -.96, -.12), [c[0], c[1], c[2] + .12]);
    P('eye_' + n, 'eye_stalk_' + n, G0.eye, c, true).add(sphereish(er, er, er, 12, 8), c); smooth.push(['eye_' + n, c]);
    const fz = c[2] - er;
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [c[0], c[1], fz]).add(cyl(.9, .72, .42, 12), [c[0] - s * .12, c[1] - .05, fz + .02], [-X, 0, 0]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, [c[0], c[1], fz - .25]).add(cyl(.29, .22, .2, 8), [c[0] - s * .45, c[1] + .32, fz - .24], [-X, 0, 0]);
    P('eyelid_' + n, 'eye_stalk_' + n, C.brass, [c[0], c[1] + er, c[2] - .5]).add(horn(bez([c[0] - 1.45, c[1] + 1.15, c[2] - .7], [c[0] - .8, c[1] + 2.15, c[2] - 1.35], [c[0] + .8, c[1] + 2.15, c[2] - 1.35], [c[0] + 1.45, c[1] + 1.15, c[2] - .7], 4), .24, .24, 4));
  }

  /* ---- claw arms: the big front silhouette ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const sh = [s * 4.2, 6.6, -3.4], el = [s * 8.7, 7.0, -5.3], wr = [s * 7.5, 4.6, -7.2], hc = [s * 7.0, 4.1, -8.7], cr = D.clawR;
    P('arm_' + n, 'body', C.gold, sh).add(limb(sh, el, 2.4, 2.4, .6));
    P('arm_joint_' + n, 'arm_' + n, C.copper, el).add(cyl(1.35, 1.35, 2.2, 10), el);
    P('claw_core_' + n, 'arm_' + n, G0.core, [el[0], el[1] + 1.1, el[2]], true).add(sphereish(.92, .8, .92, 10, 3, 0, 1), [el[0], el[1] + 1.1, el[2]]);
    P('claw_core_ring_' + n, 'arm_' + n, C.brass, [el[0], el[1] + 1.1, el[2]]).add(washerY(.85, 1.25, .35, 12, 1), [el[0], el[1] + 1.12, el[2]]);
    P('forearm_' + n, 'arm_' + n, C.goldLight, el).add(limb(el, wr, 2.5, 2.5, .6, 1.2));
    P('claw_' + n, 'forearm_' + n, C.gold, wr).add(sphereish(cr, cr * .95, cr * 1.2, 14, 7), hc); smooth.push(['claw_' + n, hc]);
    P('claw_band_' + n, 'claw_' + n, C.copper, [hc[0], hc[1], hc[2] + 1.6]).add(washer(cr - .75, cr - .05, .6, 13), [hc[0], hc[1], hc[2] + 1.55]);
    const rv = P('claw_rivets_' + n, 'claw_' + n, C.rivet, hc);
    for (const [ax, ay] of [[0, 1], [.75, .65], [-.75, .65], [1, 0], [-1, 0]]) { const m = norm([ax * .8, ay * .8, -.45]); rv.add(rivet(add(hc, [m[0] * cr, m[1] * cr * .95, m[2] * cr * 1.2]), m, .28)); }
    // outer pincer (fixed) and inner jaw (moves), both curving towards each other
    P('claw_tip_' + n, 'claw_' + n, C.slate, [s * 8.4, 4.3, -10.6]).add(horn(bez([s * 8.1, 4.5, -10.4], [s * 10.8, 5.2, -13.0], [s * 9.0, 4.6, -15.6], [s * 6.2, 3.3, -14.8], 6), 1.7, .24, 7));
    P('claw_jaw_' + n, 'claw_' + n, C.slate, [s * 5.8, 3.1, -10.6]).add(horn(bez([s * 5.9, 3.2, -10.4], [s * 3.6, 1.7, -12.0], [s * 3.8, 1.2, -13.9], [s * 5.9, 1.9, -14.6], 5), 1.3, .24, 7));
  }

  /* ---- eight walking legs ---- */
  const LZ = [-1.6, 1.0, 3.6, 6.0];
  for (const s of [-1, 1]) for (let i = 0; i < 4; i++) { const n = (i ? (i + 1) + '_' : '') + (s < 0 ? 'L' : 'R');
    const z = LZ[i], dz = (i - 1.35) * 1.25 + (rand() - .5) * .12, hip = [s * 5.6, 6.4, z], knee = [s * 10.3, 8.1, z + dz * 1.5], ank = [s * 9.7, 3.4, z + dz * 2.1], tip = [s * D.legX, 0, z + dz * 2.7];
    P('leg_' + n, 'body', C.gold, hip).add(limb(hip, knee, 1.55, 1.55, .4));
    P('leg_joint_' + n, 'leg_' + n, C.copper, knee).add(cyl(1.15, 1.15, 1.75, 9), knee, [X, 0, 0]);
    P('shin_' + n, 'leg_' + n, C.goldLight, knee).add(limb(knee, ank, 1.45, 1.45, .36, 1.2));
    P('foot_' + n, 'shin_' + n, C.copper, ank).add(horn([ank, add(mul(add(ank, tip), .5), [s * .25, .25, 0]), tip], 1.0, .28, 7));
  }

  /* ---- segmented tail with the caged lantern, the defining feature ---- */
  const TP = [[0, 11.0, 6.6], [0, 13.9, 9.3], [0, 17.3, 10.4], [0, 20.8, 10.0], [0, 23.9, 8.6], [0, 26.0, 6.4], [0, 26.8, 3.6]];
  for (let i = 0; i < 6; i++) { const a = TP[i], b = TP[i + 1], v = sub(b, a), L = len(v), ang = Math.atan2(v[2], v[1]), m = mul(add(a, b), .5), r = 2.25 - i * .15;
    const parent = i ? 'tail_' + i : 'body';
    P('tail_' + (i + 1), parent, i % 2 ? C.goldLight : C.gold, a).add(lathe([[r * .62, -L * .52], [r, -L * .3], [r * 1.04, L * .2], [r * .72, L * .46]], 9), m, [ang, 0, 0]);
    P('tail_joint_' + (i + 1), 'tail_' + (i + 1), C.copper, a).add(cyl(r * .86, r * .86, .7, 10), a, [ang, 0, 0]);
    const rv = P('tail_rivets_' + (i + 1), 'tail_' + (i + 1), C.rivet, m);
    for (const s of [-1, 1]) rv.add(rivet([s * r, m[1], m[2]], [s, 0, 0], .26));
  }
  const OC = [0, 26.9, 1.55], or = D.orbR;
  P('tail_socket', 'tail_6', C.brass, [0, 26.8, 3.6]).add(cyl(1.0, 1.55, 1.3, 12), [0, 26.8, 3.75], [-X, 0, 0]);
  P('weak_core_2', 'tail_socket', G0.core, OC, true).add(sphereish(or - .18, or - .18, or - .18, 12, 8), OC); smooth.push(['weak_core_2', OC]);
  const cage = P('tail_cage', 'tail_socket', C.brass, OC);
  for (let k = 0; k < 6; k++) { const a = k * Math.PI / 3 + Math.PI / 6;
    cage.add(horn(Array.from({ length: 6 }, (_, j) => { const la = (-80 + j * 160 / 5) * DEG; return [OC[0] + Math.cos(a) * Math.cos(la) * or, OC[1] + Math.sin(la) * or, OC[2] + Math.sin(a) * Math.cos(la) * or]; }), .2, .2, 4)); }
  cage.add(washerY(or - .16, or + .26, .42, 14, 1), OC);
  P('tail_cap', 'tail_cage', C.gold, [0, OC[1] + or, OC[2]]).add(cyl(1.15, .85, .7, 12), [0, OC[1] + or + .05, OC[2]]).add(cyl(1.2, 1.2, .5, 12), [0, OC[1] - or + .05, OC[2]]).add(sphereish(.55, .55, .55, 8, 5), [0, OC[1] + or + .75, OC[2]]);

  /* ---- two exhaust pipes at the back of the shell ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', a = [s * 3.6, 11.8, 5.2], b = [s * 4.5, 13.6, 7.6], c = [s * 4.7, 15.0, 8.1];
    P('exhaust_pipe_' + n, 'body', C.copper, a).add(horn([a, b, c], .72, .72, 8));
    P('exhaust_rim_' + n, 'exhaust_pipe_' + n, C.brown, c).add(washerY(.55, 1.02, .55, 9, 1), c);
  }

  for (const [n, c] of smooth) map[n].smooth = c;

  // pull claws back and the tail in, so the depth fit stays near 1 and round things stay round
  const slide = (re, dz) => { const mv = v => [v[0], v[1], v[2] + dz]; for (const p of parts) if (re.test(p.name)) { p.tris = p.tris.map(t => t.map(mv)); p.pivot = mv(p.pivot); if (p.smooth) p.smooth = mv(p.smooth); } };
  slide(/^(arm|claw|forearm)/, 1.5); slide(/^(tail_[1-6]$|tail_joint|tail_rivets)/, -.5); slide(/^(tail_socket|tail_cage|tail_cap|weak_core_2)/, -.5);

  /* ---- fit to the target box: factors stay near 1, footprint centred, feet on Y 0 ---- */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { if (p.smooth) p.smooth = fit(p.smooth); p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  for (const p of parts) REST[p.name] = p.pivot[1];
  return { spec, parts, map, fitScale: k };
}

