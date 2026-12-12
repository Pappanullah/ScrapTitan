"""Eigene Formen fuer MK-II bis MK-V (statt Kisten).

Aufruf: blender --background --factory-startup --python titan_extras.py -- <ausgabeordner> [--export]
Nutzt Koerper und Werkzeuge aus titan_mk1.py. Modulname = BreakGroup-Id aus TitanConfig,
Mitte = deren offset, damit Trefferboxen und Spielregeln gleich bleiben.
"""

import math
import os
import sys

import bpy
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
_source = open(os.path.join(HERE, "titan_mk1.py"), encoding="utf-8").read()
# nur die Definitionen uebernehmen, nicht den Lauf am Ende
exec(_source.split("bpy.ops.wm.read_factory_settings")[0])


def cone(module, color, r1, r2, length, pos, axis="y", verts=12, bevel=0.08):
    bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r1, radius2=r2, depth=length, location=to_b(pos))
    obj = bpy.context.active_object
    if axis == "-y":
        obj.rotation_euler = Euler((math.radians(180), 0, 0))
    elif axis == "z":
        obj.rotation_euler = Euler((math.radians(90), 0, 0))
    return _finish(obj, module, color, bevel, 1)


def ring(module, color, major, minor, pos, axis="z"):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, major_segments=28, minor_segments=8, location=to_b(pos))
    obj = bpy.context.active_object
    if axis == "z":
        obj.rotation_euler = Euler((math.radians(90), 0, 0))
    elif axis == "x":
        obj.rotation_euler = Euler((0, math.radians(90), 0))
    bpy.ops.object.shade_smooth()
    return _finish(obj, module, color, 0, 1)


def radial(count, radius, start=0.0):
    for i in range(count):
        a = math.radians(start + i * 360 / count)
        yield math.degrees(a), math.cos(a) * radius, math.sin(a) * radius


def mk2():
    # Fluegel: Zahnrad-Nabe mit fuenf Klingen-Federn
    for s, side in ((-1, "L"), (1, "R")):
        m = "GoldWing_" + side
        hub = (11.0 * s, 13.6, -3.2)
        cyl(m, "navy", 0.55, 5.0, (8.6 * s, 13.4, -3.2), axis="x")
        for i, (ang, length) in enumerate(((68, 6.6), (46, 7.2), (24, 6.6), (2, 5.6), (-20, 4.4))):
            a = math.radians(ang)
            cx = hub[0] + math.cos(a) * length * 0.55 * s
            cy = hub[1] + math.sin(a) * length * 0.55
            box(m, "orange" if i % 2 == 0 else "cream", (length, 1.25, 0.55), (cx, cy, -3.2 - i * 0.14), rot=(0, 0, ang * s), bevel=0.3)
            tip = length * 1.04
            ball(m, "glow", 0.32, (hub[0] + math.cos(a) * tip * s, hub[1] + math.sin(a) * tip, -3.2 - i * 0.14))
        cyl(m, "gold", 1.6, 1.0, hub, axis="z")
        for ang, dx, dy in radial(8, 1.65):
            box(m, "gold", (0.6, 0.6, 0.7), (hub[0] + dx, hub[1] + dy, hub[2]), rot=(0, 0, ang), bevel=0.1)
        cyl(m, "glow", 0.7, 1.2, hub, axis="z")

    # grosses Uhrwerk am Ruecken mit Zeigern
    m = "ClockGear_B"
    ring(m, "orange", 3.0, 0.55, (0, 11.5, -5.9))
    for ang, dx, dy in radial(12, 3.75):
        box(m, "gold", (1.0, 0.85, 0.9), (dx, 11.5 + dy, -5.9), rot=(0, 0, ang), bevel=0.15)
    cyl(m, "cream", 2.6, 0.5, (0, 11.5, -5.75), axis="z")
    box(m, "dark", (0.35, 2.3, 0.3), (0, 12.4, -6.1), bevel=0.08)
    box(m, "dark", (1.7, 0.35, 0.3), (0.7, 11.5, -6.1), bevel=0.08)
    ball(m, "glow", 0.55, (0, 11.5, -6.1))

    # Heiligenschein ueber dem Kopf
    m = "HaloCondenser"
    ring(m, "glow", 2.9, 0.34, (0, 23.4, 0), axis="y")
    ring(m, "gold", 2.2, 0.16, (0, 23.4, 0), axis="y")
    for ang, dx, dz in radial(6, 2.9):
        box(m, "orange", (0.55, 0.9, 0.55), (dx, 23.4, dz), rot=(0, -ang, 0), bevel=0.15)


def mk3():
    # Tiefsee: Bohrer, Druckkugeln, Leuchtturm, Bullaugen-Schild
    for s, side in ((-1, "L"), (1, "R")):
        m = "DrillPod_" + side
        cyl(m, "navy", 0.5, 2.2, (11.5 * s, 8.2, 3.4), axis="x")
        cyl(m, "cream", 1.9, 2.0, (12.5 * s, 7.4, 4), bevel=0.5)
        cyl(m, "orange", 2.05, 0.45, (12.5 * s, 7.0, 4))
        cone(m, "dark", 1.7, 0.1, 4.4, (12.5 * s, 4.2, 4), axis="-y")
        for i, r in enumerate((1.55, 1.15, 0.75, 0.4)):
            ring(m, "gold", r, 0.17, (12.5 * s, 5.9 - i * 0.95, 4), axis="y")

        m = "AbyssalDrum_" + side
        ball(m, "navy", 2.35, (8.6 * s, 17.2, -4))
        ring(m, "gold", 2.36, 0.24, (8.6 * s, 17.2, -4), axis="y")
        ring(m, "orange", 1.15, 0.3, (8.6 * s, 17.2, -1.75))
        cyl(m, "glow", 0.95, 0.5, (8.6 * s, 17.2, -1.8), axis="z")
        cyl(m, "dark", 0.55, 2.6, (8.6 * s, 14.6, -4))
        cyl(m, "orange", 0.5, 0.9, (8.6 * s, 19.8, -4))

    m = "CraneBeacon_T"
    cyl(m, "navy", 0.8, 3.4, (0, 21.0, -2.6))
    cyl(m, "gold", 1.7, 0.45, (0, 22.7, -2.6))
    ball(m, "glow", 1.35, (0, 24.0, -2.6))
    for ang, dx, dz in radial(4, 1.45, 45):
        box(m, "dark", (0.25, 2.6, 0.25), (dx, 24.0, -2.6 + dz), bevel=0.06)
    cone(m, "orange", 1.9, 0.15, 1.3, (0, 25.9, -2.6))
    for s in (-1, 1):
        box(m, "cream", (0.5, 3.4, 0.5), (1.9 * s, 21.9, -2.6), rot=(0, 0, -32 * s), bevel=0.12)
        ball(m, "glow", 0.4, (2.8 * s, 23.3, -2.6))

    m = "CoreShield_F"
    cyl(m, "navy", 2.7, 0.9, (0, 6.5, 6.6), axis="z", bevel=0.3, verts=6)
    ring(m, "gold", 1.75, 0.36, (0, 6.5, 7.1))
    cyl(m, "glow", 1.3, 0.4, (0, 6.5, 7.05), axis="z")
    box(m, "dark", (0.35, 2.7, 0.3), (0, 6.5, 7.35), bevel=0.08)
    box(m, "dark", (2.7, 0.35, 0.3), (0, 6.5, 7.35), bevel=0.08)
    for ang, dx, dy in radial(6, 2.3, 30):
        ball(m, "cream", 0.27, (dx, 6.5 + dy, 7.1))


def mk4():
    # Kampfmaschine: Kanonen, Kabelspulen, Rammpanzer, Hoernerkrone
    for s, side in ((-1, "L"), (1, "R")):
        m = "AbyssalFocus_" + side
        box(m, "navy", (3.6, 3.4, 3.2), (12.6 * s, 10.5, 2.0), bevel=0.7)
        cyl(m, "dark", 1.35, 3.8, (12.6 * s, 10.5, 5.0), axis="z")
        for i, r in enumerate((1.9, 1.65)):
            ring(m, "orange", r - 0.25, 0.28, (12.6 * s, 10.5, 4.2 + i * 1.8))
        ball(m, "glow", 1.0, (12.6 * s, 10.5, 6.9))
        cyl(m, "gold", 0.55, 2.6, (12.6 * s, 12.9, 2.0))

        m = "PlasmaConduit_" + side
        cyl(m, "dark", 0.85, 5.6, (8.6 * s, 17.4, -4.5))
        for i in range(4):
            ring(m, "glow" if i % 2 else "orange", 1.3, 0.34, (8.6 * s, 15.4 + i * 1.35, -4.5), axis="y")
        cone(m, "gold", 1.1, 0.25, 1.6, (8.6 * s, 20.9, -4.5))
        cyl(m, "navy", 0.6, 3.2, (7.0 * s, 15.2, -3.8), axis="x")

    m = "JuggernautChest_C"
    for s in (-1, 1):
        box(m, "navy", (4.6, 1.9, 1.4), (1.9 * s, 7.7, 6.8), rot=(0, 0, 24 * s), bevel=0.45)
        box(m, "orange", (3.6, 0.5, 0.5), (1.9 * s, 7.9, 7.6), rot=(0, 0, 24 * s), bevel=0.15)
        for i in range(2):
            cone(m, "cream", 0.55, 0.05, 1.7, ((1.5 + i * 1.8) * s, 6.4 + i * 0.8, 7.9), axis="z")
    cyl(m, "gold", 1.15, 0.9, (0, 7.0, 7.3), axis="z", verts=6)
    ball(m, "glow", 0.7, (0, 7.0, 7.8))

    m = "JuggernautCrown"
    box(m, "navy", (5.0, 1.3, 4.2), (0, 20.7, -1), bevel=0.45)
    cone(m, "orange", 0.85, 0.05, 4.4, (0, 23.5, -1))
    for s in (-1, 1):
        box(m, "cream", (0.95, 3.4, 0.95), (2.7 * s, 22.0, -1), rot=(0, 0, -34 * s), bevel=0.25, top=(0.5, 0.5))
        cone(m, "orange", 0.55, 0.05, 2.0, (4.1 * s, 23.9, -1))
        ball(m, "glow", 0.45, (1.6 * s, 21.6, 1.2))


def mk5():
    # Sonne: Reaktorkugeln, Sonnensegel, Strahlenschild, Strahlenkrone
    for s, side in ((-1, "L"), (1, "R")):
        m = "SolarReactor_" + side
        centre = (13.0 * s, 11.0, 3.5)
        ball(m, "glow", 1.55, centre)
        ring(m, "gold", 2.15, 0.26, centre, axis="y")
        ring(m, "orange", 2.15, 0.26, centre, axis="x")
        cyl(m, "navy", 0.9, 1.0, (13.0 * s, 13.5, 3.5))
        cyl(m, "navy", 0.9, 1.0, (13.0 * s, 8.5, 3.5))
        cyl(m, "dark", 0.45, 2.4, (11.6 * s, 11.0, 3.0), axis="x")

        m = "SolarWing_" + side
        cyl(m, "gold", 0.5, 6.4, (10.0 * s, 15.2, -3.8), axis="x")
        for i in range(3):
            x = (12.3 + i * 3.1) * s
            y = 16.0 + i * 1.3
            box(m, "gold", (3.0, 6.2 - i * 0.7, 0.5), (x, y, -3.5), rot=(0, 0, 14 * s), bevel=0.2)
            box(m, "navy", (2.3, 5.4 - i * 0.7, 0.3), (x, y, -3.18), rot=(0, 0, 14 * s), bevel=0.1)
            box(m, "glow", (0.18, 5.0 - i * 0.7, 0.2), (x, y, -3.0), rot=(0, 0, 14 * s), bevel=0.04)

    m = "SolarAegis_F"
    cyl(m, "gold", 2.45, 0.8, (0, 8.0, 7.0), axis="z", bevel=0.25)
    for ang, dx, dy in radial(10, 3.25):
        box(m, "orange", (1.7, 0.6, 0.45), (dx, 8.0 + dy, 6.9), rot=(0, 0, ang), bevel=0.2, top=(1.0, 1.0))
    ring(m, "cream", 1.65, 0.26, (0, 8.0, 7.5))
    ball(m, "glow", 1.05, (0, 8.0, 7.3))

    m = "HeliosCrown_T"
    ring(m, "gold", 3.1, 0.34, (0, 21.6, -1.4))
    for ang, dx, dy in radial(9, 4.1, -70):
        box(m, "glow" if int(ang) % 80 < 40 else "orange", (1.9, 0.5, 0.35), (dx, 21.6 + dy, -1.4), rot=(0, 0, ang), bevel=0.15)
    cyl(m, "navy", 0.7, 1.6, (0, 20.2, -1.0))


TIERS = {
    "MK2": (mk2, "46A5FF", "384A6C"),
    "MK3": (mk3, "5CD640", "1C3422"),
    "MK4": (mk4, "C34BFF", "221830"),
    "MK5": (mk5, "FFCE4E", "3A2C16"),
}


def mix(a, b, t):
    return "".join("%02X" % round(int(a[i : i + 2], 16) * (1 - t) + int(b[i : i + 2], 16) * t) for i in (0, 2, 4))


def set_palette(accent, frame):
    MATS.clear()
    PALETTE["cream"] = rgb(mix("D8CDB4", accent, 0.28))
    PALETTE["navy"] = rgb(mix(frame, "4A5266", 0.3))
    PALETTE["orange"] = rgb(accent)
    PALETTE["glow"] = rgb(accent)


def scale_head():
    bpy.context.view_layer.update()
    pivot = to_b((0, 15.6, 0.2))
    for o in MODULES["Head"]:
        o.location = pivot + (o.location - pivot) * HEAD_SCALE
        o.scale = (HEAD_SCALE, HEAD_SCALE, HEAD_SCALE)


def export_module(module, objs):
    by_color = {}
    for o in objs:
        by_color.setdefault(o.data.materials[0].name.split(".")[0], []).append(o)
    merged = []
    for color, group in by_color.items():
        bpy.ops.object.select_all(action="DESELECT")
        for o in group:
            o.select_set(True)
        bpy.context.view_layer.objects.active = group[0]
        bpy.ops.object.convert(target="MESH")
        if len(group) > 1:
            bpy.ops.object.join()
        res = bpy.context.view_layer.objects.active
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
        res.name = "TitanV2_" + module + "__" + color
        res.data.calc_loop_triangles()
        merged.append(res)
    bpy.ops.object.select_all(action="DESELECT")
    for o in merged:
        o.select_set(True)
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ Vector(c) for o in merged for c in o.bound_box]
    lo = [min(p[i] for p in pts) for i in range(3)]
    hi = [max(p[i] for p in pts) for i in range(3)]
    centre = ((lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2, -(lo[1] + hi[1]) / 2)
    size = (hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1])
    bpy.ops.export_scene.fbx(filepath=OUT + "/TitanV2_" + module + ".fbx", use_selection=True, axis_forward="-Z", axis_up="Y")
    tris = sum(len(o.data.loop_triangles) for o in merged)
    print("LAYOUT %s = { center = Vector3.new(%.3f, %.3f, %.3f), width = %.3f, tris = %d }," % ((module,) + centre + (size[0], tris)))


for tier, (make, accent, frame) in TIERS.items():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MODULES.clear()
    set_palette(accent, frame)
    build()
    base = set(MODULES)
    make()
    scale_head()
    bpy.context.view_layer.update()
    preview(OUT + "/" + tier + ".png", (-19, 9, 62), (0, 12.5, 0), 52)
    if "--export" in ARGS:
        for module, objs in list(MODULES.items()):
            if module not in base:
                export_module(module, objs)
