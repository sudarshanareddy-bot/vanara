"""The line-up. Each design is a body (shape targets and bone sizes), a face,
a skin to paint and a function that dresses him.

Where they come from: the Sundara Kanda has Hanuman count Ravana's rakshasas:
huge-bellied, gaunt, big-eared, copper-eyed, shaggy, in hides or garlands,
carrying spears, clubs, bows and swords. The ornaments, bulging eyes, curled
moustache, flame hair and tall crowns follow South Indian door guardians
(dvarapalas) and the demon roles of Theyyam, Kathakali and Yakshagana.
"""
import numpy as np

from gear import BONE, CRIMSON, GOLD, IRON, OLDGOLD, frame, unit

M = "macrodetails/"
MY = M + "universal-male-young-"
MO = M + "universal-male-old-"
X = "expression/units/caucasian/"


def race(age="young", a=0.45):
    return {M + "caucasian-male-" + age: 1 - a, M + "african-male-" + age: a}


SNARL = {
    X + "eyebrows-~-down": 1.5, X + "nose-~-elevation": 1.3, X + "mouth-upward-retraction": 1.0, X + "eye-~-opened-up": 1.1,
    X + "mouth-open": 0.55, X + "mouth-retraction": 0.7, X + "nose-~-dilatation": 1.2,
    "eyebrows/eyebrows-trans-forward": 1.2, "eyebrows/eyebrows-angle-up": 1.0,
    "nose/nose-flaring-incr": 1.2, "nose/nose-scale-horiz-incr": 1.4, "nose/nose-width1-incr": 1.0, "nose/nose-width2-incr": 1.0,
    "mouth/mouth-scale-horiz-incr": 1.3, "mouth/mouth-laugh-lines-in": 1.3,
    "chin/chin-width-incr": 1.3, "chin/chin-prominent-incr": 0.9,
    "cheek/~-cheek-bones-incr": 1.4,
}


# ------------------------------------------------------------ shared pieces
def bracers(g, col=GOLD, thick=0.008, t=(0.62, 0.9), studs=8, kind="brass"):
    for S in "LR":
        g.band("DEF-forearm." + S, t[0], 0.018, thick * 0.9, col, kind)
        g.band("DEF-forearm." + S, t[1], 0.026, thick, col, kind, beads=studs, bead_col=CRIMSON if kind == "brass" else None)


def armlets(g, col=GOLD, t=0.5, plate=0.07, kind="brass", gem=CRIMSON):
    """Armlets with a pointed plate standing up from them, as the door guardians wear."""
    for S, s in (("L", 1), ("R", -1)):
        b = "DEF-upper_arm." + S
        g.band(b, t, 0.026, 0.008, col, kind, beads=9)
        c, ax = g.on(b, t)
        up = np.array([0, 0, 1.0])
        r = g.out(c, up) or 0.06
        at = c + up * (r + 0.006)
        g.leaf(at - ax * 0.01, -ax, up, plate * 0.9, plate * 1.3, col, kind, b, 0.007, 0.12)
        g.ball(at - ax * 0.02 + up * 0.008, plate * 0.13, gem, "brass", b)


def anklets(g, col=GOLD, kind="brass", bells=True):
    for S in "LR":
        b = "DEF-shin." + S
        g.band(b, 0.9, 0.022, 0.012, col, kind, off=0.004)
        if bells:
            c, ax = g.on(b, 0.945)
            p, d, _, _ = g.around(c, ax, 24, 0.012, reach=0.3)
            g.string(p, 0.024, 0.0095, np.array(col) * 0.8, kind, b)


def earrings(g, m, size, col=GOLD):
    for s in (1, -1):
        lobe = m["ear_low"] * [s, 1, 1]
        a = np.linspace(0, 2 * np.pi, 14, endpoint=False)
        c = lobe + np.array([s * 0.006, 0, -size * 0.8])
        ring = c + np.stack([np.zeros(14), np.cos(a) * size, np.sin(a) * size], 1)
        g.tube(ring, size * 0.24, col, "brass", "DEF-head", 6, closed=True)
        g.ball(c, size * 0.5, CRIMSON, "brass", "DEF-head", 8, 5)


def belt(g, z, col=GOLD, width=0.05, face=0.075, kind="brass", tassels=True, off=0.02):
    """A broad belt with a kirtimukha, the devouring lion face, as its buckle."""
    hip = g.bones["DEF-hips"][0]
    c = np.array([0, hip[1], z])
    p, d, ang, ax = g.around(c, (0, 0, 1), 44, off, soft=5)
    h = width / 2
    prof = [[0, -h], [0.012, -h], [0.013, -h * 0.6], [0.008, -h * 0.5], [0.012, 0], [0.008, h * 0.5], [0.013, h * 0.6], [0.012, h], [0, h]]
    g.sweep(p, prof, col, kind, "DEF-hips", out=d, closed=True, prof_closed=False)
    g.string(p + d * 0.013, 0.034, 0.0075, np.array(col) * 1.1, kind, "DEF-hips")
    f = p[0] + d[0] * 0.012
    kirtimukha(g, f, d[0], face, col, "DEF-hips", kind)
    if tassels:
        for i in range(3, 42, 4):
            q = p[i] + d[i] * 0.012
            L = 0.09 + 0.03 * (i % 3)
            path = [q + np.array([0, 0, -h]) + d[i] * 0.004 * k - np.array([0, 0, L * k / 4]) for k in range(5)]
            g.tube(path, [0.005, 0.005, 0.006, 0.01, 0.004], col, kind, "DEF-hips", 5)
    return p, d


def kirtimukha(g, at, out, s, col, bone, kind="brass", up=(0, 0, 1)):
    o, u = unit(out), unit(up)
    side = np.cross(u, o)
    P = lambda x, y, z: np.asarray(at) + side * x * s + o * y * s + u * z * s
    B = lambda x, y, z, r, c=col, k=kind, st=None: g.ball(P(x, y, z), np.asarray(r) * s, c, k, bone, 8, 5)
    B(0, 0.0, 0, 0.5)
    B(0, 0.34, -0.02, 0.15)
    for x in (-1, 1):
        B(0.25 * x, 0.32, 0.14, 0.13, (0.75, 0.7, 0.6))
        B(0.25 * x, 0.43, 0.13, 0.055, (0.5, 0.02, 0.01))
        B(0.3 * x, 0.3, -0.12, 0.15)
        g.tooth(P(0.2 * x, 0.38, -0.2), -u, 0.26 * s, 0.05 * s, bone)
        path = [P(0.3 * x, 0.1, 0.3), P(0.5 * x, 0.12, 0.5), P(0.72 * x, 0.1, 0.45), P(0.72 * x, 0.1, 0.27)]
        g.tube(path, np.array([0.11, 0.09, 0.06, 0.03]) * s, col, kind, bone, 6)
    for i in range(9):
        a = np.pi * (i / 8 - 0.0)
        d = side * np.cos(a) + u * np.sin(a)
        g.leaf(np.asarray(at) + d * 0.42 * s, d, o, 0.24 * s, 0.34 * s, col, kind, bone, 0.02 * s, 0.1)


def moustache(g, m, length, r, col, up=1.0, tip=None):
    """Thick, and curled up at the ends, as on the door guardians."""
    base = m["lip"]
    for s in (1, -1):
        pts = [[0.004, 0.0, 0.0], [0.3, -0.03, -0.1], [0.62, 0.1, -0.1], [0.92, 0.32, 0.1 * up], [1.05, 0.5, 0.42 * up], [0.92, 0.56, 0.68 * up], [0.74, 0.52, 0.66 * up]]
        path = np.array([[s * a, b, c] for a, b, c in pts]) * length + base + [0, -r * 0.35, 0]
        t = np.linspace(0, 1, 13)
        path = np.stack([np.interp(t, np.linspace(0, 1, 7), path[:, k]) for k in range(3)], 1)
        path[1:-1] = (path[:-2] + 2 * path[1:-1] + path[2:]) / 4
        rad = r * (0.75 + 0.6 * t - 1.25 * t ** 2.5)
        g.tube(path, np.maximum(rad, r * 0.12), col, "hair", "DEF-head", 7, 0.8, along=t)


def fangs(g, m, long, r, low=0.0):
    c = m["mouth"]
    w = m["mouth_w"]
    for s in (1, -1):
        g.tooth([s * w * 0.56, m["lip"][1] + 0.012, m["lip_up"] + long * 0.12], (s * 0.12, -0.14, -1), long, r, bend=(-s * 0.003, 0.004, 0))
        if low:
            g.tooth([s * w * 0.78, m["lip"][1] + 0.018, m["lip_low"] - low * 0.1], (s * 0.25, -0.2, 1), low, r * 1.15, bend=(s * 0.006, 0.004, 0))


def flames(g, m, n, length, r, col, tip, back=0.4, seed=5, spread=0.35, front=0.02):
    """Hair standing up like fire (jvala-kesha)."""
    top, brow = m["top"], m["brow"]
    roots = g.scalp(n, lambda p, no: p[2] > brow[2] + 0.022 - 0.75 * max(0.0, p[1] - m["ear"][1]) - (0.05 if p[1] > m["ear"][1] else 0.0) and p[1] > brow[1] + front and (no[2] > -0.2 or p[1] > m["ear"][1]), seed)

    def flow(p, no, t):
        q = np.array([no[0] * (1 + spread), no[1] + back * t, max(no[2], 0) * 0.6 + 0.55 + 1.2 * t])
        q[0] *= 1 - 0.9 * t
        return q
    g.locks(roots, flow, length, r, col, tip, seed=seed, curl=0.55, seg=10, sides=5)


def mane(g, m, n, length, r, col, tip=None, seed=6, curl=0.35, front=0.03):
    roots = g.scalp(n, lambda p, no: p[2] > m["brow"][2] + 0.02 - 1.0 * max(0.0, p[1] - m["ear"][1]) - (0.06 if p[1] > m["ear"][1] else 0.0) and p[1] > m["brow"][1] + front, seed)

    def flow(p, no, t):
        return np.array([no[0] * (1.2 - t), max(no[1], 0.15) * 1.0 + 0.55 * (1 - t), 0.35 - 1.7 * t])
    g.locks(roots, flow, length, r, col, tip, seed=seed, curl=curl, seg=8)


def beard(g, m, n, length, r, col, tip=None, seed=8):
    c, w = m["chin"], m["mouth_w"]
    rng = np.random.default_rng(seed)
    pts, nos = [], []
    for i in range(n):
        s = rng.random() * 2 - 1
        p, no = g.nearest(c + [s * w * 1.35, 0.045 * abs(s) ** 1.5 + 0.004, 0.012 + 0.05 * abs(s) ** 2 + rng.random() * 0.012])
        pts.append(p)
        nos.append(no)
    g.locks((pts, nos), lambda p, no, t: np.array([no[0] * 0.5, -0.55 + 0.5 * t, -0.9]), length, r, col, tip, seed=seed, curl=0.3, seg=6)


def necklace(g, drop, off, r, col, kind="brass", every=0.02, vary=0.3, wide=1.0):
    """Hangs round the neck down on the chest. drop: how deep the front hangs."""
    n0, h0 = g.bones["DEF-neck"][0], g.bones["DEF-head"][0]
    c = n0 * 0.6 + h0 * 0.4
    side = max(g.out(c, np.array([1.0, 0, 0])) or 0.06, 0.05) * 1.25 * wide
    ang = np.linspace(0, 2 * np.pi, 56, endpoint=False)
    p, d = [], []
    for a in ang:
        f = (0.5 + 0.5 * np.cos(a))
        x = np.sin(a) * (side + 0.35 * drop * f)
        q = np.array([x, c[1] - np.cos(a) * side * 0.9, c[2] - 0.02 - (drop + 0.05) * f ** 1.7])
        if np.cos(a) > 0:
            q[1] -= 0.12 * f
        at, no = g.nearest(q)
        p.append(at)
        d.append(no)
    p, d = np.array(p), np.array(d)
    for _ in range(3):
        p = (np.roll(p, 1, 0) + 2 * p + np.roll(p, -1, 0)) / 4
        d = unit(np.roll(d, 1, 0) + 2 * d + np.roll(d, -1, 0))
    # smoothing must not sink it into him
    for i in range(len(p)):
        at, no = g.nearest(p[i])
        p[i] = p[i] + no * max(0.0, off - (p[i] - at) @ no)
    if every:
        g.string(p, every, r, col, kind, "trunk", vary=vary)
    return p, d


def strap(g, z0, z1, w, thick, col, kind="leather", off=0.004, side=1, stud=None):
    """A belt across the chest from one shoulder to the other hip."""
    c = np.array([0, g.bones["DEF-spine.002"][0][1], (z0 + z1) / 2])
    ax = unit([-(z0 - z1) * side / 0.36, 0, 1.0])
    p, d, _, ax = g.around(c, ax, 48, off, soft=3)
    h = w / 2
    g.sweep(p, [[0, -h], [thick, -h * 0.9], [thick, h * 0.9], [0, h]], col, kind, "skin", out=d, closed=True, prof_closed=False)
    if stud is not None:
        g.string(p + d * thick, 0.045, w * 0.16, stud, "brass", "skin")
    return p, d


# ------------------------------------------------------------------- weapons
# Each stands along Z with the fist at 0.
def shaft(g, lo, hi, r, col=(0.12, 0.065, 0.03), wraps=()):
    z = np.linspace(lo, hi, 9)
    wob = np.stack([np.sin(z * 5) * 0.004, np.cos(z * 4) * 0.004, z], 1)
    g.tube(wob, r, col, "wood", "w", 8, along=z)
    for a, b, c, k in wraps:
        zz = np.arange(a, b, r * 0.9)
        g.lathe((0, 0, 0), (0, 0, 1), [[r * (1.12 + 0.14 * (i % 2)), q] for i, q in enumerate(zz)], c, k, "w", 9)


def blade(g, outline, thick, col, kind="iron", edge=(0.4, 0.39, 0.38)):
    """outline: [z, back edge x, front edge x]. A flat blade with ground edges."""
    o = np.asarray(outline, float)
    v, c = [], []
    for z, a, b in o:
        mid = (a + b) / 2
        q = b - a
        for x, y, e in ((a, 0, 1), (a + q * 0.22, 1, 0), (mid, 1.25, 0), (b - q * 0.22, 1, 0), (b, 0, 1), (b - q * 0.22, -1, 0), (mid, -1.25, 0), (a + q * 0.22, -1, 0)):
            v.append([x, y * thick / 2 * min(1, abs(q) / 0.03), z])
            c.append(edge if e else col)
    n = len(o)
    f = [[j * 8 + i, j * 8 + (i + 1) % 8, (j + 1) * 8 + (i + 1) % 8, (j + 1) * 8 + i] for j in range(n - 1) for i in range(8)]
    g.add(v, f, c, kind, "w")


def spear(g):
    shaft(g, -0.95, 1.05, 0.016, wraps=((-0.13, 0.13, (0.2, 0.03, 0.02), "leather"), (0.84, 0.98, (0.2, 0.03, 0.02), "leather")))
    g.lathe((0, 0, 0), (0, 0, 1), [[0.017, 0.98], [0.03, 1.0], [0.026, 1.06], [0.036, 1.08], [0.016, 1.12]], OLDGOLD, "brass", "w", 12)
    blade(g, [[1.08, -0.014, 0.014], [1.14, -0.055, 0.055], [1.18, -0.062, 0.062], [1.28, -0.045, 0.045], [1.42, -0.02, 0.02], [1.52, -0.001, 0.001]], 0.016, IRON)
    for s in (1, -1):
        g.tooth((s * 0.02, 0, 1.07), (s, 0, 0.25), 0.1, 0.012, "w", bend=(0, 0, -0.07), col=IRON)
    rng = np.random.default_rng(1)
    for i in range(9):
        a = i / 9 * 6.283
        d = np.array([np.cos(a), np.sin(a), 0])
        q = [d * 0.018 + [0, 0, 0.98]]
        for k in range(1, 5):
            q.append(q[0] + d * 0.018 * k - np.array([0, 0, 0.05 * k + rng.random() * 0.01]))
        g.tube(q, [0.006, 0.01, 0.011, 0.008, 0.002], (0.4, 0.03, 0.02) if i % 3 else (0.02, 0.015, 0.015), "hair", "w", 5)
    g.lathe((0, 0, 0), (0, 0, 1), [[0.004, -1.05], [0.02, -0.97], [0.022, -0.92], [0.017, -0.9]], IRON, "iron", "w", 10)


def khadga(g):
    """The broad forward-heavy sword of temple guardians."""
    shaft(g, -0.09, 0.1, 0.0155, (0.1, 0.02, 0.015), wraps=((-0.08, 0.09, (0.14, 0.02, 0.015), "leather"),))
    g.lathe((0, 0, 0), (0, 0, 1), [[0.0, -0.17], [0.012, -0.15], [0.034, -0.125], [0.036, -0.105], [0.016, -0.09]], GOLD, "brass", "w", 12)
    g.lathe((0, 0, 0), (0, 0, 1), [[0.018, 0.09], [0.075, 0.105], [0.08, 0.12], [0.03, 0.14], [0.022, 0.16]], GOLD, "brass", "w", 14, flat=0.55)
    pts = [[0.14, -0.028, 0.03], [0.22, -0.026, 0.03], [0.36, -0.03, 0.036], [0.5, -0.032, 0.052], [0.62, -0.026, 0.082], [0.72, -0.008, 0.108], [0.79, 0.03, 0.112], [0.84, 0.075, 0.1], [0.865, 0.096, 0.098]]
    blade(g, pts, 0.017, IRON)
    for z in (0.24, 0.32, 0.4):
        g.ball((0.002, 0, z), (0.011, 0.012, 0.011), GOLD, "brass", "w", 8, 5)
    path = [[0.012, 0.0, 0.1], [0.075, 0, 0.07], [0.082, 0, 0.0], [0.06, 0, -0.07], [0.012, 0, -0.105]]
    g.tube(path, [0.007, 0.009, 0.009, 0.008, 0.006], GOLD, "brass", "w", 6)


def shield(g):
    """A round hide shield with iron bosses. The arm goes behind it; it faces -Y."""
    F = (0, -1, 0)
    R = 0.33
    g.lathe((0, 0, 0), F, [[R * 0.97, -0.055], [R, -0.045], [R * 0.99, -0.03], [R * 0.93, -0.028]], GOLD, "brass", "w", 36, front=(0, 0, 1))
    g.lathe((0, 0, 0), F, [[R * 0.95, -0.036], [R * 0.75, 0.0], [R * 0.5, 0.026], [R * 0.3, 0.04]], [(0.1, 0.012, 0.01), (0.17, 0.018, 0.012), (0.17, 0.018, 0.012), (0.1, 0.012, 0.01)], "hide", "w", 36, front=(0, 0, 1))
    g.lathe((0, 0, 0), F, [[R * 0.93, -0.05], [R * 0.5, 0.0], [0.0, 0.015]], (0.08, 0.05, 0.03), "leather", "w", 24, front=(0, 0, 1))
    g.lathe((0, 0, 0), F, [[R * 0.62, 0.012], [R * 0.6, 0.024], [R * 0.56, 0.024], [R * 0.54, 0.02]], GOLD, "brass", "w", 36, front=(0, 0, 1))
    g.lathe((0, 0, 0), F, [[R * 0.32, 0.036], [R * 0.3, 0.052], [R * 0.2, 0.08], [R * 0.07, 0.1], [R * 0.05, 0.13], [0.0, 0.19]], IRON, "iron", "w", 20, front=(0, 0, 1))
    for i in range(12):
        a = i / 12 * 6.283
        g.ball((np.cos(a) * R * 0.79, 0.004, np.sin(a) * R * 0.79), 0.019, IRON if i % 3 else GOLD, "iron" if i % 3 else "brass", "w", 8, 5)
    for i in range(12):
        a = i / 12 * 6.283
        d = np.array([np.cos(a), 0, np.sin(a)])
        g.leaf(d * R * 0.34 + [0, -0.03, 0], d, (0, -1, 0), 0.05, 0.065, GOLD, "brass", "w", 0.004, 0.0)


def club(g):
    """A tree trunk bound and spiked with iron."""
    shaft(g, -0.3, 0.4, 0.03, (0.1, 0.055, 0.028), wraps=((-0.26, 0.18, (0.1, 0.05, 0.03), "leather"),))
    z = np.linspace(0.3, 1.32, 9)
    r = np.array([0.045, 0.062, 0.085, 0.108, 0.125, 0.138, 0.145, 0.138, 0.09])
    g.tube(np.stack([np.sin(z * 6) * 0.01, np.cos(z * 5) * 0.01, z], 1), r, (0.13, 0.075, 0.04), "wood", "w", 12, along=z)
    for q, w in ((0.5, 0.075), (0.78, 0.112), (1.02, 0.134), (1.25, 0.142)):
        g.lathe((0, 0, q), (0, 0, 1), [[w * 0.95, -0.04], [w * 1.12, -0.035], [w * 1.12, 0.035], [w * 0.95, 0.04]], IRON, "iron", "w", 16)
    k = 0
    for q, w, n in ((0.78, 0.12, 5), (1.02, 0.142, 7), (1.25, 0.15, 7)):
        for i in range(n):
            a = 6.283 * i / n + k
            d = np.array([np.cos(a), np.sin(a), 0.12])
            g.tooth(d * w + [0, 0, q], d, 0.13, 0.026, "w", col=(0.2, 0.19, 0.18))
        k += 0.4
    g.lathe((0, 0, -0.32), (0, 0, 1), [[0.0, -0.05], [0.045, -0.03], [0.05, 0.0], [0.036, 0.03]], IRON, "iron", "w", 12)


def bow(g):
    """A long horn bow. The fist is at 0, the string on the side of +Y."""
    t = np.linspace(-1, 1, 33)
    y = -0.02 + 0.26 * np.abs(t) ** 1.7 - 0.3 * np.clip(np.abs(t) - 0.78, 0, 1) ** 1.1 * 2.0
    z = t * 0.86
    r = 0.021 * (1 - 0.6 * np.abs(t)) + 0.004
    c = np.where((np.abs(t) > 0.72)[:, None], np.array(BONE)[None], np.array([0.09, 0.03, 0.018])[None])
    g.tube(np.stack([t * 0, y, z], 1), r, c, "wood", "w", 8, along=t * 3)
    for q in (0.1, 0.4, 0.72):
        for s in (1, -1):
            i = int(np.argmin(np.abs(t - s * q)))
            g.lathe((0, y[i], z[i]), (0, (y[min(i + 1, 32)] - y[i - 1]), z[min(i + 1, 32)] - z[i - 1]), [[r[i] * 1.0, -0.018], [r[i] * 1.45, -0.014], [r[i] * 1.45, 0.014], [r[i], 0.018]], GOLD, "brass", "w", 10)
    zz = np.linspace(-0.09, 0.09, 15)
    g.lathe((0, -0.02, 0), (0, 0, 1), [[0.025 + 0.003 * (i % 2), q] for i, q in enumerate(zz)], CRIMSON, "leather", "w", 9)
    e = y[1]
    g.tube([[0, e, z[1]], [0, e, 0], [0, e, z[-2]]], 0.0028, (0.5, 0.45, 0.35), "cloth", "w", 4)


def arrow(g, at=(0, 0, 0), bone="w", d=(0, 0, 1), length=0.72):
    F = np.stack([unit(np.cross(d, (0.3, 0.9, 0.1))), np.zeros(3), unit(d)], 1)
    F[:, 1] = np.cross(F[:, 2], F[:, 0])
    P = lambda p: np.asarray(at) + F @ np.asarray(p, float)
    g.tube([P((0, 0, 0)), P((0, 0, length))], 0.006, (0.16, 0.09, 0.04), "wood", bone, 5)
    g.tube([P((0, 0, length - 0.01)), P((0, 0, length + 0.03)), P((0, 0, length + 0.12))], [0.008, 0.02, 0.0008], (0.24, 0.22, 0.2), "iron", bone, 4)
    for i in range(3):
        a = i * 2.094
        o = np.array([np.cos(a), np.sin(a), 0])
        n = g.n
        g.add([P((0, 0, 0.02)), P(o * 0.034 + [0, 0, 0.0]), P(o * 0.032 + [0, 0, 0.11]), P((0, 0, 0.15))], [[0, 1, 2, 3]], (0.33, 0.02, 0.015), "cloth", bone)


def staff(g):
    """A sorcerer's staff: skull, trident and a violet flame in the middle."""
    shaft(g, -1.0, 0.9, 0.018, (0.05, 0.03, 0.035), wraps=((-0.12, 0.12, (0.14, 0.03, 0.18), "leather"), (0.6, 0.72, (0.14, 0.03, 0.18), "leather")))
    g.skull((0, -0.005, 0.95), 0.13, (0, -1, 0), "w")
    for s in (1, -1):
        g.horn((s * 0.04, 0, 1.0), [(s, 0, 0.3), (s * 0.8, 0, 0.7), (0, 0, 1), (-s * 0.35, 0, 1)], 0.34, 0.02, (0.06, 0.05, 0.05), "w")
    g.ball((0, 0, 1.17), (0.045, 0.045, 0.07), (0.5, 0.12, 0.95), "glow", "w", 10, 7)
    for i in range(3):
        a = i * 2.1
        q = np.array([np.cos(a) * 0.03, np.sin(a) * 0.03, 0.88])
        L = 0.12 + 0.05 * i
        g.tube([q, q + [0.01, 0, -L / 2], q + [0.0, 0.01, -L]], 0.003, OLDGOLD, "brass", "w", 4)
        g.lathe(q - [0, 0, L], (0, 0, -1), [[0.003, -0.01], [0.012, 0.0], [0.016, 0.02], [0.022, 0.03]], OLDGOLD, "brass", "w", 8)
    g.lathe((0, 0, -1.0), (0, 0, 1), [[0.0, -0.1], [0.012, -0.05], [0.026, 0.0], [0.02, 0.04]], IRON, "iron", "w", 8)


def parashu(g):
    """Vikata's war axe: one crescent blade, one spike, a chain on the shaft."""
    shaft(g, -0.55, 0.92, 0.022, (0.07, 0.04, 0.025), wraps=((-0.2, 0.2, (0.1, 0.02, 0.015), "leather"), (0.4, 0.5, IRON, "iron")))
    n = 15
    a = np.linspace(-1.25, 1.25, n)
    v, c, f = [], [], []
    for i, q in enumerate(a):
        k = 1 - abs(q / 1.25) ** 2.2
        o = np.array([0.1 + 0.31 * np.cos(q * 0.93), 0, 0.72 + 0.37 * np.sin(q)])
        inn = np.array([0.02 + 0.15 * k * 0.2 + (1 - k) * 0.24, 0, 0.72 + 0.37 * np.sin(q) * (0.3 + 0.62 * (1 - k))])
        for p, y, e in ((inn, 0.02, 0), (inn * 0.35 + o * 0.65, 0.013, 0), (o, 0, 1), (inn * 0.35 + o * 0.65, -0.013, 0), (inn, -0.02, 0)):
            v.append(p + [0, y * (0.3 + 0.7 * k), 0])
            c.append((0.42, 0.4, 0.38) if e else IRON)
    for i in range(n - 1):
        for j in range(4):
            f.append([i * 5 + j, i * 5 + j + 1, (i + 1) * 5 + j + 1, (i + 1) * 5 + j])
        f.append([i * 5 + 4, i * 5, (i + 1) * 5, (i + 1) * 5 + 4])
    g.add(v, f, c, "iron", "w")
    g.tooth((-0.02, 0, 0.72), (-1, 0, 0.1), 0.26, 0.035, "w", bend=(0, 0, -0.05), col=IRON)
    g.lathe((0, 0, 0.72), (0, 0, 1), [[0.03, -0.09], [0.046, -0.07], [0.046, 0.07], [0.03, 0.09], [0.026, 0.2], [0.012, 0.3], [0.0, 0.4]], OLDGOLD, "brass", "w", 12)
    kirtimukha(g, (0.09, -0.018, 0.72), (0, -1, 0), 0.09, OLDGOLD, "w")
    kirtimukha(g, (0.09, 0.018, 0.72), (0, 1, 0), 0.09, OLDGOLD, "w")
    g.lathe((0, 0, -0.55), (0, 0, 1), [[0.0, -0.09], [0.03, -0.05], [0.036, 0.0], [0.024, 0.03]], IRON, "iron", "w", 10)


WEAPONS = {"spear": spear, "khadga": khadga, "shield": shield, "club": club, "bow": bow, "arrow": arrow, "staff": staff, "parashu": parashu}


# ------------------------------------------------------------------- the six
def dress_warrior(g, m):
    top = m["waist"]
    g.skirt(top, m["knee"] + 0.09, CRIMSON, GOLD, flare=0.045)
    p, d = belt(g, top + 0.005, face=0.085)
    g.panel(p[0] + [0, -0.012, -0.02], 0.13, 0.2, top - m["knee"] + 0.02, (0.42, 0.21, 0.05), GOLD, folds=4)
    strap(g, m["shoulder"], top, 0.05, 0.008, (0.07, 0.035, 0.02), side=1, stud=OLDGOLD)
    necklace(g, 0.05, 0.012, 0.014, GOLD, every=0.024)
    q, d = necklace(g, 0.13, 0.012, 0.011, GOLD, every=0.021)
    for i in range(-5, 6):
        g.leaf(q[i] + d[i] * 0.006, (0, 0, -1), d[i], 0.032, 0.05, GOLD, "brass", "trunk", 0.004, 0.1)
    armlets(g)
    bracers(g)
    anklets(g)
    earrings(g, m, 0.026)
    # a band round the brow with standing petals
    c = np.array([0, m["ear"][1] - 0.01, m["brow"][2] + 0.034])
    p, d, ang, _ = g.around(c, unit([0, -0.18, 1]), 36, 0.004, soft=2, reach=0.3)
    g.sweep(p, [[0, -0.012], [0.009, -0.01], [0.011, 0], [0.009, 0.01], [0, 0.012]], GOLD, "brass", "DEF-head", out=d, closed=True, prof_closed=False)
    for i in range(-6, 7):
        h = 0.075 * np.cos(i / 6 * 1.25) + 0.012
        g.leaf(p[i] + d[i] * 0.005 + [0, 0, 0.006], unit([d[i][0] * 0.25, d[i][1] * 0.12, 1]), d[i], 0.03, h, GOLD, "brass", "DEF-head", 0.004, 0.1)
    g.ball(p[0] + d[0] * 0.012 + [0, 0, 0.012], 0.012, (0.5, 0.02, 0.015), "brass", "DEF-head")
    flames(g, m, 74, 0.24, 0.02, (0.03, 0.012, 0.01), (0.34, 0.05, 0.012))
    moustache(g, m, 0.085, 0.0145, (0.015, 0.01, 0.01))
    beard(g, m, 22, 0.075, 0.011, (0.02, 0.012, 0.01), (0.12, 0.02, 0.01))
    fangs(g, m, 0.032, 0.0062, 0.022)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.95, 0.16, 0.02))
    g.claws(0.028, 0.0068)


def dress_scout(g, m):
    top = m["waist"]
    hide, dark = (0.47, 0.2, 0.05), (0.02, 0.013, 0.01)
    g.skirt(top, m["knee"] + 0.2, hide, None, kind="hide", flare=0.045, pleats=7, depth=0.007, ragged=0.14, stripes=dark)
    p, d, _, _ = g.around(np.array([0, g.bones["DEF-hips"][0][1], top]), (0, 0, 1), 40, 0.02, soft=4)
    for z in (0.012, -0.008):
        g.tube(p + [0, 0, z], 0.013, (0.16, 0.09, 0.04), "leather", "DEF-hips", 6, closed=True)
    g.panel(p[20] + [0.05, 0.015, 0], 0.09, 0.03, 0.5, hide, None, kind="hide", out=(0, 1, 0), folds=1, depth=0.004, stripes=dark, sway=0.35)
    g.skull(p[-6] + d[-6] * 0.03 - [0, 0, 0.035], 0.085, d[-6], "DEF-hips")
    q, d = necklace(g, 0.17, 0.01, 0.007, (0.2, 0.1, 0.05), "leather", every=0.018)
    for i in range(-7, 8):
        g.tooth(q[i] + d[i] * 0.004, unit([d[i][0] * 0.3, -0.25, -1]), 0.05 + 0.014 * (i % 2), 0.009, "trunk")
    for S in "LR":
        for t in np.linspace(0.3, 0.86, 7):
            g.band("DEF-forearm." + S, t, 0.026, 0.005, (0.13 + 0.05 * (int(t * 20) % 2), 0.055, 0.03), "leather", off=0.001, n=16, lip=False, tilt=(0, 0.2, 0.1))
        for t in np.linspace(0.42, 0.8, 5):
            g.band("DEF-shin." + S, t, 0.034, 0.005, (0.15, 0.07, 0.035), "leather", off=0.001, n=16, lip=False, tilt=(0.15, 0.1, 0))
    g.band("DEF-upper_arm.L", 0.5, 0.02, 0.009, OLDGOLD)
    # a red rag round the head, and matted hair tied up in a high knot
    c = np.array([0, m["ear"][1] - 0.01, m["brow"][2] + 0.034])
    p, d, _, _ = g.around(c, unit([0, -0.22, 1]), 30, 0.003, soft=2, reach=0.3)
    g.sweep(p, [[0, -0.015], [0.008, -0.012], [0.009, 0], [0.008, 0.012], [0, 0.015]], (0.42, 0.02, 0.012), "cloth", "DEF-head", out=d, closed=True, prof_closed=False)
    for s in (0.3, -0.35):
        b = p[15]
        g.tube([b, b + [0.03 * s, 0.05, -0.03], b + [0.1 * s, 0.1, -0.12], b + [0.2 * s, 0.11, -0.25]], [0.012, 0.018, 0.024, 0.004], (0.42, 0.02, 0.012), "cloth", "DEF-head", 5, 0.25)
    k = m["top"] + [0, 0.045, 0.01]
    roots = g.scalp(46, lambda p, no: p[2] > m["brow"][2] + 0.03 - 0.9 * max(0, p[1] - m["ear"][1]) and p[1] > m["brow"][1] + 0.025, 4)
    pts, nos = roots
    for i, (a, no) in enumerate(zip(pts, nos)):
        hc = np.array([0, m["ear"][1], m["brow"][2] + 0.02])
        mid = (a + k) / 2
        mid = hc + unit(mid - hc) * max(np.linalg.norm(a - hc), np.linalg.norm(mid - hc)) * 1.22
        t = np.linspace(0, 1, 6)[:, None]
        path = (1 - t) ** 2 * a + 2 * t * (1 - t) * mid + t ** 2 * k
        g.tube(path, [0.012, 0.0125, 0.012, 0.011, 0.01, 0.008], np.array([0.05, 0.04, 0.035]) * (0.7 + 0.6 * ((i * 7) % 5) / 5), "hair", "DEF-head", 5, 0.6, along=np.linspace(0, 1, 6))
    g.lathe(k - [0, 0, 0.012], (0, 0.25, 1), [[0.034, 0.0], [0.04, 0.012], [0.04, 0.026], [0.03, 0.04]], (0.42, 0.02, 0.012), "cloth", "DEF-head", 12)
    rr = np.random.default_rng(3)
    a = rr.random(20) * 6.283
    kn = np.stack([np.cos(a), np.sin(a), 0.7 + 0 * a], 1)
    g.locks((k + kn * 0.02 + [0, 0.005, 0.02], unit(kn)), lambda p, no, t: np.array([no[0] * (0.4 + t), no[1] * 0.4 + 0.75 * t, 1.6 - 3.1 * t]), 0.3, 0.013, (0.05, 0.04, 0.035), (0.16, 0.1, 0.07), seed=9, curl=0.4, seg=12)
    for s in (1, -1):
        a = np.linspace(0, 6.283, 12, endpoint=False)
        for j, h in enumerate((0.0, 0.03)):
            o = m["ear_low"] * [s, 1, 1] + [s * (0.004 + 0.02 * (h > 0)), 0.01 * j, h]
            g.tube(o + np.stack([np.zeros(12), np.cos(a) * 0.014, np.sin(a) * 0.014 - 0.012], 1), 0.003, OLDGOLD, "brass", "DEF-head", 5, closed=True)
    fangs(g, m, 0.022, 0.0045, 0.014)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.95, 0.42, 0.03))
    g.claws(0.04, 0.0068)
    beard(g, m, 7, 0.1, 0.007, (0.06, 0.05, 0.045), (0.18, 0.12, 0.08))


def dress_brute(g, m):
    top = m["waist"]
    ochre = (0.36, 0.17, 0.035)
    g.skirt(top, m["knee"] + 0.0, ochre, (0.2, 0.02, 0.015), flare=0.05, pleats=20, depth=0.014, ragged=0.07)
    p, d = belt(g, top + 0.015, col=IRON, width=0.075, face=0.13, kind="iron", tassels=False, off=0.028)
    g.panel(p[0] + [0, -0.012, -0.04], 0.2, 0.25, top - m["knee"] + 0.06, (0.24, 0.03, 0.02), OLDGOLD, folds=4)
    for i in (6, 11, -7, -12):
        g.skull(p[i] + d[i] * 0.045 - [0, 0, 0.06], 0.125, d[i], "DEF-hips")
    # chain across the chest
    q, d = strap(g, m["shoulder"] + 0.02, top + 0.14, 0.07, 0.008, (0.06, 0.03, 0.018), side=-1)
    q2 = q + d * 0.016
    s = 0
    N = 30
    step = len(q2) / N
    for i in range(N):
        a, b = q2[int(i * step) % len(q2)], q2[int((i + 1) * step) % len(q2)]
        ax = unit(b - a)
        o = d[int(i * step) % len(q2)]
        w = np.cross(ax, o)
        th = np.linspace(0, 6.283, 10, endpoint=False)
        u, v = (w, o) if i % 2 else (o, w)
        g.tube((a + b) / 2 + np.outer(np.cos(th), ax) * 0.034 + np.outer(np.sin(th), u) * 0.017, 0.0065, IRON, "iron", "skin", 5, closed=True)
    for S, s in (("L", 1), ("R", -1)):
        for t in (0.42, 0.56):
            g.band("DEF-upper_arm." + S, t, 0.035, 0.014, IRON, "iron", beads=8)
        for t, w in ((0.35, 0.05), (0.58, 0.05), (0.82, 0.05)):
            g.band("DEF-forearm." + S, t, w, 0.014, IRON, "iron", beads=8)
        g.band("DEF-shin." + S, 0.82, 0.07, 0.016, IRON, "iron", beads=8)
    # iron shoulder on the club side
    shoulder_plate(g, "R", IRON, "iron", 0.125, spikes=3)
    for s in (1, -1):
        r = m["temple"] * [s, 1, 1]
        g.horn(r - [s * 0.012, 0, 0], [(s, 0.1, 0.05), (s, 0.15, 0.12), (s * 0.6, 0.05, 0.75), (s * 0.05, -0.15, 1), (-s * 0.35, -0.3, 1)], 0.5, 0.044, (0.12, 0.1, 0.085))
        g.lathe(r + [s * 0.045, 0.004, 0.004], (s, 0.1, 0.05), [[0.045, -0.016], [0.051, -0.012], [0.051, 0.012], [0.044, 0.016]], OLDGOLD, "brass", "DEF-head", 14)
    mane(g, m, 60, 0.24, 0.021, (0.03, 0.022, 0.02), (0.1, 0.06, 0.04))
    moustache(g, m, 0.1, 0.017, (0.02, 0.014, 0.012), up=-0.7)
    beard(g, m, 30, 0.12, 0.016, (0.025, 0.018, 0.016), (0.1, 0.05, 0.03))
    fangs(g, m, 0.028, 0.008, 0.06)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.95, 0.3, 0.02))
    g.claws(0.03, 0.009)
    earrings(g, m, 0.034, OLDGOLD)
    q, d = necklace(g, 0.1, 0.014, 0.02, (0.11, 0.045, 0.025), "wood", every=0.034)


def shoulder_plate(g, S, col, kind, size, spikes=0, layers=3):
    s = 1 if S == "L" else -1
    b = "DEF-upper_arm." + S
    h, t = g.bones[b]
    for k in range(layers):
        c = h + (t - h) * (0.02 + 0.17 * k)
        a = np.linspace(-1.9, 1.9, 15)
        ax = unit(t - h)
        F_up, F_fr = np.array([0, 0, 1.0]), np.array([0, -1.0, 0])
        path, out = [], []
        for q in a:
            d = F_up * np.cos(q * 0.85) + F_fr * np.sin(q * 0.85)
            r = g.out(c, d) or size
            path.append(c + d * (min(r, size * 1.5) + 0.016 + 0.012 * (layers - k)))
            out.append(d)
        path = np.array(path)
        path[1:-1] = (path[:-2] + path[1:-1] * 2 + path[2:]) / 4
        w = size * (0.62 - 0.05 * k)
        prof = np.array([[-0.012, w * 0.6], [0.0, w * 0.58], [0.012, 0.0], [0.004, -w * 0.42], [-0.01, -w * 0.5], [-0.016, 0]])
        prof[:, 1] *= s
        wt = {b: 0.55 + 0.2 * k, "DEF-shoulder." + S: 0.45 - 0.2 * k}
        g.sweep(path, prof, col, kind, wt, out=np.array(out))
        g.string(path[1:-1] + np.array(out)[1:-1] * 0.012 + ax * w * 0.4, 0.045, 0.009, OLDGOLD, "brass", wt, closed=False)
        if spikes and k == 0:
            for i in range(spikes):
                j = 4 + int(i * 6 / max(1, spikes - 1))
                g.tooth(path[j] + out[j] * 0.006, out[j] - ax * 0.35, 0.13, 0.02, wt, bend=(0, 0, 0.02), col=(0.2, 0.18, 0.17))


def crown(g, m, tiers, col, height, wide=1.0, gem=(0.4, 0.015, 0.012), bone="DEF-head", monster=True):
    """The tall tiered crown (karanda mukuta) of the temple figures."""
    c = np.array([0, m["ear"][1] - 0.006, m["brow"][2] + 0.03])
    ax = unit([0, 0.16, 1])
    p, d, ang, _ = g.around(c, unit([0, -0.12, 1]), 40, 0.006, soft=3, reach=0.3)
    r0 = np.linalg.norm(p - c, axis=1).mean()
    g.sweep(p, [[-0.004, -0.018], [0.01, -0.018], [0.012, -0.01], [0.007, 0], [0.012, 0.01], [0.012, 0.022], [-0.004, 0.024]], col, "brass", bone, out=d, closed=True, prof_closed=False)
    g.string(p + d * 0.009, 0.022, 0.0065, gem, "brass", bone)
    o = [[r0 * 1.02, 0.015]]
    h = 0.03
    r = r0 * wide
    for i in range(tiers):
        k = 1 - i / tiers
        q = r * (0.24 + 0.72 * k ** 1.15)
        s = height / tiers
        o += [[q * 0.84, h], [q * 0.98, h + s * 0.08], [q * 0.98, h + s * 0.2], [q * 0.88, h + s * 0.26], [q * 0.95, h + s * 0.5], [q * 0.8, h + s * 0.9]]
        for j in range(14 if i < tiers - 1 else 0):
            a = 6.283 * (j + 0.5 * (i % 2)) / 14
            F = frame(ax)
            e = F[:, 0] * np.cos(a) + F[:, 1] * np.sin(a)
            g.leaf(c + ax * (h + s * 0.18) + e * q * 0.96, unit(ax + e * 0.25), e, q * 0.36, s * 0.8, col, "brass", bone, 0.003, 0.05)
        h += s
    o += [[r * 0.16, h + 0.004], [r * 0.22, h + 0.022], [r * 0.1, h + 0.045], [0.0, h + 0.09]]
    g.lathe(c, ax, o, col, "brass", bone, 28, flute=0.02, flutes=14)
    for i in range(40):
        if i % 3:
            continue
        a = ang[i]
        fr = 0.5 + 0.5 * np.cos(a)
        g.leaf(p[i] + d[i] * 0.006 + [0, 0, 0.014], unit([d[i][0] * 0.3, d[i][1] * 0.3, 1]), d[i], 0.04, 0.045 + 0.06 * fr ** 3, col, "brass", bone, 0.004, 0.08)
    if not monster:
        g.ball(p[0] + d[0] * 0.016 + [0, 0, 0.03], 0.013, gem, "brass", bone)
        return
    kirtimukha(g, p[0] + d[0] * 0.012 + [0, 0, 0.055], d[0], 0.055, col, bone)
    for s in (1, -1):
        e = m["ear"] * [s, 1, 1] + [s * 0.022, 0.012, 0.05]
        for i in range(5):
            a = -0.5 + i * 0.5
            g.leaf(e, unit([s * np.cos(a), 0.25, np.sin(a)]), (0, -1, 0), 0.045, 0.1 - 0.008 * abs(i - 2) ** 2, col, "brass", bone, 0.004, 0.0)
        g.ball(e + [0, -0.008, 0], 0.017, gem, "brass", bone)


def dress_archer(g, m):
    top = m["waist"]
    ink, line = (0.022, 0.03, 0.05), GOLD
    g.skirt(top, m["knee"] - 0.16, ink, line, flare=0.04, pleats=16, depth=0.012, open_front=0.42, rows=11)
    p, d = belt(g, top + 0.005, face=0.075)
    g.panel(p[0] + [0, -0.012, -0.02], 0.1, 0.15, top - m["knee"] + 0.2, (0.42, 0.03, 0.02), line, folds=3)
    # breastplate bands
    c = g.bones["DEF-spine.003"][0]
    for z, w in ((m["chest"] - 0.075, 0.03),):
        q, e, _, _ = g.around(np.array([0, c[1], z]), (0, 0, 1), 44, 0.006, soft=3)
        h = w / 2
        g.sweep(q, [[0, -h], [0.01, -h], [0.007, 0], [0.01, h], [0, h]], line, "brass", "skin", out=e, closed=True, prof_closed=False)
        g.string(q + e * 0.008, 0.03, 0.007, CRIMSON, "brass")
    for s in (1, -1):
        strap(g, m["shoulder"], m["chest"] - 0.2, 0.028, 0.007, (0.08, 0.035, 0.02), side=s)
    necklace(g, 0.04, 0.012, 0.012, line, every=0.021)
    q, e = necklace(g, 0.1, 0.012, 0.009, (0.35, 0.02, 0.015), every=0.017)
    for i in range(-4, 5):
        g.leaf(q[i] + e[i] * 0.006, (0, 0, -1), e[i], 0.03, 0.045, line, "brass", "trunk", 0.004, 0.1)
    armlets(g, t=0.45, plate=0.08)
    bracers(g, t=(0.4, 0.88))
    anklets(g)
    earrings(g, m, 0.03)
    crown(g, m, 5, line, 0.27)
    mane(g, m, 40, 0.3, 0.017, (0.02, 0.015, 0.018), (0.05, 0.035, 0.035), front=0.09)
    moustache(g, m, 0.066, 0.0085, (0.015, 0.01, 0.01), up=1.15)
    fangs(g, m, 0.024, 0.005)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.95, 0.3, 0.02))
    g.claws(0.02, 0.006)
    # quiver on his back
    b = g.bones["DEF-spine.003"][0]
    r = g.out(b, np.array([0, 1.0, 0])) or 0.12
    at = np.array([-0.07, b[1] + r + 0.055, b[2] - 0.1])
    ax = unit([-0.36, 0.06, 1])
    g.lathe(at - ax * 0.12, ax, [[0.0, -0.03], [0.04, -0.02], [0.056, 0.02], [0.058, 0.2], [0.066, 0.4], [0.076, 0.44], [0.068, 0.45], [0.05, 0.42]], [(0.3, 0.16, 0.05), (0.3, 0.16, 0.05), (0.1, 0.025, 0.02), (0.1, 0.025, 0.02), (0.1, 0.025, 0.02), GOLD, GOLD, (0.02, 0.015, 0.015)], "leather", "DEF-spine.003", 14)
    for h in (0.04, 0.22, 0.38):
        g.lathe(at - ax * (0.12 - h), ax, [[0.058, -0.012], [0.066, -0.008], [0.066, 0.008], [0.06, 0.012]], line, "brass", "DEF-spine.003", 14)
    rng = np.random.default_rng(2)
    for i in range(8):
        a = i / 8 * 6.283
        e = at + ax * 0.44 + np.array([np.cos(a) * 0.036, np.sin(a) * 0.036, 0])
        arrow(g, e + ax * 0.1, "DEF-spine.003", -ax + rng.normal(0, 0.05, 3), 0.35)


def dress_sorcerer(g, m):
    top = m["waist"] + 0.03
    robe, hem = (0.07, 0.012, 0.075), (0.36, 0.03, 0.02)
    g.skirt(top, 0.055, robe, hem, flare=0.2, pleats=16, depth=0.022, rows=13, ragged=0.03)
    p, d = belt(g, top + 0.005, col=OLDGOLD, face=0.08)
    # strips of red and white cloth over the robe, as Theyyam dancers wear
    for k, i in enumerate((0, 5, 10, 16, 22, 28, 34, 39)):
        g.panel(p[i] + d[i] * 0.012 - [0, 0, 0.02], 0.075, 0.12, (0.62 if k % 2 else 0.8), hem if k % 2 == 0 else (0.5, 0.42, 0.3), OLDGOLD, out=d[i], folds=2, curve=0.17, sway=0.4)
    q, e = necklace(g, 0.27, 0.03, 0.006, (0.1, 0.05, 0.03), "leather", every=0.016, wide=1.25)
    n = len(q)
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(np.vstack([q, q[:1]]), axis=0), axis=1))])
    for i in range(9):
        x = (i - 4) * 0.092 % s[-1]
        k = int(np.searchsorted(s, x)) % n
        g.skull(q[k] + e[k] * 0.02 - [0, 0, 0.02], 0.088, unit(e[k] * [1, 1, 0.2]), "DEF-spine.003")
    necklace(g, 0.06, 0.012, 0.013, (0.4, 0.02, 0.015), every=0.022)
    for S in "LR":
        for t in (0.35, 0.5, 0.65):
            g.band("DEF-upper_arm." + S, t, 0.022, 0.008, OLDGOLD, beads=6)
        for t in (0.55, 0.72, 0.89):
            g.band("DEF-forearm." + S, t, 0.026, 0.009, OLDGOLD, beads=8, bead_col=(0.35, 0.02, 0.015))
    # the great round headdress (mudi)
    c = np.array([0, m["ear"][1] + 0.035, m["brow"][2] + 0.12])
    back = unit([0, 1, 0.1])
    R = 0.37
    fr = -back
    rings = [(0.0, 0.36, (0.3, 0.018, 0.014), "cloth"), (0.36, 0.42, OLDGOLD, "brass"), (0.42, 0.66, (0.055, 0.012, 0.06), "cloth"), (0.66, 0.72, OLDGOLD, "brass"), (0.72, 0.95, (0.36, 0.022, 0.015), "cloth"), (0.95, 1.0, OLDGOLD, "brass")]
    for a, b, col, k in rings:
        h = 0.012 if k == "brass" else 0.0
        g.lathe(c, fr, [[R * a, h], [R * b, h], [R * b, -0.022], [R * a, -0.022]], col, k, "DEF-head", 44, front=(0, 0, 1))
    F = np.stack([np.array([1.0, 0, 0]), unit(np.cross(back, [1.0, 0, 0])) * -1, fr], 1)
    ring = lambda r, a: c + F[:, 0] * np.cos(a) * r + F[:, 1] * np.sin(a) * r
    for i in range(18):
        a = 6.283 * i / 18
        g.ball(ring(R * 0.54, a) + fr * 0.006, 0.02, (0.55, 0.46, 0.3) if i % 2 else OLDGOLD, "bone" if i % 2 else "brass", "DEF-head", 7, 4)
        g.ball(ring(R * 0.84, a + 0.17) + fr * 0.006, 0.024, OLDGOLD, "brass", "DEF-head", 7, 4)
    for i in range(38):
        a = -0.75 + (6.283 / 2 + 1.5) * i / 37
        d = F[:, 0] * np.cos(a) + F[:, 1] * np.sin(a)
        if F[1:, 1][1] < 0:
            d = F[:, 0] * np.cos(a) - F[:, 1] * np.sin(a)
        g.leaf(c + d * R * 0.98, d, fr, 0.052, 0.13 + 0.03 * (i % 2), (0.4, 0.03, 0.015) if i % 2 else (0.02, 0.015, 0.02), "cloth", "DEF-head", 0.003, 0.0)
    crown(g, m, 2, OLDGOLD, 0.11, gem=(0.3, 0.06, 0.6))
    mane(g, m, 34, 0.42, 0.015, (0.05, 0.045, 0.055), (0.2, 0.18, 0.2), front=0.09)
    beard(g, m, 20, 0.2, 0.01, (0.06, 0.055, 0.065), (0.25, 0.22, 0.24))
    fangs(g, m, 0.026, 0.005)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.62, 0.2, 1.0), white=(0.5, 0.42, 0.5))
    g.claws(0.055, 0.0062, col=(0.03, 0.02, 0.04))
    earrings(g, m, 0.032, OLDGOLD)


def dress_vikata(g, m):
    top = m["waist"]
    hide, dark = (0.45, 0.19, 0.05), (0.018, 0.012, 0.01)
    g.skirt(top, m["knee"] + 0.03, (0.13, 0.012, 0.01), OLDGOLD, flare=0.05, pleats=20, depth=0.014, ragged=0.05)
    p, d = belt(g, top + 0.015, col=OLDGOLD, width=0.075, face=0.14, tassels=True, off=0.028)
    g.panel(p[0] + [0, -0.012, -0.05], 0.18, 0.24, top - m["knee"] + 0.1, hide, None, kind="hide", folds=2, stripes=dark)
    for i in (7, -8):
        g.skull(p[i] + d[i] * 0.045 - [0, 0, 0.06], 0.13, d[i], "DEF-hips")
    strap(g, m["shoulder"], top + 0.05, 0.06, 0.009, (0.05, 0.025, 0.018), side=1, stud=OLDGOLD)
    strap(g, m["shoulder"], top + 0.05, 0.06, 0.009, (0.05, 0.025, 0.018), side=-1, stud=OLDGOLD)
    at, no = g.nearest(np.array([0, -1, m["chest"] - 0.05]))
    kirtimukha(g, at + no * 0.012, no, 0.12, OLDGOLD, "DEF-spine.003")
    for S in "LR":
        shoulder_plate(g, S, IRON, "iron", 0.13, spikes=3)
        for t in (0.6,):
            g.band("DEF-upper_arm." + S, t, 0.035, 0.012, OLDGOLD, beads=9)
        for t, w in ((0.3, 0.05), (0.52, 0.05), (0.74, 0.05), (0.92, 0.035)):
            g.band("DEF-forearm." + S, t, w, 0.012, IRON if w > 0.04 else OLDGOLD, "iron" if w > 0.04 else "brass", beads=9)
        g.band("DEF-shin." + S, 0.55, 0.16, 0.014, IRON, "iron", beads=8)
        g.band("DEF-shin." + S, 0.82, 0.08, 0.016, IRON, "iron", beads=8)
    necklace(g, 0.07, 0.016, 0.018, OLDGOLD, every=0.031)
    for s in (1, -1):
        r = m["temple"] * [s, 1, 1]
        g.horn(r - [s * 0.012, 0, 0], [(s, 0.2, 0.25), (s, 0.45, 0.3), (s * 0.8, 0.35, 0.8), (s * 0.25, -0.1, 1), (-s * 0.1, -0.7, 0.9)], 0.62, 0.046, (0.09, 0.07, 0.06))
        g.lathe(r + [s * 0.045, 0.01, 0.014], (s, 0.2, 0.25), [[0.047, -0.016], [0.053, -0.012], [0.053, 0.012], [0.046, 0.016]], OLDGOLD, "brass", "DEF-head", 14)
    crown(g, m, 3, OLDGOLD, 0.17)
    flames(g, m, 70, 0.34, 0.024, (0.02, 0.01, 0.009), (0.55, 0.09, 0.012), front=0.07, back=0.7)
    moustache(g, m, 0.11, 0.018, (0.02, 0.01, 0.009))
    beard(g, m, 34, 0.15, 0.017, (0.02, 0.01, 0.009), (0.5, 0.08, 0.012))
    fangs(g, m, 0.045, 0.0085, 0.045)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (1.0, 0.2, 0.02))
    g.claws(0.032, 0.009)
    earrings(g, m, 0.036, OLDGOLD)


DESIGNS = {
    "warrior": {
        "macro": {**race(), MY + "maxmuscle-averageweight": 1.0},
        "targets": {**SNARL, "ears/~-ear-scale-incr": 1.0, "ears/~-ear-shape-pointed": 1.0, "ears/~-ear-lobe-incr": 1.0,
                    "arms/~-upperarm-muscle-incr": 1.0, "arms/~-lowerarm-muscle-incr": 1.0, "arms/~-upperarm-shoulder-muscle-incr": 1.0,
                    "torso/torso-muscle-pectoral-incr": 1.0, "torso/torso-muscle-dorsi-incr": 1.0, "torso/torso-vshape-incr": 0.9, "stomach/stomach-tone-incr": 1.0,
                    "legs/~-upperleg-muscle-incr": 0.8, "legs/~-lowerleg-muscle-incr": 1.0, "neck/neck-scale-horiz-incr": 1.0},
        "scale": {"DEF-head": (1.2, 1.2), "DEF-hand": (1.16, 1.1), "DEF-forearm": (1.14, 1.04), "DEF-upper_arm": (1.1, 1.0), "DEF-spine.003": (1.07, 1.0), "DEF-foot": (1.12, 1.1), "DEF-neck": (1.18, 0.9)},
        "stoop": (10, 6), "eye": 1.6, "carve": 1.5,
        "skin": {"base": (0.235, 0.05, 0.03), "dark": (0.05, 0.012, 0.011), "light": (0.4, 0.13, 0.07), "paint": "guard", "cracks": 0.0},
        "dress": dress_warrior, "height": 1.9},
    "scout": {
        "macro": {**race("old", 0.4), MO + "maxmuscle-minweight": 1.0},
        "targets": {**SNARL, "ears/~-ear-scale-incr": 2.4, "ears/~-ear-shape-pointed": 1.6, "ears/~-ear-wing-incr": 1.6, "ears/~-ear-scale-vert-incr": 1.6,
                    "nose/nose-scale-vert-incr": 1.0, "nose/nose-hump-incr": 1.6, "nose/nose-point-down": 1.4, "nose/nose-scale-depth-incr": 1.2, "nose/nose-scale-horiz-incr": 0.4,
                    "chin/chin-width-incr": 0.0, "chin/chin-triangle": 1.0, "chin/chin-prognathism-incr": 1.0, "head/head-scale-horiz-decr": 0.7,
                    "stomach/stomach-tone-incr": 1.0, "torso/torso-muscle-dorsi-incr": 0.6},
        "scale": {"DEF-head": (1.18, 1.18), "DEF-hand": (1.22, 1.18), "DEF-forearm": (0.98, 1.12), "DEF-upper_arm": (0.95, 1.08), "DEF-foot": (1.05, 1.2), "DEF-neck": (0.95, 1.25), "DEF-hips": (0.94, 1.0), "DEF-spine.001": (0.9, 1.0)},
        "stoop": (24, 14), "eye": 1.7, "carve": 2.0,
        "skin": {"base": (0.13, 0.16, 0.17), "dark": (0.03, 0.036, 0.045), "light": (0.36, 0.38, 0.36), "paint": "ash", "cracks": 0.0},
        "dress": dress_scout, "height": 1.72},
    "brute": {
        "macro": {**race(), MY + "maxmuscle-maxweight": 1.0},
        "targets": {**SNARL, "stomach/stomach-pregnant-incr": 1.5, "torso/torso-scale-depth-incr": 1.0, "torso/torso-scale-horiz-incr": 1.0, "head/head-fat-incr": 0.6, "head/head-square": 0.8,
                    "chin/chin-prognathism-incr": 1.4, "chin/chin-width-incr": 2.0, "neck/neck-double-incr": 1.0, "arms/~-upperarm-muscle-incr": 1.0, "arms/~-lowerarm-muscle-incr": 1.2, "arms/~-upperarm-shoulder-muscle-incr": 1.4, "torso/torso-muscle-dorsi-incr": 1.2, "torso/torso-muscle-pectoral-incr": 0.8,
                    "ears/~-ear-scale-incr": 0.8, "ears/~-ear-lobe-incr": 1.2, "forehead/forehead-scale-vert-decr": 1.0},
        "scale": {"DEF-head": (1.0, 0.98), "DEF-hand": (1.42, 1.3), "DEF-forearm": (1.38, 1.12), "DEF-upper_arm": (1.3, 1.08), "DEF-shoulder": (1.15, 1.2), "DEF-spine.003": (1.2, 1.1), "DEF-spine.002": (1.18, 1.05), "DEF-spine.001": (1.15, 1.0), "DEF-hips": (1.12, 1.0), "DEF-thigh": (1.12, 0.84), "DEF-shin": (1.18, 0.82), "DEF-foot": (1.3, 1.15), "DEF-neck": (1.35, 0.7)},
        "stoop": (16, 8), "eye": 1.55, "carve": 1.3, "belly": 0.13,
        "skin": {"base": (0.055, 0.075, 0.105), "dark": (0.012, 0.016, 0.024), "light": (0.2, 0.24, 0.27), "paint": "scars", "cracks": 0.0},
        "dress": dress_brute, "height": 2.65},
    "archer": {
        "macro": {**race("young", 0.2), MY + "averagemuscle-averageweight": 0.5, MY + "maxmuscle-averageweight": 0.5},
        "targets": {**SNARL, X + "mouth-open": 0.2, "ears/~-ear-scale-incr": 0.8, "ears/~-ear-shape-pointed": 1.2, "torso/torso-vshape-incr": 1.0, "stomach/stomach-tone-incr": 1.0,
                    "nose/nose-scale-horiz-incr": 0.4, "nose/nose-hump-incr": 0.8, "nose/nose-scale-vert-incr": 0.6, "chin/chin-width-incr": 0.5, "arms/~-upperarm-muscle-incr": 0.8, "arms/~-upperarm-shoulder-muscle-incr": 1.0, "torso/torso-muscle-pectoral-incr": 0.6},
        "scale": {"DEF-head": (1.1, 1.1), "DEF-hand": (1.1, 1.08), "DEF-thigh": (1.0, 1.06), "DEF-shin": (1.0, 1.07), "DEF-spine.003": (1.04, 1.03)},
        "stoop": (0, 0), "eye": 1.6, "carve": 1.5,
        "skin": {"base": (0.4, 0.2, 0.06), "dark": (0.09, 0.035, 0.016), "light": (0.58, 0.36, 0.14), "paint": "stripes", "cracks": 0.0},
        "dress": dress_archer, "height": 2.0},
    "sorcerer": {
        "macro": {**race("old", 0.2), MO + "averagemuscle-minweight": 1.0},
        "targets": {**SNARL, X + "mouth-open": 0.35, "ears/~-ear-scale-incr": 1.2, "ears/~-ear-shape-pointed": 1.6, "nose/nose-hump-incr": 1.4, "nose/nose-scale-vert-incr": 1.0, "nose/nose-scale-horiz-incr": 0.3, "nose/nose-point-down": 1.0,
                    "cheek/~-cheek-inner-decr": 1.0, "chin/chin-width-incr": 0.2, "chin/chin-triangle": 0.8, "head/head-age-incr": 1.0},
        "scale": {"DEF-head": (1.16, 1.18), "DEF-hand": (1.18, 1.25), "DEF-f_index": (0.9, 1.2), "DEF-f_middle": (0.9, 1.2), "DEF-f_ring": (0.9, 1.2), "DEF-forearm": (1.0, 1.08), "DEF-neck": (0.95, 1.1)},
        "stoop": (14, 10), "eye": 1.6, "carve": 2.0,
        "skin": {"base": (0.2, 0.15, 0.2), "dark": (0.045, 0.025, 0.055), "light": (0.45, 0.4, 0.42), "paint": "theyyam", "cracks": 0.0},
        "dress": dress_sorcerer, "height": 1.95},
    "vikata": {
        "macro": {**race(), MY + "maxmuscle-maxweight": 0.55, MY + "maxmuscle-averageweight": 0.45},
        "targets": {**SNARL, X + "mouth-open": 0.8, "torso/torso-scale-depth-incr": 0.8, "torso/torso-scale-horiz-incr": 1.0, "torso/torso-vshape-incr": 1.0, "head/head-square": 0.8,
                    "chin/chin-prognathism-incr": 0.8, "chin/chin-width-incr": 1.8, "arms/~-upperarm-muscle-incr": 1.4, "arms/~-lowerarm-muscle-incr": 1.4, "arms/~-upperarm-shoulder-muscle-incr": 1.6, "torso/torso-muscle-dorsi-incr": 1.4, "torso/torso-muscle-pectoral-incr": 1.4, "stomach/stomach-tone-incr": 1.0,
                    "legs/~-upperleg-muscle-incr": 1.0, "legs/~-lowerleg-muscle-incr": 1.2, "ears/~-ear-scale-incr": 1.0, "ears/~-ear-shape-pointed": 1.0},
        "scale": {"DEF-head": (1.06, 1.06), "DEF-hand": (1.34, 1.25), "DEF-forearm": (1.3, 1.08), "DEF-upper_arm": (1.24, 1.05), "DEF-shoulder": (1.12, 1.15), "DEF-spine.003": (1.18, 1.08), "DEF-spine.002": (1.06, 1.02), "DEF-thigh": (1.1, 0.92), "DEF-shin": (1.14, 0.94), "DEF-foot": (1.22, 1.12), "DEF-neck": (1.35, 0.72)},
        "stoop": (12, 6), "eye": 1.6, "carve": 1.6,
        "skin": {"base": (0.075, 0.05, 0.045), "dark": (0.014, 0.01, 0.01), "light": (0.2, 0.15, 0.13), "paint": "guard", "cracks": 1.0},
        "dress": dress_vikata, "height": 3.7},
}
