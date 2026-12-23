"""Bodies for the rakshasas: a free human shape (MakeHuman's CC0 base mesh and
its shape targets, as packed in the PyPI wheel "anny"), pushed far out of
human, stood in the T-pose of the game's skeleton (Quaternius UAL1).

    pip download --no-deps anny -d /opt/mh && unzip /opt/mh/anny*.whl -d /opt/mh/an
"""
import gzip
import json
import os

import numpy as np

MH = os.environ.get("MPFB2", "/opt/mh/an/anny/data/mpfb2")
BODY_VERTS = 13380
SIDES = ("L", "R")


class Base:
    """The base mesh as it comes: points, faces, texture corners, weights."""

    def __init__(self):
        vs, vts, self.faces, self.face_uv, self.groups = [], [], [], [], {}
        group = "body"
        for line in open(os.path.join(MH, "3dobjs/base.obj")):
            p = line.split()
            if not p:
                continue
            if p[0] == "v":
                vs.append([float(x) for x in p[1:4]])
            elif p[0] == "vt":
                vts.append([float(x) for x in p[1:3]])
            elif p[0] == "g":
                group = p[1]
            elif p[0] == "f":
                c = [q.split("/") for q in p[1:]]
                self.groups.setdefault(group, []).append(len(self.faces))
                self.faces.append([int(q[0]) - 1 for q in c])
                self.face_uv.append([int(q[1]) - 1 for q in c])
        self.v = np.array(vs)
        self.vt = np.array(vts)
        w = json.load(open(os.path.join(MH, "rigs/rigify/weights.human_toes.json")))["weights"]
        self.weights = {}
        for name, pairs in w.items():
            for to, share in bone_of(name):
                a = self.weights.setdefault(to, np.zeros(len(self.v)))
                for i, x in pairs:
                    a[i] += x * share
        total = sum(self.weights.values())
        for a in self.weights.values():
            a /= np.maximum(total, 1e-6)
        self.loose = total < 1e-4

    def joint(self, v, name):
        ids = sorted({i for f in self.groups["joint-" + name] for i in self.faces[f]})
        return v[ids].mean(axis=0)


def bone_of(n):
    """Which bone of the game's skeleton follows a bone of the fuller Rigify one."""
    side = n[-1] if n[-2:] in (".L", ".R") else (n[-5] if n[-6:-4] in (".L", ".R") else "")
    core = n.replace("DEF-", "")
    s = "." + side if side else ""
    if "helper" in core or n.startswith("mhmask"):
        kind = core.split("-")[0]
        two = {"elbow": ("forearm", "upper_arm"), "knee": ("shin", "thigh"), "shoulder": ("upper_arm", "shoulder")}
        if kind in two:
            return [("DEF-%s%s" % (b, s), 0.5) for b in two[kind]]
        if kind == "pelvis":
            sd = "L" if ".L" in n else "R"
            return [("DEF-hips", 0.5), ("DEF-thigh." + sd, 0.5)]
        return []
    if core == "spine" or core.startswith("pelvis"):
        return [("DEF-hips", 1.0)]
    if core in ("spine.001", "spine.002", "spine.003"):
        return [("DEF-" + core, 1.0)]
    if core.startswith("breast"):
        return [("DEF-spine.003", 1.0)]
    if core in ("spine.004", "spine.005"):
        return [("DEF-neck", 1.0)]
    for b in ("upper_arm", "forearm", "thigh", "shin", "foot", "shoulder"):
        if core.startswith(b):
            return [("DEF-%s%s" % (b, s), 1.0)]
    if core.startswith("palm") or core.startswith("hand"):
        return [("DEF-hand" + s, 1.0)]
    if core.startswith("f_") or core.startswith("thumb"):
        return [("DEF-" + core, 1.0)]
    if core.startswith("toe"):
        return [("DEF-toe" + s, 1.0)]
    return [("DEF-head", 1.0)]


_cache = {}


def target(rel):
    if rel not in _cache:
        idx, d = [], []
        with gzip.open(os.path.join(MH, "targets", rel + ".target.gz"), "rt") as f:
            for line in f:
                p = line.split()
                if len(p) == 4 and not line.startswith("#"):
                    idx.append(int(p[0]))
                    d.append([float(x) for x in p[1:]])
        _cache[rel] = (np.array(idx, int), np.array(d))
    return _cache[rel]


def shape(base, macro, targets):
    """macro: {target: weight}. targets: {"arms/~-upperarm-muscle-incr": 1.0}, ~ = both sides."""
    v = base.v.copy()
    todo = dict(macro)
    for k, w in targets.items():
        if "~" in k:
            both = ("left", "right") if "expression" in k else ("l", "r")
            for s in both:
                todo[k.replace("~", s)] = w
        else:
            todo[k] = w
    for k, w in todo.items():
        i, d = target(k)
        if len(i):
            v[i] += d * w
    # metres, facing -Y, standing up along Z, like the game's skeleton in Blender
    return np.stack([v[:, 0], -v[:, 2], v[:, 1]], axis=1) * 0.1


def rot_between(a, b):
    a = a / np.linalg.norm(a)
    b = b / np.linalg.norm(b)
    c = np.cross(a, b)
    d = float(a @ b)
    k = np.array([[0, -c[2], c[1]], [c[2], 0, -c[0]], [-c[1], c[0], 0]])
    return np.eye(3) + k + k @ k / (1.0 + d) if d > -0.999 else np.diag([-1, -1, 1.0])


def turn(axis, deg):
    a = np.array(axis, float)
    a /= np.linalg.norm(a)
    t = np.radians(deg)
    k = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(t) * k + (1 - np.cos(t)) * k @ k


FINGERS = {"thumb": 1, "f_index": 2, "f_middle": 3, "f_ring": 4, "f_pinky": 5}


def joints(base, v):
    """Where each bone begins and ends inside this body."""
    j = {}
    J = lambda n: base.joint(v, n)
    j["DEF-hips"] = (J("pelvis"), J("spine-4"))
    j["DEF-spine.001"] = (J("spine-4"), J("spine-3"))
    j["DEF-spine.002"] = (J("spine-3"), J("spine-2"))
    j["DEF-spine.003"] = (J("spine-2"), J("spine-1"))
    j["DEF-neck"] = (J("spine-1") * 0.35 + J("neck") * 0.65, J("head"))
    j["DEF-head"] = (J("head"), J("head-2"))
    for S, s in (("L", "l"), ("R", "r")):
        j["DEF-shoulder." + S] = (J(s + "-clavicle"), J(s + "-shoulder"))
        j["DEF-upper_arm." + S] = (J(s + "-shoulder"), J(s + "-elbow"))
        j["DEF-forearm." + S] = (J(s + "-elbow"), J(s + "-hand"))
        j["DEF-hand." + S] = (J(s + "-hand"), J(s + "-finger-3-1"))
        j["DEF-thigh." + S] = (J(s + "-upper-leg"), J(s + "-knee"))
        j["DEF-shin." + S] = (J(s + "-knee"), J(s + "-ankle"))
        j["DEF-foot." + S] = (J(s + "-ankle"), J(s + "-foot-1"))
        j["DEF-toe." + S] = (J(s + "-foot-1"), J(s + "-foot-2"))
        for f, n in FINGERS.items():
            for k in (1, 2, 3):
                j["DEF-%s.%02d.%s" % (f, k, S)] = (J("%s-finger-%d-%d" % (s, n, k)), J("%s-finger-%d-%d" % (s, n, k + 1)))
    return j


def stand(base, v, rest, scale=None, swing=None):
    """Moves the body from its own A-pose to the skeleton's T-pose.
    rest: bone -> (parent, direction in the skeleton). scale: bone -> (thick, long).
    swing: bone -> 3x3 turn that stays in the shape (a stoop).
    Returns points and bone -> (head, tail)."""
    scale = scale or {}
    swing = swing or {}
    j = joints(base, v)
    M, at = {}, {}
    order = []
    todo = [b for b in rest if b in j]
    while todo:
        for b in list(todo):
            p = rest[b][0]
            if p not in j or p in M:
                order.append(b)
                todo.remove(b)
                M[b] = None
    pose = {}
    turns = {}
    for b in order:
        p = rest[b][0]
        h, t = j[b]
        own = np.eye(3)
        up = turns.get(p, np.eye(3))
        limb = any(k in b for k in ("arm", "hand", "f_", "thumb", "shin", "thigh", "foot", "toe", "shoulder"))
        if limb:
            d = up @ (t - h)
            R = rot_between(d, rest[b][1]) @ up
        else:
            R = swing.get(b, own) @ up
        turns[b] = R
        thick, long = scale.get(b, scale.get(b[:-2], (1.0, 1.0)))
        ax = (t - h) / np.linalg.norm(t - h)
        S = thick * np.eye(3) + (long - thick) * np.outer(ax, ax)
        head = h if p not in pose else pose[p][0] @ (h - pose[p][1]) + pose[p][2]
        pose[b] = (R @ S, h, head)
    out = np.zeros_like(v)
    tot = np.zeros(len(v))
    for b, w in base.weights.items():
        if b not in pose:
            continue
        A, h, to = pose[b]
        out += w[:, None] * ((v - h) @ A.T + to)
        tot += w
    out = np.where(tot[:, None] > 1e-4, out / np.maximum(tot, 1e-4)[:, None], v)
    bones = {b: (pose[b][2], pose[b][0] @ (j[b][1] - j[b][0]) + pose[b][2]) for b in order}
    low = out[:BODY_VERTS, 2].min()
    out[:, 2] -= low
    bones = {b: (h - [0, 0, low], t - [0, 0, low]) for b, (h, t) in bones.items()}
    return out, bones


def neighbours(faces, n):
    """Edges as two index lists, both ways, for smoothing."""
    e = set()
    for f in faces:
        for a, b in zip(f, f[1:] + f[:1]):
            e.add((a, b))
            e.add((b, a))
    e = np.array(sorted(e))
    deg = np.bincount(e[:, 0], minlength=n).astype(float)
    return e[:, 0], e[:, 1], np.maximum(deg, 1)


def smooth(v, nb, times):
    a, b, deg = nb
    for _ in range(times):
        s = np.stack([np.bincount(a, weights=v[b, k], minlength=len(v)) for k in range(v.shape[1])], axis=1)
        v = v * 0.35 + 0.65 * s / deg[:, None]
    return v
