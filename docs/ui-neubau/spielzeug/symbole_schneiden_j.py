"""Schneidet die Raster aus Paket J (3 x 3 auf Magenta) in 45 freigestellte
Symbole mit gleicher Navy-Kontur. Alles lokal.

Aufruf im Repo-Stamm:
  python3 -X utf8 docs/ui-neubau/spielzeug/symbole_schneiden_j.py [blatt.png]
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

HIER = Path(__file__).parent
EINGANG = HIER / "eingang"
ZIEL = HIER / "symbole_j"
NAVY = (20, 19, 48)
FELD = 512
PLATZ = 470  # Groesse samt Kontur im 512er Feld
KONTUR = 11

# nur diese Symbole sind selbst violett; bei allen anderen ist Pink ein Rest der Flaeche
VIOLETT = {"note", "kristall", "hochhaus"}

RASTER = {
    "j1_hud": "muenze muenzstapel rucksack wagen geschenk karte werkzeugkiste buch plus",
    "j2_werkstatt": "schwert gurt stiefel helm ruestung klee zahnrad barren harz",
    "j3_karte": "kran duene flasche schneeflocke amboss luftschiff anker hochhaus reaktor",
    "j4_gegner": "krake roboter drohne saege magnet pokal krone kristall schloss",
    "j5_menue": "ton note leute haken ziel kalender lupe stern herz",
}


def freistellen(rgb):
    """Deckkraft aus dem Abstand zur Magenta-Flaeche, mit Entfaerben am Rand."""
    ecke = np.median(rgb[:12, :12].reshape(-1, 3), axis=0)
    abstand = np.sqrt(((rgb - ecke) ** 2).sum(axis=2))
    deckung = np.clip((abstand - 55.0) / 75.0, 0.0, 1.0)
    # nur am Rand zur Flaeche durchsichtig: helles Violett im Inneren bleibt dicht
    nah = ndimage.binary_dilation(abstand < 55.0, iterations=max(3, rgb.shape[0] // 340))
    deckung = np.where(nah, deckung, 1.0)
    teil = (deckung > 0.02) & (deckung < 0.98)
    a = np.maximum(deckung[..., None], 0.05)
    entmischt = np.clip((rgb - (1.0 - a) * ecke) / a, 0, 255)
    farbe = np.where(teil[..., None], entmischt, rgb)
    # Restschimmer: am Rand darf Rot/Blau nicht gemeinsam ueber Gruen liegen
    rand = ndimage.minimum_filter(deckung, size=7) < 0.5
    ueber = np.clip(np.minimum(farbe[..., 0], farbe[..., 2]) - farbe[..., 1] - 40.0, 0, None)
    farbe[..., 0] = np.where(rand, farbe[..., 0] - ueber, farbe[..., 0])
    farbe[..., 2] = np.where(rand, farbe[..., 2] - ueber, farbe[..., 2])
    return farbe, deckung


def zellen(deckung):
    """Ordnet jede zusammenhaengende Flaeche der Rasterzelle ihres Schwerpunkts zu."""
    marken, anzahl = ndimage.label(deckung > 0.5)
    h, w = deckung.shape
    mindest = (h * w) // 20000
    groessen = ndimage.sum_labels(np.ones_like(marken), marken, range(1, anzahl + 1))
    mitten = ndimage.center_of_mass(np.ones_like(marken), marken, range(1, anzahl + 1))
    zuordnung = [[] for _ in range(9)]
    for nr, (groesse, (y, x)) in enumerate(zip(groessen, mitten), start=1):
        if groesse >= mindest:
            zuordnung[min(2, int(y * 3 / h)) * 3 + min(2, int(x * 3 / w))].append(nr)
    return marken, zuordnung


def symbol(name, farbe, deckung, marken, nummern):
    maske = np.isin(marken, nummern)
    ys, xs = np.nonzero(maske)
    oben, unten, links, rechts = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    rand = 6
    oben, links = max(0, oben - rand), max(0, links - rand)
    unten, rechts = min(deckung.shape[0], unten + rand), min(deckung.shape[1], rechts + rand)
    nah = ndimage.binary_dilation(maske[oben:unten, links:rechts], iterations=3)
    a = np.where(nah, deckung[oben:unten, links:rechts], 0.0)
    rgba = np.dstack([farbe[oben:unten, links:rechts], a * 255]).round().astype(np.uint8)
    bild = Image.fromarray(rgba, "RGBA")
    mass = (PLATZ - 2 * KONTUR) / max(bild.size)
    bild = bild.resize((round(bild.width * mass), round(bild.height * mass)), Image.LANCZOS)
    feld = Image.new("RGBA", (FELD, FELD), (0, 0, 0, 0))
    feld.paste(bild, ((FELD - bild.width) // 2, (FELD - bild.height) // 2))
    d = np.array(feld)
    # Magenta-Saum wegnehmen: Deckung um einen Punkt einziehen
    alpha = ndimage.minimum_filter(d[..., 3], size=3)
    d[..., 3] = alpha
    if name not in VIOLETT:
        r, g, b = (d[..., i].astype(int) for i in range(3))
        pink = (np.minimum(r, b) - g > 45) & (b > 90)
        d[..., :3][pink] = NAVY
    innen = alpha > 127
    weg = ndimage.distance_transform_edt(~innen)
    kontur = np.clip(KONTUR + 0.5 - weg, 0.0, 1.0)
    grund = np.zeros((FELD, FELD, 4), dtype=np.uint8)
    grund[..., :3] = NAVY
    grund[..., 3] = (kontur * 255).round().astype(np.uint8)
    return Image.alpha_composite(Image.fromarray(grund, "RGBA"), Image.fromarray(d, "RGBA"))


def blatt(namen, ziel):
    breite, zelle = 9, 200
    bild = Image.new("RGB", (breite * zelle, 5 * (zelle + 24)), (78, 89, 166))
    stift = ImageDraw.Draw(bild)
    schrift = ImageFont.load_default(size=18)
    for i, name in enumerate(namen):
        x, y = (i % breite) * zelle, (i // breite) * (zelle + 24)
        s = Image.open(ZIEL / f"{name}.png").resize((zelle, zelle), Image.LANCZOS)
        bild.paste(s, (x, y), s)
        stift.text((x + zelle // 2, y + zelle + 10), name, fill=(255, 255, 255), anchor="mm", font=schrift)
    bild.save(ziel)


def main():
    ZIEL.mkdir(exist_ok=True)
    alle = []
    for kurz, liste in RASTER.items():
        rgb = np.asarray(Image.open(EINGANG / f"spielzeug_symbole_{kurz}.jpg").convert("RGB"), dtype=np.float64)
        farbe, deckung = freistellen(rgb)
        marken, zuordnung = zellen(deckung)
        for name, nummern in zip(liste.split(), zuordnung):
            if not nummern:
                raise SystemExit(f"{kurz}: Zelle fuer {name} ist leer")
            symbol(name, farbe, deckung, marken, nummern).save(ZIEL / f"{name}.png")
            alle.append(name)
    print(len(alle), "Symbole in", ZIEL.name)
    if len(sys.argv) > 1:
        blatt(alle, Path(sys.argv[1]))


if __name__ == "__main__":
    main()
