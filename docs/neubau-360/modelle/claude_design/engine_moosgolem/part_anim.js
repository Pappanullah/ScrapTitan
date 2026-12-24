
/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const ROOT = 'Titan14_MoosGolem';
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
// rest pivots, so a dropped armour plate knows its side and can fall to the floor (filled by build)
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
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  // s * angle on Z swings an arm outwards; a positive X angle swings arm or leg forward
  let lid = 0, wide = 0, look = [0, 0], glow = 0, capX = 0, capZ = 0, frog = 0, jaw = 0, planted = true;
  const squash = k => { Sc('body', 1 + .05 * k, 1 - .07 * k, 1 + .05 * k); };
  const sit = k => { planted = false; Mv('body', 0, -5.9 * k, 0); both((n, s) => { R('leg_' + n, 1.45 * k, 0, s * .22 * k); }); };
  if (state === 'idle') {
    const b = Math.sin(u * W);
    Sc('body', 1 + .012 * b, 1 + .018 * b, 1 + .02 * b); Mv('head', 0, .18 * b * bo, 0); R('head', .03 * Math.sin(u * W - .9), .14 * Math.sin(u * W), 0);
    capX = .025 * Math.sin(u * W - 1.4); capZ = .03 * Math.sin(u * W * 2 - 1);
    both((n, s) => { R('arm_' + n, .06 * Math.sin(u * W - .7), 0, s * (.03 + .03 * b)); R('hand_' + n, .08 * Math.sin(u * W - 1.3)); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.2 * Math.sin(u * W), .1 * Math.sin(u * W * 2)];
    frog = Math.max(0, Math.sin((u - .5) * W * 3)) * (u > .5 && u < .667 ? 1 : 0); glow = .05 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // slow heavy stomp with a dip on each step
    const step = Math.abs(Math.cos(u * W));
    Mv('body', Math.sin(u * W) * .55, -.55 * step * bo + .15, 0); R('body', -.07, Math.sin(u * W) * .1, -Math.sin(u * W) * .07);
    R('head', .05 - .04 * step, -Math.sin(u * W - .5) * .1, Math.sin(u * W - .6) * .04);
    capX = .06 * Math.sin(u * W * 2 - 1.6); capZ = .07 * Math.sin(u * W - 1.3);
    both((n, s) => { const ph = u * W + (s > 0 ? Math.PI : 0); R('leg_' + n, .38 * Math.sin(ph)); Mv('leg_' + n, 0, 1.0 * Math.max(0, Math.cos(ph)), 0); R('foot_' + n, -.38 * Math.sin(ph));
      R('arm_' + n, -.34 * Math.sin(ph - .25), 0, s * .06); R('hand_' + n, -.2 * Math.sin(ph - .9)); });
    frog = Math.abs(Math.sin(u * W * 2 - .8)) * .4;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an * 1.3); Mv('body', 0, h * 1.3 * bo - j * .4, 0); R('head', -.16 * h * ov);
    both((n, s) => R('arm_' + n, .25 * h, 0, s * .35 * h)); wide = .25 * h; lid = -.6 * h; frog = h; capX = -.14 * bump(.35, .7, 1.2, T); jaw = .4 * h;
  } else if (state === 'attack') { // the stomp: raise one leg high, hold, then drive it into the floor
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.08, T)), slam = sm(.9, 1.12, T) * (1 - sm(1.5, 2.3, T)), hitk = bump(1.08, 1.2, 1.7, T);
    Mv('body', Math.sin(T * 40) * .08 * wind - 1.0 * wind, .6 * wind - .9 * slam, -.8 * slam); R('body', .12 * wind * an - .26 * slam * ov, 0, .14 * wind); squash(1.5 * hitk);
    R('leg_R', 1.0 * wind * an); Mv('leg_R', 0, 1.6 * wind, 0); R('foot_R', -.6 * wind);
    both((n, s) => R('arm_' + n, -.5 * wind + .7 * slam, 0, s * (.55 * wind + .15 * slam)));
    R('head', -.1 * wind + .18 * slam); glow = .3 * wind; lid = .5 * (wind + slam); capX = .12 * wind - .18 * hitk; frog = hitk * 1.6;
  } else if (state === 'attack2') { // two fisted swing: both arms overhead, then down and forward
    const wind = sm(0, .8, T) * (1 - sm(.8, 1.02, T)), swing = sm(.8, 1.1, T) * (1 - sm(1.6, 2.5, T));
    R('body', .2 * wind * an - .36 * swing * ov); Mv('body', 0, .4 * wind - .7 * swing, -.9 * swing); squash(1.2 * bump(1.05, 1.2, 1.7, T) - .5 * wind);
    both((n, s) => { R('arm_' + n, 2.75 * wind * an + 1.05 * swing, 0, s * (.5 * wind - .12 * swing)); R('hand_' + n, .5 * wind - .3 * swing); });
    R('head', .18 * wind - .06 * swing); glow = .25 * wind; lid = .5 * (wind + swing); jaw = .8 * swing; capX = .16 * wind - .2 * swing; frog = swing * .7;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 30) * Math.exp(-T * 6);
    Mv('body', j * .3, 0, k * .9); R('body', k * .12, 0, j * .06); R('head', k * .22 * ov, 0, j * .12); squash(j * .9); lid = k; capX = .22 * k; capZ = j * .2; frog = k; jaw = .5 * k;
    both((n, s) => R('arm_' + n, -.2 * k, 0, s * .28 * k));
  } else if (state === 'stun') {
    R('head', .1 * Math.sin(u * W), 0, .2 * Math.cos(u * W)); R('body', .04 * Math.cos(u * W), 0, .07 * Math.sin(u * W)); Mv('body', 0, -.35, 0);
    lid = .5; look = [.22 * Math.cos(u * W * 2), .16 * Math.sin(u * W * 2)]; capZ = .12 * Math.sin(u * W - 1); both((n, s) => R('arm_' + n, .12 * Math.sin(u * W + s), 0, s * .06));
  } else if (state === 'stunned') { // downed: sits down hard, core side open to the player
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    sit(k); R('body', .1 * k, 0, .05 * k); R('head', .24 * k, 0, .2 * Math.sin(T * 3) * k); both((n, s) => R('arm_' + n, .35 * k, 0, s * .25 * k));
    lid = .65 * k; capX = .08 * k; jaw = .4 * k;
  } else if (state === 'death' || state === 'damage5') {
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    sit(fall); Mv('body', Math.sin(T * 47) * .3 * shake, bnc * .9, 0); Sc('body', 1 + .05 * shake, 1 + .05 * shake, 1 + .05 * shake);
    R('body', .12 * fall, 0, .1 * fall); R('head', .14 * fall, .3 * fall, .28 * fall); Mv('head', 0, .8 * bnc, 0);
    both((n, s) => { R('arm_' + n, .5 * fall, 0, s * .5 * fall); R('hatch_door_' + n, 0, -s * 1.8 * fall, 0); });
    lid = sm(.9, 1.5, T); glow = .35 * shake; capZ = .2 * fall + .05 * Math.sin(T * 20) * shake; capX = -.1 * fall; frog = bnc * 2; jaw = fall;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .07 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T);
  } else if (state === 'victory') { // two small heavy hops with fists up
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an); Mv('body', 0, h * 2.0 * bo - dip * .6, 0); R('body', 0, .22 * Math.sin(T * 5) * up, .06 * Math.sin(T * 6) * up);
    both((n, s) => R('arm_' + n, .15 * up, 0, s * (2.2 + .25 * Math.sin(T * 10)) * up)); R('head', -.1 * up, 0, .12 * Math.sin(T * 6) * up); lid = .3 * up; capZ = .12 * Math.sin(T * 6 - 1) * up; frog = h; jaw = .6 * up;
  } else if (state === 'taunt') { // drums on its belly hatch
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 10.5);
    both((n, s) => { R('arm_' + n, (.9 + .25 * s * w) * k, 0, -s * .22 * k); R('hand_' + n, .4 * k); }); R('head', -.12 * k, .1 * w * k, 0); R('body', .08 * k, .06 * w * k, 0); squash(.3 * Math.abs(w) * k); lid = .3 * k; jaw = .7 * Math.abs(w) * k; capZ = .06 * w * k;
  } else if (state === 'entrance') { // drops in, lands, roars
    const down = sm(.1, 1.3, T), land = bump(1.3, 1.5, 2.0, T), roar = bump(1.8, 2.3, 3.4, T), sh = Math.sin(T * 40) * roar;
    Mv('body', sh * .12, 14 * (1 - down * down) - 1.0 * land, 0); if (T < 1.2) planted = false; squash(1.6 * land); R('body', .14 * roar); R('head', .2 * roar + sh * .02);
    both((n, s) => R('arm_' + n, .4 * roar, 0, s * (.9 * roar * ov + .7 * (1 - down)))); lid = -.4 * roar; wide = .2 * roar; glow = .3 * roar; capX = -.2 * land + .1 * roar; frog = land * 2; jaw = roar;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), sh = Math.sin(T * 36) * k, fast = state === 'enrage' ? 2 : 1;
    squash(1.0 * bump(0, .35, .8, T)); Mv('body', sh * .08 * fast, .5 * k, 0); R('body', .1 * k, sh * .03 * fast, 0); R('head', .16 * k, sh * .06, 0);
    both((n, s) => { R('arm_' + n, (state === 'enrage' ? .8 * Math.abs(Math.sin(T * 9 + s)) : .25) * k, 0, s * .75 * k); R('exhaust_pipe_' + n, 0, 0, s * .12 * sh); }); lid = .45 * k; glow = .25 * k * fast; capZ = .05 * sh * fast; jaw = k; frog = .5 * Math.abs(sh);
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .03 * lv, 0, j * .05); R('head', k * .07 * lv, 0, j * .08); Mv('body', j * .25, -k * .2 * lv, 0); lid = .2 * lv * k; capZ = j * .15; frog = k;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i, at = REST[n] || [1, 15, 0];
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = at[0] < 0 ? -1 : 1, gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.4 * k, -(at[1] - 1) * k * k * .9, (at[2] > 1 ? 2.4 : -2.4) * k); R(n, 1.8 * k, side * k, side * 2.2 * k); Sc(n, gone, gone, gone); }
    R('hatch_door_L', 0, 1.9 * c.hatch * f, 0); R('hatch_door_R', 0, -1.9 * c.hatch * f, 0); Sc('weak_core_1', 1 + .12 * c.hatch * f, 1 + .12 * c.hatch * f, 1);
    const w = Math.min(1, c.off.length / 7) * f; // worn out posture grows with lost plates
    R('body', -.07 * w, 0, .05 * w); R('head', -.1 * w, 0, -.12 * w); R('arm_R', .15 * w, 0, .05 * w); lid += .35 * w; capZ += .08 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* feet stay on the floor whatever the torso does */
  if (planted && P.body) { const b = P.body; both(n => { R('leg_' + n, -b.r[0], 0, -b.r[2]); if (b.t[1] < 0) Mv('leg_' + n, 0, -b.t[1], 0); }); }
  /* shared secondary motion */
  R('cap', capX, 0, capZ);
  both((n, s) => { R('flower_pink_' + n, capX * 2, 0, capZ * 2 + s * frog * .15); R('flower_yellow_' + n, capX * 2.6, 0, capZ * 2.4 - s * frog * .2);
    Mv('frog_' + n, 0, frog * .9, 0); Sc('frog_' + n, 1 + .08 * frog, 1 - .06 * frog, 1); });
  R('jaw', jaw * .22); Mv('jaw', 0, -jaw * .35, 0);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  both(n => { Sc('eye_' + n, 1 + wide * .3, (1 + wide) * open, 1); Mv('eyelid_' + n, 0, -Math.max(0, lid) * 1.5 + Math.max(0, -lid) * .5, 0); Mv('eye_pupil_' + n, look[0], look[1], 0); });
  return P;
}
