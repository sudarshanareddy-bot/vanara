"""Makes downloaded animals ready for slice/wildlife.gd.

python3 -I tools/prepare_animals.py <folder of packs> <out folder> [name ...]

Each one is simplified, turned to look along +z in Godot, stood on the ground
at its real size, and its hips and neck are measured (<name>.body.json) so that
slice/animal.gdshader can walk it: these models came without a skeleton.
"""
import bpy  # must come first: it brings bmesh along
import bmesh
import json
import math
import sys
import numpy as np

# name: pack, height in metres, share kept, hips and neck as shares of height, neck start along the body
SPECS = {
    "chital": ("a_chital", 1.25, .3, .5, .66, .42),
    "blackbuck": ("a_buck", 1.35, .32, .46, .58, .42),
    "macaque": ("a_monkey", .72, .75, .52, .58, .4),
    "myna": ("a_myna", .3, .16, .3, .6, .4),
    "peacock": ("a_peacock", 1.75, .07, .3, .6, .4),
}


def verts(me):
    a = np.empty(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", a)
    return a.reshape(-1, 3)


def flat_colour(m):
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    for l in b.inputs["Base Color"].links:
        im = l.from_node.image if l.from_node.type == "TEX_IMAGE" else None
        if im:
            return np.array(im.pixels[:]).reshape(im.size[1], im.size[0], -1)
    return np.array(b.inputs["Base Color"].default_value)


def paint(o):
    """Many small materials become one colour per corner."""
    me = o.data
    uv = np.zeros(len(me.loops) * 2, np.float32)
    if me.uv_layers:
        me.uv_layers[0].data.foreach_get("uv", uv)
    uv = uv.reshape(-1, 2)
    col = np.ones((len(me.loops), 4), np.float32)
    looks = [flat_colour(m) for m in me.materials]
    for f in me.polygons:
        k = looks[f.material_index]
        for li in f.loop_indices:
            if k.ndim == 1:
                col[li, :3] = k[:3]
            else:
                c = k[int(uv[li, 1] * k.shape[0]) % k.shape[0], int(uv[li, 0] * k.shape[1]) % k.shape[1], :3]
                col[li, :3] = c ** 2.2
    a = me.color_attributes.new("Color", "FLOAT_COLOR", "CORNER")
    a.data.foreach_set("color", col.ravel())
    m = bpy.data.materials.new("feathers")
    m.use_nodes = True
    n = m.node_tree.nodes.new("ShaderNodeVertexColor")
    n.layer_name = "Color"
    b = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    m.node_tree.links.new(n.outputs[0], b.inputs["Base Color"])
    me.materials.clear()
    me.materials.append(m)
    me.polygons.foreach_set("material_index", [0] * len(me.polygons))


def prepare(name, packs, dest):
    pack, tall, share, hip, neck, start = SPECS[name]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath="%s/%s/src.glb" % (packs, pack))
    # the peacock's crest is three picture cards; painted, they would be black slabs
    os = [o for o in bpy.data.objects if o.type == "MESH" and not o.name.startswith("Object_7")]
    for o in os:
        o.data = o.data.copy()
        o.data.transform(o.matrix_world)
        o.parent = None
        o.matrix_world.identity()
        o.select_set(True)
    bpy.context.view_layer.objects.active = os[0]
    if len(os) > 1:
        bpy.ops.object.join()
    o = os[0]
    for k in list(bpy.data.objects):
        if k != o:
            bpy.data.objects.remove(k)
    if name == "peacock":
        paint(o)
    co = verts(o.data)
    lo, hi = co.min(0), co.max(0)
    h = hi[2] - lo[2]
    if name in ("chital", "blackbuck", "macaque"):
        # the way the trunk points, head first
        t = co[(co[:, 2] > lo[2] + h * .45) & (co[:, 2] < lo[2] + h * .62), :2]
        d = np.linalg.eigh(np.cov(t.T))[1][:, 1]
        head = co[co[:, 2] > lo[2] + h * .9, :2].mean(0) - t.mean(0)
        if name == "macaque":  # its tail is the highest part
            head = np.array([1.0, 0.0])
        d = d if d @ head > 0 else -d
    else:
        d = np.array([1.0, 0.0]) if name == "myna" else np.array([0.0, 1.0])
    # to Blender's -y, which is Godot's +z
    turn = -math.pi / 2 - math.atan2(d[1], d[0])
    c, s = math.cos(turn), math.sin(turn)
    co = co @ np.array([[c, s, 0], [-s, c, 0], [0, 0, 1]])
    lo, hi = co.min(0), co.max(0)
    body = co[(co[:, 2] > lo[2] + h * .4) & (co[:, 2] < lo[2] + h * .6)]
    mid = np.array([np.median(body[:, 0]), (lo[1] + hi[1]) / 2, lo[2]])
    co = (co - mid) * tall / h
    o.data.vertices.foreach_set("co", co.astype(np.float32).ravel())
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=tall * 1e-4)
    bm.to_mesh(o.data)
    bm.free()
    m = o.modifiers.new("d", "DECIMATE")
    m.ratio = share
    bpy.ops.object.modifier_apply(modifier="d")
    for im in bpy.data.images:
        if max(im.size) > 1024:
            im.scale(1024, 1024)
    o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons))
    along = -co[:, 1]
    low = along[(co[:, 2] > tall * .15) & (co[:, 2] < tall * hip * .7)]
    split = (np.percentile(low, 5) + np.percentile(low, 95)) / 2
    out = {"hip": tall * hip, "front": float(np.median(low[low > split])), "back": float(np.median(low[low < split])), "split": float(split),
           "neck_y": tall * neck, "neck_z": float(along.min() + (along.max() - along.min()) * (.5 + start / 2)), "length": float(along.max() - along.min())}
    json.dump({k: round(v, 3) for k, v in out.items()}, open("%s/%s.body.json" % (dest, name), "w"))
    bpy.ops.export_scene.gltf(filepath="%s/%s.glb" % (dest, name), export_format="GLB", export_animations=False, export_image_format="JPEG", export_vertex_color="ACTIVE")
    print("OK", name, len(o.data.polygons), out)


if __name__ == "__main__":
    a = sys.argv[1:]
    for nm in a[2:] or SPECS:
        prepare(nm, a[0], a[1])
