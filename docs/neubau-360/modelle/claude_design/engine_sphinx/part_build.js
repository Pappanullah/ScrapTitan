/* ---------- extra geometry for the ClockworkSphinx ---------- */
// loft along Z (a lion torso lies flat): rings = [z, half width, half height, centre y]
function shellZ(rings, n, e, pick, caps) {
  const k = 2 / (e || 3), T = [];
  const R = rings.map(([z, w, h, yc]) => Array.from({ length: n }, (_, i) => { const a = (i + .5) / n * Math.PI * 2, c = Math.cos(a), s = Math.sin(a);
    return [Math.sign(c) * Math.pow(Math.abs(c), k) * w, yc + Math.sign(s) * Math.pow(Math.abs(s), k) * h, z]; }));
  for (let r = 0; r < R.length - 1; r++) { const mid = [0, (rings[r][3] + rings[r + 1][3]) / 2, (rings[r][0] + rings[r + 1][0]) / 2];
    for (let i = 0; i < n; i++) { const j = (i + 1) % n; if (pick(r, i)) T.push(...orient(quad(R[r][i], R[r][j], R[r + 1][j], R[r + 1][i]), mid)); } }
  if (caps) for (const [e_, q] of [[0, 1], [R.length - 1, R.length - 2]]) for (let i = 1; i < n - 1; i++) T.push(...orient([[R[e_][0], R[e_][i], R[e_][i + 1]]], [0, rings[q][3], rings[q][0]]));
  return T;
}
// straight stroke in the XY plane, used for clock digits and tick marks
const stroke = (x0, y0, x1, y1, w, d, z) => { const dx = x1 - x0, dy = y1 - y0, L = Math.hypot(dx, dy);
  return box(w, L + w * .6, d).map(t => t.map(v => { const c = dy / L, s = -dx / L; return [v[0] * c - v[1] * s + (x0 + x1) / 2, v[0] * s + v[1] * c + (y0 + y1) / 2, v[2] + z]; })); };

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, G_ = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { for (const x of (at || r ? place(t, at || [0, 0, 0], r) : t)) p.tris.push(x); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2, front = [-X, 0, 0], side = [0, 0, X], faceX = [0, X, 0];
  const jit = () => (rand() - .5) * .05;

  /* ---- lion torso: gold plates with two copper bands ---- */
  const BR = [[-4.1, 1.35, 1.3, 5.45], [-3.55, 2.25, 1.95, 5.3], [-2.4, 2.4, 1.95, 5.05], [-.9, 2.05, 1.65, 4.75], [.6, 2.15, 1.7, 4.7], [2.0, 2.3, 1.85, 4.8], [2.9, 1.45, 1.25, 4.8]];
  P('body', null, C.gold, [0, 4.7, 1.4]).add(shellZ(BR, 12, 2.6, r => r !== 2 && r !== 4, true));
  P('body_bands', 'body', C.copper, [0, 4.8, -.4]).add(shellZ(BR, 12, 2.6, r => r === 2 || r === 4, false));
  const rv = P('body_rivets', 'body', C.cream, [0, 5, -1]);
  for (const s of [-1, 1]) for (const [z, x, y] of [[-3.0, 1.98, 5.9], [-1.6, 1.82, 5.6], [-.1, 1.72, 5.35], [1.4, 1.82, 5.45]]) rv.add(rivet([s * x, y + jit(), z], [s * .95, .3, 0], .17));
  P('neck', 'body', C.copper, [0, 6.3, -3.0]).add(cylAB([0, 5.9, -2.8], [0, 8.9, -3.7], 1.8, 1.45, 10));

  /* weak point 1: the chest core in its gear */
  P('chest_gear', 'body', C.copper, [0, 5.4, -4.15]).add(gear(1.3, 1.08, .45, 7), [0, 5.4, -4.28]).add(washer(.66, .9, .3, 8), [0, 5.4, -4.55]);
  P('weak_core_1', 'chest_gear', G_.core, [0, 5.4, -4.4], true).add(cyl(.7, .5, .45, 10), [0, 5.4, -4.66], front);

  /* weak point 2: the back core, tilted up so players behind and above see it */
  P('back_ring', 'body', C.copper, [0, 6.0, 2.3]).add(washer(.62, .98, .5, 10), [0, 6.0, 2.45], [-.6, 0, 0]);
  P('weak_core_2', 'back_ring', G_.core, [0, 6.0, 2.45], true).add(cyl(.66, .46, .5, 10), [0, 6.1, 2.6], [X - .6, 0, 0]);

  /* ---- head: clock case, face, numbers, hands ---- */
  const cy = 10.25, H = [0, 8.7, -4.0];
  P('head_or_core', 'neck', C.gold, H).add(cyl(2.2, 2.2, 1.2, 14), [0, cy, -4.95], front);
  P('clock_bezel', 'head_or_core', C.gold, [0, cy, -5.6]).add(washer(1.97, 2.28, .5, 14), [0, cy, -5.62]);
  P('clock_face', 'head_or_core', C.cream, [0, cy, -5.6]).add(cyl(1.94, 1.94, .25, 14), [0, cy, -5.65], front);
  // hidden inside the case; phase 3 slides it forward over the face
  P('clock_face_rage', 'head_or_core', G_.core, [0, cy, -5.55], true).add(cyl(1.86, 1.86, .16, 14), [0, cy, -5.55], front);
  // screen coordinates (sx to the viewer's right); the world x axis runs the other way for the front camera
  const nm = P('clock_numbers', 'head_or_core', C.brown, [0, cy, -5.8]);
  const L = (sx0, sy0, sx1, sy1) => nm.add(stroke(-sx0 * .94, cy + sy0 * .94, -sx1 * .94, cy + sy1 * .94, .15, .2, -5.86));
  L(-.19, 1.72, -.19, 1.27);                                                                       // 1
  L(.02, 1.72, .28, 1.72); L(.28, 1.72, .28, 1.52); L(.28, 1.52, .02, 1.3); L(.02, 1.3, .3, 1.3);  // 2
  L(1.55, -.45, 1.3, -.78); L(1.3, -.78, 1.72, -.78); L(1.55, -.5, 1.55, -.98);                    // 4
  for (const y of [-.45, -.72, -.99]) L(-1.64, y, -1.38, y); L(-1.64, -.45, -1.64, -.99); L(-1.38, -.45, -1.38, -.99); // 8
  for (const h of [6]) { const a = h / 12 * Math.PI * 2; L(Math.sin(a) * 1.6, Math.cos(a) * 1.6, Math.sin(a) * 1.76, Math.cos(a) * 1.76); }
  const hub = [0, cy + .66, -6.05];
  P('hand_minute', 'clock_face', C.brown, hub).add(prism([[-.1, hub[1] - .15], [.1, hub[1] - .15], [.08, hub[1] + .58], [0, hub[1] + .76], [-.08, hub[1] + .58]], .16, -6.02));
  P('hand_hour', 'clock_face', C.copper, hub).add(prism([[-.13, hub[1] - .1], [.13, hub[1] - .1], [.11, hub[1] + .34], [0, hub[1] + .52], [-.11, hub[1] + .34]], .16, -6.11), [0, 0, 0]);
  map.hand_hour.tris = place(map.hand_hour.tris.map(t => t.map(v => sub(v, hub))), hub, [0, 0, 1.05]); // resting at two o'clock
  P('clock_hub', 'clock_face', C.gold, hub).add(cyl(.2, .14, .28, 8), [hub[0], hub[1], -6.16], front);

  /* ---- friendly face on the clock ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', ex = s * .8, ey = cy - .04;
    P('eye_ring_' + n, 'head_or_core', C.copper, [ex, ey, -5.8]).add(washer(.51, .61, .22, 10), [ex, ey, -5.84]);
    P('eye_' + n, 'head_or_core', G_.eye, [ex, ey, -5.85], true).add(cyl(.54, .48, .3, 12), [ex, ey, -5.87], front);
    P('eye_pupil_' + n, 'eye_' + n, C.pupil, [ex, ey, -6.02]).add(cyl(.37, .31, .18, 10), [ex - s * .03, ey - .02, -6.05], front).add(box(.17, .17, .15), [ex + .13, ey + .13, -6.13]);
    P('eye_lid_' + n, 'head_or_core', C.cream, [ex, ey + .6, -6.15]).add(box(1.16, .16, .2), [ex, ey + .66, -6.14]);
    P('brow_' + n, 'head_or_core', C.brown, [ex, ey + .7, -5.9]).add(stroke(ex - .36, ey + .8 - s * .04, ex + .02, ey + .92, .17, .24, -5.92)).add(stroke(ex - .02, ey + .92, ex + .36, ey + .8 + s * .04, .17, .24, -5.92));
  }
  const my = cy - .72;
  P('mouth', 'head_or_core', C.pupil, [0, my, -5.85]).add(prism([[-.86, my + .12], [-.4, my + .02], [0, my], [.4, my + .02], [.86, my + .12], [.66, my - .38], [.34, my - .64], [0, my - .72], [-.34, my - .64], [-.66, my - .38]], .2, -5.83));
  P('mouth_inner', 'mouth', C.tongue, [0, my - .4, -5.95]).add(prism([[-.46, my - .34], [-.2, my - .26], [0, my - .3], [.2, my - .26], [.46, my - .34], [.24, my - .56], [0, my - .62], [-.24, my - .56]], .18, -5.9));
  P('teeth', 'mouth', C.white, [0, my, -5.95]).add(prism([[-.66, my + .02], [0, my - .08], [.66, my + .02], [.58, my - .16], [0, my - .22], [-.58, my - .16]], .18, -5.91));

  /* ---- striped pharaoh headdress around the case ---- */
  const HR = [[7.35, 3.05, .6, -4.15], [8.15, 3.12, .9, -4.05], [8.95, 3.1, 1.2, -3.95], [9.75, 3.0, 1.35, -3.95], [10.55, 2.84, 1.35, -3.95], [11.3, 2.6, 1.33, -4.0], [11.95, 2.2, 1.2, -4.05], [12.5, 1.6, .9, -4.1], [12.85, .6, .4, -4.15]];
  const back = (r, i, c, s) => s > .55;
  P('headdress', 'head_or_core', C.gold, [0, 9, -3.8]).add(shell(HR, 14, 2.5, (r, i, c, s) => back(r, i, c, s) ? i % 2 === 0 : r % 2 === 0, true));
  P('headdress_stripes', 'head_or_core', C.copper, [0, 9, -3.8]).add(shell(HR, 14, 2.5, (r, i, c, s) => back(r, i, c, s) ? i % 2 === 1 : r % 2 === 1, false));
  for (const s of [-1, 1]) for (let k = 0; k < 4; k++) { const y = 7.95 - k * .5, x = s * (2.3 - k * .08), w = 1.3 - k * .1;
    map[k % 2 ? 'headdress_stripes' : 'headdress'].add(box(w, .55, .55), [x, y, -4.75 - k * .05]); }
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R';
    P('head_knob_' + n, 'head_or_core', C.gold, [s * 2.62, cy, -5.0]).add(cyl(.56, .56, .6, 10), [s * 2.62, cy, -5.1], front).add(gear(.44, .3, .24, 5), [s * 2.62, cy, -5.46]);
    /* steam pipes */
    P('pipe_' + n, 'head_or_core', C.copper, [s * 1.1, 12.4, -4.1]).add(tube([[s * 1.05, 12.2, -4.1], [s * 1.16, 13.0, -4.1], [s * 1.34, 13.5, -4.1], [s * 1.66, 13.74, -4.1]], .24, 6)).add(cylAB([s * 1.58, 13.7, -4.1], [s * 2.0, 13.92, -4.1], .34, .36, 8));
  }

  /* weak point 3: the crown lamp */
  P('crown_ring', 'head_or_core', C.gold, [0, 12.4, -5.1]).add(washer(.4, .68, .5, 8), [0, 12.74, -5.3]).add(box(.5, .5, .7), [0, 12.2, -5.0]);
  P('weak_core_3', 'crown_ring', G_.core, [0, 12.74, -5.3], true).add(cyl(.45, .3, .45, 10), [0, 12.74, -5.5], front);

  /* ---- clockwork wings: feathers fan out along the whole arm and sweep back ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', root = [s * 2.1, 6.9, -2.3], el = [s * 3.55, 10.2, -2.3];
    P('wing_arm_' + n, 'body', C.copper, root).add(cylAB(root, [el[0], el[1] - .1, -2.45], .34, .28, 6)).add(cylAB([root[0] + s * .6, root[1] - .4, -2.3], [el[0] + s * .3, el[1] - .6, -2.3], .2, .18, 6)).add(gear(.8, .6, .4, 7), [root[0] + s * .25, root[1] + .25, -2.55]);
    P('wing_gear_' + n, 'wing_arm_' + n, C.gold, el).add(gear(.72, .52, .34, 6), [el[0], el[1], -2.72]).add(cyl(.24, .17, .2, 6), [el[0], el[1], -2.96], front);
    const gold = P('wing_feathers_' + n, 'wing_arm_' + n, C.gold, el), dark = P('wing_tips_' + n, 'wing_feathers_' + n, C.copper, el);
    [[1.0, 50, 2.4], [.9, 33, 3.0], [.76, 17, 3.15], [.62, 2, 3.0], [.48, -13, 2.7], [.34, -28, 2.3], [.2, -44, 1.9]].forEach(([at, deg, len_], i) => {
      const a = deg * Math.PI / 180, u = [s * Math.cos(a), Math.sin(a)], v = [-Math.sin(a) * s, Math.cos(a)], L_ = len_ + jit(), o = [root[0] + (el[0] - root[0]) * at, root[1] + (el[1] - root[1]) * at];
      const pt = (d, w) => [o[0] + u[0] * d + v[0] * w, o[1] + u[1] * d + v[1] * w];
      (i % 2 ? dark : gold).add(prism([pt(0, -.24), pt(L_ * .7, -.45), pt(L_ * .93, -.32), pt(L_, 0), pt(L_ * .93, .32), pt(L_ * .7, .45), pt(0, .24)], .22, -2.2 + i * .07));
    });
    for (const q of [map['wing_arm_' + n], map['wing_gear_' + n], gold, dark]) { const sweep = v => [v[0], v[1], v[2] + .55 * Math.max(0, Math.abs(v[0]) - 2.5)]; q.tris = q.tris.map(t => t.map(sweep)); q.pivot = sweep(q.pivot); }
  }

  /* ---- front legs: shoulder gear, piston, chunky paw ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', sh = [s * 1.85, 4.8, -3.0];
    P('front_leg_' + n, 'body', C.gold, sh).add(cyl(.95, .95, .8, 10), [s * 2.08, 4.8, -3.0], side)
      .add(cylAB([s * 2.15, 4.6, -3.05], [s * 2.2, 3.0, -3.45], .55, .5, 8)).add(loft([[1.05, .68, .66, -3.55], [2.2, .76, .76, -3.55], [2.85, .66, .66, -3.5]], 10, 2.6), [s * 2.2, 0, 0]);
    P('front_gear_' + n, 'front_leg_' + n, C.copper, [s * 2.55, 4.8, -3.0]).add(gear(.68, .5, .3, 6), [s * 2.6, 4.8, -3.0], faceX).add(cyl(.6, .6, .8, 8), [s * 2.2, 2.95, -3.5], side);
    const paw = P('front_paw_' + n, 'front_leg_' + n, C.gold, [s * 2.2, 1.15, -3.7]);
    paw.add(loft([[0, 1.0, 1.15, -3.95], [.55, 1.05, 1.2, -3.95], [1.05, .85, .9, -3.8], [1.3, .55, .6, -3.65]], 10, 2.8), [s * 2.2, 0, 0]);
    for (const k of [-1, 0, 1]) paw.add(box(.55, .55, .5), [s * 2.2 + k * .62, .3, -5.05]);
  }

  /* ---- hind legs: big haunch, bent shin, paw ---- */
  for (const s of [-1, 1]) { const n = s < 0 ? 'L' : 'R', hip = [s * 2.0, 4.5, 1.5];
    P('hind_leg_' + n, 'body', C.gold, hip).add(cyl(1.4, 1.4, .9, 12), [s * 2.2, 4.3, 1.5], side)
      .add(cylAB([s * 2.3, 3.7, 1.6], [s * 2.35, 2.25, 2.65], .66, .55, 8)).add(cylAB([s * 2.35, 2.3, 2.62], [s * 2.35, .9, 1.55], .52, .6, 8));
    P('hind_gear_' + n, 'hind_leg_' + n, C.copper, [s * 2.75, 4.3, 1.5]).add(gear(1.0, .76, .32, 6), [s * 2.74, 4.3, 1.5], faceX).add(cyl(.62, .62, .9, 6), [s * 2.35, 2.25, 2.66], side);
    const paw = P('hind_paw_' + n, 'hind_leg_' + n, C.gold, [s * 2.35, 1.05, 1.55]);
    paw.add(loft([[0, .9, 1.1, 1.25], [.55, .95, 1.15, 1.25], [1.1, .7, .8, 1.4]], 10, 2.8), [s * 2.35, 0, 0]);
    for (const k of [-1, 0, 1]) paw.add(box(.5, .5, .45), [s * 2.35 + k * .56, .28, .2]);
  }

  /* ---- tail with bell ---- */
  P('tail_1', 'body', C.copper, [0, 4.9, 2.8]).add(cylAB([0, 4.9, 2.8], [0, 4.35, 4.2], .38, .3, 8)).add(cyl(.5, .5, .6, 8), [0, 4.35, 4.2], side);
  P('tail_2', 'tail_1', C.gold, [0, 4.35, 4.2]).add(cylAB([0, 4.35, 4.2], [0, 2.95, 5.05], .3, .26, 8)).add(cyl(.42, .42, .56, 8), [0, 2.95, 5.05], side);
  P('tail_bell', 'tail_2', C.gold, [0, 2.95, 5.05]).add(cylAB([0, 2.95, 5.05], [0, 2.4, 5.15], .2, .2, 6))
    .add(loft([[1.05, .92, .92, 5.15], [1.3, .86, .86, 5.15], [1.55, .62, .62, 5.15], [2.25, .54, .54, 5.15], [2.55, .28, .28, 5.15]], 10, 2));
  P('bell_clapper', 'tail_bell', C.brown, [0, 1.3, 5.15]).add(shell(ballRings(.9, .3, .3, .3, [-55, 0, 55]), 8, 2, () => true, true).map(t => t.map(v => [v[0], v[1], v[2] + 5.15]))).add(box(.18, .4, .18), [0, 1.15, 5.15]);

  // parents before children, because the exporter links each node to one that already exists
  const depth = p => p.parent ? 1 + depth(map[p.parent]) : 0;
  parts.sort((a, b) => depth(a) - depth(b));

  /* fit: the box of the brief exactly; the small per axis stretch is reported in the manifest */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = [0, 1, 2].map(i => spec.size[i] / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k, offset: off };
}
