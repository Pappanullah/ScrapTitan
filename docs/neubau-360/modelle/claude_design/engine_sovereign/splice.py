"""Builds model.js, view.js, board.html and build.js for the CoreSovereign from the StormAdmiral engine plus the part files."""
import io, os
D = os.path.dirname(os.path.abspath(__file__))
rd = lambda p: io.open(os.path.join(D, p), encoding='utf-8').read()
def wr(p, s): io.open(os.path.join(D, p), 'w', encoding='utf-8', newline='\n').write(s)
def cut(src, start, end, new):
    a = src.index(start); b = src.index(end, a)
    return src[:a] + new + src[b:]
def rep(src, old, new, count=1):
    if src.count(old) < 1: raise SystemExit('missing: ' + old[:70])
    return src.replace(old, new) if count == 0 else src.replace(old, new, count)
B = '../engine_stormadmiral/'

m = rd(B + 'model.js')
spec = """const SPEC = {
  id: 'Boss_CoreSovereign', name: 'CoreSovereign', type: 'BOSS', seed: 24,
  // Height is the brief's 14. Width and depth follow the reference (brief guide value was 12 x 14 x 12).
  size: [8.85, 14, 5.11], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { navy: '4A4180', navyDark: '342E62', gold: 'EDB94A', goldDeep: 'C9862C', pink: 'D9428C', magenta: '8E2D6B', brown: '9C5B3C', copper: 'B8693C', blush: 'E0699E', white: 'F6F4FF', pupil: '1D1934' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 48, clonk: 175, whine: 150 }
};

"""
m = cut(m, 'const SPEC = {', '/* ---------- small maths', spec)
m = m.replace('StormAdmiral', 'CoreSovereign')
m = cut(m, '/* ---------- extra geometry for the CoreSovereign', 'function bounds(tris)', rd('part_build.js'))
m = cut(m, 'const CONDITION = {', '/* ---------- GLB export', rd('part_pose.js'))
m = rep(m, "alert: { d: 1.4, w: .3, a: .4, r: .7 }, attack: { d: 2.8, w: 1.2, a: .35, r: 1.25 }, attack2: { d: 3.0, w: 1.3, a: .5, r: 1.2 },",
           "alert: { d: 1.4, w: .3, a: .4, r: .7 }, attack: { d: 3.0, w: 1.4, a: .3, r: 1.3 }, attack2: { d: 3.2, w: 1.5, a: .5, r: 1.2 },")
m = rep(m, "walk: { d: 2.6, loop: 1, w: 0, a: 2.6, r: 0 }", "walk: { d: 3.0, loop: 1, w: 0, a: 3.0, r: 0 }")
m = cut(m, 'const PAIRED = [', 'const NEEDCLIPS', """const PAIRED = ['eye', 'eye_pupil', 'eye_lid', 'brow', 'ear_gear', 'pipe', 'pipe_rim', 'pauldron', 'pauldron_rim', 'pauldron_gear', 'shoulder_light', 'arm', 'elbow_light', 'forearm', 'cuff', 'hand', 'rope', 'rope_tips', 'leg', 'knee', 'knee_light', 'shin', 'foot', 'foot_trim'];
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'chest_gear', 'back_gear', 'crown', 'crown_gears', 'jaw_guard', 'mouth', 'cheeks', 'belt', 'cape', 'orb_1', 'orb_2', 'orb_3', 'orb_4', 'eye_glint_L', 'eye_glint_R'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
""")
m = cut(m, 'const DECOR = ', 'function selfTest', "const DECOR = /trim|gear|cuff|light|ring|rim|tips|glint|mouth|cheeks|lid|brow/;\n")
m = rep(m, "['body', 'head_or_core', 'hat', 'wheel']", "['body', 'head_or_core', 'crown', 'rope_L']", 0)
wr('model.js', m)

v = rd(B + 'view.js').replace('StormAdmiral', 'CoreSovereign')
v = cut(v, 'const PALETTES = {', '/* ---------- matrices', """const PALETTES = { Original: {}, Ember: { navy: '7E2F38', navyDark: '561F2A', pink: 'F0782E', magenta: '8A3420', blush: 'F08A5A' },
  Frost: { navy: '2F6C92', navyDark: '1F4C6E', pink: '6FD2E8', magenta: '2A5E8C', gold: 'D9E4F0', goldDeep: 'A9BCD2', brown: '6E86A6' },
  Jade: { navy: '2E6E55', navyDark: '1E4C3C', pink: 'E8C04A', magenta: '3F7A34', blush: 'D98A6A' } };

""")
v = rep(v, "!/wheel|back_gear|cloud|hat/.test", "!/chest_gear|back_gear|orb|crown/.test")
events = """  /* events that depend on animation time: footsteps, impacts, bursts */
  function splash(z, r, n) { for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; parts.emit('spark', Math.cos(a) * r, .45, z + Math.sin(a) * r, 5, 1); parts.emit('dust', Math.cos(a) * r, .3, z + Math.sin(a) * r, 3, 1); } }
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.75) || at(2.25))) { audio.play('step'); const f = posOf(at(.75) ? 'foot_L' : 'foot_R'); parts.emit('dust', f[0], .3, f[2] - .8, 5, 8); if (!ui.reduce) cam.shake = Math.max(cam.shake, .2); }
    if (s === 'attack' && at(1.0)) audio.play('swoosh');
    if (s === 'attack' && at(1.6)) { audio.play('stomp'); audio.play('clank'); cam.shake = .9; ring.on = 2; ring.t = 0; ring.z = -3.6; splash(-3.6, 3.2, 20); parts.emit('dust', 0, .4, -3.6, 13, 18); parts.emit('star', 0, 1, -4, 5, 8); }
    if (s === 'attack2' && at(1.62)) { audio.play('swoosh'); audio.play('clank'); cam.shake = .6; const c = posOf('weak_core_1'), d = .6, tz = -11, g = 10;
      ball = { x: c[0], y: c[1], z: c[2] - 1, vx: -c[0] / d, vy: (.4 - c[1] + .5 * g * d * d) / d, vz: (tz - c[2] + 1) / d, t: 0 }; parts.shoot(ball.x, ball.y, ball.z, ball.vx, ball.vy, ball.vz); parts.emit('star', ball.x, ball.y, ball.z, 6, 8); parts.emit('spark', ball.x, ball.y, ball.z, 8, 12); }
    if (s === 'death' && at(1.2)) { audio.play('pop'); audio.play('coins'); cam.shake = .8; parts.emit('shard', 0, 8, -1, 14, 24); parts.emit('smoke', 0, 6, 0, 6, 18); parts.emit('star', 0, 9, -2.5, 7, 10); parts.emit('coin', 0, 10, -1.5, 11, 24); }
    if (s === 'entrance' && at(1.9)) { audio.play('roar'); audio.play('thunder'); cam.shake = .8; parts.emit('dust', 0, .4, 0, 15, 24); parts.emit('spark', 0, 8, -2.6, 12, 20); }
    if (s === 'respawn' && at(1.1)) { audio.play('jingle'); parts.emit('star', 0, 8, -3, 7, 14); }
    if ((s === 'phase2' && at(.8)) || (s === 'phase3' && at(.8))) { audio.play('clank'); audio.play('thunder'); cam.shake = .6; parts.emit('spark', 0, 8, -2.8, 12, 20); parts.emit('dust', 0, .3, 0, 12, 18); if (s === 'phase3') { splash(0, 4, 24); parts.emit('star', 0, 13, -1.5, 8, 14); } }
    if (s === 'enrage' && at(.8)) { cam.shake = .7; audio.play('thunder'); parts.emit('spark', 0, 9, -2.8, 14, 24); }
    if (s === 'taunt' && (at(.8) || at(1.6))) audio.play('clonk');
    prevU = T;
  }
  function ambient(dt) {
    if (ball) { ball.t += dt * ui.speed; const t = ball.t, x = ball.x + ball.vx * t, y = ball.y + ball.vy * t - 5 * t * t, z = ball.z + ball.vz * t;
      if (t >= .6) { parts.emit('spark', x, .6, z, 11, 24); parts.emit('star', x, .8, z, 8, 10); parts.emit('dust', x, .3, z, 7, 12); ring.on = 2; ring.t = 0; ring.z = z; audio.play('splash'); cam.shake = .5; ball = null; }
      else { parts.emit('charge', x, y, z, 1.2, 4); parts.emit('star', x, y, z, .8, 1); } }
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3; emitT = hot ? .14 : .36;
    for (const n of ['pipe_rim_L', 'pipe_rim_R']) { const i = model.idx[n], p = model.parts[i], w = world[i], y = p.bounds.max[1] - p.pivot[1];
      if (Math.random() < .7) parts.emit('smoke', w[4] * y + w[12], w[5] * y + w[13], w[6] * y + w[14], .6, 1); }
    if (ctrl.state === 'idle' && Math.random() < .15) audio.play('psst');
    if (ctrl.phase === 2) for (let k = 0; k < 3; k++) { const a = clock * 4 + k * 2.1; parts.emit('wind', Math.cos(a) * 4.4, 2 + k * 3.4, Math.sin(a) * 4.4, 1.5, 1); }
    if (ctrl.phase === 3) { const a = clock * 5; parts.emit('star', Math.cos(a) * 1.8, 13.2 + Math.random(), Math.sin(a) * 1.8, .6, 2); parts.emit('spark', Math.cos(a) * 4.2, .4, Math.sin(a) * 4.2, 3.5, 3);
      for (const n of ['knee_light_L', 'knee_light_R']) { const f = posOf(n); parts.emit('star', f[0] + (Math.random() - .5), f[1] + Math.random(), f[2] - .4, .5, 1); } }
    if (ctrl.state === 'attack' && ctrl.t < 1.45) for (const n of ['hand_L', 'hand_R']) { const c = posOf(n); parts.emit('charge', c[0], c[1], c[2] - .5, 3, 4); }
    if (ctrl.state === 'attack2' && ctrl.t < 1.55) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - 1, 4.5, 8); }
  }

"""
v = cut(v, '  /* events that depend on animation time', '  const VP = new Float32Array(16)', events)
v = rep(v, "if (line && /rivets|mouth|bolt$/.test(p.name)) return;", "if (line && /trim|mouth|glint|cheeks/.test(p.name)) return;")
v = rep(v, "model.parts.forEach((p, i) => { if (!p.glow || !/^weak_core|^eye_[LR]$|^spyglass_lens$|^knee_light/.test(p.name) || ui.hidden[p.name] || g > 7) return;",
           "model.parts.forEach((p, i) => { if (!p.glow || !/^weak_core|^eye_[LR]$|^orb_[12]$|^knee_light/.test(p.name) || ui.hidden[p.name] || g > 7) return;")
v = rep(v, "w[14] + (p.name === 'weak_core_2' ? .7 : -.6)", "w[14] + (p.name === 'weak_core_2' ? .7 : -.6)")
v = rep(v, "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -11;", "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -3.6;")
v = rep(v, "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -3; }", "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -11; }")
wr('view.js', v)

b = rd(B + 'board.html').replace('StormAdmiral', 'CoreSovereign')
b = rep(b, 'Reference turnaround of the teal and brass admiral robot, front side and back', 'Reference turnaround of the purple and gold ruler boss, front side and back')
wr('board.html', b)
wr('build.js', rd(B + 'build.js').replace('StormAdmiral', 'CoreSovereign'))
wr('export.js', rd(B + 'export.js'))
print('ok')
