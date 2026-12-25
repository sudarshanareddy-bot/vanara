"""Sampati, the elder brother of Jatayu, king of vultures: our own body, in flat planes.

An Indian vulture as tall as a vanara, grey with age and bent. The sun burned his
wings: what is left are two charred stumps. In the clip "grow" new ones come, red as
Valmiki tells it (Kishkindha Kanda 63). Colours sit on the points (slice/poly/poly_body.gdshader).

  /opt/bpyenv/bin/python tools/animals/vulture.py slice/assets/wildlife/vulture.glb

Blender's axes: he looks towards -Y, Z is up. The rest pose has the wings spread;
every clip lays them where they belong."""
import math
import random
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector

V = Vector
RNG = random.Random(31)

BACK, SIDE, CHEST = (0.40, 0.35, 0.31), (0.50, 0.44, 0.385), (0.63, 0.565, 0.49)
DARK, SHANK, CLAW = (0.20, 0.175, 0.165), (0.42, 0.39, 0.38), (0.12, 0.11, 0.11)
SKIN, WRINKLE, DOWN = (0.52, 0.43, 0.41), (0.40, 0.33, 0.33), (0.86, 0.82, 0.75)
BEAK, TIP, EYE = (0.66, 0.61, 0.50), (0.17, 0.155, 0.15), (0.10, 0.05, 0.025)
COAL, ASH = (0.085, 0.075, 0.075), (0.27, 0.25, 0.245)
RED, EMBER, WINE = (0.52, 0.175, 0.125), (0.66, 0.32, 0.18), (0.30, 0.11, 0.10)
GOLD, STONE = (0.72, 0.53, 0.22), (0.55, 0.10, 0.09)

faces = []  # points, colour, weights (one set for each point)


def shade(c, k=0.07):
    f = 1.0 + RNG.uniform(-k, k)
    return tuple(max(0.0, min(1.0, q * f)) for q in c)


def mix(a, b, k):
    return tuple(p + (q - p) * k for p, q in zip(a, b))


def face(pts, col, w):
    """w: a bone's name, or one {bone: weight} for each point."""
    ws = [{w: 1.0}] * len(pts) if isinstance(w, str) else [w] * len(pts) if isinstance(w, dict) else w
    faces.append(([V(p) for p in pts], col, ws))


# ------------------------------------------------------------------ bones
HIP = V((0.15, 0.06, 0.86))
HOCK = V((0.165, 0.20, 0.45))
FOOT = V((0.18, 0.00, 0.045))
SHOULDER, ELBOW, WRIST, HAND = V((0.27, -0.16, 1.33)), V((0.80, 0.02, 1.42)), V((1.34, -0.14, 1.46)), V((1.75, -0.06, 1.47))
BONES = {  # name: (head, tail, parent)
    "root": (V((0, 0, 0)), V((0, 0, 0.3)), None),
    "DEF-hips": (V((0, 0.16, 0.95)), V((0, -0.06, 1.10)), "root"),
    "DEF-spine.003": (V((0, -0.06, 1.10)), V((0, -0.36, 1.30)), "DEF-hips"),
    "DEF-neck": (V((0, -0.40, 1.33)), V((0, -0.62, 1.36)), "DEF-spine.003"),
    "neck2": (V((0, -0.62, 1.36)), V((0, -0.76, 1.52)), "DEF-neck"),
    "DEF-head": (V((0, -0.76, 1.52)), V((0, -0.76, 1.70)), "neck2"),
    "jaw": (V((0, -0.80, 1.535)), V((0, -0.95, 1.50)), "DEF-head"),
    "tail": (V((0, 0.40, 0.84)), V((0, 0.80, 0.55)), "DEF-hips"),
}


def mirror(p, s):
    return V((p.x * s, p.y, p.z))


for s, n in ((1, "L"), (-1, "R")):
    BONES["thigh." + n] = (mirror(HIP, s), mirror(HOCK, s), "DEF-hips")
    BONES["shank." + n] = (mirror(HOCK, s), mirror(FOOT, s), "thigh." + n)
    BONES["foot." + n] = (mirror(FOOT, s), mirror(FOOT, s) + V((0, -0.2, 0)), "shank." + n)
    BONES["arm." + n] = (mirror(SHOULDER, s), mirror(ELBOW, s), "DEF-spine.003")
    BONES["burnt." + n] = (mirror(SHOULDER.lerp(ELBOW, 0.7), s), mirror(ELBOW, s), "arm." + n)
    BONES["plume." + n] = (mirror(SHOULDER, s), mirror(ELBOW, s), "arm." + n)
    BONES["fore." + n] = (mirror(ELBOW, s), mirror(WRIST, s), "arm." + n)
    BONES["hand." + n] = (mirror(WRIST, s), mirror(HAND, s), "fore." + n)


# ------------------------------------------------------------------ forms
def loft(rings, sides, col, weight, close=(True, True)):
    """rings: (centre, half width, half height, way). Points run round the way."""
    pts = []
    for c, w, h, way in rings:
        way = V(way).normalized()
        right = V((1, 0, 0)) if abs(way.x) < 0.8 else V((0, 1, 0))
        right = (right - way * right.dot(way)).normalized()
        up = right.cross(way).normalized()
        if up.z < 0:
            up = -up
        ring = []
        for i in range(sides):
            a = 2 * math.pi * (i + 0.5) / sides
            ring.append(V(c) + right * math.sin(a) * w + up * math.cos(a) * h)
        pts.append(ring)
    for j in range(len(rings) - 1):
        for i in range(sides):
            k = (i + 1) % sides
            quad = [pts[j][i], pts[j][k], pts[j + 1][k], pts[j + 1][i]]
            out = sum(quad, V()) / 4 - (V(rings[j][0]) + V(rings[j + 1][0])) / 2
            n = (quad[1] - quad[0]).cross(quad[2] - quad[0])
            c = col(j, i) if callable(col) else shade(col)
            ws = [weight(p) if callable(weight) else {weight: 1.0} for p in quad]
            if n.dot(out) < 0:
                quad.reverse(); ws.reverse()
            face([quad[0], quad[1], quad[2]], c, ws[:3])
            face([quad[0], quad[2], quad[3]], c, [ws[0], ws[2], ws[3]])
    for end, ring, c in ((0, pts[0], rings[0]), (1, pts[-1], rings[-1])):
        if not close[end]:
            continue
        way = V(c[3]) * (1 if end else -1)
        q = list(ring)
        if (q[1] - q[0]).cross(q[2] - q[0]).dot(way) < 0:
            q.reverse()
        cc = col(0 if end == 0 else len(rings) - 2, 0) if callable(col) else shade(col)
        face(q, cc, [weight(p) if callable(weight) else {weight: 1.0} for p in q])
    return pts


def blade(root, tip, up, wide, col, bone, edge=None, bend=0.0, ragged=0.0, thick=0.006, full=0.55):
    """One feather: a rib and two vanes, both sides to be seen."""
    root, tip, up = V(root), V(tip), V(up).normalized()
    along = tip - root
    side = along.cross(up).normalized()
    up = side.cross(along).normalized()
    edge = edge or mix(col, DARK, 0.45)
    mid = root + along * full + up * bend
    a = [root + side * wide * 0.16, mid + side * wide * 0.5, tip]
    b = [root - side * wide * 0.16, mid - side * wide * 0.5, tip]
    if ragged:
        a[1] -= along * RNG.uniform(0, ragged); b[1] -= along * RNG.uniform(0, ragged)
    rib = [root + up * thick * 2, mid + up * (thick * 2 + wide * 0.10), tip]
    low = [root - up * thick, mid - up * thick + up * wide * 0.02, tip]
    c1, c2, c3 = shade(col), shade(mix(col, edge, 0.35)), shade(edge)
    for line, flip in ((a, False), (b, True)):
        for mid_line, over in ((rib, True), (low, False)):
            for q, c in (([line[0], line[1], mid_line[1], mid_line[0]], c1 if line is a else c2), ([line[1], line[2], mid_line[1]], c3)):
                n = (q[1] - q[0]).cross(q[2] - q[0])
                if n.dot(up) * (1 if over else -1) < 0:
                    q = q[::-1]
                face(q, c if over else mix(c, DARK, 0.25), bone)


def body_weight(p):
    k = max(0.0, min(1.0, (0.12 - p.y) / 0.36))
    return {"DEF-hips": 1 - k, "DEF-spine.003": k} if 0 < k < 1 else {"DEF-spine.003" if k >= 1 else "DEF-hips": 1.0}


TRUNK = [(0.60, 0.70, 0.07, 0.055), (0.47, 0.79, 0.15, 0.13), (0.28, 0.91, 0.235, 0.225), (0.06, 1.04, 0.29, 0.285), (-0.14, 1.16, 0.305, 0.30), (-0.30, 1.265, 0.25, 0.255), (-0.42, 1.33, 0.155, 0.165)]


def trunk_at(t):
    """Centre, half width, half height, way at t 0..1 from the tail to the neck."""
    q = t * (len(TRUNK) - 1)
    i = min(int(q), len(TRUNK) - 2)
    f = q - i
    y, z, w, h = (p + (r - p) * f for p, r in zip(TRUNK[i], TRUNK[i + 1]))
    way = V((0, TRUNK[i + 1][0] - TRUNK[i][0], TRUNK[i + 1][1] - TRUNK[i][1])).normalized()
    return V((0, y, z)), w, h, way


def coat(around, t):
    """His colour at an angle round the trunk, 0 is the back."""
    k = abs(math.atan2(math.sin(around), math.cos(around))) / math.pi
    c = mix(BACK, SIDE, min(1, k * 2)) if k < 0.5 else mix(SIDE, CHEST, k * 2 - 1)
    return mix(c, ASH, 0.18 * RNG.random())


def trunk():
    loft([(*[trunk_at(t / 9)[0]], trunk_at(t / 9)[1] * 0.95, trunk_at(t / 9)[2] * 0.95, trunk_at(t / 9)[3]) for t in range(10)], 12,
         lambda j, i: shade(mix(coat(2 * math.pi * (i + 1) / 12, j / 9), DARK, 0.3)), body_weight)
    rows = 15
    for r in range(rows): # laid like tiles, from the tail up, each over the one behind it
        t = 0.03 + 0.93 * r / (rows - 1)
        c, w, h, way = trunk_at(t)
        n = max(7, round(6 + 40 * w))
        for i in range(n):
            a = 2 * math.pi * (i + 0.5 * (r % 2) + RNG.uniform(-0.12, 0.12)) / n
            right, up = V((1, 0, 0)), V((1, 0, 0)).cross(way).normalized()
            if up.z < 0:
                up = -up
            out = (right * math.sin(a) / w + up * math.cos(a) / h).normalized()
            p = c + right * math.sin(a) * w + up * math.cos(a) * h
            long = 0.15 + 0.07 * RNG.random()
            lie = (-way * 0.96 + V((0, 0, -0.35)) + out * 0.10).normalized() # they hang a little with age
            lie = (lie - out * max(0.0, lie.dot(out) - 0.16)).normalized()
            col = coat(a, t)
            if RNG.random() < 0.10:
                col = mix(col, DOWN, 0.4) # grey with age
            blade(p + out * 0.004, p + lie * long, out, 0.115 + 0.03 * RNG.random(), col, body_weight(p), edge=mix(col, DOWN, 0.22) if RNG.random() < 0.6 else mix(col, DARK, 0.35), bend=0.010, ragged=0.22)


def tail():
    for i in range(9):
        if i in (2, 7):
            continue # he has lost some
        a = (i - 4) * 0.15
        root = V((math.sin(a) * 0.09, 0.52, 0.76 - abs(a) * 0.05))
        tip = root + V((math.sin(a) * 0.62, 0.36 * math.cos(a), -0.40 + 0.04 * abs(i - 4))) * RNG.uniform(0.82, 1.0)
        blade(root, tip, (0, 0.7, 0.72), 0.13, mix(DARK, BACK, 0.35), "tail", edge=DARK, ragged=0.3, full=0.7)


NECK = [(-0.38, 1.33, 0.115, 0.12), (-0.50, 1.335, 0.085, 0.088), (-0.61, 1.36, 0.068, 0.072), (-0.69, 1.42, 0.060, 0.064), (-0.745, 1.50, 0.058, 0.060), (-0.765, 1.565, 0.062, 0.060)]


def neck_weight(p):
    if p.y > -0.40:
        return {"DEF-spine.003": 0.6, "DEF-neck": 0.4}
    if p.y > -0.56:
        return {"DEF-neck": 1.0}
    if p.y > -0.655:
        return {"DEF-neck": 0.5, "neck2": 0.5}
    return {"neck2": 1.0} if p.z < 1.53 else {"neck2": 0.35, "DEF-head": 0.65}


def neck():
    way = [(0, -1, 0.05), (0, -1, 0.1), (0, -0.85, 0.5), (0, -0.6, 0.8), (0, -0.35, 0.95), (0, -0.2, 1)]
    rings = []
    for q, w in zip(NECK, way): # folds of old skin
        for d, k in ((0.0, 1.0), (0.035, 0.86)):
            wv = V(w).normalized()
            rings.append((V((0, q[0], q[1])) + wv * d, q[2] * k, q[3] * k, w))
    loft(rings[:-1], 9, lambda j, i: shade(SKIN if j % 2 == 0 else WRINKLE), neck_weight, close=(False, True))
    for ring, (many, long, lift) in enumerate(((19, 0.27, 0.42), (17, 0.23, 0.68), (14, 0.17, 0.95))): # the ruff
        c = V((0, -0.375 - ring * 0.028, 1.325))
        for i in range(many):
            a = 2 * math.pi * (i + 0.5 * (ring % 2)) / many + RNG.uniform(-0.1, 0.1)
            out = V((math.sin(a), 0, math.cos(a)))
            root = c + out * (0.112 - ring * 0.008)
            blade(root, root + (out * lift + V((0, 0.62 - ring * 0.12, -0.32))).normalized() * long * RNG.uniform(0.8, 1.15), (out + V((0, -0.8, 0))), 0.078, mix(DOWN, CHEST, 0.25 * RNG.random()), "DEF-spine.003", edge=DOWN, ragged=0.3)
    for i in range(16): # thin white down on the bare neck
        q = RNG.uniform(0.6, 4.6)
        a = RNG.uniform(-1.9, 1.9)
        i0 = int(q); f = q - i0
        y, z, w, h = (p + (r - p) * f for p, r in zip(NECK[i0], NECK[i0 + 1]))
        out = V((math.sin(a), 0.75 * math.cos(a), 0.6 * math.cos(a))).normalized()
        p = V((0, y, z)) + out * w * 0.9
        blade(p, p + (out * 0.6 + V((0, 0.55, -0.5))).normalized() * RNG.uniform(0.035, 0.065), out, 0.018, DOWN, neck_weight(p), edge=DOWN)


def head():
    H = "DEF-head"
    c = V((0, -0.80, 1.60))
    rings = [(V((0, -0.70, 1.595)), 0.040, 0.042), (V((0, -0.735, 1.605)), 0.070, 0.068), (V((0, -0.79, 1.61)), 0.079, 0.074), (V((0, -0.85, 1.60)), 0.067, 0.062), (V((0, -0.895, 1.585)), 0.047, 0.046)]
    loft([(*q, (0, -1, -0.12)) for q in rings], 10, lambda j, i: shade(mix(SKIN, WRINKLE, 0.5 if i in (4, 5) else 0.15)), H)
    # the beak: high, long, with a heavy hook
    up = [(-0.885, 1.588, 0.036, 0.036), (-0.93, 1.590, 0.031, 0.033), (-0.985, 1.578, 0.025, 0.028), (-1.03, 1.550, 0.017, 0.022), (-1.045, 1.512, 0.010, 0.012), (-1.040, 1.485, 0.003, 0.003)]
    ways = [(0, -1, 0), (0, -1, 0), (0, -1, -0.35), (0, -0.75, -0.8), (0, -0.2, -1), (0, 0.2, -1)]
    loft([(V((0, q[0], q[1])), q[2], q[3], w) for q, w in zip(up, ways)], 8, lambda j, i: shade(WRINKLE if j == 0 else mix(BEAK, TIP, (0, 0, 0.05, 0.55, 1, 1)[j])), H)
    low = [(-0.87, 1.548, 0.030, 0.014), (-0.93, 1.545, 0.025, 0.013), (-0.985, 1.540, 0.018, 0.011), (-1.02, 1.534, 0.007, 0.006)]
    loft([(V((0, q[0], q[1])), q[2], q[3], (0, -1, -0.05)) for q in low], 6, mix(BEAK, TIP, 0.35), "jaw")
    for s in (1, -1):
        e = V((s * 0.066, -0.838, 1.622)) # a dark amber eye deep under the brow
        n = V((s * 0.86, -0.48, 0.05)).normalized()
        r, u = n.cross(V((0, 0, 1))).normalized(), V((0, 0, 1))
        for rad, h, col in ((0.0195, 0.000, WRINKLE), (0.0135, 0.006, (0.42, 0.20, 0.06)), (0.0085, 0.009, EYE)):
            ring = [e + n * h + r * math.cos(k * math.pi / 4) * rad + u * math.sin(k * math.pi / 4) * rad * 0.8 for k in range(8)]
            if (ring[1] - ring[0]).cross(ring[2] - ring[0]).dot(n) < 0:
                ring.reverse()
            face(ring, col, H)
        brow = [e + V((s * 0.012, -0.040, 0.013)), e + V((s * 0.020, 0.002, 0.024)), e + V((s * 0.010, 0.046, 0.016)), e + V((-s * 0.020, 0.036, 0.042)), e + V((-s * 0.022, -0.020, 0.040))]
        under = [p - V((s * 0.012, 0, 0.012)) for p in brow[:3]]
        for q in (brow, [brow[0], under[0], under[1], brow[1]], [brow[1], under[1], under[2], brow[2]]):
            if (q[1] - q[0]).cross(q[2] - q[0]).dot(V((s * 0.6, 0, 0.8)) if q is brow else n) < 0:
                q = q[::-1]
            face(q, shade(WRINKLE), H)
        nose = V((s * 0.0315, -0.925, 1.594))
        face([nose + V((s * 0.002, 0.010, 0.004)), nose + V((s * 0.001, -0.012, 0.0)), nose + V((s * 0.0015, 0.0, -0.007))][::s], CLAW, H)
    for i in range(20): # the last white down on crown and nape
        a = RNG.uniform(-1.2, 1.2); b = RNG.uniform(-0.2, 1.5)
        out = V((math.sin(a) * 0.9, math.sin(b) * 0.8, math.cos(a) * 0.9 * math.cos(b * 0.6))).normalized()
        p = V((0, -0.775, 1.61)) + V((out.x * 0.074, out.y * 0.072, out.z * 0.069))
        blade(p, p + (out * 0.45 + V((0, 0.8, -0.2))).normalized() * RNG.uniform(0.04, 0.075), out, 0.02, DOWN, H, edge=DOWN)
    for s in (1, -1): # and a thin beard of it below the beak
        for k in range(3):
            p = V((s * 0.018 * (k % 2 + 0.4), -0.80 - 0.028 * k, 1.545))
            blade(p, p + V((s * 0.012, 0.03, -0.10 + 0.012 * k)), (0, -1, 0.1), 0.022, DOWN, H, edge=DOWN)


def collar():
    """The old king's ring, worn thin."""
    many = 14
    c, way = V((0, -0.505, 1.325)), V((0, -1, 0.42)).normalized()
    u = V((1, 0, 0)); v = way.cross(u).normalized()
    ring = [[c + (u * math.cos(2 * math.pi * i / many) + v * math.sin(2 * math.pi * i / many)) * (r) + way * h for r, h in ((0.091, -0.016), (0.106, 0.0), (0.091, 0.016), (0.080, 0.0))] for i in range(many)]
    for i in range(many):
        k = (i + 1) % many
        for j in range(4):
            q = [ring[i][j], ring[i][(j + 1) % 4], ring[k][(j + 1) % 4], ring[k][j]]
            mid = (ring[i][0] + ring[i][2]) / 2
            if (q[1] - q[0]).cross(q[2] - q[0]).dot(sum(q, V()) / 4 - mid * 1.0) < 0:
                q.reverse()
            face(q, shade(GOLD, 0.12), "DEF-neck")
    low = min((sum(r, V()) / 4 for r in ring), key=lambda p: p.z) + V((0, -0.02, -0.03))
    for k in range(6): # and one dull red stone
        a, b = k * math.pi / 3, (k + 1) * math.pi / 3
        p, q = (low + V((math.cos(t) * 0.030, 0, math.sin(t) * 0.036)) for t in (a, b))
        f = low + V((0, -0.020, 0))
        tri = [p, q, f]
        if (tri[1] - tri[0]).cross(tri[2] - tri[0]).y > 0:
            tri.reverse()
        face(tri, shade(STONE, 0.2), "DEF-neck")


def leg(s, n):
    T, S, F = "thigh." + n, "shank." + n, "foot." + n
    hip, hock, foot = mirror(HIP, s), mirror(HOCK, s), mirror(FOOT, s)
    down = (hock - hip).normalized()
    loft([(hip - down * 0.02 + V((0, 0, 0.05)), 0.115, 0.15, down), (hip.lerp(hock, 0.35), 0.105, 0.125, down), (hip.lerp(hock, 0.75), 0.066, 0.072, down), (hock, 0.040, 0.044, down)], 8, lambda j, i: shade(mix(SIDE, DARK, 0.3)), T)
    for r in range(6): # feather trousers
        k = 0.10 + 0.155 * r
        c, wide = hip.lerp(hock, k), 0.125 - 0.080 * k
        many = 9 - r // 2
        for i in range(many):
            a = 2 * math.pi * (i + 0.5 * (r % 2)) / many
            out = V((math.sin(a), math.cos(a), 0.1)).normalized()
            p = c + V((out.x * wide * 0.92, out.y * wide * 1.12, 0))
            blade(p, p + (down + out * 0.20).normalized() * (0.17 - 0.012 * r), out, 0.075, mix(SIDE, CHEST, RNG.random() * 0.6), T, edge=mix(SIDE, DOWN, 0.3), ragged=0.25)
    along = (foot - hock).normalized()
    loft([(hock - along * 0.01, 0.036, 0.040, along), (hock.lerp(foot, 0.2), 0.026, 0.030, along), (hock.lerp(foot, 0.6), 0.023, 0.026, along), (foot + V((0, 0, 0.012)), 0.030, 0.032, along)], 7, lambda j, i: shade(SHANK, 0.12), S)
    for a, long in ((0.0, 0.215), (0.52, 0.18), (-0.52, 0.18), (math.pi, 0.115)): # four toes, flat on the ground
        way = V((math.sin(a), -math.cos(a), 0))
        g = V((foot.x, foot.y, 0))
        q = [(g + V((0, 0, 0.036)), 0.024, 0.024), (g + way * long * 0.45 + V((0, 0, 0.026)), 0.020, 0.020), (g + way * long * 0.72 + V((0, 0, 0.021)), 0.016, 0.017)]
        loft([(*c, way) for c in q], 6, lambda j, i: shade(SHANK, 0.12), F)
        loft([(g + way * long * 0.70 + V((0, 0, 0.026)), 0.012, 0.014, way), (g + way * long * 0.88 + V((0, 0, 0.026)), 0.009, 0.010, way - V((0, 0, 0.5))), (g + way * long * 1.03 + V((0, 0, 0.003)), 0.002, 0.002, way - V((0, 0, 1)))], 5, CLAW, F)


def wing(s, n):
    A, B, P, F, H = ("%s.%s" % (q, n) for q in ("arm", "burnt", "plume", "fore", "hand"))
    sh, el, wr, ha = (mirror(p, s) for p in (SHOULDER, ELBOW, WRIST, HAND))
    way = (el - sh).normalized()
    back = V((0, 1, 0))
    end = sh.lerp(el, 0.72)
    # what is left of the arm: grey plumage that turns to coal
    loft([(sh - way * 0.12, 0.03, 0.035, way), (sh - way * 0.05, 0.092, 0.108, way), (sh.lerp(el, 0.18), 0.096, 0.110, way), (sh.lerp(el, 0.42), 0.074, 0.085, way), (sh.lerp(el, 0.62), 0.052, 0.058, way), (end, 0.030, 0.034, way)], 8, lambda j, i: shade((BACK, BACK, mix(BACK, COAL, 0.5), COAL, COAL)[j], 0.12), A)
    for r in range(6):
        k = 0.02 + 0.105 * r
        c, wide = sh.lerp(el, k), 0.115 - 0.09 * k
        for i in range(9):
            a = 2 * math.pi * (i + 0.5 * (r % 2)) / 9
            out = V((0, math.sin(a), math.cos(a)))
            p = c + out * wide
            col = mix(mix(BACK, SIDE, RNG.random()), COAL, max(0.0, min(1.0, (k - 0.10) * 4.0 + RNG.uniform(-0.15, 0.15))))
            blade(p, p + (way + out * 0.16 + back * 0.25).normalized() * RNG.uniform(0.10, 0.16), out, 0.075, col, A, edge=mix(col, COAL, 0.6) if k > 0.15 else mix(col, DOWN, 0.2), ragged=0.4)
    for i in range(9): # burnt quills, snapped at different lengths
        k = 0.42 + 0.036 * i
        root = sh.lerp(el, k) + back * 0.035
        d = (back * 0.8 + way * (0.35 + 0.07 * i) + V((0, 0, RNG.uniform(-0.25, 0.1)))).normalized()
        long = RNG.uniform(0.16, 0.36)
        loft([(root, 0.013, 0.013, d), (root + d * long * 0.7, 0.009, 0.009, d), (root + d * long, 0.0015, 0.0015, d)], 4, mix(COAL, ASH, 0.5 * RNG.random()), B)
        if i % 2:
            blade(root + d * long * 0.15, root + d * long * 0.8 + V((0, 0, -0.03)), (0, 0, 1), 0.060, COAL, B, edge=ASH, ragged=0.5)
    # the new wing
    up = V((0, 0, 1))
    loft([(sh.lerp(el, 0.1), 0.07, 0.085, way), (sh.lerp(el, 0.6), 0.058, 0.066, way), (el, 0.048, 0.054, way)], 7, RED, P)
    for r in range(5): # red feathers over the coal
        k = 0.06 + 0.17 * r
        c, wide = sh.lerp(el, k), 0.128 - 0.075 * k
        for i in range(9):
            a = 2 * math.pi * (i + 0.5 * (r % 2)) / 9
            out = V((0, math.sin(a), math.cos(a)))
            blade(c + out * wide, c + out * wide + (way + out * 0.10 + back * 0.2).normalized() * RNG.uniform(0.17, 0.21), out, 0.105, mix(EMBER, RED, RNG.random()), P, edge=RED)
    w2 = (wr - el).normalized()
    loft([(el - w2 * 0.02, 0.046, 0.052, w2), (el.lerp(wr, 0.5), 0.042, 0.048, w2), (wr, 0.034, 0.040, w2)], 7, RED, F)
    w3 = (ha - wr).normalized()
    loft([(wr - w3 * 0.02, 0.034, 0.040, w3), (ha, 0.014, 0.018, w3)], 6, RED, H)

    def quills(a, b, many, long, turn, bone, wide, z, col, edge, lift=0.0):
        for i in range(many):
            k = (i + 0.5) / many
            ln = long[0] + (long[1] - long[0]) * k
            t = turn[0] + (turn[1] - turn[0]) * k
            d = V((s * math.sin(t), math.cos(t), lift - 0.05)).normalized()
            root = a.lerp(b, k) + V((0, 0.02, z + 0.004 * (i % 2)))
            blade(root, root + d * ln * RNG.uniform(0.97, 1.03), up, wide, col, bone, edge=edge, bend=0.02 * ln, thick=0.005, full=0.72)
    quills(sh, el, 5, (0.62, 0.74), (0.02, 0.10), P, 0.155, 0.0, WINE, mix(WINE, DARK, 0.6))
    quills(el, wr, 7, (0.76, 0.86), (0.08, 0.30), F, 0.150, 0.0, WINE, mix(WINE, DARK, 0.6))
    quills(wr, ha, 8, (0.98, 1.12), (0.42, 1.42), H, 0.135, 0.0, mix(WINE, RED, 0.25), mix(WINE, DARK, 0.75), lift=0.10)
    quills(sh, el, 6, (0.36, 0.40), (0.05, 0.12), P, 0.125, 0.028, RED, WINE)
    quills(el, wr, 8, (0.40, 0.42), (0.10, 0.32), F, 0.120, 0.028, RED, WINE)
    quills(wr, ha, 7, (0.42, 0.34), (0.45, 1.35), H, 0.100, 0.022, RED, WINE)
    quills(sh, el, 7, (0.19, 0.20), (0.05, 0.12), P, 0.100, 0.052, EMBER, RED)
    quills(el, wr, 9, (0.20, 0.20), (0.10, 0.32), F, 0.095, 0.046, EMBER, RED)
    quills(wr, ha, 6, (0.20, 0.14), (0.45, 1.3), H, 0.080, 0.034, EMBER, RED)


# ------------------------------------------------------------------ moving
FPS = 30


def aim(p, q, name):
    """The place of a bone that goes from p to q, turned the least from how it lies at rest."""
    a, b, _ = BONES[name]
    rest = ARM.data.bones[name].matrix_local
    turn = (b - a).rotation_difference(q - p)
    m = turn.to_matrix().to_4x4() @ rest.to_3x3().to_4x4()
    m.translation = p
    return m


def spin(axis, deg):
    return Quaternion(V(axis), math.radians(deg))


def pose(f, down=0.0, fwd=0.0, sway=0.0, roll=0.0, pitch=0.0, yaw=0.0, neck_=(0, 0, 0), head_=(0, 0, 0), jaw=0.0, tail_=0.0, feet=None, arms=None, grown=0.0, burnt=1.0, chest=0.0, far=None):
    """One key: the trunk moves, the feet stay where `feet` puts them (side: (y, z, toes))."""
    B = ARM.pose.bones
    world = {}

    def put(name, m, scale=1.0):
        world[name] = m
        parent = BONES[name][2]
        rest = ARM.data.bones[name].matrix_local
        if parent:
            pr = ARM.data.bones[parent].matrix_local
            local = (pr.inverted() @ rest).inverted() @ (world[parent].inverted() @ m)
        else:
            local = rest.inverted() @ m
        loc, rot, _s = local.decompose()
        b = B[name]
        b.rotation_mode = "QUATERNION"
        if f > 0 and b.rotation_quaternion.dot(rot) < 0:
            rot = -rot
        b.location, b.rotation_quaternion, b.scale = loc, rot, (scale,) * 3
        for c in ("location", "rotation_quaternion", "scale"):
            b.keyframe_insert(c, frame=f)

    def turned(name, parent_turn, own):
        """A bone that hangs on its parent and turns by `own` (in the axes of the world) besides."""
        parent = BONES[name][2]
        base = world[parent] @ ARM.data.bones[parent].matrix_local.inverted() @ ARM.data.bones[name].matrix_local
        at = base.translation.copy()
        m = own.to_matrix().to_4x4() @ base.to_3x3().normalized().to_4x4()
        m.translation = at
        return m

    put("root", ARM.data.bones["root"].matrix_local.copy())
    hips = ARM.data.bones["DEF-hips"].matrix_local.copy()
    q = spin((0, 0, 1), yaw) @ spin((0, 1, 0), roll) @ spin((1, 0, 0), pitch)
    m = q.to_matrix().to_4x4() @ hips.to_3x3().to_4x4()
    m.translation = hips.translation + V((sway, -fwd, -down))
    put("DEF-hips", m)
    put("DEF-spine.003", turned("DEF-spine.003", None, spin((1, 0, 0), chest)))
    put("DEF-neck", turned("DEF-neck", None, spin((0, 0, 1), neck_[1]) @ spin((1, 0, 0), neck_[0]) @ spin((0, 1, 0), neck_[2])))
    put("neck2", turned("neck2", None, spin((0, 0, 1), neck_[1] * 0.5) @ spin((1, 0, 0), neck_[0] * -0.5)))
    put("DEF-head", turned("DEF-head", None, spin((0, 0, 1), head_[1]) @ spin((1, 0, 0), head_[0]) @ spin((0, 1, 0), head_[2])))
    put("jaw", turned("jaw", None, spin((1, 0, 0), jaw)))
    put("tail", turned("tail", None, spin((1, 0, 0), tail_)))
    for s, n in ((1, "L"), (-1, "R")):
        fy, fz, toes = (feet or {}).get(n, (0.0, 0.0, 0.0))
        hip = (world["DEF-hips"] @ hips.inverted()) @ mirror(HIP, s)
        foot = mirror(FOOT, s) + V((0, fy, fz))
        l1, l2 = (HOCK - HIP).length, (FOOT - HOCK).length
        d = foot - hip
        dist = min(d.length, (l1 + l2) * 0.999)
        d.normalize()
        foot = hip + d * dist
        k = (l1 * l1 - l2 * l2 + dist * dist) / (2 * dist)
        bend = V((0, 1, 0)) - d * d.y
        hock = hip + d * k + bend.normalized() * math.sqrt(max(0.0, l1 * l1 - k * k))
        put("thigh." + n, aim(hip, hock, "thigh." + n))
        put("shank." + n, aim(hock, foot, "shank." + n))
        fm = spin((1, 0, 0), toes).to_matrix().to_4x4() @ ARM.data.bones["foot." + n].matrix_local.to_3x3().to_4x4()
        fm.translation = foot
        put("foot." + n, fm)
        # arms: (droop, sweep back, twist), the same for the forearm and the hand
        a = (arms or {}).get(n, arms.get("both") if arms else None) or STUMP
        def way(q):
            return spin((0, 0, 1), s * q[1]) @ spin((0, 1, 0), s * q[0]) @ spin((1, 0, 0), q[2])
        put("arm." + n, turned("arm." + n, None, way(a[0])))
        put("burnt." + n, turned("burnt." + n, None, Quaternion()), max(burnt, 0.001))
        put("plume." + n, turned("plume." + n, None, Quaternion()), max(grown, 0.001))
        put("fore." + n, turned("fore." + n, None, way(a[1])), max(grown if far is None else far, 0.001))
        put("hand." + n, turned("hand." + n, None, way(a[2])))


NONE = (0, 0, 0)
STUMP = ((56, 30, 12), NONE, NONE)


def clip(name, secs, keys, step=3):
    """keys: a function of 0..1 that gives the arguments of a pose."""
    act = bpy.data.actions.new(name)
    ARM.animation_data_create()
    ARM.animation_data.action = act
    last = round(secs * FPS)
    for f in list(range(0, last, step)) + [last]:
        pose(f, **keys(f / last))
    track = ARM.animation_data.nla_tracks.new()
    track.name = name
    track.strips.new(name, 0, act).name = name
    track.mute = True
    ARM.animation_data.action = None


def wave(t, n=1, off=0.0):
    return math.sin(2 * math.pi * (n * t + off))


def smooth(a, b, t):
    k = max(0.0, min(1.0, (t - a) / (b - a)))
    return k * k * (3 - 2 * k)


def stumps(lift=0.0, tremble=0.0):
    return {"L": ((56 - lift + tremble, 30, 12), NONE, NONE), "R": ((52 - lift - tremble, 35, 12), NONE, NONE)}


def idle(t):
    b = wave(t, 2)
    return dict(down=0.052 + 0.006 * b, pitch=8, roll=1.2 * wave(t), sway=0.012 * wave(t), chest=5 + 1.3 * b, neck_=(9 + 2.5 * wave(t, 1, 0.2) - 1.2 * b, 7 * wave(t, 1, 0.1), 0), head_=(-9 + 2 * wave(t, 1, 0.45), 5 * wave(t, 1, 0.3), 3 * wave(t, 1, 0.6)), tail_=1.5 * b, arms=stumps(1.5 * b, 0.8 * wave(t, 3)))


def talk(t):
    o = abs(wave(t, 5)) * (0.45 + 0.55 * abs(wave(t, 1.0, 0.13)))
    return dict(down=0.045, pitch=7, chest=3 + 1.5 * wave(t, 1), neck_=(2 + 4 * wave(t, 1, 0.1), 4 * wave(t, 1, 0.35), 0), head_=(-5 + 4 * wave(t, 2, 0.2), 3 * wave(t, 1, 0.55), 4 * wave(t, 1)), jaw=9 * o, tail_=0.0, arms=stumps(4 + 4 * wave(t, 1, 0.2)))


REACH = 0.27


def walk(t):
    feet = {}
    for n, off in (("L", 0.0), ("R", 0.5)):
        u = (t + off) % 1.0
        if u < 0.64: # on the ground: goes back as fast as he goes on
            feet[n] = (-REACH + 2 * REACH * u / 0.64, 0.0, 0.0)
        else:
            k = (u - 0.64) / 0.36
            feet[n] = (REACH - 2 * REACH * smooth(0, 1, k), 0.115 * math.sin(math.pi * k), 26 * math.sin(math.pi * k) - 8 * math.sin(math.pi * max(0.0, k * 2 - 1)))
    side = -wave(t, 1, 0.07) # over the foot that carries him
    return dict(down=0.055 + 0.014 * wave(t, 2, 0.05), sway=-0.045 * side, roll=3.6 * side, yaw=3.0 * wave(t, 1, 0.25), pitch=7, chest=5 + 2.0 * wave(t, 2, 0.1), neck_=(10 + 6 * wave(t, 2, 0.15), -2.5 * wave(t, 1, 0.25), 0), head_=(-11 - 5 * wave(t, 2, 0.12), 0, -2.5 * side), tail_=3 * wave(t, 2), feet=feet, arms=stumps(4 * side + 3, 2 * wave(t, 2)))


def bow(t):
    return dict(down=0.10 + 0.008 * wave(t), fwd=0.03, pitch=11, chest=9 + 1.2 * wave(t), neck_=(20 + 2 * wave(t, 1, 0.2), 3 * wave(t, 1, 0.1), 0), head_=(9, 0, 0), arms=stumps(-6))


def crouch(t):
    return dict(down=0.17, pitch=4, chest=5 + 1.2 * wave(t, 3), neck_=(-6, 8 * wave(t), 0), head_=(6, 10 * wave(t, 1, 0.1), 0), arms=stumps(-10, 2 * wave(t, 6)))


HIGH = ((-24, -4, -6), (-10, -2, 0), (-10, 4, 0))
OPEN = ((-9, -2, -4), (-4, 0, 0), (-4, 2, 0))


def between(a, b, k):
    return tuple(tuple(p + (q - p) * k for p, q in zip(x, y)) for x, y in zip(a, b))


def grow(t):
    first = smooth(0.0, 0.16, t) * (1 - smooth(0.2, 0.42, t)) # a shiver; he looks at his side
    k = smooth(0.24, 0.92, t)
    arm = between(STUMP, HIGH, smooth(0.30, 0.95, t))
    return dict(down=0.05 * (1 - k), pitch=8 - 17 * k, chest=5 - 12 * k, neck_=(9 - 25 * k, 34 * first, 0), head_=(-9 + 5 * k + 10 * first, 26 * first, 0), jaw=12 * smooth(0.6, 0.85, t), tail_=-10 * k, arms={"both": between(arm, (tuple(3 * first * wave(t, 14) for _ in range(3)),) * 3, 0) if first < 0.05 else ((arm[0][0] + 3 * first * wave(t, 12), arm[0][1], arm[0][2]), arm[1], arm[2])}, grown=smooth(0.16, 0.56, t), far=smooth(0.40, 0.90, t), burnt=1 - smooth(0.16, 0.44, t))


def spread(t):
    b = wave(t)
    a = between(OPEN, HIGH, 0.72 + 0.28 * b)
    return dict(down=0.0, pitch=-9 + b, chest=-7, neck_=(-16 + 2 * b, 4 * wave(t, 1, 0.2), 0), head_=(-4, 3 * wave(t, 1, 0.3), 0), tail_=-10 + 2 * b, arms={"both": a}, grown=1.0, burnt=0.0)


TUCK = {"L": (0.42, 0.42, -60.0), "R": (0.42, 0.42, -60.0)}


def flap(t):
    # the arm leads, the forearm and the hand come after it; quicker down than up
    p = 2 * math.pi * t
    a, f, h = (math.sin(p + 0.35 * math.sin(p) - d) for d in (0.0, 0.55, 1.05))
    fold = max(0.0, math.cos(p - 0.3 + math.pi)) # drawn in on the way up
    arm = ((-2 - 32 * a, 4 + 6 * fold, -6 * math.cos(p)), (6 * fold - 18 * f, 14 * fold, 0), (10 * fold - 20 * h, 16 * fold, 0))
    return dict(down=0.03 * math.sin(p + 0.9), pitch=18, chest=8, neck_=(-8 + 2 * math.sin(p), 0, 0), head_=(-16, 0, 0), tail_=22 + 5 * math.sin(p + 0.5), feet=TUCK, arms={"both": arm}, grown=1.0, burnt=0.0)


def glide(t):
    b = wave(t)
    return dict(pitch=18, chest=8, roll=2 * wave(t, 1, 0.2), neck_=(-8, 5 * b, 0), head_=(-16, 4 * b, 0), tail_=22, feet=TUCK, arms={"both": ((-7 - 2 * b, 2, 0), (-4 - 2 * b, 2, 0), (-8 - 4 * b, 4, 0))}, grown=1.0, burnt=0.0)


# ------------------------------------------------------------------ all together
def build(called, form, clips, to):
    """Mesh, rig and clips of one bird, and out to the file."""
    global ARM
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = FPS
    form()
    me = bpy.data.meshes.new(called)
    pts, polys, cols, ws = [], [], [], []
    for p, c, w in faces:
        base = len(pts)
        pts += p; ws += w; cols.append(c)
        polys.append(list(range(base, base + len(p))))
    me.from_pydata(pts, [], polys)
    at = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
    for poly, c in zip(me.polygons, cols):
        for i in poly.loop_indices:
            at.data[i].color = (*c, 1.0)
    mat = bpy.data.materials.new(called)
    mat.use_nodes = True
    mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.86
    me.materials.append(mat)
    body = bpy.data.objects.new(called, me)
    bpy.context.collection.objects.link(body)
    arm = bpy.data.armatures.new("Rig")
    ARM = bpy.data.objects.new("Rig", arm)
    bpy.context.collection.objects.link(ARM)
    bpy.context.view_layer.objects.active = ARM
    bpy.ops.object.mode_set(mode="EDIT")
    for n, (a, b, parent) in BONES.items():
        e = arm.edit_bones.new(n)
        e.head, e.tail = a, b
        if parent:
            e.parent = arm.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    for n in BONES:
        body.vertex_groups.new(name=n)
    for i, w in enumerate(ws):
        for n, k in w.items():
            if k > 0:
                body.vertex_groups[n].add([i], k, "REPLACE")
    body.parent = ARM
    body.modifiers.new("Rig", "ARMATURE").object = ARM
    for name, secs, how, step in clips:
        clip(name, secs, how, step)
    bpy.ops.export_scene.gltf(filepath=to, export_format="GLB", export_animations=True, export_animation_mode="NLA_TRACKS", export_vertex_color="ACTIVE", export_all_vertex_colors=True, export_force_sampling=True, export_optimize_animation_size=False)
    print("OK", sum(len(p) - 2 for p in polys), "triangles,", len(BONES), "bones")


def whole():
    trunk(); tail(); neck(); head(); collar()
    for s, n in ((1, "L"), (-1, "R")):
        leg(s, n); wing(s, n)


if __name__ == "__main__":
    build("Vulture", whole, (("idle", 5.0, idle, 4), ("talk", 4.0, talk, 4), ("walk", 1.0, walk, 2), ("bow", 4.0, bow, 4), ("crouch", 3.0, crouch, 4), ("grow", 4.5, grow, 4), ("spread", 3.2, spread, 4), ("flap", 1.3, flap, 2), ("glide", 3.0, glide, 4)), sys.argv[-1])
