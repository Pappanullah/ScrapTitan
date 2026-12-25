# Misst Knoepfe/Leisten: Referenz (docs/ui-referenzen) gegen eigenen Entwurf. Nur Ratios, da Massstab verschieden.
# Aufruf: python3 -X utf8 abstand_v3.py  (im Ordner messskripte). Schreibt abstand_v3.json
import sys, json, os
import numpy as np
from PIL import Image, ImageFilter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from abstand_ausschnitte import REF, EIGEN
ROOT = 'C:/Dev/Roblox/ScrapTitan/'
def hsv(a):
    a = a / 255.0
    mx = a.max(-1); mn = a.min(-1); d = mx - mn
    s = np.where(mx > 0, d / np.maximum(mx, 1e-6), 0)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    h = np.zeros_like(mx)
    m = d > 1e-6
    h = np.where(m & (mx == r), ((g - b) / np.maximum(d, 1e-6)) % 6, h)
    h = np.where(m & (mx == g), ((b - r) / np.maximum(d, 1e-6)) + 2, h)
    h = np.where(m & (mx == b), ((r - g) / np.maximum(d, 1e-6)) + 4, h)
    return h * 60.0, s, mx
def runs(mask):
    out = []; i = 0; n = len(mask)
    while i < n:
        if mask[i]:
            j = i
            while j < n and mask[j]: j += 1
            out.append((i, j)); i = j
        else: i += 1
    return out
def messen(path, box):
    im = Image.open(path).convert('RGB').crop(box)
    a = np.asarray(im).astype(float); H, W, _ = a.shape
    h, s, v = hsv(a)
    lum = a @ np.array([0.299, 0.587, 0.114])
    res = {'w': W, 'h': H}
    # senkrechtes Profil links (12-30 Prozent der Breite), Text meist weiter innen
    x0, x1 = int(W * .12), max(int(W * .30), int(W * .12) + 2)
    prof = np.median(lum[:, x0:x1], axis=1)
    dark = prof < 80
    r = runs(dark)
    top = [q for q in r if q[0] <= H * .25]; bot = [q for q in r if q[1] >= H * .75]
    t = (top[0][1] - top[0][0]) if top else 0
    b = (bot[-1][1] - bot[-1][0]) if bot else 0
    res['kontur_oben_px'] = int(t); res['kontur_unten_px'] = int(b)
    res['kontur_rel'] = round(((t + b) / 2) / H, 3)
    ys = top[0][1] if top else 0; ye = bot[-1][0] if bot else H
    ys = min(ys, H - 4); ye = max(ye, ys + 3)
    inner = prof[ys:ye]
    sm = np.convolve(inner, np.ones(3) / 3, mode='same') if len(inner) > 3 else inner
    # Plateaus: Segmente, in denen sich die geglaettete Helligkeit um < 9 aendert
    plateaus = 1; last = sm[0]
    for val in sm[1:]:
        if abs(val - last) > 9: plateaus += 1; last = val
    res['schichten_innen'] = int(plateaus)
    # Helligkeitsspreizung oben/unten innen
    q = max(1, len(inner) // 4)
    res['licht_minus_schatten'] = round(float((inner[:q].mean() - inner[-q:].mean()) / 255.0), 3)
    # Farbpixel: gesaettigt genug, nicht Schrift
    col = (s > 0.25) & (v > 0.30)
    inn = np.zeros((H, W), bool); inn[ys:ye, int(W * .04):int(W * .96)] = True
    cm = col & inn
    if cm.sum() > 20:
        res['saettigung'] = round(float(s[cm].mean()), 3)
        res['helligkeit'] = round(float(v[cm].mean()), 3)
        hb = np.histogram(h[cm], bins=12, range=(0, 360))[0] / cm.sum()
        res['farbfamilien'] = int((hb > 0.06).sum())
        res['hauptfarbe_h'] = int(h[cm].mean() if False else np.degrees(np.angle(np.exp(1j*np.radians(h[cm])).mean())) % 360)
    else:
        res['saettigung'] = None; res['helligkeit'] = None; res['farbfamilien'] = 0
        res['hauptfarbe_h'] = None
        res['navy_anteil'] = round(float(((v < 0.45) & inn).sum() / max(inn.sum(), 1)), 3)
    # Flaechenmasse (robust gegen Rauschen): Dunkelanteil und Anteil satter Farbflaeche
    res['dunkel_anteil'] = round(float((v < 0.30).mean()), 3)
    res['satt_anteil'] = round(float(((s > 0.5) & (v > 0.5)).mean()), 3)
    # Textur: Hochfrequenz in Farbflaeche (Restwert nach Unschaerfe)
    blur = np.asarray(im.filter(ImageFilter.GaussianBlur(3))).astype(float) @ np.array([0.299, 0.587, 0.114])
    rest = (lum - blur)
    tm = inn & (s > 0.2) & (v > 0.3) & (lum < 235)
    res['textur_std'] = round(float(rest[tm].std()), 2) if tm.sum() > 30 else None
    # Schrift: weisse Pixel, Konturabdeckung
    wm = (v > 0.9) & (s < 0.2)
    if wm.sum() > 15:
        ysx = np.where(wm.any(1))[0]
        res['schrift_hoehe_rel'] = round(float((ysx.max() - ysx.min() + 1) / H), 3)
        from scipy import ndimage as ndi
        ring = ndi.binary_dilation(wm, iterations=max(2, H // 14)) & ~wm
        res['schrift_kontur_abdeckung'] = round(float((lum[ring] < 70).mean()), 3)
    else:
        res['schrift_hoehe_rel'] = None; res['schrift_kontur_abdeckung'] = None
    # Eckenradius grob: erste Zeile, ab der die linke Aussenkontur am Minimum liegt
    lm = []
    for y in range(H):
        xs = np.where(lum[y, :int(W * .5)] < 80)[0]
        lm.append(xs[0] if len(xs) else 9999)
    lm = np.array(lm); mn = lm.min()
    if mn < 9999:
        rows = np.where(lm <= mn + 1)[0]
        res['radius_rel'] = round(float(min(rows[0], H - 1 - rows[-1] if len(rows) else 0) / H), 3) if len(rows) else None
    else: res['radius_rel'] = None
    return res
if __name__ == '__main__':
    out = {'ref': {}, 'eigen': {}}
    for k, (p, b) in REF.items(): out['ref'][k] = messen(ROOT + 'docs/ui-referenzen/' + p, b)
    for k, (p, b) in EIGEN.items(): out['eigen'][k] = messen(ROOT + p, b)
    json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'abstand_v3.json'), 'w'), indent=1)
    keys = ['h', 'dunkel_anteil', 'satt_anteil', 'kontur_rel', 'schichten_innen', 'licht_minus_schatten', 'saettigung', 'helligkeit', 'farbfamilien', 'textur_std', 'schrift_hoehe_rel', 'schrift_kontur_abdeckung', 'radius_rel']
    for g in ('ref', 'eigen'):
        print('==', g)
        for k, r in out[g].items(): print(k[:28].ljust(28), ' '.join(f"{kk[:6]}={r.get(kk)}" for kk in keys))
