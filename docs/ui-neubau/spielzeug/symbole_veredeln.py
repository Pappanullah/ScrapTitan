"""Mittelweg zwischen Gemini-Symbolen und eigener Zeichnung.

Aus den selbst erzeugten, geschnittenen Gemini-Symbolen (symbole/) werden
einheitliche Spielsymbole (symbole_fein/): Aufkleber weg, Ecken rund, eine
gleich dicke Navy-Kontur, gleiche Groesse, graue Metalle eingefaerbt.
Alles lokal. Aufruf im Repo-Stamm:
  python3 -X utf8 docs/ui-neubau/spielzeug/symbole_veredeln.py [kontaktblatt.png]
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HIER = Path(__file__).parent
QUELLE = HIER / "symbole"
ZIEL = HIER / "symbole_fein"
NAVY = np.array([20, 19, 48], float)

# Rolle -> (Quelldatei, Aufkleber (x, y, r) oder None, Verfahren, Zusatzwert)
# Verfahren: such (beste passende Nachbarstelle suchen), leute (zweite Figur aus der ersten), spiegel (Achse x), spiegel_y (Achse y), diag (Summe x+y), dreh (mx, my, grad),
# stempel (dx, dy[, unten abschneiden]), flaeche (mit der Umgebungsfarbe fuellen)
SYMBOLE = {
    "muenze": ("beute_01", (193, 70, 27), "dreh", (127, 127, 90)),
    "muenzstapel": ("beute_02", (186, 188, 27), "spiegel", 124),
    "ticket": ("beute_09", (178, 155, 30), "diag", 256),
    "kristall": ("beute_13", (192, 174, 27), "spiegel", 128),
    "geschenk_tuerkis": ("beute_14", None, None, None),
    "schwert": ("kampf_01", None, None, None),
    "schild": ("kampf_02", (179, 172, 30), "spiegel", 128),
    "feuer": ("kampf_05", (180, 182, 30), "spiegel", 125),
    "herz": ("kampf_03", (181, 174, 30), "spiegel", 127),
    "faust": ("kampf_06", (178, 174, 29), "spiegel", 124),
    "stern": ("kampf_10", (181, 174, 29), "spiegel", 127),
    "krone": ("kampf_11", (188, 172, 30), "spiegel", 128),
    "pokal": ("kampf_12", None, None, None),
    "schneeflocke": ("kampf_15", None, None, None),
    "wagen": ("menue_02", None, "korb", None),
    "rucksack": ("menue_03", (150, 100, 27), "stempel", (-46, 0)),
    "karte": ("menue_04", (197, 164, 25), "stempel", (0, -48)),
    "ziel": ("menue_05", (186, 73, 26), "spiegel", 127),
    "zahnrad": ("menue_06", None, None, None),
    "pfeil": ("menue_08", (72, 98, 28), "spiegel_y", 127),
    "plus": ("menue_11", (174, 98, 25), "spiegel", 128),
    "kreuz": ("menue_13", (184, 154, 25), "spiegel", 127),
    "haken": ("menue_14", (182, 126, 29), "such", None),
    "roboter": ("roboter_01", (185, 188, 25), "spiegel", 127),
    "drohne": ("roboter_09", (127, 126, 21), "flaeche", None),
    "stiefel": ("roboter_10", None, None, None),
    "magnet": ("roboter_13", (171, 186, 30), "such", None),
    "werkzeugkiste": ("roboter_15", (175, 136, 25), "spiegel", 128),
    "buch": ("sammlung_01", (165, 52, 25), "spiegel", 128),
    "palette": ("sammlung_03", (190, 188, 29), "dreh", (125, 135, 50)),
    "leute": ("sozial_01", None, "leute", None),
    "geschenk": ("sozial_04", None, None, None),
    "kalender": ("sozial_08", None, "kalender", None),
    "ton": ("sozial_11", (74, 164, 27), "spiegel_y", 128),
    "schloss": ("sozial_13", (180, 180, 25), "spiegel", 123),
    "lupe": ("sozial_15", (160, 118, 36), "spiegel", 105),
    "auge": ("sozial_16", (188, 92, 26), "spiegel", 128),
    "berg": ("welt_01", (161, 171, 31), "such", None),
    "baum": ("welt_05", (168, 142, 23), "stempel", (-44, 0)),
    "insel": ("welt_09", None, "insel", None),
    "hoehle": ("welt_10", (174, 76, 26), "spiegel", 128),
}
GRAU_EINFAERBEN = {"roboter", "drohne", "stiefel"}
# Stege und Spitzen, die vom Aufkleber uebrig bleiben, abschleifen (Radius in Pixeln)
SCHLEIFEN = {"magnet": 4, "haken": 4, "lupe": 4, "wagen": 3}
# Flaechen ausserhalb der eigentlichen Form wegschneiden (Vieleck im 256er Raster)
KAPPEN = {}


def laden(name):
    return np.asarray(Image.open(QUELLE / f"{name}.png").convert("RGBA"), float)


def vormultipliziert(a):
    b = a.copy()
    b[..., :3] *= b[..., 3:4] / 255.0
    return b


def zurueck(b):
    a = b.copy()
    alpha = np.maximum(a[..., 3:4], 1e-3)
    a[..., :3] = np.clip(a[..., :3] * 255.0 / alpha, 0, 255)
    return a


def kreis(x, y, r):
    yy, xx = np.mgrid[0:256, 0:256]
    return np.hypot(xx - x, yy - y) <= r


def aufkleber_weg(a, stelle, art, wert):
    if stelle is None:
        return a
    x, y, r = stelle
    weich = ndimage.gaussian_filter(kreis(x, y, r + 3).astype(float), 1.2)[..., None]
    v = vormultipliziert(a)
    yy, xx = np.mgrid[0:256, 0:256].astype(float)
    if art == "spiegel":
        qx, qy = 2 * wert - xx, yy
    elif art == "such":
        dx, dy = beste_stelle(v, x, y, r)
        qx, qy = xx + dx, yy + dy
    elif art == "stempel":
        qx, qy = xx + wert[0], yy + wert[1]
    elif art == "spiegel_y":
        qx, qy = xx, 2 * wert - yy
    elif art == "diag":
        qx, qy = wert - yy, wert - xx
    elif art == "dreh":
        mx, my, grad = wert
        w = np.radians(grad)
        qx = mx + (xx - mx) * np.cos(w) - (yy - my) * np.sin(w)
        qy = my + (xx - mx) * np.sin(w) + (yy - my) * np.cos(w)
    else:  # flaeche: mit der hellen Umgebungsfarbe fuellen
        maske = kreis(x, y, r + 3)
        ring = ndimage.binary_dilation(maske, iterations=6) & ~maske
        hell = ring & (a[..., 3] > 200) & (a[..., :3].mean(-1) > 100)
        neu = v.copy()
        neu[maske] = np.append(np.median(a[hell][:, :3], axis=0), 255)
        return zurueck(v * (1 - weich) + neu * weich)
    ersatz = np.stack(
        [ndimage.map_coordinates(v[..., k], [qy, qx], order=1, mode="constant") for k in range(4)],
        axis=-1,
    )
    if art in ("such", "diag", "spiegel", "dreh"):  # Helligkeit am Flickrand angleichen
        maske = kreis(x, y, r + 3)
        naht = v - ersatz
        naht[maske] = 0
        for _ in range(500):
            glatt = (np.roll(naht, 1, 0) + np.roll(naht, -1, 0) + np.roll(naht, 1, 1) + np.roll(naht, -1, 1)) / 4
            naht[maske] = glatt[maske]
        angeglichen = ersatz + naht
        ersatz = np.where((ersatz[..., 3:4] > 200), angeglichen, ersatz)
    if art == "stempel" and len(wert) == 3:
        ersatz[yy > wert[2]] = 0
    return zurueck(v * (1 - weich) + ersatz * weich)


def beste_stelle(v, x, y, r):
    """Verschiebung, deren Umgebung am besten zum Rand des Aufklebers passt."""
    ring = kreis(x, y, r + 14) & ~kreis(x, y, r + 3)
    innen = kreis(x, y, r + 3)
    ry, rx = np.nonzero(ring)
    iy, ix = np.nonzero(innen)
    soll = v[ry, rx]
    beste, wahl = 1e18, (0, 0)
    for dy in range(-90, 91):
        for dx in range(-90, 91):
            if dx * dx + dy * dy < (1.7 * r) ** 2:
                continue
            if not (0 <= ry.min() + dy and ry.max() + dy < 256 and 0 <= rx.min() + dx and rx.max() + dx < 256):
                continue
            # die Quelle darf den Aufkleber selbst nicht enthalten
            if (np.hypot(ix + dx - x, iy + dy - y) <= r + 1).any():
                continue
            kosten = np.mean((v[ry + dy, rx + dx] - soll) ** 2)
            if kosten < beste:
                beste, wahl = kosten, (dx, dy)
    return wahl


def kalender_flicken(a):
    """Die Kopfleiste ist waagrecht gleich: eine freie Spalte ueber den Aufkleber legen."""
    b = a.copy()
    b[52:96, 124:170] = a[52:96, 121:122]
    return b


def insel_flicken(a):
    """Aufkleber neben der Palme: oben durchsichtig, unten Sand."""
    b = a.copy()
    weg = kreis(140, 159, 21)
    yy, xx = np.mgrid[0:256, 0:256]
    sand = np.median(a[172:178, 160:180].reshape(-1, 4), axis=0)
    b[weg & (xx >= 131) & (yy < 166)] = 0
    b[weg & (xx >= 126) & (yy >= 166)] = sand
    b[weg & (xx >= 126) & (xx < 131) & (yy < 166)] = (20, 19, 48, 255)
    return b


def korb_flicken(a):
    """Schraube am Korb: Gitter um eine Masche versetzt, Aussenkante neu gezogen."""
    b = aufkleber_weg(a, (198, 142, 22), "stempel", (-28, -1))
    aussen = Image.new("L", (256, 256), 0)
    ImageDraw.Draw(aussen).polygon([(214, 90), (256, 90), (256, 172), (196, 172), (199, 150)], fill=255)
    b[..., 3][np.asarray(aussen) > 0] = 0
    bild = Image.fromarray(np.clip(b, 0, 255).astype(np.uint8), "RGBA")
    stift = ImageDraw.Draw(bild)
    for farbton, breite in (((20, 19, 48, 255), 14), ((92, 160, 226, 255), 8)):
        stift.line([(210, 95), (197, 148), (170, 150)], fill=farbton, width=breite, joint="curve")
    return np.asarray(bild, float).copy()


FLICKEN = {"kalender": kalender_flicken, "insel": insel_flicken, "korb": korb_flicken}


def zweite_figur(a):
    """Zwei Personen: die blaue Figur noch einmal, orange, kleiner, dahinter."""
    rgb = a[..., :3]
    blau = (rgb[..., 2] > rgb[..., 0] + 40) & (a[..., 3] > 128)
    blau = ndimage.binary_opening(blau, iterations=2)
    stueck, n = ndimage.label(blau)
    groesse = ndimage.sum(np.ones(blau.shape), stueck, range(1, n + 1))
    gross = [i + 1 for i, g in enumerate(groesse) if g > 600]
    form = ndimage.binary_fill_holes(ndimage.binary_dilation(np.isin(stueck, gross), iterations=5)) & (a[..., 3] > 0) & ~(rgb[..., 0] > rgb[..., 2] + 40)
    figur = a.copy()
    figur[..., 3] = np.where(form, a[..., 3], 0)
    vorn = Image.fromarray(figur.astype(np.uint8), "RGBA")
    vorn = vorn.crop(vorn.getchannel("A").getbbox())
    o = np.asarray(vorn, float).copy()
    hell = o[..., :3].mean(-1)
    bunt = hell > 70
    lum = o[..., 0] * 0.3 + o[..., 1] * 0.59 + o[..., 2] * 0.11
    orange = np.clip(np.dstack([lum * 1.75, lum * 0.82, lum * 0.38]), 0, 255)
    o[..., :3] = np.where(bunt[..., None], orange, o[..., :3])
    hinten = Image.fromarray(o.astype(np.uint8), "RGBA")
    hinten = hinten.resize((round(hinten.width * 0.86), round(hinten.height * 0.86)), Image.LANCZOS)
    w = round(hinten.width * 0.62) + vorn.width
    bild = Image.new("RGBA", (w, max(vorn.height, hinten.height) + 6), (0, 0, 0, 0))
    bild.alpha_composite(hinten, (w - hinten.width, 0))
    rand = Image.new("RGBA", bild.size, (0, 0, 0, 0))
    schatten = Image.new("L", bild.size, 0)
    schatten.paste(vorn.getchannel("A"), (0, bild.height - vorn.height))
    weit = ndimage.binary_dilation(np.asarray(schatten) > 128, iterations=6)
    rand_a = np.asarray(rand).copy()
    rand_a[weit] = (20, 19, 48, 255)
    bild.alpha_composite(Image.fromarray(rand_a, "RGBA"))
    bild.alpha_composite(vorn, (0, bild.height - vorn.height))
    bild.thumbnail((240, 240), Image.LANCZOS)
    leinwand = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    leinwand.alpha_composite(bild, ((256 - bild.width) // 2, (256 - bild.height) // 2))
    return np.asarray(leinwand, float).copy()


def farbe(a, grau):
    rgb = a[..., :3] / 255.0
    lum = rgb @ np.array([0.299, 0.587, 0.114])
    if grau:
        satt = (rgb.max(-1) - rgb.min(-1)) / np.maximum(rgb.max(-1), 1e-3)
        maske = np.clip((0.32 - satt) / 0.16, 0, 1) * np.clip((lum - 0.22) / 0.15, 0, 1) * np.clip((0.97 - lum) / 0.08, 0, 1)
        ton = np.clip(lum[..., None] * np.array([0.80, 0.97, 1.38]), 0, 1)
        rgb = rgb + (ton - rgb) * (maske * 0.8)[..., None]
    mitte = (rgb @ np.array([0.299, 0.587, 0.114]))[..., None]
    rgb = np.clip(mitte + (rgb - mitte) * 1.12, 0, 1)
    b = a.copy()
    b[..., :3] = rgb * 255
    return b


def rund_und_kontur(a, rand_px=4, platz=238, schleif=0):
    """Silhouette glaetten, auf gleiche Groesse bringen, gleich dicke Kontur legen."""
    bild = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")
    alpha = np.asarray(bild.getchannel("A"))
    stueck, n = ndimage.label(alpha > 128)
    if n:  # Kruemel unter 80 Pixeln weg
        groesse = ndimage.sum(np.ones_like(alpha), stueck, range(1, n + 1))
        weg = np.isin(stueck, [i + 1 for i, g in enumerate(groesse) if g < 80])
        arr = np.array(bild)
        arr[..., 3][weg] = 0
        bild = Image.fromarray(arr, "RGBA")
    bild = bild.crop(bild.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox())
    s = 4
    faktor = (platz - 2 * rand_px) * s / max(bild.size)
    gross = bild.resize((round(bild.width * faktor), round(bild.height * faktor)), Image.LANCZOS)
    flaeche = Image.new("RGBA", (256 * s, 256 * s), (0, 0, 0, 0))
    flaeche.paste(gross, ((256 * s - gross.width) // 2, (256 * s - gross.height) // 2))
    g = np.asarray(flaeche, float)
    form = ndimage.gaussian_filter(g[..., 3] / 255.0, 2.2 * s) > 0.5
    if schleif:  # Oeffnen: erst abtragen, dann wieder auftragen
        kern = ndimage.distance_transform_edt(form) > schleif * s
        form = form & (ndimage.distance_transform_edt(~kern) <= schleif * s)
    abstand = ndimage.distance_transform_edt(~form)
    aussen = np.clip(rand_px * s - abstand + 0.5, 0, 1)
    innen = np.clip(ndimage.gaussian_filter(form.astype(float), 0.6 * s), 0, 1)
    deck = (g[..., 3] / 255.0) * innen
    rgb = NAVY + (g[..., :3] - NAVY) * deck[..., None]
    out = np.dstack([rgb, aussen * 255]).astype(np.uint8)
    return Image.fromarray(out, "RGBA").resize((256, 256), Image.LANCZOS)


def main():
    ZIEL.mkdir(exist_ok=True)
    paare = []
    for rolle, (quelle, stelle, art, wert) in SYMBOLE.items():
        roh = laden(quelle)
        if art == "leute":
            ohne = zweite_figur(roh)
        elif art in FLICKEN:
            ohne = FLICKEN[art](roh)
        else:
            ohne = aufkleber_weg(roh, stelle, art, wert)
        sauber = farbe(ohne, rolle in GRAU_EINFAERBEN)
        if rolle in KAPPEN:
            maske = Image.new("L", (256, 256), 0)
            ImageDraw.Draw(maske).polygon(KAPPEN[rolle], fill=255)
            sauber[..., 3][np.asarray(maske) > 0] = 0
        fein = rund_und_kontur(sauber, schleif=SCHLEIFEN.get(rolle, 0))
        fein.save(ZIEL / f"{rolle}.png")
        paare.append((rolle, Image.fromarray(roh.astype(np.uint8), "RGBA"), fein))
    print(len(paare), "Symbole in", ZIEL)
    if len(sys.argv) > 1:
        spalten = 5
        blatt = Image.new("RGB", (spalten * 420, ((len(paare) + spalten - 1) // spalten) * 224), (91, 103, 172))
        d = ImageDraw.Draw(blatt)
        for i, (rolle, alt, neu) in enumerate(paare):
            x, y = (i % spalten) * 420, (i // spalten) * 224
            for j, im in enumerate((alt, neu)):
                klein = im.resize((200, 200), Image.LANCZOS)
                blatt.paste(klein, (x + 6 + j * 206, y), klein)
            d.text((x + 10, y + 206), f"{rolle}: vorher / nachher", fill=(255, 255, 255))
            d.rectangle([x, y, x + 419, y + 223], outline=(20, 19, 48), width=2)
        blatt.save(sys.argv[1])
        print("Blatt:", sys.argv[1], blatt.size)


if __name__ == "__main__":
    main()
