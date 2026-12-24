/* ---------- builder ----------
   Reference mapping: front view of ref_01, 29.5 px of the 2x crop = 1 stud. Screen right is -X, side L is -X. */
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
// snow lumps depend only on the position, so shared vertices stay shared and the surface stays closed
const lumpy = (tris, amp) => tris.map(t => t.map(v => { const k = 1 + amp * Math.sin(1.9 * v[0] + 1.3 * v[1]) * Math.sin(2.1 * v[2] + .9 * v[1] + 1); return [v[0] * k, v[1] * k, v[2] * k]; }));

function build(spec) {
  const C = spec.palette, G0 = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, D = spec.dims;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // face towards -Z
  const discX = (r, h, n) => cyl(r, r, h, n).map(t => t.map(v => rot(v, [0, 0, X])));
  const jit = () => (rand() - .5) * .08;

  /* ---- hips (the walking base) and torso ---- */
  P('hips', null, C.iceLight, [0, 9.4, 0]).add(lathe([[2.2, -2.1], [3.9, -1.2], [4.6, .5], [4.3, 1.3]], 10, .78), [0, 9.3, 0]);
  const body = P('body', 'hips', C.ice, [0, 11.2, 0]);
  body.add(lathe([[3.6, 11.6], [5.05, 12.7], [5.65, 15.5], [5.15, 18], [3.2, 19.6]], 10, .84));
  P('waist', 'body', C.dark, [0, 11.2, 0]).add(cyl(3.3, 3.3, 1.5, 10), [0, 11.2, 0]);
  P('neck', 'body', C.dark, [0, 19.8, 0]).add(cyl(2.6, 2.6, 1.2, 10), [0, 19.9, 0]);

  /* ---- chest: cavity, two hatch doors, gear and core ---- */
  const cy = 15.3;
  P('hatch_cavity', 'body', C.dark, [0, cy, -4.4]).add(disc(3.25, 3.25, .3, 12), [0, cy, -4.52]);
  P('hatch_gears', 'body', C.goldDark, [0, cy, -4.7]).add(gear(1.0, .72, .24, 8), [-1.7, cy - 1.75, -4.72]).add(gear(.85, .6, .24, 8), [1.85, cy + 1.6, -4.72]).add(gear(.7, .5, .24, 8), [1.9, cy - 1.7, -4.72]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const door = P('hatch_door_' + n, 'body', C.ice, [s * 3.35, cy, -4.9]);
    const pt = (r, a) => [Math.cos(a) * r, cy + Math.sin(a) * r], a0 = s < 0 ? X : -X;
    for (let i = 0; i < 4; i++) { const a = a0 + i * Math.PI / 4, b = a + Math.PI / 4;
      door.add(prism([pt(2.05, a), pt(3.0, a), pt(3.0, b), pt(2.05, b)], -5.1, -4.8)); }
    P('hatch_bolt_' + n, 'hatch_door_' + n, C.gold, [s * 2.5, cy, -5.1]).add(rivet([s * 1.75, cy + 1.75, -5.1], [0, 0, -1], .26)).add(rivet([s * 1.75, cy - 1.75, -5.1], [0, 0, -1], .26)).add(rivet([s * 2.5, cy, -5.1], [0, 0, -1], .26));
  }
  P('gear_chest', 'body', C.gold, [0, cy, -5.2]).add(gear(2.0, 1.6, .7, 9), [0, cy, -5.2]);
  P('core_ring_chest', 'gear_chest', C.goldDark, [0, cy, -5.6]).add(washer(1.05, 1.4, .3, 14), [0, cy, -5.62]);
  P('weak_core_1', 'gear_chest', G0.core, [0, cy, -5.6], true).add(disc(1.1, .8, .7, 14), [0, cy, -5.75]);

  /* ---- chest trim, back core ---- */
  const belt = P('armor_plate_3', 'body', C.pink, [0, 12.6, 0]);
  belt.add(lathe([[5.1, -.42], [5.42, .42]], 10, .86), [0, 12.55, 0]);
  const br = P('belt_buckles', 'armor_plate_3', C.pinkDeep, [0, 12.6, -4.5]);
  for (const s of [-1, 1]) br.add(bev(1.15, 2.0, .45, .15), [s * 2.75, 13.1, -4.52], [0, -s * .12, 0]);
  const brr = P('belt_rivets', 'belt_buckles', C.gold, [0, 13.4, -4.8]);
  for (const s of [-1, 1]) brr.add(rivet([s * 2.75, 13.55, -4.76], [0, 0, -1], .3));
  P('chest_strap', 'body', C.pink, [3.7, 17.6, -4.1]).add(bev(1.0, 2.1, .5, .15), [3.6, 17.4, -4.1], [-.18, -.4, 0]);
  P('gear_back', 'body', C.gold, [0, 16, 4.7]).add(gear(1.75, 1.38, .6, 9), [0, 16, 4.85]);
  P('weak_core_2', 'gear_back', G0.core, [0, 16, 5.2], true).add(disc(.8, 1.0, .65, 14), [0, 16, 5.35]);
  P('armor_plate_8', 'body', C.iceDeep, [0, 13, 4.6]).add(bev(6.2, 2.6, 1.1, .4, .85), [0, 12.9, 4.55]);
  const hr = P('hip_rivets', 'hips', C.silver, [0, 10.2, -3.6]);
  for (const x of [-2.6, -.9, .9, 2.6]) hr.add(rivet([x + jit(), 10.05, -Math.sqrt(1 - x * x / 20) * 3.55], [x / 8, 0, -1], .24));
  P('armor_plate_4', 'hips', C.ice, [0, 9.6, -3.4]).add(prism([[-2.9, 10.1], [2.9, 10.1], [1.6, 7.6], [-1.6, 7.6]], -3.95, -3.2));

  /* ---- scarf ---- */
  const loop = (y, r, zr, phase, amp) => Array.from({ length: 15 }, (_, i) => { const a = i / 14 * Math.PI * 2; return [Math.cos(a) * r, y + Math.sin(a * 2 + phase) * amp, Math.sin(a) * zr]; });
  P('scarf', 'body', C.scarf, [0, 19.9, 0]).add(tube(loop(19.05, 4.45, 4.35, 0, .3), 1.05, 7)).add(tube(loop(20.0, 3.95, 3.8, 2, .22), .72, 6));
  const tail = P('scarf_tail', 'scarf', C.scarfDark, [-2.9, 19.1, -4.7]);
  tail.add(beam([-2.7, 19.3, -5.0], [-3.55, 17.2, -5.55], 1.75, .65, .2)).add(beam([-3.55, 17.35, -5.55], [-3.75, 14.9, -5.45], 1.9, .55, .18));
  const fr = P('scarf_fringe', 'scarf_tail', C.scarf, [-3.75, 14.9, -5.45]);
  for (let i = 0; i < 4; i++) fr.add(box(.34, 1.0, .34), [-4.47 + i * .48, 14.45 + jit(), -5.45]);
  P('scarf_snow', 'scarf', C.snow, [0, 20.6, -3.9]).add(lumpy(sphereish(1.5, .5, .8, 8, 4), .12), [1.6, 20.75, -4.35]);

  /* ---- snow head ---- */
  const HY = D.headY, RX = D.headRX, RY = D.headRY, RZ = D.headRZ;
  const surf = (x, y) => -RZ * Math.sqrt(Math.max(.05, 1 - (x / RX) * (x / RX) - ((y - HY) / RY) * ((y - HY) / RY)));
  const head = P('head', 'body', C.snow, [0, 20.4, 0]); head.add(lumpy(sphereish(RX, RY, RZ, 22, 13), .035), [0, HY, 0]);
  const cap = P('armor_plate_7', 'head', C.snowShade, [0, HY + 3, .6]); cap.add(lumpy(sphereish(RX * 1.04, RY * 1.05, RZ * 1.04, 16, 3, .66, .97), .05), [0, HY, .25]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', a = -s * .43, ex = s * D.eyeX, ey = D.eyeY;
    const out = [-Math.sin(a), 0, -Math.cos(a)], base = [ex, ey, surf(ex, ey) - .05];
    const at = k => add(base, mul(out, k));
    P('eye_ring_' + n, 'head', C.blue, at(0)).add(disc(1.36, 1.2, .5, 16), at(0), [0, a, 0]);
    P('eye_' + n, 'head', G0.eye, at(.3), true).add(disc(.95, .88, .24, 14), at(.3), [0, a, 0]);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, at(.46)).add(disc(.74, .63, .24, 12), at(.46), [0, a, 0]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, at(.62)).add(disc(.26, .2, .18, 8), add(at(.62), [-.25, .3, 0]), [0, a, 0]);
    P('eyelid_' + n, 'head', C.snow, [ex, ey + 1.55, base[2]]).add(bev(2.3, .7, .9, .2), add(at(-.85), [0, 1.6, 0]), [0, a, 0]);
  }
  P('nose', 'head', C.carrot, [0, 22.55, -4.6]).add(disc(.98, .1, 3.7, 12), [0, 22.55, -6.3]);
  P('nose_ring', 'nose', C.carrotDark, [0, 22.55, -5.6]).add(washer(.55, .76, .18, 10), [0, 22.55, -5.75]);
  P('mouth', 'head', C.pupil, [0, 21.25, -4.1]).add(tube([[-1.15, 21.55, surf(-1.15, 21.55) - .1], [-.55, 21.22, surf(-.55, 21.22) - .16], [0, 21.12, surf(0, 21.12) - .18], [.55, 21.22, surf(.55, 21.22) - .16], [1.15, 21.55, surf(1.15, 21.55) - .1]], .15, 5));

  /* ---- head chimneys: open pipe on +X, screw knob on -X, mirrored mounts ---- */
  const px = 2.95;
  const pr = P('exhaust_pipe_R', 'head', C.gold, [px, 27.4, 0]);
  pr.add(cyl(.62, .62, 2.3, 10), [px, 28.3, 0]).add(cyl(.95, .95, .85, 12), [px, 29.6, 0]).add(cyl(.85, .85, .35, 10), [px, 27.6, 0]);
  P('pipe_hole', 'exhaust_pipe_R', C.dark, [px, 29.95, 0]).add(cyl(.6, .6, .2, 10), [px, 29.98, 0]);
  const pl = P('exhaust_pipe_L', 'head', C.gold, [-px, 27.4, 0]);
  pl.add(cyl(.34, .34, 2.3, 8), [-px, 28.3, 0]).add(disc(.95, .95, .55, 12), [-px, 29.05, 0]).add(cyl(.85, .85, .35, 10), [-px, 27.6, 0]);
  P('knob_cross', 'exhaust_pipe_L', C.goldDark, [-px, 29.05, -.3]).add(box(1.15, .26, .2), [-px, 29.05, -.34]).add(box(.26, 1.15, .2), [-px, 29.05, -.34]);

  /* ---- arms, shoulder pads, mittens ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ax = D.armX;
    const arm = P('arm_' + n, 'body', C.iceLight, [s * 6.0, 17.9, 0]);
    arm.add(beam([s * 6.4, 17.6, 0], [s * 7.9, 14.3, 0], 2.5, 2.7, .5)).add(beam([s * 8.15, 13.9, 0], [s * ax, 11.3, 0], 3.3, 3.5, .7));
    P('joint_shoulder_' + n, 'arm_' + n, C.dark, [s * 5.9, 17.9, 0]).add(discX(1.45, 1.7, 10), [s * 5.7, 17.7, 0]);
    P('elbow_' + n, 'arm_' + n, C.gold, [s * 8.0, 14.1, 0]).add(discX(1.05, 3.3, 10), [s * 8.05, 14.1, 0]);
    const pad = P('armor_plate_' + (s < 0 ? 1 : 2), 'arm_' + n, C.ice, [s * 6.9, 18, 0]);
    pad.add(bev(4.4, 3.7, 5.6, 1.2, .68), [s * 7.0, 18.35, 0], [0, 0, -s * .16]);
    P('shoulder_trim_' + n, pad.name, C.pink, [s * 7.2, 17, 0]).add(bev(4.55, .9, 5.8, .3), [s * 7.3, 16.7, 0], [0, 0, -s * .16]);
    P('shoulder_snow_' + n, pad.name, C.snow, [s * 6.8, 19.8, 0]).add(lumpy(sphereish(1.8, .65, 2.3, 9, 4), .1), [s * 6.8, 20.1, 0], [0, 0, -s * .16]);
    P('shoulder_rivets_' + n, 'shoulder_trim_' + n, C.gold, [s * 8.5, 16.55, -2.93]).add(rivet([s * 8.5, 16.55, -2.93], [0, 0, -1], .32));
    const cuff = P('armor_plate_' + (s < 0 ? 5 : 6), 'arm_' + n, C.snow, [s * ax, 11, 0]);
    cuff.add(lumpy(lathe([[2.3, -.9], [2.9, -.35], [2.9, .35], [2.35, .9]], 12), .04), [s * ax, 10.85, -.1]);
    const mc = [s * ax, 7.9, -.2];
    const m = P('mitten_' + n, 'arm_' + n, C.pink, [s * ax, 10.6, 0]); m.add(sphereish(2.95, 2.9, 3.15, 14, 9), mc); m.smooth = mc;
    const th = [s * (ax - 2.95), 8.5, -1.7];
    P('thumb_' + n, 'mitten_' + n, C.pinkDeep, [s * (ax - 2), 8, -.8]).add(sphereish(1.15, 1.65, 1.2, 9, 5), th, [0, 0, -s * .35]);
    P('mitten_band_' + n, 'mitten_' + n, C.silver, [s * ax, 6.6, -.2]).add(lathe([[2.52, -.38], [2.8, .38]], 12, 1.06), [s * ax, 6.65, -.2]);
    const a = -s * Math.PI / 4.6, dir = [-Math.sin(a), 0, -Math.cos(a)], g = add([mc[0], 8.45, mc[2]], mul(dir, 2.9));
    P('mitten_gear_' + n, 'mitten_' + n, C.gold, g).add(gear(1.35, 1.05, .5, 8), g, [0, a, 0]);
    P('mitten_core_' + n, 'mitten_gear_' + n, G0.core, add(g, mul(dir, .35)), true).add(disc(.72, .55, .4, 10), add(g, mul(dir, .34)), [0, a, 0]);
  }

  /* ---- legs ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', lx = D.legX, fx = D.footX;
    const leg = P('leg_' + n, 'hips', C.ice, [s * 2.9, 8.8, 0]);
    leg.add(beam([s * 2.8, 9.0, 0], [s * lx, 5.8, 0], 3.0, 3.3, .6)).add(bev(3.9, 3.6, 4.1, .8, .76), [s * (lx + .35), 3.7, .1]);
    P('joint_hip_' + n, 'leg_' + n, C.dark, [s * 2.9, 8.6, 0]).add(discX(1.2, 2.9, 10), [s * 2.9, 8.4, 0]);
    P('knee_' + n, 'leg_' + n, C.iceLight, [s * lx, 5.6, -1.4]).add(bev(2.9, 2.2, 1.3, .5, .85), [s * lx, 5.4, -1.85]);
    P('knee_disc_' + n, 'leg_' + n, C.gold, [s * (lx + 1.7), 5.4, -.6]).add(discX(.85, .8, 10), [s * (lx + 1.65), 5.4, -.6]);
    const ft = P('foot_' + n, 'leg_' + n, C.ice, [s * fx, 2.3, .2]);
    ft.add(bev(5.1, 2.1, 7.1, .8, .8), [s * fx, 1.55, -.2]);
    P('sole_' + n, 'foot_' + n, C.iceDeep, [s * fx, .6, -.2]).add(bev(5.3, .75, 7.35, .25), [s * fx, .38, -.2]);
    P('foot_trim_' + n, 'foot_' + n, C.pink, [s * fx, 2.4, .2]).add(bev(4.5, .55, 4.9, .2), [s * fx, 2.55, .15]);
    P('ankle_disc_' + n, 'foot_' + n, C.gold, [s * (fx + 2.2), 2.3, .1]).add(discX(.85, .7, 10), [s * (fx + 2.3), 2.25, .1]);
  }
  P('weak_core_ring_3', 'knee_R', C.gold, [D.legX, 5.4, -2.5]).add(gear(1.25, 1.0, .35, 8), [D.legX, 5.4, -2.58]);
  P('weak_core_3', 'weak_core_ring_3', G0.core, [D.legX, 5.4, -2.8], true).add(disc(.75, .55, .45, 12), [D.legX, 5.4, -2.9]);

  map.head.smooth = [0, HY, 0]; map.armor_plate_7.smooth = [0, HY, .25];

  /* ---- fit to the reference box: factors stay near 1, footprint centred, feet on Y 0 ---- */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { if (p.smooth) p.smooth = fit(p.smooth); p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  for (const p of parts) REST[p.name] = p.pivot.slice();
  return { spec, parts, map, fitScale: k };
}
