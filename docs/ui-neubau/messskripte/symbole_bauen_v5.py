# Sticker-Pipeline V5: game-icons.net Silhouetten -> Aufkleber-Symbole (Edge headless rendert, PIL schneidet)
import os, re, json, subprocess, sys
from PIL import Image
G='C:/Dev/Roblox/ScrapTitan/docs/ui-neubau/fremd/game-icons-net/icons-master/'
OUT='C:/Dev/Roblox/ScrapTitan/docs/ui-neubau/symbole_v5/'
TMP='C:/Users/muarr/AppData/Local/Temp/claude/s/069775916571/scratchpad/sym_tmp/'
EDGE='C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'
os.makedirs(TMP,exist_ok=True)
FAM={'amber':('#fff0a0','#ffb629','#d9780f'),'cyan':('#b5f7ff','#2bc4e8','#1580a8'),'red':('#ffb0a0','#f03e3e','#a81c2a'),
'green':('#c9f79c','#52c22b','#2a7d1c'),'purple':('#ecc8ff','#a35bf0','#6a2db0'),'orange':('#ffd09a','#ff8a1f','#c4500a'),
'blue':('#b8d4ff','#4a86f0','#2a4fb0'),'steel':('#ffffff','#b4bdc8','#6b7683')}
S=[ # (zielname, quelle, familie)
('waehrung_muenze','coins','amber'),('waehrung_muenzstapel','coins-pile','amber'),('waehrung_goldbarren','gold-bar','amber'),
('waehrung_edelstein','diamonds','cyan'),('waehrung_erz','ore','orange'),('waehrung_metall','metal-bar','steel'),('waehrung_amulett','gem-pendant','purple'),
('beute_rucksack','backpack','orange'),('beute_truhe','chest','amber'),('beute_werkzeugkiste','toolbox','orange'),('beute_geschenk','present','purple'),('beute_beutel','knapsack','orange'),
('titan_roboterhelm','robot-helmet','cyan'),('titan_golem','robot-golem','cyan'),
('werkstatt_zahnraeder','gears','orange'),('menu_einstellungen','cog','steel'),('werkstatt_hammer','hammer-nails','orange'),('werkstatt_amboss','anvil','steel'),
('werkzeug_saegeblatt','circular-sawblade','steel'),('werkzeug_schraubenschluessel','spanner','steel'),('werkzeug_schraubendreher','screwdriver','orange'),
('werkzeug_brecheisen','crowbar','steel'),('werkzeug_bolzenschneider','bolt-cutter','red'),('werkzeug_reparatur','auto-repair','green'),
('energie_batterie','battery-100','green'),('energie_blitz','power-lightning','amber'),('werkstatt_tank','fuel-tank','orange'),('werkstatt_oelkanne','oil-can','steel'),
('werkstatt_kran','crane','orange'),('werkstatt_kette','tank-tread','steel'),('werkstatt_lok','steam-locomotive','steel'),
('kampf_schild','shield','blue'),('kampf_herz_plus','heart-plus','green'),('kampf_schwerter','crossed-swords','red'),('kampf_ziel','crosshair','red'),
('kampf_brandbombe','fire-bomb','red'),('kampf_totenkopf','skull-crossed-bones','red'),('kampf_flamme','fire','red'),('kampf_gift','poison-bottle','green'),
('kampf_magnet','magnet','red'),('kampf_helm','mining-helmet','orange'),('kampf_weste','chest-armor','blue'),('kampf_faust','fist','red'),('kampf_sprint','sprint','cyan'),
('rang_krone','crown','amber'),('rang_pokal','trophy','amber'),('rang_medaille','medal','amber'),('rang_stern','round-star','amber'),('rang_platz1','rank-1','amber'),
('menu_schluessel','key','amber'),('status_schloss','padlock','steel'),('status_schloss_offen','padlock-open','steel'),('status_haken','check-mark','green'),
('status_kreuz','cancel','red'),('status_hilfe','help','blue'),('status_info','info','blue'),
('menu_buch','book-cover','blue'),('menu_aufgaben','notebook','blue'),('menu_talente','skills','purple'),('menu_stil','palette','purple'),
('menu_pass','ticket','purple'),('menu_taeglich','calendar','blue'),('menu_glocke','ringing-bell','amber'),('menu_chat','chat-bubble','cyan'),
('menu_freunde','three-friends','cyan'),('menu_karte','treasure-map','orange'),('menu_kompass','compass','amber'),('menu_fernglas','binoculars','cyan'),
('menu_rakete','rocket','red'),('menu_drohne','delivery-drone','cyan'),('zeit_stoppuhr','stopwatch','blue'),('zeit_sanduhr','hourglass','amber'),
('menu_handy','smartphone','steel'),('menu_gamepad','gamepad','steel'),('menu_shop','shop','amber'),('menu_einkaufswagen','shopping-cart','amber'),
('status_recycling','recycle','green'),('status_muelleimer','trash-can','steel'),('ton_an','sound-on','blue'),('ton_aus','sound-off','blue'),('status_aufwerten','upgrade','green'),
]
def find(q):
    for a in sorted(os.listdir(G)):
        if a in('badges','quoting'): continue
        p=f'{G}{a}/{q}.svg'
        if os.path.exists(p): return a,p
    return None,None
def build(name,q,fam):
    a,p=find(q)
    if not p: return None
    s=open(p,encoding='utf-8').read()
    s=re.sub(r'<path d="M0 0h512v512H0z"[^>]*/>','',s,1)
    inner=re.search(r'<svg[^>]*>(.*)</svg>',s,re.S).group(1)
    inner=re.sub(r'\s(fill|stroke)="[^"]*"','',inner)
    t,b,d=FAM[fam]; ink='#2a170d'
    return a,SVGT(inner,t,b,d,ink)
def SVGT(inner,t,b,d,ink):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="-50 -50 612 612">
<defs><g id="p">{inner}</g>
<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{t}"/><stop offset=".45" stop-color="{b}"/><stop offset="1" stop-color="{d}"/></linearGradient>
<clipPath id="c"><use href="#p"/></clipPath>
<linearGradient id="h" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".75"/><stop offset=".5" stop-color="#fff" stop-opacity="0"/></linearGradient></defs>
<use href="#p" transform="translate(9,15)" fill="{ink}" stroke="{ink}" stroke-width="40" stroke-linejoin="round" opacity=".55"/>
<use href="#p" fill="#fff" stroke="#fff" stroke-width="40" stroke-linejoin="round"/>
<use href="#p" fill="{ink}" stroke="{ink}" stroke-width="18" stroke-linejoin="round"/>
<use href="#p" fill="url(#g)"/>
<g clip-path="url(#c)"><rect x="-50" y="-50" width="612" height="330" fill="url(#h)"/>
<use href="#p" transform="translate(7,9)" fill="none" stroke="#fff" stroke-width="7" opacity=".35"/></g>
</svg>'''
res=[];man=[]
for n,q,f in S:
    r=build(n,q,f)
    if not r: res.append(('FEHLT',n,q)); continue
    man.append((n,q,f,r[0],r[1]))
COL=6;CELL=540
for sheet in range(0,len(man),24):
    chunk=man[sheet:sheet+24]; rows=(len(chunk)+COL-1)//COL
    h='<html><body style="margin:0;background:transparent"><div style="display:grid;grid-template-columns:repeat(%d,%dpx)">'%(COL,CELL)
    for k,(n,q,f,a,svg) in enumerate(chunk):
        for idn in ('p','g','c','h'): svg=svg.replace(f'id="{idn}"',f'id="{idn}{k}"').replace(f'#{idn}"',f'#{idn}{k}"').replace(f'url(#{idn})',f'url(#{idn}{k})')
        h+=f'<div style="width:{CELL}px;height:{CELL}px;display:flex;align-items:center;justify-content:center">{svg}</div>'
    open(TMP+f'b{sheet//24}.html','w',encoding='utf-8').write(h+'</div></body></html>')
    png=TMP+f'b{sheet//24}.png'
    subprocess.run([EDGE,'--headless=new','--disable-gpu','--hide-scrollbars','--default-background-color=00000000',f'--window-size={COL*CELL},{rows*CELL}',f'--screenshot={png}','file:///'+TMP+f'b{sheet//24}.html'],capture_output=True,timeout=120)
    im=Image.open(png).convert('RGBA')
    for i,(n,q,f,a,svg) in enumerate(chunk):
        x=(i%COL)*CELL;y=(i//COL)*CELL
        c=im.crop((x+14,y+14,x+14+512,y+14+512))
        d=OUT+f; os.makedirs(d,exist_ok=True)
        c.save(f'{d}/{n}_512.png'); c.resize((128,128),Image.LANCZOS).save(f'{d}/{n}_128.png')
json.dump([{'name':n,'quelle':q,'familie':f,'autor':a,'lizenz':'CC BY 3.0','herkunft':'game-icons.net'} for n,q,f,a,_ in man],open(OUT+'manifest.json','w',encoding='utf-8'),indent=1,ensure_ascii=True)
print(len(man),'gebaut; fehlt:',[r for r in res])
