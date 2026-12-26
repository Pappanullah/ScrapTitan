"""Messung Paket F. Aufruf: python3 -X utf8 messen_paket_f.py   Beweis C."""
import sys
import numpy as np
from PIL import Image
sys.path.insert(0, __file__.rsplit('/', 1)[0] if '/' in __file__ else '.')
import messen_paket_a as M, messen_paket_d as D
LUMV = np.array([.2126, .7152, .0722])
def L(c): return float(np.asarray(c, float) @ LUMV / 255)
def px(t, fx, fy, r=4):
    h, w, _ = t.shape; x = int(w * fx); y = int(h * fy)
    return t[max(0, y - r):y + r, max(0, x - r):x + r].reshape(-1, 3).mean(0)
def run():
    def chk(n, ok, w): print(('PASS ' if ok else 'FAIL ') + n + '  ->  ' + str(w))
    R = {}
    for nm, anz, cols in (('slots_f1', 10, 5), ('karten_f2', 10, 5), ('zeilen_f3', 10, 2)):
        a = np.asarray(Image.open(f'eingang/spielzeug_{nm}.png').convert('RGB')).astype(int); H, W, _ = a.shape
        f, mag = M.felder(a); f = M.sortiere(f, cols)
        print('===', nm); chk('Feldzahl %d' % anz, len(f) == anz, len(f))
        if len(f) != anz: continue
        rand = [x for x in f if x['box'][0] <= 1 or x['box'][1] <= 1 or x['box'][0] + x['box'][2] >= W - 1 or x['box'][1] + x['box'][3] >= H - 1]
        chk('nichts am Rand abgeschnitten', not rand, len(rand))
        d = D.info(a, f)
        for x, ff in zip(d, f): x['t'] = a[ff['box'][1]:ff['box'][1] + x['h'], ff['box'][0]:ff['box'][0] + x['w']]
        R[nm] = d
        kn = [int(x['kontur_navy']) for x in d]
        chk('Aussenkontur navy (<=60)', all(v <= 60 for v in kn), kn)
        # Loch-Test: Magenta im Innern der Maske
        holes = []
        for x, ff in zip(d, f):
            t = x['t']; m = ff['mask']
            mg = (np.abs(t - np.array([255, 0, 255])).max(axis=2) <= 60)
            holes.append(int((mg & (np.pad(m, 0))).sum()))
        chk('keine Loecher (Magenta in der Maske)', all(v == 0 for v in holes), holes)
    s, k, z = R.get('slots_f1'), R.get('karten_f2'), R.get('zeilen_f3')
    if s:
        chk('Slots 1,0 +-6%', all(abs(x['asp'] - 1) <= .06 for x in s), [x['asp'] for x in s])
        wl = [round(L(px(x['t'], .5, .5)), 2) for x in s]
        chk('Brunnen dunkel (<=0,25), Slot 3 in Zeile 2 grau ausgenommen', all(v <= .25 for i, v in enumerate(wl) if i != 7), wl)
        fc = ['9AA3C0', '50C738', '1D9DEF', 'AC2FE9', 'F0BE1D']
        dm = [round(M.dist(px(x['t'], .5, .075 if False else .09), M.hx(fc[i])), 1) for i, x in enumerate(s[:5])]
        chk('Rahmenfarbe oben <=40 vom Soll', all(v <= 40 for v in dm), dm)
        sz = [max(x['w'], x['h']) for x in s]
        chk('gleich gross (<=8%)', max(sz) / min(sz) <= 1.08, [min(sz), max(sz)])
    if k:
        chk('Karten 0,75 +-20%', all(abs(x['asp'] / .75 - 1) <= .2 for x in k), [x['asp'] for x in k])
        wl = [round(L(px(x['t'], .5, .28)), 2) for x in k]
        chk('Bildfenster dunkel (<=0,25)', all(v <= .25 for v in wl), wl)
        bl = [round(L(px(x['t'], .5, .94, 3)), 2) for x in k]
        chk('Kartenkoerper hell (>=0,85)', all(v >= .85 for v in bl), bl)
        fc = ['9AA3C0', '50C738', '1D9DEF', 'AC2FE9', 'F0BE1D']
        db = [round(M.dist(px(x['t'], .5, .765), M.hx(fc[i])), 1) for i, x in enumerate(k[:5])]
        chk('Namensband Farbe <=40 vom Soll', all(v <= 40 for v in db), db)
        gs = [round(sum(abs(float(c) - np.mean(px(x['t'], .5, .765))) for c in px(x['t'], .5, .765)) / 3, 1) for x in k[5:]]
        chk('Nicht-besessen grau (Farbstreuung <=25)', all(v <= 25 for v in gs), gs)
    if z:
        chk('Zeilen mindestens 4:1 (Soll 6:1)', all(x['asp'] >= 4 for x in z), [x['asp'] for x in z])
        sock = [round(L(px(x['t'], .12, .5, 3)), 2) for x in z[0::2]]
        chk('Buchse links dunkel (<=0,25)', all(v <= .25 for v in sock), sock)
        plain = [round(L(px(x['t'], .12, .5, 3)), 2) for x in z[1::2]]
        chk('Rechte Spalte ohne Buchse (>=0,35)', all(v >= .35 for v in plain), plain)
        g = round(M.dist(px(z[4]['t'], .5, .08, 2), M.hx('FFD240')), 1)
        chk('Gold-Rahmen oben <=50 von #FFD240', g <= 50, g)
        rc = round(M.dist(px(z[8]['t'], .5, .5), M.hx('50C738')), 1)
        chk('Belohnung gruen Mitte <=30', rc <= 30, rc)
        sh = []
        for x in z:
            t = x['t']; h = t.shape[0]
            u = t[int(h * .97):, int(t.shape[1] * .5)]
            sh.append(int(np.abs(u - np.array([255, 0, 255])).max(axis=1).mean()))
        print('Info Randlinie unten (Abstand zu Magenta):', sh)
if __name__ == '__main__': run()
