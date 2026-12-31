"""The men who hunt and burn for pay in chapters 1 to 4: human bodies made from bodies we have.
Takes slice/characters/r_*.glb, gives them human skin and eyes, takes tusks, horns, skulls, gold and plumes
away, dresses them in leather, hide, rope and nets. Joints stay, so every movement of the old body fits.
    pip install bpy ; python3 tools/outlaws/build.py [name ...] [out=<folder>]
Then `godot --headless --import`. Who wears which body: slice/outlaws.gd.
"""
import bpy, bmesh, sys, os, math, random, collections, json
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "slice", "characters")
LEATHER, DARK_LEATHER, IRON, DARK_IRON, ROPE, HAIR = "4a2f1c", "2e1f15", "54524f", "33322f", "85683f", "171417"
CLAY, EYE, FUR, FUR2, GREYFUR = "7a4a30", "8c8071", "3b2a1d", "523c28", "4a4540"

# colours: {colour in the old body: new colour}; metal: which of the new ones shine
MEN = {
    "o_axeman": {"of": "r_warrior", "skin": "6e4630", "colours": {"4c4a4a": "44301f", "6a6a6e": "5b4229", "201e29": DARK_LEATHER, "58256c": "4b4631", "cdab53": "5d563c", "9b620d": "38341f", "a90d3e": "6b3a22", "8f622d": "4a2a1a", "c99a0d": "6a4a22"},
                 "off": ["plume", "spike"], "helm": "6b3a22"},
    "o_shield": {"of": "r_warrior", "skin": "7d5238", "colours": {"4c4a4a": "33302b", "6a6a6e": "4b4238", "201e29": "2a241e", "58256c": "3c4146", "cdab53": "4a4c4a", "9b620d": "2c2e30", "a90d3e": "4d4636", "8f622d": "33261a", "c99a0d": "5a4a30"}, "off": ["plume", "spike", "helm"]},
    "o_trapper": {"of": "r_scout", "skin": "80553a", "colours": {"9e6d2e": "57492f", "a90d3e": "3f4630", "ca9b0d": "57492f", "cdab53": "4a3d28", "9b620d": "382d1c", "c70d0d": "3f4630"}, "off": ["plume"]},
    "o_knife": {"of": "r_scout", "skin": "5a3826", "colours": {"9e6d2e": "2f3136", "a90d3e": "4a2320", "ca9b0d": "2f3136", "cdab53": "26272b", "9b620d": "1d1e21", "c70d0d": "4a2320", "64311d": "33251c", "885133": "42301f", "8f622d": DARK_LEATHER, "bf8656": "42301f"}, "off": ["plume", "teeth"]},
    "o_hunter": {"of": "r_archer", "skin": "74492f", "colours": {"201e29": "4d432e", "a90d3e": "4a4d30", "cdab53": LEATHER, "9b620d": DARK_LEATHER, "c99a0d": "5b4229", "0d576c": LEATHER, "403b3c": DARK_LEATHER}, "off": ["plume", "neck_gold", "topknot"]},
    "o_brute": {"of": "r_brute", "skin": "7b5036", "colours": {"2c2833": "40372a", "a90d3e": "3d3a36", "cdab53": "4a3d28", "9b620d": "382d1c", "bf8656": LEATHER, "8f622d": DARK_LEATHER}, "off": ["skulls", "studs", "spike"]},
    "o_leader": {"of": "r_general", "skin": "80533a", "colours": {"9b620d": "3b2718", "cdab53": "4e3421", "c99a0d": "5b4229", "aa740e": "46301e", "0d632f": "39404a", "a90d3e": "5a4a30", "bcb29d": "4a3c26", "8f622d": DARK_LEATHER, "bf8656": LEATHER, "0d7952": "4e3421", "8c8885": HAIR}, "off": ["neck_gold", "helm_top"], "helm": "6b2f20"},
    "o_karkasha": {"of": "r_vikarala", "skin": "7d4f36", "colours": {"0d632f": "33302a", "cdab53": LEATHER, "9b620d": DARK_LEATHER, "c99a0d": "5b4229", "a90d3e": "571f18", "8f622d": "4a3524", "bf8656": "5a4128"}, "off": ["horns", "skulls", "studs", "crest", "neck_gold"]},
    "o_feller": {"of": "r_vikata", "skin": "764a31", "colours": {"6a1121": "4a4a33", "cdab53": "3d3d2a", "9b620d": "32321f", "bf8656": LEATHER, "8f622d": DARK_LEATHER, "cc4c0d": "5d5636", "c99a0d": "5b4229", "6a6a6e": "5a4128", "201e29": DARK_LEATHER, "2c2b2e": "3a2a1c", "4c4a4a": "44301f"}, "off": ["horns", "skulls", "studs", "plume", "lava", "helm"]},
}


def rgb(h): return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]


class Man:
    def __init__(s, name):
        s.name, s.d = name, MEN[name]
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, s.d["of"] + ".glb"))
        for o in list(bpy.data.objects):
            if o.name.startswith("Icosphere"): bpy.data.objects.remove(o)
        s.o = bpy.data.objects[s.d["of"]]
        s.arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
        s.img = [i for i in bpy.data.images if i.name.endswith("_colour")][0]
        s.rough = [i for i in bpy.data.images if i.name.endswith("_metal_rough")][0]
        s.W = s.img.size[0]
        s.px = np.array(s.img.pixels, dtype=np.float32).reshape(s.W, s.W, 4)
        s.mr = np.array(s.rough.pixels, dtype=np.float32).reshape(s.W, s.W, 4)
        s.rng = random.Random(name)
        me = s.o.data
        s.hex = lambda c: "%02x%02x%02x" % tuple(int(round(x * 255)) for x in s.px[c[1], c[0]][:3])
        uv = me.uv_layers[0].data
        s.cell = [(int(uv[p.loop_start].uv[0] * s.W), int(uv[p.loop_start].uv[1] * s.W)) for p in me.polygons]
        s.used = set((a // 2, b // 2) for a, b in s.cell)
        s.free = [(a, b) for b in range(7, -1, -1) for a in range(8) if (a, b) not in s.used]
        s.cells = {}
        s.parts_()
        s.top = max(v.co.z for v in me.vertices)
        s.gear_v, s.gear_f, s.gear_bone = [], [], []

    # ------------------------------------------------ the old body, piece by piece
    def parts_(s):
        me = s.o.data
        gn = [g.name.replace("DEF-", "") for g in s.o.vertex_groups]
        key, par = {}, list(range(len(me.vertices)))
        rep = [key.setdefault(tuple(round(c * 2e4) for c in v.co), v.index) for v in me.vertices]
        def f(x):
            while par[x] != x:
                par[x] = par[par[x]]; x = par[x]
            return x
        for p in me.polygons:
            vs = [f(rep[v]) for v in p.vertices]
            for v in vs[1:]: par[f(v)] = f(vs[0])
        parts = {}
        for p in me.polygons:
            q = parts.setdefault(f(rep[p.vertices[0]]), {"f": [], "c": collections.Counter(), "b": collections.Counter(), "lo": Vector((9, 9, 9)), "hi": Vector((-9, -9, -9))})
            q["f"].append(p.index); q["c"][s.hex(s.cell[p.index])] += 1
            for vi in p.vertices:
                v = me.vertices[vi]
                if v.groups: q["b"][gn[max(v.groups, key=lambda g: g.weight).group]] += 1
                for a in range(3):
                    q["lo"][a] = min(q["lo"][a], v.co[a]); q["hi"][a] = max(q["hi"][a], v.co[a])
        s.parts = list(parts.values())
        for q in s.parts:
            q["n"], q["col"], q["bone"] = len(q["f"]), q["c"].most_common(1)[0][0], q["b"].most_common(1)[0][0]
        body = max(s.parts, key=lambda q: q["n"] if q["bone"] == "hips" else 0)
        s.skin_was = body["col"]
        s.head = max((q for q in s.parts if q["bone"] == "head"), key=lambda q: q["n"])
        s.eye_z = [q for q in s.parts if q["bone"] == "head" and q["n"] == 56 and s.skin_was in q["c"]][0]["hi"].z

    def cell_of(s, colour, metal=0.0, rough=0.85):
        k = (colour, metal)
        if k not in s.cells:
            a, b = s.free.pop(0)
            s.px[2 * b:2 * b + 2, 2 * a:2 * a + 2, :3] = rgb(colour)
            s.mr[2 * b:2 * b + 2, 2 * a:2 * a + 2, :3] = (0, rough, metal)
            s.cells[k] = ((2 * a + 1) / s.W, (2 * b + 1) / s.W)
        return s.cells[k]

    def recolour(s):
        me = s.o.data
        swap = {s.skin_was: s.d["skin"], "a46915": EYE, "8e2613": EYE, **s.d["colours"]}
        nail = "%02x%02x%02x" % tuple(int(round(x * 255 * 0.8)) for x in rgb(s.d["skin"]))
        s.gone = set()
        uv = me.uv_layers[0].data
        eye, off = s.eye_z, s.d["off"]
        def paint(q, colour, metal=0.0, only=None):
            u = s.cell_of(colour, metal)
            for i in q["f"]:
                if only and s.hex(s.cell[i]) != only: continue
                for l in me.polygons[i].loop_indices: uv[l].uv = u
        for q in s.parts:
            head, bone = q["bone"] == "head", q["col"] == "b3a992"
            lit = lambda c: rgb(c)[0] > 0.8 and rgb(c)[2] < 0.35
            cut = head and bone and q["n"] == 24 and q["hi"].z < eye  # tusks
            cut |= "horns" in off and head and bone and q["hi"].z > eye + 0.05 and q["n"] >= 40
            cut |= "skulls" in off and q["bone"] == "spine.003" and (bone or q["n"] <= 24)
            cut |= "teeth" in off and q["bone"] == "spine.003" and bone
            cut |= "studs" in off and head and bone and q["n"] <= 24
            cut |= "plume" in off and head and q["lo"].z > eye + 0.02 and q["n"] <= 48 and q["col"] not in (HAIR, "292425", s.skin_was, "a46915") and not bone
            cut |= "spike" in off and head and q["lo"].z > s.head["hi"].z - 0.03 and q["n"] in (42, 64)
            cut |= "neck_gold" in off and q["bone"] in ("spine.003", "neck") and q["col"] in ("c99a0d", "cdab53", "9b620d", "a90d3e") and q["n"] < 900
            cut |= "neck_gold" in off and q["bone"] == "spine.003" and q["col"] == "c99a0d"
            cut |= "helm_top" in off and head and q["lo"].z > eye + 0.02 and q["n"] <= 84 and q["col"] in ("c99a0d", "a90d3e", "0d7952", "cdab53", "9b620d")
            cut |= "crest" in off and head and (q["n"] == 480 or (q["lo"].z > eye + 0.02 and q["n"] <= 100 and q["col"] not in (HAIR, "292425", s.skin_was, "a46915")))
            cut |= "topknot" in off and head and q["n"] <= 64 and q["hi"].z > s.head["hi"].z + 0.03
            cut |= "lava" in off and lit(q["col"]) and q["bone"] != "head"
            cut |= "helm" in off and head and q["lo"].z > eye + 0.05 and s.skin_was not in q["c"] and q["col"] not in (HAIR, "292425")
            if cut:
                s.gone.update(q["f"]); continue
            if bone and q["n"] == 36 and q["bone"].startswith(("f_", "thumb")):
                paint(q, nail)
            if head and s.d.get("helm") and q["lo"].z > eye + 0.02 and q["n"] >= 300 and s.skin_was not in q["c"] and q["col"] not in (HAIR,):
                paint(q, s.d["helm"])
        done = set()
        for a, b in set(s.cell):  # what is left keeps its place, only the colour changes
            c = s.hex((a, b))
            if c in swap:
                done.add(((a, b), swap[c]))
        for (a, b), c in done:
            a, b = a // 2 * 2, b // 2 * 2
            s.px[b:b + 2, a:a + 2, :3] = rgb(c)
            s.mr[b:b + 2, a:a + 2, 1] = np.maximum(s.mr[b:b + 2, a:a + 2, 1], 0.75)
            s.mr[b:b + 2, a:a + 2, 2] = 0.35 if c in (IRON, DARK_IRON) else 0.0
        # ears: the long points come in to the head
        rep = collections.defaultdict(list)
        for q in s.parts:
            if q["bone"] == "head" and q["col"] == s.skin_was and q["n"] == 16:
                mid = (q["lo"] + q["hi"]) / 2
                near = Vector((math.copysign(min(abs(q["lo"].x), abs(q["hi"].x)), mid.x), mid.y, q["lo"].z + (q["hi"].z - q["lo"].z) * 0.3))
                for vi in {v for i in q["f"] for v in me.polygons[i].vertices}:
                    for co in [me.vertices[vi].co] + [k.data[vi].co for k in me.shape_keys.key_blocks]:
                        co.z = near.z + (co.z - near.z) * 0.5; co.x = near.x + (co.x - near.x) * 0.75
        # a pupil on the bare eye
        for q in s.parts:
            if q["bone"] == "head" and q["n"] == 56 and s.skin_was in q["c"]:
                mid = (q["lo"] + q["hi"]) / 2
                r = (q["hi"].z - q["lo"].z) * 0.36
                fs = [i for i in q["f"] if s.hex(s.cell[i]) != s.d["skin"] and s.cell[i] != s.head_cell()]
                front = min(me.vertices[v].co.y for i in fs for v in me.polygons[i].vertices)
                s.disc(Vector((mid.x - math.copysign(0.05 * r, mid.x), front - 0.0012, mid.z)), r, "2d1b13", "DEF-head")
                s.disc(Vector((mid.x - math.copysign(0.05 * r, mid.x), front - 0.0022, mid.z)), r * 0.45, "0d0a08", "DEF-head")

    def head_cell(s): return s.cell[s.head["f"][0]]

    # ------------------------------------------------ new things: every face with its own colour
    def face(s, pts, colour, bone="", metal=0.0, both=False):
        n = len(s.gear_v)
        s.gear_v += [Vector(p) for p in pts]
        s.gear_bone += [bone] * len(pts)
        s.gear_f.append((list(range(n, n + len(pts))), s.cell_of(colour, metal)))
        if both: s.face(list(reversed(pts)), colour, bone, metal)

    def disc(s, at, r, colour, bone):
        s.face([at + Vector((math.cos(-a * math.tau / 8) * r, 0.25 * abs(math.cos(a * math.tau / 8)) * r, math.sin(-a * math.tau / 8) * r)) for a in range(8)][::-1], colour, bone)

    def rod(s, a, b, r, colour, bone="", sides=4, r2=None):
        a, b = Vector(a), Vector(b); d = (b - a).normalized()
        x = d.orthogonal().normalized(); y = d.cross(x); r2 = r if r2 is None else r2
        ring = lambda p, q: [p + (x * math.cos(i * math.tau / sides) + y * math.sin(i * math.tau / sides)) * q for i in range(sides)]
        A, B = ring(a, r), ring(b, r2)
        for i in range(sides):
            j = (i + 1) % sides
            s.face([A[i], A[j], B[j], B[i]] if r2 > 0 else [A[i], A[j], b], colour, bone)

    def loop(s, mid, R, r, axis, colour, bone, flat=1.0, n=14, back=0.0):
        """a ring of rope"""
        z = Vector(axis).normalized(); x = Vector((0, 0, 1)).cross(z)
        x = x.normalized() if x.length > 0.1 else Vector((1, 0, 0)); y = z.cross(x)
        p = [Vector(mid) + x * math.cos(i * math.tau / n) * R * flat + y * math.sin(i * math.tau / n) * R for i in range(n)]
        for i in range(n): s.rod(p[i], p[(i + 1) % n], r, colour, bone)

    def turned(s, at, outline, colour, bone, sides=8, tilt=None):
        """a pot: outline of (radius, height)"""
        m = tilt or Matrix.Identity(3)
        P = [[Vector(at) + m @ Vector((math.cos(i * math.tau / sides) * r, math.sin(i * math.tau / sides) * r, z)) for i in range(sides)] for r, z in outline]
        for k in range(len(P) - 1):
            for i in range(sides):
                j = (i + 1) % sides
                s.face([P[k][i], P[k][j], P[k + 1][j], P[k + 1][i]], colour, bone)

    def tree(s, want=lambda q: True):
        me = s.o.data; vs = [v.co for v in me.vertices]
        fs = [list(me.polygons[i].vertices) for q in s.parts if want(q) for i in q["f"] if i not in s.gone]
        return BVHTree.FromPolygons(vs, fs)

    def reach(s, t, axis, z, a, far):
        """how far the body goes from its middle in this direction"""
        d = Vector((math.sin(a), -math.cos(a), 0)); o = Vector((axis[0], axis[1], z)) + d * far
        h = t.ray_cast(o, -d, far)
        return far - h[3] if h[0] else None

    def wrap(s, t, axis, rows, colour, gap=0.012, n=16, far=0.4, span=(0, 1), bone="", both=False, wave=0.0, dark=""):
        """cloth or leather laid round the body; rows: heights, or (height, more gap)"""
        P = []
        for k, r in enumerate(rows):
            z, more = r if isinstance(r, tuple) else (r, 0.0)
            row, m = [], n if span == (0, 1) else n + 1
            got = [s.reach(t, axis, z, math.tau * (span[0] + (span[1] - span[0]) * i / n), far) for i in range(m)]
            ok = [g for g in got if g]
            for i, g in enumerate(got):
                a = math.tau * (span[0] + (span[1] - span[0]) * i / n)
                g = (g if g else sum(ok) / max(1, len(ok)) if ok else 0.1) + gap + more + (wave * math.sin(i * 2.4 + k))
                row.append(Vector((axis[0] + math.sin(a) * g, axis[1] - math.cos(a) * g, z + (wave * 1.5 * math.sin(i * 1.7) if k == len(rows) - 1 else 0))))
            P.append(row)
        closed = span == (0, 1)
        for k in range(len(P) - 1):
            for i in range(n):
                j = (i + 1) % n if closed else i + 1
                q = [P[k][i], P[k][j], P[k + 1][j], P[k + 1][i]]
                if rows_down(rows): q = q[::-1]
                s.face(q, dark if dark and (i + k) % 3 == 0 else colour, bone, both=both)

    def fur(s, want, many, long, colours, spread=0.55, wide=0.33):
        """tufts of hide on that part of the body: want(point, normal, part)"""
        me = s.o.data; pick, w = [], []
        for q in s.parts:
            if q["bone"].startswith(("f_", "thumb", "toe", "foot", "cloth", "head")): continue
            for i in q["f"]:
                p = me.polygons[i]
                if i not in s.gone and want(p.center, p.normal, q): pick.append(p); w.append(p.area)
        for p in s.rng.choices(pick, w, k=many):
            c = p.center + p.normal * 0.006; side = Vector((s.rng.uniform(-.3, .3), s.rng.uniform(-.3, .3), -1))
            d = (side + p.normal * spread); d = d.normalized() * long * s.rng.uniform(0.7, 1.25)
            x = d.cross(p.normal)
            x = (x.normalized() if x.length > 1e-4 else d.orthogonal().normalized()) * d.length * wide
            up = p.normal * d.length * 0.28
            col = s.rng.choice(colours)
            a, b, e, k = c - x, c + x, c + d, c + up + d * 0.25
            s.face([a, k, e], col); s.face([k, b, e], col); s.face([a, b, k], col); s.face([a, e, b], col)

    def net(s, at, wide, tall, bone, face=(1, 0, 0), colour=ROPE, r=0.0035, bulge=0.05):
        """a throwing net in folds, hung from the belt, with stones at its hem"""
        f = Vector(face).normalized(); x = Vector((0, 0, 1)).cross(f)
        def P(i, j, n=9, m=7):
            u, v = i / n * 2 - 1, j / m
            w = wide * (0.35 + 0.65 * v ** 0.7)
            return Vector(at) + x * u * w + f * (bulge * math.cos(u * 1.4) * (0.6 + v) + 0.012 * math.sin(i * 2.9)) - Vector((0, 0, tall * v * (1 - 0.18 * u * u)))
        for j in range(7):
            for i in range(9):
                s.rod(P(i, j), P(i + 1, j + 1), r, colour, bone, 3); s.rod(P(i + 1, j), P(i, j + 1), r, colour, bone, 3)
        for i in range(0, 10, 1): s.turned(P(i, 7) - Vector((0, 0, 0.02)), [(0, -.016), (.013, 0), (0, .016)], "5b564e", bone, 5)

    def hood(s, colour, dark, gap=0.02, brow=0.028, drop=0.16, open_=0.17):
        me = s.o.data; h = s.head; t = s.tree(lambda q: q["bone"] in ("head", "neck"))
        ax = (0.0, (h["lo"].y + h["hi"].y) / 2 + 0.012); top = h["hi"].z; low = h["lo"].z; H = top - low
        n = 18; P = []
        rows = [(top + 0.035, 0.0), (top + 0.028, 0.35), (top + 0.005, 0.68), (top - 0.045, 0.95), (s.eye_z + brow, 1.0), (s.eye_z - 0.03, 1.0), (low + 0.28 * H, 0.98), (low + 0.02, 1.0), (low - 0.045, 1.35), (low - drop * 0.75, 1.95)]
        R0 = max(s.reach(t, ax, s.eye_z + brow, a * math.tau / n, 0.4) or 0 for a in range(n) if 4 < a < 14) + gap
        for k, (z, r) in enumerate(rows):
            row = []
            for i in range(n):
                a = i * math.tau / n; fwd = math.cos(a)
                rad = R0 * r * (1.0 + 0.10 * max(0, fwd) * (k < 8) + 0.06 * max(0, -fwd))
                g = s.reach(s.whole, ax, z, a, 0.7) if k >= 8 else None
                if g: rad = max(rad * 0.8, min(g + 0.018, rad * 1.5))
                row.append(Vector((ax[0] + math.sin(a) * rad * 0.93, ax[1] - math.cos(a) * rad, z - (0.02 if k == 9 and i % 2 else 0) + (0.03 * max(0, -fwd) if k in (1, 2) else 0))))
            P.append(row)
        for k in range(len(rows) - 1):
            for i in range(n):
                j = (i + 1) % n; mid = ((i + 0.5) / n + 0.5) % 1 - 0.5
                if 4 <= k <= 6 and abs(mid) < open_: continue
                b = "DEF-head" if k < 7 else ""
                s.face([P[k + 1][i], P[k + 1][j], P[k][j], P[k][i]], dark if (i * 7 + k * 3) % 5 == 0 else colour, b, both=True)

    # ------------------------------------------------ and out
    def finish(s, out):
        me = s.o.data
        bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table()
        bmesh.ops.delete(bm, geom=[bm.faces[i] for i in s.gone], context="FACES")
        bm.to_mesh(me); bm.free()
        # weights of what it lies on
        kd = KDTree(len(me.vertices))
        for v in me.vertices: kd.insert(v.co, v.index)
        kd.balance()
        g = bpy.data.meshes.new("gear"); g.from_pydata(s.gear_v, [], [f for f, _ in s.gear_f]); g.uv_layers.new(name=me.uv_layers[0].name)
        for p, (_, u) in zip(g.polygons, s.gear_f):
            for l in p.loop_indices: g.uv_layers[0].data[l].uv = u
            p.use_smooth = False
        go = bpy.data.objects.new("gear", g); bpy.context.scene.collection.objects.link(go)
        names = [x.name for x in s.o.vertex_groups]
        for n in names: go.vertex_groups.new(name=n)
        for i, v in enumerate(s.gear_v):
            if s.gear_bone[i]: go.vertex_groups[s.gear_bone[i]].add([i], 1.0, "REPLACE"); continue
            for gr in me.vertices[kd.find(v)[1]].groups:
                n = names[gr.group]
                if gr.weight > 0.01: go.vertex_groups[n].add([i], gr.weight, "REPLACE")
        g.materials.append(me.materials[0])
        go.matrix_world = s.o.matrix_world
        bpy.ops.object.select_all(action="DESELECT")
        go.select_set(True); s.o.select_set(True); bpy.context.view_layer.objects.active = s.o
        bpy.ops.object.join()
        for i, a in ((s.img, s.px), (s.rough, s.mr)):
            i.pixels = a.ravel().tolist(); i.update(); i.pack()
            i.name = i.name.replace(s.d["of"], s.name)
        me.materials[0].name = s.name; s.o.name = s.name; me.name = s.name
        os.makedirs(out, exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=os.path.join(out, s.name + ".glb"), export_format="GLB", export_animations=False, export_skins=True, export_morph=True, export_morph_normal=False, export_yup=True)
        print(s.name, sum(len(p.vertices) - 2 for p in me.polygons), "triangles, free colours", len(s.free))


def rows_down(rows):
    z = [r[0] if isinstance(r, tuple) else r for r in rows]
    return z[-1] > z[0]


# ---------------------------------------------------- what each of them wears
def belt(m):
    q = max((q for q in m.parts if q["bone"] == "hips" and q["n"] in (480, 960)), key=lambda q: q["n"])
    return q["lo"], q["hi"]


def dress(m):
    me, n, u = m.o.data, m.name, m.head["hi"].z / 1.75
    lo, hi = belt(m); neck = m.head["lo"].z; wz = (lo.z + hi.z) / 2; my = (lo.y + hi.y) / 2
    side = lambda s_, dz=0.0, out=0.02: Vector((s_ * (hi.x + out * u), my, lo.z + dz * u))
    ax = (0.0, my)
    if n == "o_axeman":
        m.fur(lambda p, nn, q: p.z > neck - 0.16 * u and abs(p.x) < 0.30 * u and q["bone"].startswith("spine"), 170, 0.085 * u, [FUR, FUR2, "2d2017"])
        for k in range(3): m.loop(side(-1, -0.05 - 0.012 * k, 0.018 + 0.012 * k), 0.085 * u, 0.0075 * u, (1, 0.2, 0.15 * k), ROPE, "DEF-hips", 0.8)
        z = m.head["hi"].z + 0.02 * u
        for sx in (-1, 1): m.rod((0.015 * sx, m.head["hi"].y + 0.03 * u, m.eye_z + 0.05 * u), (0.05 * sx * u, m.head["hi"].y + 0.075 * u, neck - 0.02 * u), 0.022 * u, "5a3020", "DEF-head", 4, 0.03 * u)
    elif n == "o_shield":
        for k in range(2): m.loop(side(1, -0.05, 0.02 + 0.014 * k), 0.08 * u, 0.0075 * u, (1, 0.2, 0.15 * k), ROPE, "DEF-hips", 0.8)
        m.fur(lambda p, nn, q: "forearm" in q["bone"], 90, 0.05 * u, [FUR2, "5e4a33"], 0.25)
    elif n == "o_trapper":
        m.net(side(-1, 0.03, 0.03), 0.12 * u, 0.42 * u, "DEF-hips", (-1, -0.25, 0))
        for k in range(2): m.loop(side(1, -0.04, 0.02 + 0.015 * k), 0.07 * u, 0.007 * u, (1, 0.1, 0.1 * k), ROPE, "DEF-hips", 0.8)
        t = m.tree(lambda q: q["bone"] in ("head", "neck") and q["col"] != "c70d0d")
        hx = (0.0, (m.head["lo"].y + m.head["hi"].y) / 2 + 0.01)
        m.wrap(t, hx, [(m.eye_z + 0.035 * u, 0.006), (m.eye_z + 0.075 * u, 0.012), (m.head["hi"].z - 0.01, 0.010), (m.head["hi"].z + 0.03 * u, -0.035 * u)], "56462f", 0.008, 14, bone="DEF-head", dark="463822")
        m.fur(lambda p, nn, q: "shin" in q["bone"] and 0.12 * u < p.z < 0.40 * u, 110, 0.05 * u, [FUR2, "5e4a33"], 0.25)
    elif n == "o_knife":
        t = m.tree(lambda q: q["bone"] in ("head", "neck", "spine.003"))
        hx = (0.0, (m.head["lo"].y + m.head["hi"].y) / 2 + 0.005)
        m.wrap(t, hx, [(neck - 0.06 * u, 0.012), (neck + 0.02 * u, 0.008), (neck + 0.07 * u, 0.004), (m.eye_z - 0.032 * u, 0.0)], "4a2320", 0.012, 16, bone="DEF-head", dark="3b1b19", wave=0.002)
        for k in range(3):  # throwing knives across the chest
            p = Vector((-0.07 + 0.05 * k, 0, 1.20 + 0.055 * k)) * u
            y = -(m.reach(m.whole, (0, 0), p.z, math.atan2(p.x, 0.16), 0.5) or 0.14)
            m.rod((p.x, y - 0.012, p.z + 0.03), (p.x + 0.012, y - 0.012, p.z - 0.07 * u), 0.011 * u, IRON, "DEF-spine.002", 4, 0.0)
            m.rod((p.x, y - 0.012, p.z + 0.03), (p.x - 0.006, y - 0.012, p.z + 0.075 * u), 0.008 * u, DARK_LEATHER, "DEF-spine.002", 4)
    elif n == "o_hunter":
        m.hood("5a4630", "4d3b28")
        m.fur(lambda p, nn, q: p.z > neck - 0.22 * u and q["bone"].startswith(("spine", "neck", "shoulder")), 150, 0.10 * u, ["5a4630", "4d3b28", "6a5438"], 0.5)
        m.fur(lambda p, nn, q: "forearm" in q["bone"] and abs(p.x) < 0.62 * u, 60, 0.05 * u, [FUR2, "5e4a33"], 0.2)
        for k, dy in enumerate((-0.06, 0.05)):  # what he shot: two birds at the belt
            p = side(1, 0.02, 0.02) + Vector((0, dy, 0))
            m.rod(p, p - Vector((-0.01, 0, 0.10 * u)), 0.006, ROPE, "DEF-hips", 3)
            m.turned(p - Vector((-0.015, 0, 0.27 * u)), [(0, 0), (.026 * u, .05 * u), (.034 * u, .10 * u), (.014 * u, .16 * u), (0.004, .19 * u)], ["6a5a45", "4c4640"][k], "DEF-hips", 6)
    elif n == "o_brute":
        m.fur(lambda p, nn, q: p.z > neck - (0.34 if p.x < 0 else 0.20) * u + abs(p.x) * 0.25 and q["bone"].startswith(("spine", "shoulder", "upper", "neck")) and p.x < 0.30 * u, 420, 0.115 * u, [FUR, FUR2, "2a1e16", GREYFUR], 0.6)
        for k in range(2): m.loop(side(-1, -0.03, 0.03 + 0.015 * k), 0.09 * u, 0.009 * u, (1, 0.1, 0.12 * k), ROPE, "DEF-hips", 0.8)
        m.fur(lambda p, nn, q: "shin" in q["bone"] and 0.10 * u < p.z < 0.36 * u, 130, 0.06 * u, [FUR, FUR2], 0.25)
    elif n == "o_leader":
        m.fur(lambda p, nn, q: p.z > neck - 0.20 * u and p.y > -0.12 * u and abs(p.x) < 0.34 * u and q["bone"].startswith(("spine", "neck", "shoulder")), 330, 0.11 * u, [GREYFUR, "5a544c", "393531"], 0.6)
        t = m.whole; z = neck - 0.02 * u
        
        for i in range(-6, 6):  # the gold he was paid, on a chain round his neck
            P = lambda i: (i * 0.017 * u, -((m.reach(t, (0, 0), neck - (0.155 - 0.0026 * i * i) * u, i * 0.10, 0.6) or 0.2 * u) + 0.012), neck - (0.155 - 0.0026 * i * i) * u)
            m.rod(P(i), P(i + 1), 0.006 * u, "a87c1c", "", 4)
        for sx in (-1, 1): m.rod((0.015 * sx, m.head["hi"].y + 0.03 * u, m.eye_z + 0.05 * u), (0.045 * sx * u, m.head["hi"].y + 0.08 * u, neck - 0.04 * u), 0.022 * u, "552519", "DEF-head", 4, 0.03 * u)
        p = side(1, 0.0, 0.02); m.turned(p - Vector((0, 0.02, 0.10 * u)), [(0, 0), (.04 * u, .02 * u), (.045 * u, .06 * u), (.018 * u, .10 * u), (.028 * u, .12 * u)], "6a4a22", "DEF-hips", 7)
    elif n == "o_karkasha":
        m.fur(lambda p, nn, q: p.z > neck - 0.26 * u and (p.y > -0.10 * u or abs(p.x) > 0.12 * u) and abs(p.x) < 0.42 * u and q["bone"].startswith(("spine", "neck", "shoulder", "pad", "upper")), 620, 0.125 * u, ["1f1a17", "2b2420", "3a322c"], 0.65)
        for sx in (-1, 1):  # smoke pots on his belt, with their fuses
            for k in range(2):
                p = side(sx, -0.10, 0.03) + Vector((-sx * 0.05 * k * u, (-0.16 * k) * u - 0.02, 0))
                m.turned(p, [(0, 0), (.040 * u, .012 * u), (.052 * u, .05 * u), (.036 * u, .085 * u), (.020 * u, .10 * u), (.026 * u, .115 * u)], CLAY, "DEF-hips", 8)
                m.rod(p + Vector((0, 0, .11 * u)), p + Vector((0.01, -0.01, .15 * u)), 0.007 * u, ROPE, "DEF-hips", 4)
        t = m.tree(lambda q: q["bone"].startswith(("spine", "hips")))
        for k in range(4):  # the climbing rope he carries slung round himself
            pts = []
            for i in range(20):
                a = i * math.tau / 20; z = neck - (0.40 + 0.024 * k) * u + math.sin(a) * 0.20 * u
                g = (m.reach(t, (0, 0), z, a, 0.8) or 0.25 * u) + 0.022
                pts.append((math.sin(a) * g, -math.cos(a) * g, z))
            for i in range(20): m.rod(pts[i], pts[(i + 1) % 20], 0.012 * u, ROPE if k % 2 else "6d5432", "", 5)
        eye = [q for q in m.parts if q["bone"] == "head" and q["n"] == 56 and m.skin_was in q["c"] and q["lo"].x > 0][0]  # an old cut across the left eye
        y = eye["lo"].y - 0.006
        m.face([(eye["lo"].x + 0.030 * u, y + 0.004, m.eye_z + 0.035 * u), (eye["lo"].x + 0.036 * u, y + 0.004, m.eye_z + 0.035 * u), (eye["lo"].x + 0.050 * u, y + 0.010, m.eye_z - 0.060 * u), (eye["lo"].x + 0.043 * u, y + 0.010, m.eye_z - 0.060 * u)][::-1], "a5745c", "DEF-head", both=True)
    elif n == "o_feller":
        m.fur(lambda p, nn, q: p.z > neck - 0.20 * u and q["bone"].startswith(("spine", "neck", "shoulder")), 330, 0.10 * u, ["5a4630", "473621", "3a2b1a"], 0.55)


if __name__ == "__main__":
    out = HERE
    for a in sys.argv[1:]:
        if a.startswith("out="): out = a[4:]
    for n in [a for a in sys.argv[1:] if "=" not in a] or list(MEN):
        m = Man(n); m.gone = set()
        m.recolour(); m.whole = m.tree(); dress(m); m.finish(out)
