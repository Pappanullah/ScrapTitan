"""Erzeugt Kontaktboegen (nur lesen auf den Bildern, schreibt nur in den Zielordner).
Aufruf: python3 -X utf8 tools/kontaktbogen.py <bilderordner> <zielordner> [--proBogen 20] [--spalten 5]
Gruppiert nach Kategorie im Dateinamen (REF_<KATEGORIE>_nnn_...), Dateiname unter jedem Bild."""
import os, re, sys
from PIL import Image, ImageDraw, ImageFont
def arg(name, default):
    return int(sys.argv[sys.argv.index(name) + 1]) if name in sys.argv else default
src, dst = sys.argv[1], sys.argv[2]
per, cols = arg("--proBogen", 20), arg("--spalten", 5)
CELL_W, CELL_H, LABEL_H, PAD = 360, 220, 34, 10
os.makedirs(dst, exist_ok=True)
groups = {}
for f in sorted(os.listdir(src)):
    m = re.match(r"REF_([A-Z]+)_(\d+)", f)
    if m and f.lower().endswith((".png", ".jpg", ".jpeg")):
        groups.setdefault(m.group(1), []).append(f)
try: font = ImageFont.truetype("arial.ttf", 15)
except OSError: font = ImageFont.load_default()
made = 0
for cat, files in sorted(groups.items()):
    for part in range(0, len(files), per):
        chunk = files[part:part + per]
        rows = (len(chunk) + cols - 1) // cols
        sheet = Image.new("RGB", (cols * (CELL_W + PAD) + PAD, rows * (CELL_H + LABEL_H + PAD) + PAD), (32, 32, 40))
        d = ImageDraw.Draw(sheet)
        for i, f in enumerate(chunk):
            x, y = PAD + (i % cols) * (CELL_W + PAD), PAD + (i // cols) * (CELL_H + LABEL_H + PAD)
            try:
                im = Image.open(os.path.join(src, f)).convert("RGB")
                im.thumbnail((CELL_W, CELL_H))
                sheet.paste(im, (x + (CELL_W - im.width) // 2, y + (CELL_H - im.height) // 2))
            except Exception as e:
                d.text((x + 6, y + 6), "FEHLER " + str(e)[:40], fill=(255, 90, 90), font=font)
            label = re.sub(r"^REF_[A-Z]+_", "", os.path.splitext(f)[0])
            d.text((x + 2, y + CELL_H + 4), label[:44], fill=(240, 240, 240), font=font)
        out = os.path.join(dst, f"kontaktbogen_{cat}_{part // per + 1:02d}.jpg")
        sheet.save(out, quality=78)
        made += 1
print(f"{made} Boegen in {dst}, {sum(len(v) for v in groups.values())} Bilder, Kategorien: " + ", ".join(f"{k}={len(v)}" for k, v in sorted(groups.items())))
