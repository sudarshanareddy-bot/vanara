"""Fine skin, baked pictures and the finished files (see build.py)."""
import os

import bpy
import numpy as np
from PIL import Image

import body as B
import build
import designs as D
import gear as G
import paint

SIZE = int(os.environ.get("BAKE", "2048"))


def ndimage_grow(a, ok, times=10):
    """Spreads the painted colours over the seams so that they do not show."""
    a, ok = a.copy(), ok.copy()
    for _ in range(times):
        s = np.zeros_like(a)
        n = np.zeros(ok.shape, np.float32)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            r = np.roll(ok, (dy, dx), (0, 1))
            s += np.roll(a, (dy, dx), (0, 1)) * r[..., None]
            n += r
        new = ~ok & (n > 0)
        a[new] = s[new] / n[new][:, None]
        ok |= new
    return a


def image(name, float_=True):
    im = bpy.data.images.new(name, SIZE, SIZE, alpha=False, float_buffer=float_)
    im.colorspace_settings.name = "Non-Color"
    return im


def pixels(im):
    a = np.empty(SIZE * SIZE * 4, np.float32)
    im.pixels.foreach_get(a)
    return a.reshape(SIZE, SIZE, 4)[:, :, :3]


def bake_mat(o, attr=None):
    m = bpy.data.materials.new("Bake")
    m.use_nodes = True
    nt = m.node_tree
    t = nt.nodes.new("ShaderNodeTexImage")
    nt.nodes.active = t
    if attr:
        e = nt.nodes.new("ShaderNodeEmission")
        a = nt.nodes.new("ShaderNodeAttribute")
        a.attribute_name = attr
        nt.links.new(a.outputs["Color"], e.inputs[0])
        nt.links.new(e.outputs[0], nt.nodes["Material Output"].inputs[0])
    o.data.materials.clear()
    o.data.materials.append(m)
    return t


def bake(kind, node, im, src, dst, ext, **k):
    node.image = im
    bpy.ops.object.select_all(action="DESELECT")
    if src:
        src.select_set(True)
    dst.select_set(True)
    bpy.context.view_layer.objects.active = dst
    bpy.ops.object.bake(type=kind, use_selected_to_active=src is not None, cage_extrusion=ext, max_ray_distance=ext * 2.5, margin=0, **k)


def attr(me, name, v):
    a = me.attributes.new(name, "FLOAT_COLOR", "POINT")
    a.data.foreach_set("color", np.concatenate([v, np.ones((len(v), 1))], 1).astype(np.float32).ravel())


def masks(weights, n):
    s = lambda *names: np.clip(sum(w[:n] for b, w in weights.items() if any(q in b for q in names)), 0, 1)
    return {"head": s("DEF-head"), "arm": s("arm", "hand", "f_", "thumb"), "leg": s("thigh", "shin", "foot", "toe"), "trunk": s("spine", "hips", "shoulder", "neck"),
            "ends": np.clip(s("hand", "f_", "thumb", "foot", "toe") + 0.35 * s("forearm", "shin"), 0, 1), "limb": s("arm", "shin", "thigh")}


def body(name, d, base, r, low, faces, w, bones, m, g, k):
    os.makedirs(build.OUT, exist_ok=True)
    uv = np.array([base.vt[c] for f in base.groups["body"] for c in base.face_uv[f]])
    n = B.BODY_VERTS
    lo = build.mesh("Body", low, faces, None, uv)
    # the fine skin: each face cut in sixteen, then raised and sunk
    hi = build.mesh("Fine", low, faces)
    mk = masks(base.weights, n)
    names = list(mk)
    attr(hi.data, "ma", np.stack([mk["head"], mk["arm"], mk["leg"]], 1))
    attr(hi.data, "mb", np.stack([mk["trunk"], mk["ends"], mk["limb"]], 1))
    bpy.ops.object.select_all(action="DESELECT")
    hi.select_set(True)
    bpy.context.view_layer.objects.active = hi
    s = hi.modifiers.new("s", "SUBSURF")
    s.levels = 2
    s.subdivision_type = "CATMULL_CLARK"
    bpy.ops.object.modifier_apply(modifier="s")
    me = hi.data
    N = len(me.vertices)
    co = np.empty(N * 3)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3)
    no = np.empty(N * 3)
    me.vertex_normals.foreach_get("vector", no)
    no = no.reshape(-1, 3)
    get = lambda a: (lambda q: (me.attributes[a].data.foreach_get("color", q), q.reshape(-1, 4)[:, :3])[1])(np.empty(N * 4, np.float32))
    ma, mb = get("ma"), get("mb")
    fine = {"head": ma[:, 0], "arm": ma[:, 1], "leg": ma[:, 2], "trunk": mb[:, 0], "ends": mb[:, 1], "limb": mb[:, 2]}
    co2 = co + no * paint.relief(co, no, fine, m, d)[:, None]
    me.vertices.foreach_set("co", co2.ravel())
    me.update()
    ed = np.empty(len(me.edges) * 2, np.int32)
    me.edges.foreach_get("vertices", ed)
    ed = ed.reshape(-1, 2)
    a, b = np.concatenate([ed[:, 0], ed[:, 1]]), np.concatenate([ed[:, 1], ed[:, 0]])
    nb = (a, b, np.maximum(np.bincount(a, minlength=N), 1).astype(float))
    cur = np.sum((co2 - B.smooth(co2, nb, 6)) * no, 1) / 0.0022
    wide = np.sum((co2 - B.smooth(co2, nb, 40)) * no, 1) / 0.009
    attr(me, "curve", np.repeat(np.clip(0.5 + 0.25 * cur + 0.3 * wide, 0, 1)[:, None], 3, 1))
    attr(me, "place", co)
    attr(me, "way", no * 0.5 + 0.5)
    worn = build.gear_mesh(g, None, "Worn")
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 1
    sc.render.bake.use_clear = True
    got = {}
    t = bake_mat(lo)
    worn.hide_render = True
    for q in ("place", "way", "curve", "ma", "mb"):
        bake_mat(hi, q)
        im = image(q)
        bake("EMIT", t, im, hi, lo, 0.006)
        got[q] = pixels(im)
    im = image("normal")
    bake("NORMAL", t, im, hi, lo, 0.006, normal_space="TANGENT")
    got["normal"] = pixels(im)
    worn.hide_render = False
    hi.hide_render = True
    sc.world = bpy.data.worlds.new("w")
    sc.world.light_settings.distance = 0.3
    sc.cycles.samples = 24
    im = image("ao")
    bake("AO", t, im, None, lo, 0.0)
    got["ao"] = pixels(im)
    ok = np.linalg.norm(got["way"], axis=2) > 0.05
    P, no = got["place"][ok], got["way"][ok] * 2 - 1
    a, b = got["ma"][ok], got["mb"][ok]
    w2 = {"head": a[:, 0], "arm": a[:, 1], "leg": a[:, 2], "trunk": b[:, 0], "ends": b[:, 1], "limb": b[:, 2]}
    col, glow = paint.skin(P, no, got["ao"][ok][:, 0], got["curve"][ok][:, 0], w2, m, d)
    full = np.zeros((SIZE, SIZE, 4), np.float32)
    srgb = np.where(col <= 0.0031308, col * 12.92, 1.055 * np.power(np.maximum(col, 1e-6), 1 / 2.4) - 0.055)
    full[ok] = np.concatenate([srgb, glow[:, None]], 1)
    full = ndimage_grow(full, ok)
    Image.fromarray((np.clip(full[::-1, :, :3], 0, 1) * 255).astype(np.uint8)).save(os.path.join(build.OUT, name + "_skin.png"))
    nm = np.where(ok[..., None], got["normal"], [0.5, 0.5, 1.0]).astype(np.float32)
    nm = ndimage_grow(nm, ok)
    Image.fromarray((np.clip(nm[::-1], 0, 1) * 255).astype(np.uint8)).save(os.path.join(build.OUT, name + "_normal.png"))
    if d["skin"]["cracks"]:
        Image.fromarray((np.clip(full[::-1, :, 3], 0, 1) * 255).astype(np.uint8)).resize((1024, 1024)).save(os.path.join(build.OUT, name + "_glow.png"))
    # the finished man, at his own size
    for o in (hi, lo, worn):
        bpy.data.objects.remove(o)
    build.fit_rig(r, bones, k)
    g.shade()
    for q in g.v:
        q *= k
    # skin that the skirt always covers would only poke through it
    faces2, keep = [], []
    top, hem = g.skirts[0]
    hem = max(hem + (top - hem) * 0.52, m["knee"] + 0.08)
    under = (low[:, 2] < top - 0.03) & (low[:, 2] > hem) & (mk["arm"] < 0.1)
    c = 0
    for f in faces:
        if not under[f].all():
            faces2.append(f)
            keep += range(c, c + len(f))
        c += len(f)
    o1 = build.mesh("Body", low * k, faces2, w, uv[keep], d["fur"](low, m, w, g) if "fur" in d else None, r)
    o2 = build.gear_mesh(g, r)
    second = o2.data.uv_layers.new(name="UV2")
    gv = np.concatenate(g.v) / k
    pl = np.stack([gv[:, 0] + gv[:, 1] * 0.7, gv[:, 2] + gv[:, 1] * 0.35], 1)
    idx = np.empty(len(o2.data.loops), np.int32)
    o2.data.loops.foreach_get("vertex_index", idx)
    second.data.foreach_set("uv", pl[idx].astype(np.float32).ravel())
    for o, q in ((o1, "Skin"), (o2, "Gear")):
        mt = bpy.data.materials.new(q)
        mt.use_nodes = True
        o.data.materials.append(mt)
    write(name, [r, o1, o2])
    print(name, "height %.2f" % (low[:, 2].max() * k), "triangles", sum(len(p.vertices) - 2 for o in (o1, o2) for p in o.data.polygons))


def write(name, objs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(build.OUT, name + ".glb"), export_format="GLB", use_selection=True, export_animations=False, export_tangents=False, export_vertex_color="ACTIVE", export_influence_nb=4)


def weapons():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    objs = []
    for n, make in D.WEAPONS.items():
        g = G.Gear()
        make(g)
        g.shade()
        o = build.gear_mesh(g, None, n)
        o.data.uv_layers.new(name="UV2")
        gv = np.concatenate(g.v)
        idx = np.empty(len(o.data.loops), np.int32)
        o.data.loops.foreach_get("vertex_index", idx)
        o.data.uv_layers["UV2"].data.foreach_set("uv", np.stack([gv[:, 0] + gv[:, 1] * 0.7, gv[:, 2]], 1)[idx].astype(np.float32).ravel())
        mt = bpy.data.materials.new("Gear")
        o.data.materials.append(mt)
        objs.append(o)
        print(n, "triangles", sum(len(p.vertices) - 2 for p in o.data.polygons))
    write("weapons", objs)
