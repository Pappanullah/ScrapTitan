"""Messung Paket E. Aufruf: python3 -X utf8 messen_paket_e.py   Beweis C."""
import sys
import numpy as np
from PIL import Image
sys.path.insert(0, __file__.rsplit('/', 1)[0] if '/' in __file__ else '.')
import messen_paket_a as M, messen_paket_d as D
LUMV = np.array([.2126, .7152, .0722])
def run():
    def chk(n, ok, w): print(('PASS ' if ok else 'FAIL ') + n + '  ->  ' + str(w))
    R = {}
    for nm, anz, cols in (('balken_e1', 10, 2), ('reiter_e2', 10, 5), ('regler_e3', 12, 4)):
        a = np.asarray(Image.open(f'eingang/spielzeug_{nm}.png').convert('RGB')).astype(int); H, W, _ = a.shape
        f, mag = M.felder(a); f = M.sortiere(f, cols)
        print('===', nm); chk('Feldzahl %d' % anz, len(f) == anz, len(f))
        if len(f) != anz: continue
        rand = [x for x in f if x['box'][0] <= 1 or x['box'][1] <= 1 or x['box'][0] + x['box'][2] >= W - 1 or x['box'][1] + x['box'][3] >= H - 1]
        chk('nichts am Rand abgeschnitten', not rand, len(rand))
        d = D.info(a, f)
        for x, ff in zip(d, f): x['a'] = a; x['f'] = ff
        R[nm] = d
        kn = [int(x['kontur_navy']) for x in d]
        chk('Aussenkontur navy (<=60)', all(v <= 60 for v in kn), kn)
    e1, e2, e3 = R.get('balken_e1'), R.get('reiter_e2'), R.get('regler_e3')
    if e1:
        asp = [x['asp'] for x in e1]
        chk('Balken mindestens 4:1 (Soll 8:1)', all(v >= 4 for v in asp), asp)
        lum = [float(np.asarray(x['mid']) @ LUMV / 255) for x in e1[0::2]]
        chk('Spuren dunkel (<=0,25)', all(v <= .25 for v in lum), [round(v, 2) for v in lum])
        cols = ['50C738', 'E4422E', 'F0BE1D', '1D9DEF', 'AC2FE9']
        dm = []
        for i, x in enumerate(e1[1::2]):
            t = x['a'][x['f']['box'][1]:x['f']['box'][1] + x['h'], x['f']['box'][0]:x['f']['box'][0] + x['w']]
            c = t[int(x['h'] * .45):int(x['h'] * .55), int(x['w'] * .5) - 6:int(x['w'] * .5) + 6].reshape(-1, 3).mean(0)
            dm.append(round(M.dist(c, M.hx(cols[i])), 1))
        chk('Fuellung Mitte <=30 vom Soll', all(v <= 30 for v in dm), dm)
        wv = [x['w'] for x in e1]
        chk('Spur und Fuellung gleich lang (<=3%)', all(abs(wv[2*i] - wv[2*i+1]) / wv[2*i] <= .03 for i in range(5)), wv)
    if e2:
        asp = [x['asp'] for x in e2]
        chk('Reiter 2,5:1 +-30%', all(abs(v / 2.5 - 1) <= .3 for v in asp), asp)
        dd = [round(M.dist(x['mid'], M.hx('2A3170')), 1) for x in e2[5:]]
        chk('Inaktiv <=30 von #2A3170', all(v <= 30 for v in dd), dd)
        cols = ['50C738', 'E4422E', 'F0BE1D', '1D9DEF', 'AC2FE9']
        da = [round(M.dist(x['mid'], M.hx(cols[i])), 1) for i, x in enumerate(e2[:5])]
        chk('Aktiv Mitte <=30', all(v <= 30 for v in da), da)
    if e3:
        asp = [x['asp'] for x in e3]
        chk('HUD-Platten 4:1 +-30%', all(abs(v / 4 - 1) <= .3 for v in asp[:4]), asp[:4])
        chk('Schalter 2:1 +-25%', all(abs(v / 2 - 1) <= .25 for v in asp[4:6]), asp[4:6])
        chk('Haken-Kaesten, Knauf, Ring rund/quadratisch 1,0 +-6%', all(abs(asp[i] - 1) <= .06 for i in (6, 7, 10, 11)), [asp[i] for i in (6, 7, 10, 11)])
        chk('Schiebespur 6:1 +-30%', all(abs(v / 6 - 1) <= .3 for v in asp[8:10]), asp[8:10])
        # Fuellanteil Schieber halb
        x = e3[9]; bx, by, w, h = x['f']['box']; t = x['a'][by:by + h, bx:bx + w]
        row = t[h // 2]; blau = np.array([M.dist(p, M.hx('1D9DEF')) <= 70 or M.dist(p, M.hx('41B5FF')) <= 70 for p in row])
        xs = np.where(blau)[0]
        anteil = (xs.max() - xs.min() + 1) / w if len(xs) else 0
        chk('Schieber halb gefuellt (35 bis 65 Prozent der Spur)', .35 <= anteil <= .65, round(anteil, 2))
        # Ring: Loch magenta?
        x = e3[11]; bx, by, w, h = x['f']['box']; t = x['a'][by:by + h, bx:bx + w]
        mitte = t[h // 2, w // 2]
        chk('Radio-Ring Mitte nicht Magenta (Scheibe oder Ring gefuellt)', M.dist(mitte, (255, 0, 255)) > 80, M.rd(mitte))
        lum = [float(np.asarray(x['mid']) @ LUMV / 255) for x in e3[:4]]
        chk('HUD-Platten dunkel (<=0,25)', all(v <= .25 for v in lum), [round(v, 2) for v in lum])
if __name__ == '__main__': run()
