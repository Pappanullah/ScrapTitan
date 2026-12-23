#!/usr/bin/env python3
"""Ergaenzt sechs Claude-Design-Pakete um die Grossansichten REF_BOSS_301 und 302.

Aufruf:  python3 -X utf8 tools/referenzen/pakete_gross.py

Die Bilder 301 und 302 (864 x 1152) zeigen je drei Gegner gross, links vorne, rechts Seite.
Sie haben etwa 2,5-mal so viele echte Pixel in der Hoehe je Gegner (344 gegen etwa 132 Pixel) wie die Ausschnitte aus den Modellboegen.
Das Skript schneidet je Gegner zwei Bilder (`<Id>_gross_vorne.jpg`, `<Id>_gross_seite.jpg`) in den
Paketordner und ergaenzt PROMPT.md (Rollen ref_07 und ref_08) und ANLEITUNG.md. Mehrfaches Ausfuehren
aendert nichts mehr. Reihenfolge: erst pakete_bauen.py, dann dieses Skript (pakete_bauen ueberschreibt PROMPT.md).
"""
import os

import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ROH = os.path.join(ROOT, "docs", "ui-neubau", "04_ergebnisse", "roh", "musterspiel")
PAKETE = os.path.join(ROOT, "docs", "neubau-360", "modelle", "claude_design", "pakete")

# Bild -> Reihen von oben nach unten: (Zone, Id)
ZUORDNUNG = {
    "REF_BOSS_301_Gegner_Grossansicht_Satz_1.png": [("01_Wueste", "SpringJumper"), ("01_Wueste", "ClockMender"), ("02_SaeureMoor", "AcidSpitter")],
    "REF_BOSS_302_Gegner_Grossansicht_Satz_2.png": [("04_LavaSchmiede", "LavaSlug"), ("04_LavaSchmiede", "SparkSwarm"), ("02_SaeureMoor", "ToxicBloom")],
}
MARKE = "ref_07_large_front"


def zuschneiden(zelle):
    """Schneidet den Hintergrund ab (Abweichung von der Randfarbe) und laesst 4 Prozent Rand."""
    a = np.asarray(zelle.convert("RGB"), dtype=np.int16)
    rand = np.concatenate([a[:3].reshape(-1, 3), a[-3:].reshape(-1, 3), a[:, :3].reshape(-1, 3), a[:, -3:].reshape(-1, 3)])
    hg = np.median(rand, axis=0)
    maske = np.abs(a - hg).sum(axis=2) > 60
    ys, xs = np.where(maske)
    if len(ys) == 0:
        return zelle
    pad = int(0.04 * max(zelle.size))
    x0, x1 = max(0, xs.min() - pad), min(zelle.size[0], xs.max() + pad)
    y0, y1 = max(0, ys.min() - pad), min(zelle.size[1], ys.max() + pad)
    return zelle.crop((x0, y0, x1, y1))


def main():
    for datei, reihen in ZUORDNUNG.items():
        bild = Image.open(os.path.join(ROH, datei)).convert("RGB")
        b, h = bild.size
        zh, zb = h // len(reihen), b // 2
        for i, (zone, eid) in enumerate(reihen):
            ordner = os.path.join(PAKETE, zone, eid)
            for j, name in enumerate(("vorne", "seite")):
                zelle = bild.crop((j * zb, i * zh, (j + 1) * zb, (i + 1) * zh))
                ausschnitt = zuschneiden(zelle)
                ziel = os.path.join(ordner, "%s_gross_%s.jpg" % (eid, name))
                vorher = os.path.exists(ziel)
                ausschnitt.save(ziel, quality=92)
                print("%s %s: %dx%d, %d KB%s" % (eid, name, ausschnitt.size[0], ausschnitt.size[1], os.path.getsize(ziel) // 1024, " (ersetzt)" if vorher else " (neu)"))
            ergaenze_texte(ordner, eid)


def ergaenze_texte(ordner, eid):
    p = os.path.join(ordner, "PROMPT.md")
    s = open(p, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in s else "\n"
    if MARKE not in s:
        zusatz = (
            "ADDITIONAL REFERENCE (larger, same model): ref_07_large_front = %s_gross_vorne.jpg, ref_08_large_side = %s_gross_seite.jpg. "
            "They show the same creature at about 2.5 times the native pixel height of ref_03 and ref_04; use them for panel lines, rivets, eyes, mouth and colour areas. "
            "If a detail differs between the large views and the sheet crops, the large views win. Ignore the floor shadow and any smoke or sparks."
        ) % (eid, eid)
        s = s.rstrip("\r\n") + nl + nl + zusatz + nl
        open(p, "w", encoding="utf-8", newline="").write(s)
    a = os.path.join(ordner, "ANLEITUNG.md")
    t = open(a, encoding="utf-8", newline="").read()
    if "_gross_vorne.jpg" not in t:
        alt = "haenge diese vier Bilder aus diesem Ordner an, genau in dieser Reihenfolge: "
        neu = "haenge diese sechs Bilder aus diesem Ordner an, genau in dieser Reihenfolge: `%s_gross_vorne.jpg`, `%s_gross_seite.jpg`, " % (eid, eid)
        if alt in t:
            t = t.replace(alt, neu)
            open(a, "w", encoding="utf-8", newline="").write(t)
        else:
            print("WARNUNG: Satz in ANLEITUNG.md nicht gefunden:", a)


if __name__ == "__main__":
    main()
