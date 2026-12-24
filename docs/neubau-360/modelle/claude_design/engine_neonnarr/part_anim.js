
/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const ROOT = 'Titan15_NeonNarr';
const STATES = {
  idle: { d: 4.0, loop: 1, w: 0, a: 4.0, r: 0 }, walk: { d: 3.2, loop: 1, w: 0, a: 3.2, r: 0 },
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
const sm = (a, b, t) => { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); };
const bump = (a, b, c, t) => t < b ? sm(a, b, t) : 1 - sm(b, c, t);
const PLATE_SIDE = [0, -1, 1, -1, 1, -1, 1, -1, 1];

// Signs: arm R z = s * angle raises sideways, arm R x = +angle swings forward, body R x = -angle leans forward.
function pose(state, t, per, cond) {
  const S = STATES[state], u = Math.max(0, S.loop ? (t % S.d) / S.d : Math.min(t / S.d, 1)), T = u * S.d, W = Math.PI * 2;
  const P = {}, g = n => P[n] || (P[n] = { r: [0, 0, 0], t: [0, 0, 0], s: [1, 1, 1] });
  const R = (n, x, y, z) => { const q = g(n).r; q[0] += x; q[1] += y || 0; q[2] += z || 0; };
  const Mv = (n, x, y, z) => { const q = g(n).t; q[0] += x; q[1] += y; q[2] += z; };
  const Sc = (n, x, y, z) => { const q = g(n).s; q[0] *= x; q[1] *= y; q[2] *= z; };
  const both = f => { f('L', -1); f('R', 1); };
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  let lid = 0, wide = 0, look = [0, 0], glow = 0, spin = 0, mouth = 1, grin = 1, jingle = 0, phase = T * 3, plant = 1, bodyY = 0;
  const hop = (dx, dy, dz) => { Mv('body', dx, dy, dz || 0); bodyY += dy; };
  const squash = k => { Sc('body', 1 + .04 * k, 1 - .05 * k, 1 + .04 * k); };
  const arm = (n, x, y, z) => R('arm_' + n, x, y, z), fore = (n, x, y, z) => R('forearm_' + n, x, y, z);
  const knees = k => both(n => { R('leg_' + n, k * .55); R('shin_' + n, -k); R('foot_' + n, k * .45); });
  if (state === 'idle') {
    const b = Math.sin(u * W);
    hop(0, .3 * b * bo); R('head', .03 * Math.sin(u * W - .9), .14 * Math.sin(u * W), .05 * Math.sin(u * W * 2 - .4));
    both((n, s) => { arm(n, .05 * Math.sin(u * W - 1), 0, s * .04 * Math.sin(u * W - .7)); Mv('juggle_gear_' + n, 0, .55 * Math.sin(u * W * 2 + (s > 0 ? Math.PI : 0)), 0); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.16 * Math.sin(u * W), .08 * Math.sin(u * W * 2)];
    spin = u * W; jingle = .09; phase = u * W * 2; glow = .05 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // two slow, heavy steps with a dip at each footfall
    const st = Math.abs(Math.sin(u * W));
    hop(Math.sin(u * W) * .55, st * .75 * bo - .45); R('body', -.05, Math.sin(u * W) * .09, -Math.sin(u * W) * .05);
    R('head', .05 - .06 * st, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .7) * .06);
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0), lift = Math.max(0, Math.cos(ph));
      R('leg_' + n, .38 * Math.sin(ph) + .3 * lift); R('shin_' + n, -.6 * lift); R('foot_' + n, -.18 * Math.sin(ph) + .25 * lift); Mv('leg_' + n, 0, .5 * lift, 0);
      arm(n, -.3 * Math.sin(ph), 0, 0); });
    spin = u * W * 2; jingle = .28; phase = u * W * 2;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); hop(0, h * 1.6 * bo - j * .6); knees(j * .5); plant = 1 - h;
    R('head', -.16 * h * ov); both((n, s) => { arm(n, .2 * h, 0, s * .5 * h); fore(n, .2 * h); });
    wide = .25 * h; lid = -.6 * h; mouth = 1 + .5 * h; grin = 1 - .25 * h; jingle = .3 * h; phase = T * 9; spin = T * 3;
  } else if (state === 'attack') { // both gears high over the head, then a slow heavy slam in front
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.1, T)), slam = sm(.9, 1.15, T) * (1 - sm(1.5, 2.3, T));
    hop(Math.sin(T * 40) * .1 * wind, .9 * wind - 1.4 * slam, -1.2 * slam); R('body', .18 * wind * an - .36 * slam * ov); R('head', -.1 * wind + .18 * slam);
    both((n, s) => { arm(n, .5 * wind + .95 * slam, -s * .2 * slam, s * (1.35 * wind * an - .45 * slam)); fore(n, .25 * wind, 0, s * .5 * wind); });
    knees(.45 * slam + .15 * wind); glow = .35 * wind; lid = .45 * (wind + slam); mouth = 1 + .7 * slam; spin = sm(0, 1.2, T) * W * 4; jingle = .35 * slam; phase = T * 10;
  } else if (state === 'attack2') { // juggle toss: both gears fly out in an arc, cross and come back
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.0, T)), f = sm(.8, 2.0, T), arc = Math.sin(f * Math.PI), follow = bump(.8, 1.05, 2.0, T);
    R('body', .1 * wind - .14 * follow, 0, 0); hop(0, -.6 * wind + .4 * follow);
    both((n, s) => { arm(n, -.45 * wind + .8 * follow, 0, s * .2 * wind); fore(n, .3 * wind + .25 * follow);
      Mv('juggle_gear_' + n, -s * 7 * arc * arc, (s > 0 ? 6 : 3.5) * arc, -(s > 0 ? 13 : 10) * arc); Sc('juggle_gear_' + n, 1 + .45 * arc, 1 + .45 * arc, 1 + .45 * arc); });
    knees(.3 * wind); glow = .3 * wind; lid = .35 * wind; mouth = 1 + .5 * follow; look = [0, .1 * arc]; spin = sm(0, 2.0, T) * W * 6; jingle = .25 * follow; phase = T * 12;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    hop(j * .3, 0, k * .9); R('body', k * .12, 0, j * .06); R('head', k * .22 * ov, 0, j * .16); squash(j * .9);
    both((n, s) => arm(n, -.3 * k, 0, s * .35 * k)); lid = k; mouth = 1 - .6 * k; grin = 1 - .4 * k; jingle = .5 * k; phase = T * 14;
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .22 * Math.cos(u * W)); R('body', .03 * Math.cos(u * W), 0, .06 * Math.sin(u * W)); hop(0, -.5 + .15 * Math.sin(u * W * 2)); knees(.25);
    both((n, s) => arm(n, .1 * Math.sin(u * W), 0, -s * .3)); lid = .5; look = [.16 * Math.cos(u * W * 2), .12 * Math.sin(u * W * 2)]; mouth = .5; jingle = .2; phase = u * W; spin = u * W;
  } else if (state === 'stunned') { // sits down, head hanging
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    hop(0, -3.4 * k, 0); R('body', -.14 * k, 0, .08 * k); R('head', -.3 * k, 0, .2 * Math.sin(T * 3) * k); knees(1.15 * k);
    both((n, s) => { arm(n, .2 * k, 0, -s * .55 * k); fore(n, .2 * k); }); lid = .65 * k; mouth = 1 - .7 * k; grin = 1 - .4 * k; jingle = .15 * k; phase = T * 3;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    hop(Math.sin(T * 47) * .3 * shake, -6.4 * fall + bnc * 1.2); Sc('body', 1 + .05 * shake, 1 + .05 * shake, 1 + .05 * shake);
    R('body', -.25 * fall, 0, .12 * fall); R('head', -.3 * fall, .35 * fall, .38 * fall); Mv('head', 0, 1.0 * bnc, 0);
    both((n, s) => { arm(n, .3 * fall, 0, -s * .5 * fall); R('hatch_door_' + n, 0, -s * 1.8 * fall, 0); R('leg_' + n, 1.2 * fall, 0, s * .55 * fall); R('shin_' + n, -1.3 * fall); R('foot_' + n, .5 * fall); });
    plant = 1 - fall; lid = sm(.9, 1.5, T); mouth = 1 - .8 * fall; grin = 1 - .5 * fall; glow = .4 * shake; jingle = .6 * shake; phase = T * 20; spin = sm(0, 1.6, T) * 14;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T); spin = T * 8; jingle = .5 * (1 - sm(1.1, 1.8, T)); phase = T * 14;
  } else if (state === 'victory') { // two hops and one full turn
    const h1 = x => Math.max(0, Math.sin(x * Math.PI)), h = h1(sm(.4, 1.2, T)) + h1(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .8); hop(0, h * 2.6 * bo - dip * .5); plant = 1 - Math.min(1, h); knees(dip * .35); R('body', 0, W * sm(1.35, 2.15, T), 0);
    both((n, s) => { arm(n, .2 * up, 0, s * 1.0 * up); fore(n, 0, 0, s * .5 * up); }); R('head', -.12 * up, 0, .16 * Math.sin(T * 6) * up); lid = .35 * up; mouth = 1 + .5 * up; grin = 1 + .12 * up; jingle = .5 * up; phase = T * 11; spin = T * 8;
  } else if (state === 'taunt') { // bow and shake the bells
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 11);
    R('body', -.25 * k, 0, 0); R('head', .1 * k, .2 * w * k, .28 * w * k); both((n, s) => { arm(n, -.2 * k, 0, s * .65 * k); fore(n, 0, 0, -s * .3 * w * k); });
    knees(.2 * k); lid = .4 * k; grin = 1 + .1 * k; jingle = .7 * k; phase = T * 13; spin = T * 6;
  } else if (state === 'entrance') { // drops from the sky, lands deep, then spreads the gears
    const down = sm(0, 1.3, T), land = bump(1.25, 1.5, 2.1, T), show = bump(1.8, 2.3, 3.4, T), sh = Math.sin(T * 40) * show;
    hop(sh * .08, 14 * (1 - down * down) - 1.6 * land); plant = sm(1.2, 1.35, T); knees(.8 * land); squash(.9 * land); R('head', .2 * show + sh * .02);
    both((n, s) => { arm(n, .3 * show, 0, s * (.9 * show * ov + .6 * (1 - down))); R('exhaust_pipe_' + n, 0, 0, s * .1 * sh); });
    lid = 1 - sm(.9, 1.3, T); wide = .2 * show; mouth = 1 + .6 * show; glow = .3 * show; jingle = .6 * land + .3 * show; phase = T * 10; spin = sm(0, 3.6, T) * 30;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 2 : 1;
    squash(.8 * bump(0, .35, .8, T)); hop(sh * .08 * fast, .7 * k); R('body', .1 * k, sh * .04 * fast, 0); R('head', .16 * k, sh * .09, 0);
    both((n, s) => { arm(n, .3 * k, 0, s * .85 * k); fore(n, .3 * k); R('exhaust_pipe_' + n, 0, 0, s * .16 * sh); }); lid = .4 * k; mouth = 1 + .7 * k; glow = .3 * k * fast; jingle = .3 * k * fast; phase = T * 14; spin = T * 7 * fast;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .04 * lv, 0, j * .05); R('head', k * .08 * lv, 0, j * .08); hop(j * .25, -k * .25 * lv); lid = .2 * lv * k; mouth = 1 - .2 * lv * k; jingle = .1 * lv * k; phase = T * 10;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i;
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = PLATE_SIDE[i], gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.4 * k, -((REST[n] || 15) - 1) * k * k * .9, -2.0 * k); R(n, 1.8 * k, side * k, side * 2.2 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, 1.9 * c.hatch * f, 0); R('hatch_door_R', 0, -1.9 * c.hatch * f, 0); R('hatch_gears', 0, 0, 0);
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', -.07 * w, 0, .05 * w); R('head', -.1 * w, 0, -.16 * w); arm('R', 0, 0, -.22 * w); lid += .35 * w; grin -= .25 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  both((n, s) => {
    Mv('leg_' + n, 0, -bodyY * plant, 0); // feet stay on the floor while the torso bobs
    R('juggle_gear_' + n, 0, 0, s * spin);
    R('bell_' + n, jingle * Math.sin(phase * 2 - s), 0, jingle * 1.3 * Math.sin(phase * 2 + s * 1.2));
    R('horn_' + n, 0, 0, s * jingle * .22 * Math.sin(phase - .8));
  });
  R('belt_gear', 0, 0, spin * .25); R('back_gear', 0, 0, -spin * .25);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  both(n => { Sc('eye_' + n, 1 + wide * .4, (1 + wide) * open, 1); Mv('eyelid_' + n, 0, -Math.max(0, lid) * 1.0 + Math.max(0, -lid) * .45, 0); Mv('eye_pupil_' + n, look[0], look[1], 0); });
  Sc('mouth', Math.max(.4, grin), Math.max(.15, mouth), 1);
  return P;
}

