//@@spec
/* ---------- CHARACTER SPEC: change this object to get the next character ---------- */
const SPEC = {
  id: 'Boss_LeviathanBell', name: 'LeviathanBell', type: 'BOSS', seed: 11,
  // Height is the brief's 14. Width and depth follow the reference sheet (brief guide value was 12 x 14 x 12).
  size: [8.0, 14, 11.0], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', mouth: 'FF7A1A' },
  palette: { teal: '2F7480', tealDark: '245662', copper: 'C98A3C', brass: 'E0AC48', brassDark: '9A6A2A', cream: 'E8BF80', creamDark: 'B08552', dark: '2F3A40', rivet: 'F6D27A', pupil: '241812', white: 'FFFFFF', pink: 'E07BB4', green: '8FCB7E' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 48, clonk: 165, whine: 150 }
};

//@@build
/* ---------- builder ---------- */
// loft with a free centre line, used for the bent tail: rings = [centre, radius]
function hose(path, n) {
  const T = [], rings = path.map(([p, r], i) => { const d = norm(sub(path[Math.min(i + 1, path.length - 1)][0], path[Math.max(i - 1, 0)][0]));
    const u = norm(cross(d, [1, 0, 0])), v = cross(d, u);
    return Array.from({ length: n }, (_, k) => { const a = k / n * Math.PI * 2; return add(p, add(mul(u, Math.cos(a) * r), mul(v, Math.sin(a) * r))); }); });
  for (let i = 0; i < path.length - 1; i++) { const c = mul(add(path[i][0], path[i + 1][0]), .5);
    for (let k = 0; k < n; k++) { const l = (k + 1) % n; T.push(...orient(quad(rings[i][k], rings[i][l], rings[i + 1][l], rings[i + 1][k]), c)); } }
  for (const [e, q] of [[0, 1], [path.length - 1, path.length - 2]]) for (let k = 1; k < n - 1; k++) T.push(...orient([[rings[e][0], rings[e][k], rings[e][k + 1]]], path[q][0]));
  return T;
}
function prism(pts, y0, y1) { // convex outline in x,z extruded along y
  const T = [], A = pts.map(p => [p[0], y0, p[1]]), B = pts.map(p => [p[0], y1, p[1]]), n = pts.length;
  for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...quad(A[i], A[j], B[j], B[i])); }
  for (let i = 1; i < n - 1; i++) T.push([A[0], A[i], A[i + 1]], [B[0], B[i + 1], B[i]]);
  const c = [pts.reduce((s, p) => s + p[0], 0) / n, (y0 + y1) / 2, pts.reduce((s, p) => s + p[1], 0) / n];
  return orient(T, c);
}
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], back = [X, 0, 0], side = [0, 0, X];
  // superellipsoid radius of a loft ring, used to sit details exactly on a surface
  const surfZ = (x, a, b, zc, e, dir) => zc + dir * b * Math.pow(Math.max(0, 1 - Math.pow(Math.min(1, Math.abs(x / a)), e)), 1 / e);
  // a part built facing -Z at the origin, then turned by yaw and moved
  const facing = (t, at, yaw) => t.map(q => q.map(v => add(rot(v, [0, yaw, 0]), at)));

  /* ---- torso: teal riveted barrel ---- */
  const body = P('body', null, C.teal, [0, 4.6, 0]);
  body.add(loft([[4.0, 1.15, 1.25, .1], [4.7, 1.85, 2.05, 0], [6.1, 2.35, 2.6, -.2], [7.6, 2.45, 2.7, -.3], [8.7, 2.2, 2.4, -.55], [9.5, 1.65, 1.85, -.9]], 16, 2.6));
  const seams = P('body_seams', 'body', C.tealDark, [0, 6.9, -2.8]);
  const bz = (x, y) => { const t = y < 6.1 ? [2.05 + .55 * (y - 4.7) / 1.4, 0 - .2 * (y - 4.7) / 1.4, 1.85 + .5 * (y - 4.7) / 1.4] : y < 7.6 ? [2.6 + .1 * (y - 6.1) / 1.5, -.2 - .1 * (y - 6.1) / 1.5, 2.35 + .1 * (y - 6.1) / 1.5] : [2.7 - .3 * (y - 7.6) / 1.1, -.3 - .25 * (y - 7.6) / 1.1, 2.45 - .25 * (y - 7.6) / 1.1]; return { b: t[0], zc: t[1], a: t[2], x }; };
  const zf = (x, y) => { const q = bz(x, y); return surfZ(x, q.a, q.b, q.zc, 2.6, -1); }, zb = (x, y) => { const q = bz(x, y); return surfZ(x, q.a, q.b, q.zc, 2.6, 1); };
  for (const x of [-1.15, 1.15]) seams.add(tube([[x, 5.0, zf(x, 5.0)], [x, 6.1, zf(x, 6.1)], [x, 7.6, zf(x, 7.6)], [x, 8.9, zf(x, 8.7) + .15]], .09, 4));
  seams.add(tube([[-1.9, 5.25, zf(1.9, 5.25)], [-.8, 5.15, zf(.8, 5.15)], [.8, 5.15, zf(.8, 5.15)], [1.9, 5.25, zf(1.9, 5.25)]], .09, 4));
  seams.add(tube([[0, 4.9, zb(0, 4.9)], [0, 6.3, zb(0, 6.3)]], .09, 4));
  const collar = P('collar', 'body', C.brass, [0, 9.3, -1.2]);
  collar.add(loft([[9.02, 2.14, 2.34, -.75], [9.3, 2.24, 2.46, -.85], [9.55, 2.0, 2.2, -.95]], 12, 2.6));
  const riv = P('body_rivets', 'body', C.rivet, [0, 7, -2.6]);
  for (const s of [-1, 1]) {
    for (const y of [5.6, 6.5, 7.45, 8.4]) riv.add(rivet([s * 1.42, y, zf(1.42, y)], norm([s * .35, 0, -1]), .13));
    for (const y of [5.3, 8.1]) riv.add(rivet([s * .5, y, zb(.5, y)], [0, 0, 1], .13));
  }
  for (const x of [-1.55, -.8, 0, .8, 1.55]) riv.add(rivet([x, 9.28, surfZ(x, 2.24, 2.46, -.85, 2.6, -1)], norm([x * .4, 0, -1]), .13));

  /* chest gear and weak points */
  const cgz = zf(0, 6.9) - .12;
  P('chest_gear', 'body', C.brass, [0, 6.9, cgz]).add(gear(1.32, 1.02, .34, 7), [0, 6.9, cgz]);
  P('chest_ring', 'body', C.brassDark, [0, 6.9, cgz]).add(washer(.68, .9, .34, 8), [0, 6.9, cgz - .12]);
  P('weak_core_1', 'body', G_.core, [0, 6.9, cgz], true).add(cyl(.72, .46, .46, 10), [0, 6.9, cgz - .24], front);
  const bgz = zb(0, 7.9) + .12;
  P('back_gear', 'body', C.brass, [0, 7.9, bgz]).add(gear(1.18, .9, .34, 7), [0, 7.9, bgz]);
  P('weak_core_2', 'body', G_.core, [0, 7.9, bgz], true).add(cyl(.66, .42, .44, 10), [0, 7.9, bgz + .24], back);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', x = s * 1.66, y = 8.0, z = zf(1.66, 8.0);
    P('porthole_' + n, 'body', C.brass, [x, y, z]).add(facing(washer(.34, .55, .3, 7), [x, y, z - .03], -s * .5));
    P('porthole_glass_' + n, 'porthole_' + n, C.dark, [x, y, z]).add(facing(place(cyl(.4, .34, .2, 7), [0, 0, 0], front), [x, y, z], -s * .5));
  }
  /* barnacles: deterministic scatter, little six sided cups */
  const bp = P('barnacles_pink', 'body', C.pink, [0, 7, 0]), bg = P('barnacles_green', 'body', C.green, [0, 7, 0]);
  const barn = (p, x, y, dir, r) => { const z = dir < 0 ? zf(Math.abs(x), y) : zb(Math.abs(x), y), yaw = dir < 0 ? -x * .22 : Math.PI + x * .22;
    p.add(facing(place(cyl(r, r * .55, .24, 5), [0, 0, 0], front), [x, y, z], yaw)); };
  barn(bp, -1.95, 6.55, -1, .24); barn(bp, -1.7, 6.2, -1, .17); barn(bp, 1.85, 5.6, -1, .2); barn(bp, 1.6, 6.9, 1, .26);
  barn(bg, 1.9, 6.55, -1, .24); barn(bg, 1.62, 6.2, -1, .16); barn(bg, -1.75, 5.2, -1, .17); barn(bg, -1.55, 7.7, 1, .24);

  /* ---- head: copper whale head pushed forward ---- */
  const hz = -2.15, HR = [[10.3, 1.95, 2.4, -2.25], [10.95, 2.3, 2.8, -2.25], [11.7, 2.3, 2.75, -2.1], [12.4, 2.0, 2.3, -1.8], [12.95, 1.45, 1.65, -1.55], [13.2, .7, .85, -1.45]];
  P('head_or_core', 'body', C.copper, [0, 9.7, -1.0]).add(loft(HR, 18, 2.2));
  const headZ = (x, y) => { let i = 0; while (i < HR.length - 2 && y > HR[i + 1][0]) i++; const a = HR[i], b = HR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))), m = j => a[j] + (b[j] - a[j]) * k; return surfZ(x, m(1), m(2), m(3), 2.2, -1); };
  const headX = y => { let i = 0; while (i < HR.length - 2 && y > HR[i + 1][0]) i++; const a = HR[i], b = HR[i + 1], k = Math.max(0, Math.min(1, (y - a[0]) / (b[0] - a[0]))); return a[1] + (b[1] - a[1]) * k; };
  const hseam = P('head_bands', 'head_or_core', C.brassDark, [0, 12.6, -2.2]);
  hseam.add(tube([[0, 11.3, headZ(0, 11.3)], [0, 11.9, headZ(0, 11.9)], [0, 12.4, headZ(0, 12.4)], [0, 12.95, headZ(0, 12.95)], [0, 13.2, -1.6]], .11, 4));
  for (const s of [-1, 1]) hseam.add(tube([[s * headX(10.9) * .99, 12.3, -1.3], [s * 1.9, 12.45, -1.5], [s * 1.35, 12.97, -1.5], [0, 13.24, -1.45]], .1, 4));
  const hriv = P('head_rivets', 'head_or_core', C.rivet, [0, 12.4, -3.6]);
  for (const y of [11.55, 12.1, 12.65]) for (const s of [-1, 1]) hriv.add(rivet([s * .32, y, headZ(.32, y)], norm([0, .35, -1]), .12));
  for (const s of [-1, 1]) for (const [y, z] of [[11.4, -.9], [12.1, -.9], [10.95, -.6]]) hriv.add(rivet([s * headX(y) * .95, y, z], [s, 0, 0], .14));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const gx = s * (headX(11.6) - .02);
    P('head_gear_' + n, 'head_or_core', C.brass, [gx, 11.75, -1.75]).add(gear(.55, .4, .26, 5).map(t => t.map(v => add(rot(v, [0, X, 0]), [gx, 11.75, -1.75]))));
    const ex = s * 1.2, ey = 11.55, ez = headZ(1.2, 11.55) - .02, yaw = -s * .32, at = [ex, ey, ez];
    P('eye_ring_' + n, 'head_or_core', C.brassDark, at).add(facing(washer(.5, .72, .3, 8), add(at, rot([0, 0, -.02], [0, yaw, 0])), yaw));
    P('eye_' + n, 'head_or_core', G_.eye, at, true).add(facing(place(cyl(.56, .46, .28, 10), [0, 0, -.08], front), at, yaw));
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, add(at, rot([0, 0, -.22], [0, yaw, 0]))).add(facing(place(cyl(.34, .24, .18, 10), [-s * .04, -.02, -.27], front), at, yaw));
    P('eye_glint_' + n, 'eye_pupil_' + n, C.white, add(at, rot([0, 0, -.36], [0, yaw, 0]))).add(facing(place(cyl(.11, .08, .16, 6), [-.1, .12, -.37], front), at, yaw));
    P('eyelid_' + n, 'head_or_core', C.copper, [ex, 12.5, ez - .1]).add(facing(bev(.94, .16, .4, .05), [ex, 12.42, ez - .02], yaw));
  }
  /* pipes: two short nozzles per side on top */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const p = P('pipe_' + n, 'head_or_core', C.brassDark, [s * 1.0, 12.6, -1.5]);
    for (const [a, b, r] of [[[s * .82, 12.55, -1.65], [s * 1.08, 13.7, -1.65], .28], [[s * 1.42, 12.25, -1.05], [s * 1.95, 13.25, -.95], .26]]) {
      const d = norm(sub(b, a));
      p.add(tube([a, b], r, 5)).add(tube([sub(b, mul(d, .22)), add(b, mul(d, .02))], r * 1.35, 5)).add(tube([add(a, mul(d, .28)), add(a, mul(d, .48))], r * 1.4, 5));
    }
    P('pipe_tip_' + n, 'pipe_' + n, C.copper, [s * 1.1, 13.75, -1.65]).add(cyl(.26, 0, .34, 6), [s * 1.11, 13.93, -1.65], [0, 0, -s * .19])
      .add(cyl(.24, 0, .3, 6), [s * 2.02, 13.44, -.93], [0, 0, -s * .46]);
  }
  /* mouth: orange inside, cream bell shaped lower jaw with grooves, copper lip */
  const JR = [[9.2, 1.1, 1.45, -2.0], [9.45, 1.75, 2.2, -2.15], [9.85, 2.1, 2.62, -2.25], [10.34, 2.1, 2.62, -2.27]];
  P('jaw', 'head_or_core', C.cream, [0, 10.15, -.5]).add(loft(JR, 16, 2.2));
  const jz = (x, y) => { let i = 0; while (i < JR.length - 2 && y > JR[i + 1][0]) i++; const a = JR[i], b = JR[i + 1], k = (y - a[0]) / (b[0] - a[0]), m = j => a[j] + (b[j] - a[j]) * k; return surfZ(x, m(1), m(2), m(3), 2.2, -1); };
  const jl = P('jaw_lines', 'jaw', C.creamDark, [0, 9.7, -4.6]);
  for (const x of [-.9, 0, .9]) jl.add(tube([[x * .7, 9.28, jz(x * .7, 9.28)], [x * .9, 9.5, jz(x * .9, 9.5)], [x, 9.8, jz(x, 9.8)]], .09, 4));
  // smile: a crescent mouth on the front, copper upper lip and cream lower lip that drops with the jaw
  const MW = 1.75, mt = x => 10.8 + .34 * (x / MW) * (x / MW), mb = x => 10.02 + 1.06 * (x / MW) * (x / MW);
  const mz = (x, y) => Math.min(headZ(x, y), jz(x, Math.min(y, 10.3))) - .1, XS = [-1.75, -1.25, -.65, 0, .65, 1.25, 1.75];
  const mouth = P('mouth_inner', 'head_or_core', G_.mouth, [0, 10.8, mz(0, 10.6) + .3], true);
  for (let i = 0; i < XS.length - 1; i++) { const a = XS[i], b = XS[i + 1];
    const q = x => [[x, mt(x), mz(x, mt(x))], [x, mb(x), mz(x, mb(x))], [x, mt(x), mz(x, mt(x)) + .34], [x, mb(x), mz(x, mb(x)) + .34]];
    const [A, B, C2, D] = q(a), [E, F, G2, H] = q(b);
    mouth.add(orient([...quad(A, E, F, B), ...quad(C2, G2, H, D), ...quad(A, E, G2, C2), ...quad(B, F, H, D)], [(a + b) / 2, (mt(a) + mb(b)) / 2, mz((a + b) / 2, 10.6) + .17])); }
  const lip = P('smile_lip', 'head_or_core', C.copper, [0, 10.8, mz(0, 10.8)]);
  lip.add(tube([-2.0, -1.4, -.7, 0, .7, 1.4, 2.0].map(x => [x, mt(x) + .05, mz(x, mt(x)) - .02]), .14, 4));
  map.jaw.add(tube([-1.75, -1.2, -.6, 0, .6, 1.2, 1.75].map(x => [x, mb(x) - .05, mz(x, mb(x)) - .02]), .15, 4));

  /* ---- arms: round pauldrons, brass piston arm, big teal gauntlets ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    const sh = [s * 2.6, 8.35, -.4], el = [s * 3.12, 6.3, -.35], wr = [s * 3.2, 4.15, -.5], sx = s * 2.85;
    P('shoulder_' + n, 'body', C.teal, sh).add(loft([[7.75, .92, 1.08, -.4], [8.3, 1.08, 1.24, -.4], [8.9, .92, 1.02, -.4], [9.25, .45, .52, -.4]], 12, 2.3), [sx, 0, 0]);
    const st = P('shoulder_trim_' + n, 'shoulder_' + n, C.brass, [sx, 7.75, -.4]);
    st.add(loft([[7.55, .96, 1.12, -.4], [7.84, 1.03, 1.19, -.4]], 12, 2.3), [sx, 0, 0]);
    st.add(cyl(.46, .46, .3, 7).map(t => t.map(v => rot(v, [X, 0, 0]))).map(t => t.map(v => add(rot(v, [0, X, 0]), [s * 3.86, 8.3, -.4]))));
    const arm = P('arm_' + n, 'body', C.brassDark, sh);
    arm.add(tube([sh, el], .48, 6)).add(cyl(.56, .56, .95, 8), el, side);
    P('forearm_' + n, 'arm_' + n, C.teal, el).add(loft([[4.3, .64, .74, -.45], [4.7, .84, .96, -.45], [5.55, .8, .9, -.42], [6.05, .52, .6, -.36]], 12, 2.8), [s * 3.2, 0, 0]);
    const ft = P('forearm_trim_' + n, 'forearm_' + n, C.brass, [s * 3.2, 4.4, -.45]);
    ft.add(loft([[4.24, .72, .82, -.45], [4.54, .88, 1.0, -.45]], 10, 2.8), [s * 3.2, 0, 0]).add(loft([[5.68, .76, .86, -.42], [5.9, .68, .78, -.4]], 10, 2.8), [s * 3.2, 0, 0]);
    P('forearm_ring_' + n, 'forearm_' + n, C.brass, [s * 3.2, 5.12, -1.4]).add(washer(.36, .58, .26, 8), [s * 3.2, 5.12, -1.38]);
    P('arm_light_' + n, 'forearm_' + n, G_.core, [s * 3.2, 5.12, -1.4], true).add(cyl(.42, .28, .26, 8), [s * 3.2, 5.12, -1.44], front);
    const hand = P('hand_' + n, 'forearm_' + n, C.teal, wr), hx = s * 3.2;
    hand.add(bev(1.24, .95, 1.3, .34), [hx, 3.72, -.5]);
    for (let i = 0; i < 3; i++) hand.add(box(.34, .8, .44), [hx - s * .4 + s * i * .4, 3.22, -1.08], [.12, 0, 0]).add(box(.32, .3, .5), [hx - s * .4 + s * i * .4, 2.83, -.86]);
    hand.add(bev(.4, .84, .46, .14), [hx - s * .68, 3.5, -.66], [0, 0, -s * .2]);
    const kn = P('knuckles_' + n, 'hand_' + n, C.brass, [hx, 3.95, -1.1]);
    kn.add(box(1.2, .24, .4), [hx, 3.98, -1.08]);
    P('wrist_' + n, 'forearm_' + n, C.dark, wr).add(cyl(.5, .5, .42, 7), wr);
  }

  /* ---- legs: brass ball hips, disc knees, flared teal boots ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', lx = s * 1.55, hip = [s * 1.45, 4.35, 0], knee = [s * 1.62, 2.75, -.1], ank = [s * 1.68, 1.1, -.1];
    P('leg_' + n, 'body', C.brassDark, hip).add(loft([[3.75, .42, .42], [4.05, .66, .68], [4.55, .66, .68], [4.85, .42, .42]], 8, 2), [s * 1.55, 0, 0]).add(tube([hip, knee], .38, 6));
    P('knee_' + n, 'leg_' + n, C.brass, knee).add(cyl(.56, .56, 1.3, 8), knee, side).add(cyl(.28, .28, 1.56, 5), knee, side);
    P('shin_' + n, 'leg_' + n, C.teal, knee).add(loft([[1.0, .84, .96, -.15], [1.4, .8, .9, -.12], [2.15, .56, .64, -.1], [2.55, .5, .56, -.1]], 12, 2.8), [s * 1.66, 0, 0]);
    P('shin_trim_' + n, 'shin_' + n, C.brass, [s * 1.66, 1.2, -.1]).add(loft([[.94, .9, 1.02, -.15], [1.22, .92, 1.04, -.15]], 10, 2.8), [s * 1.66, 0, 0]);
    P('foot_' + n, 'shin_' + n, C.teal, ank).add(loft([[0, .98, 1.3, -.3], [.4, 1.02, 1.36, -.3], [1.0, .62, .78, -.14]], 12, 3), [s * 1.72, 0, 0]);
    P('foot_trim_' + n, 'foot_' + n, C.brass, [s * 1.72, .3, -1.6]).add(box(1.5, .5, .48), [s * 1.72, .3, -1.6]).add(rivet([s * 2.72, .5, -.3], [s, 0, 0], .28));
  }

  /* ---- tail: tapering hose, two flukes, brass propeller ---- */
  P('tail', 'body', C.teal, [0, 4.9, 1.6]).add(hose([[[0, 5.2, 1.4], 1.45], [[0, 4.45, 2.8], 1.18], [[-.25, 4.1, 3.9], .86], [[-.55, 4.4, 4.7], .6], [[-.75, 5.1, 5.15], .44]], 10));
  P('tail_band', 'tail', C.brass, [-.4, 4.25, 4.3]).add(hose([[[-.38, 4.2, 4.2], .84], [[-.47, 4.32, 4.5], .76]], 12));
  const fin = P('tail_fin', 'tail', C.tealDark, [-.3, 4.1, 4.0]);
  fin.add(prism([[-.6, 3.5], [-2.7, 4.5], [-2.85, 5.35], [-1.9, 5.0], [-.55, 4.5]], 3.95, 4.25)).add(prism([[.1, 3.5], [1.7, 4.3], [1.85, 5.1], [1.0, 4.85], [-.1, 4.5]], 3.95, 4.25));
  P('tail_pipe', 'tail', C.copper, [0, 5.3, 3.2]).add(tube([[0, 5.2, 3.1], [0, 6.05, 3.3], [.05, 6.4, 3.65]], .22, 6)).add(tube([[.02, 6.28, 3.53], [.06, 6.46, 3.72]], .32, 6));
  const hub = [-.82, 5.45, 5.5];
  const prop = P('propeller', 'tail', C.brass, hub);
  for (let i = 0; i < 3; i++) { const a = i * Math.PI * 2 / 3 + .5;
    prop.add(loft([[.3, .14, .1], [.9, .46, .11], [1.45, .5, .11], [1.8, .24, .09]], 8, 2.2).map(t => t.map(v => add(rot(rot(v, [0, .35, 0]), [0, 0, a]), hub)))); }
  P('propeller_hub', 'tail', C.brassDark, hub).add(cyl(.46, .46, .5, 8), [hub[0], hub[1], hub[2] - .08], back);
  P('weak_core_3', 'tail', G_.core, [hub[0], hub[1], hub[2] + .2], true).add(cyl(.34, .18, .4, 8), [hub[0], hub[1], hub[2] + .34], back);

  /* fit to the target box: footprint centred, feet on Y 0 */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k };
}
//@@cond
// Lasting condition per phase: phase 2 opens the mouth and raises the pipes, phase 3 adds a faster propeller.
const CONDITION = { phase2: { open: .35, rise: .18, drop: [] }, phase3: { open: .55, rise: .34, drop: [] } };
//@@pose
function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce, head = 'head_or_core';
  // body sinks while thigh and shin take the difference back, so the feet stay on the ground
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .45, 0); M('shin_' + n, 0, c * .55, -c * .12); }); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  const tail = (yaw, pitch) => { R('tail', pitch || 0, yaw, 0); R('tail_fin', (pitch || 0) * .6, yaw * .5, 0); };
  let lid = 0, jaw = 0, steam = 0, look = [0, 0];
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b * bo, 1 + .03 * (b * .5 + .5) * bo, 1 + .012 * b * bo);
    R(head, .03 * Math.sin(u * W - .9), .12 * Math.sin(u * W)); M(head, 0, .06 * Math.sin(u * W - .8), 0);
    both((n, s) => { R('arm_' + n, .05 * Math.sin(u * W - .6), 0, s * (.04 + .025 * b)); R('forearm_' + n, .07 * Math.sin(u * W - 1.2)); R('hand_' + n, .1 * Math.sin(u * W - 1.8)); M('shoulder_' + n, 0, .07 * Math.sin(u * W - .4), 0); });
    tail(.16 * Math.sin(u * W - 1.4), .05 * Math.sin(u * W * 2));
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.09 * Math.sin(u * W), .05 * Math.sin(u * W * 2)];
    steam = .18 * Math.max(0, Math.sin(u * W * 2)); jaw = .08 * Math.max(0, b); cores(1 + .06 * Math.sin(u * W * 3));
  } else if (state === 'walk') {
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .3 * sw); M('leg_' + n, 0, .34 * lift, 0); R('shin_' + n, -.3 * lift); R('foot_' + n, .3 * lift - .12 * sw); R('arm_' + n, -.3 * sw); R('forearm_' + n, -.14 * Math.sin(ph - .7)); R('hand_' + n, -.14 * Math.sin(ph - 1.4)); M('shoulder_' + n, 0, .14 * Math.abs(Math.sin(ph - .9)), 0); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .26, (step - .7) * .32 * bo, 0); R('body', -.05, Math.sin(u * W) * .09, -Math.sin(u * W) * .045); R(head, .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .5) * .035);
    tail(.3 * Math.sin(u * W - 1.2), .06 * Math.sin(u * W * 2 - 1)); steam = .2 * step; lid = .1;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .5 * an); M(ROOT, 0, h * 1.0 * bo, 0); R(head, .16 * h * ov); both((n, s) => { R('arm_' + n, -.2 * h, 0, s * .3 * h); R('hand_' + n, -.3 * h); Sc('eye_' + n, 1 + .25 * h, 1 + .25 * h, 1); });
    tail(0, -.4 * h); lid = -.6 * h; steam = h; jaw = .5 * h;
  } else if (state === 'attack') { // double fist slam: slow raise, hang, smash, heave back
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.2, 1.38, T)), slam = sm(1.2, 1.45, T) * (1 - sm(1.85, 2.8, T));
    both((n, s) => { R('arm_' + n, 2.6 * wind + .55 * slam * ov, 0, s * .2 * wind + s * .06 * slam); R('forearm_' + n, .35 * wind + .3 * slam); R('hand_' + n, .3 * wind - .25 * slam); });
    R('body', .2 * wind * an - .55 * slam * ov); R(head, .14 * wind + .2 * slam); legs(.4 * wind + 1.5 * slam);
    tail(0, -.3 * wind + .35 * slam); steam = wind; jaw = .6 * wind + .3 * slam; lid = .35 * (wind + slam); cores(1 + .3 * wind);
  } else if (state === 'attack2') { // bell call: deep breath, then a ringing bellow from the mouth
    const wind = sm(0, 1.15, T) * (1 - sm(1.3, 1.45, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.9, 3.0, T));
    R('body', .22 * wind * an - .2 * shot * ov); R(head, .3 * wind - .24 * shot, 0, Math.sin(T * 30) * .04 * shot); Sc('body', 1 + .08 * wind, 1 + .06 * wind, 1 + .08 * wind);
    both((n, s) => { R('arm_' + n, -.35 * wind + .25 * shot, 0, s * (.45 * wind + .3 * shot)); R('forearm_' + n, .6 * wind); });
    legs(.6 * wind + .3 * shot); tail(Math.sin(T * 9) * .25 * shot, -.3 * wind); lid = .6 * wind - .4 * shot; jaw = .2 * wind + 1.5 * shot * ov; steam = .7 * wind + 1.2 * shot; cores(1 + .35 * wind);
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .12, 0, k * .45); R('body', k * .14, 0, j * .06); R(head, k * .2 * ov, 0, j * .14); both((n, s) => R('arm_' + n, -.2 * k, 0, s * .25 * k)); Sc('body', 1 + j * .06, 1 - j * .07, 1 + j * .06);
    tail(j * .4, -.2 * k); lid = k; steam = Math.abs(j); jaw = .6 * k; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); both((n, s) => R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .1)); tail(.1 * Math.sin(u * W), .2); lid = .55; look = [.1 * Math.cos(u * W * 2), .08 * Math.sin(u * W * 2)]; jaw = .3;
  } else if (state === 'stunned') { // downed: weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.3 * k); R('body', -.28 * k); R(head, -.18 * k, 0, .18 * Math.sin(T * 3) * k); both((n, s) => { R('arm_' + n, .3 * k, 0, s * .14 * k); R('forearm_' + n, -.2 * k); }); tail(0, .4 * k); lid = .75 * k; jaw = .7 * k; cores(1 + (.35 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // shake and swell, then burst apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .15 * shake, -3.4 * f + bnc * .6, 0); Sc('body', 1 + .12 * shake, 1 + .1 * shake, 1 + .12 * shake);
    R('body', .14 * f, 0, .08 * f); M(head, 0, 1.4 * bump(1.2, 1.55, 2.2, T), -.6 * f); R(head, -.35 * f, .5 * f, .3 * f);
    both((n, s) => { M('arm_' + n, s * 1.6 * f, -.6 * f + bnc, 0); R('arm_' + n, .4 * f, 0, s * .9 * f); M('shoulder_' + n, s * 1.2 * f, bump(1.2, 1.6, 2.4, T) * 2 - 3.2 * sm(1.6, 2.2, T), .8 * f); R('shoulder_' + n, f, 0, s * 1.4 * f);
      M('leg_' + n, s * .7 * f, 3.0 * f - bnc * .6, 0); R('leg_' + n, 1.35 * f, 0, s * .3 * f); M('pipe_' + n, s * 1.5 * f, bump(1.2, 1.55, 2.3, T) * 2, 0); });
    M('propeller', 0, bump(1.2, 1.5, 2.2, T) * 1.5, 1.8 * f); tail(.5 * f, .2 * f); lid = sm(1.0, 1.6, T); jaw = sm(1.0, 1.5, T) * 1.2; steam = shake * 1.2; cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); steam = bump(1.0, 1.3, 2.0, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * 6.283, 0);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.7 * dip * an); M(ROOT, 0, h * 1.1 * bo, 0); R('body', 0, Math.sin(T * 6) * .14 * up); both((n, s) => { R('arm_' + n, 2.4 * up, 0, s * .55 * up); R('forearm_' + n, .3 * up + .25 * Math.sin(T * 12) * up); }); R(head, .08 * up, 0, .14 * Math.sin(T * 6) * up);
    tail(.45 * Math.sin(T * 10) * up, -.25 * up); lid = -.2 * up; jaw = .8 * up; steam = (.6 + .4 * Math.sin(T * 12)) * up;
  } else if (state === 'taunt') { // signature gesture: beats the chest core like a drum
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T));
    both((n, s) => { const d = Math.max(0, Math.sin(T * 11 + (s > 0 ? Math.PI : 0))); R('arm_' + n, .7 * k, s * .55 * k, -s * .05 * k); R('forearm_' + n, (.8 + .35 * d) * k, s * .65 * k, 0); }); R('body', .1 * k); R(head, .14 * k); tail(.2 * Math.sin(T * 11) * k); lid = .25 * k; jaw = .5 * k; cores(1 + .18 * k * Math.abs(Math.sin(T * 11)));
  } else if (state === 'entrance') { // rises from a crouch, then rings out a roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    legs(1.5 * (1 - rise)); R('body', -.3 * (1 - rise) + .16 * roar); R(head, -.3 * (1 - rise) + .24 * roar + sh * .02); both((n, s) => { R('arm_' + n, .25 * roar, 0, s * .95 * roar * ov); R('forearm_' + n, .6 * roar); R('hand_' + n, -.3 * roar); });
    M('body', sh * .06, 0, 0); tail(.3 * sh, -.3 * roar); lid = 1 - sm(1.0, 1.5, T); jaw = 1.4 * roar; steam = 1.2 * roar;
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .12 * k, sh * .04, 0); R(head, .18 * k, sh * .08, 0); both((n, s) => { R('arm_' + n, .3 * k, 0, s * .85 * k); R('forearm_' + n, .5 * k); M('shoulder_' + n, 0, .25 * Math.abs(sh), 0); });
    tail(sh * .5, -.3 * k); lid = state === 'enrage' ? .35 * k : -.3 * k; jaw = 1.1 * k; steam = 1.2 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') { const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T); jaw += c.open * f; steam += c.rise * 2 * f; }
  // gears turn in whole teeth, the propeller in whole turns, so loops close without a jump
  { const q = S.loop ? u * W : sm(0, S.d, T) * W * 2, calm = state === 'idle' || state === 'stun';
    R('chest_gear', 0, 0, calm ? q / 7 * 2 : q); R('back_gear', 0, 0, calm ? -q / 7 * 2 : -q);
    both((n, s) => R('head_gear_' + n, s * q * (calm ? 1 / 7 * 2 : 1), 0, 0));
    R('propeller', 0, 0, q * (calm ? 1 : state === 'death' ? 0 : cond && cond.rise > .2 ? 5 : 3)); }
  both(n => { M('pipe_' + n, 0, Math.min(1.6, steam) * .18, 0); });
  M('jaw', 0, -.18 * jaw, 0); R('jaw', -.1 * jaw); Sc('mouth_inner', 1, 1 + .32 * jaw, 1);
  both(n => { M('eyelid_' + n, 0, Math.max(0, -lid) * .2 - Math.max(0, lid) * .82, 0); Sc('eyelid_' + n, 1, 1 + Math.max(0, lid) * 4.4, 1); M('eye_pupil_' + n, look[0], look[1], 0); });
  // hips cancel the lean of the torso so the boots never slide into the floor
  if (state !== 'death' && P.body) both(n => R('leg_' + n, -P.body.r[0], 0, -P.body.r[2]));
  return P;
}

//@@lists
const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eyelid', 'pipe', 'pipe_tip', 'head_gear', 'porthole', 'porthole_glass', 'shoulder', 'shoulder_trim', 'arm', 'forearm', 'forearm_trim', 'forearm_ring', 'arm_light', 'hand', 'knuckles', 'wrist', 'leg', 'knee', 'shin', 'shin_trim', 'foot', 'foot_trim'];
const REQUIRED = ['body', 'head_or_core', 'jaw', 'mouth_inner', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'chest_gear', 'back_gear', 'collar', 'tail', 'tail_fin', 'propeller'].concat(['eye_glint_L', 'eye_glint_R'], ...PAIRED.map(n => [n + '_L', n + '_R']));
//@@decor
const DECOR = /rivets|trim|barnacles|light|seams|lines|bands|ring|eyelid|glint|knuckles/;
