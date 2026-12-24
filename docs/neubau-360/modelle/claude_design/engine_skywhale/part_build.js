/* ---------- extra geometry for the SkyWhale ---------- */
// whale hull along Z: station = [z, half width, height above centre, height below centre, centre y]
const WH = [[-5.05, 1.5, 1.6, 1.3, 8.55], [-4.88, 2.25, 2.2, 1.85, 8.57], [-4.5, 3.0, 2.95, 2.5, 8.61], [-3.85, 3.58, 3.48, 3.0, 8.65], [-3.0, 3.93, 3.83, 3.3, 8.68], [-2.2, 4.1, 4.0, 3.45, 8.7], [-.4, 4.15, 4.1, 3.5, 8.7], [.45, 4.06, 4.0, 3.42, 8.72], [1.3, 3.8, 3.75, 3.2, 8.75], [2.05, 3.42, 3.4, 2.88, 8.8], [2.8, 2.9, 2.9, 2.45, 8.85], [4.0, 1.8, 1.9, 1.55, 9.0], [4.8, 1.0, 1.1, .9, 9.15]];
for (const q of WH) q[1] *= .93;
const EXP = 2.25;
function station(z) { let i = 0; while (i < WH.length - 2 && WH[i + 1][0] < z) i++; const a = WH[i], b = WH[i + 1], k = Math.max(0, Math.min(1, (z - a[0]) / (b[0] - a[0]))); return a.map((v, j) => v + (b[j] - v) * k); }
const ringPt = (s, a, grow) => { const c = Math.cos(a), n = Math.sin(a), e = 2 / EXP; return [Math.sign(c) * Math.pow(Math.abs(c), e) * (s[1] + (grow || 0)), s[4] + Math.sign(n) * Math.pow(Math.abs(n), e) * ((n > 0 ? s[2] : s[3]) + (grow || 0)), s[0]]; };
// one skin surface split into colour panels, so two parts never overlap
function whaleShell(z0, z1, n, pick, capA, capB) {
  const S = WH.filter(s => s[0] >= z0 - .01 && s[0] <= z1 + .01), R = S.map(s => Array.from({ length: n }, (_, i) => ringPt(s, i / n * Math.PI * 2))), T = [];
  for (let r = 0; r < R.length - 1; r++) for (let i = 0; i < n; i++) { const j = (i + 1) % n; if (!pick(Math.sin((i + .5) / n * Math.PI * 2), S[r][0])) continue;
    T.push(...orient(quad(R[r][i], R[r][j], R[r + 1][j], R[r + 1][i]), [0, (S[r][4] + S[r + 1][4]) / 2, (S[r][0] + S[r + 1][0]) / 2])); }
  for (const [want, e] of [[capA, 0], [capB, R.length - 1]]) { if (!want) continue; const c = [0, S[e][4], S[e][0] + (e ? .12 : -.18)];
    for (let i = 0; i < n; i++) { const j = (i + 1) % n; if (pick(Math.sin((i + .5) / n * Math.PI * 2), S[e][0])) T.push(...orient([[c, R[e][i], R[e][j]]], [0, S[e][4], S[e][0] + (e ? -1 : 1)])); } }
  return T;
}
// z of the face surface at (x, y), found by walking back from the nose
function faceZ(x, y) { for (let z = -5.2; z < 0; z += .04) { const s = station(z), h = y > s[4] ? s[2] : s[3]; if (z >= -5.05 && Math.pow(Math.abs(x) / s[1], EXP) + Math.pow(Math.abs(y - s[4]) / h, EXP) <= 1) return z; } return -2; }
// a curved plate glued onto the face between two height curves
function facePatch(x0, x1, nx, ny, yTop, yBot, out, depth) {
  const at = (i, j, o) => { const x = x0 + (x1 - x0) * i / nx, t = yTop(x), b = yBot(x), y = b + (t - b) * j / ny; return [x, y, faceZ(x, y) - o]; }, T = [];
  for (let i = 0; i < nx; i++) for (let j = 0; j < ny; j++) T.push(...orient(quad(at(i, j, out), at(i + 1, j, out), at(i + 1, j + 1, out), at(i, j + 1, out)), add(at(i, j, out), [0, 0, 3])));
  const edge = [];
  for (let i = 0; i < nx; i++) edge.push([[i, 0], [i + 1, 0]]); for (let j = 0; j < ny; j++) edge.push([[nx, j], [nx, j + 1]]);
  for (let i = nx; i > 0; i--) edge.push([[i, ny], [i - 1, ny]]); for (let j = ny; j > 0; j--) edge.push([[0, j], [0, j - 1]]);
  const mx = (x0 + x1) / 2, my = (yTop(mx) + yBot(mx)) / 2, mid = [mx, my, faceZ(mx, my) - out + depth / 2];
  for (const [p, q] of edge) T.push(...orient(quad(at(p[0], p[1], out), at(q[0], q[1], out), at(q[0], q[1], out - depth), at(p[0], p[1], out - depth)), mid));
  return T;
}
// flat flipper: diamond sections swept from root to tip; chord runs along Z
function fin(st, n, tilt) {
  const R = st.map(([x, y, z, chord, th]) => Array.from({ length: n }, (_, i) => { const a = i / n * Math.PI * 2; return tilt ? [x, y + Math.cos(a) * chord * .4, z + Math.sin(a) * th / 2 + Math.cos(a) * chord * .3] : [x, y + Math.sin(a) * th / 2, z + Math.cos(a) * chord / 2]; })), T = [];
  const c = i => [st[i][0], st[i][1], st[i][2]];
  for (let r = 0; r < R.length - 1; r++) for (let i = 0; i < n; i++) { const j = (i + 1) % n; T.push(...orient(quad(R[r][i], R[r][j], R[r + 1][j], R[r + 1][i]), mul(add(c(r), c(r + 1)), .5))); }
  for (const [e, q] of [[0, 1], [R.length - 1, R.length - 2]]) for (let i = 1; i < n - 1; i++) T.push(...orient([[R[e][0], R[e][i], R[e][i + 1]]], c(q)));
  return T;
}

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], side = [0, 0, X], alongX = [0, X, 0];
  const jit = () => (rand() - .5) * .08;
  const hoop = (z, grow, r, n, m, a0, a1) => tube(Array.from({ length: n + 1 }, (_, i) => ringPt(station(z), a0 + (a1 - a0) * i / n, grow)), r, m);
  const onSkin = (z, a, grow) => ringPt(station(z), a, grow);
  const outN = (z, a) => { const p = onSkin(z, a, 0), s = station(z); return norm([p[0] / (s[1] * s[1]), (p[1] - s[4]) / (s[2] * s[2]), .02]); };
  const propeller = (p, c, r, n) => { for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + .4, ca = Math.cos(a), sa = Math.sin(a), at = (k, w) => [c[0] + ca * k - sa * w, c[1] + sa * k + ca * w];
    p.add(prism([at(.15, -.14), at(r, -.3), at(r, .24), at(.15, .14)], .18, c[2])); } };

  /* ---- balloon: rear half is the root, the face is its own nodding part ---- */
  P('body', null, C.skin, [0, 8.7, 0]).add(whaleShell(-2.2, 4.8, 24, s => s > -.28, false, true));
  P('belly_rear', 'body', C.belly, [0, 6.4, 0]).add(whaleShell(-2.2, 4.8, 24, s => s <= -.28, false, true));
  const HP = [0, 8.7, -2.2];
  P('head_or_core', 'body', C.skin, HP).add(whaleShell(-5.05, -2.2, 24, s => s > -.28, true, false));
  P('belly', 'head_or_core', C.belly, [0, 6.6, -2.2]).add(whaleShell(-5.05, -2.2, 24, s => s <= -.28, true, false));

  /* ---- face: big friendly smile ---- */
  const top = x => 7.95 + .08 * x * x, bot = x => 6.3 + .385 * x * x;
  P('mouth_cavity', 'head_or_core', C.mouth, [0, 7.3, faceZ(0, 7.3)]).add(facePatch(-2.3, 2.3, 8, 2, top, bot, .2, .26));
  P('inner_mouth', 'mouth_cavity', G_.mouth, [0, 7.2, faceZ(0, 7.2) - .25], true).add(facePatch(-1.15, 1.15, 5, 1, x => 7.3 - .12 * x * x, x => 6.45 + .3 * x * x, .3, .2));
  P('lip_top', 'head_or_core', C.seam, [0, 7.6, faceZ(0, 7.6)]).add(tube(Array.from({ length: 9 }, (_, i) => { const x = -2.42 + i * 4.84 / 8, y = top(x) + .04; return [x, y, faceZ(x, y) - .24]; }), .13, 4));
  P('lower_jaw', 'head_or_core', C.belly, [0, 6.3, -3.4]).add(tube(Array.from({ length: 9 }, (_, i) => { const x = -2.34 + i * 4.68 / 8, y = bot(x) - .1; return [x, y, faceZ(x, y) - .2]; }), .19, 4));
  const gr = P('belly_grooves', 'belly', C.groove, [0, 5.6, -4.2]);
  for (const x of [-1.75, -.6, .6, 1.75]) gr.add(tube(Array.from({ length: 3 }, (_, i) => { const y0 = bot(x) - .35, y = y0 + (5.55 + .1 * x * x - y0) * i / 2, xx = x * (1 - i * .06); return [xx, y, faceZ(xx, y) - .06]; }), .1, 3));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * 1.85, ey = 9.55, ez = faceZ(ex, ey) - .12, yaw = [0, -s * .3, 0], at = [ex, ey, ez];
    const loc = (t, o) => place(place(t, o || [0, 0, 0]), at, yaw);
    P('eye_ring_' + n, 'head_or_core', C.pupil, at).add(loc(washer(.6, .76, .34, 10), [0, 0, -.02]));
    P('eye_' + n, 'head_or_core', G_.eye, at, true).add(loc(place(cyl(.62, .52, .34, 10), [0, 0, 0], front), [0, 0, -.06]));
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, ez - .3]).add(loc(place(cyl(.45, .37, .2, 8), [0, 0, 0], front), [-s * .06, -.04, -.3]));
    P('eye_glint_' + n, 'eye_pupil_' + n, C.white, [ex, ey, ez - .42]).add(loc(box(.22, .22, .16), [.13, .15, -.43]));
    P('eye_lid_' + n, 'head_or_core', C.skin, [ex, ey + .8, ez - .3]).add(loc(box(1.34, .2, .4), [0, .92, -.14]));
    P('brow_' + n, 'head_or_core', C.seam, [ex, ey + 1.15, ez]).add(tube([[ex - .62, ey + 1.12, faceZ(ex - .62, ey + 1.12) - .12], [ex,ey + 1.42, faceZ(ex, ey + 1.42) - .14], [ex + .62, ey + 1.12, faceZ(ex + .62, ey + 1.12) - .12]], .1, 4));
    const cx = s * 3.0, cy = 8.55;
    P('cheek_' + n, 'head_or_core', C.cheek, [cx, cy, faceZ(cx, cy)]).add(facePatch(cx - .52, cx + .52, 4, 1, x => cy + .36 * Math.sqrt(Math.max(.05, 1 - Math.pow((x - cx) / .53, 2))), x => cy - .36 * Math.sqrt(Math.max(.05, 1 - Math.pow((x - cx) / .53, 2))), .1, .16));
  }

  /* ---- stitched panel seams and rivets ---- */
  const sm_ = P('panel_seams', 'body', C.seam, [0, 11, 0]);
  sm_.add(tube([-2.0, -.4, 1.3, 2.8, 4.0].map(z => onSkin(z, X, .02)), .09, 3));
  for (const a of [.34, Math.PI - .34]) sm_.add(tube([-2.0, 1.3, 3.9].map(z => onSkin(z, a, .02)), .09, 3));
  for (let i = 0; i < 5; i++) { const z = -1.5 + i * 1.15, p = onSkin(z, X, .05); sm_.add(box(.62, .12, .13), [p[0], p[1], p[2] + jit()]); }
  sm_.add(hoop(2.75, .03, .09, 10, 3, -.45, Math.PI + .45));
  const fs_ = P('face_seams', 'head_or_core', C.seam, [0, 11, -3.4]);
  fs_.add(tube([-4.88, -3.85, -2.4].map(z => onSkin(z, X, .02)), .09, 3));
  for (const s of [-1, 1]) fs_.add(tube([12.2, 11.6, 11.0].map((y, i) => { const x = s * (.55 + i * .1); return [x, y, faceZ(x, y) - .03]; }), .08, 3));
  for (const [y, z] of [[11.75, 0]]) for (const s of [-1, 1]) { const x = s * (.55 + (11.7 - y) * .2); fs_.add(box(.34, .11, .13), [x, y, faceZ(x, y) - .06]); }

  /* ---- brass harness: hoop around the face and a second band further back ---- */
  const hb = P('harness_bands', 'body', C.brass, HP);
  hb.add(hoop(-2.2, .16, .28, 12, 4, -.62, Math.PI + .62)).add(hoop(1.3, .12, .24, 12, 3, -.62, Math.PI + .62));
  const hr = P('harness_rivets', 'harness_bands', C.brassDark, HP);
  for (const z of [-2.2, 1.3]) for (let i = 0; i < 7; i++) { const a = -.35 + i * (Math.PI + .7) / 6, p = onSkin(z, a, z < 0 ? .4 : .34), n = outN(z, a); hr.add(rivet(p, n, .15)); }
  const rg = P('skin_rivets', 'body', C.brassDark, [0, 9, 0]);
  for (const s of [-1, 1]) for (const [z, a] of [[-.6, .5], [2.2, .6], [3.3, .9], [-1.0, 1.25], [2.4, 1.2]]) { const aa = s > 0 ? a : Math.PI - a; rg.add(rivet(onSkin(z, aa, .02), outN(z, aa), .12)); }

  /* ---- side gears with weak cores 2 and 3 ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', gx = s * (station(1.3)[1] + .34), c = [gx, 8.9, 1.3];
    P('side_gear_' + n, 'body', C.brass, c).add(gear(1.25, 1.0, .5, 7), c, alongX);
    P('weak_core_' + (s < 0 ? 2 : 3), 'side_gear_' + n, G_.core, c, true).add(place(cyl(.68, .46, .44, 9), [0, 0, 0], [0, 0, -s * X]), [gx + s * .4, 8.9, 1.3]);
    P('core_bezel_' + n, 'side_gear_' + n, C.brassDark, c).add(washer(.66, .84, .3, 8), [gx + s * .26, 8.9, 1.3], alongX);
  }

  /* ---- chimneys on top ---- */
  const ch = P('chimneys', 'body', C.copper, [0, 12.6, -.6]), cr = P('chimney_rims', 'chimneys', C.brass, [0, 13.4, -.6]);
  for (const [s, h, z] of [[-1, 13.9, -.8], [1, 13.55, -.2]]) { ch.add(cylAB([s * .62, 12.3, z], [s * .78, h, z + .15], .52, .46, 7));
    cr.add(cylAB([s * .76, h - .2, z + .13], [s * .81, h + .25, z + .18], .68, .68, 6)).add(cylAB([s * .64, 12.55, z + .03], [s * .66, 12.85, z + .06], .7, .7, 6)); }

  /* ---- flipper wings with propellers ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', root = [s * 3.3, 7.8, -1.2];
    const W = [[3.15, 7.95, -1.8, 2.4, .9], [4.15, 7.2, -1.6, 3.6, .72], [5.05, 6.3, -1.0, 3.2, .54], [5.75, 5.35, -.1, 1.9, .38], [6.05, 4.85, .45, .6, .26]].map(q => [s * q[0], q[1], q[2], q[3], q[4]]);
    P('wing_' + n, 'body', C.wing, root).add(fin(W, 8, true));
    P('wing_trim_' + n, 'wing_' + n, C.brass, root).add(tube(W.map(q => [q[0], q[1] + q[3] * .4, q[2] + q[3] * .3]), .22, 4))
      .add(washer(.45, .86, .6, 7), [s * 3.5, 7.8, -2.45]).add(cylAB([s * 3.3, 7.85, -1.9], [s * 3.5, 7.8, -2.4], .5, .5, 8));
    P('wing_joint_' + n, 'wing_' + n, G_.core, [s * 3.5, 7.8, -2.5], true).add(cyl(.48, .34, .5, 10), [s * 3.5, 7.8, -2.58], front);
    const wr = P('wing_rivets_' + n, 'wing_' + n, C.brassDark, [W[2][0], W[2][1], W[2][2]]);
    for (const q of [1, 2, 3]) wr.add(rivet([W[q][0], W[q][1], W[q][2] - W[q][4] / 2], [0, 0, -1], .15));
    const pc = [s * 4.85, 6.3, -2.45];
    P('wing_engine_' + n, 'wing_' + n, C.copper, [s * 4.8, 6.4, -1.2]).add(cylAB([s * 4.8, 6.4, -1.1], [s * 4.85, 6.3, -2.3], .36, .28, 8));
    const pr = P('wing_prop_' + n, 'wing_engine_' + n, C.brass, pc); propeller(pr, pc, 1.15, 4);
    pr.add(cyl(.3, .14, .42, 8), [pc[0], pc[1], pc[2] - .12], front);
  }

  /* ---- tail with flukes and the rear propeller from the back view ---- */
  P('tail', 'body', C.skin, [0, 9.15, 4.6]).add(cylAB([0, 9.1, 4.55], [0, 9.9, 5.55], 1.0, .5, 10)).add(ball0(0, 9.95, 5.55, .55));
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('fluke_' + n, 'tail', C.wing, [s * .2, 10, 5.5]).add(fin([[0, 9.95, 5.4, 1.2, .7], [1.1, 10.7, 5.6, 2.1, .55], [2.3, 11.45, 5.85, 1.5, .36], [3.2, 12.2, 6.1, .45, .24]].map(q => [s * q[0] + (q[0] ? 0 : s * .05), q[1], q[2], q[3], q[4]]), 8));
    P('fluke_trim_' + n, 'fluke_' + n, C.brass, [s * .2, 10, 5.5]).add(tube([[s * .3, 10.15, 4.8], [s * 1.1, 10.75, 4.55], [s * 2.3, 11.5, 5.1], [s * 3.2, 12.2, 5.88]], .15, 4));
  }
  const tc = [0, 8.55, 5.75];
  P('tail_mount', 'tail', C.copper, [0, 8.9, 5.0]).add(cylAB([0, 9.1, 4.8], [0, 8.55, 5.55], .34, .3, 8)).add(washer(.55, .82, .34, 8), [0, 8.55, 5.45]);
  const tp = P('tail_prop', 'tail_mount', C.brass, tc); propeller(tp, tc, 2.15, 4); tp.add(cyl(.42, .18, .55, 7), [0, 8.55, 5.95], [X, 0, 0]);

  /* ---- ropes and the wooden basket ---- */
  const ST = [[-4.35, .9, 4.45, 1.75], [-3.4, 2.45, 4.6, .5], [-1.4, 3.15, 4.3, .06], [1.2, 3.15, 4.3, .06], [3.0, 2.45, 4.65, .6], [3.9, 1.2, 5.0, 2.0]];
  const rp = P('ropes', 'body', C.rope, [0, 5.2, 0]);
  for (const s of [-1, 1]) for (const [z0, z1, x1] of [[-3.4, -3.0, 2.3], [-1.6, -1.2, 2.7], [1.0, .6, 2.6], [2.9, 2.4, 2.0]]) { const w = station(z1); rp.add(tube([[s * (z0 < -2 || z0 > 2 ? 2.3 : 2.85), 4.45, z0], [s * x1, w[4] - w[3] * .78, z1]], .17, 3)); }
  P('gondola', 'body', C.wood, [0, 4.0, 0]).add(hull(ST, k => k >= 0, true));
  const pl = P('gondola_planks', 'gondola', C.woodDark, [0, 2, 0]);
  const hullPt = (st_, k, s) => { const [z, w, t, b] = st_, h = t - b; return [s * w * [1, .97, .62][k], [t, t - h * .42, b + h * .12][k], z]; };
  for (const s of [-1, 1]) { pl.add(tube(ST.map(q => { const p = hullPt(q, 1, s); return [p[0] * 1.02, p[1], p[2]]; }), .11, 3));
    pl.add(tube(ST.map(q => { const h = q[2] - q[3]; return [s * q[1] * .83, q[3] + h * .32, q[0]]; }), .11, 3));
    for (const z of [-1.6, 1.4]) for (const d of [0]) { const w = 2.95 - Math.max(0, Math.abs(z) - 1.4) * .32; pl.add(box(.14, .9, .14), [s * (w + d + .18), 1.7 + (z < 0 ? .1 : 0), z]); } }
  const gt = P('gondola_trim', 'gondola', C.brass, [0, 3.7, 0]);
  for (const s of [-1, 1]) gt.add(tube(ST.map(([z, w, t]) => [s * w, t, z]), .27, 4));
  gt.add(tube([[-.9, 4.45, -4.35], [0, 4.5, -4.45], [.9, 4.45, -4.35]], .24, 3)).add(tube([[-1.2, 5.0, 3.9], [0, 5.05, 4.0], [1.2, 5.0, 3.9]], .24, 3));
  
  for (const s of [-1, 1]) for (const z of [-3.3, 3.0]) { const w = z < 0 ? 2.45 : 2.35, b = z < 0 ? .5 : .55; gt.add(tube([[s * (w + .08), 4.55, z], [s * w * .9, 2.1, z], [0, b - .02, z]], .17, 3)); }
  const po = {}; for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R'; po[n] = P('porthole_rings_' + n, 'gondola', C.brassDark, [s * 3.0, 2.75, 0]); }
  const pg = P('porthole_glass', 'gondola', G_.lamp, [0, 2.3, 0], true);
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    for (const [z, x] of [[-2.2, 2.82], [0, 3.14], [2.2, 2.86]]) { const c = [s * x, 2.75, z], yaw = [0, X - (z ? Math.sign(z) * s * .12 : 0), 0];
      po[n].add(washer(.46, .7, .32, 6), c, yaw); pg.add(place(cyl(.5, .42, .3, 6), [0, 0, 0], [0, 0, -s * X]), [c[0] + s * .02, c[1], c[2]]); }
    po[n].add(washer(.34, .55, .3, 4), [s, 3.2, 3.85]); pg.add(cyl(.38, .32, .28, 6), [s, 3.2, 3.86], [X, 0, 0]); }
  P('stern_prop', 'gondola', C.brass, [0, 1.6, 4.3]).add(cylAB([0, 1.7, 3.5], [0, 1.6, 4.35], .2, .2, 6));
  propeller(map.stern_prop, [0, 1.6, 4.4], .85, 3);

  /* ---- weak point 1: the big gear on the bow ---- */
  const gc = [0, 2.85, -4.6];
  P('chest_gear', 'gondola', C.brass, gc).add(gear(1.55, 1.27, .5, 8), gc);
  P('core_ring', 'chest_gear', C.brassDark, gc).add(washer(.82, 1.07, .34, 10), [0, 2.85, -4.91]);
  P('weak_core_1', 'chest_gear', G_.core, gc, true).add(cyl(.85, .6, .48, 11), [0, 2.85, -5.0], front);
  const cg = P('chest_rivets', 'chest_gear', C.white, gc);
  for (let i = 0; i < 6; i++) { const a = i / 6 * Math.PI * 2; cg.add(rivet([Math.cos(a) * 1.16, 2.85 + Math.sin(a) * 1.16, -4.85], [0, 0, -1], .12)); }

  // parents before children, because the exporter links each node to one that already exists
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));

  /* fit: the reference is about 15 deep; a small per-axis fit brings the box to the briefed 12 x 14 x 12 */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = [0, 1, 2].map(i => spec.size[i] / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k, offset: off };
}
function ball0(x, y, z, r) { return shell(ballRings(y, r, r, r, [-62, 0, 62]), 8, 2, () => true, true).map(t => t.map(v => [v[0] + x, v[1], v[2] + z])); }
