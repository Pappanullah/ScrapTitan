"""Bosse Neubau nach den grossen Referenzbildern (Runde 5). Laeuft nach blender_bosse.py ... blender_bosse3.py,
ersetzt deren Eintraege in MODELS. Umriss-Kontrolle: tools/referenzen/silhouette.py."""

import math

CREAMY = "F2EAD6"


def half_ball(seg=20, rings=12, keep="lower"):
    def build(bm):
        bmesh.ops.create_uvsphere(bm, u_segments=fewer(seg), v_segments=fewer(rings, 4), radius=1)
        geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
        no = Vector((0, 0, 1)) if keep == "lower" else Vector((0, 0, -1))
        cut = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, 0), plane_no=no, clear_outer=True)
        border = [e for e in cut["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
        if border:
            bmesh.ops.holes_fill(bm, edges=border)
    return build


def mark(m):
    return {k: len(bm.verts) for k, bm in m.meshes.items()}


def xform(m, before, matrix):
    for key, bm in m.meshes.items():
        bm.verts.ensure_lookup_table()
        for v in bm.verts[before.get(key, 0):]:
            v.co = matrix @ v.co


def blade(m, g, color, a, b, width, thick, seg=10, rings=6):
    a, b = Vector(a), Vector(b)
    d = b - a
    rot = d.to_track_quat("Z", "Y").to_matrix().to_4x4()
    m.add(g, color, sphere(seg, rings), T(*((a + b) / 2)) @ rot @ S(thick, width, d.length / 2))


def anchor(m, g, at, size, color=GOLD):
    x, y, z = at
    rod(m, g, color, (x, y, z), (x, y, z + size * 1.5), size * 0.09, 6)
    m.add(g, color, box(size * 0.9, size * 0.13, size * 0.13, 0.02), T(x, y, z + size * 1.2))
    ring(m, g, color, (x, y, z + size * 1.62), size * 0.2, size * 0.06, "X", 10, 4)
    for s in (-1, 1):
        rod(m, g, color, (x, y, z), (x + s * size * 0.55, y, z + size * 0.45), size * 0.09, 6)
        m.add(g, color, box(size * 0.28, size * 0.13, size * 0.12, 0.02), T(x + s * size * 0.6, y, z + size * 0.5) @ R(-s * 35, "Y"))


def limb2(m, g, colors, points, r0, r1, sides=6, joints=True):
    pts = [Vector(p) for p in points]
    n = len(pts) - 1
    for i in range(n):
        ra = r0 + (r1 - r0) * i / n
        rb = r0 + (r1 - r0) * (i + 1) / n
        path(m, g, colors[i % len(colors)], [pts[i], pts[i + 1]], ra, sides, [ra, rb])
        if joints:
            ball(m, g, colors[i % len(colors)], pts[i + 1], rb * 1.04, 6, 4)


def lantern(m, g, at, glow="7FFFB0"):
    x, y, z = at
    m.add(g, GOLD, cyl(0.52, 0.32, 10, 0.22), T(x, y, z + 0.6))
    m.add(g, glow, cyl(0.46, 0.9, 10), T(x, y, z))
    for a in range(0, 360, 60):
        r = math.radians(a)
        rod(m, g, GOLD, (x + 0.5 * math.cos(r), y + 0.5 * math.sin(r), z - 0.45), (x + 0.5 * math.cos(r), y + 0.5 * math.sin(r), z + 0.45), 0.04, 4)
    for dz in (-0.2, 0.25):
        ring(m, g, GOLD, (x, y, z + dz), 0.5, 0.04, "Z", 12, 3)
    m.add(g, GOLD, cyl(0.3, 0.25, 8, 0.4), T(x, y, z - 0.55))


# ================================================================ Glocken-Leviathan
def bell_v4():
    m = Model("Boss_LeviathanBell")
    teal, navy, fin = "34709A", "1F4B6E", "3F7CA8"
    g = m.group("glocke", (0, 0.3, 3.2))
    ball(m, g, navy, (0, 0.6, 2.4), (2.2, 2.2, 1.8), 20, 14)
    before = mark(m)
    m.add(g, teal, cyl(2.7, 1.3, 26, 2.15), T(0, 0, 0.65))
    m.add(g, teal, cyl(2.15, 1.8, 26, 1.45), T(0, 0, 2.2))
    m.add(g, teal, half_ball(22, 12, "upper"), T(0, 0, 3.1) @ S(1.45, 1.45, 1.25))
    ring(m, g, GOLD, (0, 0, 0.12), 2.7, 0.3, "Z", 28, 6)
    ring(m, g, GOLD, (0, 0, 1.5), 2.3, 0.14, "Z", 26, 5)
    ring(m, g, GOLD, (0, 0, 2.7), 1.62, 0.17, "Z", 24, 5)
    rivets(m, g, "8FA0BD", (0, 0, 0.62), 2.52, 20, "Z", 0.08)
    rivets(m, g, "8FA0BD", (0, 0, 1.15), 2.4, 20, "Z", 0.07)
    for a in range(0, 360, 60):
        r = math.radians(a)
        block(m, g, "2B5F85", (1.95 * math.cos(r), 1.95 * math.sin(r), 1.9), (0.1, 0.9, 1.5), 0.02, R(a, "Z"))
    ball(m, g, "0E0A08", (0, -0.2, 0.2), (2.15, 2.15, 0.3), 16, 6)
    for k in range(13):
        r = math.radians(k * 360 / 13 + 6)
        m.add(g, CREAMY, cyl(0.2, 0.62, 6, 0.03), T(2.3 * math.cos(r), 2.3 * math.sin(r), 0.0) @ R(180, "X"))
    for k in range(11):
        r = math.radians(k * 360 / 11)
        m.add(g, CREAMY, cyl(0.18, 0.55, 6, 0.03), T(1.95 * math.cos(r), 1.95 * math.sin(r) - 0.3, -0.35))
    ball(m, g, GOLD, (0, -0.3, -0.4), 0.55, 10, 8)
    for s in (-1, 1):
        ring(m, g, GOLD, (s * 0.9, -1.55, 2.65), 0.66, 0.17, "Y", 16, 5)
        ball(m, g, "FFFFFF", (s * 0.9, -1.55, 2.65), (0.58, 0.32, 0.58), 12, 10)
        ball(m, g, "2A4A66", (s * 0.9, -1.82, 2.65), (0.34, 0.12, 0.34), 10, 8)
        ball(m, g, "0A1018", (s * 0.9, -1.92, 2.65), (0.17, 0.1, 0.17), 8, 6)
        ball(m, g, "FFFFFF", (s * 0.82, -1.98, 2.78), 0.07, 5, 3)
    ring(m, g, GOLD, (0, 0, 2.65), 1.52, 0.12, "Z", 24, 4)
    ring(m, g, GOLD, (0, 0, 4.4), 0.36, 0.09, "X", 10, 4)
    xform(m, before, T(0, -0.3, 3.2) @ R(-25, "X"))
    lamp = m.group("laterne", (0, 1.5, 7.3))
    path(m, lamp, "8FA0BD", [(0, 1.55, 7.2), (0, 1.55, 8.3), (0, 1.0, 8.9), (0, 0.2, 8.9)], 0.13, 8)
    ball(m, lamp, GOLD, (0, 1.55, 8.4), 0.24, 8, 6)
    ball(m, lamp, GOLD, (0, 0.2, 8.9), 0.2, 8, 6)
    rod(m, lamp, GOLD, (0, 0.2, 8.9), (0, 0.2, 8.5), 0.07, 5)
    lantern(m, lamp, (0, 0.2, 7.85))
    for s in (-1, 1):
        f = m.group("flosse_v_%s" % ("l" if s < 0 else "r"), (s * 1.7, -0.2, 2.0))
        blade(m, f, fin, (s * 1.7, -0.3, 2.0), (s * 3.9, -1.4, 0.2), 0.62, 0.14)
        blade(m, f, "2F6590", (s * 1.8, -0.35, 1.9), (s * 3.7, -1.35, 0.25), 0.4, 0.2)
        ball(m, f, GOLD, (s * 1.85, -0.3, 1.95), 0.3, 8, 6)
        rivets(m, f, "8FA0BD", (s * 2.9, -0.85, 1.1), 0.4, 5, "Z", 0.06)
        h = m.group("flosse_h_%s" % ("l" if s < 0 else "r"), (s * 1.3, 1.8, 1.8))
        blade(m, h, fin, (s * 1.4, 1.7, 1.8), (s * 2.7, 2.5, 0.2), 0.42, 0.12)
        ball(m, h, GOLD, (s * 1.4, 1.7, 1.8), 0.24, 8, 6)
    tail = m.group("kette", (0, 2.3, 2.4))
    path(m, tail, "4F6A82", [(0, 2.3, 2.3), (0, 3.5, 2.5), (0, 4.3, 2.1), (0, 4.5, 1.3)], 0.26, 8)
    for k, (y, z) in enumerate(((2.9, 2.45), (3.4, 2.5), (3.9, 2.35), (4.35, 1.9))):
        ring(m, tail, "8FA0BD", (0, y, z), 0.29, 0.06, "Y", 10, 4)
    ball(m, tail, "6A7A90", (0, 4.5, 1.25), 0.3, 8, 6)
    ring(m, tail, GOLD, (0, 4.5, 1.05), 0.26, 0.07, "X", 10, 4)
    anchor(m, tail, (0, 4.5, 0.1), 1.0)
    return m


# ================================================================ Tiefen-Krake
def kraken_v4():
    m = Model("Boss_RustKraken")
    rust, dark, stripe = "C4543C", "7A3322", "9A3A28"
    g = m.group("kopf", (0, 0, 5.2))
    ball(m, g, rust, (0, 0.1, 6.6), (1.85, 1.75, 2.35), 22, 16)
    ring(m, g, GOLD, (0, 0, 5.1), 1.5, 0.2, "Z", 24, 6)
    ring(m, g, GOLD, (0, 0, 4.85), 1.5, 0.09, "Z", 24, 4)
    ring(m, g, "A8402C", (0, 0.1, 6.6), 1.9, 0.045, "Y", 28, 4, R(90, "Y") @ Matrix.Identity(4))
    ring(m, g, "A8402C", (0, 0.1, 6.6), 1.85, 0.045, "X", 28, 4)
    rivets(m, g, GOLD, (0, 0.1, 6.6), 1.93, 9, "Y", 0.09)
    rivets(m, g, GOLD, (0, 0.1, 6.6), 1.9, 8, "X", 0.09)
    rod(m, g, GOLD, (0, 0.1, 8.85), (0, 0.1, 9.3), 0.2, 8)
    ring(m, g, GOLD, (0, 0.1, 9.42), 1.2, 0.1, "Z", 22, 5)
    for a in (0, 60, 120):
        m.add(g, GOLD, box(2.4, 0.09, 0.09, 0.02), T(0, 0.1, 9.42) @ R(a, "Z"))
    ball(m, g, GOLD, (0, 0.1, 9.42), 0.25, 8, 6)
    for s in (-1, 1):
        ring(m, g, GOLD, (s * 0.88, -1.52, 6.9), 0.88, 0.17, "Y", 20, 6)
        ball(m, g, "FFC83C", (s * 0.88, -1.55, 6.9), (0.74, 0.34, 0.74), 14, 10)
        ball(m, g, "FFE890", (s * 0.8, -1.82, 7.05), (0.42, 0.14, 0.42), 10, 8)
        m.add(g, DARK, box(1.2, 0.38, 0.3, 0.07), T(s * 0.95, -1.5, 7.95) @ R(-s * 18, "Y") @ R(10, "X"), smooth=False)
        disc(m, g, GOLD, (s * 1.78, 0.2, 6.7), 0.5, 0.5, "X", 14, 0.05)
        ring(m, g, GOLD, (s * 1.8, 0.2, 6.7), 0.78, 0.1, "X", 18, 5)
        block(m, g, GOLD, (s * 1.75, -0.7, 6.9), (0.45, 1.8, 0.28), 0.04)
        rivets(m, g, "8FA0BD", (s * 1.82, 0.2, 6.7), 0.55, 6, "X", 0.05)
    block(m, g, DARK, (0, -1.7, 5.8), (1.7, 0.2, 0.8), 0.1)
    for x in (-0.7, -0.35, 0, 0.35, 0.7):
        block(m, g, GOLD, (x, -1.82, 5.8), (0.08, 0.1, 0.7), 0.01)
    ball(m, g, "8FA0BD", (1.55, -1.1, 5.75), 0.2, 6, 4)
    body = m.group("rumpf", (0, 0, 3.0))
    ball(m, body, rust, (0, 0, 3.55), (1.7, 1.6, 1.55), 20, 14)
    ring(m, body, GOLD, (0, 0, 4.95), 1.55, 0.1, "Z", 22, 4)
    ring(m, body, GOLD, (0, 0, 2.2), 1.55, 0.14, "Z", 22, 5)
    ring(m, body, GOLD, (0, -1.52, 3.7), 0.62, 0.15, "Y", 16, 5)
    disc(m, body, "9CB0D0", (0, -1.55, 3.7), 0.5, 0.15, "Y", 14, 0.03)
    block(m, body, "5A6A88", (0, -1.66, 3.7), (0.7, 0.07, 0.1), 0.01, R(35, "Y"))
    rivets(m, body, GOLD, (0, -1.5, 3.7), 0.85, 8, "Y", 0.05)
    block(m, body, GOLD, (0, 1.58, 3.7), (1.2, 0.1, 0.9), 0.03)
    for s in (-1, 1):
        path(m, body, "B28A38", [(s * 1.5, 0.3, 5.3), (s * 2.35, 0.4, 4.9), (s * 2.1, 0.4, 3.9)], 0.2, 8)
        ring(m, body, GOLD, (s * 2.1, 0.4, 3.9), 0.28, 0.05, "Z", 8, 3)
    for k in range(8):
        ang = math.radians(k * 45 + 22.5)
        c, sn = math.cos(ang), math.sin(ang)
        a = m.group("fangarm%d" % (k + 1), (1.3 * c, 1.3 * sn, 2.0))
        reach = 4.1 if k % 2 == 0 else 3.5
        pts = bezier((1.3 * c, 1.3 * sn, 2.0), (2.7 * c, 2.7 * sn, 0.9), (3.1 * c, 3.1 * sn, 0.55), 4)
        pts += bezier((3.1 * c, 3.1 * sn, 0.55), ((reach + 0.5) * c, (reach + 0.5) * sn, 0.5), (reach * c - 0.7 * sn, reach * sn + 0.7 * c, 1.5), 4)[1:]
        limb2(m, a, (rust, stripe), pts, 0.62, 0.14, 6, False)
        ring(m, a, GOLD, pts[0], 0.74, 0.1, "Z", 12, 4)
        ball(m, a, GOLD, pts[-1], 0.18, 6, 4)
        for q in ():
            ball(m, a, "B28A38", (pts[q][0] + 0.12 * c, pts[q][1] + 0.12 * sn, pts[q][2] + 0.28), 0.12, 5, 3)
    for k, (sx, sy) in enumerate(((-1, -1), (1, -1))):
        a = m.group("klauenarm%d" % (k + 1), (sx * 1.5, 0, 3.6))
        pts = bezier((sx * 1.55, 0, 3.6), (sx * 3.6, -0.2, 3.2), (sx * 3.9, -0.8, 5.2), 6)
        limb2(m, a, (rust, "B28A38"), pts, 0.38, 0.26, 6)
        if sx < 0:
            claw(m, a, GOLD, (sx * 3.9, -0.8, 5.3), 1.1, R(-15, "Y"))
        else:
            anchor(m, a, (sx * 3.9, -0.8, 5.1), 0.75)
    return m


# ================================================================ Uhrwerk-Sphinx
def sphinx_v4():
    m = Model("Boss_ClockworkSphinx")
    gold, dgold, dark, orange = "D9A63A", "B07C20", "2E3A5C", "F08030"
    g = m.group("koerper", (0, 0, 1.6))
    ball(m, g, gold, (0, 2.6, 2.2), (2.3, 2.5, 2.1), 22, 16)
    ball(m, g, gold, (0, 0.2, 2.6), (2.1, 2.3, 1.9), 20, 14)
    ball(m, g, gold, (0, -1.6, 3.0), (2.3, 1.7, 2.3), 20, 14)
    block(m, g, dgold, (0, -1.4, 4.6), (3.3, 2.6, 0.9), 0.35)
    for s in (-1, 1):
        ring(m, g, dark, (s * 2.35, 2.5, 2.1), 1.12, 0.14, "X", 20, 5)
        disc(m, g, gold, (s * 2.5, 2.5, 2.1), 1.1, 0.45, "X", 20, 0.06)
        disc(m, g, "8FA0BD", (s * 2.8, 2.5, 2.1), 0.3, 0.2, "X", 8, 0.03)
        rod(m, g, "5A6A88", (s * 2.9, 2.5, 2.1), (s * 2.95, 2.8, 2.3), 0.05, 4)
        block(m, g, gold, (s * 1.7, 3.6, 0.45), (1.2, 2.3, 0.9), 0.25)
        for k in (-1, 0, 1):
            ball(m, g, dgold, (s * 1.7 + k * 0.36, 4.75, 0.28), 0.3, 6, 4)
        block(m, g, dgold, (s * 2.1, 0.4, 3.8), (0.5, 3.0, 0.14), 0.03, R(s * 10, "Y"))
        for y in (-0.5, 0.4, 1.3):
            rivets(m, g, "5A6A88", (s * 2.12, y, 3.8), 0.0001, 1, "X", 0.07)
    disc(m, g, CREAMY, (0, -3.2, 3.0), 1.0, 0.2, "Y", 24, 0.04)
    ring(m, g, "8A5A28", (0, -3.28, 3.0), 1.1, 0.16, "Y", 24, 6)
    rivets(m, g, "5A6A88", (0, -3.32, 3.0), 1.2, 8, "Y", 0.08)
    rod(m, g, DARK, (0, -3.32, 3.0), (0.0, -3.32, 3.7), 0.06, 5)
    rod(m, g, DARK, (0, -3.32, 3.0), (0.5, -3.32, 2.75), 0.06, 5)
    for h in range(12):
        r = math.radians(h * 30)
        ball(m, g, DARK, (0.82 * math.sin(r), -3.3, 3.0 + 0.82 * math.cos(r)), 0.05, 4, 3)
    for s in (-1, 1):
        a = m.group("vorderbein_l" if s < 0 else "vorderbein_r", (s * 1.5, -2.0, 3.0))
        blade(m, a, gold, (s * 1.55, -2.1, 3.3), (s * 1.55, -3.9, 0.6), 0.55, 0.55)
        ball(m, a, dgold, (s * 1.55, -2.2, 3.3), 0.62, 10, 8)
        ball(m, a, "8FA0BD", (s * 1.55, -3.55, 1.1), 0.22, 6, 4)
        block(m, a, gold, (s * 1.55, -4.3, 0.4), (1.25, 1.7, 0.8), 0.25)
        for k in (-1, 0, 1):
            ball(m, a, dgold, (s * 1.55 + k * 0.4, -5.05, 0.3), 0.3, 6, 4)
            block(m, a, dgold, (s * 1.55 + k * 0.4, -5.0, 0.14), (0.04, 0.5, 0.04), 0.0)
    gear_g = m.group("zahnrad", (-2.3, 0.9, 3.1))
    m.add(gear_g, orange, gear(0.78, 1.05, 0.28, 12), T(-2.6, 1.0, 3.5) @ R(90, "Y"))
    disc(m, gear_g, "8A5A28", (-2.8, 1.0, 3.5), 0.25, 0.3, "X", 8, 0.02)
    head = m.group("kopf", (0, -2.5, 5.0))
    before = mark(m)
    block(m, head, gold, (0, -3.0, 6.0), (1.7, 1.5, 2.0), 0.3)
    block(m, head, dgold, (0, -3.78, 6.0), (1.2, 0.1, 1.6), 0.05)
    for s in (-1, 1):
        ring(m, head, "5FE0FF", (s * 0.5, -3.85, 6.35), 0.4, 0.09, "Y", 14, 4)
        ball(m, head, "7FE8FF", (s * 0.5, -3.85, 6.35), (0.34, 0.12, 0.34), 10, 8)
        m.add(head, dark, box(0.7, 0.14, 0.18, 0.03), T(s * 0.5, -3.88, 6.85) @ R(-s * 14, "Y"), smooth=False)
        disc(m, head, "C99A30", (s * 0.95, -3.0, 6.0), 0.26, 0.2, "X", 8, 0.02)
    block(m, head, dgold, (0, -3.9, 5.75), (0.3, 0.2, 0.7), 0.04)
    block(m, head, dgold, (0, -3.85, 5.2), (0.7, 0.14, 0.12), 0.02)
    block(m, head, dark, (0, -3.55, 4.55), (0.55, 0.5, 1.2), 0.08)
    for z in (4.2, 4.55, 4.9):
        block(m, head, gold, (0, -3.58, z), (0.57, 0.52, 0.12), 0.02)
    ball(m, head, "5FE0FF", (0, -3.82, 7.1), (0.26, 0.12, 0.26), 8, 6)
    ring(m, head, GOLD, (0, -3.82, 7.1), 0.32, 0.07, "Y", 10, 4)
    ball(m, head, gold, (0, -1.1, 6.9), (2.1, 1.9, 2.0), 20, 14)
    for z in (6.0, 6.5, 7.0, 7.5, 8.0, 8.5):
        rr = 2.05 * math.sqrt(max(0.05, 1 - ((z - 6.9) / 2.0) ** 2))
        ring(m, head, dark if int(z * 2) % 2 == 0 else gold, (0, -1.1, z), rr * 0.93 + 0.04, 0.17, "Z", 22, 5)
    for s in (-1, 1):
        block(m, head, gold, (s * 1.35, -2.5, 5.2), (0.95, 1.5, 3.2), 0.2, R(s * 6, "Y"))
        for k in range(5):
            block(m, head, dark, (s * 1.38, -2.5, 6.3 - k * 0.62), (1.0, 1.55, 0.26), 0.03, R(s * 6, "Y"))
        block(m, head, dark, (s * 1.9, -2.3, 4.0), (0.32, 1.4, 0.9), 0.1)
    xform(m, before, T(0, 0.0, 0.0))
    fan = m.group("nacken", (0, -1.5, 7.0))
    ball(m, fan, gold, (0, -1.2, 5.9), (2.5, 0.9, 2.8), 18, 12)
    for k in range(7):
        a = (k - 3) * 11
        m.add(fan, dark, box(0.3, 0.2, 2.8, 0.03), T(math.sin(math.radians(a)) * 1.5, -0.4, 5.9 + 0.2 * (1 - abs(k - 3) / 3)) @ R(-a, "Y"), smooth=False)
    tail = m.group("schwanz", (0, 4.9, 1.8))
    path(m, tail, "7A5A30", bezier((0, 4.6, 1.7), (0, 6.4, 1.8), (0, 6.1, 3.6), 8), 0.13, 6)
    ball(m, tail, dgold, (0, 6.1, 3.8), 0.42, 8, 6)
    disc(m, tail, gold, (0, 6.1, 3.85), 0.55, 0.18, "Y", 14, 0.03)
    return m


# ================================================================ Sturm-Admiral
def admiral_v4():
    m = Model("Boss_StormAdmiral")
    navy, dnavy, steel = "3F4F96", "2F3C78", "8FA0BD"
    g = m.group("rumpf", (0, 0, 3.4))
    m.add(g, navy, half_ball(26, 14, "lower"), T(0, 0.2, 3.5) @ S(2.35, 3.9, 2.6))
    m.add(g, dnavy, half_ball(26, 12, "lower"), T(0, 0.2, 3.46) @ S(2.2, 3.8, 2.45))
    ring(m, g, GOLD, (0, 0.2, 3.5), 1.0, 0.04, "Z", 36, 5, S(2.37, 3.92, 1.0))
    ring(m, g, GOLD, (0, 0.2, 3.5), 1.0, 0.03, "Z", 36, 5, T(0, 0, -0.55) @ S(2.2, 3.65, 1.0))
    block(m, g, "E8D090", (0, -3.5, 4.0), (0.12, 0.12, 0.12), 0.0)
    m.add(g, GOLD, box(0.22, 5.8, 0.26, 0.05), T(0, 0.0, 1.05))
    for s in (-1, 1):
        for y in (-3.0, -1.4, 0.2, 1.8, 3.2):
            for z in (2.3, 1.7):
                t = 1 - ((y - 0.2) / 4.3) ** 2 - ((z - 3.5) / 2.6) ** 2
                if t > 0.05:
                    ball(m, g, GOLD, (s * (2.35 * math.sqrt(t) + 0.02), y, z), 0.085, 5, 3)
        for y in (-2.2, -0.6, 1.0):
            t = 1 - ((y - 0.2) / 4.3) ** 2 - ((3.0 - 3.5) / 2.6) ** 2
            x = s * 2.35 * math.sqrt(t)
            ring(m, g, GOLD, (x, y, 3.0), 0.4, 0.09, "X", 14, 4)
            ball(m, g, "9ED8FF", (x - s * 0.02, y, 3.0), (0.14, 0.32, 0.32), 8, 6)
    for s in (-1, 1):
        block(m, g, "2C3560", (s * 1.2, -3.6, 3.25), (0.16, 1.4, 0.22), 0.03)
    deck = m.group("deck", (0, 0, 3.5))
    block(m, deck, "9A6A38", (0, 1.8, 3.62), (3.4, 4.6, 0.18), 0.04)
    for s in (-1, 1):
        rod(m, deck, GOLD, (s * 1.95, 3.9, 3.6), (s * 1.95, 3.9, 4.35), 0.05, 5)
        for y in (-0.3, 0.6, 1.5, 2.4, 3.3):
            rod(m, deck, GOLD, (s * 2.0, y, 3.6), (s * 2.0, y, 4.3), 0.045, 5)
        rod(m, deck, GOLD, (s * 2.0, -0.4, 4.3), (s * 2.0, 3.9, 4.3), 0.06, 5)
    rod(m, deck, GOLD, (-2.0, 3.9, 4.3), (2.0, 3.9, 4.3), 0.06, 5)
    block(m, deck, dnavy, (0, 4.15, 2.6), (0.28, 0.5, 1.9), 0.08)
    house = m.group("kajuete", (0, -2.0, 3.6))
    ball(m, house, navy, (0, -2.35, 4.9), (1.75, 1.6, 1.5), 18, 12)
    block(m, house, navy, (0, -1.7, 4.6), (3.1, 2.4, 2.2), 0.5)
    block(m, house, GOLD, (0, -3.55, 4.1), (1.1, 0.25, 1.15), 0.1)
    for x in (-0.36, -0.12, 0.12, 0.36):
        block(m, house, "6A4A18", (x, -3.7, 4.1), (0.07, 0.08, 0.95), 0.0)
    block(m, house, GOLD, (0, -3.6, 3.45), (1.3, 0.22, 0.55), 0.06)
    ring(m, house, GOLD, (-0.9, -3.55, 5.3), 0.55, 0.12, "Y", 16, 5)
    ball(m, house, "CFEAFF", (-0.9, -3.55, 5.3), (0.5, 0.2, 0.5), 12, 8)
    ball(m, house, "1A2438", (-0.9, -3.72, 5.3), (0.22, 0.1, 0.22), 8, 6)
    ring(m, house, GOLD, (0.9, -3.55, 5.3), 0.45, 0.1, "Y", 16, 5)
    ball(m, house, "FFF4E0", (0.9, -3.55, 5.3), (0.42, 0.2, 0.42), 12, 8)
    ball(m, house, "1A2438", (0.9, -3.72, 5.3), (0.2, 0.1, 0.2), 8, 6)
    m.add(house, DARK, box(0.9, 0.2, 0.2, 0.04), T(0.9, -3.65, 5.85) @ R(14, "Y"), smooth=False)
    path(m, house, GOLD, bezier((-0.3, -3.6, 4.3), (-0.5, -3.7, 3.7), (-0.7, -3.6, 3.6), 4), 0.03, 4)
    block(m, house, GOLD, (1.7, -1.4, 4.45), (0.12, 0.9, 1.4), 0.05)
    ring(m, house, GOLD, (1.74, -1.1, 4.5), 0.35, 0.07, "X", 12, 4)
    cap = m.group("muetze", (0, -2.4, 5.4))
    m.add(cap, "F2C524", half_ball(22, 12, "upper"), T(0, -2.2, 6.45) @ R(-8, "X") @ S(2.05, 2.1, 1.0))
    m.add(cap, "F2C524", cyl(1.9, 0.5, 22, 1.95), T(0, -2.3, 6.1) @ R(-8, "X"))
    ring(m, cap, "20284A", (0, -2.3, 6.02), 1.9, 0.14, "Z", 22, 5, R(-8, "X"))
    m.add(cap, "20284A", half_ball(14, 8, "lower"), T(0, -3.9, 6.1) @ R(-12, "X") @ S(1.25, 0.95, 0.22))
    m.add(cap, GOLD, gear(0.28, 0.42, 0.1, 8), T(0, -3.55, 6.85) @ R(90, "X") @ R(-8, "X"))
    ring(m, cap, GOLD, (0, -3.2, 6.2), 0.2, 0.04, "X", 8, 3)
    mast = m.group("mast", (0, 1.0, 3.6))
    rod(m, mast, "A87A38", (0, 0.9, 3.6), (0, 0.9, 10.0), 0.15, 8)
    ball(m, mast, GOLD, (0, 0.9, 10.2), 0.3, 8, 6)
    ring(m, mast, GOLD, (0, 0.9, 5.2), 0.22, 0.05, "Z", 8, 3)
    for z, hw in ((6.4, 3.0), (9.4, 3.0)):
        rod(m, mast, "A87A38", (-hw / 2 - 0.2, 0.9, z), (hw / 2 + 0.2, 0.9, z), 0.07, 6)
        ball(m, mast, GOLD, (-hw / 2 - 0.25, 0.9, z), 0.12, 6, 4)
        ball(m, mast, GOLD, (hw / 2 + 0.25, 0.9, z), 0.12, 6, 4)
    for k, (x, z, sc) in enumerate(((-1.0, 8.4, 0.85), (0, 8.7, 0.95), (1.0, 8.4, 0.85), (-0.5, 7.5, 0.8), (0.5, 7.4, 0.8))):
        ball(m, mast, CREAMY if k % 2 else "EDE3C8", (x, 0.75, z), (0.95 * sc, 0.5, 0.85 * sc), 12, 8)
    block(m, mast, "EDE3C8", (0, 0.85, 7.9), (3.0, 0.22, 2.9), 0.12)
    for s in (-1, 1):
        cn = m.group("kanone_l" if s < 0 else "kanone_r", (s * 2.5, -1.3, 4.1))
        blade(m, cn, "3F4F96", (s * 2.55, -0.6, 4.1), (s * 2.55, -2.9, 4.1), 0.55, 0.55, 14, 8)
        ring(m, cn, GOLD, (s * 2.55, -2.85, 4.1), 0.62, 0.14, "Y", 16, 5)
        ball(m, cn, "0E1220", (s * 2.55, -3.0, 4.1), (0.38, 0.1, 0.38), 8, 6)
        ring(m, cn, GOLD, (s * 2.55, -1.2, 4.1), 0.6, 0.07, "Y", 14, 4)
        ball(m, cn, dnavy, (s * 2.4, -0.1, 4.1), 0.7, 10, 8)
        block(m, cn, GOLD, (s * 2.2, -0.5, 3.55), (0.9, 1.4, 0.2), 0.05)
        block(m, cn, GOLD, (s * 1.85, -0.5, 4.0), (0.18, 1.4, 0.9), 0.04)
    for s in (-1, 1):
        for k, y in enumerate((-2.3, 1.9)):
            p = m.group("prop_%d_%d" % (s, k), (s * 3.0, y, 1.4))
            rod(m, p, steel, (s * 1.9, y, 2.3), (s * 2.5, y, 1.6), 0.17, 8)
            rod(m, p, steel, (s * 2.5, y, 1.6), (s * 2.9, y, 0.9), 0.14, 8)
            ball(m, p, GOLD, (s * 2.5, y, 1.6), 0.24, 8, 6)
            rod(m, p, steel, (s * 2.9, y, 0.95), (s * 3.2, y, 0.12), 0.11, 6)
            block(m, p, GOLD, (s * 3.25, y, 0.1), (0.8, 1.1, 0.2), 0.06)
            propeller(m, p, "D9A860", (s * 2.9, y - 0.35, 1.0), 0.95, "Y", 3)
    return m


MODELS.update({"Boss_LeviathanBell": (bell_v4, 9.0, 9.0), "Boss_RustKraken": (kraken_v4, 11.0, 10.5),
               "Boss_ClockworkSphinx": (sphinx_v4, 12.5, 12.5), "Boss_StormAdmiral": (admiral_v4, 11.0, 11.0)})
