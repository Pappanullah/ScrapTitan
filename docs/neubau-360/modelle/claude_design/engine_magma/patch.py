"""Builds engine_magma/{model,view}.js, board.html, build.js, export.js from engine_gold."""
import os, re
D = os.path.dirname(os.path.abspath(__file__))
G = os.path.join(D, '..', 'engine_gold')
rd = lambda p: open(p, encoding='utf-8').read()


def wr(n, s):
    open(os.path.join(D, n), 'w', encoding='utf-8', newline='\n').write(s)


def sub(s, old, new, count=1):
    assert s.count(old) >= 1, 'missing: ' + old[:80]
    return s.replace(old, new) if count == 0 else s.replace(old, new, count)


def cut(s, a, b, new):
    i, j = s.index(a), s.index(b)
    return s[:i] + new + s[j:]


# ---------------- model ----------------
m = rd(os.path.join(G, 'model.js'))
m = sub(m, 'GoldColossus engine', 'MagmaSmith engine')
SPEC = """const SPEC = {
  id: 'Boss_MagmaSmith', name: 'MagmaSmith', type: 'BOSS', seed: 11,
  // Height is the brief's 14. Width and depth follow the reference sheet (brief guide value was 12 x 14 x 12).
  size: [12.0, 14, 5.8], guideSize: [12, 14, 12], budget: 5000, partCap: 600,
  glow: { core: '7FE8FF', eye: 'FFF0A0', mouth: 'FF7A1A', lava: 'FF7A1A' },
  palette: { rock: '6E6878', iron: '514B5C', brass: 'FFC445', leather: 'C0713A', belt: '8A4C2A', steel: '8C95AA', copper: 'D2703C', skin: 'F4C9A0', ivory: 'F6EBCB', pupil: '2A2030' },
  personality: { speed: .9, bounce: 1, anticipation: 1.15, overshoot: 1.2 },
  sound: { hum: 48, clonk: 170, whine: 170 }
};

"""
m = cut(m, 'const SPEC = {', '/* ---------- small maths', SPEC)
m = cut(m, '/* ---------- builder ---------- */', 'function bounds(tris)', rd(os.path.join(D, 'build_part.js')))

# phase conditions: the furnace door opens further in every phase
m = cut(m, '// Lasting condition per phase', 'const ROOT = SPEC.id;', """// Lasting condition per phase: how far the furnace door stays open.
const CONDITION = { phase2: { lid: .75, drop: [] }, phase3: { lid: 1.25, drop: ['shoulder_gear_L', 'shoulder_gear_R'] } };
""")
m = sub(m, "const both = f => { f('L', -1); f('R', 1); };", "const both = f => { f('L', -1); f('R', 1); };\n  const HAND = n => n === 'R' ? 'hammer_head' : 'hand_L';")
m = sub(m, "'hand_' + n", 'HAND(n)', 0)
m = sub(m, "R('pipe_' + n", "R('hose_' + n", 0)
m = sub(m, "M('coins_shoulder_' + n", "M('shoulder_gear_' + n", 0)
m = sub(m, "R('coins_shoulder_' + n", "R('shoulder_gear_' + n", 0)
m = sub(m, "Sc('coins_head'", "Sc('chimney'")
# attack 1 is a one handed hammer slam, the other arm braces
m = sub(m, "both((n, s) => { R('arm_' + n, 2.75 * wind + .5 * slam * ov, 0, s * .22 * wind + s * .06 * slam); R('forearm_' + n, .35 * wind + .3 * slam); R(HAND(n), .3 * wind - .25 * slam); });\n    R('body', .2 * wind * an - .6 * slam * ov);",
        "R('arm_R', 2.7 * wind + .75 * slam * ov, 0, .3 * wind + .08 * slam); R('forearm_R', .45 * wind + .25 * slam); R('hammer_head', .3 * wind - .2 * slam);\n    R('arm_L', -.45 * wind + .35 * slam, 0, -.4 * wind - .2 * slam); R('forearm_L', .5 * wind);\n    R('body', .2 * wind * an - .5 * slam * ov, -.34 * wind + .2 * slam);")
m = sub(m, '} else if (state === \'attack2\') { // coin cannon: lean back, chest charges, lid snaps open and fires',
        "} else if (state === 'attack2') { // lava mortar: lean forward, the chimney swells and fires")
m = sub(m, "R('body', .2 * wind * an - .26 * shot * ov); R(head, .22 * wind - .3 * shot);", "R('body', -.3 * wind * an + .2 * shot * ov); R(head, .22 * wind - .2 * shot);")
# gears, door, jaw and brows
m = sub(m, "R('chest_lid', Math.min(1.3, chest * .6)); M('coins_head', 0, Math.max(0, chest) * .12, 0);",
        "R('furnace_door', 0, -Math.max(0, Math.min(1.9, chest * 1.5)), 0); M('chimney', 0, Math.max(0, chest) * .08, 0);\n  { const q = S.loop ? u * W : sm(0, S.d, T) * W * 2; R('back_gear_small', 0, 0, state === 'idle' || state === 'stun' ? q / 7 * 2 : q); }")
m = sub(m, "M('jaw', 0, -.22 * jaw, -.02 * jaw); Sc('mouth_inner', 1, 1 + .35 * jaw, 1);", "M('jaw', 0, -.17 * jaw, -.02 * jaw); Sc('mouth_inner', 1 + .08 * jaw, 1 + .7 * jaw, 1);")
m = sub(m, "both(n => { M('eyelid_' + n, 0, Math.max(0, -lid) * .22 - Math.max(0, lid) * .34, 0); Sc('eyelid_' + n, 1, 1 + Math.max(0, lid) * 2.6, 1); M('eye_pupil_' + n, look[0], look[1], 0); });",
        "both(n => { const shut = Math.max(0, lid); M('brow_' + n, 0, Math.max(0, -lid) * .18 - shut * .2, 0); Sc('eye_' + n, 1, 1 - .85 * Math.min(1, shut), 1); M('eye_pupil_' + n, look[0], look[1], 0); });")

PAIRED = "const PAIRED = ['eye', 'eye_pupil', 'brow', 'shoulder', 'shoulder_rim', 'shoulder_gear', 'shoulder_light', 'arm', 'elbow', 'forearm', 'forearm_bands', 'hose', 'leg', 'knee', 'leg_light', 'shin', 'foot', 'foot_band'];\n"
m = cut(m, 'const PAIRED = [', 'const REQUIRED = [', PAIRED)
m = cut(m, 'const REQUIRED = [', 'const NEEDCLIPS', "const REQUIRED = ['body', 'head_or_core', 'jaw', 'mouth_inner', 'teeth', 'helmet', 'anvil', 'apron_top', 'apron_skirt', 'hammer_head', 'hand_L', 'chimney', 'furnace_door', 'weak_core_1', 'weak_core_2', 'weak_core_3', 'chest_gear', 'back_gear'].concat(...PAIRED.map(n => [n + '_L', n + '_R']));\n")
m = sub(m, 'const DECOR = /rivets|trim|bars|coins|light|cuff|bands|ring|eyelid/;', 'const DECOR = /rivets|cracks|bands|light|rim|rings|straps|brow/;')
m = sub(m, "T('Exact part names'", "T('Exact part names'") if "T('Exact part names'" in m else m
# symmetry is measured about the torso axis: the hammer makes the bounding box centre sit off the body
m = sub(m, "T('Mirror symmetry L and R', sym < .15", "T('Mirror symmetry L and R', sym < .15")
m = sub(m, 'let sym = 0, pairs = 0;', 'let sym = 0, pairs = 0; const axis2 = model.map.body.bounds.min[0] + model.map.body.bounds.max[0];')
m = sub(m, 'Math.abs(p.bounds.min[0] + q.bounds.max[0]), Math.abs(p.bounds.max[0] + q.bounds.min[0])', 'Math.abs(p.bounds.min[0] + q.bounds.max[0] - axis2), Math.abs(p.bounds.max[0] + q.bounds.min[0] - axis2)')
# manifest note: what the game must recolour, because a phase colour change is not part of a GLB
m = sub(m, "clips: Object.entries(STATES).map(", "phases: [{ phase: 1, note: 'as exported' }, { phase: 2, note: 'furnace_door open, lava drips' }, { phase: 3, note: 'game recolours hammer_head to Neon FF7A1A, furnace_door fully open, confetti' }],\n    clips: Object.entries(STATES).map(")
wr('model.js', m)

# ---------------- view ----------------
v = rd(os.path.join(G, 'view.js'))
v = sub(v, 'GoldColossus engine', 'MagmaSmith engine')
v = cut(v, 'const PALETTES = {', '/* ---------- matrices', """const PALETTES = { Original: {}, Frost: { rock: '5A7FA6', iron: '34507A', brass: 'CFE8F6', leather: '3F5E96', belt: '2E4470', copper: '6C86A8' },
  Moss: { rock: '55705A', iron: '34493C', brass: 'D9B44A', leather: '7A6232', belt: '4E3F22', copper: '8F6A3A' }, Midnight: { rock: '4C3C78', iron: '2E2A52', brass: 'C9B6FF', leather: '7A2F63', belt: '521E44', copper: '6A4A90' } };

""")
v = sub(v, "ball: { c: [1, .78, .1], sh: 0, g: 10, life: .62, size: 3.0 } };",
        "lava: { c: [1, .45, .08], sh: 0, g: 14, life: 1.5, size: .6, bounce: .2 }, ball: { c: [1, .45, .08], sh: 0, g: 10, life: .62, size: 3.0 } };")
v = sub(v, "shard: { c: [.92, .66, .18]", "shard: { c: [.34, .31, .38]")
v = sub(v, "d.set([x, y, z, 1, .78, .1, 0, 0], i * 8)", "d.set([x, y, z, 1, .45, .08, 0, 0], i * 8)")
# events
v = sub(v, "audio.play('stomp'); audio.play('coins');", "audio.play('stomp'); audio.play('clank');")
v = sub(v, "parts.emit('dust', 0, .4, -3.2, 13, 24); parts.emit('coin', 0, 1, -3.4, 10, 16);", "parts.emit('dust', 2, .4, -3.2, 13, 24); parts.emit('lava', 2, 1, -3.4, 10, 20); parts.emit('spark', 2, 1, -3.4, 12, 16);")
v = sub(v, "const c = posOf('coins_head')", "const c = posOf('chimney'); c[1] += 3.2")
v = sub(v, "parts.emit('coin', x, .4, z, 9, 18); parts.emit('spark'", "parts.emit('lava', x, .4, z, 9, 18); parts.emit('spark'")
v = sub(v, "audio.play('roar'); cam.shake = .8; parts.emit('dust', 0, .4, 0, 15, 24); parts.emit('coin', 0, 12, 0, 9, 18);",
        "audio.play('roar'); cam.shake = .8; parts.emit('dust', 0, .4, 0, 15, 24); parts.emit('spark', 0, 12, -1, 12, 24);")
v = sub(v, "audio.play('coins'); cam.shake = .6; parts.emit('coin', 0, 13, -.5, 12, 24);", "audio.play('clank'); cam.shake = .6; parts.emit('lava', 0, 11, -.5, 14, 24);")
v = cut(v, "for (const n of ['pipe_L', 'pipe_R'])", "if (ctrl.state === 'idle' && Math.random() < .15)", """{ const i = model.idx.chimney, p = model.parts[i], w = world[i], y = p.bounds.max[1] - p.pivot[1] + .4;
      parts.emit('smoke', w[4] * y + w[12], w[5] * y + w[13], w[6] * y + w[14], .6, 1); }
    """)
v = sub(v, "if (ctrl.phase >= 2) parts.emit('coin', (Math.random() - .5) * 3, 13.6, -.6, 3, ctrl.phase - 1);",
        "if (ctrl.phase >= 2) parts.emit('lava', (Math.random() < .5 ? -1 : 1) * (3 + Math.random() * 2), 9 + Math.random() * 2, -1.5, 4, ctrl.phase);")
v = sub(v, "if (ctrl.phase === 3) parts.emit('star', (Math.random() - .5) * 8", "if (ctrl.phase === 3) parts.emit('confetti', (Math.random() - .5) * 8, 15, -1, 5, 3);\n    if (ctrl.phase === 3) parts.emit('star', (Math.random() - .5) * 8")
# phase 3: the hammer glows, the cores brighten
v = sub(v, 'uniform float mode,glow,flash,pulse,alpha;', 'uniform float mode,glow,flash,pulse,alpha,heat;')
v = sub(v, 'col=mix(col,vec3(1.),flash);', 'col=mix(col,vec3(1.,.62,.12)*(.75+.45*max(dot(n,light),0.)),heat);col=mix(col,vec3(1.),flash);')
v = sub(v, "const hot = !line && md === 0 && ctrl.phase === 3 && /^weak_core/.test(p.name);",
        "const hot = false; gl.uniform1f(main.u.heat, !line && md === 0 && ctrl.phase === 3 && p.name === 'hammer_head' ? .82 + .12 * Math.sin(clock * 6) : 0);")
v = sub(v, "if (line && /rivets|glint/.test(p.name)) return;", "if (line && /rivets|cracks/.test(p.name)) return;")
v = sub(v, "gl.uniform1f(main.u.outline, 0); gl.uniform1f(main.u.flash, 0); gl.uniform1f(main.u.glow, 0);", "gl.uniform1f(main.u.outline, 0); gl.uniform1f(main.u.flash, 0); gl.uniform1f(main.u.glow, 0); gl.uniform1f(main.u.heat, 0);")
v = sub(v, "gl.uniform1f(main.u.alpha, 1); gl.uniform1f(main.u.glow, 0);", "gl.uniform1f(main.u.alpha, 1); gl.uniform1f(main.u.glow, 0); gl.uniform1f(main.u.heat, 0);")
v = sub(v, "c = srgb(ctrl.phase === 3 && !eyeP ? 'FF8FEB' : p.hex)", "c = srgb(p.hex)")
v = sub(v, "w[14] + (p.name === 'weak_core_3' ? .9 : -.75)", "w[14] + (/weak_core_[23]/.test(p.name) ? .9 : -.75)")
v = sub(v, "(eyeP ? 1.0 : 2.0)", "(eyeP ? .9 : 1.8)")
v = sub(v, "[0, 7, 0] : [world[i][12]", "[0, 7, 0] : [world[i][12]")
wr('view.js', v)

# ---------------- artboard template, builder, exporter ----------------
b = rd(os.path.join(G, 'board.html')).replace('GoldColossus', 'MagmaSmith')
b = b.replace('Reference turnaround of the golden treasure chest robot, front side and back', 'Reference turnaround of the blacksmith golem boss, front side and back')
wr('board.html', b)
bj = rd(os.path.join(G, 'build.js')).replace('GoldColossus', 'MagmaSmith')
wr('build.js', bj)
wr('export.js', rd(os.path.join(G, 'export.js')))
print('patched')
