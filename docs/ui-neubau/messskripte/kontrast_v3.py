# Messskript UI-Gipfel Welle 2 (Kontrast, 5 Stufen, Atmosphaere, Farbenblind-Simulation).
# Aufruf: python3 -X utf8 kontrast_v3.py  (braucht numpy)
import itertools, json
def h2r(h): h=h.lstrip('#'); return tuple(int(h[i:i+2],16)/255 for i in (0,2,4))
def lin(c): return c/12.92 if c<=0.04045 else ((c+0.055)/1.055)**2.4
def L(h): r,g,b=[lin(x) for x in h2r(h)]; return 0.2126*r+0.7152*g+0.0722*b
def cr(a,b):
    la,lb=L(a),L(b); 
    if la<lb: la,lb=lb,la
    return (la+0.05)/(lb+0.05)
V=dict(
 kontur='#0E111E', fo='#35559F', fu='#25427F', karte='#1B274F', hud='#161C3E', reiter='#1B2A57', feld='#101830', pille='#2A3868',
 weiss='#FFFFFF', dim='#A9B8E0',
 g_o='#4CC85A', g_u='#1E8530', o_o='#FFC04D', o_u='#E07B00', b_o='#4DD2FF', b_u='#1272B8', r_o='#FF7A7C', r_u='#E5383B',
 l_o='#D898FD', l_u='#A44BE6', s_o='#C9D4E6', s_u='#8FA0B5', x_o='#7C8CA3', x_u='#5C6B81',
 cyan='#35C6FF', lila='#BA68F0', gold='#FFD54F', erfolg='#7CFF8A', gefahr='#FF6B6B', orange='#FFA726')
print('--- Text auf Flaechen')
for t in ('weiss','dim'):
    for f in ('fo','fu','karte','hud','reiter','feld','pille'):
        print(f'{t} auf {f}: {cr(V[t],V[f]):.2f}')
print('--- Akzent als Text auf Karte/HUD')
for t in ('cyan','lila','gold','erfolg','gefahr','orange'):
    print(t, 'auf karte %.2f hud %.2f fu %.2f'%(cr(V[t],V['karte']),cr(V[t],V['hud']),cr(V[t],V['fu'])))
print('--- Knopf: weiss vs navy auf oben/unten')
for k in ('g','o','b','r','l','s','x'):
    o,u=V[k+'_o'],V[k+'_u']
    print(k,'weiss/oben %.2f weiss/unten %.2f navy/oben %.2f navy/unten %.2f'%(cr(V['weiss'],o),cr(V['weiss'],u),cr(V['kontur'],o),cr(V['kontur'],u)))
print('weiss auf kontur %.2f ; dim auf kontur %.2f'%(cr(V['weiss'],V['kontur']),cr(V['dim'],V['kontur'])))
R=dict(gew=('#B8C1D2','#7F8AA0'),ung=('#6FE07C','#2E9E3E'),sel=('#6FDBFF','#1E8FD0'),epi=('#D190F8','#8A3FCB'),leg=('#FFE27A','#E0A010'),myt=('#FF8CA3','#E03A5E'),sec=('#FF5CC8','#FF5CC8'))
print('--- Seltenheit weiss/navy auf oben,unten')
for k,(o,u) in R.items():
    print(k,'weiss %.2f/%.2f navy %.2f/%.2f'%(cr('#FFFFFF',o),cr('#FFFFFF',u),cr(V['kontur'],o),cr(V['kontur'],u)))
# CVD simulation (Machado 2009, severity 1.0)
import numpy as np
M={'deutan':np.array([[0.367322,0.860646,-0.227968],[0.280085,0.672501,0.047413],[-0.011820,0.042940,0.968881]]),
   'protan':np.array([[0.152286,1.052583,-0.204868],[0.114503,0.786281,0.099216],[-0.003882,-0.048116,1.051998]]),
   'tritan':np.array([[1.255528,-0.076749,-0.178779],[-0.078411,0.930809,0.147602],[0.004733,0.691367,0.303900]])}
def to_lab(rgb):
    r,g,b=[lin(min(1,max(0,x))) for x in rgb]
    X=0.4124*r+0.3576*g+0.1805*b; Y=0.2126*r+0.7152*g+0.0722*b; Z=0.0193*r+0.1192*g+0.9505*b
    X/=0.95047; Z/=1.08883
    f=lambda t: t**(1/3) if t>0.008856 else 7.787*t+16/116
    return np.array([116*f(Y)-16,500*(f(X)-f(Y)),200*(f(Y)-f(Z))])
def sim(h,k):
    rgb=np.array([lin(x) for x in h2r(h)]); o=M[k]@rgb
    o=np.clip(o,0,1); enc=lambda c: 12.92*c if c<=0.0031308 else 1.055*c**(1/2.4)-0.055
    return tuple(enc(c) for c in o)
names=list(R)
print('--- Seltenheit CVD: Paare mit Delta E < 12 (mittlerer Ton)')
for k in M:
    bad=[]
    for a,b in itertools.combinations(names,2):
        ca=R[a][0]; cb=R[b][0]
        d=np.linalg.norm(to_lab(sim(ca,k))-to_lab(sim(cb,k)))
        if d<12: bad.append((a,b,round(float(d),1)))
    print(k,bad)
d0=[(a,b,round(float(np.linalg.norm(to_lab(h2r(R[a][0]))-to_lab(h2r(R[b][0])))),1)) for a,b in itertools.combinations(names,2)]
print('normal kleinste Paare', sorted(d0,key=lambda x:x[2])[:4])
print('--- Erfolg vs Gefahr CVD')
for k in M:
    print(k, round(float(np.linalg.norm(to_lab(sim('#7CFF8A',k))-to_lab(sim('#FF6B6B',k)))),1))


# ---- 5 Stufen und Knopfmitte
import colorsys
def mix(a,b,t):
    A,B=h2r(a),h2r(b); return '#%02X%02X%02X'%tuple(round((A[i]*(1-t)+B[i]*t)*255) for i in range(3))
fam={'Gruen':('#4CC85A','#1E8530','#14602A'),'Orange':('#FFC04D','#E07B00','#A85A00'),'Cyan':('#4DD2FF','#1272B8','#0C5488'),
'Rot':('#FF7A7C','#E5383B','#A02427'),'Lila':('#D898FD','#A44BE6','#6F2AA8'),'Stahl':('#C9D4E6','#8FA0B5','#5C6B81'),
'Gold':('#FFE27A','#E0A010',None),'Rosa':('#FF8CA3','#E03A5E',None)}
print('| Familie | Licht | Hell | Mittel | Dunkel | Boden | weiss/Mittel | navy/Mittel |')
for n,(o,u,b) in fam.items():
    b=b or mix(u,'#000000',0.35)
    li=mix(o,'#FFFFFF',0.5); mi=mix(o,u,0.5)
    print(f'| {n} | {li} | {o} | {mi} | {u} | {b} | {cr("#FFFFFF",mi):.2f} | {cr("#0E111E",mi):.2f} |')
# adjusted candidates for white label: darken Mittel until white>=3.0
print('--- Knopf-Mitte mit weissem Label >=3.0: noetige Verdunklung')
for n,(o,u,b) in fam.items():
    mi=mix(o,u,0.5); t=0
    while cr('#FFFFFF',mix(mi,'#000000',t))<3.0 and t<0.6: t+=0.02
    print(n, mi, '-> dunkler um %.0f%%'%(t*100), mix(mi,'#000000',t), '%.2f'%cr('#FFFFFF',mix(mi,'#000000',t)))


# ---- Akzent-Text und Atmosphaere
def mix(a,b,t):
    A,B=h2r(a),h2r(b); return '#%02X%02X%02X'%tuple(round((A[i]*(1-t)+B[i]*t)*255) for i in range(3))
print('Akzent-Text Licht/Hell auf karte / hud / fenster-unten:')
for n,(li,he) in {'Gruen':('#A6E3AC','#4CC85A'),'Orange':('#FFE0A6','#FFC04D'),'Cyan':('#A6E8FF','#4DD2FF'),'Rot':('#FFBCBE','#FF7A7C'),'Lila':('#ECCCFE','#D898FD'),'Gold':('#FFF0BC','#FFE27A'),'Rosa':('#FFC6D1','#FF8CA3')}.items():
    print(n,'Licht %.2f/%.2f/%.2f'%tuple(cr(li,V[x]) for x in('karte','hud','fu')),' Hell %.2f/%.2f/%.2f'%tuple(cr(he,V[x]) for x in('karte','hud','fu')))
print('Umgebungstoenung 8%/12% der Zonenfarbe in flaeche/fenster-oben (weiss darauf, dim darauf):')
for zn,zc in {'warm':'#FF8A3D','kalt':'#3DDCFF','gruen':'#4CC85A','lila':'#BA68F0','rot':'#FF5C4D','hell(Tag)':'#FFFFFF'}.items():
    for t in (0.08,0.12):
        m=mix('#35559F',zc,t); mu=mix('#25427F',zc,t)
        print(zn,t,'weiss %.2f/%.2f  dim %.2f/%.2f'%(cr('#FFFFFF',m),cr('#FFFFFF',mu),cr(V['dim'],m),cr(V['dim'],mu)))

