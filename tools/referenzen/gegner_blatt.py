"""Setzt die vier Ansichten eines Gegners (docs/neubau-360/modelle/gegner/<Id>/) zu einem Blatt zusammen.
Aufruf: python3 -X utf8 tools/referenzen/gegner_blatt.py <Id> [<Id> ...]   -> <Id>/blatt.png (nur lesen und schreiben im Ordner)"""
import os, sys
from PIL import Image
BASE = os.path.join("docs", "neubau-360", "modelle", "gegner")
for name in sys.argv[1:]:
    ims = [Image.open(os.path.join(BASE, name, f + ".png")).convert("RGBA") for f in ("vorne", "links", "hinten", "dreiviertel")]
    w, h = ims[0].size
    sheet = Image.new("RGBA", (w * 4 // 2, h // 2), (170, 180, 190, 255))
    for i, im in enumerate(ims):
        im = im.resize((w // 2, h // 2))
        sheet.alpha_composite(im, (i * w // 2, 0))
    sheet.convert("RGB").save(os.path.join(BASE, name, "blatt.png"))
    print(name, sheet.size)

# Zonenblatt: python3 -X utf8 tools/referenzen/gegner_blatt.py --zone <Datei.png> <Id> <Id> ...   (stapelt vorhandene blatt.png)
