"""Garuda, king of birds, the friend from the sky (Valmiki, Yuddha Kanda 50): gold of body, red of wing,
crowned, upright, in the strength of his years. Forms and helpers: vulture.py.

  /opt/bpyenv/bin/python tools/animals/garuda.py slice/assets/wildlife/garuda.glb"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vulture as v
from vulture import V, blade, face, loft, mix, shade, wave

v.RNG = random.Random(50)
v.BACK, v.SIDE, v.CHEST = (0.60, 0.31, 0.06), (0.74, 0.44, 0.09), (0.86, 0.62, 0.24)
v.DARK, v.DOWN, v.ASH = (0.46, 0.17, 0.09), (0.95, 0.80, 0.48), (0.80, 0.50, 0.14)
v.SKIN, v.WRINKLE = (0.96, 0.88, 0.70), (0.86, 0.66, 0.34)
v.BEAK, v.TIP, v.EYE = (0.90, 0.62, 0.16), (0.55, 0.26, 0.08), (0.10, 0.04, 0.02)
v.SHANK, v.CLAW = (0.88, 0.60, 0.18), (0.24, 0.12, 0.08)
v.RED, v.EMBER, v.WINE = (0.62, 0.15, 0.045), (0.84, 0.47, 0.08), (0.47, 0.07, 0.04)
v.GOLD = (0.90, 0.60, 0.12)
v.NECK = [(-0.38, 1.33, 0.170, 0.180), (-0.48, 1.365, 0.150, 0.155), (-0.57, 1.41, 0.130, 0.135), (-0.645, 1.475, 0.115, 0.118), (-0.70, 1.53, 0.105, 0.105), (-0.735, 1.575, 0.098, 0.095)]


def plumed_neck():
    N = v.NECK
    ways = [(0, -1, 0.1), (0, -1, 0.35), (0, -1, 0.6), (0, -0.8, 0.8), (0, -0.7, 0.9), (0, -0.6, 1)]
    loft([(V((0, q[0], q[1])), q[2], q[3], w) for q, w in zip(N, ways)], 10, lambda j, i: shade(v.SIDE), v.neck_weight, close=(False, True))
    for r in range(11):
        t = 0.1 + r * 0.45
        i = min(int(t), len(N) - 2); f = t - i
        y, z, w, h = (p + (q - p) * f for p, q in zip(N[i], N[i + 1]))
        d = V(ways[i]).lerp(V(ways[i + 1]), f).normalized()
        up = V((1, 0, 0)).cross(d).normalized()
        up = up if up.z > 0 else -up
        for k in range(12):
            a = 2 * math.pi * (k + 0.5 * (r % 2)) / 12
            out = V((math.sin(a), 0, 0)) + up * math.cos(a)
            p = V((0, y, z)) + V((math.sin(a) * w, 0, 0)) + up * math.cos(a) * h
            c = mix(v.SIDE, v.DOWN, 0.55 * max(0.0, -math.cos(a)) + 0.25 * v.RNG.random())
            blade(p + out * 0.002, p - d * 0.17 + out * 0.035, out, 0.075, c, v.neck_weight(p), edge=mix(c, v.EMBER, 0.6))


def head():
    first = len(v.faces)
    v.head()
    del v.faces[-6 * 8:] # no beard
    c = V((0, -0.74, 1.575))
    for k in range(first, len(v.faces)): # an eagle's head: larger, the beak shorter and higher
        pts, col, w = v.faces[k]
        new = []
        for p in pts:
            q = p - c
            q = V((q.x * 1.42, q.y * (1.42 if q.y > -0.14 else 1.42 * 0.62) - (0.0 if q.y > -0.14 else 0.0755), q.z * 1.42))
            new.append(c + q)
        v.faces[k] = (new, col, w)
    # his crown
    H = "DEF-head"
    b = V((0, -0.785, 1.70))
    up = V((0, 0.16, 1)).normalized()
    loft([(b + up * z, r, r, up) for z, r in ((-0.03, 0.092), (0.012, 0.098), (0.03, 0.088), (0.06, 0.090), (0.085, 0.070), (0.115, 0.072), (0.14, 0.052), (0.17, 0.052), (0.20, 0.028), (0.25, 0.020), (0.29, 0.002))], 10, lambda j, i: shade(v.GOLD if j % 2 else mix(v.GOLD, v.TIP, 0.35), 0.10), H)
    for k in range(10): # leaves of gold round it, a red stone in the first
        a = 2 * math.pi * (k + 0.5) / 10
        out = V((math.sin(a), -math.cos(a), 0))
        p = b + out * 0.092 + V((0, 0, 0.005))
        blade(p, p + out * 0.022 + up * (0.12 if k in (0, 9) else 0.085), out, 0.055, v.GOLD, H, edge=mix(v.GOLD, v.DOWN, 0.4))
    f = b + V((0, -0.106, 0.012))
    for k in range(6):
        p, q = (f + V((math.cos(t) * 0.020, 0, math.sin(t) * 0.026)) for t in (k * math.pi / 3, (k + 1) * math.pi / 3))
        tri = [p, q, f + V((0, -0.016, 0))]
        if (tri[1] - tri[0]).cross(tri[2] - tri[0]).y > 0:
            tri.reverse()
        face(tri, shade((0.70, 0.08, 0.08), 0.2), H)


def breast():
    """Two broad necklaces, lying on the feathers."""
    for y0, drop, wide, many in ((-0.44, 0.20, 0.205, 15), (-0.40, 0.33, 0.255, 17)):
        old = None
        for i in range(many):
            t = -1 + 2 * i / (many - 1)
            p = V((math.sin(t * 1.35) * wide, y0 + 0.022 - 0.085 * math.cos(t * 1.4) + 0.05 * abs(t), 1.36 - drop * math.cos(t * 1.45)))
            if old:
                d = (p - old).normalized()
                loft([(old, 0.013, 0.013, d), (p, 0.013, 0.013, d)], 5, lambda j, k: shade(v.GOLD, 0.14), "DEF-spine.003")
            if i % 2 == 0 and abs(t) < 0.8:
                blade(p + V((0, -0.012, 0)), p + V((0, -0.022, -0.062 - 0.03 * (abs(t) < 0.1))), (0, -1, 0.1), 0.036, v.GOLD, "DEF-spine.003", edge=(0.70, 0.10, 0.08))
            old = p


def form():
    v.trunk(); v.tail(); plumed_neck(); head(); breast()
    for s, n in ((1, "L"), (-1, "R")):
        first = len(v.faces)
        v.leg(s, n)
        a, b = v.mirror(v.HOCK, s), v.mirror(v.FOOT, s)
        for k in range(first, len(v.faces)): # an eagle's strong shanks and feet
            pts, col, w = v.faces[k]
            if "shank." + n in w[0]:
                d = (b - a).normalized()
                pts = [(a + d * (p - a).dot(d)) + (p - a - d * (p - a).dot(d)) * 1.9 for p in pts]
            elif "foot." + n in w[0]:
                pts = [V((b.x + (p.x - b.x) * 1.35, b.y + (p.y - b.y) * 1.35, p.z * 1.5)) for p in pts]
            v.faces[k] = (pts, col, w)
        v.wing(s, n)


LOW = ((8, 10, 0), (10, 14, 0), (14, 18, 0))


def stand(t):
    b = wave(t)
    a = v.between(LOW, v.OPEN, 0.25 + 0.12 * b)
    return dict(pitch=-9 + b, chest=-5, neck_=(-6 + b, 3 * wave(t, 1, 0.2), 0), head_=(0, 4 * wave(t, 1, 0.3), 0), tail_=-8, arms={"both": a}, grown=1.0, burnt=0.0)


def bends(t):
    """He bends over the two who lie before him, his wings spread above them."""
    b = wave(t)
    return dict(down=0.24, pitch=24 + b, chest=20, neck_=(34 + 4 * b, 6 * wave(t, 1, 0.2), 0), head_=(14, 0, 0), tail_=-4, arms={"both": v.between(v.OPEN, v.HIGH, 0.4 + 0.1 * b)}, grown=1.0, burnt=0.0)


if __name__ == "__main__":
    v.build("Garuda", form, (("idle", 4.0, stand, 4), ("bow", 4.0, bends, 4), ("spread", 3.2, v.spread, 4), ("flap", 1.5, v.flap, 2), ("glide", 3.0, v.glide, 4)), sys.argv[-1])
