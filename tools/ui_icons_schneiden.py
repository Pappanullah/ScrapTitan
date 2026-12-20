# Schneidet Icon-Blaetter (Bereich 14..19) aus 05_fertig in Einzel-Icons. Namen aus den Motiv-Tabellen in 03_gemini.
# Aufruf: python3 -X utf8 tools/ui_icons_schneiden.py
import glob, os, re, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
FERTIG = "docs/ui-neubau/05_fertig/"
def motive(bereich_nr):
    f = glob.glob(f"docs/ui-neubau/03_gemini/{bereich_nr}_ICONS_*.md")[0]
    t = open(f, encoding="utf-8").read()
    return [m.group(1).strip() for m in re.finditer(r"^\| \d+ \| ([^|]+) \|", t, re.M)]
def safe(s): return re.sub(r"[^A-Za-z0-9]+", "", s)
bericht = []
for sheet in sorted(glob.glob("docs/ui-neubau/04_ergebnisse/blaetter/UI_Icons_*_Blatt*.png")):
    base = os.path.basename(sheet)
    m = re.match(r"UI_Icons_(\d\d)_Blatt(\d\d)_", base)
    nr, blatt = m.group(1), int(m.group(2))
    namen = motive(nr)[(blatt - 1) * 25:(blatt - 1) * 25 + 25]
    im = Image.open(sheet).convert("RGBA")
    a = np.array(im.getchannel("A")) > 24
    # Teile eines Icons verbinden (Funken, Ringe), Abstand zwischen Icons bleibt groesser
    def finde(it):
        lab, n = ndi.label(ndi.binary_dilation(a, iterations=it))
        boxes = []
        for sl in ndi.find_objects(lab):
            h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
            if h * w > 400: boxes.append((sl[0].start, sl[1].start, sl[0].stop, sl[1].stop))
        boxes.sort(key=lambda b: (b[0] + b[2]) / 2)
        zeilen, cur = [], []
        for b in boxes:
            if cur and (b[0] + b[2]) / 2 - np.mean([(c[0] + c[2]) / 2 for c in cur]) > im.height / 12: zeilen.append(cur); cur = []
            cur.append(b)
        if cur: zeilen.append(cur)
        return [b for z in zeilen for b in sorted(z, key=lambda b: b[1])]
    geordnet = []
    for it in (2, 3, 4, 5, 6, 8, 10, 12, 16):
        geordnet = finde(it)
        if len(geordnet) == len(namen): break
    ok = len(geordnet) == len(namen)
    if not ok:
        # Rasterweg: Blatt ist 5 Spalten breit; Teile werden der Zelle ihres Mittelpunkts zugeordnet und vereint
        cols, rows = 5, -(-len(namen) // 5)
        cw, ch = im.width / cols, im.height / max(rows, round(im.height / (im.width / cols)))
        zellen = {}
        for bx in finde(2):
            cx, cy = (bx[1] + bx[3]) / 2, (bx[0] + bx[2]) / 2
            k = (int(cy // ch), min(cols - 1, int(cx // cw)))
            o = zellen.get(k)
            zellen[k] = bx if o is None else (min(o[0], bx[0]), min(o[1], bx[1]), max(o[2], bx[2]), max(o[3], bx[3]))
        alle = [zellen[k] for k in sorted(zellen)]
        if len(alle) == len(namen):
            geordnet, ok = alle, True
            bericht.append(f"{base}: Rasterweg benutzt")
    bericht.append(f"{base}: gefunden {len(geordnet)}, erwartet {len(namen)} {'OK' if ok else 'ABWEICHUNG'}")
    if not ok: continue
    ziel = FERTIG + f"{nr}_einzeln/"
    os.makedirs(ziel, exist_ok=True)
    for (y0, x0, y1, x1), name in zip(geordnet, namen):
        c = im.crop((max(0, x0 - 2), max(0, y0 - 2), min(im.width, x1 + 2), min(im.height, y1 + 2)))
        # quadratisch mit Rand auf 128
        s = max(c.size); q = Image.new("RGBA", (s, s), (0, 0, 0, 0)); q.paste(c, ((s - c.width) // 2, (s - c.height) // 2))
        q = q.resize((128, 128), Image.LANCZOS)
        q.save(ziel + f"UI_Icon_{nr}_{safe(name)}_128.png", optimize=True)
print("\n".join(bericht))
