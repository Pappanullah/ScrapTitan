# Eigene Symbol-Werkstatt (selbst erzeugt, kein Fremdmaterial): einfache Formen + Aufblas-Licht (Bevel), Doppelkontur, Glanz.
# Licht kommt oben links. Ausgabe RGBA 256x256 (4fach uebersampelt). Aufruf ueber symbole_bauen.py
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
N = 256; SS = 4; S = N * SS
LIGHT = np.array([-0.62, -0.78])
def hx(h):
    h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
NAVY = hx('#1B1535')
def lighten(c, t): return c + (1 - c) * t
def darken(c, t): return c * (1 - t)
def P(v): return v * S / 100.0
def PC(v): return (50 + (v - 50) * 0.84) * S / 100.0
def _new(): img = Image.new('L', (S, S), 0); return img, ImageDraw.Draw(img)
def _arr(img): return np.asarray(img).astype(np.float32) / 255.0
def ellipse(cx, cy, rx, ry, rot=0):
    if rot == 0:
        i, d = _new(); d.ellipse([PC(cx - rx), PC(cy - ry), PC(cx + rx), PC(cy + ry)], fill=255); return _arr(i)
    t = np.linspace(0, 2 * np.pi, 120); c, s = np.cos(np.radians(rot)), np.sin(np.radians(rot))
    pts = [(cx + rx * np.cos(a) * c - ry * np.sin(a) * s, cy + rx * np.cos(a) * s + ry * np.sin(a) * c) for a in t]
    return poly(pts)
def rrect(x, y, w, h, r):
    i, d = _new(); d.rounded_rectangle([PC(x), PC(y), PC(x + w), PC(y + h)], radius=P(r) * 0.84, fill=255); return _arr(i)
def poly(pts, soft=0):
    i, d = _new(); d.polygon([(PC(a), PC(b)) for a, b in pts], fill=255); m = _arr(i)
    return rounded(m, soft) if soft else m
def rounded(m, r):
    sg = P(r); b = ndi.gaussian_filter(m, sg); return (b > 0.5).astype(np.float32)
def star(cx, cy, R, r, n=5, rot=-90, soft=1.2):
    pts = []
    for k in range(n * 2):
        a = np.radians(rot + k * 180 / n); rr = R if k % 2 == 0 else r
        pts.append((cx + rr * np.cos(a), cy + rr * np.sin(a)))
    return poly(pts, soft)
def line(pts, w):
    i, d = _new()
    for (a, b), (c, e) in zip(pts[:-1], pts[1:]): d.line([PC(a), PC(b), PC(c), PC(e)], fill=255, width=int(P(w) * 0.84))
    for a, b in pts: d.ellipse([PC(a - w / 2), PC(b - w / 2), PC(a + w / 2), PC(b + w / 2)], fill=255)
    return _arr(i)
def heart(cx, cy, s):
    t = np.linspace(0, 2 * np.pi, 160)
    x = 16 * np.sin(t) ** 3; y = -(13 * np.cos(t) - 5 * np.cos(2 * t) - 2 * np.cos(3 * t) - np.cos(4 * t))
    return poly([(cx + a * s / 17, cy + b * s / 17) for a, b in zip(x, y)])
def sub(a, b): return np.clip(a - b, 0, 1)
class Icon:
    def __init__(self): self.rgb = np.zeros((S, S, 3), np.float32); self.a = np.zeros((S, S), np.float32); self.union = np.zeros((S, S), np.float32)
    def layer(self, m, base, grad=0.26, bevel=1.0, sig=3.2, inset=False, alpha=1.0, spec=0.7, line=None, flat=False):
        if isinstance(base, str): base = hx(base)
        ys, xs = np.where(m > 0.5)
        if len(ys) == 0: return self
        y0, y1 = ys.min(), ys.max() + 1
        t = np.clip((np.arange(S) - y0) / max(y1 - y0, 1), 0, 1)[:, None, None]
        col = lighten(base, grad) * (1 - t) + darken(base, grad * 1.05) * t
        col = np.broadcast_to(col, (S, S, 3)).copy()
        if not flat:
            h = ndi.gaussian_filter(m, P(sig))
            gy, gx = np.gradient(h)
            sh = -(gx * LIGHT[0] + gy * LIGHT[1]); mx = np.abs(sh[m > 0.5]).max() + 1e-9
            sh = sh / mx
            if inset: sh = -sh
            hi = np.clip(sh, 0, 1)[..., None] * bevel; lo = np.clip(-sh, 0, 1)[..., None] * bevel
            col = col + (1 - col) * hi * 0.55
            col = col * (1 - lo * 0.45)
            sp = np.clip((sh - 0.62) / 0.38, 0, 1)[..., None] * spec * (m[..., None] > 0.9)
            col = col + (1 - col) * sp
        if line is not None:
            lc, lw = line; er = ndi.binary_erosion(m > 0.5, iterations=max(1, int(P(lw)))).astype(np.float32)
            edge = np.clip(m - er, 0, 1)[..., None]; col = col * (1 - edge) + hx(lc) * edge if isinstance(lc, str) else col
        a = (m * alpha)[..., None]
        self.rgb = self.rgb * (1 - a) + col * a
        self.a = np.clip(self.a + m * alpha * (1 - self.a), 0, 1)
        self.union = np.maximum(self.union, m)
        return self
    def gloss(self, m, strength=0.7, blur=1.2):
        mm = ndi.gaussian_filter(m, P(blur)) * strength
        a = mm[..., None]; self.rgb = self.rgb * (1 - a) + 1.0 * a
        return self
    def shade(self, m, strength=0.35, blur=1.5):
        mm = ndi.gaussian_filter(m, P(blur)) * strength * (self.a > 0.5)
        a = mm[..., None]; self.rgb = self.rgb * (1 - a) + NAVY * a
        return self
    def render(self, outline=5.0, shadow=True, ocol=None):
        u = self.union > 0.5
        dist = ndi.distance_transform_edt(~u)
        ow = P(outline)
        outer = np.clip(ow - dist + 0.5, 0, 1)
        outer = np.maximum(outer, u.astype(np.float32))
        # zweite, helle Aussenkontur (Doppelkontur) ausserhalb der dunklen
        ring2 = np.clip(ow * 1.55 - dist + 0.5, 0, 1) * (1 - outer)
        oc = NAVY if ocol is None else hx(ocol)
        out = np.zeros((S, S, 4), np.float32)
        if shadow:
            sh = ndi.shift(np.maximum(outer, ring2 * 0.0), (P(3.2), P(1.6)), order=1)
            sh = ndi.gaussian_filter(sh, P(1.6)) * 0.38
            out[..., :3] = NAVY; out[..., 3] = sh
        def comp(col, a):
            nonlocal out
            a = a[..., None]; oa = out[..., 3:4]
            na = a + oa * (1 - a)
            out[..., :3] = np.where(na > 0, (col * a + out[..., :3] * oa * (1 - a)) / np.maximum(na, 1e-6), 0)
            out[..., 3:4] = na
        g = self.rgb.mean(-1, keepdims=True); self.rgb = np.clip(g + (self.rgb - g) * 1.22, 0, 1)
        comp(hx('#FFFFFF'), ring2 * 0.55)
        comp(oc, outer)
        comp(self.rgb, np.clip(self.a, 0, 1))
        out[..., :3] = np.clip(out[..., :3], 0, 1)
        img = Image.fromarray((out * 255).astype(np.uint8), 'RGBA')
        ys, xs = np.where(out[..., 3] > 0.04)
        x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
        side = int(max(x1 - x0, y1 - y0) / 0.93); cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
        box = (cx - side // 2, cy - side // 2, cx - side // 2 + side, cy - side // 2 + side)
        return img.crop(box).resize((N, N), Image.LANCZOS)
