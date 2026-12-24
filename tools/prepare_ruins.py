"""Makes downloaded temples, ruins and statues light enough for the game.

python3 -I tools/prepare_ruins.py <folder of downloads> <out folder> [name ...]

Each download lies in <folder>/<first six letters of its Sketchfab id>/src.glb
(CREDITS.md has the links). Out come <name>.glb and <name>.blocks.json, as from
tools/prepare_props.py, for pieces with odd plans too: their solid blocks are
read off a height map of the model.
"""
import bpy  # must come first: it brings bmesh along
import bmesh
import json
import math
import sys
import numpy as np
from mathutils import Matrix

# name: download, height in metres, triangles, and what else is to be done:
#   turn     degrees, so that the front looks at the player
#   keep     [x0, x1, y0, y1, z0, z1] in shares of its size, before turning
#   round    keep only this far from the middle, in shares of half its width
#   crumbs   loose bits smaller than this share of the whole are dropped
#   way      (left, right, top) of an opening he can walk through, in metres
#   cell     width of the height map's cells in metres (else: slices, how many)
#   atlas    many small pictures are laid into one
SPECS = {
    "shrine_carved": ("da50bd", 7.5, 24000, {"slices": 9}),
    "royal_platform": ("9f2a30", 5.0, 30000, {"turn": 33, "cell": 1.6, "atlas": True}),
    "temple_red": ("d53e88", 15.0, 30000, {"slices": 9}),
    "round_ruin": ("07971a", 3.6, 30000, {"round": .93, "cell": 1.3}),
    "guardian": ("75a194", 3.6, 14000, {"slices": 3, "crumbs": .05}),
    "split_gate": ("f0dca2", 11.0, 30000, {"turn": 90, "cell": 1.0, "way": (-1.75, 1.65, 99)}),
    "stone_chariot": ("cb01a9", 6.0, 42000, {"slices": 6}),
    "narasimha": ("936266", 5.0, 24000, {"slices": 4}),
    "tower_a": ("12b72d", 12.0, 22000, {"slices": 7, "keep": [0, .3, 0, 1, 0, 1]}),
    "tower_b": ("12b72d", 17.0, 22000, {"slices": 9, "keep": [.36, .66, 0, 1, 0, 1]}),
    "tower_c": ("12b72d", 11.0, 22000, {"slices": 7, "keep": [.7, 1, 0, 1, 0, 1]}),
    "rock_peak": ("184293", 14.0, 24000, {"cell": 1.5}),
    "relief_wall": ("801e36", 3.2, 9000, {"slices": 1, "deep": .6}),
    "pillar_carved": ("41150d", 5.5, 6000, {"slices": 3}),
    "pillar_yali": ("71e488", 5.0, 48000, {"slices": 3}),
    "doorway": ("c35d33", 6.5, 10000, {"cell": .6, "way": (-.8, .7, 2.6)}),
    "carved_base": ("8e5cac", 2.6, 9000, {"slices": 1, "deep": .5}),
    "naga": ("3305c0", 4.0, 14000, {"slices": 3, "turn": 90}),
    "lanka_temple": ("cdd1b1", 22.0, 36000, {"slices": 9}),
    "lion_seated": ("d6e483", 2.8, 8000, {"slices": 2}),
    "hero_stone": ("cc8054", 2.0, 6000, {"slices": 1}),
    "lion_guard": ("1b768e", 3.4, 14000, {"slices": 2}),
    "palace_tower": ("abb617", 16.0, 36000, {"slices": 8}),
    "terrace_ruin": ("263784", 2.2, 5000, {"cell": 1.0}),
    "stone_temple": ("be4a9f", 13.0, 30000, {"cell": 1.1}),
}


def verts(me):
    a = np.empty(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", a)
    return a.reshape(-1, 3)


def drop(o, bad):
    """Takes away the corners marked in bad, and their faces."""
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.flatnonzero(bad)], context="VERTS")
    bm.to_mesh(o.data)
    bm.free()


def crumbs(o, share):
    me = o.data
    e = np.empty(len(me.edges) * 2, np.int32)
    me.edges.foreach_get("vertices", e)
    e = e.reshape(-1, 2)
    root = np.arange(len(me.vertices))
    while True:  # the lowest number spreads through each loose part
        low = root.copy()
        np.minimum.at(low, e[:, 0], root[e[:, 1]])
        np.minimum.at(low, e[:, 1], root[e[:, 0]])
        low = low[low]
        if (low == root).all():
            break
        root = low
    n = np.bincount(root, minlength=len(root))
    drop(o, n[root] < share * len(root))


def atlas(o):
    """Lays the picture of every material into one 2048 wide sheet."""
    me = o.data
    pics = []
    for i, m in enumerate(me.materials):
        tex = [n for n in m.node_tree.nodes if n.type == "TEX_IMAGE"]
        pics.append(tex[0].image if tex else None)
    used = sorted({p.material_index for p in me.polygons}, key=lambda i: -(pics[i].size[1] if pics[i] else 0))
    x = y = row = 0
    spot = {}
    for i in used:
        w, h = pics[i].size if pics[i] else (4, 4)
        if x + w > 2048:
            x, y, row = 0, y + row, 0
        spot[i] = (x, y, w, h)
        x, row = x + w, max(row, h)
    high = 2 ** math.ceil(math.log2(y + row))
    sheet = np.ones((high, 2048, 4), np.float32)
    for i, (x, y, w, h) in spot.items():
        if pics[i]:
            px = np.empty(w * h * 4, np.float32)
            pics[i].pixels.foreach_get(px)
            sheet[y:y + h, x:x + w] = px.reshape(h, w, 4)
    uv = me.uv_layers[0].data
    for p in me.polygons:
        x, y, w, h = spot[p.material_index]
        for li in p.loop_indices:
            u, v = uv[li].uv
            uv[li].uv = ((x + min(max(u, .002), .998) * w) / 2048, (y + min(max(v, .002), .998) * h) / high)
        p.material_index = 0
    im = bpy.data.images.new("sheet", 2048, high)
    im.pixels.foreach_set(sheet.ravel())
    im.pack()
    m = bpy.data.materials.new("sheet")
    m.use_nodes = True
    t = m.node_tree.nodes.new("ShaderNodeTexImage")
    t.image = im
    m.node_tree.links.new(t.outputs[0], next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"])
    me.materials.clear()
    me.materials.append(m)


def slices(p, n):
    top = p[:, 2].max()
    out = []
    for i in range(n):
        q = p[(p[:, 2] >= top * i / n) & (p[:, 2] <= top * (i + 1) / n)]
        if len(q) < 20:
            continue
        a, b = np.percentile(q[:, :2], 5, 0), np.percentile(q[:, :2], 95, 0)
        c, h = (a + b) / 2, (b - a) / 2
        out.append([c[0], -c[1], h[0], h[1], top * i / n if i else -2.0, top * (i + 1) / n])
    return out


def heights(me, p, cell):
    """Blocks read off a height map: equal neighbours become one block."""
    lo, hi = p.min(0), p.max(0)
    nx, ny = (int(math.ceil((hi[k] - lo[k]) / cell)) for k in (0, 1))
    pts = []  # many points on every face, so that big flat faces count as well
    tri = np.array([[*t.vertices] for t in me.loop_triangles])
    a, b, c = p[tri[:, 0]], p[tri[:, 1]], p[tri[:, 2]]
    r = np.random.default_rng(1)
    area = np.linalg.norm(np.cross(b - a, c - a), axis=1)
    pick = r.choice(len(tri), 200000, p=area / area.sum())
    u, v = r.random((2, 200000))
    flip = u + v > 1
    u[flip], v[flip] = 1 - u[flip], 1 - v[flip]
    pts = a[pick] + (b - a)[pick] * u[:, None] + (c - a)[pick] * v[:, None]
    ix = np.clip(((pts[:, 0] - lo[0]) / cell).astype(int), 0, nx - 1)
    iy = np.clip(((pts[:, 1] - lo[1]) / cell).astype(int), 0, ny - 1)
    h = np.zeros((nx, ny))
    for i in range(nx):
        for j in range(ny):
            z = pts[(ix == i) & (iy == j), 2]
            if len(z) > 6:
                h[i, j] = round(np.percentile(z, 85) / .35) * .35
    out, done = [], h < .3
    while not done.all():
        i, j = np.unravel_index(np.argmax(np.where(done, -1, h)), h.shape)
        i1, j1 = i, j
        same = lambda s: not done[s].any() and (abs(h[s] - h[i, j]) < .2).all()
        while i1 + 1 < nx and same(np.s_[i1 + 1, j:j1 + 1]):
            i1 += 1
        while j1 + 1 < ny and same(np.s_[i:i1 + 1, j1 + 1]):
            j1 += 1
        done[i:i1 + 1, j:j1 + 1] = True
        out.append([lo[0] + (i + i1 + 1) * cell / 2, -(lo[1] + (j + j1 + 1) * cell / 2), (i1 - i + 1) * cell / 2, (j1 - j + 1) * cell / 2, -2.0, h[i, j]])
    return out


def open_way(blocks, x0, x1, top):
    """Leaves a doorway to walk through: nothing solid from x0 to x1 below top."""
    out = []
    for x, z, w, d, low, high in blocks:
        a, b = x - w, x + w
        for l, r, foot in ((a, min(b, x0), low), (max(a, x0), min(b, x1), max(low, top)), (max(a, x1), b, low)):
            if r - l > .05 and high - foot > .1:
                out.append([(l + r) / 2, z, (r - l) / 2, d, foot, high])
    return out


def prepare(name, packs, dest):
    pack, high, tris, opt = SPECS[name]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath="%s/%s/src.glb" % (packs, pack))
    os = [o for o in bpy.data.objects if o.type == "MESH" and o.data.uv_layers]
    for o in os:
        o.data = o.data.copy()
        o.data.transform(o.matrix_world)
        o.parent = None
        o.matrix_world.identity()
        for u in list(o.data.uv_layers)[1:]:
            o.data.uv_layers.remove(u)
        o.data.uv_layers[0].name = "UVMap"
        o.select_set(True)
    bpy.context.view_layer.objects.active = os[0]
    if len(os) > 1:
        bpy.ops.object.join()
    o = os[0]
    for k in list(bpy.data.objects):
        if k != o:
            bpy.data.objects.remove(k)
    co = verts(o.data)
    size = np.percentile(co, 99.8, 0) - np.percentile(co, .2, 0)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=float(size.max()) * 1e-5)
    bm.to_mesh(o.data)
    bm.free()
    co = verts(o.data)
    lo, hi = np.percentile(co, .2, 0), np.percentile(co, 99.8, 0)
    if "keep" in opt or "round" in opt:
        f = (co - lo) / (hi - lo)
        k = opt.get("keep", [-9, 9] * 3)
        bad = np.zeros(len(co), bool)
        for a in range(3):
            bad |= (f[:, a] < k[a * 2] - .02 * (k[a * 2] == 0)) | (f[:, a] > k[a * 2 + 1] + .02 * (k[a * 2 + 1] == 1))
        if "round" in opt:
            mid = (lo + hi) / 2 + np.array(opt.get("mid", [0, 0, 0])) * (hi - lo)
            bad |= np.hypot(*(co - mid)[:, :2].T) > (hi - lo)[:2].min() / 2 * opt["round"]
        drop(o, bad)
    if "crumbs" in opt:
        crumbs(o, opt["crumbs"])
    if opt.get("atlas"):
        atlas(o)
    o.data.transform(Matrix.Rotation(math.radians(opt.get("turn", 0)), 4, "Z"))
    if "core" in opt:  # cut square, after turning
        co = verts(o.data)
        a, b, c, d = opt["core"]
        lo, hi = co.min(0), co.max(0)
        f = (co - lo) / (hi - lo)
        drop(o, (f[:, 0] < a) | (f[:, 0] > b) | (f[:, 1] < c) | (f[:, 1] > d))
    m = o.modifiers.new("d", "DECIMATE")
    m.ratio = min(1.0, tris / sum(len(p.vertices) - 2 for p in o.data.polygons))
    bpy.ops.object.modifier_apply(modifier="d")
    co = verts(o.data)
    lo, hi = np.percentile(co, .2, 0), np.percentile(co, 99.9, 0)
    floor = lo[2] + opt.get("sink", 0) * (hi[2] - lo[2])
    co = (co - np.array([(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, floor])) * high / (hi[2] - floor)
    o.data.vertices.foreach_set("co", co.astype(np.float32).ravel())
    o.data.update()
    o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons))
    o.data.calc_loop_triangles()
    b = heights(o.data, co, opt["cell"]) if "cell" in opt else slices(co, opt["slices"])
    if "way" in opt:
        b = open_way(b, *opt["way"])
    if "deep" in opt:
        b[0][3] = opt["deep"]
    for a in list(o.data.color_attributes):
        o.data.color_attributes.remove(a)
    for mt in o.data.materials:  # the game's own shader wants only colour and bumps
        for n in mt.node_tree.nodes:
            if n.type == "BSDF_PRINCIPLED":
                for s in ("Metallic", "Roughness", "Alpha", "Emission Color"):
                    for l in list(n.inputs[s].links):
                        mt.node_tree.links.remove(l)
    json.dump([[round(float(v), 2) for v in r] for r in b], open("%s/%s.blocks.json" % (dest, name), "w"))
    bpy.ops.export_scene.gltf(filepath="%s/%s.glb" % (dest, name), export_format="GLB", export_animations=False, export_image_format="JPEG", export_jpeg_quality=86)
    print("OK", name, len(o.data.polygons), "size", np.round(hi - lo, 2) * 0 + np.round((co.max(0) - co.min(0)), 1), "blocks", len(b), "materials", len(o.data.materials))


if __name__ == "__main__":
    for nm in sys.argv[3:] or SPECS:
        prepare(nm, sys.argv[1], sys.argv[2])
