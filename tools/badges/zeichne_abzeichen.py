"""Zeichnet die fuenf Abzeichen-Bilder (eigene Formen) nach assets/badges."""

import math
import os

from PIL import Image, ImageDraw

SIZE = 512
SCALE = 4
N = SIZE * SCALE
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "badges")
INK = (38, 34, 52)
WHITE = (255, 255, 255)
GOLD = (255, 208, 56)


def s(*values):
    return [v * SCALE for v in values]


def medal(background, rim):
    image = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    draw.ellipse(s(4, 4, 508, 508), fill=INK)
    draw.ellipse(s(18, 18, 494, 494), fill=rim)
    draw.ellipse(s(52, 52, 460, 460), fill=INK)
    draw.ellipse(s(62, 62, 450, 450), fill=background)
    return image, draw


def polygon(draw, points, fill, width=14):
    scaled = [(x * SCALE, y * SCALE) for x, y in points]
    draw.polygon(scaled, fill=fill)
    draw.line(scaled + scaled[:2], fill=INK, width=width * SCALE, joint="curve")


def circle(draw, x, y, r, fill, width=12):
    draw.ellipse(s(x - r, y - r, x + r, y + r), fill=fill, outline=INK, width=width * SCALE)


def star(cx, cy, outer, inner, tips, turn=0.0):
    points = []
    for i in range(tips * 2):
        r = outer if i % 2 == 0 else inner
        a = math.pi * i / tips - math.pi / 2 + turn
        points.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return points


def first_cut(draw):
    polygon(draw, star(256, 256, 160, 122, 12), (222, 230, 240))
    circle(draw, 256, 256, 52, (255, 126, 40))
    polygon(draw, star(372, 140, 70, 24, 4, 0.4), GOLD, 9)


def first_upgrade(draw):
    arrow = [(256, 96), (400, 252), (314, 252), (314, 400), (198, 400), (198, 252), (112, 252)]
    polygon(draw, arrow, WHITE)
    polygon(draw, star(384, 372, 60, 26, 5), GOLD, 9)


def ferris(draw):
    cx, cy, r = 256, 236, 138
    polygon(draw, [(256, 236), (356, 424), (156, 424)], (120, 126, 150))
    draw.ellipse(s(cx - r, cy - r, cx + r, cy + r), outline=INK, width=34 * SCALE)
    draw.ellipse(s(cx - r + 9, cy - r + 9, cx + r - 9, cy + r - 9), outline=WHITE, width=16 * SCALE)
    colours = [(255, 90, 90), GOLD, (90, 220, 120), (190, 120, 255)]
    spots = []
    for i in range(8):
        a = math.pi * i / 4
        spots.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    for x, y in spots:
        draw.line(s(cx, cy, x, y), fill=WHITE, width=10 * SCALE)
    for i, (x, y) in enumerate(spots):
        circle(draw, x, y, 32, colours[i % 4], 10)
    circle(draw, cx, cy, 30, GOLD, 10)


def jumper(draw):
    for x in (148, 364):
        draw.line(s(x, 372, x, 432), fill=INK, width=30 * SCALE)
    draw.ellipse(s(104, 328, 408, 412), fill=(255, 90, 90), outline=INK, width=14 * SCALE)
    draw.ellipse(s(146, 346, 366, 392), fill=INK)
    circle(draw, 256, 166, 86, GOLD, 16)
    circle(draw, 256, 166, 46, (255, 232, 130), 9)
    for x in (178, 334):
        draw.line(s(x, 262, x, 308), fill=WHITE, width=20 * SCALE)


def titan(draw):
    crown = [(104, 168), (182, 248), (256, 124), (330, 248), (408, 168), (376, 372), (136, 372)]
    polygon(draw, crown, GOLD, 16)
    polygon(draw, [(136, 372), (376, 372), (370, 420), (142, 420)], (255, 176, 40))
    for x, y in ((104, 162), (256, 116), (408, 162)):
        circle(draw, x, y, 28, WHITE, 10)
    circle(draw, 256, 310, 34, (90, 220, 255), 10)


BADGES = {
    "erster_schnitt": ((255, 126, 40), (255, 190, 90), first_cut),
    "erster_ausbau": ((54, 190, 92), (140, 236, 160), first_upgrade),
    "riesenrad": ((56, 150, 240), (140, 206, 255), ferris),
    "sprungmeister": ((146, 92, 230), (200, 164, 255), jumper),
    "titanbezwinger": ((226, 64, 76), (255, 150, 150), titan),
}

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    sheet = Image.new("RGBA", (SIZE * len(BADGES), SIZE), (30, 30, 40, 255))
    for index, (name, (background, rim, paint)) in enumerate(BADGES.items()):
        image, draw = medal(background, rim)
        paint(draw)
        small = image.resize((SIZE, SIZE), Image.LANCZOS)
        small.save(os.path.join(OUT, name + ".png"))
        sheet.alpha_composite(small, (SIZE * index, 0))
    sheet.resize((SIZE * len(BADGES) // 3, SIZE // 3), Image.LANCZOS).save(
        os.path.join(OUT, "uebersicht.png")
    )
    print("fertig", OUT)
