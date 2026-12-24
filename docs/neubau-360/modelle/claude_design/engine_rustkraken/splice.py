"""Builds model.js, view.js, board.html and build.js for the RustKraken from the StormAdmiral engine."""
import io, os, shutil
D = os.path.dirname(os.path.abspath(__file__))
rd = lambda p: io.open(os.path.join(D, p), encoding='utf-8').read()
def wr(p, s): io.open(os.path.join(D, p), 'w', encoding='utf-8', newline='\n').write(s)

def cut(src, start, end, new):
    a = src.index(start); b = src.index(end, a)
    return src[:a] + new + src[b:]

def rep(src, old, new, count=1):
    n = src.count(old)
    if n < 1: raise SystemExit('missing: ' + old[:80])
    return src.replace(old, new) if count == 0 else src.replace(old, new, count)

B = '../engine_stormadmiral/'
m = rd(B + 'model.js')
spec = """const SPEC = {
  id: 'Boss_RustKraken', name: 'RustKraken', type: 'BOSS', seed: 31,
  size: [12, 14, 12], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', mouth: 'FF7A1A' },
  palette: { orange: 'D96A28', rust: 'A9491F', brass: 'D79E38', gold: 'E8B84A', sucker: 'EDBB7C', cream: 'FBEFD0', red: 'C8372B', iris: 'F5B81F', dark: '3B2228', white: 'FFFFFF' },
  personality: { speed: .9, bounce: 1.1, anticipation: 1.1, overshoot: 1.3 },
  sound: { hum: 48, clonk: 175, whine: 160 }
};

"""
m = cut(m, 'const SPEC = {', '/* ---------- small maths', spec)
m = rep(m, '/* StormAdmiral engine, part 1', '/* RustKraken engine, part 1')
m = cut(m, '/* ---------- builder ---------- */', 'function bounds(tris)', rd('part_build.js'))
m = cut(m, '// Lasting condition per phase' if '// Lasting condition per phase' in m else 'const CONDITION = {', '/* ---------- GLB export', rd('part_pose.js'))
m = cut(m, 'const PAIRED = [', 'const NEEDCLIPS', """const LEGPARTS = ['leg', 'leg_ring', 'leg_light', 'tip', 'knee_band', 'suckers'];
const PAIRED = ['eye', 'eye_pupil', 'eye_glint', 'eye_ring', 'eye_lid', 'goggle_knob', 'arm', 'forearm', 'shoulder', 'elbow', 'suckers_arm'].concat(...['front', 'side', 'back'].map(k => LEGPARTS.map(p => p + '_' + k)));
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'propeller', 'prop_shaft', 'head_pipe', 'back_pipe', 'gauge_ring', 'gauge_face', 'gauge_needle', 'chest_gear', 'back_gear', 'collar', 'mouth', 'mouth_inner'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
""")
m = rep(m, "const DECOR = /rivets|bands|trim|gear|cuff|glass|porthole|light|ring|decal|bolt|badge|mouth|lid|brow/;",
        "const DECOR = /rivets|bands|seams|gear|light|ring|knob|glint|lid|mouth|needle|patch|suckers|band/;")
m = rep(m, "['body', 'head_or_core', 'hat', 'wheel']", "['body', 'head_or_core', 'forearm_L', 'tip_side_L']", 0)
# tentacle pairs carry a little seeded jitter in their angle, so symmetry is measured on size and height
m = rep(m, "Math.abs(p.bounds.min[1] - q.bounds.min[1]) * (n === 'foot' || n === 'leg' ? 1 : 0)); }", "Math.abs(p.bounds.min[1] - q.bounds.min[1])); }")
# both eye glints sit on the same side of their pupil (one light source), so they are not a mirrored pair
m = rep(m, "if (!p || !q) continue; pairs++;", "if (!p || !q || n === 'eye_glint') continue; pairs++;")
m = rep(m, "const tip = add(p, mul(n, .22));", "const tip = add(p, mul(n, .22));") if False else m
m = rep(m, "base = sub(p, mul(n, .06)), tip = add(p, mul(n, .22));", "base = sub(p, mul(n, .06)), tip = add(p, mul(n, .11));")
m = rep(m, "if (dot(g.n, f.n) > .69)", "if (dot(g.n, f.n) > (p.smooth ? .3 : .69))")
m = rep(m, "const PAIRED = ['eye', 'eye_pupil',", "const PAIRED = ['eye', 'eye_iris', 'eye_pupil',")
wr('model.js', m)

v = rd(B + 'view.js')
v = rep(v, '/* StormAdmiral engine, part 2', '/* RustKraken engine, part 2')
v = cut(v, 'const PALETTES = {', '/* ---------- matrices', """const PALETTES = { Original: {}, Lava: { orange: 'B93426', rust: '6E1F22', brass: 'F08A2C', gold: 'FFB23C' },
  Ice: { orange: '5A9BC4', rust: '33618C', brass: 'D5E4F0', gold: 'EAF4FF', sucker: 'BFE3F5' },
  Swamp: { orange: '6E8F3A', rust: '46602A', brass: 'C7A35A', gold: 'DCC070', sucker: 'D9D79A' } };

""")
events = """  /* events that depend on animation time: footsteps, impacts, bursts */
  function splash(z, r, n) { for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; parts.emit('water', Math.cos(a) * r, .35, z + Math.sin(a) * r, 5, 1); } }
  // world position of a point given relative to a part's pivot
  function at_(name, x, y, z) { const w = world[model.idx[name]]; return [w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13], w[2] * x + w[6] * y + w[10] * z + w[14]]; }
  function chimney(name) { const p = model.map[name]; return at_(name, (name === 'head_pipe' ? p.bounds.min[0] + .4 : p.bounds.min[0] + .5) - p.pivot[0], p.bounds.max[1] - p.pivot[1], (p.bounds.max[2] - .5) - p.pivot[2]); }
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && [.3, .95, 1.6, 2.25].some(at)) { audio.play('step'); const f = posOf(T < 1.3 ? 'tip_front_L' : 'tip_front_R'); parts.emit('dust', f[0], .3, f[2] - 1, 5, 6); }
    if (s === 'attack' && at(1.38)) { audio.play('swoosh'); audio.play('clank'); cam.shake = .5; const c = posOf('weak_core_1'), d = .6, tz = -12, g = 10;
      ball = { x: c[0], y: c[1], z: c[2] - .8, vx: -c[0] / d, vy: (.4 - c[1] + .5 * g * d * d) / d, vz: (tz - c[2] + .8) / d, t: 0 }; parts.shoot(ball.x, ball.y, ball.z, ball.vx, ball.vy, ball.vz); parts.emit('star', ball.x, ball.y, ball.z, 5, 6); parts.emit('smoke', ball.x, ball.y, ball.z, 3, 10); }
    if (s === 'attack2' && at(1.42)) { audio.play('stomp'); audio.play('splash'); ring.on = 2; ring.t = 0; ring.z = -5; cam.shake = .8; splash(-5, 3.5, 24); parts.emit('dust', 0, .4, -5, 13, 18); parts.emit('star', 0, 1, -6, 4, 6); }
    if (s === 'death' && at(1.2)) { audio.play('pop'); audio.play('coins'); cam.shake = .8; parts.emit('shard', 0, 8, -1, 14, 24); parts.emit('smoke', 0, 6, 0, 6, 18); parts.emit('star', 0, 9, -3, 7, 10); parts.emit('coin', 0, 10, -1.5, 11, 24); }
    if (s === 'entrance' && at(1.9)) { audio.play('roar'); audio.play('thunder'); cam.shake = .8; parts.emit('dust', 0, .4, 0, 15, 24); for (const n of ['head_pipe', 'back_pipe']) { const c = chimney(n); parts.emit('smoke', c[0], c[1], c[2], 3, 10); } }
    if (s === 'respawn' && at(1.1)) { audio.play('jingle'); parts.emit('star', 0, 8, -3, 7, 14); }
    if ((s === 'phase2' && at(.8)) || (s === 'phase3' && at(.8))) { audio.play('clank'); audio.play('thunder'); cam.shake = .6; parts.emit('spark', 0, 4.7, -3, 12, 20); parts.emit('dust', 0, .3, 0, 12, 18); if (s === 'phase3') parts.emit('star', 0, 9, -3.4, 8, 14); }
    if (s === 'enrage' && at(.8)) { cam.shake = .7; audio.play('thunder'); parts.emit('spark', 0, 9, -3.2, 14, 24); }
    if (s === 'taunt' && (at(1.36) || at(1.93))) { audio.play('toot'); const c = chimney('head_pipe'); parts.emit('smoke', c[0], c[1], c[2], 2, 6); }
    prevU = T;
  }
  function ambient(dt) {
    if (ball) { ball.t += dt * ui.speed; const t = ball.t, x = ball.x + ball.vx * t, y = ball.y + ball.vy * t - 5 * t * t, z = ball.z + ball.vz * t;
      if (t >= .6) { parts.emit('smoke', x, .7, z, 7, 14); parts.emit('spark', x, .6, z, 10, 12); parts.emit('dust', x, .3, z, 7, 10); ring.on = 2; ring.t = 0; ring.z = z; audio.play('splash'); cam.shake = .5; ball = null; }
      else parts.emit('smoke', x, y, z, 1.2, 1); }
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3; emitT = hot ? .12 : ctrl.phase === 2 ? .18 : .42;
    for (const n of ['head_pipe', 'back_pipe']) if (Math.random() < .75) { const c = chimney(n); parts.emit('smoke', c[0], c[1] + .2, c[2], ctrl.phase > 1 ? 2.2 : .6, ctrl.phase > 1 ? 2 : 1); }
    if (ctrl.phase === 2 && Math.random() < .5) { const s = Math.random() < .5 ? -1 : 1; parts.emit('smoke', s * 3.2, 9.6 + Math.random(), -1, 1.5, 2); }
    if (ctrl.state === 'idle' && Math.random() < .12) audio.play(Math.random() < .5 ? 'psst' : 'gurgle');
    if (ctrl.phase > 1) for (const n of ['leg_light_front_L', 'leg_light_front_R', 'leg_light_side_L', 'leg_light_side_R']) { const f = posOf(n); if (Math.random() < .5) parts.emit('charge', f[0], f[1], f[2], 2.5, 1); }
    if (ctrl.phase === 3) { for (let k = 0; k < 2; k++) parts.emit('star', (Math.random() - .5) * 9, 2 + Math.random() * 9, -3.5 + Math.random(), .4, 1); const f = posOf('weak_core_3'); parts.emit('spark', f[0], f[1], f[2] - .5, 6, 2); }
    if ((ctrl.state === 'attack' && ctrl.t < 1.3) || (ctrl.state === 'attack2' && ctrl.t < 1.25)) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - .8, 4, 6); }
  }

"""
v = cut(v, '  /* events that depend on animation time', '  const VP = new Float32Array(16)', events)
v = rep(v, "!/wheel|back_gear|cloud|hat/.test", "!/propeller|gear|needle/.test")
v = rep(v, "if (/^eye_pupil_[LR]$/.test(p.name)", "if (/^eye_iris_[LR]$/.test(p.name)")
v = rep(v, "t3[0] += Math.sin(cam.yaw) * .06; t3[1] += clamp(cam.pitch, -.2, .6) * .09;", "t3[0] += Math.sin(cam.yaw) * .14; t3[1] += clamp(cam.pitch, -.2, .6) * .2;")
v = rep(v, "t3[1] += (c[1] - 7)", "t3[1] += (c[1] - 7)")
v = rep(v, "if (line && /rivets|mouth|bolt$/.test(p.name)) return;", "if (line && /rivets|mouth|needle|glint|seams/.test(p.name)) return;")
v = rep(v, "if (!p.glow || !/^weak_core|^eye_[LR]$|^spyglass_lens$|^knee_light/.test(p.name) || ui.hidden[p.name] || g > 7) return;",
        "if (!p.glow || !/^weak_core_[12]|^weak_core_3|^eye_[LR]$|^leg_light_(front|side)/.test(p.name) || ui.hidden[p.name] || g > 7 || (p.name === 'weak_core_3' && ctrl.phase !== 3)) return;")
v = rep(v, "w[14] + (p.name === 'weak_core_2' ? .7 : -.6)", "w[14] + (p.name === 'weak_core_2' ? .8 : -.7)")
v = rep(v, "(eyeP ? (ctrl.phase === 3 ? 1.5 : .8) : ctrl.phase > 1 ? 2.3 : 1.2) * ui.size",
        "(eyeP ? (ctrl.phase === 3 ? 2.2 : .7) : p.name.startsWith('leg') ? (ctrl.phase > 1 ? 1.9 : .9) : ctrl.phase > 1 ? 2.8 : 1.7) * ui.size")
v = rep(v, "ring.on = 1; ring.t = 0; ring.z = -11;", "ring.on = 1; ring.t = 0; ring.z = -12;")
v = rep(v, "ring.on = 1; ring.t = 0; ring.z = -3;", "ring.on = 1; ring.t = 0; ring.z = -5;")
v = rep(v, "c.dist * ui.size *", "c.dist * ui.size * (!view && ctrl.state === 'entrance' && !ui.reduce ? 1 + .35 * (1 - sm(ctrl.t / 1.9)) : 1) *")
v = rep(v, "y: 15.2, z: -2,", "y: 15.6, z: -2,")
v = rep(v, "splash: p => { noise(.5, .35, 1400);", "gurgle: p => { for (let i = 0; i < 3; i++) tone((150 + i * 45) * p, 'sine', .14, .09, 320, i * .09); },\n    toot: p => { tone(330 * p, 'square', .28, .14, 350); tone(415 * p, 'square', .28, .1, 440); },\n    splash: p => { noise(.5, .35, 1400);")
wr('view.js', v)

b = rd(B + 'board.html')
b = rep(b, 'StormAdmiral showcase', 'RustKraken showcase')
b = rep(b, 'StormAdmiral - arena boss', 'RustKraken - arena boss')
b = rep(b, '3D view of StormAdmiral.', '3D view of RustKraken.')
b = rep(b, 'Reference turnaround of the teal and brass admiral robot, front side and back', 'Reference turnaround of the orange steam octopus, front side and back')
wr('board.html', b)
wr('build.js', rd(B + 'build.js').replace('StormAdmiral', 'RustKraken'))
shutil.copy(os.path.join(D, B + 'export.js'), os.path.join(D, 'export.js'))
print('ok')
