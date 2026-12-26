"""Messung Paket G (Symbole, 4x4 Raster je Bild). Aufruf: python3 -X utf8 messen_paket_g.py [json-ausgabe]  Beweis C."""
import sys, json, glob
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
NAVY = np.array([0x14, 0x13, 0x30])
MAG = np.array([255, 0, 255])
LUMV = np.array([.2126, .7152, .0722])
def sat(c):
    c = np.asarray(c, float) / 255; mx = c.max(axis=-1); mn = c.min(axis=-1)
    return np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
def messe(pfad):
    a = np.asarray(Image.open(pfad).convert('RGB')).astype(int); H, W, _ = a.shape
    bg = np.abs(a - MAG).sum(axis=2) <= 130   # Magenta inkl. Rand
    fg = ~bg
    cw, ch = W // 4, H // 4
    out = []
    for r in range(4):
        for c in range(4):
            sub = fg[r * ch:(r + 1) * ch, c * cw:(c + 1) * cw]
            sub = ndi.binary_opening(sub, iterations=1)
            lab, n = ndi.label(ndi.binary_dilation(sub, iterations=3))
            # nur gross genug (Streusel weg)
            keep = np.zeros_like(sub)
            for i in range(1, n + 1):
                m = lab == i
                if (m & sub).sum() >= 400: keep |= m & sub
            ys, xs = np.where(keep)
            if len(ys) == 0:
                out.append(dict(nr=r * 4 + c + 1, leer=True)); continue
            w = xs.max() - xs.min() + 1; h = ys.max() - ys.min() + 1
            fill = max(w, h) / max(cw, ch)
            rand = min(xs.min(), ys.min(), cw - 1 - xs.max(), ch - 1 - ys.max())
            t = a[r * ch:(r + 1) * ch, c * cw:(c + 1) * cw]
            e2 = ndi.binary_erosion(keep, iterations=2); e5 = ndi.binary_erosion(keep, iterations=5)
            ring = e2 & ~e5
            rc = t[ring].mean(axis=0) if ring.sum() else np.zeros(3)
            navy_d = float(np.abs(rc - NAVY).sum() / 3)
            # Anteil Randpixel die dunkel sind (Konturanteil)
            lum = (t @ LUMV) / 255
            dunkel = float((lum[ring] < .22).mean()) if ring.sum() else 0
            inner = ndi.binary_erosion(keep, iterations=6)
            s = float(sat(t[inner]).mean()) if inner.sum() else 0
            # Verlauf oben/unten (Luminanz im oberen/unteren Drittel der Bbox, nur Innenpixel)
            y0, y1 = ys.min(), ys.max(); hh = y1 - y0 + 1
            top = inner & (np.arange(ch)[:, None] < y0 + hh * .4); bot = inner & (np.arange(ch)[:, None] > y0 + hh * .6)
            vg = float(lum[top].mean() - lum[bot].mean()) if top.sum() > 50 and bot.sum() > 50 else 0.0
            wh = (t.min(axis=2) >= 225) & keep
            lw, nw = ndi.label(wh); gl = sum(1 for i in range(1, nw + 1) if (lw == i).sum() >= 12)
            # Magenta-Streifen im Innern (Loecher): Hintergrundpixel, die vom Rand aus nicht erreichbar sind
            hole = ndi.binary_fill_holes(keep) & ~keep
            hl, nh = ndi.label(hole); hole_px = int(sum((hl == i).sum() for i in range(1, nh + 1) if (hl == i).sum() >= 150))
            # Symbole ueber Zellgrenze: Vordergrund auf der Rasterlinie
            out.append(dict(nr=r * 4 + c + 1, fill=round(fill, 2), rand=int(rand), navy_abstand=round(navy_d), dunkel=round(dunkel, 2), sat=round(s, 2), verlauf=round(vg, 2), glanz=gl, loch=hole_px))
    # Zellgrenzen: Vordergrund auf den Linien
    cross = 0
    for k in (1, 2, 3):
        cross += int(fg[:, k * cw - 1:k * cw + 1].sum() > 20) + int(fg[k * ch - 1:k * ch + 1, :].sum() > 20)
    return out, cross
if __name__ == '__main__':
    res = {}
    for p in sorted(glob.glob('eingang/spielzeug_symbole_g*.png')):
        o, cross = messe(p); res[p] = o
        v = [x for x in o if not x.get('leer')]
        print('===', p.split('spielzeug_symbole_')[1], 'Symbole', len(v), 'Zellgrenz-Treffer', cross)
        print(' fill (82-88 Soll, 70-92 ok):', [x['fill'] for x in o])
        print(' rand px:', [x['rand'] for x in o])
        print(' navy-Abstand Kontur:', [x['navy_abstand'] for x in o])
        print(' sat Mitte:', [x['sat'] for x in o], 'Mittel', round(float(np.mean([x['sat'] for x in v])), 2))
        print(' verlauf:', [x['verlauf'] for x in o])
        print(' glanz:', [x['glanz'] for x in o], ' loch px:', [x['loch'] for x in o])
