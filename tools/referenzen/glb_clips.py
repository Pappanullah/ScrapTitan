#!/usr/bin/env python3
"""Liest die Animations-Clips direkt aus einer Claude-Design-GLB (ohne Studio-Importer).

Aufruf:
  python3 -X utf8 tools/referenzen/glb_clips.py <GLB> --messen [--windup 1.1]
  python3 -X utf8 tools/referenzen/glb_clips.py <GLB> --luau <ausgabe.luau> [--fps 15]

--messen: je Clip Dauer, Kanaele, groesste Wegstrecke eines Teils (Studs), Schleifen-Naht
          (Unterschied Anfangs- und Endpose, nur fuer idle/walk sinnvoll) und eine SCHAETZUNG des
          Schlagmoments (Zeitpunkt der groessten Gelenkgeschwindigkeit nach 15 Prozent der Dauer).
          Mit --windup wird der Schlagmoment gegen den Auftakt aus EnemyConfig gehalten.
--luau:   schreibt eine Luau-Tabelle: Clips[name] = { duration, loop, parts = { [Teilname] = { t, p, r, s } } }
          p = Position (Vektor als 3 Zahlen), r = Quaternion (4 Zahlen xyzw), s = Skalierung (3 Zahlen),
          neu abgetastet mit --fps (Standard 15), Positionen relativ zum Elternknoten (wie in der GLB).
Die GLB wird nie veraendert.
"""
import json
import math
import struct
import sys

LOOP_CLIPS = ("idle", "walk")


def laden(pfad):
    d = open(pfad, "rb").read()
    if d[:4] != b"glTF" or struct.unpack_from("<I", d, 8)[0] != len(d):
        raise SystemExit("keine vollstaendige GLB: " + pfad)
    jl = struct.unpack_from("<I", d, 12)[0]
    j = json.loads(d[20:20 + jl].decode("utf-8").rstrip(" \x00"))
    return d, j, 20 + jl + 8


def lies(d, j, bo, idx):
    a = j["accessors"][idx]
    bv = j["bufferViews"][a["bufferView"]]
    n = {"SCALAR": 1, "VEC3": 3, "VEC4": 4}[a["type"]]
    start = bo + bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    return [struct.unpack_from("<" + "f" * n, d, start + i * 4 * n) for i in range(a["count"])]


def lerp(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def slerp(a, b, t):
    dot = sum(x * y for x, y in zip(a, b))
    if dot < 0:
        b = tuple(-x for x in b)
        dot = -dot
    if dot > 0.9995:
        r = lerp(a, b, t)
    else:
        th = math.acos(dot)
        s = math.sin(th)
        r = tuple((math.sin((1 - t) * th) * x + math.sin(t * th) * y) / s for x, y in zip(a, b))
    n = math.sqrt(sum(x * x for x in r)) or 1.0
    return tuple(x / n for x in r)


def probe(zeiten, werte, t, rot):
    if t <= zeiten[0]:
        return werte[0]
    if t >= zeiten[-1]:
        return werte[-1]
    lo, hi = 0, len(zeiten) - 1
    while hi - lo > 1:
        m = (lo + hi) // 2
        if zeiten[m] <= t:
            lo = m
        else:
            hi = m
    f = (t - zeiten[lo]) / (zeiten[hi] - zeiten[lo])
    return slerp(werte[lo], werte[hi], f) if rot else lerp(werte[lo], werte[hi], f)


def clips(pfad):
    d, j, bo = laden(pfad)
    nodes = j["nodes"]
    res = {}
    for a in j.get("animations", []):
        kan = {}
        dauer = 0.0
        for c in a["channels"]:
            s = a["samplers"][c["sampler"]]
            z = [x[0] for x in lies(d, j, bo, s["input"])]
            w = lies(d, j, bo, s["output"])
            dauer = max(dauer, z[-1])
            name = nodes[c["target"]["node"]].get("name", "node%d" % c["target"]["node"])
            kan.setdefault(name, {})[c["target"]["path"]] = (z, w)
        res[a["name"]] = (dauer, kan)
    ruhe = {n.get("name"): n for n in nodes}
    return res, ruhe


def pose(kan, ruhe, t):
    """Pose aller Teile zum Zeitpunkt t: {name: (p, r, s)}"""
    out = {}
    for name, pf in kan.items():
        n = ruhe.get(name, {})
        p = tuple(n.get("translation", (0, 0, 0)))
        r = tuple(n.get("rotation", (0, 0, 0, 1)))
        s = tuple(n.get("scale", (1, 1, 1)))
        if "translation" in pf:
            p = probe(pf["translation"][0], pf["translation"][1], t, False)
        if "rotation" in pf:
            r = probe(pf["rotation"][0], pf["rotation"][1], t, True)
        if "scale" in pf:
            s = probe(pf["scale"][0], pf["scale"][1], t, False)
        out[name] = (p, r, s)
    return out


def winkel(r1, r2):
    dot = abs(sum(x * y for x, y in zip(r1, r2)))
    return 2 * math.acos(min(1.0, dot))


def messen(pfad, windup=None):
    cl, ruhe = clips(pfad)
    print("%-9s %6s %7s %9s %12s  %s" % ("Clip", "Dauer", "Kanaele", "Weg(max)", "Naht(Stud/Grad)", "Schlagmoment (Schaetzung)"))
    for name, (dauer, kan) in cl.items():
        schritt = 1 / 30
        n = max(2, int(dauer / schritt))
        poses = [pose(kan, ruhe, i * schritt) for i in range(n + 1)]
        p0 = poses[0]
        weg = 0.0
        for ps in poses:
            for k, v in ps.items():
                weg = max(weg, math.dist(v[0], p0[k][0]))
        pe = pose(kan, ruhe, dauer)
        naht_p = max(math.dist(pe[k][0], p0[k][0]) for k in p0)
        naht_w = max(math.degrees(winkel(pe[k][1], p0[k][1])) for k in p0)
        # Gelenkgeschwindigkeit: Summe der Drehaenderung aller Teile je Schritt
        v = []
        for i in range(1, len(poses)):
            v.append(sum(winkel(poses[i][k][1], poses[i - 1][k][1]) for k in poses[i]))
        best, bt = 0.0, 0.0
        for i, x in enumerate(v):
            t = (i + 1) * schritt
            if t >= 0.15 * dauer and x > best:
                best, bt = x, t
        txt = "%.2f s" % bt
        if windup and name.startswith("attack"):
            txt += "  (Auftakt in EnemyConfig %.2f s, Abstand %+.2f s)" % (windup, bt - windup)
        print("%-9s %5.2fs %7d %8.2f  %6.2f / %6.1f   %s" % (name, dauer, sum(len(x) for x in kan.values()), weg, naht_p, naht_w, txt if name.startswith(("attack", "hit", "death")) else "-"))
        if name in LOOP_CLIPS:
            print("          Schleife: Naht %.2f Stud und %.1f Grad -> %s" % (naht_p, naht_w, "sauber" if naht_p < 0.05 and naht_w < 3 else "SPRUNG beim Neustart"))


def luau(pfad, ziel, fps=15):
    cl, ruhe = clips(pfad)
    r = lambda x: (("%.4f" % x).rstrip("0").rstrip(".") if "." in ("%.4f" % x) else "%.4f" % x).replace("-0", "0") if abs(x) < 0.00005 else (("%.4f" % x).rstrip("0").rstrip(".") if "." in ("%.4f" % x) else "%.4f" % x)
    z = ["--!strict", "-- Erzeugt von tools/referenzen/glb_clips.py aus " + pfad.replace("\\", "/").split("/")[-1] + " (nicht von Hand aendern)",
         "-- Clips[name] = { duration, loop, fps, parts = { [Teil] = { p = {x,y,z,...}, r = {x,y,z,w,...}, s = {x,y,z,...} } } }",
         "-- Jede Liste hat frames Eintraege (Zeit = (i - 1) / fps) oder genau EINEN, wenn der Kanal konstant ist. Positionen relativ zum Elternteil.", "local Clips = {"]
    for name, (dauer, kan) in cl.items():
        frames = max(2, int(math.ceil(dauer * fps)) + 1)
        z.append("\t[\"%s\"] = {" % name)
        z.append("\t\tduration = %s, loop = %s, fps = %d, frames = %d," % (r(dauer), "true" if name in LOOP_CLIPS else "false", fps, frames))
        z.append("\t\tparts = {")
        for teil, pf in kan.items():
            nd = ruhe.get(teil, {})
            zeilen = {"p": [], "r": [], "s": []}
            roh = {"p": [], "r": [], "s": []}
            for i in range(frames):
                t = min(i / fps, dauer)
                ps = pose({teil: pf}, ruhe, t)[teil]
                roh["p"].append([r(x) for x in ps[0]])
                roh["r"].append([r(x) for x in ps[1]])
                roh["s"].append([r(x) for x in ps[2]])
            for k in zeilen:
                # konstanter Kanal: nur ein Eintrag (Leser nimmt dann immer Eintrag 1)
                liste = roh[k][:1] if all(e == roh[k][0] for e in roh[k]) else roh[k]
                zeilen[k] = [x for e in liste for x in e]
            z.append("\t\t\t[\"%s\"] = { p = {%s}, r = {%s}, s = {%s} }," % (teil, ",".join(zeilen["p"]), ",".join(zeilen["r"]), ",".join(zeilen["s"])))
        z.append("\t\t},")
        z.append("\t},")
    z.append("}")
    z.append("")
    z.append("return Clips")
    open(ziel, "w", encoding="utf-8", newline="\n").write("\n".join(z) + "\n")
    return len(cl), sum(len(x) for x in z)


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or a[0] in ("-h", "--help"):
        raise SystemExit(__doc__)
    pfad = a[0]
    wind = float(a[a.index("--windup") + 1]) if "--windup" in a else None
    if "--messen" in a:
        messen(pfad, wind)
    if "--luau" in a:
        fps = int(a[a.index("--fps") + 1]) if "--fps" in a else 15
        n, b = luau(pfad, a[a.index("--luau") + 1], fps)
        print("Luau geschrieben: %d Clips, %d Zeichen -> %s" % (n, b, a[a.index("--luau") + 1]))
