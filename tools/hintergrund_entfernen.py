# Entfernt einen einfarbigen Magenta-Hintergrund (#FF00FF) aus Gemini-Bildern -> echtes PNG mit Durchsichtigkeit.
# Aufruf: python3 -X utf8 tools/hintergrund_entfernen.py <eingang.png> <ausgang.png>
import sys
import numpy as np
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
im = np.array(Image.open(src).convert("RGB")).astype(float)
key = np.array([255.0, 0.0, 255.0])
d = np.sqrt(((im - key) ** 2).sum(axis=2))
lo, hi = 60.0, 140.0  # unter lo = Hintergrund, ueber hi = Bild, dazwischen weich
a = np.clip((d - lo) / (hi - lo), 0, 1)
out = im.copy()
edge = (a > 0) & (a < 1)
# Magenta-Saum an den Raendern abziehen
out[edge, 0] = np.minimum(out[edge, 0], (out[edge, 1] + out[edge, 2]) / 2 + 20)
res = np.dstack([out, a * 255]).astype(np.uint8)
Image.fromarray(res, "RGBA").save(dst)
print("fertig", dst, "durchsichtig:", round(float((a == 0).mean()) * 100, 1), "Prozent")
