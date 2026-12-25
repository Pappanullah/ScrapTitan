# Symbole in Gegenfarbe (steel = weiss/grau fuer Knoepfe in Amber, Orange, Rot, Gruen) + rotes Herz. Nutzt die Pipeline aus symbole_bauen_v5.py.
import os, re, subprocess
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__))
src=open(os.path.join(HERE,'symbole_bauen_v5.py'),encoding='utf-8').read()
head=src.split('res=[];man=[]')[0]
exec(compile(head,'bauen','exec'))
ALT='C:/Users/muarr/AppData/Local/Temp/claude/s/069775916571/scratchpad/sym_alt/'
m=dict((a,b) for a,b in re.findall(r"\('([a-z_]+)','([a-z0-9\-]+)','[a-z]+'\)",src))
LIST=[(n,m[n],'steel') for n in ['werkstatt_hammer','kampf_schwerter','energie_blitz','werkzeug_reparatur','energie_batterie','menu_karte','menu_shop','menu_taeglich','kampf_totenkopf','kampf_sprint','rang_krone','rang_pokal','beute_truhe','menu_drohne','beute_rucksack','werkzeug_saegeblatt','kampf_gift','kampf_flamme','kampf_magnet','kampf_faust']]

HEART='<path d="M256 470 C90 340 30 240 30 165 C30 90 90 45 150 45 C200 45 237 75 256 115 C275 75 312 45 362 45 C422 45 482 90 482 165 C482 240 422 340 256 470 Z"/>'
COL=6;CELL=540
rows=(len(LIST)+COL-1)//COL
h='<html><body style="margin:0;background:transparent"><div style="display:grid;grid-template-columns:repeat(%d,%dpx)">'%(COL,CELL)
LIST.append(('kampf_herz','herz-eigen','red'))
for k,(n,q,f) in enumerate(LIST):
    if q=='herz-eigen':
        t,b,d=FAM[f]; svg=SVGT(HEART,t,b,d,'#2a170d')
    else: a,svg=build(n,q,f)
    for idn in ('p','g','c','h'): svg=svg.replace(f'id="{idn}"',f'id="{idn}{k}"').replace(f'#{idn}"',f'#{idn}{k}"').replace(f'url(#{idn})',f'url(#{idn}{k})')
    h+=f'<div style="width:{CELL}px;height:{CELL}px;display:flex;align-items:center;justify-content:center">{svg}</div>'
open(ALT+'s.html','w',encoding='utf-8').write(h+'</div></body></html>')
subprocess.run([EDGE,'--headless=new','--disable-gpu','--hide-scrollbars','--default-background-color=00000000',f'--window-size={COL*CELL},{rows*CELL}',f'--screenshot={ALT}s.png','file:///'+ALT+'s.html'],capture_output=True,timeout=120)
im=Image.open(ALT+'s.png').convert('RGBA')
for i,(n,q,f) in enumerate(LIST):
    x=(i%COL)*CELL;y=(i//COL)*CELL
    im.crop((x+14,y+14,x+14+512,y+14+512)).resize((256,256),Image.LANCZOS).save(f'{ALT}{n}__{f}.png')
print(len(LIST),[n for n,_,_ in LIST])
