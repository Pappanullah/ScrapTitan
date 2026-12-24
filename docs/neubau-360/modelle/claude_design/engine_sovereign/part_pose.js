// Lasting condition per phase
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
  const lights = k => both(n => { Sc('knee_light_' + n, k, k, k); Sc('elbow_light_' + n, k, k, k); Sc('shoulder_light_' + n, k, k, k); });
  const orbs = f => { for (let i = 1; i <= 4; i++) f('orb_' + i, i % 2 ? -1 : 1, i > 2 ? 1 : 0, i); };
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = proud frown, negative = raised
  let lid = 0, brow = 0, look = [0, 0], open = 0, spin = 0, crown = 0, cape = 0, mouth = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .008 * b * bo, 1 + .024 * (b * .5 + .5) * bo, 1 + .008 * b * bo);
    R(head, .02 * Math.sin(u * W - .9), .14 * Math.sin(u * W), .02 * Math.sin(u * W * 2)); crown = .04 * Math.sin(u * W * 2 - 1.3); cape = .025 * Math.sin(u * W - 1.4);
    both((n, s) => { R('arm_' + n, .04 * Math.sin(u * W - .6), 0, s * (.03 + .025 * b)); M('pauldron_' + n, 0, .07 * Math.sin(u * W - .4), 0); R('forearm_' + n, .07 * Math.sin(u * W - 1.3)); R('hand_' + n, .06 * Math.sin(u * W - 2)); R('rope_' + n, .02 * Math.sin(u * W - 1.7), 0, 0); });
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.07 * Math.sin(u * W), .035 * Math.sin(u * W * 2)];
    orbs((n, s, hi, i) => { M(n, .12 * Math.sin(u * W + i), .28 * Math.sin(u * W * (hi ? 2 : 1) + i * 1.9), .1 * Math.cos(u * W + i)); R(n, 0, W * u * s, 0); });
    spin = .16 * Math.sin(u * W); cores(1 + .06 * Math.sin(u * W * 3)); lights(1 + .06 * Math.sin(u * W * 3 - 1));
  } else if (state === 'walk') { // slow, heavy, proud steps; ropes and cape arrive late
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .32 * sw); M('leg_' + n, 0, .34 * lift, 0); R('shin_' + n, -.26 * lift); R('foot_' + n, .26 * lift - .12 * sw); R('arm_' + n, -.26 * sw, 0, s * .05); R('forearm_' + n, -.14 * Math.sin(ph - .8)); M('pauldron_' + n, 0, .13 * Math.abs(Math.sin(ph - .9)), 0); R('rope_' + n, .09 * Math.sin(u * W * 2 - 1.8), 0, s * .04 * Math.sin(u * W - 1.6)); });
    const step = Math.abs(Math.cos(u * W));
    M('body', Math.sin(u * W) * .26, (step - .7) * .34 * bo, 0); R('body', -.03, Math.sin(u * W) * .08, -Math.sin(u * W) * .05); R(head, .02, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .5) * .05); crown = .07 * Math.sin(u * W * 2 - 1.4); cape = .1 + .08 * Math.sin(u * W * 2 - 2);
    orbs((n, s, hi, i) => { M(n, .08 * Math.sin(u * W * 2 + i), .24 * Math.sin(u * W * 2 + i * 2), .3); R(n, 0, W * u * s, 0); });
    spin = .5 * Math.sin(u * W - 1); lid = .12; brow = .2;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    legs(j * .5 * an); M(ROOT, 0, h * .8 * bo, 0); R(head, .12 * h * ov); crown = .5 * bump(.3, .62, 1.2, T) * ov; cape = .2 * h;
    both((n, s) => { R('arm_' + n, -.16 * h, 0, s * .26 * h); Sc('eye_' + n, 1 + .2 * h, 1 + .2 * h, 1); M('pauldron_' + n, 0, .18 * h, 0); });
    orbs((n, s) => M(n, s * .5 * h, .6 * h, 0));
    lid = -.5 * h; brow = -h; cores(1 + .3 * h); mouth = h;
  } else if (state === 'attack') { // royal hammer: both fists rise slowly, then slam the floor
    const wind = sm(0, 1.3 * Math.min(1.08, an), T) * (1 - sm(1.4, 1.58, T)), slam = sm(1.4, 1.62, T) * (1 - sm(2.0, 2.95, T));
    both((n, s) => { R('arm_' + n, 2.55 * wind + .75 * slam, 0, s * (.3 * wind + .05 * slam)); R('forearm_' + n, .4 * wind - .25 * slam * ov); R('hand_' + n, .3 * wind - .2 * slam); M('pauldron_' + n, 0, .35 * wind, 0); R('rope_' + n, -.12 * slam, 0, 0); });
    R('body', .16 * wind * an - .3 * slam * ov); R(head, .1 * wind + .16 * slam); legs(-.0 + .55 * wind * an + 1.0 * slam); Sc('body', 1 + .05 * slam, 1 - .06 * slam + .04 * wind, 1 + .05 * slam);
    crown = .5 * slam; cape = .3 * slam - .05 * wind; orbs((n, s, hi) => M(n, s * (-.5 * wind + .9 * slam), .9 * wind - .8 * slam, 0));
    lid = .3 * wind; brow = wind + .6 * slam; spin = W * .5 * sm(0, 1.4, T); cores(1 + .4 * wind); lights(1 + .5 * wind); mouth = slam;
  } else if (state === 'attack2') { // planet volley: orbs gather at the chest core, then fire
    const gather = sm(0, 1.45, T) * (1 - sm(1.55, 1.75, T)), shot = sm(1.5, 1.68, T) * (1 - sm(2.1, 3.1, T));
    both((n, s) => { R('arm_' + n, -.15 * gather + .2 * shot, 0, s * (.65 * gather + .4 * shot)); R('forearm_' + n, 1.1 * gather + .5 * shot); });
    R('body', .12 * gather * an + .18 * shot * ov); R(head, .06 * gather - .1 * shot); legs(.45 * gather + .3 * shot); crown = .3 * shot; cape = .25 * shot;
    const HOME = [[-3.75, 10.9, -.2], [3.75, 10.9, -.2], [-3.2, 12.8, .3], [3.2, 12.8, .3]];
    orbs((n, s, hi, i) => { const h = HOME[i - 1], a = T * 7 + i * W / 4, tx = Math.cos(a) * 2.3 - h[0], ty = 8.0 + Math.sin(a) * 2.3 - h[1], tz = -3.4 - h[2];
      M(n, tx * gather + s * 1.2 * shot, ty * gather + .5 * shot, tz * gather); R(n, 0, W * 2 * sm(0, 2.4, T) * s, 0); });
    Sc('chest_gear', 1 + .14 * gather, 1 + .14 * gather, 1); spin = W * 3 * sm(0, 2.3, T); brow = gather; lid = .35 * gather; cores(1 + .45 * gather); mouth = shot;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 30) * Math.exp(-T * 6);
    M('body', j * .12, 0, k * .42); R('body', k * .12, 0, j * .06); R(head, k * .18 * ov, 0, j * .12); crown = k * .55 + j * .2; Sc('body', 1 + j * .05, 1 - j * .06, 1 + j * .05); cape = -.12 * k;
    both((n, s) => { R('arm_' + n, -.2 * k, 0, s * .25 * k); M('pauldron_' + n, s * .12 * k, .1 * j, 0); });
    orbs((n, s) => M(n, s * .6 * k, .3 * j, 0));
    lid = k; brow = -.6 * k; spin = j; cores(1 + .4 * k); mouth = k;
  } else if (state === 'stun') {
    R(head, .08 * Math.sin(u * W), 0, .17 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); crown = .2 * Math.sin(u * W * 2);
    both((n, s) => R('arm_' + n, .08 * Math.sin(u * W + s), 0, s * .1));
    orbs((n, s, hi, i) => { const a = u * W + i * W / 4; M(n, 1.1 * Math.cos(a), -.3 + .25 * Math.sin(u * W * 2), 1.1 * Math.sin(a)); });
    lid = .55; look = [.09 * Math.cos(u * W * 2), .07 * Math.sin(u * W * 2)]; brow = -.5; spin = .3 * Math.sin(u * W);
  } else if (state === 'stunned') { // downed: kneels and the weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    legs(1.2 * k); R('body', -.26 * k); R(head, -.18 * k, 0, .14 * Math.sin(T * 3) * k); crown = -.35 * k; cape = -.08 * k;
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .12 * k); R('forearm_' + n, -.2 * k); });
    orbs((n, s, hi, i) => M(n, 0, -(hi ? 5.5 : 3.5) * k + .15 * Math.sin(T * 5 + i) * k, 0));
    lid = .75 * k; brow = -.7 * k; cores(1 + (.4 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // shake and swell, then the king comes apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .14 * shake, -2.6 * f + bnc * .6, 0); Sc('body', 1 + .1 * shake, 1 + .08 * shake, 1 + .1 * shake);
    R('body', .12 * f, 0, .1 * f); M(head, 0, 1.8 * bump(1.2, 1.55, 2.2, T), -.4 * f); R(head, -.25 * f, .5 * f, .3 * f);
    M('crown', 2.4 * f, 3.2 * bump(1.2, 1.7, 2.8, T) - 3.0 * sm(2.0, 2.6, T), 0); R('crown', 0, W * f, -.7 * f); R('cape', .5 * f);
    both((n, s) => { M('arm_' + n, s * 1.2 * f, -.9 * f + bnc, 0); R('arm_' + n, .4 * f, 0, s * .8 * f); M('pauldron_' + n, s * 1.4 * f, bump(1.2, 1.6, 2.4, T) * 2 - 4.2 * sm(1.6, 2.2, T), .4 * f); R('pauldron_' + n, f, 0, s * 1.4 * f);
      M('leg_' + n, s * .7 * f, 2.2 * f - bnc * .6, 0); R('leg_' + n, 1.3 * f, 0, s * .3 * f); R('rope_' + n, .3 * f, 0, s * .5 * f); });
    orbs((n, s, hi) => { const fall = sm(1.0, 2.1, T); M(n, s * 1.6 * fall, -(hi ? 11.6 : 9.6) * fall * fall, 0); });
    lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); spin = W * 2 * sm(.3, 1.6, T); cores(1 + .5 * shake); mouth = shake;
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0); crown = .6 * bump(1.0, 1.4, 1.9, T);
    orbs((n, s) => M(n, s * 2.5 * (1 - sm(.9, 1.7, T)), 0, 0));
    spin = W * sm(.2, 1.6, T);
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    legs(.55 * dip * an); M(ROOT, 0, h * .9 * bo, 0); R('body', 0, Math.sin(T * 6) * .12 * up);
    both((n, s) => { R('arm_' + n, 2.5 * up, 0, s * .45 * up); R('forearm_' + n, .2 * Math.sin(T * 11 + s) * up); });
    R(head, .08 * up, 0, .12 * Math.sin(T * 6) * up); crown = h * .7 * ov; cape = .22 * h;
    orbs((n, s, hi, i) => { M(n, 0, .7 * Math.abs(Math.sin(T * 6 + i)) * up, 0); R(n, 0, W * 2 * sm(.3, 2.6, T), 0); });
    lid = .35 * up; brow = -.6 * up; spin = W * 2 * sm(.3, 2.6, T); mouth = up;
  } else if (state === 'taunt') { // signature gesture: polishes the chest core, then points at the crown
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), rub = Math.sin(T * 10) * bump(.5, .8, 1.3, T), pt = sm(1.2, 1.6, T) * (1 - sm(1.9, 2.4, T));
    R('arm_R', .9 * k + 1.7 * pt, 0, -.25 * k + .5 * pt); R('forearm_R', 1.0 * k + .12 * rub, 0, -.55 * k); R('arm_L', .15 * k, 0, -.3 * k); R(head, -.05 * k, -.1 * k, .06 * pt); R('body', .08 * pt);
    crown = .35 * pt * ov; spin = 1.2 * sm(1.0, 2.2, T); orbs((n, s, hi, i) => M(n, 0, .35 * Math.abs(Math.sin(T * 8 + i)) * k, 0));
    lid = .45 * k; brow = .3 * k; cores(1 + .2 * Math.abs(rub)); mouth = pt;
  } else if (state === 'entrance') { // rises from a kneel, planets fly in, proud roar
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 36) * roar;
    legs(1.3 * (1 - rise)); R('body', -.26 * (1 - rise) + .12 * roar); R(head, -.3 * (1 - rise) + .16 * roar + sh * .02); crown = .35 * roar + .08 * sh; cape = .3 * roar;
    both((n, s) => { R('arm_' + n, .2 * roar, 0, s * .75 * roar * ov); M('pauldron_' + n, 0, .2 * Math.abs(sh), 0); });
    orbs((n, s, hi, i) => { const k = sm(.5 + i * .15, 1.6 + i * .15, T); M(n, s * 5 * (1 - k), 4 * (1 - k) + .5 * roar, 0); Sc(n, 1 + .4 * roar, 1 + .4 * roar, 1 + .4 * roar); });
    M('body', sh * .05, 0, 0); lid = 1 - sm(1.0, 1.5, T); brow = roar; spin = W * sm(1.7, 3.4, T); cores(1 + .45 * roar); mouth = roar;
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 34) * k;
    legs(.5 * bump(0, .4, .9, T)); R('body', .1 * k, sh * .035, 0); R(head, .12 * k, sh * .06, 0); crown = .3 * Math.abs(sh); cape = .3 * k;
    both((n, s) => { R('arm_' + n, .3 * k, 0, s * .7 * k); M('pauldron_' + n, 0, .2 * Math.abs(sh), 0); });
    orbs((n, s, hi, i) => { const a = T * 6 + i * W / 4; M(n, Math.cos(a) * 1.2 * k, Math.sin(a) * .9 * k, Math.sin(a) * 1.0 * k); });
    lid = state === 'enrage' ? .35 * k : -.3 * k; brow = k; spin = W * 2 * sm(.2, S.d - .2, T); open = .2 * k; cores(1 + .4 * k); lights(1 + .4 * k); mouth = k;
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f;
    both((n, s) => { M('pauldron_' + n, s * .22 * c.open * f, .34 * c.open * f, 0); R('pauldron_' + n, 0, 0, s * .14 * c.open * f); });
    orbs((n, s, hi) => { M(n, s * .5 * c.open * f, .3 * c.open * f, 0); Sc(n, 1 + .3 * c.open * f, 1 + .3 * c.open * f, 1 + .3 * c.open * f); });
    cores(1 + .2 * c.open * f); lights(1 + .3 * c.open * f);
    M('crown', 0, .28 * c.open * f, 0);
  }
  // the chest gear turns about its own axle; phases push it and the weak points out so they read as "open"
  R('chest_gear', 0, 0, spin + (c && S.loop ? u * W / 9 * 2 : 0));
  R('back_gear', 0, 0, -spin);
  M('chest_gear', 0, 0, -.24 * open); M('back_gear', 0, 0, .18 * open); M('weak_core_3', 0, 0, -.14 * open); both(n => M('knee_light_' + n, 0, 0, -.1 * open));
  R('crown', crown * .3, 0, 0); M('crown', 0, Math.abs(crown) * .45, 0);
  R('cape', cape, 0, 0);
  Sc('mouth', 1 - .25 * mouth, 1 + 1.6 * mouth, 1);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.46 * Math.max(0, lid) - .08 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 2.4, 1);
    M('brow_' + n, 0, -.09 * brow, 0); R('brow_' + n, 0, 0, s * .28 * brow);
    M('eye_pupil_' + n, look[0], look[1], 0);
  });
  // hips cancel the lean of the torso so the boots never slide into the floor
  if (state !== 'death' && P.body) both(n => R('leg_' + n, -P.body.r[0], 0, -P.body.r[2]));
  return P;
}
