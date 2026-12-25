import os, sys
from PIL import Image, ImageDraw
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'symbole')
names = sorted(f for f in os.listdir(D) if f.endswith('.png'))
cols = 6; cell = 200; rows = (len(names) + cols - 1) // cols
bg = sys.argv[1] if len(sys.argv) > 1 else '#2a6fd6'
sheet = Image.new('RGB', (cols * cell, rows * (cell + 20)), bg); d = ImageDraw.Draw(sheet)
for i, n in enumerate(names):
    im = Image.open(os.path.join(D, n)).resize((cell - 20, cell - 20), Image.LANCZOS)
    x, y = (i % cols) * cell + 10, (i // cols) * (cell + 20) + 4
    sheet.paste(im, (x, y), im); d.text((x, y + cell - 18), n[:-4], fill=(255, 255, 255))
out = sys.argv[2] if len(sys.argv) > 2 else 'C:/Users/muarr/AppData/Local/Temp/claude/s/410117538347/scratchpad/symbole_blatt.png'
sheet.save(out); print(sheet.size, len(names))
