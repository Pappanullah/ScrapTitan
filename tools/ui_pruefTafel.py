# Prueftafel: alle Bilder einer Runde (oder der Icon-Saetze) auf hellem und dunklem Grund in Spielgroesse.
# Aufruf: python3 -X utf8 tools/ui_pruefTafel.py runde 3   |   python3 -X utf8 tools/ui_pruefTafel.py icons
import sys, os, glob, json
from PIL import Image, ImageDraw, ImageFont
F = "docs/ui-neubau/05_fertig/"
OUT = "docs/ui-neubau/04_ergebnisse/"
font = ImageFont.load_default()
def tafel(items, pfad, spalten, zelle_max):
    zellen = []
    for name, p in items:
        if not os.path.exists(p): continue
        im = Image.open(p).convert("RGBA")
        s = min(1.0, zelle_max[0] / im.width, zelle_max[1] / im.height)
        if s < 1: im = im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.LANCZOS)
        zellen.append((name, im))
    cw, chh = zelle_max[0] + 16, zelle_max[1] + 30
    zeilen = -(-len(zellen) // spalten)
    bild = Image.new("RGB", (cw * spalten * 2, chh * zeilen), "white")
    d = ImageDraw.Draw(bild)
    d.rectangle((cw * spalten, 0, cw * spalten * 2, chh * zeilen), fill=(28, 32, 48))
    for i, (name, im) in enumerate(zellen):
        x, y = (i % spalten) * cw, (i // spalten) * chh
        for off, fg in ((0, "black"), (cw * spalten, "white")):
            d.text((x + off + 4, y + 2), name[-28:], fill=fg, font=font)
            bild.paste(im, (x + off + 8 + (zelle_max[0] - im.width) // 2, y + 16 + (zelle_max[1] - im.height) // 2), im)
    bild.save(pfad, quality=85) if pfad.endswith(".jpg") else bild.save(pfad)
    print(pfad, bild.size, len(zellen))
m = json.load(open("docs/ui-neubau/GEMINI/manifest.json", encoding="utf-8"))
if sys.argv[1] == "runde":
    r = int(sys.argv[2])
    items = [(i["name"], F + i["bereich"] + "/" + i["name"] + ".png") for i in m if i["runde"] == r]
    tafel(items, OUT + f"Pruefttafel_Runde{r:02d}.jpg".replace("tt", "t"), 4, (256, 256))
else:
    for s in "14 15 16 17 18 19".split():
        its = [(os.path.basename(p)[8:-8], p) for p in sorted(glob.glob(F + f"{s}_einzeln/*.png"))]
        tafel(its, OUT + f"Pruefttafel_Icons_{s}.jpg".replace("tt", "t"), 10, (128, 128))
