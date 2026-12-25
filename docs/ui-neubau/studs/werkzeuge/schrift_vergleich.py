# Vergleicht freie Schriftkandidaten mit Titeltext aus EIGENEN Vorlagen. Mass: IoU der weissen Buchstabenflaeche (0..1, hoeher = aehnlicher).
from PIL import Image, ImageDraw, ImageFont
import numpy as np, os, json
B = os.path.dirname(__file__)
Z = os.path.join(B, '..', '..', '..', 'ui-referenzen', '00_eigene-vorlagen', 'zellen')
F = os.path.join(B, '..', '..', 'fremd')
cands = {'LilitaOne': 'font_lilita-one/LilitaOne-Regular.ttf', 'TitanOne': 'font_titan-one/TitanOne-Regular.ttf',
         'PaytoneOne': 'font_paytone-one/PaytoneOne-Regular.ttf', 'Bangers': 'font_bangers/Bangers-Regular.ttf'}
# (Zelle, Box des Titeltexts in 1200x600, Text)
proben = [('06_store-geld.png', (402, 128, 488, 160), 'Store'), ('06_store-geld.png', (528, 12, 672, 46), 'Home'),
          ('02_daily-rewards.png', (390, 188, 556, 214), 'Daily Rewards')]
def white_mask(img): a = np.asarray(img.convert('RGB')).astype(int); return (a.min(axis=2) > 200)
def crop_bbox(m):
    ys, xs = np.where(m)
    return m[ys.min():ys.max()+1, xs.min():xs.max()+1] if len(ys) else m
res = {}
for name, rel in cands.items():
    sc = []
    for cell, box, text in proben:
        ref = crop_bbox(white_mask(Image.open(os.path.join(Z, cell)).crop(box)))
        if ref.size == 0: continue
        h, w = ref.shape
        font = ImageFont.truetype(os.path.join(F, rel), 200)
        im = Image.new('L', (200 * len(text), 300), 0); ImageDraw.Draw(im).text((10, 10), text, 255, font=font)
        m = crop_bbox(np.asarray(im) > 128)
        m = np.asarray(Image.fromarray((m * 255).astype('uint8')).resize((w, h), Image.LANCZOS)) > 128
        sc.append(float((m & ref).sum() / max(1, (m | ref).sum())))
    res[name] = {'iou_je_probe': [round(s, 3) for s in sc], 'mittel': round(sum(sc) / max(1, len(sc)), 3)}
print(json.dumps(res, indent=1)); json.dump(res, open(os.path.join(B, 'schrift_vergleich.json'), 'w'), indent=1)
