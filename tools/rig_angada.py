"""Rig Reddy's Meshy model of Angada to the shared Quaternius (UAL1) skeleton.

  python tools/rig_angada.py <meshy.glb> <out.glb>

Also writes angada_ao.png (baked contact shadows) beside the .glb.

Needs Blender's Python (pip install bpy scipy). The model stands in an A-pose
as one welded mesh, so this script:
  1. finds the cloth, tail and legs by colour and connectivity;
  2. moves the UAL1 bones onto his joints, turning each bone with its limb, so
     UAL1 clips (absolute local rotations) play without re-posing the mesh;
  3. adds bones for the tail (tail.01-10) and the hanging cloth
     (cloth_f.01-03, cloth_b.01-03), moved in game by slice/angada_look.gd;
  4. weights the body with heat weights and the cloth, tail and shoulder
     plates by rule, and copies them to the untouched mesh, so Meshy's own
     triangles and smooth shading are all kept;
  5. adds a light "Fur" mesh over the furry skin for slice/angada_fur.gdshader.
Joint positions below are in the source model's own units, left side (+X).
"""
import os
import sys

import bpy  # first: it provides bmesh and mathutils
import bmesh
import numpy as np
from mathutils import Matrix, Vector
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components, dijkstra

SRC, OUT = sys.argv[1], sys.argv[2]
FUR_TRIS = 32000
UAL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "slice", "assets", "anim", "UAL1.glb")
HEIGHT = 2.0

MID = {
    "DEF-hips": (0, -.06, .0), "DEF-spine.001": (0, -.07, .12), "DEF-spine.002": (0, -.08, .24),
    "DEF-spine.003": (0, -.075, .38), "DEF-neck": (0, -.06, .60), "DEF-head": (0, -.075, .69),
}
SIDE = {
    "DEF-shoulder": (.03, -.10, .56), "DEF-upper_arm": (.24, -.07, .535), "DEF-forearm": (.36, -.095, .315),
    "DEF-hand": (.487, -.2, .07),
    "DEF-f_index.01": (.525, -.268, .0), "DEF-f_index.02": (.528, -.274, -.042), "DEF-f_index.03": (.523, -.276, -.072),
    "DEF-f_middle.01": (.53, -.243, .003), "DEF-f_middle.02": (.534, -.246, -.045), "DEF-f_middle.03": (.529, -.248, -.080),
    "DEF-f_ring.01": (.532, -.213, .0), "DEF-f_ring.02": (.537, -.214, -.043), "DEF-f_ring.03": (.532, -.215, -.074),
    "DEF-f_pinky.01": (.532, -.18, -.008), "DEF-f_pinky.02": (.539, -.177, -.040), "DEF-f_pinky.03": (.537, -.177, -.062),
    "DEF-thumb.01": (.47, -.25, .055), "DEF-thumb.02": (.453, -.278, .018), "DEF-thumb.03": (.453, -.286, -.006),
    "DEF-thigh": (.105, -.07, -.02), "DEF-shin": (.185, -.09, -.41), "DEF-foot": (.25, -.05, -.83), "DEF-toe": (.305, -.2, -.925),
}
TIPS = {"f_index": (.516, -.276, -.1), "f_middle": (.52, -.25, -.116), "f_ring": (.525, -.216, -.103),
        "f_pinky": (.533, -.177, -.084), "thumb": (.453, -.291, -.032)}


def sstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- load
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
body = next(o for o in bpy.data.objects if o.type == "MESH")
bpy.context.view_layer.objects.active = body
body.select_set(True)
bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(bpy.data.objects):
    if o is not body:
        bpy.data.objects.remove(o)
full = body.copy()  # the untouched mesh that ends up in the game
full.data = body.data.copy()
full.name = "Angada"
bpy.context.scene.collection.objects.link(full)
bm = bmesh.new()
bm.from_mesh(body.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
bm.to_mesh(body.data)
bm.free()
me = body.data
body.name = "Body"
n = len(me.vertices)
P = np.empty(n * 3)
me.vertices.foreach_get("co", P)
P = P.reshape(-1, 3)
E = np.empty(len(me.edges) * 2, int)
me.edges.foreach_get("vertices", E)
E = E.reshape(-1, 2)
deg = np.bincount(E.ravel(), minlength=n)

# ---------------------------------------------------------------- parts by colour
img = me.materials[0].node_tree.nodes["Principled BSDF"].inputs["Base Color"].links[0].from_node.image
w, h = img.size
px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)[..., :3]
nl = len(me.loops)
uv = np.empty(nl * 2)
me.uv_layers[0].data.foreach_get("uv", uv)
uv = uv.reshape(-1, 2)
vi = np.empty(nl, int)
me.loops.foreach_get("vertex_index", vi)
C = np.zeros((n, 3))
np.add.at(C, vi, px[np.clip((uv[:, 1] * h).astype(int), 0, h - 1), np.clip((uv[:, 0] * w).astype(int), 0, w - 1)])
C /= np.bincount(vi, minlength=n)[:, None]


def relax(f, k, a=.6):
    f = f.copy()
    for _ in range(k):
        s = np.zeros_like(f)
        np.add.at(s, E[:, 0], f[E[:, 1]])
        np.add.at(s, E[:, 1], f[E[:, 0]])
        f = (1 - a) * f + a * (s.T / deg).T
    return f


sat = (C.max(1) - C.min(1)) / (C.max(1) + 1e-6)
red = relax(((sat > .68) & (C[:, 0] > .22)).astype(float), 6) > .5
x, y, z = P.T
low = (z < .10) & (np.abs(x) < .4)
red &= low & (z > -.65)
arm = ((np.abs(x) > .43) & (z > -.13)) | ((np.abs(x) > .3) & (z > .0))
rest = (z < .06) & ~red & ~arm
e = E[rest[E].all(1)]
_, lab = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), directed=False)
ids, cnt = np.unique(lab[rest], return_counts=True)
order = ids[np.argsort(-cnt)]
legs = tail = None
for i in order[:4]:
    q = (lab == i) & rest
    if P[q, 2].min() < -.9 and legs is None:
        legs = q
    elif P[q, 1].max() > .2 and tail is None:
        tail = q
tail |= (z >= .05) & (z < .11) & (y > .12) & (np.abs(x) < .07) & (sat < .72)
cloth = low & ~legs & ~tail & ~arm
print("PARTS legs", legs.sum(), "tail", tail.sum(), "cloth", cloth.sum())

# ---------------------------------------------------------------- skeleton
bpy.ops.import_scene.gltf(filepath=UAL)
rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
for o in list(bpy.data.objects):
    if o.type == "MESH" and o not in (body, full):
        bpy.data.objects.remove(o)
rig.animation_data_clear()
for act in list(bpy.data.actions):
    bpy.data.actions.remove(act)
for pb in rig.pose.bones:
    pb.matrix_basis = Matrix()
J = {k: Vector(v) for k, v in MID.items()}
for k, v in SIDE.items():
    J[k + ".L"] = Vector(v)
    J[k + ".R"] = Vector((-v[0], v[1], v[2]))
S = HEIGHT / (P[:, 2].max() - P[:, 2].min())
Z0 = P[:, 2].min()
fit = lambda v: Vector((v[0] * S, v[1] * S, (v[2] - Z0) * S))
R = {}


def arc(a, b):
    return Vector(a).rotation_difference(Vector(b)).to_matrix()


for s, sg in ((".L", 1), (".R", -1)):
    X = Vector((sg, 0, 0))
    j = lambda k: J["DEF-" + k + s]
    R["DEF-upper_arm" + s] = arc(X, j("forearm") - j("upper_arm"))
    Ru = R["DEF-upper_arm" + s]
    R["DEF-forearm" + s] = arc(Ru @ X, j("hand") - j("forearm")) @ Ru
    d = (j("f_middle.01") - j("hand")).normalized()
    across = Vector((0, 1, 0))
    across = (across - d * across.dot(d)).normalized()
    A = Matrix((X, Vector((0, 1, 0)), X.cross(Vector((0, 1, 0))))).transposed()
    B = Matrix((d, across, d.cross(across))).transposed()
    Rh = B @ A.transposed()
    R["DEF-hand" + s] = Rh
    for f in ("f_index", "f_middle", "f_ring", "f_pinky", "thumb"):
        t = Vector(TIPS[f])
        t.x *= sg
        pts = [j(f + ".01"), j(f + ".02"), j(f + ".03"), t]
        for i in range(3):
            nm = f"{f}.0{i + 1}"
            b0 = rig.data.bones["DEF-" + nm + s]
            u = (b0.tail_local - b0.head_local)
            R["DEF-" + nm + s] = arc(Rh @ u, pts[i + 1] - pts[i]) @ Rh
    R["DEF-thigh" + s] = arc((0, 0, -1), j("shin") - j("thigh"))
    R["DEF-shin" + s] = arc((0, .08, -1), j("foot") - j("shin"))
    ft = j("toe") - j("foot")
    R["DEF-foot" + s] = R["DEF-toe" + s] = Matrix.Rotation(np.arctan2(ft.x, -ft.y), 3, "Z")

bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode="EDIT")
eb = rig.data.edit_bones
new = {}
for b in eb:
    if b.name in J:
        m = (R.get(b.name, Matrix.Identity(3)) @ b.matrix.to_3x3()).to_4x4()
        m.translation = fit(J[b.name])
        new[b.name] = m
for b in eb:
    b.use_connect = False
for b in eb:
    if b.name in new:
        b.matrix = new[b.name]


def chain(prefix, pts, parent):
    p = eb[parent]
    for i in range(len(pts) - 1):
        b = eb.new(f"{prefix}.{i + 1:02d}")
        b.head, b.tail = fit(pts[i]), fit(pts[i + 1])
        b.parent = p
        p = b


# tail centreline: walk the tail by distance along the mesh from its root
ti = np.where(tail)[0]
re = -np.ones(n, int)
re[ti] = np.arange(len(ti))
te = E[tail[E].all(1)]
ln = np.linalg.norm(P[te[:, 0]] - P[te[:, 1]], axis=1)
g = coo_matrix((ln, (re[te[:, 0]], re[te[:, 1]])), (len(ti), len(ti)))
root = np.argmin(np.linalg.norm(P[ti] - np.array([0, .13, .08]), axis=1))
dist = dijkstra(g.tocsr(), directed=False, indices=root)
dist[~np.isfinite(dist)] = 0
TL = dist.max()
NT = 10
ks = np.linspace(0, TL, NT + 1)
cl = []
for k in ks:
    sel = np.abs(dist - k) < TL / NT * .35
    cl.append(P[ti][sel].mean(0))
cl[0] = np.array([0, .08, .085])
chain("tail", cl, "DEF-hips")
CF = [(0, -.25, .05), (0, -.262, -.14), (0, -.255, -.32), (0, -.25, -.58)]
CB = [(0, .06, .07), (0, .085, -.12), (0, .11, -.30), (0, .13, -.52)]
chain("cloth_f", CF, "DEF-hips")
chain("cloth_b", CB, "DEF-hips")
extra = [b.name for b in eb if b.name.startswith(("tail", "cloth"))]
bpy.ops.object.mode_set(mode="OBJECT")

# ---------------------------------------------------------------- weights
Q = P.copy()
Q[:, 2] -= Z0
Q *= S
me.vertices.foreach_set("co", Q.ravel())
me.update()
for b in rig.data.bones:
    b.use_deform = b.name not in extra and b.name != "root"
bpy.ops.object.select_all(action="DESELECT")
body.select_set(True)
rig.select_set(True)
bpy.context.view_layer.objects.active = rig
bpy.ops.object.parent_set(type="ARMATURE_AUTO")
for b in rig.data.bones:
    b.use_deform = True
names = [b.name for b in rig.data.bones]
ix = {k: i for i, k in enumerate(names)}
W = np.zeros((n, len(names)))
gn = {gr.index: ix[gr.name] for gr in body.vertex_groups}
for v in me.vertices:
    for gr in v.groups:
        W[v.index, gn[gr.group]] = gr.weight
print("HEAT empty verts", int((W.sum(1) < .01).sum()))
sideL = [i for i, k in enumerate(names) if k.endswith(".L")]
sideR = [i for i, k in enumerate(names) if k.endswith(".R")]
W[np.ix_(x > .13, sideR)] = 0
W[np.ix_(x < -.13, sideL)] = 0
# arms stay arms, legs stay legs
armb = [i for i, k in enumerate(names) if any(t in k for t in ("upper_arm", "forearm", "hand", "f_", "thumb")) and "cloth" not in k]
W[np.ix_(low & ~arm, armb)] = 0
# shoulder plates: move as stiff shells, half with the collar bone, half with the arm
for s, sg in ((".L", 1), (".R", -1)):
    gold = (sat > .42) & (C[:, 0] > .3)
    dd = np.linalg.norm((P - np.array([sg * .275, -.075, .56])) / np.array([.12, .19, .15]), axis=1)
    k = relax(((dd < 1) & (sg * x > .165) & (z > .43)).astype(float) * np.where(gold, 1, .8), 4)
    T = np.zeros(len(names))
    T[ix["DEF-shoulder" + s]], T[ix["DEF-upper_arm" + s]] = .5, .5
    W = W * (1 - k)[:, None] + k[:, None] * T
# cloth
hip = ix["DEF-hips"]
L = sstep(-.075, .075, x)
th = sstep(.07, -.17, z)
CW = np.zeros_like(W)
CW[:, hip] = 1 - th
CW[:, ix["DEF-thigh.L"]] = th * L
CW[:, ix["DEF-thigh.R"]] = th * (1 - L)


def panel(pfx, pts, member):
    zs = [p[2] for p in pts]
    PW = np.zeros_like(W)
    a = sstep(zs[0] + .01, zs[0] - .06, z)
    b = sstep(zs[1] + .05, zs[1] - .05, z)
    c = sstep(zs[2] + .05, zs[2] - .05, z)
    PW[:, hip] = 1 - a
    PW[:, ix[pfx + ".01"]] = a * (1 - b)
    PW[:, ix[pfx + ".02"]] = a * b * (1 - c)
    PW[:, ix[pfx + ".03"]] = a * b * c
    return CW * (1 - member)[:, None] + PW * member[:, None]


CW = panel("cloth_f", CF, sstep(.15, .06, np.abs(x)) * sstep(-.13, -.215, y))
CW = panel("cloth_b", CB, sstep(.17, .08, np.abs(x)) * sstep(-.01, .06, y))
CW = relax(np.where(cloth[:, None], CW, W), 3)
W[cloth] = CW[cloth]
# legs hidden under the cloth follow the thigh fully
# tail
u = np.zeros(n)
u[ti] = dist / TL * NT
TW = np.zeros_like(W)
for i in range(NT):
    TW[:, ix[f"tail.{i + 1:02d}"]] = np.clip(1 - np.abs(u - (i + .5)), 0, 1)
TW[u < .5] *= 0
TW[u < .5, ix["tail.01"]] = 1
TW[u > NT - .5] *= 0
TW[u > NT - .5, ix[f"tail.{NT:02d}"]] = 1
fade = sstep(.0, .6, u)
TW = TW * fade[:, None]
TW[:, hip] += 1 - fade
W[tail] = TW[tail]
W = relax(W, 2, .5)
W[W < .004] = 0
top = np.argsort(-W, 1)[:, :4]
keep = np.zeros_like(W)
np.put_along_axis(keep, top, np.take_along_axis(W, top, 1), 1)
W = keep / keep.sum(1, keepdims=True)

# ---------------------------------------------------------------- fur and cloth masks
mr = [i for i in bpy.data.images if i.name.startswith("Image_1")][0]
mw, mh = mr.size
mp = np.array(mr.pixels[:], dtype=np.float32).reshape(mh, mw, 4)
M = np.zeros(n)
np.add.at(M, vi, mp[np.clip((uv[:, 1] * mh).astype(int), 0, mh - 1), np.clip((uv[:, 0] * mw).astype(int), 0, mw - 1), 2])
M /= np.bincount(vi, minlength=n)
val = C.max(1)
furry = (val > .205) & (val < .50) & (sat > .42) & (C[:, 0] > C[:, 1] * 1.2) & (M < .35) & ~cloth
furry &= ~((z > .02) & (z < .17) & ~tail)  # belt
furry &= ~((np.abs(x) < .17) & (y < -.05) & (z < .6))  # chest armour
furry |= tail | (legs & (z > -.72) & (M < .35))
furry &= ~((z > .62) & (y < -.13) & (np.abs(x) < .062) & (z > .655) & (z < .83))  # face
furry |= (z > .845) & (val < .55) & (M < .35)  # topknot
furry &= ~((z > .5) & (z < .635) & (y < -.05) & (np.abs(x) < .17))  # beads
furry &= ~(legs & (z < -.86)) & ~(arm & (z < .03))
e = E[furry[E].all(1)]
_, lab = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), directed=False)
furry &= np.bincount(lab)[lab] > 250  # drop stray specks
fur = relax(furry.astype(float), 5)
fur = sstep(.45, .95, fur)
length = np.full(n, .020)
length[arm] = .015
length[z > .6] = .026
length[tail] = .016 + .030 * sstep(.72, .85, dist / TL)[re[tail]]
length *= fur
flow = np.tile(np.array([0, .15, -1.0]), (n, 1))
for i in range(NT):
    q = tail & (np.clip(u, 0, NT - .01).astype(int) == i)
    flow[q] = cl[i + 1] - cl[i]
flow /= np.linalg.norm(flow, axis=1, keepdims=True)


def finish(ob, near):
    """Give a mesh the rig, weights and masks of its nearest welded points."""
    ob.vertex_groups.clear()
    w2 = W[near]
    for i, k in enumerate(names):
        vg = ob.vertex_groups.new(name=k)
        for v in np.where(w2[:, i] > 0)[0]:
            vg.add([int(v)], float(w2[v, i]), "REPLACE")
    ob.parent = rig
    ob.modifiers.clear()
    ob.modifiers.new("Armature", "ARMATURE").object = rig


from mathutils.kdtree import KDTree
kd = KDTree(n)
for i, p in enumerate(P):
    kd.insert(p, i)
kd.balance()
fm = full.data
near = np.array([kd.find(v.co)[1] for v in fm.vertices])
fm.transform(Matrix.Translation((0, 0, -Z0 * S)) @ Matrix.Scale(S, 4))
finish(full, near)
col = fm.color_attributes.new("Mask", "FLOAT_COLOR", "POINT")
rgba = np.stack([fur[near], relax(cloth.astype(float), 2)[near], np.zeros(len(near)), np.ones(len(near))], 1)
col.data.foreach_set("color", rgba.ravel())
fm.color_attributes.active_color = col

# fur shell base: only the furry skin, lighter, with length and lie direction
fob = full.copy()
fob.data = fm.copy()
fob.name = "Fur"
bpy.context.scene.collection.objects.link(fob)
fd = fob.data
bm = bmesh.new()
bm.from_mesh(fd)
lf = length[near]
bmesh.ops.delete(bm, geom=[f for f in bm.faces if max(lf[v.index] for v in f.verts) < .002], context="FACES")
bm.to_mesh(fd)
bm.free()
dec = fob.modifiers.new("dec", "DECIMATE")
dec.ratio = min(1, FUR_TRIS / len(fd.polygons))
bpy.ops.object.select_all(action="DESELECT")
fob.select_set(True)
bpy.context.view_layer.objects.active = fob
bpy.ops.object.modifier_move_to_index(modifier="dec", index=0)
bpy.ops.object.modifier_apply(modifier="dec")
fd = fob.data
for a_ in list(fd.color_attributes):
    fd.color_attributes.remove(a_)
fd.calc_tangents()
fn = np.array([kd.find((v.co.x / S, v.co.y / S, v.co.z / S + Z0))[1] for v in fd.vertices])
col = fd.color_attributes.new("Mask", "FLOAT_COLOR", "CORNER")
for lp in fd.loops:
    i = fn[lp.vertex_index]
    fl, t, nn = Vector(flow[i]), lp.tangent, lp.normal
    col.data[lp.index].color = (length[i] / .05, fl.dot(t) * .5 + .5, fl.dot(nn.cross(t)) * .5 + .5, 1)
fd.color_attributes.active_color = col
ar = sum(p.area for p in fd.polygons)
fu = np.empty(len(fd.loops) * 2)
fd.uv_layers[0].data.foreach_get("uv", fu)
fu = fu.reshape(-1, 3, 2)
ua = np.abs(np.cross(np.append(fu[:, 1] - fu[:, 0], np.zeros((len(fu), 1)), 1), np.append(fu[:, 2] - fu[:, 0], np.zeros((len(fu), 1)), 1))[:, 2]).sum() / 2
print("UV per metre", round(float(np.sqrt(ua / ar)), 3), "fur tris", len(fd.polygons))

# contact shadows, baked once (cloth over legs, plates over arms, under the chin);
# slow, so an existing file is kept: delete it to bake again
bpy.data.objects.remove(body)
AO = os.path.join(os.path.dirname(os.path.abspath(OUT)), "angada_ao.png")
if not os.path.exists(AO):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 24
    sc.world = bpy.data.worlds.new("w")
    sc.world.light_settings.distance = .25
    ao = bpy.data.images.new("ao", 1024, 1024)
    mt = fm.materials[0]
    nt = mt.node_tree.nodes.new("ShaderNodeTexImage")
    nt.image = ao
    mt.node_tree.nodes.active = nt
    fob.hide_render = True
    bpy.ops.object.select_all(action="DESELECT")
    full.select_set(True)
    bpy.context.view_layer.objects.active = full
    bpy.ops.object.bake(type="AO", margin=6)
    ao.filepath_raw = AO
    ao.file_format = "PNG"
    ao.save()
    mt.node_tree.nodes.remove(nt)
    fob.hide_render = False
for o in (full, fob, rig):
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True, export_animations=False,
                          export_tangents=True, export_vertex_color="ACTIVE", export_image_format="AUTO")
print("WROTE", OUT, "tris", len(fm.polygons), "tail length", round(TL * S, 2))
