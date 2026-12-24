
/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const ROOT = 'Titan13_LavaSchmelzer';
const STATES = {
  idle: { d: 4.8, loop: 1, w: 0, a: 4.8, r: 0 }, walk: { d: 3.0, loop: 1, w: 0, a: 3.0, r: 0 },
  alert: { d: 1.5, w: .3, a: .4, r: .8 }, attack: { d: 2.8, w: 1.1, a: .3, r: 1.4 }, attack2: { d: 2.7, w: 1.0, a: .5, r: 1.2 },
  hit: { d: .8, w: .08, a: .22, r: .5 }, stun: { d: 2.4, loop: 1, w: 0, a: 2.4, r: 0 }, stunned: { d: 3.4, w: .6, a: 2.0, r: .8 },
  death: { d: 3.6, w: 1.1, a: 1.4, r: 1.1 }, respawn: { d: 2.0, w: .25, a: 1.1, r: .65 }, victory: { d: 3.0, w: .45, a: 1.9, r: .65 },
  taunt: { d: 2.4, w: .45, a: 1.4, r: .55 }, entrance: { d: 4.0, w: 1.2, a: 1.7, r: 1.1 }, phase2: { d: 2.2, w: .5, a: .8, r: .9 },
  phase3: { d: 2.5, w: .6, a: .9, r: 1.0 }, enrage: { d: 2.4, w: .5, a: 1.4, r: .5 },
  damage1: { d: 1.2, w: .1, a: .6, r: .5 }, damage2: { d: 1.3, w: .1, a: .7, r: .5 }, damage3: { d: 1.4, w: .1, a: .8, r: .5 },
  damage4: { d: 1.5, w: .1, a: .8, r: .6 }, damage5: { d: 2.8, w: .4, a: 1.6, r: .8, hold: 1 }
};
// Lasting condition per damage state and phase: which armour is gone and how far the doors stand open.
const CONDITION = { damage1: { off: [1], hatch: 0 }, damage2: { off: [1, 4], hatch: 0 }, damage3: { off: [1, 4, 5, 8], hatch: .35 },
  damage4: { off: [1, 4, 5, 8, 2, 7], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [3, 6, 7], hatch: 1 } };
const REST = {}; // armour pivot heights, filled by build, so a dropped plate can reach the floor
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const Mv = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  let lid = 0, wide = 0, look = [0, 0], jaw = 0, core = 0, gears = 0, fire = 0, door = 0;
  // legs hang from the body, so every body move is undone on the legs to keep the feet planted
  const crouch = c => { Mv('body', 0, -c, 0); both(n => { Mv('leg_' + n, 0, c, 0); R('knee_joint_' + n, -c * .05); R('foot_' + n, c * .05); }); };
  const lean = (x, z) => { R('body', x, 0, z || 0); both(n => R('leg_' + n, -x, 0, -(z || 0))); };
  const arms = (x, out, bend, hand) => both((n, s) => { R('arm_' + n, x, 0, s * out); R('forearm_' + n, bend || 0); R('hand_' + n, hand || 0); });
  if (state === 'idle') {
    const b = Math.sin(u * W * 2);
    Sc('body', 1 + .008 * b, 1 + .014 * b * bo, 1 + .008 * b); R('head', .03 * Math.sin(u * W * 2 - .9), .2 * Math.sin(u * W), .02 * Math.sin(u * W - .5));
    both((n, s) => { R('arm_' + n, .05 * Math.sin(u * W * 2 - .7), 0, s * (.03 + .025 * b)); R('forearm_' + n, .06 * Math.sin(u * W * 2 - 1.3)); R('hand_' + n, .08 * Math.sin(u * W * 2 - 2)); });
    lid = Math.max(bump(.22, .24, .27, u), bump(.71, .73, .76, u)); look = [.16 * Math.sin(u * W), .08 * Math.sin(u * W * 3)];
    core = .06 * Math.sin(u * W * 2); gears = u * W; fire = u * W * 9; jaw = .02 * (1 + b); R('hat_brim', .015 * Math.sin(u * W * 2 - 1.6), 0, .015 * Math.sin(u * W - 1.6));
  } else if (state === 'walk') { // slow heavy gait: the weight moves over the standing foot, then drops
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), lift = Math.max(0, Math.sin(ph));
      Mv('leg_' + n, 0, 2.1 * lift, -1.6 * Math.cos(ph)); R('leg_' + n, .3 * lift); R('foot_' + n, -.3 * lift);
      R('arm_' + n, -.55 * Math.cos(ph), 0, s * .12); R('forearm_' + n, .25 + .2 * Math.sin(ph - .9)); R('hand_' + n, .1 * Math.sin(ph - 1.6)); });
    const step = Math.abs(Math.sin(u * W));
    crouch((1 - step) * .9 * bo); Mv('body', -Math.sin(u * W) * 1.0, 0, 0); lean(-.07, Math.sin(u * W) * .09);
    R('head', .02 - .05 * (1 - step), Math.sin(u * W - .6) * .08, -Math.sin(u * W - .6) * .03); R('hat_brim', -.05 * (1 - step), 0, 0);
    gears = u * W * 2; fire = u * W * 6; jaw = .06 * (1 - step);
  } else if (state === 'alert') {
    const j = bump(0, .22 * an, .55, T), h = bump(.22, .5, 1.4, T);
    crouch(j * an); Mv(ROOT, 0, h * 1.2 * bo, 0); R('head', .2 * h * ov); arms(-.1 * h, .35 * h, .25 * h, -.3 * h);
    wide = .28 * h; jaw = .35 * h; look = [0, .1 * h]; core = .3 * h; fire = T * 14; Mv('hat_brim', 0, .8 * bump(.3, .55, .9, T) * ov, 0);
  } else if (state === 'attack') { // two fist slam: both arms high, then into the ground
    const wind = sm(0, 1.05, T) * (1 - sm(1.1, 1.3, T)), slam = sm(1.1, 1.32, T) * (1 - sm(1.7, 2.8, T));
    arms(2.5 * wind * an + .7 * slam, .7 * wind + .05 * slam, .35 * wind - .2 * slam, .2 * wind);
    lean(.24 * wind * an - .55 * slam * ov); R('head', -.05 * wind + .3 * slam); crouch(.5 * wind + 2.6 * slam);
    Mv('body', Math.sin(T * 42) * .09 * wind, 0, 0); lid = .5 * (wind + slam); jaw = .1 * wind + .4 * slam; core = .5 * wind; fire = T * 18; gears = sm(0, 1.3, T) * W * 2; door = .5 * slam;
  } else if (state === 'attack2') { // wind the whole torso and sweep the right fist, the chimney lobs lava
    const wind = sm(0, .95, T) * (1 - sm(.95, 1.2, T)), sw = sm(.95, 1.35, T) * (1 - sm(1.75, 2.7, T));
    R('body', 0, -.6 * wind * an + .75 * sw * ov, 0); both((n) => R('leg_' + n, 0, .6 * wind * an - .75 * sw * ov, 0));
    R('head', .18 * wind - .15 * sw, .4 * wind - .45 * sw, 0);
    R('arm_R', -.5 * wind + 1.5 * sw, -.4 * wind + .5 * sw, 1.15 * wind * an + .7 * sw); R('forearm_R', .7 * wind + .1 * sw); R('arm_L', .4 * sw, 0, -.5 * wind - .2 * sw); R('forearm_L', .5 * wind);
    crouch(.8 * wind + .4 * sw); Sc('chimney_pot', 1 + .18 * wind, 1 - .14 * wind + .2 * bump(1.0, 1.12, 1.45, T), 1 + .18 * wind); lid = .4 * (wind + sw); jaw = .3 * sw; core = .3 * wind; fire = T * 16;
  } else if (state === 'hit') {
    const k = bump(0, .1, .8, T), j = Math.sin(T * 30) * Math.exp(-T * 5.5);
    Mv('body', j * .3, 0, k * .9); both(n => Mv('leg_' + n, -j * .3, 0, -k * .9)); lean(k * .14, j * .05); R('head', k * .28 * ov, 0, j * .14);
    Sc('body', 1 + .05 * j, 1 - .05 * j, 1 + .05 * j); arms(-.2 * k, .3 * k, .2 * k); lid = k; jaw = .45 * k; core = .45 * k; fire = T * 20; Mv('hat_brim', 0, 1.0 * bump(.04, .2, .5, T), 0); R('hat_brim', .2 * j, 0, .2 * j);
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); lean(.04 * Math.cos(u * W), .05 * Math.sin(u * W)); arms(.08 * Math.sin(u * W), .1, .1);
    lid = .55; jaw = .22; look = [.18 * Math.cos(u * W * 2), .12 * Math.sin(u * W * 2)]; R('hat_brim', .1 * Math.sin(u * W * 2), 0, .1 * Math.cos(u * W * 2)); gears = u * W; fire = u * W * 3;
  } else if (state === 'stunned') { // sags, doors swing open: the chest core is exposed
    const k = sm(0, .6, T) * (1 - sm(2.6, 3.4, T));
    crouch(1.7 * k); lean(-.2 * k); R('head', -.3 * k, 0, .18 * Math.sin(T * 2.6) * k); arms(.25 * k, .05 * k, .15 * k, -.4 * k);
    lid = .65 * k; jaw = .4 * k; door = k; core = .25 * Math.sin(T * 8) * k; fire = T * 4;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .8, 1.1, T), fall = sm(1.1, 1.9, T), after = Math.max(0, T - 1.9), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.9 ? 1 : 0);
    const down = state === 'death' ? 1 : .55;
    Mv('body', Math.sin(T * 47) * .3 * shake, -5.0 * fall * down + bnc * .9, 0); Sc('body', 1 + .06 * shake, 1 + .06 * shake, 1 + .06 * shake);
    both((n, s) => { Mv('leg_' + n, s * 1.2 * fall * down, 3.9 * fall * down, -1.2 * fall * down); R('leg_' + n, 1.45 * fall * down, 0, s * .25 * fall); R('knee_joint_' + n, -.2 * fall * down);
      R('arm_' + n, .35 * fall, 0, s * .5 * fall * down); R('forearm_' + n, .7 * fall); });
    R('head', -.35 * fall, .3 * fall, .3 * fall); Mv('head', 0, 1.1 * bnc, 0);
    if (state === 'death') { const pop = sm(1.1, 2.0, T); Mv('hat_brim', 4.5 * pop, bump(1.1, 1.5, 2.3, T) * 3 - 6 * sm(1.5, 2.3, T), 1.5 * pop); R('hat_brim', 0, 0, -2.4 * pop); }
    lid = sm(1.0, 1.6, T); jaw = .5 * fall; door = fall; core = .5 * shake; fire = T * 30; gears = sm(0, 1.8, T) * 9;
  } else if (state === 'respawn') {
    const k = sm(.25, 1.1, T), pop = bump(1.1, 1.35, 1.9, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.1, 1.5, T); core = bump(1.1, 1.4, 1.9, T) * .4; fire = T * 12; gears = T * 3;
  } else if (state === 'victory') {
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.45, 1.3, T)) + hop(sm(1.45, 2.3, T)), up = sm(0, .5, T) * (1 - sm(2.4, 3.0, T)), dip = bump(0, .32, .52, T) + bump(1.25, 1.4, 1.55, T) + bump(2.25, 2.45, 2.8, T);
    crouch(1.0 * dip * an); Mv(ROOT, 0, h * 1.8 * bo, 0); arms(2.4 * up, .35 * up, .4 * up + .25 * Math.sin(T * 12) * up); R('head', .1 * up, 0, .12 * Math.sin(T * 6) * up);
    R('body', 0, .08 * Math.sin(T * 6) * up, 0); jaw = .45 * up; lid = .15 * up; Mv('hat_brim', 0, h * .7 * ov, 0); R('hat_brim', 0, T * 3 * up, 0); core = .2 * up; fire = T * 14; gears = T * 4;
  } else if (state === 'taunt') { // drums its furnace
    const k = sm(0, .45, T) * (1 - sm(1.85, 2.4, T));
    both((n, s) => { const d = Math.max(0, Math.sin(T * 10 + (s > 0 ? Math.PI : 0))); R('arm_' + n, (.85 + .25 * d) * k, -s * .55 * k, s * .1 * k); R('forearm_' + n, (.8 - .35 * d) * k, -s * .35 * k, 0); });
    lean(.08 * k); R('head', .15 * k, .1 * Math.sin(T * 5) * k); lid = .25 * k; jaw = .25 * k * Math.abs(Math.sin(T * 10)); core = .25 * k; fire = T * 12;
  } else if (state === 'entrance') {
    const rise = sm(0, 1.6, T), roar = bump(1.9, 2.4, 3.7, T), sh = Math.sin(T * 38) * roar;
    crouch(2.4 * (1 - rise)); lean(-.25 * (1 - rise) + .12 * roar); R('head', -.35 * (1 - rise) + .28 * roar + sh * .02); arms(.2 * roar, .9 * roar * ov, .6 * roar, -.4 * roar);
    Mv('body', sh * .1, 0, 0); lid = 1 - sm(1.0, 1.5, T); jaw = .55 * roar; door = .9 * roar; core = .4 * roar; fire = T * (8 + 14 * roar); gears = sm(1.0, 3.8, T) * 12;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .8, S.d, T), sh = Math.sin(T * 34) * k;
    crouch(.8 * bump(0, .4, .9, T)); lean(.1 * k); R('body', 0, sh * .03, 0); R('head', .22 * k, sh * .06, 0); arms(.3 * k, .7 * k, .5 * k);
    both((n, s) => R('exhaust_pipe_' + n, 0, 0, s * .18 * sh)); lid = .45 * k; jaw = .5 * k; core = .35 * Math.abs(sh); fire = T * 24; gears = T * (state === 'enrage' ? 9 : 4);
    Mv('hat_brim', 0, Math.abs(sh) * .5, 0);
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .14, S.d, T), j = Math.sin(T * 26) * Math.exp(-T * 4) * lv * .4;
    lean(k * .04 * lv, j * .04); R('head', k * .1 * lv, 0, j * .08); Mv('body', j * .2, 0, 0); arms(-.05 * lv * k, .08 * lv * k); lid = .15 * lv * k; jaw = .1 * lv * k; core = .12 * lv * k; fire = T * 12;
  }
  // lasting damage / phase condition, faded in during the state that causes it
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T);
    for (const i of c.off) { const n = 'armor_plate_' + i, side = i % 2 ? -1 : 1, shrink = 1 - .999 * sm(.75, 1, f);
      Mv(n, side * (i > 6 ? 2.6 : 2.0) * f, bump(0, .25, .6, f) * 1.5 - Math.max(0, (REST[i] || 8) - 2.2) * f * f, -(i === 8 || i === 6 || i === 4 ? -1.2 : 2.6) * f); R(n, 1.9 * f, side * 1.1 * f, side * .8 * f); Sc(n, shrink, shrink, shrink); }
    door = Math.max(door, c.hatch * f);
    // the more plates are gone, the more it sags
    const w = Math.min(1, c.off.length / 7) * f;
    lean(-.09 * w, .03 * w); R('head', -.12 * w, 0, -.12 * w); R('arm_R', 0, 0, -.04 * w); R('hand_R', -.5 * w, 0, .2 * w); R('forearm_R', -.2 * w); lid += .35 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.9, 3.6, T); Sc(ROOT, f, f, f); }
  R('hatch_door_L', 0, 1.9 * door); R('hatch_door_R', 0, -1.9 * door);
  R('core_gear_front', 0, 0, gears); R('back_core_ring', 0, 0, -gears); R('chest_gear', 0, 0, gears * 2); both((n, s) => R('inner_gears_' + n, 0, 0, 0));
  R('jaw', -jaw * .55);
  const shut = Math.max(.12, 1 - Math.min(1, Math.max(0, lid))) * (1 + wide);
  both(n => { Sc('eye_' + n, 1 + wide, shut, 1); Mv('eye_iris_' + n, look[0], look[1], 0); });
  for (const i of [1, 2, 3]) Sc('weak_core_' + i, 1 + core, 1 + core, 1 + core * .4);
  Sc('furnace_fire', 1, 1 + .1 * Math.sin(fire) + Math.max(0, core) * .2, 1);
  return P;
}
