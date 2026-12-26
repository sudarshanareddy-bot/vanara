"""Last look over a finished body (slice/poly/cast/*.json), from close by:
  - skin that lies under cloth is taken out, so that it never comes through when a knee bends
  - brows and lashes lie on the face, not before it
    python tidy.py kumbhakarna kumbhakarna_empty        (add --dry to only count)
"""
import json, sys, os
import numpy as np
HERE = os.path.join(os.path.dirname(__file__), "../../../../slice/poly/cast/")


def rays(o, d, a, b, c, far):
    """For each ray the nearest hit with the triangles (a, b, c), or inf."""
    e1, e2 = b - a, c - a
    best = np.full(len(o), np.inf)
    for i in range(len(o)):
        p = np.cross(d[i], e2)
        det = (e1 * p).sum(1)
        det[np.abs(det) < 1e-12] = 1e-12
        s = o[i] - a
        u = (s * p).sum(1) / det
        q = np.cross(s, e1)
        w = (d[i] * q).sum(1) / det
        t = (e2 * q).sum(1) / det
        ok = (u >= -1e-6) & (w >= -1e-6) & (u + w <= 1 + 1e-6) & (t > 1e-4) & (t < far)
        if ok.any():
            best[i] = t[ok].min()
    return best


def tidy(who, dry):
    d = json.load(open(HERE + who + ".json"))
    v, f, c = np.array(d["v"]), np.array(d["f"]), np.array(d["c"])
    skin = np.median(c[:200], 0)
    like = np.abs(c / np.maximum(c.sum(1, keepdims=True), 1e-6) - skin / skin.sum()).max(1) < .035
    m = v[f].mean(1)
    n = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    # legs: skin below the belt and away from the hands
    leg = like & (m[:, 1] < .98) & (np.abs(m[:, 0]) < .42)
    loose = np.array(["cloth" in x for x in d["bones"]])
    sways = (loose[np.array(d["b"])] * np.array(d["w"])).sum(1) > .15  # what swings free uncovers the leg again
    rest = ~like & (m[:, 1] < 1.1) & ~sways[f].any(1)
    T = v[f[rest]]
    gone = np.zeros(len(f), bool)
    ids = np.where(leg)[0]
    hit = [rays(v[f[ids, k]] * .8 + m[ids] * .2, n[ids], T[:, 0], T[:, 1], T[:, 2], .16) for k in range(3)] + [rays(m[ids], n[ids], T[:, 0], T[:, 1], T[:, 2], .16)]
    gone[ids[np.all([np.isfinite(h) for h in hit], 0)]] = True
    # brows: two lines of five points each, laid a finger before the face. They get a body that reaches back into it.
    face = v[f[like & (m[:, 1] > 1.6)]]
    dark = np.where((c.max(1) < .3) & (m[:, 1] > 1.79) & (m[:, 1] < 1.86) & (m[:, 2] > .2))[0]
    more = []
    left = set(dark.tolist())
    while left:
        part, grew = {left.pop()}, True
        while grew:
            pts = set(f[list(part)].ravel().tolist())
            add = {t for t in left if len(pts & set(f[t].tolist()))}
            grew = bool(add); part |= add; left -= add
        part = sorted(part)
        if len(part) == 8 and len(set(f[part].ravel().tolist())) == 10 and np.ptp(v[f[part], 0]) > .04:
            more.append(part)
    for part in more:
        vs = sorted(set(f[part].ravel().tolist()))
        o = v[vs] + [0, 0, .5]
        z = o[:, 2] - rays(o, np.tile([0., 0, -1], (len(vs), 1)), face[:, 0], face[:, 1], face[:, 2], 2.0)
        z = np.where(np.isfinite(z), z, v[vs, 2] - .02)
        back = {}
        for i, zz in zip(vs, z):
            back[i] = len(d["v"])
            d["v"].append([d["v"][i][0], d["v"][i][1], round(float(min(zz, v[i, 2] - .006)) - .008, 4)])
            d["v"][i][2] = round(float(min(v[i, 2], max(zz + .006, v[i, 2] - .004))), 4)
            d["b"].append(d["b"][i]); d["w"].append(d["w"][i])
        edges = [(int(f[t][q]), int(f[t][(q + 1) % 3])) for t in part for q in range(3)]
        for a, b in edges:
            if (b, a) not in edges:
                for t in ([a, back[a], b], [b, back[a], back[b]]):
                    d["f"].append(t); d["c"].append(d["c"][part[0]]); d["g"].append(d["g"][part[0]])
    print(who, "skin under cloth", gone.sum(), "of", leg.sum(), "| brows given a body:", len(more))
    if dry or d.get("tidy"):
        return
    for i in np.where(gone)[0]:
        d["f"][i] = [int(f[i][0])] * 3  # taken out, but the numbers of the others stay (the lists of the cloth count on them)
    d["tidy"] = True
    json.dump(d, open(HERE + who + ".json", "w"))


def mend(who):
    """The hem of the trousers may lack a triangle here and there (a tooth of air up to the knee): it gets it back."""
    d = json.load(open(HERE + who + ".json"))
    v, f, c = np.array(d["v"]), np.array(d["f"]), np.array(d["c"])
    low = v[f].mean(1)[:, 1] < .7
    tone = c / np.maximum(c.sum(1, keepdims=True), 1e-6)
    bare = np.abs(tone - np.median(tone[:200], 0)).max(1) < .035
    keys = {}
    rep = np.array([keys.setdefault(tuple(np.round(q * 500).astype(int)), i) for i, q in enumerate(v)])
    added = 0
    for t0 in {tuple(q) for q in np.round(tone[low], 1)}:
        ids = np.where(low & (np.abs(tone - t0).max(1) < .1))[0]
        step = {}
        whole = {(int(rep[f[t][q]]), int(rep[f[t][(q + 1) % 3]])) for t in np.where(low & ~bare)[0] for q in range(3)}
        have = {(int(rep[f[t][q]]), int(rep[f[t][(q + 1) % 3]])) for t in ids for q in range(3)}
        for a, b in have:
            if a != b and (b, a) not in whole:
                step[a] = b
        for a, b in list(step.items()):
            e = step.get(b)
            if e is None or e == a or v[b, 1] - max(v[a, 1], v[e, 1]) < .1 or np.linalg.norm(v[a] - v[e]) > .16:
                continue
            col = [d["c"][t] for t in ids if b in rep[f[t]]][0]
            d["f"].append([e, b, a]); d["c"].append(col); d["g"].append(d["g"][ids[0]])
            for t in np.where(low & bare)[0]:  # the skin that filled this very gap goes
                if set(rep[f[t]].tolist()) == {a, b, e}:
                    d["f"][t] = [int(f[t][0])] * 3
            added += 1
    print(who, "teeth filled:", added)
    if added:
        json.dump(d, open(HERE + who + ".json", "w"))


for w in [a for a in sys.argv[1:] if a[0] != "-"]:
    tidy(w, "--dry" in sys.argv)
    if "--dry" not in sys.argv:
        mend(w)
