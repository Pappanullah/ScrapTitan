"""Bosse aus Paket 03 (Teil 1). Laeuft IN Blender nach blender_modelle.py und blender_modelle2.py:

    ns = {}; exec(BASIS, ns); exec(MODELLE2, ns); exec(DIESE, ns); ns["build_all"](ROOT, [...])

1 Einheit = 1 Stud, vorne = -Y, Fuesse auf Z=0. Je beweglicher Gruppe und Farbe ein Mesh.
"""

DARK = "141824"
GOLD = "E2A030"
GLASS = "FFBE3C"


def eye(m, g, at, r, glass=GLASS, rim=GOLD, pupil=DARK):
    """Auge schaut nach vorne (-Y): Ring, Glas, Pupille."""
    x, y, z = at
    disc(m, g, rim, (x, y, z), r, 0.3, "Y", 16, 0.04)
    ball(m, g, glass, (x, y - 0.12, z), (r * 0.82, r * 0.5, r * 0.82), 12, 8)
    ball(m, g, pupil, (x, y - 0.3, z), (r * 0.36, r * 0.2, r * 0.36), 8, 6)


def limb(m, g, colors, points, r0, r1, sides=8, steps=None):
    """Gegliederter Arm: Teilstuecke wechseln die Farbe, der Radius nimmt ab."""
    pts = [Vector(p) for p in points]
    n = len(pts) - 1
    for i in range(n):
        ra = r0 + (r1 - r0) * i / n
        rb = r0 + (r1 - r0) * (i + 1) / n
        path(m, g, colors[i % len(colors)], [pts[i], pts[i + 1]], ra, sides, [ra, rb])
        ball(m, g, colors[i % len(colors)], pts[i + 1], rb * 1.04, 8, 6)


def curve(a, b, c, steps=6):
    return bezier(a, b, c, steps)


def claw(m, g, color, at, size, turn=None):
    base = T(*at) @ (turn or Matrix.Identity(4))
    for s in (-1, 1):
        m.add(g, color, box(size * 0.22, size * 0.25, size * 1.25, 0.03), base @ T(s * size * 0.38, 0, size * 0.7) @ R(-s * 16, "Y"), smooth=False)
        m.add(g, color, box(size * 0.22, size * 0.25, size * 0.55, 0.03), base @ T(s * size * 0.2, 0, size * 1.38) @ R(s * 38, "Y"), smooth=False)
    ball(m, g, color, at, size * 0.5, 8, 6)


def propeller(m, g, color, at, radius, axis="Y", blades=3):
    turn = {"Y": R(90, "X"), "X": R(90, "Y"), "Z": Matrix.Identity(4)}[axis]
    for i in range(blades):
        m.add(g, color, box(radius * 0.75, radius, 0.09, 0.02),
              T(*at) @ turn @ R(i * 360 / blades, "Z") @ T(0, radius * 0.5, 0) @ R(28, "Y"), smooth=False)
    disc(m, g, color, at, radius * 0.16, radius * 0.3, axis, 8, 0.02)


def bolts(m, g, color, points, r=0.09):
    for p in points:
        ball(m, g, color, p, r, 6, 4)


# ---------------------------------------------------------------- 1 Tiefen-Krake
def kraken():
    m = Model("Boss_RustKraken")
    rust, light = "C4543C", "E8704A"
    g = m.group("kopf", (0, 0, 5.4))
    ball(m, g, rust, (0, 0, 6.5), (2.2, 2.0, 2.4), 18, 12)
    ring(m, g, GOLD, (0, 0, 5.5), 1.85, 0.15, "Z", 20, 6)
    ring(m, g, GOLD, (0, 0, 9.1), 1.15, 0.15, "Z", 18, 5)
    disc(m, g, GOLD, (0, 0, 8.8), 0.25, 0.7, "Z", 8, 0.02)
    for a in (0, 90):
        m.add(g, GOLD, box(2.3, 0.14, 0.14, 0.02), T(0, 0, 9.1) @ R(a, "Z"))
    for s in (-1, 1):
        eye(m, g, (s * 0.98, -1.75, 6.6), 0.82)
        m.add(g, DARK, box(1.25, 0.34, 0.3, 0.06), T(s * 0.98, -1.95, 7.65) @ R(-s * 20, "Y"), smooth=False)
        disc(m, g, GOLD, (s * 1.8, 0, 6.5), 0.45, 0.35, "X", 10, 0.03)
    m.add(g, DARK, box(1.5, 0.3, 0.65, 0.08), T(0, -1.85, 5.85))
    for x in (-0.5, -0.17, 0.17, 0.5):
        m.add(g, GOLD, box(0.08, 0.3, 0.6, 0.02), T(x, -2.02, 5.85), smooth=False)
    body = m.group("rumpf", (0, 0, 3.0))
    ball(m, body, rust, (0, 0, 3.7), (1.6, 1.55, 1.5), 16, 10)
    disc(m, body, GOLD, (0, -1.5, 3.7), 0.6, 0.3, "Y", 14, 0.04)
    ball(m, body, "8FA0BD", (0, -1.66, 3.7), (0.45, 0.2, 0.45), 10, 6)
    bolts(m, body, GOLD, [(-0.6, -1.64, 3.1), (0.6, -1.64, 3.1), (-0.6, -1.64, 4.3), (0.6, -1.64, 4.3)])
    # vier Fangarme am Boden (zwei vorn, zwei hinten), eingerollt
    for k, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        a = m.group("arm%d" % (k + 1), (sx * 1.0, sy * 0.7, 3.2))
        pts = curve((sx * 1.0, sy * 0.7, 3.2), (sx * 2.9, sy * 1.7, 1.6), (sx * 3.5, sy * 2.5, 0.75), 5) + \
            curve((sx * 3.5, sy * 2.5, 0.75), (sx * 4.3, sy * 3.3, 0.6), (sx * 4.1, sy * 3.9, 1.7), 4)[1:]
        limb(m, a, (rust, light), pts, 0.85, 0.38, 8)
        ball(m, a, GOLD, pts[-1], 0.3, 8, 6)
        for q in (2, 4, 6):
            ring(m, a, GOLD, pts[q], 0.6 - q * 0.04, 0.07, "Z", 10, 4)
    # zwei Greifarme nach oben: Klaue links, Anker rechts
    arm = m.group("klaue", (-1.5, 0, 4.7))
    limb(m, arm, (rust, light), curve((-1.5, 0, 4.7), (-3.0, -0.4, 4.4), (-3.4, -1.0, 5.8), 4), 0.6, 0.42, 8)
    claw(m, arm, GOLD, (-3.4, -1.0, 6.0), 1.3, R(-18, "Y"))
    arm = m.group("anker", (1.5, 0, 4.7))
    limb(m, arm, (rust, light), curve((1.5, 0, 4.7), (3.0, -0.4, 4.4), (3.4, -1.0, 5.8), 4), 0.6, 0.42, 8)
    ring(m, arm, GOLD, (3.4, -1.0, 7.0), 0.55, 0.12, "Y", 12, 5)
    m.add(arm, GOLD, box(0.2, 0.2, 1.6, 0.02), T(3.4, -1.0, 6.6))
    m.add(arm, GOLD, box(1.4, 0.2, 0.2, 0.02), T(3.4, -1.0, 6.1))
    return m


# ---------------------------------------------------------------- 2 Moor-Mutter
def moormutter():
    m = Model("Boss_BogMother")
    moss, dark_moss, violet = "468250", "37683F", "BE5AFF"
    g = m.group("koerper", (0, 0, 2.0))
    ball(m, g, moss, (0, 0, 3.9), (2.5, 2.3, 2.6), 20, 14)
    ring(m, g, GOLD, (0, 0, 4.7), 2.38, 0.16, "Z", 22, 6)
    ring(m, g, GOLD, (0, 0, 2.5), 2.1, 0.12, "Z", 22, 6)
    disc(m, g, GOLD, (0, -2.1, 3.3), 1.0, 0.3, "Y", 18, 0.05)
    ball(m, g, violet, (0, -2.25, 3.3), (0.78, 0.25, 0.78), 12, 8)
    for ang in range(0, 360, 60):
        bolts(m, g, "8FA0BD", [(0.95 * math.cos(math.radians(ang)), -2.28, 3.3 + 0.95 * math.sin(math.radians(ang)))], 0.07)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 1.35, sy * 1.0
            disc(m, g, "4A556E", (x, y, 1.2), 0.62, 2.4, "Z", 10, 0.05)
            ring(m, g, GOLD, (x, y, 1.5), 0.66, 0.1, "Z", 12, 4)
            disc(m, g, "2C3244", (x, y, 0.25), 0.95, 0.5, "Z", 12, 0.06)
            ball(m, g, GOLD, (x, y - sy * 0.15, 1.7), 0.7, 10, 8)
    head = m.group("deckel", (0, 0, 5.8))
    tilt = R(11, "Y")
    m.add(head, moss, cyl(2.7, 0.55, 20, 2.4, 0.05), T(0, 0, 6.3) @ tilt)
    m.add(head, moss, cyl(1.5, 0.7, 16, 1.2, 0.05), T(0, 0, 6.75) @ tilt)
    ring(m, head, GOLD, (0, 0, 6.15), 2.5, 0.12, "Z", 24, 5, tilt)
    ring(m, head, GOLD, (0.05, 0, 7.45), 0.7, 0.14, "Y", 12, 5, tilt)
    for s2 in (-1, 1):
        ball(m, head, GOLD, (s2 * 0.7 + 0.05, 0, 7.15), 0.17, 6, 4)
    for s in (-1, 1):
        eye(m, g, (s * 0.8, -2.05, 5.2), 0.5, violet, GOLD)
    m.add(g, DARK, box(1.0, 0.25, 0.3, 0.06), T(0, -2.15, 4.4))
    for x in (-0.36, -0.12, 0.12, 0.36):
        m.add(g, "EDE8DA", box(0.12, 0.28, 0.22, 0.02), T(x, -2.18, 4.38), smooth=False)
    # Arm links mit Loeffel, Arm rechts mit Trichter
    arm = m.group("arm_l", (-2.4, 0, 4.3))
    limb(m, arm, ("4A556E", GOLD), curve((-2.4, 0, 4.3), (-3.3, -0.4, 3.4), (-3.2, -1.2, 2.5), 4), 0.58, 0.5, 8)
    rod(m, arm, GOLD, (-3.2, -1.2, 2.5), (-3.2, -1.6, 0.7), 0.16, 8)
    ball(m, arm, GOLD, (-3.2, -1.7, 0.7), (0.85, 0.35, 1.05), 12, 8)
    arm = m.group("arm_r", (2.4, 0, 4.3))
    limb(m, arm, ("4A556E", GOLD), curve((2.4, 0, 4.3), (3.3, -0.4, 3.4), (3.2, -1.0, 2.6), 4), 0.58, 0.5, 8)
    m.add(arm, GOLD, cyl(0.38, 0.6, 10, 0.2, 0.03), T(3.2, -1.0, 2.1))
    egg = m.group("eier", (0, 2.3, 3.5))
    m.add(egg, GOLD, box(2.6, 0.5, 0.35, 0.06), T(0, 2.3, 2.9))
    for x in (-0.85, 0, 0.85):
        ball(m, egg, "EDE8DA", (x, 2.35, 3.5), (0.5, 0.45, 0.68), 10, 8)
    return m


# ---------------------------------------------------------------- 3 Frost-Vorarbeiter
def humanoid_legs(m, g, color, dark, x, w, h):
    for s in (-1, 1):
        block(m, g, color, (s * x, 0, h * 0.5 + 0.55), (w, w * 0.9, h), 0.18)
        ring(m, g, GOLD, (s * x, 0, h * 0.55 + 0.55), w * 0.62, 0.1, "Z", 12, 4)
        block(m, g, dark, (s * x, -0.25, 0.3), (w * 1.15, w * 1.4, 0.6), 0.14)


def frostmeister():
    m = Model("Boss_FrostForeman")
    steel, light, ice = "5B7FA6", "7C9FC4", "9EE6FF"
    g = m.group("koerper", (0, 0, 3.0))
    humanoid_legs(m, g, steel, "2C3244", 1.1, 1.6, 2.7)
    block(m, g, steel, (0, 0, 5.0), (3.9, 2.4, 3.0), 0.5)
    block(m, g, "2C3244", (0, 0, 3.6), (4.0, 2.5, 0.45), 0.1)
    block(m, g, GOLD, (0, -1.27, 3.6), (0.8, 0.14, 0.45), 0.04)
    disc(m, g, GOLD, (0, -1.25, 5.3), 0.75, 0.22, "Y", 16, 0.03)
    ball(m, g, "3CC8FF", (0, -1.38, 5.3), (0.55, 0.14, 0.55), 12, 8)
    block(m, g, "EDE8DA", (2.0, -0.5, 3.3), (0.18, 0.9, 1.2), 0.03)
    head = m.group("kopf", (0, 0, 6.5))
    ball(m, head, steel, (0, 0, 7.15), (1.2, 1.1, 1.0), 14, 10)
    ball(m, head, "5FB6D8", (0, -0.7, 7.05), (0.85, 0.5, 0.7), 12, 8)
    for s in (-1, 1):
        ball(m, head, "3CC8FF", (s * 0.36, -1.0, 7.15), (0.2, 0.1, 0.13), 8, 6)
    ball(m, head, "CFF2FF", (0, -0.95, 6.75), (0.95, 0.55, 0.6), 12, 8)
    for bx in (-0.6, 0.6):
        ball(m, head, "BFEAFF", (bx, -0.85, 6.4), (0.5, 0.45, 0.65), 10, 8)
    ball(m, head, "DFF8FF", (0, -1.0, 6.1), (0.55, 0.45, 0.8), 10, 8)
    ball(m, head, steel, (0, 0, 7.9), (1.5, 1.4, 0.8), 16, 8)
    ring(m, head, GOLD, (0, 0, 7.5), 1.45, 0.13, "Z", 18, 4)
    m.add(head, steel, cyl(1.85, 0.2, 18, 1.7, 0.04), T(0, -0.1, 7.45))
    ball(m, head, "FFF0A0", (0, -1.35, 8.0), 0.32, 8, 6)
    for s in (-1, 1):
        sh = m.group("arm_l" if s < 0 else "arm_r", (s * 2.1, 0, 5.7))
        ball(m, sh, GOLD, (s * 2.4, 0, 6.1), (1.2, 1.05, 0.7), 12, 8)
        for k in range(4):
            ang = (k - 1.5) * 28
            m.add(sh, ice, cyl(0.5, 1.9, 6, 0.04), T(s * 2.4, 0, 6.4) @ R(s * ang * 1.3, "Y") @ T(0, 0, 0.7), smooth=False)
            m.add(sh, "C6F2FF", cyl(0.32, 1.2, 6, 0.03), T(s * 2.4 + 0.3, 0.45, 6.3) @ R(s * ang, "Y") @ T(0, 0, 0.45), smooth=False)
        block(m, sh, steel, (s * 2.65, 0, 4.5), (1.4, 1.4, 2.2), 0.3)
        ring(m, sh, GOLD, (s * 2.65, 0, 4.7), 0.85, 0.12, "Z", 12, 4)
        block(m, sh, light, (s * 2.65, 0, 3.0), (1.5, 1.4, 1.3), 0.3)
        ball(m, sh, light, (s * 2.65, -0.15, 2.1), (0.95, 0.9, 0.85), 10, 8)
    return m


# ---------------------------------------------------------------- 4 Magma-Schmied
def magmaschmied():
    m = Model("Boss_MagmaSmith")
    brown, dark_brown, leather = "7A4A3A", "5A3328", "A5703F"
    g = m.group("koerper", (0, 0, 3.0))
    humanoid_legs(m, g, brown, "2C3244", 1.15, 1.6, 2.4)
    block(m, g, brown, (0, 0, 4.9), (4.0, 2.7, 3.1), 0.7)
    block(m, g, leather, (0, -1.4, 4.0), (2.8, 0.15, 2.6), 0.05)
    disc(m, g, GOLD, (0, -1.5, 5.0), 1.1, 0.28, "Y", 18, 0.04)
    ball(m, g, "FF8A1F", (0, -1.62, 5.0), (0.88, 0.14, 0.88), 12, 8)
    for x in (-0.4, -0.13, 0.13, 0.4):
        m.add(g, DARK, box(0.09, 0.1, 1.6, 0.0), T(x * 1.3, -1.78, 5.0), smooth=False)
    block(m, g, "2C3244", (0, 0, 3.3), (3.6, 2.4, 0.4), 0.1)
    for s in (-1, 1):
        rod(m, g, "B08A5A", (s * 1.1, 1.3, 5.2), (s * 1.1, 1.5, 7.9), 0.36, 8)
        disc(m, g, "4A556E", (s * 1.1, 1.5, 8.0), 0.5, 0.45, "Z", 8, 0.04)
    head = m.group("kopf", (0, 0, 6.3))
    ball(m, head, brown, (0, 0, 7.35), (1.5, 1.3, 1.15), 14, 10)
    ball(m, head, "2C3244", (0, 0, 6.4), (0.9, 0.8, 0.5), 10, 6)
    m.add(head, "2C3244", box(2.3, 1.1, 0.55, 0.15), T(0, -0.55, 8.0) @ R(-12, "X"))
    for s in (-1, 1):
        ball(m, head, "FF8A1F", (s * 0.6, -1.2, 7.2), (0.3, 0.12, 0.22), 8, 6)
    disc(m, head, "B08A5A", (0, -1.3, 6.6), 0.45, 0.4, "Y", 10, 0.03)
    for s in (-1, 1):
        sh = m.group("arm_l" if s < 0 else "arm_r", (s * 2.3, 0, 5.8))
        ball(m, sh, brown, (s * 2.8, 0, 5.8), (1.0, 0.95, 0.75), 12, 8)
        ring(m, sh, GOLD, (s * 2.8, 0, 6.0), 0.95, 0.1, "Z", 12, 4)
        block(m, sh, brown, (s * 2.9, 0, 4.6), (1.5, 1.45, 2.3), 0.3)
        ring(m, sh, GOLD, (s * 2.9, 0, 4.9), 0.88, 0.12, "Z", 12, 4)
        block(m, sh, dark_brown, (s * 2.9, -0.15, 3.0), (1.5, 1.4, 1.3), 0.3)
    sh = "arm_l"
    rod(m, sh, "B08A5A", (-2.9, -1.0, 2.3), (-2.9, -1.0, 4.9), 0.2, 8)
    block(m, sh, "8FA0BD", (-2.9, -1.0, 5.2), (2.0, 1.2, 1.2), 0.15)
    sh = "arm_r"
    rod(m, sh, "8FA0BD", (2.9, -0.6, 2.5), (2.9, -1.1, 1.0), 0.28, 8)
    for s in (-1, 1):
        rod(m, sh, "8FA0BD", (2.9, -1.1, 1.0), (2.9 + s * 0.9, -1.3, 0.1), 0.28, 8)
        ball(m, sh, GOLD, (2.9, -1.1, 1.05), 0.34, 8, 6)
    return m


# ---------------------------------------------------------------- 5 Sturm-Admiral
def admiral():
    m = Model("Boss_StormAdmiral")
    navy, light = "3A4A8C", "55689F"
    g = m.group("rumpf", (0, 0, 2.5))
    ball(m, g, navy, (0, 0, 2.8), (2.1, 3.6, 1.8), 18, 12)
    block(m, g, GOLD, (0, 0, 3.7), (3.3, 6.8, 0.25), 0.06)
    for s in (-1, 1):
        for y in (-3.0, -1.5, 0, 1.5, 3.0):
            m.add(g, GOLD, box(0.1, 0.1, 0.55, 0.02), T(s * 1.7, y, 4.0), smooth=False)
        m.add(g, GOLD, box(0.1, 6.2, 0.1, 0.02), T(s * 1.7, 0, 4.3), smooth=False)
        eye(m, g, (s * 0.7, -3.3, 3.0), 0.52, "DDEEFF", GOLD)
        m.add(g, DARK, box(0.8, 0.2, 0.2, 0.04), T(s * 0.7, -3.4, 3.65) @ R(-s * 16, "Y"), smooth=False)
        for y in (-0.5, 1.0):
            disc(m, g, GOLD, (s * 1.8, y, 3.0), 0.28, 0.12, "X", 10, 0.02)
    block(m, g, GOLD, (0, -3.5, 2.0), (0.55, 0.3, 1.3), 0.06)
    m.add(g, DARK, box(1.4, 0.3, 0.5, 0.06), T(0, -3.45, 2.2))
    cap = m.group("muetze", (0, -1.2, 4.2))
    m.add(cap, "F5C400", cyl(2.0, 0.5, 18, 1.7, 0.05), T(0, -1.2, 4.3) @ R(-8, "X"))
    m.add(cap, "F5C400", cyl(1.35, 0.9, 16, 1.25, 0.05), T(0, -1.2, 4.9) @ R(-8, "X"))
    ring(m, cap, DARK, (0, -1.2, 4.55), 1.3, 0.12, "Z", 16, 4, R(-8, "X"))
    disc(m, cap, GOLD, (0, -2.5, 4.7), 0.3, 0.1, "Y", 8, 0.02)
    mast = m.group("mast", (0, 1.3, 4.0))
    rod(m, mast, GOLD, (0, 1.3, 3.7), (0, 1.3, 9.5), 0.14, 8)
    ball(m, mast, GOLD, (0, 1.3, 9.6), 0.25, 8, 6)
    ball(m, mast, "EDE8DA", (0, 1.15, 7.1), (2.0, 0.45, 1.6), 14, 10)
    ball(m, mast, "F7F2E4", (-0.7, 0.95, 7.5), (0.8, 0.4, 0.8), 10, 8)
    ball(m, mast, "F7F2E4", (0.8, 0.95, 7.3), (0.8, 0.4, 0.7), 10, 8)
    rod(m, mast, GOLD, (-1.9, 1.3, 8.7), (1.9, 1.3, 8.7), 0.1, 8)
    for s in (-1, 1):
        cn = m.group("kanone_l" if s < 0 else "kanone_r", (s * 2.2, -0.8, 3.0))
        disc(m, cn, "3A4A8C", (s * 2.7, -1.4, 3.0), 0.5, 3.0, "Y", 14, 0.05)
        disc(m, cn, GOLD, (s * 2.7, -2.9, 3.0), 0.62, 0.3, "Y", 14, 0.04)
        disc(m, cn, DARK, (s * 2.7, -3.07, 3.0), 0.36, 0.1, "Y", 12, 0.02)
        ball(m, cn, "4A556E", (s * 2.5, 0.2, 3.0), 0.8, 10, 8)
    for s in (-1, 1):
        for y in (-1.8, 1.8):
            rod(m, g, "4A556E", (s * 1.3, y, 1.6), (s * 1.7, y, 0.9), 0.16, 8)
            pr = m.group("prop_%d_%d" % (s, int(y > 0)), (s * 1.7, y, 0.8))
            propeller(m, pr, GOLD, (s * 1.9, y, 0.9), 1.0, "Y", 3)
    return m


MODELS.update({"Boss_RustKraken": (kraken, 11.0, 10.5), "Boss_BogMother": (moormutter, 8.0, 9.0),
               "Boss_FrostForeman": (frostmeister, 8.0, 9.0), "Boss_MagmaSmith": (magmaschmied, 8.0, 9.0),
               "Boss_StormAdmiral": (admiral, 8.0, 11.0)})
