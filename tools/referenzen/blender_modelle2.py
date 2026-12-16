"""Modelle zu Paket 02. Laeuft IN Blender nach blender_modelle.py (nutzt dessen Bausteine):

    ns = {}; exec(open(BASIS).read(), ns); exec(open(DIESE).read(), ns); ns["build_all"](ROOT, [...])

Masse stammen aus den Vorlagen (Bildpunkte der 2576 px breiten Ansicht).
"""

NAVY2, IRON = "2C3244", "4A556E"


def ball(m, g, color, at, size, seg=12, rings=8):
    scale = (size, size, size) if isinstance(size, (int, float)) else size
    m.add(g, color, sphere(seg, rings), T(*at) @ S(*scale))


def block(m, g, color, at, size, bevel=0.06, turn=None):
    m.add(g, color, box(*size, bevel), T(*at) @ (turn or Matrix.Identity(4)), smooth=False)


def disc(m, g, color, at, radius, depth, axis="Y", seg=18, bevel=0.03):
    turn = {"Y": R(90, "X"), "X": R(90, "Y"), "Z": Matrix.Identity(4)}[axis]
    m.add(g, color, cyl(radius, depth, seg, bevel=bevel), T(*at) @ turn)


def ring(m, g, color, at, major, minor, axis="Y", seg=18, sides=6, turn=None):
    base = {"Y": R(90, "X"), "X": R(90, "Y"), "Z": Matrix.Identity(4)}[axis]
    m.add(g, color, torus(major, minor, seg, sides), T(*at) @ (turn or Matrix.Identity(4)) @ base)


def helix(m, g, color, center, radius, height, turns, tube, per_turn=12, sides=6, turn=None):
    steps = int(turns * per_turn)
    matrix = T(*center) @ (turn or Matrix.Identity(4))
    points = [matrix @ Vector((radius * math.cos(2 * math.pi * turns * i / steps),
                               radius * math.sin(2 * math.pi * turns * i / steps), height * i / steps))
              for i in range(steps + 1)]
    m.add(g, color, sweep(points, [tube] * len(points), sides))


def path(m, g, color, points, radius, sides=8, radii=None):
    pts = [Vector(p) for p in points]
    m.add(g, color, sweep(pts, radii or [radius] * len(pts), sides))


def bezier(a, b, c, steps=8):
    a, b, c = Vector(a), Vector(b), Vector(c)
    return [a * (1 - t) ** 2 + b * 2 * t * (1 - t) + c * t * t for t in (i / steps for i in range(steps + 1))]


def plate_yz(m, g, color, outline, x, thick, bevel=0.05):
    """Profil in der Y-Z-Ebene, in X extrudiert."""
    to_yz = Matrix(((0, 0, 1, x), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
    m.add(g, color, extrude_xy(outline, thick, bevel), to_yz, smooth=False)


def shift(m, before, offset):
    """Alles verschieben, was seit dem Merken hinzugekommen ist."""
    for key, bm in m.meshes.items():
        bm.verts.ensure_lookup_table()
        for v in bm.verts[before.get(key, 0):]:
            v.co += Vector(offset)


def clip(m, group, *colors):
    """Alles unter dem Boden abschneiden."""
    for color in colors:
        bm = m.meshes[(group, color)]
        geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
        cut = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(0, 0, 0.05), plane_no=(0, 0, -1), clear_outer=True)
        border = [e for e in cut["geom_cut"] if isinstance(e, bmesh.types.BMEdge) and e.is_boundary]
        if border:
            bmesh.ops.holes_fill(bm, edges=border)


# ---------------------------------------------------------------- Rost-Brenner
def brenner():
    m = Model("WERK_cutter1")
    k = 3 / 802
    Y = lambda px: (px - 911) * k
    Z = lambda py: (1065 - py) * k
    rust, brass, dark = "C45A32", "D49B4B", "2C3244"
    g = m.group("koerper", (0, 0.5, Z(900)))
    z = Z(704)

    def along(color, px0, px1, radius, radius2=None, seg=16):
        m.add(g, color, cyl(radius, (px1 - px0) * k, seg, radius2, bevel=0.03),
              T(0, Y((px0 + px1) / 2), z) @ R(-90, "X"))

    along(dark, 603, 672, 0.2, 0.31)
    for a, b in ((672, 725), (757, 790), (820, 855)):
        along(brass, a, b, 0.4)
    along(dark, 720, 885, 0.31)
    along(rust, 880, 1112, 0.47)
    along(dark, 1110, 1140, 0.34)
    ball(m, g, "E2A030", (0, Y(1222), z), 0.37, 16, 10)
    along(IRON, 1188, 1248, 0.4)
    for dz in (-0.14, 0.16):
        block(m, g, IRON, (0, Y(1280), z + dz), (0.62, 0.28, 0.08), 0.02)
    disc(m, g, brass, (0, Y(1218), z + 0.42), 0.08, 0.1, "Z", 10)
    for side in (-1, 1):
        for px in (932, 1060):
            for py in (630, 785):
                ball(m, g, "A8441F", (side * 0.44, Y(px), Z(py)), 0.07, 8, 5)
    # Druckanzeige, Zifferblatt zu beiden Seiten
    dy, dz = Y(998), Z(465)
    disc(m, g, brass, (0, dy, Z(585)), 0.17, 0.1, "Z", 12)
    disc(m, g, brass, (0, dy, Z(555)), 0.09, 0.2, "Z", 10)
    disc(m, g, brass, (0, dy, dz), 0.31, 0.3, "X", 20, 0.05)
    for side in (-1, 1):
        disc(m, g, CREAM, (side * 0.14, dy, dz), 0.23, 0.06, "X", 18, 0.0)
        for a in (-150, -110, -70, -30, 30, 70, 110, 150):
            m.add(g, IRON, box(0.012, 0.02, 0.05, 0), T(side * 0.175, dy, dz) @ R(a, "X") @ T(0, 0, 0.18))
        path(m, g, BLACK, [(side * 0.19, dy - 0.04, dz - 0.04), (side * 0.19, dy + 0.13, dz + 0.13)], 0.022, 5)
        disc(m, g, brass, (side * 0.19, dy, dz), 0.045, 0.04, "X", 8, 0.0)
    # Schlauch auf der Aussenseite
    start, low, end = (0.46, Y(945), Z(705)), (0.64, Y(1100), Z(870)), (0.4, Y(1215), Z(705))
    hose = bezier(start, (0.66, Y(985), Z(690)), low, 7) + bezier(low, (0.66, Y(1200), Z(800)), end, 6)[1:]
    path(m, g, "B59A6C", hose, 0.085, 8)
    for i in range(1, len(hose) - 1):
        tangent = (hose[i + 1] - hose[i - 1]).normalized()
        turn = Vector((0, 0, 1)).rotation_difference(tangent).to_matrix().to_4x4()
        m.add(g, "8A7148", torus(0.086, 0.016, 10, 4), Matrix.Translation(hose[i]) @ turn)
    for point in (start, end):
        disc(m, g, brass, point, 0.13, 0.14, "X", 10)
    # Griff und Abzug
    grip = [(Y(a), Z(b)) for a, b in ((968, 822), (1085, 818), (1100, 880), (1158, 985), (1152, 1048),
                                      (1045, 1065), (1018, 1028), (1052, 990), (1005, 905))]
    plate_yz(m, g, IRON, grip, 0, 0.36, 0.08)
    trig = m.group("abzug", (0, Y(985), Z(840)))
    plate_yz(m, trig, CREAM, [(Y(a), Z(b)) for a, b in ((945, 832), (990, 832), (985, 908), (932, 905), (935, 880))],
             0, 0.16, 0.04)
    for side in (-1, 1):
        for a, b in ((1043, 862), (1095, 998)):
            disc(m, g, "C9C0AA", (side * 0.2, Y(a), Z(b)), 0.07, 0.05, "X", 10, 0.01)
    flame = m.group("flamme", (0, Y(603), z))
    path(m, flame, "FF8C2A", [(0, Y(605), z), (0, Y(570), z + 0.01), (0, Y(512), z)], 0.1, 10, [0.07, 0.14, 0.01])
    ball(m, flame, "FFF0A0", (0, Y(578), z), (0.07, 0.13, 0.07), 8, 5)
    return m


# ---------------------------------------------------------------- Rucksack, vier Fuellstaende
def rucksack():
    m = Model("AUSR_rucksack")
    canvas, strap = "C98A45", "3A4054"
    for state in range(4):
        at = state * 4.2
        g = m.group("stufe%d" % (state + 1), (at, 0, 0))
        bulge = (0.0, 0.08, 0.15, 0.24)[state]
        height = (2.35, 2.45, 2.55, 2.6)[state]

        def body(bm, bulge=bulge):
            bmesh.ops.create_uvsphere(bm, u_segments=20, v_segments=12, radius=1)
            for v in bm.verts:
                c = v.co
                length = (abs(c.x) ** 4 + abs(c.y) ** 4 + abs(c.z) ** 4) ** 0.25
                c /= length
                belly = 1 + bulge * math.cos(c.z * math.pi / 2) - 0.08 * max(c.z, 0)
                c.x *= belly
                c.y *= belly

        m.add(g, canvas, body, T(at, 0, height / 2 + 0.05) @ S(1.02, 0.72, height / 2))
        top = height + 0.05
        if state < 3:
            lift = state * 0.04
            path(m, g, canvas, [(at - 1.02, -0.3, top - 0.02 + lift), (at + 1.02, -0.3, top - 0.02 + lift)], 0.27, 12)
            for side in (-1, 1):
                x = at + side * 1.04
                ring(m, g, "9C6532", (x, -0.3, top - 0.02 + lift), 0.15, 0.035, "X", 14, 5)
                ring(m, g, "9C6532", (x, -0.3, top - 0.02 + lift), 0.05, 0.03, "X", 10, 4)
        else:
            ring(m, g, canvas, (at, 0, top - 0.02), 0.72, 0.14, "Z", 22, 6)
        # Gurte (liegen am Ruecken der Figur an)
        front = -0.72 * (1 + bulge) - 0.05
        for side in (-1, 1):
            x = at + side * 0.52
            pts = bezier((x, front + 0.25, top - 0.45), (x, front - 0.4, top - 0.55), (x, front - 0.42, 1.0), 6)
            pts += bezier((x, front - 0.42, 1.0), (x, front - 0.45, 0.15), (x + 0.2, front + 0.2, 0.3), 6)[1:]
            path(m, g, strap, pts, 0.11, 6)
            ring(m, g, "8FA0BD", (x, front - 0.47, 0.82), 0.16, 0.045, "Y", 4, 4, R(45, "Y"))
        path(m, g, strap, [(at - 0.55, front - 0.03, top - 0.55), (at + 0.55, front - 0.03, top - 0.55)], 0.11, 6)
        for side in (-1, 1):
            for z, size in ((0.32, 0.34), (top - 0.45, 0.28)):
                x, y = at + side * 0.82, -0.66 * (1 + bulge * 0.6)
                block(m, g, "8FA0BD", (x, y, z), (size, 0.14, size), 0.08, R(side * 8, "Z"))
                ball(m, g, IRON, (x, y - 0.08, z), 0.05, 6, 4)
        block(m, g, canvas, (at + 1.02 * (1 + bulge), 0.05, 0.85), (0.22, 0.85, 0.9), 0.1)

        def cog(x, y, z, r):
            m.add(g, "F0BC48", gear(r * 0.74, r, 0.18, 8, 0.03), T(at + x, y, z) @ R(90, "X"), smooth=False)
            disc(m, g, "C98A2E", (at + x, y - 0.1, z), r * 0.34, 0.04, "Y", 12, 0.0)

        def pipe(x, y, z, lean):
            a = (at + x, y, z - 0.6)
            b = (at + x + lean, y, z + 0.45)
            rod(m, g, "8FA0BD", a, b, 0.17, 10)
            rod(m, g, "B8C4DA", b, (b[0] + lean * 0.18, y, b[2] + 0.2), 0.22, 10)
            rod(m, g, IRON, (b[0] + lean * 0.19, y, b[2] + 0.2), (b[0] + lean * 0.2, y, b[2] + 0.22), 0.13, 10)

        def coil(x, y, z, lean):
            helix(m, g, "3CA0E8", (at + x, y, z), 0.2, 0.55, 2.5, 0.055, 10, 5, R(lean, "Y"))

        if state == 1:
            cog(-0.1, -0.05, top + 0.3, 0.48)
        if state == 2:
            cog(-0.25, -0.05, top + 0.38, 0.5)
            pipe(0.35, 0.1, top + 0.3, 0.3)
            coil(0.7, -0.15, top - 0.05, 30)
        if state == 3:
            cog(-0.35, -0.45, top + 0.2, 0.46)
            cog(0.1, 0.3, top + 0.65, 0.44)
            pipe(-0.45, 0.15, top + 0.55, -0.2)
            pipe(0.25, -0.4, top, 0.25)
            coil(-0.85, -0.2, top - 0.05, -30)
            coil(0.68, -0.1, top, 28)
            path(m, g, "35C94A", [(at + 0.35, 0.15, top), (at + 0.55, 0.15, top + 0.8), (at + 0.65, 0.15, top + 1.15)],
                 0.2, 6, [0.22, 0.26, 0.01])
            for side in (-1, 1):
                rod(m, g, "8FA0BD", (at + side * 1.15, -0.2, 1.9), (at + side * 1.55, -0.25, 2.02), 0.05, 6)
                disc(m, g, "8FA0BD", (at + side * 1.55, -0.25, 2.02), 0.12, 0.09, "X", 6, 0.02)
    return m


# ---------------------------------------------------------------- Erste Beute, sechs Teile
BEUTE = ("muenze", "kern", "beinteil", "kaeferrad", "feder", "uhr")


def beute():
    m = Model("BEUTE_start")
    brass, gold = "E2A030", "F0BC48"
    for i, name in enumerate(BEUTE):
        x = i * 3.0
        g = m.group(name, (x, 0, 0))
        if name == "muenze":
            disc(m, g, brass, (x, 0, 1.0), 1.0, 0.36, "Y", 28, 0.06)
            ring(m, g, gold, (x, -0.19, 1.0), 0.84, 0.1, "Y", 28, 5)
            m.add(g, gold, gear(0.34, 0.46, 0.14, 8, 0.02), T(x, -0.2, 1.0) @ R(90, "X"), smooth=False)
            disc(m, g, brass, (x, -0.29, 1.0), 0.16, 0.05, "Y", 14, 0.01)
            for a in range(0, 360, 45):
                c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
                ball(m, g, gold, (x + 0.67 * c, -0.2, 1.0 + 0.67 * s), 0.055, 6, 4)
        elif name == "kern":
            ball(m, g, "3CC8FF", (x, 0, 1.0), 0.72, 18, 12)
            for turn in (R(14, "X") @ R(8, "Y"), R(66, "Y") @ R(24, "X"), R(-58, "Y") @ R(-22, "X"),
                         R(90, "X") @ R(38, "Y")):
                m.add(g, brass, torus(0.88, 0.09, 28, 6), T(x, 0, 1.0) @ turn @ S(1, 1, 1.6))
            for dx, dz in ((0, 0.62), (-0.62, -0.1), (0.62, -0.05), (0, -0.62)):
                ball(m, g, "8FA0BD", (x + dx, -0.7, 1.0 + dz), 0.09, 8, 5)
        elif name == "beinteil":
            upper, joint, lower = Vector((x + 0.45, 0, 1.95)), Vector((x - 0.3, 0, 1.05)), Vector((x + 0.3, 0, 0.3))
            for a, b, lo, hi in ((upper, joint, 0.0, 0.62), (joint, lower, 0.38, 1.0)):
                d = (b - a).normalized()
                length = (b - a).length
                turn = Vector((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4()
                mid = a + d * length * (lo + hi) / 2
                m.add(g, "E2AA46", box(0.74, 0.56, length * (hi - lo + 0.1), 0.16), Matrix.Translation(mid) @ turn,
                      smooth=False)
            for end in (upper, lower):
                disc(m, g, IRON, tuple(end), 0.3, 0.66, "Y", 14, 0.04)
                disc(m, g, "8FA0BD", (end[0], -0.36, end[2]), 0.17, 0.08, "Y", 6, 0.02)
            helix(m, g, CREAM, (joint[0], 0, joint[2] - 0.28), 0.22, 0.56, 4, 0.06, 10, 5)
            for dz in (-0.34, 0.34):
                disc(m, g, IRON, (joint[0], 0, joint[2] + dz), 0.24, 0.6, "Y", 12, 0.03)
                disc(m, g, "8FA0BD", (joint[0], -0.33, joint[2] + dz), 0.13, 0.08, "Y", 6, 0.02)
        elif name == "kaeferrad":
            m.add(g, "C86238", gear(0.82, 1.08, 0.4, 8, 0.06), T(x, 0, 1.08) @ R(90, "X"), smooth=False)
            ring(m, g, "A84E28", (x, -0.21, 1.08), 0.66, 0.06, "Y", 24, 5)
            ring(m, g, brass, (x, -0.24, 1.08), 0.32, 0.11, "Y", 18, 6)
            disc(m, g, "5A2C18", (x, -0.21, 1.08), 0.23, 0.04, "Y", 16, 0.0)
            for a in range(22, 360, 45):
                c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
                ball(m, g, gold, (x + 0.5 * c, -0.23, 1.08 + 0.5 * s), 0.07, 6, 4)
        elif name == "feder":
            for z in (0.18, 2.02):
                disc(m, g, CREAM, (x, 0, z), 0.68, 0.34, "Z", 24, 0.1)
            helix(m, g, "6EBEE6", (x, 0, 0.4), 0.55, 1.42, 4.2, 0.12, 14, 6)
            for z in (1.95, 0.3):
                block(m, g, IRON, (x + 0.35, -0.6, z), (0.22, 0.14, 0.46), 0.05)
                ball(m, g, "8FA0BD", (x + 0.35, -0.69, z), 0.06, 6, 4)
        else:
            cream = "F0DC96"
            disc(m, g, cream, (x, 0, 0.95), 0.96, 0.44, "Y", 30, 0.14)
            ring(m, g, brass, (x, -0.23, 0.95), 0.76, 0.07, "Y", 30, 6)
            ball(m, g, "50DC78", (x, -0.16, 0.95), (0.72, 0.16, 0.72), 22, 8)
            for a in range(0, 360, 30):
                m.add(g, IRON, box(0.04, 0.02, 0.12, 0), T(x, -0.32, 0.95) @ R(a, "Y") @ T(0, 0, 0.56))
            path(m, g, BLACK, [(x - 0.34, -0.36, 1.17), (x, -0.36, 0.95), (x + 0.45, -0.36, 1.28)], 0.035, 5)
            ball(m, g, BLACK, (x, -0.36, 0.95), 0.08, 8, 5)
            disc(m, g, brass, (x, 0, 2.02), 0.16, 0.26, "Z", 12)
            disc(m, g, gold, (x, 0, 2.16), 0.23, 0.14, "Z", 14)
            ring(m, g, brass, (x, 0, 2.48), 0.27, 0.075, "Y", 18, 6)
    return m


# ---------------------------------------------------------------- Wuesten-Bausatz, acht Teile
WUESTE = ("kaktus", "stachelbusch", "federgras", "palme", "felsen", "zahnrad", "zaun", "laterne")


def wueste():
    m = Model("LAND_wueste")
    green, leaf, wood, dark = "35A83C", "5E9950", "A86E38", "7C4E26"
    for i, name in enumerate(WUESTE):
        x = i * 16.0
        g = m.group(name, (x, 0, 0))
        if name == "kaktus":
            block(m, g, "8FA0BD", (x, 0, 0.2), (4.6, 4.0, 0.4), 0.12)

            def ribbed(bm):
                bmesh.ops.create_uvsphere(bm, u_segments=20, v_segments=10, radius=1)
                for v in bm.verts:
                    a = math.atan2(v.co.y, v.co.x)
                    f = 1 - 0.07 * (0.5 - 0.5 * math.cos(a * 10))
                    v.co.x *= f
                    v.co.y *= f
                    v.co.z = math.copysign(abs(v.co.z) ** 0.8, v.co.z)

            m.add(g, green, ribbed, T(x, 0, 3.6) @ S(2.1, 1.9, 3.4))
            for side, z in ((-1, 3.9), (1, 3.0)):
                path(m, g, green, [(x + side * 1.6, 0, z - 0.5), (x + side * 2.9, 0, z - 0.4),
                                   (x + side * 3.15, 0, z + 0.5), (x + side * 3.15, 0, z + 1.5)], 0.72, 10,
                     [0.6, 0.72, 0.72, 0.62])
                ball(m, g, green, (x + side * 3.15, 0, z + 1.5), 0.62, 10, 7)
            for row, z in enumerate((1.6, 2.7, 3.8, 4.9, 5.9)):
                for j in range(10):
                    a = math.radians(j * 36 + row * 18)
                    f = max(1 - ((z - 3.6) / 3.5) ** 2, 0.05) ** 0.4
                    p = Vector((x + 2.05 * f * math.cos(a), 1.86 * f * math.sin(a), z))
                    n = Vector((math.cos(a), math.sin(a), (z - 3.6) * 0.18)).normalized()
                    rod(m, g, "C9D2E4", p, p + n * 0.34, 0.12, 5, 0.01)
            for side, lean in ((-1, -22), (1, 18)):
                turn = T(x + side * 0.9, 0, 6.75) @ R(lean, "Y")
                m.add(g, "8FA0BD", cyl(0.34, 0.9, 10), turn @ T(0, 0, 0.2))
                for z in (0.05, 0.25, 0.45):
                    m.add(g, IRON, torus(0.34, 0.055, 10, 4), turn @ T(0, 0, z))
                m.add(g, "B8C4DA", cyl(0.66, 0.36, 14, bevel=0.1), turn @ T(0, 0, 0.82))
                m.add(g, IRON, box(1.0, 0.16, 0.06, 0), turn @ T(0, 0, 1.01))
        elif name == "stachelbusch":
            block(m, g, "8FA0BD", (x, 0, 0.18), (3.6, 3.2, 0.36), 0.12)
            leaves = ([(a, 68, 4.6) for a in range(0, 360, 45)] + [(a, 42, 4.8) for a in range(22, 360, 60)]
                      + [(a, 16, 5.2) for a in range(0, 360, 120)] + [(0, 0, 6.0)])
            for j, (a, lean, length) in enumerate(leaves):
                turn = T(x, 0, 0.3) @ R(a, "Z") @ R(lean, "Y")
                pts = [turn @ Vector(p) for p in ((0, 0, 0), (0, 0, length * 0.4), (0, 0, length))]
                m.add(g, leaf if j % 2 else "6FAE5C", sweep(pts, [0.34, 0.52, 0.02], 4), smooth=False)
                ball(m, g, "B8C4DA", tuple(turn @ Vector((0, -0.34, length * 0.36))), 0.09, 6, 4)
        elif name == "federgras":
            block(m, g, "B5A06A", (x, 0, 0.18), (3.6, 3.2, 0.36), 0.12)
            stems = ((-0.8, 0, -62, 0, 3.8), (-0.4, 0.5, -28, 0, 4.6), (0.1, -0.2, 4, 0, 6.0),
                     (0.6, 0.4, 36, 0, 4.4), (0.9, -0.3, 64, 0, 3.0), (-0.2, -0.6, -12, 30, 3.0))
            for j, (dx, dy, lean, side, height) in enumerate(stems):
                helix(m, g, "4CB84A" if j % 2 == 0 else "D4A24A", (x + dx, dy, 0.35), 0.48, height, height * 1.5,
                      0.15, 12, 6, R(lean, "Y") @ R(side, "X"))
        elif name == "palme":
            trunk = "C09454"
            block(m, g, trunk, (x, 0, 0.25), (3.2, 2.8, 0.5), 0.14)
            spine = bezier((x + 0.4, 0, 0.4), (x + 0.9, 0, 5.0), (x - 0.5, 0, 9.4), 8)
            for j in range(8):
                rod(m, g, trunk, spine[j], spine[j + 1], 1.02 - j * 0.04, 10, 0.8 - j * 0.04)
                wide = 0.66 - j * 0.033
                ball(m, g, "8A6530", tuple(spine[j + 1]), (wide, wide, 0.16), 10, 5)
            top = spine[-1]
            for dy in (-0.55, 0.55):
                ball(m, g, "B98A2E", (top.x, dy, top.z - 0.45), 0.55, 10, 7)
            for j, a in enumerate((8, 55, 100, 145, 188, 235, 285, 330)):
                turn = Matrix.Translation(top) @ R(a, "Z")
                pts = [turn @ Vector(p) for p in bezier((0, 0, 0.2), (2.8, 0, 2.9), (5.2, 0, -1.9), 7)]

                def blade(bm, pts=pts, turn=turn):
                    across = turn.to_3x3() @ Vector((0, 1, 0))
                    wide = (0.25, 0.85, 1.25, 1.3, 1.1, 0.85, 0.5, 0.05)
                    rows = []
                    for t, (p, w) in enumerate(zip(pts, wide)):
                        edge = w * (1.0 if t % 2 else 0.82)
                        rows.append([bm.verts.new(p + across * edge - Vector((0, 0, 0.25 * w))),
                                     bm.verts.new(p + Vector((0, 0, 0.12))),
                                     bm.verts.new(p - across * edge - Vector((0, 0, 0.25 * w)))])
                    for r0, r1 in zip(rows, rows[1:]):
                        bm.faces.new((r0[0], r0[1], r1[1], r1[0]))
                        bm.faces.new((r0[1], r0[2], r1[2], r1[1]))
                    ret = bmesh.ops.extrude_face_region(bm, geom=bm.faces[:])
                    bmesh.ops.translate(bm, verts=[v for v in ret["geom"] if isinstance(v, bmesh.types.BMVert)],
                                        vec=(0, 0, -0.1))

                m.add(g, "3FB84A" if j % 2 else "57CC52", blade, smooth=False)
        elif name == "felsen":
            def rock(at, size, angle, seed):
                def build(bm):
                    bmesh.ops.create_cube(bm, size=1)
                    for n, v in enumerate(bm.verts):
                        v.co *= 1 + ((n * 37 + seed * 11) % 9 - 4) / 34
                        if v.co.z > 0:
                            v.co.x *= 0.68
                            v.co.y *= 0.68
                    bm.transform(S(*size))
                    bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(size) * 0.16, segments=1, affect="EDGES")
                m.add(g, "D88A4C", build, T(*at) @ R(angle, "Z"), smooth=False)

            rock((x + 0.2, 0.3, 3.0), (5.0, 4.4, 6.0), 18, 1)
            rock((x - 2.3, -1.2, 1.3), (3.0, 2.8, 2.6), -14, 2)
            rock((x + 2.8, -0.2, 1.5), (2.4, 2.6, 3.0), 30, 3)
            rock((x - 0.2, -2.4, 0.8), (2.2, 1.8, 1.6), 8, 4)
            rock((x + 2.2, -2.8, 0.35), (1.2, 1.0, 0.7), 40, 5)
            for p in ((-1.0, -2.0, 4.4), (1.2, -1.9, 4.0), (-3.0, -2.6, 1.8), (3.2, -1.6, 2.3), (0.2, -1.6, 5.7)):
                ball(m, g, "A85E30", (x + p[0], p[1], p[2]), 0.14, 6, 4)
        elif name == "zahnrad":
            brass, z = "D9A43C", 2.4

            def annulus(bm):
                pts = []
                for t in range(16):
                    for frac, r in ((0.0, 4.3), (0.18, 5.1), (0.55, 5.1), (0.72, 4.3)):
                        pts.append((2 * math.pi * (t + frac) / 16, r))
                n = len(pts)
                rows = [[bm.verts.new((r * math.cos(a), r * math.sin(a), h)) for a, r in pts] for h in (-0.5, 0.5)]
                inner = [[bm.verts.new((3.3 * math.cos(a), 3.3 * math.sin(a), h)) for a, _ in pts] for h in (-0.5, 0.5)]
                for i2 in range(n):
                    j2 = (i2 + 1) % n
                    bm.faces.new((rows[0][i2], rows[0][j2], rows[1][j2], rows[1][i2]))
                    bm.faces.new((inner[0][j2], inner[0][i2], inner[1][i2], inner[1][j2]))
                    bm.faces.new((rows[1][i2], rows[1][j2], inner[1][j2], inner[1][i2]))
                    bm.faces.new((rows[0][j2], rows[0][i2], inner[0][i2], inner[0][j2]))

            m.add(g, brass, annulus, T(x, 0, z) @ R(90, "X"), smooth=False)
            ring(m, g, "C08C2E", (x, 0, z), 1.35, 0.42, "Y", 24, 8)
            for a in range(0, 360, 60):
                d = Vector((math.cos(math.radians(a)), 0, math.sin(math.radians(a))))
                rod(m, g, brass, Vector((x, 0, z)) + d * 1.5, Vector((x, 0, z)) + d * 3.4, 0.36, 8)
            for a in range(30, 360, 60):
                c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
                ball(m, g, "F0BC48", (x + 1.35 * c, -0.4, z + 1.35 * s), 0.16, 6, 4)
            m.add(g, "EDC77A", dome_part(-1.0, 1.0, 0.0, 24, 10), T(x, 0, 0) @ S(6.4, 3.6, 0.9))
            clip(m, g, "D9A43C", "C08C2E")
            for p in ((-4.2, -1.8, 0.6), (3.4, -2.4, 0.5)):
                ball(m, g, "C9A060", (x + p[0], p[1], p[2]), (0.45, 0.4, 0.25), 8, 5)
        elif name == "zaun":
            for j, px in enumerate((-3.6, 0.0, 3.6)):
                block(m, g, wood, (x + px, 0, 2.7), (0.95, 0.8, 5.4 + j * 0.2), 0.12, R((-4, 2, 5)[j], "Y"))
                for z in (1.55, 3.6):
                    disc(m, g, "8FA0BD", (x + px, -0.62, z), 0.25, 0.16, "Y", 10, 0.03)
                    block(m, g, IRON, (x + px, -0.72, z), (0.34, 0.04, 0.07), 0, R(40, "Y"))
            for z in (1.55, 3.6):
                block(m, g, "B97F44", (x, -0.3, z), (9.4, 0.4, 0.8), 0.08, R(-2.5, "Y"))
        else:
            gold, glass = "E2B04A", "FFF0A0"
            block(m, g, wood, (x + 1.6, 0, 4.6), (1.0, 1.0, 9.2), 0.12)
            for z in (1.6, 7.6):
                block(m, g, IRON, (x + 1.6, 0, z), (1.35, 1.35, 1.1), 0.12)
                for side in (-1, 1):
                    disc(m, g, "8FA0BD", (x + 1.6 + side * 0.35, -0.72, z), 0.17, 0.12, "Y", 8, 0.02)
            block(m, g, dark, (x + 0.2, 0, 8.5), (3.4, 0.55, 0.55), 0.1)
            rod(m, g, dark, (x + 1.3, 0, 6.9), (x + 0.1, 0, 8.3), 0.22, 6)
            ring(m, g, gold, (x - 1.0, 0, 7.75), 0.46, 0.13, "Y", 16, 6)
            path(m, g, gold, [(x - 1.0, 0, 7.3), (x - 1.0, 0, 6.6)], 0.14, 8)
            m.add(g, gold, cyl(1.5, 1.0, 4, 0.5), T(x - 1.0, 0, 6.05) @ R(45, "Z"), smooth=False)
            block(m, g, gold, (x - 1.0, 0, 5.45), (2.3, 2.3, 0.28), 0.08)
            block(m, g, glass, (x - 1.0, 0, 4.3), (1.6, 1.6, 2.1), 0.05)
            for dx in (-0.85, 0.85):
                for dy in (-0.85, 0.85):
                    block(m, g, gold, (x - 1.0 + dx, dy, 4.3), (0.22, 0.22, 2.2), 0.04)
            block(m, g, gold, (x - 1.0, 0, 3.12), (2.1, 2.1, 0.34), 0.08)
            block(m, g, gold, (x - 1.0, 0, 2.85), (1.5, 1.5, 0.22), 0.06)
    return m


# ---------------------------------------------------------------- Zahnrad-Kaefer
def zahnradkaefer():
    m = Model("CogBeetle")
    k = 5 / 446
    Z = lambda py: (978 - py) * k
    shell, brass, gold = "C86238", "D9A43C", "E8B44A"
    g = m.group("rumpf", (0, 0, Z(800)))
    cz, rx, ry, rz = Z(770), 2.48, 2.8, 2.2
    m.add(g, shell, dome_part(-1.0, 1.0, -0.02, 24, 14), T(0, 0.15, cz) @ S(rx, ry, rz))
    m.add(g, "A84E28", torus(1.0, 0.04, 36, 5), T(0, 0.15, cz) @ S(rx, ry, 3.2))
    m.add(g, shell, sphere(20, 10), T(0, 0.15, cz - 0.02) @ S(rx * 0.83, ry * 0.83, 1.15))
    angles = [math.radians(d) for d in range(-84, 85, 12)]
    path(m, g, "7A2E14", [(0, 0.15 + ry * math.sin(a), cz + rz * math.cos(a)) for a in angles], 0.035, 4)
    path(m, g, "7A2E14", [(rx * math.sin(a), 0.15, cz + rz * math.cos(a)) for a in angles], 0.035, 4)

    def rivet(az, el):
        a, e = math.radians(az), math.radians(el)
        ball(m, g, "B8C4DA", (rx * math.cos(e) * math.cos(a) * 1.01, 0.15 + ry * math.cos(e) * math.sin(a) * 1.01,
                              cz + rz * math.sin(e) * 1.01), 0.12, 8, 5)

    for az in (7, 83, 97, 173, -7, -173, -83, -97):
        for el in (14, 34, 52):
            rivet(az, el)
    for az in range(30, 360, 30):
        rivet(az, 8)
    cog = m.group("zahnrad", (0, 0.15, Z(585)))
    m.add(cog, brass, gear(1.05, 1.38, 0.8, 8, 0.08), T(0, 0.15, Z(585)), smooth=False)
    ring(m, cog, gold, (0, 0.15, Z(585) + 0.42), 0.72, 0.1, "Z", 20, 5)
    disc(m, cog, brass, (0, 0.15, Z(585) + 0.42), 0.3, 0.2, "Z", 14)
    # Kopf
    head = m.group("kopf", (0, -1.9, Z(770)))
    before = {key: len(bm.verts) for key, bm in m.meshes.items()}
    block(m, head, IRON, (0, -2.45, Z(772)), (2.5, 1.15, 1.75), 0.5)
    block(m, head, "8FA0BD", (0, -3.05, Z(825)), (0.95, 0.14, 0.5), 0.08)
    for x in (-0.22, 0.0, 0.22):
        block(m, head, BLACK, (x, -3.13, Z(825)), (0.1, 0.05, 0.3), 0.02)
    for side in (-1, 1):
        x = side * 0.69
        ring(m, head, "F0BC48", (x, -3.05, Z(765)), 0.42, 0.11, "Y", 18, 6)
        ball(m, head, "C87A20", (x, -3.02, Z(765)), (0.38, 0.14, 0.38), 14, 8)
        ball(m, head, BLACK, (x - side * 0.04, -3.15, Z(768)), (0.19, 0.06, 0.19), 10, 6)
        ball(m, head, WHITE, (x - side * 0.14, -3.22, Z(752)), (0.07, 0.04, 0.07), 8, 5)
        block(m, head, NAVY2, (side * 0.66, -3.14, Z(718)), (1.05, 0.34, 0.3), 0.08, R(-side * 22, "Y"))
    shift(m, before, (0, 0.3, 0))
    # Zangen
    for side, name in ((-1, "zange_l"), (1, "zange_r")):
        c = m.group(name, (side * 1.0, -2.3, Z(835)))
        path(m, c, brass, [(side * 1.05, -2.2, Z(820)), (side * 1.45, -2.85, Z(850))], 0.2, 8)
        ball(m, c, IRON, (side * 1.5, -2.9, Z(855)), 0.36, 10, 7)
        block(m, c, gold, (side * 1.4, -3.0, Z(880)), (0.85, 0.9, 0.7), 0.22, R(side * 12, "Z"))
        for dz, way in ((0.3, -1), (-0.28, 1)):
            base = Vector((side * 1.3, -3.3, Z(885) + dz))
            tip = bezier(base, base + Vector((-side * 0.1, -0.6, -way * 0.05)),
                         base + Vector((-side * 0.45, -0.6, way * 0.24)), 6)
            m.add(c, gold, sweep(tip, (0.3, 0.3, 0.27, 0.22, 0.17, 0.12, 0.05), 7), smooth=False)
        ball(m, c, "8FA0BD", (side * 1.4, -3.46, Z(875)), 0.11, 8, 5)
    # sechs Beine
    for side in (-1, 1):
        for i, (hy, fy) in enumerate(((-1.2, -1.75), (0.2, 0.3), (1.5, 2.0))):
            leg = m.group("bein_%s%d" % ("l" if side < 0 else "r", i + 1), (side * 1.5, hy, Z(850)))
            hip = (side * 1.55, hy, Z(852))
            knee = (side * (2.15, 2.65, 2.35)[i], (hy + fy) / 2, Z(858))
            foot = (side * (2.4, 2.95, 2.6)[i], fy, 0.3)
            ring(m, leg, brass, (side * 1.62, hy, Z(848)), 0.27, 0.09, "X", 12, 5)
            rod(m, leg, IRON, hip, knee, 0.27, 8)
            rod(m, leg, IRON, knee, foot, 0.3, 8)
            for p, r in ((hip, 0.27), (knee, 0.32)):
                disc(m, leg, IRON, p, r, 0.42, "Y", 12, 0.05)
                disc(m, leg, "8FA0BD", (p[0], p[1] - 0.23, p[2]), r * 0.42, 0.05, "Y", 8, 0.0)
            m.add(leg, NAVY2, cyl(0.43, 0.34, 12, 0.22, bevel=0.06), T(foot[0], foot[1], 0.18))
    return m


# ---------------------------------------------------------------- Sprungfeder
def sprungfeder():
    m = Model("SpringJumper")
    k = 6 / 710
    Z = lambda py: (1118 - py) * k
    blue = "6EBEE6"
    g = m.group("rumpf", (0, 0, Z(915)))
    cz, r = Z(713), 1.73
    ball(m, g, blue, (0, 0, cz), r, 24, 16)
    q = r * 1.003

    def meridian(az):
        a = math.radians(az)
        return [(q * math.cos(e) * math.sin(a), -q * math.cos(e) * math.cos(a), cz + q * math.sin(e))
                for e in (math.radians(d) for d in range(-78, 79, 12))]

    for az in (48, -48, 132, -132, 90, -90):
        path(m, g, "2E6C94", meridian(az), 0.022, 4)
    path(m, g, "2E6C94", [(q * math.sin(a), -q * math.cos(a), cz - 0.02)
                          for a in (math.radians(d) for d in range(55, 306, 10))], 0.022, 4)
    for az in (40, -40, 140, -140):
        for e in (-42, -14, 18, 46):
            a, el = math.radians(az), math.radians(e)
            ball(m, g, "B8C4DA", (r * math.cos(el) * math.sin(a), -r * math.cos(el) * math.cos(a), cz + r * math.sin(el)),
                 0.07, 6, 4)

    def surface(x, z):
        return -math.sqrt(max(r * r - x * x - (z - cz) ** 2, 0.05))

    for side in (-1, 1):
        x, z = side * 0.73, Z(697)
        turn = R(-side * 24, "Z")
        place = T(x, surface(x, z) - 0.02, z) @ turn
        m.add(g, "F0BC48", torus(0.5, 0.11, 22, 6), place @ R(90, "X"))
        m.add(g, "F7F0C0", sphere(16, 10), place @ S(0.47, 0.2, 0.47))
        m.add(g, BLACK, sphere(10, 7), place @ T(-side * 0.03, -0.19, -0.03) @ S(0.19, 0.07, 0.19))
        m.add(g, WHITE, sphere(8, 5), place @ T(-0.1, -0.26, 0.05) @ S(0.06, 0.03, 0.06))
        block(m, g, IRON, (side * 0.76, surface(side * 0.76, Z(598)) - 0.05, Z(598)), (0.82, 0.24, 0.24), 0.09,
              turn @ R(side * 14, "Y"))
    mouth = [(0.68 * math.cos(math.radians(a)), 0.55 * math.sin(math.radians(a))) for a in range(180, 361, 15)]
    my = surface(0, Z(800)) - 0.02
    m.add(g, BLACK, extrude_xy(mouth, 0.3), T(0, my + 0.05, Z(780)) @ R(90, "X"), smooth=False)
    block(m, g, WHITE, (0, my - 0.11, Z(793)), (0.95, 0.06, 0.16), 0.02)
    ball(m, g, "B8C4DA", (0, my - 0.1, Z(832)), (0.3, 0.08, 0.14), 10, 6)
    # Kappe und Propeller
    m.add(g, "8FA0BD", cyl(0.42, 0.24, 16, 0.3, bevel=0.04), T(0, 0, Z(515)))
    rod(m, g, "8FA0BD", (0, 0, Z(510)), (0, 0, Z(455)), 0.11, 8)
    prop = m.group("propeller", (0, 0, Z(448)))
    disc(m, prop, CREAM, (0, 0, Z(448)), 0.24, 0.24, "Z", 14)
    ball(m, prop, "E8B44A", (0, 0, Z(422)), (0.16, 0.16, 0.13), 10, 7)
    for side in (-1, 1):
        ball(m, prop, CREAM, (side * 0.85, 0, Z(448)), (0.7, 0.3, 0.09), 14, 8)
        ball(m, prop, CREAM, (0, side * 0.85, Z(448)), (0.3, 0.7, 0.09), 14, 8)
    # Flossen
    for side, name in ((-1, "flosse_l"), (1, "flosse_r")):
        fin = m.group(name, (side * 1.68, 0, Z(780)))
        disc(m, fin, IRON, (side * 1.68, 0, Z(780)), 0.4, 0.28, "X", 16, 0.07)
        m.add(fin, CREAM, sphere(14, 9), T(side * 2.04, -0.05, Z(822)) @ R(side * 42, "Y") @ S(0.24, 0.2, 0.62))
        ball(m, fin, "8FA0BD", (side * 1.86, -0.12, Z(780)), 0.14, 8, 5)
    # Feder und Teller
    disc(m, g, NAVY2, (0, 0, Z(915)), 0.72, 0.2, "Z", 18, 0.05)
    spring = m.group("feder", (0, 0, Z(1055)))
    helix(m, spring, "8FA0BD", (0, 0, Z(1062)), 0.52, Z(925) - Z(1062), 4, 0.11, 16, 7)
    foot = m.group("teller", (0, 0, 0))
    disc(m, foot, CREAM, (0, 0, 0.16), 1.22, 0.3, "Z", 28, 0.08)
    disc(m, foot, IRON, (0, 0, 0.36), 1.14, 0.18, "Z", 28, 0.07)
    disc(m, foot, NAVY2, (0, 0, 0.5), 0.62, 0.12, "Z", 18, 0.03)
    return m


# ---------------------------------------------------------------- Staubwirbel
def staubwirbel():
    m = Model("DustDevilBot")
    k = 6 / 669
    Z = lambda py: (1077 - py) * k
    orange, tan, steel, navy = "FF8A1F", "B4966E", "8FA0BD", "3A4358"
    g = m.group("rumpf", (0, 0, Z(860)))
    m.add(g, tan, cyl(1.42, Z(625) - Z(860), 24, 1.76, bevel=0.06), T(0, 0, (Z(625) + Z(860)) / 2))
    rod(m, g, tan, (0, 0, Z(860)), (0, 0, Z(1000)), 0.55, 14, 0.3)
    disc(m, g, IRON, (0, 0, Z(826)), 1.6, 0.42, "Z", 24, 0.06)

    def band_rivets(group, radius, z, size=0.1, start=0):
        for a in range(start, 360, 30):
            x, y = radius * math.cos(math.radians(a)), radius * math.sin(math.radians(a))
            ball(m, group, "B8C4DA", (x, y, z), size, 8, 5)

    band_rivets(g, 1.6, Z(826))
    # Brille mit Kreisel-Augen
    for side in (-1, 1):
        x, z, y = side * 0.66, Z(748), -1.6
        ring(m, g, steel, (x, y - 0.1, z), 0.46, 0.14, "Y", 20, 7)
        disc(m, g, "F7F0C0", (x, y - 0.06, z), 0.42, 0.2, "Y", 18, 0.02)
        spiral = [(x + side * (0.03 + 0.017 * i) * math.cos(i * 0.62), y - 0.18,
                   z + (0.03 + 0.017 * i) * math.sin(i * 0.62)) for i in range(18)]
        path(m, g, BLACK, spiral, 0.028, 4)
        block(m, g, "8A6E46", (side * 0.68, y - 0.2, Z(690)), (0.92, 0.28, 0.24), 0.07, R(-side * 24, "Y"))
    block(m, g, navy, (0, -1.62, Z(745)), (0.5, 0.2, 0.42), 0.1)
    # Kreisel unten
    disc(m, g, tan, (0, 0, Z(866)), 1.12, 0.22, "Z", 22, 0.04)
    disc(m, g, IRON, (0, 0, Z(903)), 1.02, 0.46, "Z", 22, 0.1)
    band_rivets(g, 1.03, Z(903), 0.08, 15)
    disc(m, g, IRON, (0, 0, Z(962)), 0.72, 0.4, "Z", 20, 0.1)
    band_rivets(g, 0.73, Z(962), 0.07)
    m.add(g, steel, cyl(0.36, Z(990) - Z(1010), 14, 0.42, bevel=0.03), T(0, 0, (Z(990) + Z(1010)) / 2))
    m.add(g, steel, cyl(0.03, Z(1008) - Z(1077), 14, 0.33), T(0, 0, (Z(1008) + Z(1077)) / 2))
    # Krone: Ring mit vier Schaufeln
    top = m.group("krone", (0, 0, Z(610)))
    disc(m, top, orange, (0, 0, Z(610)), 1.92, Z(575) - Z(648), "Z", 28, 0.12)
    band_rivets(top, 1.93, Z(625), 0.12, 15)
    m.add(top, tan, dome_part(-1.0, 1.0, 0.0, 24, 10), T(0, 0, Z(578)) @ S(1.66, 1.66, 0.45))
    disc(m, top, orange, (0, 0, Z(520)), 0.56, 0.36, "Z", 18, 0.08)
    band_rivets(top, 0.57, Z(525), 0.06)
    rod(m, top, tan, (0, 0, Z(505)), (0, 0, Z(470)), 0.14, 8)
    to_xz = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
    for a in (0, 90, 180, 270):
        turn = R(a, "Z")
        plate = [(-2.55, Z(636)), (-2.42, Z(575)), (-1.98, Z(528)), (-1.78, Z(545)), (-1.86, Z(600))]
        m.add(top, steel, extrude_xy(plate, 0.34, 0.08), turn @ to_xz, smooth=False)
        m.add(top, steel, box(0.2, 0.14, 0.75, 0.05), turn @ T(-1.95, 0, Z(605)), smooth=False)
    lamp = m.group("lampe", (0, 0, Z(445)))
    ball(m, lamp, "FF783C", (0, 0, Z(445)), 0.36, 16, 10)
    # Arme mit Klauen
    for side, name in ((-1, "arm_l"), (1, "arm_r")):
        a = m.group(name, (side * 1.72, 0, Z(728)))
        disc(m, a, IRON, (side * 1.72, 0, Z(728)), 0.45, 0.3, "X", 16, 0.07)
        ball(m, a, tan, (side * 1.86, 0, Z(728)), 0.3, 10, 7)
        elbow = (side * 2.34, -0.1, Z(815))
        wrist = (side * 2.05, -0.3, Z(905))
        rod(m, a, steel, (side * 1.9, 0, Z(735)), elbow, 0.13, 8)
        disc(m, a, tan, elbow, 0.22, 0.34, "Y", 12, 0.04)
        rod(m, a, tan, elbow, wrist, 0.28, 10, 0.3)
        disc(m, a, steel, (wrist[0], -0.34, Z(925)), 0.18, 0.3, "Y", 10, 0.03)
        for way in (-1, 1):
            base = Vector((wrist[0], -0.32, Z(925)))
            claw = bezier(base, base + Vector((way * 0.55, 0, -0.2)), base + Vector((way * 0.14, 0, -0.62)), 6)
            m.add(a, tan, sweep(claw, (0.2, 0.21, 0.2, 0.17, 0.14, 0.1, 0.05), 6), smooth=False)
    return m


# ---------------------------------------------------------------- Uhrwerk-Heiler
def heiler():
    m = Model("ClockMender")
    k = 5 / 968
    Z = lambda py: (1243 - py) * k
    cream, brass, steel, green = "F0DC96", "D9A43C", "8FA0BD", "50DC78"
    g = m.group("rumpf", (0, 0, Z(935)))
    cz, rx, ry, rz = Z(706), 0.98, 0.95, Z(478) - Z(706)

    def egg(bm):
        bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=16, radius=1)
        for v in bm.verts:
            length = (abs(v.co.x) ** 2.3 + abs(v.co.y) ** 2.3 + abs(v.co.z) ** 2.3) ** (1 / 2.3)
            v.co /= length

    m.add(g, cream, egg, T(0, 0, cz) @ S(rx, ry, rz))
    m.add(g, IRON, torus(1.0, 0.04, 36, 5), T(0, 0, Z(692)) @ S(rx * 0.99, ry * 0.99, 1.6))
    for az in (45, -45, 135, -135):
        a = math.radians(az)
        seam = []
        for step in range(-4, 5):
            z = cz + rz * step / 4.6
            f = max(1 - abs((z - cz) / rz) ** 2.3, 0.02) ** (1 / 2.3) * 1.004
            u, v = math.sin(a + 0.16), -math.cos(a + 0.16)
            n = (abs(u) ** 2.3 + abs(v) ** 2.3) ** (1 / 2.3)
            seam.append((rx * u / n * f, ry * v / n * f, z))
        path(m, g, "B59A5A", seam, 0.018, 4)

    def front(x, z):
        v = max(1 - abs(x / rx) ** 2.3 - abs((z - cz) / rz) ** 2.3, 0.02)
        return -ry * v ** (1 / 2.3)

    for az in (45, -45, 135, -135):
        a = math.radians(az)
        for py in (520, 580, 660, 725, 800, 870):
            z = Z(py)
            f = max(1 - abs((z - cz) / rz) ** 2.3, 0.02) ** (1 / 2.3)
            u, v = math.sin(a), -math.cos(a)
            n = (abs(u) ** 2.3 + abs(v) ** 2.3) ** (1 / 2.3)
            ball(m, g, steel, (rx * u / n * f, ry * v / n * f, z), 0.05, 6, 4)
    for side in (-1, 1):
        x, z = side * 0.39, Z(603)
        y = front(x, z) - 0.03
        ring(m, g, brass, (x, y - 0.04, z), 0.27, 0.05, "Y", 20, 6)
        ball(m, g, "C8F0C8", (x, y + 0.02, z), (0.25, 0.11, 0.25), 14, 8)
        ball(m, g, "1E6432", (x, y - 0.08, z - 0.03), (0.11, 0.04, 0.11), 10, 6)
        ball(m, g, WHITE, (x - 0.04, y - 0.12, z + 0.02), (0.035, 0.02, 0.035), 6, 4)
        block(m, g, cream, (x, y - 0.11, z + 0.13), (0.45, 0.06, 0.14), 0.02)
        block(m, g, IRON, (side * 0.43, front(side * 0.43, Z(532)) - 0.03, Z(532)), (0.42, 0.14, 0.11), 0.05,
              R(side * 14, "Y"))
        path(m, g, brass, [(side * 0.66, y - 0.02, z), (side * 0.99, -0.45, z + 0.02)], 0.035, 5)
        # Plus-Abzeichen an den Seiten
        disc(m, g, brass, (side * 0.98, 0.02, Z(608)), 0.34, 0.14, "X", 20, 0.03)
        for size in ((0.08, 0.14, 0.42), (0.08, 0.42, 0.14)):
            block(m, g, green, (side * 1.07, 0.02, Z(608)), size, 0.02)
    path(m, g, brass, [(-0.13, front(0, Z(603)) - 0.06, Z(598)), (0.13, front(0, Z(603)) - 0.06, Z(598))], 0.03, 5)
    for side in (-1, 1):
        ball(m, g, "C9C0AA", (side * 0.13, front(0, Z(655)) - 0.06, Z(655)), (0.17, 0.07, 0.08), 10, 6)
    ball(m, g, BLACK, (0, front(0, Z(675)) - 0.02, Z(672)), (0.09, 0.05, 0.05), 8, 5)
    # Uhr am Bauch
    cy, cz2 = front(0, Z(815)) - 0.02, Z(815)
    disc(m, g, CREAM, (0, cy + 0.03, cz2), 0.43, 0.1, "Y", 24, 0.0)
    ring(m, g, brass, (0, cy - 0.02, cz2), 0.46, 0.08, "Y", 26, 6)
    for a in range(0, 360, 30):
        m.add(g, IRON, box(0.018, 0.012, 0.07, 0), T(0, cy - 0.04, cz2) @ R(a, "Y") @ T(0, 0, 0.32))
    hands = m.group("zeiger", (0, cy - 0.06, cz2))
    path(m, hands, brass, [(-0.2, cy - 0.06, cz2 + 0.13), (0, cy - 0.06, cz2), (0.27, cy - 0.06, cz2 + 0.18)], 0.026, 5)
    ball(m, hands, brass, (0, cy - 0.07, cz2), 0.055, 8, 5)
    # Lampe
    disc(m, g, brass, (0, 0, Z(468)), 0.27, 0.16, "Z", 16, 0.04)
    rod(m, g, steel, (0, 0, Z(460)), (0, 0, Z(405)), 0.08, 8)
    disc(m, g, brass, (0, 0, Z(392)), 0.26, 0.18, "Z", 16, 0.04)
    lamp = m.group("lampe", (0, 0, Z(380)))
    rod(m, lamp, green, (0, 0, Z(382)), (0, 0, Z(315)), 0.215, 14)
    ball(m, lamp, green, (0, 0, Z(315)), (0.215, 0.215, 0.2), 14, 8)
    ball(m, lamp, green, (0, 0, Z(278)), 0.06, 8, 5)
    # Arme, Oelkanne und Schraubenschluessel
    for side, name in ((-1, "arm_l"), (1, "arm_r")):
        a = m.group(name, (side * 1.02, 0, Z(755)))
        shoulder = (side * 1.05, 0, Z(755))
        elbow = (side * 1.3, -0.1, Z(868))
        hand = (side * 1.07, -0.75 if side < 0 else -0.45, Z(965))
        disc(m, a, IRON, (side * 0.96, 0, Z(755)), 0.3, 0.2, "X", 14, 0.05)
        ball(m, a, brass, (side * 1.11, 0, Z(755)), 0.22, 12, 8)
        rod(m, a, steel, shoulder, elbow, 0.08, 8)
        disc(m, a, brass, elbow, 0.13, 0.22, "Y", 12, 0.03)
        rod(m, a, steel, elbow, hand, 0.08, 8)
        ball(m, a, brass, hand, (0.16, 0.16, 0.19), 10, 7)
        if side < 0:
            can = (side * 0.92, -0.85, Z(1012))
            m.add(a, "C9B896", cyl(0.23, 0.36, 14, 0.19, bevel=0.04), T(*can) @ R(14, "Y"))
            rod(m, a, "C9B896", (can[0], can[1] - 0.1, can[2] - 0.08), (can[0] - 0.3, can[1] - 0.45, can[2] + 0.04), 0.05, 6)
            ring(m, a, "C9B896", (can[0] + 0.04, can[1], can[2] + 0.22), 0.14, 0.028, "Y", 12, 4)
        else:
            path(m, a, steel, [(side * 0.72, -0.45, Z(955)), (side * 1.35, -0.45, Z(1010))], 0.075, 6)
            ring(m, a, steel, (side * 0.66, -0.45, Z(948)), 0.13, 0.06, "Y", 12, 5)
            ring(m, a, steel, (side * 1.4, -0.45, Z(1015)), 0.07, 0.04, "Y", 10, 4)
    # Einrad
    wheel = m.group("rad", (0, 0, Z(1165)))
    wz = Z(1165)
    ring(m, wheel, NAVY2, (0, 0, wz), 0.3, 0.13, "X", 22, 8)
    disc(m, wheel, steel, (0, 0, wz), 0.22, 0.16, "X", 18, 0.03)
    for side in (-1, 1):
        block(m, g, brass, (side * 0.22, 0, Z(1100)), (0.08, 0.14, 0.72), 0.03)
        disc(m, g, steel, (side * 0.28, 0, wz), 0.07, 0.08, "X", 10, 0.01)
    block(m, g, brass, (0, 0, Z(1055)), (0.52, 0.2, 0.1), 0.03)
    rod(m, g, IRON, (0, 0, Z(1050)), (0, 0, Z(930)), 0.085, 10)
    disc(m, g, brass, (0, 0, Z(1005)), 0.15, 0.13, "Z", 14, 0.03)
    disc(m, g, IRON, (0, 0, Z(940)), 0.34, 0.16, "Z", 18, 0.05)
    return m


MODELS.update({
    "WERK_cutter1": (brenner, 3.6, 3.0),
    "AUSR_rucksack": (rucksack, 17.5, 5.0),
    "BEUTE_start": (beute, 18.0, 3.2),
    "LAND_wueste": (wueste, 124.0, 12.0),
    "CogBeetle": (zahnradkaefer, 6.8, 5.6),
    "SpringJumper": (sprungfeder, 4.9, 6.4),
    "DustDevilBot": (staubwirbel, 5.6, 6.4),
    "ClockMender": (heiler, 3.6, 5.4),
})

# Blaetter mit mehreren Einzelteilen: Gruppen, Blickwinkel, Blick von oben
SHEETS = {"AUSR_rucksack": (("stufe1", "stufe2", "stufe3", "stufe4"), 30, 0.18),
          "BEUTE_start": (BEUTE, 22, 0.16),
          "LAND_wueste": (WUESTE, 20, 0.34)}
