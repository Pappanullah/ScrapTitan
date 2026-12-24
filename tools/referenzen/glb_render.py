"""Blender-Hintergrundskript: rendert eine GLB aus vier Ansichten (Workbench, Vertexfarben) und als Silhouette.
    blender -b --python tools/referenzen/glb_render.py -- <glb> <ausgabeordner>
Blick der Modelle ist -Z: 'vorne' schaut von -Z auf das Modell. Ausgabe: vorne.png seite.png hinten.png schraeg.png sil_vorne.png sil_seite.png (transparenter Hintergrund)."""
import bpy, sys, math, os
from mathutils import Vector

glb, out = sys.argv[sys.argv.index("--") + 1:][:2]
os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
mn = Vector((1e9,) * 3); mx = Vector((-1e9,) * 3)
for o in meshes:
    for c in o.bound_box:
        w = o.matrix_world @ Vector(c)
        mn = Vector(map(min, mn, w)); mx = Vector(map(max, mx, w))
mitte = (mn + mx) / 2
groesse = max((mx - mn).x, (mx - mn).y, (mx - mn).z)
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.render.film_transparent = True
sc.render.resolution_x = sc.render.resolution_y = 768
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "VERTEX"
sc.display.shading.show_cavity = False
sc.view_settings.view_transform = "Standard"
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = groesse * 1.15
# Blender-Welt nach glTF-Import: Y up wird zu Z up, Modellblick -Z (glTF) wird +Y (Blender)? Wir messen: Blick = Richtung des Teils 'eye_L'
blick = None
for o in meshes:
    if "eye_L" in o.name:
        blick = o
def ansicht(name, az_grad, el_grad=12, ortho=True):
    d = groesse * 3
    a = math.radians(az_grad); e = math.radians(el_grad)
    # az 0 = von vorne (Vorderseite des Modells), +90 = von rechts
    vorn = frontrichtung
    rechts = Vector((vorn.y, -vorn.x, 0))
    pos = mitte + (vorn * math.cos(a) + rechts * math.sin(a)) * math.cos(e) * d + Vector((0, 0, math.sin(e) * d))
    cam.location = pos
    cam.rotation_euler = (mitte - pos).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(out, name + ".png")
    bpy.ops.render.render(write_still=True)
# Frontrichtung: von der Mitte zum Auge, in die Bodenebene projiziert; Fallback +Y... gemessen gegen glTF -Z
frontrichtung = Vector((0, 1, 0))
if blick is not None:
    ec = Vector((0, 0, 0))
    for c in blick.bound_box:
        ec += blick.matrix_world @ Vector(c)
    ec /= 8
    v = ec - mitte
    v.z = 0
    if v.length > 0.05:
        frontrichtung = v.normalized()
        # auf Hauptachse einrasten
        frontrichtung = Vector((round(frontrichtung.x), round(frontrichtung.y), 0)) if max(abs(frontrichtung.x), abs(frontrichtung.y)) > 0.7 else frontrichtung
        if frontrichtung.length == 0: frontrichtung = Vector((0, 1, 0))
        frontrichtung.normalize()
print("FRONT_BLENDER", tuple(round(x, 2) for x in frontrichtung), "MITTE", tuple(round(x, 2) for x in mitte))
for name, az in (("vorne", 0), ("seite", 90), ("hinten", 180)):
    ansicht(name, az)
ansicht("schraeg", 35, 22)
# Silhouette: flat schwarz
sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "SINGLE"; sc.display.shading.single_color = (0, 0, 0)
ansicht("sil_vorne", 0, 0); ansicht("sil_seite", 90, 0)
