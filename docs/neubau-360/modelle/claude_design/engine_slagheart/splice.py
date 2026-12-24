"""Builds model.js, view.js, board.html, build.js and export.js for SlagHeart from the StormAdmiral engine plus the part files."""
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

m = rd('../engine_stormadmiral/model.js')
spec = """const SPEC = {
  id: 'Boss_SlagHeart', name: 'SlagHeart', type: 'BOSS', seed: 31,
  // Height is the brief's 14. Width and depth follow the reference (brief guide value was 12 x 14 x 12).
  size: [9.83, 14, 5.45], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { fire: 'FF7A1A', pale: 'F7F0C0', core: '7FE8FF', eye: 'FFF0A0' },
  palette: { red: 'CC432F', redDark: '962C25', orange: 'EC8B2D', face: 'F3A93A', gold: 'E5B244', copper: 'B8673A', brick: 'A8562F', brickDark: '7A3A24', dark: '4A4452', soot: '3A1C18', white: 'F4F1E8', shine: 'FFD9B0', pupil: '1E141A' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 48, clonk: 165, whine: 140 }
};

"""
m = cut(m, 'const SPEC = {', '/* ---------- small maths', spec)
m = rep(m, '/* StormAdmiral engine, part 1', '/* SlagHeart engine, part 1')
m = cut(m, '/* ---------- builder ---------- */', 'function bounds(tris)', rd('part_build.js'))
m = cut(m, 'const CONDITION = {', '/* ---------- GLB export', rd('part_pose.js'))
m = cut(m, 'const PAIRED = [', 'const NEEDCLIPS', """const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eye_lid', 'brow', 'ear_bolt', 'shoulder', 'shoulder_rim', 'shoulder_gear', 'shoulder_light', 'arm', 'arm_band', 'forearm', 'cuff', 'wrist_light', 'fist', 'leg', 'shin', 'knee', 'foot', 'foot_trim', 'puddle'];
const REQUIRED = ['body', 'head_or_core', 'helmet', 'mouth', 'teeth', 'inner_mouth', 'window_rim', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'fire_heart', 'back_gear', 'body_collar', 'back_pipes', 'side_pipes', 'chimney', 'chimney_cap', 'gauge_rim', 'chest_gear', 'lava_drips'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
""")
m = rep(m, "const DECOR = /rivets|bands|trim|gear|cuff|glass|porthole|light|ring|decal|bolt|badge|mouth|lid|brow/;",
        "const DECOR = /rivets|collar|seams|trim|gear|cuff|shine|light|ring|flanges|bolt|mouth|teeth|lid|brow|drips|puddle|gauge|bricks|band/;")
m = rep(m, "['body', 'head_or_core', 'hat', 'wheel'].map(n => model.map[n].triCount)", "['body', 'shoulder_L', 'fist_L', 'foot_L'].map(n => model.map[n].triCount)", 0)
# the manifest tells the game which parts only show from phase 2 on
m = rep(m, "fit_scale_per_axis: r3(model.fitScale),", "fit_scale_per_axis: r3(model.fitScale), show_from_phase: { puddle_L: 2, puddle_R: 2, lava_drips: 2 },")
wr('model.js', m)

v = rd('../engine_stormadmiral/view.js')
v = rep(v, '/* StormAdmiral engine, part 2', '/* SlagHeart engine, part 2')
v = cut(v, 'const PALETTES = {', '/* ---------- matrices', """const PALETTES = { Lava: {}, Ice: { red: '2F6FB0', redDark: '21507F', orange: '6CC4E8', face: 'BFE9F7', gold: 'D9E4F0', copper: '7E9CC0', brick: '5C7FA8', brickDark: '3F5C80', soot: '14263C', shine: 'D6F4FF' },
  Emerald: { red: '2E8B57', redDark: '1F5E3C', orange: '8CC63F', face: 'D7E86A', brick: '6E7F3A', brickDark: '4B5826' },
  Midnight: { red: '55408F', redDark: '37285F', orange: 'B0559E', face: 'F0A6C8', dark: '2C2840', soot: '1C1230' } };

""")
v = v.replace("'Original'", "'Lava'")
v = rep(v, "!/wheel|back_gear|cloud|hat/.test", "!/gear|chimney/.test")
v = rep(v, "c: [.3, .8, .9], sh: 2, g: 16", "c: [.8, .25, .16], sh: 2, g: 16")
v = rep(v, "charge: { c: [.5, .9, 1]", "charge: { c: [1, .62, .16]")
v = rep(v, "ball: { c: [.45, .9, 1], sh: 0, g: 10, life: .62, size: 3.0 }", "ball: { c: [1, .48, .08], sh: 0, g: 10, life: .62, size: 3.0 }")
v = rep(v, "water: { c: [.55, .86, 1], sh: 0, g: 13, life: .8, size: .75, bounce: .2 }, wind: { c: [.9, .98, 1], sh: 3, g: -.2, life: .8, size: 1.3 }",
        "lava: { c: [1, .42, .05], sh: 0, g: 13, life: .8, size: .75, bounce: .2 }, steam: { c: [.97, .97, 1], sh: 0, g: -2.2, life: .9, size: 1.2 }")
v = rep(v, "d.set([x, y, z, .45, .9, 1, 0, 0], i * 8)", "d.set([x, y, z, 1, .48, .08, 0, 0], i * 8)")
v = v.replace("kind === 'smoke' || kind === 'dust' ?", "kind === 'smoke' || kind === 'dust' || kind === 'steam' ?")

events = """  /* events that depend on animation time: footsteps, impacts, bursts */
  function puff(name, up, n) { const p = posOf(name); parts.emit('steam', p[0], p[1] + up, p[2], 1.6, n); }
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'idle' && at(.9)) { audio.play('psst'); puff('chimney_cap', .5, 4); }
    if (s === 'walk' && (at(.65) || at(1.95))) { audio.play('step'); const f = posOf(at(.65) ? 'foot_L' : 'foot_R'); parts.emit('dust', f[0], .3, f[2] - 1, 5, 8); puff('chimney_cap', .5, 3); if (!ui.reduce) cam.shake = Math.max(cam.shake, .2); }
    if (s === 'attack' && at(1.33)) { audio.play('swoosh'); audio.play('roar'); cam.shake = .5; const c = posOf('weak_core_1'), d = .6, tz = -11, g = 10;
      ball = { x: c[0], y: c[1], z: c[2] - .8, vx: -c[0] / d, vy: (.4 - c[1] + .5 * g * d * d) / d, vz: (tz - c[2] + .8) / d, t: 0 }; parts.shoot(ball.x, ball.y, ball.z, ball.vx, ball.vy, ball.vz); parts.emit('spark', ball.x, ball.y, ball.z, 8, 14); puff('chimney_cap', .5, 8); }
    if (s === 'attack2' && at(1.45)) { audio.play('stomp'); audio.play('clank'); ring.on = 2; ring.t = 0; ring.z = -3; cam.shake = .8; parts.emit('dust', 0, .4, -3.4, 14, 24); parts.emit('star', 0, 1, -3.8, 4, 6); parts.emit('shard', 0, .6, -3.6, 10, 12); }
    if (s === 'taunt' && (at(.78) || at(1.48))) { audio.play('clonk'); puff('chimney_cap', .5, 6); const c = posOf('weak_core_1'); parts.emit('spark', c[0], c[1], c[2] - .8, 6, 8); }
    if (s === 'death' && at(1.2)) { audio.play('pop'); audio.play('coins'); cam.shake = .8; parts.emit('shard', 0, 8, -1, 14, 24); parts.emit('steam', 0, 8, 0, 7, 24); parts.emit('star', 0, 9, -2.5, 7, 10); parts.emit('coin', 0, 10, -1.5, 11, 24); }
    if (s === 'entrance' && at(1.9)) { audio.play('roar'); audio.play('thunder'); cam.shake = .8; parts.emit('dust', 0, .4, 0, 15, 24); puff('chimney_cap', .6, 14); }
    if (s === 'respawn' && at(1.1)) { audio.play('jingle'); parts.emit('star', 0, 8, -3, 7, 14); }
    if ((s === 'phase2' || s === 'phase3') && at(.8)) { audio.play('clank'); audio.play('splash'); cam.shake = .6; puff('shoulder_L', 1.4, 10); puff('shoulder_R', 1.4, 10); parts.emit('lava', 0, 6.5, -2.8, 9, 20); parts.emit('dust', 0, .3, 0, 12, 14); if (s === 'phase3') { ring.on = 2; ring.t = 0; ring.z = 0; parts.emit('star', 0, 8.5, -3, 8, 12); audio.play('thunder'); } }
    if (s === 'enrage' && at(.8)) { cam.shake = .7; audio.play('thunder'); parts.emit('spark', 0, 8.5, -3, 14, 24); puff('chimney_cap', .6, 16); }
    if (s === 'victory' && (at(1.3) || at(2.3))) puff('chimney_cap', .5, 8);
    prevU = T;
  }
  function ambient(dt) {
    if (ball) { ball.t += dt * ui.speed; const t = ball.t, x = ball.x + ball.vx * t, y = ball.y + ball.vy * t - 5 * t * t, z = ball.z + ball.vz * t;
      if (t >= .6) { parts.emit('lava', x, .5, z, 9, 24); parts.emit('spark', x, .6, z, 10, 12); parts.emit('dust', x, .3, z, 7, 10); ring.on = 2; ring.t = 0; ring.z = z; audio.play('splash'); cam.shake = .5; ball = null; }
      else { parts.emit('lava', x, y, z, 1.2, 2); parts.emit('charge', x, y, z, 1.5, 2); } }
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3; emitT = hot ? .12 : ctrl.phase === 2 ? .22 : .36;
    { const p = posOf('chimney_cap'); parts.emit('smoke', p[0], p[1] + .6, p[2], .6, 1); }
    if (Math.random() < .5) { const c = posOf('weak_core_1'); parts.emit('spark', c[0], c[1], c[2] - .5, 1.2, 1); }
    if (ctrl.phase > 1 && ctrl.state !== 'death') { for (const n of ['shoulder_vent_L', 'shoulder_vent_R']) { const p = posOf(n); parts.emit('steam', p[0] + (p[0] < 0 ? -1.2 : 1.2), p[1] + .6, p[2], 1, ctrl.phase === 3 ? 2 : 1); }
      for (const n of ['puddle_L', 'puddle_R']) { const p = posOf(n); parts.emit('lava', p[0] + (Math.random() - .5) * 2, .3, p[2] - .6, 1.6, 1); } }
    if (ctrl.phase === 3) { const a = clock * 4; parts.emit('star', Math.cos(a) * 3, 8.5 + Math.sin(a * 1.7) * 2, -3, .6, 1); }
    if (ctrl.state === 'attack' && ctrl.t < 1.25) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - 1.2, 4.5, 2); }
    if (ctrl.state === 'attack2' && ctrl.t < 1.25) { for (const n of ['fist_L', 'fist_R']) { const c = posOf(n); parts.emit('charge', c[0], c[1], c[2], 2.5, 3); } }
  }

"""
v = cut(v, '  /* events that depend on animation time', '  const VP = new Float32Array(16)', events)
v = rep(v, "parts.emit('water', p[0], p[1], p[2] - .6, 8, 8);", "parts.emit('lava', p[0], p[1], p[2] - .6, 8, 8);")
v = rep(v, "if (line && /rivets|mouth|bolt$/.test(p.name)) return;", "if (line && /rivets|mouth|teeth|shine|fire|weak_core_1|needle|seams/.test(p.name)) return;")
v = rep(v, "const hot = !line && md === 0 && ctrl.phase === 3 && /^eye_[LR]$/.test(p.name);", "const hot = !line && md === 0 && ctrl.phase === 3 && /^weak_core_1$/.test(p.name);")
v = rep(v, "if (hot) gl.uniform3f(main.u.tint, .55, .95 + .05 * Math.sin(clock * 6), 1);", "if (hot) gl.uniform3f(main.u.tint, 1, .78 + .08 * Math.sin(clock * 9), .2);")
v = rep(v, "!/^weak_core|^eye_[LR]$|^spyglass_lens$|^knee_light/.test(p.name)", "!/^weak_core|^eye_[LR]$|^shoulder_light|^wrist_light/.test(p.name)")
v = rep(v, "c = srgb(ctrl.phase === 3 && eyeP ? '7FE8FF' : p.hex);", "c = srgb(ctrl.phase === 3 && p.name === 'weak_core_1' ? 'FFD838' : p.hex);")
v = rep(v, "w[14] + (p.name === 'weak_core_2' ? .7 : -.6)", "w[14] + (p.name === 'weak_core_2' ? .7 : -.7)")
v = rep(v, "(eyeP ? (ctrl.phase === 3 ? 1.5 : .8) : ctrl.phase > 1 ? 2.3 : 1.2) * ui.size", "(eyeP ? .7 : p.name === 'weak_core_1' ? (ctrl.phase === 3 ? 3.8 : ctrl.phase === 2 ? 2.8 : 1.8) : .9) * ui.size")
v = rep(v, "ring.z = -11; }", "ring.z = -11; }")
v = rep(v, "nums.push({ x: 0, y: 15.2, z: -2,", "nums.push({ x: 0, y: 15.3, z: -2,")
wr('view.js', v)

b = rd('../engine_stormadmiral/board.html')
b = rep(b, 'StormAdmiral showcase', 'SlagHeart showcase')
b = rep(b, 'StormAdmiral - arena boss', 'SlagHeart - arena boss')
b = rep(b, '3D view of StormAdmiral.', '3D view of SlagHeart.')
b = rep(b, 'Reference turnaround of the teal and brass admiral robot, front side and back', 'Reference turnaround of the red heart furnace robot, front side and back')
wr('board.html', b)
wr('build.js', rd('../engine_stormadmiral/build.js').replace('StormAdmiral', 'SlagHeart'))
wr('export.js', rd('../engine_stormadmiral/export.js'))
print('ok')
