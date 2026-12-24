# python -X utf8 derive.py : builds model.js, view.js, board.html, build.js and export.js
# from the MegaKoloss geometry kit, the WolkenKite viewer and the EisZermalmer parts in this folder.
import io, os, re
D = os.path.dirname(os.path.abspath(__file__))
def read(p): return io.open(os.path.join(D, p), encoding='utf8').read()
def write(p, s): io.open(os.path.join(D, p), 'w', encoding='utf8', newline='\n').write(s)
def sub(text, a, b, n=1):
    assert text.count(a) == n, (a, text.count(a))
    return text.replace(a, b)

t = read('../engine_titan/model.js')
def cut(a, b): return t[t.index(a):t.index(b)]
kit = cut('/* ---------- small maths', '/* ---------- builder ----------')
tail = cut('function bounds(tris)', '/* ---------- animation: one pose')
quat_glb = cut('const quat = r', 'function glb(model, gameNames)')
glb = cut('function glb(model, gameNames)', '/* ---------- self test')
extra = '''
function washerY(r0, r1, h, n, zs) { return washer(r0, r1, h, n).map(t => t.map(v => [v[0], v[2], v[1] * (zs || 1)])).map(t => [t[0], t[2], t[1]]); }
'''
kit = sub(kit, "function cyl(r0, r1, h, n) { // axis Y\n", "function cyl(r0, r1, h, n) { // axis Y\n  if (n > 10) n = Math.max(10, Math.round(n * .85));\n")
tail = sub(tail, "for (const v of t) {\n      const r = sub(v, p.pivot), key", "for (const v of t) {\n      const nv = p.smooth ? norm(sub(v, p.smooth)) : n;\n      const r = sub(v, p.pivot), key")
tail = sub(tail, "n.map(x => Math.round(x * 1e3)).join();", "nv.map(x => Math.round(x * 1e3)).join();")
tail = sub(tail, "nrm.push(...n); col.push", "nrm.push(...nv); col.push")
tail = sub(tail, "shade = p.glow ? 1 :", "shade = p.glow || p.smooth ? 1 :")

test = read('../engine_wolkenkite/part_test.js')
test = sub(test, "/rivets|weave|decals|flag|bell|shine/", "/rivets|bolt|shine|trim|disc|fringe|cross|hole/")
test = sub(test, "&& !/^prop_/.test(p.name)) {", "&& !/^(exhaust_pipe|eye_shine)_/.test(p.name)) {")
test = sub(test, "; propeller blades mirrored by angle, not checked", "; the head chimneys differ and both eye highlights sit on the same side, on purpose")
write('model.js', read('part_spec.js') + kit + extra + read('part_build.js') + tail + read('part_anim.js') + quat_glb + glb + test)

v = read('../engine_wolkenkite/view.js')
v = sub(v, '/* WolkenKite engine, part 2', '/* EisZermalmer engine, part 2')
a, b = v.index('const PALETTES ='), v.index('/* ---------- matrices')
v = v[:a] + """const PALETTES = { Original: {}, Mint: { ice: 'A8EBCF', iceLight: 'D8F8EA', iceDeep: '6FC3A4', pink: '7A5BD0', pinkDeep: '5B3FA8' },
  Sunset: { ice: 'FFC79A', iceLight: 'FFE4C9', iceDeep: 'E08E62', pink: '8E3FA0', pinkDeep: '6C2A80' }, Night: { ice: '5E7FC0', iceLight: '8FA9DD', iceDeep: '40598F', pink: 'F0A52C', pinkDeep: 'C07C14' } };

""" + v[b:]
v = sub(v, "c: [.85, .55, .2], sh: 2", "c: [.72, .92, 1], sh: 2")
v = sub(v, "names.forEach(k => head[k] = 0);", "names.forEach(k => head[k] = 0);")
v = sub(v, "!p.glow || !/weak_core|prop_lamp/.test(p.name)", "!p.glow || !/weak_core|mitten_core/.test(p.name)")
v = sub(v, "(p.name === 'weak_core_4' ? .8 : -.9)", "(p.name === 'weak_core_2' ? .9 : -.9)")
v = sub(v, "(p.name === 'weak_core_1' ? 3.6 : 2.4)", "(p.name === 'weak_core_1' ? 3.4 : 2.0)")
v = sub(v, "/rivets|shine|pupil/.test(p.name)", "/rivets|shine|pupil|bolt/.test(p.name)")
v = sub(v, "(at(.6) || at(1.8))", "(at(1.2) || at(2.38))")
v = sub(v, "posOf(at(.6) ? 'wheel_L' : 'wheel_R')", "posOf(at(1.2) ? 'foot_L' : 'foot_R')")
v = v.replace("posOf('prop_hub_R')", "posOf('mitten_R')")
v = sub(v, "/^prop_|wheel|gear/", "/wheel|gear/")
v = sub(v, "Tap the kite", "Tap the titan") if "Tap the kite" in v else v
v = sub(v, "y: 29, z: -6", "y: 31, z: -6")
# damage smoke rises behind the titan so it never hides the face
v = sub(v, "parts.emit('smoke', (Math.random() - .5) * 9, 18, -4, 1, 1)", "parts.emit('smoke', (Math.random() - .5) * 9, 18, 5, 1, 1)")
v = sub(v, "g: -2.2, life: 1.8, size: 2.6", "g: -2.2, life: 1.8, size: 1.8")
write('view.js', v)

h = read('../engine_wolkenkite/board.html')
h = h.replace('WolkenKite showcase', 'EisZermalmer showcase').replace('WolkenKite - Titan 17', 'EisZermalmer - Titan 12').replace('3D view of WolkenKite', '3D view of EisZermalmer')
h = h.replace('Tap the kite to hit it.', 'Tap the titan to hit it.')
h = sub(h, 'Reference sheet of WolkenKite: a brass robot in a basket on a rainbow kite, front, side and back', 'Reference sheet of EisZermalmer: a snow headed ice armour robot with pink mittens, front, side and back')
h = h.replace('linear-gradient(#58b4f4, #b9e6ff 60%, #e8f8ff)', 'linear-gradient(#3f8fdc, #8fcdf6 60%, #dff3ff)')
write('board.html', h)
write('build.js', sub(read('../engine_wolkenkite/build.js'), '<title>WolkenKite showcase</title>', '<title>EisZermalmer showcase</title>'))
write('export.js', read('../engine_wolkenkite/export.js'))
print('ok', len(v), len(h))
