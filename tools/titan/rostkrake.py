"""Titan "Rostkrake": Schrott-Krake, rund 34 Studs hoch und 40 breit.

Aufruf:
  blender --background --factory-startup --python rostkrake.py -- <bildordner> [--export <fbx-ordner>]

Format wie titan_mk1.py: Koordinaten sind Roblox-Koordinaten (Y oben, Vorderseite +Z, 1 = 1 Stud),
ein FBX je Modul ("TitanV2_<Modul>.fbx"), je Farbe ein Mesh "TitanV2_<Modul>__<farbe>".
Module = BreakGroup-Ids bzw. feste Teile: KrakeBody, KrakeHead, KrakeCore, KrakeArm1A..KrakeArm8B.
"""

import math
import random
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

ARGS = sys.argv[sys.argv.index("--") + 1 :]
OUT = ARGS[0]
EXPORT = ARGS[ARGS.index("--export") + 1] if "--export" in ARGS else None
MAX_TRIS = 19000  # Roblox erlaubt 20.000 Dreiecke je MeshPart

# Farbschluessel = Mesh-Suffix (nur Buchstaben, TitanVisuals liest "__(%a+)")
COLORS = {
    "rost": "F2741F",
    "rostdunkel": "C04C1F",
    "gelb": "FFCC1C",
    "dark": "26304E",
    "stahl": "8F9AAF",
    "weiss": "F2EEE0",
    "glow": "FFD63C",
}

X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))
MODULES = {}  # Modul -> Farbe -> [(verts, faces, smooth)]
CURRENT = ["KrakeBody"]
rng = random.Random(7)

# Feinheit der runden Teile: 1.0 = volle Eckenzahl, kleiner = guenstiger fuers Handy
DETAIL = 0.68


def fewer(count, least):
    """Eckenzahl verringern, ohne unter die Form zu fallen."""
    return max(min(count, least), round(count * DETAIL))


def module(name):
    CURRENT[0] = name


def to_b(v):
    return Vector((v[0], -v[2], v[1]))


def emit(color, bm, bevel=0.0, smooth=False):
    """BMesh in Roblox-Koordinaten fasen und dem aktuellen Modul zuschlagen."""
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bevel > 0:
        edges = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(34)]
        if edges:
            bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=1, profile=0.5, affect="EDGES", clamp_overlap=True)
    bm.verts.ensure_lookup_table()
    bm.verts.index_update()
    verts = [to_b(v.co) for v in bm.verts]
    faces = [[v.index for v in f.verts] for f in bm.faces]
    MODULES.setdefault(CURRENT[0], {}).setdefault(color, []).append((verts, faces, smooth))
    bm.free()


def basis(axis, hint=None):
    """Drehmatrix, deren lokale y-Achse entlang axis zeigt."""
    y = Vector(axis).normalized()
    h = Vector(hint) if hint else (Z if abs(y.z) < 0.9 else X)
    x = y.cross(h).normalized()
    z = x.cross(y).normalized()
    return Matrix((x, y, z)).transposed()


def box(color, size, pos, rot=None, bevel=0.18):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(pos) @ (rot or Matrix.Identity(3)).to_4x4(), verts=bm.verts)
    emit(color, bm, min(bevel, min(size) * 0.3))


def rz(deg):
    return Matrix.Rotation(math.radians(deg), 3, "Z")


def ry(deg):
    return Matrix.Rotation(math.radians(deg), 3, "Y")


def frustum(color, a, b, r0, r1, sides=14, bevel=0.15, smooth=True):
    a, b = Vector(a), Vector(b)
    d = b - a
    soft = smooth and sides >= 10
    sides = fewer(sides, 6)
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=sides, radius1=r0, radius2=r1, depth=d.length)
    # create_cone liegt entlang lokal z
    m = basis(d) @ Matrix.Rotation(math.radians(-90), 3, "X")
    bmesh.ops.transform(bm, matrix=Matrix.Translation((a + b) / 2) @ m.to_4x4(), verts=bm.verts)
    emit(color, bm, min(bevel, min(r0, max(r1, 0.05)) * 0.35, d.length * 0.25), soft)


def disc(color, pos, normal, r, thick, sides=16, bevel=0.14):
    n = Vector(normal).normalized()
    frustum(color, Vector(pos) - n * thick / 2, Vector(pos) + n * thick / 2, r, r, sides, bevel)


def ball(color, pos, r, scale=(1, 1, 1), rot=None, seg=16, rings=10):
    if seg < 30:
        seg, rings = fewer(seg, 8), fewer(rings, 5)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=r)
    bmesh.ops.scale(bm, vec=scale, verts=bm.verts)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(pos) @ (rot or Matrix.Identity(3)).to_4x4(), verts=bm.verts)
    emit(color, bm, 0, True)


def torus(color, pos, normal, major, minor, seg=20, mseg=6, stretch=1.0, hint=None):
    seg, mseg = fewer(seg, 7), fewer(mseg, 3)
    m = basis(normal, hint)
    bm = bmesh.new()
    grid = []
    for i in range(seg):
        a = math.tau * i / seg
        row = []
        for j in range(mseg):
            b = math.tau * j / mseg
            rr = major + minor * math.cos(b)
            local = Vector((math.cos(a) * rr * stretch, minor * math.sin(b), math.sin(a) * rr))
            row.append(bm.verts.new(Vector(pos) + m @ local))
        grid.append(row)
    for i in range(seg):
        for j in range(mseg):
            bm.faces.new((grid[i][j], grid[(i + 1) % seg][j], grid[(i + 1) % seg][(j + 1) % mseg], grid[i][(j + 1) % mseg]))
    emit(color, bm, 0, True)


def rivet(pos, normal, r=0.24, color="stahl"):
    """Flache Halbkuppel, billig: 6 Ecken unten, 6 oben, Spitze."""
    n = fewer(6, 4)
    m = basis(normal)
    bm = bmesh.new()
    rows = []
    for h, f in ((-0.1, 1.0), (0.55, 0.72)):
        rows.append([bm.verts.new(Vector(pos) + m @ Vector((math.cos(math.tau * i / n) * r * f, h * r, math.sin(math.tau * i / n) * r * f))) for i in range(n)])
    top = bm.verts.new(Vector(pos) + m @ Vector((0, r * 0.82, 0)))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((rows[0][i], rows[0][j], rows[1][j], rows[1][i]))
        bm.faces.new((rows[1][i], rows[1][j], top))
    bm.faces.new(rows[0])
    emit(color, bm)


def tube(color, pts, radius, sides=8):
    """Rohr entlang einer Punktfolge."""
    sides = fewer(sides, 6)
    pts = [Vector(p) for p in pts]
    bm = bmesh.new()
    rows = []
    ref = None
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        if ref is None:
            ref = t.orthogonal().normalized()
        ref = (ref - t * ref.dot(t)).normalized()
        other = t.cross(ref)
        rows.append([bm.verts.new(p + (ref * math.cos(math.tau * k / sides) + other * math.sin(math.tau * k / sides)) * radius) for k in range(sides)])
    for a, b in zip(rows, rows[1:]):
        for k in range(sides):
            bm.faces.new((a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]))
    bm.faces.new(rows[0])
    bm.faces.new(rows[-1])
    emit(color, bm, 0, True)


def chain(pts, link=0.62, color="stahl"):
    """Kettenglieder entlang einer Punktfolge, abwechselnd um 90 Grad gedreht."""
    pts = [Vector(p) for p in pts]
    step = link * 1.3
    dist, i = 0.0, 0
    for a, b in zip(pts, pts[1:]):
        seg = b - a
        length = seg.length
        t = seg.normalized()
        while dist <= length:
            p = a + t * dist
            side = t.orthogonal().normalized()
            if i % 2:
                side = t.cross(side).normalized()
            # Ring liegt in der Ebene (t, quer), Normale = side
            torus(color, p, side, link * 0.72, link * 0.2, seg=8, mseg=4)
            dist += step
            i += 1
        dist -= length


# --------------------------------------------------------------------------- Kopf

HEAD_C = Vector((0, 21.6, -0.6))
HEAD_R = Vector((10.2, 10.0, 9.6))


def on_head(lat, lon, lift=0.0):
    """Punkt und Normale auf der Kopf-Kuppel. lon 0 = vorne, 90 = +x."""
    la, lo = math.radians(lat), math.radians(lon)
    d = Vector((math.cos(la) * math.sin(lo), math.sin(la), math.cos(la) * math.cos(lo)))
    p = Vector((d.x * HEAD_R.x, d.y * HEAD_R.y, d.z * HEAD_R.z))
    n = Vector((d.x / HEAD_R.x, d.y / HEAD_R.y, d.z / HEAD_R.z)).normalized()
    return HEAD_C + p + n * lift, n


def plate(color, lat0, lat1, lon0, lon1, lift=0.12, thick=0.55, rivets=True, bevel=0.2):
    """Gebogenes Schiffsblech auf der Kuppel."""
    bm = bmesh.new()
    nu = max(2, int(abs(lon1 - lon0) / 13))
    nv = max(2, int(abs(lat1 - lat0) / 13))
    layers = []
    for h in (lift, lift + thick):
        layers.append([[bm.verts.new(on_head(lat0 + (lat1 - lat0) * j / nv, lon0 + (lon1 - lon0) * i / nu, h)[0]) for i in range(nu + 1)] for j in range(nv + 1)])
    lo, hi = layers
    for j in range(nv):
        for i in range(nu):
            bm.faces.new((hi[j][i], hi[j][i + 1], hi[j + 1][i + 1], hi[j + 1][i]))
            bm.faces.new((lo[j][i], lo[j + 1][i], lo[j + 1][i + 1], lo[j][i + 1]))
    for i in range(nu):
        bm.faces.new((lo[0][i], lo[0][i + 1], hi[0][i + 1], hi[0][i]))
        bm.faces.new((lo[nv][i + 1], lo[nv][i], hi[nv][i], hi[nv][i + 1]))
    for j in range(nv):
        bm.faces.new((lo[j + 1][0], lo[j][0], hi[j][0], hi[j + 1][0]))
        bm.faces.new((lo[j][nu], lo[j + 1][nu], hi[j + 1][nu], hi[j][nu]))
    emit(color, bm, bevel)
    if rivets:
        dl = min(4.5, abs(lat1 - lat0) * 0.2)
        dn = min(6.0, abs(lon1 - lon0) * 0.18)
        for la in (lat0 + dl, lat1 - dl):
            for lo_ in (lon0 + dn, lon1 - dn):
                rivet(*on_head(la, lo_, lift + thick), r=0.3)


def eye_zone(lat, lon):
    return -26 < lat < 27 and abs(((lon + 180) % 360) - 180) < 52


def build_head():
    module("KrakeHead")
    # dunkle Grundkugel: die Fugen zwischen den Blechen sind der Umriss
    ball("dark", HEAD_C, 1.0, scale=HEAD_R, seg=40, rings=24)
    bands = [(-52, -28, 11, 6), (-24.5, 1, 10, 0), (4, 29, 10, 18), (32.5, 52, 8, 4), (55.5, 72, 6, 30)]
    for bi, (a, b, count, off) in enumerate(bands):
        for i in range(count):
            lo0 = off + i * 360 / count + 1.6
            lo1 = off + (i + 1) * 360 / count - 1.6
            mid = (lo0 + lo1) / 2
            if eye_zone((a + b) / 2, mid):
                continue
            color = "rostdunkel" if (i + bi) % 3 == 0 else "rost"
            if (bi, i) in ((1, 4), (3, 6), (2, 6), (3, 2)):
                color = "gelb"
            plate(color, a, b, lo0, lo1, lift=0.05 + (0.18 if (i + bi) % 2 else 0.0))
            # Flicken: aufgenietetes Zusatzblech
            if (i * 3 + bi) % 5 == 2 and color != "gelb":
                la0, ln0 = a + 5, lo0 + 7
                plate("stahl" if i % 2 else "gelb", la0, la0 + (b - a) * 0.45, ln0, ln0 + (lo1 - lo0) * 0.42, lift=0.68, thick=0.24, rivets=False, bevel=0.08)
                for la in (la0 + 1.6, la0 + (b - a) * 0.45 - 1.6):
                    rivet(*on_head(la, ln0 + 2.0, 0.92), r=0.18, color="dark")
    # Kappe und Mittelnaht
    plate("gelb", 75, 89, -180, 180, lift=0.1, thick=0.6, rivets=False)
    for i in range(8):
        rivet(*on_head(79, i * 45 + 20, 0.7), r=0.32)
    # Stirnblech ueber den Augen
    plate("rost", 30, 50, -28, -1.2, lift=0.35, thick=0.6)
    plate("rost", 30, 50, 1.2, 28, lift=0.35, thick=0.6)
    for lat in range(33, 75, 7):
        box("stahl", (0.5, 0.5, 0.9), on_head(lat, 0, 0.95)[0], rot=basis(on_head(lat, 0)[1], Y), bevel=0.14)

    # Gesichtsmaske hinter den Augen
    for lo0, lo1 in ((-50, -26), (-24.6, -1.2), (1.2, 24.6), (26, 50)):
        inner = abs(lo0 + lo1) < 40
        plate("rost" if inner else "rostdunkel", -24.5, 1, lo0, lo1, lift=0.0, thick=0.45, rivets=not inner)
        plate("rost" if inner else "rostdunkel", 3, 29, lo0, lo1, lift=0.0, thick=0.45, rivets=not inner)
    # gelber Nasensteg
    for lat in (-20, -11, -2, 7, 16, 25):
        p, n = on_head(lat, 0, 0.75)
        box("gelb", (1.5, 1.45, 0.6), p, rot=basis(Y - n * n.y, n) @ Matrix.Rotation(math.radians(90), 3, "X"), bevel=0.22)
        rivet(p + n * 0.34, n, r=0.26, color="dark")

    # Augen
    for s in (-1, 1):
        centre = Vector((4.35 * s, 21.2, 7.0))
        look = Vector((0.16 * s, -0.08, 1)).normalized()
        m = basis(look, Y)
        side, up = X - look * look.x, Y - look * look.y
        side.normalize()
        up.normalize()
        torus("dark", centre + look * 1.7, look, 3.55, 0.75, seg=32, mseg=8)
        torus("gelb", centre + look * 2.35, look, 3.55, 0.36, seg=32, mseg=6)
        for k in range(10):
            a = math.tau * k / 10 + 0.3
            rivet(centre + look * 2.66 + side * math.cos(a) * 3.55 + up * math.sin(a) * 3.55, look, r=0.24, color="dark")
        ball("weiss", centre, 3.3, seg=28, rings=18)
        front = centre + look * 3.25
        disc("dark", front - side * 0.25 * s - up * 0.25, look, 1.85, 0.3, sides=24, bevel=0.1)
        torus("glow", front - side * 0.25 * s - up * 0.25 + look * 0.16, look, 1.12, 0.3, seg=28, mseg=6)
        ball("dark", front - side * 0.25 * s - up * 0.25 + look * 0.12, 0.85, scale=(1, 0.4, 1), rot=m)
        ball("weiss", front + side * 0.35 - up * 0.0 + up * 0.35 + look * 0.45, 0.45, scale=(1, 0.5, 1), rot=m)
        ball("weiss", front - side * 0.75 - up * 0.8 + look * 0.4, 0.22, scale=(1, 0.5, 1), rot=m)
        # schraeges Lid: entschlossen, aber freundlich
        tilt = rz(15 * s)
        box("rostdunkel", (7.4, 1.5, 2.4), centre + Vector((0, 3.05, 2.6)), rot=tilt, bevel=0.45)
        box("dark", (7.5, 0.42, 2.5), centre + Vector((0, 2.22, 2.62)), rot=tilt, bevel=0.14)
        box("gelb", (5.6, 0.5, 0.6), centre + Vector((0, 3.55, 3.75)), rot=tilt, bevel=0.16)
        for dx in (-2.9, 0.0, 2.9):
            rivet(centre + Vector((0, 2.85, 3.82)) + tilt @ Vector((dx, 0, 0)), Z, r=0.26)
        # Wange
        for k in range(3):
            p, n = on_head(-31, s * (20 + k * 9), 0.62)
            box("dark", (0.45, 2.0, 0.3), p, rot=basis(Y - n * n.y, n) @ rz(-14 * s), bevel=0.1)

    # Seiten: grosse Zahnraeder ("Ohren")
    for s in (-1, 1):
        p, n = on_head(3, 94 * s, 0.9)
        disc("dark", p, n, 3.5, 0.7, sides=28)
        disc("gelb", p + n * 0.45, n, 2.9, 0.8, sides=28, bevel=0.18)
        m = basis(n, Y)
        for k in range(12):
            a = math.tau * k / 12
            v = m @ Vector((math.cos(a), 0, math.sin(a)))
            box("gelb", (0.95, 0.75, 0.95), p + n * 0.45 + v * 3.15, rot=basis(n, v), bevel=0.18)
        disc("dark", p + n * 0.95, n, 1.9, 0.3, sides=24)
        for k in range(6):
            a = math.tau * k / 6 + 0.2
            v = m @ Vector((math.cos(a), 0, math.sin(a)))
            box("stahl", (0.42, 0.36, 1.7), p + n * 1.15 + v * 0.95, rot=basis(n, v), bevel=0.1)
        ball("rost", p + n * 1.2, 0.75, scale=(1, 0.7, 1), rot=m)
        # Rohr vom Zahnrad nach hinten-unten
        tube("stahl", [on_head(la, lo * s, 1.05)[0] for la, lo in ((-10, 100), (-22, 112), (-30, 128), (-34, 146), (-33, 164))], 0.55)
        for la, lo in ((-22, 112), (-34, 146), (-33, 164)):
            q, nn = on_head(la, lo * s, 0.9)
            box("dark", (1.6, 0.7, 1.6), q, rot=basis(nn, Y), bevel=0.2)

    # Hinten: Bullauge mit Luke, Leiter, Schornsteine
    p, n = on_head(5, 180, 0.8)
    disc("dark", p, n, 3.6, 0.8, sides=28)
    torus("gelb", p + n * 0.5, n, 2.9, 0.55, seg=32, mseg=8)
    disc("dark", p + n * 0.4, n, 2.45, 0.3, sides=28)
    ball("stahl", p + n * 0.4, 2.2, scale=(1, 0.22, 1), rot=basis(n, Y), seg=24)
    for k in range(10):
        a = math.tau * k / 10
        v = basis(n, Y) @ Vector((math.cos(a), 0, math.sin(a)))
        rivet(p + n * 1.05 + v * 2.9, n, r=0.3, color="dark")
    box("rost", (0.55, 0.45, 3.9), p + n * 0.95, rot=basis(n, X), bevel=0.14)
    box("rost", (0.55, 0.45, 3.9), p + n * 0.95, rot=basis(n, Y), bevel=0.14)
    for x in (-1.0, 1.0):
        pts = []
        for lat in (-46, -36, -26, -17):
            q = on_head(lat, 180, 1.35)[0]
            pts.append(q + Vector((x, 0, 0)))
        tube("gelb", pts, 0.24, sides=6)
    for lat in (-44, -37, -30, -23):
        q = on_head(lat, 180, 1.35)[0]
        tube("gelb", [q + Vector((-1.0, 0, 0)), q + Vector((1.0, 0, 0))], 0.2, sides=6)
        for x in (-1.0, 1.0):  # Abstandshalter: die Leiter haengt sichtbar am Blech
            tube("dark", [on_head(lat, 180, 0.2)[0] + Vector((x, 0, 0)), q + Vector((x, 0, 0))], 0.2, sides=6)
    for s in (-1, 1):
        base = on_head(40, 180 - 38 * s, -0.4)[0]
        axis = Vector((0.22 * s, 1, -0.38)).normalized()
        top = base + axis * 6.4
        disc("dark", base + axis * 1.1, axis, 1.9, 0.8)
        frustum("rostdunkel", base, top, 1.45, 1.15, sides=18)
        for f in (0.45, 0.72):
            disc("gelb", base.lerp(top, f), axis, 1.45 - 0.2 * f + 0.14, 0.55, sides=18)
        torus("dark", top, axis, 1.2, 0.34, seg=18)
        disc("stahl", base.lerp(top, 0.24), axis, 1.55, 0.3, sides=18)

    # Oben: Ventilrad und Periskop-Antenne
    frustum("stahl", (0, 30.9, -0.6), (0, 32.7, -0.6), 0.75, 0.6)
    disc("dark", (0, 31.6, -0.6), Y, 1.6, 0.55)
    torus("rost", (0, 32.9, -0.6), Y, 2.3, 0.36, seg=26, mseg=7)
    for k in range(3):
        box("rost", (4.6, 0.3, 0.45), (0, 32.9, -0.6), rot=ry(k * 60), bevel=0.1)
    ball("gelb", (0, 33.05, -0.6), 0.6)
    tube("stahl", [(-3.6, 29.6, 2.0), (-3.9, 32.6, 2.0), (-3.9, 33.2, 2.3), (-3.9, 33.2, 3.0)], 0.32)
    disc("gelb", (-3.9, 33.2, 3.2), Z, 0.7, 0.8)
    ball("glow", (-3.9, 33.2, 3.62), 0.42, scale=(1, 1, 0.5))
    tube("dark", [(3.8, 29.5, 0.5), (4.6, 33.2, 0.2)], 0.14, sides=6)
    ball("glow", (4.6, 33.4, 0.2), 0.45)


# --------------------------------------------------------------------------- Koerper

CORE_POS = Vector((0, 8.6, 9.1))


def polar(deg, r, y):
    a = math.radians(deg)
    return Vector((math.sin(a) * r, y, math.cos(a) * r))


ARM_ANGLES = [47, 85, 123, 161, -161, -123, -85, -47]


def build_body():
    module("KrakeBody")
    # tragende Saeule bis zum Boden: auch ohne Arme schwebt nichts
    frustum("dark", (0, 0.0, 0), (0, 13.4, 0), 6.9, 6.3, sides=24, bevel=0.3)
    frustum("rostdunkel", (0, 0.0, 0), (0, 1.5, 0), 8.3, 7.6, sides=16, bevel=0.35, smooth=False)
    torus("dark", (0, 1.6, 0), Y, 7.2, 0.4, seg=32)
    for i in range(16):
        rivet(polar(i * 22.5 + 11, 8.0, 0.85), polar(i * 22.5 + 11, 1, 0.2), r=0.3)
    # Halskragen unter dem Kopf, Warnstreifen
    frustum("dark", (0, 11.4, -0.4), (0, 13.6, -0.5), 7.9, 8.7, sides=32, bevel=0.3)
    for i in range(32):
        a = i * 11.25
        box("gelb" if i % 2 else "dark", (1.72, 1.35, 0.45), polar(a, 8.5, 12.45), rot=ry(a) @ Matrix.Rotation(math.radians(19), 3, "X"), bevel=0.1)
    torus("rost", (0, 13.75, -0.5), Y, 8.3, 0.6, seg=48, mseg=8)
    torus("stahl", (0, 11.35, -0.4), Y, 7.7, 0.36, seg=48)

    # Rumpfbleche zwischen den Armen
    for i, a in enumerate((66, 104, 142, 180, -142, -104, -66)):
        rot = ry(a) @ Matrix.Rotation(math.radians(-7), 3, "X")
        centre = polar(a, 7.05, 6.2)

        def at(x, y, z):
            return centre + rot @ Vector((x, y, z))

        color = "rost" if i % 2 == 0 else "rostdunkel"
        box(color, (4.5, 8.4, 0.85), centre, rot=rot, bevel=0.35)
        for x in (-1.75, 1.75):
            for y in (-3.6, -1.2, 1.2, 3.6):
                rivet(at(x, y, 0.42), rot @ Z, r=0.24)
        box("dark", (4.55, 0.35, 0.2), at(0, -2.4, 0.42), rot=rot, bevel=0.08)
        if i % 2 == 0:
            torus("gelb", at(0, 0.8, 0.55), rot @ Z, 1.25, 0.34, seg=22)
            ball("dark", at(0, 0.8, 0.35), 1.15, scale=(1, 1, 0.35), rot=rot)
            ball("weiss", at(-0.35, 1.2, 0.75), 0.2)
        else:
            for k in range(4):
                box("dark", (2.6, 0.38, 0.35), at(0, -0.6 + k * 0.85, 0.5), rot=rot, bevel=0.1)
            box("gelb", (3.0, 0.55, 0.4), at(0, 3.0, 0.5), rot=rot, bevel=0.12)

    # Armfassungen
    for a in ARM_ANGLES:
        root = polar(a, ARM_PATH_ROOT[0], ARM_PATH_ROOT[1])
        axis = (polar(a, ARM_PATH_CTRL[0], ARM_PATH_CTRL[1]) - root).normalized()
        frustum("stahl", root - axis * 2.6, root - axis * 0.2, 3.0, 2.85, sides=20, bevel=0.25)
        disc("gelb", root - axis * 0.35, axis, 3.2, 0.65, sides=20, bevel=0.2)
        side = axis.cross(Y).normalized()
        up = side.cross(axis).normalized()
        for k in range(8):
            t = math.tau * k / 8
            rivet(root - axis * 1.4 + (up * math.cos(t) + side * math.sin(t)) * 2.95, up * math.cos(t) + side * math.sin(t), r=0.26, color="dark")
        frustum("dark", polar(a, 5.6, 5.0), root - axis * 1.6, 0.8, 0.8, sides=10)

    # Maul mit Schrott-Zaehnen, darin sitzt der Kern
    mouth = Vector((0, CORE_POS.y, 6.9))
    disc("dark", mouth, Z, 3.7, 1.4, sides=28, bevel=0.3)
    torus("rost", mouth + Z * 0.9, Z, 3.45, 0.72, seg=36, mseg=8)
    torus("dark", mouth + Z * 1.4, Z, 2.8, 0.34, seg=32)
    for k in range(10):
        a = math.tau * k / 10 + 0.31
        v = Vector((math.cos(a), math.sin(a), 0))
        frustum("weiss", mouth + v * 2.85 + Z * 1.4, mouth + v * 1.95 + Z * 2.5, 0.5, 0.06, sides=6, bevel=0.06, smooth=False)
        rivet(mouth + v * 3.5 + Z * 1.55, Z, r=0.3, color="gelb")
    # Trittblech unter dem Maul
    box("stahl", (5.0, 1.0, 2.2), (0, 3.6, 7.2), bevel=0.3)
    for k in range(5):
        box("gelb" if k % 2 == 0 else "dark", (0.95, 1.05, 0.25), (-1.95 + k * 0.975, 3.6, 8.35), bevel=0.08)
    chain([(-2.4, 3.3, 8.0), (-1.2, 1.9, 8.6), (0, 1.5, 8.7), (1.2, 1.9, 8.6), (2.4, 3.3, 8.0)], link=0.5)


def build_core():
    module("KrakeCore")
    ball("glow", CORE_POS, 1.45, seg=20, rings=12)
    for n in (X, Y, (X + Y).normalized(), (X - Y).normalized()):
        torus("dark", CORE_POS, n, 1.65, 0.17, seg=24, mseg=6)
    torus("gelb", CORE_POS, Z, 1.75, 0.3, seg=28, mseg=6)
    for k in range(6):
        a = math.tau * k / 6
        rivet(CORE_POS + Vector((math.cos(a) * 1.75, math.sin(a) * 1.75, 0.25)), Z, r=0.22, color="dark")
    frustum("stahl", CORE_POS - Z * 2.0, CORE_POS - Z * 1.1, 0.9, 1.1, sides=14)


# --------------------------------------------------------------------------- Arme

# (radial, hoehe) in der Ebene des Arms
ARM_PATH_ROOT = (8.3, 9.6)
ARM_PATH_CTRL = (11.8, 11.2)


def bezier(p, t):
    u = 1 - t
    return p[0] * u**3 + p[1] * 3 * u * u * t + p[2] * 3 * u * t * t + p[3] * t**3


class Path:
    """Bahn eines Armsegments mit Laengenparameter und mitlaufendem Achsenkreuz."""

    def __init__(self, curves, angle, wiggle, r0, r1, fit_ground=False, drift=0.0, turn=None, pivot=0.0):
        out = polar(angle, 1, 0)
        shift = Vector((0, 0, 0))
        if turn is not None:  # ab dem Radius pivot in eine andere Richtung weiterlaufen
            shift = out * pivot
            out = polar(turn, 1, 0)
            shift -= out * pivot
        side = out.cross(Y).normalized()  # Seitenachse des Arms
        self.side_axis = side
        pts = []
        for ci, ctrl in enumerate(curves):
            cp = [Vector((r, h, 0)) for r, h in ctrl]
            for i in range(0 if ci == 0 else 1, 81):
                pts.append(bezier(cp, i / 80))
        acc = [0.0]
        for a, b in zip(pts, pts[1:]):
            acc.append(acc[-1] + (b - a).length)
        self.length = acc[-1]
        self.r0, self.r1 = r0, r1
        self.pts, self.acc = [], acc
        for p, s in zip(pts, acc):
            f = s / self.length
            w = wiggle * math.sin(math.pi * f) ** 2 + drift * f * f
            h = p.y
            if fit_ground:
                h = max(h, self.radius(s) * 1.12)
            self.pts.append(shift + out * p.x + Y * h + side * w)

    def radius(self, s):
        return self.r0 + (self.r1 - self.r0) * min(max(s / self.length, 0), 1)

    def at(self, s):
        """Punkt, Tangente, 'oben' (Ruecken), 'seite'."""
        s = min(max(s, 0), self.length)
        lo, hi = 0, len(self.acc) - 1
        while hi - lo > 1:
            mid = (lo + hi) // 2
            if self.acc[mid] <= s:
                lo = mid
            else:
                hi = mid
        f = (s - self.acc[lo]) / max(self.acc[hi] - self.acc[lo], 1e-6)
        p = self.pts[lo].lerp(self.pts[hi], f)
        t = (self.pts[hi] - self.pts[lo]).normalized()
        side = self.side_axis - t * t.dot(self.side_axis)
        side.normalize()
        up = side.cross(t).normalized()
        return p, t, up, side


def saddle(color, path, s0, s1, lift=0.12, thick=0.4, arc=(-72, 72)):
    """Gebogenes Blech auf dem Armruecken."""
    bm = bmesh.new()
    nu, nv = 2, 6
    layers = []
    for h in (lift, lift + thick):
        rows = []
        for i in range(nu + 1):
            s = s0 + (s1 - s0) * i / nu
            p, t, up, side = path.at(s)
            r = path.radius(s) + h
            row = []
            for j in range(nv + 1):
                a = math.radians(arc[0] + (arc[1] - arc[0]) * j / nv)
                row.append(bm.verts.new(p + (up * math.cos(a) + side * math.sin(a)) * r))
            rows.append(row)
        layers.append(rows)
    lo, hi = layers
    for i in range(nu):
        for j in range(nv):
            bm.faces.new((hi[i][j], hi[i][j + 1], hi[i + 1][j + 1], hi[i + 1][j]))
            bm.faces.new((lo[i][j], lo[i + 1][j], lo[i + 1][j + 1], lo[i][j + 1]))
        bm.faces.new((lo[i][0], hi[i][0], hi[i + 1][0], lo[i + 1][0]))
        bm.faces.new((lo[i][nv], lo[i + 1][nv], hi[i + 1][nv], hi[i][nv]))
    for j in range(nv):
        bm.faces.new((lo[0][j], lo[0][j + 1], hi[0][j + 1], hi[0][j]))
        bm.faces.new((lo[nu][j + 1], lo[nu][j], hi[nu][j], hi[nu][j + 1]))
    emit(color, bm, 0.13)


def radial_dir(up, side, deg):
    a = math.radians(deg)
    return up * math.cos(a) + side * math.sin(a)


def links(path, start, end, step, offset):
    """Rohrstuecke mit dunklen Gelenken dazwischen."""
    count = max(1, round((end - start) / step))
    size = (end - start) / count
    for i in range(count):
        a, b = start + i * size, start + (i + 1) * size
        pa, ta, _, _ = path.at(a + 0.14)
        pb, tb, _, _ = path.at(b - 0.14)
        ra, rb = path.radius(a), path.radius(b)
        color = "rost" if (i + offset) % 2 == 0 else "rostdunkel"
        if (i + offset) % 4 == 2:
            color = "gelb"
        frustum(color, pa, pb, ra * 1.0, rb * 0.94, sides=14, bevel=0.22)
        torus("stahl" if i % 3 == 0 else "dark", pa.lerp(pb, 0.14), pb - pa, ra * 0.97, ra * 0.09, seg=14, mseg=4)
        pj, tj, up, side = path.at(b)
        ball("dark", pj, rb * 0.76, seg=12, rings=7)
        yield i, a, b


def suckers(path, a, b, big=True):
    s = (a + b) / 2
    p, t, up, side = path.at(s)
    r = path.radius(s) * 0.95
    for deg in (132, -132):
        n = radial_dir(up, side, deg)
        q = p + n * r
        if q.y < 0.35:
            continue
        disc("gelb", q + n * 0.05, n, r * 0.44, 0.36, sides=10, bevel=0)
        torus("weiss", q + n * 0.24, n, r * 0.29, r * 0.085, seg=10, mseg=4)
        disc("dark", q + n * 0.2, n, r * 0.19, 0.16, sides=8, bevel=0)


def plate_with_rivets(path, a, b, color, index):
    gap = (b - a) * 0.14
    saddle(color, path, a + gap, b - gap, lift=0.1, thick=0.34)
    for s in (a + gap * 2.0, b - gap * 2.0):
        for deg in (-54, 54):
            p, t, up, side = path.at(s)
            n = radial_dir(up, side, deg)
            rivet(p + n * (path.radius(s) + 0.44), n, r=0.2 + path.radius(s) * 0.03)


def build_arm(index, angle):
    wiggle = (1.1, -1.0, 0.9, -1.1)[index % 4] * (1 if index < 4 else -1)
    cuff_s = 14.4  # Schnittstelle Wurzel/Spitze liegt am Boden
    # ---- Wurzelsegment
    module("KrakeArm%dA" % (index + 1))
    high = (0, 1, 0, 0.5, 0.5, 0, 1, 0)[index]
    a_curve = [(ARM_PATH_ROOT, ARM_PATH_CTRL, (12.6, 4.0 + high * 1.6), (cuff_s, 2.3))]
    path = Path(a_curve, angle, wiggle, 2.5, 1.85, fit_ground=True)
    for i, a, b in links(path, 0.0, path.length - 0.9, 2.5, index):
        if i % 2 == 0:
            plate_with_rivets(path, a, b, "gelb" if (i + index) % 4 == 0 else "rost" if (index % 2) else "rostdunkel", i)
        suckers(path, a, b)
    # Hydraulikrohr an der Seite
    sign = 1 if index % 2 == 0 else -1
    pipe = []
    for k in range(10):
        s = 0.3 + (path.length - 2.0) * k / 9
        p, t, up, side = path.at(s)
        pipe.append(p + radial_dir(up, side, 86 * sign) * (path.radius(s) + 0.3))
    tube("stahl", pipe, 0.3, sides=7)
    for k in (0, 3, 6, 9):
        ball("dark", pipe[k], 0.5, seg=10, rings=6)
    # Kette ueber dem Ruecken, an zwei Oesen befestigt
    s0, s1 = 1.2, path.length * 0.62
    pts = []
    for k in range(11):
        f = k / 10
        s = s0 + (s1 - s0) * f
        p, t, up, side = path.at(s)
        lift = path.radius(s) + 0.6 + math.sin(math.pi * f) * 0.7
        pts.append(p + radial_dir(up, side, -30 * sign) * lift)
    chain(pts, link=0.55)
    for s, q in ((s0, pts[0]), (s1, pts[-1])):
        p = path.at(s)[0]
        frustum("dark", p, q, 0.32, 0.32, sides=8, bevel=0.06)
        ball("gelb", q, 0.5, seg=10, rings=6)
    # Endmanschette
    p, t, up, side = path.at(path.length - 0.5)
    r = path.radius(path.length)
    disc("gelb", p, t, r * 1.14, 0.75, sides=18, bevel=0.2)
    torus("dark", p + t * 0.42, t, r * 0.96, 0.24, seg=20)

    # ---- Spitzensegment
    module("KrakeArm%dB" % (index + 1))
    start = path.at(path.length)[0]
    r_out = math.hypot(start.x, start.z)
    lift = (13.6, 4.4, 8.0, 5.0, 5.0, 8.0, 4.4, 13.6)[index]
    drift = (0.0, -2.4, 2.2, -1.6, 1.6, -2.2, 2.4, 0.0)[index]
    b_curve = [
        ((r_out, start.y), (r_out + 0.3, -0.4), (18.6, 0.2), (19.6, 2.8 + lift * 0.12)),
        ((19.6, 2.8 + lift * 0.12), (20.7, 5.4 + lift * 0.45), (19.4, lift + 2.4), (17.2, lift + 0.9)),
        ((17.2, lift + 0.9), (15.9, lift - 0.1), (16.6, lift - 1.9), (17.9, lift - 1.3)),
    ]
    # Vordere Spitzen holen seitlich aus (Winkankringel, von vorne als Spirale lesbar)
    turn = {0: 82, 7: -82}.get(index)
    if turn:
        b_curve = [tuple((r_out + (pr - r_out) * 1.3, ph) for pr, ph in c) for c in b_curve]
    tip = Path(b_curve, angle, wiggle * -0.5, 1.82, 0.5, fit_ground=True, drift=drift, turn=turn, pivot=r_out)
    # Wackeln setzt an der Wurzelspitze an (Endpunkt stimmt exakt)
    r = tip.radius(0)
    p, t, up, side = tip.at(0.35)
    disc("dark", p, t, r * 1.12, 0.6, sides=18)
    torus("gelb", p + t * 0.4, t, r * 0.98, 0.2, seg=20)
    for i, a, b in links(tip, 0.6, tip.length - 1.6, 1.9, index + 1):
        rr = tip.radius(a)
        if i % 2 == 1 and rr > 0.85:
            plate_with_rivets(tip, a, b, "gelb" if (i + index) % 4 == 1 else "rost", i)
        if rr > 0.72:
            suckers(tip, a, b)
    # Werkzeug an der Spitze
    p, t, up, side = tip.at(tip.length - 1.2)
    r = tip.radius(tip.length - 1.2)
    disc("stahl", p, t, r * 1.5, 0.7, sides=14, bevel=0.18)
    torus("dark", p + t * 0.35, t, r * 1.2, 0.18, seg=14)
    if index in (0, 7):  # vordere Arme: Zange
        for s in (-1, 1):
            q1 = p + t * 1.0 + side * 1.05 * s
            q2 = p + t * 2.3 + side * 1.15 * s
            q3 = p + t * 3.1 + side * 0.3 * s
            frustum("gelb", p + side * 0.4 * s, q1, 0.55, 0.52, sides=8, bevel=0.14)
            frustum("gelb", q1, q2, 0.52, 0.4, sides=8, bevel=0.12)
            frustum("stahl", q2, q3, 0.4, 0.08, sides=8, bevel=0.06)
            ball("dark", q1, 0.6, seg=10, rings=6)
    else:  # sonst: Schiffshaken
        hook = [p, p + t * 1.2, p + t * 2.2 - up * 0.3, p + t * 2.6 - up * 1.4, p + t * 2.0 - up * 2.2, p + t * 1.0 - up * 2.1]
        tube("stahl", hook, 0.36, sides=8)
        frustum("weiss", hook[-1], hook[-1] + Vector(hook[-1] - hook[-2]).normalized() * 0.9 + up * 0.4, 0.38, 0.05, sides=7, bevel=0.05)


# --------------------------------------------------------------------------- Ausgabe

def realise():
    """Sammellisten in Blender-Objekte verwandeln: ein Mesh je Modul und Farbe."""
    mats = {}
    for name, h in COLORS.items():
        mat = bpy.data.materials.new(name)
        c = [int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)]
        lin = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
        mat.diffuse_color = (*lin, 1.0)
        mat.roughness = 0.45
        mats[name] = mat
    result = {}
    for mod, by_color in MODULES.items():
        objs = []
        for color, chunks in by_color.items():
            parts, verts, faces, smooth, tris = [], [], [], [], 0
            for cv, cf, cs in chunks:
                t = sum(len(f) - 2 for f in cf)
                if tris + t > MAX_TRIS and faces:
                    parts.append((verts, faces, smooth))
                    verts, faces, smooth, tris = [], [], [], 0
                base = len(verts)
                verts.extend(cv)
                faces.extend([[i + base for i in f] for f in cf])
                smooth.extend([cs] * len(cf))
                tris += t
            parts.append((verts, faces, smooth))
            for k, (verts, faces, smooth) in enumerate(parts):
                me = bpy.data.meshes.new("TitanV2_%s__%s" % (mod, color))
                me.from_pydata(verts, [], faces)
                me.polygons.foreach_set("use_smooth", smooth)
                me.set_sharp_from_angle(angle=math.radians(38))
                me.materials.append(mats[color])
                me.update()
                obj = bpy.data.objects.new("TitanV2_%s__%s" % (mod, color) + (".%03d" % k if k else ""), me)
                bpy.context.scene.collection.objects.link(obj)
                objs.append(obj)
        result[mod] = objs
    return result


def bounds(objs):
    pts = [v.co for o in objs for v in o.data.vertices]
    lo = [min(p[i] for p in pts) for i in range(3)]
    hi = [max(p[i] for p in pts) for i in range(3)]
    # Blender (x, y, z) -> Roblox (x, z, -y)
    centre = ((lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2, -(lo[1] + hi[1]) / 2)
    size = (hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1])
    return centre, size


def export(result):
    print("MODUL;cx;cy;cz;sx;sy;sz;dreiecke;groesstes_mesh;farben")
    total = 0
    order = sorted(result)
    for mod in order:
        objs = result[mod]
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs:
            o.select_set(True)
            o.data.calc_loop_triangles()
        counts = [len(o.data.loop_triangles) for o in objs]
        total += sum(counts)
        centre, size = bounds(objs)
        if EXPORT:
            bpy.ops.export_scene.fbx(filepath=EXPORT + "/TitanV2_" + mod + ".fbx", use_selection=True, axis_forward="-Z", axis_up="Y")
        colors = ",".join(o.name.split("__")[1] for o in objs)
        print("LAYOUT;%s;%.3f;%.3f;%.3f;%.3f;%.3f;%.3f;%d;%d;%s" % ((mod,) + centre + size + (sum(counts), max(counts), colors)))
    everything = [o for objs in result.values() for o in objs]
    centre, size = bounds(everything)
    print("GESAMT center=%s size=%s dreiecke=%d meshes=%d module=%d" % (tuple(round(v, 2) for v in centre), tuple(round(v, 2) for v in size), total, len(everything), len(result)))


def previews():
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    sh = scene.display.shading
    sh.light = "STUDIO"
    sh.color_type = "MATERIAL"
    sh.show_shadows = True
    sh.shadow_intensity = 0.3
    sh.show_cavity = True
    sh.cavity_type = "BOTH"
    sh.show_object_outline = True
    sh.object_outline_color = (0.012, 0.016, 0.03)
    scene.display.render_aa = "16"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.exposure = 0.55
    scene.render.resolution_x = 1400
    scene.render.resolution_y = 1100
    scene.display.light_direction = (-0.35, 0.55, 0.75)
    world = bpy.data.worlds.new("sky")
    world.color = (0.20, 0.50, 0.82)
    scene.world = world
    sh.background_type = "WORLD"
    # Boden und Spielfigur (5,5 Studs) nur als Massstab, nicht im Export
    scenery = (("boden", "C9C4B4", (0, -0.6, 0), (90, 1.2, 90)), ("figur", "2FC46A", (11.0, 2.1, 22.0), (2.0, 4.2, 1.2)), ("kopf", "FFD9A0", (11.0, 4.85, 22.0), (1.3, 1.3, 1.3)))
    for name, h, pos, size in scenery:
        bpy.ops.mesh.primitive_cube_add(size=1, location=to_b(pos))
        obj = bpy.context.active_object
        obj.scale = (size[0], size[2], size[1])
        mat = bpy.data.materials.new(name)
        c = [int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)]
        mat.diffuse_color = (*[v**2.2 for v in c], 1.0)
        obj.data.materials.append(mat)
    data = bpy.data.cameras.new("cam")
    cam = bpy.data.objects.new("cam", data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    views = {
        "vorne": ((0, 20, 98), (0, 15.5, 0), 62),
        "seite": ((98, 22, 4), (0, 15.5, 0), 62),
        "hinten": ((-14, 26, -96), (0, 15.5, 0), 62),
        "schraeg_oben": ((52, 62, 62), (0, 11.0, 0), 60),
    }
    for name, (pos, look, lens) in views.items():
        data.lens = lens
        cam.location = to_b(pos)
        cam.rotation_euler = (to_b(look) - to_b(pos)).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = OUT + "/rostkrake_" + name + ".png"
        bpy.ops.render.render(write_still=True)


bpy.ops.wm.read_factory_settings(use_empty=True)
build_body()
build_head()
build_core()
for _i, _a in enumerate(ARM_ANGLES):
    build_arm(_i, _a)
_result = realise()
export(_result)
previews()
