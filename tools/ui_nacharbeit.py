# Schritt 2 der Bildpruefung: Slots auf gleiche Groesse, Rang-Plaketten einzeln, 9-Slice-Raender messen.
# Aufruf: python3 -X utf8 tools/ui_nacharbeit.py   (danach: python3 -X utf8 tools/ui_pruefTafel.py runde 3 usw.)
import glob, os, json, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
F = "docs/ui-neubau/05_fertig/"
K = F + "12_KARTEN_SLOTS/"
# 1) alle Slot-Rahmen exakt gleich gross (Abweichung vorher bis 4 Prozent)
for p in glob.glob(K + "*Slot*_256x256.png"):
    im = Image.open(p).convert("RGBA")
    if im.size != (256, 256):
        im.resize((256, 256), Image.LANCZOS).save(p, optimize=True)
# 2) Rang-Plakette: Gemini lieferte fuenf Schilde in einer Reihe -> fuenf Einzelbilder
sys.argv = ["x", "4", "roh", "ohne=79"]
import importlib.util, re
man = [m for m in json.load(open("docs/ui-neubau/GEMINI/manifest.json", encoding="utf-8")) if m["runde"] == 4 and m["nr"] != 79]
roh = sorted(glob.glob("docs/ui-neubau/04_ergebnisse/roh/RUNDE_04/*"), key=os.path.getmtime)
src = roh[[m["nr"] for m in man].index(65)]
a = np.array(Image.open(src).convert("RGB")).astype(float)
d = np.sqrt(((a - np.array([255.0, 0, 255.0])) ** 2).sum(axis=2))
core = d < 90
alpha = np.where(ndi.binary_dilation(core, iterations=3) | core, np.clip((d - 70) / 90, 0, 1), 1.0)
im = Image.fromarray(np.dstack([a, alpha * 255]).astype(np.uint8), "RGBA")
mask = alpha > 0.1
lab, n = ndi.label(ndi.binary_dilation(mask, iterations=6))
boxes = sorted([(s[1].start, s[0].start, s[1].stop, s[0].stop) for s in ndi.find_objects(lab) if (s[0].stop - s[0].start) * (s[1].stop - s[1].start) > 5000])
print("Rang-Schilde gefunden:", len(boxes))
if len(boxes) == 5:
    old = K + "UI_Karte_RangPlakette_01_256x256.png"
    if os.path.exists(old): os.replace(old, "docs/ui-neubau/04_ergebnisse/roh/_ersetzt_RangPlakette_gesamt.png")
    for i, (x0, y0, x1, y1) in enumerate(boxes, 1):
        c = im.crop((x0, y0, x1, y1)); s = max(c.size)
        q = Image.new("RGBA", (s, s), (0, 0, 0, 0)); q.paste(c, ((s - c.width) // 2, (s - c.height) // 2))
        q.resize((256, 256), Image.LANCZOS).save(K + f"UI_Karte_RangPlakette{i}_01_256x256.png", optimize=True)
# 2a) Kontrollkaestchen und Radio: Gemini malte Aus und An nebeneinander in ein Bild -> zwei Dateien
for p in glob.glob(F + "11_KNOEPFE/UI_Knopf_*.png"):
    b = os.path.basename(p)
    if not any(k in b for k in ("Kontrollkaestchen", "Radio")) or b.endswith(("_Aus.png", "_An.png")): continue
    im = Image.open(p).convert("RGBA")
    cols = (np.array(im.getchannel("A")) > 24).any(axis=0)
    runs, s = [], None
    for x, v in enumerate(cols):
        if v and s is None: s = x
        if not v and s is not None: runs.append((s, x)); s = None
    if s is not None: runs.append((s, len(cols)))
    runs = [r for r in runs if r[1] - r[0] > 8]
    if len(runs) >= 2:
        # Schloss-Symbol am Gesperrt-Bild kann trennen: nur die zwei breitesten Gruppen, links/rechts
        mitte = im.width // 2
        for name, (x0, x1) in (("Aus", (0, mitte)), ("An", (mitte, im.width))):
            h = im.crop((x0, 0, x1, im.height)); bb = h.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
            h.crop(bb).save(p[:-4] + "_" + name + ".png", optimize=True)
        os.remove(p)
# 2b) Knopf-Zustaende je Knopfart auf eine gemeinsame Leinwand (gleiche Groesse, gleiche Mitte)
import collections
arten = collections.defaultdict(list)
for p in glob.glob(F + "11_KNOEPFE/UI_Knopf_*.png"):
    b = os.path.basename(p)[:-4]
    for z in ("Normal", "Hover", "Gedrueckt", "Gesperrt", "Aktiv"):
        for v in ("", "_Aus", "_An"):
            if b.endswith("_" + z + v): arten[b[:-len(z) - 1 - len(v)] + v].append(p)
for art, ps in arten.items():
    ims = [Image.open(p).convert("RGBA") for p in ps]
    W, H = max(i.width for i in ims), max(i.height for i in ims)
    for p, i in zip(ps, ims):
        if i.size != (W, H):
            c = Image.new("RGBA", (W, H), (0, 0, 0, 0)); c.paste(i, ((W - i.width) // 2, (H - i.height) // 2)); c.save(p, optimize=True)
print("Knopfarten vereinheitlicht:", len(arten))
# 3) 9-Slice-Raender: erste Spalte/Zeile von aussen, ab der das Bild bis zur Mitte gleichfoermig bleibt
def inset(arr, achse):
    # Referenz bei 40 Prozent; Rand = letzte Spalte vor dem Ref-Bereich, die sich merklich unterscheidet
    n = arr.shape[achse]
    ref = int(n * 0.4)
    line = lambda i: arr[:, i, :] if achse == 1 else arr[i, :, :]
    r = line(ref).astype(float)
    last = 0
    for i in range(ref):
        if np.abs(line(i).astype(float) - r).mean() > 14: last = i
    return min(last + 2, int(n * 0.45))
out = {}
for bereich in ("10_RAHMEN_UND_FENSTER", "11_KNOEPFE", "12_KARTEN_SLOTS", "13_LEISTEN_ZAEHLER"):
    for p in sorted(glob.glob(F + bereich + "/*.png")):
        arr = np.array(Image.open(p).convert("RGBA"))
        h, w = arr.shape[:2]
        l = inset(arr, 1); r = inset(arr[:, ::-1, :], 1); t = inset(arr, 0); b = inset(arr[::-1, :, :], 0)
        # empfohlen = feste Regel (die Messung oben ist bei Verzierungen unruhig); im Spiel zu pruefen
        n = os.path.basename(p)
        if "Titelband" in n: e = (74, 22, 0, 0)                      # links sitzt das runde Fenster fuers Symbol
        elif any(k in n for k in ("Schliessen", "EckeNiete", "EckeZahnrad")): e = (0, 0, 0, 0)   # Einzelbild, nicht dehnen
        elif any(k in n for k in ("Banner", "Banderole")): e = (round(h * 0.7), round(h * 0.7), 0, 0)
        elif "Trennlinie" in n: e = (h, h, 0, 0)
        elif any(k in n for k in ("Toast", "Fussleiste")): e = (round(h * 0.5), round(h * 0.5), 0, 0)
        elif bereich == "13_LEISTEN_ZAEHLER": e = (round(h * 0.5), round(h * 0.5), 0, 0)
        elif bereich == "11_KNOEPFE": e = (round(h * 0.32),) * 4
        else: e = (round(min(w, h) * 0.25),) * 4
        out[bereich + "/" + os.path.basename(p)] = {"breite": w, "hoehe": h, "gemessen": {"links": l, "rechts": r, "oben": t, "unten": b}, "empfohlen": {"links": e[0], "rechts": e[1], "oben": e[2], "unten": e[3]}}
json.dump(out, open(F + "neunteilung.json", "w", encoding="utf-8"), indent=1)
print("9-Slice-Eintraege:", len(out))
