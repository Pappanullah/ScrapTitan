/* ---------- builder ---------- */
// tube with a radius that shrinks from r0 to r1: the tentacles
function taper(path, r0, r1, n) {
  const T = [], R = i => r0 + (r1 - r0) * i / (path.length - 1);
  const rings = path.map((p, i) => { const d = norm(sub(path[Math.min(i + 1, path.length - 1)], path[Math.max(i - 1, 0)]));
    const u = norm(cross(d, Math.abs(d[1]) < .9 ? [0, 1, 0] : [1, 0, 0])), v = cross(d, u);
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * R(i)), mul(v, Math.sin(a) * R(i)))); }); });
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [path.length - 1, path.length - 2]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q]));
  return T;
}

function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.soft = () => { p.smooth = true; return p; };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X];
  const jit = () => (rand() - .5) * .05;

  /* ---- head: the oversized diving-bell ---- */
  const HC = [0, 9.7, 0], HR = [3.2, 2.95, 2.95];
  // point on the head shell: lon 0 = front, positive toward +X; lat up
  const hp = (lon, lat, out) => { const k = 1 + (out || 0) / 3; return [HC[0] + Math.sin(lon) * Math.cos(lat) * HR[0] * k, HC[1] + Math.sin(lat) * HR[1] * k, HC[2] - Math.cos(lon) * Math.cos(lat) * HR[2] * k]; };
  // z of the shell at (x, y), g = -1 front, 1 back
  const hz = (x, y, g) => g * HR[2] * Math.sqrt(Math.max(0, 1 - Math.pow((x - HC[0]) / HR[0], 2) - Math.pow((y - HC[1]) / HR[1], 2)));
  const hnorm = p => norm([(p[0] - HC[0]) / (HR[0] * HR[0]), (p[1] - HC[1]) / (HR[1] * HR[1]), (p[2] - HC[2]) / (HR[2] * HR[2])]);
  // flat outline wrapped onto the front or back of the shell, standing proud by `out`
  const decal = (pts, out, g) => { const c = pts.reduce((s, p) => [s[0] + p[0] / pts.length, s[1] + p[1] / pts.length], [0, 0]), T = [];
    const F = p => [p[0], p[1], hz(p[0], p[1], g) + g * out], B = p => [p[0], p[1], hz(p[0], p[1], g) - g * .1];
    for (let i = 0; i < pts.length; i++) { const a = pts[i], b = pts[(i + 1) % pts.length];
      T.push(...orient([[F(c), F(a), F(b)]], [c[0], c[1], hz(c[0], c[1], g) - g * 2]), ...orient(quad(B(a), B(b), F(b), F(a)), [c[0], c[1], hz(c[0], c[1], g)])); }
    return T; };

  P('head_or_core', 'body', C.orange, [0, 6.9, 0]).soft().add(shell(ballRings(HC[1], HR[0], HR[1], HR[2], [-78, -60, -38, -12, 14, 40, 65, 83]), 16, 2, () => true, true));
  const seam = P('head_seams', 'head_or_core', C.rust, HC);
  for (const lon of [-1.12, 1.12, Math.PI]) seam.add(tube(Array.from({ length: 5 }, (_, i) => hp(lon, -1.0 + i * .56, .07)), .09, 3));
  for (const [a, b, lat] of [[1.25, Math.PI * 2 - 1.25, -.12]]) seam.add(tube(Array.from({ length: 10 }, (_, i) => hp(a + (b - a) * i / 9, lat, .07)), .09, 3));
  const riv = P('head_rivets', 'head_or_core', C.brass, HC);
  for (const [lon, lat] of [[-1.3, .62], [-1.3, .25], [-1.3, -.42], [-.95, .62], [1.3, .62], [1.3, .25], [1.3, -.42], [.95, .62], [2.2, -.3], [-2.2, -.3], ]) { const p = hp(lon, lat + jit()); riv.add(rivet(p, hnorm(p), .17)); }
  // riveted repair plate on the back, upper right of the boss
  P('head_patch', 'head_or_core', C.rust, [1.3, 10.9, 2.4]).add(decal([[.35, 11.8], [2.05, 11.6], [2.2, 10.25], [.5, 10.3]], .2, 1));

  for (const [x, y] of [[.55, 11.55], [1.9, 11.4], [2.0, 10.5], [.7, 10.5]]) riv.add(rivet([x, y, hz(x, y, 1) + .2], [0, 0, 1], .14));

  /* goggles, eyes and face */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * 1.38, ey = 9.3, z = -2.72;
    P('eye_ring_' + n, 'head_or_core', C.brass, [ex, ey, z]).add(washer(.9, 1.28, .72, 10), [ex, ey, z]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, z], true).add(cyl(.96, .88, .34, 12), [ex, ey, z - .1], front);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [ex, ey, z - .26]).add(cyl(.66, .6, .2, 9), [ex - s * .12, ey - .03, z - .24], front);
    P('eye_pupil_' + n, 'eye_iris_' + n, C.dark, [ex, ey, z - .34]).add(cyl(.42, .34, .2, 10), [ex - s * .12, ey - .03, z - .36], front);
    P('eye_glint_' + n, 'eye_pupil_' + n, C.white, [ex, ey, z - .5]).add(box(.24, .24, .2), [ex - s * .12 + .18, ey + .19, z - .48]);
    // lid hangs on the top edge of the goggle and grows downward to blink or squint
    P('eye_lid_' + n, 'head_or_core', C.orange, [ex, ey + 1.03, z - .3]).add(prism([[ex - .62, ey + 1.05], [ex + .62, ey + 1.05], [ex + .9, ey + .95], [ex + .52, ey + .83], [ex, ey + .8], [ex - .52, ey + .83], [ex - .9, ey + .95]], .22, z - .36));
    P('goggle_knob_' + n, 'head_or_core', C.brass, [s * 2.7, 9.3, -1.6]).add(cyl(.5, .5, .5, 7), [s * 2.9, 9.3, -1.45], [0, -s * .9, X * s]).add(cyl(.22, .22, .3, 4), [s * 3.14, 9.3, -1.64], [0, -s * .9, X * s]);
  }
  P('goggle_bridge', 'head_or_core', C.brass, [0, 9.55, -2.9]).add(box(.34, .28, .4), [0, 9.55, -2.9]);
  const mp = [[-1.2, 8.1], [-.6, 7.96], [0, 7.92], [.6, 7.96], [1.2, 8.1], [.85, 7.45], [.42, 7.12], [0, 7.04], [-.42, 7.12], [-.85, 7.45]];
  P('mouth', 'head_or_core', C.dark, [0, 7.7, -2.2]).add(decal(mp, .2, -1));
  P('mouth_inner', 'mouth', G_.mouth, [0, 7.2, -2.2], true).add(decal([[-.55, 7.4], [0, 7.6], [.55, 7.4], [.3, 7.18], [-.3, 7.18]], .3, -1));

  /* pressure gauge on the forehead; weak point 3 waits behind its face until phase 3 */
  const gy = 11.6, gz = -2.42;
  P('gauge_ring', 'head_or_core', C.brass, [0, gy, gz]).add(washer(.66, .96, .5, 9), [0, gy, gz]);
  P('gauge_face', 'gauge_ring', C.cream, [0, gy, gz]).add(cyl(.72, .72, .24, 10), [0, gy, gz - .08], front);
  P('gauge_needle', 'gauge_face', C.red, [0, gy, gz - .26]).add(box(.16, .56, .16), [.17, gy + .2, gz - .26], [0, 0, -.7]).add(box(.26, .26, .2), [0, gy, gz - .26]);
  P('weak_core_3', 'gauge_ring', G_.core, [0, gy, gz], true).add(cyl(.62, .62, .2, 9), [0, gy, gz + .02], front);

  /* propeller */
  P('prop_shaft', 'head_or_core', C.brass, [0, 12.55, 0]).add(cyl(.62, .5, .3, 10), [0, 12.68, 0]).add(cyl(.2, .2, .9, 8), [0, 13.15, 0]);
  const pr = P('propeller', 'prop_shaft', C.gold, [0, 13.55, 0]);
  pr.add(cyl(.36, .36, .36, 8), [0, 13.55, 0]).add(cyl(.2, .08, .3, 6), [0, 13.86, 0]);
  for (const s of [-1, 1]) pr.add(loft([[13.44, .72, .3], [13.55, .9, .4], [13.66, .72, .3]], 8, 2), [s * 1.35, 0, 0]).add(box(.7, .2, .28), [s * .42, 13.55, 0]);

  /* chimney on the head */
  P('head_pipe', 'head_or_core', C.rust, [-2.1, 11.5, .6]).add(cylAB([-2.0, 11.45, .55], [-3.0, 12.4, .75], .42, .42, 8)).add(cylAB([-2.85, 12.25, .73], [-3.25, 12.65, .8], .62, .68, 8));

  /* ---- neck collar and barrel body ---- */
  P('collar', 'body', C.brass, [0, 6.6, 0]).add(loft([[6.28, 1.5, 1.45], [6.55, 1.78, 1.72], [6.95, 1.6, 1.55]], 12, 2));
  const TR = [[2.75, 1.0, .95], [3.2, 1.65, 1.55], [4.3, 2.05, 1.95], [5.4, 1.9, 1.8], [6.35, 1.35, 1.3]];
  const bz = (x, y, g) => { let i = 0; while (i < TR.length - 2 && TR[i + 1][0] < y) i++; const a = TR[i], b = TR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))), rx = a[1] + (b[1] - a[1]) * k, rz = a[2] + (b[2] - a[2]) * k;
    return g * rz * Math.sqrt(Math.max(0, 1 - Math.pow(x / rx, 2))); };
  P('body', null, C.orange, [0, 3.4, 0]).soft().add(shell(TR, 14, 2, () => true, true));
  const bb_ = P('body_bands', 'body', C.brass, [0, 4.5, 0]);
  bb_.add(torus(0, 3.25, 0, 1.68, 1.6, .15, 12, 3));
  for (const g of [-1, 1]) for (const [x, y] of [[1.45, 4.9]]) for (const s of [-1, 1]) bb_.add(rivet([s * x, y, bz(s * x, y, g)], norm([s * x * .5, 0, g * 1.6]), .15));
  // front core in a cog, back core in a second cog
  for (const [g, gear_, core, yy] of [[-1, 'chest_gear', 'weak_core_1', 4.7], [1, 'back_gear', 'weak_core_2', 4.6]]) {
    const z = bz(0, yy, g);
    P(gear_, 'body', C.brass, [0, yy, z]).add(gear(1.22, .98, .36, 7), [0, yy, z + g * .02]);
    P(core, gear_, G_.core, [0, yy, z], true).add(cyl(.72, .54, .42, 10), [0, yy, z + g * .24], g < 0 ? front : back);
  }
  P('back_pipe', 'body', C.rust, [-1.0, 5.3, 1.5]).add(tube([[-.9, 4.9, 1.5], [-1.55, 5.1, 2.15], [-1.95, 5.7, 2.3], [-2.0, 6.7, 2.3]], .34, 6)).add(cylAB([-2.0, 6.55, 2.3], [-2.0, 7.0, 2.3], .5, .52, 7));

  /* ---- eight tentacles: two raised arms, six legs ---- */
  // a = angle from straight ahead; r = distance from the middle axis
  const polar = (s, a, r, y) => [s * r * Math.sin(a), y, -r * Math.cos(a)];
  const suckers = (p, pts, rad) => { for (const [q, k] of pts) p.add(cyl(rad * k, rad * k * .7, .2, 5), q); };
  const LEGS = [['front', .46, 1.02], ['side', 1.38, 1.0], ['back', 2.48, .98]].map(q => [q[0], q[1] + jit(), q[2]]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    for (const [key, a0, reach] of LEGS) {
      const a = a0, name = 'leg_' + key + '_' + n, tip = 'tip_' + key + '_' + n, at = (r, y) => polar(s, a, r * reach, y);
      const root = at(1.1, 3.35), knee = at(3.9, 1.5);
      P(name, 'body', C.orange, root).soft().add(taper(spline([root, at(2.4, 3.55), at(3.3, 2.7), knee], 6), .68, .52, 7));
      // glowing porthole on the outer side of the knee, facing outward and a little up
      const out = norm(add(polar(s, a, 1, 0), [0, .35, 0])), c = add(at(3.55, 2.25), mul(out, .42));
      P('leg_ring_' + key + '_' + n, name, C.brass, c).add(cylAB(sub(c, mul(out, .22)), add(c, mul(out, .2)), .56, .56, 10));
      P('leg_light_' + key + '_' + n, 'leg_ring_' + key + '_' + n, G_.core, c, true).add(cylAB(add(c, mul(out, .08)), add(c, mul(out, .36)), .36, .3, 8));
      // the curl: down to the floor, along it and up into a hook
      const path = spline([knee, at(4.3, .6), at(5.05, .42), at(5.85, .6), at(6.15, 1.35), at(5.7, 1.95), at(5.1, 1.75), at(5.2, 1.3)], 11);
      P(tip, name, C.orange, knee).soft().add(taper(path, .53, .18, 6));
      const b = P('knee_band_' + key + '_' + n, name, C.brass, knee);
      b.add(cylAB(path[0], add(path[0], mul(norm(sub(path[0], at(3.3, 2.7))), .3)), .66, .66, 7));
      const sk = P('suckers_' + key + '_' + n, tip, C.sucker, knee);
      suckers(sk, [2, 4, 6, 8].map((i, k) => [add(path[i], [0, .43 - k * .06, 0]), 1 - k * .1]), .28);
    }
    // raised arms
    const sh = [s * 1.75, 5.35, 0], el = [s * 3.75, 4.55, -.25];
    P('arm_' + n, 'body', C.orange, sh).soft().add(taper(spline([sh, [s * 2.7, 5.45, -.05], [s * 3.3, 5.05, -.2], el], 6), .62, .52, 7));
    P('shoulder_' + n, 'body', C.brass, sh).add(cylAB([s * 1.7, 5.36, 0], [s * 2.3, 5.42, -.02], .82, .82, 8));
    P('elbow_' + n, 'arm_' + n, C.brass, el).add(cylAB([el[0], el[1], el[2] - .72], [el[0], el[1], el[2] + .72], .7, .7, 8)).add(cyl(.3, .3, .2, 5), [el[0], el[1], el[2] - .76], front);
    const fp = spline([el, [s * 4.6, 4.6, -.35], [s * 5.4, 5.45, -.35], [s * 5.55, 6.6, -.35], [s * 4.95, 7.35, -.35], [s * 4.25, 7.15, -.35], [s * 4.3, 6.55, -.35]], 12);
    P('forearm_' + n, 'arm_' + n, C.orange, el).soft().add(taper(fp, .52, .17, 6));
    suckers(P('suckers_arm_' + n, 'forearm_' + n, C.sucker, el), [3, 6, 9].map((i, k) => [add(fp[i], [0, 0, -.42 + k * .06]), 1 - k * .1]), .28);
  }
  // suckers on the arms face forward, so turn those discs toward the camera
  for (const n of ['L', 'R']) { const p = map['suckers_arm_' + n], s = n === 'L' ? -1 : 1; p.tris = [];
    const el = [s * 3.75, 4.55, -.25], fp = spline([el, [s * 4.6, 4.6, -.35], [s * 5.4, 5.45, -.35], [s * 5.55, 6.6, -.35], [s * 4.95, 7.35, -.35], [s * 4.25, 7.15, -.35], [s * 4.3, 6.55, -.35]], 12);
    [3, 6, 9].forEach((i, k) => p.add(cyl(.28 * (1 - k * .1), .2 * (1 - k * .1), .2, 5), add(fp[i], [0, 0, -.45 + k * .06]), front)); }

  // parents before children, because the exporter links each node to one that already exists
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));

  /* fit: a small per axis correction brings the box to the briefed size */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = [0, 1, 2].map(i => spec.size[i] / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k, offset: off };
}
