"""Angada from the sculpted body: vanara face, fur, armour cut from the body's own
surface, one pose. Writes flat triangles with colours for the engine (angada.json)."""
import sys, os, json, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, numpy as np
bpy.ops.wm.read_factory_settings(use_empty=True)
from mathutils.kdtree import KDTree
import body, human, rakshasa, heroes

OUT = sys.argv[1]
# Who it is: the same way of building, other proportions, colours and clothes. Own designs.
WHO = os.environ.get("WHO", "angada")
BASE = {"m": 1.45, "extra": {}, "wide": 1.0, "female": False, "skin": (.84, .60, .43), "hair": (.125, .080, .062), "muzzle": (.90, .69, .53), "cloth": (.62, .05, .10), "trim": (.90, .40, .08),
        "gold": (.87, .56, .12), "beard": True, "stache": False, "tail": True, "crown": "tall", "plate": True, "collar": True, "low": .565, "sari": False, "sash": None, "thread": False,
        "heads": 1, "bear": False, "snout": 0.0, "ears": True, "holds": None, "quiver": False, "beads": True, "mark": None, "buckle": True, "bracers": True}
CAST = {
    "angada": {},
    "worker1": {"m": 1.2, "skin": (.80, .55, .38), "hair": (.24, .12, .07), "cloth": (.10, .22, .50), "beard": False, "crown": "hair", "plate": False, "collar": False, "snout": .010},
    "worker2": {"m": 1.35, "skin": (.70, .45, .29), "hair": (.33, .16, .07), "cloth": (.08, .38, .16), "crown": "hair", "plate": False, "collar": False, "snout": .010},
    "worker3": {"m": 1.1, "skin": (.86, .62, .44), "hair": (.16, .09, .06), "cloth": (.66, .08, .12), "beard": False, "crown": "hair", "plate": False, "snout": .008},
    "hanuman": {"mark": (.80, .12, .06), "m": 1.85, "wide": 1.05, "skin": (.80, .53, .30), "hair": (.42, .21, .09), "muzzle": (.88, .50, .36), "cloth": (.88, .36, .05), "trim": (.66, .06, .08), "beard": False, "plate": False, "sash": (.66, .06, .08), "snout": .014, "holds": "gada"},
    "sugriva": {"m": 1.35, "skin": (.72, .46, .29), "hair": (.30, .13, .06), "muzzle": (.84, .60, .43), "cloth": (.05, .34, .16), "trim": (.87, .56, .12), "snout": .008, "holds": "gada"},
    "jambavan": {"m": 1.5, "extra": {"universal-male-young-maxmuscle-maxweight": .55}, "wide": 1.06, "skin": (.20, .135, .105), "hair": (.13, .088, .072), "muzzle": (.55, .38, .26), "cloth": (.03, .27, .32), "trim": (.87, .56, .12),
                 "tail": False, "crown": "band", "plate": False, "sash": (.80, .50, .10), "bear": True, "snout": .075, "ears": False, "collar": False},
    "rama": {"mark": (.95, .72, .20), "m": 1.05, "skin": (.62, .42, .31), "muzzle": (.62, .42, .31), "cloth": (.93, .47, .07), "trim": (.72, .16, .06), "beard": False, "tail": False, "crown": "bun", "plate": False, "low": .20, "sash": (.93, .47, .07), "ears": False, "holds": "bow", "quiver": True},
    "lakshmana": {"mark": (.80, .16, .08), "m": .95, "skin": (.86, .62, .45), "muzzle": (.86, .62, .45), "cloth": (.88, .30, .06), "trim": (.95, .66, .14), "beard": False, "tail": False, "crown": "bun", "plate": False, "low": .20, "sash": (.95, .66, .14), "ears": False, "holds": "bow", "quiver": True},
    "sita": {"female": True, "skin": (.86, .62, .45), "muzzle": (.86, .62, .45), "cloth": (.86, .25, .07), "trim": (.95, .66, .14), "beard": False, "tail": False, "crown": "veil", "plate": False, "mark": (.72, .06, .05), "sari": True, "sash": (.93, .36, .08), "ears": False},
    "chapala": {"female": True, "skin": (.70, .44, .28), "hair": (.27, .13, .07), "muzzle": (.84, .58, .42), "cloth": (.10, .40, .30), "trim": (.95, .66, .14), "beard": False, "crown": "tuft", "plate": False, "snout": .006, "holds": "spear"},
    "kumbhakarna": {"beads": False, "clean": True, "m": 1.9, "extra": {"universal-male-young-maxmuscle-maxweight": 1.35}, "wide": 1.22, "belly": .25, "skin": (.70, .56, .47), "hair": (.19, .165, .165), "muzzle": (.66, .48, .37), "cloth": (.05, .15, .60), "trim": (.70, .04, .16), "stache": True, "tail": False,
                    "crown": "hair", "low": .13, "ears": False, "mantle": True, "front": 1.62, "shoes": (.30, .13, .08), "ash": True},
    "ravana": {"m": 1.9, "extra": {"universal-male-young-maxmuscle-maxweight": .15}, "wide": 1.10, "skin": (.60, .44, .36), "hair": (.06, .04, .045), "muzzle": (.60, .44, .36), "cloth": (.55, .045, .085), "trim": (.16, .19, .33), "beard": False, "stache": True, "tail": False, "low": .16, "heads": 10, "ears": False, "holds": "sword", "mantle": True, "front": 1.55, "shoes": (.34, .12, .08)},
}
CAST.update(rakshasa.CAST); human.LOOK.update(rakshasa.LOOK); human.PAINT = rakshasa.face; CAST.update(heroes.CAST); human.LOOK.update(heroes.LOOK); human.APE, human.TINT = heroes.ape, heroes.tint
O = {**BASE, **CAST[WHO]}
HUMAN = WHO in human.LOOK  # people have heads cut from the sculpt itself (human.py)
CALM = WHO in ("rama", "lakshmana", "sita")  # gentle faces: level brows, open eyes, the start of a smile
if os.environ.get("EMPTY"): O["holds"] = None  # for a figure of the game that is given its weapon there
RIG = os.environ.get("RIG")  # a path: write him standing at rest, bound to the bones of the game's own Angada
M = 1.45
M = O["m"]
v, faces, bones, W = body.load({"caucasian-female-young": 1, "female-young-averagemuscle-averageweight-idealproportions": 1.0} if O["female"] else
                               {"caucasian-male-young": 1, "universal-male-young-maxmuscle-averageweight": M, "male-young-maxmuscle-averageweight-idealproportions": 1.35, **O["extra"]})
k_ = 1.5863 / ((bones["eye.L"][0] + bones["eye.L"][1]) / 2)[1] if WHO != "angada" else 1.0  # everyone to Angada's height of eye, so that one set of heights fits all
v *= k_; bones = {n: (a * k_, b * k_, p) for n, (a, b, p) in bones.items()}; v0 = v.copy()
used = np.unique(np.concatenate([np.array(f) for f in faces]))
N = len(v)
g = lambda p, c, r: np.exp(-(((p - np.array(c)) / np.array(r)) ** 2).sum(-1))

# --- the vanara face: a muzzle, a short flat nose, a heavy brow ---------------
eye = (bones["eye.L"][0] + bones["eye.L"][1]) / 2
ey, front = eye[1], v[used][np.abs(v[used][:, 0]) < .01]
front = front[(front[:, 1] > ey - .06) & (front[:, 1] < ey)][:, 2].max()  # tip of the nose
mz = g(v, (0, ey - .068, front - .02), (.036, .032, .055)); mz = mz * (not HUMAN); v[:, 2] += .036 * mz; v[:, 0] *= 1 + .24 * mz
ns = g(v, (0, ey - .035, front), (.016, .020, .022)); ns = ns * (not HUMAN); v[:, 2] -= .017 * ns; v[:, 0] *= 1 + .30 * ns
br = g(v, (0, ey + .020, front - .025), (.052, .009, .03)); br = br * (not HUMAN); v[:, 2] += .013 * br; v[:, 1] -= .006 * br
# hero proportions: broad shoulders and chest over a narrow waist
sh = np.clip((v[:, 1] - 1.12) / .22, 0, 1) * np.clip((1.52 - v[:, 1]) / .06, 0, 1)
if O["female"]: sh = sh * 0
wide = (1 + .07 * sh) * (1 + (O["wide"] - 1) * np.clip((v[:, 1] - .9) / .3, 0, 1) * np.clip((1.52 - v[:, 1]) / .06, 0, 1))
v[:, 0] *= wide; v[:, 2] = v[:, 2] * (1 + .08 * sh)
if O.get("belly"):  # a belly that hangs over the belt
    big = O["belly"] > .2; b_ = g(v, (0, 1.10 if big else 1.08, .10), (.23, .165, .18) if big else (.17, .12, .16)) * (np.abs(v[:, 0]) < .30); v[:, 2] += O["belly"] * b_
    v[:, 0] *= 1 + (1.15 if big else 1.6) * O["belly"] * np.exp(-((v[:, 1] - 1.08) / (.17 if big else .11)) ** 2) * (np.abs(v[:, 0]) < .30); v[:, 1] -= .25 * O["belly"] * b_
if O.get("gaunt"):  # skin over bones
    b_ = np.exp(-((v[:, 1] - 1.10) / .085) ** 2) * (np.abs(v[:, 0]) < .22); v[:, 0] *= 1 - .16 * b_; v[:, 2] *= 1 - .24 * b_
# men and women as Valmiki describes them (Sundara Kanda 35 and 15): his broad shoulders and firm waist, her slender waist
if HUMAN:
    bell = lambda c_, r_: np.exp(-((v[:, 1] - c_) / r_) ** 2) * (np.abs(v[:, 0]) < .24)
    if O["female"]: v[:, 0] *= 1 - .15 * bell(1.12, .085) + .05 * bell(.93, .09); v[:, 2] *= 1 - .08 * bell(1.12, .085)
    elif WHO in ("rama", "lakshmana"): v[:, 0] *= (1 + .06 * sh) * (1 - .05 * bell(1.10, .09)); v[:, 2] *= 1 + .05 * sh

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

SKIN, HAIR, MUZZLE = O["skin"], O["hair"], O["muzzle"]
HAIR2 = tuple(np.array(HAIR) * .70)
GOLD, GOLD2, RED, ORANGE = O["gold"], (.72, .40, .07), O["cloth"], O["trim"]
LOW = O["low"]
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

SOFT = False  # narrow bands: faces that lie half in them count
def shell(sel, grow, n, col, metal=False, relax=0, thick=True, hold=None):
    """A plate or cloth cut from the body's own surface and lifted off it."""
    fs = [f for f in faces if (sum(sel[a] for a in f) * 2 >= len(f) if SOFT else all(sel[a] for a in f))]
    if SOFT: sel = np.isin(np.arange(N), np.array([a for f in fs for a in f])); fs = fs if len(fs) > 3 else []
    if not fs: return
    p = v + nm2 * (grow[:, None] if isinstance(grow, np.ndarray) else grow)
    if relax: p = smooth(p, sel, relax)
    if not metal:  # each leg's cloth stays on its own side
        q = sel & (y < .90); p[q, 0] = np.where(v[q, 0] > 0, np.maximum(p[q, 0], .014), np.minimum(p[q, 0], -.014))
    P, T = reduce(p, fs, n, edge=14); k = tree(p, np.where(sel & np.isin(np.arange(N), used))[0])
    w = skin(P, k); mid = P[T].mean(1)
    cs = [col(m) if callable(col) else col for m in mid]
    out.append([P, T, cs, metal, w, hold])
    if thick:  # turn the rim inward so that the edge has a thickness
        e = {}
        for t in T:
            for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])): e[(a, b)] = 1
        rim = [(a, b) for a, b in e if (b, a) not in e]
        nn = np.array([nm2[k.find(q)[1]] for q in P]); Q = np.vstack([P, P - nn * .016]); m = len(P)
        R = [t for a, b in rim for t in ((b, a, a + m), (b, a + m, b + m))]
        if R: out.append([Q, np.array(R), [np.array(cs[0]) * .8] * len(R), metal, np.vstack([w, w]), hold])

# --- the body in large planes; head and hands are designed further down -----------------
v += nm2 * (-.45 if O["sari"] else 0 if O["female"] else 1) * (.009 * arm * (1 - hand) + .005 * part("lowerleg") + O.get("buff", 0) * (.075 * part("upperarm") + .055 * part("lowerarm") + (.085 + O.get("legs", 0)) * part("upperleg") + (.060 + O.get("legs", 0) * .8) * part("lowerleg") + .100 * np.clip((v[:, 1] - 1.12) / .12, 0, 1) * np.clip((1.47 - v[:, 1]) / .05, 0, 1) * (part("upperarm", "lowerarm") < .3)))[:, None]; x, y, z = v.T  # sturdier limbs
for s_, sg_ in (("L", 1), ("R", -1)):  # the forearm of a heavy man leads to his wrist, not past it
    E_, W0_ = np.array(bones["lowerarm01." + s_][0]), np.array(bones["wrist." + s_][0]); ax_ = W0_ - E_; t_ = (v - E_) @ ax_ / (ax_ @ ax_); on_ = (part("lowerarm", "wrist", "finger", "metacarpal") > .5) & (v[:, 0] * sg_ > 0); ring_ = v[on_ & (np.abs(t_ - .97) < .05)]
    if len(ring_): off_ = (ring_.max(0) + ring_.min(0)) / 2 - W0_; off_ -= ax_ * (off_ @ ax_) / (ax_ @ ax_); v -= off_ * (np.clip((t_ - .15) / .75, 0, 1) ** 1.5 * on_)[:, None]
x, y, z = v.T
if O.get("paw"):  # a bear's: thick to the wrist and the ankle, on broad feet
    v += nm2 * (.018 * part("lowerarm") * (1 - hand) + .020 * part("upperarm") + .026 * part("lowerleg"))[:, None]; w_ = part("foot", "toe")
    for s in (1, -1):
        m_ = (v[:, 0] * s > 0); c_ = bones["foot.L" if s > 0 else "foot.R"][0]; v[m_, 0] += ((v[:, 0] - c_[0]) * .50 * w_)[m_]; v[m_, 2] += ((v[:, 2] - c_[2]) * .30 * w_)[m_]; v[m_, 1] += (np.maximum(v[:, 1], 0) * .35 * w_)[m_]
    x, y, z = v.T
bare = smooth(v, isin_used & (headw < .6), 2)
gone = ((y > ey - .112) & (headw > .5)) | (hand > .5)
if O["sari"]: gone |= (y > .10) & (y < .985) & (arm < .3) & (hand < .1) | (y < .12) & (z < bones["foot.L"][0][2] + .035)  # under the skirt
# hollows between the muscles lie a little darker, ridges a little lighter
sunk = np.array([((v[nb[i]].mean(0) - v[i]) @ nm[i]) / (np.linalg.norm(v[nb[i]] - v[i], axis=1).mean() + 1e-9) if nb[i] else 0 for i in range(N)]); sunk = smooth(sunk, isin_used, 2)
relief = lambda i, c: tuple(np.clip(np.array(c) * (1 - np.clip(sunk[i] * 2.6, -.07, .30)), 0, 1))
P, T = reduce(bare, [f for f in faces if not all(gone[a] for a in f)], O.get("planes", 1900) if (O.get("rak") or {}).get("hero") else 1000)
kb = tree(bare, used); near = np.array([kb.find(m)[1] for m in P[T].mean(1)])
wm_part = (part("lowerarm") + part("lowerleg") + part("upperarm") * (z < -.0)) > .5
if O["sari"]:  # nothing of her shows through a seam of the cloth: under it she is painted in its colour
    under = lambda s_: (lambda a, b: (v - a) @ ((b - a) / ((b - a) @ (b - a))))(bones["upperarm01." + s_][0], bones["lowerarm01." + s_][0])
    clad = (headw < .62) & (y > .90) & (y < 1.44) & ((arm < .60) | ((np.where(x > 0, under("L"), under("R")) < .50) & (y > 1.15)))
def bodycol(i): return ORANGE if O["sari"] and clad[i] else tuple(np.array(O["fur"]) * (1 - .10 * (i % 2))) if O.get("fur") and (wm_part[i] or (z[i] < -.030 and arm[i] < .5 and y[i] > .95)) and not (leg[i] > .3 and y[i] > LOW + .035) else RED if (leg[i] > .3 or y[i] < .96 and arm[i] < .3 and hand[i] < .1) and y[i] > LOW + .035 and not O["sari"] else SKIN  # seat and knees too: nothing shows where the cloth parts in a deep bend
out.append([P, T, [relief(i, bodycol(i)) for i in near], False, skin(P, kb)])

# --- what he wears, cut from the body -------------------------------------------------
# the breastplate, a collar over it, the belt; arms stay bare but for a band and a bracer
torso = (arm < .40) & (headw < .62)
if O.get("cuirass"):  # one breastplate from the collar to the belt, smooth over the muscle; it bends with the spine
    shell(torso & (y > 1.035) & (y < 1.475), .020, 190, lambda m: GOLD2 if abs(m[1] - 1.165) < .012 or abs(m[1] - 1.095) < .012 else GOLD, True, 6)
elif O["plate"]: shell(torso & (y > 1.175) & (y < 1.475), .012 if not (O.get("rak") or {}).get("lames") else .030, 150, lambda m: GOLD2 if m[1] < 1.20 else GOLD, True, 3 if not O.get("clean") else 5)
if O["sari"]:  # her cloth covers her from the collar to the hips, with short sleeves
    reach = lambda s_: (lambda a, b: (v - a) @ ((b - a) / ((b - a) @ (b - a))))(bones["upperarm01." + s_][0], bones["lowerarm01." + s_][0])
    short = np.where(x > 0, reach("L"), reach("R")) < .52
    shell((headw < .62) & (y > .93) & (y < 1.435) & ((arm < .55) | (short & (y > 1.2))) & (leg < .75), .009, 420, ORANGE, False, 5)
elif O["female"]: shell((arm < .55) & (headw < .62) & (y > 1.165) & (y < 1.435), .010, 220, RED, False, 8)  # a blouse
if O["collar"]: shell((arm < .62) & (headw < .75) & (y > (1.405 if O["plate"] else 1.425)) & (y < 1.500), O.get("lie", .024 if O["plate"] else .016), 76, GOLD, True, 3 if not O.get("clean") else 5)
slant = lambda k, m: x * k + (y - 1.27) * m  # a band from one shoulder to the other hip
if O["sash"]: shell(torso & (np.abs(slant(.80, -.60)) < (.085 if O["female"] else .060)) & (y > 1.0) & (y < 1.49), .026, 170 if O["female"] else 110, O["sash"], False, 14 if O["female"] else 4)
if O["thread"]: shell(torso & (np.abs(slant(.80, -.60)) < .026) & (y > 1.0) & (y < 1.49), .016, 70, (.93, .88, .76), False, 2)
if O.get("mantle"):  # gold over both shoulders, down to the arm rings, and a broad belt
    cap = np.maximum(np.where(x > 0, (lambda a, b: (v - a) @ ((b - a) / ((b - a) @ (b - a))))(bones["upperarm01.L"][0], bones["lowerarm01.L"][0]), 0), np.where(x < 0, (lambda a, b: (v - a) @ ((b - a) / ((b - a) @ (b - a))))(bones["upperarm01.R"][0], bones["lowerarm01.R"][0]), 0))
    shell((headw < .72) & (y > 1.33) & (y < 1.50) & (cap < .40) & (part("lowerarm") < .1), .026, 130, GOLD, True, 4)
    if O.get("clean"):  # one whole girdle round a great belly
        lv_ = (.962, .985, 1.030, 1.075, 1.098); gr = []; an_ = np.arange(24) * 2 * math.pi / 24
        for yy_, li in zip(lv_, (.012, .040, .046, .040, .012)):
            B_ = v[isin_used & (np.abs(y - yy_) < .022) & (arm < .12) & (hand < .05)]; cz_ = (B_[:, 2].max() + B_[:, 2].min()) / 2; r_ = np.array([(B_[:, 0] * math.sin(a) + (B_[:, 2] - cz_) * math.cos(a)).max() for a in an_]); gr.append([[math.sin(a) * (k_ + li) * .985, yy_, cz_ + math.cos(a) * (k_ + li) * .985] for a, k_ in zip(an_, r_)])
        P_ = np.array(gr).reshape(-1, 3); T_ = [t for i in range(4) for k_ in range(24) for t in ([i * 24 + k_, i * 24 + (k_ + 1) % 24, i * 24 + 24 + (k_ + 1) % 24], [i * 24 + k_, i * 24 + 24 + (k_ + 1) % 24, i * 24 + 24 + k_])]
        out.append([P_, np.array(T_), [np.array(GOLD2) * (.92 + .16 * ((q_ // 2) % 2)) for q_ in range(len(T_))], True, skin(P_, kb)])
    else: shell((y > .955) & (y < 1.10) & (arm < .3) & (hand < .1), .030, 80, GOLD2, True, 5 if not O.get("clean") else 11)
if O.get("shoes"):
    for s in (1, -1): shell((x * s > .02) & (part("foot", "toe") > .4) & (y < .11), .012, 90, O["shoes"], False, 3)
shell((y > (1.015 if O["sari"] else .985)) & (y < (1.062 if O["sari"] else 1.075)) & (arm < .3), .017 if O["sari"] else .020, 70, GOLD, True, 3)
for s in (1, -1):
    along = ((v - bones["lowerarm01.L" if s > 0 else "lowerarm01.R"][0]) @ (lambda d: d / np.linalg.norm(d) ** 2)(bones["lowerarm02.L" if s > 0 else "lowerarm02.R"][1] - bones["lowerarm01.L" if s > 0 else "lowerarm01.R"][0]))
    shell((x * s > .2) & (arm > .5) & (along > (.78 if O["female"] else .58 if O.get("paw") else .38)) & (along < .97), .011, 48, GOLD, True, 2)
    shell((x * s > .02) & (part("lowerleg") > .5) & (y < .165) & (y > .105), .012, 26, GOLD, True, 1)
flare = .018 + (.075 if not O.get("slim") else .034) * np.clip((1.03 - y) / .45, 0, 1) ** 1.2 if LOW > .4 else .012 + .030 * np.clip((1.03 - y) / .30, 0, 1) * np.clip((y - .05) / .45, .25, 1)
if not O["sari"]:
    shell(((np.abs(x) > .032) | (y > .90)) & (y > LOW) & (y < 1.02) & (arm < .3) & (hand < .1), flare, 190 if LOW > .4 else 300, RED, False, 8,
          hold=(lambda p_: (p_[1] - LOW - .06) / (.94 - LOW)) if LOW > .4 else (lambda p_: 1 if p_[1] > .93 or p_[1] < LOW + .045 else .10 + .5 * max(0, (p_[1] - .80) / .13)))
    for s in (1, -1) if not (O.get("rak") or {}).get("swag") else (): shell((x * s > .035) & (y > LOW - .08) & (y < LOW + .035) & (arm < .3) & (hand < .1), flare + .006, 34, ORANGE, False, 6)

if O.get("rak"):
    SOFT = True; rakshasa.dress(globals()); SOFT = False
# --- ornament that lies on the body: a string of beads, a pendant, the clasp of the belt
fr = np.where(isin_used & (arm < .3) & (z > 0) & (y > .9) & (y < 1.52))[0]
def on_chest(px, py, lift):
    top_ = max((c_ for c_ in (human.cast(np.asarray(P_), np.asarray(T_), px, py) for P_, T_, *_ in WORN) if c_ == c_), default=None)  # what he wears there: the string lies on the armour, not in it
    if top_ is not None: return np.array([px, py, top_ + lift])
    d = (x[fr] - px) ** 2 + (y[fr] - py) ** 2; q = fr[np.argsort(d)[:6]]; return np.array([px, py, z[q[:3] if HUMAN else q].max() + lift])
WORN = list(out)
def stud(c, r_, dz, col, n=6, metal=True):  # a cut stone: a flat pyramid of n sides
    P = np.array([c + [math.sin(a) * r_[0], math.cos(a) * r_[1], 0] for a in np.arange(n) * 2 * math.pi / n] + [c + [math.sin(a) * r_[0] * .5, math.cos(a) * r_[1] * .5, dz] for a in np.arange(n) * 2 * math.pi / n] + [c + [0, 0, dz * 1.15]])
    T = [t for k in range(n) for t in ((k, k + n, (k + 1) % n + n), (k, (k + 1) % n + n, (k + 1) % n), (k + n, 2 * n, (k + 1) % n + n))]
    out.append([P, np.array(T), [np.array(col) * (.85 + .15 * (i % 2)) for i in range(len(T))], metal, skin(P, kb)])
over_ = .003
if O["beads"] and not O["sari"]:
    for wide_, low_, r0, col in ((.100 if HUMAN else .115, .235, .0105, (.36, .13, .06)), (.080 if HUMAN else .090, .135, .0095, GOLD)):
        for t in np.linspace(-1, 1, 23 if HUMAN else 17): stud(on_chest(wide_ * t, 1.445 - low_ * (1 - abs(t) ** 1.7), over_), (r0, r0), r0, col, 5, col == GOLD)
    stud(on_chest(0, 1.445 - .165, over_), (.024, .032), .016, GOLD); stud(on_chest(0, 1.445 - .165, over_ + .010), (.011, .016), .014, (.70, .05, .08), 6)
if O["buckle"]:
    c_ = on_chest(0, 1.030, .002); stud(c_, (.060, .044), .020, GOLD, 8); stud(c_ + [0, 0, .012], (.022, .020), .018, (.70, .05, .08), 6)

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
knee = Hd["lowerleg01.L"]; thigh = knee - Hd["upperleg01.L"]; thigh /= np.linalg.norm(thigh)
over = np.array([.10, 1, 0.]) - thigh * (np.array([.10, 1, 0.]) @ thigh); over /= np.linalg.norm(over)
GOAL = {"L": knee + over * .150 - thigh * .135, "R": np.array([-.47, 1.02, .24])}
SIGN = float(os.environ.get("CURL", "1"))
for n in names: fk(n)
Dm = np.array([D[n] for n in names]); T0 = np.array([Hd[n] - D[n] @ bones[n][0] for n in names])
if RIG:
    J = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "game_rest.json"))); J = {k: np.array(q) for k, q in J.items()}
    hip0 = (bones["upperleg01.L"][0] + bones["upperleg01.R"][0]) / 2; neck0 = bones["neck01"][0]; arm0 = bones["upperarm01.L"][0]
    SHIFT = 0.0; sy = (J["DEF-neck"][1] - J["DEF-thigh.L"][1]) / (neck0[1] - hip0[1]); 
    if O["female"]:  # narrower shoulders than the skeleton has: the arms move in, and the game is told how far
        SHIFT = float(J["DEF-upper_arm.L"][0] - arm0[0] * sy * (.95 if O["sari"] else 1.04))
        for n_ in J:
            if any(q in n_ for q in ("upper_arm", "forearm", "hand", "f_", "thumb", "palm")) and "cloth" not in n_: J[n_] = J[n_] - [SHIFT if n_.endswith(".L") else -SHIFT, 0, 0]
    S_ = np.array([J["DEF-upper_arm.L"][0] / arm0[0], sy, sy]); BIG = sy
    trunk0 = lambda q: (np.asarray(q) - hip0) * S_ + [0, J["DEF-thigh.L"][1], J["DEF-thigh.L"][2]]
    seg = {}
    for sd in "LR":
        k = "." + sd
        for a, b, ga, gb in (("upperarm01", "lowerarm01", "upper_arm", "forearm"), ("lowerarm01", "wrist", "forearm", "hand"), ("upperleg01", "lowerleg01", "thigh", "shin"), ("lowerleg01", "foot", "shin", "foot")):
            A, B, U, V_ = bones[a + k][0], bones[b + k][0], J["DEF-" + ga + k], J["DEF-" + gb + k]
            d0 = (B - A) / np.linalg.norm(B - A); st = np.linalg.norm(V_ - U) / np.linalg.norm(B - A)
            Mx = align(d0, V_ - U) @ (np.eye(3) * BIG + (st - BIG) * np.outer(d0, d0)); seg[a[:-2] + k] = (Mx, U - Mx @ A)
        A = bones["foot" + k][0]; seg["foot" + k] = seg["toe" + k] = (np.eye(3) * BIG, J["DEF-foot" + k] - BIG * A)
        seg["wrist" + k] = seg["lowerarm" + k]
    for i, n in enumerate(names):
        sd = n[-2:]; key = next((q for q in ("upperarm", "lowerarm", "upperleg", "lowerleg", "foot", "toe") if n.startswith(q)), "wrist" if n.startswith(("wrist", "finger", "metacarpal")) else None)
        if key: Dm[i], T0[i] = seg[key + sd]
        else: Dm[i] = np.diag(S_); T0[i] = trunk0([0, 0, 0])
        Hd[n] = Dm[i] @ bones[n][0] + T0[i]; D[n] = Dm[i]
    D["head"] = np.eye(3) * BIG; Hd["head"] = trunk0(bones["head"][0])
    # which of the game's bones each of these bones belongs to
    GB = list(J) + (["pad.L", "pad.R"] if (O.get("rak") or {}).get("lion") else []); gi = {n: i for i, n in enumerate(GB)}
    def rebind(P, w):
        out_ = np.zeros((len(P), len(GB))); w = np.asarray(w, float); mid_ = np.zeros(len(P))
        for i, n in enumerate(names):
            sd = n[-2:]; t = next((g_ for q, g_ in (("upperarm", "DEF-upper_arm"), ("lowerarm", "DEF-forearm"), ("wrist", "DEF-hand"), ("finger", "DEF-hand"), ("metacarpal", "DEF-hand"), ("upperleg", "DEF-thigh"), ("lowerleg", "DEF-shin"), ("foot", "DEF-foot"), ("toe", "DEF-toe"), ("clavicle", "DEF-shoulder"), ("shoulder01", "DEF-shoulder")) if n.startswith(q)), None)
            if t: out_[:, gi[t + sd]] += w[:, i]
            elif n in ("root", "neck01", "neck02", "neck03") or n.startswith(("spine", "pelvis", "breast")): mid_ += w[:, i]
            else: out_[:, gi["DEF-head"]] += w[:, i]
        ch = ["DEF-hips", "DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-neck", "DEF-head"]; ys = np.array([(J[a][1] + J[b][1]) / 2 for a, b in zip(ch, ch[1:] + ["DEF-head"])]); ys[-1] = 1.80
        for q in range(len(P)):
            if mid_[q] > 0:
                k = int(np.clip(np.searchsorted(ys, P[q][1]) - 1, 0, 4)); t = np.clip((P[q][1] - ys[k]) / (ys[k + 1] - ys[k]), 0, 1); out_[q, gi[ch[k]]] += mid_[q] * (1 - t); out_[q, gi[ch[k + 1]]] += mid_[q] * t
        return out_
    BW = []
def pose(P, w): return np.einsum("nb,bij,nj->ni", w, Dm, P) + w @ T0
root = Hd["upperleg01.L"]

V, F, C, G = [], [], [], []
off = 0
CLOTH = []  # what hangs and swings: first and last triangle, first and last point, how firmly each point is held (poly_cloth.gd)
def cloth(n_v, n_f, hold, kind=""): CLOTH.append([n_f, len(F), n_v, off, np.round(np.clip(hold, 0, 1), 3).tolist(), kind])
for P, T, cs, metal, w, *more in out:
    n_v, n_f = off, len(F)
    Q = pose(P, np.asarray(w, float)); V += Q.tolist(); F += (T + off).tolist(); C += [list(map(float, c)) for c in cs]; G += [int(metal)] * len(T); off += len(P)
    if RIG: BW.append(rebind(Q, w))
    if more and more[0]: cloth(n_v, n_f, [more[0](p_) for p_ in P])

BIND = "DEF-head"
def chain(ch):  # a hanging or trailing thing follows the two nearest bones of its chain
    pts = np.array([J[c] for c in ch])
    def of(P):
        o = np.zeros((len(P), len(GB)))
        for q, p_ in enumerate(np.asarray(P)):
            d = np.linalg.norm(pts - p_, axis=1); a, b = np.argsort(d)[:2]; t = d[b] / (d[a] + d[b] + 1e-9); o[q, gi[ch[a]]] += t; o[q, gi[ch[b]]] += 1 - t
        return o
    return of
def add(P, T, cs, metal=0):
    global off
    if RIG:
        if callable(BIND): BW.append(BIND(P))
        else: o = np.zeros((len(P), len(GB))); o[:, gi[BIND]] = 1; BW.append(o)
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

# a band round each upper arm, measured on the posed arm itself
dense = pose(bare, wm)
for s in "LR":
    BIND = "DEF-upper_arm." + s; A, B = Hd["upperarm01." + s], Hd["lowerarm01." + s]; d = B - A; L_ = np.linalg.norm(d); d /= L_; u, w = frame(d)
    near_ = dense[isin_used & (part("upperarm") > .6) & (x * (1 if s == "L" else -1) > 0)]; t = (near_ - A) @ d / L_; rs = []
    for tt, g_ in ((.50, .003), (.50, .013), (.57, .017), (.66, .013), (.66, .003)):
        pts = near_[np.abs(t - tt) < .05] - A; mid_a = pts - np.outer(pts @ d, d); mid_a = (mid_a.max(0) + mid_a.min(0)) / 2; pts = pts - mid_a; ring = []  # round the middle of the arm, not its bone
        if (O.get("rak") or {}).get("hero"):  # it lies close on the arm all the way round
            pts = near_[np.abs(t - tt) < .030] - A - mid_a; pts = pts - np.outer(pts @ d, d); far_ = np.linalg.norm(pts, axis=1) + 1e-9
            es = [u * math.cos(a) + w * math.sin(a) for a in np.arange(14) * 2 * math.pi / 14]; ra = np.array([far_[(pts @ e) / far_ > .92].max() if ((pts @ e) / far_ > .92).any() else np.median(far_) for e in es]); ra = np.maximum(ra, (np.roll(ra, 1) + np.roll(ra, -1)) / 2)
            rs.append(np.array([A + mid_a + d * L_ * tt + e * (k + (g_ - .003) * .8 - .004 * (g_ < .005)) for e, k in zip(es, ra)])); continue
        for a in np.arange(9) * 2 * math.pi / 9:
            e = u * math.cos(a) + w * math.sin(a); ring.append(A + mid_a + d * L_ * tt + e * ((pts @ e).max() + g_))
        rs.append(np.array(ring))
    rings(rs, GOLD, 1, False)

# a sari's skirt: one bell of folds from the waist to the ankles
if O["sari"]:
    def BIND(P):
        o = np.zeros((len(P), len(GB))); ht = J["DEF-thigh.L"][1]
        for q, p_ in enumerate(np.asarray(P)):
            t = np.clip((ht - p_[1]) / ht, 0, 1); l_ = np.clip(p_[0] / .3 + .5, 0, 1); o[q, gi["DEF-hips"]] = 1 - .8 * t
            for sd, w_ in (("L", l_), ("R", 1 - l_)): o[q, gi["DEF-thigh." + sd]] = .8 * t * w_
        return o
    hy = Hd["upperleg01.L"][1]; mid0 = (Hd["upperleg01.L"] + Hd["upperleg01.R"]) / 2; rs = []
    for yy, rx, rz in ((1.20, .122, .112), (1.10, .158, .140), (.97, .186, .152), (.82, .190, .160), (.55, .172, .156), (.30, .182, .172), (.10, .255, .270), (.035, .285, .305)):
        rs.append(np.array([[mid0[0] + math.sin(a) * rx * 1.14 * (1 + (.07 * (1.1 - yy) if j % 2 else 0)), hy * yy, mid0[2] + .012 + math.cos(a) * rz * (1 + (.07 * (1.1 - yy) if j % 2 else 0))] for j, a in enumerate(np.arange(18) * 2 * math.pi / 18)]))
    fine_ = []  # more rows, for the cloth to bend in
    for a_1, a_2 in zip(rs, rs[1:]): fine_ += [a_1] + ([a_1 * (1 - q) + a_2 * q for q in (1 / 3, 2 / 3)] if a_1[0][1] - a_2[0][1] > .14 else [])
    rs = fine_ + [rs[-1]]; n_v, n_f = off, len(F)
    rings(rs[::-1], lambda i, j: ORANGE if i == 0 else RED, 0, False)
    cloth(n_v, n_f, [1 if p_[1] > hy * .96 else .35 * max(0, p_[1] / hy - .70) / .26 for p_ in np.vstack(rs[::-1])], "skirt")
# the fall of cloth in front, hanging from the belt between the legs
if RIG: BIND = FALL = chain(["cloth_f.01", "cloth_f.02", "cloth_f.03"])
hp = lambda q: D["root"] @ (np.array(q) - bones["root"][0]) + Hd["root"]
grid = []
for i in range(7):
    t = i / 6; row = []
    for j in range(7):
        a = j / 6 * 2 - 1; q = hp([a * (.075 + .03 * t) * (1.35 if O.get("front") else 1), 1.0, .165 + (.74 if O.get("belly", 0) > .2 else 1.05) * O.get("belly", 0)])
        row.append(q + np.array([0, -.50 * O.get("front", 1) * t - .03 * (1 - abs(a)) * (i == 6), .05 * math.sin(t * 2.2) + (.016 if j % 2 else -.004) * (.5 + t)]))
    grid.append(row)
P = np.array(grid).reshape(-1, 3); T, cs = [], []
for i in range(6):
    for j in range(6):
        a = i * 7 + j; T += [[a, a + 7, a + 8], [a, a + 8, a + 1]]; cs += [(ORANGE if i == 5 or j in (0, 5) else RED) if O.get("slim") else RED if i == 5 and O.get("front", 1) == 1 else ORANGE] * 2
T2 = [[a, c_, b] for a, b, c_ in T]; n_v, n_f = off, len(F); add(P, T + T2, cs + cs); cloth(n_v, n_f, [1 if i < 7 else max(.25 if i < 14 else 0, .5 - .012 * i if O["sari"] else 0) for i in range(49)])
BIND = "DEF-head"
hd = lambda q: D["head"] @ (np.array(q, float) - bones["head"][0]) + Hd["head"]
K, HZ = 1.10 * O.get("head", 1), .047
at = lambda px, py, pz: hd([px * K, ey + py * K, HZ + pz * K])
unit = lambda q: np.array(q, float) / np.linalg.norm(q)
def ngon(P, F, cs, metal=0):  # triangles that face away from the middle
    P = np.array(P); m = P.mean(0); T = []
    for f in F:
        a, b, c = P[list(f)]; T.append(f if np.cross(b - a, c - a) @ ((a + b + c) / 3 - m) > 0 else (f[0], f[2], f[1]))
    add(P, T, cs, metal)
def shard(base, tip, w, t, col, metal=0):  # a clump of hair: a flat four-sided wedge
    base, tip, w, t = (np.array(q, float) for q in (base, tip, w, t))
    ngon([base + w, base + t, base - w, base - t, tip], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (0, 1, 2), (0, 2, 3)], [col] * 6, metal)
# --- the head: thirteen rows from the crown of the head to under the chin, one half mirrored
side = [(.080, -.005), (.060, -.082), (0, -.104)]
ROWS = [(.100, [(0, .050), (.020, .046), (.040, .034), (.052, .010), (.056, -.02), (.036, -.062), (0, -.074)]),
        (.062, [(0, .094), (.024, .091), (.046, .077), (.063, .046), (.076, -.005), (.057, -.077), (0, -.098)]),
        (.028, [(0, .100), (.022, .101), (.050, .087), (.066, .053)] + side),
        (.012, [(0, .105), (.018, .107), (.052, .092), (.068, .053)] + side),
        (.002, [(0, .100), (.013, .087), (.047, .078), (.066, .052)] + side),
        (-.018, [(0, .115), (.013, .092), (.048, .085), (.068, .050)] + side),
        (-.040, [(0, .130), (.017, .104), (.047, .088), (.067, .044)] + side),
        (-.048, [(0, .114), (.019, .110), (.046, .089), (.066, .040)] + side),
        (-.064, [(0, .124), (.029, .113), (.046, .086), (.064, .036), (.077, -.012), (.057, -.080), (0, -.100)]),
        (-.070, [(0, .118), (.027, .109), (.046, .084), (.063, .034), (.077, -.012), (.057, -.080), (0, -.100)]),
        (-.090, [(0, .118), (.027, .108), (.045, .080), (.061, .028), (.074, -.014), (.055, -.078), (0, -.098)]),
        (-.114, [(0, .106), (.023, .096), (.041, .064), (.054, .020), (.064, -.016), (.050, -.070), (0, -.090)]),
        (-.128, [(0, .066), (.018, .062), (.032, .042), (.042, .014), (.050, -.020), (.040, -.058), (0, -.074)])]
def tone(i, j):
    if not O["beard"] and i >= 6 and j == 3 and not O["bear"]: return SKIN
    if j >= 3 or i == 0: return HAIR if (i + j) % 2 else HAIR2
    if O["bear"]: return DARK if (i in (5, 6) and j == 0) else MUZZLE if i >= 5 and j < 2 and i != 8 else HAIR if j >= 3 or i == 0 or i > 9 else tuple(np.array(SKIN) * (.5 if i == 8 and j < 2 else 1))
    if O["beard"] and (i >= 10 or j == 2 and i >= 6): return HAIR              # the beard frames the jaw
    if O["muzzle"] == O["skin"] and i == 8: return SKIN if CALM else (.66, .26, .20) if j < 1 else SKIN  # people have lips, not a snout
    if i >= 7: return MUZZLE if i != 8 or j > 1 else tuple(np.array(SKIN) * (.55, .72)[j])
    return SKIN
head_from = (len(V), len(F))
if O["female"]: ROWS = [(yy, [(a * (.90 if i >= 7 else .97) , b) for a, b in row]) for i, (yy, row) in enumerate(ROWS)]
ROWS = [(yy, [(a * (1 + O["snout"] * 9 * (i in (6, 7, 8, 9, 10) and 0 < j < 3)), b + O["snout"] * (1 if j == 0 else .8 if j == 1 else .25 if j == 2 else 0) * (6 <= i <= 10)) for j, (a, b) in enumerate(row)]) for i, (yy, row) in enumerate(ROWS)]
if O["muzzle"] == O["skin"]:  # a person: a slim nose over a small mouth, no fold across the cheeks
    ROWS[7] = (ROWS[7][0], [(a, b if j == 0 else (ROWS[6][1][j][1] + ROWS[8][1][j][1]) / 2) for j, (a, b) in enumerate(ROWS[7][1])])
if O["female"]:
    ROWS = [(yy, [(a * (1 - .016 * max(0, i - 6) * (j > 0)), b - (.007 if i == 3 and j < 3 else 0)) for j, (a, b) in enumerate(row)]) for i, (yy, row) in enumerate(ROWS)]
if O["bear"]: ROWS[6] = (ROWS[6][0], [(a, b - .006) if j == 0 else (a, b) for j, (a, b) in enumerate(ROWS[6][1])])
if HUMAN:
    KH = (1.06 if not O["female"] else 1.05) * O.get("head", 1)
    for P, T, cs, metal in human.head(WHO, SKIN, HAIR, reduce, O["mark"], O["heads"] > 1 or O.get("ash", False), O["crown"] == "tall")[0]: add([hd([p[0] * KH, ey + p[1] * KH, HZ + .088 * K + (p[2] - .098) * KH]) for p in P], T, cs, metal)
for s in () if HUMAN else (1, -1):
    # the corners of the mouth hang a little: seen from above, a level line round a muzzle turns into a grin
    P = [at(s * a, yy - (0, .007, .018, 0, 0, 0, 0)[j] * (i in (8, 9) and not O["bear"]), b) for i, (yy, row) in enumerate(ROWS) for j, (a, b) in enumerate(row)]; T, cs = [], []
    for i in range(len(ROWS) - 1):
        for j in range(6):
            a, b, c_, d_ = i * 7 + j, i * 7 + j + 1, (i + 1) * 7 + j + 1, (i + 1) * 7 + j
            q = [[a, d_, c_], [a, c_, b]] if (i + j) % 2 else [[a, d_, b], [d_, c_, b]]
            T += q if s > 0 else [[k[0], k[2], k[1]] for k in q]; cs += [tone(i, j)] * 2 if (i, j) != (6, 2) else [SKIN, HAIR if O["beard"] else SKIN]
    for b in range(1, 6): T.append([0, b, b + 1] if s > 0 else [0, b + 1, b]); cs.append(HAIR)
    k = 12 * 7
    for b in range(1, 6): T.append([k, k + b + 1, k + b] if s > 0 else [k, k + b, k + b + 1]); cs.append(HAIR)
    add(P, T, cs)
    # brow: one dark slanting bar; eye: a dark slit below it
    B = [(.008, .006, .1115), (.009, .016, .1100), (.034, .025, .1020), (.057, .017, .0890), (.035, .013, .1045)]
    if O["female"]: B = [(.014, .017, .1045), (.015, .0205, .1045), (.034, .029, .0985), (.056, .020, .0880), (.035, .0245, .1005)]
    elif CALM: B = [(.012, .017, .1090), (.013, .0225, .1080), (.034, .027, .1010), (.057, .018, .0885), (.035, .0205, .1025)]
    if O["female"]: B = [(.014, .0215, .1050), (.015, .0250, .1045), (.034, .0300, .0990), (.055, .0215, .0885), (.035, .0265, .1005)]
    fl = lambda q: q if s > 0 else [[t[0], t[2], t[1]] for t in q]
    add([at(s * a, b, c) for a, b, c in B], fl([[0, 4, 1], [1, 4, 2], [4, 3, 2]]), [HAIR2] * 3)
    add([at(s * a, b, c) for a, b, c in (((.016, -.0070, .0955), (.030, .0025, .0940), (.046, -.0030, .0860), (.031, -.0105, .0945)) if CALM else ((.017, -.0065, .0945), (.030, -.0015, .0925), (.044, -.0050, .0855), (.030, -.0100, .0930)))], fl([[0, 3, 1], [3, 2, 1]]), [DARK] * 2)
    if CALM:  # lips, their corners a little up
        w_ = .021 if O["female"] else .023; lip = (.74, .20, .17) if O["female"] else (.66, .33, .26)
        add([at(0, -.0555, .1290), at(s * .008, -.0535, .1280), at(s * w_, -.0545, .1205), at(s * .010, -.0635, .1270), at(0, -.0650, .1280)], [[0, 4, 3], [0, 3, 1], [1, 3, 2]] if s > 0 else [[0, 3, 4], [0, 1, 3], [1, 2, 3]], [lip] * 3)
    if O["crown"] != "veil" and not O["bear"]:  # an earring
        e_ = at(s * .086, -.040, .004); ngon([e_ + np.array(q_) for q_ in ((0, .012, 0), (.011, 0, 0), (0, 0, .011), (-.011, 0, 0), (0, 0, -.011), (0, -.022, 0))], [(0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 1), (5, 1, 2), (5, 2, 3), (5, 3, 4), (5, 4, 1)], [GOLD] * 8, 1)
    if O["stache"]:
        for y1, y2, x2 in ((-.052, -.030, .066), (-.056, -.050, .050)): shard(at(s * .004, y1, .118), at(s * x2, y2, .098), at(s * .004, y1 + .009, .118) - at(s * .004, y1, .118), at(s * .004, y1, .130) - at(s * .004, y1, .118), HAIR)
    if O["bear"]:  # round ears high on the head
        ngon([at(s * .034, .082, -.004), at(s * .086, .048, -.010), at(s * .112, .096, -.008), at(s * .092, .134, -.008), at(s * .052, .130, -.006), at(s * .074, .094, .012), at(s * .074, .094, -.034)], [t for q in range(5) for t in ((q, (q + 1) % 5, 5), (q, (q + 1) % 5, 6))], [HAIR, HAIR2] * 5)
    elif O["ears"] or O["crown"] != "veil": ngon([at(s * .072, .014, .006), at(s * .070, -.034, .010), at(s * .078, -.012, -.022), at(s * (.100 if O["ears"] else .088), .026 if O["ears"] else .008, -.016), at(s * (.094 if O["ears"] else .087), -.010, -.008)], [(0, 1, 4), (0, 4, 3), (1, 2, 4), (2, 3, 4), (0, 3, 2), (0, 2, 1)], [SKIN] * 6)
if HUMAN:
    for s in (1, -1): e_ = at(s * .074, -.040, .020); ngon([e_ + np.array(q_) for q_ in ((0, .012, 0), (.009, 0, 0), (0, 0, .009), (-.009, 0, 0), (0, 0, -.009), (0, -.024, 0))], [(0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 1), (5, 1, 2), (5, 2, 3), (5, 3, 4), (5, 4, 1)], [GOLD] * 8, 1)
# the beard: one blunt wedge under the chin, folded down the middle
Bd = [at(*q) for q in ((-.046, -.086, .066), (0, -.092, .116), (.046, -.086, .066), (-.024, -.146, .072), (0, -.158, .098), (.024, -.146, .072), (0, -.110, .030))]
if O["beard"] and not HUMAN: ngon(Bd, [(0, 1, 4), (0, 4, 3), (1, 2, 5), (1, 5, 4), (3, 4, 5), (0, 3, 6), (3, 5, 6), (5, 2, 6), (0, 6, 1), (1, 6, 2)], [HAIR, HAIR2, HAIR, HAIR2] + [HAIR2] * 6)
if O["bear"]:  # a ruff of long fur from cheek to shoulder
    for row, (yy, rr, dn, ln, n_) in enumerate(((-.050, .092, .10, 1.45, 13), (-.105, .098, .12, 1.75, 15), (-.150, .115, .13, 1.95, 17))):
        for k in range(n_):
            a = math.radians(52) + (2 * math.pi - math.radians(104)) * k / (n_ - 1) if row == 0 else 2 * math.pi * k / n_
            q = lambda m_, y_: at(math.sin(a) * rr * m_, y_, -.010 + math.cos(a) * rr * m_); w_ = at(math.cos(a) * .026, 0, -math.sin(a) * .026) - at(0, 0, 0)
            shard(q(.95, yy + .02), q(ln, yy - dn), w_, q(1.12, yy + .02) - q(.95, yy + .02), HAIR if (k + row) % 2 else SKIN)
if O["mark"] and not HUMAN:  # the mark on the forehead
    add([at(-.0045, .018, .1090), at(.0045, .018, .1090), at(.0065, .050, .1010), at(0, .056, .0990), at(-.0065, .050, .1010)], [[0, 1, 2], [0, 2, 4], [4, 2, 3]], [O["mark"]] * 3)
if O["heads"] > 1 and not HUMAN:
    for yy_ in (.020, .029, .038): add([at(-.030, yy_, .1035), at(.030, yy_, .1035), at(.030, yy_ + .005, .1025), at(-.030, yy_ + .005, .1025), at(0, yy_, .1115), at(0, yy_ + .005, .1105)], [[0, 4, 5], [0, 5, 3], [4, 1, 2], [4, 2, 5]], [(.93, .92, .88)] * 4)
# hair falling to the nape
for a in () if HUMAN and not O["female"] else (-.05, -.018, .018, .05): shard(at(a, -.085, -.080), at(a * 1.15, -.165, -.092), at(a + .024, -.085, -.080) - at(a, -.085, -.080), at(a, -.085, -.056) - at(a, -.085, -.080), HAIR if abs(a) > .03 else HAIR2)
# the crown: a band, a tall cap that narrows upward, a leaf in front and smaller ones beside it
def loop(yy, k, n=10, zoff=0.0):
    k = k * (1.06 if O["crown"] == "tall" else 1.13) if HUMAN and O["crown"] in ("tall", "band") else k
    r = []
    for q in range(n):
        a = 2 * math.pi * (q + .5) / n; r.append(at(math.sin(a) * .083 * k, yy, -.003 + zoff + math.cos(a) * (.106 if math.cos(a) > 0 else .104) * k))
    return np.array(r)
if O["crown"] in ("bun", "veil", "tuft", "hair") and not HUMAN:  # hair drawn back over the head
    rings([loop(.026, 1.0), loop(.050, 1.05), loop(.090, .94, zoff=-.004), loop(.116, .62, zoff=-.008), loop(.124, .20, zoff=-.010)], lambda i, j: HAIR if (i + j) % 2 else HAIR2)
if O["crown"] == "bun":
    loop = (lambda l_: lambda yy, *a, **k: l_(yy - .016, *a, **k))(loop) if HUMAN else loop  # down onto the hair
    rings([loop(.112, .26, 8, -.016), loop(.124, .30, 8, -.016)], GOLD, 1); rings([loop(.122, .24, 8, -.016), loop(.142, .42, 8, -.018), loop(.166, .40, 8, -.020), loop(.186, .16, 8, -.022)], lambda i, j: HAIR if (i + j) % 2 else HAIR2)
if O["crown"] in ("tuft", "band"): rings([loop(.040, 1.00), loop(.040, 1.10), loop(.058, 1.10), loop(.058, 1.0)], GOLD, 1, False)
if O["crown"] == "tuft":  # a tail of hair from the back of the head
    for a_1, l_1 in ((-.02, .19), (.02, .21), (0, .24)): shard(at(a_1, .075, -.085), at(a_1 * 1.6, .075 - l_1, -.150), at(.028, 0, 0) - at(0, 0, 0), at(0, .02, -.03) - at(0, 0, 0), HAIR if a_1 else HAIR2)
if O["crown"] == "veil":  # cloth over the hair, open round the face, falling behind the shoulders
    rs = []
    for yy, rx, rz, op in ((.136, .035, .045, .3), (.118, .078, .092, .55), (.060, .098, .118, .90), (-.02, .104, .124, 1.12), (-.10, .108, .128, 1.25), (-.18, .150, .150, 1.45), (-.30, .175, .165, 1.75), (-.42, .170, .175, 2.0), (-.54, .178, .180, 2.12), (-.66, .186, .186, 2.2)):
        rs.append([at(math.sin(a) * rx * (1.05 if j % 2 else 1), yy, -.012 + math.cos(a) * rz * (1.05 if j % 2 else 1)) for j, a in enumerate(np.linspace(op, 2 * math.pi - op, 13))])
    P = np.array(rs).reshape(-1, 3); T, cs = [[0, k + 1, k] for k in range(1, 12)], [RED] * 11
    for i in range(9):
        for j in range(12): a, b = i * 13 + j, i * 13 + j + 1; T += [[a, a + 13, b + 13], [a, b + 13, b]]; cs += [ORANGE if j in (0, 11) or i == 8 and O.get("rak") else RED] * 2
    n_v, n_f = off, len(F); add(P, T + [[a, c_, b] for a, b, c_ in T], cs + cs); cloth(n_v, n_f, [1 if i < 52 else .5 if i < 65 else .12 if i < 78 else .02 for i in range(130)])
if O["crown"] == "tall": rings([loop(.036, 1.00), loop(.036, 1.09), loop(.060, 1.10), loop(.062, 1.02)], lambda i, j: GOLD, 1, False)
if O["crown"] == "tall": rings([loop(.060, 1.00), loop(.110, .96, zoff=-.004), loop(.146, .80, zoff=-.010), loop(.148, .87, zoff=-.010), loop(.160, .87, zoff=-.011), loop(.163, .74, zoff=-.012), loop(.192, .50, zoff=-.015), loop(.206, .20, zoff=-.017), loop(.214, .25, zoff=-.017), loop(.228, .22, zoff=-.017), loop(.244, .03, zoff=-.018)], lambda i, j: GOLD2 if i in (2, 4, 7) else GOLD, 1)
for a, h, w in ((0, .100, .034), (.75, .062, .026), (-.75, .062, .026)) if O["crown"] == "tall" else ():
    c0 = lambda u, yy, lift: at(math.sin(a + u) * .083 * lift, yy, -.003 + math.cos(a + u) * .106 * lift); u = w / .1
    ngon([c0(-u, .042, 1.12), c0(0, .038, 1.24), c0(u, .042, 1.12), c0(u * 1.15, .042 + h * .5, 1.10), c0(0, .042 + h, 1.02), c0(-u * 1.15, .042 + h * .5, 1.10), c0(0, .042 + h * .42, 1.23), c0(0, .042 + h * .4, .98)],
         [(0, 1, 6), (1, 2, 6), (2, 3, 6), (3, 4, 6), (4, 5, 6), (5, 0, 6), (0, 1, 7), (1, 2, 7), (2, 3, 7), (3, 4, 7), (4, 5, 7), (5, 0, 7)], [GOLD2, GOLD2, GOLD, GOLD, GOLD, GOLD] + [GOLD2] * 6, 1)

if O.get("rak") and RIG: rakshasa.adorn(globals()); BIND = "DEF-head"
if O["heads"] > 1:  # nine more beside his own, a little smaller, in one row
    hv, hf = np.array(V[head_from[0]:]), [list(np.array(f_) - head_from[0]) for f_ in F[head_from[1]:]]; hc, hg = C[head_from[1]:], G[head_from[1]:]; c0_ = at(0, -.09, 0)
    # they fan out from the one neck: each a little smaller, further back and turned further outward than the last
    def place(k):  # where a head stands: its foot, its turn, its size
        a = abs(k); sg = 1 if k > 0 else -1; m = .86 - .035 * a; yaw, roll = math.radians(8.5 * a) * sg, math.radians(-4.5 * a) * sg
        Ry = np.array([[math.cos(yaw), 0, math.sin(yaw)], [0, 1, 0], [-math.sin(yaw), 0, math.cos(yaw)]]); Rz = np.array([[math.cos(roll), -math.sin(roll), 0], [math.sin(roll), math.cos(roll), 0], [0, 0, 1]])
        return c0_ + [sg * (.150 + .122 * (a - 1) - .004 * (a - 1) ** 2), .030 - .0055 * a * a, -.045 - .030 * a], Rz @ Ry, m
    for k in (-5, -4, -3, -2, -1, 1, 2, 3, 4)[::-1]:
        k = -k; b_, R_, m_ = place(k); q = (hv - c0_) @ R_.T * m_ + b_
        add(q, [f_ for f_, g_1 in zip(hf, hg) if not g_1], [c_1 for c_1, g_1 in zip(hc, hg) if not g_1]); add(q, [f_ for f_, g_1 in zip(hf, hg) if g_1], [c_1 for c_1, g_1 in zip(hc, hg) if g_1], 1)
        # its neck rises out of his shoulders
        root = c0_ + [np.sign(k) * min(.20, .040 + .040 * abs(k)), -.105, -.075]; top_ = b_ + R_ @ np.array([0, .045, .004]) * m_; mid_ = (root + top_) / 2 + [0, -.030 * min(1, abs(k) / 3), -.012]
        tube([root, mid_, b_ - [0, .012, 0], top_], [.062, .056, .048 * m_ / .8, .046 * m_ / .8], 8, lambda i, j: SKIN if (i + j) % 2 else tuple(np.array(SKIN) * .92))
        tube([b_ - R_ @ np.array([0, .016, 0]), b_ + R_ @ np.array([0, .004, 0])], [.059, .054], 8, GOLD2, 1)

# --- the hands: simple blocks -------------------------------------------------------------
def slab(W, f, b, w0, w1, L, col):  # wrist to knuckles; f along, b out of the back of the hand
    u = np.cross(b, f); rs = []
    for t, w, h in ((-.045, w0, .025), (L * .35, (w0 + w1) / 2, .021), (L, w1, .016)):
        rs.append(np.array([W + f * t + u * (w * c1) + b * (h * c2) for c1, c2 in ((1, 0), (.75, 1), (-.75, 1), (-1, 0), (-.75, -1), (.75, -1))]))
    rings(rs, col)
SKIN2 = tuple(np.array(SKIN) * .95)
# right: a closed fist round the shaft
Wr = Hd["wrist.R"]; f = unit([.16, -.10, 1.0]); foot = np.array([Wr[0] - .13, .115, Wr[2] + .20])
l = unit(np.cross(f, (0, 1, 0))); l = l if l[0] < 0 else -l   # l: outward, the back of the hand
S = Wr + f * .062 - l * .030; a_ = unit(S - foot); f = unit(f - a_ * (f @ a_)); l = unit(np.cross(a_, f)); l = l if l[0] < 0 else -l
S = Wr + f * .062 - l * .030; a_ = unit(S - foot)
BIND = "DEF-hand.R"
if RIG:
    f = unit(J["DEF-f_middle.01.R"] - Wr); a_ = np.array([0, 0, 1.]); a_ = unit(a_ - f * (a_ @ f)); l = unit(np.cross(a_, f)); l = l if l[0] < 0 else -l; S = Wr + f * .066 - l * .032
HANDS = []  # [from, to, code]: the triangles of each hand, of which a figure wears one left and one right
FING, BENDS = {}, {}  # where each finger joint is, and how far each bends for a grip, an open and a flat hand
_fingers = None
def real_hands(sd, W_, f_, b_):  # one hand, every finger on its own joints: PolyFingers closes it
    global BIND, _fingers
    t_ = np.cross(f_, b_); t_ = t_ if t_[2] > 0 else -t_; sel_ = (hand > .42) & (v0[:, 0] > 0); g_ = 1.12 * BIG * O.get("paw", 1) * (1.2 if O.get("paw") else 1) * (.92 if O["female"] else 1.0)
    _fingers = _fingers or human.fingers(v0, faces, bones, wm, names, reduce, sel_); Q = np.array([t_, b_, f_]); right = np.linalg.det(Q) > 0; name = lambda q, j: "DEF-%s.%02d.%s" % (human.FINGERS[q], j, sd)
    dirs = {}
    for q in range(1, 6):
        for j in (1, 2, 3): dirs[q, j] = Q @ (J[name(q, j + 1)] - J[name(q, j)]) if j < 3 else dirs[q, 2]
    D_, T_, at, Wt, bends, ring = _fingers(dirs); put = lambda p: W_ + g_ * (p @ Q - .004 * f_)
    def by_joint(P):
        o = np.zeros((len(P), len(GB)))
        for i, w in enumerate(Wt):
            for (q, j), k in w.items(): o[i, gi[name(q, j)]] = k
            o[i, gi["DEF-hand." + sd]] = max(0, 1 - o[i].sum())
        return o
    BIND = by_joint; add([put(p) for p in D_], T_ if right else T_[:, ::-1], [SKIN if q % 3 else SKIN2 for q in range(len(T_))])
    for (q, j), p in at.items():
        if j < 4: FING[name(q, j)] = put(p).round(4).tolist()
    for kind, d in bends.items():
        for (q, j), (ax, a) in d.items(): BENDS.setdefault(kind, {})[name(q, j)] = [*(((ax @ Q) * (1 if right else -1)).round(4).tolist()), round(a, 3)]
    BIND = "DEF-hand." + sd
    return put(ring)
if RIG: S = real_hands("R", Wr, f, l)
else: slab(Wr, f, l, .029, .046, .096, SKIN)
for k in () if RIG else range(4):
    c0 = S + a_ * ((1.5 - k) * .0225); tube([c0 + f * .030 + l * .026, c0 + f * .040 + l * .002, c0 + f * .026 - l * .026, c0 - f * .004 - l * .031, c0 - f * .020 - l * .022], [.0125, .0130, .0125, .0118, .009], 6, SKIN if k % 2 else SKIN2)
if not RIG: tube([Wr + f * .020 + a_ * .026, S - f * .022 + a_ * .046 - l * .010, S + a_ * .050 - l * .030, S + f * .022 + a_ * .044 - l * .034], [.015, .0145, .0135, .010], 6, SKIN)
def lathe(pr, col, n=9, metal=0):  # something round held in the fist: [how thick, how far along]
    rings([np.array([S + a_ * h + rr * (f * math.cos(q) + np.cross(a_, f) * math.sin(q)) for q in np.arange(n) * 2 * math.pi / n]) for rr, h in pr], col, metal)
WOOD, STEEL = (.33, .16, .08), (.62, .63, .66)
if O["holds"] == "gada":
    lathe([(.022, -.22), (.022, .42)], (.40, .10, .06)); lathe([(.004, -.28), (.042, -.25), (.024, -.21)], GOLD, metal=1)
    lathe([(.024, .36), (.055, .40), (.125, .47), (.165, .57), (.180, .585), (.165, .60), (.135, .70), (.06, .77), (.045, .79), (.004, .90)], GOLD, metal=1)
if O["holds"] == "spear":
    lathe([(.015, -.75), (.015, 1.0)], WOOD, 6); lathe([(.028, .98), (.028, 1.03)], GOLD, 6, 1); lathe([(.012, 1.03), (.050, 1.09), (.004, 1.30)], STEEL, 4, 1)
if O["holds"] == "bow":
    ts = np.linspace(-1, 1, 15); bow = lambda t: S + a_ * (t * .88) + f * (-.27 * t * t + .7 * max(0, abs(t) - .88)) + l * .012
    tube([bow(t) for t in ts], [.007 + .013 * (1 - abs(t)) for t in ts], 6, lambda i, j: GOLD if i in (0, 6, 7, 13) else WOOD)
    tube([bow(-.88), bow(.88)], [.0035, .0035], 4, (.93, .90, .80))
if O["holds"] == "sword":
    lathe([(.018, -.12), (.018, .10)], WOOD, 6); lathe([(.05, .09), (.05, .12)], GOLD, 8, 1); lathe([(.03, -.15), (.03, -.11)], GOLD, 6, 1)
    pts = [(.12, .0, .026), (.35, .010, .034), (.58, .045, .045), (.78, .11, .052), (.93, .20, .030), (1.02, .29, .002)]
    rings([np.array([S + a_ * h - f * bend + f * w, S + a_ * h - f * bend + np.cross(a_, f) * .006, S + a_ * h - f * bend - f * w, S + a_ * h - f * bend - np.cross(a_, f) * .006]) for h, bend, w in pts], STEEL, 1)
if O["quiver"] and RIG:
    keep_ = BIND; BIND = "DEF-spine.003"; b_ = np.array([-.06, J["DEF-spine.003"][1] - .25, J["DEF-spine.003"][2] - .20]); d_ = unit([-.55, 1, -.12])  # low on the back: nothing of it shows beside his face
    u_, w_ = frame(d_)
    tube([b_ - d_ * .22, b_ - d_ * .20, b_ + d_ * .22, b_ + d_ * .25], [.040, .052, .060, .062], 8, lambda i, j: GOLD if i != 1 else (.42, .20, .09))
    for k in range(5):
        e_ = b_ + d_ * .25 + (u_ * math.cos(k * 1.26) + w_ * math.sin(k * 1.26)) * .032; tube([e_, e_ + d_ * .10], [.004, .004], 4, WOOD); shard(e_ + d_ * .05, e_ + d_ * .14, u_ * .018, w_ * .006, (.92, .88, .78) if k % 2 else ORANGE)
    BIND = keep_
# left: flat on the knee, the fingers bending over it
Wl = Hd["wrist.L"]; f = unit(thigh + over * -.10); b = unit(over - f * (over @ f)); u = np.cross(f, b)
BIND = "DEF-hand.L"
if RIG:
    f = unit(J["DEF-f_middle.01.L"] - Wl); b = np.array([1., 0, 0]); b = unit(b - f * (b @ f)); u = np.cross(f, b)
if RIG: SL = real_hands("L", Wl, f, b)
else: slab(Wl, f, b, .029, .045, .092, SKIN)
for k in () if RIG else range(4):
    sp = (k - 1.5); c0 = Wl + f * .088 + u * sp * .0215; g_ = unit(f + u * sp * .09); ln = [.94, 1.06, 1.0, .82][k if u[0] < 0 else 3 - k]
    tube([c0, c0 + g_ * .030 * ln - b * .004, c0 + g_ * .056 * ln - b * .020, c0 + g_ * .070 * ln - b * .044], [.0125, .0122, .0112, .008], 6, SKIN if k % 2 else SKIN2)
iu = (-u if u[2] < 0 else u) if RIG else -u if u[0] > 0 else u
if not RIG: tube([Wl + f * .016 + iu * .024, Wl + f * .044 + iu * .052 - b * .006, Wl + f * .070 + iu * .060 - b * .020], [.0150, .0135, .009], 6, SKIN)
# tail
if RIG: BIND = chain(["tail.%02d" % q for q in range(1, 11)])
if not O["tail"]: BIND = "DEF-hips"
b0 = hp([0, 1.03, -.10]); path = [b0 + np.array(q) for q in ([0, 0, .05], [-.02, -.05, -.09], [-.07, -.16, -.20], [-.16, -.28, -.31], [-.29, -.35, -.38], [-.44, -.33, -.40], [-.56, -.22, -.38], [-.62, -.06, -.34], [-.61, .10, -.31], [-.54, .22, -.30])]
if RIG: path = [J["tail.%02d" % q] for q in range(1, 11)]; path.append(path[-1] + (path[-1] - path[-2]) * .8)
fine = []
for i in range(len(path) - 1):
    a, b, c_, d_ = path[max(i - 1, 0)], path[i], path[i + 1], path[min(i + 2, len(path) - 1)]
    for t in (0, .5): fine.append(.5 * (2 * b + (c_ - a) * t + (2 * a - 5 * b + 4 * c_ - d_) * t * t + (3 * b - a - 3 * c_ + d_) * t ** 3))
fine.append(path[-1])
if RIG: fine = [path[0] + np.array([0, .045, .130]), path[0] + np.array([0, .022, .060])] + fine  # it grows out of his back, not out of the air behind him
if O["tail"]: tube(fine, np.linspace(.042, .020, len(fine)), 6, (lambda i, j: tuple(np.array(O["fur"]) * (1 - .12 * ((i + j) % 2)))) if O.get("fur") else SKIN)
e, d = path[-1], unit(path[-1] - path[-2]); u1, u2 = frame(d)
for row, (n, back, spread, ln) in enumerate(((5, .035, .55, .11), (5, .01, .36, .15), (4, -.02, .16, .18))) if O["tail"] else ():  # clumps of hair, row over row
    for k in range(n):
        a = 2 * math.pi * (k + .5 * row) / n; o = u1 * math.cos(a) + u2 * math.sin(a); tan = np.cross(d, o); b0 = e - d * back + o * .014
        shard(b0, b0 + unit(d + o * spread) * ln * (1 + .12 * math.sin(k * 2.7)), tan * .024, o * .018, HAIR2 if k % 2 else HAIR)

V = np.array(V)
if RIG and (O.get("rak") or {}).get("plain"):  # one who owns nothing: no rings, no stones; the belt and the borders are bark like the rest
    W_ = np.vstack(BW); names_ = {i: n for n, i in gi.items()}; limb = {i for i, n in names_.items() if n.startswith(("DEF-upper_arm", "DEF-forearm", "DEF-shin"))}; bark = np.array(O["rak"]["plain"]); keep = []
    stones = [np.array(k) for k in (heroes.RED, heroes.GREEN, (.95, .92, .84))]
    for i, t in enumerate(F):
        c_ = np.array(C[i], float); on_limb = int(W_[t].mean(0).argmax()) in limb
        if any(np.abs(c_ - k).sum() < .05 for k in stones) or (G[i] == 1 and on_limb): continue
        if G[i] == 1: C[i], G[i] = tuple(float(x) for x in bark * (.5 + .6 * c_[0])), 0
        keep.append(i)
    F, C, G = [F[i] for i in keep], [C[i] for i in keep], [G[i] for i in keep]
if RIG:
    B_ = np.vstack(BW); top = np.argsort(-B_, 1)[:, :4]; w4 = np.take_along_axis(B_, top, 1); w4 /= w4.sum(1, keepdims=True)
    json.dump({"held": {"R": (S - J["DEF-hand.R"]).round(4).tolist(), "L": (SL - J["DEF-hand.L"]).round(4).tolist()}, "fingers": FING, "bends": BENDS, "cloth": CLOTH, "v": np.round(V, 4).tolist(), "f": F, "c": np.round(C, 3).tolist(), "g": G, "bones": GB, "b": top.tolist(), "w": np.round(w4, 3).tolist(), "shift": SHIFT, "grip": S.tolist(), "axis": a_.tolist()}, open(RIG, "w"))
    print("rig", len(F), len(V), len(B_), "scale", BIG, S_, V.min(0), V.max(0)); D["head"] = np.eye(3)
json.dump({"v": np.round(V, 4).tolist(), "f": F, "c": C, "g": G, "palm": S.tolist(), "axis": a_.tolist(), "foot_l": Hd["foot.L"].tolist(), "low": float(V[:, 1].min()), "foot_r": Hd["foot.R"].tolist()}, open(OUT, "w"))
print("triangles", len(F), "palm", S.round(2), "axis", a_.round(2), "feet", Hd["foot.L"].round(2), Hd["foot.R"].round(2), "low", V[:, 1].min())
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
    put(0, 0); put(1.7, -.55); put(3.0, .5)
    look.scene(None, (1.5, -6.6, 1.5), (1.5, 0, .95), lens=52, out=sys.argv[2], res=(1500, 800), samples=20, sun=(48, 0, 35))
    c = bpy.context.scene.camera; c.data.lens = 85
    from mathutils import Vector
    H = Hd["head"] + [0, .06, .1]; rd = bpy.context.scene.render; rd.resolution_x = rd.resolution_y = 750
    for k, (dx, ang) in enumerate(((0, 0), (1.7, -.55))):  # the face from the front and at three quarters
        tx = dx + H[0] * math.cos(ang) + H[2] * math.sin(ang); ty = H[0] * math.sin(ang) - H[2] * math.cos(ang)
        c.location = (tx, ty - 1.75, H[1] + .02); c.rotation_euler = (Vector((tx, ty, H[1])) - c.location).to_track_quat("-Z", "Y").to_euler()
        rd.filepath = sys.argv[2][:-4] + f"_{k}.png"; bpy.ops.render.render(write_still=True)
