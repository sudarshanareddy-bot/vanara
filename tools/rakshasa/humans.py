"""People: Rama and Lakshmana in the bark clothes of the forest, Sita; and the
royal vanaras, Vali or Sugriva and Queen Tara. Stand-ins until an artist makes
them, so they are plain and dignified. Rama and Lakshmana are one body in two
colours (stories/people.json "tint"): Valmiki calls Rama dark as a blue lotus
and Lakshmana golden."""
import numpy as np

import vanaras as V
from gear import OLDGOLD, unit

M, MY, WY = V.M, V.MY, V.WY
BARK = (0.42, 0.2, 0.06)
KIND = {
    "nose/nose-scale-horiz-decr": 0.4, "nose/nose-point-down": 0.2, "eyes/~-eye-scale-incr": 0.5, "mouth/mouth-angles-up": 0.6,
    "chin/chin-prominent-incr": 0.3, "ears/~-ear-lobe-incr": 0.9, "stomach/stomach-tone-incr": 0.8,
}


def soft(low, m, push):
    push(low, m["brow"], 0.045, [0, 0.003, 0], (0.55, 1, 1.4))


def bare(low, m, w, g):
    return np.stack([np.zeros(len(low)), np.full(len(low), 0.5), np.full(len(low), 0.5)], 1)


def hair(g, m, col, knot, bun, n=230, seed=3):
    """Hair lying close to the head, drawn back into a knot."""
    k = np.asarray(knot, float)
    hc = np.array([0, m["ear"][1], m["brow"][2] + 0.02])
    line = lambda p: m["brow"][2] + 0.026 - 1.5 * max(0, p[1] - m["ear"][1] + 0.035) + 2.2 * max(0, abs(p[0]) - 0.055)
    pts, nos = g.scalp(n, lambda p, no: p[2] > line(p) and p[2] > m["mouth"][2] - 0.01, seed)
    rng = np.random.default_rng(seed)
    for a in pts:
        t = np.linspace(0, 1, 7)[:, None]
        over = hc + np.array([a[0] * 1.3, 0.02 + 0.5 * (a[1] - hc[1]), max(a[2] - hc[2], 0.0) + (0.075 if k[2] < m["top"][2] - 0.04 else 0.02)])
        q = a * (1 - t) ** 2 + over * 2 * t * (1 - t) + k * t ** 2
        r0, r1 = np.linalg.norm(a - hc), np.linalg.norm(k - hc)
        q = hc + np.array([unit(x - hc) for x in q]) * (r0 * (1 - t) + r1 * t + 0.006 * np.sin(np.pi * t))
        g.tube(q, [0.007, 0.0095, 0.0095, 0.009, 0.0085, 0.007, 0.004], np.array(col) * rng.uniform(0.8, 1.5), "hair", "DEF-head", 5, 0.6, along=t[:, 0])
    g.ball(k, bun, col, "hair", "DEF-head", 14, 9)
    for i in range(9):
        a = i * 0.698
        v = np.array([np.cos(a), 0.3 * np.sin(a), np.sin(a)])
        t = np.linspace(-1, 1, 6)[:, None]
        g.tube(k + v * bun[0] * 0.62 + np.cross(v, [0, 1, 0]) * t * bun[0] * 0.7 + np.array([0, 1.0, 0]) * (1 - t ** 2) * bun[1] * 0.4, [0.004, 0.008, 0.009, 0.009, 0.008, 0.004], np.array(col) * rng.uniform(0.8, 1.6), "hair", "DEF-head", 5, 0.7)


def dress_prince(g, m):
    from designs import necklace, strap, arrow
    top = m["waist"] - 0.01
    V.saffron_cloth(g, m, top, m["knee"] - 0.12, BARK, (0.3, 0.05, 0.02))
    V.thread(g, m)
    V.seeds(g, 0.05, 0.007, [(0.26, 0.13, 0.06), (0.32, 0.17, 0.08)])
    V.seeds(g, 0.16, 0.0065, [(0.26, 0.13, 0.06), (0.32, 0.17, 0.08)])
    for S in "LR":
        g.band("DEF-upper_arm." + S, 0.5, 0.02, 0.007, (0.26, 0.13, 0.06), "wood", beads=9)
    V.wraps(g, "DEF-forearm", np.linspace(0.6, 0.86, 5), V.LEATHER)
    strap(g, m["shoulder"] + 0.01, m["waist"] + 0.06, 0.03, 0.007, V.LEATHER, off=0.012, side=1)
    hair(g, m, (0.02, 0.013, 0.01), m["top"] + [0, 0.05, 0.03], (0.036, 0.034, 0.04))
    V.seeds(g, 0.03, 0.006, [(0.26, 0.13, 0.06)])
    # the quiver
    b = g.bones["DEF-spine.003"][0]
    r = g.out(b, np.array([0, 1.0, 0])) or 0.12
    at = np.array([-0.06, b[1] + r + 0.05, b[2] - 0.08])
    ax = unit([-0.34, 0.06, 1])
    g.lathe(at - ax * 0.12, ax, [[0.0, -0.03], [0.045, -0.02], [0.055, 0.02], [0.056, 0.36], [0.066, 0.42], [0.05, 0.4]], [V.LEATHER] * 4 + [OLDGOLD, (0.02, 0.015, 0.015)], "leather", "DEF-spine.003", 14)
    rng = np.random.default_rng(2)
    for i in range(7):
        a = i / 7 * 6.283
        e = at + ax * 0.4 + np.array([np.cos(a) * 0.034, np.sin(a) * 0.034, 0])
        arrow(g, e + ax * 0.1, "DEF-spine.003", -ax + rng.normal(0, 0.05, 3), 0.33)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.1, 0.05, 0.02), white=(0.78, 0.74, 0.68), glow=False)


def dress_lady(g, m):
    from designs import earrings, necklace
    top = m["waist"]
    col, edge = (0.62, 0.32, 0.03), (0.4, 0.03, 0.03)
    g.skirt(top, 0.07, col, edge, flare=0.09, pleats=22, depth=0.013, off=0.012)
    p, d, _, _ = g.around(np.array([0, g.bones["DEF-hips"][0][1], top]), (0, 0, 1), 40, 0.018, soft=4)
    g.panel(p[1] + d[1] * 0.014, 0.1, 0.18, top - 0.12, col, edge, folds=5, depth=0.012)
    V.wrap(g, m["chest"] - 0.13, m["chest"] + 0.1, col, edge, 0.02)
    from designs import strap
    for k in range(3):
        strap(g, m["shoulder"] + 0.02, m["waist"] + 0.05 + 0.03 * k, 0.05, 0.006, col if k < 2 else edge, "cloth", off=0.014 + 0.002 * k, side=-1)
    necklace(g, 0.05, 0.008, 0.007, OLDGOLD, "brass", every=0.015)
    earrings(g, m, 0.016, OLDGOLD)
    for S in "LR":
        for t in (0.8, 0.85, 0.9):
            g.band("DEF-forearm." + S, t, 0.01, 0.005, OLDGOLD)
    hair(g, m, (0.018, 0.012, 0.01), m["ear"] * [0, 1, 1] + [0, 0.115, 0.0], (0.055, 0.045, 0.05))
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.1, 0.05, 0.02), white=(0.78, 0.74, 0.68), glow=False)


def garland(g, col=(0.75, 0.42, 0.04), drop=0.24):
    """A chain of golden lotuses: Indra's gift to Vali."""
    from designs import necklace
    p, d = necklace(g, drop, 0.012, 0.011, OLDGOLD, "brass", every=0.02, wide=1.15)
    for i in range(0, len(p), 3):
        for a in range(5):
            v = unit(np.array([np.cos(a * 1.256), 0, np.sin(a * 1.256)]))
            g.leaf(p[i] + d[i] * 0.012, v, d[i], 0.022, 0.032, col, "brass", "trunk", 0.003, 0.25)


def dress_king(g, m):
    from designs import anklets, armlets, belt, bracers, crown, earrings
    top = m["waist"] - 0.01
    V.saffron_cloth(g, m, top, m["knee"] - 0.1, (0.42, 0.025, 0.03), OLDGOLD)
    belt(g, top + 0.012, OLDGOLD, 0.05, 0.065, tassels=True, off=0.024)
    garland(g)
    armlets(g, OLDGOLD, 0.5, 0.065)
    bracers(g, OLDGOLD, 0.008)
    anklets(g, OLDGOLD, bells=False)
    earrings(g, m, 0.022, OLDGOLD)
    crown(g, m, 4, OLDGOLD, 0.17, wide=0.9, monster=False)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.45, 0.22, 0.03), white=(0.66, 0.6, 0.5), glow=False)


def dress_queen(g, m):
    from designs import armlets, earrings, necklace, crown
    top = m["waist"]
    col, edge = (0.07, 0.17, 0.12), OLDGOLD
    g.skirt(top, 0.08, col, edge, flare=0.09, pleats=22, depth=0.013, off=0.012)
    p, d, _, _ = g.around(np.array([0, g.bones["DEF-hips"][0][1], top]), (0, 0, 1), 40, 0.018, soft=4)
    g.panel(p[1] + d[1] * 0.014, 0.1, 0.18, top - 0.14, (0.4, 0.03, 0.04), edge, folds=5, depth=0.012)
    V.wrap(g, m["chest"] - 0.1, m["chest"] + 0.1, (0.4, 0.03, 0.04), edge, 0.02)
    necklace(g, 0.05, 0.008, 0.008, OLDGOLD, "brass", every=0.016)
    necklace(g, 0.12, 0.012, 0.008, OLDGOLD, "brass", every=0.02)
    armlets(g, OLDGOLD, 0.5, 0.045)
    earrings(g, m, 0.02, OLDGOLD)
    crown(g, m, 2, OLDGOLD, 0.09, wide=0.8, monster=False)
    hair(g, m, (0.05, 0.022, 0.012), m["ear"] * [0, 1, 1] + [0, 0.12, 0.0], (0.05, 0.045, 0.05), 160)
    g.eyes(m["eye_l"], m["eye_r"], m["eye_size"], (0.36, 0.16, 0.03), white=(0.66, 0.6, 0.5), glow=False)


H = V.DESIGNS["hanuman"]
C = V.DESIGNS["chapala"]
SKIN = {"base": (0.5, 0.27, 0.14), "dark": (0.3, 0.13, 0.06), "light": (0.62, 0.36, 0.2), "face": (0.5, 0.26, 0.14), "paint": "man", "cracks": 0.0}
DESIGNS = {
    "prince": {
        "macro": {M + "caucasian-male-young": 0.5, M + "asian-male-young": 0.3, M + "african-male-young": 0.2, MY + "maxmuscle-averageweight": 0.7, MY + "averagemuscle-averageweight": 0.3},
        "targets": {**KIND, "torso/torso-vshape-incr": 0.6}, "scale": {}, "stoop": (0, 0), "eye": 1.12, "carve": 0.45, "teeth": False, "mould": soft, "fur": bare, "out": "vanara",
        "skin": SKIN, "dress": dress_prince, "height": 1.86},
    "lady": {
        "macro": {M + "caucasian-female-young": 0.5, M + "asian-female-young": 0.3, M + "african-female-young": 0.2, WY + "averagemuscle-averageweight": 1.0},
        "targets": {**KIND, "eyes/~-eye-scale-incr": 0.9}, "scale": {}, "stoop": (0, 0), "eye": 1.12, "carve": 0.1, "teeth": False, "mould": soft, "fur": bare, "out": "vanara",
        "skin": SKIN, "dress": dress_lady, "height": 1.66},
    "king": {**H, "dress": dress_king, "height": 1.98,
             "skin": {**H["skin"], "base": (0.36, 0.19, 0.06), "dark": (0.16, 0.07, 0.02), "light": (0.55, 0.34, 0.13)}},
    "queen": {**C, "dress": dress_queen, "height": 1.68,
              "skin": {**C["skin"], "base": (0.3, 0.15, 0.06), "dark": (0.12, 0.05, 0.02), "light": (0.5, 0.3, 0.14)}},
}
