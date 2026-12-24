"""Makes one rakshasa, or the weapons, for the game.

    /opt/bpyenv/bin/python tools/rakshasa/build.py warrior [look]      # look: only a quick picture in /tmp
    /opt/bpyenv/bin/python tools/rakshasa/build.py chapala             # and "runner": vanaras (vanaras.py)
    /opt/bpyenv/bin/python tools/rakshasa/build.py weapons
"""
import os
import sys
import time

import bpy
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import body as B  # noqa: E402
import designs as D  # noqa: E402
import gear as G  # noqa: E402
import vanaras  # noqa: E402
import humans  # noqa: E402

D.DESIGNS.update(vanaras.DESIGNS)
D.DESIGNS.update(humans.DESIGNS)
ROOT = os.path.join(HERE, "..", "..")
OUT = os.path.join(ROOT, "slice", "assets", "rakshasa")


def rig():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(ROOT, "slice/assets/anim/UAL1.glb"))
    r = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for o in list(bpy.data.objects):
        if o is not r:
            bpy.data.objects.remove(o)
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    r.animation_data_clear()
    return r


def push(v, at, radius, by, flat=(1, 1, 1)):
    """A soft push on the shape, like a thumb in clay."""
    d = np.linalg.norm((v - at) * np.asarray(flat), axis=1) / radius
    k = np.clip(1 - d, 0, 1)
    v += (k * k * (3 - 2 * k))[:, None] * np.asarray(by)


def shape(base, r, d):
    rest = {b.name: (b.parent.name if b.parent else None, np.array((b.tail_local - b.head_local).normalized())) for b in r.data.bones if b.name.startswith("DEF")}
    v = B.shape(base, d["macro"], d["targets"])
    a, n = d["stoop"]
    swing = {"DEF-spine.001": B.turn((1, 0, 0), a * 0.3), "DEF-spine.002": B.turn((1, 0, 0), a * 0.35), "DEF-spine.003": B.turn((1, 0, 0), a * 0.35), "DEF-neck": B.turn((1, 0, 0), n), "DEF-head": B.turn((1, 0, 0), -a - n)}
    v, bones = B.stand(base, v, rest, d["scale"], swing)
    body_f = [base.faces[f] for f in base.groups["body"]]
    nb = B.neighbours(body_f, len(v))
    # the pose leaves creases at the shoulders: iron them out
    s = B.smooth(v, nb, 5)
    near = np.zeros(len(v))
    for S in "LR":
        q = bones["DEF-upper_arm." + S][0]
        near = np.maximum(near, np.clip(1.4 - np.linalg.norm(v - q, axis=1) / 0.12, 0, 1))
    k = near[:, None] * 0.8
    k[B.BODY_VERTS:] = 0
    v = v * (1 - k) + s * k
    # exaggerate what is there: deeper muscles and a harder face
    deep = v - B.smooth(v, nb, 6)
    hand = sum(base.weights[b] for b in base.weights if "hand" in b or "f_" in b or "thumb" in b or "foot" in b or "toe" in b)
    head = base.weights["DEF-head"]
    amount = d["carve"] * (1 - hand) * (1 - 0.55 * head)
    v[:B.BODY_VERTS] += (deep * amount[:, None] * 0.55)[:B.BODY_VERTS]
    return v, bones, body_f


def group_points(base, v, name):
    return v[sorted({i for f in base.groups[name] for i in base.faces[f]})]


def marks(base, v, bones, d):
    """Places on the face and body that the gear needs."""
    m = {}
    body = v[:B.BODY_VERTS]
    el, er = group_points(base, v, "helper-l-eye"), group_points(base, v, "helper-r-eye")
    m["eye_size"] = np.ptp(el[:, 2]) / 2
    m["eye_l"], m["eye_r"] = el.mean(0), er.mean(0)
    up, lo = group_points(base, v, "helper-upper-teeth"), group_points(base, v, "helper-lower-teeth")
    m["mouth"] = (up.mean(0) + lo.mean(0)) / 2
    m["mouth_w"] = np.ptp(up[:, 0]) / 2
    head = body[base.weights["DEF-head"][:B.BODY_VERTS] > 0.6]
    mid = head[np.abs(head[:, 0]) < 0.006]

    def front(z0, z1):
        """The foremost point of the face between two heights."""
        near = [p for p in mid if z0 <= p[2] <= z1]
        return min(near, key=lambda p: p[1]) if near else front(z0 - 0.004, z1 + 0.004)

    eye_z = m["eye_l"][2]
    m["nose"] = front(m["mouth"][2] + 0.01, eye_z)
    m["brow"] = front(eye_z + 0.012, eye_z + 0.05)
    m["lip_up"] = up[:, 2].min() + 0.004
    m["lip_low"] = lo[:, 2].max() - 0.004
    under = m["nose"][2] - 0.02
    m["lip"] = front(under - 0.012, under)
    m["chin"] = front(lo[:, 2].min() - 0.05, lo[:, 2].min() - 0.012)
    m["top"] = head[np.argmax(head[:, 2])] * [0, 1, 1]
    side = head[np.argmax(head[:, 0])]
    ears = head[(head[:, 0] > side[0] * 0.8) & (head[:, 2] < eye_z + 0.12)]
    m["ear"] = ears.mean(0)
    low = head[(head[:, 0] > np.percentile(head[:, 0], 88)) & (np.abs(head[:, 1] - m["ear"][1]) < 0.03)]
    m["ear_low"] = low[np.argmin(low[:, 2])]
    t = head[(np.abs(head[:, 2] - (m["brow"][2] + 0.035)) < 0.012) & (np.abs(head[:, 1] - (m["ear"][1] - 0.03)) < 0.03)]
    m["temple"] = t[np.argmax(t[:, 0])] if len(t) else np.array([0.07, m["ear"][1], m["brow"][2] + 0.03])
    m["waist"] = bones["DEF-hips"][0][2] + 0.075
    m["knee"] = bones["DEF-shin.L"][0][2]
    m["shoulder"] = bones["DEF-upper_arm.L"][0][2]
    m["chest"] = bones["DEF-spine.003"][0][2] + 0.07
    return m


def fit_rig(r, bones, k):
    """Moves the skeleton's joints into this body; every bone keeps its own turn."""
    bpy.context.view_layer.objects.active = r
    bpy.ops.object.mode_set(mode="EDIT")
    from mathutils import Matrix, Vector
    for eb in r.data.edit_bones:
        eb.use_connect = False
    keep = {eb.name: (eb.matrix.to_3x3(), eb.length) for eb in r.data.edit_bones}
    for eb in r.data.edit_bones:
        if eb.name in bones:
            h, t = bones[eb.name]
            m = Matrix.Translation(Vector(h * k)) @ keep[eb.name][0].to_4x4()
            eb.length = max(0.005, float(np.linalg.norm(t - h)) * k)
            eb.matrix = m
        elif eb.name == "root":
            pass
    bpy.ops.object.mode_set(mode="OBJECT")


def mesh(name, v, f, weights=None, uv=None, col=None, r=None):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(p) for p in v], [], f)
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    if uv is not None:
        layer = me.uv_layers.new(name="UVMap")
        layer.data.foreach_set("uv", np.asarray(uv, np.float32).ravel())
    if col is not None:
        a = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
        a.data.foreach_set("color", np.concatenate([col, np.ones((len(col), 1))], 1).astype(np.float32).ravel())
        me.color_attributes.active_color_index = 0
        me.color_attributes.render_color_index = 0
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    if weights:
        for b, w in weights.items():
            ids = np.flatnonzero(w > 0.004)
            if len(ids):
                g = o.vertex_groups.new(name=b)
                for i in ids:
                    g.add([int(i)], float(w[i]), "REPLACE")
    if r is not None:
        o.parent = r
        o.modifiers.new("Armature", "ARMATURE").object = r
    return o


def four(weights, n):
    """The game bends each point with four bones at most."""
    names = [b for b in weights]
    W = np.stack([weights[b][:n] for b in names], 1)
    order = np.argsort(-W, axis=1)
    low = order[:, 4:]
    np.put_along_axis(W, low, 0.0, axis=1)
    W /= np.maximum(W.sum(1, keepdims=True), 1e-6)
    return {b: W[:, i] for i, b in enumerate(names) if W[:, i].max() > 0.004}


def gear_mesh(g, r, name="Gear"):
    v = np.concatenate(g.v)
    c = np.concatenate(g.c)
    uv = np.concatenate(g.uv)
    names = sorted({b for w in g.w for b in w})
    W = {b: np.concatenate([w.get(b, np.zeros(len(q))) for w, q in zip(g.w, g.v)]) for b in names}
    corner = np.concatenate([uv[list(q)] for q in g.f])
    return mesh(name, v, g.f, four(W, len(v)) if r else None, corner, c, r)


def make(name):
    d = D.DESIGNS[name]
    base = B.Base()
    r = rig()
    v, bones, faces = shape(base, r, d)
    m = marks(base, v, bones, d)
    low = v[:B.BODY_VERTS]
    if d.get("belly"):
        q = bones["DEF-spine.001"][0]
        push(low, q + [0, -0.12, 0.05], 0.3, [0, -d["belly"], -d["belly"] * 0.1], (0.85, 0.8, 1))
        m["waist"] -= 0.085
    # bulging eyes: the lids are pushed out over them
    e = m["eye_size"] * d["eye"]
    for k in ("eye_l", "eye_r"):
        push(low, m[k] + [0, -e * 0.5, 0], e * 2.6, [0, -e * 0.32, 0])
        m[k] = m[k] + np.array([0, -e * 0.3, 0])
    m["eye_size"] = e
    if "mould" in d:
        d["mould"](low, m, push)
    else:  # a heavy brow over them
        push(low, m["brow"] + [0, 0, 0.004], 0.055, [0, -0.012, -0.004], (0.55, 1, 1.4))
    w = four(base.weights, B.BODY_VERTS)
    g = G.Gear(low, faces, base.weights, bones)
    for grp in ("helper-upper-teeth", "helper-lower-teeth") if d.get("teeth", True) else ():
        ids = sorted({i for f in base.groups[grp] for i in base.faces[f]})
        at = {i: k for k, i in enumerate(ids)}
        g.add(v[ids], [[at[i] for i in base.faces[f]] for f in base.groups[grp]], (0.5, 0.4, 0.24), "bone", "DEF-head")
    d["dress"](g, m)
    k = d["height"] / low[:, 2].max()
    return d, base, r, low, faces, w, bones, m, g, k


def look(path, objs, cams):
    """A quick picture with plain light."""
    from mathutils import Vector
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    s.cycles.samples = 14
    s.cycles.use_denoising = True
    s.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("w")
    s.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.56, 0.62, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.9
    l = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    l.data.energy = 4.2
    l.rotation_euler = (0.85, 0, -0.7)
    s.collection.objects.link(l)
    c = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    s.collection.objects.link(c)
    s.camera = c
    for i, (at, to, lens, size) in enumerate(cams):
        c.location = at
        c.data.lens = lens
        c.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        s.render.resolution_x, s.render.resolution_y = size
        s.render.filepath = path % i
        s.render.image_settings.file_format = "JPEG"
        bpy.ops.render.render(write_still=True)


def quick_mats(body, gear, skin):
    if body:
        a = bpy.data.materials.new("Skin")
        a.use_nodes = True
        a.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*skin["base"], 1)
        a.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.5
        body.data.materials.append(a)
    b = bpy.data.materials.new("Gear")
    b.use_nodes = True
    nt = b.node_tree
    p = nt.nodes["Principled BSDF"]
    n = nt.nodes.new("ShaderNodeVertexColor")
    n.layer_name = "Col"
    nt.links.new(n.outputs[0], p.inputs["Base Color"])
    uv = nt.nodes.new("ShaderNodeUVMap")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(uv.outputs[0], sep.inputs[0])
    lo, hi = nt.nodes.new("ShaderNodeMath"), nt.nodes.new("ShaderNodeMath")
    lo.operation, hi.operation = "GREATER_THAN", "LESS_THAN"
    lo.inputs[1].default_value, hi.inputs[1].default_value = 2 / 16, 4 / 16
    mul = nt.nodes.new("ShaderNodeMath")
    mul.operation = "MULTIPLY"
    nt.links.new(sep.outputs[0], lo.inputs[0])
    nt.links.new(sep.outputs[0], hi.inputs[0])
    nt.links.new(lo.outputs[0], mul.inputs[0])
    nt.links.new(hi.outputs[0], mul.inputs[1])
    nt.links.new(mul.outputs[0], p.inputs["Metallic"])
    p.inputs["Roughness"].default_value = 0.45
    gear.data.materials.append(b)


if __name__ == "__main__":
    name = sys.argv[1]
    t0 = time.time()
    if name == "weapons":
        import export
        export.weapons()
    else:
        d, base, r, low, faces, w, bones, m, g, k = make(name)
        print(name, "gear points", g.n, "faces", len(g.f), "in %.0f s" % (time.time() - t0))
        if "look" in sys.argv:
            body = mesh("Body", low, faces)
            gear = gear_mesh(g, None)
            quick_mats(body, gear, d["skin"])
            h = low[:, 2].max()
            f = m["nose"]
            look("/tmp/look_%s_%%d.jpg" % name, None, [((2.6, -5.6, 1.9), (0, 0, h * 0.53), 62, (900, 900)), ((0.35, f[1] - 1.1, f[2] + 0.12), (0, 0, f[2] + 0.02), 62, (640, 900))])
            print("done in %.0f s" % (time.time() - t0))
        else:
            import export
            OUT = export.build.OUT = os.path.join(ROOT, "slice", "assets", d.get("out", "rakshasa"))
            export.body(name, d, base, r, low, faces, w, bones, m, g, k)
            print("done in %.0f s" % (time.time() - t0))
