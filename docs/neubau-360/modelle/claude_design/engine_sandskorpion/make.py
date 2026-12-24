# python make.py : derives model.js from the MegaKoloss geometry kit plus the SandSkorpion builder; view.js from patch_view.py
import io, re, os
D = os.path.dirname(os.path.abspath(__file__))
def read(p): return io.open(os.path.join(D, p), encoding='utf8').read()
t = read('../engine_titan/model.js')
def cut(a, b): return t[t.index(a):t.index(b)]

kit = cut('/* ---------- small maths', '/* ---------- builder ----------')
tail = cut('function bounds(tris)', '/* ---------- animation: one pose')
quat_glb = cut('const quat = r', 'function glb(model, gameNames)')
glb = cut('function glb(model, gameNames)', '/* ---------- self test')

extra = '''
function washerY(r0, r1, h, n, zs) { return washer(r0, r1, h, n).map(t => t.map(v => [v[0], v[2], v[1] * (zs || 1)])).map(t => [t[0], t[2], t[1]]); }
function washerX(r0, r1, d, n) { return washer(r0, r1, d, n).map(t => t.map(v => [v[2], v[1], -v[0]])); }
'''
# detail budget: fewer round segments on big discs, plain boxes for small bevels
def rep(a, b):
    global kit
    assert kit.count(a) == 1, a
    kit = kit.replace(a, b)
rep("function cyl(r0, r1, h, n) { // axis Y\n", "function cyl(r0, r1, h, n) { // axis Y\n  if (n > 8) n = Math.max(8, Math.round(n * .7));\n")
rep("function washer(r0, r1, d, n) { // axis Z\n", "function washer(r0, r1, d, n) { // axis Z\n  if (n > 9) n = Math.max(9, Math.round(n * .66));\n")
rep("function bev(w, h, d, b, taperTop) { // chamfered box, 44 triangles\n", "function bev(w, h, d, b, taperTop) { // chamfered box, 44 triangles; small ones stay plain\n  if (!taperTop && Math.max(w, h, d) < 1.95) return box(w, h, d);\n")
def rep_tail(a, b):
    global tail
    assert tail.count(a) == 1, a
    tail = tail.replace(a, b)
rep_tail("for (const v of t) {\n      const r = sub(v, p.pivot), key", "for (const v of t) {\n      const nv = p.smooth ? norm(sub(v, p.smooth)) : n;\n      const r = sub(v, p.pivot), key")
rep_tail("n.map(x => Math.round(x * 1e3)).join();", "nv.map(x => Math.round(x * 1e3)).join();")
rep_tail("nrm.push(...n); col.push", "nrm.push(...nv); col.push")
rep_tail("shade = p.glow ? 1 :", "shade = p.glow || p.smooth ? 1 :")
head = read('part_spec.js')
out = head + kit + extra + read('part_build.js') + tail + read('part_anim.js') + quat_glb + glb + read('part_test.js')
io.open(os.path.join(D, 'model.js'), 'w', encoding='utf8', newline='\n').write(out)
print('model.js', len(out))
