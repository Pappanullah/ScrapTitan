"""Legt die durchsichtigen HUD-Bilder aus Figma lokal ueber ein echtes Spielfoto.

Aufruf im Repo-Stamm:
  python3 -X utf8 docs/ui-neubau/spielzeug/hud_auf_foto.py <pc.png> <breit.png> <handy.png>
"""
import sys
from pathlib import Path

from PIL import Image

FOTO = Path("docs/neubau-360/fotos/hud_szene_erkunden_sauber.jpg")
ZIEL = Path("docs/ui-neubau/spielzeug/figma")


def fuellen(foto, breite, hoehe):
    """Foto auf breite x hoehe bringen: proportional vergroessern, Mitte ausschneiden."""
    faktor = max(breite / foto.width, hoehe / foto.height)
    gross = foto.resize((round(foto.width * faktor), round(foto.height * faktor)), Image.LANCZOS)
    links = (gross.width - breite) // 2
    oben = (gross.height - hoehe) // 2
    return gross.crop((links, oben, links + breite, oben + hoehe))


def main():
    foto = Image.open(FOTO).convert("RGB")
    ZIEL.mkdir(parents=True, exist_ok=True)
    for quelle, name in zip(sys.argv[1:4], ("hud_pc", "hud_pc_breit", "hud_handy")):
        hud = Image.open(quelle)
        if hud.mode != "RGBA" or hud.getchannel("A").getextrema()[0] != 0:
            raise SystemExit(f"{quelle}: keine durchsichtige Flaeche ({hud.mode})")
        bild = fuellen(foto, hud.width, hud.height).convert("RGBA")
        bild.alpha_composite(hud)
        bild.convert("RGB").save(ZIEL / f"{name}.jpg", quality=92)
        print(name, bild.size)


if __name__ == "__main__":
    main()
