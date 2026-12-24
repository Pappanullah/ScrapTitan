# python make.py : derives model.js and view.js from the titan engines; only spec, builder and poses are NeonNarr's own
import io, os
D = os.path.dirname(os.path.abspath(__file__))
def read(p): return io.open(os.path.join(D, p), encoding='utf8').read()
def write(p, s): io.open(os.path.join(D, p), 'w', encoding='utf8', newline='\n').write(s)
def rep(s, a, b, n=1):
    assert s.count(a) == n, (a, s.count(a))
    return s.replace(a, b)
t = read('../engine_titan/model.js')
def cut(a, b): return t[t.index(a):t.index(b)]
kit = cut('/* ---------- small maths', '/* ---------- builder ----------')
tail = cut('function bounds(tris)', '/* ---------- animation: one pose')
quat_glb = cut('const quat = r', 'function glb(model, gameNames)')
glb = cut('function glb(model, gameNames)', '/* ---------- self test')
w = read('../engine_wolkenkite/part_build.js')
helpers = w[w.index('function sphereish'):w.index('function build(spec)')]
extra = '''
function washerY(r0, r1, h, n, zs) { return washer(r0, r1, h, n).map(t => t.map(v => [v[0], v[2], v[1] * (zs || 1)])).map(t => [t[0], t[2], t[1]]); }
'''
# detail budget: fewer round segments on big discs, plain boxes for small bevels
kit = rep(kit, "function cyl(r0, r1, h, n) { // axis Y\n", "function cyl(r0, r1, h, n) { // axis Y\n  if (n > 8) n = Math.max(8, Math.round(n * .8));\n")
kit = rep(kit, "function bev(w, h, d, b, taperTop) { // chamfered box, 44 triangles\n", "function bev(w, h, d, b, taperTop) { // chamfered box, 44 triangles; small ones stay plain\n  if (!taperTop && Math.max(w, h, d) < 1.2) return box(w, h, d);\n")
tail = rep(tail, "for (const v of t) {\n      const r = sub(v, p.pivot), key", "for (const v of t) {\n      const nv = p.smooth ? norm(sub(v, p.smooth)) : n;\n      const r = sub(v, p.pivot), key")
tail = rep(tail, "n.map(x => Math.round(x * 1e3)).join();", "nv.map(x => Math.round(x * 1e3)).join();")
tail = rep(tail, "nrm.push(...n); col.push", "nrm.push(...nv); col.push")
tail = rep(tail, "shade = p.glow ? 1 :", "shade = p.glow || p.smooth ? 1 :")
test = read('../engine_wolkenkite/part_test.js')
test = rep(test, "propeller blades mirrored by angle, not checked", "all mirrored pairs checked")
test = rep(test, "/rivets|weave|decals|flag|bell|shine/", "/rivets|slit|slats|shine|toe_bell/")
write('model.js', read('part_spec.js') + kit + extra + helpers + read('part_build.js') + tail + read('part_anim.js') + quat_glb + glb + test)

v = read('../engine_wolkenkite/view.js')
v = rep(v, "WolkenKite engine, part 2", "NeonNarr engine, part 2")
a, b = v.index('const PALETTES = {'), v.index('/* ---------- matrices')
v = v[:a] + """const PALETTES = { Original: {}, Frost: { pink: '4F8FD8', pinkLight: '7DB4EC', purple: '2F4F9E', gold: 'D8E4EE', goldDark: '8FA6BC' },
  Lava: { pink: 'D2421F', pinkLight: 'F06A28', purple: '6A2430', gold: 'FFB02E', goldDark: 'B86A18' }, Toxic: { pink: '5FAE3A', pinkLight: '86CC4A', purple: '5A3C92', gold: 'E8DA45', goldDark: 'A89422' } };

""" + v[b:]
v = rep(v, "!/^prop_|wheel|gear/.test", "!/gear/.test")
v = rep(v, "s === 'walk' && (at(.6) || at(1.8))", "s === 'walk' && (at(.8) || at(2.4))")
v = rep(v, "posOf(at(.6) ? 'wheel_L' : 'wheel_R'); parts.emit", "posOf(at(.8) ? 'foot_L' : 'foot_R'); audio.play('bell'); parts.emit")
v = rep(v, "const h = posOf('prop_hub_R'); parts.emit('star', h[0], h[1], h[2] - 2, 14, 8)", "const h = posOf('juggle_gear_R'); audio.play('bell'); parts.emit('star', h[0], h[1], h[2] - 2, 14, 8)")
v = rep(v, "    prevU = T;\n", "    if (s === 'attack2' && T > .85 && T < 1.9 && !ui.paused) for (const n of ['juggle_gear_L', 'juggle_gear_R']) { const q = posOf(n); parts.emit('charge', q[0], q[1], q[2], 2, 1); }\n    if (s === 'taunt' && (at(.6) || at(1.3))) audio.play('bell');\n    prevU = T;\n")
v = rep(v, "for (const n of ['exhaust_pipe_L', 'exhaust_pipe_R']) {", "for (const n of ['exhaust_pipe_L', 'exhaust_pipe_R', 'hat_chimney']) {")
v = rep(v, "const x = (p.bounds.min[0] + p.bounds.max[0]) / 2 - p.pivot[0], y = p.bounds.max[1] - p.pivot[1];\n      parts", "const x = (p.bounds.min[0] + p.bounds.max[0]) / 2 - p.pivot[0], y = p.bounds.max[1] - p.pivot[1], z = (p.bounds.min[2] + p.bounds.max[2]) / 2 - p.pivot[2];\n      parts")
v = rep(v, "parts.emit('smoke', w[0] * x + w[4] * y + w[12], w[1] * x + w[5] * y + w[13], w[2] * x + w[6] * y + w[14], 1.2, 1);", "parts.emit('smoke', w[0] * x + w[4] * y + w[8] * z + w[12], w[1] * x + w[5] * y + w[9] * z + w[13], w[2] * x + w[6] * y + w[10] * z + w[14], 1.2, 1);")
v = rep(v, "/weak_core|prop_lamp/.test(p.name)", "/weak_core|juggle_core|ear_lamp/.test(p.name)")
v = rep(v, "p.name === 'weak_core_4' ? .8 : -.9", "p.name === 'weak_core_2' ? .8 : -.9")
v = rep(v, "w[14] + (", "w[14] + (", 1)
v = rep(v, "p.name === 'weak_core_1' ? 3.6 : 2.4", "p.name === 'weak_core_1' ? 3.2 : 2.2")
v = rep(v, "if (line && /rivets|shine|pupil/.test(p.name)) return;", "if (line && /rivets|shine|pupil|neon|slit/.test(p.name)) return;")
v = rep(v, "    click: p => tone(1000 * p, 'sine', .05, .15)", "    bell: p => { tone(1760 * p, 'sine', .35, .08); tone(2637 * p, 'sine', .25, .05, null, .03); },\n    click: p => tone(1000 * p, 'sine', .05, .15)")
v = rep(v, "const plate = names.map(x => /^armor_plate_/.test(x));", "const plate = names.map(x => /^armor_plate_|^juggle_gear_|^body$/.test(x));")
write('view.js', v)

h = read('../engine_wolkenkite/board.html')
h = rep(h, '<title>WolkenKite showcase</title>', '<title>NeonNarr showcase</title>')
h = rep(h, 'WolkenKite - Titan 17', 'NeonNarr - Titan 15')
h = rep(h, 'aria-label="3D view of WolkenKite.', 'aria-label="3D view of NeonNarr.')
h = rep(h, 'Reference sheet of WolkenKite: a brass robot in a basket on a rainbow kite, front, side and back', 'Reference sheet of NeonNarr: a pink and purple jester robot, front, side and back')
h = rep(h, 'Tap the kite to hit it.', 'Tap the jester to hit it.')
write('board.html', h)
b = read('../engine_wolkenkite/build.js').replace('WolkenKite showcase', 'NeonNarr showcase')
write('build.js', b)
write('export.js', read('../engine_wolkenkite/export.js'))
print('ok')
