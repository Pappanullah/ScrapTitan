"""Blender Python (bpy) generator for all 8 modular SCRAP TITAN Low-Poly assets.
Artstyle: Clean Low-Poly Diorama x Stylized Horror-Light (Bevel + Weighted Normal + 1-Texture Palette).

Usage (headless):
    blender --background --python generate_scrap_titan_assets.py
"""

import math
import os
import sys

import bmesh
import bpy

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
EXPORT_DIR = os.path.join(SCRIPT_DIR, "exports")
PALETTE_PATH = os.path.join(SCRIPT_DIR, "palette.png")
BLEND_PATH = os.path.join(SCRIPT_DIR, "ScrapTitan_Assets.blend")

if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

import generate_palette  # noqa: E402

# Palette cell indices (row 0 = top, col 0 = left)
SWATCH = {
    "ochre": (0, 0),
    "rust": (0, 1),
    "steel": (0, 2),
    "slate": (0, 3),
    "concrete": (1, 0),
    "charcoal": (1, 1),
    "sand": (1, 2),
    "olive": (1, 3),
    "copper": (2, 0),
    "hazard": (2, 1),
    "white_grey": (2, 2),
    "iron": (2, 3),
    "neon_cyan": (3, 0),
    "neon_red": (3, 1),
    "neon_abyssal": (3, 2),
    "neon_lime": (3, 3),
}


def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def ensure_palette_material() -> bpy.types.Material:
    if not os.path.exists(PALETTE_PATH):
        generate_palette.generate_palette(PALETTE_PATH)

    mat = bpy.data.materials.new(name="M_ScrapTitan_Palette")
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links

    bsdf = nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Roughness"].default_value = 0.65

    tex_node = nodes.new("ShaderNodeTexImage")
    tex_node.image = bpy.data.images.load(PALETTE_PATH, check_existing=True)
    tex_node.interpolation = "Closest"
    tex_node.location = (-300, 300)

    if bsdf:
        links.new(tex_node.outputs["Color"], bsdf.inputs["Base Color"])

    return mat


def _swatch_uv(swatch_name: str) -> tuple[float, float]:
    row, col = SWATCH[swatch_name]
    u = (col + 0.5) * 0.25
    v = 1.0 - (row + 0.5) * 0.25  # PNG top row -> UV v near 1.0
    return u, v


def _set_bm_uv(bm: bmesh.types.BMesh, uv_layer: bmesh.types.BMLayerItem, swatch_name: str) -> None:
    u, v = _swatch_uv(swatch_name)
    for face in bm.faces:
        for loop in face.loops:
            loop[uv_layer].uv = (u, v)


def _add_box(bm: bmesh.types.BMesh, uv_layer, size: tuple[float, float, float], offset: tuple[float, float, float], swatch: str, rot_euler=(0.0, 0.0, 0.0)) -> None:
    sub = bmesh.new()
    bmesh.ops.create_cube(sub, size=1.0)
    bmesh.ops.scale(sub, vec=size, verts=sub.verts)
    if any(abs(a) > 1e-5 for a in rot_euler):
        from mathutils import Euler
        bmesh.ops.rotate(sub, cent=(0, 0, 0), matrix=Euler(rot_euler, "XYZ").to_matrix(), verts=sub.verts)
    bmesh.ops.translate(sub, vec=offset, verts=sub.verts)
    sub_uv = sub.loops.layers.uv.verify()
    _set_bm_uv(sub, sub_uv, swatch)

    # Copy into target bm via temporary mesh
    tmp_mesh = bpy.data.meshes.new("_tmp")
    sub.to_mesh(tmp_mesh)
    sub.free()
    bm.from_mesh(tmp_mesh)
    bpy.data.meshes.remove(tmp_mesh)


def _add_cylinder(bm: bmesh.types.BMesh, segments: int, radius: float, depth: float, offset: tuple[float, float, float], swatch: str, rot_euler=(0.0, 0.0, 0.0)) -> None:
    sub = bmesh.new()
    bmesh.ops.create_cone(sub, cap_ends=True, cap_tris=False, segments=segments, radius1=radius, radius2=radius, depth=depth)
    if any(abs(a) > 1e-5 for a in rot_euler):
        from mathutils import Euler
        bmesh.ops.rotate(sub, cent=(0, 0, 0), matrix=Euler(rot_euler, "XYZ").to_matrix(), verts=sub.verts)
    bmesh.ops.translate(sub, vec=offset, verts=sub.verts)
    sub_uv = sub.loops.layers.uv.verify()
    _set_bm_uv(sub, sub_uv, swatch)

    tmp_mesh = bpy.data.meshes.new("_tmp")
    sub.to_mesh(tmp_mesh)
    sub.free()
    bm.from_mesh(tmp_mesh)
    bpy.data.meshes.remove(tmp_mesh)


def _finalize_object(name: str, bm: bmesh.types.BMesh, mat: bpy.types.Material, bevel_width: float = 0.03) -> bpy.types.Object:
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(mat)

    # Smooth shading (Blender 3.6 & 4.x compatible)
    for poly in obj.data.polygons:
        poly.use_smooth = True

    bevel = obj.modifiers.new(name="Bevel", type="BEVEL")
    bevel.width = bevel_width
    bevel.segments = 2
    bevel.limit_method = "ANGLE"
    bevel.angle_limit = math.radians(30)

    wn = obj.modifiers.new(name="WeightedNormal", type="WEIGHTED_NORMAL")
    wn.keep_sharp = True

    # Apply modifiers to verify exact final triangle count
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    obj.select_set(False)

    tri_count = sum(max(1, len(p.vertices) - 2) for p in obj.data.polygons)
    print(f"[ScrapTitan/Blender] {name}: {tri_count} tris")
    return obj


def build_titan_head_chest(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    # Brustkorb-Rückwand & Seiten (mit offener Kern-Kammer vorne)
    _add_box(bm, uv, (4.4, 3.6, 1.0), (0, 1.8, -1.2), "slate")
    _add_box(bm, uv, (1.0, 3.6, 2.8), (-1.7, 1.8, 0.2), "steel")
    _add_box(bm, uv, (1.0, 3.6, 2.8), (1.7, 1.8, 0.2), "steel")
    _add_box(bm, uv, (4.4, 0.8, 2.8), (0, 3.3, 0.2), "ochre")
    _add_box(bm, uv, (4.4, 0.7, 2.8), (0, 0.35, 0.2), "iron")
    # Kopf + Visier + 2 leuchtende Augen
    _add_box(bm, uv, (2.2, 1.9, 2.0), (0, 4.7, 0.1), "slate")
    _add_box(bm, uv, (2.4, 0.45, 0.6), (0, 5.4, 0.85), "hazard")
    _add_box(bm, uv, (0.45, 0.3, 0.25), (-0.55, 4.75, 1.05), "neon_red")
    _add_box(bm, uv, (0.45, 0.3, 0.25), (0.55, 4.75, 1.05), "neon_red")
    return _finalize_object("TitanHeadChest", bm, mat, bevel_width=0.04)


def build_scrap_plate(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (2.4, 0.35, 1.8), (0, 0.18, 0), "steel")
    _add_box(bm, uv, (2.0, 0.18, 0.25), (0, 0.40, 0.65), "rust")
    _add_box(bm, uv, (2.0, 0.18, 0.25), (0, 0.40, -0.65), "rust")
    _add_box(bm, uv, (0.35, 0.18, 1.0), (-0.8, 0.40, 0), "hazard")
    return _finalize_object("ScrapPlate", bm, mat, bevel_width=0.03)


def build_scrap_coil(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_cylinder(bm, 12, 0.65, 2.0, (0, 0.75, 0), "copper", (math.pi * 0.5, 0, 0))
    _add_cylinder(bm, 12, 0.82, 0.25, (0, 0.75, -0.9), "iron", (math.pi * 0.5, 0, 0))
    _add_cylinder(bm, 12, 0.82, 0.25, (0, 0.75, 0.9), "iron", (math.pi * 0.5, 0, 0))
    _add_cylinder(bm, 12, 0.72, 0.18, (0, 0.75, 0), "neon_cyan", (math.pi * 0.5, 0, 0))
    return _finalize_object("ScrapCoil", bm, mat, bevel_width=0.025)


def build_scrap_fuel_pod(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_cylinder(bm, 10, 0.68, 2.2, (0, 1.1, 0), "rust")
    _add_cylinder(bm, 10, 0.74, 0.22, (0, 0.35, 0), "charcoal")
    _add_cylinder(bm, 10, 0.74, 0.22, (0, 1.85, 0), "charcoal")
    _add_box(bm, uv, (0.3, 1.1, 0.3), (0, 1.1, 0.62), "neon_lime")
    return _finalize_object("ScrapFuelPod", bm, mat, bevel_width=0.025)


def build_core_standard(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_cylinder(bm, 8, 0.65, 1.2, (0, 0.8, 0), "neon_cyan")
    _add_box(bm, uv, (1.5, 0.2, 1.5), (0, 0.15, 0), "slate")
    _add_box(bm, uv, (1.5, 0.2, 1.5), (0, 1.45, 0), "slate")
    for sx in (-0.65, 0.65):
        for sz in (-0.65, 0.65):
            _add_box(bm, uv, (0.18, 1.2, 0.18), (sx, 0.8, sz), "steel")
    return _finalize_object("CoreStandard", bm, mat, bevel_width=0.02)


def build_core_abyssal(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (0.85, 1.4, 0.85), (0, 0.9, 0), "neon_abyssal", (0.3, 0.78, 0.2))
    _add_box(bm, uv, (1.6, 0.16, 1.6), (0, 0.9, 0), "charcoal", (0.45, 0.2, 0.35))
    _add_box(bm, uv, (1.6, 0.16, 1.6), (0, 0.9, 0), "neon_red", (-0.45, 0.6, -0.35))
    return _finalize_object("CoreAbyssal", bm, mat, bevel_width=0.02)


def build_player_dock_platform(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    # Haupt-Plattform + Rampe + Sockel-Säule + Warn-Mast
    _add_box(bm, uv, (8.0, 0.5, 8.0), (0, 0.25, 0), "concrete")
    _add_box(bm, uv, (8.2, 0.18, 0.4), (0, 0.55, 3.8), "hazard")
    _add_box(bm, uv, (1.4, 1.1, 1.4), (1.8, 1.05, -2.2), "iron")
    _add_box(bm, uv, (1.1, 0.15, 1.1), (1.8, 1.68, -2.2), "neon_cyan")
    _add_box(bm, uv, (0.35, 3.0, 0.35), (3.5, 2.0, 3.5), "charcoal")
    _add_box(bm, uv, (0.55, 0.45, 0.55), (3.5, 3.65, 3.5), "neon_red")
    return _finalize_object("PlayerDockPlatform", bm, mat, bevel_width=0.03)


def build_plasma_cutter_tool(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    # Griff, Gehäuse, Energiezelle, Plasma-Düse
    _add_box(bm, uv, (0.28, 0.75, 0.34), (0, 0.38, 0.35), "charcoal", (0.25, 0, 0))
    _add_box(bm, uv, (0.36, 0.45, 1.35), (0, 0.85, -0.05), "ochre")
    _add_cylinder(bm, 8, 0.14, 0.6, (0, 0.92, 0.15), "neon_cyan", (math.pi * 0.5, 0, 0))
    _add_box(bm, uv, (0.2, 0.22, 0.55), (0, 0.84, -0.95), "iron")
    _add_box(bm, uv, (0.12, 0.12, 0.25), (0, 0.84, -1.3), "neon_red")
    return _finalize_object("PlasmaCutterTool", bm, mat, bevel_width=0.015)


def build_titan_head_mk1(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (2.6, 1.9, 2.2), (0, 1.0, 0), "rust")
    _add_box(bm, uv, (2.8, 0.5, 0.7), (0, 1.8, 0.8), "hazard")
    _add_box(bm, uv, (0.5, 0.35, 0.3), (-0.65, 1.1, 1.15), "neon_red")
    _add_box(bm, uv, (0.5, 0.35, 0.3), (0.65, 1.1, 1.15), "neon_red")
    return _finalize_object("TitanHead_MK1_Krake", bm, mat, bevel_width=0.035)


def build_titan_head_mk2(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (2.2, 2.2, 2.0), (0, 1.1, 0), "ochre")
    _add_cylinder(bm, 12, 1.6, 0.25, (0, 2.4, -0.4), "hazard", (math.pi * 0.5, 0, 0))
    _add_box(bm, uv, (1.4, 0.35, 0.3), (0, 1.25, 1.05), "neon_cyan")
    return _finalize_object("TitanHead_MK2_Engel", bm, mat, bevel_width=0.03)


def build_titan_head_mk3(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_cylinder(bm, 10, 1.35, 2.2, (0, 1.2, 0), "charcoal")
    _add_box(bm, uv, (1.8, 0.45, 0.5), (0, 1.3, 1.15), "neon_abyssal")
    _add_box(bm, uv, (0.4, 1.2, 0.4), (0, 2.6, -0.2), "neon_lime")
    return _finalize_object("TitanHead_MK3_Abyssal", bm, mat, bevel_width=0.03)


def build_dock_crane_boom(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (1.0, 6.0, 1.0), (0, 3.0, 0), "ochre")
    _add_box(bm, uv, (0.8, 0.8, 5.5), (0, 5.8, -2.0), "hazard", (-0.25, 0, 0))
    _add_box(bm, uv, (0.35, 1.6, 0.35), (0, 4.6, -4.4), "iron")
    return _finalize_object("DockCraneBoom", bm, mat, bevel_width=0.025)


def build_zipline_pylon(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (1.4, 0.6, 1.4), (0, 0.3, 0), "concrete")
    _add_box(bm, uv, (0.7, 3.8, 0.7), (0, 2.2, 0), "hazard")
    _add_box(bm, uv, (1.2, 0.45, 0.8), (0, 4.2, 0), "iron")
    _add_box(bm, uv, (0.4, 0.4, 0.4), (0, 4.55, 0), "neon_cyan")
    return _finalize_object("ZiplinePylon", bm, mat, bevel_width=0.025)


def build_black_market_booth(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (4.2, 1.2, 2.2), (0, 0.6, 0), "slate")
    _add_box(bm, uv, (0.3, 2.8, 0.3), (-1.9, 2.0, -0.9), "iron")
    _add_box(bm, uv, (0.3, 2.8, 0.3), (1.9, 2.0, -0.9), "iron")
    _add_box(bm, uv, (4.6, 0.3, 2.8), (0, 3.3, 0), "rust", (0.18, 0, 0))
    _add_box(bm, uv, (2.6, 0.6, 0.2), (0, 3.8, 1.1), "neon_cyan")
    return _finalize_object("BlackMarketBooth", bm, mat, bevel_width=0.025)


def build_cutter_t1(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (0.25, 0.7, 0.3), (0, 0.35, 0.3), "charcoal", (0.2, 0, 0))
    _add_box(bm, uv, (0.34, 0.4, 1.1), (0, 0.8, -0.1), "rust")
    _add_cylinder(bm, 8, 0.16, 0.5, (0, 0.55, -0.2), "ochre")
    _add_box(bm, uv, (0.16, 0.16, 0.4), (0, 0.8, -0.8), "neon_red")
    return _finalize_object("Cutter_T1_RustTorch", bm, mat, bevel_width=0.015)


def build_cutter_t3(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (0.28, 0.75, 0.32), (0, 0.38, 0.35), "charcoal", (0.25, 0, 0))
    _add_box(bm, uv, (0.38, 0.44, 1.6), (0, 0.85, -0.25), "white_grey")
    _add_box(bm, uv, (0.44, 0.18, 0.8), (0, 0.92, -0.4), "hazard")
    _add_box(bm, uv, (0.14, 0.14, 0.6), (0, 0.85, -1.3), "neon_cyan")
    return _finalize_object("Cutter_T3_LaserLance", bm, mat, bevel_width=0.015)


def build_cutter_t5(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (0.3, 0.78, 0.34), (0, 0.38, 0.35), "charcoal", (0.25, 0, 0))
    _add_box(bm, uv, (0.42, 0.5, 1.7), (0, 0.86, -0.25), "slate")
    _add_box(bm, uv, (0.1, 0.24, 1.1), (-0.34, 0.86, -0.7), "neon_abyssal")
    _add_box(bm, uv, (0.1, 0.24, 1.1), (0.34, 0.86, -0.7), "neon_abyssal")
    _add_box(bm, uv, (0.22, 0.22, 0.35), (0, 0.86, -1.25), "neon_abyssal")
    return _finalize_object("Cutter_T5_AbyssalReaper", bm, mat, bevel_width=0.015)


def build_turret_stun_laser(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_cylinder(bm, 8, 0.9, 1.2, (0, 0.6, 0), "iron")
    _add_box(bm, uv, (1.1, 0.7, 1.2), (0, 1.45, 0), "slate")
    _add_box(bm, uv, (0.22, 0.22, 1.1), (-0.3, 1.5, -0.9), "neon_cyan")
    _add_box(bm, uv, (0.22, 0.22, 1.1), (0.3, 1.5, -0.9), "neon_cyan")
    return _finalize_object("Turret_StunLaser", bm, mat, bevel_width=0.025)


def build_turret_trip_laser(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (0.7, 0.3, 0.7), (0, 0.15, 0), "charcoal")
    _add_box(bm, uv, (0.35, 1.8, 0.35), (0, 1.1, 0), "hazard")
    _add_box(bm, uv, (0.45, 0.35, 0.45), (0, 1.9, 0.1), "neon_red")
    return _finalize_object("Turret_TripLaserPylon", bm, mat, bevel_width=0.02)


def build_smokestack_tower(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (3.2, 4.0, 3.2), (0, 2.0, 0), "concrete")
    _add_cylinder(bm, 10, 1.0, 8.0, (0, 8.0, 0), "slate")
    _add_cylinder(bm, 10, 1.15, 0.5, (0, 11.8, 0), "hazard")
    _add_box(bm, uv, (0.5, 0.5, 0.5), (0, 12.3, 0), "neon_red")
    return _finalize_object("SmokestackTower", bm, mat, bevel_width=0.03)


def build_industrial_fan(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (3.0, 3.0, 0.6), (0, 1.5, 0), "slate")
    _add_cylinder(bm, 12, 1.1, 0.3, (0, 1.5, 0.35), "charcoal", (math.pi * 0.5, 0, 0))
    _add_box(bm, uv, (2.2, 0.35, 0.15), (0, 1.5, 0.55), "ochre", (0, 0, 0.3))
    _add_box(bm, uv, (0.35, 2.2, 0.15), (0, 1.5, 0.55), "ochre", (0, 0, 0.3))
    return _finalize_object("IndustrialFan", bm, mat, bevel_width=0.025)


def build_scrap_crawler(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (1.2, 0.6, 1.4), (0, 0.7, 0), "slate")
    _add_box(bm, uv, (0.4, 0.35, 0.35), (0, 0.85, -0.75), "neon_red")
    for sx in (-0.8, 0.8):
        for sz in (-0.45, 0.45):
            _add_box(bm, uv, (0.2, 0.9, 0.2), (sx, 0.45, sz), "rust", (0, 0, 0.45 if sx < 0 else -0.45))
    return _finalize_object("ScrapCrawler", bm, mat, bevel_width=0.02)


def build_market_npc_bot(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (1.1, 1.3, 0.7), (0, 1.1, 0), "ochre")
    _add_box(bm, uv, (0.85, 0.75, 0.8), (0, 2.25, 0), "slate")
    _add_box(bm, uv, (0.65, 0.22, 0.15), (0, 2.3, 0.42), "neon_cyan")
    return _finalize_object("MarketNpcBot", bm, mat, bevel_width=0.025)


def build_acid_pipe_segment(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_cylinder(bm, 10, 0.45, 4.0, (0, 0.5, 0), "iron", (math.pi * 0.5, 0, 0))
    _add_cylinder(bm, 10, 0.52, 0.35, (0, 0.5, -1.7), "charcoal", (math.pi * 0.5, 0, 0))
    _add_cylinder(bm, 10, 0.52, 0.35, (0, 0.5, 1.7), "charcoal", (math.pi * 0.5, 0, 0))
    _add_cylinder(bm, 10, 0.48, 0.6, (0, 0.5, 0), "neon_lime", (math.pi * 0.5, 0, 0))
    return _finalize_object("AcidPipeSegment", bm, mat, bevel_width=0.02)


def build_dock_control_console(mat: bpy.types.Material) -> bpy.types.Object:
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    _add_box(bm, uv, (1.8, 1.1, 0.8), (0, 0.55, 0), "slate")
    _add_box(bm, uv, (1.6, 1.1, 0.22), (0, 1.65, -0.2), "charcoal", (-0.15, 0, 0))
    _add_box(bm, uv, (1.35, 0.85, 0.08), (0, 1.65, -0.07), "neon_cyan", (-0.15, 0, 0))
    return _finalize_object("DockControlConsole", bm, mat, bevel_width=0.02)


def export_fbx(obj: bpy.types.Object, filepath: str) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.fbx(
        filepath=filepath,
        use_selection=True,
        global_scale=0.01,
        apply_unit_scale=True,
        apply_scale_options="FBX_SCALE_ALL",
        bake_space_transform=True,
        use_mesh_modifiers=True,
        mesh_smooth_type="FACE",
        path_mode="COPY",
        embed_textures=False,
    )
    obj.select_set(False)


def main() -> None:
    clear_scene()
    os.makedirs(EXPORT_DIR, exist_ok=True)
    mat = ensure_palette_material()

    builders = [
        ("TitanHeadChest", build_titan_head_chest, (0, 0, 0)),
        ("ScrapPlate", build_scrap_plate, (8, 0, 0)),
        ("ScrapCoil", build_scrap_coil, (12, 0, 0)),
        ("ScrapFuelPod", build_scrap_fuel_pod, (16, 0, 0)),
        ("CoreStandard", build_core_standard, (20, 0, 0)),
        ("CoreAbyssal", build_core_abyssal, (24, 0, 0)),
        ("PlayerDockPlatform", build_player_dock_platform, (-12, 0, 0)),
        ("PlasmaCutterTool", build_plasma_cutter_tool, (28, 0, 0)),
        ("TitanHead_MK1_Krake", build_titan_head_mk1, (0, 8, 0)),
        ("TitanHead_MK2_Engel", build_titan_head_mk2, (6, 8, 0)),
        ("TitanHead_MK3_Abyssal", build_titan_head_mk3, (12, 8, 0)),
        ("DockCraneBoom", build_dock_crane_boom, (-12, 8, 0)),
        ("ZiplinePylon", build_zipline_pylon, (-18, 8, 0)),
        ("BlackMarketBooth", build_black_market_booth, (-24, 8, 0)),
        ("Cutter_T1_RustTorch", build_cutter_t1, (18, 8, 0)),
        ("Cutter_T3_LaserLance", build_cutter_t3, (22, 8, 0)),
        ("Cutter_T5_AbyssalReaper", build_cutter_t5, (26, 8, 0)),
        ("Turret_StunLaser", build_turret_stun_laser, (30, 8, 0)),
        ("Turret_TripLaserPylon", build_turret_trip_laser, (34, 8, 0)),
        ("SmokestackTower", build_smokestack_tower, (0, 18, 0)),
        ("IndustrialFan", build_industrial_fan, (8, 18, 0)),
        ("ScrapCrawler", build_scrap_crawler, (14, 18, 0)),
        ("MarketNpcBot", build_market_npc_bot, (18, 18, 0)),
        ("AcidPipeSegment", build_acid_pipe_segment, (24, 18, 0)),
        ("DockControlConsole", build_dock_control_console, (30, 18, 0)),
    ]

    for name, fn, loc in builders:
        obj = fn(mat)
        # Export centered at world origin, then move aside for .blend inspection
        export_fbx(obj, os.path.join(EXPORT_DIR, f"{name}.fbx"))
        obj.location = loc

    bpy.ops.wm.save_as_mainfile(filepath=BLEND_PATH)
    print(f"[ScrapTitan/Blender] Saved master .blend -> {BLEND_PATH}")
    print(f"[ScrapTitan/Blender] Exported {len(builders)} FBX assets -> {EXPORT_DIR}")


if __name__ == "__main__":
    main()
