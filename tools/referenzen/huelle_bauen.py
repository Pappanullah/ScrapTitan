"""Baut aus Vorne- und Seitenumriss eine Huelle (Voxel-Schnitt) und faerbt sie mit den Referenzbildern.
Laeuft IN Blender:  ns = {}; exec(open(DIESE).read(), ns); ns["huelle"](ROOT, "Boss_GoldColossus", hoehe_studs)
"""
import os

import bpy
import numpy as np


def huelle(root, name, height_studs, render_dir=None):
    d = np.load(os.path.join(root, "docs", "referenzen", "huelle", name + ".npz"))
    F, S = d["front_mask"], d["side_mask"]
    Cf, Cs, Cb = d["front_rgb"], d["side_rgb"], d["back_rgb"]
    H = F.shape[0]
    wx, wy = F.shape[1], S.shape[1]
    occ = F[:, :, None] & S[:, None, :]            # z, x, y
    occ = occ.transpose(1, 2, 0)                    # x, y, z
    voxel = height_studs / H
    verts, faces, cols = [], [], []

    def srgb(c):
        c = np.array(c, float) / 255.0
        return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)

    def quad(corners, rgb):
        i = len(verts)
        verts.extend(corners)
        faces.append((i, i + 1, i + 2, i + 3))
        cols.append(srgb(rgb))

    pad = np.pad(occ, 1)
    for x, y, z in zip(*np.nonzero(occ)):
        x0, x1 = (x - wx / 2) * voxel, (x + 1 - wx / 2) * voxel
        y0, y1 = (y - wy / 2) * voxel, (y + 1 - wy / 2) * voxel
        z0, z1 = z * voxel, (z + 1) * voxel
        zz = H - 1 - z
        if not pad[x + 1, y, z + 1]:                # -Y (vorne)
            quad([(x0, y0, z0), (x0, y0, z1), (x1, y0, z1), (x1, y0, z0)][::-1], Cf[zz, x])
        if not pad[x + 1, y + 2, z + 1]:            # +Y (hinten)
            bx = min(Cb.shape[1] - 1, max(0, int((wx - 1 - x) * Cb.shape[1] / wx)))
            quad([(x0, y1, z0), (x0, y1, z1), (x1, y1, z1), (x1, y1, z0)], Cb[zz, bx])
        sy = min(Cs.shape[1] - 1, int(y * Cs.shape[1] / wy))
        if not pad[x, y + 1, z + 1]:                # -X
            quad([(x0, y0, z0), (x0, y1, z0), (x0, y1, z1), (x0, y0, z1)], Cs[zz, sy])
        if not pad[x + 2, y + 1, z + 1]:            # +X
            quad([(x1, y0, z0), (x1, y0, z1), (x1, y1, z1), (x1, y1, z0)], Cs[zz, sy])
        if not pad[x + 1, y + 1, z + 2]:            # oben
            quad([(x0, y0, z1), (x0, y1, z1), (x1, y1, z1), (x1, y0, z1)], Cf[zz, x])
        if not pad[x + 1, y + 1, z]:                # unten
            quad([(x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0)], Cf[zz, x])

    me = bpy.data.meshes.new(name + "_huelle")
    me.from_pydata(verts, [], faces)
    me.update()
    attr = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
    flat = np.repeat(np.array(cols), 4, axis=0)
    flat = np.concatenate([flat, np.ones((len(flat), 1))], axis=1)
    attr.data.foreach_set("color", flat.ravel())
    ob = bpy.data.objects.new(name + "_huelle", me)
    old = bpy.data.collections.get(name + "_huelle")
    if old:
        for o in list(old.objects):
            bpy.data.objects.remove(o, do_unlink=True)
        bpy.data.collections.remove(old)
    coll = bpy.data.collections.new(name + "_huelle")
    bpy.context.scene.collection.children.link(coll)
    coll.objects.link(ob)
    mat = bpy.data.materials.get("HuelleMat") or bpy.data.materials.new("HuelleMat")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    ca = nt.nodes.new("ShaderNodeAttribute")
    ca.attribute_name = "Col"
    nt.links.new(ca.outputs["Color"], em.inputs["Color"])
    nt.links.new(em.outputs[0], out.inputs[0])
    ob.data.materials.append(mat)
    return len(faces) * 2
