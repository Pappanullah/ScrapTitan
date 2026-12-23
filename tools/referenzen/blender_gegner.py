"""Baut die Gegner-Modelle (Etappe C, Vorlage: docs/neubau-360/modelle/ENTSCHEIDUNGEN_GEGNER.md) in Blender.

Laeuft IN Blender:  exec(open(PFAD).read()); build_zone(ROOT, "AcidSwamp")   oder   build_all(ROOT)
Nutzt den Baukasten aus tools/referenzen/blender_modelle.py (1 Einheit = 1 Stud, vorne = -Y, Fuesse auf Z=0).
Ziel je Gegner: hoechstens 2500 Dreiecke, Dateiname = EnemyId (EnemyService sucht ReplicatedStorage.Assets.BB_<EnemyId>).
Ausgabe: assets/blender/bilderbuch/<EnemyId>.fbx, Ansichten docs/neubau-360/modelle/gegner/<EnemyId>/.
"""
import math
import os
import sys
import types

import bmesh
import bpy
from mathutils import Matrix, Vector

if "bbk" not in sys.modules:
    _root = os.environ.get("SCRAP_ROOT", r"C:\Dev\Roblox\ScrapTitan")
    _mod = types.ModuleType("bbk")
    _mod.__dict__["__file__"] = os.path.join(_root, "tools", "referenzen", "blender_modelle.py")
    exec(open(_mod.__file__, encoding="utf-8").read(), _mod.__dict__)
    sys.modules["bbk"] = _mod
bbk = sys.modules["bbk"]
bbk.DETAIL = 0.6
Model, T, R, S = bbk.Model, bbk.T, bbk.R, bbk.S
sphere, cyl, box, torus, rod, sweep, between = bbk.sphere, bbk.cyl, bbk.box, bbk.torus, bbk.rod, bbk.sweep, bbk.between
extrude_xy, dome_part = bbk.extrude_xy, bbk.dome_part

# Leuchtfarben (Neon im Spiel): muessen auch in EnemyService.MESH_GLOW stehen
GLOW_NEW = {"9CFF3C", "FF4FD8", "FF7A1A", "7FE8FF", "FF3B4E", "B26BFF", "5CFFB0"}
bbk.GLOW |= GLOW_NEW
BLACK, WHITE, STEEL, DARK, BRASS, COPPER = "141824", "FFFFFF", "8FA0BD", "3B3F46", "D9A441", "C9803A"
EYE = "FFF0A0"


def v(*a):
    return Vector(a)


def eye(m, g, x, y, z, r=0.34, color=EYE, look=-1):
    """Auge: Fassung, Leuchtkugel, Pupille, Glanz. look = -1 schaut nach -Y (vorne)."""
    m.add(g, color, sphere(12, 8, r), T(x, y, z))
    m.add(g, BLACK, sphere(8, 5, r * 0.5), T(x, y + look * r * 0.78, z - r * 0.05))
    m.add(g, WHITE, sphere(6, 4, r * 0.18), T(x - 0.25 * r, y + look * r * 0.95, z + r * 0.3))


# ------------------------------------------------------------------ Saeure-Moor
def sludgecrawler():
    m = Model("SludgeCrawler")
    g = m.group("rumpf", (0, 0, 1.0))
    teal, dark, belly = "3E9C86", "2A6B66", "E2C08A"
    segs = ((0.0, -1.55, 2.15, 1.0), (0.0, -0.75, 1.6, 0.9), (0.0, 0.3, 1.05, 0.98), (0.0, 1.45, 0.82, 0.88), (0.0, 2.45, 0.66, 0.7))
    for i, (x, y, z, r) in enumerate(segs):
        m.add(g, teal if i % 2 == 0 else dark, sphere(14, 9, r), T(x, y, z) @ S(1.0, 1.05, 0.95))
        if 0 < i:
            m.add(g, COPPER, torus(r * 0.9, 0.09, 12, 5), T(x, y - 0.38, z) @ R(90, "X"))
    m.add(g, belly, sphere(10, 6, 0.8), T(0, 0.6, 0.55) @ S(0.9, 2.4, 0.5))
    # Gesicht
    for side in (-1, 1):
        eye(m, g, side * 0.45, -2.35, 2.32, 0.38, "3CC8FF")
        rod(m, g, COPPER, v(side * 0.34, -1.35, 3.0), v(side * 0.62, -1.7, 3.8), 0.07, 6)
        m.add(g, COPPER, sphere(8, 5, 0.17), T(side * 0.64, -1.72, 3.88))
    m.add(g, BLACK, box(0.9, 0.3, 0.26, 0.05), T(0, -2.5, 1.62))
    m.add(g, WHITE, box(0.2, 0.08, 0.14, 0.0), T(-0.25, -2.65, 1.62))
    m.add(g, WHITE, box(0.2, 0.08, 0.14, 0.0), T(0.25, -2.65, 1.62))
    # Beine: je Segment ein Paar
    for y, z in ((-0.7, 0.95), (0.3, 0.7), (1.45, 0.55)):
        for side in (-1, 1):
            rod(m, g, "4A4F57", v(side * 0.8, y, z), v(side * 1.45, y - 0.15, 0.1), 0.1, 6, 0.05)
            m.add(g, "4A4F57", sphere(6, 4, 0.12), T(side * 1.45, y - 0.15, 0.1))
    # Rueckenrohr mit Dampf
    rod(m, g, COPPER, v(0.45, 0.9, 1.8), v(0.45, 0.9, 2.6), 0.14, 8)
    m.add(g, "9CFF3C", sphere(8, 5, 0.16), T(0.45, 0.9, 2.7))
    return m


def acidspitter():
    m = Model("AcidSpitter")
    g = m.group("rumpf", (0, 0, 1.8))
    olive, dark, steel, brass, acid = "7C8A2E", "3B3F46", "6E7681", BRASS, "9CFF3C"
    for side in (-1, 1):
        m.add(g, dark, box(1.0, 4.6, 1.3, 0.2), T(side * 1.8, 0.1, 0.65))
        for y in (-1.6, 0.0, 1.6):
            m.add(g, steel, cyl(0.62, 0.34, 10, bevel=0.05), T(side * 2.32, y + 0.1, 0.68) @ R(90, "Y"))
            m.add(g, brass, cyl(0.22, 0.4, 8), T(side * 2.4, y + 0.1, 0.68) @ R(90, "Y"))
    m.add(g, olive, box(3.1, 4.0, 1.3, 0.25), T(0, 0.1, 1.55))
    m.add(g, olive, sphere(14, 9, 1.0), T(0, 0.35, 2.4) @ S(1.55, 1.7, 0.85))
    m.add(g, dark, box(2.6, 0.2, 0.35, 0.05), T(0, -1.75, 1.45))
    m.add(g, brass, box(2.9, 0.12, 0.2, 0.0), T(0, -1.9, 1.95))
    # Kanone
    rod(m, g, steel, v(0, -1.3, 3.05), v(0, -3.7, 3.25), 0.52, 10)
    m.add(g, brass, torus(0.55, 0.12, 12, 5), T(0, -2.6, 3.17) @ R(90, "X") @ R(4, "Y"))
    m.add(g, brass, torus(0.58, 0.14, 12, 5), T(0, -3.7, 3.25) @ R(90, "X"))
    m.add(g, BLACK, cyl(0.42, 0.2, 10), T(0, -3.72, 3.25) @ R(90, "X"))
    m.add(g, acid, cyl(0.3, 0.2, 8), T(0, -3.65, 3.25) @ R(90, "X"))
    # Saeuretanks (Glas mit Saeure)
    for side in (-1, 1):
        x = side * 1.75
        m.add(g, brass, cyl(0.72, 0.22, 10), T(x, 1.1, 2.78))
        m.add(g, acid, cyl(0.6, 1.9, 10), T(x, 1.1, 3.85))
        m.add(g, brass, cyl(0.7, 0.22, 10), T(x, 1.1, 4.9))
        m.add(g, brass, cyl(0.18, 0.5, 6), T(x, 1.1, 5.2))
        rod(m, g, COPPER, v(x * 0.7, 1.1, 2.4), v(x, 1.1, 2.85), 0.12, 6)
    # Manometer
    m.add(g, brass, cyl(0.55, 0.22, 12, bevel=0.04), T(0, -1.82, 2.5) @ R(90, "X"))
    m.add(g, "EDE8DA", cyl(0.44, 0.1, 12), T(0, -1.95, 2.5) @ R(90, "X"))
    m.add(g, "FF3B4E", box(0.07, 0.04, 0.36, 0.0), T(0.05, -2.03, 2.55) @ R(-30, "Y"))
    # Fuehler
    rod(m, g, COPPER, v(0.2, 1.6, 3.3), v(0.2, 1.6, 4.4), 0.08, 6)
    m.add(g, acid, sphere(8, 5, 0.22), T(0.2, 1.6, 4.5))
    return m


def boglurker():
    m = Model("BogLurker")
    g = m.group("rumpf", (0, 0, 1.0))
    mud, mud2, purple, plum = "5A4632", "6B5440", "7A4FA3", "5A3A80"
    m.add(g, mud, sphere(14, 7, 1.0), T(0, 0.2, 0.3) @ S(2.5, 2.7, 0.55))
    for x, y, r in ((-2.0, -0.5, 0.5), (2.1, 0.3, 0.55), (-1.4, 1.7, 0.45), (1.2, -1.7, 0.4), (0.2, 2.2, 0.45)):
        m.add(g, mud2, sphere(8, 5, r), T(x, y, 0.35) @ S(1, 1, 0.7))
    # Panzerkuppel
    m.add(g, purple, dome_part(-1.4, 1.4, -0.05, 16, 10), T(0, 0.1, 0.85) @ S(1.95, 2.15, 2.0))
    m.add(g, plum, torus(1.75, 0.14, 16, 5), T(0, 0.1, 0.9) @ S(1.1, 1.22, 1.0))
    for ang in (-50, 0, 50):
        m.add(g, plum, box(0.18, 2.2, 0.12, 0.0), T(math.sin(math.radians(ang)) * 1.0, 0.1, 2.1 + 0.1 * math.cos(math.radians(ang))) @ R(-ang, "Y"))
    for x, y in ((-0.9, 0.2), (0.9, 0.7), (0.0, 1.5), (0.1, -0.5)):
        m.add(g, COPPER, cyl(0.12, 0.1, 6), T(x, y, 2.35 - 0.3 * (abs(x) * 0.3)))
    # Augen im Schatten
    m.add(g, BLACK, box(2.1, 0.6, 0.75, 0.2), T(0, -2.15, 1.35))
    for side in (-1, 1):
        m.add(g, "FF4FD8", sphere(10, 6, 0.36), T(side * 0.72, -2.42, 1.4) @ S(1.0, 0.7, 0.75))
        m.add(g, WHITE, sphere(6, 4, 0.08), T(side * 0.62, -2.62, 1.5))
    # Periskoprohr
    rod(m, g, COPPER, v(1.0, 0.8, 2.1), v(1.0, 0.8, 3.1), 0.17, 8)
    m.add(g, COPPER, cyl(0.25, 0.24, 8), T(1.0, 0.8, 3.15))
    m.add(g, "FF4FD8", sphere(8, 5, 0.14), T(1.0, 0.65, 3.12))
    # Scheren
    for side in (-1, 1):
        a, b, c = v(side * 1.7, -0.7, 1.3), v(side * 2.5, -1.6, 1.5), v(side * 2.55, -2.4, 1.2)
        rod(m, g, plum, a, b, 0.32, 8)
        rod(m, g, plum, b, c, 0.28, 8)
        m.add(g, purple, sphere(8, 5, 0.38), T(*b))
        for s2 in (-1, 1):
            rod(m, g, "C8B3E6", c + v(s2 * 0.08, 0.0, s2 * 0.12), c + v(side * 0.1 + s2 * 0.22, -0.8, s2 * 0.26 + 0.04), 0.2, 6, 0.04)
    return m


def toxicbloom():
    m = Model("ToxicBloom")
    g = m.group("rumpf", (0, 0, 0.8))
    green, green2, pink, pink2 = "3F7D3A", "5FA24A", "E8559B", "FF8FC4"
    m.add(g, BRASS, cyl(1.5, 0.9, 12, 1.15, bevel=0.06), T(0, 0, 0.45))
    m.add(g, "5B4A32", cyl(1.25, 0.2, 12), T(0, 0, 0.98))
    m.add(g, COPPER, torus(1.32, 0.11, 14, 5), T(0, 0, 0.2))
    for ang in range(0, 360, 90):
        m.add(g, "EDE8DA", sphere(6, 4, 0.1), T(1.28 * math.cos(math.radians(ang + 45)), 1.28 * math.sin(math.radians(ang + 45)), 0.55))
    stem = [v(0, 0, 0.9), v(0.15, 0.1, 2.0), v(0, 0.35, 3.2), v(-0.1, 0.1, 4.4), v(0, 0, 5.0)]
    m.add(g, green, sweep(stem, (0.34, 0.28, 0.25, 0.27, 0.3), 8))
    for i, z in enumerate((1.5, 2.5, 3.5)):
        m.add(g, COPPER, torus(0.3 - 0.01 * i, 0.07, 10, 4), T(0.05 * i, 0.1 + 0.1 * i, z) @ S(1, 1, 1))
    # Blaetter aus Nietenblech
    for side, z in ((-1, 1.7), (1, 2.5), (-1, 3.4)):
        m.add(g, green2, sphere(10, 6, 1.0), T(side * 1.25, 0.2, z) @ R(side * -22, "Y") @ S(1.4, 0.22, 0.6))
        m.add(g, green, box(1.5, 0.06, 0.1, 0.0), T(side * 1.25, 0.2, z + 0.02) @ R(side * -22, "Y"))
        m.add(g, COPPER, cyl(0.07, 0.08, 6), T(side * 1.9, 0.2, z + 0.1) @ R(side * -22, "Y"))
    # Dornen
    for z, ang in ((2.1, 90), (2.9, -90), (3.8, 90)):
        c = math.cos(math.radians(ang)); s = math.sin(math.radians(ang))
        rod(m, g, "EDE8DA", v(0.28 * c * 0.9, 0.1, z), v(0.8 * c, 0.1, z + 0.28), 0.1, 6, 0.01)
    # Kelch aus Messing
    m.add(g, BRASS, cyl(0.7, 1.4, 12, 1.5, bevel=0.05), T(0, 0, 5.4))
    m.add(g, COPPER, torus(1.5, 0.14, 14, 5), T(0, 0, 6.1))
    m.add(g, "5A2A5A", cyl(1.42, 0.12, 14), T(0, 0, 6.08))
    m.add(g, "FF4FD8", sphere(14, 7, 1.2), T(0, 0, 6.12) @ S(1.0, 1.0, 0.3))
    for i in range(3):
        m.add(g, "FFC8F0", sphere(6, 4, 0.12), T(0.5 * math.cos(i * 2.1), 0.5 * math.sin(i * 2.1), 6.4 + 0.15 * i))
    # Blueten-Blaetter
    for i in range(6):
        a = i * 60
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        place = T(1.55 * c, 1.55 * s, 6.0) @ R(a, "Z") @ R(-38, "Y")
        m.add(g, pink, sphere(10, 6, 1.0), place @ T(1.0, 0, 0) @ S(1.5, 0.62, 0.14))
        m.add(g, pink2, sphere(8, 5, 1.0), place @ T(0.9, 0, 0.05) @ S(0.9, 0.3, 0.12))
    return m


def mudthief():
    m = Model("MudThief")
    g = m.group("rumpf", (0, 0, 2.0))
    gold, gold2, tan, rope = "E8A33C", "F2C76A", "B58A52", "6B4A2A"
    foot = "8C5A2B"
    for side in (-1, 1):
        rod(m, g, "4A4F57", v(side * 0.5, 0.0, 2.3), v(side * 0.6, -0.1, 0.35), 0.17, 7)
        m.add(g, foot, box(0.65, 1.1, 0.35, 0.1), T(side * 0.6, -0.3, 0.2))
        m.add(g, "4A4F57", sphere(8, 5, 0.22), T(side * 0.55, 0.0, 1.25))
    m.add(g, gold, box(1.8, 1.3, 1.7, 0.35), T(0, 0, 2.8))
    m.add(g, gold2, sphere(10, 6, 0.6), T(0, -0.62, 2.7) @ S(1.0, 0.4, 1.0))
    m.add(g, BRASS, torus(0.82, 0.08, 12, 4), T(0, 0, 2.2) @ S(1.1, 0.8, 1.0))
    m.add(g, gold, sphere(14, 9, 1.0), T(0, -0.1, 4.25) @ S(1.1, 1.0, 0.98))
    for side in (-1, 1):
        rod(m, g, gold, v(side * 0.95, 0.0, 4.4), v(side * 2.1, 0.0, 4.9), 0.3, 7, 0.02)
        m.add(g, gold2, cyl(0.3, 0.1, 6), T(side * 1.15, -0.05, 4.5) @ R(90, "X") @ R(side * 20, "Y"))
        eye(m, g, side * 0.45, -0.98, 4.35, 0.33, EYE)
        m.add(g, gold, box(0.8, 0.26, 0.2, 0.06), T(side * 0.45, -1.1, 4.76) @ R(-side * 18, "Y"))
    m.add(g, "7A3F1E", sphere(6, 4, 0.2), T(0, -1.12, 4.0) @ S(1.0, 0.8, 0.8))
    m.add(g, BLACK, box(0.8, 0.2, 0.18, 0.04), T(0, -1.0, 3.7))
    # Beutesack auf dem Ruecken
    m.add(g, tan, sphere(12, 8, 1.0), T(0, 1.35, 3.2) @ S(1.05, 0.95, 1.2))
    m.add(g, rope, torus(0.5, 0.09, 10, 4), T(0, 1.35, 4.28))
    m.add(g, tan, cyl(0.28, 0.5, 8, 0.45), T(0, 1.35, 4.55))
    m.add(g, "8F6A3A", box(0.6, 0.06, 0.6, 0.0), T(0, 2.3, 3.4) @ R(10, "X"))
    # Arme, rechts mit Schluessel
    rod(m, g, "4A4F57", v(-0.95, 0.0, 3.4), v(-1.55, -0.5, 2.2), 0.14, 7)
    m.add(g, gold2, sphere(8, 5, 0.26), T(-1.55, -0.5, 2.1))
    rod(m, g, "4A4F57", v(0.95, 0.0, 3.4), v(1.5, -0.9, 3.6), 0.14, 7)
    m.add(g, gold2, sphere(8, 5, 0.26), T(1.5, -0.95, 3.65))
    rod(m, g, STEEL, v(1.5, -0.95, 3.0), v(1.5, -1.0, 4.9), 0.1, 6)
    m.add(g, STEEL, torus(0.34, 0.1, 10, 4), T(1.5, -1.0, 5.15) @ R(90, "X"))
    return m


# ------------------------------------------------------------------ gemeinsame Bausteine
def spring(m, g, color, x, y, z0, z1, r, turns=5):
    """Sprungfeder aus gestapelten Ringen."""
    for i in range(turns):
        m.add(g, color, torus(r, 0.09, 10, 4), T(x, y, z0 + (z1 - z0) * (i + 0.5) / turns))


def propeller(m, g, color, x, y, z, length=2.2, blade="C9803A", hub="3B3F46", spin=0):
    rod(m, g, hub, v(x, y, z), v(x, y, z + 0.5), 0.11, 6)
    m.add(g, hub, cyl(0.2, 0.18, 8), T(x, y, z + 0.52))
    for k in (0, 90):
        m.add(g, blade, box(length, 0.32, 0.06, 0.02), T(x, y, z + 0.58) @ R(spin + k, "Z"))


def arm(m, g, color, a, b, c, r=0.14, hand=0.26, hand_color=None):
    rod(m, g, color, a, b, r, 7)
    rod(m, g, color, b, c, r * 0.9, 7)
    m.add(g, color, sphere(8, 5, r * 1.3), T(*b))
    m.add(g, hand_color or color, sphere(8, 5, hand), T(*c))


def golem(name, body, plate, trim, glow, head="snow", height=9.0, waist=1.0, wide=1.0, neck=True):
    """Gemeinsames Golem-Skelett; Kopf und Proportionen machen jeden erkennbar."""
    m = Model(name)
    g = m.group("rumpf", (0, 0, 3.0))
    w = wide
    for side in (-1, 1):
        m.add(g, body, box(1.7 * w, 1.9, 3.1, 0.3), T(side * 1.45 * w, 0, 1.55))
        m.add(g, trim, box(1.95 * w, 2.3, 0.7, 0.2), T(side * 1.45 * w, -0.1, 0.35))
        m.add(g, plate, box(1.8 * w, 2.0, 0.55, 0.15), T(side * 1.45 * w, 0, 2.7))
    m.add(g, body, box(3.9 * w * waist, 2.6, 1.0, 0.3), T(0, 0, 3.3))
    m.add(g, plate, box(4.6 * w, 3.1, 3.0 if head != "brute" else 3.4, 0.4), T(0, 0, 5.1))
    m.add(g, trim, box(4.2 * w, 3.3, 0.35, 0.1), T(0, 0, 3.75))
    for x, z in ((-1.5 * w, 4.2), (1.5 * w, 4.2), (-1.5 * w, 6.0), (1.5 * w, 6.0)):
        m.add(g, trim, cyl(0.17, 0.15, 6), T(x, -1.6, z) @ R(90, "X"))
    for side in (-1, 1):
        sx = side * 3.2 * w
        m.add(g, plate, sphere(12, 8, 1.55), T(sx, 0, 6.2) @ S(1.1, 1.0, 0.85))
        m.add(g, trim, torus(1.4, 0.12, 12, 4), T(sx, 0, 5.95))
        m.add(g, body, box(1.5 * w, 1.6, 2.6, 0.3), T(side * 3.6 * w, -0.2, 4.1))
        m.add(g, plate, sphere(10, 7, 1.25 * w), T(side * 3.6 * w, -0.45, 2.3))
        m.add(g, trim, torus(0.85 * w, 0.1, 10, 4), T(side * 3.6 * w, -0.45, 2.75) @ R(90, "X"))
    if head == "snow":
        m.add(g, plate, sphere(12, 8, 1.2), T(0, -0.1, 7.7))
        m.add(g, "EDF3F8", sphere(12, 7, 1.3), T(0, 0.0, 8.3) @ S(1.1, 1.05, 0.6))
        m.add(g, BLACK, box(1.4, 0.3, 0.35, 0.08), T(0, -1.15, 7.7))
        for sx in (-0.4, 0.4):
            m.add(g, glow, sphere(6, 4, 0.16), T(sx, -1.3, 7.72))
        for sx in (-3.2 * w, 3.2 * w):
            m.add(g, "EDF3F8", sphere(10, 6, 1.0), T(sx, 0, 7.0) @ S(1.1, 1.0, 0.45))
        m.add(g, "EDF3F8", sphere(10, 7, 1.0), T(0, -0.1, 5.8) @ S(2.2, 1.7, 0.5))
    elif head == "anvil":
        m.add(g, DARK, box(1.5, 1.6, 0.8, 0.15), T(0, 0, 7.0))
        m.add(g, "5A5F68", box(4.2, 1.7, 1.0, 0.2), T(0, -0.1, 7.9))
        m.add(g, "5A5F68", box(2.0, 1.4, 0.6, 0.1), T(0, -0.1, 8.65))
        rod(m, g, "5A5F68", v(2.1, -0.1, 7.9), v(3.4, -0.1, 7.6), 0.55, 6, 0.1)
        m.add(g, glow, box(1.6, 0.2, 0.3, 0.05), T(0, -0.9, 7.1))
        m.add(g, glow, box(1.7, 0.3, 1.1, 0.2), T(0, -1.62, 4.9))
    elif head == "reactor":
        m.add(g, plate, sphere(12, 8, 1.15), T(0, -0.1, 7.55))
        m.add(g, glow, box(1.5, 0.3, 0.28, 0.08), T(0, -1.05, 7.65))
        m.add(g, trim, cyl(0.12, 1.0, 6), T(-0.55, 0, 8.7))
        m.add(g, trim, cyl(0.12, 1.0, 6), T(0.55, 0, 8.7))
        m.add(g, glow, sphere(8, 5, 0.18), T(0.55, 0, 9.3))
        m.add(g, trim, cyl(1.15, 0.3, 14), T(0, -1.55, 5.3) @ R(90, "X"))
        m.add(g, glow, cyl(0.85, 0.34, 14), T(0, -1.62, 5.3) @ R(90, "X"))
        m.add(g, WHITE, sphere(8, 5, 0.33), T(0, -1.84, 5.3))
    elif head == "brute":
        m.add(g, plate, sphere(12, 8, 1.45), T(0, -0.55, 6.9) @ S(1.3, 1.0, 0.95))
        m.add(g, BLACK, box(1.9, 0.4, 0.4, 0.1), T(0, -1.7, 7.05))
        for sx in (-0.55, 0.55):
            m.add(g, glow, sphere(6, 4, 0.2), T(sx, -1.82, 7.05))
        for sx in (-2.4, 2.4):
            rod(m, g, "5A5F68", v(sx, 0.2, 7.2), v(sx, 0.2, 9.0), 0.42, 8, 0.32)
            m.add(g, "5A5F68", torus(0.42, 0.1, 10, 4), T(sx, 0.2, 9.05))
            m.add(g, "B8B8B8", sphere(8, 5, 0.38), T(sx, 0.2, 9.5))
        m.add(g, glow, box(2.4, 0.3, 1.2, 0.25), T(0, -1.6, 4.5))
    return m


# ------------------------------------------------------------------ Eisfabrik
def frostdrone():
    m = Model("FrostDrone")
    g = m.group("rumpf", (0, 0, 3.0))
    steel, ice = "9FB6C8", "7FE8FF"
    m.add(g, steel, sphere(16, 10, 1.7), T(0, 0, 3.2))
    m.add(g, "6E7F90", torus(1.62, 0.12, 14, 4), T(0, 0, 3.2))
    m.add(g, "3B3F46", torus(0.78, 0.13, 12, 4), T(0, -1.62, 3.2) @ R(90, "X"))
    m.add(g, ice, cyl(0.62, 0.22, 10), T(0, -1.66, 3.2) @ R(90, "X"))
    m.add(g, WHITE, sphere(6, 4, 0.2), T(-0.2, -1.82, 3.4))
    rod(m, g, ice, v(0, 0, 1.75), v(0, 0, 0.0), 0.5, 6, 0.03)
    propeller(m, g, steel, 0, 0, 4.9, 4.2, "3B3F46", "6E7F90")
    for side in (-1, 1):
        arm(m, g, "6E7F90", v(side * 1.55, 0, 3.4), v(side * 2.2, -0.2, 2.2), v(side * 2.0, -0.5, 1.4), 0.2, 0.25)
        for s2 in (-1, 1):
            rod(m, g, "3B3F46", v(side * 2.0, -0.5, 1.45), v(side * 2.0 + s2 * 0.22, -0.65, 0.8), 0.1, 6, 0.03)
        m.add(g, ice, cyl(0.28, 0.25, 6), T(side * 0.9, -1.2, 4.3) @ R(30, "X"))
    for x, y in ((-0.8, -1.4), (0.8, -1.4), (1.3, 0.9), (-1.3, 0.9)):
        m.add(g, "EDF3F8", sphere(6, 4, 0.12), T(x, y, 4.15))
    return m


def icicleturret():
    m = Model("IcicleTurret")
    g = m.group("rumpf", (0, 0, 2.5))
    rust, dark = "D9822B", "4A505A"
    m.add(g, dark, cyl(2.4, 0.9, 12, 2.1, bevel=0.05), T(0, 0, 0.45))
    m.add(g, "B8863A", torus(2.2, 0.14, 14, 4), T(0, 0, 0.95))
    for i in range(10):
        a = i * 36
        m.add(g, "CFEFFF", cyl(0.2, 0.9, 5, 0.01), T(2.15 * math.cos(math.radians(a)), 2.15 * math.sin(math.radians(a)), 0.85) @ R(180, "X"))
    m.add(g, rust, cyl(1.65, 2.6, 12, 1.4, bevel=0.06), T(0, 0.2, 2.3))
    m.add(g, "B8863A", torus(1.5, 0.12, 12, 4), T(0, 0.2, 1.7))
    m.add(g, rust, sphere(14, 9, 1.45), T(0, 0.1, 4.0) @ S(1.0, 1.0, 0.9))
    m.add(g, dark, box(1.9, 0.5, 0.65, 0.2), T(0, -1.38, 4.15))
    for side in (-1, 1):
        m.add(g, ice_glow(), sphere(6, 4, 0.2), T(side * 0.5, -1.62, 4.15))
        m.add(g, "B8863A", cyl(0.75, 0.26, 10, bevel=0.03), T(side * 1.7, 0.2, 2.9) @ R(90, "Y"))
        m.add(g, dark, cyl(0.45, 0.3, 8), T(side * 1.86, 0.2, 2.9) @ R(90, "Y"))
        rod(m, g, "6E7F90", v(side * 1.2, 1.1, 3.4), v(side * 1.5, 1.2, 5.2), 0.2, 8)
        m.add(g, "EDF3F8", sphere(8, 5, 0.34), T(side * 1.55, 1.2, 5.4))
    rod(m, g, "6E7681", v(0, -0.9, 3.3), v(0, -3.9, 3.5), 0.6, 10)
    m.add(g, "B8863A", torus(0.62, 0.14, 12, 4), T(0, -3.7, 3.48) @ R(90, "X"))
    m.add(g, BLACK, cyl(0.45, 0.2, 10), T(0, -3.9, 3.5) @ R(90, "X"))
    for x, z, ln in ((-0.35, 3.0, 1.0), (0.3, 3.05, 1.3), (0.0, 3.8, 0.9), (-0.45, 3.7, 0.7)):
        rod(m, g, "CFEFFF", v(x, -3.8, z), v(x, -3.85, z - ln), 0.12, 5, 0.01)
    return m


def ice_glow():
    return "7FE8FF"


def skidbot():
    m = Model("SkidBot")
    g = m.group("rumpf", (0, 0, 1.5))
    red, dark, steel = "C8412E", "6B3A24", "A8B2BD"
    for side in (-1, 1):
        m.add(g, dark, box(0.4, 5.0, 0.35, 0.1), T(side * 1.9, 0.1, 0.5))
        rod(m, g, dark, v(side * 1.9, -2.55, 0.5), v(side * 1.9, -3.2, 1.1), 0.2, 6)
        rod(m, g, dark, v(side * 1.9, -1.4, 0.55), v(side * 1.9, -1.4, 1.3), 0.14, 6)
        rod(m, g, dark, v(side * 1.9, 1.4, 0.55), v(side * 1.9, 1.4, 1.3), 0.14, 6)
    m.add(g, red, box(3.7, 4.4, 1.9, 0.35), T(0, 0.2, 2.1))
    m.add(g, "E0654F", box(3.3, 3.6, 0.5, 0.15), T(0, 0.3, 3.25))
    m.add(g, steel, box(3.9, 1.0, 1.9, 0.18), T(0, -2.55, 1.95) @ R(-20, "X"))
    m.add(g, "EDE8DA", box(3.2, 0.1, 0.12, 0.0), T(0, -2.95, 2.5) @ R(-20, "X"))
    for side in (-1, 1):
        m.add(g, STEEL, cyl(0.6, 0.3, 10), T(side * 1.15, -2.0, 2.9) @ R(90, "X"))
        m.add(g, EYE, sphere(10, 6, 0.46), T(side * 1.15, -2.2, 2.9) @ S(1, 0.6, 1))
        m.add(g, BLACK, sphere(6, 4, 0.17), T(side * 1.15, -2.45, 2.9))
        arm(m, g, "6B3A24", v(side * 1.8, -1.9, 2.0), v(side * 2.55, -2.7, 1.55), v(side * 2.3, -3.5, 1.2), 0.17, 0.3, steel)
        rod(m, g, DARK, v(side * 1.3, 1.5, 3.2), v(side * 1.3, 1.5, 5.0), 0.28, 8, 0.2)
        m.add(g, "EDF3F8", sphere(8, 5, 0.5), T(side * 1.3, 1.55, 5.2) @ S(1.1, 1.0, 0.8))
        m.add(g, "EDF3F8", sphere(8, 5, 0.38), T(side * 1.5, 1.6, 5.8))
    m.add(g, DARK, box(2.2, 1.2, 0.2, 0.05), T(0, 1.0, 3.55))
    m.add(g, "A8785A", box(1.8, 1.0, 0.7, 0.15), T(0, 1.2, 3.8))
    return m


def snowgolem():
    return golem("SnowGolem", "EDF3F8", "D9A441", "B8863A", "7FE8FF", "snow", 9.0, 1.0, 1.0)


# ------------------------------------------------------------------ Lava-Schmiede
def emberimp():
    m = Model("EmberImp")
    g = m.group("rumpf", (0, 0, 2.0))
    orange, deep, glow = "F29A2E", "C8602A", "FF7A1A"
    for side in (-1, 1):
        rod(m, g, deep, v(side * 0.5, 0, 2.1), v(side * 0.75, -0.15, 0.4), 0.2, 7, 0.1)
        for s2 in (-0.3, 0.0, 0.3):
            rod(m, g, "3B3F46", v(side * 0.75, -0.15, 0.3), v(side * 0.75 + s2 * 0.8, -0.8, 0.0), 0.08, 5, 0.02)
    m.add(g, orange, sphere(12, 8, 1.0), T(0, 0, 2.9) @ S(1.0, 0.8, 1.2))
    m.add(g, glow, sphere(8, 5, 0.55), T(0, -0.62, 2.75) @ S(1.0, 0.4, 1.0))
    m.add(g, "3B3F46", torus(0.9, 0.1, 12, 4), T(0, 0, 2.2) @ S(1, 0.85, 1))
    m.add(g, orange, sphere(14, 9, 1.0), T(0, -0.1, 4.45) @ S(1.1, 0.95, 1.0))
    for side in (-1, 1):
        rod(m, g, orange, v(side * 0.95, 0, 4.6), v(side * 2.3, 0.1, 5.6), 0.42, 7, 0.03)
        eye(m, g, side * 0.48, -0.97, 4.5, 0.34, "FFF0A0")
        arm(m, g, deep, v(side * 0.95, 0, 3.3), v(side * 1.55, -0.3, 2.6), v(side * 1.6, -0.9, 2.2), 0.15, 0.26, orange)
    m.add(g, BLACK, box(0.9, 0.2, 0.2, 0.05), T(0, -1.0, 3.95))
    for x in (-0.3, 0.0, 0.3):
        m.add(g, WHITE, cyl(0.07, 0.15, 4, 0.01), T(x, -1.08, 3.85) @ R(180, "X"))
    tail = [v(0, 0.7, 1.9), v(0, 1.6, 1.5), v(0, 2.4, 2.3), v(0, 2.6, 3.3)]
    m.add(g, deep, sweep(tail, (0.16, 0.13, 0.11, 0.09), 6))
    m.add(g, glow, cyl(0.3, 0.5, 6, 0.01), T(0, 2.6, 3.7))
    rod(m, g, STEEL, v(-1.6, -0.9, 1.5), v(-1.6, -0.95, 3.5), 0.09, 6)
    m.add(g, STEEL, torus(0.28, 0.09, 8, 4), T(-1.6, -0.95, 3.75) @ R(90, "X"))
    return m


def lavaslug():
    m = Model("LavaSlug")
    g = m.group("rumpf", (0, 0, 1.0))
    slime, shell, lava = "6B3A24", "7A6A5E", "FF7A1A"
    m.add(g, slime, sphere(14, 8, 1.0), T(0, 0.3, 0.7) @ S(2.5, 3.8, 0.8))
    m.add(g, "7C4630", sphere(10, 6, 0.7), T(0, -2.9, 0.9) @ S(1.1, 1.0, 0.8))
    m.add(g, shell, dome_part(-1.5, 1.5, -0.05, 16, 10), T(0, 1.2, 1.1) @ S(2.2, 2.8, 2.3))
    for ang in (-40, 0, 40):
        c, s = math.sin(math.radians(ang)), math.cos(math.radians(ang))
        m.add(g, lava, box(0.2, 2.3, 0.14, 0.0), T(c * 1.4, 1.2, 1.1 + 2.0 * s * 0.9) @ R(-ang * 0.85, "Y"))
    for y in (0.2, 1.4, 2.5):
        m.add(g, lava, torus(1.7 - abs(y - 1.4) * 0.35, 0.09, 14, 4), T(0, y, 2.0) @ R(90, "X") @ S(1.0, 1.0, 1.0))
    for x, y in ((-0.8, 0.7), (0.9, 1.7)):
        rod(m, g, "4A505A", v(x, y, 3.0), v(x, y, 4.2), 0.34, 8)
        m.add(g, COPPER, torus(0.36, 0.09, 8, 4), T(x, y, 4.2))
        m.add(g, "B8B8B8", sphere(8, 5, 0.5), T(x, y, 4.75))
        m.add(g, "D8D8D8", sphere(8, 5, 0.35), T(x + 0.2, y, 5.3))
    for side in (-1, 1):
        rod(m, g, slime, v(side * 0.5, -2.7, 1.1), v(side * 0.7, -3.3, 2.6), 0.12, 6)
        eye(m, g, side * 0.7, -3.33, 2.75, 0.3, "FFF0A0")
    m.add(g, "3B1F14", box(1.0, 0.2, 0.25, 0.05), T(0, -3.55, 1.1))
    m.add(g, lava, sphere(8, 5, 0.3), T(0.0, -3.6, 0.6) @ S(1.4, 0.6, 0.5))
    return m


def anvilbrute():
    return golem("AnvilBrute", "7C6A58", "D9A441", "B8863A", "FF7A1A", "anvil", 9.4, 1.0, 1.0)


def sparkswarm():
    m = Model("SparkSwarm")
    g = m.group("rumpf", (0, 0, 2.5))
    steel, cy = "8C9AA8", "7FE8FF"
    spots = ((0, 0, 2.6, 1.15), (-1.9, -0.5, 3.6, 0.7), (1.8, -0.6, 3.5, 0.7), (-1.5, 0.9, 1.7, 0.62), (1.6, 0.8, 1.8, 0.62))
    for x, y, z, r in spots:
        m.add(g, steel, sphere(12, 8, r), T(x, y, z))
        m.add(g, "3B3F46", torus(r * 0.98, 0.07, 10, 4), T(x, y, z))
        m.add(g, cy, sphere(8, 5, r * 0.5), T(x, y - r * 0.62, z) @ S(1.0, 0.5, 1.0))
        rod(m, g, "C9803A", v(x, y, z + r), v(x * 1.1, y, z + r + 0.55), 0.06, 5)
        m.add(g, cy, sphere(6, 4, 0.12), T(x * 1.1, y, z + r + 0.6))
        if (x, y) != (0, 0):
            rod(m, g, "6E7681", v(0, 0, 2.6), v(x, y, z), 0.12, 6)
    for x, z, a in ((-0.9, 3.0, 25), (0.9, 2.3, -30), (0.0, 1.3, 60)):
        m.add(g, COPPER, bbk.gear(0.2, 0.3, 0.1, 8, 0.02), T(x, -0.8, z) @ R(90, "X"))
    for pts in (((-1.9, -0.5, 4.3), (-1.2, -0.5, 4.9), (-1.5, -0.5, 5.4)), ((1.8, -0.6, 4.2), (2.3, -0.6, 4.7), (1.9, -0.6, 5.3))):
        for a, b in zip(pts, pts[1:]):
            rod(m, g, cy, v(*a), v(*b), 0.05, 4)
    return m


# ------------------------------------------------------------------ Wolken-Inseln
def kitedrone():
    m = Model("KiteDrone")
    g = m.group("rumpf", (0, 0, 3.5))
    yellow, teal = "F2C238", "2FC5C0"
    m.add(g, yellow, box(3.4, 0.25, 3.4, 0.05), T(0, 0, 4.2) @ R(45, "Y"))
    m.add(g, teal, box(1.7, 0.3, 1.7, 0.05), T(0, -0.02, 4.2) @ R(45, "Y"))
    for a in (0, 90):
        m.add(g, COPPER, box(4.7, 0.2, 0.2, 0.03), T(0, -0.15, 4.2) @ R(45 + a, "Y"))
    for side in (-1, 1):
        m.add(g, teal, box(2.0, 0.18, 1.1, 0.05), T(side * 3.0, 0.15, 4.5) @ R(side * -25, "Y") @ R(side * -12, "Z"))
        m.add(g, "EDE8DA", box(1.8, 0.2, 0.15, 0.0), T(side * 3.0, 0.1, 4.0) @ R(side * -25, "Y"))
    m.add(g, "FF7A1A", sphere(10, 7, 0.5), T(0, -0.35, 4.2))
    m.add(g, WHITE, sphere(6, 4, 0.12), T(-0.15, -0.7, 4.4))
    propeller(m, g, yellow, 0, 0.1, 6.0, 3.6, "C9803A", "3B3F46")
    rod(m, g, "3B3F46", v(0, 0.1, 5.8), v(0, 0.1, 6.0), 0.14, 6)
    for side in (-1, 1):
        arm(m, g, "6E7681", v(side * 0.4, -0.1, 2.5), v(side * 0.75, -0.2, 1.6), v(side * 0.65, -0.3, 0.8), 0.1, 0.17)
        for s2 in (-1, 1):
            rod(m, g, "3B3F46", v(side * 0.65, -0.3, 0.85), v(side * 0.65 + s2 * 0.2, -0.45, 0.2), 0.07, 5, 0.02)
    tail = [v(0, 0.2, 2.3), v(0.2, 0.6, 1.5), v(-0.2, 1.0, 0.8)]
    m.add(g, "E8553C", sweep(tail, (0.07, 0.07, 0.06), 5))
    for i, z in enumerate((2.0, 1.4, 0.9)):
        m.add(g, "E8553C", box(0.55, 0.06, 0.28, 0.0), T(0.05 * i, 0.3 + 0.3 * i, z))
    return m


def cloudsniper():
    m = Model("CloudSniper")
    g = m.group("rumpf", (0, 0, 2.5))
    cloud, blue = "F4F8FC", "3F86C8"
    for x, y, z, r in ((0, 0, 1.0, 1.9), (-1.7, 0.2, 0.85, 1.35), (1.7, 0, 0.9, 1.4), (-0.7, 1.3, 0.8, 1.2), (0.9, -1.3, 0.8, 1.2), (0.0, 0.5, 1.7, 1.2)):
        m.add(g, cloud, sphere(12, 7, r), T(x, y, z) @ S(1.0, 1.0, 0.75))
    m.add(g, BRASS, cyl(0.5, 1.2, 8), T(-1.8, 1.4, 1.0) @ R(90, "X"))
    m.add(g, WHITE, sphere(8, 5, 0.42), T(-1.8, 2.2, 1.0))
    m.add(g, blue, box(1.5, 1.2, 1.5, 0.3), T(0, 0.3, 3.0))
    m.add(g, "6B3A24", box(1.2, 0.7, 1.1, 0.15), T(0, 1.0, 3.0))
    m.add(g, BRASS, cyl(0.4, 1.3, 8), T(-0.65, 1.2, 3.4))
    m.add(g, blue, sphere(14, 9, 1.0), T(0, 0.15, 4.5) @ S(1.1, 1.0, 1.0))
    m.add(g, BRASS, torus(1.05, 0.1, 12, 4), T(0, 0.15, 4.05))
    for side in (-1, 1):
        m.add(g, BRASS, cyl(0.45, 0.4, 10, bevel=0.04), T(side * 0.5, -0.85, 4.7) @ R(90, "X"))
        m.add(g, "7FE8FF", cyl(0.32, 0.45, 10), T(side * 0.5, -0.9, 4.7) @ R(90, "X"))
        m.add(g, WHITE, sphere(6, 4, 0.1), T(side * 0.5 - 0.1, -1.15, 4.85))
        rod(m, g, blue, v(side * 0.75, 0.2, 3.5), v(side * 1.15, -0.6, 3.0), 0.2, 7)
        rod(m, g, blue, v(side * 0.5, -0.2, 2.5), v(side * 0.55, -1.1, 2.2), 0.2, 7)
    rod(m, g, "6E7681", v(0.4, -0.5, 3.2), v(0.4, -4.0, 3.5), 0.22, 8)
    m.add(g, BRASS, torus(0.26, 0.09, 8, 4), T(0.4, -3.95, 3.5) @ R(90, "X"))
    m.add(g, DARK, cyl(0.17, 0.5, 8), T(0.4, -2.2, 3.85))
    return m


def balloonbomber():
    m = Model("BalloonBomber")
    g = m.group("rumpf", (0, 0, 4.0))
    red, grey = "D9402E", "A8B2BD"
    m.add(g, red, sphere(16, 10, 1.0), T(0, 0, 5.8) @ S(2.5, 2.5, 3.0))
    for k in (-1, 1):
        m.add(g, grey, sphere(10, 6, 1.0), T(k * 1.55, 0.0, 5.6) @ S(0.95, 2.2, 2.6))
    m.add(g, COPPER, torus(2.2, 0.12, 14, 4), T(0, 0, 4.3) @ S(1, 1, 0.8))
    m.add(g, COPPER, torus(2.45, 0.12, 14, 4), T(0, 0, 6.2) @ S(1, 1, 0.8))
    m.add(g, "6E7681", cyl(0.45, 0.7, 8, 0.7), T(0, 0, 8.75))
    for k, sgn in ((-1, -1), (1, 1)):
        m.add(g, grey, cyl(0.5, 1.2, 8, 0.02), T(0, sgn * 2.55, 5.9) @ R(sgn * -90, "X"))
    m.add(g, BRASS, box(2.2, 2.2, 0.9, 0.2), T(0, 0, 2.7))
    for sx, sy in ((-1.2, -1.2), (1.2, -1.2), (-1.2, 1.2), (1.2, 1.2)):
        rod(m, g, "6B3A24", v(sx * 0.9, sy * 0.9, 3.15), v(sx * 1.6, sy * 1.6, 4.5), 0.07, 5)
    m.add(g, "FF7A1A", sphere(8, 5, 0.6), T(0, 0, 3.6) @ S(1, 1, 0.8))
    m.add(g, "FF7A1A", cyl(0.8, 0.15, 8), T(0, 0, 3.15))
    for side in (-1, 1):
        arm(m, g, "6E7681", v(side * 1.0, -0.5, 2.7), v(side * 1.9, -1.1, 2.3), v(side * 2.1, -1.8, 1.6), 0.1, 0.2)
        rod(m, g, "6E7681", v(side * 1.1, 0.4, 2.5), v(side * 1.6, 0.4, 1.8), 0.1, 5)
    eye(m, g, -0.4, -1.12, 2.78, 0.2)
    eye(m, g, 0.4, -1.12, 2.78, 0.2)
    m.add(g, "2B2F3A", sphere(12, 8, 1.0), T(0, 0, 1.3) @ S(1.0, 1.0, 1.0))
    m.add(g, "D9402E", torus(0.95, 0.12, 12, 4), T(0, 0, 1.3))
    m.add(g, "D9402E", torus(0.95, 0.12, 12, 4), T(0, 0, 1.3) @ R(90, "X"))
    rod(m, g, "6B3A24", v(0, 0, 2.25), v(0, 0, 2.7), 0.08, 5)
    m.add(g, "FF7A1A", sphere(6, 4, 0.22), T(0, 0, 2.3))
    for k in (-1, 1):
        m.add(g, red, box(0.12, 1.1, 0.8, 0.0), T(k * 0.9, 0.0, 0.8) @ R(k * -28, "Y"))
    return m


def windwisp():
    m = Model("WindWisp")
    g = m.group("rumpf", (0, 0, 3.5))
    brass, teal = "C9A24A", "2FC5B8"
    m.add(g, brass, sphere(14, 9, 1.0), T(0, 0, 3.9) @ S(1.35, 1.25, 1.35))
    m.add(g, teal, torus(1.32, 0.17, 14, 5), T(0, 0, 3.7))
    m.add(g, teal, torus(1.1, 0.14, 14, 5), T(0, 0, 4.7))
    m.add(g, brass, sphere(12, 8, 0.8), T(0, -0.1, 5.5))
    for side in (-1, 1):
        eye(m, g, side * 0.34, -0.7, 5.6, 0.25, "5CFFB0")
        rod(m, g, "6E7681", v(side * 0.3, 0, 6.1), v(side * 0.45, 0, 6.9), 0.05, 5)
        m.add(g, "5CFFB0", sphere(6, 4, 0.14), T(side * 0.45, 0, 7.0))
        arm(m, g, "6E7681", v(side * 1.3, 0, 4.3), v(side * 2.0, -0.4, 3.6), v(side * 2.2, -1.0, 3.2), 0.11, 0.26, teal)
    for i, z in enumerate((3.0, 2.3, 1.6, 0.95, 0.4)):
        r = 1.45 - i * 0.26
        m.add(g, "5CFFB0", torus(r, 0.1, 14, 4), T(0.1 * (-1) ** i, 0.1 * (-1) ** i, z) @ R(8 * (-1) ** i, "X"))
    m.add(g, teal, cyl(0.2, 0.7, 6, 0.04), T(0, 0, 0.35) @ R(180, "X"))
    m.add(g, COPPER, bbk.gear(0.3, 0.42, 0.14, 8, 0.02), T(0, -1.38, 3.9) @ R(90, "X"))
    return m




# ------------------------------------------------------------------ Abgrund-Wrack
def anglerbot():
    m = Model("AnglerBot")
    g = m.group("rumpf", (0, 0, 2.5))
    brass, dark = "C79A3A", "7A5A22"
    m.add(g, brass, sphere(16, 10, 1.0), T(0, 0.2, 3.1) @ S(2.0, 2.7, 1.9))
    m.add(g, dark, torus(1.9, 0.12, 14, 4), T(0, 0.2, 3.1) @ R(90, "X") @ S(1.0, 1.0, 1.0)) if False else None
    for y in (-0.6, 0.6, 1.8):
        m.add(g, dark, torus(1.55 + (0.2 if y == 0.6 else 0.0), 0.1, 14, 4), T(0, y, 3.1) @ R(90, "X") @ S(1.0, 1.0, 1.1))
    m.add(g, "3B1F14", box(2.8, 1.2, 1.0, 0.3), T(0, -2.3, 2.5))
    m.add(g, dark, box(2.7, 1.3, 0.7, 0.2), T(0, -2.2, 1.7))
    for i in range(5):
        x = -1.1 + i * 0.55
        m.add(g, "EDE8DA", cyl(0.17, 0.55, 5, 0.02), T(x, -2.7, 2.95) @ R(180, "X"))
        m.add(g, "EDE8DA", cyl(0.17, 0.55, 5, 0.02), T(x + 0.25, -2.65, 2.0))
    for side in (-1, 1):
        eye(m, g, side * 0.95, -1.9, 4.0, 0.62, "FFF0A0")
        m.add(g, brass, torus(0.62, 0.12, 10, 4), T(side * 0.95, -1.75, 4.0) @ R(90, "X"))
    lamp = [v(0, -0.5, 4.8), v(0, -1.2, 6.2), v(0, -2.6, 6.6), v(0, -3.1, 5.6)]
    m.add(g, dark, sweep(lamp, (0.13, 0.11, 0.1, 0.08), 6))
    m.add(g, "FFF0A0", sphere(10, 7, 0.52), T(0, -3.15, 5.4))
    m.add(g, WHITE, sphere(6, 4, 0.16), T(-0.15, -3.3, 5.6))
    m.add(g, dark, sphere(8, 5, 0.38), T(0, -3.15, 5.95) @ S(1, 1, 0.6))
    m.add(g, brass, box(0.2, 2.4, 1.4, 0.05), T(0, 0.2, 4.9))
    m.add(g, brass, box(0.2, 1.4, 1.5, 0.05), T(0, 2.9, 3.4) @ R(25, "X"))
    for side in (-1, 1):
        m.add(g, brass, box(1.6, 1.4, 0.2, 0.05), T(side * 2.2, 0.4, 3.0) @ R(side * 20, "Z"))
        rod(m, g, "6E7681", v(side * 0.9, 0.5, 1.5), v(side * 1.1, 0.2, 0.3), 0.16, 6)
        m.add(g, "6E7681", box(0.8, 1.1, 0.25, 0.08), T(side * 1.1, -0.1, 0.2))
    return m


def jellydrifter():
    m = Model("JellyDrifter")
    g = m.group("rumpf", (0, 0, 5.0))
    blue, steel = "3F86C8", "6E7F90"
    m.add(g, blue, dome_part(-1.6, 1.6, -0.05, 16, 10), T(0, 0, 5.2) @ S(2.2, 2.2, 1.9))
    m.add(g, "2C5E94", torus(2.0, 0.14, 16, 4), T(0, 0, 5.25))
    m.add(g, steel, box(0.2, 3.7, 0.2, 0.0), T(0, 0, 7.0)) if False else None
    for ang in (-60, 0, 60):
        c, s = math.sin(math.radians(ang)), -math.cos(math.radians(ang))
        m.add(g, "3CC8FF", cyl(0.34, 0.2, 10), T(1.65 * c, 1.65 * s, 6.15) @ R(ang - 90, "Z") @ R(90, "X") @ R(0, "Z"))
        m.add(g, BRASS, torus(0.36, 0.08, 10, 4), T(1.64 * c, 1.64 * s, 6.15) @ R(ang - 90, "Z") @ R(90, "X"))
    propeller(m, g, steel, 0, 0, 7.05, 2.6, "3B3F46", steel)
    for k in range(8):
        a = k * 45
        x, y = 1.25 * math.cos(math.radians(a)), 1.25 * math.sin(math.radians(a))
        pts = [v(x, y, 5.1), v(x * 1.1, y * 1.1, 3.8), v(x * 0.8, y * 0.8, 2.5), v(x * 1.0, y * 1.0, 1.0)]
        m.add(g, "6B5A4A" if k % 2 else "8A6A4A", sweep(pts, (0.14, 0.11, 0.1, 0.07), 5))
        m.add(g, "7FE8FF" if k % 2 else "FFF0A0", sphere(6, 4, 0.16), T(x * 1.0, y * 1.0, 0.9))
    return m


def crabtank():
    m = Model("CrabTank")
    g = m.group("rumpf", (0, 0, 3.0))
    red, dk, plate = "D9402E", "9C2E22", "B8B8B8"
    m.add(g, red, sphere(16, 9, 1.0), T(0, 0, 3.3) @ S(3.4, 2.7, 1.55))
    m.add(g, dk, torus(3.05, 0.2, 18, 4), T(0, 0, 3.0) @ S(1.0, 0.82, 1.0))
    for x in (-1.6, 0, 1.6):
        m.add(g, plate, box(0.9, 0.9, 0.2, 0.08), T(x, 0.2, 4.7))
        m.add(g, COPPER, cyl(0.1, 0.1, 6), T(x, 0.2, 4.84))
    for side in (-1, 1):
        rod(m, g, "2B2F3A", v(side * 0.9, -1.6, 4.2), v(side * 0.9, -2.1, 5.0), 0.1, 5)
        m.add(g, "7FE8FF", sphere(8, 5, 0.42), T(side * 0.9, -2.1, 5.1))
        m.add(g, BLACK, sphere(6, 4, 0.19), T(side * 0.9, -2.45, 5.1))
        # Schere
        a, b, c = v(side * 2.9, -1.3, 3.5), v(side * 4.7, -2.2, 3.9), v(side * 4.8, -3.6, 3.5)
        rod(m, g, red, a, b, 0.55, 8)
        rod(m, g, red, b, c, 0.5, 8)
        m.add(g, dk, sphere(8, 5, 0.65), T(*b))
        m.add(g, red, sphere(10, 6, 1.0), T(side * 4.8, -3.7, 3.4) @ S(0.95, 1.35, 0.8))
        for s2 in (-1, 1):
            rod(m, g, plate, v(side * 4.8 + s2 * 0.35, -4.3, 3.4), v(side * 4.7 + s2 * 0.5, -5.4, 3.4 + s2 * 0.3), 0.45, 6, 0.06)
        for i, y in enumerate((-0.6, 0.4, 1.4)):
            a, b, c = v(side * 3.0, y, 3.2), v(side * 4.7, y + 0.2, 3.7 - i * 0.2), v(side * 5.1, y + 0.4, 0.0)
            rod(m, g, red, a, b, 0.3, 7)
            rod(m, g, dk, b, c, 0.22, 6, 0.1)
    m.add(g, "2B2F3A", box(1.6, 0.3, 0.6, 0.1), T(0, -2.38, 3.2))
    return m


def eelsnapper():
    m = Model("EelSnapper")
    g = m.group("rumpf", (0, 0, 2.0))
    grey, cy = "8A97A6", "7FE8FF"
    spine = [v(0, 2.8, 0.8), v(1.0, 1.4, 1.2), v(0.2, 0.2, 1.7), v(-1.0, -1.0, 2.2), v(-0.6, -2.0, 3.1), v(0, -2.6, 3.7)]
    m.add(g, grey, sweep(spine, (0.18, 0.5, 0.75, 0.85, 0.8, 0.75), 9))
    for p, r in zip(spine[1:5], (0.5, 0.75, 0.85, 0.8)):
        m.add(g, cy, torus(r * 1.02, 0.1, 10, 4), T(*p) @ R(90, "X"))
    m.add(g, grey, sphere(14, 9, 0.95), T(0, -2.9, 3.9) @ S(1.0, 1.3, 0.95))
    m.add(g, "3B3F46", box(1.0, 0.9, 0.35, 0.1), T(0, -3.55, 3.45))
    for x in (-0.3, 0.3):
        m.add(g, "EDE8DA", cyl(0.1, 0.35, 5, 0.01), T(x, -3.9, 3.7) @ R(180, "X"))
    for side in (-1, 1):
        eye(m, g, side * 0.55, -3.45, 4.25, 0.3, "FFF0A0")
        m.add(g, cy, box(0.7, 0.5, 0.1, 0.02), T(side * 1.0, -2.6, 3.9) @ R(side * 30, "Z"))
    m.add(g, "5C6A78", box(0.15, 2.2, 0.9, 0.04), T(0, -1.2, 3.1) @ R(-10, "X"))
    m.add(g, "5C6A78", box(1.6, 0.9, 0.12, 0.03), T(0, 3.1, 0.8) @ R(0, "Z"))
    m.add(g, "5C6A78", box(0.14, 1.6, 1.4, 0.03), T(0, 3.4, 1.0))
    for x, y in ((-0.9, 0.0), (0.9, -0.4)):
        rod(m, g, "6E7681", v(x, y, 1.4), v(x * 1.2, y, 0.1), 0.14, 5)
    m.add(g, "B26BFF", sphere(6, 4, 0.1), T(0.5, -3.7, 4.5)) if False else None
    return m


def inkspitter():
    m = Model("InkSpitter")
    g = m.group("rumpf", (0, 0, 3.0))
    purple, dk = "7C4DB8", "5A3A8A"
    m.add(g, purple, sphere(14, 9, 1.0), T(0, 0.3, 5.9) @ S(1.55, 1.7, 2.1))
    m.add(g, dk, torus(1.4, 0.1, 12, 4), T(0, 0.3, 5.0))
    m.add(g, purple, sphere(14, 9, 1.0), T(0, -0.3, 3.4) @ S(1.9, 1.7, 1.15))
    for side in (-1, 1):
        eye(m, g, side * 0.95, -1.45, 3.8, 0.5, "FFF0A0")
        m.add(g, BRASS, torus(0.52, 0.1, 10, 4), T(side * 0.95, -1.35, 3.8) @ R(90, "X"))
    m.add(g, BRASS, cyl(0.62, 1.3, 10), T(0, -1.65, 2.8) @ R(90, "X") @ T(0, 0, 0.0))
    rod(m, g, "6E7681", v(0, -1.0, 2.9), v(0, -3.1, 2.7), 0.52, 10)
    m.add(g, BRASS, torus(0.55, 0.12, 12, 4), T(0, -3.05, 2.7) @ R(90, "X"))
    m.add(g, BLACK, cyl(0.38, 0.2, 8), T(0, -3.15, 2.7) @ R(90, "X"))
    for i in range(8):
        a = i * 45 + 22
        x, y = 1.5 * math.cos(math.radians(a)), 1.5 * math.sin(math.radians(a))
        out = v(math.cos(math.radians(a)), math.sin(math.radians(a)), 0)
        pts = [v(x * 0.6, y * 0.6 + 0.2, 3.0), v(x, y + 0.2, 2.2), v(x * 1.6, y * 1.6 + 0.2, 1.1), v(x * 2.0 + out.x * 0.5, y * 2.0 + out.y * 0.5 + 0.2, 0.2)]
        m.add(g, purple if i % 2 else dk, sweep(pts, (0.42, 0.34, 0.26, 0.1), 6))
    return m


def pearlthief():
    m = Model("PearlThief")
    g = m.group("rumpf", (0, 0, 2.5))
    teal, dk = "2FC5B8", "1E8F86"
    m.add(g, dk, sphere(12, 8, 1.0), T(0, 0.1, 2.3) @ S(1.7, 1.2, 1.5))
    m.add(g, teal, dome_part(-1.6, 1.6, -0.05, 14, 9), T(0, 0.9, 2.7) @ S(2.1, 1.9, 1.7) @ R(15, "X"))
    for i, x in enumerate((-1.0, -0.5, 0.0, 0.5, 1.0)):
        m.add(g, dk, box(0.14, 2.3, 0.12, 0.0), T(x * 1.3, 0.9, 3.55 - abs(x) * 0.5) @ R(-x * 25, "Y"))
    m.add(g, teal, dome_part(-1.6, 1.6, -0.05, 14, 9), T(0, -0.1, 2.0) @ S(2.0, 1.6, 1.0) @ R(180, "X")) if False else None
    m.add(g, "F7F0C0", sphere(12, 8, 0.62), T(0, -0.6, 2.2))
    m.add(g, WHITE, sphere(6, 4, 0.16), T(-0.2, -1.0, 2.5))
    for side in (-1, 1):
        eye(m, g, side * 0.75, -1.15, 3.1, 0.34, "5CFFB0")
        rod(m, g, "6E7681", v(side * 1.2, 0.3, 1.3), v(side * 1.7, -0.5, 0.2), 0.15, 6)
        m.add(g, "6E7681", sphere(6, 4, 0.22), T(side * 1.7, -0.5, 0.2))
        arm(m, g, dk, v(side * 1.6, -0.2, 2.4), v(side * 2.2, -0.9, 2.5), v(side * 2.1, -1.6, 2.1), 0.14, 0.26, teal)
    m.add(g, "E8C99A", box(0.5, 0.18, 0.5, 0.05), T(1.2, -1.7, 2.5)) if False else None
    return m


# ------------------------------------------------------------------ Neon-Spielplatz
def glitchbot():
    m = Model("GlitchBot")
    g = m.group("rumpf", (0, 0, 3.0))
    grey, mag = "9AA3AD", "FF4FD8"
    for side in (-1, 1):
        spring(m, g, "5C6670", side * 0.9, 0, 0.1, 2.0, 0.42, 5)
        m.add(g, "5C6670", box(0.9, 1.2, 0.2, 0.05), T(side * 0.9, -0.2, 0.1))
        arm(m, g, "5C6670", v(side * 1.7, 0, 3.7), v(side * 2.4, -0.2, 3.0), v(side * 2.5, -0.5, 2.3), 0.14, 0.3, mag)
    m.add(g, grey, box(2.6, 1.8, 1.6, 0.2), T(0, 0, 2.7))
    m.add(g, "2B2F3A", box(1.9, 0.1, 1.0, 0.04), T(0, -0.95, 2.7))
    m.add(g, mag, box(1.6, 0.08, 0.35, 0.0), T(0, -1.0, 2.9))
    m.add(g, mag, box(1.0, 0.08, 0.22, 0.0), T(0.2, -1.0, 2.4))
    m.add(g, grey, box(2.4, 1.7, 1.6, 0.2), T(0, 0, 4.3))
    m.add(g, "2B2F3A", box(1.9, 0.1, 1.05, 0.04), T(0, -0.9, 4.3))
    for sx in (-0.5, 0.5):
        m.add(g, mag, box(0.45, 0.08, 0.35, 0.0), T(sx, -0.95, 4.4))
    m.add(g, mag, box(1.0, 0.08, 0.15, 0.0), T(0, -0.95, 3.9))
    rod(m, g, "5C6670", v(0, 0, 5.1), v(0.4, 0, 6.2), 0.08, 5)
    m.add(g, mag, sphere(8, 5, 0.22), T(0.4, 0, 6.35))
    for p in ((-1.4, -0.9, 5.2), (1.4, -0.9, 3.0), (-1.5, -0.9, 3.2), (1.5, -0.9, 5.0)):
        m.add(g, mag, box(0.5, 0.1, 0.16, 0.0), T(*p) @ R(25, "Y"))
    return m


def lasersentry():
    m = Model("LaserSentry")
    g = m.group("rumpf", (0, 0, 2.0))
    conc, orange = "8A8F98", "D9822B"
    m.add(g, conc, cyl(2.5, 1.2, 12, 2.2, bevel=0.05), T(0, 0, 0.6))
    for i in range(6):
        a = i * 60
        m.add(g, "F2C238", box(0.6, 0.12, 0.5, 0.0), T(2.35 * math.cos(math.radians(a)), 2.35 * math.sin(math.radians(a)), 0.65) @ R(a + 90, "Z") @ R(-14, "X"))
    m.add(g, "5C6670", cyl(1.2, 1.8, 10, 1.0), T(0, 0, 2.1))
    m.add(g, orange, sphere(14, 9, 1.0), T(0, 0, 3.5) @ S(1.8, 1.8, 1.3))
    m.add(g, "B8863A", torus(1.75, 0.13, 14, 4), T(0, 0, 3.35))
    m.add(g, "2B2F3A", box(1.9, 1.0, 0.8, 0.2), T(0, -1.5, 3.6))
    m.add(g, "FF3B4E", sphere(12, 7, 0.55), T(0, -1.7, 3.6) @ S(1.0, 0.7, 1.0))
    m.add(g, WHITE, sphere(6, 4, 0.12), T(-0.18, -2.05, 3.8))
    m.add(g, "B8863A", torus(0.7, 0.1, 10, 4), T(0, -1.9, 3.6) @ R(90, "X"))
    rod(m, g, "6E7681", v(0, -1.0, 3.0), v(0, -3.2, 3.0), 0.28, 8)
    m.add(g, "FF3B4E", cyl(0.2, 0.3, 8), T(0, -3.25, 3.0) @ R(90, "X"))
    for side in (-1, 1):
        rod(m, g, "6E7681", v(side * 0.8, 0.5, 4.4), v(side * 1.0, 0.5, 5.6), 0.1, 6)
        m.add(g, "FF3B4E", sphere(6, 4, 0.2), T(side * 1.0, 0.5, 5.75))
        m.add(g, COPPER, cyl(0.55, 0.3, 10), T(side * 1.75, 0.2, 3.5) @ R(90, "Y"))
    return m


def mirrordouble():
    m = Model("MirrorDouble")
    g = m.group("rumpf", (0, 0, 3.0))
    chrome, cy, pink = "D8E2EC", "7FE8FF", "FF4FD8"
    for side in (-1, 1):
        rod(m, g, "9AA3AD", v(side * 0.7, 0, 1.6), v(side * 0.8, 0, 0.35), 0.24, 7)
        m.add(g, "9AA3AD", box(0.8, 1.2, 0.35, 0.1), T(side * 0.8, -0.2, 0.2))
        arm(m, g, "9AA3AD", v(side * 1.85, 0, 3.5), v(side * 2.4, -0.1, 2.6), v(side * 2.3, -0.4, 1.9), 0.18, 0.32, chrome)
    m.add(g, chrome, sphere(18, 12, 1.0), T(0, 0, 3.6) @ S(1.9, 1.5, 2.3))
    m.add(g, cy, torus(1.8, 0.1, 16, 4), T(0, 0, 3.6) @ S(1.0, 0.8, 1.2) @ R(0, "X")) if False else None
    m.add(g, cy, torus(1.82, 0.1, 16, 4), T(0, 0, 3.1) @ S(1.0, 0.8, 1.0))
    m.add(g, cy, torus(1.55, 0.1, 16, 4), T(0, 0, 4.7) @ S(1.0, 0.8, 1.0))
    m.add(g, "2B2F3A", box(1.5, 0.4, 0.55, 0.15), T(0, -1.3, 4.0))
    m.add(g, cy, box(1.2, 0.1, 0.25, 0.0), T(0, -1.52, 4.0))
    m.add(g, pink, box(0.12, 0.1, 2.6, 0.0), T(-1.0, -1.15, 3.3) @ R(0, "Z")) if False else None
    for side in (-1, 1):
        m.add(g, pink, box(0.14, 0.1, 1.6, 0.0), T(side * 1.15, -1.0, 3.2) @ R(side * 8, "Y"))
    m.add(g, "FFFFFF", sphere(10, 6, 0.4), T(-0.7, -1.2, 5.0) @ S(1.0, 0.4, 0.6))
    rod(m, g, "9AA3AD", v(0, 0, 5.8), v(0, 0, 6.3), 0.07, 5)
    m.add(g, cy, sphere(6, 4, 0.18), T(0, 0, 6.4))
    return m


def camostalker():
    m = Model("CamoStalker")
    g = m.group("rumpf", (0, 0, 2.0))
    gr, dk, ve = "7C9A86", "5A7664", "5CFFB0"
    m.add(g, gr, sphere(14, 9, 1.0), T(0, 0.2, 2.5) @ S(1.65, 2.6, 1.15))
    m.add(g, dk, sphere(12, 8, 1.0), T(0, 0.3, 3.2) @ S(1.4, 2.2, 0.55))
    for y in (-1.0, 0.0, 1.0, 2.0):
        m.add(g, ve, box(1.5 - abs(y - 0.5) * 0.2, 0.12, 0.08, 0.0), T(0, y, 3.65))
    m.add(g, gr, sphere(12, 8, 1.0), T(0, -2.6, 2.7) @ S(1.1, 1.5, 0.95))
    for side in (-1, 1):
        eye(m, g, side * 0.65, -3.25, 3.0, 0.3, ve)
    m.add(g, "2B2F3A", box(0.9, 0.9, 0.2, 0.05), T(0, -3.6, 2.35))
    tail = [v(0, 2.4, 2.2), v(0, 3.7, 1.9), v(0.6, 4.7, 2.0), v(1.2, 5.3, 2.5)]
    m.add(g, dk, sweep(tail, (0.6, 0.45, 0.3, 0.1), 7))
    for side in (-1, 1):
        for y in (-1.3, 1.5):
            a, b, c = v(side * 1.2, y, 2.2), v(side * 2.3, y - 0.2, 1.6), v(side * 2.4, y - 0.5, 0.0)
            rod(m, g, dk, a, b, 0.32, 7)
            rod(m, g, gr, b, c, 0.25, 7, 0.14)
            for s3 in (-0.3, 0.0, 0.3):
                rod(m, g, "2B2F3A", c, c + v(side * 0.4 + s3 * 0.3, -0.5 + s3 * 0.1, 0.0), 0.07, 4, 0.02)
    return m


def dronemedic():
    m = Model("DroneMedic")
    g = m.group("rumpf", (0, 0, 3.0))
    white, tealc, gl = "DDF3EE", "2FC5B8", "5CFFB0"
    m.add(g, white, cyl(2.0, 1.3, 14, 1.6, bevel=0.1), T(0, 0, 3.0))
    m.add(g, tealc, torus(1.75, 0.18, 16, 5), T(0, 0, 3.0))
    m.add(g, gl, torus(1.5, 0.1, 16, 4), T(0, 0, 2.2))
    m.add(g, white, sphere(12, 8, 1.0), T(0, 0, 3.9) @ S(1.3, 1.3, 0.55))
    m.add(g, "E8C99A", box(2.0, 0.9, 0.12, 0.05), T(0, 0.5, 4.5) @ R(45, "Z"))
    m.add(g, "E8C99A", box(2.0, 0.9, 0.12, 0.05), T(0, 0.5, 4.5) @ R(-45, "Z"))
    m.add(g, "2B2F3A", box(1.3, 0.1, 0.6, 0.1), T(0, -1.55, 3.2))
    for side in (-1, 1):
        m.add(g, gl, box(0.4, 0.08, 0.35, 0.0), T(side * 0.35, -1.62, 3.25))
        rod(m, g, "6E7681", v(side * 1.9, 0, 3.2), v(side * 3.0, 0, 3.4), 0.18, 6)
        propeller(m, g, white, side * 3.0, 0, 3.4, 2.6, "7FD8CF", "6E7681")
        arm(m, g, "6E7681", v(side * 0.8, -0.8, 2.4), v(side * 1.3, -1.4, 1.6), v(side * 1.2, -1.7, 0.9), 0.1, 0.22, tealc)
    m.add(g, "FF3B4E", cyl(0.14, 0.4, 6), T(0, 0.5, 4.9))
    return m


def scrapbandit():
    m = Model("ScrapBandit")
    g = m.group("rumpf", (0, 0, 2.0))
    char, cy, sack = "2B2F3A", "7FE8FF", "E06AB0"
    for side in (-1, 1):
        rod(m, g, "3B4252", v(side * 0.5, 0, 2.2), v(side * 0.6, -0.1, 0.35), 0.18, 7)
        m.add(g, cy, box(0.7, 1.1, 0.3, 0.1), T(side * 0.6, -0.3, 0.2))
    m.add(g, char, box(1.8, 1.2, 1.7, 0.35), T(0, 0, 2.9))
    m.add(g, cy, box(1.8, 1.25, 0.12, 0.0), T(0, 0, 2.3))
    m.add(g, cy, box(0.12, 0.08, 1.2, 0.0), T(-0.6, -0.62, 2.95))
    m.add(g, char, sphere(14, 9, 1.0), T(0, -0.1, 4.4) @ S(1.1, 1.0, 1.0))
    m.add(g, cy, box(1.8, 0.3, 0.55, 0.12), T(0, -1.0, 4.45))
    m.add(g, BLACK, box(1.5, 0.12, 0.28, 0.04), T(0, -1.18, 4.45))
    for side in (-1, 1):
        m.add(g, "FFFFFF", sphere(6, 4, 0.1), T(side * 0.4, -1.25, 4.47))
        rod(m, g, "3B4252", v(side * 0.55, 0.3, 5.3), v(side * 0.75, 0.3, 6.1), 0.07, 5)
        m.add(g, "FF4FD8", sphere(6, 4, 0.15), T(side * 0.75, 0.3, 6.2))
    m.add(g, "FF4FD8", box(1.9, 0.5, 0.32, 0.1), T(0, -0.05, 3.7))
    m.add(g, "FF4FD8", box(0.4, 0.4, 0.9, 0.1), T(-0.7, -0.1, 3.2))
    m.add(g, sack, sphere(12, 8, 1.0), T(0, 1.35, 3.2) @ S(1.05, 0.9, 1.15))
    m.add(g, "6B3A24", torus(0.5, 0.09, 10, 4), T(0, 1.35, 4.2))
    m.add(g, sack, cyl(0.28, 0.5, 8, 0.45), T(0, 1.35, 4.5))
    arm(m, g, "3B4252", v(-0.95, 0, 3.5), v(-1.55, -0.5, 2.4), v(-1.6, -0.9, 2.0), 0.14, 0.26, cy)
    arm(m, g, "3B4252", v(0.95, 0, 3.5), v(1.5, -0.9, 3.7), v(1.5, -0.95, 3.7), 0.14, 0.26, cy)
    rod(m, g, STEEL, v(1.5, -0.95, 3.0), v(1.5, -1.0, 5.0), 0.1, 6)
    m.add(g, STEEL, torus(0.34, 0.1, 10, 4), T(1.5, -1.0, 5.25) @ R(90, "X"))
    return m


# ------------------------------------------------------------------ Reaktorkern
def coreguard():
    return golem("CoreGuard", "3F6FB0", "4F86D0", "D9A441", "7FE8FF", "reactor", 10.0, 0.7, 1.0)


def plasmawisp():
    m = Model("PlasmaWisp")
    g = m.group("rumpf", (0, 0, 3.0))
    vio, mag = "B26BFF", "FF4FD8"
    m.add(g, vio, sphere(16, 10, 1.55), T(0, 0, 3.5))
    m.add(g, "E8D0FF", sphere(10, 7, 0.9), T(0, -0.15, 3.5))
    m.add(g, WHITE, sphere(8, 5, 0.45), T(0, -0.35, 3.5))
    for side in (-1, 1):
        eye(m, g, side * 0.65, -1.45, 3.8, 0.28, "FFFFFF")
    for tilt, r, c in ((0, 2.5, mag), (60, 2.5, vio), (-60, 2.5, "7FE8FF")):
        m.add(g, c, torus(r, 0.12, 20, 4), T(0, 0, 3.5) @ R(tilt, "Y") @ R(90, "X"))
    for i in range(9):
        a = i * 40
        m.add(g, vio, sphere(6, 4, 0.16), T(2.0 * math.cos(math.radians(a)), 2.0 * math.sin(math.radians(a)), 3.5 + 0.9 * math.sin(math.radians(a * 2))))
    m.add(g, vio, cyl(0.7, 1.4, 8, 0.05), T(0, 0, 0.9) @ R(180, "X"))
    for i, z in enumerate((1.6, 2.0)):
        m.add(g, mag, torus(0.45 + 0.2 * i, 0.07, 10, 4), T(0, 0, z))
    return m


def meltdownbrute():
    return golem("MeltdownBrute", "9C2E22", "C8412E", "4A505A", "FF7A1A", "brute", 8.6, 1.4, 1.35)


def shardswarm():
    m = Model("ShardSwarm")
    g = m.group("rumpf", (0, 0, 3.0))
    steel, vio = "6E7681", "B26BFF"
    m.add(g, vio, sphere(10, 7, 0.75), T(0, 0, 3.2))
    m.add(g, "E8D0FF", sphere(6, 4, 0.35), T(0, -0.4, 3.3))
    shards = ((-1.7, -0.6, 4.0, 40, 0.5, 1.9), (1.6, -0.4, 4.2, -30, 0.5, 1.7), (0, 0.9, 4.9, 10, 0.45, 1.6), (-1.5, 0.8, 2.3, 120, 0.45, 1.5),
              (1.4, 0.7, 2.2, -110, 0.45, 1.6), (0, -1.5, 2.6, 160, 0.4, 1.4), (-0.4, 1.7, 3.5, 75, 0.4, 1.4), (0.6, -1.3, 4.9, 25, 0.4, 1.3), (2.4, 0.2, 3.2, -80, 0.4, 1.2))
    for x, y, z, a, r, ln in shards:
        d = Vector((math.sin(math.radians(a)) * 0.6 + x * 0.3, y * 0.3, math.cos(math.radians(a)) * 0.8 + (z - 3.2) * 0.3)).normalized()
        base = v(x, y, z)
        m.add(g, steel, cyl(r, ln, 4, 0.02), between(base - d * ln * 0.5, base + d * ln * 0.5) @ S(1, 1, 1.0) @ Matrix.Identity(4)) if False else None
        rod(m, g, steel, base - d * ln * 0.45, base + d * ln * 0.55, r, 4, 0.02)
        rod(m, g, vio, base - d * ln * 0.45, base - d * ln * 0.2, r * 0.7, 4, r * 0.8)
    for a, b in (((0, 0, 3.2), (-1.7, -0.6, 4.0)), ((0, 0, 3.2), (1.6, -0.4, 4.2)), ((0, 0, 3.2), (1.4, 0.7, 2.2))):
        rod(m, g, vio, v(*a), v(*b), 0.05, 4)
    return m


def rodcharger():
    m = Model("RodCharger")
    g = m.group("rumpf", (0, 0, 2.0))
    gold, steel, dk, acid = "B89A3A", "A8B2BD", "3B3F46", "9CFF3C"
    for sx in (-1, 1):
        for sy in (-1.5, 1.6):
            m.add(g, dk, cyl(0.95, 0.8, 10, bevel=0.06), T(sx * 2.15, sy, 0.95) @ R(90, "Y"))
            m.add(g, steel, cyl(0.45, 0.9, 8), T(sx * 2.25, sy, 0.95) @ R(90, "Y"))
    m.add(g, gold, box(3.5, 4.6, 1.4, 0.3), T(0, 0.1, 1.8))
    m.add(g, "7A6320", box(3.0, 3.8, 0.4, 0.12), T(0, 0.3, 2.65))
    m.add(g, steel, box(4.3, 0.6, 3.2, 0.25), T(0, -2.65, 2.4) @ R(-8, "X"))
    m.add(g, "EDE8DA", box(3.9, 0.12, 0.25, 0.0), T(0, -3.0, 3.6) @ R(-8, "X"))
    for sx in (-1.4, 1.4):
        m.add(g, EYE, sphere(8, 5, 0.32), T(sx, -3.0, 2.8) @ S(1, 0.5, 1)) if False else None
    for i, x in enumerate((-1.2, 0.0, 1.2)):
        for y in (-0.5, 1.5):
            m.add(g, BRASS, cyl(0.42, 0.25, 8), T(x, y, 2.9))
            m.add(g, acid, cyl(0.3, 2.3, 8), T(x, y, 4.2))
            m.add(g, BRASS, cyl(0.38, 0.22, 8), T(x, y, 5.45))
            m.add(g, WHITE, sphere(6, 4, 0.1), T(x - 0.1, y - 0.2, 4.6)) if False else None
    for side in (-1, 1):
        eye(m, g, side * 1.0, -1.95, 2.15, 0.3, "FFF0A0")
        m.add(g, steel, torus(0.34, 0.07, 8, 4), T(side * 1.0, -1.85, 2.15) @ R(90, "X"))
    rod(m, g, "6E7681", v(1.8, 1.7, 2.4), v(1.8, 1.7, 3.6), 0.2, 6)
    m.add(g, "E8E8E8", sphere(8, 5, 0.4), T(1.8, 1.7, 3.8))
    return m


def fusionhopper():
    m = Model("FusionHopper")
    g = m.group("rumpf", (0, 0, 3.0))
    orange, gl = "F29A2E", "FF7A1A"
    for side in (-1, 1):
        spring(m, g, "6E7681", side * 0.85, 0, 0.15, 2.3, 0.42, 5)
        m.add(g, "6E7681", box(0.9, 1.3, 0.22, 0.06), T(side * 0.85, -0.2, 0.1))
    m.add(g, "5C6670", box(2.4, 1.6, 0.5, 0.15), T(0, 0, 2.55))
    m.add(g, orange, sphere(16, 10, 1.0), T(0, 0, 4.0) @ S(1.75, 1.75, 1.7))
    m.add(g, gl, sphere(12, 8, 1.0), T(0, 0, 4.0) @ S(1.05, 1.05, 1.05))
    m.add(g, WHITE, sphere(8, 5, 0.4), T(0, -0.35, 4.0))
    for tilt in (0, 90, 45):
        m.add(g, BRASS, torus(1.95, 0.1, 16, 4), T(0, 0, 4.0) @ R(tilt, "Y") @ R(90, "X"))
    for side in (-1, 1):
        eye(m, g, side * 0.65, -1.7, 4.4, 0.3, "FFF0A0")
        arm(m, g, "6E7681", v(side * 1.8, 0, 3.8), v(side * 2.5, -0.3, 3.0), v(side * 2.55, -0.6, 2.3), 0.14, 0.28, BRASS)
    rod(m, g, "6E7681", v(0, 0, 5.7), v(0, 0, 6.5), 0.07, 5)
    m.add(g, gl, sphere(6, 4, 0.2), T(0, 0, 6.6))
    return m



def blechflitzer():
    m = Model("Blechflitzer")
    g = m.group("rumpf", (0, 0, 1.0))
    gold, dk, pink = "F2C238", "B8862A", "FF9DB8"
    m.add(g, gold, sphere(16, 10, 1.0), T(0, 0.3, 2.0) @ S(1.6, 2.3, 1.4))
    m.add(g, dk, torus(1.55, 0.1, 14, 4), T(0, 0.3, 2.0) @ R(90, "X") @ S(1.0, 1.0, 1.0)) if False else None
    for y in (-0.4, 0.5, 1.3):
        m.add(g, dk, torus(1.45 - abs(y - 0.4) * 0.25, 0.08, 14, 4), T(0, y, 2.0) @ R(90, "X") @ S(1.0, 1.0, 0.95)) if False else None
    m.add(g, gold, sphere(14, 9, 1.0), T(0, -2.1, 2.3) @ S(1.15, 1.2, 1.05))
    m.add(g, dk, sphere(10, 6, 1.0), T(0, -3.15, 2.0) @ S(0.55, 0.9, 0.5))
    m.add(g, pink, sphere(8, 5, 0.3), T(0, -3.95, 2.1))
    for side in (-1, 1):
        eye(m, g, side * 0.55, -2.9, 2.85, 0.28, "FFFFFF")
        m.add(g, dk, cyl(1.0, 0.2, 12, bevel=0.02), T(side * 1.25, -1.4, 4.0) @ R(90, "Y") @ R(-15, "X"))
        m.add(g, pink, cyl(0.62, 0.24, 12, bevel=0.02), T(side * 1.3, -1.4, 4.0) @ R(90, "Y") @ R(-15, "X"))
        for k in (-0.2, 0.25):
            rod(m, g, "3B3F46", v(side * 0.45, -3.4, 2.0 + k), v(side * 1.9, -3.4, 2.0 + k * 2.2), 0.04, 4, 0.01)
        for z in (-1.0, 1.2):
            m.add(g, "3B3F46", cyl(0.65, 0.7, 10, bevel=0.04), T(side * 1.45, z * 0.9 + 0.4, 0.65) @ R(90, "Y"))
            m.add(g, "B8B8B8", cyl(0.28, 0.76, 8), T(side * 1.45, z * 0.9 + 0.4, 0.65) @ R(90, "Y"))
    tail = [v(0, 2.5, 1.8), v(0.5, 3.4, 1.4), v(-0.4, 4.2, 1.8), v(0.3, 4.9, 2.4), v(0.0, 5.3, 3.1)]
    m.add(g, pink, sweep(tail, (0.2, 0.17, 0.15, 0.13, 0.11), 6))
    rod(m, g, dk, v(0, 0.6, 3.3), v(0, 0.6, 4.3), 0.16, 6)
    m.add(g, "E8E8E8", torus(0.75, 0.1, 12, 4), T(0, 0.6, 4.6) @ R(90, "Y")) if False else None
    m.add(g, gold, box(0.18, 2.0, 0.7, 0.04), T(0, 0.6, 4.5) @ R(0, "Z"))
    m.add(g, gold, torus(0.55, 0.12, 12, 4), T(0, 0.6, 5.1) @ R(90, "Y")) if False else None
    m.add(g, dk, torus(0.5, 0.1, 10, 4), T(0, 1.65, 4.5) @ R(90, "Y"))
    m.add(g, dk, torus(0.5, 0.1, 10, 4), T(0, -0.45, 4.5) @ R(90, "Y"))
    return m


MODELS = {
    "SludgeCrawler": (sludgecrawler, 3.0), "AcidSpitter": (acidspitter, 6.0), "BogLurker": (boglurker, 4.2),
    "ToxicBloom": (toxicbloom, 7.6), "MudThief": (mudthief, 5.4),
    "FrostDrone": (frostdrone, 5.4), "IcicleTurret": (icicleturret, 6.8), "SkidBot": (skidbot, 5.6), "SnowGolem": (snowgolem, 9.6),
    "EmberImp": (emberimp, 6.0), "LavaSlug": (lavaslug, 5.6), "AnvilBrute": (anvilbrute, 9.8), "SparkSwarm": (sparkswarm, 6.0),
    "KiteDrone": (kitedrone, 6.4), "CloudSniper": (cloudsniper, 6.4), "BalloonBomber": (balloonbomber, 8.2), "WindWisp": (windwisp, 6.8),
    "AnglerBot": (anglerbot, 6.0), "JellyDrifter": (jellydrifter, 6.6), "CrabTank": (crabtank, 7.0), "EelSnapper": (eelsnapper, 5.0),
    "InkSpitter": (inkspitter, 6.4), "PearlThief": (pearlthief, 5.0),
    "GlitchBot": (glitchbot, 6.2), "LaserSentry": (lasersentry, 6.4), "MirrorDouble": (mirrordouble, 6.6), "CamoStalker": (camostalker, 4.2),
    "DroneMedic": (dronemedic, 5.6), "ScrapBandit": (scrapbandit, 6.2),
    "CoreGuard": (coreguard, 10.4), "PlasmaWisp": (plasmawisp, 6.4), "MeltdownBrute": (meltdownbrute, 8.8), "ShardSwarm": (shardswarm, 6.0),
    "RodCharger": (rodcharger, 5.8), "FusionHopper": (fusionhopper, 6.8),
    "Blechflitzer": (blechflitzer, 5.4),
}
ZONES = {
    "Sonderfall": ["Blechflitzer"],
    "AcidSwamp": ["SludgeCrawler", "AcidSpitter", "BogLurker", "ToxicBloom", "MudThief"],
    "IceFactory": ["FrostDrone", "IcicleTurret", "SkidBot", "SnowGolem"],
    "LavaForge": ["EmberImp", "LavaSlug", "AnvilBrute", "SparkSwarm"],
    "SkyArchipelago": ["KiteDrone", "CloudSniper", "BalloonBomber", "WindWisp"],
    "AbyssWreck": ["AnglerBot", "JellyDrifter", "CrabTank", "EelSnapper", "InkSpitter", "PearlThief"],
    "NeonRuins": ["GlitchBot", "LaserSentry", "MirrorDouble", "CamoStalker", "DroneMedic", "ScrapBandit"],
    "ReactorCore": ["CoreGuard", "PlasmaWisp", "MeltdownBrute", "ShardSwarm", "RodCharger", "FusionHopper"],
}

VIEWS = (("vorne", 0), ("links", 90), ("hinten", 180), ("dreiviertel", 35))


def fit(collection, height):
    """Auf Zielhoehe skalieren (Geometrie, nicht Objektmassstab) und Fuesse auf Z=0."""
    pts = [ob.matrix_world @ Vector(c) for ob in collection.objects for c in ob.bound_box]
    low = min(p.z for p in pts)
    top = max(p.z for p in pts) - low
    k = height / top
    for ob in collection.objects:
        ob.data.transform(Matrix.Diagonal((k, k, k, 1)))
        ob.location = Vector((ob.location.x * k, ob.location.y * k, (ob.location.z - low) * k))
    bpy.context.view_layer.update()
    return k


def tri_count(collection):
    return sum(sum(len(p.vertices) - 2 for p in ob.data.polygons) for ob in collection.objects)


def build_one(root, name):
    fn, height = MODELS[name]
    collection, tris_raw = fn().finish()
    k = fit(collection, height)
    tris = tri_count(collection)
    folder = os.path.join(root, "docs", "neubau-360", "modelle", "gegner", name)
    pts = [ob.matrix_world @ Vector(c) for ob in collection.objects for c in ob.bound_box]
    size = [max(p[i] for p in pts) - min(p[i] for p in pts) for i in range(3)]
    span = max(size[0], size[1], size[2]) * 1.15
    bbk.render(collection, folder, span, span, 560, VIEWS, 0.25)
    export = os.path.join(root, "assets", "blender", "bilderbuch")
    os.makedirs(export, exist_ok=True)
    for ob in bpy.context.view_layer.objects:
        ob.select_set(ob.name in collection.objects)
    bpy.ops.export_scene.fbx(filepath=os.path.join(export, name + ".fbx"), use_selection=True,
                             object_types={"MESH"}, apply_scale_options="FBX_SCALE_UNITS")
    print(name, "Dreiecke", tris, "Teile", len(collection.objects), "BxTxH", tuple(round(s, 2) for s in size))
    return tris


def build_zone(root, zone):
    return {n: build_one(root, n) for n in ZONES[zone]}


def build_all(root):
    return {z: build_zone(root, z) for z in ZONES}
