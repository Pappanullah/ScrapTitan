"""Builds model.js, view.js, board.html and build.js for the SkyWhale from the StormAdmiral engine plus the part files."""
import io, os, re
D = os.path.dirname(os.path.abspath(__file__))
B = os.path.join(D, '..', 'engine_stormadmiral')
rd = lambda p: io.open(os.path.join(D, p), encoding='utf-8').read()
base = lambda p: io.open(os.path.join(B, p), encoding='utf-8').read()
def wr(p, s): io.open(os.path.join(D, p), 'w', encoding='utf-8', newline='\n').write(s)
def cut(src, start, end, new):
    a = src.index(start); b = src.index(end, a)
    return src[:a] + new + src[b:]
def rep(src, old, new, count=1):
    if old not in src: raise SystemExit('missing: ' + old[:80])
    return src.replace(old, new) if count == 0 else src.replace(old, new, count)

m = base('model.js')
spec = """const SPEC = {
  id: 'Boss_SkyWhale', name: 'SkyWhale', type: 'BOSS', seed: 7,
  size: [12, 14, 12], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', lamp: 'F7F0C0', mouth: 'FF7A1A' },
  palette: { skin: '8DBBD8', belly: 'D9E8F2', groove: 'A8C4DA', seam: '5F8FB4', wing: '78AACB', brass: 'E6AE45', brassDark: 'A8702C', copper: 'C27444', wood: 'B9773F', woodDark: '7E4A27', rope: '96603A', mouth: '6E2A38', cheek: 'F29C98', pupil: '1D2F4C', white: 'F6FAFF' },
  personality: { speed: .85, bounce: 1, anticipation: 1.1, overshoot: 1.35 },
  sound: { hum: 48, clonk: 175, whine: 130 }
};

"""
m = cut(m, 'const SPEC = {', '/* ---------- small maths', spec)
m = rep(m, '/* StormAdmiral engine, part 1', '/* SkyWhale engine, part 1')
m = cut(m, '/* ---------- builder ---------- */', 'function bounds(tris)', '')
m = rep(m, 'function bounds(tris)', rd('part_build.js') + '\nfunction bounds(tris)')
m = cut(m, '// Lasting condition per phase' if '// Lasting condition per phase' in m else 'const CONDITION = {', '/* ---------- GLB export', rd('part_pose.js'))
m = cut(m, 'const PAIRED = [', 'const NEEDCLIPS', """const PAIRED = ['eye', 'eye_pupil', 'eye_ring', 'eye_lid', 'brow', 'cheek', 'wing', 'wing_trim', 'wing_joint', 'wing_engine', 'wing_prop', 'wing_rivets', 'porthole_rings', 'fluke', 'fluke_trim', 'side_gear', 'core_bezel'];
const REQUIRED = ['body', 'head_or_core', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'belly', 'mouth_cavity', 'inner_mouth', 'lower_jaw', 'harness_bands', 'chimneys', 'tail', 'tail_prop', 'stern_prop', 'gondola', 'gondola_trim', 'porthole_glass', 'ropes', 'chest_gear'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));
""")
m = rep(m, "const DECOR = /rivets|bands|trim|gear|cuff|glass|porthole|light|ring|decal|bolt|badge|mouth|lid|brow/;",
        "const DECOR = /rivets|bands|struts|seams|grooves|planks|trim|glass|ring|rim|bezel|glint|cheek|lip|lid|brow|rope/;")
m = m.replace("['body', 'head_or_core', 'hat', 'wheel']", "['body', 'head_or_core', 'gondola', 'belly']")
m = rep(m, "const cx = model.map.body.pivot[0];", "const cx = 0;")
m = rep(m, "Math.abs(p.bounds.min[1] - q.bounds.min[1]) * (n === 'foot' || n === 'leg' ? 1 : 0)", "n === 'side_gear' || /prop/.test(n) ? 0 : Math.abs(p.bounds.min[1] - q.bounds.min[1])")
wr('model.js', m)

v = base('view.js')
v = rep(v, '/* StormAdmiral engine, part 2', '/* SkyWhale engine, part 2')
v = cut(v, 'const PALETTES = {', '/* ---------- matrices', """const PALETTES = { Original: {}, Coral: { skin: 'E8968C', belly: 'FBE6DC', groove: 'E9BFB2', seam: 'B8605E', wing: 'DA7E78' },
  Mint: { skin: '86CBB0', belly: 'E2F6EC', groove: 'ADD9C6', seam: '4E957F', wing: '6CB89C' },
  Night: { skin: '6B6FB5', belly: 'C9CCEC', groove: '9A9ED0', seam: '40447F', wing: '575BA0', wood: '8A5560', woodDark: '56323F' } };

""")
v = rep(v, "!/wheel|back_gear|cloud|hat/.test", "!/prop|gear|core_|_bezel|chest_rivets/.test")
v = rep(v, "const KINDS = { smoke:", "const KINDS = { rain: { c: [.25, .55, .98], sh: 0, g: 14, life: 1.1, size: .85 }, smoke:")
events = """  /* events that depend on animation time: splashes, blasts, bursts */
  function splash(z, r, n) { for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2; parts.emit('water', Math.cos(a) * r, .35, z + Math.sin(a) * r, 5, 1); } }
  function events() {
    const s = ctrl.state, S = STATES[s], T = S.loop ? ctrl.t % S.d : Math.min(ctrl.t, S.d);
    if (lastState !== s) { lastState = s; prevU = -1; }
    const at = x => prevU < x && T >= x;
    if (s === 'walk' && (at(.3) || at(1.6))) { audio.play('swoosh'); parts.emit('dust', 0, .3, 1, 9, 8); }
    if (s === 'attack' && at(1.34)) { audio.play('swoosh'); audio.play('stomp'); cam.shake = .6; const c = posOf('inner_mouth'), d = .62, tz = -13, g = 10;
      ball = { x: c[0], y: c[1], z: c[2] - .6, vx: -c[0] / d, vy: (.4 - c[1] + .5 * g * d * d) / d, vz: (tz - c[2] + .6) / d, t: 0 }; parts.shoot(ball.x, ball.y, ball.z, ball.vx, ball.vy, ball.vz); parts.emit('smoke', ball.x, ball.y, ball.z, 5, 12); parts.emit('star', ball.x, ball.y, ball.z, 6, 8); }
    if (s === 'attack2' && at(1.5)) { audio.play('stomp'); audio.play('thunder'); ring.on = 2; ring.t = 0; ring.z = 0; cam.shake = .9; splash(0, 5, 24); parts.emit('dust', 0, .4, 0, 16, 24); parts.emit('star', 0, 1, -5, 5, 6); }
    if (s === 'death' && at(1.2)) { audio.play('pop'); audio.play('coins'); cam.shake = .8; parts.emit('shard', 0, 8.5, -1, 15, 24); parts.emit('smoke', 0, 8, 0, 7, 22); parts.emit('star', 0, 9, -3, 8, 12); parts.emit('coin', 0, 10, -2, 12, 24); }
    if (s === 'entrance' && at(1.75)) { audio.play('stomp'); parts.emit('dust', 0, .4, 0, 16, 24); cam.shake = .7; }
    if (s === 'entrance' && at(2.1)) { audio.play('roar'); cam.shake = .6; parts.emit('smoke', 0, 14.2, -.5, 3, 18); }
    if (s === 'respawn' && at(1.1)) { audio.play('jingle'); parts.emit('star', 0, 9, -4, 8, 14); }
    if ((s === 'phase2' && at(.8)) || (s === 'phase3' && at(.8))) { audio.play('clank'); audio.play(s === 'phase2' ? 'splash' : 'jingle'); cam.shake = .6; parts.emit('spark', -4, 7.5, -2.6, 10, 12); parts.emit('spark', 4, 7.5, -2.6, 10, 12); parts.emit('smoke', 0, 14, -.5, 3, 16); if (s === 'phase3') parts.emit('confetti', 0, 14, -1, 10, 24); }
    if (s === 'enrage' && at(.8)) { cam.shake = .7; audio.play('thunder'); parts.emit('smoke', 0, 14, -.5, 6, 24); }
    if (s === 'taunt' && (at(1.36) || at(1.93))) audio.play('clonk');
    prevU = T;
  }
  function ambient(dt) {
    if (ball) { ball.t += dt * ui.speed; const t = ball.t, x = ball.x + ball.vx * t, y = ball.y + ball.vy * t - 5 * t * t, z = ball.z + ball.vz * t;
      if (t >= .62) { parts.emit('water', x, .5, z, 9, 24); parts.emit('smoke', x, .8, z, 8, 14); parts.emit('star', x, .9, z, 8, 8); ring.on = 2; ring.t = 0; ring.z = z; audio.play('splash'); cam.shake = .5; ball = null; }
      else parts.emit('smoke', x, y, z, 1.4, 2); }
    emitT -= dt; if (emitT > 0) return;
    const hot = ctrl.state === 'enrage' || ctrl.phase > 1; emitT = hot ? .1 : .34;
    // smoke from both chimneys, puffing with the breath
    { const i = model.idx.chimney_rims, p = model.parts[i], w = world[i];
      for (const s of [-1, 1]) { const x = s * .75 - p.pivot[0] * 0, y = p.bounds.max[1] - p.pivot[1], z = s < 0 ? -.3 : .2;
        if (Math.random() < (hot ? .9 : .5)) parts.emit('smoke', w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13], w[2] * x + w[6] * y + w[10] * z + w[14], .5, 1); } }
    if (ctrl.state === 'idle' && Math.random() < .15) audio.play('psst');
    if (ctrl.phase === 2) for (let k = 0; k < 3; k++) { parts.emit('rain', (Math.random() - .5) * 15, 12 + Math.random() * 5, (Math.random() - .5) * 8 - 2, 0, 1); }
    if (ctrl.phase === 3) { for (let k = 0; k < 2; k++) parts.emit('star', (Math.random() - .5) * 15, 1 + Math.random() * 15, -3 + (Math.random() - .5) * 5, .5, 1); parts.emit('confetti', (Math.random() - .5) * 13, 15, -2, 1, 1); }
    if (ctrl.state === 'attack' && ctrl.t < 1.28) { const c = posOf('weak_core_1'); parts.emit('charge', c[0], c[1], c[2] - .8, 5, 6); const m_ = posOf('inner_mouth'); parts.emit('charge', m_[0], m_[1], m_[2] - 1, 4, 4); }
    if (ctrl.state === 'attack2' && ctrl.t < 1.3) parts.emit('charge', (Math.random() - .5) * 8, .5, (Math.random() - .5) * 8, 2, 4);
  }

"""
v = cut(v, '  /* events that depend on animation time', '  const VP = new Float32Array(16)', events)
v = rep(v, "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -11;", "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -13;")
v = rep(v, "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = -3;", "audio.play('whine'); ring.on = 1; ring.t = 0; ring.z = 0;")
v = rep(v, "const p = posOf('weak_core_1'); parts.emit('water', p[0], p[1], p[2] - .6, 8, 8); ", "const p = posOf('weak_core_1'); ")
v = rep(v, "if (line && /rivets|mouth|bolt$/.test(p.name)) return;", "if (line && /rivets|mouth|seams|grooves|glint|cheek|lip/.test(p.name)) return;")
v = rep(v, "!/^weak_core|^eye_[LR]$|^spyglass_lens$|^knee_light/.test(p.name) || ui.hidden[p.name] || g > 7", "!/^weak_core|^wing_joint/.test(p.name) || ui.hidden[p.name] || g > 7")
v = rep(v, "c = srgb(ctrl.phase === 3 && eyeP ? '7FE8FF' : p.hex);", "c = srgb(p.hex);")
v = rep(v, "w[14] + (p.name === 'weak_core_2' ? .7 : -.6)", "w[14] - .7")
v = rep(v, "(eyeP ? (ctrl.phase === 3 ? 1.5 : .8) : ctrl.phase > 1 ? 2.3 : 1.2) * ui.size", "(/^wing/.test(p.name) ? (ctrl.phase > 1 ? 1.9 : .5) : ctrl.phase === 3 ? 3.2 : ctrl.phase === 2 ? 2.2 : 1.5) * ui.size")
v = rep(v, "ctrl.phase === 3 && /^eye_[LR]$/.test(p.name);", "ctrl.phase === 3 && /^weak_core/.test(p.name);")
# rainbow behind the whale in phase 3 (viewer only, five soft arcs)
v = rep(v, "const floor = flat(", "const BOW = [[1, .45, .45], [1, .75, .35], [1, .95, .45], [.55, .9, .55], [.5, .7, 1]].map((col, b) => { const v_ = [], ix = [], r = 11.4 - b * .62;\n    for (let i = 0; i <= 40; i++) { const a = i / 40 * Math.PI; v_.push(Math.cos(a) * r, 4 + Math.sin(a) * r, 3.5, Math.cos(a) * (r - .62), 4 + Math.sin(a) * (r - .62), 3.5); if (i < 40) { const k = i * 2; ix.push(k, k + 1, k + 2, k + 1, k + 3, k + 2); } }\n    return flat(v_, ix, col); });\n  const floor = flat(")
v = rep(v, "    const passes = ui.outline", "    if (ctrl.phase === 3 && md === 0 && !view && Math.cos(c.yaw) > -.2) { gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.depthMask(false); gl.uniform1f(main.u.mode, 3); gl.uniform1f(main.u.alpha, .5);\n      for (const b of BOW) { b.solid = 1; drawMesh(b, I); } gl.depthMask(true); gl.disable(gl.BLEND); gl.uniform1f(main.u.alpha, 1); }\n    const passes = ui.outline")
v = v.replace("target: [0, 7, 0], shake", "target: [0, 7.2, 0], shake")
v = v.replace("dist: 37,", "dist: 40,").replace("Front: [0, .06, 34]", "Front: [0, .05, 39]").replace("Side: [-Math.PI / 2, .06, 34]", "Side: [-Math.PI / 2, .05, 39]").replace("Back: [Math.PI, .06, 34]", "Back: [Math.PI, .05, 39]").replace("'Three quarter': [.62, .14, 35]", "'Three quarter': [.62, .14, 40]").replace("Top: [0, 1.45, 36]", "Top: [0, 1.45, 40]").replace("'Game camera': [Math.PI - .3, .52, 46]", "'Game camera': [Math.PI - .3, .52, 52]")
v = v.replace("Math.PI - .3", "Math.PI - .3")
wr('view.js', v)

h = base('board.html').replace('StormAdmiral', 'SkyWhale')
h = rep(h, 'Reference turnaround of the teal and brass admiral robot, front side and back', 'Reference turnaround of the flying whale boss, front side and back')
h = rep(h, 'Reference of the three boss phases', 'Reference of the three whale boss phases')
wr('board.html', h)
wr('build.js', base('build.js').replace('StormAdmiral', 'SkyWhale'))
wr('export.js', base('export.js'))
print('ok')
