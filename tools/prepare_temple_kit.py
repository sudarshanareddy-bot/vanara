"""Cuts the buildings Vanara uses out of rSquare's "South Indian Temple - Modular Kit"
(Sketchfab, CC BY 4.0) and writes them to slice/assets/build/.
  python3 -I tools/prepare_temple_kit.py <kit.glb> <out folder>
Needs Blender's Python module (pip install bpy)."""
import sys

import bpy
from mathutils import Matrix, Vector

SRC, OUT = sys.argv[-2:]


def load():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=SRC)
    for o in [o for o in bpy.data.objects if o.type == "MESH"]:
        o.data.transform(o.matrix_world)
        o.parent = None
        o.matrix_world = Matrix()
    plain_boards()
    return {o.name.split("_Text")[0].split("_text")[0].replace("Temple_", ""): o for o in bpy.data.objects if o.type == "MESH"}


def plain_boards():
    """Paints stone over the modern name boards near the top of the tower."""
    import numpy as np
    im = bpy.data.images["Image_15"]
    w, h = im.size
    px = np.empty(w * h * 4, np.float32)
    im.pixels.foreach_get(px)
    px = px.reshape(h, w, 4)
    y0, y1, x0, x1 = int(h * 0.11), int(h * 0.175), int(w * 0.63), int(w * 0.79)
    px[y0:y1, x0:x1] = px[y0:y1, x0 - (x1 - x0):x0]
    im.pixels.foreach_set(px.ravel())
    im.update()
    im.pack()


def keep(o, test):
    """Only the faces whose middle passes the test."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if not test(f.calc_center_median())], context="FACES")
    bm.to_mesh(o.data)
    bm.free()


def save(name, objs, scale, at):
    for o in list(bpy.data.objects):
        if o not in objs:
            bpy.data.objects.remove(o)
    for o in objs:
        o.data.transform(Matrix.Scale(scale, 4) @ Matrix.Translation(-Vector(at)))
    pts = [v.co for o in objs for v in o.data.vertices]
    print(name, "x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f" % tuple(f(p[i] for p in pts) for i in range(3) for f in (min, max)))
    bpy.ops.export_scene.gltf(filepath="%s/%s.glb" % (OUT, name), export_format="GLB", export_image_format="JPEG", export_jpeg_quality=88, export_yup=True)


p = load()
tower = p["Tower"]
keep(tower, lambda c: c.y < -8)
save("gopuram", [tower], 1.45, (0, -14.4, 0))

p = load()
keep(p["Tower"], lambda c: abs(c.y) < 6)
hall = [p[k] for k in ("Central_structure", "Central_structure_corner_piece", "Central_structure_floor_corner",
                       "Central_structure_floor_middle", "Central_structure_Middle_piece", "Pillar", "Tower")]
save("hall", hall, 1.6, (-0.22, -0.2, 0))
