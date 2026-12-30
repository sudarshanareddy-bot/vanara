extends Node
## Freezes people of the game in a pose and writes them out as plain triangles, for tools/look/statues.py to cut in stone.
##   godot --headless res://tools/look/statues.tscn -- out=/tmp/st_obj [clips]

## name: who, clip, moment of it, bones turned further by hand {bone: [axis x, y, z, degrees]}
const LIST := {
	"guardian": ["soldier", "Polearm_Idle", 0.5], "guardian2": ["sugriva", "Sword_Idle", 0.4], "maiden": ["maid1", "Idle_Talking", 0.2], "maiden2": ["maid2", "Idle", 0.6], "vanara": ["vali", "Idle", 0.6],
	"king": ["citizen1", "Walk_Formal", 0.25]}


func _ready() -> void:
	var out := "/tmp/st_obj"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	for name in LIST:
		var l: Array = LIST[name]
		var f := PolyAngada.figure(l[0], l[1])
		add_child(f)
		var an: AnimationPlayer = f.get_meta("anim")
		if "clips" in OS.get_cmdline_user_args():
			print("CLIPS ", an.get_animation_list())
			break
		an.seek(l[2], true)
		await get_tree().process_frame
		an.pause()
		var sk: Skeleton3D = SliceActor._find(f, "Skeleton3D")
		sk.force_update_all_bone_transforms()
		if name == "guardian":
			var bones := []
			for i in sk.get_bone_count():
				bones.append(sk.get_bone_name(i))
			print("BONES ", bones)
		var file := FileAccess.open("%s/%s.tri" % [out, name], FileAccess.WRITE)
		var n := 0
		for m: MeshInstance3D in SliceActor._all(f, "MeshInstance3D"):
			if not m.visible or m.mesh == null:
				continue
			var b: Mesh = m.bake_mesh_from_current_skeleton_pose() if m.skin else m.mesh
			var where: Transform3D = m.global_transform
			for s in b.get_surface_count():
				var arr := b.surface_get_arrays(s)
				var v: PackedVector3Array = arr[0]
				var idx = arr[Mesh.ARRAY_INDEX]
				if idx != null and not idx.is_empty():
					for i in idx:
						_put(file, where * v[i])
					n += idx.size() / 3
				else:
					for p in v:
						_put(file, where * p)
					n += v.size() / 3
		file.close()
		print(name, " ", n)
		f.free()
	get_tree().quit()


func _put(f: FileAccess, v: Vector3) -> void:
	f.store_float(v.x)
	f.store_float(v.y)
	f.store_float(v.z)
