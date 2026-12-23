#!/usr/bin/env python3
"""Mini-Pruefskript fuer Bildordner (Stufe C: Heuristik, kein Beweis).

Aufruf:  python3 -X utf8 tools/referenzen/bild_pruefen.py <ordner> [--md datei.md] [--csv datei.csv]

Meldet je Bild: Aufloesung, Seitenverhaeltnis, Anteil fast einfarbiger Flaeche,
Randfarbe und ob der Hintergrund neutral ist, Text-Verdacht (grobe Kantendichte),
drei Hauptfarben (Hex) und Dubletten (genauer Hash und Aehnlichkeits-Hash).

Ehrlich: Text-Verdacht und Neutral-Urteil sind Heuristiken (Beweisstufe C). Sie
ersetzen das Ansehen des Bildes nicht. Der Text-Verdacht erkennt keine Buchstaben,
nur Bloecke mit vielen duennen Kanten bei wenigen Farben.
"""
import argparse
import colorsys
import hashlib
import math
import os
import sys

import numpy as np
from PIL import Image

ENDUNGEN = (".png", ".jpg", ".jpeg", ".webp")


def hexfarbe(rgb):
    return "%02X%02X%02X" % tuple(int(round(v)) for v in rgb)


def hauptfarben(a, n=3, mindestabstand=70):
    """Drei Hauptfarben aus einem verkleinerten Bild (16 Stufen je Kanal)."""
    flach = a.reshape(-1, 3)
    q = (flach // 16).astype(np.int32)
    schluessel = q[:, 0] * 256 + q[:, 1] * 16 + q[:, 2]
    werte, anzahl = np.unique(schluessel, return_counts=True)
    reihenfolge = np.argsort(-anzahl)
    gewaehlt = []
    for i in reihenfolge:
        maske = schluessel == werte[i]
        mittel = flach[maske].mean(axis=0)
        if all(np.linalg.norm(mittel - g) >= mindestabstand for g in gewaehlt):
            gewaehlt.append(mittel)
        if len(gewaehlt) == n:
            break
    while len(gewaehlt) < n:
        gewaehlt.append(gewaehlt[-1] if gewaehlt else np.zeros(3))
    return [hexfarbe(g) for g in gewaehlt]


def einfarbig_anteil(grau):
    """Anteil 8x8-Bloecke mit fast keiner Schwankung (Standardabweichung unter 4)."""
    h, w = grau.shape
    h8, w8 = h // 8 * 8, w // 8 * 8
    bl = grau[:h8, :w8].reshape(h8 // 8, 8, w8 // 8, 8).swapaxes(1, 2).reshape(-1, 64)
    return float((bl.std(axis=1) < 4).mean())


def rand_info(a):
    """Randstreifen (4 Prozent): mittlere Farbe, Streuung, Saettigung."""
    h, w, _ = a.shape
    b = max(2, int(min(h, w) * 0.04))
    rand = np.concatenate(
        [a[:b].reshape(-1, 3), a[-b:].reshape(-1, 3), a[:, :b].reshape(-1, 3), a[:, -b:].reshape(-1, 3)]
    )
    mittel = rand.mean(axis=0)
    streuung = float(rand.std(axis=0).mean())
    _, s, v = colorsys.rgb_to_hsv(*(mittel / 255.0))
    neutral = (s < 0.18) and streuung < 28
    return hexfarbe(mittel), streuung, s, neutral


def text_verdacht(grau, farben_q):
    """Grobe Heuristik: Anteil 32x32-Bloecke mit hoher Kantendichte und wenigen Farben."""
    gy, gx = np.gradient(grau.astype(np.float32))
    kante = (np.hypot(gx, gy) > 40).astype(np.float32)
    h, w = grau.shape
    h32, w32 = h // 32 * 32, w // 32 * 32
    kb = kante[:h32, :w32].reshape(h32 // 32, 32, w32 // 32, 32).swapaxes(1, 2).reshape(-1, 1024)
    fb = farben_q[:h32, :w32].reshape(h32 // 32, 32, w32 // 32, 32).swapaxes(1, 2).reshape(-1, 1024)
    dichte = kb.mean(axis=1)
    farbenzahl = np.array([len(np.unique(z)) for z in fb])
    verdacht = (dichte > 0.12) & (dichte < 0.45) & (farbenzahl <= 6)
    return float(verdacht.mean())


def ahash(grau_klein):
    m = grau_klein.mean()
    return "".join("1" if v > m else "0" for v in grau_klein.flatten())


def pruefe(pfad):
    im = Image.open(pfad).convert("RGB")
    w, h = im.size
    gross = np.asarray(im.resize((min(w, 512), max(1, int(h * min(w, 512) / w)))), dtype=np.uint8)
    grau = np.asarray(Image.fromarray(gross).convert("L"), dtype=np.float32)
    q = (gross // 64).astype(np.int32)
    farben_q = q[:, :, 0] * 16 + q[:, :, 1] * 4 + q[:, :, 2]
    rand_hex, rand_streu, rand_sat, neutral = rand_info(gross)
    klein = np.asarray(im.convert("L").resize((8, 8)), dtype=np.float32)
    g = math.gcd(w, h)
    return {
        "datei": os.path.basename(pfad),
        "breite": w,
        "hoehe": h,
        "verhaeltnis": "%d:%d" % (w // g, h // g),
        "quer": round(w / h, 3),
        "einfarbig": round(einfarbig_anteil(grau), 3),
        "rand": rand_hex,
        "rand_streuung": round(rand_streu, 1),
        "neutral": "ja" if neutral else "nein",
        "text_verdacht": round(text_verdacht(grau, farben_q), 3),
        "farben": hauptfarben(gross),
        "md5": hashlib.md5(open(pfad, "rb").read()).hexdigest(),
        "ahash": ahash(klein),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("ordner")
    ap.add_argument("--md")
    ap.add_argument("--csv")
    ap.add_argument("--nur", help="Textdatei mit Dateinamen (einer je Zeile)")
    arg = ap.parse_args()
    dateien = sorted(f for f in os.listdir(arg.ordner) if f.lower().endswith(ENDUNGEN))
    if arg.nur:
        erlaubt = set(l.strip() for l in open(arg.nur, encoding="utf-8") if l.strip())
        dateien = [f for f in dateien if f in erlaubt]
    zeilen = [pruefe(os.path.join(arg.ordner, f)) for f in dateien]
    md5 = {}
    for z in zeilen:
        md5.setdefault(z["md5"], []).append(z["datei"])
    dub = [v for v in md5.values() if len(v) > 1]
    aehnlich = []
    for i in range(len(zeilen)):
        for j in range(i + 1, len(zeilen)):
            d = sum(a != b for a, b in zip(zeilen[i]["ahash"], zeilen[j]["ahash"]))
            if d <= 3:
                aehnlich.append((zeilen[i]["datei"], zeilen[j]["datei"], d))
    kopf = "| Datei | Pixel | Verhaeltnis | Einfarbig | Rand | Neutral | Text-Verdacht (Stufe C) | Farben |\n|---|---|---|---|---|---|---|---|\n"
    tab = kopf + "".join(
        "| %s | %dx%d | %s | %.0f%% | %s | %s | %.0f%% | %s |\n"
        % (z["datei"], z["breite"], z["hoehe"], z["verhaeltnis"], z["einfarbig"] * 100, z["rand"], z["neutral"],
           z["text_verdacht"] * 100, " ".join(z["farben"]))
        for z in zeilen
    )
    zusatz = "\nDubletten (gleicher Hash): %s\nAehnlich (8x8-Hash, Abstand <= 3): %s\n" % (dub or "keine", aehnlich or "keine")
    zusatz += "Hinweis: Text-Verdacht und Neutral sind Heuristiken (Stufe C), kein Beweis.\n"
    if arg.md:
        with open(arg.md, "w", encoding="utf-8", newline="\r\n") as o:
            o.write(tab + zusatz)
    if arg.csv:
        with open(arg.csv, "w", encoding="utf-8", newline="") as o:
            o.write("datei;breite;hoehe;verhaeltnis;einfarbig;rand;neutral;text_verdacht;farben\n")
            for z in zeilen:
                o.write(";".join(str(x) for x in (z["datei"], z["breite"], z["hoehe"], z["verhaeltnis"], z["einfarbig"],
                                                  z["rand"], z["neutral"], z["text_verdacht"], " ".join(z["farben"]))) + "\n")
    if not arg.md and not arg.csv:
        sys.stdout.write(tab + zusatz)
    print("fertig: %d Bilder" % len(zeilen), file=sys.stderr)


if __name__ == "__main__":
    main()
