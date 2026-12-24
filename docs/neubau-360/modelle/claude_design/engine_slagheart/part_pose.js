// Lasting condition per phase: open = armour lifts and vents, lava = puddles and drips appear
const CONDITION = { phase2: { open: .5, lava: 1 }, phase3: { open: 1, lava: 1 } };
const ROOT = SPEC.id;
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const M = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce, head = 'head_or_core';
  // body sinks while thigh and shin take the difference back, so the boots stay on the ground
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .5, 0); M('shin_' + n, 0, c * .5, 0); }); };
  // the fire grows upwards from its bed, the two cog cores pulse from their centres
  const fire = (k, h) => { Sc('weak_core_1', k, k * (h || 1), 1); Sc('fire_heart', k, h || 1, 1); };
  const cogs = k => { Sc('weak_core_2', k, k, k); Sc('weak_core_3', k, k, k); };
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = proud frown, negative = raised
  let lid = 0, brow = 0, look = [0, 0], open = 0, spin = 0, mouth = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b * bo, 1 + .026 * (b * .5 + .5) * bo, 1 + .018 * b * bo);
    R(head, .03 * Math.sin(u * W - .9), .18 * Math.sin(u * W), .03 * Math.sin(u * W * 2));
    both((n, s) => { R('arm_' + n, .05 * Math.sin(u * W - .6), 0, s * (.03 + .025 * b)); R('forearm_' + n, .06 * Math.sin(u * W - 1.3)); M('shoulder_' + n, 0, .1 * Math.sin(u * W - .4), 0); R('fist_' + n, .08 * Math.sin(u * W - 2)); });
    fire(1 + .045 * Math.sin(u * W * 5), 1 + .1 * Math.sin(u * W * 7)); cogs(1 + .06 * Math.sin(u * W * 3));
    Sc('chimney_cap', 1 + .05 * bump(.2, .25, .34, u), 1 + .12 * bump(.2, .25, .34, u), 1 + .05 * bump(.2, .25, .34, u));
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.07 * Math.sin(u * W), .03 * Math.sin(u * W * 2)];
    spin = W / 10 * Math.sin(u * W);
  } else if (state === 'walk') { // heavy, slow steps with a delayed sway
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .3 * sw); M('leg_' + n, 0, .45 * lift, 0); R('shin_' + n, -.2 * lift); R('foot_' + n, .2 * lift - .12 * sw);
      R('arm_' + n, -.3 * sw, 0, s * .06); R('forearm_' + n, -.18 * Math.sin(ph - 1)); R('fist_' + n, -.2 * Math.sin(ph - 1.6)); M('shoulder_' + n, 0, .16 * Math.abs(Math.sin(ph - .9)), 0); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .3, (step - .7) * .36 * bo, 0); R('body', -.04, Math.sin(u * W) * .1, -Math.sin(u * W) * .07); R(head, .03, -Math.sin(u * W - .5) * .12, Math.sin(u * W - .5) * .07);
    fire(1 + .05 * Math.sin(u * W * 4), 1 + .2 * step); R('chimney', .04 * Math.sin(u * W * 2 - 1.4), 0, .06 * Math.sin(u * W - 1.2));
    spin = W / 5 * sm(0, 1, u); lid = 0; brow = .2;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .55 * an); M(ROOT, 0, h * .9 * bo, 0); R(head, .14 * h * ov); M(head, 0, .25 * h * ov, 0);
    both((n, s) => { R('arm_' + n, -.2 * h, 0, s * .3 * h); Sc('eye_' + n, 1 + .22 * h, 1 + .22 * h, 1); M('shoulder_' + n, 0, .35 * bump(.3, .62, 1.2, T), 0); });
    fire(1 + .12 * h, 1 + .4 * h); cogs(1 + .35 * h); mouth = h; lid = -.5 * h; brow = -h;
  } else if (state === 'attack') { // furnace blast: lean back, the window swells, spit a fireball
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.25, 1.4, T)), shot = sm(1.25, 1.4, T) * (1 - sm(1.8, 2.8, T));
    legs(.5 * wind + .3 * shot); R('body', .2 * wind * an - .22 * shot * ov); M('body', 0, 0, -.5 * shot);
    Sc('body', 1 + .07 * wind - .04 * shot, 1 - .05 * wind + .05 * shot, 1 + .09 * wind - .05 * shot);
    both((n, s) => { R('arm_' + n, -.35 * wind + .3 * shot, 0, s * (.5 * wind + .15 * shot)); R('forearm_' + n, .2 * wind - .25 * shot); });
    R(head, -.12 * wind + .16 * shot);
    fire(1 + .08 * wind + .05 * shot + .03 * Math.sin(T * 40) * wind, 1 + .28 * wind + .2 * shot); cogs(1 + .4 * wind);
    const rim = 1 + .08 * wind + .12 * bump(1.25, 1.36, 1.7, T); Sc('window_rim', rim, rim, 1);
    mouth = Math.max(wind * .4, shot); brow = .8 * Math.max(wind, shot); lid = .35 * wind; spin = W * sm(0, 1.3, T);
  } else if (state === 'attack2') { // double slam: fists over the head, then both into the floor
    const wind = sm(0, 1.1, T) * (1 - sm(1.25, 1.42, T)), slam = sm(1.25, 1.45, T) * (1 - sm(1.95, 3.0, T));
    both((n, s) => { R('arm_' + n, 2.55 * wind + .75 * slam * ov, 0, s * (.3 * wind + .08 * slam)); R('forearm_' + n, .45 * wind - .1 * slam); R('fist_' + n, .3 * wind - .2 * slam); });
    M(ROOT, 0, .9 * bump(.9, 1.2, 1.42, T) * bo, 0);
    R('body', .2 * wind * an - .34 * slam * ov); R(head, .1 * wind + .16 * slam); legs(.35 * wind + 1.0 * slam);
    Sc('body', 1 - .04 * wind + .08 * slam, 1 + .07 * wind - .09 * slam, 1 - .02 * wind + .06 * slam);
    fire(1 + .1 * wind, 1 + .4 * wind); cogs(1 + .35 * wind); mouth = slam; brow = wind + slam; lid = .25 * slam; spin = W * sm(.2, 2.2, T);
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .14, 0, k * .5); R('body', k * .14, 0, j * .07); R(head, k * .22 * ov, 0, j * .14); Sc('body', 1 + j * .06, 1 - j * .07, 1 + j * .06);
    both((n, s) => { R('arm_' + n, -.22 * k, 0, s * .28 * k); M('shoulder_' + n, 0, .18 * Math.abs(j), 0); });
    fire(1 - .2 * k, 1 - .35 * k + .6 * Math.abs(j)); cogs(1 + .45 * k); R('chimney', 0, 0, j * .2);
    lid = k; brow = -.6 * k; mouth = k * .7; spin = j;
  } else if (state === 'stun') {
    R(head, .09 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W));
    both((n, s) => { R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .12); });
    fire(.85, .7 + .08 * Math.sin(u * W * 3)); lid = .55; look = [.09 * Math.cos(u * W * 2), .07 * Math.sin(u * W * 2)]; brow = -.5; mouth = .3; spin = W / 20 * Math.sin(u * W);
  } else if (state === 'stunned') { // downed: overheated, the weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.2 * k); R('body', -.2 * k); R(head, -.14 * k, 0, .16 * Math.sin(T * 3) * k);
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .2 * k); R('forearm_' + n, -.2 * k); M('shoulder_' + n, s * .25 * k, .3 * k, 0); });
    const p = (.28 + .12 * Math.sin(T * 8)) * k; fire(1 + p * .6, 1 + p); cogs(1 + p * 1.4); Sc('window_rim', 1 + .08 * k, 1 + .08 * k, 1);
    lid = .75 * k; brow = -.7 * k; mouth = .5 * k;
  } else if (state === 'death') { // overheat, pop, then the furnace comes apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .16 * shake, -2.9 * f + bnc * .6, 0); Sc('body', 1 + .12 * shake, 1 + .09 * shake, 1 + .14 * shake);
    R('body', .12 * f, 0, .1 * f); M(head, 0, 2.2 * bump(1.2, 1.55, 2.3, T), -.5 * f); R(head, -.35 * f, W * f, .3 * f);
    M('chimney', -1.6 * f, 1.6 * bump(1.2, 1.6, 2.4, T) - .6 * f, .4 * f); R('chimney', 0, 0, 1.3 * f);
    both((n, s) => { M('arm_' + n, s * 1.3 * f, -1.0 * f + bnc, 0); R('arm_' + n, .3 * f, 0, s * .9 * f); M('shoulder_' + n, s * 1.5 * f, bump(1.2, 1.6, 2.4, T) * 2.2 - 3.6 * sm(1.6, 2.2, T), .5 * f); R('shoulder_' + n, f * .6, 0, s * 1.3 * f);
      M('leg_' + n, s * .8 * f, 2.6 * f - bnc * .6, 0); R('leg_' + n, 0, 0, s * .35 * f); });
    fire(1 + .2 * shake - .75 * f, 1 + .6 * shake - .8 * f); cogs(1 + .5 * shake);
    lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); mouth = shake; spin = W * sm(.3, 1.6, T);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0);
    fire(.3 + .7 * sm(1.0, 1.6, T), .3 + .7 * sm(1.0, 1.6, T) + .5 * bump(1.2, 1.45, 1.9, T)); spin = W * sm(.2, 1.6, T);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.55 * dip * an); M(ROOT, 0, h * 1.0 * bo, 0); R('body', 0, Math.sin(T * 6) * .14 * up);
    both((n, s) => { R('arm_' + n, 2.5 * up, 0, s * .45 * up); R('forearm_' + n, .25 * Math.sin(T * 12 + s) * up); });
    R(head, .08 * up, 0, .14 * Math.sin(T * 6) * up); fire(1 + .1 * up, 1 + .5 * h); cogs(1 + .2 * up);
    lid = .35 * up; brow = -.6 * up; mouth = up; spin = W * sm(.3, 2.6, T);
  } else if (state === 'taunt') { // signature gesture: two proud thumps on the furnace, steam from the chimney
    const k = sm(0, .45, T) * (1 - sm(1.95, 2.4, T)), tap = Math.max(0, Math.sin((T - .6) * 9)) * sm(.6, .7, T) * (1 - sm(1.8, 1.9, T));
    both((n, s) => { R('arm_' + n, .7 * k, 0, -s * (.12 + .06 * tap) * k); R('forearm_' + n, .5 * k + .35 * tap, 0, -s * (.6 * k + .15 * tap)); });
    R('body', .1 * k); R(head, .12 * k); Sc('window_rim', 1 + .06 * tap, 1 + .06 * tap, 1); fire(1 + .08 * tap, 1 + .5 * tap);
    Sc('chimney_cap', 1 + .1 * tap, 1 + .25 * tap, 1 + .1 * tap); lid = .4 * k; brow = .3 * k; mouth = tap; spin = W / 5 * sm(.3, 2.2, T);
  } else if (state === 'entrance') { // wakes from a slump, the furnace lights, proud roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    legs(1.3 * (1 - rise)); R('body', -.2 * (1 - rise) + .14 * roar); R(head, -.3 * (1 - rise) + .18 * roar + sh * .02);
    both((n, s) => { R('arm_' + n, .25 * roar, 0, s * .8 * roar * ov); R('forearm_' + n, .3 * roar); M('shoulder_' + n, 0, .3 * Math.abs(sh), 0); });
    M('body', sh * .07, 0, 0); const lit = .15 + .85 * sm(1.1, 1.8, T); fire(lit + .12 * roar, lit + .7 * roar); cogs(1 + .4 * roar);
    lid = 1 - sm(1.0, 1.5, T); brow = roar; mouth = roar; spin = W * sm(1.7, 3.4, T);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .12 * k, sh * .035, 0); R(head, .14 * k, sh * .08, 0);
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .75 * k); R('forearm_' + n, .2 * Math.abs(sh)); M('shoulder_' + n, 0, .22 * Math.abs(sh), 0); });
    Sc('body', 1 + .05 * k, 1 + .03 * k, 1 + .07 * k); fire(1 + .14 * k, 1 + .6 * k + .15 * Math.abs(sh)); cogs(1 + .45 * k);
    Sc('window_rim', 1 + .07 * k, 1 + .07 * k, 1); lid = state === 'enrage' ? .35 * k : -.3 * k; brow = k; mouth = k; spin = W * 2 * sm(.2, S.d - .2, T);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  let lava = 0;
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f; lava = c.lava * f;
    both((n, s) => { M('shoulder_' + n, s * .22 * c.open * f, .5 * c.open * f, 0); R('shoulder_' + n, 0, 0, -s * .16 * c.open * f); });
    Sc('chimney_cap', 1 + .12 * c.open * f, 1 + .5 * c.open * f, 1 + .12 * c.open * f);
    Sc('fire_heart', 1 + .14 * c.open * f, 1 + .2 * c.open * f, 1);
  }
  const lv = Math.max(.001, lava), wob = S.loop ? 1 + .05 * Math.sin(u * W * 3) : 1;
  Sc('puddle_L', lv * wob, lv, lv * wob); Sc('puddle_R', lv * wob, lv, lv * wob); Sc('lava_drips', lv, lv * wob, lv);
  // cogs turn about their own axles; phases push the weak points out so they read as "open"
  R('back_gear', 0, 0, spin); R('chest_gear', 0, 0, -spin); R('shoulder_gear_L', 0, 0, spin); R('shoulder_gear_R', 0, 0, -spin);
  M('back_gear', 0, 0, .18 * open); M('weak_core_3', 0, 0, -.16 * open);
  Sc('inner_mouth', 1 + .3 * mouth, 1 + 1.1 * mouth, 1); Sc('mouth', 1 + .08 * mouth, 1 + .55 * mouth, 1); M('mouth', 0, -.07 * mouth, 0);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.45 * Math.max(0, lid) - .08 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 2.4, 1);
    M('brow_' + n, 0, -.08 * brow, 0); R('brow_' + n, 0, 0, s * .28 * brow);
    M('eye_pupil_' + n, look[0], look[1], 0);
  });
  // hips cancel the lean of the torso so the boots never slide into the floor
  if (state !== 'death' && P.body) both(n => R('leg_' + n, -P.body.r[0], 0, -P.body.r[2]));
  return P;
}

