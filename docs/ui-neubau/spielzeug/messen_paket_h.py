"""Messung Paket H (Muster, Banner, Deko, Ladebild). Beweis C. Aufruf: python3 -X utf8 messen_paket_h.py"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
NAVY = np.array([0x14, 0x13, 0x30]); MAG = np.array([255, 0, 255]); LUM = np.array([.2126, .7152, .0722])
def lad(p): return np.asarray(Image.open(p).convert('RGB')).astype(int)
def felder(a, mind=3000):
    fg = np.abs(a - MAG).sum(axis=2) > 120
    fg = ndi.binary_opening(fg, iterations=2)
    lab, n = ndi.label(ndi.binary_dilation(fg, iterations=12)); out = []
    for i in range(1, n + 1):
        m = (lab == i) & fg
        if m.sum() < mind: continue
        ys, xs = np.where(m); out.append((ys.min(), ys.max() + 1, xs.min(), xs.max() + 1, m))
    out.sort(key=lambda f: (round(f[0] / 100), f[2])); return out
def muster():
    a = lad('eingang/spielzeug_muster_h1.png'); fs = felder(a); print('MUSTER Felder', len(fs))
    for k, (y0, y1, x0, x1, m) in enumerate(fs):
        t = a[y0 + 6:y1 - 6, x0 + 6:x1 - 6]; mn = t.reshape(-1, 3)
        med = np.median(mn, axis=0); lum = mn @ LUM / 255
        lo, hi = np.percentile(lum, 20), np.percentile(lum, 95)
        basis = mn[lum <= np.percentile(lum, 50)].mean(axis=0); mus = mn[lum >= np.percentile(lum, 97)].mean(axis=0)
        d_basis = np.abs(basis - np.array([0x2A, 0x31, 0x70])).sum() / 3
        kontrast = (mus @ LUM - basis @ LUM) / (basis @ LUM)
        h, w = t.shape[:2]
        # Nahtpruefung: 2x2 Kachel, Spaltenunterschied an der Naht gegen mittleren Spaltenunterschied
        gl = t @ LUM; seam_x = np.abs(gl[:, 0] - gl[:, -1]).mean(); inner_x = np.abs(np.diff(gl, axis=1)).mean()
        seam_y = np.abs(gl[0, :] - gl[-1, :]).mean(); inner_y = np.abs(np.diff(gl, axis=0)).mean()
        print(f' {k + 1}: {w}x{h} Basis-Abstand {d_basis:.1f} Musterkontrast {kontrast:.2f} Naht x/y {seam_x:.1f}/{seam_y:.1f} (innen {inner_x:.1f}/{inner_y:.1f})')
def banner():
    a = lad('eingang/spielzeug_banner_h2.png'); fs = felder(a, 20000); print('BANNER Felder', len(fs)); H, W = a.shape[:2]
    for k, (y0, y1, x0, x1, m) in enumerate(fs):
        w, h = x1 - x0, y1 - y0
        ring = m & ~ndi.binary_erosion(m, iterations=2) & ndi.binary_erosion(m, iterations=0)
        ring = ndi.binary_dilation(~m, iterations=3) & m & ~ndi.binary_erosion(m, iterations=6)
        rc = a[ring].mean(axis=0); mid = a[(y0 + y1) // 2, x0 + w // 2]
        print(f' {k + 1}: {w}x{h} Verhaeltnis {w / h:.2f} Breite {100 * w / W:.0f}% der Bildbreite, Kontur navy-Abstand {np.abs(rc - NAVY).sum() / 3:.0f}, Mitte #{mid[0]:02X}{mid[1]:02X}{mid[2]:02X}')
def deko():
    a = lad('eingang/spielzeug_deko_h3.png'); fs = felder(a, 3000); print('DEKO Felder', len(fs))
    for k, (y0, y1, x0, x1, m) in enumerate(fs):
        t = a[y0:y1, x0:x1]; lum = (t @ LUM / 255)[m[y0:y1, x0:x1]]
        hole = ndi.binary_fill_holes(m) & ~m
        print(f' {k + 1}: {x1 - x0}x{y1 - y0} Helligkeit {lum.mean():.2f} Streuung {lum.std():.3f} Loch-px {int(hole.sum())}')
def lade():
    a = lad('eingang/spielzeug_ladebild_h4.png'); H, W = a.shape[:2]
    g = a @ LUM / 255; sx = ndi.sobel(g, axis=1); sy = ndi.sobel(g, axis=0); e = np.hypot(sx, sy) > .35
    x0, x1 = int(W * .275), int(W * .725); mitte = e[:, x0:x1].mean(); aussen = np.concatenate([e[:, :x0], e[:, x1:]], axis=1).mean()
    # Mitte nur untere Haelfte (Himmel zaehlt nicht)
    mu = e[int(H * .45):, x0:x1].mean(); au = np.concatenate([e[int(H * .45):, :x0], e[int(H * .45):, x1:]], axis=1).mean()
    print(f'LADEBILD {W}x{H} Verhaeltnis {W / H:.2f} Kantendichte Mitte {mitte:.3f} aussen {aussen:.3f} Quote {mitte / aussen:.2f}; untere Haelfte Mitte {mu:.3f} aussen {au:.3f} Quote {mu / au:.2f}')
    print(' Himmel oben Mitte #%02X%02X%02X, unten #%02X%02X%02X' % (*a[5, W // 2], *a[int(H * .35), W // 2]))
if __name__ == '__main__': muster(); banner(); deko(); lade()
