# Prueft ein Gemini-Raster gegen die Annahme-Checkliste und stellt die Zellen frei (Magenta #FF00FF -> transparent).
# Aufruf: python3 -X utf8 paket_pruefen.py <datei> <spalten> <zeilen> <ausgabe_praefix> [sollfarben_komma_getrennt_hex]
import sys, json, os
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
f, cols, rows, pre = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
soll = sys.argv[5].split(',') if len(sys.argv) > 5 else []
im = Image.open(f).convert('RGB'); a = np.asarray(im).astype(int)
KEY = np.array([255, 0, 255])
d = np.abs(a - KEY).max(axis=2)
bg = d <= 12
# weicher Alpha: Pixel nahe Magenta (Abstand 12..70) werden anteilig transparent (Randsaum)
fg = ~bg
lab, n = ndi.label(ndi.binary_opening(fg, iterations=2))
objs = ndi.find_objects(lab)
sizes = [(s[1].start, s[0].start, s[1].stop - s[1].start, s[0].stop - s[0].start) for s in objs if (s[0].stop - s[0].start) > 40 and (s[1].stop - s[1].start) > 40]
sizes.sort(key=lambda t: (round(t[1] / (im.height / rows)), t[0]))
res = {'datei': os.path.basename(f), 'bildgroesse': im.size, 'hintergrund_anteil_magenta_pct': round(float(bg.mean() * 100), 1),
       'felder_gefunden': len(sizes), 'felder_erwartet': cols * rows, 'felder': []}
ws = [s[2] for s in sizes]; hs = [s[3] for s in sizes]
if sizes:
    res['breite_abw_pct'] = round((max(ws) - min(ws)) / np.mean(ws) * 100, 1); res['hoehe_abw_pct'] = round((max(hs) - min(hs)) / np.mean(hs) * 100, 1)
def hx(c): return '#%02X%02X%02X' % tuple(int(v) for v in c)
for i, (x, y, w, h) in enumerate(sizes):
    crop = a[y:y + h, x:x + w]; inner = crop[int(h * .2):int(h * .8), int(w * .2):int(w * .8)]
    mean = np.median(inner.reshape(-1, 3), axis=0)
    lum = inner.mean(axis=2); tl = lum[:lum.shape[0] // 2, :lum.shape[1] // 2].mean(); br = lum[lum.shape[0] // 2:, lum.shape[1] // 2:].mean()
    e = {'nr': i + 1, 'box': [int(x), int(y), int(w), int(h)], 'mittelfarbe': hx(mean), 'licht_oben_links_heller': bool(tl > br)}
    if i < len(soll):
        t = np.array([int(soll[i][k:k + 2], 16) for k in (1, 3, 5)]); e['soll'] = soll[i]; e['abw_max_kanal'] = int(np.abs(mean - t).max())
    res['felder'].append(e)
    rgba = np.dstack([crop, np.where(bg[y:y + h, x:x + w], 0, 255)]).astype('uint8')
    # Randsaum entfernen: Pixel mit Magenta-Anteil (R und B hoch, G niedrig) transparent
    c = rgba.astype(int); mag = (c[..., 0] > 200) & (c[..., 2] > 200) & (c[..., 1] < 90); rgba[..., 3][mag] = 0
    Image.fromarray(rgba, 'RGBA').save('%s_%02d.png' % (pre, i + 1))
print(json.dumps(res, indent=1))
json.dump(res, open(pre + '_messung.json', 'w'), indent=1)
