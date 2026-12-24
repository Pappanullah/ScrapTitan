/* ---------- builder ----------
   Reference mapping: front view of ref_01, 1 stud = 14.7 px, feet line = Y 0. Screen right is -X. */
function ringAt(c, dir, r0, r1, h, n) { // washer whose axis follows dir
  const d = norm(dir), u = norm(cross(d, Math.abs(d[2]) < .9 ? [0, 0, 1] : [1, 0, 0])), v = cross(d, u);
  return washer(r0, r1, h, n).map(t => t.map(p => add(c, add(add(mul(u, p[0]), mul(v, p[1])), mul(d, p[2])))));
}
function cylAt(a, b, r0, r1, n) { // cylinder from point a (radius r0) to point b (radius r1)
  const d = norm(sub(b, a)), u = norm(cross(d, Math.abs(d[2]) < .9 ? [0, 0, 1] : [1, 0, 0])), v = cross(d, u), m = mul(add(a, b), .5), L = len(sub(b, a));
  const T = cyl(r0, r1, L, n).map(t => t.map(p => add(m, add(add(mul(u, p[0]), mul(d, p[1])), mul(v, p[2])))));
  return orient(T, m);
}
function horn(path, r0, r1, n) { // tube that tapers from r0 to r1
  const T = [], N = path.length - 1, rings = path.map((p, i) => { const d = norm(sub(path[Math.min(i + 1, N)], path[Math.max(i - 1, 0)])), r = r0 + (r1 - r0) * i / N;
    const u = norm(cross(d, [0, 0, 1])), v = cross(d, u);
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * r), mul(v, Math.sin(a) * r))); }); });
  for (let i = 0; i < N; i++) { const c = mul(add(path[i], path[i + 1]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [N, N - 1]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q]));
  return T;
}

function build(spec) {
  const C = spec.palette, G0 = spec.glow, D = spec.dims, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const disc = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [-X, 0, 0]))); // face towards -Z
  const back = (r0, r1, h, n) => cyl(r0, r1, h, n).map(t => t.map(v => rot(v, [X, 0, 0]))); // face towards +Z
  const jit = () => (rand() - .5) * .08;
  const stud = (p, q, n, r) => p.add(rivet([q[0] + jit(), q[1] + jit(), q[2]], n, r));

  /* ---- torso ---- */
  const body = P('body', null, C.pink, [0, 10.8, 0]);
  body.add(lathe([[1.9, 8.9], [2.9, 9.8], [3.05, 11.0], [2.65, 12.4], [3.15, 13.6], [3.75, 15.4], [3.5, 16.5], [1.7, 17.3]], 14, .72));
  P('collar', 'body', C.gold, [0, 17.1, 0]).add(washerY(1.3, 2.75, .55, 12, .82), [0, 17.05, 0]);
  P('belt', 'body', C.leather, [0, 12.3, 0]).add(washerY(2.6, 3.25, .95, 14, .76), [0, 12.3, 0]);
  P('belt_gear', 'belt', C.gold, [0, 12.3, -2.5]).add(gear(1.8, 1.4, .5, 9), [0, 12.3, -2.65]);
  P('weak_core_1', 'belt_gear', G0.core, [0, 12.3, -2.9], true).add(disc(1.0, .75, .55, 14), [0, 12.3, -3.0]);
  P('armor_plate_8', 'body', C.purple, [0, 10.2, 0]).add(lathe([[2.05, 8.75], [3.0, 9.75], [3.2, 11.0], [2.95, 11.85]], 14, .76));
  const hips = P('neon_hips', 'armor_plate_8', G0.core, [0, 10.2, -2.2], true);
  for (const s of [-1, 1]) hips.add(tube([[s * 2.75, 11.75, -1.45], [s * 2.35, 10.5, -1.85], [s * 1.55, 9.45, -1.85], [s * .5, 8.95, -1.6]], .16, 4));
  /* belly hatch */
  P('hatch_gears', 'body', C.copper, [0, 14.1, -2.3]).add(gear(.95, .7, .2, 6), [-.75, 14.3, -2.45]).add(gear(.7, .5, .2, 6), [.8, 13.8, -2.45]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const door = P('hatch_door_' + n, 'body', C.gold, [s * 1.95, 14.1, -2.7]);
    door.add(bev(1.9, 1.9, .35, .15), [s * .98, 14.1, -2.83]);
    P('hatch_slats_' + n, 'hatch_door_' + n, C.goldDark, [s * 1.0, 14.1, -3.0]).add(box(1.5, .18, .16), [s * .98, 14.55, -3.06]).add(box(1.5, .18, .16), [s * .98, 13.65, -3.06]);
  }
  /* chest plates with small gears */
  for (const s of [-1, 1]) { const i = s < 0 ? 3 : 4, n = s < 0 ? 'L' : 'R';
    const pl = P('armor_plate_' + i, 'body', C.pinkLight, [s * 1.7, 15.9, -2.6]);
    pl.add(bev(2.7, 1.9, .7, .3), [s * 1.65, 15.85, -2.65], [0, -s * .22, 0]);
    P('chest_gear_' + n, 'armor_plate_' + i, C.gold, [s * 1.9, 16.0, -3.1]).add(gear(.62, .46, .3, 6), [s * 1.9, 16.0, -3.1]);
  }
  const nt = P('neon_torso', 'body', G0.core, [0, 15, -2.6], true);
  for (const s of [-1, 1]) nt.add(tube([[s * .35, 16.7, -2.95], [s * .45, 15.2, -3.0], [s * 1.5, 14.95, -3.02], [s * 2.75, 15.2, -2.6], [s * 3.45, 15.9, -1.6]], .15, 4));
  const br = P('body_rivets', 'body', C.rivet, [0, 14, -2.5]);
  for (const s of [-1, 1]) { stud(br, [s * 2.6, 13.4, -1.75], norm([s * .6, 0, -.8]), .2); stud(br, [s * 2.55, 11.0, -2.05], norm([s * .55, 0, -.8]), .2); stud(br, [s * 1.2, 9.9, -2.3], norm([s * .3, 0, -1]), .2); }
  /* back: gear with the second core, neon seam, exhaust pipes */
  P('back_gear', 'body', C.gold, [0, 14.7, 2.6]).add(gear(1.65, 1.3, .5, 8), [0, 14.7, 2.75]);
  P('weak_core_2', 'back_gear', G0.core, [0, 14.7, 3.0], true).add(back(.95, .7, .55, 14), [0, 14.7, 3.1]);
  P('neon_back', 'body', G0.core, [0, 13, 2.3], true).add(tube([[-3.2, 15.8, 1.55], [-2.2, 13.4, 2.0], [0, 12.95, 2.3], [2.2, 13.4, 2.0], [3.2, 15.8, 1.55]], .15, 4));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const pipe = P('exhaust_pipe_' + n, 'body', C.copper, [s * 1.7, 15.8, 2.2]);
    pipe.add(tube([[s * 1.7, 15.2, 2.0], [s * 2.3, 15.8, 3.5], [s * 2.55, 16.9, 4.1], [s * 2.6, 18.3, 4.2]], .6, 6)).add(cyl(.88, .88, .5, 8), [s * 2.6, 18.4, 4.2]);
  }

  /* ---- neck, head, face ---- */
  const HY = D.headY, HR = D.headR, hc = [0, HY, 0];
  P('neck', 'body', C.dark, [0, 17.2, 0]).add(cyl(1.15, 1.05, 1.6, 10), [0, 17.9, 0]).add(cyl(1.5, 1.5, .28, 8), [0, 17.55, 0]).add(cyl(1.42, 1.42, .28, 8), [0, 18.1, 0]);
  P('head', 'neck', C.pink, [0, 18.3, 0]).add(sphereish(HR, HR * .96, HR * .93, 14, 7, -1, .75), hc);
  P('head_nape', 'head', C.purple, hc).add(sphereish(HR * 1.025, HR * .99, HR * .955, 14, 3, -.86, -.3).filter(t => (t[0][2] + t[1][2] + t[2][2]) / 3 > -.4), hc);
  P('neon_nape', 'head', G0.core, [0, HY - 1, HR * .93], true).add(tube(Array.from({ length: 7 }, (_, i) => { const a = (i - 3) * .42; return [Math.sin(a) * HR * .985, HY - .95 - Math.cos(a) * .45, Math.cos(a) * HR * .92]; }), .17, 4));
  const FY = HY - .25, FZ = -2.6;
  P('face_plate', 'head', C.cream, [0, FY, FZ]).add(sphereish(3.05, 2.65, 1.42, 16, 7), [0, FY, FZ]);
  const ez = -4.08, ey = HY + .22;
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * D.eyeX;
    P('eye_ring_' + n, 'head', C.dark, [ex, ey, ez]).add(washer(.98, 1.14, .42, 12), [ex, ey, ez + .08]);
    P('eye_' + n, 'head', G0.eye, [ex, ey, ez], true).add(disc(1.02, .96, .42, 16), [ex, ey, ez + .05]);
    P('eye_iris_' + n, 'eye_' + n, C.iris, [ex, ey, ez - .25]).add(disc(.82, .76, .2, 14), [ex, ey - .03, ez - .2]);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .38]).add(disc(.5, .44, .18, 12), [ex, ey - .06, ez - .34]);
    P('eye_shine_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .48]).add(disc(.23, .2, .16, 8), [ex - s * .26, ey + .26, ez - .45]);
    P('eyelid_' + n, 'head', C.gold, [ex, ey + 1.25, ez]).add(tube([[ex - .8, ey + 1.12, ez + .2], [ex, ey + 1.42, ez + .06], [ex + .8, ey + 1.12, ez + .2]], .17, 5));
  }
  const smile = (w, h, y0, z, n) => { const pts = []; for (let i = 0; i <= n; i++) { const a = Math.PI + i / n * Math.PI; pts.push([Math.cos(a) * w, y0 + Math.sin(a) * h]); } return prism(pts, z - .18, z + .18); };
  P('mouth', 'face_plate', C.pupil, [0, HY - 1.35, -3.9]).add(smile(1.45, 1.25, HY - 1.3, -3.88, 10));
  P('inner_mouth', 'mouth', G0.mouth, [0, HY - 2.2, -4.0], true).add(smile(.75, .42, HY - 1.95, -4.02, 6));
  P('nose', 'face_plate', C.goldDark, [0, HY - .7, -4.0]).add(sphereish(.34, .3, .3, 6, 3), [0, HY - .7, -4.0]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('ear_' + n, 'head', C.gold, [s * HR, HY - .2, 0]).add(gear(1.25, .98, .55, 8), [s * (HR + .18), HY - .25, 0], [0, X, 0]).add(cylAt([s * (HR + .1), HY - .25, 0], [s * (HR + .75), HY - .25, 0], .75, .65, 8));
    P('ear_lamp_' + n, 'ear_' + n, G0.core, [s * (HR + .75), HY - .25, 0], true).add(cylAt([s * (HR + .65), HY - .25, 0], [s * (HR + .98), HY - .25, 0], .45, .36, 10));
  }

  /* ---- jester hat ---- */
  P('hat', 'head', C.pink, [0, HY + 2, 0]).add(sphereish(3.85, 3.9, 3.62, 14, 5, .34, .995), [0, HY + .55, 0]);
  P('armor_plate_7', 'hat', C.gold, [0, HY + 2.0, 0]).add(washerY(3.35, 3.98, .85, 18, .93), [0, HY + 1.97, 0])
    .add(prism([[-1.25, HY + 2.3], [0, HY + 1.05], [1.25, HY + 2.3]], -3.98, -3.55));
  const hr = P('hat_rivets', 'armor_plate_7', C.rivet, [0, HY + 2.0, -3.6]);
  for (const a of [-1.05, -.62, .62, 1.05]) { const n = norm([Math.sin(a), 0, -Math.cos(a) * .93]); hr.add(rivet([n[0] * 3.95, HY + 1.97, n[2] * 3.95], n, .2)); }
  P('hat_seam', 'hat', C.purple, [0, HY + 3.4, 0]).add(tube([[0, HY + 2.45, -3.55], [0, HY + 3.7, -2.75], [0, HY + 4.45, -.9]], .22, 4)).add(tube([[0, HY + 4.45, .9], [0, HY + 3.7, 2.75], [0, HY + 2.3, 3.55]], .22, 4));
  P('hat_chimney', 'hat', C.copper, [0, HY + 4.2, 0]).add(cyl(.78, .72, 2.8, 10), [0, HY + 5.7, 0]).add(cyl(1.25, 1.25, .7, 10), [0, HY + 7.2, 0]).add(cyl(1.05, .9, .6, 12), [0, HY + 4.45, 0]);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const path = bez([s * 1.5, 24.6, 0], [s * 3.4, 27.9, 1.6], [s * 6.8, 27.8, 1.8], [s * D.bellX, 23.5, .2], 8);
    P('horn_' + n, 'hat', C.purple, path[0]).add(horn(path, 1.9, .65, 8));
    P('horn_cuff_' + n, 'horn_' + n, C.pink, path[0]).add(horn(path.slice(0, 4), 2.0, 1.62, 8));
    const np = path.map((p, i) => [p[0], p[1], p[2] - (1.9 + (.65 - 1.9) * i / 8) * .97 - (i < 4 ? .12 : 0)]);
    P('neon_horn_' + n, 'horn_' + n, G0.core, np[0], true).add(tube(np.slice(1), .17, 4));
    const bx = s * D.bellX, by = D.bellY;
    const bell = P('bell_' + n, 'horn_' + n, C.gold, [bx, 23.5, 0]);
    bell.add(sphereish(1.32, 1.3, 1.32, 10, 6), [bx, by, 0]).add(cyl(1.45, 1.45, .3, 10), [bx, by - .15, 0]).add(cyl(.55, .4, .5, 8), [bx, by + 1.3, 0]);
    P('bell_slit_' + n, 'bell_' + n, C.dark, [bx, by - .8, -1.1]).add(box(.24, .75, .24), [bx, by - .78, -1.08], [.55, 0, 0]).add(disc(.24, .2, .2, 8), [bx, by - .42, -1.3]);
  }

  /* ---- arms, hands, juggling gears ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', i = s < 0 ? 1 : 2;
    const sh = [s * 4.3, 15.9, 0], el = [s * 6.6, 13.3, 0], wr = [s * 9.2, 11.3, -1.2], H = [s * D.handX, 10.15, -1.65];
    const coil = (p, a, b, count, r0, r1) => { for (let k = 0; k < count; k++) { const c = add(a, mul(sub(b, a), (k + .5) / count)), h = mul(norm(sub(b, a)), len(sub(b, a)) / count * .33); p.add(cylAt(sub(c, h), add(c, h), r1, r1, 8)); } };
    const arm = P('arm_' + n, 'body', C.copper, sh); arm.add(sphereish(1.15, 1.15, 1.15, 8, 4), sh).add(cylAt(sh, el, .45, .45, 6)); coil(arm, add(sh, mul(sub(el, sh), .28)), el, 3, .4, .92);
    const pa = P('armor_plate_' + i, 'arm_' + n, C.pink, [s * 4.8, 16.2, 0]);
    pa.add(sphereish(1.95, 1.75, 1.9, 10, 5, -.3, 1), [s * 5.0, 16.15, 0]).add(cyl(2.05, 2.05, .4, 10), [s * 5.0, 15.6, 0]);
    P('shoulder_gear_' + n, 'armor_plate_' + i, C.gold, [s * 5.1, 16.6, -1.75]).add(gear(.72, .54, .35, 6), [s * 5.1, 16.55, -1.8]);
    P('shoulder_lamp_' + n, 'shoulder_gear_' + n, G0.core, [s * 5.1, 16.55, -2.0], true).add(disc(.33, .26, .3, 8), [s * 5.1, 16.55, -2.05]);
    const fo = P('forearm_' + n, 'arm_' + n, C.copper, el); fo.add(sphereish(.8, .8, .8, 6, 4), el).add(cylAt(el, wr, .5, .5, 6));
    const ga = P('armor_plate_' + (i + 4), 'forearm_' + n, C.pink, add(el, mul(sub(wr, el), .2)));
    ga.add(cylAt(add(el, mul(sub(wr, el), .22)), add(el, mul(sub(wr, el), .92)), 1.05, 1.4, 12));
    const cf = P('cuff_' + n, 'armor_plate_' + (i + 4), C.gold, wr);
    for (const [t, r] of [[.26, 1.22], [.9, 1.52]]) { const c = add(el, mul(sub(wr, el), t)), h = mul(norm(sub(wr, el)), .24); cf.add(cylAt(sub(c, h), add(c, h), r, r, 10)); }
    const hand = P('hand_' + n, 'forearm_' + n, C.teal, wr);
    hand.add(sphereish(1.35, 1.0, 1.3, 9, 5), H);
    for (let f = 0; f < 3; f++) hand.add(bev(.62, .62, 1.15, .18), [H[0] + s * (f - 1) * .68, H[1] + .15 + jit(), H[2] - 1.25], [-.35, 0, 0]);
    hand.add(bev(.6, .9, .6, .18), [H[0] - s * 1.3, H[1] + .45, H[2] - .35], [0, 0, s * .4]);
    const g = [s * 10.35, 13.15, -2.0];
    P('juggle_gear_' + n, 'hand_' + n, C.gold, g).add(gear(1.7, 1.32, .65, 8), g);
    P('juggle_core_' + n, 'juggle_gear_' + n, G0.core, g, true).add(disc(.88, .66, .95, 12), g);
  }

  /* ---- spring legs and curled shoes ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 1.9, 9.3, 0], knee = [s * 2.45, 6.0, 0], ank = [s * D.legX, 2.7, 0];
    const coil = (p, a, b, count) => { for (let k = 0; k < count; k++) { const c = add(a, mul(sub(b, a), (k + .5) / count)), h = mul(norm(sub(b, a)), len(sub(b, a)) / count * .32); p.add(cylAt(sub(c, h), add(c, h), 1.15, 1.15, 8)); } };
    const leg = P('leg_' + n, 'body', C.copper, hip); leg.add(cylAt(hip, knee, .55, .55, 6)); coil(leg, hip, knee, 3);
    P('knee_' + n, 'leg_' + n, C.gold, knee).add(cylAt([knee[0] - 1.15, knee[1], 0], [knee[0] + 1.15, knee[1], 0], .7, .7, 10));
    const shin = P('shin_' + n, 'leg_' + n, C.copper, knee); shin.add(cylAt(knee, ank, .55, .55, 6)); coil(shin, add(knee, mul(sub(ank, knee), .14)), add(knee, mul(sub(ank, knee), .86)), 3);
    P('ankle_cuff_' + n, 'shin_' + n, C.gold, ank).add(cyl(1.3, 1.45, .75, 12), [ank[0], 2.85, 0]);
    const x = ank[0] + s * .15;
    const foot = P('foot_' + n, 'shin_' + n, C.pink, ank);
    foot.add(bev(3.5, 2.05, 4.0, .8, .8), [x, 1.55, -.45]).add(bev(2.5, 1.35, 1.7, .5), [x + s * .2, 1.2, -2.6]);
    P('sole_' + n, 'foot_' + n, C.goldDark, [x, .3, -.6]).add(bev(3.75, .55, 4.5, .2), [x, .275, -.75]).add(bev(2.6, .55, 1.8, .2), [x + s * .2, .275, -2.8]);
    const curl = bez([x + s * .2, 1.25, -2.9], [x + s * 1.1, .2, -5.0], [x + s * 2.7, .9, -5.7], [x + s * 2.35, 2.9, -4.5], 8);
    P('toe_curl_' + n, 'foot_' + n, C.purple, curl[0]).add(horn(curl, 1.0, .3, 6));
    P('toe_bell_' + n, 'toe_curl_' + n, C.gold, curl[8]).add(sphereish(.48, .48, .48, 6, 3), curl[8]);
    P('shoe_cap_' + n, 'foot_' + n, C.purple, [x, 2.2, .7]).add(bev(3.55, 1.05, 1.45, .35), [x, 2.15, .95]);
    const sr = P('shoe_rivets_' + n, 'foot_' + n, C.rivet, [x + s * 1.68, 1.2, -.4]);
    for (const z of [-1.6, -.4, .8]) sr.add(rivet([x + s * 1.68, 1.2, z], [s, 0, 0], .2));
  }
  P('weak_core_3', 'leg_L', G0.core, [-2.45, 6.0, -.9], true).add(disc(.82, .62, .6, 12), [-2.45, 6.0, -1.05]);

  const HS = 1.13, big = v => [v[0] * HS, 18.2 + (v[1] - 18.2) * HS, v[2] * HS];
  const onHead = p => !!p && (p.name === 'head' || onHead(map[p.parent]));
  for (const p of parts) if (onHead(p)) { p.pivot = big(p.pivot); p.tris = p.tris.map(t => t.map(big)); }
  for (const [name, c] of [['head', hc], ['face_plate', [0, FY, FZ]], ['hat', [0, HY + .55, 0]], ['bell_L', [-D.bellX, D.bellY, 0]], ['bell_R', [D.bellX, D.bellY, 0]]]) map[name].smooth = big(c);

  /* ---- fit to the reference box: factors stay near 1, footprint centred, feet on Y 0 ---- */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { if (p.smooth) p.smooth = fit(p.smooth); p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  for (const p of parts) REST[p.name] = p.pivot[1];
  return { spec, parts, map, fitScale: k };
}

