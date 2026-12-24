const CONDITION = { phase2: { open: .55 }, phase3: { open: 1 } };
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
  const legs = c => { M('body', 0, -c, 0); both(n => { M('leg_' + n, 0, c * .45, 0); M('shin_' + n, 0, c * .55, 0); }); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  const clouds = f => both((n, s) => f('cloud_' + n, 'bolt_' + n, s));
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = proud frown, negative = raised
  let lid = 0, brow = 0, look = [0, 0], open = 0, spin = 0, hat = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .008 * b * bo, 1 + .022 * (b * .5 + .5) * bo, 1 + .008 * b * bo);
    R(head, .025 * Math.sin(u * W - .9), .16 * Math.sin(u * W), .025 * Math.sin(u * W * 2)); hat = .05 * Math.sin(u * W * 2 - 1.3);
    both((n, s) => { R('arm_' + n, .05 * Math.sin(u * W - .6), 0, s * (.03 + .025 * b)); M('shoulder_' + n, 0, .08 * Math.sin(u * W - .4), 0); R('epaulette_' + n, 0, 0, s * .06 * Math.sin(u * W - 1.2)); });
    R('forearm_R', .09 * Math.sin(u * W - 1.6)); R('fingers_R', 0, .2 * Math.sin(u * W * 2), 0); R('spyglass_L', .07 * Math.sin(u * W - 1.4));
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.08 * Math.sin(u * W), .04 * Math.sin(u * W * 2)];
    clouds((c, z, s) => { M(c, .15 * Math.sin(u * W + s), .24 * Math.sin(u * W * 2 + s * 1.6), 0); Sc(z, 1, 1 + .16 * Math.sin(u * W * 3 + s), 1); });
    spin = .22 * Math.sin(u * W); cores(1 + .06 * Math.sin(u * W * 3));
  } else if (state === 'walk') { // heavy, slow steps with a delayed sway
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .3 * sw); M('leg_' + n, 0, .4 * lift, 0); R('shin_' + n, -.24 * lift); R('foot_' + n, .24 * lift - .14 * sw); R('arm_' + n, -.24 * sw, 0, s * .04); M('shoulder_' + n, 0, .14 * Math.abs(Math.sin(ph - .9)), 0); R('epaulette_' + n, 0, 0, s * .14 * Math.sin(ph * 2 - 1.2)); });
    R('forearm_R', -.16 * Math.sin(u * W + Math.PI - 1)); R('spyglass_L', -.14 * Math.sin(u * W - 1));
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .3, (step - .7) * .34 * bo, 0); R('body', -.04, Math.sin(u * W) * .08, -Math.sin(u * W) * .05); R(head, .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .5) * .05); hat = .09 * Math.sin(u * W * 2 - 1.4);
    clouds((c, z, s) => { M(c, .1 * Math.sin(u * W * 2), .3 * Math.sin(u * W * 2 + s * 2), .3); });
    spin = .5 * Math.sin(u * W - 1);
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .5 * an); M(ROOT, 0, h * .9 * bo, 0); R(head, .12 * h * ov); hat = .35 * bump(.3, .62, 1.2, T) * ov;
    both((n, s) => { R('arm_' + n, -.18 * h, 0, s * .26 * h); Sc('eye_' + n, 1 + .2 * h, 1 + .2 * h, 1); R('epaulette_' + n, 0, 0, -s * .25 * h); });
    clouds((c, z, s) => { M(c, s * .4 * h, .5 * h, 0); Sc(z, 1 + .3 * h, 1 + .5 * h, 1); });
    lid = -.5 * h; brow = -h; cores(1 + .3 * h);
  } else if (state === 'attack') { // broadside: raise the spyglass, aim, fire, recoil
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.3, 1.45, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.8, 2.8, T)), aim = Math.max(wind, shot);
    R('arm_L', .42 * aim + .35 * shot * ov, 0, -.2 * aim); R('spyglass_L', .28 * aim + .1 * shot); M('spyglass_L', 0, 0, .35 * shot);
    Sc('spyglass_lens', 1 + .18 * wind, 1 + .18 * wind, 1 + .18 * wind);
    R('arm_R', -.35 * wind + .2 * shot, 0, .3 * aim); R('body', .08 * wind * an + .16 * shot * ov, -.22 * aim, 0); R(head, .06 * wind, .16 * aim, 0); legs(.45 * wind + .3 * shot); hat = .3 * shot;
    clouds((c, z, s) => { M(c, s * .3 * wind, .35 * wind, 0); Sc(z, 1, 1 + .5 * shot, 1); });
    lid = .35 * wind; brow = .8 * aim; spin = 1.6 * sm(0, 1.3, T); cores(1 + .3 * wind);
  } else if (state === 'attack2') { // hurricane helm: fists up, wheel races, slam sends out a wave
    const wind = sm(0, 1.1, T) * (1 - sm(1.25, 1.42, T)), slam = sm(1.25, 1.45, T) * (1 - sm(1.95, 3.0, T));
    both((n, s) => { R('arm_' + n, 2.3 * wind + .55 * slam * ov, 0, s * (.45 * wind + .1 * slam)); R('epaulette_' + n, 0, 0, -s * .2 * wind); });
    R('forearm_R', .4 * wind - .2 * slam); R('spyglass_L', .3 * wind - .15 * slam);
    R('body', .18 * wind * an - .34 * slam * ov); R(head, .12 * wind + .18 * slam); legs(.4 * wind + 1.1 * slam); hat = .4 * slam;
    clouds((c, z, s) => { M(c, s * (.2 * wind + 1.0 * slam), .8 * wind, -.6 * slam); Sc(c, 1 + .3 * wind, 1 + .3 * wind, 1 + .3 * wind); });
    spin = W * 3 * sm(0, 2.2, T); Sc('wheel', 1 + .14 * wind, 1 + .14 * wind, 1); brow = wind; lid = .25 * slam; open = .35 * wind; cores(1 + .35 * wind);
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .12, 0, k * .45); R('body', k * .13, 0, j * .06); R(head, k * .2 * ov, 0, j * .12); hat = k * .45 + j * .2; Sc('body', 1 + j * .05, 1 - j * .06, 1 + j * .05);
    both((n, s) => { R('arm_' + n, -.2 * k, 0, s * .25 * k); R('epaulette_' + n, 0, 0, s * .35 * j); });
    clouds((c, z, s) => M(c, s * .5 * k, .25 * j, 0));
    lid = k; brow = -.6 * k; spin = j; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .09 * Math.sin(u * W), 0, .18 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); hat = .18 * Math.sin(u * W * 2);
    both((n, s) => { R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .1); });
    clouds((c, z, s) => M(c, .5 * Math.cos(u * W + s * 1.57), -.4 + .25 * Math.sin(u * W * 2), .5 * Math.sin(u * W + s * 1.57)));
    lid = .55; look = [.1 * Math.cos(u * W * 2), .08 * Math.sin(u * W * 2)]; brow = -.5; spin = .3 * Math.sin(u * W);
  } else if (state === 'stunned') { // downed: weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.25 * k); R('body', -.24 * k); R(head, -.16 * k, 0, .16 * Math.sin(T * 3) * k); hat = -.3 * k;
    both((n, s) => { R('arm_' + n, .25 * k, 0, s * .14 * k); }); R('forearm_R', -.25 * k); R('spyglass_L', -.3 * k);
    clouds((c, z, s) => { M(c, 0, -1.6 * k + .15 * Math.sin(T * 5 + s) * k, 0); Sc(z, 1, 1 - .5 * k, 1); });
    lid = .75 * k; brow = -.7 * k; cores(1 + (.35 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // shake and swell, then the admiral comes apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .15 * shake, -3.2 * f + bnc * .6, 0); Sc('body', 1 + .1 * shake, 1 + .08 * shake, 1 + .1 * shake);
    R('body', .14 * f, 0, .1 * f); M(head, 0, 1.8 * bump(1.2, 1.55, 2.2, T), -.4 * f); R(head, -.3 * f, .5 * f, .3 * f);
    M('hat', 2.2 * f, 3.4 * bump(1.2, 1.7, 2.8, T) - 1.0 * f, 0); R('hat', 0, W * f, -.6 * f);
    both((n, s) => { M('arm_' + n, s * 1.2 * f, -.9 * f + bnc, 0); R('arm_' + n, .4 * f, 0, s * .8 * f); M('shoulder_' + n, s * 1.3 * f, bump(1.2, 1.6, 2.4, T) * 2 - 3.4 * sm(1.6, 2.2, T), .6 * f); R('shoulder_' + n, f, 0, s * 1.4 * f);
      M('leg_' + n, s * .7 * f, 2.8 * f - bnc * .6, 0); R('leg_' + n, 1.3 * f, 0, s * .3 * f); });
    clouds((c, z, s) => { const fall = sm(1.0, 2.1, T); M(c, s * 1.2 * fall, -9 * fall * fall, 0); });
    lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); spin = W * 2 * sm(.3, 1.6, T); cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0); hat = .5 * bump(1.0, 1.4, 1.9, T);
    clouds((c, z, s) => M(c, s * 2.5 * (1 - sm(.9, 1.7, T)), 0, 0));
    spin = W * sm(.2, 1.6, T);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.6 * dip * an); M(ROOT, 0, h * 1.0 * bo, 0); R('body', 0, Math.sin(T * 6) * .12 * up);
    R('arm_R', 2.5 * up, 0, .4 * up); R('forearm_R', .25 * Math.sin(T * 12) * up); R('arm_L', .4 * up, 0, -.45 * up); R(head, .08 * up, 0, .14 * Math.sin(T * 6) * up);
    hat = h * .5 * ov; clouds((c, z, s) => { M(c, 0, .7 * Math.abs(Math.sin(T * 6 + s)) * up, 0); R(c, 0, W * sm(.5, 2.2, T), 0); });
    lid = .35 * up; brow = -.6 * up; spin = W * 2 * sm(.3, 2.6, T);
  } else if (state === 'taunt') { // signature gesture: salute, then tap the wheel
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), tap = Math.max(0, Math.sin(T * 11)) * sm(1.1, 1.3, T);
    R('arm_R', 2.0 * k, 0, -.25 * k); R('forearm_R', .85 * k + .1 * tap, 0, -.6 * k); R(head, -.06 * k, -.12 * k, .06 * k); R('body', .07 * k);
    R('arm_L', .1 * k, 0, -.2 * k); hat = .1 * Math.sin(T * 6) * k; spin = 1.2 * sm(1.0, 2.2, T);
    clouds((c, z, s) => M(c, 0, .35 * Math.abs(Math.sin(T * 8 + s)) * k, 0));
    lid = .4 * k; brow = .3 * k; cores(1 + .18 * tap);
  } else if (state === 'entrance') { // rises from a slump, clouds roll in, proud roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    legs(1.4 * (1 - rise)); R('body', -.24 * (1 - rise) + .12 * roar); R(head, -.3 * (1 - rise) + .16 * roar + sh * .02); hat = .25 * roar + .08 * sh;
    both((n, s) => { R('arm_' + n, .2 * roar, 0, s * .7 * roar * ov); R('epaulette_' + n, 0, 0, s * .18 * sh); });
    clouds((c, z, s) => { const in_ = sm(.6, 1.9, T); M(c, s * 4 * (1 - in_), 3 * (1 - in_) + .4 * roar, 0); Sc(z, 1, 1 + .6 * roar, 1); });
    M('body', sh * .06, 0, 0); lid = 1 - sm(1.0, 1.5, T); brow = roar; spin = W * sm(1.7, 3.4, T); cores(1 + .4 * roar);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .1 * k, sh * .035, 0); R(head, .12 * k, sh * .07, 0); hat = .2 * Math.abs(sh);
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .7 * k); M('shoulder_' + n, 0, .2 * Math.abs(sh), 0); R('epaulette_' + n, 0, 0, s * .2 * sh); });
    clouds((c, z, s) => { M(c, s * .6 * k, .5 * k * Math.sin(T * 9 + s), 0); Sc(c, 1 + .3 * k, 1 + .3 * k, 1 + .3 * k); });
    lid = state === 'enrage' ? .35 * k : -.3 * k; brow = k; spin = W * 2 * sm(.2, S.d - .2, T); open = .2 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f;
    both((n, s) => { M('epaulette_' + n, s * .16 * c.open * f, .3 * c.open * f, 0); M('cloud_' + n, 0, .4 * c.open * f, 0); Sc('cloud_' + n, 1 + .25 * c.open * f, 1 + .25 * c.open * f, 1 + .25 * c.open * f); });
    both((n) => Sc('bolt_' + n, 1 + .35 * c.open * f, 1 + .7 * c.open * f, 1));
  }
  // the wheel turns about its own axle; phases push it and the weak points out so they read as "open"
  R('wheel', 0, 0, spin + (c && S.loop ? u * W / 8 * 2 : 0));
  R('back_gear', 0, 0, -spin);
  M('wheel', 0, 0, -.2 * open); M('weak_core_1', 0, 0, -.22 * open); M('back_gear', 0, 0, .14 * open); both(n => M('knee_light_' + n, 0, 0, -.12 * open));
  R('hat', hat * .4, 0, 0); M('hat', 0, Math.abs(hat) * .5, 0);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.5 * Math.max(0, lid) - .08 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 2.6, 1);
    M('brow_' + n, 0, -.1 * brow, 0); R('brow_' + n, 0, 0, s * .28 * brow);
    M('eye_pupil_' + n, look[0], look[1], 0);
  });
  // hips cancel the lean of the torso so the boots never slide into the floor
  if (state !== 'death' && P.body) both(n => R('leg_' + n, -P.body.r[0], 0, -P.body.r[2]));
  return P;
}

