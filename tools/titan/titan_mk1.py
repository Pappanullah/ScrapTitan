"""MK-I Titan nach dem Vorschaubild.

Aufruf: blender --background --factory-startup --python titan_mk1.py -- <ausgabeordner> [--export]
Koordinaten im Skript sind Roblox-Koordinaten (Y oben, Vorderseite +Z), 1 Einheit = 1 Stud.
Jedes Modul passt zur Trefferbox aus TitanConfig, damit die Spielregeln gleich bleiben.
"""

import math
import sys

import bpy
from mathutils import Euler, Vector

ARGS = sys.argv[sys.argv.index("--") + 1 :]
OUT = ARGS[0]


def rgb(h):
    def lin(c):
        c /= 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

    return (lin(int(h[0:2], 16)), lin(int(h[2:4], 16)), lin(int(h[4:6], 16)), 1.0)


PALETTE = {
    "cream": rgb("EDE8DA"),
    "navy": rgb("4A5266"),
    "dark": rgb("2C303A"),
    "orange": rgb("FF8A1F"),
    "gold": rgb("E0A83C"),
    "glow": rgb("FFC83D"),
}
MATS = {}
HEAD_SCALE = 1.2


def mat(name):
    if name not in MATS:
        m = bpy.data.materials.new(name)
        m.diffuse_color = PALETTE[name]
        m.roughness = 0.45
        MATS[name] = m
    return MATS[name]


def to_b(v):
    return Vector((v[0], -v[2], v[1]))


MODULES = {}


def _finish(obj, module, color, bevel, segments):
    obj.data.materials.append(mat(color))
    if bevel > 0:
        mod = obj.modifiers.new("bevel", "BEVEL")
        mod.width = bevel
        mod.segments = segments
        mod.limit_method = "ANGLE"
    MODULES.setdefault(module, []).append(obj)
    return obj


def box(module, color, size, pos, rot=(0, 0, 0), bevel=0.3, top=(1.0, 1.0), seg=2):
    """size/pos in Roblox-Achsen (x, y, z); top verjuengt die Oberseite (x, z)."""
    sx, sy, sz = size
    hx, hy, hz = sx / 2, sy / 2, sz / 2
    tx, tz = top
    pts = []
    for y, fx, fz in ((-hy, 1.0, 1.0), (hy, tx, tz)):
        for x, z in ((-hx, -hz), (hx, -hz), (hx, hz), (-hx, hz)):
            pts.append(to_b((x * fx, y, z * fz)))
    faces = [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]
    me = bpy.data.meshes.new(module)
    me.from_pydata(pts, [], faces)
    me.update()
    import bmesh

    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(module, me)
    bpy.context.collection.objects.link(obj)
    obj.location = to_b(pos)
    # Drehung um Roblox-Achsen: x bleibt x, y -> Blender z, z -> Blender -y
    obj.rotation_euler = Euler((math.radians(rot[0]), -math.radians(rot[2]), math.radians(rot[1])))
    return _finish(obj, module, color, min(bevel, min(size) * 0.45), seg)


def cyl(module, color, radius, length, pos, axis="y", bevel=0.12, verts=18):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=length, location=to_b(pos))
    obj = bpy.context.active_object
    if axis == "x":
        obj.rotation_euler = Euler((0, math.radians(90), 0))
    elif axis == "z":
        obj.rotation_euler = Euler((math.radians(90), 0, 0))
    return _finish(obj, module, color, bevel, 2)


def ball(module, color, radius, pos):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=18, ring_count=10, radius=radius, location=to_b(pos))
    obj = bpy.context.active_object
    bpy.ops.object.shade_smooth()
    return _finish(obj, module, color, 0, 1)


def build():
    # Kopf: breiter Helm, dunkle Maske, zwei boese Augen, Antennen
    m = "Head"
    box(m, "cream", (5.6, 3.4, 5.0), (0, 17.6, 0.2), bevel=1.0, top=(0.8, 0.82), seg=3)
    box(m, "dark", (4.3, 1.9, 0.6), (0, 17.25, 2.75), bevel=0.35)
    for s in (-1, 1):
        box(m, "glow", (1.35, 0.55, 0.3), (1.05 * s, 17.3, 3.15), rot=(0, 0, 16 * s), bevel=0.12)
        box(m, "cream", (2.2, 0.55, 0.7), (1.1 * s, 18.15, 3.0), rot=(0, 0, 17 * s), bevel=0.2)
        box(m, "cream", (0.9, 2.4, 2.6), (3.0 * s, 17.1, 0.3), bevel=0.35)
        cyl(m, "orange", 0.6, 0.35, (3.55 * s, 17.1, 0.3), axis="x")
        cyl(m, "navy", 0.17, 2.6, (2.6 * s, 20.0, -0.6))
        ball(m, "orange", 0.34, (2.6 * s, 21.4, -0.6))
    box(m, "cream", (2.8, 1.3, 1.2), (0, 15.9, 2.55), bevel=0.35, top=(1.25, 1.0))
    for i in range(3):
        box(m, "dark", (0.25, 0.8, 0.2), (-0.55 + i * 0.55, 15.85, 3.2), bevel=0.05)

    # Brustgeruest (fest)
    m = "Chest"
    box(m, "navy", (12.0, 2.2, 6.0), (0, 13.6, -0.2), bevel=0.7)
    box(m, "cream", (7.0, 1.5, 6.4), (0, 14.45, -0.1), bevel=0.55, top=(0.85, 0.85))
    cyl(m, "dark", 1.5, 1.4, (0, 15.5, 0.0))
    box(m, "navy", (6.4, 7.6, 3.2), (0, 10.2, -1.6), bevel=0.9)
    for i in range(3):
        box(m, "dark", (5.0, 0.9, 4.4), (0, 7.3 + i * 0.95, 0.1), bevel=0.3)
    for s in (-1, 1):
        # Oberarme
        cyl(m, "dark", 1.1, 3.6, (8.3 * s, 12.0, 0.2), axis="x")
        cyl(m, "navy", 1.25, 4.0, (10.4 * s, 10.9, 0.6))
        ball(m, "dark", 1.45, (10.5 * s, 9.4, 0.8))

    for s, side in ((-1, "L"), (1, "R")):
        m = "RibPlate_F" + side
        box(m, "cream", (4.5, 4.6, 2.2), (4.0 * s, 10.3, 4.2), rot=(0, 12 * s, 5 * s), bevel=0.85, top=(1.08, 0.9), seg=3)
        box(m, "orange", (1.8, 0.45, 0.35), (4.3 * s, 11.6, 5.45), rot=(0, 12 * s, 5 * s), bevel=0.1)
        box(m, "navy", (3.4, 1.5, 1.6), (3.6 * s, 7.6, 4.0), rot=(0, 10 * s, 0), bevel=0.35)

        m = "ShoulderPod_" + side
        box(m, "cream", (5.4, 4.0, 5.4), (9.6 * s, 13.3, 0), rot=(0, 0, -9 * s), bevel=1.5, top=(0.78, 0.82), seg=3)
        box(m, "orange", (3.0, 1.1, 5.6), (10.4 * s, 14.9, 0), rot=(0, 0, -9 * s), bevel=0.4)
        box(m, "navy", (4.4, 0.9, 4.6), (9.3 * s, 11.2, 0), rot=(0, 0, -9 * s), bevel=0.25)
        cyl(m, "navy", 0.95, 4.6, (8.0 * s, 16.1, 0.6), axis="z")
        cyl(m, "dark", 1.15, 0.7, (8.0 * s, 16.1, 3.0), axis="z")
        cyl(m, "orange", 1.02, 0.5, (8.0 * s, 16.1, -1.2), axis="z")
        cyl(m, "cream", 0.6, 0.5, (12.45 * s, 13.0, 0), axis="x")

        m = "Forearm_" + side
        box(m, "cream", (3.8, 4.6, 3.8), (10.6 * s, 6.9, 1.2), bevel=1.0, top=(0.82, 0.85), seg=3)
        box(m, "navy", (3.2, 0.9, 3.3), (10.6 * s, 9.3, 1.1), bevel=0.3)
        box(m, "orange", (0.5, 2.2, 2.0), (12.45 * s, 7.0, 1.2), bevel=0.18)
        box(m, "dark", (2.9, 1.6, 2.9), (10.6 * s, 3.9, 1.4), bevel=0.55)
        for i in range(3):
            box(m, "navy", (0.75, 2.1, 0.9), (10.6 * s - 0.95 + i * 0.95, 2.35, 2.4), rot=(-14, 0, 0), bevel=0.25)
            box(m, "dark", (0.65, 0.9, 0.8), (10.6 * s - 0.95 + i * 0.95, 1.1, 2.3), rot=(28, 0, 0), bevel=0.2)

        m = "KneeCoil_" + side
        cyl(m, "orange", 1.85, 3.2, (6.0 * s, 4.0, -2.2), axis="x", bevel=0.35)
        for dx in (-1.0, 0.0, 1.0):
            cyl(m, "dark", 2.0, 0.3, (6.0 * s + dx, 4.0, -2.2), axis="x", bevel=0.05)

        m = "LegCore_" + side
        cyl(m, "navy", 1.35, 7.4, (6.0 * s, 4.6, 0))
        cyl(m, "dark", 1.7, 1.2, (6.0 * s, 6.4, 0), axis="x")
        box(m, "cream", (4.8, 1.7, 6.4), (6.2 * s, 0.85, 1.0), bevel=0.75, top=(0.85, 0.82), seg=3)
        box(m, "navy", (5.0, 0.55, 6.6), (6.2 * s, 0.28, 1.0), bevel=0.2)
        box(m, "orange", (2.6, 0.7, 0.5), (6.2 * s, 1.0, 4.05), bevel=0.18)

        m = "LegArmor_" + side
        box(m, "cream", (4.2, 4.2, 3.6), (6.0 * s, 3.9, 2.3), bevel=1.0, top=(0.85, 0.9), seg=3)
        box(m, "orange", (2.8, 1.8, 1.0), (6.0 * s, 6.2, 3.7), rot=(-10, 0, 0), bevel=0.45, top=(0.7, 1.0))
        box(m, "navy", (2.2, 0.4, 0.3), (6.0 * s, 3.2, 4.15), bevel=0.08)

        m = "FuelTank_B" + side
        cyl(m, "orange", 1.75, 4.6, (3.6 * s, 9.6, -5.0), bevel=0.55)
        cyl(m, "gold", 1.85, 0.45, (3.6 * s, 10.8, -5.0))
        cyl(m, "gold", 1.85, 0.45, (3.6 * s, 8.4, -5.0))
        cyl(m, "dark", 0.55, 0.8, (3.6 * s, 12.3, -5.0))

    m = "Pelvis"
    box(m, "navy", (13.0, 2.2, 5.6), (0, 6.2, -0.1), bevel=0.75)
    box(m, "cream", (4.4, 3.0, 2.0), (0, 5.6, 3.0), bevel=0.7, top=(1.3, 1.0))
    box(m, "orange", (2.2, 0.7, 0.4), (0, 6.2, 4.05), bevel=0.14)
    for s in (-1, 1):
        box(m, "cream", (3.0, 1.7, 1.4), (4.4 * s, 6.1, 2.9), rot=(0, 0, 8 * s), bevel=0.45)
        cyl(m, "dark", 1.6, 1.4, (6.6 * s, 6.2, 0), axis="x")

    m = "ChestHatch_F"
    cyl(m, "cream", 3.0, 1.1, (0, 10.6, 5.0), axis="z", bevel=0.35, verts=10)
    cyl(m, "gold", 2.05, 0.6, (0, 10.6, 5.6), axis="z")
    cyl(m, "dark", 1.55, 0.4, (0, 10.6, 5.9), axis="z")
    cyl(m, "glow", 1.15, 0.4, (0, 10.6, 6.1), axis="z")

    m = "VentModule_T"
    box(m, "navy", (6.0, 3.0, 3.6), (0, 14.7, -3.6), bevel=0.8)
    for i in range(3):
        box(m, "dark", (4.4, 0.4, 0.5), (0, 13.9 + i * 0.75, -5.45), bevel=0.1)
    for s in (-1, 1):
        cyl(m, "gold", 0.65, 2.0, (2.0 * s, 16.6, -3.8))


def preview(path, cam, look, lens):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    sh = scene.display.shading
    sh.light = "STUDIO"
    sh.color_type = "MATERIAL"
    sh.show_shadows = True
    sh.shadow_intensity = 0.35
    sh.show_cavity = True
    sh.cavity_type = "BOTH"
    sh.show_object_outline = True
    sh.object_outline_color = (0.04, 0.04, 0.07)
    sh.background_type = "VIEWPORT"
    sh.background_color = (0.03, 0.29, 0.62)
    scene.display.render_aa = "16"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.exposure = 0.55
    scene.render.resolution_x = 1280
    scene.render.resolution_y = 960
    scene.display.light_direction = (-0.35, 0.55, 0.75)
    data = bpy.data.cameras.new("cam")
    data.lens = lens
    ob = bpy.data.objects.new("cam", data)
    scene.collection.objects.link(ob)
    ob.location = to_b(cam)
    ob.rotation_euler = (to_b(look) - to_b(cam)).to_track_quat("-Z", "Y").to_euler()
    scene.camera = ob
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


bpy.ops.wm.read_factory_settings(use_empty=True)
build()
bpy.context.view_layer.update()
# Kopf groesser, damit das Gesicht auch vom Start aus lesbar ist
_pivot = to_b((0, 15.6, 0.2))
for _o in MODULES["Head"]:
    _o.location = _pivot + (_o.location - _pivot) * HEAD_SCALE
    _o.scale = (HEAD_SCALE, HEAD_SCALE, HEAD_SCALE)
bpy.context.view_layer.update()
preview(OUT + "/titan_vorne.png", (-17, 6, 50), (0, 10.3, 0), 52)
preview(OUT + "/titan_seite.png", (38, 17, 34), (0, 10.3, 0), 52)

if "--export" in ARGS:
    # Ein FBX pro Modul und Farbe: die Farbe setzt das Spiel, keine Textur noetig.
    tris = 0
    layout = []
    for module, objs in MODULES.items():
        bpy.ops.object.select_all(action="DESELECT")
        by_color = {}
        for o in objs:
            by_color.setdefault(o.data.materials[0].name, []).append(o)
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
            tris += len(res.data.loop_triangles)
            merged.append(res)
        bpy.ops.object.select_all(action="DESELECT")
        for o in merged:
            o.select_set(True)
        bpy.context.view_layer.update()
        pts = [o.matrix_world @ Vector(c) for o in merged for c in o.bound_box]
        lo = [min(p[i] for p in pts) for i in range(3)]
        hi = [max(p[i] for p in pts) for i in range(3)]
        # Blender (x, y, z) -> Roblox (x, z, -y)
        layout.append((module, ((lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2, -(lo[1] + hi[1]) / 2), (hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1])))
        bpy.ops.export_scene.fbx(filepath=OUT + "/TitanV2_" + module + ".fbx", use_selection=True, axis_forward="-Z", axis_up="Y")
    print("TRIANGLES", tris, "MODULES", len(MODULES))
    for name, c, s in layout:
        print("LAYOUT %s = { center = Vector3.new(%.3f, %.3f, %.3f), size = Vector3.new(%.3f, %.3f, %.3f) }," % ((name,) + c + s))
