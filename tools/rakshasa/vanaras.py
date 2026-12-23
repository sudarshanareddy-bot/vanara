"""The vanaras: Angada's own people. The same kit as the rakshasas, with an ape's
face pressed into the human one, fur, and forest clothes instead of war gear.

Valmiki gives them tails, fur of many colours, city clothes and ornaments,
speech and learning. So: an animal's body and a person's bearing; nothing
comic. Two bodies: Chapala, who leads the scouts, and a young scout.
"""
import numpy as np

from gear import OLDGOLD, unit

M = "macrodetails/"
X = "expression/units/caucasian/"
LEAF = (0.07, 0.13, 0.035)
OCHRE = (0.5, 0.22, 0.035)
MADDER = (0.36, 0.035, 0.02)
LEATHER = (0.12, 0.06, 0.03)
CORD = (0.3, 0.19, 0.08)


def people(sex, age="young", a=0.5):
    return {M + "asian-%s-%s" % (sex, age): 1 - a, M + "african-%s-%s" % (sex, age): a}


APE = {
    # a broad flat nose set high, a long upper lip, hardly a chin, round ears that stand out
    "nose/nose-scale-depth-decr": 1.5, "nose/nose-volume-decr": 1.0, "nose/nose-scale-horiz-incr": 0.9, "nose/nose-width1-incr": 0.8, "nose/nose-width2-incr": 0.8,
    "nose/nose-scale-vert-decr": 0.7, "nose/nose-trans-up": 0.5, "nose/nose-point-up": 0.8,
    "mouth/mouth-trans-down": 0.5, "mouth/mouth-scale-horiz-incr": 1.3, "mouth/mouth-upperlip-volume-decr": 0.9, "mouth/mouth-lowerlip-volume-decr": 0.8,
    "chin/chin-prominent-decr": 0.5, "chin/chin-height-decr": 0.3, "chin/chin-width-incr": 0.6, "mouth/mouth-angles-up": 0.9,
    "forehead/forehead-trans-backward": 0.6, "forehead/forehead-scale-vert-decr": 0.7,
    "ears/~-ear-scale-incr": 1.3, "ears/~-ear-wing-incr": 1.5, "ears/~-ear-shape-round": 1.0, "ears/~-ear-trans-up": 0.3,
    "eyebrows/eyebrows-trans-forward": 0.3, "eyebrows/eyebrows-trans-up": 0.7, X + "eye-~-opened-up": 0.55, "cheek/~-cheek-bones-incr": 0.6, "head/head-scale-vert-decr": 0.4,
}


def ape_face(low, m, push):
    """Thumbs in clay: the muzzle comes forward, the bridge of the nose goes in."""
    lip = m["lip"] + [0, 0.01, -0.02]
    push(low, lip, 0.082, [0, -0.034, 0.002], (0.8, 0.55, 1.05))
    push(low, lip + [0, 0, -0.02], 0.05, [0, -0.008, 0.004], (0.7, 0.6, 1))
    root = np.array([0, m["nose"][1] + 0.012, m["eye_l"][2] - 0.006])
    push(low, root, 0.03, [0, 0.009, 0], (0.8, 0.5, 0.8))
    for s in (1, -1): # cheeks fall in beside the muzzle
        push(low, m["mouth"] * [0, 1, 1] + [s * 0.05, 0.0, 0.03], 0.04, [-s * 0.004, 0.006, 0])
    push(low, m["brow"] + [0, 0, -0.002], 0.05, [0, -0.004, 0.003], (0.42, 1, 2.0))


def face(p, m):
    """1 on the bare skin of the face, 0 in the fur; soft between."""
    e = np.minimum(np.linalg.norm((p - m["eye_l"]) * [0.85, 0.6, 1.0], axis=1), np.linalg.norm((p - m["eye_r"]) * [0.85, 0.6, 1.0], axis=1))
    a = np.clip((0.034 - e) / 0.012, 0, 1)
    q = np.linalg.norm((p - (m["lip"] + [0, 0.0, -0.012])) * [0.95, 0.62, 0.95], axis=1)
    b = np.clip((0.054 - q) / 0.014, 0, 1)
    mid = np.linalg.norm((p - (m["nose"] + [0, 0.01, 0.012])) * [0.9, 0.7, 0.75], axis=1)
    c = np.clip((0.036 - mid) / 0.012, 0, 1)
    ear = np.minimum(*(np.linalg.norm((p - m["ear"] * [s, 1, 1]) * [0.7, 1, 0.8], axis=1) for s in (1, -1)))
    d = np.clip((0.034 - ear) / 0.01, 0, 1) * (np.abs(p[:, 0]) > m["ear"][0] * 0.88)
    return np.maximum(np.maximum(a, b), np.maximum(c, d))


def fur(low, m, w, g, long=1.0, bare=None):
    """How long the fur is at each point (1 = 5 cm) and nothing where he is bare or dressed."""
    n = len(low)
    s = lambda *names: np.clip(sum(a[:n] for b, a in w.items() if any(q in b for q in names)), 0, 1)
    head, arm, leg = s("DEF-head"), s("upper_arm", "forearm"), s("thigh", "shin")
    paws = s("hand", "f_", "thumb", "foot", "toe")
    r = np.full(n, 0.3)
    r = r + 0.22 * arm + 0.16 * leg
    crown = np.clip((low[:, 2] - m["brow"][2] - 0.01) / 0.05, 0, 1) * head
    cheek = np.clip((np.abs(low[:, 0]) - 0.045) / 0.025, 0, 1) * head
    r = r * (1 - head) + head * (0.3 + 0.3 * crown + 0.4 * cheek)
    # short over the brow, or it hangs into the eyes
    over = np.clip(1 - np.linalg.norm((low - (m["brow"] + [0, 0, 0.012])) * [0.42, 1, 1.4], axis=1) / 0.034, 0, 1)
    r *= 1 - 0.85 * np.clip(over * 1.8, 0, 1)
    r *= long
    # short on the back of hands and feet, none on the palms and soles
    r = r * (1 - paws) + 0.1 * paws
    r *= 1 - (bare or face)(low, m)
    # what he wears lies flat on him
    from mathutils.kdtree import KDTree
    v = np.concatenate(g.v)
    kd = KDTree(len(v))
    for i, p in enumerate(v):
        kd.insert(p, i)
    kd.balance()
    near = np.array([kd.find(p)[2] for p in low])
    r *= np.clip((near - 0.012) / 0.03, 0.0, 1)
    r[r < 0.035] = 0
    return np.stack([np.clip(r, 0, 1), np.full(n, 0.5), np.full(n, 0.5)], 1)


# ------------------------------------------------------------------ clothes
def wrap(g, z0, z1, col, border, off=0.013, folds=7, tilt=0.0, over=None):
    """A length of cloth wound tight round the chest."""
    c = g.bones["DEF-spine.003"][0]
    rows = []
    k = 9
    for j in range(k):
        t = j / (k - 1)
        z = z0 + (z1 - z0) * t
        p, d, ang, _ = g.around(np.array([0, c[1], z]), unit([0, tilt, 1]), 56, off, soft=4, reach=0.22)
        p = p + d * (0.0035 * np.sin(t * np.pi * folds + np.cos(ang) * 1.5))[:, None]
        rows.append(p)
    v = np.concatenate(rows)
    n = 56
    f = [[j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i] for j in range(k - 1) for i in range(n)]
    cc = np.concatenate([np.tile(np.asarray(border if j in (0, k - 1) else col, float) * (0.8 + 0.2 * np.sin(j * 2.1)), (n, 1)) for j in range(k)])
    g.add(v, f, cc, "cloth", "trunk", np.repeat(np.linspace(0, 0.5, k), n))
    return rows


def seeds(g, drop, r, cols, every=0.016):
    """Forest beads: red-and-black gunja seeds, tulsi wood, bone."""
    from designs import necklace
    p, _ = necklace(g, drop, 0.008, r, cols[0], "wood", every=0)
    q = np.vstack([p, p[:1]])
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    n = int(s[-1] / every)
    for i in range(n):
        x = s[-1] * i / n
        g.ball([np.interp(x, s, q[:, k]) for k in range(3)], r * (1.25 if i % 5 == 0 else 1), cols[i % len(cols)], "wood", "trunk", 7, 5)
    return p


def wraps(g, bone, ts, col, width=0.026):
    for S in "LR":
        for i, t in enumerate(ts):
            g.band(bone + "." + S, t, width, 0.005, np.array(col) * (0.85 + 0.3 * (i % 2)), "leather", off=0.001, n=18, lip=False, tilt=(0.05, 0.16 * (-1) ** i, 0.08))


def leaf_spray(g, at, up, out, n, long, col, bone="DEF-head", fan=1.1):
    side = np.cross(unit(up), unit(out))
    for i in range(n):
        a = (i / max(n - 1, 1) - 0.5) * fan
        d = unit(np.asarray(up, float) * np.cos(a) + side * np.sin(a))
        g.leaf(np.asarray(at) + d * 0.004, d, out, long * 0.36, long * (1 - 0.25 * abs(a)), np.array(col) * (0.8 + 0.4 * (i % 2)), "cloth", bone, 0.003, 0.15)


def headband(g, m, col, width=0.013, tail=True, lift=0.036):
    c = np.array([0, m["ear"][1] - 0.01, m["brow"][2] + lift])
    p, d, _, _ = g.around(c, unit([0, -0.24, 1]), 34, 0.006, soft=1, reach=0.3)
    g.sweep(p, [[0, -width], [0.007, -width * 0.8], [0.008, 0], [0.007, width * 0.8], [0, width]], col, "cloth", "DEF-head", out=d, closed=True, prof_closed=False)
    if tail:
        b = p[17] + d[17] * 0.004
        for s in (0.25, -0.3):
            g.tube([b, b + [0.02 * s, 0.04, -0.03], b + [0.08 * s, 0.07, -0.12], b + [0.16 * s, 0.07, -0.22]], [0.009, 0.015, 0.02, 0.004], col, "cloth", "DEF-head", 5, 0.25)
    return p, d


def pouch(g, at, out, w, h, col):
    o = unit(out)
    side = unit(np.cross([0, 0, 1], o))
    P = lambda x, y, z: np.asarray(at) + side * x + o * y + np.array([0, 0, z])
    g.ball(P(0, 0.016, -h * 0.5), (w * 0.5, w * 0.5, h * 0.55), col, "leather", "DEF-hips", 12, 8)
    g.leaf(P(0, 0.045, 0.0), (0, 0, -1), o, w * 0.95, h * 0.62, np.array(col) * 1.35, "leather", "DEF-hips", 0.004, 0.3)
    g.ball(P(0, 0.052, -h * 0.5), 0.007, OLDGOLD, "brass", "DEF-hips", 7, 5)


def dress_chapala(g, m):
    from designs import earrings, strap
    top = m["waist"] - 0.01
    g.skirt(top, m["knee"] + 0.12, LEAF, OCHRE, flare=0.035, pleats=14, depth=0.009, off=0.01, ragged=0.03)
    # the end of the cloth hangs in front, a red sash holds it
    p, d, _, _ = g.around(np.array([0, g.bones["DEF-hips"][0][1], top]), (0, 0, 1), 40, 0.018, soft=4)
    for k, z in enumerate((0.022, 0.0, -0.02)):
        g.tube(p + [0, 0, z], 0.0125, np.array(MADDER) * (0.8 + 0.15 * k), "cloth", "DEF-hips", 6, closed=True)
    g.panel(p[2] + d[2] * 0.012 - [0, 0, 0.02], 0.07, 0.11, 0.34, MADDER, OCHRE, folds=3, depth=0.008)
    pouch(g, p[-8] + [0, 0, -0.01], d[-8], 0.085, 0.095, LEATHER)
    pouch(g, p[-13] + [0, 0, -0.01], d[-13], 0.06, 0.075, (0.2, 0.1, 0.045))
    # a coil of vine rope on the other hip
    c = p[9] + d[9] * 0.022 - [0, 0, 0.075]
    a = np.linspace(0, 2 * np.pi * 3, 64)
    s = unit(np.cross([0, 0, 1], d[9]))
    g.tube(c + s * (np.cos(a) * 0.05)[:, None] + d[9] * (np.linspace(-0.012, 0.012, 64))[:, None] + np.array([0, 0, 1]) * (np.sin(a) * 0.075)[:, None], 0.0075, CORD, "cloth", "DEF-hips", 6)
    ch = m["chest"]
    wrap(g, ch - 0.1, ch + 0.09, OCHRE, MADDER)
    strap(g, m["shoulder"] + 0.01, top + 0.02, 0.034, 0.008, LEATHER, off=0.012, side=-1, stud=OLDGOLD)
    seeds(g, 0.035, 0.006, [(0.42, 0.02, 0.012), (0.42, 0.02, 0.012), (0.03, 0.02, 0.02)])
    q = seeds(g, 0.072, 0.0052, [(0.26, 0.14, 0.06), (0.5, 0.4, 0.26)])
    # the reed whistle that calls like a koel
    g.tube([q[0] + [0.012, -0.008, 0], q[0] + [-0.002, -0.014, -0.03], q[0] + [-0.014, -0.012, -0.062]], [0.007, 0.0075, 0.006], (0.5, 0.36, 0.14), "wood", "trunk", 8)
    wraps(g, "DEF-forearm", np.linspace(0.42, 0.86, 7), LEATHER)
    wraps(g, "DEF-shin", np.linspace(0.45, 0.85, 7), (0.16, 0.08, 0.035), 0.03)
    g.band("DEF-upper_arm.L", 0.48, 0.02, 0.007, OLDGOLD, beads=9)
    g.band("DEF-upper_arm.L", 0.56, 0.012, 0.005, MADDER, "cloth")
    earrings(g, m, 0.015, OLDGOLD)
    b, bd = headband(g, m, MADDER, 0.0125)
    leaf_spray(g, b[9] + bd[9] * 0.01, (0.1, 0.35, 1), bd[9], 3, 0.085, (0.09, 0.2, 0.03))
    g.leaf(b[8] + bd[8] * 0.012, (0.05, 0.6, 1), bd[8], 0.026, 0.15, (0.02, 0.09, 0.14), "cloth", "DEF-head", 0.003, 0.1) # a roller's blue feather
    topknot(g, m, (0.1, 0.03, 0.012), (0.3, 0.1, 0.03))
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.36, 0.14, 0.025), white=(0.62, 0.55, 0.45), glow=False)


def topknot(g, m, col, tip, n=54, seed=4, length=0.15):
    """Long hair drawn back from the brow into a tail high on the head."""
    k = m["top"] + [0, 0.055, -0.004]
    hc = np.array([0, m["ear"][1], m["brow"][2] + 0.02])
    pts, nos = g.scalp(n, lambda p, no: p[2] > m["brow"][2] + 0.04 - 0.8 * max(0, p[1] - m["ear"][1]) and p[1] > m["brow"][1] + 0.03, seed)
    rng = np.random.default_rng(seed)
    for a in pts:
        mid = (a + k) / 2
        mid = hc + unit(mid - hc) * max(np.linalg.norm(a - hc), np.linalg.norm(mid - hc)) * 1.16
        t = np.linspace(0, 1, 6)[:, None]
        g.tube((1 - t) ** 2 * a + 2 * t * (1 - t) * mid + t ** 2 * k, [0.006, 0.0075, 0.0075, 0.007, 0.006, 0.004], np.array(col) * rng.uniform(0.8, 1.5), "hair", "DEF-head", 5, 0.7, along=t[:, 0])
    g.ball(k + [0, 0.004, 0.004], (0.02, 0.02, 0.013), MADDER, "cloth", "DEF-head", 10, 6)
    for i in range(16):
        a = rng.uniform(0, 2 * np.pi)
        o = np.array([np.cos(a) * 0.5, np.sin(a) * 0.4 + 0.75, rng.uniform(0.1, 0.7)])
        L = length * rng.uniform(0.7, 1.15)
        t = np.linspace(0, 1, 7)[:, None]
        q = k + unit(o) * t * L + np.array([0, 0.02, -L * 0.95]) * t ** 2.2
        g.tube(q, [0.006, 0.0085, 0.009, 0.0085, 0.007, 0.005, 0.0012], np.asarray(col) * (1 - t) + np.asarray(tip) * t, "hair", "DEF-head", 5, 0.7, along=t[:, 0])


def dress_runner(g, m):
    top = m["waist"] - 0.02
    g.skirt(top, m["knee"] + 0.17, OCHRE, LEAF, flare=0.03, pleats=11, depth=0.008, off=0.01, ragged=0.05)
    p, d, _, _ = g.around(np.array([0, g.bones["DEF-hips"][0][1], top]), (0, 0, 1), 40, 0.016, soft=4)
    for z in (0.012, -0.01):
        g.tube(p + [0, 0, z], 0.011, CORD, "cloth", "DEF-hips", 6, closed=True)
    g.panel(p[1] + d[1] * 0.012 - [0, 0, 0.01], 0.06, 0.08, 0.27, OCHRE, LEAF, folds=3, depth=0.007)
    pouch(g, p[-9] + [0, 0, -0.01], d[-9], 0.075, 0.085, LEATHER)
    seeds(g, 0.05, 0.0062, [(0.26, 0.14, 0.06), (0.26, 0.14, 0.06), (0.42, 0.02, 0.012)])
    wraps(g, "DEF-forearm", np.linspace(0.6, 0.86, 4), LEATHER)
    wraps(g, "DEF-shin", np.linspace(0.6, 0.85, 4), (0.16, 0.08, 0.035), 0.028)
    headband(g, m, LEAF, 0.011)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.33, 0.13, 0.03), white=(0.62, 0.55, 0.45), glow=False)


def saffron_cloth(g, m, top, hem, col, border):
    """A dhoti: pleats all round, the gathered end hanging in front, a sash."""
    g.skirt(top, hem, col, border, flare=0.05, pleats=20, depth=0.012, off=0.012)
    p, d, _, _ = g.around(np.array([0, g.bones["DEF-hips"][0][1], top]), (0, 0, 1), 40, 0.018, soft=4)
    g.panel(p[1] + d[1] * 0.014 - [0, 0, 0.01], 0.1, 0.17, top - hem - 0.02, col, border, folds=5, depth=0.012)
    return p, d


def thread(g, m, col=(0.7, 0.62, 0.42)):
    """The sacred thread, from the left shoulder to the right hip."""
    from designs import strap
    strap(g, m["shoulder"] + 0.02, m["waist"] + 0.02, 0.012, 0.004, col, "cloth", off=0.01, side=-1)


def dress_hanuman(g, m):
    from designs import anklets, armlets, belt, bracers, crown, earrings, necklace
    top = m["waist"] - 0.01
    saffron_cloth(g, m, top, m["knee"] - 0.02, (0.5, 0.13, 0.012), OLDGOLD)
    belt(g, top + 0.012, OLDGOLD, 0.04, 0.055, tassels=False, off=0.024)
    thread(g, m)
    necklace(g, 0.05, 0.008, 0.0085, OLDGOLD, "brass", every=0.017)
    # a garland of tulsi leaves over the beads
    p, d = necklace(g, 0.21, 0.012, 0.007, (0.2, 0.11, 0.05), "wood", every=0.014, wide=1.15)
    for i in range(0, len(p)):
        o = d[i]
        g.leaf(p[i] + o * 0.008, unit(np.array([0.5 * (-1) ** i, 0, -1.0])), o, 0.02, 0.036, np.array([0.045, 0.13, 0.03]) * (0.8 + 0.5 * (i % 3) / 2), "cloth", "trunk", 0.003, 0.2)
    armlets(g, OLDGOLD, 0.5, 0.055)
    bracers(g, OLDGOLD, 0.007)
    anklets(g, OLDGOLD, bells=False)
    earrings(g, m, 0.02, OLDGOLD)
    crown(g, m, 2, OLDGOLD, 0.085, wide=0.8, monster=False)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.42, 0.2, 0.03), white=(0.66, 0.6, 0.5), glow=False)


def dress_jambavan(g, m):
    from designs import beard, bracers, earrings, necklace
    top = m["waist"] - 0.02
    p, d = saffron_cloth(g, m, top, m["knee"] + 0.05, (0.26, 0.03, 0.025), OLDGOLD)
    for k, z in enumerate((0.024, 0.0, -0.022)):
        g.tube(p + d * 0.004 + [0, 0, z], 0.0145, np.array(OCHRE) * (0.8 + 0.15 * k), "cloth", "DEF-hips", 6, closed=True)
    # a necklace of old amber and bear's claws
    seeds(g, 0.05, 0.011, [(0.5, 0.2, 0.03), (0.36, 0.12, 0.02), (0.62, 0.36, 0.09)], every=0.024)
    q, o = necklace(g, 0.14, 0.012, 0.006, (0.2, 0.11, 0.05), "wood", every=0.016, wide=1.1)
    for i in list(range(0, 13, 2)) + list(range(44, 56, 2)):
        g.tooth(q[i] + o[i] * 0.01, (0, -0.25, -1), 0.055, 0.0095, "trunk", bend=(0, 0.012, 0))
    thread(g, m)
    bracers(g, OLDGOLD, 0.008)
    g.band("DEF-upper_arm.L", 0.5, 0.03, 0.009, OLDGOLD, beads=9)
    g.band("DEF-upper_arm.R", 0.5, 0.03, 0.009, OLDGOLD, beads=9)
    g.claws(0.055, 0.0085, (0.06, 0.05, 0.045))
    beard(g, m, 46, 0.13, 0.0075, (0.16, 0.14, 0.12), (0.42, 0.39, 0.35))
    for s in (1, -1):
        e = np.array([s * m["ear"][0] * 0.8, m["ear"][1] - 0.012, m["brow"][2] + 0.05])
        out = unit(np.array([s * 0.55, -0.1, 0.8]))
        g.ball(e + out * 0.012, (0.027, 0.015, 0.029), (0.035, 0.024, 0.018), "cloth", "DEF-head", 14, 9)
        g.ball(e + out * 0.013 + [0, -0.009, 0], (0.017, 0.011, 0.018), (0.07, 0.048, 0.035), "cloth", "DEF-head", 12, 8)
    # a broad black nose
    g.ball(m["nose"] + [0, -0.002, 0.004], (0.029, 0.019, 0.02), (0.018, 0.014, 0.014), "flesh", "DEF-head", 12, 8)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.2, 0.08, 0.02), white=(0.5, 0.42, 0.34), glow=False)


# ------------------------------------------------------------------ the bear
BEAR = {
    "nose/nose-scale-depth-decr": 0.4, "nose/nose-scale-horiz-incr": 0.6, "nose/nose-scale-vert-decr": 0.5, "mouth/mouth-scale-horiz-incr": 0.8,
    "mouth/mouth-upperlip-volume-decr": 1.0, "mouth/mouth-lowerlip-volume-decr": 0.9, "chin/chin-prominent-decr": 0.4, "chin/chin-width-incr": 0.8,
    "forehead/forehead-trans-backward": 0.4, "ears/~-ear-scale-incr": 1.6, "ears/~-ear-wing-incr": 1.8, "ears/~-ear-shape-round": 1.0, "ears/~-ear-trans-up": 1.0,
    "eyebrows/eyebrows-trans-forward": 0.5, "cheek/~-cheek-bones-incr": 0.8, "head/head-fat-incr": 0.8, "neck/neck-double-incr": 0.8,
}


def bear_face(low, m, push):
    """A long blunt muzzle, small deep eyes, wide cheeks."""
    eyes = np.array([m["eye_l"], m["eye_r"]])  # they move with the lids
    skin = low

    def both(at, *a):
        push(skin, at, *a)
        push(eyes, at, *a)

    lip = m["lip"] + [0, 0.012, 0.004]
    both(lip, 0.125, [0, -0.075, 0.012], (0.95, 0.45, 1.0))
    both(lip + [0, -0.05, 0.012], 0.075, [0, -0.05, 0.004], (0.85, 0.5, 0.95))
    m["nose"] = m["nose"] + [0, -0.112, -0.004]
    m["lip"] = m["lip"] + [0, -0.105, 0.008]
    m["chin"] = m["chin"] + [0, -0.03, 0]
    # a flat skull; heavy cheeks
    both(m["brow"] + [0, 0.0, 0.05], 0.1, [0, 0.02, -0.014], (0.7, 1, 1))
    for s in (1, -1):
        both(m["mouth"] * [0, 1, 1] + [s * 0.08, 0.05, 0.0], 0.09, [s * 0.026, 0.0, 0])
    m["eye_l"], m["eye_r"] = eyes[0] + [0, 0.0035, 0], eyes[1] + [0, 0.0035, 0]
    push(low, m["eye_l"] + [0, 0, 0.012], 0.016, [0, 0, 0.004])
    push(low, m["eye_r"] + [0, 0, 0.012], 0.016, [0, 0, 0.004])
    # a man's ears vanish into the fur (dress_jambavan sets round ones high on the head)
    for s in (1, -1):
        d = np.linalg.norm((low - m["ear"] * [s, 1, 1]) * [0.5, 1, 1], axis=1)
        k = np.clip((0.07 - d) / 0.02, 0, 1)
        side = m["ear"][0] * 0.86
        low[:, 0] -= s * k * np.maximum(low[:, 0] * s - side, 0) * 0.9


def bear_skin(p, m):
    """Bare: only the tip of the muzzle and a little round the eyes."""
    e = np.minimum(np.linalg.norm(p - m["eye_l"], axis=1), np.linalg.norm(p - m["eye_r"], axis=1))
    a = np.clip((0.02 - e) / 0.008, 0, 1)
    b = np.clip((0.03 - np.linalg.norm((p - m["nose"]) * [0.9, 0.7, 1.0], axis=1)) / 0.01, 0, 1)
    return np.maximum(a, b)


FACES = {"ape": face, "bear": bear_skin}


LIMBS = {"DEF-forearm": (1.02, 1.08), "DEF-hand": (1.08, 1.08), "DEF-foot": (1.08, 1.08), "DEF-upper_arm": (0.98, 1.05), "DEF-thigh": (1.0, 0.95), "DEF-shin": (1.0, 0.95)}
WY, MY = M + "universal-female-young-", M + "universal-male-young-"
DESIGNS = {
    "chapala": {
        "macro": {**people("female"), WY + "maxmuscle-averageweight": 0.55, WY + "averagemuscle-averageweight": 0.45},
        "targets": {**APE, "stomach/stomach-tone-incr": 0.8, "arms/~-upperarm-muscle-incr": 0.4, "arms/~-lowerarm-muscle-incr": 0.5, "torso/torso-vshape-incr": 0.3, "nose/nose-scale-horiz-incr": 0.6},
        "scale": {**LIMBS, "DEF-head": (1.13, 1.1), "DEF-neck": (1.12, 0.92)},
        "stoop": (7, 6), "eye": 1.22, "carve": 0.8, "teeth": False, "mould": ape_face, "fur": fur, "out": "vanara",
        "skin": {"base": (0.17, 0.062, 0.022), "dark": (0.06, 0.02, 0.009), "light": (0.4, 0.19, 0.08), "face": (0.3, 0.145, 0.09), "paint": "vanara", "cracks": 0.0},
        "dress": dress_chapala, "height": 1.62},
    "runner": {
        "macro": {**people("male"), MY + "averagemuscle-averageweight": 0.6, MY + "averagemuscle-minweight": 0.4},
        "targets": {**APE, "stomach/stomach-tone-incr": 0.7, "ears/~-ear-wing-incr": 2.0},
        "scale": {**LIMBS, "DEF-head": (1.18, 1.15), "DEF-neck": (1.1, 0.9)},
        "stoop": (10, 8), "eye": 1.3, "carve": 0.3, "teeth": False, "mould": ape_face, "fur": fur, "out": "vanara",
        "skin": {"base": (0.22, 0.105, 0.04), "dark": (0.075, 0.032, 0.014), "light": (0.46, 0.27, 0.12), "face": (0.27, 0.135, 0.088), "paint": "vanara", "cracks": 0.0},
        "dress": dress_runner, "height": 1.55},
    "hanuman": {
        "macro": {**people("male"), MY + "maxmuscle-averageweight": 1.0},
        "targets": {**APE, "stomach/stomach-tone-incr": 1.0, "arms/~-upperarm-muscle-incr": 1.0, "arms/~-lowerarm-muscle-incr": 1.0, "arms/~-upperarm-shoulder-muscle-incr": 1.0,
                    "torso/torso-muscle-pectoral-incr": 0.8, "torso/torso-muscle-dorsi-incr": 1.0, "torso/torso-vshape-incr": 0.9, "legs/~-upperleg-muscle-incr": 0.7, "neck/neck-scale-horiz-incr": 0.7, "ears/~-ear-wing-incr": 0.9},
        "scale": {**LIMBS, "DEF-head": (1.12, 1.12), "DEF-neck": (1.2, 0.88), "DEF-upper_arm": (1.1, 1.03), "DEF-forearm": (1.14, 1.06), "DEF-hand": (1.16, 1.1), "DEF-spine.003": (1.08, 1.0)},
        "stoop": (4, 3), "eye": 1.22, "carve": 1.1, "teeth": False, "mould": ape_face, "fur": lambda low, m, w, g: fur(low, m, w, g, 0.8), "out": "vanara",
        "skin": {"base": (0.3, 0.135, 0.036), "dark": (0.15, 0.055, 0.014), "light": (0.44, 0.24, 0.085), "face": (0.4, 0.135, 0.075), "paint": "vanara", "cracks": 0.0},
        "dress": dress_hanuman, "height": 1.95},
    "jambavan": {
        "macro": {M + "asian-male-young": 0.5, M + "african-male-young": 0.5, MY + "maxmuscle-maxweight": 1.0},
        "targets": {**BEAR, "stomach/stomach-pregnant-incr": 0.6, "torso/torso-scale-depth-incr": 0.8, "torso/torso-scale-horiz-incr": 0.8, "arms/~-upperarm-muscle-incr": 0.8, "arms/~-lowerarm-muscle-incr": 1.0, "torso/torso-muscle-dorsi-incr": 1.0},
        "scale": {"DEF-head": (1.24, 1.12), "DEF-neck": (1.5, 0.55), "DEF-hand": (1.4, 1.15), "DEF-forearm": (1.25, 1.02), "DEF-upper_arm": (1.18, 1.0), "DEF-spine.003": (1.14, 1.04), "DEF-spine.002": (1.12, 1.02), "DEF-hips": (1.08, 1.0), "DEF-thigh": (1.1, 0.86), "DEF-shin": (1.15, 0.84), "DEF-foot": (1.28, 1.12)},
        "stoop": (13, 7), "eye": 1.2, "carve": 0.4, "teeth": False, "mould": bear_face, "fur": lambda low, m, w, g: np.clip(fur(low, m, w, g, 1.45, bear_skin), 0, 1), "out": "vanara",
        "skin": {"base": (0.05, 0.033, 0.024), "dark": (0.011, 0.009, 0.009), "light": (0.3, 0.2, 0.115), "face": (0.045, 0.034, 0.032), "face_of": "bear", "paint": "vanara", "cracks": 0.0},
        "dress": dress_jambavan, "height": 2.05},
}
