"""Makes downloaded temple pieces light enough for the game.

python3 -I tools/prepare_props.py <folder of packs> <out folder> [name ...]

Each piece is simplified, stood on the ground at its real size and saved with
the solid blocks that let Angada stand on it and climb it: <name>.blocks.json,
[x, z, half width, half depth, bottom, top] in model metres.
"""
import bpy  # must come first: it brings bmesh along
import bmesh
import json
import sys
import numpy as np

# name: pack, size in metres, which way it is measured (0 x, 1 y, 2 z), share kept, slices, options
SPECS = {
    "gopuram_old": ("gopuram2", 17.0, 2, .12, 9, {}),
    "arch": ("arch", 8.6, 2, .22, 0, {}),
    "wall": ("wall", 9.0, 0, .08, 1, {"deep": .85}),
    "pillar": ("pillar", 5.0, 2, .06, 4, {}),
    "elephant_stone": ("elestatue", 4.2, 1, .05, 3, {}),
    "nandi": ("nandi", 2.6, 1, .15, 3, {}),
    "hut": ("hut", 6.6, 0, .5, 5, {"solid": [[0, 0, 2.85, 2.85, -2, 2.2], [0, 0, 2.3, 2.3, 2.2, 3.2], [0, 0, 1.5, 1.5, 3.2, 4.3], [0, 0, .7, .7, 4.3, 5.3]]}),
}


def verts(me):
    a = np.empty(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", a)
    return a.reshape(-1, 3)


def slab(p):
    a, b = np.percentile(p, 4, 0), np.percentile(p, 96, 0)
    return (a + b) / 2, (b - a) / 2


def blocks(p, n):
    """One block per slice of height, as wide as the stone is there."""
    top = p[:, 2].max()
    out = []
    for i in range(n):
        lo, hi = top * i / n, top * (i + 1) / n
        q = p[(p[:, 2] >= lo) & (p[:, 2] <= hi)]
        if len(q) < 20:
            continue
        c, h = slab(q[:, :2])
        out.append([c[0], -c[1], h[0], h[1], lo if i else -2.0, hi])
    return out


def arch_blocks(p):
    """Two piers and the beams above them, so that he can walk through."""
    top = p[:, 2].max()
    pier = p[p[:, 2] < top * .5]
    out = []
    for side in (pier[pier[:, 0] < 0], pier[pier[:, 0] > 0]):
        c, h = slab(side[:, :2])
        out.append([c[0], -c[1], h[0], h[1], -2.0, top * .54])
    for lo, hi in ((.54, .66), (.66, .75), (.75, .87), (.87, .99)):
        q = p[(p[:, 2] >= top * lo) & (p[:, 2] <= top * hi)]
        c, h = slab(q[:, :2])
        out.append([c[0], -c[1], h[0], h[1], top * lo, top * hi])
    return out


def box_uv(o, per):
    """The arch comes without a texture: lay stone over it from three sides."""
    me = o.data
    uv = (me.uv_layers[0] if me.uv_layers else me.uv_layers.new()).data
    for f in me.polygons:
        a = max(range(3), key=lambda k: abs(f.normal[k]))
        u, v = [(1, 2), (0, 2), (0, 1)][a]
        for li in f.loop_indices:
            c = me.vertices[me.loops[li].vertex_index].co
            uv[li].uv = (c[u] / per, c[v] / per)


def prepare(name, packs, dest):
    pack, size, axis, share, n, opt = SPECS[name]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath="%s/%s/src.glb" % (packs, pack))
    os = [o for o in bpy.data.objects if o.type == "MESH"]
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
    co = verts(o.data)
    lo, hi = np.percentile(co, .2, 0), np.percentile(co, 99.8, 0)
    mid = np.array([(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]])
    co = (co - mid) * size / (hi[axis] - lo[axis])
    o.data.vertices.foreach_set("co", co.astype(np.float32).ravel())
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=size * 1e-5)
    bm.to_mesh(o.data)
    bm.free()
    m = o.modifiers.new("d", "DECIMATE")
    m.ratio = share
    bpy.ops.object.modifier_apply(modifier="d")
    if name == "arch":
        box_uv(o, 3.0)
    for im in bpy.data.images:
        if max(im.size) > 2048:
            im.scale(2048 * im.size[0] // max(im.size), 2048 * im.size[1] // max(im.size))
    if name != "arch":
        o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons))
    b = arch_blocks(co) if name == "arch" else blocks(co, n)
    b = opt.get("solid", b)
    if "deep" in opt:  # two scans stand back to back
        b[0][3] = opt["deep"]
    json.dump([[round(float(v), 2) for v in r] for r in b], open("%s/%s.blocks.json" % (dest, name), "w"))
    bpy.ops.export_scene.gltf(filepath="%s/%s.glb" % (dest, name), export_format="GLB", export_animations=False, export_image_format="JPEG", export_jpeg_quality=88)
    print("OK", name, len(o.data.polygons), "size", np.round(co.max(0) - co.min(0), 2), "blocks", json.dumps([[round(float(v), 1) for v in r] for r in b]))


if __name__ == "__main__":
    a = sys.argv[1:]
    for nm in a[2:] or SPECS:
        prepare(nm, a[0], a[1])
