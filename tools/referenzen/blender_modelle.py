"""Baut die abgenommenen Bilderbuch-Modelle in Blender (1 Einheit = 1 Stud, vorne = -Y, Fuesse auf Z=0).

Laeuft IN Blender:  exec(open(PFAD).read()); build_all(ROOT)
Arbeitet nur in der eigenen Szene "Bilderbuch"; andere Szenen bleiben unberuehrt.
Je beweglicher Gruppe und Farbe entsteht ein Mesh "<Modell>__<gruppe>__<farbe>"; die Farbe steht im Namen,
der Drehpunkt ist der Objekt-Ursprung.
"""

import math
import os

import bmesh
import bpy
from mathutils import Matrix, Vector

SCENE = "Bilderbuch"


def scene():
    sc = bpy.data.scenes.get(SCENE) or bpy.data.scenes.new(SCENE)
    bpy.context.window.scene = sc
    return sc


def rgb(hexcode):
    """sRGB-Hex nach linear, damit der Render die Farbe wirklich zeigt."""
    out = []
    for i in (0, 2, 4):
        c = int(hexcode[i:i + 2], 16) / 255
        out.append(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4)
    return (*out, 1.0)


GLOW = {"FFF0A0", "3CC8FF", "FFB3B8", "F7F0C0"}


def material(hexcode):
    name = "BB_" + hexcode
    mat = bpy.data.materials.get(name)
    if mat:
        return mat
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    node = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    node.inputs["Base Color"].default_value = rgb(hexcode)
    node.inputs["Roughness"].default_value = 0.45
    if hexcode in GLOW:
        node.inputs["Emission Color"].default_value = rgb(hexcode)
        node.inputs["Emission Strength"].default_value = 0.35
    return mat


class Model:
    def __init__(self, name):
        self.name = name
        self.meshes = {}  # (gruppe, farbe) -> bmesh
        self.pivots = {}

    def group(self, name, pivot):
        self.pivots[name] = Vector(pivot)
        return name

    def add(self, group, color, build, matrix=Matrix.Identity(4), smooth=True):
        temp = bmesh.new()
        build(temp)
        temp.transform(matrix)
        if matrix.determinant() < 0:
            bmesh.ops.reverse_faces(temp, faces=temp.faces[:])
        bmesh.ops.recalc_face_normals(temp, faces=temp.faces[:])
        for face in temp.faces:
            face.smooth = smooth
        holder = bpy.data.meshes.new("temp")
        temp.to_mesh(holder)
        temp.free()
        self.meshes.setdefault((group, color), bmesh.new()).from_mesh(holder)
        bpy.data.meshes.remove(holder)

    def finish(self, offset=(0, 0, 0)):
        sc = scene()
        old = bpy.data.collections.get(self.name)
        if old:
            for ob in list(old.objects):
                bpy.data.objects.remove(ob, do_unlink=True)
            bpy.data.collections.remove(old)
        coll = bpy.data.collections.new(self.name)
        sc.collection.children.link(coll)
        tris = 0
        for (group, color), bm in self.meshes.items():
            pivot = self.pivots.get(group, Vector((0, 0, 0)))
            bm.transform(Matrix.Translation(-pivot))
            me = bpy.data.meshes.new("%s__%s__%s" % (self.name, group, color))
            bm.to_mesh(me)
            me.materials.append(material(color))
            # harte Kanten bleiben hart, Rundungen weich
            me.set_sharp_from_angle(angle=math.radians(38))
            tris += sum(len(p.vertices) - 2 for p in me.polygons)
            ob = bpy.data.objects.new(me.name, me)
            ob.location = pivot + Vector(offset)
            coll.objects.link(ob)
            bm.free()
        self.meshes = {}
        return coll, tris


# ---------------------------------------------------------------- Bausteine
def T(*v):
    return Matrix.Translation(v)


def R(deg, axis):
    return Matrix.Rotation(math.radians(deg), 4, axis)


def S(x, y, z):
    return Matrix.Diagonal((x, y, z, 1))


DETAIL = 0.75


def fewer(count, least=6):
    return max(min(count, least), int(round(count * DETAIL)))


def sphere(segments=16, rings=10, radius=1.0):
    return lambda bm: bmesh.ops.create_uvsphere(bm, u_segments=fewer(segments), v_segments=fewer(rings, 4),
                                               radius=radius)


def cyl(radius, depth, segments=12, radius2=None, bevel=0.0):
    def build(bm):
        bmesh.ops.create_cone(bm, cap_ends=True, segments=fewer(segments, 8), radius1=radius,
                              radius2=radius if radius2 is None else radius2, depth=depth)
        if bevel:
            edges = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > 1.0]
            bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=1, affect="EDGES")
    return build


def box(x, y, z, bevel=0.05):
    def build(bm):
        bmesh.ops.create_cube(bm, size=1)
        bm.transform(S(x, y, z))
        if bevel:
            bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(bevel, min(x, y, z) * 0.45), segments=1,
                            affect="EDGES")
    return build


def torus(major, minor, seg=14, ring=6):
    seg, ring = fewer(seg, 10), fewer(ring, 4)

    def build(bm):
        rows = []
        for i in range(seg):
            a = 2 * math.pi * i / seg
            rows.append([bm.verts.new(((major + minor * math.cos(b)) * math.cos(a),
                                       (major + minor * math.cos(b)) * math.sin(a), minor * math.sin(b)))
                         for b in (2 * math.pi * j / ring for j in range(ring))])
        for i in range(seg):
            for j in range(ring):
                bm.faces.new((rows[i][j], rows[(i + 1) % seg][j], rows[(i + 1) % seg][(j + 1) % ring],
                              rows[i][(j + 1) % ring]))
    return build


def gear(inner, outer, height, teeth, bevel=0.02):
    """Zahnrad mit breiten, stumpfen Zaehnen, Achse = Z."""
    def build(bm):
        points = []
        for i in range(teeth):
            a = 2 * math.pi * i / teeth
            step = 2 * math.pi / teeth
            for frac, r in ((0.0, inner), (0.16, outer), (0.52, outer), (0.68, inner)):
                points.append((r * math.cos(a + frac * step), r * math.sin(a + frac * step)))
        extrude_xy(points, height, bevel)(bm)
    return build


def extrude_xy(points, height, bevel=0.0):
    def build(bm):
        bottom = [bm.verts.new((x, y, -height / 2)) for x, y in points]
        top = [bm.verts.new((x, y, height / 2)) for x, y in points]
        n = len(points)
        bm.faces.new(bottom[::-1])
        bm.faces.new(top)
        for i in range(n):
            bm.faces.new((bottom[i], bottom[(i + 1) % n], top[(i + 1) % n], top[i]))
        if bevel:
            edges = [e for e in bm.edges if abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6]
            bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=1, affect="EDGES")
    return build


def sweep(points, radii, sides):
    """Ein geschlossener Schlauch entlang der Punkte mit je eigenem Radius."""
    def build(bm):
        rings = []
        across = None
        for i, (point, radius) in enumerate(zip(points, radii)):
            tangent = (points[min(i + 1, len(points) - 1)] - points[max(i - 1, 0)]).normalized()
            if across is None:
                across = tangent.orthogonal().normalized()
            # Bezugsrahmen mitfuehren, damit sich die Ringe nicht gegeneinander verdrehen
            across = (across - tangent * across.dot(tangent)).normalized()
            normal = tangent.cross(across)
            rings.append([bm.verts.new(point + (across * math.cos(a) + normal * math.sin(a)) * radius)
                          for a in (2 * math.pi * j / sides for j in range(sides))])
        bm.faces.new(rings[0][::-1])
        bm.faces.new(rings[-1])
        for lower, upper in zip(rings, rings[1:]):
            for j in range(sides):
                bm.faces.new((lower[j], lower[(j + 1) % sides], upper[(j + 1) % sides], upper[j]))
    return build


def between(a, b):
    """Matrix, die einen Z-Zylinder der Laenge 1 von a nach b legt."""
    a, b = Vector(a), Vector(b)
    d = b - a
    rot = Vector((0, 0, 1)).rotation_difference(d.normalized()).to_matrix().to_4x4()
    return Matrix.Translation((a + b) / 2) @ rot @ S(1, 1, d.length)


def rod(model, group, color, a, b, radius, segments=8, radius2=None):
    model.add(group, color, cyl(radius, 1.0, segments, radius2), between(a, b))


def dome_part(y_min, y_max, z_min, segments=18, rings=12, tilt=0.0):
    """Stueck einer Einheitskugel zwischen zwei Y-Ebenen, unten abgeschnitten, geschlossen."""
    def build(bm):
        bmesh.ops.create_uvsphere(bm, u_segments=segments, v_segments=rings, radius=1)
        lean = Vector((0, math.cos(math.radians(tilt)), math.sin(math.radians(tilt))))
        for co, no in (((0, 0, z_min), Vector((0, 0, -1))), (lean * y_min, -lean), (lean * y_max, lean)):
            geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
            cut = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=co, plane_no=no, clear_outer=True)
            border = [e for e in cut["geom_cut"] if isinstance(e, bmesh.types.BMEdge) and e.is_boundary]
            if border:
                bmesh.ops.holes_fill(bm, edges=border)
    return build


NAVY, STEEL, ORANGE, BRASS, CREAM, BLACK, WHITE = "3A4358", "8FA0BD", "FF8A1F", "E2A030", "EDE8DA", "141824", "FFFFFF"


# ---------------------------------------------------------------- Sandflitzer
def sandskitter():
    m = Model("SandSkitter")
    body = m.group("rumpf", (0, 0.1, 1.6))
    shell = "F2B43C"
    base = T(0, 0.1, 1.72) @ S(1.4, 1.7, 1.53)
    # zwei ueberlappende Panzerplatten mit dunkler Fuge dazwischen
    m.add(body, shell, dome_part(-1.5, 0.08, -0.12, tilt=20), base)
    m.add(body, shell, dome_part(0.13, 0.55, -0.12, tilt=30), base @ S(1.035, 1.0, 1.03))
    m.add(body, shell, dome_part(0.6, 1.5, -0.12, tilt=30), base @ S(1.0, 1.0, 1.0))
    m.add(body, NAVY, dome_part(-0.95, 0.95, -0.1, 16, 8), base @ S(0.955, 0.985, 0.955))
    m.add(body, NAVY, sphere(14, 7), T(0, 0.1, 1.68) @ S(1.22, 1.55, 0.42))
    m.add(body, shell, sphere(16, 8), T(0, 0.15, 1.38) @ S(0.98, 1.3, 0.55))
    for side in (-1, 1):
        for y, z in ((-0.35, 2.55), (0.3, 2.3), (0.85, 2.7), (1.2, 2.15)):
            k = 1 - ((y - 0.1) / 1.7) ** 2 - ((z - 1.72) / 1.53) ** 2
            x = side * 1.42 * math.sqrt(max(k, 0.02))
            normal = Vector((x / 1.4 ** 2, (y - 0.1) / 1.7 ** 2, (z - 1.72) / 1.53 ** 2)).normalized()
            rot = Vector((0, 0, 1)).rotation_difference(normal).to_matrix().to_4x4()
            m.add(body, STEEL, cyl(0.17, 0.12, 8, bevel=0.025), T(x, y, z) @ rot, smooth=False)
            m.add(body, NAVY, box(0.2, 0.045, 0.03, 0.0), T(x, y, z) @ rot @ T(0, 0, 0.065) @ R(35, "Z"), smooth=False)
    # Augen: Messing-Ring, helle Kugel, Pupille, Glanzpunkt, freche Braue
    for side in (-1, 1):
        x = side * 0.52
        face = T(x, -1.47, 2.14) @ R(90, "X")
        m.add(body, shell, cyl(0.44, 0.34, 16, bevel=0.06), T(x, -1.36, 2.14) @ R(90, "X"))
        m.add(body, "BFE3F2", sphere(16, 8), face @ S(0.33, 0.33, 0.2))
        m.add(body, BLACK, sphere(10, 6), T(x - side * 0.04, -1.65, 2.11) @ S(0.17, 0.08, 0.17))
        m.add(body, WHITE, sphere(8, 5), T(x - side * 0.10, -1.72, 2.18) @ S(0.055, 0.03, 0.055))
        m.add(body, shell, box(0.84, 0.36, 0.22, 0.07), T(x, -1.62, 2.46) @ R(-side * 22, "Y"))
    # Fuehler
    for side, name in ((-1, "fuehler_l"), (1, "fuehler_r")):
        g = m.group(name, (side * 0.55, -0.55, 3.0))
        rod(m, g, STEEL, (side * 0.55, -0.55, 3.05), (side * 0.77, -0.62, 3.82), 0.06)
        m.add(g, STEEL, cyl(0.14, 0.1, 10, 0.09), T(side * 0.55, -0.55, 3.02))
        m.add(g, "FFE896", sphere(12, 8, 0.17), T(side * 0.78, -0.62, 3.9))
    # Aufzieh-Schluessel
    key = m.group("schluessel", (0, 1.15, 2.85))
    rod(m, key, BRASS, (0, 1.15, 2.85), (0, 1.5, 3.25), 0.13, 10)
    m.add(key, BRASS, cyl(0.2, 0.14, 12), between((0, 1.17, 2.87), (0, 1.27, 2.99)) @ S(1, 1, 7))
    for dz, dy in ((0.0, -0.27), (0.0, 0.27)):
        m.add(key, BRASS, torus(0.25, 0.095, 14, 6), T(0, 1.6 + dy, 3.42 + dz) @ R(90, "Y"))
    # Unterkiefer: Schaufel mit drei stumpfen Zaehnen
    jaw = m.group("kiefer", (0, -0.95, 1.6))
    outline = [(-1.02, 0.78), (-0.84, 0.0), (0.84, 0.0), (1.02, 0.78), (0.74, 0.78), (0.6, 0.48),
               (0.46, 0.48), (0.46, 0.88), (0.18, 0.88), (0.18, 0.48), (-0.18, 0.48), (-0.18, 0.88),
               (-0.46, 0.88), (-0.46, 0.48), (-0.6, 0.48), (-0.74, 0.78)]
    m.add(jaw, STEEL, extrude_xy(outline, 0.3, 0.05), T(0, -1.9, 0.78) @ R(72, "X"), smooth=False)
    # Seitenwange: Profil in der Y-Z-Ebene
    cheek = [(-0.9, 1.85), (-0.72, 1.55), (-0.98, 1.15), (-1.72, 0.74), (-2.05, 0.9), (-2.26, 1.5),
             (-2.08, 1.6), (-1.82, 1.2), (-1.1, 1.64)]
    for side in (-1, 1):
        to_yz = Matrix(((0, 0, 1, side * 0.99), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
        m.add(jaw, STEEL, extrude_xy(cheek, 0.2, 0.04), to_yz, smooth=False)
        m.add(jaw, NAVY, cyl(0.19, 0.14, 10, bevel=0.03), T(side * 1.12, -0.95, 1.6) @ R(90, "Y"))
        m.add(jaw, STEEL, sphere(8, 5, 0.07), T(side * 1.2, -0.95, 1.6))
    m.add(body, BLACK, box(1.7, 0.6, 0.65, 0.12), T(0, -1.3, 1.45))
    # vier Federbeine
    for side, front, name in ((-1, True, "bein_vl"), (1, True, "bein_vr"), (-1, False, "bein_hl"),
                              (1, False, "bein_hr")):
        hy = -0.5 if front else 1.15
        fy = -0.85 if front else 1.65
        hip = (side * 0.95, hy, 1.02)
        elbow = (side * 1.66, hy + (fy - hy) * 0.45, 1.55)
        ankle = (side * 1.92, fy, 1.02)
        g = m.group(name, hip)
        rod(m, g, NAVY, hip, elbow, 0.17, 10)
        for point, size in ((hip, 0.23), (elbow, 0.21)):
            m.add(g, NAVY, cyl(size, 0.26, 12, bevel=0.04), T(*point) @ R(90, "X"))
        rod(m, g, NAVY, elbow, ankle, 0.09, 8)
        lift = Vector((0, 0, 0.27))
        rod(m, g, NAVY, Vector(hip) + lift, Vector(elbow) + lift * 0.6, 0.075, 6)
        axis = (Vector(ankle) - Vector(elbow))
        rot = Vector((0, 0, 1)).rotation_difference(axis.normalized()).to_matrix().to_4x4()
        for i in range(3):
            at = Vector(elbow) + axis * (0.42 + i * 0.24)
            m.add(g, "FFE896", torus(0.17, 0.062, 12, 5), Matrix.Translation(at) @ rot)
        # Fuss: eine gebogene Kralle (Banane), aussen bauchig, unten spitz nach innen
        p0, p1, p2 = Vector(ankle), Vector((side * 2.42, fy - 0.03, 0.45)), Vector((side * 1.9, fy - 0.05, -0.2))
        curve = [p0 * (1 - t) ** 2 + p1 * 2 * t * (1 - t) + p2 * t * t for t in (i / 6 for i in range(7))]
        radii = (0.25, 0.31, 0.31, 0.27, 0.2, 0.12, 0.025)
        m.add(g, ORANGE, sweep(curve, radii, 10))
        m.add(g, STEEL, cyl(0.075, 0.07, 8), T(side * 2.2, fy - 0.03, 0.8) @ R(90, "Y"))
    return m


# ---------------------------------------------------------------- Zahni
def zahni():
    m = Model("Zahni")
    body = m.group("rumpf", (0, 0, 1.2))
    yellow, gold, pink = "FFC428", "E2A030", "FFB3B8"
    center = (0, 0, 1.27)
    rx, ry, rz = 0.80, 0.76, 1.0
    def plump(bm):
        bmesh.ops.create_uvsphere(bm, u_segments=20, v_segments=14, radius=1)
        for v in bm.verts:
            length = (abs(v.co.x) ** 2.35 + abs(v.co.y) ** 2.35 + abs(v.co.z) ** 2.35) ** (1 / 2.35)
            v.co /= length

    m.add(body, yellow, plump, T(*center) @ S(rx, ry, rz))

    def front(x, z, lift=0.0):
        k = 1 - abs(x / rx) ** 2.35 - abs((z - center[2]) / rz) ** 2.35
        return -ry * max(k, 0.02) ** (1 / 2.35) - lift

    m.add(body, gold, gear(0.87, 0.98, 0.2, 14, 0.03), T(0, 0, 1.13), smooth=False)
    top = m.group("schopf", (0, 0, 2.27))
    m.add(top, gold, gear(0.25, 0.33, 0.2, 8, 0.025), T(0, 0, 2.36), smooth=False)
    m.add(top, "A8741E", cyl(0.11, 0.21, 10), T(0, 0, 2.37))
    for side in (-1, 1):
        x, z = side * 0.36, 1.66
        y = front(x, z)
        turn = R(-side * 16, "Z")
        place = T(x, y, z) @ turn
        m.add(body, gold, torus(0.235, 0.055, 16, 6), place @ R(90, "X"))
        m.add(body, WHITE, sphere(14, 8), place @ S(0.23, 0.1, 0.23))
        m.add(body, BLACK, sphere(12, 8), place @ T(-side * 0.02, -0.08, 0) @ S(0.15, 0.06, 0.15))
        m.add(body, WHITE, sphere(8, 5), place @ T(-0.06, -0.15, 0.06) @ S(0.045, 0.025, 0.045))
        m.add(body, NAVY, box(0.3, 0.1, 0.09, 0.04), T(side * 0.38, front(side * 0.38, 2.02, 0.075), 2.02)
              @ turn @ R(side * 17, "Y"))
        cx, cz = side * 0.6, 1.38
        m.add(body, pink, sphere(12, 7), T(cx, front(cx, cz, 0.0), cz) @ R(-side * 45, "Z") @ S(0.11, 0.045, 0.1))
        m.add(body, gold, cyl(0.22, 0.14, 16, bevel=0.04), T(side * 0.79, 0.02, 1.62) @ R(90, "Y"))
    # Mund (Halbmond) mit genau einem Zahn
    mouth = [(0.22 * math.cos(math.radians(a)), 0.2 * math.sin(math.radians(a))) for a in range(180, 361, 20)]
    my = front(0, 1.34, 0.005)
    m.add(body, "5A1E1E", extrude_xy(mouth, 0.1), T(0, my, 1.42) @ R(90, "X"), smooth=False)
    m.add(body, WHITE, box(0.12, 0.06, 0.09, 0.02), T(0, my - 0.05, 1.375))
    # Bauchplatte mit Muenzschlitz
    m.add(body, "F08078", sphere(10, 6), T(0, my - 0.035, 1.27) @ S(0.11, 0.04, 0.05))
    # Nahtlinien wie in der Vorlage
    seam = "B9781C"

    def line(points):
        for a, b in zip(points, points[1:]):
            rod(m, body, seam, a, b, 0.014, 4)

    for angle in (-62, 62, 118, 242):
        ring = []
        for step in range(-60, 61, 15):
            z = center[2] + rz * step / 70
            k = max(1 - abs((z - center[2]) / rz) ** 2.35, 0.02) ** (1 / 2.35) * 1.004
            a = math.radians(angle)
            u, v = math.sin(a), -math.cos(a)
            norm = (abs(u) ** 2.35 + abs(v) ** 2.35) ** (1 / 2.35)
            ring.append((rx * u / norm * k, ry * v / norm * k, z))
        line(ring)
    for z in (0.72, 1.75):
        k = max(1 - abs((z - center[2]) / rz) ** 2.35, 0.02) ** (1 / 2.35) * 1.004
        ring = []
        for angle in range(65, 296, 23):
            a = math.radians(angle)
            u, v = math.sin(a), -math.cos(a)
            norm = (abs(u) ** 2.35 + abs(v) ** 2.35) ** (1 / 2.35)
            ring.append((rx * u / norm * k, ry * v / norm * k, z))
        line(ring)
    by = front(0, 0.66, -0.02)
    plate = T(0, by, 0.66) @ R(14, "X")
    m.add(body, CREAM, sphere(18, 8), plate @ S(0.36, 0.1, 0.27))
    m.add(body, BLACK, box(0.32, 0.06, 0.055, 0.02), plate @ T(0, -0.095, 0))
    for a in range(0, 360, 60):
        x, z = 0.27 * math.cos(math.radians(a)), 0.2 * math.sin(math.radians(a))
        m.add(body, STEEL, sphere(6, 4, 0.028), plate @ T(x, -0.075, z))
    # Deckel hinten
    m.add(body, gold, torus(0.26, 0.022, 18, 4), T(0, ry * 0.93, 1.64) @ R(78, "X"))
    for side in (-1, 1):
        m.add(body, STEEL, sphere(8, 5, 0.045), T(side * 0.17, ry * 0.96, 1.64))
        arm = m.group("arm_%s" % ("l" if side < 0 else "r"), (side * 0.72, 0, 0.98))
        m.add(arm, NAVY, torus(0.13, 0.045, 12, 5), T(side * 0.73, -0.02, 0.97) @ R(side * 62, "Y"))
        rod(m, arm, yellow, (side * 0.74, -0.02, 0.98), (side * 0.95, -0.05, 0.6), 0.17, 12, 0.14)
        m.add(arm, yellow, sphere(10, 6, 0.17), T(side * 0.75, -0.02, 0.97))
        m.add(arm, yellow, sphere(10, 7, 0.155), T(side * 0.96, -0.05, 0.56))
        foot = m.group("fuss_%s" % ("l" if side < 0 else "r"), (side * 0.36, 0, 0.42))
        rod(m, foot, yellow, (side * 0.36, 0, 0.42), (side * 0.37, -0.02, 0.14), 0.13, 12)
        m.add(foot, NAVY, torus(0.14, 0.04, 12, 5), T(side * 0.36, 0, 0.38))
        m.add(foot, NAVY, sphere(14, 8), T(side * 0.37, -0.08, 0.12) @ S(0.2, 0.27, 0.13))
    return m


# ---------------------------------------------------------------- Verkaufsstand
def verkaufsstand():
    """Masse direkt aus der Vorlage: px/py = Bildpunkte der Vorderansicht, 653 px = 12 Studs."""
    m = Model("GEB_verkaufsstand")
    k = 12 / 653
    X = lambda px: (px - 352) * k
    Z = lambda py: (1048 - py) * k
    wood, dark, green, iron, belt = "CE8E4E", "9C6532", "35C94A", "4A556E", "2C3244"
    frame = m.group("stand", (0, 0, 0))

    def block(group, color, x0, x1, y0, y1, z0, z1, bevel=0.07):
        m.add(group, color, box(x1 - x0, y1 - y0, z1 - z0, bevel),
              T((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), smooth=False)

    def bolt(x, y, z, face, size=0.17):
        turn = R(90, "X") if face == "y" else R(90, "Y")
        m.add(frame, STEEL, cyl(size, 0.1, 8, bevel=0.02), T(x, y, z) @ turn, smooth=False)
        m.add(frame, iron, box(0.2, 0.04, 0.03, 0), T(x, y, z) @ turn @ T(0, 0, 0.055) @ R(40, "Z"))

    # vier Pfosten mit Eisenschuhen
    for px in (149, 555):
        x = X(px)
        for y in (-2.3, 2.3):
            block(frame, wood, x - 0.38, x + 0.38, y - 0.38, y + 0.38, 0.1, Z(660))
            for z0, z1 in ((0.0, Z(972)), (Z(726), Z(668))):
                block(frame, iron, x - 0.5, x + 0.5, y - 0.5, y + 0.5, z0, z1, 0.1)
                face = y + (0.53 if y > 0 else -0.53)
                bolt(x, face, (z0 + z1) / 2, "y")
                bolt(x + (0.53 if x > 0 else -0.53), y, (z0 + z1) / 2, "x")
    # Theke
    block(frame, wood, X(172), X(530), -2.25, -0.4, Z(1022), Z(905))
    for px in range(205, 530, 37):
        block(frame, dark, X(px) - 0.03, X(px) + 0.03, -2.29, -2.24, Z(1018), Z(912), 0)
    block(frame, STEEL, X(165), X(538), -2.6, -0.2, Z(910), Z(872), 0.1)
    block(frame, STEEL, X(172), X(532), -2.32, -2.0, Z(1046), Z(1022))
    for y in (-2.3, 2.3):
        block(frame, STEEL, X(172), X(532), y - 0.12, y + 0.12, 0.0, 0.3)
    # Rueckwand: unten Holz, oben Bretter
    block(frame, wood, X(172), X(530), 2.05, 2.4, 0.25, Z(905))
    block(frame, STEEL, X(172), X(530), 2.0, 2.55, Z(908), Z(885))
    block(frame, CREAM, X(172), X(530), 2.1, 2.35, Z(885), Z(660))
    for py in (715, 757, 800, 842):
        block(frame, "C9C0AA", X(174), X(528), 2.34, 2.37, Z(py) - 0.025, Z(py) + 0.025, 0)
        block(frame, "C9C0AA", X(174), X(528), 2.08, 2.11, Z(py) - 0.025, Z(py) + 0.025, 0)
    for px in (190, 515):
        for py in (700, 740, 782, 822, 865):
            for y, turn in ((2.38, -90), (2.08, 90)):
                m.add(frame, STEEL, sphere(6, 4, 0.08), T(X(px), y, Z(py)))
    for px in range(205, 530, 37):
        block(frame, dark, X(px) - 0.03, X(px) + 0.03, 2.39, 2.43, 0.35, Z(912), 0)
    for y, radius, py, px in ((2.02, 1.2, 757, 355), (2.45, 1.45, 777, 352)):
        place = T(X(px), y, Z(py)) @ R(90, "X")
        m.add(frame, "E2A030", gear(radius * 0.76, radius, 0.22, 8, 0.04), place, smooth=False)
        m.add(frame, "F0BC48", torus(radius * 0.36, 0.11, 16, 6), place @ T(0, 0, 0.09 if y > 2.2 else 0.09))
        m.add(frame, "F0BC48", torus(radius * 0.36, 0.11, 16, 6), place @ T(0, 0, -0.09))
        m.add(frame, iron, cyl(radius * 0.26, 0.26, 12), place)
    # Schacht fuer das Band
    block(frame, STEEL, X(272), X(428), -2.45, -2.2, Z(1022), Z(922), 0.08)
    block(frame, belt, X(292), X(408), -2.5, -2.4, Z(1008), Z(938), 0.02)
    for px in (283, 417):
        for py in (933, 1008):
            m.add(frame, iron, sphere(6, 4, 0.07), T(X(px), -2.47, Z(py)))
    # Foerderband
    run = m.group("band", (0, -4.1, 1.45))
    block(run, belt, X(300), X(403), -5.7, -2.45, 1.15, 1.62, 0.2)
    for i in range(8):
        y = -5.45 + i * 0.4
        block(run, "454E66", X(304), X(399), y, y + 0.09, 1.6, 1.66, 0.02)
    for side in (X(292), X(411)):
        block(run, "E2A030", side - 0.11, side + 0.11, -5.75, -2.45, 1.52, 1.74, 0.08)
        block(run, iron, side - 0.08, side + 0.08, -5.6, -2.45, 1.1, 1.5, 0.05)
        for y in (-5.35, -4.0, -2.75):
            m.add(run, "E2A030", sphere(8, 5, 0.11), T(side + (0.09 if side > 0 else -0.09), y, 1.32))
        for y in (-5.3, -2.9):
            block(frame, STEEL, side - 0.14, side + 0.14, y - 0.17, y + 0.17, 0.12, 1.2, 0.05)
            block(frame, STEEL, side - 0.22, side + 0.22, y - 0.28, y + 0.28, 0.0, 0.16, 0.04)
    # Waage mit Zeiger
    dial_x, dial_y, dial_z = X(250), -1.45, Z(797)
    block(frame, "E2A030", X(202), X(300), dial_y - 0.5, dial_y + 0.5, Z(872), Z(858), 0.06)
    block(frame, "E2A030", X(232), X(268), dial_y - 0.3, dial_y + 0.3, Z(862), Z(840), 0.05)
    face = T(dial_x, dial_y, dial_z) @ R(90, "X")
    m.add(frame, "E2A030", cyl(1.04, 0.62, 24, bevel=0.1), face)
    m.add(frame, CREAM, cyl(0.8, 0.66, 24), face)
    for a in range(0, 360, 45):
        place = T(dial_x, dial_y - 0.34, dial_z) @ R(a, "Y")
        m.add(frame, iron, box(0.05, 0.03, 0.14, 0), place @ T(0, 0, 0.63))
    needle = m.group("zeiger", (dial_x, dial_y - 0.37, dial_z))
    rod(m, needle, BLACK, (dial_x, dial_y - 0.37, dial_z), (dial_x + 0.45, dial_y - 0.37, dial_z + 0.4), 0.05, 6, 0.02)
    m.add(needle, iron, sphere(10, 6, 0.13), T(dial_x, dial_y - 0.37, dial_z))
    # Kasse mit Muenzen
    block(frame, STEEL, X(402), X(512), -2.0, -0.8, Z(884), Z(843), 0.08)
    block(frame, "6B7A99", X(402), X(512), -0.95, -0.75, Z(850), Z(795), 0.07)
    block(frame, "E2A030", X(445), X(470), -2.08, -1.98, Z(868), Z(860), 0.02)
    for i, (px, py, y) in enumerate(((425, 838, -1.6), (450, 832, -1.45), (478, 838, -1.6), (497, 834, -1.3),
                                     (437, 828, -1.15), (466, 825, -1.2), (490, 842, -1.75))):
        m.add(frame, "F0BC48", cyl(0.25, 0.12, 12, bevel=0.03), T(X(px), y, Z(py)) @ R(18 - i * 6, "X"))
    # Kisten
    def crate(x0, x1, y0, y1, z0, z1):
        block(frame, wood, x0, x1, y0, y1, z0, z1, 0.06)
        for x in (x0, x1):
            for y in (y0, y1):
                for z in (z0, z1):
                    block(frame, STEEL, x - 0.17, x + 0.17, y - 0.17, y + 0.17,
                          max(z - 0.17, z0 - 0.02), min(z + 0.17, z1 + 0.02), 0.04)
        mid = (z0 + z1) / 2
        for x in (x0 - 0.02, x1 + 0.02):
            length = math.hypot(y1 - y0, z1 - z0) - 0.5
            angle = math.degrees(math.atan2(z1 - z0, y1 - y0))
            m.add(frame, dark, box(0.08, length, 0.24, 0.02), T(x, (y0 + y1) / 2, mid) @ R(angle, "X"))
        for y in (y0 - 0.02, y1 + 0.02):
            length = math.hypot(x1 - x0, z1 - z0) - 0.5
            angle = math.degrees(math.atan2(z1 - z0, x1 - x0))
            m.add(frame, dark, box(length, 0.08, 0.24, 0.02), T((x0 + x1) / 2, y, mid) @ R(-angle, "Y"))

    crate(X(568), X(666), -1.3, 2.05, 0.0, Z(940))
    crate(X(575), X(660), -0.05, 1.65, Z(940), Z(845))
    # Dach: gewoelbt, neun Streifen, Bogenkante
    profile = [(-3.35, 632), (-2.7, 598), (-1.6, 565), (0, 540), (1.6, 565), (2.7, 598), (3.35, 632)]
    outline = [(y, Z(py)) for y, py in profile] + [(y, Z(py) - 0.3) for y, py in reversed(profile)]
    edge = Matrix(((0, 0, 1, 0), (1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)))
    left, right = X(101), X(600)
    stripe = (right - left) / 9
    for i in range(9):
        color = green if i % 2 == 0 else CREAM
        x = left + stripe * (i + 0.5)
        m.add(frame, color, extrude_xy(outline, stripe - 0.015, 0.0), T(x, 0, 0) @ edge, smooth=False)
        r = stripe / 2
        flap = [(-r, 0.42), (-r, 0.0)] + [(r * math.cos(math.radians(a)), r * math.sin(math.radians(a)) * 0.8)
                                           for a in range(200, 341, 20)] + [(r, 0.0), (r, 0.42)]
        for y in (-3.33, 3.33):
            m.add(frame, color, extrude_xy(flap, 0.2, 0.0), T(x, y, Z(650)) @ R(90, "X"), smooth=False)
    # Giebel mit Streifen
    def roof_z(y):
        for (a, za), (b, zb) in zip(profile, profile[1:]):
            if a <= y <= b:
                return Z(za + (zb - za) * (y - a) / (b - a)) - 0.2
        return Z(632)

    for side in (X(146), X(558)):
        for i in range(7):
            y0 = -2.8 + i * 0.8
            tri = [(y0, Z(645)), (y0 + 0.8, Z(645)), (y0 + 0.8, roof_z(y0 + 0.8)), (y0, roof_z(y0))]
            m.add(frame, green if i % 2 == 0 else CREAM, extrude_xy(tri, 0.16, 0), T(side, 0, 0) @ edge,
                  smooth=False)
        block(frame, wood, side - 0.24, side + 0.24, -2.9, 2.9, Z(668), Z(638), 0.05)
        for y in (-1.9, 1.9):
            rod(m, frame, wood, (side, y - (0.5 if y < 0 else -0.5), Z(668)), (side, y * 0.55, Z(668) - 0.0), 0.14, 6)
            rod(m, frame, wood, (side, y * 1.2, Z(735)), (side, y * 0.7, Z(668)), 0.15, 6)
    # Firstbalken und Muenze
    block(frame, wood, X(182), X(520), -0.28, 0.28, Z(542), Z(511), 0.06)
    for px in (156, 544):
        block(frame, STEEL, X(px) - 0.48, X(px) + 0.48, -0.5, 0.5, Z(546), Z(504), 0.1)
        bolt(X(px), -0.53, Z(525), "y")
        bolt(X(px), 0.53, Z(525), "y")
    coin = m.group("muenze", (X(350), 0, Z(472)))
    flat = T(X(350), 0, Z(472)) @ R(90, "X")
    m.add(coin, "F0BC48", cyl(1.45, 0.56, 28, bevel=0.12), flat)
    m.add(coin, "E2A030", cyl(1.05, 0.62, 28), flat)
    for side in (-0.31, 0.31):
        m.add(coin, "F7CF6A", torus(1.08, 0.09, 24, 5), flat @ T(0, 0, side))
    return m


# ---------------------------------------------------------------- Rendern
VIEWS = (("vorne", 0), ("links", 90), ("hinten", 180), ("dreiviertel", 35))


def render(collection, folder, width=2.6, height=1.9, size=680, views=VIEWS, lift=0.22):
    """Vier orthografische Ansichten wie auf dem Referenzblatt. width/height = Ausschnitt in Studs."""
    sc = scene()
    for child in sc.collection.children:
        child.hide_render = child.name != collection.name
    cam_data = bpy.data.cameras.get("BB_cam") or bpy.data.cameras.new("BB_cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = max(width, height)
    cam = bpy.data.objects.get("BB_cam") or bpy.data.objects.new("BB_cam", cam_data)
    if cam.name not in sc.collection.objects:
        sc.collection.objects.link(cam)
    sc.camera = cam
    for name, energy, rot in (("BB_key", 1.9, (48, 0, -38)), ("BB_fill", 0.75, (62, 0, 55)),
                              ("BB_rim", 0.6, (55, 0, 180))):
        light = bpy.data.lights.get(name) or bpy.data.lights.new(name, "SUN")
        light.energy = energy
        light.angle = math.radians(40)
        ob = bpy.data.objects.get(name) or bpy.data.objects.new(name, light)
        if ob.name not in sc.collection.objects:
            sc.collection.objects.link(ob)
        ob.rotation_euler = [math.radians(v) for v in rot]
    world = bpy.data.worlds.get("BB_world") or bpy.data.worlds.new("BB_world")
    world.use_nodes = True
    back = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    back.inputs["Color"].default_value = rgb("D9DDE3")
    back.inputs["Strength"].default_value = 0.55
    sc.world = world
    try:
        sc.view_settings.view_transform = "Standard"
    except TypeError:
        pass
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    sc.render.film_transparent = True
    sc.render.resolution_x = int(size * width / max(width, height))
    sc.render.resolution_y = int(size * height / max(width, height))
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    points = [ob.matrix_world @ Vector(c) for ob in collection.objects for c in ob.bound_box]
    low = Vector([min(p[i] for p in points) for i in range(3)])
    high = Vector([max(p[i] for p in points) for i in range(3)])
    middle = (low + high) / 2
    os.makedirs(folder, exist_ok=True)
    paths = []
    for name, angle in views:
        direction = R(angle, "Z") @ Vector((0, -1, 0))
        if name not in ("vorne", "links", "hinten"):
            direction = (direction + Vector((0, 0, lift))).normalized()
        cam.location = middle + direction * 30
        cam.rotation_euler = (-direction).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(folder, name + ".png")
        bpy.context.view_layer.update()
        bpy.ops.render.render(write_still=True)
        paths.append(sc.render.filepath)
    return paths, tuple(round(v, 2) for v in (high - low))


MODELS = {"SandSkitter": (sandskitter, 5.2, 4.6), "Zahni": (zahni, 2.9, 2.9),
          "GEB_verkaufsstand": (verkaufsstand, 14.5, 13.5)}


def render_parts(collection, folder, groups, angle, lift):
    """Jedes Teil eines Blatts einzeln, gleicher Blickwinkel."""
    parts = list(collection.objects)
    biggest = Vector((0, 0, 0))
    for group in groups:
        mine = [ob for ob in parts if ob.name.split("__")[1] == group]
        points = [ob.matrix_world @ Vector(c) for ob in mine for c in ob.bound_box]
        low = Vector([min(p[i] for p in points) for i in range(3)])
        high = Vector([max(p[i] for p in points) for i in range(3)])
        biggest = Vector([max(biggest[i], (high - low)[i]) for i in range(3)])
        for ob in parts:
            ob.hide_render = ob not in mine

        class Only:
            objects = mine
            name = collection.name

        side = max(high - low) * 1.45
        render(Only, folder, side, side, 520, ((group, angle),), lift)
    for ob in parts:
        ob.hide_render = False
    return tuple(round(v, 2) for v in biggest)


def build(root, name):
    fn, width, height = MODELS[name]
    bpy.context.view_layer.update()
    collection, tris = fn().finish()
    scene()
    bpy.context.view_layer.update()
    folder = os.path.join(root, "docs", "referenzen", "render", name)
    if name in globals().get("SHEETS", {}):
        size = render_parts(collection, folder, *SHEETS[name])
    else:
        _, size = render(collection, folder, width, height)
    export = os.path.join(root, "assets", "blender", "bilderbuch")
    os.makedirs(export, exist_ok=True)
    for ob in bpy.context.view_layer.objects:
        ob.select_set(ob.name in collection.objects)
    bpy.ops.export_scene.fbx(filepath=os.path.join(export, name + ".fbx"), use_selection=True,
                             object_types={"MESH"}, apply_scale_options="FBX_SCALE_UNITS")
    print(name, "Dreiecke", tris, "Teile", len(collection.objects), "Groesse BxTxH", size)


def build_all(root, only=None):
    for name in only or MODELS:
        build(root, name)
