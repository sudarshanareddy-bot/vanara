"""Everything a rakshasa wears or grows on top of his skin: ornaments, cloth,
hair, horns, teeth, eyes and weapons. All of it is one mesh with colours on its
points. The texture coordinate says what a point is made of (see KINDS), which
slice/rakshasa_gear.gdshader turns into brass, iron, cloth, hair and so on.
Units are metres, he faces -Y and stands up along Z.
"""
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

KINDS = {"cloth": 0, "leather": 1, "brass": 2, "iron": 3, "bone": 4, "hair": 5, "eye": 6, "glow": 7, "wood": 8, "hide": 9, "flesh": 10}

GOLD = (0.62, 0.36, 0.09)
OLDGOLD = (0.42, 0.24, 0.07)
IRON = (0.13, 0.125, 0.13)
BONE = (0.62, 0.53, 0.38)
CRIMSON = (0.32, 0.016, 0.012)
BLACK = (0.018, 0.015, 0.016)


def unit(v):
    v = np.asarray(v, float)
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


class Gear:
    def __init__(self, v=None, faces=None, weights=None, bones=None):
        self.v, self.f, self.c, self.uv, self.w = [], [], [], [], []
        self.n = 0
        self.bones = bones or {}
        if v is not None:
            self.body = v
            self.bvh = BVHTree.FromPolygons([tuple(p) for p in v], faces)
            self.kd = KDTree(len(v))
            for i, p in enumerate(v):
                self.kd.insert(p, i)
            self.kd.balance()
            self.bw = weights

    # ---------------------------------------------------------- building blocks
    def add(self, v, f, col, kind, bone, along=None):
        """bone: a name, a {name: share per point} or "skin" = moves as the skin under it."""
        v = np.asarray(v, float)
        c = np.broadcast_to(np.asarray(col, float), (len(v), 3)).copy()
        self.v.append(v)
        self.f += [[i + self.n for i in q] for q in f]
        self.c.append(c)
        k = np.full(len(v), KINDS[kind] + 0.5) / 16.0
        self.uv.append(np.stack([k, np.zeros(len(v)) if along is None else np.asarray(along, float)], axis=1))
        if bone in ("skin", "trunk"):
            w = {}
            for i, p in enumerate(v):
                near = self.kd.find_n(p, 4)
                tot = sum(1.0 / (d + 0.01) for _, _, d in near)
                for _, j, d in near:
                    for b, a in self.bw.items():
                        if bone == "trunk" and ("arm" in b or "thigh" in b or "head" in b):
                            continue
                        if a[j] > 0.01:
                            w.setdefault(b, np.zeros(len(v)))[i] += a[j] / (d + 0.01) / tot
            tot = sum(w.values())
            if bone == "trunk":  # beside the arm nothing of the trunk may be near
                w.setdefault("DEF-spine.003", np.zeros(len(v)))[tot < 0.05] = 1.0
                tot = sum(w.values())
            w = {b: a / np.maximum(tot, 1e-6) for b, a in w.items()}
        elif isinstance(bone, dict):
            w = {b: np.broadcast_to(np.asarray(a, float), (len(v),)).copy() for b, a in bone.items()}
        else:
            w = {bone: np.ones(len(v))}
        self.w.append(w)
        self.n += len(v)
        return slice(self.n - len(v), self.n)

    def sweep(self, path, prof, col, kind, bone, out=None, closed=False, cap=True, along=None, prof_closed=True):
        """Draws the outline prof (n x m x 2, or m x 2: outwards, sideways) along a path."""
        path = np.asarray(path, float)
        n = len(path)
        if closed:
            tan = unit(np.roll(path, -1, 0) - np.roll(path, 1, 0))
        else:
            tan = unit(np.gradient(path, axis=0))
        if out is None:
            o = np.zeros((n, 3))
            ref = np.array([0, 0, 1.0]) if abs(tan[0][2]) < 0.9 else np.array([1.0, 0, 0])
            o[0] = unit(np.cross(np.cross(tan[0], ref), tan[0]))
            for i in range(1, n):
                q = o[i - 1] - tan[i] * (o[i - 1] @ tan[i])
                o[i] = unit(q)
            out = o
        else:
            out = np.asarray(out, float)
            out = unit(out - tan * np.sum(out * tan, 1, keepdims=True))
        side = np.cross(tan, out)
        prof = np.asarray(prof, float)
        if prof.ndim == 2:
            prof = np.broadcast_to(prof, (n,) + prof.shape)
        m = prof.shape[1]
        v = path[:, None] + out[:, None] * prof[:, :, :1] + side[:, None] * prof[:, :, 1:2]
        f = []
        for i in range(n if closed else n - 1):
            k = (i + 1) % n
            for j in range(m if prof_closed else m - 1):
                l = (j + 1) % m
                f.append([i * m + j, i * m + l, k * m + l, k * m + j])
        if cap and not closed and prof_closed:
            f.append(list(range(m))[::-1])
            f.append([(n - 1) * m + j for j in range(m)])
        c = np.asarray(col, float)
        if c.ndim == 2 and len(c) == n:
            c = np.repeat(c, m, axis=0)
        elif c.ndim == 3:
            c = c.reshape(-1, 3)
        if along is None:
            along = np.linspace(0, 1, n)
        if isinstance(bone, dict):
            bone = {b: (np.repeat(a, m) if np.ndim(a) == 1 else a) for b, a in bone.items()}
        return self.add(v.reshape(-1, 3), f, c, kind, bone, np.repeat(along, m))

    def tube(self, path, r, col, kind, bone, sides=6, flat=1.0, out=None, closed=False, along=None):
        path = np.asarray(path, float)
        r = np.broadcast_to(np.asarray(r, float), (len(path),))
        a = np.linspace(0, 2 * np.pi, sides, endpoint=False)
        prof = np.stack([np.cos(a) * flat, np.sin(a)], 1)[None] * r[:, None, None]
        return self.sweep(path, prof, col, kind, bone, out, closed, along=along)

    def ball(self, at, r, col, kind, bone, seg=8, rings=5, axis=None, stretch=1.0):
        th = np.linspace(0, np.pi, rings + 1)
        v, f = [], []
        for t in th:
            for i in range(seg):
                a = 2 * np.pi * i / seg
                v.append([np.sin(t) * np.cos(a), np.sin(t) * np.sin(a), np.cos(t) * stretch])
        for j in range(rings):
            for i in range(seg):
                k = (i + 1) % seg
                f.append([j * seg + i, (j + 1) * seg + i, (j + 1) * seg + k, j * seg + k])
        v = np.array(v) * np.asarray(r)
        if axis is not None:
            v = v @ frame(axis).T
        return self.add(v + np.asarray(at), f, col, kind, bone, np.repeat(np.linspace(0, 1, rings + 1), seg))

    def lathe(self, base, axis, outline, col, kind, bone, sides=20, flute=0.0, flutes=8, front=None, flat=1.0):
        """outline: [radius, height] pairs turned round the axis. flute: depth of the ribs."""
        F = frame(axis, front)
        o = np.asarray(outline, float)
        a = np.linspace(0, 2 * np.pi, sides, endpoint=False)
        v = []
        for r, h in o:
            q = r * (1 + flute * np.cos(a * flutes))
            v.append(np.stack([np.cos(a) * q, np.sin(a) * q * flat, np.full(sides, h)], 1))
        v = np.concatenate(v) @ F.T + np.asarray(base)
        f = []
        for j in range(len(o) - 1):
            for i in range(sides):
                k = (i + 1) % sides
                f.append([j * sides + i, j * sides + k, (j + 1) * sides + k, (j + 1) * sides + i])
        c = np.asarray(col, float)
        if c.ndim == 2:
            c = np.repeat(c, sides, axis=0)
        return self.add(v, f, c, kind, bone, np.repeat(np.linspace(0, 1, len(o)), sides))

    def leaf(self, at, up, out, w, h, col, kind, bone, thick=0.006, bulge=0.25, tip=1.0):
        """A pointed petal or plate standing at a place, with a raised middle."""
        up, out = unit(up), unit(out)
        side = np.cross(up, out)
        ts = np.linspace(0, 1, 7)
        ws = np.array([0.55, 0.85, 1.0, 0.95, 0.72, 0.38, 0.02]) if tip else np.array([0.9, 1, 1, 1, 1, 0.9, 0.6])
        v = []
        for t, q in zip(ts, ws):
            for s, d in ((-1, 0), (-0.5, 0.7), (0, 1), (0.5, 0.7), (1, 0), (0, -0.3)):
                v.append(np.asarray(at) + up * h * t + side * s * q * w / 2 + out * (d * thick * (1 + 2 * q) + bulge * h * t * t))
        f = []
        for j in range(6):
            for i in range(6):
                k = (i + 1) % 6
                f.append([j * 6 + i, j * 6 + k, (j + 1) * 6 + k, (j + 1) * 6 + i])
        return self.add(v, f, col, kind, bone, np.repeat(ts, 6))

    # ------------------------------------------------------------- on the body
    def out(self, o, d, reach=0.6):
        """How far from a point inside him to his skin."""
        hit = self.bvh.ray_cast(Vector(o), Vector(d), reach)
        return hit[3] if hit[0] is not None else None

    def around(self, centre, axis, n=32, off=0.006, front=None, dip=None, soft=2, reach=0.6, lift=0.0):
        """A closed line round him on his skin. dip(angle) lowers it along the axis;
        angle 0 is his front."""
        F = frame(axis, front if front is not None else (0, -1, 0))
        ang = np.linspace(0, 2 * np.pi, n, endpoint=False)
        cs, rs, ds = [], [], []
        for a in ang:
            d = F[:, 0] * np.cos(a) + F[:, 1] * np.sin(a)
            c = np.asarray(centre, float) + F[:, 2] * (dip(a) if dip else 0.0)
            r = self.out(c, d, reach)
            cs.append(c)
            ds.append(d)
            rs.append(np.nan if r is None else r)
        rs = np.array(rs)
        bad = np.isnan(rs)
        if bad.all():
            rs[:] = 0.1
        elif bad.any():
            rs[bad] = np.interp(np.flatnonzero(bad), np.flatnonzero(~bad), rs[~bad], period=n)
        for _ in range(soft):
            rs = np.maximum(rs, (np.roll(rs, 1) + rs + np.roll(rs, -1)) / 3)
            rs = (np.roll(rs, 1) + 2 * rs + np.roll(rs, -1)) / 4
        ds = np.array(ds)
        return np.array(cs) + ds * (rs + off)[:, None], ds, ang, F[:, 2]

    def on(self, bone, t):
        h, q = self.bones[bone]
        return h + (q - h) * t, unit(q - h)

    def band(self, bone, t, width, thick, col, kind="brass", off=0.002, n=26, beads=0, bead_col=None, tilt=None, rigid=True, lip=True):
        """An armlet, bracelet, anklet or wrapping round a limb."""
        c, ax = self.on(bone, t)
        if tilt is not None:
            ax = unit(ax + np.asarray(tilt))
        p, d, _, ax = self.around(c, ax, n, off, front=(0, -1, 0.01), reach=0.3)
        h = width / 2
        if lip:
            prof = [[0, -h], [thick * 1.5, -h], [thick * 1.5, -h * 0.72], [thick * 0.8, -h * 0.6], [thick, 0], [thick * 0.8, h * 0.6], [thick * 1.5, h * 0.72], [thick * 1.5, h], [0, h]]
        else:
            prof = [[0, -h], [thick * 0.8, -h * 0.9], [thick, 0], [thick * 0.8, h * 0.9], [0, h]]
        w = bone if rigid else "skin"
        self.sweep(p, prof, col, kind, w, out=d, closed=True, prof_closed=False)
        for i in range(beads):
            k = int(i * n / beads)
            self.ball(p[k] + d[k] * thick, min(width * 0.17, 0.0085), bead_col or col, kind, w, 6, 4)
        return p, d

    def string(self, p, every, r, col, kind, bone="skin", closed=True, vary=0.0, seg=6):
        """Beads at even distances along a line."""
        q = np.vstack([p, p[:1]]) if closed else np.asarray(p)
        s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
        n = max(2, int(s[-1] / every))
        for i in range(n + (0 if closed else 1)):
            x = s[-1] * i / n
            at = [np.interp(x, s, q[:, k]) for k in range(3)]
            self.ball(at, r * (1 + vary * (i % 2)), col, kind, bone, seg, 4)

    def nearest(self, p):
        """The skin nearest to a point, and which way it faces."""
        at, no, _, _ = self.bvh.find_nearest(Vector(p))
        return np.array(at), np.array(no)

    # ------------------------------------------------------------------- cloth
    def skirt(self, top, hem, col, border, kind="cloth", flare=0.05, pleats=18, depth=0.012, n=72, rows=9, off=0.012, open_front=0.0, ragged=0.0, seed=1, stripes=None, waist=0.0):
        """Cloth wrapped round the hips. Moves with the hips above and the legs below."""
        rng = np.random.default_rng(seed)
        ang = np.linspace(0, 2 * np.pi, n, endpoint=False)
        hip = self.bones["DEF-hips"][0]
        low = self.body[(self.body[:, 2] < top + 0.004) & (np.abs(self.body[:, 0]) < 0.6)]
        zs = np.linspace(top, hem, rows)
        cx, cy = 0.0, hip[1]
        R = np.zeros((rows, n))
        for j, z in enumerate(zs):
            near = low[np.abs(low[:, 2] - z) < 0.035]
            a = np.arctan2(near[:, 0], -(near[:, 1] - cy))
            r = np.hypot(near[:, 0] - cx, near[:, 1] - cy)
            for i, q in enumerate(ang):
                d = np.abs((a - q + np.pi) % (2 * np.pi) - np.pi)
                ok = d < 0.3
                R[j, i] = (r[ok] * np.cos(d[ok] * 0.8)).max() if ok.any() else np.nan
            bad = np.isnan(R[j])
            if bad.any():
                R[j, bad] = np.interp(np.flatnonzero(bad), np.flatnonzero(~bad), R[j, ~bad], period=n) if (~bad).any() else R[j - 1, bad]
            for _ in range(3):
                R[j] = np.maximum(R[j], (np.roll(R[j], 1) + np.roll(R[j], -1)) / 2)
        for j in range(1, rows):
            R[j] = np.maximum(R[j], R[j - 1] * (0.985 if j > 2 else 1.0))
        t = (zs - top) / (hem - top)
        R += off + flare * t[:, None] ** 1.3 + waist
        pl = np.cos(ang * pleats) * 0.7 + np.cos(ang * pleats * 0.5 + 1.0) * 0.4
        R += depth * pl[None] * (0.15 + 0.85 * t[:, None])
        cut = rng.random(n) * ragged
        v, c, al = [], [], []
        base = np.asarray(col, float)
        for j in range(rows):
            z = zs[j] - (cut * t[j] ** 2 if ragged else 0.0)
            z = np.broadcast_to(z, (n,))
            v.append(np.stack([cx + np.sin(ang) * R[j], cy - np.cos(ang) * R[j], z], 1))
            shade = 0.72 + 0.28 * (pl[:, None] * 0.5 + 0.5)
            cc = np.asarray(border, float) if (border is not None and j >= rows - 2) else base
            q = cc * shade
            if stripes is not None:
                m = np.sin(ang * 9 + np.sin(t[j] * 14 + ang * 3) * 1.6 + rng.random(n) * 0.5) > 0.35
                q = np.where(m[:, None], np.asarray(stripes, float), q)
            c.append(q)
            al.append(np.full(n, t[j]))
        f = []
        for j in range(rows - 1):
            for i in range(n):
                k = (i + 1) % n
                if open_front and min(ang[i], 2 * np.pi - ang[i]) < open_front * t[j]:
                    continue
                f.append([j * n + i, (j + 1) * n + i, (j + 1) * n + k, j * n + k])  # faces outward
        v = np.concatenate(v)
        tt = np.repeat(t, n)
        leg = np.clip((top - v[:, 2] - 0.05) / 0.16, 0, 0.94)
        left = np.clip(0.5 + v[:, 0] / 0.16, 0, 1)
        left = left * left * (3 - 2 * left)
        self.wrap = (np.array(v), leg, left)
        self.add(v, f, np.concatenate(c), kind, {"DEF-hips": 1 - leg, "DEF-thigh.L": leg * left, "DEF-thigh.R": leg * (1 - left)}, np.concatenate(al))
        self.skirts = getattr(self, "skirts", []) + [(top, hem)]
        return R[0], ang

    def panel(self, at, w0, w1, length, col, border, kind="cloth", bone=None, out=(0, -1, 0), curve=0.03, folds=5, n=11, rows=9, depth=0.012, sway=0.45, stripes=None, point=0.0):
        """A hanging cloth: the pleats in front, a tail behind, a scarf end."""
        o = unit(out)
        side = np.cross(o, [0, 0, 1.0])
        v, c, al = [], [], []
        for j in range(rows):
            t = j / (rows - 1)
            w = w0 + (w1 - w0) * t
            for i in range(n):
                s = i / (n - 1) * 2 - 1
                wave = np.cos(s * folds * np.pi) * depth * (0.3 + 0.7 * t)
                p = np.asarray(at) + side * s * w / 2 + o * (wave + curve * np.sin(t * 1.9)) - np.array([0, 0, length * t * (1 - point * abs(s) * 0.5)])
                v.append(p)
                e = j == rows - 1 or i in (0, n - 1)
                q = np.asarray(border if e and border is not None else col, float) * (0.75 + 0.25 * np.cos(s * folds * np.pi))
                if stripes is not None and np.sin(t * 22 + s * 3 + np.sin(s * 7)) > 0.45:
                    q = np.asarray(stripes, float)
                c.append(q)
                al.append(t)
        f = [[j * n + i, j * n + i + 1, (j + 1) * n + i + 1, (j + 1) * n + i] for j in range(rows - 1) for i in range(n - 1)]
        wrap = getattr(self, "wrap", None)
        if bone is None and wrap is not None:
            # it lies on the skirt and goes wherever the skirt goes, or the skirt would cut through it
            sv, leg, left = wrap
            v = np.array(v)
            gap = np.linalg.norm(v[:, None] - sv[None], axis=2)
            near = np.argsort(gap, axis=1)[:, :6]
            short = np.take_along_axis(gap, near, 1)
            share = 1 / (short + 0.02)
            share /= share.sum(1, keepdims=True)
            on = ((sv[near] @ o).max(1) + 0.014) - v @ o
            v += o * np.clip(np.where(short[:, 0] < 0.15, on, 0), 0, 0.12)[:, None]
            a, b = (leg[near] * share).sum(1), (left[near] * share).sum(1)
            bone = {"DEF-hips": 1 - a, "DEF-thigh.L": a * b, "DEF-thigh.R": a * (1 - b)}
        if bone is None:
            k = np.array(al) * sway
            bone = {"DEF-hips": 1 - k, "DEF-thigh.L": k / 2, "DEF-thigh.R": k / 2}
        self.add(v, f, c, kind, bone, al)

    # -------------------------------------------------------------------- hair
    def locks(self, roots, flow, length, r, col, tip=None, bone="DEF-head", seg=7, sides=5, curl=0.0, vary=0.35, seed=3, flat=0.6):
        """Matted locks. roots: points and normals. flow(p, no, t) -> way it grows."""
        rng = np.random.default_rng(seed)
        for p, no in zip(*roots):
            L = length * (1 + vary * (rng.random() * 2 - 1))
            q = np.array(p) - no * r * 0.8
            path = [q]
            ph, sp = rng.random() * 6.28, rng.normal(0, 0.16, 3)
            for i in range(1, seg):
                t = i / (seg - 1)
                d = unit(np.asarray(flow(p, no, t)) + sp)
                e1 = unit(np.cross(d, [0.3, 0.2, 0.9]))
                e2 = np.cross(d, e1)
                q = q + d * L / (seg - 1) + (e1 * np.cos(ph + t * 7) + e2 * np.sin(ph + t * 7)) * curl * L / seg
                path.append(q)
            ts = np.linspace(0, 1, seg)
            rad = r * (1 + vary * (rng.random() - 0.5)) * (0.75 + 0.6 * ts - 1.28 * ts ** 2.2)
            c0 = np.asarray(col) * (0.75 + 0.5 * rng.random())
            cc = c0[None] * (1 - ts[:, None] ** 1.5) + np.asarray(tip if tip is not None else col)[None] * ts[:, None] ** 1.5
            self.tube(path, np.maximum(rad, r * 0.06), cc, "hair", bone, sides, flat, along=ts)

    def scalp(self, n, test, seed=5):
        """Even points on the skin where test(p, normal) holds."""
        rng = np.random.default_rng(seed)
        pts, nos = [], []
        ids = [i for i in range(len(self.body)) if self.bw["DEF-head"][i] > 0.5]
        rng.shuffle(ids)
        gap = None
        cand = []
        for i in ids:
            p = self.body[i]
            _, no = self.nearest(p)
            if test(p, no):
                cand.append((p, no))
        if not cand:
            return [], []
        cp = np.array([c[0] for c in cand])
        area = np.ptp(cp, axis=0).max()
        gap = area / np.sqrt(n) * 1.3
        while len(pts) < n and gap > 0.002:
            for p, no in cand:
                if len(pts) >= n:
                    break
                if not pts or np.min(np.linalg.norm(np.array(pts) - p, axis=1)) > gap:
                    pts.append(p)
                    nos.append(no)
            gap *= 0.85
        return np.array(pts), np.array(nos)

    # ------------------------------------------------------------------- parts
    def horn(self, at, dirs, length, r, col, bone="DEF-head", tip=(0.04, 0.03, 0.03), ridges=9, sides=10, flat=0.85):
        """dirs: the way it points at even steps along its length."""
        d = np.asarray(dirs, float)
        n = 22
        ts = np.linspace(0, 1, n)
        w = np.stack([np.interp(ts, np.linspace(0, 1, len(d)), d[:, k]) for k in range(3)], 1)
        path = np.asarray(at) + np.concatenate([[np.zeros(3)], np.cumsum(unit(w)[:-1] * length / (n - 1), 0)])
        rad = r * (1 - ts ** 1.4 * 0.96) * (1 + 0.07 * np.abs(np.sin(ts * ridges * np.pi)) * (1 - ts))
        c = np.asarray(col)[None] * (1 - ts[:, None] ** 1.2) + np.asarray(tip)[None] * ts[:, None] ** 1.2
        self.tube(path, rad, c, "bone", bone, sides, flat, along=ts)

    def tooth(self, at, d, length, r, bone="DEF-head", bend=(0, 0, 0), col=(0.66, 0.56, 0.38)):
        ts = np.linspace(0, 1, 6)
        path = np.asarray(at) + unit(d)[None] * (ts * length)[:, None] + np.asarray(bend)[None] * (ts ** 2)[:, None]
        self.tube(path, r * (1 - ts ** 1.6 * 0.95), col, "bone", bone, 6)

    def skull(self, at, size, facing, bone, up=(0, 0, 1), col=BONE):
        F = np.stack([unit(np.cross(facing, up)), unit(facing), unit(up)], 1)
        put = lambda p: np.asarray(at) + F @ (np.asarray(p) * size)
        s = self.ball((0, 0, 0), size, col, "bone", bone, 10, 7)
        v = self.v[-1]
        v *= [0.42, 0.5, 0.45]
        low = np.clip(-v[:, 2] / size / 0.4, 0, 1)
        v[:, 0] *= 1 - 0.35 * low
        self.v[-1] = v @ F.T + np.asarray(at)
        self.ball(put((0, 0.2, -0.42)), size * 0.2, np.asarray(col) * 0.85, "bone", bone, 6, 4)
        for x in (-0.17, 0.17):
            self.ball(put((x, 0.4, -0.06)), size * 0.125, (0.012, 0.008, 0.008), "leather", bone, 7, 4)
        self.ball(put((0, 0.46, -0.24)), size * 0.06, (0.012, 0.008, 0.008), "leather", bone, 5, 3)

    def claws(self, length, r, col=(0.05, 0.04, 0.035), feet=True):
        for S in ("L", "R"):
            for f in ("f_index", "f_middle", "f_ring", "f_pinky", "thumb"):
                b = "DEF-%s.03.%s" % (f, S)
                h, t = self.bones[b]
                d = unit(t - h)
                self.tooth(t - d * 0.006, d, length, r, b, bend=(0, 0, -length * 0.35), col=col)

    def eyes(self, l, r_, size, iris, bone="DEF-head", white=(0.75, 0.66, 0.5), look=(0, -1, -0.12), glow=True):
        for p in (l, r_):
            d = unit(look)
            self.ball(p, size, white, "eye", bone, 16, 14, axis=d)
            v = self.v[-1]
            k = unit(v - p) @ d
            c = self.c[-1]
            c[k > 0.62] = iris
            c[k > 0.95] = (0.01, 0.005, 0.005)
            if glow:
                self.uv[-1][k > 0.62, 0] = (KINDS["glow"] + 0.5) / 16
                self.uv[-1][k > 0.95, 0] = (KINDS["eye"] + 0.5) / 16

    def shade(self, rays=20, reach=0.22, seed=2, others=None):
        """Darkens the colours where little sky reaches (baked soft shadow)."""
        v = np.concatenate(self.v)
        tris = [tuple(q) for q in self.f]
        allv = v
        if hasattr(self, "body"):
            pass
        bvh = BVHTree.FromPolygons([tuple(p) for p in allv], tris)
        no = np.zeros_like(v)
        for q in self.f:
            a, b, c = v[q[0]], v[q[1]], v[q[2]]
            m = np.cross(b - a, c - a)
            for i in q:
                no[i] += m
        no = unit(no)
        rng = np.random.default_rng(seed)
        dirs = unit(rng.normal(size=(rays, 3)))
        ao = np.zeros(len(v))
        for i in range(len(v)):
            hit = 0.0
            o = Vector(v[i] + no[i] * 0.004)
            for d in dirs:
                w = d if d @ no[i] > 0 else -d
                w = Vector(w)
                a = bvh.ray_cast(o, w, reach)[3]
                if a is None and hasattr(self, "body"):
                    a = self.bvh.ray_cast(o, w, reach)[3]
                if a is not None:
                    hit += 1 - a / reach
            ao[i] = 1 - hit / rays
        k = np.clip(ao * 1.25, 0, 1) ** 1.3
        s = 0
        for c, u in zip(self.c, self.uv):
            lit = np.abs(u[:, 0] * 16 - 0.5 - KINDS["glow"]) < 0.1
            q = np.where(lit, 1.0, 0.25 + 0.75 * k[s:s + len(c)])
            c *= q[:, None]
            s += len(c)


def frame(axis, front=None):
    """Three directions as columns: front, side, axis."""
    z = unit(axis)
    f = np.asarray(front if front is not None else ((0, -1, 0) if abs(z[1]) < 0.9 else (0, 0, 1)), float)
    x = unit(f - z * (f @ z))
    return np.stack([x, np.cross(z, x), z], 1)
