# Ordnet Gemini-Bilder aus 04_ergebnisse/eingang nach Speicherzeit dem Manifest zu, entfernt Magenta,
# schneidet zu, teilt gestapelte Knopf-Zustaende und legt PNGs in 05_fertig/<bereich>/.
# Aufruf: python3 -X utf8 tools/ui_eingang_verarbeiten.py <Runde-Nr> [Anzahl]
import sys, os, glob, json, shutil
import numpy as np
from PIL import Image
runde = int(sys.argv[1])
EIN = "docs/ui-neubau/04_ergebnisse/eingang/"
ROH = f"docs/ui-neubau/04_ergebnisse/roh/RUNDE_{runde:02d}/"
FERTIG = "docs/ui-neubau/05_fertig/"
man = [m for m in json.load(open("docs/ui-neubau/GEMINI/manifest.json", encoding="utf-8")) if m["runde"] == runde]
# fehlt ein Bild: ohne=79 ueberspringt Manifest-Nr 79 (mehrere mit Komma)
for arg in sys.argv[2:]:
    if arg.startswith("ohne="):
        weg = {int(x) for x in arg[5:].split(",")}
        man = [m for m in man if m["nr"] not in weg]
dateien = sorted([f for f in glob.glob(EIN + "*") if f.lower().endswith((".jpg", ".jpeg", ".png"))], key=os.path.getmtime)
schon = {os.path.basename(p) for p in glob.glob("docs/ui-neubau/04_ergebnisse/roh/*/*")}
dateien = [d for d in dateien if os.path.basename(d) not in schon]
if len(sys.argv) > 2 and sys.argv[2] == "roh":  # erneut aus dem Rohordner dieser Runde (Zeitstempel bleiben erhalten)
    dateien = sorted(glob.glob(ROH + "*"), key=os.path.getmtime)
n = int(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2].isdigit() else len(man)
dateien = dateien[:n]
os.makedirs(ROH, exist_ok=True)
ZUST = ["Normal", "Hover", "Gedrueckt", "Gesperrt", "Aktiv"]

def key_out(im):
    # Magenta-Hintergrund entfernen. Violett liegt nahe an Magenta: nur nahe am echten Hintergrund
    # (oder an seinem Rand) darf es durchsichtig werden, sonst wird Violett im Inneren glasig.
    from scipy import ndimage as ndi
    a = np.array(im.convert("RGB")).astype(float)
    d = np.sqrt(((a - np.array([255.0, 0, 255.0])) ** 2).sum(axis=2))
    ramp = np.clip((d - 70.0) / 90.0, 0, 1)
    kern = ndi.binary_dilation(d < 90, iterations=3)
    alpha = np.where(kern | (d < 90), ramp, 1.0)
    # Gemini malt bei Hover oft einen rosa Leuchtring auf den Magenta-Grund: Rosa nahe am Hintergrund entfernen
    r_, g_, b_ = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    rosa = ndi.binary_dilation(d < 90, iterations=7) & (r_ > g_ + 70) & (b_ > g_ + 50) & (r_ > b_ - 60) & (d < 210)
    alpha = np.where(rosa, 0.0, alpha)
    out = a.copy()
    e = (alpha > 0.02) & (alpha < 1)
    # echtes Entmischen: Randpixel = alpha*Farbe + (1-alpha)*Magenta -> Farbe zurueckrechnen (kein rosa Saum)
    mag = np.array([255.0, 0, 255.0])
    out[e] = np.clip((a[e] - (1 - alpha[e])[:, None] * mag) / alpha[e][:, None], 0, 255)
    return Image.fromarray(np.dstack([out, alpha * 255]).astype(np.uint8), "RGBA")

def trim(im, pad=4):
    bb = im.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
    if not bb: return im
    x0, y0, x1, y1 = bb
    return im.crop((max(0, x0 - pad), max(0, y0 - pad), min(im.width, x1 + pad), min(im.height, y1 + pad)))

def split_rows(im, k):
    a = np.array(im.getchannel("A")) > 24
    rows = a.any(axis=1)
    runs, s = [], None
    for y, v in enumerate(rows):
        if v and s is None: s = y
        if not v and s is not None: runs.append((s, y)); s = None
    if s is not None: runs.append((s, len(rows)))
    return [im.crop((0, y0, im.width, y1)) for y0, y1 in runs] if len(runs) == k else None

# Spielgroesse: laengste Kante je Bereich (Handy-Speicher). Originale bleiben in roh/.
MAXDIM = {"11_KNOEPFE": 256, "10_RAHMEN_UND_FENSTER": 512, "12_KARTEN_SLOTS": 256, "13_LEISTEN_ZAEHLER": 512,
          "21_LOGO_UND_SCHRIFTZUEGE": 512, "23_EFFEKT_SPRITES": 768, "20_HINTERGRUENDE_TEXTUREN": 1024, "22_THUMBNAIL_UND_SPIELICON": 1920}
import re
def klein(im, bereich, ziel=None):
    m = MAXDIM.get(bereich, 128 if bereich.startswith(("14_", "15_", "16_", "17_", "18_", "19_")) else 256)
    if ziel:  # Zielgroesse steht im Namen (..._512x160): die laengste Kante ist die Spielgroesse
        m = max(ziel)
    if max(im.size) > m:
        s = m / max(im.size)
        im = im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
    return im
def sichern(im, pfad, bereich):
    z = re.search(r"_(\d+)x(\d+)$", os.path.basename(pfad)[:-4])
    klein(im, bereich, (int(z.group(1)), int(z.group(2))) if z else None).save(pfad, optimize=True)

bericht = []
for it, f in zip(man, dateien):
    if os.path.dirname(os.path.abspath(f)) != os.path.abspath(ROH): shutil.copy2(f, ROH + os.path.basename(f))
    im = trim(key_out(Image.open(f)))
    ordner = FERTIG + it["bereich"] + "/"
    os.makedirs(ordner, exist_ok=True)
    teile = split_rows(im, 5) if "5Zustaende" in it["name"] else None
    if teile:
        for z, t in zip(ZUST, teile):
            sichern(trim(t, 2), ordner + it["name"].replace("5Zustaende", z) + ".png", it["bereich"])
        bericht.append(f"{it['nr']:03d} {it['name']}: 5 Zustaende")
    elif "_Blatt" in it["name"]:
        os.makedirs("docs/ui-neubau/04_ergebnisse/blaetter/", exist_ok=True)
        im.save("docs/ui-neubau/04_ergebnisse/blaetter/" + it["name"] + ".png")
        bericht.append(f"{it['nr']:03d} {it['name']}: Blatt {im.size} (wird mit ui_icons_schneiden.py geteilt)")
        continue
    else:
        sichern(im, ordner + it["name"] + ".png", it["bereich"])
        bericht.append(f"{it['nr']:03d} {it['name']}: 1 Bild {im.size}" + (" (Zustaende NICHT geteilt)" if "5Zustaende" in it["name"] else ""))
print("\n".join(bericht))
