"""Schneidet aus einem Referenzblatt die vier Ansichten aus (Umriss + Farbe) und speichert sie als .npz
fuer huelle_bauen.py (laeuft in Blender).

    python3 -X utf8 tools/referenzen/huelle_vorbereiten.py Boss_GoldColossus [Hoehe_in_Voxeln]
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
REF = os.path.join(ROOT, "docs", "referenzen", "eingang")
OUT = os.path.join(ROOT, "docs", "referenzen", "huelle")


def views(path):
    rgb = np.asarray(Image.open(path).convert("RGB")).astype(int)
    h, w, _ = rgb.shape
    bg = np.median(np.concatenate([rgb[:12, :12].reshape(-1, 3), rgb[:12, -12:].reshape(-1, 3)]), axis=0)
    mask = np.abs(rgb - bg).max(axis=2) > 38
    mask[int(h * 0.93):, :] = False
    grown = ndimage.binary_dilation(mask, iterations=max(8, w // 120))
    lab, n = ndimage.label(grown)
    sizes = ndimage.sum(mask, lab, range(1, n + 1))
    keep = sorted(np.argsort(sizes)[::-1][:4] + 1)
    found = []
    for k in keep:
        ys, xs = np.nonzero(mask & (lab == k))
        found.append((xs.min(), xs.max(), k))
    found.sort()
    result = []
    for _, _, k in found:
        m = ndimage.binary_fill_holes(mask & (lab == k))
        ys, xs = np.nonzero(m)
        y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        result.append((m[y0:y1, x0:x1], rgb[y0:y1, x0:x1]))
    return result


def main(name, height):
    v = views(os.path.join(REF, name + "_modell_v1.png"))
    scale = height / v[0][0].shape[0]
    pack = {}
    for label, (m, c) in zip(("front", "side", "back", "iso"), v):
        w = max(1, int(round(m.shape[1] * scale)))
        mi = Image.fromarray((m * 255).astype("uint8")).resize((w, height), Image.BILINEAR)
        ci = Image.fromarray(c.astype("uint8")).resize((w, height), Image.LANCZOS)
        pack[label + "_mask"] = np.asarray(mi) > 127
        pack[label + "_rgb"] = np.asarray(ci)
    os.makedirs(OUT, exist_ok=True)
    np.savez_compressed(os.path.join(OUT, name + ".npz"), **pack)
    print(name, {k: a.shape for k, a in pack.items() if k.endswith("mask")})


if __name__ == "__main__":
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 150)
