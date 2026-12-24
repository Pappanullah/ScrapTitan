import io
def read(p): return io.open(p,encoding='utf8').read()
def write(p,s): io.open(p,'w',encoding='utf8',newline='\n').write(s)
def rep(s,a,b,n=1):
    assert s.count(a)==n,(a,s.count(a))
    return s.replace(a,b)
v=read('../engine_wolkenkite/view.js')
v=rep(v,'WolkenKite engine, part 2','SandSkorpion engine, part 2')
a=v.index('const PALETTES'); b=v.index('/* ---------- matrices')
v=v[:a]+"""const PALETTES = { Original: {}, Lava: { gold: 'C4502A', goldLight: 'EE7A2C', brass: '8A2F22', copper: '6A2A22' },
  Ice: { gold: '7FAED8', goldLight: 'C4E2F4', brass: '54799F', copper: '46609A' }, Toxic: { gold: '7FB23A', goldLight: 'B4D64A', brass: '4F7F34', copper: '5A4A86' } };

"""+v[b:]
v=rep(v,"at(.6) ? 'wheel_L' : 'wheel_R'","at(.6) ? 'foot_2_L' : 'foot_2_R'")
v=rep(v,"posOf('prop_hub_R')","posOf('weak_core_2')")
v=rep(v,"/weak_core|prop_lamp/","/weak_core|claw_core/")
v=rep(v,'vec3(.66,.86,.55),vec3(.74,.91,.62)','vec3(.91,.79,.52),vec3(.95,.85,.6)')
v=rep(v,"z = w[14] + (p.name === 'weak_core_4' ? .8 : -.9)","z = w[14] + (p.name === 'weak_core_2' ? 1.4 : -.9)")
v=rep(v,"(p.name === 'weak_core_1' ? 3.6 : 2.4)","(p.name === 'weak_core_1' ? 3.0 : p.name === 'weak_core_2' ? 4.6 : 1.8)")
write('view.js',v)

b=read('../engine_wolkenkite/board.html')
b=rep(b,'WolkenKite showcase','SandSkorpion showcase')
b=rep(b,'WolkenKite - Titan 17','SandSkorpion - Titan 16')
b=rep(b,'3D view of WolkenKite.','3D view of SandSkorpion.')
b=rep(b,'Tap the kite to hit it.','Tap the scorpion to hit it.')
b=rep(b,'Reference sheet of WolkenKite: a brass robot in a basket on a rainbow kite, front, side and back','Reference sheet of SandSkorpion: a golden mechanical scorpion with a caged lantern tail, seen from top, side and front')
b=rep(b,'linear-gradient(#58b4f4, #b9e6ff 60%, #e8f8ff)','linear-gradient(#7cc6f7, #cdeefd 55%, #f6e7bd)')
write('board.html',b)

s=read('../engine_wolkenkite/build.js')
s=rep(s,'<title>WolkenKite showcase</title>','<title>SandSkorpion showcase</title>')
write('build.js',s)
