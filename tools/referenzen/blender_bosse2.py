"""Bosse aus Paket 03 (Teil 2). Laeuft IN Blender nach blender_modelle.py, blender_modelle2.py, blender_bosse.py.

1 Einheit = 1 Stud, vorne = -Y, Fuesse auf Z=0.
"""

import math

ORE = "E2A030"
BRASS2 = "C98A28"


def panel(m, g, color, at, size, turn=None, bevel=0.05):
    """Aufgesetzte Platte mit vier Nieten (eigene Teile statt glatter Flaeche)."""
    block(m, g, color, at, size, bevel, turn)


def rivets(m, g, color, center, radius, count, axis="Y", r=0.07, z_flat=0.0):
    for i in range(count):
        a = 2 * math.pi * i / count
        c = math.cos(a) * radius
        s = math.sin(a) * radius
        pos = {"Y": (center[0] + c, center[1], center[2] + s), "Z": (center[0] + c, center[1] + s, center[2]),
               "X": (center[0], center[1] + c, center[2] + s)}[axis]
        ball(m, g, color, pos, r, 5, 3)


def leg_pipe(m, g, color, joint, top, bottom, r):
    rod(m, g, color, top, joint, r, 8)
    rod(m, g, color, joint, bottom, r, 8)
    ball(m, g, BRASS2, joint, r * 1.5, 8, 6)
    ring(m, g, BRASS2, ((top[0] + joint[0]) / 2, (top[1] + joint[1]) / 2, (top[2] + joint[2]) / 2), r * 1.35, r * 0.28, "Z", 10, 4)


def fist(m, g, color, at, size):
    ball(m, g, color, at, (size, size * 0.9, size * 0.85), 10, 8)
    for k in (-1, 0, 1):
        ball(m, g, color, (at[0] + k * size * 0.5, at[1] - size * 0.7, at[2] - size * 0.1), size * 0.34, 6, 4)


# ---------------------------------------------------------------- Gold-Koloss
def goldkoloss():
    m = Model("Boss_GoldColossus")
    gold, dark = "E2A030", "B07818"
    g = m.group("koerper", (0, 0, 4.0))
    for s in (-1, 1):
        block(m, g, gold, (s * 1.15, 0, 1.2), (1.5, 1.7, 2.1), 0.3)
        for z in (0.7, 1.3, 1.9):
            ring(m, g, dark, (s * 1.15, 0, z), 0.88, 0.07, "Z", 12, 4)
        block(m, g, dark, (s * 1.15, -0.35, 0.3), (1.8, 2.3, 0.6), 0.15)
    ball(m, g, gold, (0, 0, 4.2), (2.8, 2.1, 2.6), 22, 16)
    ring(m, g, dark, (0, 0, 2.7), 2.15, 0.12, "Z", 22, 5)
    disc(m, g, dark, (0, -2.0, 4.2), 1.55, 0.3, "Y", 24, 0.05)
    disc(m, g, gold, (0, -2.1, 4.2), 1.25, 0.25, "Y", 24, 0.04)
    ring(m, g, dark, (0, -2.25, 4.2), 0.78, 0.12, "Y", 18, 5)
    for a in range(0, 360, 45):
        rod(m, g, dark, (0, -2.25, 4.2), (0.78 * math.cos(math.radians(a)), -2.25, 4.2 + 0.78 * math.sin(math.radians(a))), 0.07, 6)
    disc(m, g, dark, (0, -2.3, 4.2), 0.22, 0.2, "Y", 10, 0.03)
    rivets(m, g, dark, (0, -2.12, 4.2), 1.4, 16, "Y", 0.08)
    for z in (3.2, 5.2):
        block(m, g, dark, (2.05, -0.9, z), (0.3, 0.45, 0.7), 0.05)
    head = m.group("kopf", (0, 0, 6.4))
    ball(m, head, gold, (0, -0.05, 6.95), (1.35, 1.2, 1.15), 16, 12)
    block(m, head, dark, (0, 0, 8.15), (0.7, 0.18, 0.1), 0.02)
    for s in (-1, 1):
        ball(m, head, "FFFFFF", (s * 0.55, -1.0, 7.1), (0.32, 0.15, 0.32), 10, 8)
        ball(m, head, DARK, (s * 0.55, -1.13, 7.1), 0.13, 6, 4)
    m.add(head, DARK, box(1.3, 0.15, 0.3, 0.05), T(0, -1.15, 6.55))
    for x in (-0.5, -0.25, 0, 0.25, 0.5):
        m.add(head, "FFFFFF", box(0.15, 0.12, 0.22, 0.02), T(x, -1.2, 6.55), smooth=False)
    for s in (-1, 1):
        a = m.group("arm_l" if s < 0 else "arm_r", (s * 3.0, 0, 5.4))
        ball(m, a, dark, (s * 3.0, 0, 5.5), 0.85, 10, 8)
        for k in range(5):
            disc(m, a, gold if k % 2 == 0 else dark, (s * (3.2 + k * 0.1), -0.1, 5.0 - k * 0.5), 0.85 - k * 0.03, 0.55, "Z", 14, 0.06)
        fist(m, a, gold, (s * 3.5, -0.2, 2.0), 0.95)
    return m


# ---------------------------------------------------------------- Himmelswal
def himmelswal():
    m = Model("Boss_SkyWhale")
    blue, belly = "4A86D8", "F2E6C8"
    g = m.group("koerper", (0, 0, 5.0))
    ball(m, g, blue, (0, 0.2, 5.6), (2.3, 3.2, 2.2), 20, 14)
    ball(m, g, belly, (0, -0.55, 4.7), (1.95, 2.7, 1.2), 16, 10)
    ball(m, g, belly, (0, -2.6, 4.85), (1.4, 1.0, 0.7), 12, 8)
    m.add(g, DARK, box(1.6, 0.1, 0.12, 0.03), T(0, -3.05, 4.85) @ R(8, "X"))
    for s in (-1, 1):
        eye(m, g, (s * 1.25, -2.55, 5.9), 0.6, "FFFFFF", blue)
        ball(m, g, "2C3244", (s * 1.25, -2.8, 5.9), (0.28, 0.12, 0.34), 8, 6)
        ball(m, g, "FFFFFF", (s * 1.2, -2.92, 6.05), 0.1, 6, 4)
        m.add(g, blue, cyl(0.45, 0.9, 6, 0.04), T(s * 1.35, -1.0, 7.5) @ R(s * 25, "Y"))
        ball(m, g, "6FA6E8", (s * 2.1, -0.6, 4.9), (0.35, 1.0, 0.55), 10, 8)
    for y in (-1.6, -0.2, 1.2):
        ring(m, g, "6FA6E8", (0, y, 5.7), 2.2, 0.07, "Y", 20, 4)
    rivets(m, g, "8FB4F0", (0, -0.2, 5.7), 2.25, 14, "Y", 0.07)
    tail = m.group("schwanz", (0, 3.0, 5.6))
    ball(m, tail, blue, (0, 3.6, 5.9), (0.9, 1.3, 0.8), 12, 8)
    for s in (-1, 1):
        ball(m, tail, blue, (s * 1.0, 4.9, 6.4), (1.1, 0.35, 0.6), 12, 8)
    chimney = m.group("schlot", (0, 0, 7.6))
    disc(m, chimney, "8FA0BD", (0, 0.2, 7.9), 0.5, 1.0, "Z", 12, 0.05)
    ring(m, chimney, BRASS2, (0, 0.2, 8.4), 0.55, 0.12, "Z", 12, 4)
    ring(m, chimney, BRASS2, (0, 0.2, 7.5), 0.8, 0.12, "Z", 14, 4)
    for s in (-1, 1):
        pr = m.group("prop_l" if s < 0 else "prop_r", (s * 3.2, 0, 4.9))
        rod(m, pr, "8FA0BD", (s * 2.0, -0.2, 4.9), (s * 3.3, -0.2, 4.9), 0.14, 8)
        propeller(m, pr, "D9A860", (s * 3.4, -0.2, 4.9), 1.25, "X", 3)
    bk = m.group("korb", (0, 0, 0))
    basket = "A5703F"
    block(m, bk, basket, (0, 0, 0.75), (2.6, 2.2, 1.5), 0.1)
    for z in (0.35, 0.8, 1.25):
        block(m, bk, "C28A52", (0, 0, z), (2.7, 2.3, 0.12), 0.03)
    for x in (-1.3, 1.3):
        for y in (-1.1, 1.1):
            rod(m, bk, "8A5A28", (x, y, 1.5), (x * 0.45, y * 0.45, 4.1), 0.07, 6)
    return m


# ---------------------------------------------------------------- Schlacken-Herz
def schlackenherz():
    m = Model("Boss_SlagHeart")
    maroon, band = "8B3A2A", "C8A25A"
    g = m.group("herz", (0, 0, 5.0))
    for s in (-1, 1):
        ball(m, g, maroon, (s * 1.0, 0, 5.8), (1.65, 1.5, 1.55), 18, 12)
    ball(m, g, maroon, (0, 0, 4.4), (2.1, 1.5, 2.0), 18, 12)
    ball(m, g, maroon, (0, 0, 3.2), (1.1, 1.0, 1.2), 14, 10)
    for z, r in ((3.3, 1.45),):
        ring(m, g, band, (0, 0, z), r, 0.12, "Z", 24, 5)
    block(m, g, band, (0, 1.5, 5.0), (0.25, 0.1, 3.0), 0.02)
    rivets(m, g, "5A3328", (0, -1.52, 5.0), 1.3, 12, "Y", 0.08)
    for a, b in (((-1.6, -1.35, 6.6), (-0.9, -1.45, 5.6)), ((1.4, -1.3, 6.4), (0.7, -1.45, 5.3)),
                 ((-1.0, -1.45, 4.0), (-1.6, -1.2, 3.6)), ((0.4, -1.5, 3.8), (1.3, -1.35, 3.3))):
        rod(m, g, "FF8A1F", a, b, 0.07, 5)
    for s in (-1, 1):
        m.add(g, "2C1A14", box(1.0, 0.25, 0.28, 0.05), T(s * 0.85, -1.62, 5.95) @ R(-s * 24, "Y"), smooth=False)
        ball(m, g, "FFAA33", (s * 0.85, -1.55, 5.55), (0.42, 0.2, 0.36), 10, 8)
        ball(m, g, DARK, (s * 0.85, -1.72, 5.55), 0.14, 6, 4)
    m.add(g, "2C3244", box(1.6, 0.3, 0.9, 0.1), T(0, -1.6, 4.5))
    for x in (-0.55, -0.18, 0.18, 0.55):
        m.add(g, "FF8A1F", box(0.12, 0.34, 0.7, 0.02), T(x, -1.78, 4.5), smooth=False)
    for k, (x, h) in enumerate(((-0.9, 1.2), (0.9, 1.0), (0, 1.5))):
        ch = m.group("schlot%d" % (k + 1), (x, 0.2, 7.2))
        path(m, ch, "7A5A4A", [(x, 0.2, 7.0), (x, 0.2, 7.0 + h * 0.5), (x + 0.35, 0.2, 7.0 + h)], 0.28, 8)
        ring(m, ch, band, (x + 0.35, 0.2, 7.0 + h), 0.32, 0.08, "Z", 10, 4)
    for k, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        lg = m.group("bein%d" % (k + 1), (sx * 1.4, sy * 0.8, 3.0))
        leg_pipe(m, lg, "7A6458", (sx * 1.4, sy * 0.8, 3.1), (sx * 2.0, sy * 1.1, 1.7), (sx * 1.9, sy * 1.2, 0.35), 0.36)
        ball(m, lg, "5A3328", (sx * 1.9, sy * 1.2, 0.35), (0.7, 0.8, 0.4), 8, 6)
    return m


# ---------------------------------------------------------------- Hafenkrabbe
def hafenkrabbe():
    m = Model("Boss_Hafenkrabbe")
    red, dark = "D8603A", "A83E22"
    g = m.group("koerper", (0, 0, 1.4))
    block(m, g, red, (0, 0, 1.9), (3.6, 2.6, 1.6), 0.4)
    block(m, g, dark, (0, 0, 1.25), (3.7, 2.7, 0.2), 0.05)
    block(m, g, dark, (0, 0, 2.65), (3.1, 2.1, 0.12), 0.04)
    for s in (-1, 1):
        for y in (-0.8, 0.8):
            ball(m, g, "8FA0BD", (s * 1.55, y * 1.0 - 0.1, 2.0), 0.1, 6, 4)
    for s in (-1, 1):
        rod(m, g, "2C3244", (s * 0.8, -1.2, 2.4), (s * 0.8, -1.3, 3.0), 0.12, 6)
        eye(m, g, (s * 0.8, -1.25, 3.1), 0.42, "FFF0A0", "8FA0BD")
        m.add(g, "2C3244", box(1.3, 0.18, 0.55, 0.05), T(0, -1.36, 1.85))
    for x in (-0.4, 0, 0.4):
        m.add(g, "EDE8DA", box(0.14, 0.2, 0.2, 0.0), T(x, -1.4, 1.95), smooth=False)
    rod(m, g, "8FA0BD", (0.6, 0.4, 2.7), (0.6, 0.4, 3.6), 0.16, 8)
    path(m, g, "8FA0BD", [(0.6, 0.4, 3.5), (0.6, 0.4, 3.8), (1.0, 0.4, 3.95)], 0.16, 8)
    disc(m, g, "C28A52", (-0.7, 0.4, 2.95), 0.34, 0.5, "Z", 10, 0.04)
    for s in (-1, 1):
        for k, y in enumerate((-0.9, 0.0, 0.9)):
            lg = m.group("bein_%s%d" % ("l" if s < 0 else "r", k), (s * 1.6, y, 1.4))
            leg_pipe(m, lg, "E8704A", (s * 1.7, y, 1.5), (s * 2.5, y * 1.2, 1.7), (s * 3.0, y * 1.5, 0.12), 0.17)
    for s in (-1, 1):
        a = m.group("schere_l" if s < 0 else "schere_r", (s * 2.2, -0.9, 2.2))
        limb(m, a, (red, dark), curve((s * 1.9, -0.8, 2.3), (s * 3.0, -1.2, 2.2), (s * 3.2, -1.5, 3.4), 4), 0.32, 0.26, 8)
        ball(m, a, "F0B848", (s * 3.2, -1.5, 3.5), 0.55, 10, 8)
        for t in (-1, 1):
            m.add(a, "F0B848", box(0.4, 0.3, 1.05, 0.06), T(s * 3.2 + t * 0.3, -1.5, 4.2) @ R(-t * 22, "Y"), smooth=False)
    return m


# ---------------------------------------------------------------- Netz-Waechter
def netzwaechter():
    m = Model("Boss_GridWarden")
    navy, plate = "4A4468", "5E5880"
    g = m.group("koerper", (0, 0, 3.0))
    humanoid_legs(m, g, navy, "2C3244", 0.8, 1.0, 2.4)
    for s in (-1, 1):
        ball(m, g, GOLD, (s * 0.8, -0.4, 1.9), 0.4, 8, 6)
        ring(m, g, GOLD, (s * 0.8, 0, 0.9), 0.62, 0.08, "Z", 12, 4)
    block(m, g, navy, (0, 0, 3.6), (2.4, 1.2, 0.9), 0.25)
    block(m, g, navy, (0, 0, 4.9), (2.9, 1.5, 1.9), 0.3)
    panel(m, g, plate, (0, -0.8, 5.0), (2.0, 0.15, 1.3))
    ball(m, g, "FF5AD8", (0, -0.92, 5.0), (0.36, 0.12, 0.36), 10, 8)
    ring(m, g, GOLD, (0, -0.88, 5.0), 0.46, 0.07, "Y", 12, 4)
    rivets(m, g, GOLD, (0, -0.85, 5.0), 0.9, 8, "Y", 0.06)
    block(m, g, "2C3244", (0, 0, 3.9), (2.5, 1.3, 0.3), 0.06)
    for k in range(3):
        rod(m, g, "5E5880", (-0.7 + k * 0.7, 0.75, 5.5), (-0.7 + k * 0.7, 0.75, 4.1), 0.06, 4)
    head = m.group("kopf", (0, 0, 6.1))
    block(m, head, navy, (0, 0, 6.85), (2.0, 1.6, 1.6), 0.6)
    block(m, head, "1A1830", (0, -0.78, 6.85), (1.55, 0.12, 1.1), 0.1)
    for s in (-1, 1):
        ball(m, head, "FF5AD8", (s * 0.42, -0.88, 6.95), (0.28, 0.08, 0.34), 8, 6)
        rod(m, head, "8FA0BD", (s * 0.5, 0, 7.6), (s * 0.7, 0, 8.4), 0.05, 5)
        ball(m, head, GOLD, (s * 0.7, 0, 8.45), 0.15, 6, 4)
    ring(m, head, GOLD, (0, 0, 6.15), 0.55, 0.1, "Z", 12, 4)
    for s in (-1, 1):
        ball(m, g, GOLD, (s * 1.85, 0, 5.6), (0.8, 0.8, 0.6), 10, 8)
    arm = m.group("arm_r", (1.9, 0, 5.4))
    block(m, arm, navy, (2.0, -0.1, 4.4), (0.8, 0.8, 1.5), 0.2)
    ring(m, arm, GOLD, (2.0, -0.1, 4.6), 0.5, 0.07, "Z", 10, 4)
    block(m, arm, navy, (2.0, -0.6, 3.4), (0.8, 0.8, 1.0), 0.2)
    ball(m, arm, plate, (2.0, -0.9, 3.0), 0.5, 8, 6)
    rod(m, arm, "8FA0BD", (2.0, -0.9, 3.0), (2.0, -1.6, 4.4), 0.1, 6)
    ball(m, arm, "FF5AD8", (2.0, -1.65, 4.5), 0.3, 8, 6)
    sh = m.group("schild", (-2.5, -0.6, 4.0))
    outline = [(-0.7, -1.3), (0.7, -1.3), (1.0, 0.2), (0.7, 1.3), (-0.7, 1.3), (-1.0, 0.2)]
    for col, k, y0, th in (("6A5C90", 1.0, -0.6, 0.2), ("FF5AD8", 0.88, -0.78, 0.06), ("4A4468", 0.62, -0.84, 0.06)):
        m.add(sh, col, extrude_xy([(a * 0.8 * k, b * 1.2 * k) for a, b in outline], th, 0.04), T(-2.5, y0, 3.9) @ R(90, "X"), smooth=False)
    arm = m.group("arm_l", (-1.9, 0, 5.4))
    block(m, arm, navy, (-2.0, -0.1, 4.4), (0.8, 0.8, 1.5), 0.2)
    block(m, arm, navy, (-2.0, -0.3, 3.4), (0.8, 0.8, 1.0), 0.2)
    ball(m, arm, plate, (-2.0, -0.4, 3.0), 0.5, 8, 6)
    return m


# ---------------------------------------------------------------- Kern-Herrscher
def kernherrscher():
    m = Model("Boss_CoreSovereign")
    slate, armor = "5A5470", "6A5C7A"
    g = m.group("rumpf", (0, 0, 4.0))
    for k in range(6):
        r = 1.9 - k * 0.26
        disc(m, g, slate if k % 2 == 0 else "4A4458", (0, 0, 3.2 - k * 0.45 + 0.9), r, 0.5, "Z", 16, 0.05)
        ring(m, g, GOLD, (0, 0, 3.2 - k * 0.45 + 0.62), r * 0.95, 0.07, "Z", 16, 4)
    m.add(g, GOLD, cyl(0.38, 0.9, 10, 0.02), T(0, 0, 0.65) @ R(180, "X"))
    ball(m, g, armor, (0, 0, 5.3), (2.1, 1.6, 1.3), 18, 12)
    for s in (-1, 1):
        ball(m, g, armor, (s * 2.0, 0, 5.5), (1.0, 1.0, 0.8), 12, 8)
        ring(m, g, GOLD, (s * 2.0, 0, 5.6), 0.85, 0.09, "Z", 12, 4)
        rivets(m, g, GOLD, (s * 2.0, 0, 5.85), 0.6, 6, "Z", 0.06)
    ring(m, g, GOLD, (0, 0, 4.6), 1.9, 0.12, "Z", 22, 5)
    ball(m, g, "FFD84A", (0, -1.35, 5.3), (0.7, 0.2, 0.7), 12, 8)
    ring(m, g, GOLD, (0, -1.3, 5.3), 0.85, 0.12, "Y", 16, 5)
    rivets(m, g, GOLD, (0, -1.35, 5.3), 1.15, 10, "Y", 0.07)
    cape = m.group("umhang", (0, 0.8, 6.0))
    m.add(cape, armor, cyl(2.3, 0.8, 18, 1.5, 0.05), T(0, 0.35, 6.0) @ R(8, "X"))
    head = m.group("kopf", (0, 0, 6.5))
    block(m, head, slate, (0, 0, 7.05), (1.7, 1.5, 1.7), 0.35)
    for s in (-1, 1):
        ball(m, head, "FFD84A", (s * 0.45, -0.8, 7.2), (0.3, 0.12, 0.3), 8, 6)
        ring(m, head, GOLD, (s * 0.45, -0.78, 7.2), 0.36, 0.06, "Y", 10, 4)
    block(m, head, "4A4458", (0, -0.8, 6.7), (0.25, 0.15, 0.5), 0.04)
    block(m, head, "4A4458", (0, -0.8, 6.35), (0.8, 0.14, 0.14), 0.03)
    crown = m.group("krone", (0, 0, 8.0))
    ring(m, crown, GOLD, (0, 0, 8.05), 1.0, 0.18, "Z", 16, 5)
    for a in range(0, 360, 60):
        x, y = 1.0 * math.cos(math.radians(a)), 1.0 * math.sin(math.radians(a))
        m.add(crown, GOLD, cyl(0.28, 0.9, 6, 0.04), T(x, y, 8.5))
        ball(m, crown, "FFD84A", (x, y, 8.98), 0.1, 6, 4)
    for s in (-1, 1):
        h = m.group("hand_l" if s < 0 else "hand_r", (s * 3.0, -0.4, 2.2))
        block(m, h, GOLD, (s * 3.0, -0.4, 3.3), (1.0, 1.0, 0.7), 0.15)
        ring(m, h, "4A4458", (s * 3.0, -0.4, 3.3), 0.6, 0.08, "Z", 10, 4)
        ball(m, h, slate, (s * 3.0, -0.4, 2.5), (0.62, 0.45, 0.8), 10, 8)
        for k in (-1, 0, 1):
            m.add(h, slate, cyl(0.15, 0.7, 6, 0.1), T(s * 3.0 + k * 0.28, -0.5, 1.75))
    return m


# ---------------------------------------------------------------- Glocken-Leviathan
def glockenleviathan():
    m = Model("Boss_LeviathanBell")
    teal, dark = "2F6A8A", "1E4A66"
    g = m.group("glocke", (0, 0, 3.0))
    m.add(g, teal, cyl(2.8, 3.2, 22, 1.5, 0.08), T(0, 0, 3.6))
    ball(m, g, teal, (0, 0, 5.2), (1.5, 1.5, 0.7), 14, 8)
    ring(m, g, GOLD, (0, 0, 1.95), 2.8, 0.22, "Z", 26, 6)
    ring(m, g, GOLD, (0, 0, 2.7), 2.6, 0.1, "Z", 26, 5)
    rivets(m, g, "8FA0BD", (0, 0, 3.4), 2.4, 18, "Z", 0.08)
    for a in range(0, 360, 30):
        r = math.radians(a)
        m.add(g, "EDE8DA", cyl(0.27, 0.85, 6, 0.03), T(2.6 * math.cos(r), 2.6 * math.sin(r), 1.55) @ R(180, "X"))
    ball(m, g, "2C1A14", (0, -1.0, 1.9), (2.0, 1.3, 0.6), 14, 8)
    for s in (-1, 1):
        ball(m, g, "FFFFFF", (s * 1.0, -2.0, 3.9), 0.72, 12, 10)
        ring(m, g, GOLD, (s * 1.0, -2.05, 3.9), 0.85, 0.12, "Y", 14, 5)
        ball(m, g, "1A1830", (s * 1.0, -2.55, 3.9), (0.3, 0.14, 0.3), 8, 6)
    lamp = m.group("laterne", (0, 0.5, 5.4))
    path(m, lamp, "8FA0BD", [(0, 0.3, 5.4), (0, 0.5, 6.6), (0, -0.3, 7.0)], 0.12, 6)
    disc(m, lamp, GOLD, (0, -0.4, 7.1), 0.4, 0.25, "Z", 10, 0.03)
    ball(m, lamp, "7FFFB0", (0, -0.4, 7.45), (0.34, 0.34, 0.45), 10, 8)
    ring(m, lamp, GOLD, (0, -0.4, 7.45), 0.36, 0.05, "Z", 10, 4)
    for s in (-1, 1):
        for sy, size, name in ((-1.4, 1.0, "flosse_v"), (1.6, 0.7, "flosse_h")):
            f = m.group("%s_%s" % (name, "l" if s < 0 else "r"), (s * 2.3, sy, 1.5))
            leg_pipe(m, f, dark, (s * 2.3, sy, 2.0), (s * 2.7, sy, 1.6), (s * 3.2, sy, 0.35), 0.2 * size)
            ball(m, f, teal, (s * 3.5, sy, 0.3), (0.9 * size, 0.55 * size, 0.28), 10, 8)
    tail = m.group("kette", (0, 2.8, 1.8))
    path(m, tail, "6A7A90", curve((0, 2.7, 2.2), (0, 4.0, 2.4), (0, 4.8, 0.9), 6), 0.2, 6)
    for k in range(5):
        ring(m, tail, "8FA0BD", (0, 3.0 + k * 0.38, 2.1 + 0.15 * math.sin(k)), 0.24, 0.07, "X", 8, 4)
    rod(m, tail, GOLD, (0, 4.8, 1.6), (0, 4.8, 0.3), 0.12, 6)
    ring(m, tail, GOLD, (0, 4.8, 1.7), 0.3, 0.08, "X", 10, 4)
    m.add(tail, GOLD, box(1.2, 0.14, 0.14, 0.02), T(0, 4.8, 1.2))
    for s in (-1, 1):
        m.add(tail, GOLD, cyl(0.2, 0.7, 6, 0.04), T(s * 0.6, 4.8, 0.65) @ R(s * 60, "Y"))
    return m


# ---------------------------------------------------------------- Uhrwerk-Sphinx
def uhrwerksphinx():
    m = Model("Boss_ClockworkSphinx")
    gold, band = "E2A030", "2F6FB0"
    g = m.group("koerper", (0, 0, 2.0))
    ball(m, g, gold, (0, 1.2, 2.2), (2.2, 3.4, 1.5), 20, 14)
    ball(m, g, gold, (0, -1.6, 3.0), (1.7, 1.3, 2.0), 18, 12)
    for s in (-1, 1):
        block(m, g, gold, (s * 1.2, -3.0, 0.5), (1.1, 2.6, 1.0), 0.3)
        for k in (-1, 0, 1):
            ball(m, g, "C98A28", (s * 1.2 + k * 0.3, -4.35, 0.25), 0.23, 6, 4)
        ball(m, g, gold, (s * 1.8, 2.2, 1.3), (0.9, 1.2, 1.2), 12, 8)
        block(m, g, "C98A28", (s * 1.8, 3.2, 0.3), (1.0, 1.4, 0.6), 0.15)
        ring(m, g, "C98A28", (s * 1.2, -2.6, 1.0), 0.6, 0.08, "X", 10, 4, R(90, "Y"))
    disc(m, g, "FFF8E8", (0, -3.0, 2.9), 0.95, 0.2, "Y", 20, 0.04)
    ring(m, g, "8A5A28", (0, -3.07, 2.9), 1.05, 0.14, "Y", 20, 5)
    rod(m, g, DARK, (0, -3.15, 2.9), (0, -3.15, 3.55), 0.06, 5)
    rod(m, g, DARK, (0, -3.15, 2.9), (0.4, -3.15, 2.7), 0.06, 5)
    rivets(m, g, "C98A28", (0, -3.1, 2.9), 1.3, 10, "Y", 0.07)
    gear = m.group("zahnrad", (2.3, 0.8, 3.0))
    m.add(gear, "F08030", gear_mesh(1.0, 0.35, 12), T(2.4, 0.8, 3.0) @ R(90, "Y")) if "gear_mesh" in globals() else disc(m, gear, "F08030", (2.4, 0.8, 3.0), 0.95, 0.35, "X", 12, 0.05)
    disc(m, gear, "8A5A28", (2.5, 0.8, 3.0), 0.3, 0.4, "X", 10, 0.03)
    before = {k: len(bm.verts) for k, bm in m.meshes.items()}
    head = m.group("kopf", (0, -1.6, 4.2))
    block(m, head, "D9A040", (0, -1.9, 5.1), (1.5, 1.4, 1.9), 0.3)
    for s in (-1, 1):
        ball(m, head, "5FE0FF", (s * 0.45, -2.5, 5.3), (0.3, 0.12, 0.3), 8, 6)
        ring(m, head, "5FE0FF", (s * 0.45, -2.48, 5.3), 0.36, 0.06, "Y", 10, 4)
    block(m, head, "C98A28", (0, -2.5, 4.85), (0.35, 0.15, 0.6), 0.04)
    block(m, head, "8A5A28", (0, -2.5, 4.4), (0.8, 0.14, 0.14), 0.03)
    m.add(head, band, cyl(1.6, 0.4, 14, 1.2, 0.04), T(0, -1.7, 6.2))
    for s in (-1, 1):
        block(m, head, gold, (s * 1.05, -1.9, 4.4), (0.55, 0.9, 3.0), 0.15)
        for k in range(4):
            block(m, head, band if k % 2 == 0 else "1E3A66", (s * 1.05, -1.9, 5.5 - k * 0.7), (0.6, 0.95, 0.3), 0.04)
    ball(m, head, band, (0, -1.1, 6.1), (1.5, 1.2, 0.6), 12, 8)
    for k in range(4):
        block(m, head, gold if k % 2 == 0 else band, (0, -1.5 + k * 0.05, 6.4 - k * 0.0), (1.4 - k * 0.05, 0.15, 0.25), 0.03) if False else None
    ball(m, head, "5FE0FF", (0, -2.5, 6.35), (0.25, 0.1, 0.25), 8, 6)
    shift(m, before, (0, -0.8, 0.5))
    tail = m.group("schwanz", (0, 4.2, 1.8))
    path(m, tail, "8A6A30", curve((0, 3.9, 1.6), (0, 5.6, 1.8), (0, 5.4, 3.2), 6), 0.14, 6)
    ball(m, tail, "F08030", (0, 5.4, 3.35), 0.38, 8, 6)
    return m


MODELS.update({"Boss_GoldColossus": (goldkoloss, 9.0, 9.0), "Boss_SkyWhale": (himmelswal, 8.0, 9.0),
               "Boss_SlagHeart": (schlackenherz, 7.0, 9.0), "Boss_Hafenkrabbe": (hafenkrabbe, 8.0, 5.0),
               "Boss_GridWarden": (netzwaechter, 7.0, 9.0), "Boss_CoreSovereign": (kernherrscher, 8.0, 9.5),
               "Boss_LeviathanBell": (glockenleviathan, 9.0, 8.0), "Boss_ClockworkSphinx": (uhrwerksphinx, 8.0, 7.0)})
