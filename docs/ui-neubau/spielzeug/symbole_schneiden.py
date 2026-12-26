"""Schneidet die Gemini-Symbolblaetter (eingang/spielzeug_symbole_g*.png, 4x4) in 128 Einzelbilder mit Alpha (symbole/<thema>_NN.png, 256x256).
Magenta wird zu Alpha, die Kontur wird auf Navy #141330 vereinheitlicht. Aufruf: python3 -X utf8 symbole_schneiden.py"""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
MAG = np.array([255, 0, 255], float); NAVY = np.array([0x14, 0x13, 0x30], float); LUM = np.array([.2126, .7152, .0722])
NAMEN = {'g1_beute': 'beute', 'g2_menue': 'menue', 'g3_kampf': 'kampf', 'g4_roboter': 'roboter', 'g5_sozial': 'sozial', 'g6_sammlung': 'sammlung', 'g7_welt': 'welt', 'g8_ausruestung': 'ausruestung'}
def schneide(a, H, W):
    cw, ch = W // 4, H // 4; out = []
    for r in range(4):
        for c in range(4):
            t = a[r * ch:(r + 1) * ch, c * cw:(c + 1) * cw]
            d = np.abs(t - MAG).sum(axis=2); al = np.clip((d - 60) / 90, 0, 1)
            fg = ndi.binary_opening(al > .5, iterations=1)
            lab, n = ndi.label(ndi.binary_dilation(fg, iterations=3)); keep = np.zeros_like(fg)
            for i in range(1, n + 1):
                m = lab == i
                if (m & fg).sum() >= 400: keep |= m
            keep = ndi.binary_dilation(keep, iterations=3); al = al * keep
            col = np.where(al[..., None] > .02, (t - (1 - al[..., None]) * MAG) / np.maximum(al[..., None], .02), t); col = np.clip(col, 0, 255)
            solid = ndi.binary_fill_holes(al > .5) | (al > .5)
            dist = ndi.distance_transform_edt(np.pad(al > .5, 2))[2:-2, 2:-2]
            lum = (col @ LUM) / 255
            band1 = (dist <= 2.0) & (al > .02); band2 = (dist > 2.0) & (dist <= 5.0) & (lum < .45)
            col[band1 | band2] = NAVY
            rgba = np.dstack([col, al * 255]).astype('uint8'); ys, xs = np.where(al > .05)
            img = Image.fromarray(rgba, 'RGBA').crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
            pad = Image.new('RGBA', (256, 256), (0, 0, 0, 0)); pad.paste(img, ((256 - img.width) // 2, (256 - img.height) // 2)); out.append(pad)
    return out
if __name__ == '__main__':
    import os; os.makedirs('symbole', exist_ok=True); n = 0
    for k, v in NAMEN.items():
        im = Image.open(f'eingang/spielzeug_symbole_{k}.png').convert('RGB'); a = np.asarray(im).astype(float)
        for i, s in enumerate(schneide(a, *a.shape[:2])): s.save(f'symbole/{v}_{i + 1:02d}.png'); n += 1
    print(n, 'Symbole geschrieben')
