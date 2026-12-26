"""Legt die eigenen Symbole (symbole_j/, aus symbole_schneiden_j.py) in die durchsichtigen Figma-Bilder
und setzt HUD und Fenster auf ein echtes Spielfoto. Alles lokal, nichts wird
hochgeladen. Die Bilder liegen in figma/lokal/roh/ (aus Figma gerendert),
die Symbolplaetze in figma/plaetze.json.

Aufruf im Repo-Stamm:
  python3 -X utf8 docs/ui-neubau/spielzeug/symbole_auflegen.py
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HIER = Path(__file__).parent
FEIN = HIER / "symbole_j"
LOKAL = HIER / "figma" / "lokal"
ROH = LOKAL / "roh"
FOTO = HIER.parent.parent / "neubau-360" / "fotos" / "hud_szene_erkunden_sauber.jpg"

# Name -> (Groesse des Fotos, Bild-Pixel je Figma-Punkt)
HUD = {"hud_pc": ((1920, 1080), 1), "hud_pc_breit": ((1920, 477), 1), "hud_handy": ((1748, 804), 2)}
FENSTER = [
    "werkstatt", "karte", "aufgaben", "optionen_ton",
    "optionen_bild", "geschenk", "sammlung", "sieg",
]


# Rahmenbreite und -hoehe der Fenster in Figma-Punkten
MASS = {name: (808, 394) for name in FENSTER}
MASS["sieg"] = (468, 432)


def bild_mit_symbolen(name, plaetze, faktor):
    bild = Image.open(ROH / f"{name}.png").convert("RGBA")
    if name in MASS:  # manche Renderings sind kleiner als 2x (Groessengrenze)
        ziel = (MASS[name][0] * faktor, MASS[name][1] * faktor)
        if bild.size != ziel:
            bild = bild.resize(ziel, Image.LANCZOS)
    for rolle, x, y, breite, *winkel in plaetze:
        seite = round(breite * faktor * 1.07)  # 256er Feld hat rundum Luft
        symbol = Image.open(FEIN / f"{rolle}.png").convert("RGBA").resize((seite, seite), Image.LANCZOS)
        if winkel and winkel[0]:
            symbol = symbol.rotate(winkel[0], resample=Image.BICUBIC)
        mitte_x, mitte_y = (x + breite / 2) * faktor, (y + breite / 2) * faktor
        ebene = Image.new("RGBA", bild.size, (0, 0, 0, 0))
        ebene.paste(symbol, (round(mitte_x - seite / 2), round(mitte_y - seite / 2)))
        bild = Image.alpha_composite(bild, ebene)
    return bild


def hintergrund(groesse, abdunkeln=0.0):
    foto = Image.open(FOTO).convert("RGB")
    zoom = max(groesse[0] / foto.width, groesse[1] / foto.height)
    foto = foto.resize((round(foto.width * zoom), round(foto.height * zoom)), Image.LANCZOS)
    links, oben = (foto.width - groesse[0]) // 2, (foto.height - groesse[1]) // 2
    foto = foto.crop((links, oben, links + groesse[0], oben + groesse[1]))
    if abdunkeln:
        foto = Image.blend(foto, Image.new("RGB", groesse, (12, 12, 34)), abdunkeln)
    return foto.convert("RGBA")


def uebersicht(bilder, ziel, breite, spalten=2):
    klein = [(n, b.resize((breite, round(b.height * breite / b.width)), Image.LANCZOS)) for n, b in bilder]
    hoehe = klein[0][1].height
    blatt = Image.new("RGB", (spalten * breite + 8 * (spalten - 1), ((len(klein) + spalten - 1) // spalten) * (hoehe + 8)), (20, 19, 48))
    for i, (_, b) in enumerate(klein):
        blatt.paste(b, ((i % spalten) * (breite + 8), (i // spalten) * (hoehe + 8)))
    blatt.save(ziel, quality=92)
    print(ziel.name, blatt.size)


def main():
    plaetze = json.loads((HIER / "figma" / "plaetze.json").read_text(encoding="utf-8"))
    for name, (groesse, faktor) in HUD.items():
        ui = bild_mit_symbolen(name, plaetze[name], faktor)
        Image.alpha_composite(hintergrund(groesse), ui).convert("RGB").save(LOKAL / f"{name}.jpg", quality=92)
        print(f"{name}.jpg", groesse)
    pc, handy = [], []
    for name in FENSTER:
        ui = bild_mit_symbolen(name, plaetze[name], 2)
        for liste, groesse, zoom, zusatz in ((pc, (1920, 1080), 0.8, "pc"), (handy, (1748, 804), 1.0, "handy")):
            fenster = ui.resize((round(ui.width * zoom), round(ui.height * zoom)), Image.LANCZOS)
            flaeche = hintergrund(groesse, 0.45)
            flaeche.alpha_composite(fenster, ((groesse[0] - fenster.width) // 2, (groesse[1] - fenster.height) // 2))
            flaeche = flaeche.convert("RGB")
            flaeche.save(LOKAL / f"fenster_{name}_{zusatz}.jpg", quality=92)
            liste.append((name, flaeche))
    uebersicht(pc, LOKAL / "uebersicht_fenster_pc.jpg", 960)
    uebersicht(handy, LOKAL / "uebersicht_fenster_handy.jpg", 874)


if __name__ == "__main__":
    main()
