// Lasting condition per phase
const CONDITION = { phase2: { open: .55 }, phase3: { open: 1 } };
const ROOT = SPEC.id;
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);
const LEGKEYS = [['front', .46, 0], ['side', 1.38, 2.1], ['back', 2.48, 4.2]];

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce, head = 'head_or_core';
  // lift > 0 raises the outer end of a tentacle that points at angle a
  const lift = (n, s, a, k) => R(n, Math.cos(a) * k, 0, s * Math.sin(a) * k);
  const legs = f => both((n, s) => LEGKEYS.forEach(([key, a, ph]) => f('leg_' + key + '_' + n, 'tip_' + key + '_' + n, s, a, ph + (s > 0 ? Math.PI : 0), key)));
  const arms = f => both((n, s) => f('arm_' + n, 'forearm_' + n, s, n));
  // the body sinks while the legs move up by the same amount, so the curls stay on the floor
  const squat = c => { M('body', 0, -c, 0); legs(l => M(l, 0, c, 0)); };
  const cores = k => { for (let i = 1; i <= 2; i++) Sc('weak_core_' + i, k, k, k); };
  // lid 0 open .. 1 shut; negative = surprised
  let lid = 0, look = [0, 0], turns = 0, needle = 0, open = 0, mouth = 1;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b * bo, 1 + .025 * (b * .5 + .5) * bo, 1 + .012 * b * bo);
    R(head, .03 * Math.sin(u * W - .9), .14 * Math.sin(u * W), .03 * Math.sin(u * W * 2)); M(head, 0, .1 * Math.sin(u * W - .5) * bo, 0);
    legs((l, tp, s, a, ph) => { lift(l, s, a, .035 * Math.sin(u * W + ph)); lift(tp, s, a, .09 * (Math.sin(u * W * 2 + ph - 1) * .5 + .5)); });
    arms((ar, fa, s) => { R(ar, 0, 0, s * .1 * Math.sin(u * W + s)); R(fa, 0, 0, s * .18 * Math.sin(u * W - 1 + s)); });
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.1 * Math.sin(u * W), .05 * Math.sin(u * W * 2)];
    turns = 4 * u; needle = .25 * Math.sin(u * W * 3); cores(1 + .06 * Math.sin(u * W * 3)); mouth = 1 + .08 * b;
  } else if (state === 'walk') { // eight legs ripple one after another
    const step = Math.abs(Math.sin(u * W * 2));
    M('body', Math.sin(u * W) * .22, step * .28 * bo, 0); R('body', -.03, Math.sin(u * W) * .07, -Math.sin(u * W) * .05);
    R(head, .03 * Math.sin(u * W * 2 - 1), -Math.sin(u * W - .5) * .1, Math.sin(u * W - .7) * .07);
    legs((l, tp, s, a, ph) => { const w = u * W * 2 + ph, up = Math.max(0, Math.sin(w)); M(l, 0, up * .45 - step * .28 * bo, 0); R(l, 0, s * .12 * Math.cos(w), 0); lift(l, s, a, .05 * up); lift(tp, s, a, .2 * up); });
    arms((ar, fa, s) => { const w = u * W + (s > 0 ? Math.PI : 0); R(ar, .2 * Math.sin(w), 0, s * .06 * Math.sin(w * 2)); R(fa, .12 * Math.sin(w - 1), 0, s * .16 * Math.sin(w * 2 - 1)); });
    turns = 4 * u; needle = .4 * Math.sin(u * W * 4);
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    squat(j * .45 * an); M(ROOT, 0, h * .9 * bo, 0); R(head, .14 * h * ov);
    both(n => { Sc('eye_' + n, 1 + .2 * h, 1 + .2 * h, 1); });
    arms((ar, fa, s) => { R(ar, 0, 0, s * .4 * h); R(fa, 0, 0, s * .35 * h); });
    legs((l, tp, s, a) => lift(tp, s, a, .3 * h));
    turns = 3 * sm(.1, 1.3, T); needle = 1.6 * h; mouth = 1 + .6 * h; lid = -.4 * h; cores(1 + .3 * h);
  } else if (state === 'attack') { // steam cannon: inflate, aim the chest core, fire, recoil
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.3, 1.45, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.8, 2.8, T));
    squat(.5 * wind + .3 * shot); Sc(head, 1 + .09 * wind, 1 + .09 * wind - .05 * shot, 1 + .09 * wind);
    R('body', .1 * wind * an + .2 * shot * ov, 0, 0); M('body', 0, 0, .5 * shot * ov); R(head, .1 * wind + .1 * shot, 0, .04 * Math.sin(T * 40) * wind);
    arms((ar, fa, s) => { R(ar, 0, 0, s * (.35 * wind - .2 * shot)); R(fa, 0, 0, s * (.45 * wind - .3 * shot)); });
    legs((l, tp, s, a) => lift(tp, s, a, .2 * wind));
    Sc('weak_core_1', 1 + .45 * wind, 1 + .45 * wind, 1 + .45 * wind); M('weak_core_1', 0, 0, -.15 * wind);
    lid = .4 * wind; turns = 5 * sm(0, 2.8, T); needle = 4.2 * wind; mouth = 1 - .5 * wind + .8 * shot;
  } else if (state === 'attack2') { // tentacle slam: everything in front rises, then crashes down
    const wind = sm(0, 1.1, T) * (1 - sm(1.25, 1.42, T)), slam = sm(1.25, 1.45, T) * (1 - sm(1.95, 3.0, T));
    arms((ar, fa, s) => { R(ar, -.3 * wind - .7 * slam, 0, s * (.75 * wind - .25 * slam * ov)); R(fa, -.6 * slam, 0, s * (.3 * wind - .7 * slam)); });
    R('body', .2 * wind * an - .28 * slam * ov, 0, 0); R(head, .1 * wind + .14 * slam); squat(.3 * wind + .8 * slam);
    legs((l, tp, s, a, ph, key) => { if (key !== 'front') return; lift(l, s, a, .55 * wind - .05 * slam); lift(tp, s, a, .4 * wind - .1 * slam); });
    Sc(head, 1 + .08 * slam, 1 - .1 * slam, 1 + .08 * slam);
    turns = 6 * sm(0, 2.8, T); needle = 3 * wind; lid = .25 * slam; open = .35 * wind; cores(1 + .35 * wind); mouth = 1 + .9 * slam;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .14, 0, k * .5); R('body', k * .12, 0, j * .07); R(head, k * .18 * ov, 0, j * .14); Sc(head, 1 + j * .08, 1 - j * .09, 1 + j * .08);
    arms((ar, fa, s) => { R(ar, 0, 0, s * .35 * k); R(fa, 0, 0, s * .45 * j); }); legs((l, tp, s, a) => lift(tp, s, a, .25 * j));
    lid = k; turns = .5 * sm(0, .7, T) * 2; needle = 2 * j; mouth = 1 - .6 * k; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .09 * Math.sin(u * W), 0, .18 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W));
    arms((ar, fa, s) => { R(ar, .1 * Math.sin(u * W + s), 0, -s * .15); R(fa, 0, 0, -s * .2 + .15 * Math.sin(u * W * 2 + s)); });
    lid = .55; look = [.16 * Math.cos(u * W * 2), .12 * Math.sin(u * W * 2)]; turns = u; needle = W * u; mouth = .6;
  } else if (state === 'stunned') { // downed: the cores swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    squat(1.1 * k); R('body', -.2 * k); R(head, -.2 * k, 0, .16 * Math.sin(T * 3) * k); M(head, 0, -.2 * k, -.25 * k);
    arms((ar, fa, s) => { R(ar, 0, 0, -s * .2 * k); R(fa, 0, 0, -s * .9 * k); }); legs((l, tp, s, a) => lift(tp, s, a, -.06 * k));
    lid = .75 * k; turns = 1.5 * sm(0, 3.2, T); needle = -1.4 * k; mouth = 1 - .6 * k; cores(1 + (.35 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // swell and shake, then the machine comes apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .15 * shake, -2.6 * f + bnc * .5, 0); Sc('body', 1 + .1 * shake, 1 + .08 * shake, 1 + .1 * shake);
    Sc(head, 1 + .12 * shake, 1 + .12 * shake, 1 + .12 * shake); M(head, 0, 2.2 * bump(1.2, 1.6, 2.3, T) - 1.6 * sm(1.9, 2.3, T), -1.2 * f); R(head, -.4 * f, .5 * f, .45 * f);
    M('prop_shaft', -2.4 * f, 4 * bump(1.2, 1.8, 3.0, T), 0); R('prop_shaft', 0, 0, 1.6 * f);
    arms((ar, fa, s) => { M(ar, s * 1.3 * f, -1.2 * f + bnc, 0); R(ar, .4 * f, 0, -s * .5 * f); M(fa, s * .6 * f, 0, -.5 * f); });
    legs((l, tp, s, a) => { M(l, s * Math.sin(a) * 1.4 * f, 2.6 * f - bnc * .4, -Math.cos(a) * 1.4 * f); M(tp, s * Math.sin(a) * .6 * f, 0, -Math.cos(a) * .6 * f); });
    lid = sm(1.0, 1.6, T); turns = 5 * sm(.3, 2.6, T); needle = 6 * sm(0, 1.2, T); mouth = 1 - .7 * f; cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0);
    turns = 5 * sm(.2, 2.0, T); arms((ar, fa, s) => R(fa, 0, 0, s * .5 * bump(1.0, 1.4, 1.9, T)));
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    squat(.5 * dip * an); M(ROOT, 0, h * 1.0 * bo, 0); R('body', 0, Math.sin(T * 6) * .14 * up); R(head, .08 * up, 0, .14 * Math.sin(T * 6) * up);
    arms((ar, fa, s) => { R(ar, 0, 0, s * .6 * up); R(fa, 0, 0, s * (.2 + .5 * Math.sin(T * 12)) * up); }); legs((l, tp, s, a) => lift(tp, s, a, .35 * h));
    lid = .4 * up; turns = 8 * sm(.2, 2.8, T); needle = 3 * up; mouth = 1 + .5 * up;
  } else if (state === 'taunt') { // signature gesture: wave with one arm and toot the chimney
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), toot = bump(1.2, 1.36, 1.5, T) + bump(1.75, 1.93, 2.1, T);
    R('arm_R', 0, 0, .65 * k); R('forearm_R', 0, 0, (.25 + .5 * Math.sin(T * 12)) * k); R('arm_L', 0, 0, .25 * k);
    R(head, -.05 * k, -.1 * k, .12 * k); Sc(head, 1 + .05 * toot, 1 - .07 * toot, 1 + .05 * toot); Sc('head_pipe', 1 + .3 * toot, 1 + .3 * toot, 1 + .3 * toot);
    lid = .45 * k; turns = 3 * sm(.2, 2.2, T); needle = 2.4 * toot; mouth = 1 + .5 * k; cores(1 + .18 * toot);
  } else if (state === 'entrance') { // unfolds from a slump, propeller spins up, proud roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    squat(1.5 * (1 - rise)); R('body', -.2 * (1 - rise) + .1 * roar); R(head, -.3 * (1 - rise) + .18 * roar + sh * .02);
    arms((ar, fa, s) => { R(ar, 0, 0, s * (-.45 * (1 - rise) + .6 * roar * ov)); R(fa, 0, 0, s * (-1.1 * (1 - rise) + .3 * sh * .3 + .4 * roar)); });
    legs((l, tp, s, a) => { lift(tp, s, a, .4 * roar + sh * .05); });
    M('body', sh * .07, 0, 0); lid = 1 - sm(1.0, 1.5, T); turns = 8 * sm(.8, 4.0, T); needle = 4 * roar; mouth = 1 + 1.2 * roar; cores(1 + .4 * roar);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    squat(.4 * bump(0, .4, .9, T)); R('body', .1 * k, sh * .035, 0); R(head, .12 * k, sh * .07, 0); Sc(head, 1 + .04 * sh, 1 - .04 * sh, 1 + .04 * sh);
    arms((ar, fa, s) => { R(ar, 0, 0, s * .65 * k); R(fa, 0, 0, s * (.4 * k + .18 * sh)); }); legs((l, tp, s, a, ph) => lift(tp, s, a, .2 * k + .1 * Math.sin(T * 30 + ph) * k));
    lid = state === 'enrage' ? .4 * k : -.3 * k; turns = Math.round(S.d * 4) * sm(0, S.d, T); needle = 4 * k + sh; mouth = 1 + .9 * k; open = .2 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  let hot = 0;
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f; hot = c.open * f;
    legs((l, tp, s, a) => { lift(tp, s, a, .08 * c.open * f); Sc('leg_light_' + l.slice(4), 1 + .3 * c.open * f, 1 + .3 * c.open * f, 1 + .3 * c.open * f); });
    // phase 2 and later: the propeller runs faster, whole turns so loops stay seamless
    if (cond && S.loop) turns += u * Math.round(S.d * (c.open > .9 ? 5 : 2));
  }
  R('propeller', 0, turns * W, 0);
  R('gauge_needle', 0, 0, -needle);
  // phase 3: the hidden gauge core pushes out through the dial
  const g3 = sm(.6, 1, hot);
  M('weak_core_3', 0, 0, -.42 * g3); M('gauge_needle', 0, 0, -.2 * g3); if (g3) Sc('weak_core_3', 1 + .1 * g3, 1 + .1 * g3, 1);
  M('weak_core_1', 0, 0, -.22 * open); M('chest_gear', 0, 0, -.1 * open); M('weak_core_2', 0, 0, .22 * open);
  R('chest_gear', 0, 0, turns * W / 9 * .5); R('back_gear', 0, 0, -turns * W / 9 * .5);
  Sc('mouth', 1, Math.max(.25, mouth), 1);
  both(n => {
    Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 7.6, 1); M('eye_lid_' + n, 0, -.3 * Math.min(0, lid), -.06 * Math.max(0, Math.min(1, lid * 3)));
    M('eye_iris_' + n, look[0], look[1], 0);
  });
  // legs cancel the lean of the body so the curls never slide into the floor
  if (state !== 'death' && P.body) legs(l => R(l, -P.body.r[0], 0, -P.body.r[2]));
  return P;
}

