# model.js = own spec, shared geometry kit from engine_titan, own builder, shared GLB writer, own test
import io, os
D = os.path.dirname(os.path.abspath(__file__))
rd = lambda p: io.open(os.path.join(D, p), encoding='utf-8').read()
t = rd('../engine_titan/model.js')
kit = t[t.index('/* ---------- small maths'):t.index('/* ---------- builder ----------')]
glb = t[t.index('/* ---------- GLB export ----------'):t.index('/* ---------- self test')]
glb = glb.replace("generator: 'ScrapTitan showcase'", "generator: 'ScrapTitan CloudSniper'")
io.open(os.path.join(D, 'model.js'), 'w', encoding='utf-8', newline='\n').write(rd('src_spec.js') + '\n' + kit + rd('src_build.js') + '\n' + glb + rd('src_test.js'))
