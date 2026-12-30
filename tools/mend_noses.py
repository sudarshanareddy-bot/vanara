#!/usr/bin/env python3
"""Closes the daylight between nose and face in the character files.

In some models the nose is a thin wedge that touches the face only at the brow
and the tip. This builds the wedge's sides back into the face, with the same
skin colour and the same bones. A nose that already sits in the face is left
alone, and running it twice changes nothing.

  python3 tools/mend_noses.py slice/characters/*.glb          mends in place
  python3 tools/mend_noses.py --look slice/characters/*.glb   only says what is wrong

Run it on every new batch of models, before the import.
"""
import json, os, struct, sys
import numpy as np

KIND = {5120: "i1", 5121: "u1", 5122: "i2", 5123: "u2", 5125: "u4", 5126: "f4"}
WIDE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}
STEPS = 5        # pieces along one edge of the nose
DEEP = 0.004     # how far the new sides reach into the face, metres
GAP = 0.004      # smaller gaps than this are nobody's business


def load(path):
    raw = open(path, "rb").read()
    n = struct.unpack("<I", raw[12:16])[0]
    return json.loads(raw[20:20 + n]), raw[20 + n + 8:]


def save(path, j, data):
    data += b"\0" * (-len(data) % 4)
    j["buffers"][0]["byteLength"] = len(data)
    head = json.dumps(j, separators=(",", ":")).encode()
    head += b" " * (-len(head) % 4)
    with open(path, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(head) + len(data)))
        f.write(struct.pack("<I4s", len(head), b"JSON") + head)
        f.write(struct.pack("<I4s", len(data), b"BIN\0") + data)


def read(j, data, i):
    a = j["accessors"][i]
    v = j["bufferViews"][a["bufferView"]]
    assert "byteStride" not in v and "sparse" not in a
    start = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    wide = WIDE[a["type"]]
    return np.frombuffer(data, KIND[a["componentType"]], a["count"] * wide, start).reshape(-1, wide)


def pieces(place, tri):
    """Which separate piece each corner belongs to (corners at one place are one)."""
    spots, same = np.unique(np.round(place, 5), axis=0, return_inverse=True)
    same = same.ravel()
    t = same[tri]
    up = np.arange(len(spots))
    while True:                      # every corner takes the lowest number it touches
        low = up[t].min(1)
        new = up.copy()
        for k in range(3):
            np.minimum.at(new, t[:, k], low)
        new = new[new]
        if (new == up).all():
            return spots, t, up
        up = new


def face_at(x, y, a, b, c):
    """The most forward point of the face at x, y; None where there is no face."""
    d = (b[:, 1] - c[:, 1]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 1] - c[:, 1])
    ok = np.abs(d) > 1e-12
    d = np.where(ok, d, 1)
    u = ((b[:, 1] - c[:, 1]) * (x - c[:, 0]) + (c[:, 0] - b[:, 0]) * (y - c[:, 1])) / d
    v = ((c[:, 1] - a[:, 1]) * (x - c[:, 0]) + (a[:, 0] - c[:, 0]) * (y - c[:, 1])) / d
    ok &= (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6)
    if not ok.any():
        return None
    return float((u * a[:, 2] + v * b[:, 2] + (1 - u - v) * c[:, 2])[ok].max())


def mend(path, look):
    name = os.path.basename(path)[:-4]
    j, data = load(path)
    part = j["meshes"][0]["primitives"][0]
    at = part["attributes"]
    place = read(j, data, at["POSITION"]).astype(float)
    tri = read(j, data, part["indices"]).ravel().astype(int).reshape(-1, 3)
    spots, t, piece = pieces(place, tri)
    of_tri = piece[t[:, 0]]
    count = np.bincount(of_tri, minlength=len(spots))
    # the nose: a small piece in the middle, wider below than above
    noses = []
    tall = spots[:, 1].max()
    for k in np.unique(piece):
        if not 10 <= count[k] <= 18:
            continue
        p = spots[piece == k]
        lo, hi = p.min(0), p.max(0)
        if abs(lo[0] + hi[0]) < 0.004 and 0.022 < (hi[1] - lo[1]) / tall < 0.06 \
                and 0.015 < (hi[0] - lo[0]) / tall < 0.04 and lo[1] > tall * 0.7 and lo[2] > 0.05:
            noses.append((hi[2], k))
    if not noses:
        return f"{name}: no loose nose found, left alone"
    nose = max(noses)[1]
    p = spots[piece == nose]
    # the face: the piece with the most triangles right behind the nose
    mid = spots[t].mean(1)
    near = (np.abs(mid[:, 0]) < 0.03) & (mid[:, 1] > p[:, 1].min()) & (mid[:, 1] < p[:, 1].max()) \
        & (mid[:, 2] > p[:, 2].min() - 0.06) & (of_tri != nose)
    kinds = np.unique(of_tri[near])
    face = kinds[count[kinds].argmax()]
    a, b, c = (spots[t[of_tri == face]][:, k] for k in range(3))
    # the edges of the nose as seen from the front
    mine = np.where(of_tri == nose)[0]
    front = {}
    for m in mine:
        q = spots[t[m]]
        ahead = np.cross(q[1] - q[0], q[2] - q[0])[2] > 1e-9
        for e in range(3):
            s, f = int(t[m][e]), int(t[m][(e + 1) % 3])
            front.setdefault((min(s, f), max(s, f)), []).append((ahead, s, f, tri[m][e]))
    corner, normal, like, worst = [], [], [], 0.0
    for sides in front.values():
        if len(sides) != 2 or sides[0][0] == sides[1][0]:
            continue
        _, s, f, cs = sides[0] if sides[0][0] else sides[1]
        if spots[s][0] * spots[f][0] < 1e-6:
            continue      # only the two sides: the nostrils sit on the underside
        line = []
        for w in np.linspace(0, 1, STEPS + 1):
            out = spots[s] * (1 - w) + spots[f] * w
            z = face_at(out[0], out[1], a, b, c)
            gap = 0.0 if z is None else max(out[2] - z, 0.0)
            worst = max(worst, gap)
            back = out.copy()
            # the side leans outwards a little, as a nose does
            back[0] += np.sign(round(out[0], 4)) * gap * 0.35
            z = face_at(back[0], back[1], a, b, c)
            back[2] = min(out[2], (out[2] if z is None else z) - DEEP)
            line.append((out, back))
        for (o1, b1), (o2, b2) in zip(line, line[1:]):
            for three in ((o2, o1, b1), (o2, b1, b2)):
                n = np.cross(three[1] - three[0], three[2] - three[0])
                size = np.linalg.norm(n)
                if size > 1e-9:
                    corner += three
                    normal += [n / size] * 3
                    like += [cs] * 3
    if worst < GAP:
        return f"{name}: nose sits in the face"
    if look:
        return f"{name}: DAYLIGHT, nose stands {worst * 1000:.0f} mm off the face"
    new = {"POSITION": np.array(corner), "NORMAL": np.array(normal)}
    first, more = len(place), len(corner)
    swap = {}
    for key, i in at.items():
        old = read(j, data, i)
        add = new.get(key, old[like]).astype(old.dtype)
        swap[j["accessors"][i]["bufferView"]] = np.concatenate([old, add]).tobytes()
        j["accessors"][i]["count"] = first + more
    old = read(j, data, part["indices"])
    kind = "u4" if first + more > 65535 else old.dtype
    j["accessors"][part["indices"]]["componentType"] = 5125 if kind == "u4" else j["accessors"][part["indices"]]["componentType"]
    swap[j["accessors"][part["indices"]]["bufferView"]] = \
        np.concatenate([old.ravel().astype(kind), np.arange(first, first + more).astype(kind)]).tobytes()
    j["accessors"][part["indices"]]["count"] = old.size + more
    for i in {i for goal in part.get("targets", []) for i in goal.values()}:
        assert "bufferView" not in j["accessors"][i], "a face shape that is not sparse"
        j["accessors"][i]["count"] = first + more     # the new corners do not move
    spot = j["accessors"][at["POSITION"]]
    spot["min"] = np.minimum(spot["min"], new["POSITION"].min(0)).tolist()
    spot["max"] = np.maximum(spot["max"], new["POSITION"].max(0)).tolist()
    built = b""
    for i, v in enumerate(j["bufferViews"]):
        start = v.get("byteOffset", 0)
        body = swap.get(i, data[start:start + v["byteLength"]])
        built += b"\0" * (-len(built) % 4)
        v["byteOffset"], v["byteLength"] = len(built), len(body)
        built += body
    save(path, j, built)
    return f"{name}: mended, the nose stood {worst * 1000:.0f} mm off ({more // 3} triangles added)"


if __name__ == "__main__":
    args = sys.argv[1:]
    for path in [x for x in args if not x.startswith("--")]:
        print(mend(path, "--look" in args))
