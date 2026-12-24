"""Builds the royal and war pieces nobody offers as a good free download: the seat
and trappings of a war elephant, Pushpaka the flying chariot, a conch and the
white umbrella of a king.

python3 -I tools/make_royal_pieces.py <project folder> [name ...]

Needs Blender's Python module (pip install bpy). Writes slice/assets/things/<name>.glb.
The elephant's trappings are laid over slice/assets/creatures/war_elephant.glb, so
make that first (tools/prepare_models.mjs). Here z is up and the front looks along -y.
"""
import bpy  # must come first: it brings mathutils along
import math
import random
import sys

from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

TAU = math.tau
#         colour, metal, rough
MATS = {
    "gold": ((.83, .50, .13), 1.0, .30), "old_gold": ((.52, .30, .08), 1.0, .42), "red": ((.36, .012, .014), 0, .85),
    "blue": ((.02, .06, .22), 0, .8), "white": ((.86, .82, .74), 0, .8), "wood": ((.16, .075, .03), 0, .55),
    "ivory": ((.80, .72, .58), 0, .35), "shell": ((.88, .78, .66), 0, .28), "pink": ((.72, .30, .24), 0, .32), "gem": ((.45, .0, .03), .2, .08),
}


class Piece:
    def __init__(self):
        self.v, self.f, self.m, self.s = [], [], [], []

    def add(self, vs, fs, mat, soft=True, at=None):
        n = len(self.v)
        self.v += [at @ Vector(p) if at else Vector(p) for p in vs]
        self.f += [tuple(i + n for i in f) for f in fs]
        self.m += [mat] * len(fs)
        self.s += [soft] * len(fs)

    def grid(self, rows, mat, soft=True, close=False, both=False, at=None):
        """A sheet of rows of points; close: each row is a ring."""
        w = len(rows[0])
        fs = []
        for k in range(len(rows) - 1):
            for i in range(w if close else w - 1):
                j = (i + 1) % w
                fs.append((k * w + i, k * w + j, k * w + w + j, k * w + w + i))
        self.add([p for r in rows for p in r], fs, mat, soft, at)
        if both:
            self.add([p for r in rows for p in r], [tuple(reversed(f)) for f in fs], mat, soft, at)

    def turned(self, x, y, prof, mat, n=20, soft=True, ribs=0, deep=0.0, at=None):
        """A turned shape: (radius, height) from below; ribs make it a melon or a lotus."""
        rows = []
        for r, z in prof:
            rows.append([(x + r * (1 + deep * abs(math.cos(ribs * a / 2)) if ribs else 1) * math.cos(a), y + r * (1 + deep * abs(math.cos(ribs * a / 2)) if ribs else 1) * math.sin(a), z) for a in (TAU * i / n for i in range(n))])
        self.grid(rows, mat, soft, True, at=at)
        k = len(self.v)
        self.add([(x, y, prof[0][1]), (x, y, prof[-1][1])], [], mat, at=at)
        b, t = k - n * len(prof), k - n
        for i in range(n):
            self.f += [(k, b + (i + 1) % n, b + i), (k + 1, t + i, t + (i + 1) % n)]
            self.m += [mat] * 2
            self.s += [False] * 2

    def box(self, x, y, z, w, d, h, mat, at=None):
        b = min(.02, w * .2, d * .2, h * .2)
        rows = []
        for up, cut in ((0, b), (b, 0), (h - b, 0), (h, b)):
            rows.append([(x + sx * (w / 2 - cut), y + sy * (d / 2 - cut), z + up) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
        self.grid(rows, mat, False, True, at=at)
        n = len(self.v)
        self.f += [(n - 13, n - 14, n - 15, n - 16), (n - 4, n - 3, n - 2, n - 1)]
        self.m += [mat] * 2
        self.s += [False] * 2

    def tube(self, pts, r, mat, n=8):
        """A rope or rail along points."""
        rows = []
        for i, p in enumerate(pts):
            a, b = Vector(pts[max(0, i - 1)]), Vector(pts[min(len(pts) - 1, i + 1)])
            t = (b - a).normalized()
            u = t.cross(Vector((0, 0, 1)) if abs(t.z) < .9 else Vector((1, 0, 0))).normalized()
            w = t.cross(u)
            q = r(i / (len(pts) - 1)) if callable(r) else r
            rows.append([tuple(Vector(p) + (u * math.cos(TAU * k / n) + w * math.sin(TAU * k / n)) * q) for k in range(n)])
        self.grid(rows, mat, True, True, both=False)

    def ball(self, x, y, z, r, mat, n=10):
        self.turned(x, y, [(r * math.sin(math.pi * k / 6 + .001), z - r * math.cos(math.pi * k / 6)) for k in range(7)], mat, n)

    def finial(self, x, y, z, k=1.0, mat="gold"):
        """Kalasha: the pot and bud on top of a roof."""
        self.turned(x, y, [(r * k, z + h * k) for r, h in ((.16, 0), (.2, .04), (.1, .1), (.2, .2), (.24, .3), (.18, .4), (.07, .46), (.12, .52), (.06, .58), (.05, .66), (.004, .86))], mat, 14)


def petals(p, x, y, z, r, n, tall, out, mat, turn=0.0):
    """A ring of lotus petals."""
    for i in range(n):
        a = TAU * i / n + turn
        wide = TAU * r / n * .62
        rows = []
        for k in range(6):
            t = k / 5
            w = wide * math.sin(math.pi * (.22 + .78 * t)) ** .8 if k < 5 else .004
            d = r + out * math.sin(t * 1.9)
            rows.append([(x + math.cos(a) * d - math.sin(a) * w * s - math.cos(a) * w * .25 * abs(s), y + math.sin(a) * d + math.cos(a) * w * s - math.sin(a) * w * .25 * abs(s), z + tall * t) for s in (-1, -.5, 0, .5, 1)])
        p.grid(rows, mat, both=True)


def fringe(p, ring, drop, mat="gold", bead=.018):
    """Little pendants under an edge."""
    for q in ring:
        p.turned(q[0], q[1], [(bead * .3, q[2] - drop), (bead, q[2] - drop * .75), (bead * .5, q[2] - drop * .4), (bead * .3, q[2])], mat, 6)


# ---------------------------------------------------------------- the elephant's trappings
def elephant(root):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=root + "/slice/assets/creatures/war_elephant.glb")
    for a in bpy.data.actions:
        if a.name.startswith("idle"):
            for o in bpy.data.objects:
                if o.type == "ARMATURE":
                    o.animation_data_create().action = a
                    if hasattr(o.animation_data, "action_slot") and a.slots:
                        o.animation_data.action_slot = a.slots[0]
    bpy.context.scene.frame_set(0)
    dg = bpy.context.evaluated_depsgraph_get()
    vs, fs = [], []
    for o in bpy.data.objects:
        if o.type != "MESH" or not o.vertex_groups:
            continue
        e = o.evaluated_get(dg)
        me = e.to_mesh()
        n = len(vs)
        vs += [e.matrix_world @ v.co for v in me.vertices]
        fs += [tuple(i + n for i in f.vertices) for f in me.polygons]
    return BVHTree.FromPolygons(vs, fs), vs


def drape(p, tree, y0, y1, reach, z_mid, mat, edge, off=.1, x_mid=0.0, rows=22, cols=36, tails=None):
    """A cloth over the back between y0 and y1, hanging down each side by an angle."""
    def at(u, v, o=off):
        y = y0 + (y1 - y0) * u
        a = (v - .5) * 2 * (reach if tails is None else reach * tails(u))
        d = Vector((math.sin(a), 0, math.cos(a)))
        hit = tree.ray_cast(Vector((x_mid, y, z_mid)) + d * 4, -d, 4)
        q = hit[0] if hit[0] else Vector((x_mid, y, z_mid)) + d * .5
        return q + d * (o + .012 * math.sin(u * 40) * abs(v - .5) * 2)
    g = [[at(r / rows, c / cols) for c in range(cols + 1)] for r in range(rows + 1)]
    for _ in range(2):  # it hangs from the high places and does not follow every fold
        g = [[(g[max(0, r - 1)][c] + g[min(rows, r + 1)][c] + g[r][max(0, c - 1)] + g[r][min(cols, c + 1)] + g[r][c] * 2) / 6 if 0 < r < rows and 0 < c < cols else g[r][c] for c in range(cols + 1)] for r in range(rows + 1)]
    n = len(p.f)
    p.grid(g, mat, both=True)
    for k in range(n, len(p.f)):  # a gold border, and gold flowers in the field
        i = (k - n) % (rows * cols)
        r, c = divmod(i, cols)
        e = min(r, rows - 1 - r, c, cols - 1 - c)
        if e == 0 or e == 2 or (e > 4 and r % 5 == 2 and c % 5 == 2):
            p.m[k] = edge
    low = [g[r][c] for c in (0, cols) for r in range(0, rows + 1)]
    fringe(p, [tuple(q) for q in low], .1, edge, .03)
    return g


def howdah(p, root):
    tree, vs = elephant(root)
    y0, y1 = -.3, 1.2
    drape(p, tree, y0, y1, 1.75, 2.1, "red", "gold")
    top = max(tree.ray_cast(Vector((x, y, 6)), Vector((0, 0, -1)), 6)[0].z for x in (-.2, 0, .2) for y in (-.2, .1, .45, .8, 1.1))
    z, cy = top + .1, .45
    # cushion, frame, seat
    p.box(0, cy, z - .16, 1.0, 1.3, .16, "blue")
    p.box(0, cy, z, 1.24, 1.5, .1, "wood")
    for k in range(3):
        p.box(0, cy, z + .1 + k * .012, 1.3 - k * .06, 1.56 - k * .06, .012, "gold")
    p.box(0, cy, z + .13, 1.02, 1.26, .12, "red")
    lo, hi = z + .13, z + .55
    cs = [(sx * .58, cy + sy * .71) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    for i, (x, y) in enumerate(cs):  # posts, rails and spindles; the front half is open
        p.turned(x, y, [(.045, lo - .03), (.05, lo + .06), (.026, lo + .1), (.03, lo + .3), (.044, lo + .36), (.024, lo + .42), (.022, lo + 1.28), (.045, lo + 1.33), (.02, lo + 1.38)], "gold", 10)
        a, b = Vector((x, y, hi)), Vector((*cs[(i + 1) % 4], hi))
        if i == 0:
            continue
        p.tube([a, b], .024, "gold")
        for k in range(1, 9):
            q = a.lerp(b, k / 9)
            p.turned(q.x, q.y, [(.012, lo), (.02, lo + .12), (.01, lo + .2), (.016, hi)], "old_gold", 6)
    # canopy: a curved roof of red cloth with a gold edge
    c0 = lo + 1.36
    rows = []
    for k in range(9):
        t = k / 8
        w, d, h = .78 * math.cos(t * math.pi / 2) ** .75 + .02, .92 * math.cos(t * math.pi / 2) ** .75 + .02, .46 * math.sin(t * math.pi / 2)
        rows.append([(w * math.copysign(abs(math.cos(a)) ** .55, math.cos(a)), cy + d * math.copysign(abs(math.sin(a)) ** .55, math.sin(a)), c0 + h) for a in (TAU * (i + .5) / 28 for i in range(28))])
    n = len(p.f)
    p.grid(rows, "red", True, True, both=True)
    for k in range(n, len(p.f)):
        if ((k - n) % 28) % 7 == 3 or ((k - n) // 28) % 8 == 0:
            p.m[k] = "gold"
    fringe(p, rows[0], .13, "gold", .028)
    p.finial(0, cy, c0 + .44, .5)
    # girths that hold it, round the belly
    for y in (cy - .5, cy + .5):
        belly = min(q.z for q in (tree.ray_cast(Vector((x, y, 0)), Vector((0, 0, 1)), 4)[0] for x in (-.05, 0, .05)) if q) - .04
        side = {}
        for s in (-1, 1):
            side[s] = [tuple(h + d * .07) for d, h in ((d, tree.ray_cast(Vector((0, y, 2.0)) + d * 4, -d, 4)[0]) for d in (Vector((s * math.sin(a), 0, math.cos(a))) for a in (.12 * k for k in range(15)))) if h]
        l, r = side[-1][-1], side[1][-1]  # below the ribs the legs are in the way: a plain curve to the belly
        under = [(l[0] * math.cos(a), y, l[2] - (l[2] - belly) * math.sin(a)) if a < math.pi / 2 else (-r[0] * math.cos(a), y, r[2] - (r[2] - belly) * math.sin(a)) for a in (math.pi * k / 12 for k in range(1, 12))]
        p.tube(side[-1] + under + side[1][::-1], .035, "old_gold", 6)


def elephant_brow(p, root):
    """The gold cloth on its forehead, as elephants wear it at temple feasts."""
    tree, vs = elephant(root)
    head = [v for v in vs if v.y < -1.1 and abs(v.x) < .3]
    top = max(head, key=lambda v: v.z)
    z1, z0 = top.z - .06, top.z - 1.15
    rows, cols, g = 18, 14, []
    for r in range(rows + 1):
        t = r / rows
        wide = .40 * (1 - t) ** .55 + .1 * (1 - t) + .05
        line = []
        for c in range(cols + 1):
            x = (c / cols - .5) * 2 * wide
            z = z1 - (z1 - z0) * t - .05 * (1 - (x / wide) ** 2)
            hit = tree.ray_cast(Vector((x, -6, z)), Vector((0, 1, 0)), 8)[0]
            line.append(hit + Vector((0, -.035, 0)) if hit else Vector((x, top.y, z)))
        g.append(line)
    for _ in range(3):
        g = [[(g[max(0, r - 1)][c] + g[min(rows, r + 1)][c] + g[r][max(0, c - 1)] + g[r][min(cols, c + 1)]) / 4 if 0 < r < rows and 0 < c < cols else g[r][c] for c in range(cols + 1)] for r in range(rows + 1)]
    g = [[q + Vector((0, -.015, 0)) for q in r] for r in g]
    n = len(p.f)
    p.grid(g, "gold", both=True)
    for k in range(n, len(p.f)):
        r, c = divmod((k - n) % (rows * cols), cols)
        if c in (0, cols - 1) or r in (0, rows - 1):
            p.m[k] = "red"
    for r in range(2, rows - 1, 2):  # rows of bosses, a gem down the middle
        for c in range(2, cols - 1, 2):
            q = g[r][c]
            p.ball(q.x, q.y - .01, q.z, .034 if c == cols // 2 else .024, "gem" if c == cols // 2 and r % 4 == 2 else "old_gold", 8)
    fringe(p, [tuple(g[r][c]) for r in range(0, rows + 1, 1) for c in (0, cols)], .07, "gold", .02)


# ---------------------------------------------------------------- Pushpaka
def pushpaka(p, root):
    """Kubera's flying chariot, which Ravana took: a golden ship on a lotus, with
    swans at the bow, a pillared hall with windows, bells and flags."""
    half, keel = 6.4, 26
    deck = 1.9

    def wide(t):  # half width along the ship, t from -1 (bow) to 1 (stern)
        return max(.03, 3.0 * (1 - abs(t) ** 2.6) ** .62)

    def lift(t):
        return 1.5 * abs(t) ** 3.2

    rows = []
    for k in range(keel + 1):
        t = k / keel * 2 - 1
        w, up = wide(t), lift(t)
        ring = []
        for i in range(13):
            a = math.pi * i / 12
            ring.append((-w * math.cos(a) * (1 + .05 * math.sin(a * 2) ** 2), t * half, deck + up - (1.55 - .55 * abs(t) ** 2) * math.sin(a) ** .7 * (w / 3.0) ** .4))
        rows.append(ring)
    n = len(p.f)
    p.grid(rows, "gold", both=True)
    for k in range(n, len(p.f)):
        i = ((k - n) % (keel * 12)) % 12
        if i in (1, 10):
            p.m[k] = "red"
        if i in (3, 8):
            p.m[k] = "old_gold"
    # deck, level where he stands
    d = []
    for k in range(keel + 1):
        t = (k / keel * 2 - 1) * .93
        w = wide(t) * .97
        d.append([(w * s, t * half, deck + .02 + max(0, lift(t) - .35) * .6) for s in (-1, -.5, 0, .5, 1)])
    p.grid(d, "wood", False, both=True)
    for side in (-1, 1):  # gunwale and railing
        line = [(side * wide(k / 40 * 2 - 1), (k / 40 * 2 - 1) * half, deck + lift(k / 40 * 2 - 1) + .03) for k in range(41)]
        p.tube(line, .09, "gold")
        top = [(x, y, z + .55) for x, y, z in line[5:36]]
        p.tube(top, .05, "gold")
        for x, y, z in line[5:36:1]:
            p.turned(x, y, [(.05, z), (.03, z + .1), (.055, z + .28), (.03, z + .45), (.045, z + .55)], "old_gold", 8)
        fringe(p, [(x * 1.02, y, z - .1) for x, y, z in line[3:38]], .3, "gold", .07)  # bells
    # the lotus it floats on
    petals(p, 0, 0, .1, 1.7, 14, .95, 1.5, "pink")
    petals(p, 0, 0, -.12, 1.2, 12, .85, 1.5, "ivory", .2)
    p.turned(0, 0, [(.2, -.45), (.7, -.3), (1.4, .05), (1.8, .5), (1.9, .9)], "old_gold", 28)
    # two swans draw it
    for side in (-1, 1):
        x0, y0, z0 = side * .75, -half - .2, deck + .25
        neck = [(x0, y0 + .9 - .9 * math.sin(t * 2.6) * 1.0 - t * .5, z0 + .5 + 1.9 * t + .15 * math.sin(t * 5)) for t in (k / 14 for k in range(15))]
        p.tube(neck, lambda t: .26 - .15 * t, "ivory", 12)
        hx, hy, hz = neck[-1]
        p.turned(0, 0, [(.02, -.24), (.13, -.12), (.17, .02), (.13, .16), (.03, .24)], "ivory", 12, at=Matrix.Translation((hx, hy - .1, hz + .05)) @ Matrix.Rotation(math.pi / 2 + .25, 4, "X"))
        p.turned(0, 0, [(.075, 0), (.05, .16), (.012, .32)], "gold", 8, at=Matrix.Translation((hx, hy - .3, hz + .0)) @ Matrix.Rotation(math.pi / 2 + .35, 4, "X"))
        for e in (-1, 1):
            p.ball(hx + e * .125, hy - .17, hz + .1, .028, "gem", 8)
        p.turned(0, 0, [(.05, -1.2), (.42, -.7), (.56, 0), (.44, .6), (.1, 1.1)], "ivory", 16, at=Matrix.Translation((x0, y0 + .95, z0 + .45)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
        p.turned(hx, hy + .02, [(.09, hz - .42), (.16, hz - .36), (.09, hz - .3)], "gold", 12)
        for w in range(7):  # folded wing: long feathers, one over the other
            a = .5 + w * .1
            rows = []
            for k in range(7):
                t = k / 6
                ww = .17 * math.sin(math.pi * (.15 + .8 * t))
                cx, cy, cz = x0 + side * (.5 + .14 * math.sin(t * 2.4) + w * .012), y0 + .55 + t * (1.5 + w * .08), z0 + .28 + w * .09 + t * (.3 + a * .75)
                rows.append([(cx, cy, cz - ww), (cx + side * .05, cy, cz), (cx, cy, cz + ww)])
            p.grid(rows, "ivory" if w % 3 else "gold", both=True)
    # the hall: twelve pillars, two roofs, corner turrets, a spire
    hy, hw, hl = .9, 1.75, 2.3
    p.box(0, hy, deck, hw * 2 + .5, hl * 2 + .5, .22, "old_gold")
    p.box(0, hy, deck + .22, hw * 2 + .2, hl * 2 + .2, .06, "red")
    z = deck + .28
    spots = [(sx * hw, hy + sy * hl / 1.0) for sx in (-1, 1) for sy in (-1, -.36, .36, 1)] + [(sx * hw * .4, hy + sy * hl) for sx in (-1, 1) for sy in (-1, 1)]
    for x, y in spots:
        p.turned(x, y, [(.17, z), (.18, z + .1), (.11, z + .18), (.13, z + .5), (.1, z + .9), (.095, z + 1.7), (.15, z + 1.8), (.1, z + 1.88), (.2, z + 2.05), (.2, z + 2.12)], "gold", 14)
        p.turned(x, y, [(.135, z + .62), (.15, z + .68), (.135, z + .74)], "gem", 14)
    r0 = z + 2.12

    def roof(w, d, base, high, mat, over):
        p.box(0, hy, base, w * 2 + .1, d * 2 + .1, .16, "gold")
        rows = []
        for k in range(8):
            t = k / 7
            s = 1 + over * (1 - t) - .42 * t ** 1.3
            rows.append([(q * w * s, hy + r * d * s, base + .12 + high * (t ** 1.5) - .1 * (1 - t) ** 3) for q, r in ((-1, -1), (-.5, -1), (0, -1), (.5, -1), (1, -1), (1, -.5), (1, 0), (1, .5), (1, 1), (.5, 1), (0, 1), (-.5, 1), (-1, 1), (-1, .5), (-1, 0), (-1, -.5))])
        n = len(p.f)
        p.grid(rows, mat, False, True, both=True)
        for k in range(n, len(p.f)):
            if ((k - n) // 16) % 7 in (0, 3, 6):
                p.m[k] = "gold"
        ring = [Vector(rows[0][i]).lerp(Vector(rows[0][(i + 1) % 16]), f) for i in range(16) for f in (0, .5)]
        fringe(p, ring, .2, "gold", .045)
        return base + .12 + high
    a = roof(hw, hl, r0, .75, "red", .3)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * hw * .92, hy + sy * hl * .92
            p.turned(x, y, [(.3, r0 + .2), (.3, r0 + .5), (.42, r0 + .56), (.44, r0 + .75), (.3, r0 + 1.0), (.1, r0 + 1.15)], "gold", 20, ribs=10, deep=.1)
            p.finial(x, y, r0 + 1.1, .7)
    for x, y in [(sx * hw * .5, hy + sy * hl * .5) for sx in (-1, 1) for sy in (-1, 0, 1)]:
        p.turned(x, y, [(.1, a - .1), (.07, a + .3), (.08, a + .8), (.14, a + .9)], "gold", 12)
    b = roof(hw * .62, hl * .62, a + .85, .55, "blue", .34)
    p.turned(0, hy, [(.95, b - .15), (1.0, b + .1), (1.15, b + .2), (1.2, b + .55), (1.0, b + 1.0), (.55, b + 1.35), (.2, b + 1.55)], "gold", 40, ribs=16, deep=.09)
    petals(p, 0, hy, b + .02, .98, 14, .4, .35, "old_gold")
    p.finial(0, hy, b + 1.45, 1.5)
    # throne inside, and flags at the stern
    p.box(0, hy + 1.1, z, 1.3, .9, .45, "gold")
    p.box(0, hy + 1.1, z + .45, 1.2, .8, .14, "red")
    petals(p, 0, hy + 1.25, z + .5, .3, 9, 1.0, .35, "gold")
    for side in (-1, 1):
        x, y = side * 1.45, half * .8
        p.tube([(x, y, deck + .5), (x, y, deck + 4.6)], .045, "gold")
        p.finial(x, y, deck + 4.6, .4)
        rows = [[(x + side * .04 * math.sin(u * 7), y + .05 + u * 1.7, deck + 4.5 - v * .85 * (1 - u * .8) - u * .35) for v in (0, .33, .66, 1)] for u in (k / 10 for k in range(11))]
        p.grid(rows, "red", both=True)


# ---------------------------------------------------------------- the conch and the umbrella
def conch(p, root):
    """A sacred chank, mouth to the front, its tip and lip bound in gold."""
    turns, n, rows = 5.2, 26, []
    steps = 130
    for k in range(steps + 1):
        t = k / steps
        a = t * turns * TAU
        g = math.exp(3.3 * (t - 1))  # everything grows alike
        r, cx = .060 * g, .040 * g
        z = .27 - .17 * g
        tall = 1.45
        ring = []
        for i in range(n):
            b = TAU * i / n
            q = r * (1 + .10 * max(0, math.sin(b)) ** 6 * math.sin(a * 3.5) ** 2)
            o = cx + q * math.cos(b)
            low = r * math.sin(b) * tall
            if math.sin(b) < 0:  # drawn out below into the canal
                low *= 1 + .9 * g ** 3
                o *= 1 - .45 * (-math.sin(b)) ** 2 * g ** 2
            ring.append((o * math.cos(a), o * math.sin(a), z + low))
        rows.append(ring)
    p.grid([r[::-1] for r in rows], "shell", close=True)
    inner = [[tuple(Vector(q).lerp(sum((Vector(x) for x in rows[-1]), Vector()) / n, s) + Vector((math.sin(turns * TAU), -math.cos(turns * TAU), 0)) * d) for q in rows[-1]] for s, d in ((0, 0), (.12, .004), (.25, .012), (.55, .04), (.9, .06))]
    p.grid(inner, "pink", close=True, both=True)
    m = max(range(len(p.v)), key=lambda i: p.v[i].z)
    tip = p.v[m]
    p.turned(tip.x, tip.y, [(.013, tip.z - .026), (.014, tip.z - .016), (.009, tip.z - .002), (.011, tip.z + .004), (.006, tip.z + .012), (.008, tip.z + .02)], "gold", 16)
    low = min((Vector(q) for q in rows[-1]), key=lambda q: q.z)
    p.turned(low.x * .9, low.y * .9, [(.006, low.z - .012), (.02, low.z), (.026, low.z + .03), (.028, low.z + .04)], "gold", 14)


def royal_umbrella(p, root):
    """Shveta chhatra: the white umbrella held over a king."""
    n, ribs = 64, 16
    rows = []
    for k in range(12):
        t = k / 11
        r = 1.05 * math.sin((1 - t) * math.pi / 2) ** .9
        z = 2.45 + .52 * math.sin(t * math.pi / 2)
        rows.append([(r * (1 - .035 * abs(math.sin(ribs * a / 2))) * math.cos(a), r * (1 - .035 * abs(math.sin(ribs * a / 2))) * math.sin(a), z - .05 * abs(math.sin(ribs * a / 2)) * (1 - t)) for a in (TAU * i / n for i in range(n))])
    f = len(p.f)
    p.grid(rows, "white", close=True, both=True)
    for k in range(f, len(p.f)):
        if ((k - f) // n) % 11 in (0, 5):
            p.m[k] = "gold"
    skirt = [[(x * s, y * s, z - d - (.03 * abs(math.sin(ribs * TAU * i / n / 2)) if d > .15 else 0)) for i, (x, y, z) in enumerate(rows[0])] for s, d in ((1, 0), (1.01, .1), (1.0, .2))]
    f = len(p.f)
    p.grid(skirt, "white", close=True, both=True)
    for k in range(f, len(p.f)):
        if ((k - f) // n) % 2 == 1:
            p.m[k] = "red"
    fringe(p, skirt[-1][::2], .1, "gold", .022)
    for i in range(ribs):
        a = TAU * i / ribs
        p.tube([(.03 * math.cos(a), .03 * math.sin(a), 2.1), (.55 * math.cos(a), .55 * math.sin(a), 2.74), (1.0 * math.cos(a), 1.0 * math.sin(a), 2.47)], .009, "old_gold", 5)
    p.tube([(0, 0, 0), (0, 0, 2.98)], .024, "gold", 12)
    for z in (.02, .5, .56, 1.1, 1.16, 1.75, 2.08):
        p.turned(0, 0, [(.026, z), (.045, z + .025), (.026, z + .05)], "old_gold" if z != 1.1 else "gem", 14)
    p.finial(0, 0, 2.94, .42)


PIECES = {"howdah": howdah, "elephant_brow": elephant_brow, "pushpaka": pushpaka, "conch": conch, "royal_umbrella": royal_umbrella}


def finish(name, p, root):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in p.v], [], p.f)
    used = sorted(set(p.m))
    for k in used:
        c, metal, rough = MATS[k]
        m = bpy.data.materials.new(k)
        m.use_nodes = True
        m.use_backface_culling = True
        b = m.node_tree.nodes["Principled BSDF"]
        b.inputs["Base Color"].default_value = (*c, 1)
        b.inputs["Metallic"].default_value = metal
        b.inputs["Roughness"].default_value = rough
        me.materials.append(m)
    me.polygons.foreach_set("material_index", [used.index(k) for k in p.m])
    me.polygons.foreach_set("use_smooth", p.s)
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    bpy.ops.export_scene.gltf(filepath="%s/slice/assets/things/%s.glb" % (root, name), export_format="GLB", export_animations=False)
    size = [max(v[k] for v in p.v) - min(v[k] for v in p.v) for k in range(3)]
    print("OK", name, sum(len(f) - 2 for f in p.f), "triangles", [round(s, 2) for s in size])


if __name__ == "__main__":
    args = sys.argv[1:]
    for nm in args[1:] or PIECES:
        one = Piece()
        PIECES[nm](one, args[0])
        finish(nm, one, args[0])
