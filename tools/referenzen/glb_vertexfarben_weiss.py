#!/usr/bin/env python3
"""Setzt in einer GLB alle Vertexfarben (COLOR_0) auf Weiss und schreibt eine neue Datei.

Warum: Roblox multipliziert MeshPart.Color mit den Vertexfarben. EnemyService setzt die
Farbe aus dem Hex im Teilnamen. Sind die Vertexfarben schon die gleiche Farbe, wird sie doppelt
abgedunkelt (gemessen am 24.12.2026 an LavaSlug: Gegner im Spiel fast schwarz).
Mit weissen Vertexfarben bestimmt allein der Hex im Namen die Farbe.

Aufruf: python3 -X utf8 tools/referenzen/glb_vertexfarben_weiss.py <eingabe.glb> <ausgabe.glb>
Die Eingabe wird nie veraendert. Die Ausgabe darf nicht gleich der Eingabe sein.
"""
import json
import os
import struct
import sys

KOMP = {5126: ("f", 4, 1.0), 5121: ("B", 1, 255), 5123: ("H", 2, 65535)}
ANZ = {"VEC3": 3, "VEC4": 4}


def lesen(pfad):
    d = open(pfad, "rb").read()
    if d[:4] != b"glTF":
        raise SystemExit("keine GLB: " + pfad)
    laenge = struct.unpack_from("<I", d, 8)[0]
    if laenge != len(d):
        raise SystemExit("GLB abgeschnitten (Kopf %d, Datei %d)" % (laenge, len(d)))
    o = 12
    js = None
    bin_off = None
    while o < len(d):
        n, t = struct.unpack_from("<II", d, o)
        if t == 0x4E4F534A:
            js = (o + 8, n)
        elif t == 0x004E4942:
            bin_off = o + 8
        o += 8 + n
    return bytearray(d), js, bin_off


def weiss(eingabe, ausgabe):
    if os.path.abspath(eingabe) == os.path.abspath(ausgabe):
        raise SystemExit("Ausgabe darf nicht die Eingabe sein")
    d, js, bin_off = lesen(eingabe)
    j = json.loads(bytes(d[js[0]: js[0] + js[1]]).decode("utf-8").rstrip(" \x00"))
    gesetzt = set()
    punkte = 0
    json_neu = False
    for m in j.get("meshes", []):
        for p in m.get("primitives", []):
            a = p.get("attributes", {}).get("COLOR_0")
            if a is None or a in gesetzt:
                continue
            gesetzt.add(a)
            acc = j["accessors"][a]
            fmt, gr, voll = KOMP[acc["componentType"]]
            n = ANZ[acc["type"]]
            bv = j["bufferViews"][acc["bufferView"]]
            start = bin_off + bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
            schritt = bv.get("byteStride") or gr * n
            for i in range(acc["count"]):
                for k in range(n):
                    struct.pack_into("<" + fmt, d, start + i * schritt + k * gr, voll)
                    punkte += 1
            for k in ("min", "max"):
                if k in acc:
                    acc[k] = [voll] * n
                    json_neu = True
    if json_neu:
        neu = json.dumps(j, separators=(",", ":")).encode("utf-8")
        # JSON-Block darf nicht laenger werden als vorher: mit Leerzeichen auffuellen
        if len(neu) > js[1]:
            raise SystemExit("JSON wuerde laenger, nicht unterstuetzt")
        neu = neu + b" " * (js[1] - len(neu))
        d[js[0]: js[0] + js[1]] = neu
    open(ausgabe, "wb").write(bytes(d))
    return len(gesetzt), punkte


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    acc, werte = weiss(sys.argv[1], sys.argv[2])
    print("COLOR_0-Accessoren auf Weiss: %d, Werte: %d -> %s" % (acc, werte, sys.argv[2]))
