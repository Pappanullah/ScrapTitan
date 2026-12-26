"""Paket I: Mockups messen (Farben, Kontur, Groessen) und Zerlegung zeichnen.

Aufruf im Repo-Stamm: python3 -X utf8 docs/ui-neubau/spielzeug/messen_paket_i.py <ausgabeordner>
Kaesten sind von Hand am Bild abgelesen (x0, y0, x1, y1) und werden zur
Sichtkontrolle in ein Kontaktblatt gezeichnet.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

EINGANG = Path(__file__).parent / "eingang"

# Name -> (Bezugsgroesse der Kaesten, {Teil: [Kaesten]})
KAESTEN = {
    "i1_hud": ((1344, 756), {
        "Leben": [(25, 30, 340, 120)],
        "Waehrung": [(915, 30, 1040, 77), (1055, 30, 1178, 77), (1192, 30, 1322, 77)],
        "Bossleiste": [(394, 86, 948, 174)],
        "Minikarte": [(1112, 112, 1310, 305)],
        "Stick": [(42, 493, 290, 740)],
        "Faehigkeit": [(627, 620, 728, 720), (743, 620, 845, 720), (860, 620, 961, 720), (975, 620, 1077, 720)],
        "Angriff": [(1100, 515, 1310, 725)],
    }),
    "i2_shop": ((1344, 756), {
        "Fenster": [(230, 112, 1114, 708)],
        "Titelband": [(394, 55, 950, 160)],
        "Schliessen": [(1060, 88, 1132, 158)],
        "Reiter": [(283, 182, 427, 240), (441, 182, 585, 240), (600, 182, 743, 240), (758, 182, 902, 240), (917, 182, 1062, 240)],
        "Karte": [(x, y, x + 184, y + 193) for y in (265, 481) for x in (268, 476, 684, 892)],
        "Knopf": [(927, 625, 1041, 662)],
    }),
    "i3_inventar": ((1344, 756), {
        "Fenster": [(182, 115, 1160, 697)],
        "Titelband": [(387, 60, 957, 163)],
        "Schliessen": [(1112, 95, 1178, 162)],
        "Slot": [(x, y, x + 96, y + 96) for y in (206, 322, 438, 554) for x in (226, 342, 458, 574, 691)],
        "Detail": [(827, 190, 1133, 663)],
        "Vorschau": [(846, 210, 1113, 377)],
        "Wertzeile": [(846, y, 1113, y + 38) for y in (435, 481, 528)],
        "Knopf": [(848, 588, 995, 642), (1011, 588, 1113, 642)],
    }),
    "i4_karte": ((1344, 756), {
        "Titelband": [(375, 35, 975, 162)],
        "Schliessen": [(1226, 38, 1307, 117)],
        "Legende": [(22, 660, 408, 735)],
        "Gebiet": [(203, 552, 270, 620), (408, 535, 478, 605), (317, 400, 388, 470), (485, 340, 583, 443),
                   (622, 245, 692, 315), (795, 185, 865, 252), (1005, 225, 1075, 295), (932, 395, 1000, 462),
                   (1023, 538, 1093, 607)],
    }),
    "i5_ziele": ((1344, 756), {
        "Fenster": [(268, 110, 1077, 698)],
        "Titelband": [(408, 58, 936, 155)],
        "Schliessen": [(1027, 86, 1093, 155)],
        "Reiter": [(378, 175, 564, 228), (580, 177, 765, 228), (782, 177, 966, 228)],
        "Zeile": [(307, y, 1037, y + 73) for y in (247, 331, 415, 499, 582)],
        "Knopf": [(887, 593, 1020, 643)],
    }),
    "i6_einstellungen_a": ((1344, 756), {
        "Fenster": [(282, 100, 1062, 693)],
        "Titelband": [(410, 48, 935, 145)],
        "Schliessen": [(1012, 82, 1078, 148)],
        "Reiter": [(397, 168, 570, 222), (587, 172, 757, 222), (776, 172, 945, 222)],
        "Schalter": [(932, 252, 1009, 291), (933, 307, 1009, 346)],
        "Regler": [(655, 364, 1009, 398), (655, 418, 1009, 454), (655, 472, 1009, 508)],
        "Auswahl": [(655, 524, 1009, 566)],
        "Knopf": [(484, 657, 657, 718), (686, 657, 860, 718)],
    }),
    "i7_belohnung": ((1344, 756), {
        "Popup": [(368, 135, 975, 660)],
        "Titelband": [(450, 70, 895, 162)],
        "Schliessen": [(926, 100, 995, 168)],
        "Truhe": [(565, 215, 780, 410)],
        "Belohnung": [(433, 435, 578, 580), (598, 435, 745, 580), (768, 435, 915, 580)],
        "Knopf": [(550, 614, 793, 697)],
    }),
    "i8_handy": ((2000, 500), {
        "Stick": [(120, 100, 425, 405)],
        "Bossleiste": [(645, 37, 1348, 184)],
        "Waehrung": [(826, 190, 988, 242), (1012, 190, 1172, 242)],
        "Faehigkeit": [(1436, 176, 1544, 284), (1556, 139, 1640, 233), (1682, 163, 1788, 272)],
        "Angriff": [(1565, 262, 1782, 478)],
        "Minikarte": [(1788, 30, 1972, 210)],
        "Zahnrad": [(1923, 25, 1970, 72)],
    }),
}

# Farbproben: Bild -> [(Name, x, y, Sollfarbe)]
PROBEN = {
    "i2_shop": [("Koerper links", 248, 500, "2A3170"), ("Koerper Mitte", 464, 560, "2A3170")],
    "i3_inventar": [("Rahmen", 195, 500, "2A3170"), ("Rasterflaeche", 334, 250, "2A3170"), ("Detailkasten", 836, 480, "2A3170")],
    "i5_ziele": [("Koerper links", 280, 560, "2A3170"), ("Koerper oben", 320, 140, "2A3170")],
    "i6_einstellungen_a": [("Innenflaeche", 590, 270, "2A3170"), ("Rahmen", 291, 500, "2A3170")],
    "i7_belohnung": [("Popup links", 395, 400, "FFF3D6"), ("Popup rechts", 950, 400, "FFF3D6")],
}

# Konturproben: waagerechter Schnitt ueber die linke Aussenkante (Bild, x0, x1, y)
KANTEN = {
    "i2_shop": (222, 240, 500),
    "i3_inventar": (174, 190, 400),
    "i5_ziele": (260, 278, 560),
    "i6_einstellungen_a": (274, 292, 500),
    "i7_belohnung": (360, 378, 400),
}


def rgb(hexa):
    return np.array([int(hexa[i:i + 2], 16) for i in (0, 2, 4)], float)


def abstand(a, b):
    return float(np.linalg.norm(a - b))


def main():
    aus = Path(sys.argv[1])
    aus.mkdir(parents=True, exist_ok=True)
    blatt = []
    for kurz, (bezug, teile) in KAESTEN.items():
        bild = Image.open(EINGANG / f"spielzeug_mock_{kurz}.png").convert("RGB")
        a = np.asarray(bild, float)
        fx, fy = bild.width / bezug[0], bild.height / bezug[1]
        print(f"== {kurz} {bild.width}x{bild.height}")
        zeichne = bild.copy()
        d = ImageDraw.Draw(zeichne)
        for teil, kaesten in teile.items():
            b = [(x1 - x0) / bezug[0] * 100 for x0, _, x1, _ in kaesten]
            h = [(y1 - y0) / bezug[1] * 100 for _, y0, _, y1 in kaesten]
            x0, y0 = kaesten[0][0] / bezug[0] * 100, kaesten[0][1] / bezug[1] * 100
            print(f"  {teil:11s} n={len(kaesten)} erster bei x={x0:5.1f}% y={y0:5.1f}%"
                  f"  B={np.mean(b):5.1f}% H={np.mean(h):5.1f}% (min H {min(h):4.1f}%)")
            for k in kaesten:
                d.rectangle([k[0] * fx, k[1] * fy, k[2] * fx, k[3] * fy], outline=(255, 0, 255), width=3)
        for name, x, y, soll in PROBEN.get(kurz, []):
            c = np.median(a[y - 3:y + 4, x - 3:x + 4].reshape(-1, 3), axis=0)
            print(f"  Farbe {name}: #{int(c[0]):02X}{int(c[1]):02X}{int(c[2]):02X}"
                  f"  Soll #{soll}  Abstand {abstand(c, rgb(soll)):.0f}")
        if kurz in KANTEN:
            x0, x1, y = KANTEN[kurz]
            zeile = a[y, x0:x1]
            c = zeile[np.argmin(zeile.sum(axis=1))]
            print(f"  Kontur dunkelster Pixel #{int(c[0]):02X}{int(c[1]):02X}{int(c[2]):02X}"
                  f"  Abstand zu #141330 {abstand(c, rgb('141330')):.0f}")
        zeichne.save(aus / f"zerlegung_{kurz}.png")
        blatt.append((kurz, zeichne))

    breite = 1344
    hoehen = [round(z.height * breite / z.width) for _, z in blatt]
    ganz = Image.new("RGB", (breite * 2, sum(hoehen[::2]) + 10), (0, 0, 0))
    y = [0, 0]
    for i, ((_, z), h) in enumerate(zip(blatt, hoehen)):
        s = i % 2
        ganz.paste(z.resize((breite, h)), (s * breite, y[s]))
        y[s] += h
    ganz.save(aus / "zerlegung_blatt.png")
    print("Blatt:", aus / "zerlegung_blatt.png")


if __name__ == "__main__":
    main()
