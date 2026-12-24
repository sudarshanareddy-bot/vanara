"""Works out the solid blocks of the still models in slice/assets/things, so that
Angada can stand on them and climb them. Writes <name>.blocks.json beside each:
[x, z, half width, half depth, bottom, top] in metres.

python3 -I tools/thing_blocks.py <project folder> [name ...]     (needs pip install bpy)

A model is filled with points, the points with little cubes, and the cubes are
put together to as few boxes as will do. Things too small to bump into get none.
"""
import bpy  # must come first
import glob
import json
import os
import sys

import numpy as np

DECK = {"bamboo_bridge": 0, "rope_bridge": 1}  # bridges: only what one walks on; the way they run (x or z)
NONE = {"khanda", "dhal", "scroll", "conch", "crown", "clay_lamps", "hanging_lamp", "veena", "royal_umbrella", "howdah", "elephant_brow", "oil_lamp", "siege_ladder", "fruit_basket", "honeycomb"}
CELL = {"pushpaka": .45, "stilt_house": .5, "village_house": .75, "warship": .7, "sailing_boat": .6, "clay_house": .8, "golden_dome": .7, "golden_tree": .5, "great_nest": .6, "tent": .5}
HIGH = {"warship": 4.6, "sailing_boat": 3.4, "raft": 1.4}  # masts and sails above this do not count


def points(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    out = []
    rng = np.random.default_rng(1)
    for o in bpy.data.objects:
        if o.type != "MESH":
            continue
        me = o.data
        me.calc_loop_triangles()
        v = np.array([o.matrix_world @ p.co for p in me.vertices])
        t = np.array([q.vertices for q in me.loop_triangles])
        a, b, c = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]
        area = np.linalg.norm(np.cross(b - a, c - a), axis=1) / 2
        k = rng.choice(len(t), 200000, p=area / area.sum())
        r = rng.random((len(k), 2))
        r[r.sum(1) > 1] = 1 - r[r.sum(1) > 1]
        out.append(a[k] + (b - a)[k] * r[:, :1] + (c - a)[k] * r[:, 1:])
    p = np.concatenate(out)
    return np.stack([p[:, 0], -p[:, 1], p[:, 2]], 1)  # x, z of the game, height


def deck(p, along):
    out, lo, hi = [], p[:, along].min(), p[:, along].max()
    n = int((hi - lo) / .8)
    for i in range(n):
        a, b = lo + (hi - lo) * i / n, lo + (hi - lo) * (i + 1) / n
        q = p[(p[:, along] >= a) & (p[:, along] < b)]
        mid = np.median(q[:, 1 - along])
        near = q[np.abs(q[:, 1 - along] - mid) < .35]
        top = np.percentile(near[near[:, 2] < np.percentile(near[:, 2], 10) + .35][:, 2], 90)
        half = (np.percentile(q[:, 1 - along], 98) - np.percentile(q[:, 1 - along], 2)) / 2
        box = [0, 0, 0, 0, top - .3, top]
        box[along], box[1 - along], box[2 + along], box[3 - along] = (a + b) / 2, mid, (b - a) / 2 + .02, half
        out.append(box)
    return out


def boxes(p, cell):
    high = .3
    lo = p.min(0)
    ix = np.floor((p - lo) / [cell, cell, high]).astype(int)
    n = ix.max(0) + 1
    count = np.zeros(n, int)
    np.add.at(count, tuple(ix.T), 1)
    full = count > max(3, np.median(count[count > 0]) * .12)
    for x in range(n[0]):  # closed inside: no room to stand between two faces less than a metre apart
        for y in range(n[1]):
            c = np.flatnonzero(full[x, y])
            for a, b in zip(c, c[1:]):
                if (b - a) * high < 1.0:
                    full[x, y, a:b] = True
    out = []
    left = full.copy()
    while left.any() and len(out) < 60:
        best, where = 0, None
        for s in np.argwhere(left)[:: max(1, int(left.sum() // 160))]:
            e = s + 1
            grown = True
            while grown:  # grow in all six ways for as long as it stays full
                grown = False
                for d in range(3):
                    for side in (0, 1):
                        a, b = s.copy(), e.copy()
                        if side:
                            a[d], b[d] = e[d], e[d] + 1
                        else:
                            a[d], b[d] = s[d] - 1, s[d]
                        if a[d] < 0 or b[d] > n[d]:
                            continue
                        if full[a[0]:b[0], a[1]:b[1], a[2]:b[2]].mean() > .93:
                            s, e = np.minimum(s, a), np.maximum(e, b)
                            grown = True
            new = left[s[0]:e[0], s[1]:e[1], s[2]:e[2]].sum()
            if new > best:
                best, where = new, (s.copy(), e.copy())
        s, e = where
        if best < 3 and out:
            break
        left[s[0]:e[0], s[1]:e[1], s[2]:e[2]] = False
        q = p[((ix >= s) & (ix < e)).all(1)]
        a, b = np.percentile(q, 1, 0), np.percentile(q, 99, 0)
        if min(b[0] - a[0], b[1] - a[1]) < .06 and b[2] - a[2] < .4:
            continue
        out.append([(a[0] + b[0]) / 2, (a[1] + b[1]) / 2, max(.08, (b[0] - a[0]) / 2), max(.08, (b[1] - a[1]) / 2), a[2] if s[2] else -1.0, b[2]])
    return out


if __name__ == "__main__":
    root = sys.argv[1] + "/slice/assets/things/"
    for f in sorted(glob.glob(root + "*.glb")):
        name = os.path.basename(f)[:-4]
        if len(sys.argv) > 2 and name not in sys.argv[2:]:
            continue
        b = []
        if name not in NONE:
            p = points(f)
            if name in HIGH:
                p = p[p[:, 2] < HIGH[name]]
            size = max(np.ptp(p[:, 0]), np.ptp(p[:, 1]))
            b = deck(p, DECK[name]) if name in DECK else boxes(p, CELL.get(name, max(.2, size / 12)))
        json.dump([[round(float(v), 2) for v in r] for r in b], open(root + name + ".blocks.json", "w"))
        print("OK", name, len(b), "blocks")
