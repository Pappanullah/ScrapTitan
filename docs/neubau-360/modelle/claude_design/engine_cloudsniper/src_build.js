
/* ---------- extra primitives ---------- */
function ball(rx, ry, rz, nu, nv) { // ellipsoid, poles on Y
  const T = [], at = (i, j) => { const a = i / nu * Math.PI * 2, b = j / nv * Math.PI - Math.PI / 2; return [Math.cos(a) * Math.cos(b) * rx, Math.sin(b) * ry, Math.sin(a) * Math.cos(b) * rz]; };
  for (let i = 0; i < nu; i++) for (let j = 0; j < nv; j++) {
    const a = at(i, j), b = at(i + 1, j), c = at(i + 1, j + 1), d = at(i, j + 1);
    if (j === 0) T.push([a, c, d]); else if (j === nv - 1) T.push([a, b, d]); else T.push(...quad(a, b, c, d));
  }
  return orient(T, [0, 0, 0]);
}
/* local +Z becomes dir, local +Y stays as upright as possible: used for everything on the cannon axis */
function aim(tris, origin, dir) {
  const z = norm(dir), x = norm(cross([0, 1, 0], z)), y = cross(z, x);
  return tris.map(t => t.map(p => add(origin, add(add(mul(x, p[0]), mul(y, p[1])), mul(z, p[2])))));
}
const rodZ = (r0, r1, z0, z1, n) => cyl(r0, r1, z1 - z0, n).map(t => { const m = t.map(p => [p[0], -p[2], p[1] + (z0 + z1) / 2]); return m; });
/* puffy cloud: overlapping low poly balls (crisp creases between them), triangles buried in a neighbour are removed */
function cloudPuffs(puffs) {
  const T = [], inside = (v, i) => puffs.some(([c, r], j) => j !== i && len(sub(sub(v, c), [0, .13, 0])) < r * .95);
  puffs.forEach(([c, r], i) => {
    for (const t of ball(r, r * 1.1, r, i ? 7 : 9, 5).map(t => t.map(v => { const p = add(add(v, c), [0, .13, 0]); p[1] = Math.max(0, p[1]); return p; }))) {
      const mid = mul(add(add(t[0], t[1]), t[2]), 1 / 3);
      if (len(cross(sub(t[1], t[0]), sub(t[2], t[0]))) > 1e-3 && !(t.every(v => inside(v, i)) && inside(mid, i))) T.push(t);
    }
  });
  return T;
}

/* ---------- builder ---------- */
function build(spec) {
  const C = spec.palette, D = spec.dims, GL = spec.glow, rand = rng(spec.seed), parts = [], map = {};
  const jit = a => (rand() - .5) * a; // seeded hand made irregularity
  const P = (name, parent, hex, pivot, glow) => { const p = { name, parent, hex: hex.toUpperCase(), pivot: pivot.slice(), glow: !!glow, tris: [] };
    p.add = (t, at, r) => { p.tris.push(...(at || r ? place(t, at || [0, 0, 0], r) : t)); return p; }; parts.push(p); map[name] = p; return p; };
  const X = Math.PI / 2;
  const sides = f => { f('L', -1); f('R', 1); };

  /* cloud: the hover base, root of the whole body */
  const puffs = [[[0, 1.05, .3], 1.35], [[-1.62, .95, -.05], .92], [[1.62, .95, -.05], .92], [[-1.02, .8, -1.22], .84], [[1.02, .8, -1.22], .84], [[0, .72, -1.4], .8],
    [[-1.15, 1.05, 1.3], 1.02], [[1.15, 1.05, 1.3], 1.02], [[0, 1.0, 1.78], .94]].map(([c, r], i) => [[c[0] + jit(.1), c[1], c[2] + jit(.1)], r + (i ? jit(.07) : 0)]);
  P('cloud', null, C.cloud, [0, 1.1, .3]).add(cloudPuffs(puffs)).crease = .3; // soft puffs, crisp only where two balls meet
  const nzA = [1.3, .78, -1.35], nzD = norm([.42, -.22, -.88]);
  P('cloud_nozzle', 'cloud', C.brass, nzA).add(aim(rodZ(.3, .38, 0, .95, 8), nzA, nzD)).add(aim(washer(.24, .47, .24, 8), add(nzA, mul(nzD, 1.02)), nzD));
  P('cloud_vent', 'cloud_nozzle', GL.energy, add(nzA, mul(nzD, 1.0)), true).add(aim(rodZ(.27, .2, -.08, .14, 8), add(nzA, mul(nzD, 1.0)), nzD));

  /* torso */
  P('body', 'cloud', C.blue, [0, 2.55, .35]).add(ball(.92, 1.02, .76, 9, 5), [0, 3.5, .35]);
  P('body_trim', 'body', C.brass, [0, 3.0, .35]).add(cyl(.9, .93, .3, 8), [0, 2.95, .35]).add(box(.72, .55, .22), [0, 3.55, -.4]);

  /* back pack with its panel, lamp and hose */
  P('tank_back', 'body', C.tan, [0, 3.5, .95]).add(bev(1.55, 1.7, .9, .22), [0, 3.65, 1.42]);
  P('tank_panel', 'tank_back', C.dark, [0, 3.6, 1.85]).add(box(.34, .72, .18), [.36, 3.75, 1.9]).add(box(.5, .28, .18), [-.3, 3.35, 1.9]);
  P('tank_stripe', 'tank_back', C.mint, [-.3, 4.05, 1.85]).add(box(.55, .2, .18), [-.3, 4.05, 1.9]);
  P('tank_lamp', 'tank_back', GL.energy, [-.3, 3.72, 1.85], true).add(rodZ(.19, .13, -.06, .14, 8), [-.3, 3.72, 1.9]);
  P('tank_pipe', 'tank_back', C.brass, [.55, 4.4, 1.35]).add(tube([[.55, 4.35, 1.35], [.95, 4.85, 1.3], [.85, 5.2, 1.05], [.5, 5.15, .85]], .15, 5));

  /* head */
  const hy = 5.2, hz = .1, hr = D.headR;
  P('head', 'body', C.blue, [0, 4.35, .2]).add(ball(hr, hr * .93, hr * .93, 12, 8), [0, hy, hz]);
  P('head_trim', 'head', C.brass, [0, 5.4, 1.0]).add(box(.8, .95, .2), [0, 5.45, hz + hr * .9], [.22, 0, 0]);
  P('ear_caps', 'head', C.brass, [0, 5.1, hz]).add(cyl(.4, .4, .3, 8), [-hr - .03, 5.1, hz], [0, 0, X]).add(cyl(.4, .4, .3, 8), [hr + .03, 5.1, hz], [0, 0, X]);
  P('face_plate', 'head', C.brass, [0, 4.65, -.8]).add(bev(1.3, .62, .46, .18), [0, 4.62, hz - .78]).add(box(.24, .42, .3), [0, 5.0, hz - .9]);
  P('mouth_slot', 'face_plate', C.dark, [0, 4.56, -1.05]).add(box(.5, .16, .16), [0, 4.55, hz - 1.0]);
  const ex = D.eyeX, ez = hz - hr * .84;
  sides((n, s) => {
    P('eye_ring_' + n, 'head', C.brass, [s * ex, 5.2, ez]).add(washer(.3, .47, .3, 8), [s * ex, 5.2, ez - .08]);
    P('eye_' + n, 'head', GL.eye, [s * ex, 5.2, ez - .05], true).add(rodZ(.25, .33, -.3, -.02, 10), [s * ex, 5.2, ez]);
    P('eye_pupil_' + n, 'eye_' + n, C.dark, [s * ex, 5.2, ez - .32]).add(rodZ(.11, .15, -.42, -.26, 8), [s * ex, 5.2, ez]);
  });
  const gd = [0, .52, -.855];
  const gog = P('goggles', 'head', C.tan, [0, 5.85, -.35]), glass = P('goggle_glass', 'goggles', C.glass, [0, 6.02, -.7]);
  for (const s of [-1, 1]) { const c = [s * .48, 6.0, hz - .72];
    gog.add(aim(washer(.25, .42, .28, 8), c, gd)); glass.add(aim(rodZ(.27, .2, -.04, .14, 7), c, gd)); }
  gog.add(box(.3, .16, .16), [0, 6.02, hz - .74]);
  P('antenna', 'head', C.tan, [hr, 5.45, hz]).add(tube([[hr + .02, 5.35, hz], [hr + .2, 5.8, hz + .02], [hr + .24, 6.55, hz + .02]], .09, 5));
  P('antenna_tip', 'antenna', C.brass, [hr + .24, 6.55, hz]).add(ball(.19, .19, .19, 6, 4), [hr + .24, 6.66, hz + .02]);

  /* cannon: one axis from the rear grip to the muzzle */
  const A = [.95, 3.72, .05], M = [-2.0, 3.35, -4.5], L = len(sub(M, A)), d = norm(sub(M, A));
  const at = (t, up) => add(add(A, mul(d, t)), [0, up || 0, 0]);
  P('cannon_base', 'body', C.tan, at(1.0)).add(aim(bev(.66, .74, 2.1, .2), at(1.15), d)).add(aim(box(.46, .62, .9), at(-.05, -.14), d))
    .add(aim(box(.24, .7, .32), at(.95, -.55), d));
  P('cannon_barrel', 'cannon_base', C.steel, at(2.15)).add(aim(rodZ(D.barrelR * 1.05, D.barrelR, 2.1, L - .35, 10), A, d));
  P('cannon_rings', 'cannon_barrel', C.brass, at(L - .2)).add(aim(washer(.31, D.muzzleR, .62, 8), at(L), d)).add(aim(washer(.34, .53, .36, 8), at(2.45), d));
  P('cannon_core', 'cannon_barrel', GL.energy, at(L), true).add(aim(rodZ(.3, .36, -.1, .22, 8), at(L), d));
  P('cannon_sight', 'cannon_base', C.brass, at(1.55, .4)).add(aim(rodZ(.2, .24, .75, 2.4, 8), add(A, [0, .66, 0]), d)).add(aim(bev(.2, .34, .5, .06), at(1.45, .42), d));
  P('sight_lens', 'cannon_sight', GL.energy, at(2.4, .66), true).add(aim(rodZ(.2, .15, -.04, .14, 8), at(2.42, .66), d));

  /* arms: the upper arms mirror exactly, forearms and hands follow the cannon grips */
  const grip = { R: at(.95, -.55), L: at(2.35, -.42) };
  sides((n, s) => {
    const sh = [s * 1.0, 3.95, .3], el = [s * 1.42, 3.12, -.15], wr = grip[n];
    P('arm_' + n, 'body', C.blue, sh).add(ball(.42, .4, .42, 6, 4), sh).add(tube([sh, el], .27, 6));
    P('arm_joint_' + n, 'arm_' + n, C.brass, el).add(ball(.3, .3, .3, 5, 4), el);
    P('forearm_' + n, 'arm_' + n, C.deepblue, el).add(tube([el, add(el, mul(sub(wr, el), .92))], .23, 6));
    P('hand_' + n, 'cannon_base', C.dark, wr).add(aim(box(.48, .4, .48), wr, d)).add(aim(box(.18, .5, .34), add(wr, [-s * .2, .22, 0]), d));
  });

  /* seated legs */
  sides((n, s) => {
    const hip = [s * .55, 2.75, .05], knee = [s * .95 + jit(.04), 2.98, -1.05], ank = [s * 1.02, 2.2, -1.7];
    P('leg_' + n, 'body', C.blue, hip).add(tube([hip, knee], .3, 6));
    P('leg_joint_' + n, 'leg_' + n, C.brass, knee).add(ball(.42, .42, .42, 5, 4), knee);
    P('shin_' + n, 'leg_' + n, C.blue, knee).add(tube([knee, ank], .29, 6)).add(bev(.76, .48, 1.0, .18), [s * 1.02, 2.02, -1.92]);
  });

  /* fit to the target box: per axis factor stays near 1, footprint centred, lowest point on Y 0 */
  const bb = bounds(parts.flatMap(p => p.tris));
  const k = spec.size.map((t, i) => t / (bb.max[i] - bb.min[i]));
  const off = [(bb.min[0] + bb.max[0]) / 2, bb.min[1], (bb.min[2] + bb.max[2]) / 2];
  const fit = v => [(v[0] - off[0]) * k[0], (v[1] - off[1]) * k[1], (v[2] - off[2]) * k[2]];
  for (const p of parts) { p.pivot = fit(p.pivot); p.tris = p.tris.map(t => t.map(fit)); finish(p); }
  return { spec, parts, map, fitScale: k, muzzle: fit(at(L + .3)), nozzle: fit(add(nzA, mul(nzD, 1.25))) };
}
function bounds(tris) { const min = [1e9, 1e9, 1e9], max = [-1e9, -1e9, -1e9]; for (const t of tris) for (const v of t) for (let i = 0; i < 3; i++) { if (v[i] < min[i]) min[i] = v[i]; if (v[i] > max[i]) max[i] = v[i]; } return { min, max }; }
const hex2 = h => [0, 2, 4].map(i => parseInt(h.substr(i, 2), 16) / 255);
const lin = c => c <= .04045 ? c / 12.92 : Math.pow((c + .055) / 1.055, 2.4);
/* indexed buffers; normals are smoothed up to a 50 degree crease (soft toy shapes, crisp bevels);
   the painted gradient lives in the vertex colour so the game shows it too */
function finish(p) {
  const pos = [], nrm = [], col = [], idx = [], seen = new Map(), base = hex2(p.hex), at = new Map(), faces = [];
  const K = v => v.map(x => Math.round(x * 1e4)).join();
  let degenerate = 0;
  for (const t of p.tris) {
    const c = cross(sub(t[1], t[0]), sub(t[2], t[0]));
    if (len(c) < 1e-6) { degenerate++; continue; }
    const f = { t, n: norm(c) }; faces.push(f);
    for (const v of t) { const k = K(v); (at.get(k) || at.set(k, []).get(k)).push(f); }
  }
  const b = bounds(p.tris), hgt = Math.max(.001, b.max[1] - b.min[1]);
  for (const f of faces) for (const v of f.t) {
    let sum = [0, 0, 0]; for (const g of at.get(K(v))) if (dot(g.n, f.n) > (p.crease || .64)) sum = add(sum, g.n);
    const n = norm(sum), r = sub(v, p.pivot), key = K(r) + '|' + n.map(x => Math.round(x * 100)).join();
    let i = seen.get(key);
    if (i === undefined) {
      i = pos.length / 3; seen.set(key, i); pos.push(...r); nrm.push(...n);
      const h = (v[1] - b.min[1]) / hgt, shade = p.glow ? 1 : .84 + .16 * h + .1 * Math.max(0, n[1]) - .06 * Math.max(0, -n[1]);
      const tint = p.glow ? [1, 1, 1] : [1 - .05 * (1 - h), 1 - .02 * (1 - h), 1]; // cooler at the bottom
      col.push(...base.map((x, k) => Math.min(1, x * shade * tint[k])));
    }
    idx.push(i);
  }
  p.geo = { pos: new Float32Array(pos), nrm: new Float32Array(nrm), col: new Float32Array(col), idx: new Uint16Array(idx) };
  p.triCount = idx.length / 3; p.size = [0, 1, 2].map(i => b.max[i] - b.min[i]); p.bounds = b; p.degenerate = degenerate;
}

/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const STATES = {
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 1.6, loop: 1, w: 0, a: 1.6, r: 0 },
  alert: { d: 1.2, w: .2, a: .35, r: .65 }, attack: { d: 2.1, w: 1.0, a: .35, r: .75 }, attack2: { d: 2.0, w: .7, a: .45, r: .85 },
  hit: { d: .7, w: .08, a: .2, r: .42 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 },
  death: { d: 2.8, w: .7, a: 1.3, r: .8 }, respawn: { d: 1.4, w: .2, a: .7, r: .5 }, victory: { d: 2.6, w: .4, a: 1.7, r: .5 },
  taunt: { d: 2.4, w: .5, a: 1.3, r: .6 }
};
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);
const ROOT = 'CloudSniper';

function pose(state, t, per) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  const eyes = (sx, sy) => both(n => Sc('eye_' + n, sx, sy, 1));
  const pupils = (x, y) => both(n => M('eye_pupil_' + n, x, y, 0));
  const lift = a => { R('cannon_base', a); both(n => R('arm_' + n, a * .6)); }; // cannon and arms move as one
  const squash = v => Sc('cloud', 1 + v * .6, 1 - v, 1 + v * .6); // volume roughly kept
  const blink = () => bump(.31, .335, .36, u) + bump(.79, .815, .84, u);
  if (state === 'idle') {
    const b = Math.sin(u * W * 2);
    M('cloud', 0, (.09 + .09 * Math.sin(u * W * 2 - .6)) * bo, 0); squash(.02 * Math.sin(u * W * 2) * bo);
    Sc('body', 1 - .015 * b, 1 + .03 * b, 1 - .015 * b);
    R('head', .03 * Math.sin(u * W * 2 - .9), .2 * Math.sin(u * W), .04 * Math.sin(u * W - .5));
    R('antenna', .06 * Math.sin(u * W * 4 - 1), 0, .1 * Math.sin(u * W * 3));
    lift(.035 * Math.sin(u * W * 2 - 1.2));
    both((n, s) => { R('shin_' + n, .1 * Math.sin(u * W * 3 + (s > 0 ? 1.6 : 0))); });
    pupils(.07 * Math.sin(u * W), .05 * Math.sin(u * W * 2)); eyes(1, 1 - .9 * blink());
  } else if (state === 'walk') {
    const b = Math.sin(u * W * 2);
    M('cloud', .14 * Math.sin(u * W), (.2 + .16 * b) * bo, 0); R('cloud', -.09, 0, .07 * Math.sin(u * W - .4)); squash(.05 * Math.cos(u * W * 2) * bo);
    R('body', -.1 + .03 * Math.sin(u * W * 2 - .8), 0, .06 * Math.sin(u * W - 1.0)); R('head', .07, .06 * Math.sin(u * W - 1.4), -.05 * Math.sin(u * W - 1.6));
    R('antenna', .25 + .1 * Math.sin(u * W * 2 - 1.5)); R('tank_back', .03 * Math.sin(u * W * 2 - 1.2));
    both((n, s) => { R('leg_' + n, .1 * Math.sin(u * W * 2 - 1.3)); R('shin_' + n, .22 * Math.sin(u * W * 2 - 2 + (s > 0 ? .6 : 0))); });
    lift(.04 * Math.sin(u * W * 2 - 1.5));
  } else if (state === 'alert') {
    const dip = bump(0, .15, .3, T), h = bump(.18, .42, 1.15, T);
    squash(.14 * dip * an - .08 * h * ov); M('cloud', 0, h * .8 * bo, 0); R('head', -.14 * h * ov); R('body', .08 * h);
    R('antenna', 0, 0, .5 * Math.sin(T * 30) * Math.exp(-T * 2.5)); M('goggles', 0, .16 * h, 0); eyes(1 + .28 * h, 1 + .28 * h); both((n, s) => Sc('eye_pupil_' + n, 1 - .35 * h, 1 - .35 * h, 1));
    lift(.14 * h); both((n, s) => R('shin_' + n, .5 * h));
  } else if (state === 'attack') { // 1.0 s windup: barrel lifts, body leans back; then one lobbed shot with recoil
    const wind = sm(0, .85, T) * (1 - sm(1.0, 1.12, T)), kick = bump(1.0, 1.1, 1.75, T), shake = Math.sin(T * 50) * sm(.5, 1.0, T) * (T < 1 ? 1 : 0);
    lift(.46 * wind * an + .12 * kick * ov); R('body', .26 * wind * an - .1 * kick); R('head', -.1 * wind - .06 * kick);
    squash(.13 * wind * an - .09 * kick); M('cloud', shake * .03, .15 * wind, .7 * kick * ov);
    M('cannon_barrel', 0, 0, .5 * kick * ov); Sc('cannon_core', 1 + .45 * wind, 1 + .45 * wind, 1 + .45 * wind); Sc('cannon_barrel', 1 + .1 * wind, 1 + .1 * wind, 1 - .04 * wind);
    R('antenna', .5 * kick); eyes(1 + .06 * wind, 1 - .45 * wind + .15 * kick); both(n => R('shin_' + n, -.25 * wind + .4 * kick));
  } else if (state === 'attack2') { // cloud ram: coil back, dash forward with the cannon tucked
    const wind = sm(0, .65, T) * (1 - sm(.7, .85, T)), dash = sm(.7, .95, T) * (1 - sm(1.25, 2.0, T));
    M('cloud', 0, .2 * wind + .5 * dash, .9 * wind * an - 2.2 * dash * ov); R('cloud', .2 * wind - .28 * dash); squash(.18 * wind - .12 * dash);
    R('body', .2 * wind - .4 * dash); R('head', -.1 * wind + .35 * dash); lift(-.2 * wind + .38 * dash); R('cannon_base', 0, -.45 * wind - .45 * dash);
    R('antenna', -.3 * wind + .8 * dash); eyes(1, 1 - .4 * (wind + dash)); both(n => { R('leg_' + n, .35 * wind - .2 * dash); R('shin_' + n, -.4 * dash); });
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('cloud', j * .2, 0, k * .55); squash(.12 * j); R('body', k * .2, 0, j * .1); R('head', k * .26 * ov, 0, j * .2); Sc('body', 1 + j * .09, 1 - j * .09, 1 + j * .09);
    R('antenna', 0, 0, j * .9); lift(.18 * k); eyes(1 + .2 * k, 1 - .82 * k); M('goggles', 0, .2 * k, 0);
  } else if (state === 'stun') {
    R('head', .12 * Math.sin(u * W), 0, .24 * Math.cos(u * W)); R('body', .05 * Math.cos(u * W), 0, .08 * Math.sin(u * W)); R('cloud', 0, .12 * Math.sin(u * W), .05 * Math.sin(u * W * 2));
    both((n, s) => M('eye_pupil_' + n, .1 * Math.cos(u * W * 2 + s), .1 * Math.sin(u * W * 2 + s), 0)); eyes(1, .6); lift(-.45); R('head', .16 * Math.sin(u * W * 2), 0, .14 * Math.sin(u * W)); R('antenna', 0, 0, .35 * Math.sin(u * W * 2));
  } else if (state === 'death') { // inflate, shake, then the toy pops into its pieces and shrinks away
    const puff = sm(0, .65, T) * (1 - sm(.7, .8, T)), shake = Math.sin(T * 55) * bump(0, .6, .75, T), f = sm(.7, 1.6, T), hop = bump(.7, 1.05, 1.75, T);
    Sc(ROOT, 1 + .14 * puff, 1 + .14 * puff, 1 + .14 * puff); M(ROOT, shake * .12, 0, 0); squash(.4 * sm(.75, 1.2, T));
    M('head', 1.0 * f, hop * 1.8 - 3.0 * sm(1.1, 1.6, T), -.6 * f); R('head', 1.1 * f, .9 * f, .8 * f);
    M('cannon_base', -.9 * f, hop * .9 - 1.7 * sm(1.1, 1.6, T), -.5 * f); R('cannon_base', -.3 * f, .7 * f, .9 * f);
    M('tank_back', .5 * f, hop - 1.8 * f, 1.1 * f); R('tank_back', -1.3 * f);
    both((n, s) => { M('arm_' + n, s * 1.1 * f, hop * .7 - 1.5 * f, 0); R('arm_' + n, 0, 0, s * 1.4 * f); M('leg_' + n, s * .8 * f, hop * .4 - 1.1 * f, -.4 * f); R('leg_' + n, -.6 * f, 0, s * .8 * f); });
    M('goggles', -.7 * f, 1.2 * hop, -.4 * f); R('goggles', 0, 0, 2.2 * f); eyes(1, 1 - .85 * f);
    const gone = 1 - .985 * sm(2.0, 2.75, T); Sc(ROOT, gone, gone, gone);
  } else if (state === 'respawn') {
    const k = sm(.1, .7, T), pop = bump(.7, .9, 1.3, T) * .12 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .7, v + pop, v - pop * .7); eyes(1, 1 - .9 * (1 - sm(.8, 1.05, T))); R('antenna', 0, 0, .5 * Math.sin(T * 22) * Math.exp(-T * 2));
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.1, T)) + hop(sm(1.25, 1.95, T)), up = sm(0, .45, T) * (1 - sm(2.1, 2.6, T)), dip = bump(0, .3, .45, T) + bump(1.08, 1.2, 1.32, T) + bump(1.95, 2.1, 2.4, T);
    squash(.15 * dip * an - .07 * h); M('cloud', 0, h * 1.3 * bo, 0); R('cloud', 0, Math.sin(T * 9) * .25 * up, 0);
    lift(.8 * up); R('head', -.15 * up, 0, .2 * Math.sin(T * 9) * up); R('antenna', 0, 0, .4 * Math.sin(T * 14) * up);
    eyes(1 + .1 * up, 1 - .55 * up); both((n, s) => R('shin_' + n, (.45 + .3 * Math.sin(T * 13 + s)) * up));
  } else if (state === 'taunt') { // signature gesture: pulls the goggles down over its eyes, then a proud nod
    const down = sm(0, .5, T) * (1 - sm(1.8, 2.4, T)), nod = Math.max(0, Math.sin((T - .7) * 9)) * bump(.7, 1.1, 1.6, T);
    M('goggles', 0, -.8 * down, -.34 * down); R('goggles', -.5 * down); R('head', -.22 * nod - .05 * down, .25 * down); lift(.22 * down); R('antenna', 0, 0, .25 * nod);
    M('cloud', 0, .25 * down, 0); eyes(1, 1 - .5 * down);
  }
  return P;
}
