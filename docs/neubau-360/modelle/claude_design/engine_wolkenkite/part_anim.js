
/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const ROOT = 'Titan17_WolkenKite';
const STATES = {
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 2.4, loop: 1, w: 0, a: 2.4, r: 0 },
  alert: { d: 1.3, w: .25, a: .35, r: .7 }, attack: { d: 2.3, w: .9, a: .25, r: 1.15 }, attack2: { d: 2.5, w: .8, a: .7, r: 1.0 },
  hit: { d: .7, w: .08, a: .2, r: .42 }, stun: { d: 2.0, loop: 1, w: 0, a: 2.0, r: 0 }, stunned: { d: 3.0, w: .5, a: 1.8, r: .7 },
  death: { d: 3.2, w: 1.0, a: 1.2, r: 1.0 }, respawn: { d: 1.8, w: .2, a: 1.0, r: .6 }, victory: { d: 2.8, w: .4, a: 1.8, r: .6 },
  taunt: { d: 2.2, w: .4, a: 1.3, r: .5 }, entrance: { d: 3.6, w: 1.0, a: 1.6, r: 1.0 }, phase2: { d: 2.0, w: .5, a: .7, r: .8 },
  phase3: { d: 2.3, w: .6, a: .8, r: .9 }, enrage: { d: 2.2, w: .5, a: 1.2, r: .5 },
  damage1: { d: 1.2, w: .1, a: .6, r: .5 }, damage2: { d: 1.3, w: .1, a: .7, r: .5 }, damage3: { d: 1.4, w: .1, a: .8, r: .5 },
  damage4: { d: 1.5, w: .1, a: .8, r: .6 }, damage5: { d: 2.6, w: .4, a: 1.4, r: .8, hold: 1 }
};
// Lasting condition per damage state and phase: which armour is gone and how far the hatch stands open.
const CONDITION = { damage1: { off: [7], hatch: 0 }, damage2: { off: [7, 8], hatch: 0 }, damage3: { off: [7, 8, 2, 6], hatch: .3 },
  damage4: { off: [7, 8, 2, 6, 3, 5], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [1, 4, 8], hatch: 1 } };
// rest heights of the armour pivots, so a dropped plate can fall to the floor (filled by build)
const REST = {};
const RIBBONS = ['ribbon_orange', 'ribbon_blue', 'ribbon_green', 'ribbon_pink', 'tail_string'];
const FLAGS = ['flag_pink', 'flag_orange', 'flag_red', 'flag_green', 'bell_1', 'bell_2'];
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
  let prop = 0, wheel = 0, lid = 0, wide = 0, look = [0, 0], glow = 0, flap = .1, phase = T * 3, trail = 0;
  const squash = k => { Sc('body', 1 + .06 * k, 1 - .08 * k, 1 + .06 * k); };
  const dangle = k => both(n => { R('leg_' + n, k); R('foot_' + n, -k * .5); });
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Mv('body', 0, .45 * b * bo, 0); R('kite_cross', .02 * Math.sin(u * W - 1.2), 0, .03 * Math.sin(u * W - .6));
    R('head', .03 * Math.sin(u * W - .9), .16 * Math.sin(u * W), 0); dangle(.1 * Math.sin(u * W - .8));
    both((n, s) => R('arm_' + n, 0, 0, s * .025 * Math.sin(u * W - 1)));
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.14 * Math.sin(u * W), .07 * Math.sin(u * W * 2)];
    prop = u * W * 6; flap = .12; phase = u * W * 2; glow = .04 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // heavy hover-stomp: two slow steps with a dip on each
    const step = Math.abs(Math.sin(u * W));
    Mv('body', Math.sin(u * W) * .7, step * .9 * bo - .3, 0); R('body', -.08, Math.sin(u * W) * .08, -Math.sin(u * W) * .045);
    R('head', .06 - .03 * step, -Math.sin(u * W - .5) * .09, 0); R('kite_cross', -.03, 0, Math.sin(u * W - .8) * .05);
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0); R('leg_' + n, .45 * Math.sin(ph)); Mv('leg_' + n, 0, .7 * Math.max(0, Math.cos(ph)), 0); R('foot_' + n, -.3 * Math.sin(ph - .5)); R('arm_' + n, 0, .1 * Math.sin(ph), 0); });
    wheel = u * W * 3; prop = u * W * 9; flap = .24; phase = u * W * 3; trail = .25;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); Mv('body', 0, h * 1.8 * bo - j * .5, 0); R('head', -.2 * h * ov); R('kite_cross', .08 * h);
    both((n, s) => R('arm_' + n, 0, 0, s * .22 * h)); wide = .3 * h; lid = -.6 * h; prop = sm(0, 1.3, T) * W * 8; flap = .1 + .3 * h; phase = T * 9;
  } else if (state === 'attack') { // rear back and rise, then slam down and forward
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.05, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.45, 2.3, T));
    Mv('body', Math.sin(T * 40) * .12 * wind, 2.6 * wind * an - 4.2 * slam, 1.6 * wind - 2.6 * slam);
    R('body', .3 * wind * an - .42 * slam * ov); R('head', -.12 * wind + .2 * slam); squash(-.6 * wind + 1.2 * bump(1.1, 1.2, 1.6, T));
    both((n, s) => R('arm_' + n, 0, -s * .5 * wind + s * .65 * slam, s * .2 * wind)); dangle(-.5 * wind + .7 * slam);
    glow = .35 * wind; lid = .5 * (wind + slam); prop = sm(0, 1.2, T) * W * 14; flap = .15 + .35 * slam; phase = T * 10; trail = .5 * slam;
  } else if (state === 'attack2') { // saw spin: the whole kite whirls once, a very different shape from the slam
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.0, T)), turn = sm(.8, 1.7, T), out = bump(.8, 1.2, 1.9, T);
    R('body', 0, 0, -.55 * wind * an + W * turn); Mv('body', 0, -1.0 * wind + 1.5 * out, -2.2 * out);
    R('head', 0, .3 * wind, 0); both((n, s) => { R('arm_' + n, 0, 0, s * .15 * out); Sc('prop_' + n, 1 + .35 * out, 1 + .35 * out, 1); });
    glow = .25 * wind; lid = .4 * (wind + out); prop = sm(0, 2.0, T) * W * 12; flap = .15 + .3 * out; phase = T * 12;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    Mv('body', j * .35, 0, k * 1.3); R('body', k * .16, 0, j * .07); R('head', k * .26 * ov, 0, j * .14); R('kite_cross', k * .1, 0, -j * .1);
    squash(j * .9); lid = k; dangle(.4 * k); prop = T * 6; flap = .1 + .3 * k; phase = T * 14;
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .22 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); Mv('body', 0, -.5 + .2 * Math.sin(u * W * 2), 0);
    lid = .5; look = [.14 * Math.cos(u * W * 2), .1 * Math.sin(u * W * 2)]; prop = u * W; dangle(.15 * Math.sin(u * W)); flap = .08; phase = u * W;
  } else if (state === 'stunned') {
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    Mv('body', 0, -4.5 * k, 0); R('body', -.2 * k, 0, .12 * k); R('head', -.3 * k, 0, .18 * Math.sin(T * 3) * k); both((n, s) => R('arm_' + n, 0, 0, -s * .3 * k));
    lid = .65 * k; dangle(.9 * k); prop = T * 1.2; flap = .06; trail = .9 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    Mv('body', Math.sin(T * 47) * .35 * shake, -7.6 * fall + bnc * 1.4, 0); Sc('body', 1 + .06 * shake, 1 + .06 * shake, 1 + .06 * shake);
    R('body', .2 * fall, 0, .22 * fall); R('head', .35 * fall, .4 * fall, .4 * fall); Mv('head', 0, 1.2 * bnc, 0);
    both((n, s) => { R('arm_' + n, 0, s * .4 * fall, -s * .35 * fall); R('hatch_door_' + n, 0, -s * 1.8 * fall, 0); }); dangle(1.3 * fall);
    lid = sm(.9, 1.5, T); prop = sm(0, 1.6, T) * 20; flap = .3 * shake; phase = T * 20; trail = 1.25 * fall; glow = .4 * shake;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T); prop = T * 10;
  } else if (state === 'victory') { // two loops of joy
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .8); Mv('body', 0, h * 3.0 * bo - dip * .6, 0); R('body', 0, W * sm(1.35, 2.15, T), Math.sin(T * 6) * .12 * up);
    both((n, s) => R('arm_' + n, 0, 0, s * .4 * up)); R('head', -.14 * up, 0, .14 * Math.sin(T * 6) * up); lid = .25 * up; wide = .1 * up; prop = T * 16; flap = .28; phase = T * 9;
  } else if (state === 'taunt') { // wing wag: rock the kite side to side and clap the arms forward
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 9);
    R('body', 0, .25 * w * k, .2 * w * k); both((n, s) => R('arm_' + n, 0, s * (.35 + .3 * Math.abs(w)) * k, 0)); R('head', -.1 * k, -.25 * w * k, 0); lid = .3 * k; prop = T * 14; flap = .2; phase = T * 9;
  } else if (state === 'entrance') { // sinks in from the sky, then flares
    const down = sm(0, 1.5, T), roar = bump(1.7, 2.2, 3.3, T), sh = Math.sin(T * 40) * roar;
    Mv('body', sh * .15, 12 * (1 - down) - 1.2 * bump(1.4, 1.65, 2.0, T), 0); R('body', .3 * (1 - down) + .16 * roar); R('head', -.25 * (1 - down) + .22 * roar + sh * .02);
    both((n, s) => { R('arm_' + n, 0, -s * .3 * roar, s * .45 * roar * ov); R('exhaust_pipe_' + n, 0, 0, s * .1 * sh); }); squash(.9 * bump(1.4, 1.6, 2.0, T));
    lid = 1 - sm(.9, 1.3, T); wide = .2 * roar; prop = sm(0, 3.6, T) * 70; flap = .25; phase = T * 8; trail = -.3 * (1 - down); glow = .3 * roar;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 2 : 1;
    squash(.8 * bump(0, .35, .8, T)); Mv('body', sh * .1 * fast, 1.2 * k, 0); R('body', .14 * k, sh * .04 * fast, 0); R('head', .2 * k, sh * .07, 0);
    both((n, s) => { R('arm_' + n, 0, -s * .2 * k, s * .5 * k); R('exhaust_pipe_' + n, 0, 0, s * .18 * sh); }); lid = .4 * k; prop = T * 12 * fast; flap = .3 * k + .1; phase = T * 14; glow = .3 * k * fast;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .05 * lv, 0, j * .06); R('head', k * .1 * lv, 0, j * .09); Mv('body', j * .3, -k * .3 * lv, 0); lid = .2 * lv * k; prop = T * 4; flap = .1 + .08 * lv; phase = T * 10;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i;
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = i === 2 || i === 4 ? -1 : 1, gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.4 * k, -((REST[n] || 15) - 1) * k * k * .9, -2.0 * k); R(n, 1.8 * k, side * k, side * 2.2 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, 1.9 * c.hatch * f, 0); R('hatch_door_R', 0, -1.9 * c.hatch * f, 0); R('hatch_gears', 0, 0, T * 2 * c.hatch);
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', -.08 * w, 0, .09 * w); R('head', -.12 * w, 0, -.18 * w); R('arm_R', 0, 0, -.3 * w); lid += .35 * w; trail += .3 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  both((n, s) => { R('prop_' + n, 0, 0, s * prop); R('wheel_' + n, wheel, 0, 0); Sc('weak_core_1', 1, 1, 1); });
  RIBBONS.forEach((n, i) => R(n, flap * Math.sin(phase - i * 1.3) - trail, 0, flap * .6 * Math.sin(phase - i * .9 - .7)));
  FLAGS.forEach((n, i) => R(n, flap * 1.6 * Math.sin(phase * 2 - i), 0, flap * .7 * Math.sin(phase - i * .8)));
  R('tail_gear', 0, 0, prop * .25);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  both(n => { Sc('eye_' + n, 1 + wide * .4, (1 + wide) * open, 1); Mv('eyelid_' + n, 0, -Math.max(0, lid) * .9 + Math.max(0, -lid) * .5, 0); Mv('eye_pupil_' + n, look[0], look[1], 0); });
  return P;
}
