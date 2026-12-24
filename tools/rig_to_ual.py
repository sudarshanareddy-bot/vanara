"""Rig any T-pose humanoid mesh to the Quaternius UAL1 skeleton, so every
Vanara animation plays on it. Runs inside Blender's Python (pip install bpy).

  python rig_to_ual.py -- <mesh.blend|.obj|.fbx|.glb> <out.glb> [--albedo a.png]
      [--normal n.png] [--height 1.83] [--mesh-name NAME]

Steps: load the UAL1 rig, load the mesh, stand it on the ground facing the
same way as the rig, scale it to the rig's height, stretch the arm bones to
the mesh's arm span, bind with automatic (heat) weights, export .glb with
the same "Rig/Skeleton3D" layout as UAL1 so the clips can be shared.
"""
import os
import sys

import bpy
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
UAL = os.path.join(HERE, "..", "slice", "assets", "anim", "UAL1.glb")


def arg(name, default=None):
    if name in sys.argv:
        return sys.argv[sys.argv.index(name) + 1]
    return default


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    src, out = a[0], a[1]
    height = float(arg("--height", "1.83"))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=UAL)
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for o in list(bpy.data.objects):
        if o.type == "MESH":
            bpy.data.objects.remove(o)
    before = set(bpy.data.objects)
    ext = os.path.splitext(src)[1].lower()
    if ext == ".blend":
        name = arg("--mesh-name")
        with bpy.data.libraries.load(src) as (df, dt):
            dt.objects = [n for n in df.objects if (name is None or n == name)]
        for o in dt.objects:
            if o is not None and o.type == "MESH":
                bpy.context.scene.collection.objects.link(o)
    elif ext == ".obj":
        bpy.ops.wm.obj_import(filepath=src)
    elif ext == ".fbx":
        bpy.ops.import_scene.fbx(filepath=src)
    else:
        bpy.ops.import_scene.gltf(filepath=src)
    meshes = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
    for o in [o for o in bpy.data.objects if o not in before and o.type != "MESH"]:
        bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action="DESELECT")
    for m in meshes:
        m.parent = None
        m.select_set(True)
        bpy.context.view_layer.objects.active = m
    if len(meshes) > 1:
        bpy.ops.object.join()
    body = bpy.context.view_layer.objects.active
    body.name = "Body"
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    # stand on the ground, centred, scaled to rig height
    pts = [body.matrix_world @ v.co for v in body.data.vertices]
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    s = height / (mx.z - mn.z)
    for v in body.data.vertices:
        v.co = (v.co - Vector(((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, mn.z))) * s
    span = (mx.x - mn.x) * s
    # stretch arm bones so elbows and wrists land on the mesh
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    eb = rig.data.edit_bones
    rig_span = max(b.tail.x for b in eb) - min(b.tail.x for b in eb)
    k = span / rig_span
    for b in eb:
        if any(t in b.name for t in ("shoulder", "upper_arm", "forearm", "hand", "f_", "thumb")):
            b.head.x *= k
            b.tail.x *= k
    bpy.ops.object.mode_set(mode="OBJECT")
    # material
    albedo = arg("--albedo")
    if albedo:
        mat = bpy.data.materials.new("BodyMat")
        mat.use_nodes = True
        nt = mat.node_tree
        bsdf = nt.nodes.get("Principled BSDF")
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = bpy.data.images.load(albedo)
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
        nrm = arg("--normal")
        if nrm:
            nt2 = nt.nodes.new("ShaderNodeTexImage")
            nt2.image = bpy.data.images.load(nrm)
            nt2.image.colorspace_settings.name = "Non-Color"
            nm = nt.nodes.new("ShaderNodeNormalMap")
            nt.links.new(nt2.outputs["Color"], nm.inputs["Color"])
            nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
        bsdf.inputs["Roughness"].default_value = 0.75
        body.data.materials.clear()
        body.data.materials.append(mat)
    # bind with heat weights
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    empty = sum(1 for v in body.data.vertices if len(v.groups) == 0)
    print("RIGGED", body.name, "verts", len(body.data.vertices), "unweighted", empty, "span", round(span, 2), "arm k", round(k, 2))
    # keep only rig + body, no animations (the game shares UAL clips)
    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act)
    rig.animation_data_clear()
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    rig.select_set(True)
    bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_animations=False)
    print("WROTE", out)


main()
