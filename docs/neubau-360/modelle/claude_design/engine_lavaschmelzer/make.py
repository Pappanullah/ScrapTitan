# python make.py : geometry kit and GLB writer come from engine_titan, the rest is our own
import io, os
D = os.path.dirname(os.path.abspath(__file__))
def read(p): return io.open(os.path.join(D, p), encoding='utf8').read()
import sys
sys.path.insert(0, D)
sys.dont_write_bytecode = True
from patches import VIEW, BOARD
def read_patches(): return VIEW
t = read('../engine_titan/model.js')
def cut(a, b): return t[t.index(a):t.index(b)]
kit = cut('/* ---------- small maths', '/* ---------- builder ----------')
glb = cut('const quat = r', 'function parse(bytes)') + cut('function parse(bytes)', '/* ---------- self test')
def rep(a, b):
    global glb
    assert glb.count(a) == 1, a
    glb = glb.replace(a, b)
old = "[[.04, ri], [.22, ro], [.55, ro], [.73, ri]]"
assert kit.count(old) == 1
kit = kit.replace(old, "[[.05, ri], [.25, ro], [.62, ro]]")
out = read('part_spec.js') + kit + read('part_build.js') + read('part_anim.js') + '\n/* ---------- GLB export ---------- */\n' + glb + read('part_test.js')
io.open(os.path.join(D, 'model.js'), 'w', encoding='utf8', newline='\n').write(out)
print('model.js', len(out))

# viewer: the WolkenKite viewer (state machine, pools, audio, camera) patched for this body
v = read('../engine_wolkenkite/view.js')
def vr(a, b, n=1):
    global v
    assert v.count(a) >= 1, a
    v = v.replace(a, b) if n == 0 else v.replace(a, b, n)
for a, b, n in read_patches():
    vr(a, b, n)
io.open(os.path.join(D, 'view.js'), 'w', encoding='utf8', newline='\n').write(v)
print('view.js', len(v))

# artboard template: same, patched
h = read('../engine_wolkenkite/board.html')
for a, b in BOARD:
    assert a in h, a
    h = h.replace(a, b)
io.open(os.path.join(D, 'board.html'), 'w', encoding='utf8', newline='\n').write(h)
