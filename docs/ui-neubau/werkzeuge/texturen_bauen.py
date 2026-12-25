# Erzeugt kachelbare Texturen docs/ui-neubau/texturen/*.png (RGBA, 256x256, selbst erzeugt, kein Fremdmaterial).
# Weisse Pixel = Licht, schwarze Pixel = Schatten, jeweils mit Alpha: laeuft auf jeder Farbe, auch in Roblox (ImageLabel, TileSize).
import os, numpy as np
from PIL import Image
from scipy import ndimage as ndi
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'texturen'); os.makedirs(OUT, exist_ok=True)
T = 256; rng = np.random.default_rng(7)
yy, xx = np.mgrid[0:T, 0:T].astype(np.float32)
def save(name, light, dark):
    light = np.clip(light, 0, 1); dark = np.clip(dark, 0, 1)
    a = np.clip(light + dark * (1 - light), 0, 1)
    col = np.where(a[..., None] > 0, (np.ones((T, T, 3)) * (light / np.maximum(a, 1e-6))[..., None]), 0)
    img = np.zeros((T, T, 4), np.float32); img[..., :3] = col; img[..., 3] = a
    Image.fromarray((img * 255).astype(np.uint8), 'RGBA').save(os.path.join(OUT, name + '.png')); print('ok', name)
def tile_dist(cx, cy):
    dx = np.abs(xx - cx); dx = np.minimum(dx, T - dx); dy = np.abs(yy - cy); dy = np.minimum(dy, T - dy)
    return dx, dy
# 1 Nieten: Kuppeln im Raster 32 px, Licht oben links
def nieten():
    L = np.zeros((T, T), np.float32); D = np.zeros((T, T), np.float32); P = 32; r = 8.5
    for i in range(T // P):
        for j in range(T // P):
            cx, cy = i * P + P / 2, j * P + P / 2
            dx, dy = tile_dist(cx, cy)
            d = np.hypot(dx, dy)
            # Schatten unten rechts versetzt
            dxs, dys = tile_dist(cx + 2.2, cy + 2.8); ds = np.hypot(dxs, dys)
            D = np.maximum(D, np.clip(r + 1 - ds, 0, 1) * 0.32)
            dxh, dyh = tile_dist(cx - 2.6, cy - 3.0); dh = np.hypot(dxh, dyh)
            L = np.maximum(L, np.clip(3.2 - dh, 0, 1) * 0.9 * (d < r))
            D = np.maximum(D, np.clip(d - (r - 2.2), 0, 1) * (d < r) * 0.10)
    save('nieten', L, D)
def gefahr():
    s = ((xx + yy) % 64) < 32
    save('gefahrenstreifen', np.zeros((T, T)), s.astype(np.float32) * 0.30)
def wellblech():
    ph = (yy / 32.0) * 2 * np.pi; slope = np.cos(ph)
    save('wellblech', np.clip(slope, 0, 1) * 0.22, np.clip(-slope, 0, 1) * 0.26)
def korn():
    n = rng.random((T, T)).astype(np.float32)
    n = ndi.gaussian_filter(n, (0.6, 9), mode='wrap'); n = (n - n.mean()) / n.std()
    save('metallkorn', np.clip(n, 0, 3) * 0.10, np.clip(-n, 0, 3) * 0.10)
def schraffur():
    s = ((xx - yy) % 8) < 2.4
    save('schraffur', np.zeros((T, T)), s.astype(np.float32) * 0.22)
def punkte():
    P = 16; dx = (xx % P) - P / 2; dy = (yy % P) - P / 2; d = np.hypot(dx, dy)
    save('punkte', np.zeros((T, T)), np.clip(3.4 - d, 0, 1) * 0.22)
def funken():
    L = np.zeros((T, T), np.float32)
    for _ in range(26):
        cx, cy = rng.uniform(0, T, 2); sz = rng.uniform(3, 8)
        dx, dy = tile_dist(cx, cy)
        L = np.maximum(L, np.clip(1 - (dx / (sz * 0.35) + dy / sz), 0, 1) * 0.9)
        L = np.maximum(L, np.clip(1 - (dx / sz + dy / (sz * 0.35)), 0, 1) * 0.9)
    save('funken', L, np.zeros((T, T)))
def riffel():
    # Riffelblech: gegeneinander gedrehte Linsen im Raster 32 px
    L = np.zeros((T, T), np.float32); D = np.zeros((T, T), np.float32); P = 32
    for i in range(T // P):
        for j in range(T // P):
            cx, cy = i * P + P / 2, j * P + P / 2; ang = np.radians(45 if (i + j) % 2 == 0 else -45)
            dx, dy = tile_dist(cx, cy)
            sx = (xx - cx + T / 2) % T - T / 2; sy = (yy - cy + T / 2) % T - T / 2
            u = sx * np.cos(ang) + sy * np.sin(ang); v = -sx * np.sin(ang) + sy * np.cos(ang)
            m = ((u / 11.0) ** 2 + (v / 3.4) ** 2) < 1
            L = np.maximum(L, np.clip(1 - np.abs(v + 1.2) / 2.0, 0, 1) * m * 0.55)
            D = np.maximum(D, np.clip(1 - np.abs(v - 1.6) / 2.2, 0, 1) * m * 0.45)
    save('riffelblech', L, D)
for f in (nieten, gefahr, wellblech, korn, schraffur, punkte, funken, riffel): f()
