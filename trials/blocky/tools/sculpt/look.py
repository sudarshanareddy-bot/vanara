"""Quick clay picture of a mesh from three sides (Cycles, processor only)."""
import bpy, math
from mathutils import Vector
def scene(objs_at, cam, target, lens=70, res=(1200, 900), out="/tmp/l.png", samples=24, sun=(50, 0, 40), bg=(0.55, 0.62, 0.68)):
    S = bpy.context.scene
    S.render.engine = "CYCLES"; S.cycles.samples = samples; S.cycles.use_denoising = False
    S.render.resolution_x, S.render.resolution_y = res
    S.view_settings.view_transform = "AgX"
    w = bpy.data.worlds.new("w"); S.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (*bg, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 0.7
    L = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN")); L.data.energy = 4; L.data.angle = 0.15; L.data.color = (1, .82, .62)
    L.rotation_euler = [math.radians(a) for a in sun]; S.collection.objects.link(L)
    c = bpy.data.objects.new("c", bpy.data.cameras.new("c")); c.data.lens = lens; c.location = cam
    c.rotation_euler = (Vector(target) - Vector(cam)).to_track_quat("-Z", "Y").to_euler(); S.collection.objects.link(c); S.camera = c
    S.render.filepath = out; bpy.ops.render.render(write_still=True)
