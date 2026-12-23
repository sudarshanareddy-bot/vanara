"""Makes downloaded trees and plants light enough for the jungle.

python3 -I tools/prepare_plants.py <folder of packs> <out folder> [name ...]

Wood is simplified, leaves are thinned (the ones kept grow a little so the
crown stays full), textures shrink, the plant stands on the ground at its real
height, and for trees the limbs are measured so that Angada can climb them.
Each tree writes <name>.wood.json: [x, y, z, radius, parent] in model metres.
"""
import bpy  # must come first: it brings bmesh along
import bmesh
import json
import sys
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components, dijkstra, minimum_spanning_tree
from scipy.spatial import cKDTree

# name: pack, height in metres, {material: (what, share kept)}, options
# "wood" and "solid" are simplified, "leaf" is thinned, None is dropped.
SPECS = {
    "k_banyan": ("banyan", 14.0, {"Material_0": ("wood", .036), "Material.001": ("leaf", 1), "Material.002": ("leaf", 1), "Material.003": ("leaf", 1)}, {"tex": 2048}),
    "k_peepal": ("peepal", 11.0, {"Material_0": ("wood", .07), "Material.001": ("leaf", .75), "Material.002": ("leaf", .75), "Material.003": ("leaf", .75)}, {"tex": 2048}),
    "k_banyan_old": ("cbanyan", 16.0, {"BanyanTreeBark": ("wood", .1), "BanyanTreeLeaves_1": ("leaf", .4), "BanyanTreeLeaves_2": ("leaf", .4), "Branches_03": ("leaf", .6), "Branches_04": ("leaf", .6), "Cap_03": None, "Vines_01": ("leaf", 1)}, {}),
    "k_mango": ("mango", 8.5, {"Material.002": ("wood", .13), "Material.004": None, "Material.001": ("leaf", .3)}, {"tex": 1024, "black": True}),
    "k_palm": ("palm", 10.0, {"Tree_0Mat": ("wood", 1), "Tree_1Mat": ("solid", 1), "Tree_2Mat": ("leaf", 1), "Tree_3Mat": ("solid", .5), "Tree_4Mat": ("solid", .3)}, {"stems": 2}),
    "k_bamboo": ("bamboo", 8.0, {"Tree_0Mat": ("wood", 1), "Tree_1Mat": ("leaf", 1)}, {"pole": .3}),
    "k_banana": ("banana", 3.2, {"Tree_0Mat": ("solid", 1), "Tree_1Mat": ("leaf", 1), "Tree_2Mat": ("leaf", 1), "Tree_3Mat": ("leaf", 1), "Tree_4Mat": ("solid", .2)}, {}),
    "k_ixora": ("ixora_g", .95, {"Ixora_branches": ("solid", .2), "Ixora_bud": ("solid", .1), "Ixora_flower_01": ("leaf", 1), "Ixora_flower_02": ("leaf", 1), "Ixora_flower_03": ("leaf", 1), "Ixora_leaf_01a": ("leaf", .45), "Ixora_leaf_01d": ("leaf", .35)}, {}),
    "k_bush": ("ixora_r", .8, {"Ixora_branches": ("solid", .4), "Ixora_leaf_01a": ("leaf", .8), "Ixora_leaf_01d": ("leaf", .8)}, {}),
    "k_lotus": ("lotus", .22, {"LotusFlower_Med_Mat": ("solid", .05), "LotusFlowerStem_Mat": None, "LotusPad_01_Mat": ("solid", .15)}, {"tex": 512, "crop": .8}),
}
A, B = "MI_MZRa_Monstera_", "MI_MZRa_Fern_"
for n, o in enumerate(["B074", "B071", "B072"]):
    SPECS["k_monstera%d" % (n + 1)] = ("tropical", 1.7 + n * .15, {A + "B07a1": ("leaf", 1), A + "B07a2": ("leaf", 1), A + "B07b": ("solid", .3)}, {"only": "Monstera_" + o})
for n, o in enumerate(["B0512", "B0522", "B0532", "B052_", "B053_"]):
    SPECS["k_fern%d" % (n + 1)] = ("tropical", [.6, .6, .6, 1.1, 1.1][n], {B + "B051": ("leaf", 1), B + "B052": ("leaf", 1), B + "B053": ("leaf", 1)}, {"only": "SM_MZRa_Fern_" + o})
for n, o in enumerate(["B081", "B082", "B083"]):
    SPECS["k_arecanut%d" % (n + 1)] = ("tropical", [6.0, 7.5, 6.5][n], {"MI_MZRa_Palm_B08a": ("leaf", 1), "MI_MZRa_Palm_B08b": ("wood", .5)}, {"only": "Palm_" + o, "stems": 1, "thick": 1.6})
SPECS["k_banana2"] = ("tropical", 2.8, {"MI_MZRa_Banana_B09a": ("leaf", 1), "MI_MZRa_Banana_B09b": ("solid", 1)}, {"only": "Banana_B092"})


def verts(me):
    a = np.empty(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", a)
    return a.reshape(-1, 3)


def pick(node_input):
    st, seen = [l.from_node for l in node_input.links], set()
    while st:
        k = st.pop()
        if k.name in seen:
            continue
        seen.add(k.name)
        if k.type == "TEX_IMAGE" and k.image:
            return k.image
        for i in k.inputs:
            st += [l.from_node for l in i.links]
    return None


def shrink(im, size):
    w, h = im.size
    if max(w, h) > size:
        im.scale(max(1, w * size // max(w, h)), max(1, h * size // max(w, h)))
    return im


def material(src, what, size, black=False):
    leaf = what == "leaf"
    b = next(n for n in src.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    col, nor = pick(b.inputs["Base Color"]), pick(b.inputs["Normal"])
    m = bpy.data.materials.new(src.name + {"leaf": "_leaves", "wood": "_wood", "solid": "_branches"}[what])
    m.use_nodes = True
    nt = m.node_tree
    p = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Roughness"].default_value = .85
    p.inputs["Metallic"].default_value = 0
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = shrink(col, size)
    nt.links.new(t.outputs["Color"], p.inputs["Base Color"])
    if leaf and black:  # leaves painted on black: the black is air
        px = np.empty(len(t.image.pixels), np.float32)
        t.image.pixels.foreach_get(px)
        px = px.reshape(-1, 4)
        px[:, 3] = np.clip((px[:, :3].max(1) - .05) * 12, 0, 1)
        px[px[:, 3] < .5, :3] = px[px[:, 3] > .9, :3].mean(0)
        fresh = bpy.data.images.new("leaves", *t.image.size, alpha=True)
        fresh.pixels.foreach_set(px.ravel())
        fresh.pack()
        t.image = fresh
    if leaf:
        nt.links.new(t.outputs["Alpha"], p.inputs["Alpha"])
    if nor:
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = shrink(nor, min(size, 1024))
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(n.outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], p.inputs["Normal"])
    return m


def thin(o, share):
    """Keeps a share of the separate leaves and grows them to fill the gaps."""
    if share >= 1:
        return
    me = o.data
    e = np.empty(len(me.edges) * 2, np.int32)
    me.edges.foreach_get("vertices", e)
    e = e.reshape(-1, 2)
    co = verts(me)
    n, lab = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (len(co), len(co))))
    keep = np.random.default_rng(4).random(n) < share
    cnt = np.bincount(lab, minlength=n)
    mid = np.stack([np.bincount(lab, co[:, i], n) / cnt for i in range(3)], 1)[lab]
    co = mid + (co - mid) * share ** -.42
    me.vertices.foreach_set("co", co.astype(np.float32).ravel())
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.nonzero(~keep[lab])[0]], context="VERTS")
    bm.to_mesh(me)
    bm.free()


def simplify(o, share):
    if share >= 1:
        return
    bpy.context.view_layer.objects.active = o
    m = o.modifiers.new("d", "DECIMATE")
    m.ratio = share
    bpy.ops.object.modifier_apply(modifier="d")


def limbs(p, tall, most=44):
    """Follows the wood outwards from the foot of the trunk and turns it into
    a tree of points with a thickness."""
    p = p[np.random.default_rng(1).permutation(len(p))[:20000]]
    # start from the thickest part near the ground
    low = p[p[:, 2] < tall * .06]
    foot = np.append(np.median(low[:, :2], 0), 0)
    d, j = cKDTree(p).query(p, 9)
    i = np.repeat(np.arange(len(p)), 8)
    g = coo_matrix((d[:, 1:].ravel() + 1e-6, (i, j[:, 1:].ravel())), (len(p),) * 2).tocsr()
    g = g.maximum(g.T)
    # loose pieces are joined to the nearest wood
    while True:
        n, lab = connected_components(g)
        if n == 1:
            break
        main = np.argmax(np.bincount(lab))
        a, b = np.nonzero(lab == main)[0], np.nonzero(lab != main)[0]
        dd, k = cKDTree(p[a]).query(p[b])
        rows, cols, val = [], [], []
        for c in np.unique(lab[b]):
            s = np.nonzero(lab[b] == c)[0]
            q = s[np.argmin(dd[s])]
            rows += [b[q], a[k[q]]]
            cols += [a[k[q]], b[q]]
            val += [dd[q] + 1e-6] * 2
        g = g + coo_matrix((val, (rows, cols)), g.shape).tocsr()
    near = np.argsort(np.linalg.norm(p - foot, axis=1))[:40]
    far = dijkstra(g, indices=near, min_only=True)
    step = tall / 11
    bins = (far / step).astype(int)
    c = g.tocoo()
    same = bins[c.row] == bins[c.col]
    n, node = connected_components(coo_matrix((c.data[same], (c.row[same], c.col[same])), g.shape))
    size = np.bincount(node)
    mid = np.stack([np.bincount(node, p[:, k], n) / size for k in range(3)], 1)
    level = np.zeros(n, int)
    level[node] = bins
    par = -np.ones(n, int)
    for r, s in zip(node[c.row], node[c.col]):
        if level[s] < level[r] and (par[r] < 0 or size[s] > size[par[r]]):
            par[r] = s
    rad = np.zeros(n)
    for k in range(n):
        q = p[node == k]
        a = mid[par[k]] if par[k] >= 0 else mid[k] - [0, 0, 1]
        v = mid[k] - a
        v = v / (np.linalg.norm(v) + 1e-9)
        w = q - mid[k]
        rad[k] = np.median(np.linalg.norm(w - np.outer(w @ v, v), axis=1))
    # keep the biggest limbs, always with everything they grow from
    order = sorted(range(n), key=lambda k: -size[k] * (1 + rad[k]))
    roots = [k for k in range(n) if level[k] == 0 and par[k] < 0]
    root = max(roots, key=lambda k: size[k])
    keep = {root}
    for k in order:
        chain = []
        while k >= 0 and k not in keep:
            chain.append(k)
            k = par[k]
        if k >= 0 and len(keep) + len(chain) <= most and size[chain[0] if chain else 0] >= 6:
            keep.update(chain)
    out, idx = [], {}
    mid[root][2] = 0
    for k in sorted(keep, key=lambda k: level[k]):
        r = float(np.clip(rad[k], .06, tall * .055 if level[k] < 2 else .24))
        idx[k] = len(out)
        x, y, z = mid[k]
        out.append([round(float(x), 3), round(float(z), 3), round(float(-y), 3), round(r, 3), idx.get(par[k], -1)])
    out[0][4] = -1
    return out


def stems(p, tall, n):
    """Palms: one or two bare stems from a shared foot, sliced by height."""
    out, last = [], [-1] * n
    for i in range(12):
        q = p[(p[:, 2] >= tall * i / 14) & (p[:, 2] < tall * (i + 1) / 14)]
        if len(q) < 4:
            continue
        q = q[np.argsort(q[:, 0])]
        parts = [q] * n
        if n == 2:
            gap = np.diff(q[:, 0])
            k = int(np.argmax(gap))
            if gap[k] > tall * .025:
                parts = [q[:k + 1], q[k + 1:]]
        for s, a in enumerate(parts):
            c = (a.min(0) + a.max(0)) / 2
            wide = float((a[:, :2].max(0) - a[:, :2].min(0)).max() / 2)
            if last[s] is None or wide > tall * .06:
                last[s] = None  # the crown starts here
                continue
            if s == 1 and parts[0] is parts[1]:
                last[1] = last[0]
                continue
            at = [round(float(c[0]), 3), round(tall * (i + .5) / 14 if out else 0, 3), round(float(-c[1]), 3), round(max(wide * .9, .1), 3), last[s]]
            last[s] = len(out)
            out.append(at)
    return out


def prepare(name, packs, dest):
    pack, tall, parts, opt = SPECS[name]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath="%s/%s/src.glb" % (packs, pack))
    by, wood = {}, []
    for o in [o for o in bpy.data.objects if o.type == "MESH"]:
        m = o.data.materials[0].name if o.data.materials else ""
        if parts.get(m) is None or opt.get("only", "") not in o.name:
            continue
        o.data = o.data.copy()
        o.data.transform(o.matrix_world)
        o.parent = None
        o.matrix_world.identity()
        by.setdefault(m, []).append(o)
    keep = []
    for m, os in by.items():
        bpy.ops.object.select_all(action="DESELECT")
        for o in os:
            o.select_set(True)
        bpy.context.view_layer.objects.active = os[0]
        if len(os) > 1:
            bpy.ops.object.join()
        keep.append((os[0], m))
    for o in list(bpy.data.objects):
        if o not in [k[0] for k in keep]:
            bpy.data.objects.remove(o)
    if "crop" in opt:  # nothing under the water line
        zs = np.concatenate([verts(o.data)[:, 2] for o, m in keep])
        line = zs.min() + (zs.max() - zs.min()) * opt["crop"]
        for o, m in keep:
            bm = bmesh.new()
            bm.from_mesh(o.data)
            bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < line], context="VERTS")
            bm.to_mesh(o.data)
            bm.free()
    pts = np.concatenate([verts(o.data) for o, m in keep])
    lo, hi = pts.min(0), pts.max(0)
    sc = tall / (hi[2] - lo[2])
    mid = np.array([(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]])
    tris = {}
    for o, m in keep:
        what, share = parts[m]
        co = (verts(o.data) - mid) * sc
        o.data.vertices.foreach_set("co", co.astype(np.float32).ravel())
        o.data.update()
        if what == "wood":
            if "thick" in opt:  # a stem he can put his arms round
                line = np.array(stems(co, tall, 1))
                top = line[-1, 1]
                x, y = np.interp(co[:, 2], line[:, 1], line[:, 0]), -np.interp(co[:, 2], line[:, 1], line[:, 2])
                f = 1 + (opt["thick"] - 1) * np.clip((top + .5 - co[:, 2]) / .5, 0, 1)
                co[:, 0] = x + (co[:, 0] - x) * f
                co[:, 1] = y + (co[:, 1] - y) * f
                o.data.vertices.foreach_set("co", co.astype(np.float32).ravel())
                o.data.update()
            wood.append(co)
        if what == "leaf":
            thin(o, share)
        else:
            if share < 1:
                # welded, so that simplifying does not tear the bark apart
                bm = bmesh.new()
                bm.from_mesh(o.data)
                bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=tall * 1e-5)
                bm.to_mesh(o.data)
                bm.free()
            simplify(o, share)
        mat = material(bpy.data.materials[m], what, opt.get("tex", 1024), "black" in opt)
        while len(o.data.uv_layers) > 1:
            o.data.uv_layers.remove(o.data.uv_layers[-1])
        o.data.materials.clear()
        o.data.materials.append(mat)
        o.data.polygons.foreach_set("use_smooth", [True] * len(o.data.polygons))
        o.name = name + "_" + what
        o.data.calc_loop_triangles()
        tris[m] = len(o.data.loop_triangles)
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath="%s/%s.glb" % (dest, name), export_format="GLB", use_selection=True, export_animations=False, export_image_format="AUTO")
    if wood:
        w = np.concatenate(wood)
        if "pole" in opt:
            x, y = np.median(w[:, 0]), np.median(w[:, 1])
            ls = [[round(float(x), 3), round(tall * .75 * k / 3, 3), round(float(-y), 3), opt["pole"], k - 1] for k in range(4)]
        elif "stems" in opt:
            ls = stems(w, tall, opt["stems"])
        else:
            ls = limbs(w, tall, opt.get("limbs", 44))
        json.dump(ls, open("%s/%s.wood.json" % (dest, name), "w"))
        print("OK", name, sum(tris.values()), tris, "limbs", len(ls), "top", max(l[1] for l in ls), "rad", ls[0][3])
    else:
        print("OK", name, sum(tris.values()), tris)


if __name__ == "__main__":
    a = sys.argv[1:]
    for nm in a[2:] or SPECS:
        prepare(nm, a[0], a[1])
