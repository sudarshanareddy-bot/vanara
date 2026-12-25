"""The green parrot in whose shape Shuka spies: a ring-necked parakeet of India, in flat planes.

Half as large again as a true one, for he must be seen from high above; shuka means parrot.
Forms and helpers: vulture.py. In the rest pose he flies; folded wings are a shape of their own.

  /opt/bpyenv/bin/python tools/animals/parrot.py slice/assets/wildlife/parrot.glb"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import vulture as v
from vulture import V, blade, face, loft, mix, shade, wave

GREEN, LIGHT, DEEP = (0.22, 0.52, 0.16), (0.45, 0.66, 0.24), (0.10, 0.31, 0.13)
BLUE, BEAK, RING, ROSE = (0.10, 0.36, 0.42), (0.70, 0.12, 0.08), (0.07, 0.07, 0.08), (0.78, 0.36, 0.38)
FOOT, EYE = (0.45, 0.42, 0.38), (0.05, 0.03, 0.03)
v.DARK = DEEP
v.RNG = random.Random(4)
RNG = v.RNG

SH, EL, WR, TIP = V((0.05, -0.07, 0.03)), V((0.16, -0.05, 0.035)), V((0.28, -0.10, 0.035)), V((0.35, -0.08, 0.035))
B = {
    "root": (V((0, 0, -0.1)), V((0, 0, 0)), None),
    "DEF-hips": (V((0, 0.06, 0)), V((0, -0.02, 0)), "root"),
    "DEF-spine.003": (V((0, -0.02, 0)), V((0, -0.12, 0.01)), "DEF-hips"),
    "DEF-neck": (V((0, -0.12, 0.01)), V((0, -0.155, 0.03)), "DEF-spine.003"),
    "DEF-head": (V((0, -0.155, 0.03)), V((0, -0.155, 0.09)), "DEF-neck"),
    "jaw": (V((0, -0.19, 0.015)), V((0, -0.215, 0.0)), "DEF-head"),
    "tail": (V((0, 0.13, 0.0)), V((0, 0.40, 0.0)), "DEF-hips"),
}
for s, n in ((1, "L"), (-1, "R")):
    B["leg." + n] = (v.mirror(V((0.03, 0.05, -0.05)), s), v.mirror(V((0.03, 0.05, -0.11)), s), "DEF-hips")
    B["fold." + n] = (v.mirror(SH, s), v.mirror(SH + V((0, 0.1, 0)), s), "DEF-spine.003")
    B["arm." + n] = (v.mirror(SH, s), v.mirror(EL, s), "DEF-spine.003")
    B["fore." + n] = (v.mirror(EL, s), v.mirror(WR, s), "arm." + n)
    B["hand." + n] = (v.mirror(WR, s), v.mirror(TIP, s), "fore." + n)


def trunk_weight(p):
    k = max(0.0, min(1.0, (0.03 - p.y) / 0.08))
    return {"DEF-hips": 1 - k, "DEF-spine.003": k}


def body():
    R = [(0.17, 0.0, 0.018, 0.016), (0.11, 0.0, 0.045, 0.042), (0.04, -0.004, 0.066, 0.066), (-0.03, -0.006, 0.072, 0.074), (-0.09, 0.0, 0.062, 0.064), (-0.13, 0.012, 0.048, 0.050), (-0.155, 0.022, 0.046, 0.047)]
    loft([(V((0, y, z)), w, h, (0, -1, 0.1)) for y, z, w, h in R], 9, lambda j, i: shade(mix(GREEN, LIGHT, abs(i - 4) < 2)), trunk_weight)
    for r in range(8): # breast and back laid in tiles
        t = 0.6 + r * 0.62
        i = min(int(t), len(R) - 2); f = t - i
        y, z, w, h = (p + (q - p) * f for p, q in zip(R[i], R[i + 1]))
        for k in range(10):
            a = 2 * math.pi * (k + 0.5 * (r % 2)) / 10
            out = V((math.sin(a), 0, math.cos(a)))
            p = V((out.x * w, y, z + out.z * h))
            c = mix(GREEN, LIGHT, max(0.0, -out.z) * 0.8) if out.z < 0.2 else mix(GREEN, DEEP, 0.25 * RNG.random())
            blade(p + out * 0.001, p + V((0, 0.055, 0)) + out * 0.004, out, 0.040, c, trunk_weight(p), edge=mix(c, LIGHT, 0.3), thick=0.0015)
    for i in range(7): # the long tail, blue in the middle
        a = (i - 3) * 0.10
        long = (0.17, 0.23, 0.31, 0.38, 0.31, 0.23, 0.17)[i]
        root = V((math.sin(a) * 0.05, 0.135, 0.002 * abs(i - 3)))
        blade(root, root + V((math.sin(a) * long * 0.7, long, -0.004 * abs(i - 3))), (0, 0, 1), 0.040, mix(GREEN, BLUE, 1 - abs(i - 3) / 3), "tail", edge=mix(BLUE, DEEP, 0.4), thick=0.0015, full=0.65)
    H = "DEF-head"
    loft([(V((0, y, z)), w, h, (0, -1, 0)) for y, z, w, h in ((-0.115, 0.022, 0.040, 0.040), (-0.14, 0.032, 0.052, 0.050), (-0.170, 0.036, 0.051, 0.048), (-0.198, 0.030, 0.034, 0.034))], 9, lambda j, i: shade(LIGHT if abs(i - 4) < 2 else mix(GREEN, LIGHT, 0.35)), H)
    for i in range(12): # the ring: black at the throat, rose at the nape
        a, b = 2 * math.pi * i / 12, 2 * math.pi * (i + 1) / 12
        q = [V((math.sin(t) * 0.0525 * k, y, 0.028 + math.cos(t) * 0.051 * k)) for t, k, y in ((a, 1.0, -0.124), (b, 1.0, -0.124), (b, 1.04, -0.136), (a, 1.04, -0.136))]
        out = V((math.sin((a + b) / 2), 0, math.cos((a + b) / 2)))
        if (q[1] - q[0]).cross(q[2] - q[0]).dot(out) < 0:
            q.reverse()
        face(q, shade(ROSE if math.cos((a + b) / 2) > 0.0 else RING), H)
    loft([(V((0, y, z)), w, h, d) for y, z, w, h, d in ((-0.190, 0.032, 0.021, 0.022, (0, -1, 0)), (-0.213, 0.029, 0.018, 0.021, (0, -1, -0.4)), (-0.229, 0.013, 0.011, 0.013, (0, -0.5, -1)), (-0.229, -0.006, 0.002, 0.002, (0, 0, -1)))], 7, BEAK, H)
    loft([(V((0, y, z)), w, h, (0, -1, 0)) for y, z, w, h in ((-0.187, 0.010, 0.015, 0.009), (-0.207, 0.006, 0.010, 0.007), (-0.217, 0.006, 0.003, 0.003))], 6, mix(BEAK, RING, 0.6), "jaw")
    for s in (1, -1):
        e, n = V((s * 0.0475, -0.176, 0.045)), V((s * 0.9, -0.42, 0.12)).normalized()
        r, u = n.cross(V((0, 0, 1))).normalized(), V((0, 0, 1))
        for rad, h, c in ((0.0105, 0.001, (0.62, 0.24, 0.12)), (0.0070, 0.0025, EYE)):
            ring = [e + n * h + r * math.cos(k * math.pi / 3) * rad + u * math.sin(k * math.pi / 3) * rad for k in range(6)]
            if (ring[1] - ring[0]).cross(ring[2] - ring[0]).dot(n) < 0:
                ring.reverse()
            face(ring, c, H)
    for s, n in ((1, "L"), (-1, "R")):
        g = v.mirror(V((0.03, 0.05, -0.05)), s)
        loft([(g + V((0, 0, 0.01)), 0.018, 0.020, (0, 0, -1)), (g + V((0, 0, -0.025)), 0.009, 0.010, (0, 0, -1)), (g + V((0, 0, -0.055)), 0.006, 0.006, (0, 0, -1))], 6, lambda j, i: shade(LIGHT if j == 0 else FOOT), "leg." + n)
        for a in (-0.3, 0.3, math.pi - 0.3, math.pi + 0.3):
            f = g + V((0, 0, -0.057))
            blade(f, f + V((math.sin(a) * 0.036, -math.cos(a) * 0.036, -0.004)), (0, 0, 1), 0.010, FOOT, "leg." + n, edge=RING, thick=0.003)
        # wings folded along the back
        for r in range(4):
            for k in range(4 - r // 2):
                p = v.mirror(V((0.058 - 0.010 * k, -0.085 + 0.052 * r, 0.018 + 0.017 * k)), s)
                out = V((s * (0.85 - 0.18 * k), 0, 0.35 + 0.18 * k))
                c = mix(GREEN, DEEP, 0.12 * r + 0.1 * k)
                blade(p + out * 0.010, p + out * 0.006 + V((-s * 0.012 * (r > 1), 0.085 + 0.03 * r, -0.004)), out, 0.038, c, "fold." + n, edge=mix(c, LIGHT, 0.25) if r < 2 else mix(DEEP, BLUE, 0.4), thick=0.002)
        for k in range(3):
            p = v.mirror(V((0.046 - 0.008 * k, 0.06, 0.022 + 0.010 * k)), s)
            blade(p, v.mirror(V((0.014, 0.235 - 0.02 * k, 0.012 + 0.004 * k)), s), (s * 0.7, 0, 0.7), 0.030, mix(DEEP, BLUE, 0.25 * k), "fold." + n, edge=RING, thick=0.002)
        # and spread
        A, F, Hd = ("%s.%s" % (q, n) for q in ("arm", "fore", "hand"))
        sh, el, wr, ha = (v.mirror(p, s) for p in (SH, EL, WR, TIP))
        for a, b, w, bone in ((sh, el, 0.016, A), (el, wr, 0.012, F), (wr, ha, 0.008, Hd)):
            d = (b - a).normalized()
            loft([(a - d * 0.01, w, w, d), (b, w * 0.75, w * 0.75, d)], 6, GREEN, bone)

        def quills(a, b, many, long, turn, bone, wide, z, col, edge):
            for i in range(many):
                k = (i + 0.5) / many
                t = turn[0] + (turn[1] - turn[0]) * k
                root = a.lerp(b, k) + V((0, 0.004, z + 0.001 * (i % 2)))
                blade(root, root + V((s * math.sin(t), math.cos(t), -0.03)) * (long[0] + (long[1] - long[0]) * k), (0, 0, 1), wide, col, bone, edge=edge, thick=0.0015, full=0.7)
        for z, k, w, c, e in ((0.0, 1.0, 0.036, mix(DEEP, BLUE, 0.35), RING), (0.007, 0.58, 0.032, GREEN, DEEP), (0.013, 0.30, 0.028, LIGHT, GREEN)):
            quills(sh, el, 4, (0.15 * k, 0.16 * k), (0.0, 0.08), A, w, z, c if k < 1 else mix(GREEN, DEEP, 0.6), e)
            quills(el, wr, 5, (0.165 * k, 0.19 * k), (0.08, 0.34), F, w, z, c, e)
            quills(wr, ha, 6, (0.23 * k, 0.25 * k), (0.45, 1.36), Hd, w * 0.9, z, c, e)


def pose(f, pitch=0.0, up=0.0, neck_=(0, 0), head_=(0, 0, 0), jaw=0.0, tail_=0.0, legs=0.0, fly=1.0, arms=((0, 0, 0),) * 3, roll=0.0):
    rig = v.ARM.pose.bones
    turns = {"DEF-hips": v.spin((0, 1, 0), roll) @ v.spin((1, 0, 0), -pitch), "DEF-neck": v.spin((0, 0, 1), neck_[1]) @ v.spin((1, 0, 0), neck_[0]),
             "DEF-head": v.spin((0, 0, 1), head_[1]) @ v.spin((1, 0, 0), head_[0]) @ v.spin((0, 1, 0), head_[2]), "jaw": v.spin((1, 0, 0), jaw), "tail": v.spin((1, 0, 0), tail_)}
    size = {}
    for s, n in ((1, "L"), (-1, "R")):
        turns["leg." + n] = v.spin((1, 0, 0), legs)
        size["fold." + n] = 1.0 - fly
        size["arm." + n] = fly
        for q, name in zip(arms, ("arm.", "fore.", "hand.")):
            turns[name + n] = v.spin((0, 0, 1), s * q[1]) @ v.spin((0, 1, 0), s * q[0]) @ v.spin((1, 0, 0), q[2])
    for name in B:
        b = rig[name]
        b.rotation_mode = "QUATERNION"
        rest = v.ARM.data.bones[name].matrix_local.to_quaternion()
        b.rotation_quaternion = rest.inverted() @ turns.get(name, v.Quaternion()) @ rest
        b.location = rest.inverted() @ V((0, 0, up)) if name == "DEF-hips" else V((0, 0, 0))
        b.scale = (max(size.get(name, 1.0), 0.001),) * 3
        for c in ("location", "rotation_quaternion", "scale"):
            b.keyframe_insert(c, frame=f)


SIT = 34.0


def idle(t):
    look = 28 * (v.smooth(0.1, 0.16, t) - v.smooth(0.42, 0.48, t)) - 34 * (v.smooth(0.55, 0.6, t) - v.smooth(0.88, 0.94, t))
    return dict(pitch=SIT + 1.2 * wave(t, 2), up=0.115, neck_=(8, look * 0.4), head_=(SIT - 22, look, 12 * wave(t, 1, 0.2)), tail_=21 + 3 * wave(t, 2), legs=SIT, fly=0.0)


def talk(t):
    return dict(pitch=SIT, up=0.115, neck_=(8 + 5 * wave(t, 2), 0), head_=(SIT - 22 + 6 * wave(t, 3), 8 * wave(t), 0), jaw=16 * abs(wave(t, 4)), tail_=21, legs=SIT, fly=0.0)


def hop(t):
    h = abs(math.sin(2 * math.pi * t))
    return dict(pitch=SIT - 14 * h, up=0.115 + 0.07 * h, neck_=(8, 0), head_=(SIT - 26 + 10 * h, 0, 0), tail_=21 - 14 * h, legs=SIT + 25 * h, fly=0.0)


def flap(t):
    p = 2 * math.pi * t
    a, f, h = (math.sin(p + 0.3 * math.sin(p) - d) for d in (0.0, 0.6, 1.15))
    fold = max(0.0, math.cos(p - 0.3 + math.pi))
    return dict(pitch=8, up=-0.016 * math.sin(p + 0.9), neck_=(3, 0), head_=(6, 0, 0), tail_=-3 - 5 * math.sin(p + 0.4), legs=75, arms=((-4 - 42 * a, 3 + 8 * fold, -8 * math.cos(p)), (8 * fold - 20 * f, 20 * fold, 0), (12 * fold - 24 * h, 24 * fold, 0)))


def glide(t):
    return dict(pitch=5, roll=5 * wave(t), neck_=(3, 0), head_=(4, 8 * wave(t, 1, 0.2), 0), tail_=-2, legs=75, arms=((-10 - 2 * wave(t, 2), 2, 0), (3, 4, 0), (4, 8, 0)))


if __name__ == "__main__":
    v.BONES = B
    v.pose = pose
    v.build("Parrot", body, (("idle", 4.0, idle, 3), ("talk", 2.0, talk, 2), ("hop", 0.7, hop, 1), ("flap", 0.36, flap, 1), ("glide", 2.4, glide, 4)), sys.argv[-1])
