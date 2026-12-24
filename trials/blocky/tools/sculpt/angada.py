"""Angada from the sculpted body: vanara face, fur, armour cut from the body's own
surface, one pose. Writes flat triangles with colours for the engine (angada.json)."""
import sys, os, json, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True)
from mathutils.kdtree import KDTree
import body

OUT = sys.argv[1]
M = 1.45
v, faces, bones, W = body.load({"caucasian-male-young": 1, "universal-male-young-maxmuscle-averageweight": M,
                                "male-young-maxmuscle-averageweight-idealproportions": 1.35})
used = np.unique(np.concatenate([np.array(f) for f in faces]))
N = len(v)
g = lambda p, c, r: np.exp(-(((p - np.array(c)) / np.array(r)) ** 2).sum(-1))

# --- the vanara face: a muzzle, a short flat nose, a heavy brow ---------------
eye = (bones["eye.L"][0] + bones["eye.L"][1]) / 2
ey, front = eye[1], v[used][np.abs(v[used][:, 0]) < .01]
front = front[(front[:, 1] > ey - .06) & (front[:, 1] < ey)][:, 2].max()  # tip of the nose
mz = g(v, (0, ey - .068, front - .02), (.036, .032, .055)); v[:, 2] += .036 * mz; v[:, 0] *= 1 + .24 * mz
ns = g(v, (0, ey - .035, front), (.016, .020, .022)); v[:, 2] -= .017 * ns; v[:, 0] *= 1 + .30 * ns
br = g(v, (0, ey + .020, front - .025), (.052, .009, .03)); v[:, 2] += .013 * br; v[:, 1] -= .006 * br
# hero proportions: broad shoulders and chest over a narrow waist
sh = np.clip((v[:, 1] - 1.12) / .22, 0, 1) * np.clip((1.52 - v[:, 1]) / .06, 0, 1)
wide = 1 + .07 * sh
v[:, 0] *= wide; v[:, 2] = v[:, 2] * (1 + .08 * sh)

# --- weights and normals of the full mesh ---------------------------------------
names = list(bones); idx = {n: i for i, n in enumerate(names)}
wm = np.zeros((N, len(names)), np.float32)
for n, l in W.items():
    if n in idx:
        for i, w in l: wm[int(i), idx[n]] += w
wm /= np.maximum(wm.sum(1, keepdims=True), 1e-6)
tri = np.array([t for f in faces for t in ([f[0], f[1], f[2]], [f[0], f[2], f[3]])[: len(f) - 2]])
nm = np.zeros_like(v); c = np.cross(v[tri[:, 1]] - v[tri[:, 0]], v[tri[:, 2]] - v[tri[:, 0]])
for k in range(3): np.add.at(nm, tri[:, k], c)
nm /= np.maximum(np.linalg.norm(nm, axis=1, keepdims=True), 1e-9)
nb = [[] for _ in range(N)]
for f in faces:
    for a, b in zip(f, f[1:] + f[:1]): nb[a].append(b); nb[b].append(a)
def smooth(x, mask, n):
    x = x.copy(); ids = np.where(mask)[0]
    for _ in range(n): x[ids] = np.array([x[nb[i]].mean(0) if nb[i] else x[i] for i in ids]) * .6 + x[ids] * .4
    return x
nm2 = smooth(nm, np.isin(np.arange(N), used), 5); nm2 /= np.maximum(np.linalg.norm(nm2, axis=1, keepdims=True), 1e-9)
isin_used = np.isin(np.arange(N), used)
part = lambda *ns: wm[:, [idx[n] for n in names if any(n.startswith(q) for q in ns)]].sum(1)
x, y, z = v.T
arm = part("upperarm", "lowerarm", "wrist", "finger", "metacarpal")
fore, hand = part("lowerarm"), part("wrist", "finger", "metacarpal")
leg = part("upperleg", "lowerleg", "foot", "toe")
headw = part("head", "jaw", "neck", "eye", "tongue", "oris", "levator", "orbicularis", "oculi", "risorius", "temporalis", "special0")

SKIN, FUR, FUR2 = (.80, .55, .37), (.47, .285, .165), (.36, .21, .12)
GOLD, GOLD2, RED, ORANGE = (.74, .455, .13), (.50, .27, .07), (.60, .07, .085), (.87, .36, .09)
DARK = (.06, .04, .035)
out = []  # [points, triangles, colours, metal, per-point weights]

def reduce(p, fs, n, keep=None, edge=0):
    """Collapse to about n triangles; the planes that remain follow the form."""
    ids = np.unique(np.concatenate([np.array(f) for f in fs])); rm = {a: i for i, a in enumerate(ids)}
    p = p.copy()
    if edge:
        cnt = {}
        for f in fs:
            for a, b in zip(f, f[1:] + f[:1]): cnt[frozenset((a, b))] = cnt.get(frozenset((a, b)), 0) + 1
        ring = {}
        for e, c in cnt.items():
            if c == 1: a, b = e; ring.setdefault(a, []).append(b); ring.setdefault(b, []).append(a)
        for _ in range(edge): p.__setitem__(list(ring), np.array([p[a] * .4 + .6 * p[ring[a]].mean(0) for a in ring]))
    me = bpy.data.meshes.new("m"); me.from_pydata(p[ids].tolist(), [], [[rm[a] for a in f] for f in fs])
    o = bpy.data.objects.new("o", me); bpy.context.scene.collection.objects.link(o)
    t = sum(len(f) - 2 for f in fs)
    d = o.modifiers.new("d", "DECIMATE"); d.ratio = min(1, n / t); d.use_symmetry = True; d.use_collapse_triangulate = True
    if keep is not None:
        vg = o.vertex_groups.new(name="k")
        for a in ids: vg.add([rm[a]], float(1 - keep[a]), "REPLACE")
        d.vertex_group = "k"; d.vertex_group_factor = 1.2
    m2 = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    P = np.array([a.co[:] for a in m2.vertices]); T = np.array([a.vertices[:] for a in m2.polygons])
    bpy.data.objects.remove(o); return P, T

def tree(p, ids):
    k = KDTree(len(ids))
    for i in ids: k.insert(p[i], int(i))
    k.balance(); return k
def skin(P, k): return wm[[k.find(q)[1] for q in P]]

def shell(sel, grow, n, col, metal=False, relax=0, thick=True):
    """A plate or cloth cut from the body's own surface and lifted off it."""
    fs = [f for f in faces if all(sel[a] for a in f)]
    p = v + nm2 * (grow[:, None] if isinstance(grow, np.ndarray) else grow)
    if relax: p = smooth(p, sel, relax)
    if not metal:  # each leg's cloth stays on its own side
        q = sel & (y < .90); p[q, 0] = np.where(v[q, 0] > 0, np.maximum(p[q, 0], .014), np.minimum(p[q, 0], -.014))
    P, T = reduce(p, fs, n, edge=14); k = tree(p, np.where(sel & np.isin(np.arange(N), used))[0])
    w = skin(P, k); mid = P[T].mean(1)
    cs = [col(m) if callable(col) else col for m in mid]
    out.append([P, T, cs, metal, w])
    if thick:  # turn the rim inward so that the edge has a thickness
        e = {}
        for t in T:
            for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])): e[(a, b)] = 1
        rim = [(a, b) for a, b in e if (b, a) not in e]
        nn = np.array([nm2[k.find(q)[1]] for q in P]); Q = np.vstack([P, P - nn * .016]); m = len(P)
        R = [t for a, b in rim for t in ((b, a, a + m), (b, a + m, b + m))]
        if R: out.append([Q, np.array(R), [np.array(cs[0]) * .8] * len(R), metal, np.vstack([w, w])])

# --- fur and skin -----------------------------------------------------------------
ishead = y > 1.52
face = np.exp(-((x / .050) ** 4)) * (z > front - .085) * (y > ey - .096) * (y < ey + .046)
fur_on = np.clip(1 - face * 1.6, 0, 1) * np.clip((y - (ey - .135)) / .05, 0, 1) * (headw > .5)
fur_on = smooth(fur_on[:, None], ishead & np.isin(np.arange(N), used), 4)[:, 0]
ear = (np.abs(x) > .072) & (np.abs(y - (ey - .005)) < .035) & (np.abs(z - .045) < .03)
fur_on[ear] = 0
p = v + nm2 * (fur_on * .015 + .012 * fur_on * np.clip((y - ey - .06) / .05, 0, 1))[:, None]
crest = g(p, (0, ey + .11, .02), (.05, .05, .09)); p[:, 1] += .012 * crest
calm = isin_used & (y > ey - .12) & (y < ey + .05) & (z > .04) & (np.linalg.norm(v[:, :2] * [1, 1] - np.stack([np.sign(x) * eye[0], np.full(N, eye[1])], 1), axis=1) > .017)
p = smooth(p, calm, 3)  # no small wrinkles: the planes of the face alone
P, T = reduce(p, faces, 2300, np.where(y > 1.5, .34, 0) + .30 * (hand > .5))
kb = tree(p, used); near = np.array([kb.find(m)[1] for m in P[T].mean(1)])
def bodycol(i):
    if headw[i] > .5 and y[i] > ey - .13:
        if fur_on[i] > .45: return FUR2 if z[i] < .02 else FUR
        return SKIN
    if hand[i] > .5 or part_foot[i] > .5: return SKIN
    if arm[i] > .5: return FUR if fore[i] < .5 else FUR2
    if leg[i] > .3 and y[i] > .60: return RED
    if leg[i] > .6: return FUR2
    return SKIN if nm[i][2] > .15 and abs(x[i]) < .13 else FUR
part_foot = part("foot", "toe")
out.append([P, T, [bodycol(i) for i in near], False, skin(P, kb)])
# a heavy dark brow, and the line of the mouth
def on_face(px, py, lift):
    near_ = [q for q in used if abs(abs(p[q][0]) - px) < .007 and abs(p[q][1] - py) < .007 and p[q][2] > .05]
    return max(p[q][2] for q in near_) + lift
hw = np.zeros((1, len(names))); hw[0, idx["head"]] = 1
for s in (1, -1):
    a = [(.009, .011, .020), (.030, .019, .033), (.053, .010, .021)]
    B = np.array([[s * px, ey + yy, on_face(px, ey + (lo_ + hi_) / 2, .006)] for px, lo_, hi_ in a for yy in (lo_, hi_)])
    B = np.vstack([B, B - [0, 0, .014]])
    F = [[0, 2, 3], [0, 3, 1], [2, 4, 5], [2, 5, 3], [0, 6, 8], [0, 8, 2], [2, 8, 10], [2, 10, 4], [1, 3, 9], [1, 9, 7], [3, 5, 11], [3, 11, 9]]
    if s < 0: F = [[i, k, j] for i, j, k in F]
    out.append([B, np.array(F), [FUR2] * 12, False, np.repeat(hw, 12, 0)])
# eyes: dark, deep under the brow
for s in (1, -1):
    c0 = np.array([eye[0] * s, ey - .001, eye[2] - .008])
    u = np.array([[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]]) * .0118 + c0
    F = np.array([[0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4], [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]])
    ww = np.zeros((6, len(names))); ww[:, idx["head"]] = 1; out.append([u, F, [DARK] * 8, False, ww])

# --- what he wears, cut from the body -------------------------------------------------
trunk = (arm < .45) & (leg < .5) & (headw < .5)
def plate(m): return GOLD2 if m[1] < 1.20 else GOLD
shell((arm < .52) & (headw < .35) & (y > 1.165) & (y < 1.455 + .02 * np.abs(x) / .1), .013, 230, plate, True, 2)
shell((y > .985) & (y < 1.075) & (arm < .3), .020, 90, lambda m: GOLD if m[1] > 1.0 else GOLD2, True, 3)
for s in (1, -1):
    fs = fore > .5
    along = ((v - bones["lowerarm01.L" if s > 0 else "lowerarm01.R"][0]) @ (lambda d: d / np.linalg.norm(d) ** 2)(bones["lowerarm02.L" if s > 0 else "lowerarm02.R"][1] - bones["lowerarm01.L" if s > 0 else "lowerarm01.R"][0]))
    shell((x * s > .2) & (arm > .5) & (along > .38) & (along < .93), .011, 64, GOLD, True, 2)
    up = "upperarm01.L" if s > 0 else "upperarm01.R"; lo = "upperarm02.L" if s > 0 else "upperarm02.R"
    d = bones[lo][1] - bones[up][0]; al = (v - bones[up][0]) @ (d / np.linalg.norm(d) ** 2)
    outer = nm2 @ np.array([s * .75, .62, 0.0])
    shell((x * s > .15) & (al < .44) & (y > 1.25) & (outer > .02) & (headw < .3), .030, 70, GOLD, True, 3)
    shell((x * s > .02) & (part("lowerleg") > .5) & (y < .165) & (y > .105), .012, 26, GOLD, True, 1)
flare = .018 + .075 * np.clip((1.03 - y) / .45, 0, 1) ** 1.2
shell(((np.abs(x) > .032) | (y > .90)) & (y > .565) & (y < 1.02) & (arm < .3) & (hand < .1), flare, 190, RED, False, 8)
for s in (1, -1): shell((x * s > .035) & (y > .485) & (y < .60) & (arm < .3) & (hand < .1), flare + .006, 34, ORANGE, False, 6)

# --- the pose: a foot up on a stone, leaning on the knee, the gada planted ---------------
def R(ax, a):
    ax = np.array(ax, float); ax /= np.linalg.norm(ax); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]])
    return np.eye(3) + math.sin(a) * K + (1 - math.cos(a)) * K @ K
def align(a, b):
    a = a / np.linalg.norm(a); b = np.array(b, float); b /= np.linalg.norm(b); c = np.cross(a, b); s = np.linalg.norm(c)
    return np.eye(3) if s < 1e-6 else R(c, math.atan2(s, a @ b))
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
extra = {"root": R(X, .10), "spine05": R(X, .15), "spine04": R(X, .17) @ R(Y, -.06), "spine03": R(X, .10) @ R(Y, -.08), "spine02": R(X, .08) @ R(Y, -.08), "spine01": R(X, .04),
         "neck01": R(X, -.14), "neck02": R(X, -.14) @ R(Y, .10), "head": R(X, -.18) @ R(Y, .16),
         "clavicle.R": R(Z, -.05), "shoulder01.L": R(Z, .04)}
aim = {"upperleg01.L": (.30, -.16, .94), "lowerleg01.L": (.05, -1, -.06), "upperleg01.R": (-.16, -.97, -.16), "lowerleg01.R": (-.10, -.95, -.30),
       "foot.L": (.10, -.30, 1), "foot.R": (-.45, -.42, .85),
       "upperarm01.L": (.40, -.80, .44), "lowerarm01.L": (-.40, -.30, .86), "wrist.L": (.05, -.42, .90),
       "upperarm01.R": (-.52, -.84, .10), "lowerarm01.R": (-.30, -.72, .62), "wrist.R": (-.02, -.45, .85)}
reach = {}
same = {"upperleg02", "lowerleg02", "upperarm02", "lowerarm02"}
D, Hd = {}, {}
def fk(n):
    if n in D: return
    h, t, pa = bones[n]
    if pa: fk(pa); base = D[pa]; Hd[n] = Hd[pa] + base @ (h - bones[pa][0])
    else: base = np.eye(3); Hd[n] = h.copy()
    d = base
    if n in extra: d = extra[n] @ base
    if n.startswith(("upperarm01", "lowerarm01")):  # both bones of the arm bend so that the wrist arrives where it should
        s = n[-1]; goal = GOAL[s]; up = n.startswith("upper")
        l1 = np.linalg.norm(bones["lowerarm01." + s][0] - bones["upperarm01." + s][0]); l2 = np.linalg.norm(bones["wrist." + s][0] - bones["lowerarm01." + s][0])
        if up:
            to = goal - Hd[n]; q = min(np.linalg.norm(to), (l1 + l2) * .995); to = to / np.linalg.norm(to); ca = (l1 * l1 + q * q - l2 * l2) / (2 * l1 * q)
            pole = np.array(POLE[s], float); pole -= to * (pole @ to); pole /= np.linalg.norm(pole)
            aim[n] = to * ca + pole * math.sqrt(max(0, 1 - ca * ca)); tip0 = bones["lowerarm01." + s][0]
        else: aim[n] = goal - Hd[n]; tip0 = bones["wrist." + s][0]
        d = align(base @ (tip0 - h), aim[n]) @ base
    elif n in aim:
        tip = bones[n[:-4] + "2" + n[-2:]][1] if n[:-2].endswith("01") and n[:-4] + "2" + n[-2:] in bones else t
        d = align(base @ (tip - h), aim[n]) @ base
    if n.startswith("finger"):
        s = n[-1]; lat = base @ (bones["finger2-1." + s][0] - bones["finger5-1." + s][0]); lat /= np.linalg.norm(lat)
        j = int(n[8]); curl = (1.15 if s == "R" else [.05, .16, .14][j - 1])
        if n.startswith("finger1"): curl = .35 if s == "R" else .05
        d = R(lat, curl * (1 if s == "R" else -1) * SIGN) @ base
    D[n] = d
POLE = {"L": (.75, .15, -.65), "R": (-.70, .05, -.70)}
for n in ("upperleg01.L", "lowerleg01.L"): fk(n)
knee = Hd["lowerleg01.L"]; GOAL = {"L": knee + np.array([-.03, .205, -.10]), "R": np.array([-.50, 1.07, .30])}
SIGN = float(os.environ.get("CURL", "1"))
for n in names: fk(n)
Dm = np.array([D[n] for n in names]); T0 = np.array([Hd[n] - D[n] @ bones[n][0] for n in names])
def pose(P, w): return np.einsum("nb,bij,nj->ni", w, Dm, P) + w @ T0
root = Hd["upperleg01.L"]

V, F, C, G = [], [], [], []
off = 0
for P, T, cs, metal, w in out:
    Q = pose(P, np.asarray(w, float)); V += Q.tolist(); F += (T + off).tolist(); C += [list(map(float, c)) for c in cs]; G += [int(metal)] * len(T); off += len(P)

def add(P, T, cs, metal=0):
    global off
    V.extend(np.asarray(P).tolist()); F.extend((np.asarray(T) + off).tolist()); C.extend([list(map(float, c)) for c in cs]); G.extend([metal] * len(T)); off += len(P)
def rings(rs, col, metal=0, cap=True):
    n = len(rs[0]); P = np.vstack(rs); T, cs = [], []
    for i in range(len(rs) - 1):
        for j in range(n):
            a, b = i * n + j, i * n + (j + 1) % n; T += [[a, b, b + n], [a, b + n, a + n]]; cc = col(i, j) if callable(col) else col; cs += [cc, cc]
    if cap:
        for j in range(1, n - 1): T += [[0, j + 1, j], [(len(rs) - 1) * n, (len(rs) - 1) * n + j, (len(rs) - 1) * n + j + 1]]; cs += [cs[0], cs[-1]]
    add(P, T, cs, metal)
def frame(d):
    d = d / np.linalg.norm(d); u = np.cross(d, (0, 1, 0) if abs(d[1]) < .9 else (1, 0, 0)); u /= np.linalg.norm(u); return u, np.cross(d, u)
def tube(path, rad, n, col, metal=0):
    path = np.array(path, float); rs = []
    for i, q in enumerate(path):
        u, w = frame(path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)])
        rs.append(np.array([q + rad[i] * (u * math.cos(a) + w * math.sin(a)) for a in np.arange(n) * 2 * math.pi / n]))
    rings(rs, col, metal)

# the fall of cloth in front, hanging from the belt between the legs
hp = lambda q: D["root"] @ (np.array(q) - bones["root"][0]) + Hd["root"]
grid = []
for i in range(7):
    t = i / 6; row = []
    for j in range(7):
        a = j / 6 * 2 - 1; q = hp([a * (.075 + .03 * t), 1.0, .165])
        row.append(q + np.array([0, -.50 * t - .03 * (1 - abs(a)) * (i == 6), .05 * math.sin(t * 2.2) + (.016 if j % 2 else -.004) * (.5 + t)]))
    grid.append(row)
P = np.array(grid).reshape(-1, 3); T, cs = [], []
for i in range(6):
    for j in range(6):
        a = i * 7 + j; T += [[a, a + 7, a + 8], [a, a + 8, a + 1]]; cs += [RED if i == 5 else ORANGE] * 2
T2 = [[a, c_, b] for a, b, c_ in T]; add(P, T + T2, cs + cs)
# a low crown: a band and one leaf-shaped plate
hd = lambda q: D["head"] @ (np.array(q) - bones["head"][0]) + Hd["head"]
def around(yy, grow, n=14):
    s = [i for i in used if abs(p[i][1] - yy) < .012 and abs(p[i][0]) < .12 and not ear[i]]; pts = p[s]; cz = (pts[:, 2].max() + pts[:, 2].min()) / 2; r = []
    for k in range(n):
        a = 2 * math.pi * (k + .5) / n; d = np.array([math.sin(a), math.cos(a)]); m = (pts[:, [0, 2]] - [0, cz]) @ d; r.append([d[0] * (m.max() + grow), yy, cz + d[1] * (m.max() + grow)])
    return np.array([hd(q) for q in r])
rings([around(ey + .036, .000), around(ey + .034, .007), around(ey + .056, .010), around(ey + .078, .006), around(ey + .080, -.004)], lambda i, j: GOLD2 if i == 1 else GOLD, 1, False)
for sx in (1, -1):
    for k_, hgt in ((.060, .052),):
        zz = [q for q in used if abs(p[q][0] - sx * k_) < .012 and abs(p[q][1] - ey - .06) < .012]; zf = max(p[q][2] for q in zz) + .008
        A = [hd(q) for q in ([sx * (k_ - .017), ey + .074, zf + .004], [sx * (k_ + .015), ey + .074, zf - .012], [sx * k_, ey + .078 + hgt, zf - .016])]
        add(np.array(A), [[0, 1, 2], [0, 2, 1]], [GOLD, GOLD], 1)
fz = p[(np.abs(p[:, 0]) < .012) & (np.abs(p[:, 1] - ey - .055) < .012)][:, 2].max() + .016
L = [hd(q) for q in ([-.034, ey + .046, fz - .010], [0, ey + .036, fz + .008], [.034, ey + .046, fz - .010], [.040, ey + .092, fz - .024], [0, ey + .175, fz - .040], [-.040, ey + .092, fz - .024], [0, ey + .090, fz + .002])]
add(np.array(L), [[0, 1, 6], [1, 2, 6], [2, 3, 6], [3, 4, 6], [4, 5, 6], [5, 0, 6], [0, 2, 1], [0, 3, 2], [0, 5, 3], [5, 4, 3]], [GOLD, GOLD, GOLD2, GOLD, GOLD, GOLD2] + [GOLD2] * 4, 1)
# tail
b0 = hp([0, 1.03, -.10]); path = [b0 + np.array(q) for q in ([0, 0, .05], [-.02, -.05, -.09], [-.07, -.16, -.20], [-.16, -.28, -.31], [-.29, -.35, -.38], [-.44, -.33, -.40], [-.56, -.22, -.38], [-.62, -.06, -.34], [-.61, .10, -.31], [-.54, .22, -.30])]
fine = []
for i in range(len(path) - 1):
    a, b, c_, d_ = path[max(i - 1, 0)], path[i], path[i + 1], path[min(i + 2, len(path) - 1)]
    for t in (0, .5): fine.append(.5 * (2 * b + (c_ - a) * t + (2 * a - 5 * b + 4 * c_ - d_) * t * t + (3 * b - a - 3 * c_ + d_) * t ** 3))
fine.append(path[-1]); tube(fine, np.linspace(.038, .020, len(fine)), 7, FUR)
e = path[-1]; d = np.array([.55, .80, .08]); tube([e - d * .02, e + d * .05, e + d * .12, e + d * .20, e + d * .27], [.022, .046, .052, .032, .003], 7, FUR2)

grip = [Hd[f"finger{k}-2.R"] for k in (2, 3, 4, 5)]; palm = np.mean(grip + [Hd["metacarpal2.R"], Hd["metacarpal4.R"]], 0)
axis = Hd["finger2-1.R"] - Hd["finger5-1.R"]
V = np.array(V)
json.dump({"v": np.round(V, 4).tolist(), "f": F, "c": C, "g": G, "palm": palm.tolist(), "axis": axis.tolist(), "foot_l": Hd["foot.L"].tolist(), "low": float(V[:, 1].min()), "foot_r": Hd["foot.R"].tolist()}, open(OUT, "w"))
print("triangles", len(F), "palm", palm.round(2), "axis", axis.round(2), "feet", Hd["foot.L"].round(2), Hd["foot.R"].round(2), "low", V[:, 1].min())
if len(sys.argv) > 2:  # a clay look before going to the engine
    import look
    def put(dx, turn):
        me = bpy.data.meshes.new("a"); me.from_pydata((V[:, [0, 2, 1]] * [1, -1, 1]).tolist(), [], F); at = me.color_attributes.new("c", "FLOAT_COLOR", "CORNER")
        for q, pl in enumerate(me.polygons):
            for li in pl.loop_indices: at.data[li].color = [q2 ** 2.2 for q2 in C[q]] + [1]
        for k, metal in enumerate((0, .6)):
            m = bpy.data.materials.new("m"); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]; a = m.node_tree.nodes.new("ShaderNodeVertexColor"); a.layer_name = "c"
            m.node_tree.links.new(a.outputs[0], b.inputs["Base Color"]); b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = .45 if k else .8; me.materials.append(m)
        me.polygons.foreach_set("material_index", G)
        o = bpy.data.objects.new("a", me); o.location.x = dx; o.rotation_euler.z = turn; bpy.context.scene.collection.objects.link(o)
    put(-.75, .35); put(.85, -.5)
    look.scene(None, (0, -5.2, 1.5), (0, 0, .95), lens=60, out=sys.argv[2], res=(1500, 1000), samples=24)
