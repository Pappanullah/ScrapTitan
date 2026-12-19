"""Runde 6: Kern-Herrscher und Hafenkrabbe komplett neu nach den Referenzbildern.
Laeuft nach blender_bosse.py ... blender_bosse5.py."""

import math


def hand(m, g, s, at, size=1.0):
    x, y, z = at
    slate, dk = "5A5470", "3A3548"
    m.add(g, GOLD, cyl(0.62 * size, 0.55 * size, 10, 0.55 * size, 0.04), T(x, y, z + 0.95 * size))
    ring(m, g, GOLD, (x, y, z + 1.25 * size), 0.6 * size, 0.09, "Z", 10, 4)
    ring(m, g, GOLD, (x, y, z + 0.68 * size), 0.58 * size, 0.07, "Z", 10, 4)
    block(m, g, slate, (x, y, z + 0.42 * size), (1.0 * size, 0.55 * size, 0.62 * size), 0.16)
    for k, (dx, ln) in enumerate(((-0.36, 0.62), (-0.12, 0.74), (0.12, 0.7), (0.36, 0.55))):
        a = (x + dx * size, y - 0.05 * size, z + 0.15 * size)
        b = (x + dx * size * 1.1, y - 0.2 * size, z - ln * size * 0.75)
        rod(m, g, slate, a, b, 0.11 * size, 5, 0.085 * size)
        ball(m, g, dk, b, 0.095 * size, 5, 3)
    rod(m, g, slate, (x + s * 0.5 * size, y - 0.05, z + 0.4 * size), (x + s * 0.72 * size, y - 0.3 * size, z - 0.05 * size), 0.12 * size, 5, 0.09 * size)


def kern_v7():
    m = Model("Boss_CoreSovereign")
    slate, plate, dk = "5C566E", "6E6884", "3A3548"
    yel = "FFD83A"
    g = m.group("rumpf", (0, 0, 4.4))
    m.add(g, GOLD, cyl(0.05, 0.9, 8, 0.42), T(0, 0, 0.45))
    for k in range(5):
        z0 = 0.9 + 0.56 * k
        r0 = 0.42 + 0.2 * k
        r1 = r0 + 0.2
        m.add(g, slate if k % 2 == 0 else plate, cyl(r0, 0.54, 14, r1 - 0.02, 0.03), T(0, 0, z0 + 0.27))
        ring(m, g, GOLD, (0, 0, z0 + 0.54), r1, 0.055, "Z", 14, 4)
    rivets(m, g, GOLD, (0, 0, 3.1), 1.25, 9, "Z", 0.06)
    m.add(g, dk, cyl(1.55, 0.4, 16, 1.6, 0.03), T(0, 0, 3.95))
    ring(m, g, GOLD, (0, 0, 4.23), 1.6, 0.1, "Z", 16, 4)
    ring(m, g, GOLD, (0, 0, 3.67), 1.55, 0.08, "Z", 16, 4)
    block(m, g, GOLD, (0, -1.6, 3.95), (0.6, 0.14, 0.4), 0.04)
    block(m, g, slate, (0, 0, 5.3), (2.8, 2.4, 2.4), 0.6)
    block(m, g, plate, (0, -0.2, 4.8), (2.5, 2.2, 1.3), 0.4)
    ring(m, g, GOLD, (0, -0.05, 4.4), 1.0, 0.07, "Z", 24, 4, S(1.25, 1.1, 1.0))
    disc(m, g, GOLD, (0, -1.22, 5.4), 0.82, 0.22, "Y", 18, 0.03)
    ball(m, g, yel, (0, -1.34, 5.4), (0.62, 0.16, 0.62), 14, 10)
    ring(m, g, GOLD, (0, -1.29, 5.4), 0.95, 0.1, "Y", 20, 5)
    rivets(m, g, GOLD, (0, -1.26, 5.4), 1.12, 10, "Y", 0.07)
    for s in (-1, 1):
        for k in range(3):
            sc = 1.0 - k * 0.07
            ball(m, g, plate if k % 2 == 0 else slate, (s * (1.85 + k * 0.1), 0, 6.3 - k * 0.45), (1.0 * sc, 1.05 * sc, 0.62), 12, 8)
            ring(m, g, GOLD, (s * (1.85 + k * 0.1), 0, 6.3 - k * 0.45 - 0.12), 1.0 * sc, 0.075, "Z", 14, 4, S(1.0, 1.05, 1.0))
        rivets(m, g, GOLD, (s * 2.0, 0, 6.65), 0.7, 6, "Z", 0.06)
        ball(m, g, dk, (s * 1.55, 0, 6.55), 0.3, 6, 4)
    ball(m, g, plate, (0, 0.75, 6.0), (2.2, 1.5, 0.5), 14, 8)
    ring(m, g, GOLD, (0, 0.75, 5.85), 1.0, 0.07, "Z", 20, 4, S(2.2, 1.5, 1.0))
    m.add(g, dk, cyl(0.6, 0.6, 8, 0.55), T(0, 0, 6.6))
    head = m.group("kopf", (0, 0, 7.0))
    block(m, head, plate, (0, 0, 7.4), (1.8, 1.55, 1.55), 0.5)
    for s in (-1, 1):
        ring(m, head, GOLD, (s * 0.5, -0.8, 7.5), 0.4, 0.1, "Y", 14, 5)
        ball(m, head, yel, (s * 0.5, -0.8, 7.5), (0.34, 0.12, 0.34), 10, 8)
        disc(m, head, GOLD, (s * 0.95, 0, 7.4), 0.38, 0.16, "X", 10, 0.02)
        ball(m, head, dk, (s * 1.05, 0, 7.4), 0.16, 6, 4)
    block(m, head, dk, (0, -0.82, 7.2), (0.3, 0.12, 0.45), 0.03)
    block(m, head, dk, (0, -0.82, 6.82), (0.8, 0.12, 0.2), 0.03)
    crown = m.group("krone", (0, 0, 8.3))
    m.add(crown, GOLD, cyl(1.0, 0.45, 18, 1.05, 0.03), T(0, 0, 8.4))
    ring(m, crown, GOLD, (0, 0, 8.18), 1.0, 0.07, "Z", 18, 4)
    ring(m, crown, GOLD, (0, 0, 8.62), 1.05, 0.07, "Z", 18, 4)
    for a in range(0, 360, 45):
        x, y = 1.0 * math.cos(math.radians(a)), 1.0 * math.sin(math.radians(a))
        m.add(crown, GOLD, cyl(0.25, 0.75, 4, 0.03), T(x, y, 8.95))
        ball(m, crown, "FFF0A0", (x, y, 9.35), 0.1, 5, 3)
    for a in (270, 315, 225):
        x, y = 1.02 * math.cos(math.radians(a)), 1.02 * math.sin(math.radians(a))
        ball(m, crown, "E83A3A", (x, y, 8.4), 0.12, 5, 3)
    for s in (-1, 1):
        h = m.group("hand_l" if s < 0 else "hand_r", (s * 3.3, -0.3, 2.2))
        hand(m, h, s, (s * 3.3, -0.3, 2.2), 1.25)
    return m


def krabbe_v7():
    m = Model("Boss_Hafenkrabbe")
    red, dark, claw, orange = "D8603A", "A83E22", "F2B63A", "E8703E"
    g = m.group("koerper", (0, 0, 2.3))
    block(m, g, red, (0, 0, 2.55), (4.3, 3.1, 1.7), 0.5)
    block(m, g, dark, (0, 0, 2.85), (4.4, 3.2, 0.16), 0.05)
    block(m, g, red, (0, 0, 3.55), (4.0, 2.9, 0.5), 0.2)
    for x in (-1.45, 1.45):
        block(m, g, STEEL2, (x, -1.62, 2.85), (0.5, 0.14, 0.55), 0.05)
        block(m, g, STEEL2, (x, 1.62, 2.85), (0.5, 0.14, 0.55), 0.05)
        ball(m, g, "C8D0E0", (x, -1.72, 2.85), 0.09, 5, 3)
    for z in (2.15, 3.35):
        for x in (-1.9, -1.1, -0.3, 0.5, 1.3, 1.9):
            ball(m, g, "8FA0BD", (x, -1.58, z), 0.08, 5, 3)
    for s in (-1, 1):
        for y in (-1.0, 0.0, 1.0):
            ball(m, g, "8FA0BD", (s * 2.17, y, 2.5), 0.09, 5, 3)
    m.add(g, "2C2A30", box(1.7, 0.2, 0.85, 0.2), T(0, -1.58, 2.15))
    m.add(g, "5A2A18", box(1.2, 0.06, 0.18, 0.0), T(0, -1.7, 2.45), smooth=False)
    for x in (-0.55, -0.18, 0.18, 0.55):
        m.add(g, "F0E8D0", box(0.2, 0.08, 0.26, 0.0), T(x, -1.72, 2.1), smooth=False)
    for s in (-1, 1):
        rod(m, g, "6A7488", (s * 0.8, -0.95, 3.7), (s * 0.8, -1.05, 4.05), 0.13, 6)
        ring(m, g, "8FA0BD", (s * 0.8, -1.1, 4.4), 0.42, 0.11, "Y", 12, 4)
        ball(m, g, "FFF4D0", (s * 0.8, -1.1, 4.4), (0.34, 0.2, 0.34), 10, 8)
        ball(m, g, "1A1A22", (s * 0.8, -1.28, 4.4), 0.15, 6, 4)
        m.add(g, "2C2A30", box(0.6, 0.1, 0.12, 0.0), T(s * 0.8, -1.2, 4.72) @ R(-s * 18, "Y"), smooth=False)
    path(m, g, "8FA0BD", [(1.1, 0.4, 3.75), (1.1, 0.4, 4.9), (1.45, 0.4, 5.3), (1.9, 0.4, 5.0)], 0.17, 8)
    ring(m, g, "8FA0BD", (1.1, 0.4, 3.95), 0.27, 0.07, "Z", 8, 3)
    m.add(g, "C28A52", cyl(0.36, 0.5, 10, 0.33), T(-1.1, 0.5, 4.0))
    for s in (-1, 1):
        for k, y in enumerate((-1.0, 0.0, 1.0)):
            lg = m.group("bein_%s%d" % ("l" if s < 0 else "r", k), (s * 2.0, y, 2.0))
            hip = (s * 2.1, y, 2.0)
            knee = (s * 3.15, y * 1.25, 2.9)
            foot = (s * 3.55, y * 1.6, 0.1)
            rod(m, lg, orange, hip, knee, 0.3, 6, 0.26)
            ball(m, lg, dark, knee, 0.36, 6, 4)
            rod(m, lg, orange, knee, foot, 0.26, 6, 0.1)
    for s, sc in ((-1, 1.15), (1, 0.95)):
        a = m.group("schere_l" if s < 0 else "schere_r", (s * 2.2, -0.9, 2.6))
        sh = (s * 2.15, -0.8, 2.6)
        el = (s * 3.4, -1.15, 3.0)
        wr = (s * 3.55, -1.4, 4.2)
        rod(m, a, red, sh, el, 0.33, 7, 0.3)
        ball(m, a, dark, el, 0.38, 7, 5)
        rod(m, a, red, el, wr, 0.3, 7, 0.28)
        ring(m, a, STEEL2, (s * 3.5, -1.3, 3.8), 0.36, 0.08, "Z", 8, 3)
        ball(m, a, "E8883A", (s * 3.55, -1.4, 4.35), (0.85 * sc, 0.7 * sc, 0.6 * sc), 10, 8)
        ring(m, a, dark, (s * 3.55, -1.4, 4.1), 0.58 * sc, 0.07, "Z", 10, 4)
        base = (s * 3.3, -1.4, 4.6)
        p1 = [base, (s * 2.95, -1.4, 5.5 + (sc - 1) * 0.3), (s * 3.0, -1.4, 6.5 + (sc - 1) * 0.5)]
        p2 = [(s * 3.85, -1.4, 4.6), (s * 4.3, -1.4, 5.3), (s * 4.0, -1.4, 6.2 + (sc - 1) * 0.4)]
        for pts, w in ((p1, 0.5 * sc), (p2, 0.42 * sc)):
            for i in range(2):
                rod(m, a, claw, pts[i], pts[i + 1], w * (1.0 - 0.3 * i), 6, w * (1.0 - 0.3 * (i + 1)) + 0.05)
            ball(m, a, claw, pts[1], w * 0.62, 6, 4)
        for t in range(3):
            ball(m, a, "6A3A18", (s * (3.32 + t * 0.02), -1.4, 5.4 + t * 0.35), 0.07 * sc, 4, 3)
    return m



_p6 = dict(MODELS)


def netz_v7():
    m = Model("Boss_GridWarden")
    navy, navy2, dk, hand_c = "3A3558", "4A4470", "2A2840", "5A5478"
    pink = "FF4FC8"
    g = m.group("koerper", (0, 0, 4.0))
    for s in (-1, 1):
        block(m, g, dk, (s * 0.85, -0.3, 0.3), (1.25, 2.1, 0.6), 0.22)
        block(m, g, navy, (s * 0.85, 0, 1.3), (1.0, 1.0, 1.4), 0.2)
        ring(m, g, GOLD, (s * 0.85, 0, 0.75), 0.62, 0.09, "Z", 12, 4)
        ring(m, g, GOLD, (s * 0.85, 0, 2.0), 0.62, 0.1, "Z", 12, 4)
        ball(m, g, navy2, (s * 0.85, -0.55, 2.0), 0.36, 6, 4)
        block(m, g, navy, (s * 0.85, 0, 2.85), (1.15, 1.15, 1.5), 0.25)
    block(m, g, "2E2A48", (0, 0, 3.75), (2.7, 1.5, 0.8), 0.22)
    ring(m, g, GOLD, (0, 0, 3.4), 1.3, 0.07, "Z", 14, 4, S(1.0, 0.7, 1.0))
    block(m, g, navy, (0, 0, 5.2), (3.0, 1.9, 2.5), 0.55)
    block(m, g, navy2, (0, -0.95, 5.5), (2.3, 0.22, 1.7), 0.08)
    for z in (4.5, 4.7, 4.9):
        block(m, g, "2A2840", (0, -1.0, z), (2.0, 0.12, 0.1), 0.0)
    ring(m, g, GOLD, (0, -1.1, 5.7), 0.5, 0.1, "Y", 14, 5)
    ball(m, g, pink, (0, -1.15, 5.7), (0.36, 0.14, 0.36), 10, 8)
    rivets(m, g, GOLD, (0, -1.07, 5.2), 1.4, 12, "Y", 0.06)
    for s in (-1, 1):
        for k in range(2):
            ball(m, g, navy2 if k == 0 else navy, (s * (2.0 + k * 0.1), 0, 6.7 - k * 0.5), (0.85, 0.85, 0.55), 12, 8)
            ring(m, g, GOLD, (s * (2.0 + k * 0.1), 0, 6.55 - k * 0.5), 0.8, 0.07, "Z", 14, 4, S(1.05, 1.0, 1.0))
        block(m, g, navy, (s * 2.2, 0, 5.4), (0.95, 0.95, 1.5), 0.25)
        ring(m, g, GOLD, (s * 2.2, 0, 4.6), 0.6, 0.09, "Z", 12, 4)
        block(m, g, navy2, (s * 2.25, -0.05, 3.9), (1.0, 1.05, 1.5), 0.25)
        ring(m, g, GOLD, (s * 2.25, -0.05, 3.2), 0.62, 0.09, "Z", 12, 4)
        block(m, g, hand_c, (s * 2.25, -0.1, 2.75), (0.85, 0.9, 0.85), 0.22)
        path(m, g, "1A1830", [(s * 1.4, -0.9, 4.2), (s * 1.9, -1.0, 4.7), (s * 2.1, -0.8, 5.6)], 0.07, 5)
    rod(m, g, "6A6A7A", (2.3, -0.4, 3.0), (2.45, -1.6, 2.35), 0.1, 6)
    ball(m, g, pink, (2.5, -1.8, 2.25), 0.25, 8, 6)
    ring(m, g, GOLD, (2.4, -1.35, 2.5), 0.15, 0.05, "Y", 6, 3)
    m.add(g, dk, cyl(0.5, 0.5, 8, 0.4), T(0, 0, 6.65))
    head = m.group("kopf", (0, 0, 7.0))
    block(m, head, navy, (0, 0, 7.75), (2.3, 1.9, 1.9), 0.45)
    block(m, head, "1C1A2E", (0, -0.98, 7.75), (1.75, 0.2, 1.35), 0.1)
    for s in (-1, 1):
        ball(m, head, pink, (s * 0.45, -1.12, 7.85), (0.26, 0.1, 0.32), 10, 8)
        disc(m, head, GOLD, (s * 1.25, 0, 7.7), 0.42, 0.22, "X", 12, 0.02)
        ball(m, head, dk, (s * 1.38, 0, 7.7), 0.2, 6, 4)
        ball(m, head, GOLD, (s * 0.95, -0.85, 8.5), 0.09, 5, 3)
        ball(m, head, GOLD, (s * 0.95, -0.85, 7.0), 0.09, 5, 3)
        ring(m, head, GOLD, (s * 0.62, 0, 8.75), 0.18, 0.06, "Z", 8, 3)
        rod(m, head, "7A7A8A", (s * 0.62, 0, 8.75), (s * 0.95, 0, 9.55), 0.05, 5)
        ball(m, head, GOLD, (s * 0.95, 0, 9.6), 0.11, 6, 4)
    sh = m.group("schild", (-3.2, -0.9, 4.6))
    hexp = [(-0.55, -1.9), (0.55, -1.9), (1.05, -1.0), (1.05, 1.0), (0.55, 1.9), (-0.55, 1.9), (-1.05, 1.0), (-1.05, -1.0)]
    inner = [(a * 0.74, b * 0.82) for a, b in hexp]
    m.add(sh, pink, extrude_xy(hexp, 0.28, 0.05), T(-3.2, -0.55, 4.6) @ R(90, "X"))
    m.add(sh, "3A3558", extrude_xy(inner, 0.34, 0.04), T(-3.2, -0.62, 4.6) @ R(90, "X"))
    for z in (-1.3, 1.3):
        ball(m, sh, GOLD, (-3.2, -1.0, 4.6 + z), 0.1, 5, 3)
    return m


def wal_v7():
    m = _p6["Boss_SkyWhale"][0]()
    g = "koerper"
    path(m, g, "2C3A5A", bezier((-1.0, -2.78, 5.65), (0, -2.95, 5.2), (1.0, -2.78, 5.65), 6), 0.08, 5)
    for s in (-1, 1):
        ball(m, g, "FFFFFF", (s * 1.38, -2.6, 6.75), 0.2, 6, 4)
        block(m, g, "E8B8C8", (s * 1.85, -2.05, 5.5), (0.5, 0.2, 0.3), 0.05)
    return m


MODELS.update({"Boss_CoreSovereign": (kern_v7, 9.0, 10.5), "Boss_Hafenkrabbe": (krabbe_v7, 9.0, 7.5),
               "Boss_GridWarden": (netz_v7, 8.5, 10.0), "Boss_SkyWhale": (wal_v7, 9.0, 11.0)})
