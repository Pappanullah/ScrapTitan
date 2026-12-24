"""Builds model.js, view.js, board.html and build.js for the ClockworkSphinx from the StormAdmiral engine plus the part files."""
import io, os
D = os.path.dirname(os.path.abspath(__file__))
rd = lambda p: io.open(os.path.join(D, p), encoding='utf-8').read()
def wr(p, s): io.open(os.path.join(D, p), 'w', encoding='utf-8', newline='\n').write(s)

def cut(src, start, end, new):
    a = src.index(start); b = src.index(end, a)
    return src[:a] + new + src[b:]

def rep(src, old, new, count=1):
    if src.count(old) < 1: raise SystemExit('missing: ' + old[:80])
    return src.replace(old, new) if count == 0 else src.replace(old, new, count)

# ---------- model ----------
m = rd('../engine_stormadmiral/model.js')
spec = """const SPEC = {
  id: 'Boss_ClockworkSphinx', name: 'ClockworkSphinx', type: 'BOSS', seed: 12,
  size: [12, 14, 12], guideSize: [12, 14, 12], budget: 5000, partCap: 700,
  glow: { core: '7FE8FF', eye: 'FFF0A0' },
  palette: { gold: 'EDB436', copper: 'BE6A2C', cream: 'F7E9BE', brown: '70401F', white: 'FFFAEC', tongue: 'FF7A1A', pupil: '2B1A12' },
  personality: { speed: .9, bounce: 1, anticipation: 1, overshoot: 1.25 },
  sound: { hum: 62, clonk: 190, whine: 175 }
};

"""
m = cut(m, 'const SPEC = {', '/* ---------- small maths', spec)
m = rep(m, '/* StormAdmiral engine, part 1', '/* ClockworkSphinx engine, part 1')
m = cut(m, '/* ---------- builder ---------- */', 'function bounds(tris)', rd('part_build.js'))
m = cut(m, 'const CONDITION = ', '/* ---------- GLB export', rd('part_pose.js'))
m = cut(m, 'const PAIRED = [', 'const NEEDCLIPS', """const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eye_lid', 'brow', 'head_knob', 'pipe', 'wing_arm', 'wing_gear', 'wing_feathers', 'wing_tips', 'front_leg', 'front_gear', 'front_paw', 'hind_leg', 'hind_gear', 'hind_paw'];
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'clock_face', 'clock_face_rage', 'clock_numbers', 'hand_hour', 'hand_minute', 'mouth', 'mouth_inner', 'teeth', 'headdress', 'headdress_stripes', 'chest_gear', 'tail_1', 'tail_2', 'tail_bell'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
""")
m = rep(m, "const DECOR = /rivets|bands|trim|gear|cuff|glass|porthole|light|ring|decal|bolt|badge|mouth|lid|brow/;",
        "const DECOR = /rivets|bands|numbers|hand_|gear|hub|clapper|teeth|mouth|lid|brow|ring/;")
m = rep(m, "Math.max(...['body', 'head_or_core', 'hat', 'wheel'].map(n => model.map[n].triCount))",
        "Math.max(...['body', 'headdress', 'headdress_stripes', 'wing_feathers_L'].map(n => model.map[n].triCount))", 0)
m = rep(m, "Math.abs(p.bounds.min[1] - q.bounds.min[1]) * (n === 'foot' || n === 'leg' ? 1 : 0)); }",
        "Math.abs(p.bounds.min[1] - q.bounds.min[1]) * (/paw/.test(n) ? 1 : 0)); }")
wr('model.js', m)

# ---------- viewer ----------
v = rd('../engine_stormadmiral/view.js')
v = rep(v, '/* StormAdmiral engine, part 2', '/* ClockworkSphinx engine, part 2')
v = cut(v, 'const PALETTES = {', '/* ---------- matrices', """const PALETTES = { Original: {}, Ember: { gold: 'E0662C', copper: '8C2F24', cream: 'FFD9B0', brown: '4A1E1A' },
  Frost: { gold: 'B9D2E8', copper: '4F7CB0', cream: 'F2FAFF', brown: '27466B' },
  Jade: { gold: '63BC7C', copper: '2F7A68', cream: 'EAF7D0', brown: '1F4A3C' } };

""")
v = rep(v, "!/wheel|back_gear|cloud|hat/.test", "!/hand_|gear|wing|knob|clapper/.test")
v = rep(v, "ball: { c: [.45, .9, 1], sh: 0, g: 10, life: .62, size: 3.0 },", "ball: { c: [.55, .95, 1], sh: 0, g: 10, life: .62, size: 3.0 },")
v = rep(v, "shard: { c: [.3, .8, .9], sh: 2,", "shard: { c: [.95, .72, .22], sh: 2,")
v = rep(v, "d.set([x, y, z, .45, .9, 1, 0, 0], i * 8)", "d.set([x, y, z, .55, .95, 1, 0, 0], i * 8)")

events = """  /* events that depend on animation time: footsteps, ticks, impacts, bursts */
  function burst(z, r, n) { for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; parts.emit('dust', Math.cos(a) * r, .35, z + Math.sin(a) * r, 5, 1); } }
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.65) || at(1.95))) { audio.play('step'); for (const n of at(.65) ? ['front_paw_L', 'hind_paw_R'] : ['front_paw_R', 'hind_paw_L']) { const f = posOf(n); parts.emit('dust', f[0], .3, f[2] - 1, 5, 6); } if (!ui.reduce) cam.shake = Math.max(cam.shake, .2); }
    if (s === 'idle' && (at(.02) || at(1) || at(2) || at(3))) audio.play('tick');
    if (s === 'attack' && at(1.38)) { audio.play('chime'); audio.play('swoosh'); cam.shake = .5; const c = posOf('weak_core_1'), d = .6, tz = -13, g = 10;
      ball = { x: c[0], y: c[1], z: c[2] - 1, vx: -c[0] / d, vy: (.4 - c[1] + .5 * g * d * d) / d, vz: (tz - c[2] + 1) / d, t: 0 }; parts.shoot(ball.x, ball.y, ball.z, ball.vx, ball.vy, ball.vz); parts.emit('star', ball.x, ball.y, ball.z, 5, 6); parts.emit('smoke', ball.x, ball.y, ball.z, 3, 8); }
    if (s === 'attack2' && at(1.42)) { audio.play('stomp'); audio.play('chime'); ring.on = 2; ring.t = 0; ring.z = -5; cam.shake = .8; burst(-5, 3.5, 24); parts.emit('spark', 0, .6, -6, 12, 16); parts.emit('star', 0, 1, -6, 4, 6); }
    if (s === 'death' && at(1.2)) { audio.play('pop'); audio.play('coins'); cam.shake = .8; parts.emit('shard', 0, 8, -2, 14, 24); parts.emit('smoke', 0, 6, 0, 6, 18); parts.emit('star', 0, 9, -4, 7, 10); parts.emit('coin', 0, 10, -2, 11, 24); }
    if (s === 'entrance' && at(1.9)) { audio.play('roar'); audio.play('chime'); cam.shake = .8; parts.emit('dust', 0, .4, 0, 15, 24); parts.emit('spark', 0, 10, -6, 12, 20); }
    if (s === 'respawn' && at(1.1)) { audio.play('jingle'); parts.emit('star', 0, 8, -4, 7, 14); }
    if ((s === 'phase2' && at(.8)) || (s === 'phase3' && at(.8))) { audio.play('clank'); audio.play('chime'); cam.shake = .6; parts.emit('spark', 0, 10, -6, 12, 20); parts.emit('dust', 0, .3, 0, 12, 18); if (s === 'phase3') parts.emit('star', 0, 10, -6, 9, 16); }
    if (s === 'enrage' && at(.8)) { cam.shake = .7; audio.play('chime'); parts.emit('spark', 0, 11, -6, 14, 24); }
    if (s === 'taunt' && (at(.9) || at(1.38) || at(1.86))) audio.play('chime');
    prevU = T;
  }
  function pipeTip(n) { const i = model.idx[n], p = model.parts[i], w = world[i], sx = /_L$/.test(n) ? -1 : 1,
    x = (sx < 0 ? p.bounds.min[0] + .2 : p.bounds.max[0] - .2) - p.pivot[0], y = p.bounds.max[1] - p.pivot[1], z = (p.bounds.min[2] + p.bounds.max[2]) / 2 - p.pivot[2];
    return [w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13], w[2] * x + w[6] * y + w[10] * z + w[14]]; }
  function ambient(dt) {
    if (ball) { ball.t += dt * ui.speed; const t = ball.t, x = ball.x + ball.vx * t, y = ball.y + ball.vy * t - 5 * t * t, z = ball.z + ball.vz * t;
      if (t >= .6) { parts.emit('spark', x, .6, z, 10, 20); parts.emit('dust', x, .3, z, 7, 14); parts.emit('star', x, 1, z, 6, 8); ring.on = 2; ring.t = 0; ring.z = z; audio.play('stomp'); cam.shake = .5; ball = null; }
      else parts.emit('charge', x, y, z, 1.2, 3); }
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3; emitT = hot ? .14 : ctrl.phase === 2 ? .22 : .4;
    if (ctrl.state !== 'death') for (const n of ['pipe_L', 'pipe_R']) { const q = pipeTip(n); if (Math.random() < (ctrl.phase > 1 ? 1 : .6)) parts.emit('smoke', q[0], q[1], q[2], ctrl.phase > 1 ? 1.4 : .6, ctrl.phase > 1 ? 2 : 1); }
    if (ctrl.state === 'idle' && Math.random() < .12) audio.play('psst');
    if (ctrl.phase > 1) { const c = posOf('weak_core_1'); parts.emit('star', c[0] + (Math.random() - .5) * 4, c[1] + (Math.random() - .5) * 3, c[2] - 1, .5, 1); }
    if (ctrl.phase === 3) for (const n of ['wing_tips_L', 'wing_tips_R']) { const w = posOf(n), sx = /_L$/.test(n) ? -1 : 1; for (let k = 0; k < 3; k++) { const a = clock * 9 + k * 2.1; parts.emit('wind', w[0] + sx * (1.6 + Math.cos(a) * .8), w[1] + Math.sin(a) * 1.8, w[2], 1, 1); } }
    if (ctrl.state === 'attack' && ctrl.t < 1.3) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - 1, 4, 6); }
    if (ctrl.state === 'attack2' && ctrl.t < 1.25) { const c = posOf('weak_core_3'); parts.emit('charge', c[0], c[1], c[2] - 1, 4.5, 6); }
  }

"""
v = cut(v, '  /* events that depend on animation time', '  const VP = new Float32Array(16)', events)
v = rep(v, "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -11;", "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -13;")
v = rep(v, "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -3;", "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -5;")
v = rep(v, "parts.emit('water', p[0], p[1], p[2] - .6, 8, 8); ", "")
v = rep(v, "if (line && /rivets|mouth|bolt$/.test(p.name)) return;", "if (line && /rivets|numbers|hand_|hub|mouth|teeth|pupil|lid|brow|rage/.test(p.name)) return;")
v = rep(v, "p.pivot[2];\n", "p.pivot[2];\n") if False else v
v = rep(v, "const hot = !line && md === 0 && ctrl.phase === 3 && /^eye_[LR]$/.test(p.name);",
        "const hot = !line && md === 0 && ctrl.phase === 3 && /^eye_[LR]$/.test(p.name); if (p.name === 'clock_face_rage' && ctrl.phase !== 3 && !/phase3/.test(ctrl.state) && !ui.explode) return;")
v = rep(v, "gl.uniform3f(main.u.tint, .55, .95 + .05 * Math.sin(clock * 6), 1);", "gl.uniform3f(main.u.tint, .9, 1, 1);")
v = rep(v, "!/^weak_core|^eye_[LR]$|^spyglass_lens$|^knee_light/.test(p.name)", "!/^weak_core|^eye_[LR]$/.test(p.name)")
v = rep(v, "w[14] + (p.name === 'weak_core_2' ? .7 : -.6)", "w[14] + (p.name === 'weak_core_2' ? .8 : -.7)")
v = rep(v, "(eyeP ? (ctrl.phase === 3 ? 1.5 : .8) : ctrl.phase > 1 ? 2.3 : 1.2)", "(eyeP ? (ctrl.phase === 3 ? 1.1 : .5) : ctrl.phase > 1 ? 2.8 : 1.5)")
v = rep(v, "c = srgb(ctrl.phase === 3 && eyeP ? '7FE8FF' : p.hex);", "c = srgb(p.hex);")
v = rep(v, "const cam = { yaw: .45, pitch: .12, dist: 37,", "const cam = { yaw: .45, pitch: .12, dist: 40,")
v = rep(v, "const PRESETS = { Front: [0, .06, 34], Side: [-Math.PI / 2, .06, 34], Back: [Math.PI, .06, 34], 'Three quarter': [.62, .14, 35], Top: [0, 1.45, 36], 'Game camera': [Math.PI - .3, .52, 46] };",
        "const PRESETS = { Front: [0, .06, 38], Side: [-Math.PI / 2, .06, 38], Back: [Math.PI, .06, 38], 'Three quarter': [.62, .14, 39], Top: [0, 1.45, 40], 'Game camera': [Math.PI - .3, .52, 50] };")
v = rep(v, "Object.assign(cam, { yaw: .45, pitch: .12, dist: 36 });", "Object.assign(cam, { yaw: .45, pitch: .12, dist: 40 });")
v = rep(v, "coins: p => {", "tick: p => { tone(1700 * p, 'square', .03, .06); tone(900 * p, 'square', .03, .04, null, .02); },\n    chime: p => [392, 494, 587].forEach((f, i) => { tone(f * p, 'sine', .9, .2, null, i * .16); tone(f * 2.76 * p, 'sine', .35, .05, null, i * .16); }),\n    coins: p => {")
wr('view.js', v)

# ---------- page ----------
b = rd('../engine_stormadmiral/board.html')
b = rep(b, 'StormAdmiral showcase', 'ClockworkSphinx showcase')
b = rep(b, 'StormAdmiral - arena boss', 'ClockworkSphinx - arena boss')
b = rep(b, '3D view of StormAdmiral.', '3D view of ClockworkSphinx.')
b = rep(b, 'Reference turnaround of the teal and brass admiral robot, front side and back', 'Reference turnaround of the golden clockwork sphinx, front side and back')
wr('board.html', b)
wr('build.js', rd('../engine_stormadmiral/build.js').replace('StormAdmiral', 'ClockworkSphinx'))
wr('export.js', rd('../engine_stormadmiral/export.js'))
if not os.path.exists(os.path.join(D, 'review.js')): wr('review.js', 'window.MK_REVIEW = [];\n')
print('ok')
