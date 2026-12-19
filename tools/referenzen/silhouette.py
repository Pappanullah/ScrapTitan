"""Umriss-Vergleich Referenzbild gegen Blender-Render (Vorne und Seite).

    python3 -X utf8 tools/referenzen/silhouette.py Boss_GoldColossus [weitere Namen]

Schreibt je Modell docs/referenzen/render/<Name>/umriss.png (Referenz rot, Render blau, Deckung violett)
und gibt die Deckung (IoU, 0-1) fuer Vorne und Seite aus. Beweisstufe C: sagt nur etwas ueber den Umriss.
"""
import os
import sys

from PIL import Image
import numpy as np

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
REF = os.path.join(ROOT, "docs", "referenzen", "eingang")
REN = os.path.join(ROOT, "docs", "referenzen", "render")
CELL = 360


def ref_views(path):
    im = np.asarray(Image.open(path).convert("RGB")).astype(int)
    h, w, _ = im.shape
    bg = np.median(np.concatenate([im[:12, :12].reshape(-1, 3), im[:12, -12:].reshape(-1, 3)]), axis=0)
    mask = (np.abs(im - bg).max(axis=2) > 38)
    mask[int(h * 0.93):, :] = False
    from scipy import ndimage
    grown = ndimage.binary_dilation(mask, iterations=max(8, w // 120))
    lab, n = ndimage.label(grown)
    if n == 0:
        return [mask] * 4
    sizes = ndimage.sum(mask, lab, range(1, n + 1))
    keep = sorted(np.argsort(sizes)[::-1][:4] + 1)
    boxes = []
    for k in keep:
        ys, xs = np.nonzero(lab == k)
        boxes.append((xs.min(), xs.max(), k))
    boxes.sort()
    views = []
    for x0, x1, k in boxes:
        views.append(mask & (lab == k))
    return [ndimage.binary_fill_holes(v) for v in views]


def tight(mask):
    ys, xs = np.nonzero(mask)
    return mask[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def fit(mask, height_cells):
    m = tight(mask)
    img = Image.fromarray((m * 255).astype("uint8"))
    scale = height_cells / m.shape[0]
    img = img.resize((max(1, int(m.shape[1] * scale)), height_cells))
    canvas = np.zeros((CELL, CELL), bool)
    arr = np.asarray(img) > 127
    w = min(arr.shape[1], CELL)
    x0 = (CELL - w) // 2
    canvas[CELL - height_cells:, x0:x0 + w] = arr[:, :w]
    return canvas


def compare(name):
    views = ref_views(os.path.join(REF, name + "_modell_v1.png"))
    out, tiles = {}, []
    for label, idx, file in (("vorne", 0, "vorne.png"), ("seite", 1, "links.png")):
        if idx >= len(views):
            continue
        ren = np.asarray(Image.open(os.path.join(REN, name, file)).convert("RGBA"))[:, :, 3] > 40
        ref = views[idx]
        r_h = tight(ref).shape[0]
        # Hoehe beider gleich setzen; Hoehe des Renders ist die Messlatte (Referenz auf gleiche Hoehe skaliert)
        a = fit(ref, CELL - 10)
        b = fit(ren, CELL - 10)
        inter = (a & b).sum()
        union = (a | b).sum()
        out[label] = inter / union
        rgb = np.zeros((CELL, CELL, 3), "uint8") + 255
        rgb[a] = (230, 60, 60)
        rgb[b] = (60, 90, 230)
        rgb[a & b] = (150, 60, 190)
        tiles.append(rgb)
    if tiles:
        Image.fromarray(np.concatenate(tiles, axis=1)).save(os.path.join(REN, name, "umriss.png"))
    return out


if __name__ == "__main__":
    for n in sys.argv[1:]:
        res = compare(n)
        print(n, " ".join("%s=%.2f" % kv for kv in res.items()))
