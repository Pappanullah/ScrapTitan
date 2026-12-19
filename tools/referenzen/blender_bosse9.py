"""Runde 9: Sturm-Admiral nachgebessert (Mütze kleiner, Segel als Stoff)."""

def admiral_v8():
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
    m.add(cap, "F2C524", half_ball(22, 12, "upper"), T(0, -2.3, 6.25) @ R(-8, "X") @ S(1.75, 1.8, 0.75))
    m.add(cap, "F2C524", cyl(1.65, 0.45, 22, 1.7), T(0, -2.3, 6.0) @ R(-8, "X"))
    ring(m, cap, "20284A", (0, -2.3, 5.92), 1.65, 0.12, "Z", 22, 5, R(-8, "X"))
    m.add(cap, "20284A", half_ball(14, 8, "lower"), T(0, -3.7, 6.0) @ R(-12, "X") @ S(1.15, 0.85, 0.2))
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
    block(m, mast, "EDE3C8", (0, 0.85, 7.9), (3.0, 0.2, 2.9), 0.1)
    for fx in (-1.0, 0.0, 1.0):
        block(m, mast, CREAMY, (fx, 0.7, 7.9), (0.7, 0.12, 2.6), 0.05, R(4 if fx else -4, "Y"))
    block(m, mast, GOLD, (0, 0.82, 9.35), (3.1, 0.1, 0.1), 0.02)
    block(m, mast, GOLD, (0, 0.82, 6.45), (3.1, 0.1, 0.1), 0.02)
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


MODELS.update({"Boss_StormAdmiral": (admiral_v8, 11.0, 11.0)})
