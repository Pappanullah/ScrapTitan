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
  // the torso sinks while legs and paws take the difference back, so the paws stay on the ground
  const crouch = c => { M('body', 0, -c, 0); both(n => { for (const l of ['front', 'hind']) { M(l + '_leg_' + n, 0, c * .5, 0); M(l + '_paw_' + n, 0, c * .5, 0); } }); M('tail_1', 0, c * .7, 0); };
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  // wing: raise is positive upwards on both sides; fan spreads the feathers
  const wings = (raise, sweep, fan) => both((n, s) => { R('wing_arm_' + n, 0, s * (sweep || 0), s * raise); R('wing_feathers_' + n, 0, 0, s * (fan || 0)); R('wing_tips_' + n, 0, 0, s * (fan || 0) * .6); });
  const tail = (x, y) => { R('tail_1', -x, y * .5, 0); R('tail_2', x * -.8, y * .7, 0); R('tail_bell', x * .6, y * .5, y * .9); R('bell_clapper', 0, 0, -y * 1.6); };
  const tick = x => { const n = Math.floor(x), f = sm(0, .28, x - n); return n + f; }; // clock hands move in steps
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = proud frown, negative = raised
  let lid = 0, brow = 0, look = [0, 0], open = 0, minute = 0, hour = 0, grin = 1, gape = 1, gearSpin = 0;
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .008 * b * bo, 1 + .02 * (b * .5 + .5) * bo, 1);
    M(head, 0, .1 * Math.sin(u * W - .9) * bo, 0); R(head, .02 * Math.sin(u * W - 1), .1 * Math.sin(u * W), .025 * Math.sin(u * W * 2 - .4));
    wings(.07 * Math.sin(u * W - .5) * bo, .05 * Math.sin(u * W), .04 * Math.sin(u * W - 1.3));
    tail(.05 * Math.sin(u * W * 2), .22 * Math.sin(u * W - .8));
    minute = -W / 60 * tick(T) * 0 + W * tick(T) / 4; hour = W * u * 0;
    gearSpin = W * tick(T * 2) / 24;
    lid = Math.max(bump(.3, .325, .36, u), bump(.76, .785, .82, u)); look = [.07 * Math.sin(u * W), .03 * Math.sin(u * W * 2)];
    cores(1 + .07 * Math.sin(u * W * 2));
  } else if (state === 'walk') { // slow proud prowl: diagonal pairs, head lags the body
    const step = Math.abs(Math.cos(u * W));
    both((n, s) => { for (const [l, off] of [['front', s > 0 ? Math.PI : 0], ['hind', s > 0 ? 0 : Math.PI]]) { const ph = u * W + off, sw = Math.sin(ph), lift = Math.max(0, Math.cos(ph));
      R(l + '_leg_' + n, .24 * sw); M(l + '_leg_' + n, 0, .5 * lift, 0); R(l + '_paw_' + n, -.24 * sw + .2 * lift); } });
    M('body', Math.sin(u * W) * .18, (step - .7) * .3 * bo, 0); both(n => { M('front_leg_' + n, 0, .21 * bo * (1 - step), 0); M('hind_leg_' + n, 0, .21 * bo * (1 - step), 0); }); R('body', 0, Math.sin(u * W) * .045, -Math.sin(u * W) * .035);
    M(head, 0, .18 * Math.abs(Math.sin(u * W - .7)), 0); R(head, .03, -Math.sin(u * W - .5) * .08, Math.sin(u * W - .5) * .05);
    wings(.1 * Math.sin(u * W * 2 - 1.2) * bo, .08, .05 * Math.sin(u * W * 2 - 2));
    tail(.08 * Math.sin(u * W * 2 - 1), .34 * Math.sin(u * W - 1.2));
    minute = W * tick(T / S.d * 8) / 8; gearSpin = W * u;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    crouch(j * .5 * an); M(ROOT, 0, h * .8 * bo, 0); M(head, 0, .4 * h * ov, 0); R(head, .1 * h);
    wings(.55 * h * ov, -.1 * h, .25 * h); tail(.5 * h, .2 * h);
    both(n => Sc('eye_' + n, 1 + .2 * h, 1 + .2 * h, 1));
    minute = W * 2 * sm(.2, .9, T); lid = -.5 * h; brow = -h; grin = 1 - .45 * h; gape = 1 + .8 * h; cores(1 + .3 * h);
  } else if (state === 'attack') { // chime beam: hands race, chest core charges, then fires
    const wind = sm(0, 1.05 * Math.min(1.1, an), T) * (1 - sm(1.3, 1.42, T)), shot = sm(1.3, 1.45, T) * (1 - sm(1.8, 2.8, T));
    crouch(.75 * wind); R('body', .1 * wind * an - .07 * shot * ov, 0, 0); M('body', 0, 0, .5 * wind - .6 * shot * ov);
    R(head, .14 * wind - .2 * shot, 0, 0); M(head, 0, 0, .25 * wind - .45 * shot);
    wings(.45 * wind - .35 * shot * ov, .18 * wind - .25 * shot, .15 * shot); tail(.4 * wind, .15 * Math.sin(T * 14) * wind);
    Sc('weak_core_1', 1 + .45 * wind, 1 + .45 * wind, 1 + .45 * wind); Sc('chest_gear', 1 + .14 * wind, 1 + .14 * wind, 1);
    gearSpin = W * 2 * sm(0, 1.35, T); minute = W * 5 * sm(0, 1.3, T * 1); hour = W * sm(0, 1.3, T);
    lid = .34 * wind; brow = Math.max(wind, shot); grin = 1 + .1 * shot; gape = 1 - .5 * wind + .7 * shot;
  } else if (state === 'attack2') { // midnight stomp: rear up on the haunches, slam both paws
    const up = sm(.1, 1.1, T) * (1 - sm(1.25, 1.45, T)), slam = sm(1.25, 1.45, T) * (1 - sm(1.95, 3.0, T));
    crouch(.3 * bump(0, .25, .6, T) * an + .9 * slam);
    R('body', .5 * up - .12 * slam * ov, 0, 0); M('body', 0, .5 * up, 0);
    both((n, s) => { R('front_leg_' + n, -.75 * up, 0, s * .12 * up); R('front_paw_' + n, .5 * up); R('hind_leg_' + n, -.5 * up); });
    R(head, -.3 * up - .12 * slam, 0, 0); wings(.7 * up - .5 * slam * ov, 0, .25 * up); tail(.5 * up, 0);
    minute = W * 2 * sm(0, 1.45, T); gearSpin = W * 3 * sm(0, 2.0, T); cores(1 + .3 * up);
    lid = .3 * slam; brow = up + slam; gape = 1 + .7 * up - .6 * slam; open = .3 * up;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    M('body', j * .14, 0, k * .5); R('body', k * .09, 0, j * .05); Sc('body', 1 + j * .05, 1 - j * .06, 1 + j * .05);
    R(head, k * .22 * ov, 0, j * .16); Sc(head, 1 + j * .06, 1 - j * .07, 1);
    wings(.4 * k + .2 * j, 0, .2 * j); tail(.5 * k, .5 * j);
    lid = k; brow = -.7 * k; grin = 1 - .5 * k; gape = 1 - .5 * k; minute = -W * .5 * k; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R(head, .08 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .02 * Math.cos(u * W), 0, .05 * Math.sin(u * W));
    wings(-.3 + .08 * Math.sin(u * W * 2), 0, -.12); tail(.05, .12 * Math.sin(u * W));
    minute = W * u; hour = -W * u; lid = .55; look = [.11 * Math.cos(u * W * 2), .09 * Math.sin(u * W * 2)]; brow = -.5; grin = .7;
  } else if (state === 'stunned') { // downed: lies on its belly, weak points swell so players know to strike
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    crouch(1.45 * k); R(head, -.22 * k, 0, .18 * Math.sin(T * 3) * k); M(head, 0, -.3 * k, -.2 * k);
    wings(-.75 * k, -.1 * k, -.2 * k); tail(.08 * k, .1 * Math.sin(T * 3) * k);
    minute = -W * sm(0, 2.8, T); lid = .72 * k; brow = -.7 * k; grin = 1 - .4 * k; gape = 1 - .4 * k; cores(1 + (.4 + .14 * Math.sin(T * 8)) * k); open = .3 * k;
  } else if (state === 'death') { // wind down, shake, then the clockwork pops apart like a toy
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0;
    M('body', Math.sin(T * 47) * .16 * shake, -2.4 * f + bnc * .6, 0); Sc('body', 1 + .1 * shake, 1 + .09 * shake, 1 + .08 * shake);
    M(head, 0, 1.6 * bump(1.2, 1.55, 2.3, T) - .6 * f, -.8 * f); R(head, -.25 * f, .3 * f, .35 * f);
    both((n, s) => { M('wing_arm_' + n, s * 2.6 * f, 2.2 * bump(1.2, 1.55, 2.3, T) - 2.6 * sm(1.6, 2.3, T) + bnc, .8 * f); R('wing_arm_' + n, 0, 0, -s * .9 * f);
      for (const l of ['front', 'hind']) { M(l + '_leg_' + n, s * 1.1 * f, 2.0 * f - bnc * .5, 0); R(l + '_leg_' + n, 0, 0, s * .7 * f); }
      M('pipe_' + n, s * .8 * f, 1.5 * bump(1.2, 1.5, 2.2, T), 0); R('pipe_' + n, 0, 0, -s * 1.3 * f); M('head_knob_' + n, s * 1.6 * f, 0, 0); });
    tail(-.7 * f, .5 * shake); lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); gape = 1 + .6 * shake; minute = W * 6 * sm(0, 1.6, T); hour = W * 2 * sm(0, 1.6, T); gearSpin = W * 2 * sm(.3, 1.6, T); cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0);
    wings(.9 * bump(.9, 1.35, 2.0, T), 0, .25 * bump(1.0, 1.4, 1.9, T)); minute = -W * 3 * (1 - sm(.2, 1.6, T));
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    crouch(.6 * dip * an); M(ROOT, 0, h * 1.1 * bo, 0); R(head, .1 * up, 0, .16 * Math.sin(T * 6) * up);
    wings(.45 * up + .35 * Math.sin(T * 12) * up, 0, .2 * up); tail(.6 * up, .7 * Math.sin(T * 9) * up);
    minute = W * 4 * sm(.3, 2.6, T); gearSpin = W * 3 * sm(.3, 2.6, T); lid = .42 * up; brow = -.6 * up; gape = 1 + .7 * up; grin = 1 + .12 * up;
  } else if (state === 'taunt') { // signature gesture: lift a paw and ring the tail bell
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), ring = Math.sin(T * 13) * sm(.7, 1.0, T) * (1 - sm(2.0, 2.4, T));
    R('front_leg_R', -.95 * k, 0, .12 * k); R('front_paw_R', .7 * k + .15 * ring); R('body', .05 * k); R(head, .04 * k, -.16 * k, .1 * k);
    wings(.2 * k, 0, .12 * k); R('tail_1', .9 * k, 0, 0); R('tail_2', .5 * k, 0, 0); R('tail_bell', -.5 * k, 0, .6 * ring); R('bell_clapper', 0, 0, -1.0 * ring);
    minute = W * sm(.5, 2.0, T); hour = W / 12 * sm(1.7, 1.9, T) * (1 - sm(2.0, 2.4, T)); lid = .4 * k; grin = 1 + .12 * k; cores(1 + .15 * Math.abs(ring));
  } else if (state === 'entrance') { // wakes up: lying asleep, winds up, spreads wings, chimes
    const rise = sm(.3, 1.7, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 40) * roar;
    crouch(1.5 * (1 - rise)); R(head, -.3 * (1 - rise) + .18 * roar + sh * .02, 0, 0); M(head, 0, -.4 * (1 - rise) + .3 * roar, 0);
    wings(-.8 * (1 - rise) + .7 * roar * ov, 0, -.2 * (1 - rise) + .28 * roar + .05 * sh); tail(.4 * roar, .3 * sh);
    M('body', sh * .06, 0, 0); lid = 1 - sm(1.2, 1.7, T); brow = roar; gape = 1 + .9 * roar; minute = W * 4 * sm(.2, 1.9, T); gearSpin = W * 2 * sm(.3, 2.0, T); cores(1 + .4 * roar);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 36) * k;
    crouch(.5 * bump(0, .4, .9, T)); R('body', .08 * k, sh * .03, 0); R(head, .12 * k, sh * .06, 0); M(head, 0, .25 * k, 0);
    wings(.65 * k + .08 * sh, 0, .28 * k); tail(.4 * k, .4 * sh);
    lid = state === 'enrage' ? .38 * k : -.3 * k; brow = k; gape = 1 + .7 * k; minute = W * 4 * sm(.2, S.d - .2, T); hour = -W * 2 * sm(.2, S.d - .2, T); gearSpin = W * 2 * sm(.2, S.d - .2, T); open = .2 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), o = c.open * f, full = sm(.6, 1, o);
    open += o;
    // phase 2: pipes rise and the wings open; phase 3: the clock face turns into the glowing rage face
    both((n, s) => { M('pipe_' + n, s * .12 * o, .35 * o, 0); R('wing_arm_' + n, 0, 0, s * .16 * o); R('wing_feathers_' + n, 0, 0, s * .1 * o); Sc('wing_feathers_' + n, 1 + .1 * o, 1 + .1 * o, 1); Sc('head_knob_' + n, 1 + .18 * o, 1 + .18 * o, 1); });
    M('clock_face_rage', 0, 0, -.21 * full);
    if (S.loop && full > 0) both((n, s) => R('wing_arm_' + n, 0, 0, s * .12 * full * Math.sin(u * W * 5)));
    if (S.loop) gearSpin += u * W * (o > .8 ? 2 : 1);
  }
  R('hand_minute', 0, 0, minute); R('hand_hour', 0, 0, hour);
  R('chest_gear', 0, 0, gearSpin);
  both((n, s) => { R('wing_gear_' + n, 0, 0, s * gearSpin); R('front_gear_' + n, gearSpin, 0, 0); R('hind_gear_' + n, -gearSpin, 0, 0); R('head_knob_' + n, 0, 0, -s * gearSpin); });
  // the weak points push out so they read as "open"
  M('weak_core_1', 0, 0, -.22 * open); M('chest_gear', 0, 0, -.08 * open); M('weak_core_2', 0, .1 * open, .14 * open); M('weak_core_3', 0, 0, -.18 * open);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.52 * Math.max(0, lid) - .08 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 3.0, 1);
    M('brow_' + n, 0, -.1 * brow, 0); R('brow_' + n, 0, 0, s * .26 * brow);
    M('eye_pupil_' + n, look[0], look[1], 0);
  });
  Sc('mouth', grin, gape, 1);
  // a torso that pitches forwards lifts the front legs by the same amount
  if (state !== 'death' && P.body && P.body.r[0] < 0) both(n => M('front_leg_' + n, 0, -P.body.r[0] * 4.6, 0));
  // hind hips cancel the lean of the torso so the back paws never slide into the floor
  if (state !== 'death' && P.body) both(n => { R('hind_leg_' + n, -P.body.r[0], 0, -P.body.r[2]); if (state !== 'attack2') R('front_leg_' + n, -P.body.r[0], 0, -P.body.r[2]); });
  return P;
}

