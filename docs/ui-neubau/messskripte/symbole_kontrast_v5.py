# Symbole mit gemessenem Kontrast: Familie tinte (dunkles Gesicht) fuer helle Knoepfe, weiss (helles Gesicht) fuer dunkle Knoepfe.
import os, re, subprocess
from PIL import Image
HERE=os.path.dirname(os.path.abspath(__file__))
src=open(os.path.join(HERE,'symbole_bauen_v5.py'),encoding='utf-8').read()
exec(compile(src.split('res=[];man=[]')[0],'bauen','exec'))
FAM['tinte']=('#8a7058','#3a2616','#1d100a')
FAM['weiss']=('#ffffff','#ffffff','#e1e6ee')
OUT2='C:/Users/muarr/AppData/Local/Temp/claude/s/069775916571/scratchpad/sym_alt2/'
os.makedirs(OUT2,exist_ok=True)
m=dict((a,b) for a,b in re.findall(r"\('([a-z_]+)','([a-z0-9\-]+)','[a-z]+'\)",src))
NAMES=['werkstatt_hammer','werkstatt_amboss','werkzeug_saegeblatt','werkzeug_reparatur','energie_batterie','energie_blitz','kampf_schild','kampf_schwerter','kampf_ziel','kampf_totenkopf','kampf_sprint','kampf_faust','kampf_gift','kampf_flamme','kampf_magnet','menu_shop','menu_karte','menu_taeglich','menu_einstellungen','menu_drohne','rang_pokal','rang_krone','beute_truhe','beute_rucksack','werkstatt_zahnraeder','titan_roboterhelm']
LIST=[(n,m[n],f) for n in NAMES for f in ('tinte','weiss')]
COL=6;CELL=540
for sheet in range(0,len(LIST),24):
    chunk=LIST[sheet:sheet+24]; rows=(len(chunk)+COL-1)//COL
    h='<html><body style="margin:0;background:transparent"><div style="display:grid;grid-template-columns:repeat(%d,%dpx)">'%(COL,CELL)
    for k,(n,q,f) in enumerate(chunk):
        a,svg=build(n,q,f)
        for idn in ('p','g','c','h'): svg=svg.replace(f'id="{idn}"',f'id="{idn}{k}"').replace(f'#{idn}"',f'#{idn}{k}"').replace(f'url(#{idn})',f'url(#{idn}{k})')
        h+=f'<div style="width:{CELL}px;height:{CELL}px;display:flex;align-items:center;justify-content:center">{svg}</div>'
    open(OUT2+f'k{sheet//24}.html','w',encoding='utf-8').write(h+'</div></body></html>')
    subprocess.run([EDGE,'--headless=new','--disable-gpu','--hide-scrollbars','--default-background-color=00000000',f'--window-size={COL*CELL},{rows*CELL}',f'--screenshot={OUT2}k{sheet//24}.png','file:///'+OUT2+f'k{sheet//24}.html'],capture_output=True,timeout=120)
    im=Image.open(OUT2+f'k{sheet//24}.png').convert('RGBA')
    for i,(n,q,f) in enumerate(chunk):
        x=(i%COL)*CELL;y=(i//COL)*CELL
        im.crop((x+14,y+14,x+14+512,y+14+512)).resize((256,256),Image.LANCZOS).save(f'{OUT2}{n}__{f}.png')
print(len(LIST))
