"""Bosse Teil 3: die fuenf ersten Bosse mit Panzerplatten, Nieten und Nähten als eigenen Teilen.
Laeuft nach blender_bosse.py und blender_bosse2.py; ersetzt deren Eintraege in MODELS.
Gruppen werden nur per Namen benutzt (Pivot bleibt wie im Grundmodell)."""

import math

_base = dict(MODELS)


def _ellipsoid_x(s, y, z, cx, cy, cz, rx, ry, rz):
    t = 1 - ((y - cy) / ry) ** 2 - ((z - cz) / rz) ** 2
    return s * (rx * math.sqrt(max(t, 0.0)) + 0.03)


def kraken_v2():
    m = _base["Boss_RustKraken"][0]()
    g = "kopf"
    ring(m, g, "A8402C", (0, 0, 6.5), 2.3, 0.05, "Y", 28, 4)
    ring(m, g, "A8402C", (0, 0, 6.5), 2.3, 0.05, "X", 28, 4)
    rivets(m, g, GOLD, (0, 0, 6.5), 2.33, 18, "Y", 0.08)
    rivets(m, g, GOLD, (0, 0, 6.5), 2.33, 18, "X", 0.08)
    for s in (-1, 1):
        for z in (7.6, 8.3):
            block(m, g, "A8402C", (s * 1.3, -1.0, z), (0.9, 0.1, 0.5), 0.02)
        path(m, "rumpf", BRASS2, [(s * 1.6, 0.4, 5.3), (s * 2.3, 0.5, 4.7), (s * 1.8, 0.4, 3.9)], 0.2, 8)
        ball(m, "rumpf", "8FA0BD", (s * 1.8, -1.0, 3.2), 0.18, 6, 4)
    panel(m, "rumpf", GOLD, (0, 1.5, 3.7), (1.4, 0.12, 1.0))
    rivets(m, "rumpf", "8FA0BD", (0, 1.58, 3.7), 0.65, 8, "Y", 0.05)
    return m


def moormutter_v2():
    m = _base["Boss_BogMother"][0]()
    g = "koerper"
    ring(m, g, "37683F", (0, 0, 3.9), 2.55, 0.06, "Y", 28, 4)
    ring(m, g, "37683F", (0, 0, 3.9), 2.4, 0.06, "X", 28, 4)
    rivets(m, g, "BFA060", (0, 0, 3.9), 2.58, 24, "Y", 0.08)
    rivets(m, g, "BFA060", (0, 0, 4.7), 2.45, 26, "Z", 0.09)
    rivets(m, g, "BFA060", (0, 0, 2.5), 2.15, 22, "Z", 0.08)
    for s in (-1, 1):
        for y in (-1.0, 1.0):
            rivets(m, g, "8FA0BD", (s * 1.35, y, 1.7), 0.62, 6, "Z", 0.06)
        panel(m, g, "4A556E", (s * 1.35, -1.55, 1.55), (0.5, 0.12, 0.55))
    panel(m, g, GOLD, (0, 2.3, 4.2), (1.6, 0.14, 0.9))
    rivets(m, g, "8FA0BD", (0, 2.4, 4.2), 0.7, 8, "Y", 0.05)
    return m


def frostmeister_v2():
    m = _base["Boss_FrostForeman"][0]()
    g = "koerper"
    for s in (-1, 1):
        panel(m, g, "6A8DB4", (s * 1.35, -1.28, 5.0), (1.2, 0.16, 2.5), bevel=0.06)
        rivets(m, g, GOLD, (s * 1.35, -1.38, 5.0), 0.55, 6, "Y", 0.06)
        ball(m, g, GOLD, (s * 1.1, -0.85, 2.1), 0.42, 8, 6)
        rivets(m, g, "5B7FA6", (s * 1.1, -0.85, 2.1), 0.5, 6, "Y", 0.05)
        block(m, g, "2C3244", (s * 1.1, -0.3, 0.45), (1.9, 2.2, 0.35), 0.1)
    block(m, g, GOLD, (0, -1.3, 3.6), (0.9, 0.1, 0.5), 0.03)
    block(m, g, "2C3244", (0, -1.28, 3.6), (0.5, 0.1, 0.28), 0.03)
    block(m, g, "EDE8DA", (2.0, -0.5, 3.3), (0.2, 1.0, 1.3), 0.03)
    block(m, g, GOLD, (2.0, -0.5, 4.0), (0.25, 0.4, 0.15), 0.02)
    for s in (-1, 1):
        a = "arm_l" if s < 0 else "arm_r"
        ring(m, a, GOLD, (s * 2.65, 0, 3.3), 0.85, 0.1, "Z", 12, 4)
        rivets(m, a, GOLD, (s * 2.65, 0, 4.7), 0.88, 8, "Z", 0.06)
        for k in (-1, 0, 1):
            ball(m, a, "5B7FA6", (s * 2.65 + k * 0.38, -0.85, 2.15), 0.2, 6, 4)
    ring(m, "kopf", GOLD, (0, -0.15, 8.0), 1.4, 0.07, "Y", 18, 4)
    block(m, "kopf", GOLD, (0, 0, 8.7), (0.3, 2.6, 0.14), 0.03)
    disc(m, "kopf", GOLD, (0, -1.3, 8.0), 0.4, 0.12, "Y", 12, 0.02)
    return m


def magmaschmied_v2():
    m = _base["Boss_MagmaSmith"][0]()
    g = "koerper"
    for s in (-1, 1):
        m.add(g, "2C3244", box(0.4, 0.14, 3.0, 0.03), T(s * 1.0, -1.42, 5.4) @ R(s * 8, "Y"), smooth=False)
        ball(m, g, GOLD, (s * 1.15, -0.85, 2.15), 0.44, 8, 6)
        block(m, g, "2C3244", (s * 1.15, -0.3, 0.45), (1.9, 2.2, 0.35), 0.1)
    for x in (-1.1, -0.55, 0, 0.55, 1.1):
        ball(m, g, GOLD, (x, -1.5, 2.9), 0.08, 6, 4)
    for x in (-1.3, 1.3):
        ball(m, g, GOLD, (x, -1.5, 5.8), 0.1, 6, 4)
    ring(m, g, BRASS2, (0, -1.6, 5.0), 1.05, 0.08, "Y", 18, 4)
    for k in (-1, 0, 1):
        block(m, g, "2C3244", (k * 1.4, -1.4, 3.35), (0.5, 0.12, 0.25), 0.03)
    block(m, "kopf", "2C3244", (0, -1.0, 8.35), (2.4, 1.5, 0.16), 0.04, R(-15, "X"))
    block(m, "kopf", GOLD, (0, -1.72, 8.2), (1.2, 0.1, 0.4), 0.03)
    ring(m, "kopf", BRASS2, (0, -1.3, 6.6), 0.55, 0.09, "Y", 12, 4)
    for s in (-1, 1):
        rod(m, "kopf", "2C3244", (s * 0.28, -1.38, 6.75), (s * 0.28, -1.38, 6.45), 0.06, 4)
        ring(m, "arm_l" if s < 0 else "arm_r", GOLD, (s * 2.9, 0, 3.4), 0.85, 0.09, "Z", 12, 4)
    block(m, "arm_l", "8FA0BD", (-2.9, -1.0, 5.2), (2.6, 1.6, 1.6), 0.18)
    block(m, "arm_l", GOLD, (-1.75, -1.0, 5.2), (0.22, 1.7, 1.7), 0.03)
    block(m, "arm_l", GOLD, (-4.05, -1.0, 5.2), (0.22, 1.7, 1.7), 0.03)
    rivets(m, "arm_l", "2C3244", (-1.62, -1.0, 5.2), 0.55, 6, "X", 0.07)
    return m


def admiral_v2():
    m = _base["Boss_StormAdmiral"][0]()
    g = "rumpf"
    for s in (-1, 1):
        for z in (1.6, 2.2, 3.4):
            for y in [-3.0 + k * 0.75 for k in range(9)]:
                x = _ellipsoid_x(s, y, z, 0, 0, 2.8, 2.1, 3.6, 1.8)
                if x != s * 0.03:
                    ball(m, g, GOLD, (x, y, z), 0.09, 5, 3)
        for y in (-1.2, 0.4, 1.9):
            ring(m, g, GOLD, (s * 1.9, y, 3.0), 0.4, 0.08, "X", 12, 4)
            ball(m, g, "9ED8FF", (s * 1.9, y, 3.0), (0.12, 0.3, 0.3), 8, 6)
        block(m, g, "2F3A78", (s * 1.2, -2.8, 2.0), (0.14, 1.6, 1.2), 0.03)
    ring(m, g, GOLD, (0, -2.4, 2.8), 1.75, 0.1, "Y", 20, 4)
    block(m, g, GOLD, (0, 0, 0.95), (0.25, 5.0, 0.3), 0.05)
    block(m, "muetze", "2C3244", (0, -2.7, 4.5), (2.2, 0.9, 0.14), 0.03, R(-8, "X"))
    disc(m, "muetze", GOLD, (0, -2.6, 4.9), 0.32, 0.1, "Y", 12, 0.02)
    for s in (-1, 1):
        for k in range(4):
            ring(m, "kanone_l" if s < 0 else "kanone_r", GOLD, (s * 2.7, -1.0 - k * 0.55, 3.0), 0.52, 0.05, "Y", 14, 4)
    return m


MODELS.update({"Boss_RustKraken": (kraken_v2, 11.0, 10.5), "Boss_BogMother": (moormutter_v2, 8.0, 9.0),
               "Boss_FrostForeman": (frostmeister_v2, 8.0, 9.0), "Boss_MagmaSmith": (magmaschmied_v2, 8.0, 9.0),
               "Boss_StormAdmiral": (admiral_v2, 8.0, 11.0)})
