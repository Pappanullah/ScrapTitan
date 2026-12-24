// Lasting condition per phase: wing joints light up and grow, gears and cores push out.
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
  const cores = k => { for (let i = 1; i <= 3; i++) Sc('weak_core_' + i, k, k, k); };
  const wings = (z, x, y) => both((n, s) => R('wing_' + n, x || 0, (y || 0) * s, z * s)); // +z lifts both tips
  const tail = (x, y) => { R('tail', x, y || 0, 0); R('tail_mount', x * .3, 0, 0); };
  // lid: 0 open .. 1 shut, negative = surprised. brow: positive = determined, negative = raised. mouth: 0 smile .. 1 wide
  let lid = 0, brow = 0, look = [0, 0], mouth = 0, open = 0, turns = Math.round(S.d * 1.25), gearSpin = 0;
  if (state === 'idle') { // slow breathing balloon, basket swinging late, lazy wing beats
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b * bo, 1 + .018 * b * bo, 1 + .006 * b * bo); M('body', 0, .28 * Math.sin(u * W - .5) * bo, 0);
    R(head, .02 * Math.sin(u * W - .9), .05 * Math.sin(u * W), 0);
    wings(.16 * Math.sin(u * W - .7)); tail(.1 * Math.sin(u * W - 1.3), .14 * Math.sin(u * W * 2 - .4));
    R('gondola', .025 * Math.sin(u * W - 1.6), 0, .03 * Math.sin(u * W - 2.0));
    lid = Math.max(bump(.3, .325, .36, u), bump(.74, .77, .81, u)); look = [.1 * Math.sin(u * W), .05 * Math.sin(u * W * 2)];
    mouth = .06 * (b * .5 + .5); gearSpin = .2 * Math.sin(u * W); cores(1 + .06 * Math.sin(u * W * 3));
  } else if (state === 'walk') { // hover swim: wings row, the tail pumps, the hull rolls
    const s1 = Math.sin(u * W * 2);
    M('body', 0, .45 * s1 * bo, 0); R('body', -.05 + .035 * Math.sin(u * W * 2 - 1), 0, .05 * Math.sin(u * W));
    R(head, .035 * Math.sin(u * W * 2 - .8));
    wings(.38 * Math.sin(u * W * 2 + .9), .14 * Math.cos(u * W * 2)); tail(.3 * Math.sin(u * W * 2 - 1.1), .12 * Math.sin(u * W));
    R('gondola', .07 * Math.sin(u * W * 2 - 2), 0, -.06 * Math.sin(u * W - 1.2));
    turns = 6; gearSpin = .6 * Math.sin(u * W - 1); mouth = .1;
  } else if (state === 'alert') {
    const j = bump(0, .24 * an, .5, T), h = bump(.24, .5, 1.3, T);
    Sc('body', 1 + .06 * j, 1 - .07 * j, 1); M(ROOT, 0, h * 1.1 * bo, 0); R(head, .1 * h * ov);
    wings(-.25 * j + .5 * h); tail(.3 * h); both(n => { Sc('eye_' + n, 1 + .18 * h, 1 + .18 * h, 1); });
    R('gondola', -.12 * bump(.35, .7, 1.3, T)); lid = -.5 * h; brow = -h; mouth = .55 * h; cores(1 + .3 * h);
  } else if (state === 'attack') { // gulp cannon: rear back, inflate, mouth opens wide, blast forward
    const wind = sm(0, 1.1 * Math.min(1.1, an), T) * (1 - sm(1.28, 1.42, T)), shot = sm(1.28, 1.42, T) * (1 - sm(1.8, 2.8, T));
    R('body', .17 * wind * an - .14 * shot * ov); M('body', 0, .5 * wind, .9 * wind - .8 * shot);
    Sc('body', 1 + .09 * wind - .04 * shot, 1 + .09 * wind - .05 * shot, 1 - .04 * wind + .08 * shot);
    R(head, .1 * wind - .05 * shot); wings(.55 * wind - .35 * shot, 0, .3 * wind); tail(-.35 * wind + .4 * shot);
    R('gondola', -.14 * wind + .2 * shot * ov);
    mouth = Math.max(.7 * wind, shot); lid = .35 * wind; brow = wind + .6 * shot; turns = 7; gearSpin = W * sm(0, 1.3, T);
    Sc('weak_core_1', 1 + .35 * wind, 1 + .35 * wind, 1 + .35 * wind);
  } else if (state === 'attack2') { // belly flop: float high, hang, drop, shock wave
    const up = sm(0, 1.1, T) * (1 - sm(1.3, 1.5, T)), slam = sm(1.3, 1.5, T) * (1 - sm(2.0, 3.0, T));
    M(ROOT, 0, 3.2 * up, 0); R('body', -.1 * up * an + .12 * slam); Sc('body', 1 - .03 * up + .13 * slam, 1 + .05 * up - .14 * slam * ov, 1 - .03 * up + .08 * slam);
    wings(.75 * up - .55 * slam); tail(.55 * up - .3 * slam); R('gondola', .06 * up);
    M('gondola', 0, .35 * slam, 0); turns = 8; gearSpin = W * 2 * sm(0, 1.5, T); brow = up; lid = .5 * slam; mouth = .5 * up + .2 * slam; cores(1 + .35 * up);
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 30) * Math.exp(-T * 6);
    M('body', j * .2, 0, k * .7); R('body', k * .12, 0, j * .07); R(head, k * .08 * ov, 0, 0); Sc('body', 1 + j * .08, 1 - j * .09, 1 + j * .05);
    wings(-.4 * k); tail(.35 * j); R('gondola', -.2 * j); lid = k; brow = -.7 * k; mouth = .5 * k; gearSpin = j; cores(1 + .4 * k);
  } else if (state === 'stun') {
    R('body', .04 * Math.cos(u * W), 0, .1 * Math.sin(u * W)); R(head, .05 * Math.sin(u * W), .07 * Math.cos(u * W), 0);
    wings(-.25 + .08 * Math.sin(u * W * 2)); R('gondola', 0, 0, -.1 * Math.sin(u * W - 1)); tail(-.2, .1 * Math.sin(u * W));
    lid = .55; look = [.14 * Math.cos(u * W * 2), .1 * Math.sin(u * W * 2)]; brow = -.5; mouth = .35; turns = 1;
  } else if (state === 'stunned') { // downed: sinks and tips, weak points swell
    const k = sm(0, .6, T) * (1 - sm(2.5, 3.2, T));
    M('body', 0, -.55 * k, 0); R('body', -.08 * k, 0, .16 * k); R(head, -.05 * k); wings(-.55 * k); tail(-.45 * k); R('gondola', 0, 0, -.14 * k);
    lid = .75 * k; brow = -.7 * k; mouth = .45 * k; turns = 1; cores(1 + (.35 + .12 * Math.sin(T * 8)) * k);
  } else if (state === 'death') { // swell, shake, then burst apart like a toy balloon
    const shake = bump(0, 1.0, 1.25, T), f = sm(1.2, 2.0, T), bnc = T > 2.0 ? Math.abs(Math.sin((T - 2) * 9)) * Math.exp(-(T - 2) * 5) : 0, fall = sm(1.2, 2.2, T);
    M('body', Math.sin(T * 47) * .18 * shake, -4.2 * fall + bnc * .7, 0); Sc('body', 1 + .15 * shake, 1 + .13 * shake, 1 + .1 * shake);
    R('body', -.12 * f, .2 * f, .14 * f);
    M(head, 0, 1.0 * bump(1.2, 1.55, 2.2, T), -1.0 * f); R(head, -.35 * f, .25 * f, 0);
    both((n, s) => { M('wing_' + n, s * 1.8 * f, -.6 * fall + bnc, -.4 * f); R('wing_' + n, .5 * f, 0, s * .9 * f); M('side_gear_' + n, s * 2.2 * f, 2.4 * bump(1.2, 1.7, 2.6, T) - 2.4 * sm(1.7, 2.4, T), .5 * f); });
    M('gondola', 0, .6 * f, -.8 * f); R('gondola', .12 * f, 0, -.16 * f);
    M('chimneys', .8 * f, 2.6 * bump(1.2, 1.7, 2.6, T) - .5 * f, 0); R('chimneys', 0, 0, -1.2 * f);
    M('tail', 0, -.5 * f, 1.4 * f); R('tail', -.5 * f, .4 * f, 0); M('chest_gear', 0, .3 * f, -1.3 * f);
    lid = sm(1.0, 1.6, T); brow = -sm(.2, 1.0, T); mouth = sm(.3, 1.2, T); gearSpin = W * 2 * sm(.3, 1.6, T); cores(1 + .5 * shake);
    const q = 1 - .99 * sm(3.0, 3.6, T); Sc(ROOT, q, q, q);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.1, T), v = Math.max(.01, k + bump(1.1, 1.35, 1.9, T) * .1 * ov);
    Sc(ROOT, v, v, v); lid = 1 - sm(1.1, 1.5, T); R(ROOT, 0, (1 - sm(.2, 1.2, T)) * W, 0);
    wings(.6 * bump(1.0, 1.4, 1.9, T)); turns = 5;
  } else if (state === 'victory') { // two proud bobs, a roll and a happy blow
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.5, 1.35, T)) + hop(sm(1.5, 2.35, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .35, .55, T) + bump(1.3, 1.45, 1.6, T) + bump(2.3, 2.5, 2.8, T);
    Sc('body', 1 + .07 * dip * an, 1 - .08 * dip * an, 1); M(ROOT, 0, h * 1.3 * bo, 0); R('body', 0, Math.sin(T * 4) * .15 * up, .12 * Math.sin(T * 6) * up);
    wings(.45 * Math.sin(T * 11) * up + .3 * up); tail(.35 * Math.sin(T * 9) * up); R('gondola', 0, 0, -.1 * Math.sin(T * 6 - 1) * up);
    lid = .45 * up; brow = -.6 * up; mouth = .7 * up; turns = 9; gearSpin = W * 2 * sm(.3, 2.6, T);
  } else if (state === 'taunt') { // signature gesture: a slow barrel nod and two tail slaps
    const k = sm(0, .5, T) * (1 - sm(1.9, 2.4, T)), slap = bump(1.1, 1.36, 1.6, T) + bump(1.65, 1.93, 2.15, T);
    R('body', .06 * k, .18 * Math.sin(T * 3) * k, .12 * Math.sin(T * 5) * k); R(head, .1 * Math.sin(T * 5) * k);
    wings(.3 * k); tail(.6 * slap - .1 * k); M('body', 0, -.3 * slap, 0); lid = .5 * k; brow = .3 * k; mouth = .45 * k; cores(1 + .18 * slap);
  } else if (state === 'entrance') { // sinks in from far above, settles heavily, then a long whale call
    const down = sm(0, 1.7, T), roar = bump(1.9, 2.4, 3.6, T), sh = Math.sin(T * 36) * roar;
    M(ROOT, 0, 9 * (1 - down) - .5 * bump(1.5, 1.85, 2.3, T), 0); R('body', -.2 * (1 - down) + .14 * roar); R(head, .1 * roar + sh * .012);
    Sc('body', 1 + .05 * roar, 1 + .06 * roar, 1); M('body', sh * .08, 0, 0);
    wings(.5 * Math.sin(T * 7) * (1 - down) + .35 * roar * ov); tail(.3 * roar + .05 * sh); R('gondola', .12 * Math.sin(T * 5) * (1 - sm(1.6, 3.2, T)));
    lid = 1 - sm(1.0, 1.5, T); brow = roar; mouth = roar; turns = 8; cores(1 + .4 * roar);
  } else { // phase2, phase3, enrage
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 34) * k;
    R('body', .12 * k, sh * .03, 0); Sc('body', 1 + .08 * k, 1 + .07 * k, 1); M('body', sh * .1, 0, 0); R(head, .08 * k);
    wings(.6 * k + .12 * sh); tail(.35 * sh); R('gondola', 0, 0, .1 * sh);
    lid = state === 'enrage' ? .35 * k : -.3 * k; brow = k; mouth = .8 * k; turns = state === 'enrage' ? 10 : 6; gearSpin = W * 2 * sm(.2, S.d - .2, T); open = .1 * k; cores(1 + .4 * k);
  }
  // lasting phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    open += c.open * f;
    both((n, s) => { const j = 1 + 1.0 * c.open * f; Sc('wing_joint_' + n, j, j, j); M('wing_joint_' + n, 0, 0, -.3 * c.open * f); M('side_gear_' + n, s * .45 * c.open * f, 0, 0); });
    const grow = 1 + .28 * Math.max(0, c.open - .55) * 2 * f; Sc('weak_core_1', grow, grow, grow);
  }
  // gears turn about their own axles; phases push the bow gear out so it reads as "open"
  R('chest_gear', 0, 0, gearSpin + (c && S.loop ? u * W / 10 * 2 : 0));
  both((n, s) => R('side_gear_' + n, gearSpin * s, 0, 0));
  M('chest_gear', 0, 0, -.25 * open); M('weak_core_1', 0, 0, -.25 * open);
  // propellers: whole turns over every clip, so loops are seamless
  const spin = u * W * turns;
  both((n, s) => R('wing_prop_' + n, 0, 0, spin * s)); R('tail_prop', 0, 0, spin); R('stern_prop', 0, 0, -spin);
  // face
  M('lower_jaw', 0, -.62 * mouth, -.1 * mouth); Sc('mouth_cavity', 1, 1 + .28 * mouth, 1); M('mouth_cavity', 0, -.26 * mouth, -.04 * mouth); M('inner_mouth', 0, -.2 * mouth, -.04 * mouth);
  both((n, s) => {
    M('eye_lid_' + n, 0, -.82 * Math.max(0, lid) - .1 * Math.min(0, lid), 0); Sc('eye_lid_' + n, 1, 1 + Math.max(0, lid) * 3.2, 1);
    M('brow_' + n, 0, -.14 * brow, 0); R('brow_' + n, 0, 0, s * .24 * brow);
    M('eye_pupil_' + n, look[0], look[1], 0);
  });
  return P;
}

