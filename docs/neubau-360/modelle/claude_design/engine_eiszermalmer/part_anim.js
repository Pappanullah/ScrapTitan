
/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const ROOT = 'Titan12_EisZermalmer';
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
const CONDITION = { damage1: { off: [3], hatch: 0 }, damage2: { off: [3, 8, 7], hatch: 0 }, damage3: { off: [3, 8, 7, 1], hatch: .35 },
  damage4: { off: [3, 8, 7, 1, 4, 5], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [3, 7], hatch: 1 } };
// rest pivots, so a dropped plate can fall to the floor (filled by build)
const REST = {};
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);

function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const Mv = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  // arm: f swings forward and up, o lifts out to the side
  const arms = (f, o) => both((n, s) => R('arm_' + n, f, 0, s * (o || 0)));
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  let lid = 0, wide = 0, look = [0, 0], glow = 0, flap = .06, phase = T * 2, gears = T * .6;
  const squash = k => Sc('body', 1 + .05 * k, 1 - .07 * k, 1 + .05 * k);
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Mv('body', 0, .22 * b * bo, 0); Sc('body', 1 + .012 * b, 1 - .012 * b, 1 + .012 * b);
    R('head', .025 * Math.sin(u * W - .9), .12 * Math.sin(u * W), .02 * Math.sin(u * W - 1.4));
    both((n, s) => { R('arm_' + n, .04 * Math.sin(u * W - 1.1), 0, s * .03 * Math.sin(u * W - .6)); R('mitten_' + n, .06 * Math.sin(u * W - 1.8), 0, 0); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.18 * Math.sin(u * W), .08 * Math.sin(u * W * 2)];
    phase = u * W * 2; gears = u * W; glow = .05 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // slow heavy stomp: the hips drop on each landing
    const a = u * W, land = bump(.5, .54, .72, u) + bump(0, .04, .22, u);
    Mv('hips', Math.sin(a) * .45, .25 * Math.abs(Math.sin(a)) * bo - .35 * land, 0); R('hips', 0, Math.sin(a) * .05, -Math.sin(a) * .035);
    squash(.5 * land); R('body', -.06, -Math.sin(a) * .08, Math.sin(a - .4) * .03); R('head', .05 * land - .02, Math.sin(a - .6) * .07, -Math.sin(a - .8) * .025);
    both((n, s) => { const ph = a + (s > 0 ? Math.PI : 0), up = Math.max(0, Math.sin(ph));
      R('leg_' + n, .46 * Math.sin(ph - 1.2)); Mv('leg_' + n, 0, 1.4 * up, 0); R('foot_' + n, -.42 * Math.sin(ph - 1.2));
      R('arm_' + n, -.3 * Math.sin(ph - 1.5), 0, s * .05); R('mitten_' + n, -.12 * Math.sin(ph - 2.1)); });
    flap = .22; phase = a * 2; gears = a * 2;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); Mv('hips', 0, h * 1.6 * bo, 0); R('head', -.16 * h * ov); arms(.25 * h, .42 * h);
    wide = .3 * h; lid = -.6 * h; flap = .1 + .3 * h; phase = T * 9; glow = .15 * h;
  } else if (state === 'attack') { // both mittens up overhead, then one heavy slam with a stomp
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.15, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.5, 2.3, T));
    arms(2.75 * wind * (.85 + .15 * an) + .85 * slam, .12 * wind); both((n) => R('mitten_' + n, .35 * wind - .25 * slam));
    R('body', .2 * wind * an - .34 * slam * ov, 0, 0); R('head', -.1 * wind + .22 * slam); squash(-.5 * wind + 1.2 * bump(1.1, 1.22, 1.7, T));
    Mv('hips', Math.sin(T * 38) * .1 * wind, .35 * wind - .5 * slam, -.8 * slam); Mv('leg_R', 0, 1.3 * bump(.3, .8, 1.12, T), 0); R('leg_R', -.3 * bump(.3, .8, 1.12, T));
    glow = .3 * wind; lid = .5 * (wind + slam); flap = .1 + .3 * slam; phase = T * 9; gears = T * 3;
  } else if (state === 'attack2') { // haymaker: wind the torso back, sweep one mitten across
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.15, T)), sweep = sm(.8, 1.15, T) * (1 - sm(1.6, 2.5, T));
    R('body', -.08 * sweep, -.6 * wind * an + .75 * sweep * ov, 0); R('hips', 0, -.15 * wind + .2 * sweep, 0); R('head', 0, .4 * wind - .45 * sweep, 0);
    R('arm_R', -.7 * wind + 1.7 * sweep, 0, .5 * wind + .35 * sweep); R('arm_L', .4 * sweep - .2 * wind, 0, -.35 * sweep);
    R('mitten_R', -.3 * wind + .3 * sweep); glow = .25 * wind; lid = .4 * (wind + sweep); flap = .15 + .3 * sweep; phase = T * 11; gears = T * 3;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 32) * Math.exp(-T * 6);
    Mv('body', j * .25, 0, k * .8); R('body', k * .14, 0, j * .06); R('head', k * .22 * ov, 0, j * .12); arms(-.3 * k, .25 * k);
    squash(j * .8); lid = k; flap = .1 + .3 * k; phase = T * 14;
  } else if (state === 'stun') {
    R('head', .09 * Math.sin(u * W), 0, .18 * Math.cos(u * W)); R('body', .04 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); Mv('body', 0, -.25 + .12 * Math.sin(u * W * 2), 0);
    arms(.1 * Math.sin(u * W), .08); lid = .5; look = [.18 * Math.cos(u * W * 2), .14 * Math.sin(u * W * 2)]; phase = u * W; gears = 0;
  } else if (state === 'stunned') {
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    Mv('hips', 0, -1.2 * k, 0); Mv('body', 0, -.7 * k, 0); R('body', -.34 * k, 0, .1 * k); R('head', -.25 * k, 0, .16 * Math.sin(T * 3) * k); arms(.55 * k, .2 * k);
    both((n, s) => { Mv('leg_' + n, 0, 1.2 * k, 0); R('leg_' + n, 0, 0, s * .2 * k); }); lid = .65 * k; flap = .06; glow = .3 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    Mv('hips', Math.sin(T * 45) * .3 * shake, -5.6 * fall + bnc, 0); Sc('body', 1 + .05 * shake, 1 + .05 * shake, 1 + .05 * shake);
    R('body', .22 * fall, 0, .16 * fall); R('head', .3 * fall, .3 * fall, .42 * fall); Mv('head', 1.2 * fall, -.8 * fall + 1.3 * bnc, 0);
    arms(.3 * fall, 1.0 * fall); both((n, s) => { R('leg_' + n, -.25 * fall, 0, s * .7 * fall); Mv('leg_' + n, s * 1.2 * fall, 3.6 * fall, 0); R('foot_' + n, 0, 0, -s * .7 * fall); });
    lid = sm(.9, 1.5, T); flap = .3 * shake; phase = T * 20; glow = .45 * shake; gears = T * 5 * (1 - fall);
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T);
  } else if (state === 'victory') { // two slow hops with mittens in the air
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .8); Mv('hips', 0, h * 2.6 * bo, 0); arms(.3 * up, 2.2 * up + .15 * Math.sin(T * 10) * up);
    R('head', -.12 * up, 0, .12 * Math.sin(T * 6) * up); lid = .25 * up; wide = .1 * up; flap = .28; phase = T * 9; gears = T * 3;
  } else if (state === 'taunt') { // clap the mittens twice
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), c = Math.abs(Math.sin(T * 7));
    both((n, s) => R('arm_' + n, 1.35 * k, -s * (.15 + .45 * c) * k, 0)); R('head', -.08 * k, 0, .14 * Math.sin(T * 4) * k); R('body', 0, .1 * Math.sin(T * 5) * k, 0); lid = .35 * k; flap = .2; phase = T * 9;
  } else if (state === 'entrance') { // falls from the sky, lands, roars with arms spread
    const down = sm(0, 1.4, T), roar = bump(1.7, 2.2, 3.3, T), sh = Math.sin(T * 36) * roar;
    Mv(ROOT, sh * .12, 11 * (1 - down * down), 0); squash(1.3 * bump(1.3, 1.55, 2.0, T)); Mv('body', 0, -.9 * bump(1.35, 1.6, 2.1, T), 0);
    R('body', .14 * roar); R('head', .2 * roar + sh * .02); arms(.35 * roar, 1.3 * roar * ov); lid = 1 - sm(.9, 1.3, T); wide = .2 * roar; flap = .25; phase = T * 9; glow = .3 * roar;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 34) * k, fast = state === 'enrage' ? 2 : 1;
    squash(.8 * bump(0, .35, .8, T)); Mv('body', sh * .08 * fast, .5 * k, 0); R('body', .14 * k, sh * .03 * fast, 0); R('head', .16 * k, sh * .06, 0);
    arms(.2 * k, .75 * k); both((n, s) => R('exhaust_pipe_' + n, 0, 0, s * .16 * sh)); lid = .4 * k; flap = .3 * k + .1; phase = T * 14; glow = .3 * k * fast; gears = T * 4 * fast;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .045 * lv, 0, j * .05); R('head', k * .08 * lv, 0, j * .08); Mv('body', j * .2, -k * .2 * lv, 0); lid = .2 * lv * k; flap = .08 + .06 * lv; phase = T * 10;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i, rest = REST[n] || [0, 15, 0];
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = rest[0] < -.5 ? -1 : rest[0] > .5 ? 1 : (i % 2 ? -1 : 1), gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.6 * k, -(rest[1] - 1) * k * k * .9, (rest[2] > 1 ? 2.2 : -2.2) * k); R(n, 1.8 * k, side * k, side * 2.0 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, -1.9 * c.hatch * f, 0); R('hatch_door_R', 0, 1.9 * c.hatch * f, 0); gears += T * 2 * c.hatch;
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', -.1 * w, 0, .06 * w); R('head', -.1 * w, 0, -.14 * w); R('arm_R', 0, 0, -.12 * w); lid += .35 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  R('scarf_tail', -flap * (1.1 + Math.sin(phase - 1)), 0, flap * .7 * Math.sin(phase - 1.8));
  R('hatch_gears', 0, 0, 0); R('gear_chest', 0, 0, gears); R('gear_back', 0, 0, -gears);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3', 'mitten_core_L', 'mitten_core_R']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  both(n => { Sc('eye_ring_' + n, 1 + wide * .25, (1 + wide * .5) * Math.max(.25, open), 1); Sc('eye_' + n, 1 + wide * .25, (1 + wide * .5) * open, 1);
    Mv('eyelid_' + n, 0, -Math.max(0, lid) * 1.2 + Math.max(0, -lid) * .5, -Math.max(0, lid) * 1.0); Mv('eye_pupil_' + n, look[0], look[1], 0); });
  return P;
}
