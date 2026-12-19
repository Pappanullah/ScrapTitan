"""Runde 11: Frost (Kristallhaufen, Finger), Moor-Mutter (Kochloeffel)."""

import math

_p11 = dict(MODELS)


def frost_v9():
    m = _p11["Boss_FrostForeman"][0]()
    ice, ice2 = "A8EEFF", "7FD4F0"
    for s in (-1, 1):
        a = "arm_l" if s < 0 else "arm_r"
        for k, (dx, dy, h, r, tilt) in enumerate(((0.9, 0.5, 1.5, 0.34, 28), (-0.9, 0.4, 1.3, 0.3, -28), (0.3, -0.7, 1.2, 0.3, 12),
                                                  (-0.3, 0.8, 1.7, 0.36, -10), (1.3, -0.1, 1.0, 0.26, 40), (-1.3, -0.2, 0.9, 0.24, -40))):
            m.add(a, ice if k % 2 == 0 else ice2, cyl(r, h, 6, 0.03), T(s * 2.7 + dx, dy, 7.1 + h / 2) @ R(tilt, "Y"), smooth=False)
        for fx in (-0.45, -0.15, 0.15, 0.45):
            m.add(a, "5A7090", box(0.07, 0.1, 0.55, 0.0), T(s * 2.95 + fx, -0.95, 2.1), smooth=False)
    return m


def moor_v9():
    m = _p11["Boss_BogMother"][0]()
    rod(m, "arm_l", "C8902A", (-3.1, -1.35, 0.9), (-3.1, -1.35, 3.9), 0.12, 8)
    ring(m, "arm_l", "C8902A", (-3.1, -1.35, 3.9), 0.2, 0.06, "Z", 8, 3)
    ring(m, "arm_l", "5A6A88", (-3.1, -1.35, 2.1), 0.2, 0.06, "Z", 8, 3)
    return m


MODELS.update({"Boss_FrostForeman": (frost_v9, 8.0, 10.0), "Boss_BogMother": (moor_v9, 8.0, 9.0)})
