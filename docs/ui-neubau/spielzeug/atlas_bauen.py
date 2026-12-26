"""Packt die 45 Symbole aus symbole_j/ in drei Atlanten (1024 x 1024, 4 x 4 Felder)
und schreibt die Lage jedes Symbols nach src/shared/config/ToySymbols.luau.
Alles lokal, nichts wird hochgeladen.

Aufruf im Repo-Stamm:
  python3 -X utf8 docs/ui-neubau/spielzeug/atlas_bauen.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

HIER = Path(__file__).parent
QUELLE = HIER / "symbole_j"
ZIEL = HIER / "atlas"
LUA = HIER.parents[2] / "src" / "shared" / "config" / "ToySymbols.luau"
NAVY = (20, 19, 48)
ZELLE = 256
RAND = 4

# Blatt 1 = alles fuer das HUD; so reicht fuer den ersten Bereich ein einziges Hochladen
BLAETTER = [
    "muenze rucksack wagen plus karte werkzeugkiste buch zahnrad "
    "geschenk saege krake stiefel magnet ziel schloss stern",
    "muenzstapel schwert gurt helm ruestung klee barren harz "
    "kran duene flasche schneeflocke amboss luftschiff anker hochhaus",
    "reaktor roboter drohne pokal krone kristall ton note leute haken kalender lupe herz",
]


def feld(name):
    bild = Image.open(QUELLE / f"{name}.png").convert("RGBA")
    bild = bild.resize((ZELLE - 2 * RAND, ZELLE - 2 * RAND), Image.LANCZOS)
    leer = Image.new("RGBA", (ZELLE, ZELLE), NAVY + (0,))
    leer.alpha_composite(bild, (RAND, RAND))
    # voll durchsichtige Punkte behalten Navy, sonst entsteht beim Verkleinern ein heller Saum
    a = np.array(leer)
    a[a[..., 3] == 0, :3] = NAVY
    return Image.fromarray(a, "RGBA")


def main():
    ZIEL.mkdir(exist_ok=True)
    zeilen = []
    for nr, namen in enumerate(BLAETTER, start=1):
        blatt = Image.new("RGBA", (4 * ZELLE, 4 * ZELLE), NAVY + (0,))
        for i, name in enumerate(namen.split()):
            x, y = (i % 4) * ZELLE, (i // 4) * ZELLE
            blatt.paste(feld(name), (x, y))
            zeilen.append(f"\t{name} = table.freeze({{ sheet = {nr}, x = {x}, y = {y} }}),")
        blatt.save(ZIEL / f"toy_atlas_{nr}.png", optimize=True)
        print(f"toy_atlas_{nr}.png {len(namen.split())} Symbole")
    text = (
        "--!strict\n"
        "-- Erzeugt von docs/ui-neubau/spielzeug/atlas_bauen.py: Lage jedes Symbols im Atlas.\n"
        "-- Die Asset-IDs der Blaetter stehen in AsphaltPbrAssets.ToyAtlas (leer = noch nicht hochgeladen).\n\n"
        f"local ToySymbols = {{\n{chr(10).join(sorted(zeilen))}\n}}\n\n"
        "return table.freeze(ToySymbols)\n"
    )
    LUA.write_text(text, encoding="utf-8", newline="\n")
    print(f"{len(zeilen)} Symbole nach {LUA.name}")


if __name__ == "__main__":
    main()
