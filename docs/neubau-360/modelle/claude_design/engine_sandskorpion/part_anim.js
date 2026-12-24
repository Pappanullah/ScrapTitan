/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const ROOT = 'Titan16_SandSkorpion';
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
const CONDITION = { damage1: { off: [7], hatch: 0 }, damage2: { off: [7, 1], hatch: 0 }, damage3: { off: [7, 1, 4, 5], hatch: .3 },
  damage4: { off: [7, 1, 4, 5, 2, 6], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [1, 4, 6], hatch: 1 } };
// rest heights of the armour pivots, so a dropped plate can fall to the floor (filled by build)
const REST = {};
// where a lost plate flies: [sideways, front or back]
const FALL = { 1: [-1, -.6], 2: [1, -.6], 3: [-1, .6], 4: [1, .6], 5: [-1, 0], 6: [1, 0], 7: [0, -1], 8: [0, 1] };
const LEGS = []; for (const s of [-1, 1]) for (let i = 0; i < 4; i++) LEGS.push([(i ? (i + 1) + '_' : '') + (s < 0 ? 'L' : 'R'), s, i]);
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
  let lid = 0, wide = 0, look = [0, 0], glow = 0, gear = 0;
  const squash = k => Sc('body', 1 + .05 * k, 1 - .07 * k, 1 + .05 * k);
  // tail(x, y): every segment turns a little, so the whole tail curls (x below 0 = towards the front)
  const tail = (x, y, wave, ph) => { for (let i = 1; i <= 6; i++) R('tail_' + i, x + (wave || 0) * Math.sin((ph || 0) - i * .8), y || 0, 0); };
  // splay lifts the leg tips when the body sinks, so feet do not go through the floor
  const splay = k => LEGS.forEach(([n, s]) => { R('leg_' + n, 0, 0, s * .42 * k); R('shin_' + n, 0, 0, s * .22 * k); });
  // claws: lift = up, spread = outwards, open = jaw gap
  const claw = (n, s, lift, spread, open) => { R('arm_' + n, lift, -s * spread, 0); R('forearm_' + n, lift * .5, 0, 0); R('claw_jaw_' + n, 0, s * open, 0); };
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Mv('body', 0, .32 * b * bo, 0); R('head', .03 * Math.sin(u * W - .9), .07 * Math.sin(u * W), 0);
    tail(.012 * Math.sin(u * W - .6), .02 * Math.sin(u * W), .025, u * W);
    both((n, s) => { claw(n, s, .04 * Math.sin(u * W - 1), .02 * b, .1 + .3 * bump(.55 + s * .08, .62 + s * .08, .7 + s * .08, u)); R('eye_stalk_' + n, .07 * Math.sin(u * W * 2 + s), 0, .06 * Math.sin(u * W + s * 2)); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.2 * Math.sin(u * W), .1 * Math.sin(u * W * 2)];
    glow = .04 * Math.sin(u * W * 2); gear = u * W / 12;
  } else if (state === 'walk') { // heavy tetrapod gait: four legs carry while four swing
    Mv('body', Math.sin(u * W) * .3, Math.abs(Math.sin(u * W)) * .55 * bo - .25, 0); R('body', 0, Math.sin(u * W) * .045, Math.sin(u * W) * .025);
    LEGS.forEach(([n, s, i]) => { const ph = u * W + ((i + (s > 0 ? 1 : 0)) % 2) * Math.PI, up = Math.max(0, Math.cos(ph));
      R('leg_' + n, 0, s * .24 * Math.sin(ph), s * .28 * up); R('shin_' + n, 0, 0, -s * .1 * up); });
    R('head', .02 * Math.sin(u * W * 2), -Math.sin(u * W - .5) * .06, 0); tail(0, Math.sin(u * W - 1) * .045, .045, u * W * 2);
    both((n, s) => { claw(n, s, .1 * Math.sin(u * W + s), 0, .12); R('eye_stalk_' + n, .1 * Math.sin(u * W * 2 - 1), 0, 0); }); gear = u * W / 6;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); Mv('body', 0, h * 1.5 * bo - j * .5, 0); R('head', .12 * h * ov); tail(-.05 * h, 0);
    both((n, s) => { claw(n, s, .45 * h, .12 * h, .7 * h); R('eye_stalk_' + n, -.3 * h * ov, 0, -s * .1 * h); }); wide = .25 * h; lid = -.6 * h; splay(-.2 * h);
  } else if (state === 'attack') { // rear up with both claws high, then stomp them into the ground
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.05, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.45, 2.3, T));
    Mv('body', Math.sin(T * 40) * .1 * wind, 1.5 * wind * an - 1.7 * slam, 1.0 * wind - 1.0 * slam);
    R('body', .24 * wind * an - .15 * slam * ov); R('head', .1 * wind - .12 * slam); squash(-.4 * wind + 1.1 * bump(1.1, 1.2, 1.6, T));
    both((n, s) => claw(n, s, .85 * wind * an + .3 * slam, .3 * wind - .12 * slam, .8 * wind));
    tail(.1 * wind - .08 * slam, 0); splay(.95 * slam); glow = .3 * wind; lid = .45 * (wind + slam); gear = sm(0, 1.2, T) * 4;
  } else if (state === 'attack2') { // tail sting over the head, a very different shape from the stomp
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.0, T)), sting = sm(.85, 1.1, T) * (1 - sm(1.5, 2.5, T));
    tail(.13 * wind * an - .2 * sting * ov, .03 * Math.sin(T * 30) * wind);
    Mv('body', 0, -.8 * wind, .9 * wind - 1.4 * sting); R('body', .08 * wind - .2 * sting); R('head', -.1 * sting);
    both((n, s) => claw(n, s, .25 * wind + .24 * sting, .35 * sting, .6 * sting)); splay(.45 * wind + .4 * sting); glow = .35 * (wind + sting); lid = .4 * (wind + sting); gear = sm(0, 2, T) * 5;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    Mv('body', j * .35, 0, k * 1.1); R('body', k * .1, 0, j * .06); R('head', k * .2 * ov, 0, j * .12); tail(k * .05 * ov, j * .05);
    squash(j * .8); lid = k; splay(.4 * k); both((n, s) => R('eye_stalk_' + n, .4 * k, 0, s * .25 * j));
  } else if (state === 'stun') {
    R('head', .06 * Math.sin(u * W), 0, .14 * Math.cos(u * W)); R('body', .02 * Math.cos(u * W), 0, .045 * Math.sin(u * W)); Mv('body', 0, -.4 + .2 * Math.sin(u * W * 2), 0);
    tail(.02 * Math.sin(u * W), .07 * Math.cos(u * W)); both((n, s) => R('eye_stalk_' + n, .25 * Math.sin(u * W * 2 + s), 0, .25 * Math.cos(u * W * 2 + s))); lid = .5; look = [.2 * Math.cos(u * W * 2), .14 * Math.sin(u * W * 2)]; splay(.3);
  } else if (state === 'stunned') {
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    Mv('body', 0, -3.0 * k, 0); R('body', -.05 * k, 0, .07 * k); R('head', -.15 * k, 0, .1 * Math.sin(T * 3) * k); splay(k);
    tail(-.1 * k, .02 * k); both((n, s) => { claw(n, s, .3 * k, .2 * k, .4 * k); R('eye_stalk_' + n, .5 * k, 0, s * .4 * k); }); lid = .65 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    Mv('body', Math.sin(T * 47) * .3 * shake, -3.7 * fall + bnc * 1.1, 0); Sc('body', 1 + .05 * shake, 1 + .05 * shake, 1 + .05 * shake);
    R('body', 0, 0, .06 * fall); R('head', -.16 * fall, .2 * fall, .25 * fall); splay(1.45 * fall); tail(-.2 * fall, .07 * fall);
    both((n, s) => { claw(n, s, .34 * fall, .35 * fall, .7 * fall); R('hatch_door_' + n, 0, -s * 1.7 * fall, 0); R('eye_stalk_' + n, .5 * fall, 0, s * .6 * fall); });
    lid = sm(.9, 1.5, T); glow = .35 * shake;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T);
  } else if (state === 'victory') { // two hops, claws snapping, tail waving
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .8); Mv('body', 0, h * 2.2 * bo - dip * .5, 0); R('body', 0, Math.sin(T * 5) * .18 * up, Math.sin(T * 7) * .06 * up);
    both((n, s) => claw(n, s, .7 * up, .2 * up, .5 * up * (1 + Math.sin(T * 14)))); tail(0, Math.sin(T * 8) * .08 * up); splay(-.25 * h + .5 * dip); R('head', .12 * up, 0, .1 * Math.sin(T * 6) * up); lid = .25 * up;
  } else if (state === 'taunt') { // claw clacking, the signature gesture
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 10);
    both((n, s) => claw(n, s, .5 * k, -.12 * k * Math.abs(w), .45 * k * (1 + w))); R('body', .08 * k, .1 * Math.sin(T * 4) * k, 0); tail(-.03 * k, .06 * Math.sin(T * 6) * k); R('head', .1 * k, -.12 * Math.sin(T * 5) * k, 0); lid = .3 * k; gear = T * 2 * k;
  } else if (state === 'entrance') { // digs out of the sand, then roars
    const up = sm(0, 1.6, T), roar = bump(1.7, 2.2, 3.3, T), sh = Math.sin(T * 40) * roar;
    Mv(ROOT, Math.sin(T * 33) * .2 * (1 - up), -14 * (1 - up), 0); R('body', .2 * roar); R('head', .2 * roar + sh * .02);
    both((n, s) => { claw(n, s, .6 * roar * ov, .25 * roar, .8 * roar); R('exhaust_pipe_' + n, 0, 0, s * .1 * sh); R('eye_stalk_' + n, -.25 * roar, 0, 0); });
    tail(-.06 * roar + .1 * (1 - up), sh * .02); squash(.8 * bump(1.5, 1.7, 2.1, T)); lid = 1 - sm(1.2, 1.6, T); wide = .2 * roar; glow = .3 * roar;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 2 : 1;
    squash(.7 * bump(0, .35, .8, T)); Mv('body', sh * .09 * fast, .9 * k, 0); R('body', .1 * k, sh * .03 * fast, 0); R('head', .14 * k, sh * .05, 0);
    both((n, s) => { claw(n, s, .45 * k, .25 * k, .7 * k); R('exhaust_pipe_' + n, 0, 0, s * .16 * sh); }); tail(-.08 * k * (fast - .5), sh * .03 * fast); lid = .4 * k; glow = .3 * k * fast; gear = sm(0, S.d, T) * 6 * fast;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .03 * lv, 0, j * .05); R('head', k * .06 * lv, 0, j * .08); Mv('body', j * .3, -k * .25 * lv, 0); splay(k * .17 * lv); tail(-k * .012 * lv, j * .03); lid = .2 * lv * k;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i;
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, d = FALL[i], gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, d[0] * 3.2 * k, -((REST[n] || 10) - 1) * k * k * .9 + Math.sin(k * Math.PI) * 2.5, d[1] * 3.2 * k); R(n, d[1] * 1.8 * k, d[0] * k, -d[0] * 2.0 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, 1.8 * c.hatch * f, 0); R('hatch_door_R', 0, -1.8 * c.hatch * f, 0);
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', 0, 0, .05 * w); Mv('body', 0, state === 'damage5' ? 0 : -1.1 * w, 0); splay(.6 * w); R('head', -.06 * w, 0, -.1 * w); R('arm_L', .16 * w, 0, 0); R('arm_R', .1 * w, 0, 0); tail(-.025 * w, .012 * w); lid += .35 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  R('core_gear', 0, gear, 0);
  for (const n of ['weak_core_1', 'weak_core_3', 'claw_core_L', 'claw_core_R']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  Sc('weak_core_2', 1 + glow * .2, 1 + glow * .2, 1 + glow * .2); // the lantern must stay inside its cage
  const shut = Math.max(0, Math.min(1, lid)), open = Math.max(.1, 1 - shut * .9);
  both(n => { Sc('eye_' + n, 1 + wide * .4, (1 + wide) * open, 1 + wide * .4); Mv('eyelid_' + n, 0, -shut * 1.9 + Math.max(0, -lid) * .5, -shut * .1); Mv('eye_pupil_' + n, look[0], look[1], 0); });
  return P;
}

