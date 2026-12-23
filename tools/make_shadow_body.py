"""A light copy of Angada's body that only casts his shadow.

python3 -I tools/make_shadow_body.py slice/assets/angada/angada.glb slice/assets/angada/angada_shadow.glb

The full body has 133,000 triangles and was drawn again for every shadow
layer. The shadow keeps its shape with a twentieth of that.
"""
import bpy  # must come first: it brings bmesh along
import bmesh
import sys

src, out = sys.argv[-2:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
body = bpy.data.objects["Angada"]
for o in list(bpy.data.objects):
    if o.type == "MESH" and o != body:
        bpy.data.objects.remove(o)
while body.data.uv_layers:
    body.data.uv_layers.remove(body.data.uv_layers[0])
body.data.materials.clear()
bm = bmesh.new()
bm.from_mesh(body.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
bm.to_mesh(body.data)
bm.free()
bpy.context.view_layer.objects.active = body
m = body.modifiers.new("d", "DECIMATE")
m.ratio = 7000 / len(body.data.polygons)
bpy.ops.object.modifier_move_to_index(modifier="d", index=0)
bpy.ops.object.modifier_apply(modifier="d")
body.name = "Shadow"
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", export_animations=False)
print("OK", len(body.data.polygons))
