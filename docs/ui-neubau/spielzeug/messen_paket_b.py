"""Messung Paket B (Fenster, Pop-ups, Flaechen). Aufruf: python3 -X utf8 messen_paket_b.py <bild.png> <fenster|popup|flaechen>. Beweisstufe C."""
import sys
import numpy as np
from PIL import Image
sys.path.insert(0, __file__.rsplit('/', 1)[0] if '/' in __file__ else '.')
import messen_paket_a as M
from scipy import ndimage as ndi

BODY = {'fenster': M.hx('2A3170'), 'popup': M.hx('FFF3D6')}
FRAMES = {'fenster': ['E4422E', 'F08A1E', 'AC2FE9', '1D9DEF', '50C738', '55BFED'],
          'popup': ['F0BE1D', 'EB598A', '86D441', 'E4422E', '55BFED', 'AC2FE9']}


def messe(pfad, art):
    a = np.asarray(Image.open(pfad).convert('RGB')).astype(int)
    H, W, _ = a.shape
    f, mag = M.felder(a)
    f = M.sortiere(f, 3 if art != 'flaechen' else 4)
    checks = []
    def chk(n, ok, w): checks.append((n, bool(ok), w))
    soll = 12 if art == 'flaechen' else 6
    chk('Feldzahl', len(f) == soll, len(f))
    if not f: return checks, []
    bh = np.array([x['box'][3] for x in f]); bw = np.array([x['box'][2] for x in f])
    rand = [x for x in f if x['box'][0] <= 1 or x['box'][1] <= 1 or x['box'][0] + x['box'][2] >= W - 1 or x['box'][1] + x['box'][3] >= H - 1]
    chk('nichts am Bildrand abgeschnitten', not rand, len(rand))
    det = []
    if art != 'flaechen':
        chk('gleiche Breite (<=3%)', (bw.max() - bw.min()) / bw.mean() <= 0.03, round((bw.max() - bw.min()) / bw.mean() * 100, 1))
        chk('gleiche Hoehe (<=3%)', (bh.max() - bh.min()) / bh.mean() <= 0.03, round((bh.max() - bh.min()) / bh.mean() * 100, 1))
        ar = float(np.mean(bw / bh)); ziel = 4 / 3 if art == 'fenster' else 1.0
        chk('Seitenverhaeltnis %.2f (+-%d%%)' % (ziel, 20 if art == 'fenster' else 10), abs(ar / ziel - 1) <= (0.2 if art == 'fenster' else 0.1), round(ar, 3))
        body = BODY[art]
        for k, x in enumerate(f):
            bx, by, w, h = x['box']; t = a[by:by + h, bx:bx + w]; m = x['mask']
            cxm = w // 2; cym = int(h * 0.62)
            isb = (np.abs(t - body).max(axis=2) <= 22)
            # Bandende: erste Zeile (Mitte), ab der der Koerper beginnt
            col = isb[:, cxm]; ys = np.where(col)[0]
            band_end = ys[0] if len(ys) else -1
            # Ring links/rechts/unten: erste Koerperspalte von aussen
            row = isb[cym]; xs = np.where(row)[0]
            links = xs[0] if len(xs) else -1; rechts = (w - 1 - xs[-1]) if len(xs) else -1
            unten = (h - 1 - ys[-1]) if len(ys) else -1
            # Aussenkante gerade: linker Rand der Maske in den mittleren 60 Prozent der Zeilen
            rows = range(int(h * 0.2), int(h * 0.8))
            lx = [np.where(m[r])[0][0] for r in rows if m[r].any()]; rx = [np.where(m[r])[0][-1] for r in rows if m[r].any()]
            gerade = max(max(lx) - min(lx), max(rx) - min(rx)) / w * 100
            # Koerper flach
            inner = t[int(h * 0.35):int(h * 0.9), int(w * 0.15):int(w * 0.85)]
            fl = float(inner.reshape(-1, 3).std(axis=0).max())
            kd = M.dist(inner.reshape(-1, 3).mean(0), body)
            # Rahmenfarbe: mittlere Rahmenzeile links
            fr = t[cym, max(2, links // 2)]
            fd = M.dist(fr, M.hx(FRAMES[art][k])) if k < 6 else -1
            det.append(dict(nr=k + 1, band_pct=round(band_end / h * 100, 1), ring_l=int(links), ring_r=int(rechts), ring_u=int(unten),
                            kante_abw_pct=round(gerade, 2), koerper_streuung=round(fl, 1), koerper_abstand=round(kd, 1), rahmen_abstand=round(fd, 1)))
        band = np.array([d['band_pct'] for d in det])
        lo, hi = (14, 22) if art == 'fenster' else (18, 27)
        chk('Band %d bis %d Prozent der Hoehe' % (lo, hi), ((band >= lo) & (band <= hi)).mean() >= 0.8, band.tolist())
        rl = np.array([[d['ring_l'], d['ring_r'], d['ring_u']] for d in det], float)
        chk('Ring links/rechts/unten gleich dick (<=25%)', ((rl.max(axis=1) - rl.min(axis=1)) / rl.mean(axis=1) <= 0.25).mean() >= 0.8, rl.astype(int).tolist())
        chk('Aussenkante gerade (<=1,5% der Breite)', all(d['kante_abw_pct'] <= 1.5 for d in det), [d['kante_abw_pct'] for d in det])
        chk('Koerper flach (Streuung <=12)', all(d['koerper_streuung'] <= 12 for d in det), [d['koerper_streuung'] for d in det])
        chk('Koerperfarbe <=25 vom Soll', all(d['koerper_abstand'] <= 25 for d in det), [d['koerper_abstand'] for d in det])
        chk('Rahmenfarbe <=40 vom Soll', all(d['rahmen_abstand'] <= 40 for d in det), [d['rahmen_abstand'] for d in det])
    else:
        ars = [x['box'][2] / x['box'][3] for x in f]
        for k, x in enumerate(f):
            bx, by, w, h = x['box']; t = a[by:by + h, bx:bx + w]
            lum = float((t[h // 2 - 3:h // 2 + 3, w // 2 - 3:w // 2 + 3].reshape(-1, 3).mean(0) @ np.array([.2126, .7152, .0722])) / 255)
            det.append(dict(nr=k + 1, aspekt=round(w / h, 2), mitte_helligkeit=round(lum, 2)))
        for c, z in enumerate([1.33, 1.0, 3.0, 0.5]):
            col = [d['aspekt'] for k, d in enumerate(det) if k % 4 == c]
            chk('Spalte %d Seitenverhaeltnis %.2f (+-20%%)' % (c + 1, z), all(abs(v / z - 1) <= 0.2 for v in col), col)
        chk('Brunnen dunkel (<=0,25)', all(d['mitte_helligkeit'] <= 0.25 for d in det[:4]), [d['mitte_helligkeit'] for d in det[:4]])
        chk('Karten hell (>=0,90)', all(d['mitte_helligkeit'] >= 0.90 for d in det[4:12]), [d['mitte_helligkeit'] for d in det[4:12]])
        # Gold-Rahmen: Farbe im Ring bei den gewaehlten
        gd = []
        for x in f[8:12]:
            bx, by, w, h = x['box']; t = a[by:by + h, bx:bx + w]; mn = min(w, h)
            gd.append(round(M.dist(t[h // 2, int(mn * 0.07)], M.hx('F0BE1D')), 1))
        chk('Gold-Rahmen <=50 von #F0BE1D', all(v <= 50 for v in gd), gd)
    return checks, det


if __name__ == '__main__':
    c, d = messe(sys.argv[1], sys.argv[2])
    for n, ok, w in c: print(('PASS ' if ok else 'FAIL ') + n + '  ->  ' + str(w))
    for x in d: print(x)
