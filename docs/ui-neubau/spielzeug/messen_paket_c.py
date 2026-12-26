"""Messung Paket C (Knoepfe). Aufruf: python3 -X utf8 messen_paket_c.py   (misst alle drei Bilder in eingang/). Beweis C."""
import sys
import numpy as np
from PIL import Image
sys.path.insert(0, __file__.rsplit('/', 1)[0] if '/' in __file__ else '.')
import messen_paket_a as M

COL = [('6CDB55','50C738','297B19'),('F86250','E4422E','8D1F11'),('FFD240','F0BE1D','957306'),('41B5FF','1D9DEF','065D94'),('C551FD','AC2FE9','671290')]
LUM = np.array([.2126, .7152, .0722])
def lum(c): return float(np.asarray(c, float) @ LUM) / 255
def sat(c):
    c = np.asarray(c, float) / 255; return float((c.max() - c.min()) / max(c.max(), 1e-6))

def kontur(t, m):
    h, w = m.shape; row = t[h // 2]; mk = m[h // 2]
    xs = np.where(mk)[0]; x0 = xs[0]
    n = 0
    for x in range(x0, x0 + w // 3):
        p = row[x]
        if p.max() < 90: n += 1
        elif n == 0 and x - x0 < 4: continue
        else: break
    return (n + 1) / h * 100

def messen(f, a, name, zeilen):
    out = []
    for k, x in enumerate(f):
        bx, by, w, h = x['box']; t = a[by:by + h, bx:bx + w]; m = x['mask']
        cx = int(w * .75)
        top = t[int(h * .25):int(h * .30), cx - 8:cx + 8].reshape(-1, 3).mean(0)
        mid = t[h // 2 - 3:h // 2 + 3, cx - 8:cx + 8].reshape(-1, 3).mean(0)
        col = t[int(h * .55):int(h * .93), cx - 8:cx + 8].mean(axis=1)
        lip = col[int(len(col) * .75)]
        out.append(dict(nr=k + 1, w=w, h=h, aspekt=round(w / h, 2), kontur=round(kontur(t, m), 1), oben=top, mitte=mid, lippe=lip,
                        luma_top=round(lum(top) - lum(lip), 2), sat_mitte=round(sat(mid), 2), mitte_l=round(lum(mid), 2)))
    return out

def run():
    checks = []
    def chk(n, ok, w): checks.append((n, bool(ok), w)); print(('PASS ' if ok else 'FAIL ') + n + '  ->  ' + str(w))
    # Bild 1 + 2
    r = {}
    for nm, anz in (('knoepfe_c1', 10), ('knoepfe_c2', 10), ('rundknoepfe_c', 15)):
        a = np.asarray(Image.open(f'eingang/spielzeug_{nm}.png').convert('RGB')).astype(int)
        H, W, _ = a.shape
        f, mag = M.felder(a); f = M.sortiere(f, 5)
        print('===', nm)
        chk('Feldzahl %d' % anz, len(f) == anz, len(f))
        if len(f) != anz: continue
        rand = [x for x in f if x['box'][0] <= 1 or x['box'][1] <= 1 or x['box'][0] + x['box'][2] >= W - 1 or x['box'][1] + x['box'][3] >= H - 1]
        chk('nichts am Rand abgeschnitten', not rand, len(rand))
        r[nm] = messen(f, a, nm, anz // 5)
        d = r[nm]
        wd = np.array([x['w'] for x in d]); hd = np.array([x['h'] for x in d])
        chk('gleiche Groesse (<=3% Breite, Hoehe) innerhalb Zeile', all((wd[i*5:i*5+5].max()-wd[i*5:i*5+5].min())/wd.mean() <= .03 and (hd[i*5:i*5+5].max()-hd[i*5:i*5+5].min())/hd.mean() <= .03 for i in range(anz // 5)), [int(wd.min()), int(wd.max()), int(hd.min()), int(hd.max())])
    c1, c2, c3 = r.get('knoepfe_c1'), r.get('knoepfe_c2'), r.get('rundknoepfe_c')
    if c1 and c2:
        asp = [x['aspekt'] for x in c1 + c2]
        chk('Breite Knoepfe Seitenverhaeltnis 2,5 +-20%', all(abs(v / 2.5 - 1) <= .2 for v in asp), asp)
        kt = [x['kontur'] for x in c1 + c2]
        chk('Kontur 4 bis 8 Prozent', all(4 <= v <= 8 for v in kt), kt)
        chk('Normal/Hervorgehoben: Verlauf oben heller als Lippe >=0,12', all(x['luma_top'] >= .12 for x in c1[:5] + c2[:5]), [x['luma_top'] for x in c1[:5] + c2[:5]])
        dm = [round(M.dist(x['mitte'], M.hx(COL[i % 5][1])), 1) for i, x in enumerate(c1[:5])]
        chk('Normal Mitte <=25 vom Soll', all(v <= 25 for v in dm), dm)
        dk = [round(1 - c1[5 + i]['mitte_l'] / c1[i]['mitte_l'], 2) for i in range(5)]
        chk('Gedrueckt 5 bis 30 Prozent dunkler als Normal', all(.05 <= v <= .30 for v in dk), dk)
        lp = [round(c1[5 + i]['luma_top'] - c1[i]['luma_top'], 2) for i in range(5)]
        print('Info Verlaufsdifferenz gedrueckt - normal', lp)
        ds = [x['sat_mitte'] for x in c2[5:]]
        chk('Gesperrt Saettigung <=0,25', all(v <= .25 for v in ds), ds)
        dd = [round(M.dist(x['mitte'], M.hx('9AA3C0')), 1) for x in c2[5:]]
        chk('Gesperrt Mitte <=35 von #9AA3C0', all(v <= 35 for v in dd), dd)
        hl = [round(c2[i]['mitte_l'] - c1[i]['mitte_l'], 2) for i in range(5)]
        print('Info Hervorgehoben heller als Normal (Mitte, Luma)', hl)
    if c3:
        asp = [x['aspekt'] for x in c3]
        chk('Rund 1,0 +-5%', all(abs(v - 1) <= .05 for v in asp[:10]), asp[:10])
        chk('Schliessen-Knopf quadratisch 1,0 +-8%', all(abs(v - 1) <= .08 for v in asp[10:]), asp[10:])
        kt = [x['kontur'] for x in c3]
        chk('Kontur 3 bis 8 Prozent', all(3 <= v <= 8 for v in kt), kt)
        sz = [(x['w'], x['h']) for x in c3]
        chk('Rund und Schliessen etwa gleich gross (<=10%)', max(w for w, h in sz) / min(w for w, h in sz) <= 1.10, [min(w for w, h in sz), max(w for w, h in sz)])
        dk = [round(1 - c3[5 + i]['mitte_l'] / c3[i]['mitte_l'], 2) for i in range(5)]
        chk('Rund gedrueckt 5 bis 30 Prozent dunkler', all(.05 <= v <= .30 for v in dk), dk)
        chk('Schliessen gesperrt Saettigung <=0,25', c3[13]['sat_mitte'] <= .25, c3[13]['sat_mitte'])
    return checks
if __name__ == '__main__': run()
