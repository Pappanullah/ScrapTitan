"""Bosse Neubau Teil 2 (Runde 5): Moor-Mutter, Schlacken-Herz, Himmelswal, Hafenkrabbe, Frost, Magma, Gold, Netz, Kern.
Laeuft nach blender_bosse.py ... blender_bosse4.py."""

import math

STEEL2 = "6E7688"


def stack(m, g, colors, at, radii, height_each, axis="Z"):
    """Gestapelte Ringscheiben (Arme/Beine aus Segmenten)."""
    x, y, z = at
    for i, r in enumerate(radii):
        disc(m, g, colors[i % len(colors)], (x, y, z + i * height_each), r, height_each * 0.95, axis, 14, 0.05)


def box_fist(m, g, color, at, size, knuckle=GOLD):
    x, y, z = at
    block(m, g, color, (x, y, z), (size * 1.2, size * 1.1, size), 0.22)
    for k in (-1.5, -0.5, 0.5, 1.5):
        ball(m, g, knuckle, (x + k * size * 0.27, y - size * 0.58, z + size * 0.12), size * 0.13, 5, 3)


# ================================================================ Moor-Mutter
def moor_v5():
    m = Model("Boss_BogMother")
    moss, dmoss, violet = "468250", "37683F", "BE5AFF"
    steel = "4A556E"
    g = m.group("koerper", (0, 0, 2.2))
    ball(m, g, moss, (0, 0, 3.3), (2.45, 2.2, 2.25), 22, 16)
    ball(m, g, moss, (0, 0, 5.8), (1.65, 1.55, 1.5), 20, 14)
    ring(m, g, GOLD, (0, 0, 4.55), 1.75, 0.2, "Z", 24, 6)
    ring(m, g, GOLD, (0, 0, 4.2), 1.85, 0.08, "Z", 24, 4)
    rivets(m, g, "BFA060", (0, 0, 4.55), 1.93, 22, "Z", 0.07)
    for rz in (2.4,):
        ring(m, g, dmoss, (0, 0, 3.3), 2.4, 0.06, "Y", 28, 4)
        ring(m, g, dmoss, (0, 0, 3.3), 2.2, 0.06, "X", 28, 4)
    rivets(m, g, "BFA060", (0, 0, 3.3), 2.43, 20, "Y", 0.07)
    ring(m, g, GOLD, (0, -2.05, 3.2), 1.12, 0.2, "Y", 22, 6)
    disc(m, g, "5A2A9A", (0, -2.05, 3.2), 1.0, 0.2, "Y", 20, 0.03)
    ball(m, g, violet, (0, -2.12, 3.2), (0.95, 0.18, 0.95), 16, 10)
    for bx, bz, br in ((-0.35, 3.0, 0.2), (0.3, 3.5, 0.25), (0.45, 2.8, 0.14), (-0.1, 3.75, 0.14)):
        ball(m, g, "E8B8FF", (bx, -2.28, bz), br, 8, 6)
    rivets(m, g, "8FA0BD", (0, -2.2, 3.2), 1.3, 10, "Y", 0.08)
    for s in (-1, 1):
        ring(m, g, GOLD, (s * 0.62, -1.42, 6.1), 0.52, 0.12, "Y", 14, 5)
        ball(m, g, violet, (s * 0.62, -1.45, 6.1), (0.45, 0.22, 0.45), 12, 8)
        ball(m, g, "FFFFFF", (s * 0.62, -1.6, 6.1), (0.28, 0.1, 0.3), 8, 6)
        ball(m, g, "1A1030", (s * 0.62, -1.66, 6.05), 0.13, 6, 4)
        disc(m, g, steel, (s * 1.62, 0, 5.9), 0.28, 0.3, "X", 8, 0.03)
    m.add(g, DARK, box(0.95, 0.2, 0.3, 0.07), T(0, -1.55, 5.2))
    for x in (-0.33, -0.11, 0.11, 0.33):
        m.add(g, "EDE8DA", box(0.1, 0.22, 0.14, 0.01), T(x, -1.6, 5.22), smooth=False)
    ring(m, g, GOLD, (0, 0, 6.95), 1.1, 0.07, "Z", 16, 4)
    for s in (-1, 1):
        for y in (-0.95, 0.9):
            x = s * 1.25
            disc(m, g, "2C3244", (x, y, 0.25), 0.82, 0.5, "Z", 14, 0.08)
            ring(m, g, GOLD, (x, y, 0.55), 0.8, 0.1, "Z", 14, 4)
            disc(m, g, steel, (x, y, 1.1), 0.5, 1.1, "Z", 12, 0.05)
            ball(m, g, GOLD, (x, y, 1.75), 0.62, 10, 8)
            rivets(m, g, "8FA0BD", (x, y - 0.1, 1.75), 0.5, 5, "Y", 0.07)
    head = m.group("deckel", (0, 0, 7.0))
    tilt = R(10, "Y")
    m.add(head, moss, cyl(2.65, 0.45, 24, 2.45, 0.05), T(0, 0, 7.15) @ tilt)
    m.add(head, moss, half_ball(20, 10, "upper"), T(0, 0, 7.35) @ tilt @ S(1.95, 1.95, 0.75))
    ring(m, head, GOLD, (0, 0, 7.12), 2.62, 0.14, "Z", 26, 5, tilt)
    ring(m, head, GOLD, (0.1, 0, 8.25), 0.62, 0.12, "Y", 12, 5, tilt)
    for s2 in (-1, 1):
        ball(m, head, GOLD, (s2 * 0.62 + 0.15, 0, 8.0), 0.17, 6, 4)
    rivets(m, head, "BFA060", (0, 0, 7.05), 2.4, 14, "Z", 0.08)
    arm = m.group("arm_l", (-2.3, 0, 4.2))
    ball(m, arm, GOLD, (-2.35, 0, 4.2), 0.62, 10, 8)
    for k in range(5):
        disc(m, arm, steel if k % 2 == 0 else "2C3244", (-2.75 - k * 0.08, -0.3 - k * 0.15, 3.7 - k * 0.45), 0.4, 0.4, "Z", 10, 0.04)
    ring(m, arm, GOLD, (-3.0, -1.0, 1.7), 0.5, 0.1, "Z", 10, 4)
    ball(m, arm, "6A6A78", (-3.05, -1.1, 1.3), 0.45, 8, 6)
    rod(m, arm, GOLD, (-3.1, -1.2, 2.2), (-3.1, -1.3, 0.55), 0.13, 8)
    ball(m, arm, GOLD, (-3.1, -1.45, 0.7), (0.8, 0.28, 1.0), 12, 8)
    arm = m.group("arm_r", (2.3, 0, 4.2))
    ball(m, arm, GOLD, (2.35, 0, 4.2), 0.62, 10, 8)
    for k in range(5):
        disc(m, arm, steel if k % 2 == 0 else "2C3244", (2.75 + k * 0.08, -0.3 - k * 0.15, 3.7 - k * 0.45), 0.4, 0.4, "Z", 10, 0.04)
    m.add(arm, GOLD, cyl(0.42, 0.7, 10, 0.25, 0.03), T(3.0, -1.0, 1.4))
    ring(m, arm, GOLD, (3.0, -1.0, 1.75), 0.45, 0.08, "Z", 10, 4)
    egg = m.group("eier", (0, 2.4, 4.6))
    block(m, egg, GOLD, (0, 2.3, 4.2), (3.0, 0.5, 0.4), 0.08)
    for x in (-0.95, 0, 0.95):
        ball(m, egg, "F0E4C4", (x, 2.5, 4.9), (0.52, 0.45, 0.72), 10, 8)
        ring(m, egg, GOLD, (x, 2.5, 4.35), 0.5, 0.06, "Z", 10, 3)
    return m


# ================================================================ Schlacken-Herz
def slag_v5():
    m = Model("Boss_SlagHeart")
    maroon, dmar, band, steel = "8B3A2A", "5A3328", "B59A62", "6A6A72"
    g = m.group("herz", (0, 0, 6.0))
    for s in (-1, 1):
        ball(m, g, maroon, (s * 1.25, 0, 7.0), (1.9, 1.75, 1.75), 20, 14)
    ball(m, g, maroon, (0, 0, 6.1), (2.5, 1.9, 2.2), 20, 14)
    ball(m, g, maroon, (0, -0.05, 4.7), (1.55, 1.35, 1.7), 16, 12)
    ball(m, g, dmar, (0, 0.0, 3.4), (0.7, 0.6, 0.55), 10, 8)
    ring(m, g, band, (0, 0, 5.75), 1.0, 0.15, "Z", 32, 5, S(2.45, 1.9, 1.0))
    rivets(m, g, "D8C890", (0, -1.95, 6.2), 0.0001, 1, "Y", 0.09)
    for x in (-2.0, -1.4, -0.7, 0.0, 0.7, 1.4, 2.0):
        zz = 6.2
        yy = -1.95 * math.sqrt(max(0.05, 1 - (x / 2.55) ** 2))
        ball(m, g, "D8C890", (x, yy - 0.02, zz), 0.1, 5, 3)
    block(m, g, band, (0, 1.9, 6.4), (0.5, 0.14, 4.0), 0.03)
    block(m, g, band, (-1.4, 1.5, 6.4), (0.4, 0.14, 3.0), 0.03, R(-25, "Z"))
    for s in (-1, 1):
        ball(m, g, "FFAA33", (s * 0.95, -1.55, 7.25), (0.5, 0.25, 0.42), 12, 8)
        ball(m, g, "FFE080", (s * 0.95, -1.7, 7.25), (0.28, 0.12, 0.26), 8, 6)
        ball(m, g, "1A0F0A", (s * 0.95, -1.78, 7.2), 0.14, 6, 4)
        m.add(g, "2A1610", box(1.25, 0.28, 0.32, 0.06), T(s * 0.95, -1.62, 7.95) @ R(-s * 24, "Y"), smooth=False)
    m.add(g, "2C3244", box(1.8, 0.34, 1.15, 0.2), T(0, -1.55, 4.95))
    for x in (-0.6, -0.2, 0.2, 0.6):
        m.add(g, "FF8A1F", box(0.13, 0.4, 0.8, 0.02), T(x, -1.72, 4.95), smooth=False)
    for k, (x, z) in enumerate(((-0.6, 5.0),)):
        pass
    for a, b in (((-2.3, -1.2, 7.3), (-1.7, -1.5, 6.5)), ((-1.7, -1.5, 6.5), (-1.9, -1.55, 5.7)), ((1.9, -1.35, 7.0), (1.3, -1.6, 6.3)),
                 ((1.3, -1.6, 6.3), (1.6, -1.55, 5.4)), ((-0.9, -1.55, 4.1), (-1.3, -1.35, 3.8)), ((0.9, -1.55, 4.3), (1.2, -1.4, 3.8))):
        rod(m, g, "FF8A1F", a, b, 0.06, 5)
    for k, (x, h, lean) in enumerate(((-1.6, 1.3, -0.4), (1.6, 1.1, 0.4), (0, 1.5, 0.0))):
        ch = m.group("schlot%d" % (k + 1), (x, 0.1, 8.5))
        path(m, ch, "7A5A4A", [(x, 0.1, 8.3), (x + lean * 0.3, 0.1, 8.3 + h * 0.5), (x + lean, 0.1, 8.3 + h)], 0.34, 8)
        ring(m, ch, band, (x + lean, 0.1, 8.3 + h), 0.38, 0.1, "Z", 10, 4)
        ring(m, ch, band, (x, 0.1, 8.4), 0.42, 0.1, "Z", 10, 4)
        for q, (dx, dz, rr) in enumerate(((0.1, 0.4, 0.32), (0.45, 0.9, 0.4), (0.85, 1.5, 0.3))):
            ball(m, ch, "F2EEE6", (x + lean + dx, 0.1, 8.3 + h + dz), rr, 8, 6)
    for k, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        lg = m.group("bein%d" % (k + 1), (sx * 1.5, sy * 0.9, 4.0))
        leg_pipe(m, lg, steel, (sx * 1.5, sy * 0.9, 4.3), (sx * 2.2, sy * 1.35, 2.4), (sx * 1.95, sy * 1.45, 0.55), 0.4)
        ring(m, lg, band, (sx * 1.65, sy * 1.0, 3.6), 0.42, 0.09, "Z", 10, 4)
        ring(m, lg, band, (sx * 2.0, sy * 1.45, 1.1), 0.38, 0.09, "Z", 10, 4)
        block(m, lg, dmar, (sx * 1.95, sy * 1.45, 0.3), (1.0, 1.2, 0.6), 0.2)
        rivets(m, lg, band, (sx * 2.2, sy * 1.35, 2.4), 0.42, 5, "Z", 0.06)
    return m


# ================================================================ Himmelswal
def wal_v5():
    m = Model("Boss_SkyWhale")
    blue, belly, fin = "4A86D8", "F2E6C8", "5C94E0"
    g = m.group("koerper", (0, 0, 5.8))
    ball(m, g, blue, (0, 0.2, 6.2), (2.6, 2.75, 2.45), 24, 16)
    ball(m, g, belly, (0, -0.5, 5.3), (2.3, 2.45, 1.6), 20, 12)
    for z in (4.6, 5.0, 5.4):
        ring(m, g, "DCCFA8", (0, -0.5, z), 1.0, 0.03, "Z", 28, 3, S(2.2 * math.sqrt(1 - ((z - 5.3) / 1.6) ** 2) + 0.05, 2.4 * math.sqrt(1 - ((z - 5.3) / 1.6) ** 2) + 0.05, 1.0))
    m.add(g, "2C3A5A", box(1.7, 0.1, 0.12, 0.03), T(0, -2.9, 5.55) @ R(6, "X"))
    for s in (-1, 1):
        ball(m, g, "1A2A4A", (s * 1.35, -2.3, 6.5), (0.5, 0.3, 0.62), 12, 10)
        ball(m, g, "FFFFFF", (s * 1.28, -2.52, 6.68), 0.14, 6, 4)
        ball(m, g, "8CB8F0", (s * 1.45, -2.25, 5.65), (0.5, 0.3, 0.3), 10, 6)
        m.add(g, fin, cyl(0.55, 1.0, 8, 0.05), T(s * 1.5, -0.8, 8.4) @ R(s * 22, "Y"))
    for y in (-1.3, 0.1, 1.5):
        ring(m, g, "6FA6E8", (0, y, 6.4), 2.35, 0.06, "Y", 24, 4)
    rivets(m, g, "A8C8F8", (0, -0.2, 6.4), 2.52, 14, "Y", 0.08)
    rivets(m, g, "A8C8F8", (0, 0.1, 6.4), 2.55, 14, "X", 0.08)
    tail = m.group("schwanz", (0, 2.6, 6.2))
    path(m, tail, blue, bezier((0, 2.3, 6.2), (0, 4.0, 6.4), (0, 4.4, 8.0), 6), 0.7, 8, [0.9, 0.85, 0.8, 0.7, 0.6, 0.5, 0.42])
    for s in (-1, 1):
        ball(m, tail, fin, (s * 1.15, 4.6, 8.5), (1.25, 0.35, 0.65), 12, 8)
    ch = m.group("schlot", (0, 0.2, 8.4))
    disc(m, ch, "8FA0BD", (0, 0.2, 8.95), 0.5, 1.1, "Z", 12, 0.05)
    ring(m, ch, "5A6A88", (0, 0.2, 9.5), 0.55, 0.12, "Z", 12, 4)
    ring(m, ch, "5A6A88", (0, 0.2, 8.55), 0.7, 0.1, "Z", 12, 4)
    for s in (-1, 1):
        pr = m.group("prop_l" if s < 0 else "prop_r", (s * 2.8, -0.3, 5.3))
        rod(m, pr, "B08A5A", (s * 2.3, -0.3, 5.3), (s * 3.35, -0.3, 5.3), 0.22, 8)
        ring(m, pr, GOLD, (s * 2.55, -0.3, 5.3), 0.3, 0.08, "X", 10, 4)
        ball(m, pr, GOLD, (s * 3.4, -0.3, 5.3), 0.26, 8, 6)
        blade(m, pr, "C89850", (s * 3.5, -0.3, 4.2), (s * 3.5, -0.3, 6.4), 0.28, 0.07)
        blade(m, pr, "C89850", (s * 3.5, 0.55, 5.3), (s * 3.5, -1.15, 5.3), 0.2, 0.06)
    bk = m.group("korb", (0, -0.3, 0))
    block(m, bk, "A5703F", (0, -0.3, 0.85), (2.9, 2.5, 1.7), 0.12)
    for z in (0.3, 0.7, 1.1, 1.5):
        block(m, bk, "C28A52", (0, -0.3, z), (3.0, 2.6, 0.14), 0.03)
    for x in (-1.1, -0.55, 0, 0.55, 1.1):
        block(m, bk, "8A5A28", (x, -1.6, 0.85), (0.14, 0.06, 1.6), 0.01)
    block(m, bk, "6A4A22", (0, -0.3, 1.75), (3.2, 2.8, 0.2), 0.05)
    for x in (-1.5, 1.5):
        for y in (-1.55, 0.95):
            ball(m, bk, STEEL2, (x, y, 1.75), 0.14, 6, 4)
            rod(m, bk, "8A5A28", (x, y, 1.8), (x * 0.75, y * 0.5 - 0.15, 4.0), 0.07, 6)
    return m


# ================================================================ Hafenkrabbe
def krabbe_v5():
    m = Model("Boss_Hafenkrabbe")
    red, dark, claw = "D8603A", "A83E22", "F0B848"
    g = m.group("koerper", (0, 0, 2.4))
    block(m, g, red, (0, 0, 2.55), (4.1, 3.1, 1.9), 0.55)
    block(m, g, dark, (0, 0, 2.95), (4.2, 3.2, 0.2), 0.06)
    block(m, g, dark, (0, 0, 1.75), (4.15, 3.15, 0.18), 0.05)
    for x in (-1.4, 1.4):
        block(m, g, STEEL2, (x, -1.6, 2.95), (0.45, 0.14, 0.5), 0.04)
        block(m, g, STEEL2, (x, 1.6, 2.95), (0.45, 0.14, 0.5), 0.04)
    for s in (-1, 1):
        for y in (-1.1, 0.0, 1.1):
            ball(m, g, "8FA0BD", (s * 2.1, y, 2.55), 0.1, 5, 3)
    for x in (-1.5, -0.5, 0.5, 1.5):
        for z in (2.2, 3.1):
            ball(m, g, "8FA0BD", (x, -1.62, z), 0.09, 5, 3)
    for s in (-1, 1):
        rod(m, g, "6A7488", (s * 0.8, -1.0, 3.5), (s * 0.8, -1.1, 3.95), 0.12, 6)
        ring(m, g, "8FA0BD", (s * 0.8, -1.1, 4.25), 0.4, 0.1, "Y", 12, 4)
        ball(m, g, "FFF4D0", (s * 0.8, -1.1, 4.25), (0.34, 0.22, 0.34), 10, 8)
        ball(m, g, "1A1A22", (s * 0.8, -1.3, 4.25), 0.15, 6, 4)
    m.add(g, "2C2A30", box(1.5, 0.2, 0.75, 0.2), T(0, -1.62, 2.1))
    for x in (-0.45, -0.15, 0.15, 0.45):
        m.add(g, "F0E8D0", box(0.14, 0.22, 0.2, 0.0), T(x, -1.7, 2.22), smooth=False)
    path(m, g, "8FA0BD", [(0.8, 0.4, 3.4), (0.8, 0.4, 4.6), (1.2, 0.4, 5.0), (1.6, 0.4, 4.7)], 0.17, 8)
    ring(m, g, "8FA0BD", (0.8, 0.4, 3.6), 0.28, 0.07, "Z", 8, 3)
    disc(m, g, "C28A52", (-0.8, 0.5, 3.55), 0.38, 0.45, "Z", 12, 0.05)
    ring(m, g, "8A5A28", (-0.8, 0.5, 3.35), 0.4, 0.05, "Z", 12, 3)
    for s in (-1, 1):
        for k, y in enumerate((-1.0, 0.0, 1.0)):
            lg = m.group("bein_%s%d" % ("l" if s < 0 else "r", k), (s * 1.9, y, 1.8))
            leg_pipe(m, lg, "E8704A", (s * 1.95, y, 1.8), (s * 2.9, y * 1.2, 2.3), (s * 3.5, y * 1.6, 0.15), 0.2)
    for s, sc in ((-1, 0.95), (1, 0.75)):
        a = m.group("schere_l" if s < 0 else "schere_r", (s * 2.2, -0.9, 2.6))
        limb(m, a, (red, dark), curve((s * 2.0, -0.7, 2.7), (s * 3.1, -1.1, 3.0), (s * 3.2, -1.4, 3.9), 4), 0.36, 0.3, 8)
        ball(m, a, STEEL2, (s * 3.0, -1.0, 3.0), 0.3, 8, 6)
        ball(m, a, claw, (s * 3.2, -1.45, 4.1), 0.68 * sc, 10, 8)
        ring(m, a, dark, (s * 3.2, -1.45, 3.7), 0.6 * sc, 0.08, "Z", 10, 4)
        m.add(a, claw, box(0.62 * sc, 0.5 * sc, 1.5 * sc, 0.12), T(s * 3.2 + s * 0.2, -1.45, 5.0 * 1.0 + (sc - 1) * 0.3) @ R(-s * 12, "Y"), smooth=False)
        m.add(a, claw, box(0.5 * sc, 0.45 * sc, 1.15 * sc, 0.12), T(s * 3.2 - s * 0.42, -1.45, 4.85 + (sc - 1) * 0.2) @ R(s * 32, "Y"), smooth=False)
        for t in (0, 1, 2):
            m.add(a, "6A3A18", box(0.1 * sc, 0.3 * sc, 0.14 * sc, 0.0), T(s * 3.2 - s * (0.12 + t * 0.12), -1.45, 4.3 + t * 0.22) @ R(s * 25, "Y"), smooth=False)
    return m


# ================================================================ Frost-Vorarbeiter / Magma-Schmied: stockiger
def frost_v5():
    m = Model("Boss_FrostForeman")
    steel, light, ice, dark = "5B7FA6", "7C9FC4", "A8EEFF", "2C3244"
    g = m.group("koerper", (0, 0, 3.0))
    for s in (-1, 1):
        block(m, g, dark, (s * 1.25, -0.25, 0.4), (1.9, 2.4, 0.8), 0.25)
        block(m, g, steel, (s * 1.25, 0, 1.4), (1.5, 1.5, 1.3), 0.3)
        ball(m, g, GOLD, (s * 1.25, -0.8, 2.15), 0.5, 8, 6)
        rivets(m, g, "5B7FA6", (s * 1.25, -0.85, 2.15), 0.55, 6, "Y", 0.06)
        block(m, g, steel, (s * 1.25, 0, 3.0), (1.7, 1.6, 1.7), 0.35)
        ring(m, g, GOLD, (s * 1.25, 0, 1.4), 0.85, 0.09, "Z", 12, 4)
    block(m, g, "2C3244", (0, 0, 3.85), (4.0, 2.4, 0.6), 0.12)
    block(m, g, GOLD, (0, -1.25, 3.85), (0.9, 0.1, 0.5), 0.03)
    block(m, g, steel, (0, 0, 5.4), (4.3, 2.5, 3.1), 0.7)
    block(m, g, light, (0, -1.3, 5.3), (2.4, 0.2, 2.2), 0.1)
    disc(m, g, GOLD, (0, -1.43, 5.5), 0.85, 0.2, "Y", 18, 0.03)
    ball(m, g, "3CC8FF", (0, -1.55, 5.5), (0.62, 0.15, 0.62), 12, 10)
    rivets(m, g, GOLD, (0, -1.45, 5.5), 1.1, 10, "Y", 0.07)
    for s in (-1, 1):
        panel(m, g, "6A8DB4", (s * 1.9, -1.2, 5.2), (0.65, 0.14, 2.2))
    block(m, g, "EDE8DA", (2.35, -0.6, 3.5), (0.2, 1.0, 1.35), 0.03)
    block(m, g, GOLD, (2.35, -0.6, 4.25), (0.25, 0.4, 0.16), 0.02)
    head = m.group("kopf", (0, 0, 7.0))
    ball(m, head, steel, (0, 0, 7.55), (1.25, 1.15, 1.0), 14, 10)
    ball(m, head, "5FB6D8", (0, -0.75, 7.45), (0.85, 0.5, 0.65), 12, 8)
    for s in (-1, 1):
        ball(m, head, "3CC8FF", (s * 0.38, -1.05, 7.6), (0.2, 0.1, 0.13), 8, 6)
    ball(m, head, "CFF2FF", (0, -1.0, 7.15), (0.95, 0.55, 0.6), 12, 8)
    for bx in (-0.6, 0.6):
        ball(m, head, "BFEAFF", (bx, -0.95, 6.8), (0.5, 0.45, 0.65), 10, 8)
    ball(m, head, "DFF8FF", (0, -1.05, 6.5), (0.55, 0.45, 0.8), 10, 8)
    m.add(head, steel, half_ball(18, 10, "upper"), T(0, 0, 8.0) @ S(1.5, 1.4, 0.95))
    m.add(head, steel, cyl(1.9, 0.18, 20, 1.75, 0.03), T(0, -0.05, 8.0))
    ring(m, head, GOLD, (0, 0, 8.1), 1.45, 0.1, "Z", 18, 4)
    block(m, head, GOLD, (0, 0, 8.95), (0.3, 2.7, 0.14), 0.03)
    disc(m, head, GOLD, (0, -1.4, 8.5), 0.4, 0.14, "Y", 12, 0.02)
    ball(m, head, "FFF0A0", (0, -1.52, 8.5), 0.26, 8, 6)
    for s in (-1, 1):
        a = m.group("arm_l" if s < 0 else "arm_r", (s * 2.6, 0, 6.5))
        ball(m, a, GOLD, (s * 2.7, 0, 6.6), (1.35, 1.2, 0.85), 12, 8)
        ring(m, a, GOLD, (s * 2.7, 0, 6.5), 1.2, 0.1, "Z", 14, 4)
        rivets(m, a, GOLD, (s * 2.7, 0, 6.75), 1.0, 8, "Z", 0.07)
        for k, (dx, dy, hh, rr) in enumerate(((0, 0, 1.9, 0.5), (0.55, 0.3, 1.5, 0.38), (-0.5, 0.3, 1.4, 0.36), (0.1, -0.5, 1.2, 0.34), (-0.8, -0.2, 1.0, 0.3))):
            m.add(a, ice, cyl(rr, hh, 6, 0.04), T(s * 2.7 + s * dx, dy, 6.9 + hh / 2) @ R(s * dx * 25, "Y"), smooth=False)
        block(m, a, steel, (s * 2.95, 0, 5.0), (1.6, 1.6, 2.2), 0.35)
        ring(m, a, GOLD, (s * 2.95, 0, 5.2), 0.98, 0.12, "Z", 14, 4)
        block(m, a, light, (s * 2.95, -0.05, 3.2), (1.9, 1.8, 1.7), 0.35)
        ring(m, a, GOLD, (s * 2.95, -0.05, 3.7), 1.05, 0.1, "Z", 14, 4)
        box_fist(m, a, light, (s * 2.95, -0.2, 2.1), 1.5)
    return m


def magma_v5():
    m = Model("Boss_MagmaSmith")
    brown, dbrown, leather, steel = "7A4A3A", "5A3328", "A5703F", "8FA0BD"
    g = m.group("koerper", (0, 0, 3.0))
    for s in (-1, 1):
        block(m, g, "2C3244", (s * 1.3, -0.25, 0.4), (2.0, 2.5, 0.8), 0.25)
        block(m, g, brown, (s * 1.3, 0, 1.5), (1.6, 1.6, 1.5), 0.3)
        ball(m, g, GOLD, (s * 1.3, -0.85, 2.3), 0.5, 8, 6)
        block(m, g, brown, (s * 1.3, 0, 3.1), (1.8, 1.7, 1.8), 0.35)
        ring(m, g, GOLD, (s * 1.3, 0, 1.5), 0.9, 0.09, "Z", 12, 4)
    block(m, g, "2C3244", (0, 0, 4.0), (4.2, 2.7, 0.5), 0.12)
    block(m, g, brown, (0, 0, 5.6), (4.5, 3.0, 3.3), 0.9)
    block(m, g, leather, (0, -1.5, 4.6), (3.0, 0.16, 2.8), 0.04)
    for x in (-1.2, -0.6, 0, 0.6, 1.2):
        ball(m, g, GOLD, (x, -1.62, 3.4), 0.09, 5, 3)
    disc(m, g, GOLD, (0, -1.7, 5.6), 1.2, 0.28, "Y", 20, 0.04)
    ball(m, g, "FF8A1F", (0, -1.82, 5.6), (0.96, 0.15, 0.96), 14, 10)
    for x in (-0.5, -0.17, 0.17, 0.5):
        m.add(g, DARK, box(0.09, 0.12, 1.7, 0.0), T(x * 1.4, -1.97, 5.6), smooth=False)
    ring(m, g, BRASS2, (0, -1.8, 5.6), 1.15, 0.09, "Y", 18, 4)
    rivets(m, g, GOLD, (0, -1.75, 5.6), 1.3, 12, "Y", 0.07)
    for s in (-1, 1):
        m.add(g, "2C3244", box(0.45, 0.14, 3.2, 0.03), T(s * 1.1, -1.55, 6.1) @ R(s * 8, "Y"), smooth=False)
        rod(m, g, "B08A5A", (s * 1.2, 1.4, 6.0), (s * 1.2, 1.7, 8.7), 0.4, 8)
        ring(m, g, GOLD, (s * 1.2, 1.5, 6.4), 0.5, 0.08, "Z", 10, 4)
        disc(m, g, "4A556E", (s * 1.2, 1.7, 8.8), 0.52, 0.5, "Z", 8, 0.04)
    head = m.group("kopf", (0, 0, 7.5))
    ball(m, head, brown, (0, 0, 8.05), (1.55, 1.35, 1.2), 14, 10)
    ball(m, head, "2C3244", (0, 0, 7.4), (1.0, 0.85, 0.55), 10, 6)
    m.add(head, "2C3244", half_ball(16, 8, "upper"), T(0, 0.05, 8.7) @ S(1.65, 1.45, 0.75))
    block(m, head, "2C3244", (0, -1.05, 8.9), (2.3, 1.3, 0.18), 0.05, R(-14, "X"))
    block(m, head, GOLD, (0, -1.7, 8.7), (1.3, 0.1, 0.45), 0.03)
    for s in (-1, 1):
        ball(m, head, "FF8A1F", (s * 0.62, -1.25, 8.15), (0.32, 0.14, 0.24), 8, 6)
    ring(m, head, BRASS2, (0, -1.32, 7.4), 0.55, 0.1, "Y", 12, 4)
    disc(m, head, "B08A5A", (0, -1.35, 7.4), 0.42, 0.3, "Y", 10, 0.03)
    for s in (-1, 1):
        rod(m, head, "2C3244", (s * 0.28, -1.5, 7.55), (s * 0.28, -1.5, 7.25), 0.06, 4)
        a = m.group("arm_l" if s < 0 else "arm_r", (s * 2.7, 0, 6.8))
        ball(m, a, brown, (s * 2.85, 0, 6.9), (1.3, 1.15, 0.95), 12, 8)
        ring(m, a, GOLD, (s * 2.85, 0, 7.0), 1.0, 0.1, "Z", 12, 4)
        block(m, a, brown, (s * 3.1, 0, 5.2), (1.6, 1.55, 2.4), 0.35)
        ring(m, a, GOLD, (s * 3.1, 0, 5.5), 0.95, 0.11, "Z", 12, 4)
        block(m, a, dbrown, (s * 3.1, -0.15, 3.4), (1.7, 1.6, 1.6), 0.3)
        ring(m, a, GOLD, (s * 3.1, -0.15, 3.0), 0.98, 0.1, "Z", 12, 4)
    box_fist(m, "arm_l", dbrown, (-3.1, -0.3, 2.2), 1.5)
    rod(m, "arm_l", "B08A5A", (-3.1, -1.0, 1.0), (-3.1, -1.0, 4.4), 0.22, 8)
    block(m, "arm_l", steel, (-3.1, -1.0, 4.8), (2.6, 1.6, 1.6), 0.2)
    block(m, "arm_l", GOLD, (-1.9, -1.0, 4.8), (0.22, 1.7, 1.7), 0.03)
    block(m, "arm_l", GOLD, (-4.3, -1.0, 4.8), (0.22, 1.7, 1.7), 0.03)
    ball(m, "arm_r", STEEL2, (3.1, -0.3, 2.4), 0.5, 8, 6)
    for s in (-1, 1):
        rod(m, "arm_r", steel, (3.1, -0.4, 2.3), (3.1 + s * 0.8, -0.7, 0.9), 0.3, 8)
        rod(m, "arm_r", steel, (3.1 + s * 0.8, -0.7, 0.9), (3.1 + s * 0.3, -0.8, 0.1), 0.26, 8)
    ball(m, "arm_r", GOLD, (3.1, -0.4, 2.4), 0.4, 8, 6)
    return m


# ================================================================ Gold, Netz, Kern: Feinschliff
def gold_v5():
    m = _prev["Boss_GoldColossus"][0]()
    g = "koerper"
    for s in (-1, 1):
        ring(m, g, "B07818", (s * 1.15, 0, 0.55), 0.95, 0.09, "Z", 14, 4)
        ball(m, g, GOLD, (s * 1.15, -0.85, 2.15), 0.55, 8, 6)
        rivets(m, g, "8A5A18", (s * 1.15, -0.9, 2.15), 0.62, 6, "Y", 0.06)
        block(m, g, "E2A030", (s * 1.15, -0.5, 0.35), (2.0, 2.7, 0.7), 0.25)
    for z in (3.3, 4.2, 5.1):
        block(m, g, "8A5A18", (2.5, -1.0, z), (0.4, 0.5, 0.7), 0.06)
    return m


def netz_v5():
    m = _prev["Boss_GridWarden"][0]()
    for s in (-1, 1):
        block(m, "koerper", "2C3244", (s * 0.8, -0.4, 0.3), (1.5, 2.0, 0.6), 0.15)
    for k in range(3):
        path(m, "koerper", "1A1830", [(-0.9 + k * 0.9, -0.85, 4.1), (-0.7 + k * 0.9, -1.0, 3.7), (-0.6 + k * 0.9, -0.9, 3.3)], 0.07, 5)
    for s in (-1, 1):
        path(m, "kopf", "8FA0BD", bezier((s * 0.5, 0, 7.6), (s * 0.75, 0, 8.0), (s * 0.55, 0, 8.4), 5), 0.05, 4)
    return m


def kern_v5():
    m = _prev["Boss_CoreSovereign"][0]()
    for s in (-1, 1):
        for k in range(3):
            ball(m, "rumpf", "7A6C90", (s * (1.9 + k * 0.3), 0, 6.0 - k * 0.4), (0.95, 0.9, 0.35), 10, 6)
        rivets(m, "rumpf", GOLD, (s * 2.1, -0.4, 5.6), 0.8, 6, "Z", 0.07)
    m.add("rumpf", "FFD84A", sphere(14, 10), T(0, -1.55, 5.3) @ S(0.55, 0.2, 0.55))
    return m


_prev = dict(MODELS)
MODELS.update({"Boss_BogMother": (moor_v5, 8.0, 9.0), "Boss_SlagHeart": (slag_v5, 8.0, 11.0), "Boss_SkyWhale": (wal_v5, 9.0, 11.0),
               "Boss_Hafenkrabbe": (krabbe_v5, 8.0, 6.0), "Boss_FrostForeman": (frost_v5, 8.0, 10.0),
               "Boss_MagmaSmith": (magma_v5, 8.0, 10.0), "Boss_GoldColossus": (gold_v5, 9.0, 9.0),
               "Boss_GridWarden": (netz_v5, 8.0, 9.0), "Boss_CoreSovereign": (kern_v5, 8.0, 9.5)})


def sphinx_v6():
    m = _prev["Boss_ClockworkSphinx"][0]()
    h = "kopf"
    block(m, h, "F4D070", (0, -3.92, 6.0), (1.55, 0.16, 2.0), 0.08)
    for s2 in (-1, 1):
        block(m, h, "2E3A5C", (s2 * 1.0, -3.6, 6.0), (0.22, 0.4, 2.3), 0.05)
        ring(m, h, "5FE0FF", (s2 * 0.5, -3.98, 6.35), 0.42, 0.09, "Y", 14, 4)
        ball(m, h, "9AF0FF", (s2 * 0.5, -3.98, 6.35), (0.36, 0.1, 0.36), 10, 8)
    block(m, h, "D9A63A", (0, -4.0, 5.7), (0.34, 0.2, 0.8), 0.05)
    block(m, h, "8A5A18", (0, -4.0, 5.1), (0.8, 0.12, 0.12), 0.02)
    return m


def admiral_v6():
    m = _prev2["Boss_StormAdmiral"][0]()
    c = "muetze"
    ball(m, c, "F2C524", (0, -2.2, 7.1), (1.55, 1.55, 0.55), 14, 8)
    ring(m, c, "20284A", (0, -2.3, 6.4), 1.95, 0.1, "Z", 22, 4, R(-8, "X"))
    for k in range(5):
        block(m, "mast", "D8CBA8", (-1.2 + k * 0.6, 0.78, 7.9), (0.07, 0.1, 2.8), 0.0)
    return m


def kern_v6():
    m = _prev2["Boss_CoreSovereign"][0]()
    for s2 in (-1, 1):
        a = "hand_l" if s2 < 0 else "hand_r"
        box_fist(m, a, "5A5470", (s2 * 3.0, -0.4, 2.0), 1.3)
        ring(m, a, GOLD, (s2 * 3.0, -0.4, 2.9), 0.7, 0.1, "Z", 10, 4)
    return m


_prev2 = dict(MODELS)
_prev["Boss_ClockworkSphinx"] = _prev2["Boss_ClockworkSphinx"]
MODELS.update({"Boss_ClockworkSphinx": (sphinx_v6, 12.5, 12.5), "Boss_StormAdmiral": (admiral_v6, 11.0, 11.0),
               "Boss_CoreSovereign": (kern_v6, 8.0, 9.5)})
