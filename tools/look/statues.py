"""Cuts the frozen people of statues.gd (/tmp/st_obj/*.tri) down to stone figures of about 3,500 faces, one metre high,
feet at 0, looking to -z: slice/assets/env/carved/statue_<name>.obj.   ~/bl/bin/python tools/look/statues.py"""
import glob, os
import numpy as np
try:
    import bpy
except ImportError:  # without Blender: pip install fast-simplification
    bpy = None

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../slice/assets/env/carved")
for f in sorted(glob.glob("/tmp/st_obj/*.tri")):
    name = os.path.basename(f)[:-4]
    v = np.fromfile(f, "<f4").reshape(-1, 3)
    v[:, [0, 2]] *= -1  # turned round
    v[:, 1] -= v[:, 1].min()
    v[:, [0, 2]] -= (v[:, [0, 2]].max(0) + v[:, [0, 2]].min(0)) / 2
    v /= v[:, 1].max()
    u, inv = np.unique(np.round(v, 4), axis=0, return_inverse=True)
    t = inv.reshape(-1, 3)
    t = t[(t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2])]
    if bpy is None:
        import fast_simplification
        w, k = fast_simplification.simplify(u.astype(np.float32), t.astype(np.int32), target_count=min(len(t), 4500))
        with open(os.path.join(OUT, f"statue_{name}.obj"), "w") as g:
            for q in w:
                g.write("v %.4f %.4f %.4f\n" % tuple(q))
            for a, b, c in k:
                g.write(f"f {a + 1} {c + 1} {b + 1}\n")
        print(name, len(t), "->", len(k))
        continue
    m = bpy.data.meshes.new(name)
    m.from_pydata(u.tolist(), [], t.tolist())
    o = bpy.data.objects.new(name, m)
    bpy.context.collection.objects.link(o)
    d = o.modifiers.new("d", "DECIMATE")
    d.ratio = min(1.0, 3500 / len(t))
    e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    e.calc_loop_triangles()
    with open(os.path.join(OUT, f"statue_{name}.obj"), "w") as g:
        for q in e.vertices:
            g.write("v %.4f %.4f %.4f\n" % tuple(q.co))
        for q in e.loop_triangles:
            a, b, c = q.vertices
            g.write(f"f {a + 1} {c + 1} {b + 1}\n")
    print(name, len(t), "->", len(e.loop_triangles), "wide", np.ptp(v[:, 0]).round(2))
