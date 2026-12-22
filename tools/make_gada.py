"""Angada's gada (mace): a ribbed, onion-shaped gold head on a dark wood shaft.
  python tools/make_gada.py <out.glb>
Grip is at the origin, the shaft runs along +Y in Godot (+Z here)."""
import sys, math
import bpy
bpy.ops.wm.read_factory_settings(use_empty=True)


def mat(name, col, metal, rough):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*col, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    return m


def lathe(name, prof, m, seg=64, ribs=0, depth=0.0):
    vs, fs = [], []
    for r, z, k in prof:
        for i in range(seg):
            a = math.tau * i / seg
            rr = r * (1 - depth * k * (1 - abs(math.cos(a * ribs / 2)) ** .7)) if ribs else r
            vs.append((rr * math.cos(a), rr * math.sin(a), z))
    for j in range(len(prof) - 1):
        for i in range(seg):
            q = (i + 1) % seg
            fs.append((j * seg + i, j * seg + q, (j + 1) * seg + q, (j + 1) * seg + i))
    me = bpy.data.meshes.new(name)
    me.from_pydata(vs, [], fs)
    me.materials.append(m)
    me.shade_smooth()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)


gold = mat("Gold", (.42, .25, .07), 1, .38)
wood = mat("Shaft", (.09, .035, .02), 0, .5)
lathe("Shaft", [(0, -.28, 0), (.019, -.28, 0), (.017, 0, 0), (.02, .55, 0)], wood, 20)
ring = lambda z, r, w: [(r * .7, z - w, 0), (r, z - w * .6, 0), (r * 1.08, z, 0), (r, z + w * .6, 0), (r * .7, z + w, 0)]
lathe("Pommel", [(0, -.335, 0), (.022, -.325, 0), (.034, -.30, 0), (.026, -.275, 0), (.02, -.262, 0)], gold, 24)
for z in (-.12, .12, .3):
    lathe("Band", ring(z, .024, .014), gold, 24)
head = []
for i in range(29):
    t = i / 28
    r = .135 * math.sin(math.pi * min(1, t * .93 + .07)) ** .62 * (1 - .12 * t)
    head.append((max(r, .02), .50 + .25 * t, math.sin(math.pi * t) ** .5))
lathe("Head", head, gold, 128, 10, .2)
lathe("Collar", ring(.49, .05, .025), gold, 32)
lathe("Finial", [(.055, .735, 0), (.06, .75, 0), (.035, .765, 0), (.028, .775, 0), (.036, .79, 0), (.022, .81, 0), (.008, .84, 0), (0, .87, 0)], gold, 32)
bpy.ops.export_scene.gltf(filepath=sys.argv[1], export_format="GLB")
