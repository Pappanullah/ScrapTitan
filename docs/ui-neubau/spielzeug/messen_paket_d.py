"""Messung Paket D. Aufruf: python3 -X utf8 messen_paket_d.py (misst die drei Bilder in eingang/). Beweis C."""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
sys.path.insert(0, __file__.rsplit('/', 1)[0] if '/' in __file__ else '.')
import messen_paket_a as M
NAVY = M.hx('141330')
def outline(t, m):
    """Farbe der Aussenkontur: Mittelwert der Pixel 2 bis 3 px innerhalb der Maske (nach Erosion)."""
    e1 = ndi.binary_erosion(m, iterations=2); e2 = ndi.binary_erosion(m, iterations=4)
    ring = e1 & ~e2
    return t[ring].mean(axis=0), float(ring.sum())
def info(a, f):
    out = []
    for k, x in enumerate(f):
        bx, by, w, h = x['box']; t = a[by:by + h, bx:bx + w]; m = x['mask']
        oc, _ = outline(t, m)
        fill = float(m.sum()) / (w * h)
        cx, cy = w // 2, h // 2
        mid = t[cy - 3:cy + 3, int(w * .70) - 4:int(w * .70) + 4].reshape(-1, 3).mean(0) if w > h * 2 else t[int(h * .62) - 3:int(h * .62) + 3, cx - 4:cx + 4].reshape(-1, 3).mean(0)
        out.append(dict(nr=k + 1, w=w, h=h, asp=round(w / h, 2), fill=round(fill, 2), kontur_navy=round(M.dist(oc, NAVY), 0), mid=mid))
    return out
def run():
    def chk(n, ok, w): print(('PASS ' if ok else 'FAIL ') + n + '  ->  ' + str(w))
    R = {}
    for nm, anz in (('plaketten_d1', 10), ('seltenheit_d2', 10), ('abzeichen_d3', 15)):
        a = np.asarray(Image.open(f'eingang/spielzeug_{nm}.png').convert('RGB')).astype(int); H, W, _ = a.shape
        f, mag = M.felder(a); f = M.sortiere(f, 5)
        print('===', nm); chk('Feldzahl %d' % anz, len(f) == anz, len(f))
        if len(f) != anz: continue
        rand = [x for x in f if x['box'][0] <= 1 or x['box'][1] <= 1 or x['box'][0] + x['box'][2] >= W - 1 or x['box'][1] + x['box'][3] >= H - 1]
        chk('nichts am Rand abgeschnitten', not rand, len(rand))
        d = info(a, f); R[nm] = d
        kn = [int(x['kontur_navy']) for x in d]
        chk('Aussenkontur navy (Abstand <=60 zu #141330)', all(v <= 60 for v in kn), kn)
    d1, d2, d3 = R.get('plaketten_d1'), R.get('seltenheit_d2'), R.get('abzeichen_d3')
    if d1:
        chk('Pillen 3,5:1 +-25%', all(abs(x['asp'] / 3.5 - 1) <= .25 for x in d1[:5]), [x['asp'] for x in d1[:5]])
        chk('Etiketten 3:1 +-25%', all(abs(x['asp'] / 3.0 - 1) <= .25 for x in d1[5:]), [x['asp'] for x in d1[5:]])
        chk('gleich gross je Zeile (<=5%)', all(max(x['w'] for x in d1[i:i+5]) / min(x['w'] for x in d1[i:i+5]) <= 1.05 for i in (0, 5)), [(min(x['w'] for x in d1[i:i+5]), max(x['w'] for x in d1[i:i+5])) for i in (0, 5)])
        cols = [('50C738',), ('F0BE1D',), ('E4422E',), ('1D9DEF',), ('AC2FE9',)]
        dm = [round(M.dist(d1[i]['mid'], M.hx(cols[i % 5][0])), 1) for i in range(10)]
        chk('Farbe Mitte <=30 vom Soll', all(v <= 30 for v in dm), dm)
    if d2:
        sh = [x['fill'] for x in d2[:5]]
        chk('fuenf Formen unterscheidbar (Fuellgrad je Form verschieden, Spanne >=0,12)', max(sh) - min(sh) >= .12, sh)
        chk('Form 1 bis 5 paarweise Fuellgrad-Abstand >=0,03', all(abs(sh[i] - sh[j]) >= .03 for i in range(5) for j in range(i + 1, 5)), [round(abs(sh[i]-sh[j]),2) for i in range(5) for j in range(i+1,5)])
        sz = [(x['w'], x['h']) for x in d2]
        chk('gleich gross (Spalte 1 bis 5 je <=15%)', max(max(w, h) for w, h in sz) / min(max(w, h) for w, h in sz) <= 1.15, [max(w, h) for w, h in sz])
        cols = ['9AA3C0', '50C738', '1D9DEF', 'AC2FE9', 'F0BE1D']
        dm = [round(M.dist(d2[i]['mid'], M.hx(cols[i])), 1) for i in range(5)]
        chk('Seltenheit Farbe Mitte <=30', all(v <= 30 for v in dm), dm)
        lum = [float(np.asarray(x['mid']) @ np.array([.2126, .7152, .0722]) / 255) for x in d2[5:]]
        chk('Sockel dunkel (<=0,25)', all(v <= .25 for v in lum), [round(v, 2) for v in lum])
    if d3:
        chk('Badges und Medaillons rund 1,0 +-5%', all(abs(x['asp'] - 1) <= .05 for x in d3[:10]), [x['asp'] for x in d3[:10]])
        chk('Banner 4:1 +-25% (mit Zipfeln gemessen)', all(abs(x['asp'] / 4 - 1) <= .25 for x in d3[10:]), [x['asp'] for x in d3[10:]])
        chk('Banner Hoehe >= 12% der Medaillon-Hoehe', all(x['h'] >= .12 * d3[5]['h'] for x in d3[10:]), [x['h'] for x in d3[10:]] + [d3[5]['h']])
    return R
if __name__ == '__main__': run()
