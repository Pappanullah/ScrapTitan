"""Builds model.js and view.js for the StormAdmiral from the GridWarden base plus the part files."""
import io, os, re
D = os.path.dirname(os.path.abspath(__file__))
rd = lambda p: io.open(os.path.join(D, p), encoding='utf-8').read()
def wr(p, s): io.open(os.path.join(D, p), 'w', encoding='utf-8', newline='\n').write(s)

def cut(src, start, end, new):
    a = src.index(start); b = src.index(end, a)
    return src[:a] + new + src[b:]

def rep(src, old, new, count=1):
    n = src.count(old)
    if n < 1: raise SystemExit('missing: ' + old[:70])
    return src.replace(old, new) if count == 0 else src.replace(old, new, count)

m = rd('../engine_gridwarden/model.js')
spec = """const SPEC = {
  id: 'Boss_StormAdmiral', name: 'StormAdmiral', type: 'BOSS', seed: 23,
  // Height is the brief's 14. Width and depth follow the reference (brief guide value was 12 x 14 x 12).
  size: [10.74, 14, 7.46], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', lens: '3CC8FF' },
  palette: { teal: '2F6E7C', navy: '23385C', gold: 'EAB440', copper: 'BC6C40', white: 'EEF3F9', yellow: 'FFD838', dark: '33415A', glass: '9FD8EE', pupil: '18202E' },
  personality: { speed: 1, bounce: 1, anticipation: 1, overshoot: 1 },
  sound: { hum: 55, clonk: 205, whine: 190 }
};

"""
m = cut(m, 'const SPEC = {', '/* ---------- small maths', spec)
m = rep(m, '/* GridWarden engine, part 1', '/* StormAdmiral engine, part 1')
m = cut(m, '/* ---------- builder ---------- */', 'function bounds(tris)', rd('part_build.js'))
m = cut(m, '// Lasting condition per phase', '/* ---------- GLB export', rd('part_pose.js'))
m = cut(m, 'const PAIRED = [', 'const NEEDCLIPS', """const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eye_lid', 'brow', 'shoulder', 'epaulette', 'arm', 'leg', 'knee', 'knee_light', 'shin', 'foot', 'foot_trim', 'cloud'];
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'wheel', 'back_gear', 'hat', 'hat_bolt', 'spyglass_L', 'spyglass_lens', 'forearm_R', 'fingers_R', 'hull_upper', 'hull_keel', 'anchor_decal'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
""")
m = rep(m, "const DECOR = /rivets|trim|seams|gear|cuff|bezel|glint|iris|light|face|rotor|wings|screen|ring|shutter/;",
        "const DECOR = /rivets|bands|trim|gear|cuff|glass|porthole|light|ring|decal|bolt|badge|mouth|lid|brow/;")
m = rep(m, "Math.max(model.map.head_or_core.triCount, model.map.body_panels.triCount)", "Math.max(...['body', 'head_or_core', 'hat', 'wheel'].map(n => model.map[n].triCount))", 0)
m = rep(m, "const eye = world(names.indexOf('eye_lens'));", "const eye = world(names.indexOf('eye_L'));")
m = rep(m, "'eye lens at z '", "'left eye at z '")
m = rep(m, "Math.abs(p.bounds.min[1] - q.bounds.min[1])); }", "Math.abs(p.bounds.min[1] - q.bounds.min[1]) * (n === 'foot' || n === 'leg' ? 1 : 0)); }")
wr('model.js', m)

v = rd('../engine_gridwarden/view.js')
v = rep(v, '/* GridWarden engine, part 2', '/* StormAdmiral engine, part 2')
v = cut(v, 'const PALETTES = {', '/* ---------- matrices', """const PALETTES = { Original: {}, Ember: { teal: '8C3A2E', navy: '3A1F2B', copper: 'D9762E', glass: 'FFC38A' },
  Frost: { teal: '6FA8C9', navy: '2E5B8C', gold: 'D8E6F2', copper: '7FA3C4', yellow: '9FF0FF' },
  Midnight: { teal: '4B3F86', navy: '201A44', gold: 'E6C45A', copper: '8A4F9E', dark: '2C2850' } };

""")
v = rep(v, "!/chest_gear|back_gear|rotor/.test", "!/wheel|back_gear|cloud|hat/.test")
v = rep(v, "ball: { c: [.45, .9, 1], sh: 0, g: 10, life: .62, size: 3.0 } };",
        "ball: { c: [.45, .9, 1], sh: 0, g: 10, life: .62, size: 3.0 },\n  water: { c: [.55, .86, 1], sh: 0, g: 13, life: .8, size: .75, bounce: .2 }, wind: { c: [.9, .98, 1], sh: 3, g: -.2, life: .8, size: 1.3 } };")

events = """  /* events that depend on animation time: footsteps, impacts, bursts */
  function splash(z, r, n) { for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; parts.emit('water', Math.cos(a) * r, .35, z + Math.sin(a) * r, 5, 1); } }
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.65) || at(1.95))) { audio.play('step'); const f = posOf(at(.65) ? 'foot_L' : 'foot_R'); parts.emit('dust', f[0], .3, f[2] - 1, 5, 8); if (!ui.reduce) cam.shake = Math.max(cam.shake, .2); }
    if (s === 'attack' && at(1.38)) { audio.play('swoosh'); audio.play('clank'); cam.shake = .5; const c = posOf('spyglass_lens'), d = .6, tz = -11, g = 10;
      ball = { x: c[0], y: c[1], z: c[2] - .6, vx: -c[0] / d, vy: (.4 - c[1] + .5 * g * d * d) / d, vz: (tz - c[2] + .6) / d, t: 0 }; parts.shoot(ball.x, ball.y, ball.z, ball.vx, ball.vy, ball.vz); parts.emit('star', ball.x, ball.y, ball.z, 5, 6); parts.emit('smoke', ball.x, ball.y, ball.z, 3, 8); }
    if (s === 'attack2' && at(1.42)) { audio.play('stomp'); audio.play('splash'); ring.on = 2; ring.t = 0; ring.z = -3; cam.shake = .8; splash(-2.5, 3.5, 24); parts.emit('dust', 0, .4, -3.2, 13, 16); parts.emit('star', 0, 1, -3.8, 4, 6); }
    if (s === 'death' && at(1.2)) { audio.play('pop'); audio.play('coins'); cam.shake = .8; parts.emit('shard', 0, 8, -1, 14, 24); parts.emit('smoke', 0, 6, 0, 6, 18); parts.emit('star', 0, 9, -2.5, 7, 10); parts.emit('coin', 0, 10, -1.5, 11, 24); }
    if (s === 'entrance' && at(1.9)) { audio.play('roar'); audio.play('thunder'); cam.shake = .8; parts.emit('dust', 0, .4, 0, 15, 24); parts.emit('spark', 0, 8.5, -2.6, 12, 20); }
    if (s === 'respawn' && at(1.1)) { audio.play('jingle'); parts.emit('star', 0, 8, -3, 7, 14); }
    if ((s === 'phase2' && at(.8)) || (s === 'phase3' && at(.8))) { audio.play('clank'); audio.play('thunder'); cam.shake = .6; parts.emit('spark', 0, 8.5, -2.8, 12, 20); parts.emit('dust', 0, .3, 0, 12, 18); if (s === 'phase3') { splash(0, 4, 24); parts.emit('star', 0, 8.5, -2.8, 8, 10); } }
    if (s === 'enrage' && at(.8)) { cam.shake = .7; audio.play('thunder'); parts.emit('spark', 0, 9, -2.8, 14, 24); }
    if (s === 'taunt' && (at(1.36) || at(1.93))) audio.play('clonk');
    prevU = T;
  }
  function ambient(dt) {
    if (ball) { ball.t += dt * ui.speed; const t = ball.t, x = ball.x + ball.vx * t, y = ball.y + ball.vy * t - 5 * t * t, z = ball.z + ball.vz * t;
      if (t >= .6) { parts.emit('water', x, .5, z, 9, 24); parts.emit('spark', x, .6, z, 10, 12); parts.emit('dust', x, .3, z, 7, 10); ring.on = 2; ring.t = 0; ring.z = z; audio.play('splash'); cam.shake = .5; ball = null; }
      else parts.emit('water', x, y, z, 1.2, 2); }
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase === 3; emitT = hot ? .14 : .36;
    for (const s of [-1, 1]) { const i = model.idx.back_pipes, p = model.parts[i], w = world[i], x = s * p.bounds.max[0] - s * .25 - p.pivot[0], y = p.bounds.max[1] - p.pivot[1], z = p.bounds.min[2] + .6 - p.pivot[2];
      if (Math.random() < .7) parts.emit('smoke', w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13], w[2] * x + w[6] * y + w[10] * z + w[14], .6, 1); }
    if (ctrl.state === 'idle' && Math.random() < .15) audio.play('psst');
    if (ctrl.phase === 2) for (let k = 0; k < 3; k++) { const a = clock * 4 + k * 2.1; parts.emit('wind', Math.cos(a) * 4.6, 1.2 + k * 3.4, Math.sin(a) * 4.6, 1.5, 1); }
    if (ctrl.phase === 3) { const a = clock * 5; parts.emit('water', Math.cos(a) * 4.4, .35, Math.sin(a) * 4.4, 3.5, 3); parts.emit('water', -Math.cos(a) * 3.6, .35, -Math.sin(a) * 3.6, 3, 3);
      for (const n of ['bolt_L', 'bolt_R']) { const f = posOf(n); parts.emit('spark', f[0], f[1], f[2], 6, 3); parts.emit('star', f[0] + (Math.random() - .5) * 2, f[1] + Math.random() * 2, f[2], .5, 1); } }
    if (ctrl.state === 'attack' && ctrl.t < 1.3) { const c = posOf('spyglass_lens'); parts.emit('charge', c[0], c[1], c[2] - .5, 3, 6); }
    if (ctrl.state === 'attack2' && ctrl.t < 1.25) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - .8, 4.5, 6); }
  }

"""
v = cut(v, '  /* events that depend on animation time', '  const VP = new Float32Array(16)', events)
v = rep(v, "const ghost = new Float32Array(16), t3", "const t3")
v = rep(v, "if (/^eye_(pupil|iris)$/.test(p.name)", "if (/^eye_pupil_[LR]$/.test(p.name)")
v = rep(v, "t3[0] += Math.sin(cam.yaw) * .09;", "t3[0] += Math.sin(cam.yaw) * .06;")
v = rep(v, "t3[1] += (c[1] - 7)", "t3[1] += (c[1] - 7)")
v = rep(v, "if (line && /rivets|glint|seams|face/.test(p.name)) return;", "if (line && /rivets|mouth|bolt$/.test(p.name)) return;")
v = rep(v, "const hot = !line && md === 0 && ctrl.phase === 3 && /^weak_core|^eye_(lens|iris)$/.test(p.name);",
        "const hot = !line && md === 0 && ctrl.phase === 3 && /^eye_[LR]$/.test(p.name);")
v = rep(v, "if (hot) gl.uniform3f(main.u.tint, 1, (p.name === 'eye_iris' ? .25 : .5) + .1 * Math.sin(clock * 6), .85);",
        "if (hot) gl.uniform3f(main.u.tint, .55, .95 + .05 * Math.sin(clock * 6), 1);")
v = cut(v, '    // phase 3 shows two see-through afterimages', '    if (ring.on && !view && md === 0)', '')
v = rep(v, "ringMesh = (() =>", "ringMesh = (() =>")
v = rep(v, "return flat(v, ix, [1, .45, .15]); })();", "return flat(v, ix, [1, .45, .15]); })();")
v = rep(v, "model.parts.forEach((p, i) => { if (!p.glow || !/^weak_core|^eye_[LR]$|^eye_lens$/.test(p.name) || ui.hidden[p.name] || g > 7) return;",
        "model.parts.forEach((p, i) => { if (!p.glow || !/^weak_core|^eye_[LR]$|^spyglass_lens$|^knee_light/.test(p.name) || ui.hidden[p.name] || g > 7) return;")
v = rep(v, "c = srgb(ctrl.phase === 3 && !eyeP ? 'FF8FEB' : p.hex);", "c = srgb(ctrl.phase === 3 && eyeP ? '7FE8FF' : p.hex);")
v = rep(v, "w[14] + (p.name === 'weak_core_3' ? .9 : -.75)", "w[14] + (p.name === 'weak_core_2' ? .7 : -.6)")
v = rep(v, "(eyeP ? 1.0 : 1.7) * ui.size", "(eyeP ? (ctrl.phase === 3 ? 1.5 : .8) : ctrl.phase > 1 ? 2.3 : 1.2) * ui.size")
v = rep(v, "(ctrl.phase > 1 && !eyeP ? .35 : 0)", "0")
v = rep(v, "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -3.2;", "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -11;")
v = rep(v, "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -10;", "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -3;")
v = rep(v, "nums.push({ x: 0, y: 14.6, z: -2,", "nums.push({ x: 0, y: 15.2, z: -2,")
v = rep(v, "const p = posOf('weak_core_1'); parts.emit('spark'", "const p = posOf('weak_core_1'); parts.emit('water', p[0], p[1], p[2] - .6, 8, 8); parts.emit('spark'")
v = rep(v, "coins: p => {", "splash: p => { noise(.5, .35, 1400); tone(220 * p, 'sine', .3, .2, 70); },\n    thunder: p => { noise(.9, .4, 420); tone(60 * p, 'sawtooth', .8, .22, 34); },\n    coins: p => {")
wr('view.js', v)

b = rd('../engine_gridwarden/board.html')
b = rep(b, 'GridWarden showcase', 'StormAdmiral showcase')
b = rep(b, 'GridWarden - arena boss', 'StormAdmiral - arena boss')
b = rep(b, '3D view of GridWarden.', '3D view of StormAdmiral.')
b = rep(b, 'Reference turnaround of the white and cyan guardian robot, front side and back', 'Reference turnaround of the teal and brass admiral robot, front side and back')
wr('board.html', b)
s = rd('../engine_gridwarden/build.js').replace('GridWarden', 'StormAdmiral')
wr('build.js', s)
print('ok')
