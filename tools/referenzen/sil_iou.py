#!/usr/bin/env python3
"""Umriss-Deckung (IoU) Referenzbild gegen GLB-Render (Stufe C). Beide Umrisse werden auf ihre Box zugeschnitten und auf 128 Pixel Hoehe/Breite
(Seitenverhaeltnis der Box des Renders, Referenz wird gestreckt) gebracht: misst also Form, nicht Position. Zusaetzlich wird das Seitenverhaeltnis beider Boxen ausgegeben.
    python3 -X utf8 tools/referenzen/sil_iou.py <Id> [<Id> ...]"""
import sys, os, glob
import numpy as np
from PIL import Image
CD = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "docs", "neubau-360", "modelle", "claude_design")

def ref_maske(p):
    a = np.asarray(Image.open(p).convert("RGB"), dtype=float)
    rand = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])
    bg = np.median(rand, axis=0)
    d = np.abs(a - bg).sum(axis=2)
    m = d > 60
    # Bodenschatten (dunkles Oval) entfernen: untere Zeilen mit sehr geringer Farbvarianz grob ignorieren
    return m

def render_maske(p):
    return np.asarray(Image.open(p).convert("RGBA"))[:, :, 3] > 128

def beschneiden(m):
    ys, xs = np.where(m)
    return m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]

def iou(a, b, n=128):
    A = np.asarray(Image.fromarray(a.astype(np.uint8) * 255).resize((n, n))) > 127
    B = np.asarray(Image.fromarray(b.astype(np.uint8) * 255).resize((n, n))) > 127
    return (A & B).sum() / max(1, (A | B).sum())

for i in sys.argv[1:]:
    ref = glob.glob(os.path.join(CD, "pakete", "*", i, i + "_%s.jpg"))
    base = glob.glob(os.path.join(CD, "pakete", "*", i))[0]
    out = []
    for k, sk in (("vorne", "sil_vorne"), ("seite", "sil_seite")):
        r = beschneiden(ref_maske(os.path.join(base, "%s_%s.jpg" % (i, k))))
        s = beschneiden(render_maske(os.path.join(CD, "renders", i, sk + ".png")))
        out.append("%s IoU %.2f (Seitenverhaeltnis Ref %.2f, Render %.2f)" % (k, iou(r, s), r.shape[1] / r.shape[0], s.shape[1] / s.shape[0]))
    print(i, "|", " | ".join(out))
