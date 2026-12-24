"""A real sculpted body (MakeHuman base mesh, CC0) reduced to clean planes.
Loads the mesh, adds muscle and hero proportions, gives joints and weights."""
import json, sys, os
import numpy as np
SRC = os.environ.get("MH", "/tmp/mh")

def load(targets):
    v, faces, grp = [], [], None
    for l in open(f"{SRC}/base.obj"):
        p = l.split()
        if not p: continue
        if p[0] == "v": v.append([float(x) for x in p[1:4]])
        elif p[0] == "g": grp = p[1]
        elif p[0] == "f" and grp == "body": faces.append([int(x.split("/")[0]) - 1 for x in p[1:]])
    v = np.array(v)
    for name, k in targets.items():
        for l in open(f"{SRC}/{name}.target"):
            if l[0] == "#" or not l.strip(): continue
            i, x, y, z = l.split()
            v[int(i)] += k * np.array([float(x), float(y), float(z)])
    sk = json.load(open(f"{SRC}/default.mhskel"))
    J = {k: v[i].mean(0) for k, i in sk["joints"].items()}
    bones = {n: (J[b["head"]], J[b["tail"]], b["parent"]) for n, b in sk["bones"].items()}
    W = json.load(open(f"{SRC}/default_weights.mhw"))["weights"]
    low = v[np.unique(np.concatenate([np.array(f) for f in faces]))][:, 1].min()
    s = 0.1  # decimetres to metres
    v = (v - [0, low, 0]) * s
    bones = {n: ((h - [0, low, 0]) * s, (t - [0, low, 0]) * s, p) for n, (h, t, p) in bones.items()}
    return v, faces, bones, W
