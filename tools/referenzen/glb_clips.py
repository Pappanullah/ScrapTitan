#!/usr/bin/env python3
"""Liest die Animations-Clips direkt aus einer Claude-Design-GLB (ohne Studio-Importer).

Aufruf:
  python3 -X utf8 tools/referenzen/glb_clips.py <GLB> --messen [--windup 1.1]
  python3 -X utf8 tools/referenzen/glb_clips.py <GLB> --luau <ausgabe.luau> [--fps 15]
  python3 -X utf8 tools/referenzen/glb_clips.py <GLB> --rig <ausgabe.luau> [--fps 10] [--clips idle,walk,attack,hit,death] [--clipopt death:30:trim]

--messen: je Clip Dauer, Kanaele, groesste Wegstrecke eines Teils (Studs), Schleifen-Naht
          (Unterschied Anfangs- und Endpose, nur fuer idle/walk sinnvoll) und eine SCHAETZUNG des
          Schlagmoments (Zeitpunkt der groessten Gelenkgeschwindigkeit nach 15 Prozent der Dauer).
          Mit --windup wird der Schlagmoment gegen den Auftakt aus EnemyConfig gehalten.
--luau:   schreibt eine Luau-Tabelle: Clips[name] = { duration, loop, parts = { [Teilname] = { t, p, r, s } } }
          p = Position (Vektor als 3 Zahlen), r = Quaternion (4 Zahlen xyzw), s = Skalierung (3 Zahlen),
          neu abgetastet mit --fps (Standard 15), Positionen relativ zum Elternknoten (wie in der GLB).
--rig:    Abspiel-Daten fuer das Spiel (src/shared/config/EnemyClips/<Id>.luau): rig = { [Teil] = { parent, pivot } },
          clips[name].parts[Teil] = { p, r } = Transform des Motor6D je Bild (Position und Quaternion RELATIV zur Ruhepose,
          bezogen auf das naechste Eltern-Teil mit Mesh; Knoten ohne Mesh werden eingerechnet). Skalierung entfaellt
          (Motor6D kann sie nicht). pivot = Knotenursprung relativ zur Teilmitte (Teil ruht im Knoten ohne Drehung).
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
        # groesster Sprung zwischen zwei Keyframes eines Teils (Studs und Grad, auf Kanaldaten der GLB, nicht abgetastet)
        sprung_p, sprung_w, sprung_t, sprung_n = 0.0, 0.0, 0.0, ""
        for teil, pf in kan.items():
            if "translation" in pf:
                zz, ww = pf["translation"]
                for k in range(1, len(zz)):
                    dd = math.dist(ww[k], ww[k - 1])
                    if dd > sprung_p:
                        sprung_p, sprung_t, sprung_n = dd, zz[k], teil
            if "rotation" in pf:
                zz, ww = pf["rotation"]
                for k in range(1, len(zz)):
                    dd = math.degrees(winkel(ww[k], ww[k - 1]))
                    if dd > sprung_w:
                        sprung_w = dd
        txt = "%.2f s" % bt
        if windup and name.startswith("attack"):
            txt += "  (Auftakt in EnemyConfig %.2f s, Abstand %+.2f s)" % (windup, bt - windup)
        print("%-9s %5.2fs %7d %8.2f  %6.2f / %6.1f   %s" % (name, dauer, sum(len(x) for x in kan.values()), weg, naht_p, naht_w, txt if name.startswith(("attack", "hit", "death")) else "-"))
        print("          groesster Sprung zwischen Keyframes: %.2f Stud (%s bei %.2f s), %.0f Grad -> %s" % (sprung_p, sprung_n.split("__")[1] if "__" in sprung_n else sprung_n, sprung_t, sprung_w, "UNSTETIG" if sprung_p > 1.0 else ("Drehteil (Zahnrad/Rotor)" if sprung_w > 120 else "stetig")))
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


def qmul(a, b):
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return (aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx,
            aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz)


def qrot(q, v):
    x, y, z, w = q
    t = (2 * (y * v[2] - z * v[1]), 2 * (z * v[0] - x * v[2]), 2 * (x * v[1] - y * v[0]))
    return (v[0] + w * t[0] + (y * t[2] - z * t[1]), v[1] + w * t[1] + (z * t[0] - x * t[2]), v[2] + w * t[2] + (x * t[1] - y * t[0]))


def tmul(a, b):
    """Transform (p, q) a * b"""
    pb = qrot(a[1], b[0])
    return ((a[0][0] + pb[0], a[0][1] + pb[1], a[0][2] + pb[2]), qmul(a[1], b[1]))


def tinv(a):
    qi = (-a[1][0], -a[1][1], -a[1][2], a[1][3])
    pi = qrot(qi, a[0])
    return ((-pi[0], -pi[1], -pi[2]), qi)


def rigluau(pfad, ziel, fps=10, auswahl=("idle", "walk", "attack", "hit", "death"), optionen=None):
    optionen = optionen or {"death": (10, True)}  # Standard: death mit 10 Bildern, Ausklingen und Sprung abgeschnitten
    d, j, bo = laden(pfad)
    cl, _ = clips(pfad)
    ns = j["nodes"]
    par = {}
    for i, n in enumerate(ns):
        for c in n.get("children", []):
            par[c] = i
    idx = {n.get("name"): i for i, n in enumerate(ns)}
    mesh = [i for i, n in enumerate(ns) if "mesh" in n]
    for i in mesh:
        n = ns[i]
        if "rotation" in n or "scale" in n:
            raise SystemExit("Ruhepose mit Drehung/Skalierung am Knoten " + n.get("name", "?") + ": nicht unterstuetzt")
        if len(j["meshes"][n["mesh"]]["primitives"]) != 1:
            raise SystemExit("Mesh mit mehreren Primitiven: " + n.get("name", "?"))
    meshnamen = {ns[i]["name"] for i in mesh}

    def lokal(i, kan, t):
        n = ns[i]
        p = tuple(n.get("translation", (0, 0, 0)))
        r = tuple(n.get("rotation", (0, 0, 0, 1)))
        pf = kan.get(n.get("name"), {})
        if "translation" in pf:
            p = probe(pf["translation"][0], pf["translation"][1], t, False)
        if "rotation" in pf:
            r = probe(pf["rotation"][0], pf["rotation"][1], t, True)
        return (p, r)

    def kette(i):
        """Knoten von i bis (ausschliesslich) zum naechsten Mesh-Vorfahren, von oben nach unten; und dessen Namen"""
        weg = [i]
        k = i
        while k in par:
            k = par[k]
            if k in mesh:
                return weg[::-1], ns[k]["name"]
            weg.append(k)
        return weg[::-1], ""

    def rel(i, kan, t):
        weg, _ = kette(i)
        r = ((0, 0, 0), (0, 0, 0, 1))
        for k in weg:
            r = tmul(r, lokal(k, kan, t))
        return r

    f = lambda x: ("%.3f" % x).rstrip("0").rstrip(".") if abs(x) >= 0.0005 else "0"
    out = ["--!strict", "-- Erzeugt von tools/referenzen/glb_clips.py --rig aus " + pfad.replace("\\", "/").split("/")[-1] + " (nicht von Hand aendern)",
           "-- rig[Teil] = { parent, pivot }; clips[Name] = { duration, loop, fps, frames, parts = { [Teil] = { p, r } } }",
           "-- p/r = Transform des Motor6D je Bild (Position xyz, Quaternion xyzw), konstant = ein Eintrag. Zeit = (i - 1) / fps.",
           "-- stylua: ignore start", "local rig = {"]
    for i in mesh:
        n = ns[i]
        a = j["accessors"][j["meshes"][n["mesh"]]["primitives"][0]["attributes"]["POSITION"]]
        c = [(a["min"][k] + a["max"][k]) / 2 for k in range(3)]
        _, elter = kette(i)
        out.append('	["%s"] = { parent = "%s", pivot = { %s, %s, %s } },' % (n["name"], elter, f(-c[0]), f(-c[1]), f(-c[2])))
    out.append("}")
    out.append("local clips = {")
    for name in auswahl:
        if name not in cl:
            continue
        dauer, kan = cl[name]
        cfps, trim = optionen.get(name, (fps, False))
        if trim and name not in LOOP_CLIPS:
            # Ausklingen abschneiden: letzte Zeit, zu der ein Teil mehr als 0,2 Stud/Bogenmass von der Endpose abweicht
            # (das langsame Nachwackeln danach ist unter 0,2 und faellt weg; der Clip haelt seine letzte Pose)
            ende = {i: rel(i, kan, dauer) for i in mesh}
            letzte = 0.0
            for k in range(int(dauer * 60) + 1):
                t = k / 60
                for i in mesh:
                    a_ = rel(i, kan, t)
                    dp = math.dist(a_[0], ende[i][0])
                    dq = winkel(a_[1], ende[i][1])
                    if dp > 0.2 or dq > 0.2:
                        letzte = t
                        break
            dauer = min(dauer, letzte + 1 / cfps)
            # Sprung abschneiden: springt ein Teil zwischen zwei Abtastungen (1/60 s) um mehr als 1,0 Stud, endet der Clip davor
            # (Claude Design setzt den Koerper im Tod-Clip auf den Boden, bevor er zerspringt; das Spiel zerspringt ihn selbst)
            vor = {i: rel(i, kan, 0)[0] for i in mesh}
            for k in range(1, int(dauer * 60) + 1):
                t = k / 60
                jetzt = {i: rel(i, kan, t)[0] for i in mesh}
                if any(math.dist(jetzt[i], vor[i]) > 1.0 for i in mesh):
                    dauer = max(2 / 60, (k - 1) / 60)
                    print("  Sprung in %s bei %.2f s: Clip endet davor" % (name, t))
                    break
                vor = jetzt
        fps_ = cfps
        frames = max(2, int(math.ceil(dauer * fps_)) + 1)
        out.append('\t["%s"] = {' % name)
        out.append("\t\tduration = %s, loop = %s, fps = %d, frames = %d," % (f(dauer), "true" if name in LOOP_CLIPS else "false", fps_, frames))
        out.append("		parts = {")
        for i in mesh:
            ruhe = rel(i, {}, 0)
            ps, rs = [], []
            for fr in range(frames):
                t = min(fr / fps_, dauer)
                tr = tmul(tinv(ruhe), rel(i, kan, t))
                ps.append(tr[0])
                n_ = math.sqrt(sum(x * x for x in tr[1])) or 1.0
                rs.append(tuple(x / n_ for x in tr[1]))
            sp = lambda l, ident: [] if all(max(abs(x - y) for x, y in zip(e, l[0])) < 0.0005 for e in l) and max(abs(x - y) for x, y in zip(l[0], ident)) < 0.0005 else (l[:1] if all(max(abs(x - y) for x, y in zip(e, l[0])) < 0.0005 for e in l) else l)
            pl = sp(ps, (0, 0, 0))
            rl = sp(rs, (0, 0, 0, 1))
            if not pl and not rl:
                continue  # Teil bleibt in Ruhe: kein Eintrag
            fl = lambda l: ",".join(f(x) for e in l for x in e)
            out.append('			["%s"] = { p = {%s}, r = {%s} },' % (ns[i]["name"], fl(pl), fl(rl)))
        out.append("		},")
        out.append("	},")
    out.append("}")
    out.append("-- stylua: ignore end")
    out.append("")
    out.append("return { rig = rig, clips = clips }")
    open(ziel, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    return len(mesh), sum(len(x) for x in out)


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or a[0] in ("-h", "--help"):
        raise SystemExit(__doc__)
    pfad = a[0]
    wind = float(a[a.index("--windup") + 1]) if "--windup" in a else None
    if "--messen" in a:
        messen(pfad, wind)
    if "--rig" in a:
        fps = int(a[a.index("--fps") + 1]) if "--fps" in a else 10
        auswahl = tuple(a[a.index("--clips") + 1].split(",")) if "--clips" in a else ("idle", "walk", "attack", "hit", "death")
        optionen = {}
        if "--clipopt" in a:
            # Form: death:30:trim,attack:15  (Name:Bilder je Sekunde[:trim])
            for e in a[a.index("--clipopt") + 1].split(","):
                tl = e.split(":")
                optionen[tl[0]] = (int(tl[1]), len(tl) > 2 and tl[2] == "trim")
        n, b = rigluau(pfad, a[a.index("--rig") + 1], fps, auswahl, optionen)
        print("Rig geschrieben: %d Teile, %d Zeichen -> %s" % (n, b, a[a.index("--rig") + 1]))
    if "--luau" in a:
        fps = int(a[a.index("--fps") + 1]) if "--fps" in a else 15
        n, b = luau(pfad, a[a.index("--luau") + 1], fps)
        print("Luau geschrieben: %d Clips, %d Zeichen -> %s" % (n, b, a[a.index("--luau") + 1]))
