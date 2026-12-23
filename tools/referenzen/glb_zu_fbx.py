#!/usr/bin/env python3
"""GLB aus Claude Design nach FBX (Reserveweg zum Studio-Direktimport).

Aufruf (Blender im Hintergrund, kein Addon-Update noetig):
  blender -b --python tools/referenzen/glb_zu_fbx.py -- <eingabe.glb> <ausgabe.fbx> [--id <Id>]

Was das Skript tut:
  1. liest die GLB (Teile mit extras: part, glow, colour)
  2. benennt jedes Teil nach dem Spielvertrag  <Id>__<teil>__<HEX>  (Hex aus extras.colour)
  3. merkt Leuchtteile als eigene Eigenschaft Glow (im FBX sichtbar als Teilname mit Glow-Hex)
  4. prueft Boden (Unterkante Y = 0) und Blick (-Z im Spiel) und meldet beides
  5. schreibt ein FBX nur mit Meshes (Vertexfarben bleiben), Einheiten wie die anderen FBX im Projekt
     (FBX_SCALE_UNITS, 1 Blender-Einheit = 1 Stud)

Mess-Ausgabe (stdout): Teile, Dreiecke, Box, Unterkante, Blickteil. Beweisstufe C: das Skript
misst im Blender, nicht im Studio. Wie Studio das FBX einliest (Skala, Blick), ist ungemessen.
"""
import math
import os
import sys

import bpy  # nur im Blender vorhanden
from mathutils import Vector


def argumente():
    a = sys.argv
    a = a[a.index("--") + 1:] if "--" in a else []
    if len(a) < 2:
        print("FEHLER: Aufruf: blender -b --python glb_zu_fbx.py -- ein.glb aus.fbx [--id Id]")
        sys.exit(2)
    eid = None
    if "--id" in a:
        eid = a[a.index("--id") + 1]
    return a[0], a[1], eid


def hexteil(ob):
    c = ob.get("colour") or ob.get("color")
    if isinstance(c, str) and c.startswith("#") and len(c) == 7:
        return c[1:].upper()
    return None


def main():
    glb, fbx, eid = argumente()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=glb)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        print("FEHLER: keine Meshes in", glb)
        sys.exit(3)
    eid = eid or os.path.splitext(os.path.basename(glb))[0]
    bpy.context.view_layer.update()
    tris = 0
    gesehen = set()
    for ob in meshes:
        teil = ob.get("part") or ob.name
        hx = hexteil(ob)
        neu = "%s__%s%s" % (eid, teil, "__" + hx if hx else "")
        i = 2
        while neu in gesehen:
            neu = "%s__%s_%d%s" % (eid, teil, i, "__" + hx if hx else "")
            i += 1
        gesehen.add(neu)
        ob.name = neu
        ob.data.name = neu
        if ob.get("glow"):
            ob["Glow"] = True
        tris += sum(len(p.vertices) - 2 for p in ob.data.polygons)
        # vom Elternknoten loesen, Welt-Lage behalten (das FBX hat keine Hilfsknoten)
        m = ob.matrix_world.copy()
        ob.parent = None
        ob.matrix_world = m
    for ob in bpy.context.scene.objects:
        if ob.type != "MESH":
            ob.select_set(False)
    bpy.context.view_layer.update()
    punkte = [ob.matrix_world @ Vector(c) for ob in meshes for c in ob.bound_box]
    mn = Vector((min(p.x for p in punkte), min(p.y for p in punkte), min(p.z for p in punkte)))
    mx = Vector((max(p.x for p in punkte), max(p.y for p in punkte), max(p.z for p in punkte)))
    # Blender: Z oben, GLB -Z (Spiel-Blick) liegt in Blender bei +Y
    blick = max(meshes, key=lambda o: (o.matrix_world.translation.y))
    print("MESSUNG teile=%d dreiecke=%d" % (len(meshes), tris))
    print("MESSUNG box_x=%.2f box_y_tiefe=%.2f box_z_hoehe=%.2f" % (mx.x - mn.x, mx.y - mn.y, mx.z - mn.z))
    print("MESSUNG unterkante_z=%.3f (Soll 0)" % mn.z)
    print("MESSUNG weitester_teil_nach_blick=%s" % blick.name)
    for ob in meshes:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.export_scene.fbx(
        filepath=fbx,
        use_selection=True,
        object_types={"MESH"},
        apply_scale_options="FBX_SCALE_UNITS",
        axis_forward="-Z",
        axis_up="Y",
        colors_type="SRGB",
        add_leaf_bones=False,
        bake_anim=False,
    )
    print("FERTIG", fbx, os.path.getsize(fbx), "Bytes")


if __name__ == "__main__":
    main()
