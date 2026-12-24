/* ---------- animation: one pose function drives both the viewer and the baked clips ---------- */
const ROOT = 'Titan11_RaketenRoller';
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
const CONDITION = { damage1: { off: [5], hatch: 0 }, damage2: { off: [5, 1], hatch: .15 }, damage3: { off: [5, 1, 3, 6], hatch: .4 },
  damage4: { off: [5, 1, 3, 6, 4, 7], hatch: 1 }, damage5: { off: [1, 2, 3, 4, 5, 6, 7, 8], hatch: 1 }, phase2: { off: [], hatch: 1 }, phase3: { off: [1, 3, 4], hatch: 1 } };
// rest heights of the armour pivots, so a dropped plate can fall to the floor (filled by build)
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
  const jump = (y, x, z) => Mv(ROOT, x || 0, y, z || 0); // hops move wheel and hull together
  const an = per.anticipation, ov = per.overshoot, bo = per.bounce;
  // lean < 0 tips the hull forwards, arm x > 0 swings the arm forwards, hatch 0..1 opens the front like a mouth
  let wheel = 0, lid = 0, wide = 0, look = [0, 0], glow = 0, hatch = 0, wob = 0, spin = 0;
  const squash = k => Sc('body', 1 + .05 * k, 1 - .07 * k, 1 + .05 * k);
  const arm = (x, out, y) => both((n, s) => R('arm_' + n, x, s * (y || 0), s * out));
  const hands = k => both((n, s) => R('hand_' + n, k, 0, 0));
  if (state === 'idle') { // balancing on one wheel: small corrections of wheel and hull
    const b = Math.sin(u * W);
    R('body', .025 * Math.sin(u * W * 2), 0, .025 * Math.sin(u * W - .6)); Mv('body', 0, .28 * b * bo, 0); squash(.25 * b);
    wheel = .12 * Math.sin(u * W * 2 + 1); R('head', .012 * Math.sin(u * W - 1), 0, .025 * Math.sin(u * W - 1.1));
    both((n, s) => { R('arm_' + n, .09 * Math.sin(u * W + (s > 0 ? 1.4 : 0)), 0, s * (.05 + .05 * b)); R('hand_' + n, .1 * Math.sin(u * W * 2 - 1), 0, 0); });
    lid = Math.max(bump(.30, .325, .35, u), bump(.78, .805, .83, u)); look = [.3 * Math.sin(u * W), .14 * Math.sin(u * W * 2)];
    wob = .09; glow = .04 * Math.sin(u * W * 2);
  } else if (state === 'walk') { // heavy roll: two pushes per loop, hull dips into each one
    const step = Math.abs(Math.sin(u * W));
    wheel = -u * W * 2; R('body', -.13 - .05 * step, Math.sin(u * W) * .1, Math.sin(u * W) * .07); Mv('body', 0, -.35 * step * bo, 0); squash(.55 * (1 - step));
    R('head', .04 * step, 0, -Math.sin(u * W - .6) * .05); both((n, s) => { R('arm_' + n, s * .55 * Math.sin(u * W), 0, s * .1); R('hand_' + n, s * .2 * Math.sin(u * W - .8), 0, 0); });
    look = [.1 * Math.sin(u * W), 0]; wob = .16;
  } else if (state === 'alert') {
    const j = bump(0, .2 * an, .5, T), h = bump(.2, .45, 1.2, T);
    squash(j * an); jump(h * 1.9 * bo); R('body', .12 * h); R('head', -.06 * h * ov, 0, 0); Mv('head', 0, .8 * bump(.25, .45, .9, T) * ov, 0);
    arm(.3 * h, .7 * h); wide = .22 * h; lid = -.6 * h; wheel = sm(0, .6, T) * -.8; hatch = .25 * h; wob = .25 * h;
  } else if (state === 'attack') { // wind back, hop high, stomp the wheel down with both fists
    const wind = sm(0, .9, T) * (1 - sm(.9, 1.05, T)), hop = bump(.75, .98, 1.12, T), slam = sm(.98, 1.12, T) * (1 - sm(1.45, 2.3, T));
    jump(3.6 * hop * an); R('body', .24 * wind * an - .36 * slam * ov, 0, Math.sin(T * 34) * .02 * wind);
    squash(.9 * wind + 1.6 * bump(1.1, 1.2, 1.6, T) - .5 * hop); arm(-.7 * wind + 1.05 * slam + 2.2 * hop, .75 * wind + .25 * slam);
    hands(-.4 * slam); glow = .4 * wind; lid = .55 * (wind + slam); hatch = .8 * wind; wheel = .5 * wind; wob = .2 * slam;
  } else if (state === 'attack2') { // rocket dash: crouch, then the thruster kicks the whole titan forwards
    const wind = sm(0, .8, T) * (1 - sm(.8, .95, T)), go = sm(.8, 1.1, T) * (1 - sm(1.5, 2.5, T)), brake = bump(1.45, 1.75, 2.3, T);
    jump(0, Math.sin(T * 44) * .14 * wind, 1.2 * wind - 5.5 * go); R('body', .3 * wind * an - .55 * go + .3 * brake * ov);
    squash(1.1 * wind - .7 * go + .8 * brake); arm(-.9 * wind - 1.3 * go + .9 * brake, .35 * go + .3 * brake);
    wheel = .9 * wind - 9 * sm(.8, 1.6, T) - .4 * sm(1.6, 2.5, T); glow = .5 * wind + .45 * go; lid = .45 * (wind + go); hatch = .3 * go; wob = .3 * go; spin = go;
  } else if (state === 'hit') {
    const k = bump(0, .09, .7, T), j = Math.sin(T * 34) * Math.exp(-T * 6);
    jump(0, j * .3, k * 1.2); R('body', k * .24, 0, j * .1); R('head', k * .08 * ov, 0, j * .12); squash(j); lid = k; arm(.5 * k, .5 * k); wheel = .6 * k; hatch = .35 * k; wob = .4 * k;
  } else if (state === 'stun') { // circles on the spot, loose arms
    R('body', .11 * Math.sin(u * W), 0, .14 * Math.cos(u * W)); R('head', 0, 0, .1 * Math.cos(u * W - .7)); arm(0, .25); both((n, s) => R('arm_' + n, .3 * Math.sin(u * W + s), 0, 0));
    lid = .5; look = [.35 * Math.cos(u * W * 2), .25 * Math.sin(u * W * 2)]; wheel = .25 * Math.sin(u * W); wob = .12;
  } else if (state === 'stunned') { // tips over backwards onto its thruster side and sits
    const k = sm(0, .5, T) * (1 - sm(2.3, 3, T));
    R('body', .5 * k, 0, .12 * k); Mv('body', 0, -.6 * k, 0); R('head', .1 * k, 0, .14 * Math.sin(T * 3) * k); arm(.7 * k, -.1 * k);
    lid = .68 * k; wheel = 1.2 * k; hatch = .9 * k; wob = .06;
  } else if (state === 'death' || state === 'damage5') { // shake, wheel pops loose, hull drops
    const shake = bump(0, .7, 1.0, T), fall = sm(1.0, 1.8, T), after = Math.max(0, T - 1.8), bnc = Math.abs(Math.sin(after * 9)) * Math.exp(-after * 5) * (T > 1.8 ? 1 : 0);
    jump(0, Math.sin(T * 47) * .3 * shake); Sc('body', 1 + .06 * shake, 1 + .06 * shake, 1 + .06 * shake);
    Mv('body', 0, -6.6 * fall + bnc * 1.3, 0); R('body', .3 * fall, 0, .2 * fall);
    Mv('wheel', 7.5 * fall, -1.5 * fall, -1.5 * fall); R('wheel', 0, 0, -1.25 * fall); wheel = -4 * fall;
    Mv('head', -2.0 * fall, 2.2 * bnc + 1.2 * fall, 0); R('head', 0, 0, .75 * fall);
    arm(.5 * fall, .9 * fall); both((n, s) => R('leg_' + n, 0, 0, s * 1.0 * fall));
    lid = sm(.9, 1.5, T); hatch = fall; glow = .45 * shake; wob = .5 * shake;
  } else if (state === 'respawn') {
    const k = sm(.2, 1.0, T), pop = bump(1.0, 1.25, 1.7, T) * .08 * ov, v = Math.max(.01, k + pop);
    Sc(ROOT, v - pop * .6, v + pop, v - pop * .6); lid = 1 - sm(1.0, 1.4, T); wheel = -sm(0, 1.8, T) * W;
  } else if (state === 'victory') { // two hops and one full turn
    const hop = x => Math.max(0, Math.sin(x * Math.PI)), h = hop(sm(.4, 1.2, T)) + hop(sm(1.35, 2.15, T)), up = sm(0, .45, T) * (1 - sm(2.2, 2.8, T)), dip = bump(0, .3, .5, T) + bump(1.15, 1.3, 1.45, T) + bump(2.1, 2.3, 2.6, T);
    squash(dip * an * .9); jump(h * 3.0 * bo); R(ROOT, 0, W * sm(1.35, 2.15, T), 0); R('body', 0, 0, Math.sin(T * 8) * .08 * up);
    arm(2.4 * up, .35 * up + .15 * Math.sin(T * 12) * up); hands(.5 * Math.sin(T * 12) * up); lid = .3 * up; wide = .08 * up; wheel = -sm(.3, 2.3, T) * W * 2; hatch = .6 * up; wob = .3 * up;
  } else if (state === 'taunt') { // honk: taps its front hatch with alternating fists
    const k = sm(0, .4, T) * (1 - sm(1.7, 2.2, T)), w = Math.sin(T * 10.5);
    R('body', .06 * k, .18 * w * k, .07 * w * k); both((n, s) => R('arm_' + n, (.95 + .35 * s * w) * k, -s * .55 * k, s * .25 * k)); R('head', 0, 0, -.09 * w * k); lid = .35 * k; hatch = .5 * Math.abs(w) * k; wheel = .3 * w * k; wob = .15 * k;
  } else if (state === 'entrance') { // drops from the sky, bounces, roars
    const down = sm(0, 1.4, T), land = bump(1.35, 1.55, 2.0, T), roar = bump(1.8, 2.25, 3.35, T), sh = Math.sin(T * 40) * roar;
    jump(16 * (1 - down * down), sh * .12); squash(1.7 * land - .5 * (1 - down)); R('body', -.1 * (1 - down) + .18 * roar);
    Mv('head', 0, .9 * roar * ov, 0); arm(1.0 * roar + .4 * (1 - down), 1.0 * roar + .9 * (1 - down));
    lid = 1 - sm(.9, 1.3, T); wide = .16 * roar; wheel = -sm(0, 1.4, T) * W * 3; hatch = roar; glow = .35 * roar; wob = .35 * land;
  } else if (state === 'phase2' || state === 'phase3' || state === 'enrage') {
    const k = bump(0, .7, S.d, T), fast = state === 'enrage' ? 2 : 1, sh = Math.sin(T * 36) * k;
    squash(.9 * bump(0, .35, .8, T)); jump(1.3 * k, sh * .12 * fast); R('body', .14 * k, sh * .05 * fast, 0); Mv('head', 0, .7 * k + .2 * Math.abs(sh), 0);
    arm(.4 * k, .9 * k); hands(sh * .3); lid = .45 * k; wheel = -sm(0, S.d, T) * W * fast; glow = .35 * k * fast; wob = .3 * k; hatch = .5 * k;
  } else if (state.indexOf('damage') === 0) {
    const lv = +state.slice(6), k = bump(0, .12, S.d, T), j = Math.sin(T * 28) * Math.exp(-T * 4) * lv * .4;
    R('body', k * .06 * lv, 0, j * .07); Mv('head', 0, k * .25 * lv, 0); jump(0, j * .25); lid = .2 * lv * k; arm(.1 * lv * k, .08 * lv * k); wob = .08 * lv;
  }
  /* lasting damage / phase condition: plates fall off in the state that causes it, then stay gone */
  const c = cond || CONDITION[state];
  if (c && state !== 'death') {
    const f = cond ? 1 : sm(S.w * .5, S.w + S.a, T), old = +state.slice(6) > 1 && /^damage/.test(state) ? CONDITION['damage' + (+state.slice(6) - 1)].off : [];
    for (const i of c.off) { const n = 'armor_plate_' + i;
      // a lost plate stays where it landed (shrunk away), so no later cross fade has to fly it back and forth
      const k = cond || old.includes(i) ? 1 : f, side = i === 3 || i === 6 ? -1 : 1, gone = 1 - .999 * sm(.82, 1, k);
      Mv(n, side * 2.4 * k, -((REST[n] || 15) - 1) * k * k * .9, -2.0 * k); R(n, 1.8 * k, side * k, side * 2.2 * k); Sc(n, gone, gone, gone); }
    hatch = Math.max(hatch, c.hatch * f); R('gap_gear_L', 0, 0, T * 1.5); R('gap_gear_R', 0, 0, -T * 1.5);
    const w = Math.min(1, c.off.length / 6) * f; // worn out posture grows with lost plates
    R('body', -.07 * w, 0, .08 * w); R('head', 0, 0, -.09 * w); R('arm_R', 0, 0, -.2 * w); R('arm_L', .25 * w, 0, 0); lid += .3 * w;
  }
  if (state === 'death') { const f = 1 - .99 * sm(2.6, 3.2, T); Sc(ROOT, f, f, f); }
  /* shared secondary motion */
  R('wheel', wheel, 0, 0); R('hatch_door_L', 0, 1.9 * hatch, 0); R('hatch_door_R', 0, -1.9 * hatch, 0);
  R('antenna', wob * Math.sin(T * 9), 0, wob * 1.5 * Math.sin(T * 7 + 1));
  both((n, s) => R('leg_' + n, 0, 0, s * wob * .06 * Math.sin(T * 8)));
  Sc('thruster', 1 + spin * .12 * Math.abs(Math.sin(T * 25)), 1 + spin * .12 * Math.abs(Math.sin(T * 25)), 1);
  for (const n of ['weak_core_1', 'weak_core_2', 'weak_core_3']) Sc(n, 1 + glow, 1 + glow, 1 + glow);
  const open = Math.max(.08, 1 - Math.max(0, Math.min(1, lid)) * .92);
  Sc('eye', 1 + wide * .4, (1 + wide) * open, 1); Mv('eyelid', 0, -Math.max(0, Math.min(1, lid)) * 2.1 + Math.max(0, -lid) * .5, 0); Mv('eye_pupil', look[0], look[1], 0); Mv('eye_iris', look[0] * .6, look[1] * .6, 0);
  return P;
}

