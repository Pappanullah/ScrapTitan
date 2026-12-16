"""Vergleichsblatt: oben Referenz, Mitte Render, unten Umriss-Ueberlagerung (je Ansicht).

Aufruf: python -X utf8 tools/referenzen/vergleich.py SandSkitter
Referenz: docs/referenzen/eingang/<ID>_modell_v1.png (vier Ansichten nebeneinander).
"""

import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

ROOT = Path(__file__).resolve().parents[2]
NAMES = ("vorne", "links", "hinten", "dreiviertel")
CELL = 440


def mask_from_reference(image):
    """Kraeftige oder dunkle Pixel sind das Ding (grauer Bodenschatten faellt raus); Glanzlichter
    im Inneren werden gefuellt."""
    saturation = image.convert("HSV").getchannel("S").point(lambda v: 255 if v > 70 else 0)
    dark = image.convert("L").point(lambda v: 255 if v < 150 else 0)
    mask = ImageChops.lighter(saturation, dark).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))
    return fill_holes(mask)


def fill_holes(mask):
    """Alles, was vom Rand aus nicht erreichbar ist, gehoert zum Ding."""
    outside = ImageOps.expand(mask, 1, 0)
    ImageDraw.floodfill(outside, (0, 0), 128)
    return outside.crop((1, 1, mask.width + 1, mask.height + 1)).point(lambda v: 0 if v == 128 else 255)


def split_views(image):
    """Schneidet das Blatt an den leeren Spalten in vier Ansichten."""
    mask = mask_from_reference(image)
    width, height = mask.size
    used = [mask.crop((x, 0, x + 1, height)).getbbox() is not None for x in range(width)]
    spans, start = [], None
    for x, on in enumerate(used + [False]):
        if on and start is None:
            start = x
        elif not on and start is not None:
            spans.append((start, x))
            start = None
    spans = sorted(sorted(spans, key=lambda s: s[1] - s[0], reverse=True)[:4])
    out = []
    for left, right in spans:
        box = mask.crop((left, 0, right, height)).getbbox()
        area = (left, box[1], right, box[3])
        out.append((image.crop(area), mask.crop(area)))
    return out


def fit(image, mask):
    """Auf gleiche Hoehe bringen, mittig, Fuesse auf gleicher Linie."""
    scale = min((CELL - 20) / mask.height, (CELL - 10) / mask.width)
    size = (max(1, int(mask.width * scale)), max(1, int(mask.height * scale)))
    at = ((CELL - size[0]) // 2, CELL - 10 - size[1])
    colour = Image.new("RGB", (CELL, CELL), (217, 221, 227))
    colour.paste(image.resize(size, Image.LANCZOS), at, mask.resize(size, Image.LANCZOS))
    shape = Image.new("L", (CELL, CELL), 0)
    shape.paste(mask.resize(size, Image.NEAREST), at)
    return colour, shape


def main(ident):
    reference = Image.open(ROOT / "docs/referenzen/eingang" / (ident + "_modell_v1.png")).convert("RGB")
    sheet = Image.new("RGB", (CELL * 4, CELL * 3), (217, 221, 227))
    scores = []
    for column, ((image, mask), name) in enumerate(zip(split_views(reference), NAMES)):
        left, left_shape = fit(image, mask)
        render = Image.open(ROOT / "docs/referenzen/render" / ident / (name + ".png")).convert("RGBA")
        alpha = fill_holes(render.getchannel("A").point(lambda v: 255 if v > 128 else 0))
        box = alpha.getbbox()
        solid = Image.new("RGBA", render.size, (217, 221, 227, 255))
        solid.alpha_composite(render)
        right, right_shape = fit(solid.convert("RGB").crop(box), alpha.crop(box))
        both = ImageChops.multiply(left_shape, right_shape).histogram()[255]
        either = ImageChops.lighter(left_shape, right_shape).histogram()[255]
        scores.append(round(100 * both / either))
        overlay = Image.new("RGB", (CELL, CELL), (255, 255, 255))
        only_ref = ImageChops.subtract(left_shape, right_shape)
        only_model = ImageChops.subtract(right_shape, left_shape)
        overlay.paste((60, 66, 88), (0, 0), ImageChops.multiply(left_shape, right_shape))
        overlay.paste((255, 70, 200), (0, 0), only_ref)
        overlay.paste((30, 200, 230), (0, 0), only_model)
        for row, part in enumerate((left, right, overlay)):
            sheet.paste(part, (column * CELL, row * CELL))
    draw = ImageDraw.Draw(sheet)
    for row, label in enumerate(("Referenz", "Modell", "Umriss: grau=gleich, pink=fehlt, blau=zuviel")):
        draw.text((8, row * CELL + 6), label, fill=(20, 24, 36))
    out = ROOT / "docs/referenzen/render" / ident / "vergleich.jpg"
    sheet.save(out, quality=88)
    print(ident, "Umriss-Deckung je Ansicht in %:", dict(zip(NAMES, scores)))


for name in sys.argv[1:]:
    main(name)
