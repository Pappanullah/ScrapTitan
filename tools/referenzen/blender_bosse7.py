"""Runde 7: Schlacken-Herz komplett neu (Kupfer-Herz mit Stahlgurten, kurze Knie-Beine, zwei Dampfrohre).
Laeuft nach blender_bosse.py ... blender_bosse6.py."""

import math


def slag_v7():
    m = Model("Boss_SlagHeart")
    cop, dcop, steel, brass, riv, lava = "A5603C", "7A4228", "8A8F9C", "C89A4A", "D8E0F0", "FF8A1F"
    b0 = mark(m)
    g = m.group("herz", (0, 0, 6.0))
    for s in (-1, 1):
        ball(m, g, cop, (s * 1.3, 0, 7.0), (1.9, 1.8, 1.75), 22, 16)
    ball(m, g, cop, (0, 0, 6.1), (2.5, 1.9, 2.2), 22, 16)
    ball(m, g, cop, (0, -0.05, 4.8), (1.55, 1.35, 1.6), 18, 12)
    ball(m, g, dcop, (0, 0, 3.7), (0.7, 0.6, 0.55), 10, 8)
    ring(m, g, steel, (0, 0, 6.3), 1.0, 0.17, "Z", 32, 5, S(2.52, 1.95, 1.0))
    ring(m, g, steel, (0, 0, 6.3), 2.0, 0.14, "X", 28, 5)
    for k in range(9):
        a = math.radians(200 + k * 17.5)
        ball(m, g, riv, (2.5 * math.cos(a) * 1.0, 1.95 * math.sin(a), 6.3), 0.1, 5, 3)
    for sx, pts in ((-1, [(-0.4, -1.95, 8.0), (-0.9, -1.95, 7.4), (-0.7, -1.95, 6.9)]),
                    (1, [(0.5, -1.95, 8.1), (1.2, -1.95, 7.5), (1.0, -1.95, 6.9)])):
        for i in range(2):
            rod(m, g, lava, pts[i], pts[i + 1], 0.06, 5)
    for pts in ([(-2.4, -1.0, 7.2), (-2.6, -0.2, 6.2), (-2.4, 0.5, 5.4)], [(2.4, -1.0, 7.0), (2.6, -0.2, 6.0), (2.3, 0.6, 5.2)],
                [(0.5, 1.9, 7.5), (0.9, 1.9, 6.6), (0.5, 1.9, 5.6)], [(-1.2, 1.9, 7.2), (-1.6, 1.9, 6.4), (-1.3, 1.9, 5.5)]):
        for i in range(2):
            rod(m, g, lava, pts[i], pts[i + 1], 0.06, 5)
    for s in (-1, 1):
        ball(m, g, "FFB02E", (s * 0.95, -1.5, 7.2), (0.78, 0.3, 0.68), 12, 8)
        ball(m, g, "FFE890", (s * 0.95, -1.68, 7.2), (0.46, 0.15, 0.4), 8, 6)
        ball(m, g, "1A0F0A", (s * 0.95, -1.78, 7.15), 0.17, 6, 4)
        m.add(g, "2A1610", box(1.6, 0.4, 0.45, 0.06), T(s * 0.95, -1.62, 7.95) @ R(-s * 26, "Y"), smooth=False)
    m.add(g, "3A3F52", box(2.8, 0.4, 1.8, 0.25), T(0, -1.5, 5.15))
    ring(m, g, brass, (0, -1.72, 5.15), 1.0, 0.07, "Y", 4, 4, S(1.1, 1.0, 0.65))
    for x in (-0.95, -0.32, 0.32, 0.95):
        m.add(g, lava, box(0.2, 0.46, 1.3, 0.02), T(x, -1.7, 5.15), smooth=False)
    for x in (-0.95, -0.5, 0.0, 0.5, 0.95):
        ball(m, g, "F0E4C4", (x, -1.74, 5.85), 0.09, 4, 3)
    for k, (x, y, lean, h) in enumerate(((-1.0, -0.2, -1.0, 1.7), (1.0, -0.2, 1.0, 1.7), (0.0, 1.2, 0.0, 0.9))):
        ch = m.group("schlot%d" % (k + 1), (x, y, 8.4))
        path(m, ch, "7A7E8A", [(x, y, 8.2), (x + lean * 0.15, y, 8.2 + h * 0.6), (x + lean * 0.7, y, 8.2 + h)], 0.34, 8)
        ring(m, ch, brass, (x, y, 8.5), 0.42, 0.1, "Z", 10, 4)
        ring(m, ch, brass, (x + lean * 0.7, y, 8.2 + h), 0.4, 0.09, "Z", 10, 4)
        for dx, dz, rr in ((0.15, 0.5, 0.33), (0.5, 1.05, 0.42), (0.9, 1.65, 0.32)):
            ball(m, ch, "F2EEE6", (x + lean * 0.7 + dx * (lean if lean else 1), y, 8.2 + h + dz), rr, 8, 6)
    xform(m, b0, T(0, 0, -1.6))
    for k, (sx, sy) in enumerate(((-1, -1), (1, -1), (-1, 1), (1, 1))):
        lg = m.group("bein%d" % (k + 1), (sx * 1.7, sy * 0.9, 4.4))
        hip = (sx * 1.7, sy * 0.9, 3.1)
        knee = (sx * 2.9, sy * 1.35, 1.9)
        foot = (sx * 2.6, sy * 1.5, 0.55)
        rod(m, lg, steel, hip, knee, 0.4, 7, 0.36)
        ball(m, lg, brass, knee, 0.5, 7, 5)
        ring(m, lg, brass, knee, 0.5, 0.1, "Z", 10, 4)
        rod(m, lg, steel, knee, foot, 0.36, 7, 0.32)
        ring(m, lg, brass, (sx * 2.75, sy * 1.45, 1.2), 0.4, 0.09, "Z", 10, 4)
        ball(m, lg, dcop, (sx * 2.5, sy * 1.55, 0.4), (0.75, 0.9, 0.4), 10, 6)
        block(m, lg, "5A3322", (sx * 2.5, sy * 1.6, 0.18), (1.3, 1.6, 0.36), 0.12)
        rivets(m, lg, riv, (sx * 1.7, sy * 0.9, 3.1), 0.45, 5, "Z", 0.06)
    return m


MODELS.update({"Boss_SlagHeart": (slag_v7, 8.5, 11.0)})
