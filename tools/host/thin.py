"""Second step of the crowd's bodies: four light bodies (near, middle, far, very far) from the full one, each corner knowing two bones."""
import json, sys, glob, os
import numpy as np, fast_simplification as fs
from scipy.spatial import cKDTree
SIZES = {"body": (6000, 1100, 340, 96), "arm": (300, 60, 16, 6)}


def settle(h, pos, bo, we, bones):
    """Puts the feet of every pose on the ground and measures how far he comes with one round of running and walking."""
    names = h["names"]; main = bo[np.arange(len(bo)), we.argmax(1)].astype(int)
    tail = np.array(["tail" in names[b].lower() for b in main])
    foot = np.array([any(k in names[b].lower() for k in ("foot", "toe", "ball")) for b in main])
    def posed(sel, a, n):
        P = np.c_[pos[sel], np.ones(sel.sum())]; out = np.zeros((n, sel.sum(), 3), np.float32)
        for i in range(4): out += np.einsum("rvij,vj->rvi", bones[a:a + n][:, bo[sel, i].astype(int)], P) * we[sel, i][None, :, None]
        return out
    thin = np.zeros(len(pos), bool); thin[::5] = True
    h["gait"] = {}; said = []
    for mv, (a, n) in h["moves"].items():
        if n == 0: continue
        lying = mv in ("falls", "up")
        X = posed((thin & ~tail) if lying else foot, a, n); low = X[:, :, 1].min(1)
        if mv == "run": shift = np.full(n, -low.min())
        elif mv in ("blows", "claws", "falls", "up", "throw", "cheer"): shift = np.maximum(-low, 0) - np.where(low < 0.06, np.maximum(low, 0), 0)  # a leap stays a leap
        else: shift = -low
        bones[a:a + n, :, 1, 3] += shift[:, None]; X[:, :, 1] += shift[:, None]
        if mv in ("run", "walk"):
            v = []
            for f in range(n):
                A, C = X[f], X[(f + 1) % n]; m = (A[:, 1] < 0.04) & (C[:, 1] < 0.05)
                if m.sum() > 2: v.append(-(C[m, 2] - A[m, 2]).mean() * h["fps"])
            v = np.array(v); v = np.median(v[v > 0.6 * np.percentile(v, 80)]); h["gait"][mv] = float(v * n / h["fps"]); said.append(f"{mv} {v:.1f} m/s")
        said.append(f"{mv} {low.min():+.2f}..{low.max():+.2f}")
    c = lambda mv, r: posed(thin & ~tail, h["moves"][mv][0] + r, 1)[0].mean(0)
    (fa, fn), (ua, un) = h["moves"]["falls"], h["moves"]["up"]
    gap = c("falls", fn - 1) - c("up", 0); said.append("lies %.2f, %.2f from where he gets up; stands %.2f, %.2f" % (gap[0], gap[2], *(c("up", un - 1) - c("ready", 0))[[0, 2]]))
    bones[ua:ua + un, :, 0, 3] += gap[0] * np.linspace(1, 0, un)[:, None]; bones[ua:ua + un, :, 2, 3] += gap[2] * np.linspace(1, 0, un)[:, None]  # he gets up where he lies
    return said
for head in sorted(glob.glob("/tmp/host/*.json")):
    who = os.path.basename(head)[:-5]
    if who.endswith("_thin"): continue
    h = json.load(open(head)); raw = np.fromfile(f"/tmp/host/{who}.bin", np.float32); at = 0
    parts = {"body": [], "arm": []}
    for kind, n in h["parts"]:
        got = []
        for w in (3, 4, 4, 4):
            got.append(raw[at:at + n * w].reshape(n, w)); at += n * w
        parts[kind].append(got)
    bones = raw[at:].reshape(h["rows"], h["bones"], 3, 4)
    print(who, *settle(h, *[np.concatenate([p[i] for p in parts["body"]]) for i in (0, 2, 3)], bones), sep="; ")
    out = open(f"/tmp/host/{who}_thin.bin", "wb"); sizes = []
    for lod in range(4):
        V, N, C, B = [], [], [], []
        for kind, list_ in parts.items():
            if not list_: continue
            pos, col, bo, we = [np.concatenate([p[i] for p in list_]) for i in range(4)]
            uniq, inv = np.unique(np.round(pos, 4), axis=0, return_inverse=True); inv = inv.reshape(-1)
            f = inv.reshape(-1, 3); ok = (f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])
            want = SIZES[kind][lod]
            v2, f2 = (uniq, f[ok]) if ok.sum() <= want else fs.simplify(uniq.astype(np.float32), f[ok].astype(np.int32), target_count=want, agg=5)
            v2 = np.asarray(v2); f2 = np.asarray(f2)
            # bones of a corner: the two strongest of the nearest old corner
            _, near = cKDTree(pos).query(v2)
            acc = we[near]; order = np.argsort(-acc, axis=1)[:, :2]
            b = np.take_along_axis(bo[near], order, 1); w = np.take_along_axis(acc, order, 1); w = w / np.maximum(w.sum(1, keepdims=True), 1e-6)
            # colour of a face: the mean of the old ones about its middle, by area
            tri = pos.reshape(-1, 3, 3); mid = tri.mean(1); area = np.linalg.norm(np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]), axis=1) + 1e-9
            lin = np.clip(col[::3, :3], 0, 1) ** 2.2
            k = min((6, 8, 30, 60)[lod] if kind == "body" else 3, len(mid))
            t2 = v2[f2]; n2 = np.cross(t2[:, 1] - t2[:, 0], t2[:, 2] - t2[:, 0]); n2 /= np.linalg.norm(n2, axis=1, keepdims=True) + 1e-9
            nold = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]); nold /= np.linalg.norm(nold, axis=1, keepdims=True) + 1e-9
            _, idx = cKDTree(mid).query(t2.mean(1), k=k * 2); idx = idx.reshape(len(t2), -1)
            same = np.maximum((nold[idx] * n2[:, None]).sum(2), 0.03)  # what looks the same way counts: no lining, no skin under the cloth
            ww = (area[idx] * same)[..., None]; c = ((lin[idx] * ww).sum(1) / ww.sum(1)) ** (1 / 2.2)
            V.append(t2.reshape(-1, 3)); C.append(np.repeat(c, 3, 0))
            if lod > 5: n = np.repeat(n2, 3, 0)
            else:
                vn = np.zeros_like(v2)
                for i in range(3): np.add.at(vn, f2[:, i], n2)
                vn /= np.linalg.norm(vn, axis=1, keepdims=True) + 1e-9
                n = vn[f2].reshape(-1, 3) * 0.5 + np.repeat(n2, 3, 0) * (0.5 if lod else 0.25) if lod < 2 else vn[f2].reshape(-1, 3)
                if lod >= 2:  # so small that a corner needs only one colour: a third of the corners
                    cv = np.zeros_like(v2, dtype=np.float64); k2 = np.zeros(len(v2))
                    for i in range(3): np.add.at(cv, f2[:, i], c); np.add.at(k2, f2[:, i], 1)
                    C[-1] = (cv / np.maximum(k2, 1)[:, None])[f2].reshape(-1, 3)
            N.append(n); ff = f2.reshape(-1); B.append(np.concatenate([b[ff], w[ff]], 1))
        V, N, C, B = [np.concatenate(x).astype(np.float32) for x in (V, N, C, B)]
        sizes.append(len(V)); [x.tofile(out) for x in (V, N, C, B)]
    raw[at:].tofile(out); h["sizes"] = sizes; json.dump(h, open(f"/tmp/host/{who}_thin.json", "w")); print(who, [s // 3 for s in sizes], h["rows"])
