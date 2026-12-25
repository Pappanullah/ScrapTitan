# Misst ganze Referenz-Bilder (schwarze Balken abgeschnitten): Dunkelanteil, satter Anteil, Saettigung,
# Helligkeitsspreizung, Kantendichte, Farbfamilien. Nur Verhaeltnisse. Aufruf: python3 -X utf8 abstand_v5.py
import json, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
ROOT = 'C:/Dev/Roblox/ScrapTitan/'
REFS = [
 ('R01','docs/ui-referenzen/001_studs-ui-pack-2/slide_01.jpg'),
 ('R02','docs/ui-referenzen/001_studs-ui-pack-2/slide_03.jpg'),
 ('R03','docs/ui-referenzen/002_steal-an-egg-full-pack/slide_01.jpg'),
 ('R04','docs/ui-referenzen/003_anime-ui-pack-24-screens/slide_01.jpg'),
 ('R05','docs/ui-referenzen/003_anime-ui-pack-24-screens/slide_02.jpg'),
 ('R06','docs/ui-referenzen/004_simulator-ui-frame-set/slide_01.jpg'),
 ('R07','docs/ui-referenzen/004_simulator-ui-frame-set/slide_02.jpg'),
 ('R08','docs/ui-referenzen/005_pet-simulator-ui-pack-28-menus/slide_01.jpg'),
 ('R09','docs/ui-referenzen/005_pet-simulator-ui-pack-28-menus/slide_02.jpg'),
 ('R10','docs/ui-referenzen/006_anime-rng-td-ultra-ui/slide_01.jpg'),
 ('R11','docs/ui-referenzen/007_studs-simulator-ui-kit-44/slide_01.jpg'),
 ('R12','docs/ui-referenzen/008_stud-retention-rewards-suite/slide_01.jpg'),
 ('R13','docs/ui-referenzen/009_bright-simulator-ui-kit/slide_01.jpg'),
 ('R14','docs/ui-referenzen/010_essential-ui-pack/slide_01.jpg'),
 ('R15','docs/ui-referenzen/011_roblox-loading-screen-gui/slide_01.jpg'),
 ('R16','docs/ui-referenzen/012_guesster-icon-pack/slide_01.jpg'),
 ('R17','docs/ui-referenzen/013_ultra-ui-pack/slide_01.jpg'),
 ('R18','docs/ui-referenzen/014_roblox-simulator-gui-pack/slide_01.jpg'),
 ('R19','docs/ui-referenzen/015_roblox-stud-gui-packs/slide_01.jpg'),
 ('R20','docs/ui-referenzen/016_timer-overlays/slide_01.jpg'),
 ('E01','docs/neubau-360/fotos/ist_hud_start.jpg'),
 ('E02','docs/neubau-360/fotos/hud_nachher_handy_hafen_v4_entwurf.jpg'),
 ('E03','docs/neubau-360/fotos/hud_nachher_handy_kampf_v4_entwurf.jpg'),
]
FAM = [('rot',(345,15)),('orange',(15,40)),('gelb',(40,70)),('gruen',(70,165)),('cyan',(165,200)),('blau',(200,255)),('lila',(255,300)),('rosa',(300,345))]
def crop_bars(a):
    lum = a @ np.array([.299,.587,.114])
    cols = np.where(lum.mean(0) > 14)[0]; rows = np.where(lum.mean(1) > 14)[0]
    return a[rows[0]:rows[-1]+1, cols[0]:cols[-1]+1]
def messen(p):
    a = np.asarray(Image.open(ROOT+p).convert('RGB')).astype(float)
    a = crop_bars(a); H, W, _ = a.shape
    n = a/255.; mx = n.max(-1); mn = n.min(-1); d = mx-mn
    s = np.where(mx>0, d/np.maximum(mx,1e-6), 0)
    r,g,b = n[...,0],n[...,1],n[...,2]
    h = np.zeros_like(mx); m = d>1e-6
    h = np.where(m&(mx==r), ((g-b)/np.maximum(d,1e-6))%6, h)
    h = np.where(m&(mx==g), ((b-r)/np.maximum(d,1e-6))+2, h)
    h = np.where(m&(mx==b), ((r-g)/np.maximum(d,1e-6))+4, h)
    h = h*60
    lum = a @ np.array([.299,.587,.114])
    sat = (s>.5)&(mx>.4)
    dunkel = float((lum<60).mean())
    gx = ndi.sobel(ndi.gaussian_filter(lum,1.0),1); gy = ndi.sobel(ndi.gaussian_filter(lum,1.0),0)
    kante = float((np.hypot(gx,gy)>60).mean())
    fam = {}
    for name,(lo,hi) in FAM:
        mk = ((h>=lo)&(h<hi)) if lo<hi else ((h>=lo)|(h<hi))
        fam[name] = round(float((mk&sat).mean()),3)
    top = sorted([k for k,v in fam.items() if v>=0.03], key=lambda k:-fam[k])
    return {'w':W,'h':H,'dunkel':round(dunkel,3),'satt':round(float(sat.mean()),3),'saettigung_mittel':round(float(s[mx>.2].mean()),3),
            'spreizung_p95_p5':round(float((np.percentile(lum,95)-np.percentile(lum,5))/255),3),'kantendichte':round(kante,3),
            'farbfamilien_ab3pct':top,'fam':fam}
out = {}
for k,p in REFS:
    try: out[k] = dict(datei=p, **messen(p))
    except Exception as e: out[k] = {'datei':p,'fehler':str(e)}
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'abstand_v5.json'),'w'), indent=1, ensure_ascii=False)
for k,v in out.items():
    if 'fehler' in v: print(k, v['fehler']); continue
    print(k, v['w'],v['h'],'dunkel',v['dunkel'],'satt',v['satt'],'sat',v['saettigung_mittel'],'spr',v['spreizung_p95_p5'],'kante',v['kantendichte'],v['farbfamilien_ab3pct'])
