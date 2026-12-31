extends Node
## Freezes people of the game in a pose and writes them out as plain triangles, for tools/look/statues.py to cut in stone.
##   godot --headless res://tools/look/statues.tscn -- out=/tmp/st_obj [clips]

## name: who, clip, moment of it, bones turned further by hand {bone: [axis x, y, z, degrees]}
const LIST := {
	"guardian": ["soldier", "Polearm_Idle", 0.5], "guardian2": ["sugriva", "Sword_Idle", 0.4], "maiden": ["maid1", "Idle_Talking", 0.2], "maiden2": ["maid2", "Idle", 0.6], "vanara": ["vali", "Idle", 0.6],
	"king": ["citizen1", "Walk_Formal", 0.25], "offering": ["maid2", "Idle", 0.6]}
## Bones aimed by hand (the person looks to +z, the left side is +x): [bone, its child, where it points, what lies outward of it, where that points].
const AIMS := {"offering": [["DEF-upper_arm.L", "DEF-forearm.L", Vector3(0.30, -0.80, 0.46)], ["DEF-forearm.L", "DEF-hand.L", Vector3(-0.30, 0.28, 0.90)], ["DEF-hand.L", "DEF-f_middle.01.L", Vector3(-0.16, 0.12, 1.0), "DEF-thumb.02.L", Vector3(1, 0.2, 0)],
	["DEF-upper_arm.R", "DEF-forearm.R", Vector3(-0.30, -0.80, 0.46)], ["DEF-forearm.R", "DEF-hand.R", Vector3(0.30, 0.28, 0.90)], ["DEF-hand.R", "DEF-f_middle.01.R", Vector3(0.16, 0.12, 1.0), "DEF-thumb.02.R", Vector3(-1, 0.2, 0)]]}


func _ready() -> void:
	var out := "/tmp/st_obj"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	for name in LIST:
		if "only=" in " ".join(OS.get_cmdline_user_args()) and not "only=" + name in OS.get_cmdline_user_args():
			continue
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
		for a: Array in AIMS.get(name, []):
			_aim(sk, a)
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
			if b == null: # a loose part (jewels, a tail) whose skin the engine has not taken up: bent by hand
				b = _bent(m, sk)
				print("by hand: ", m.name)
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


func _aim(sk: Skeleton3D, a: Array) -> void:
	var b := sk.find_bone(a[0])
	if b < 0:
		for i in sk.get_bone_count():
			printraw(sk.get_bone_name(i), " ")
		get_tree().quit()
		return
	var at := func(i: int) -> Vector3: return sk.get_bone_global_pose(i).origin
	var turn := func(q: Quaternion) -> void:
		var g := sk.get_bone_global_pose(b)
		g.basis = Basis(q) * g.basis
		sk.set_bone_global_pose(b, g)
		sk.force_update_all_bone_transforms()
	var to: Vector3 = (a[2] as Vector3).normalized()
	var now: Vector3 = at.call(sk.find_bone(a[1])) - at.call(b)
	turn.call(Quaternion(now.normalized(), to))
	if a.size() > 3:
		var side: Vector3 = at.call(sk.find_bone(a[3])) - at.call(b)
		side = (side - to * side.dot(to)).normalized()
		var want: Vector3 = ((a[4] as Vector3) - to * (a[4] as Vector3).dot(to)).normalized()
		turn.call(Quaternion(to, side.signed_angle_to(want, to)))
	print(a[0], " at ", at.call(b), " end ", at.call(sk.find_bone(a[1])))


func _bent(m: MeshInstance3D, sk: Skeleton3D) -> Mesh:
	var out := ArrayMesh.new()
	var way := m.global_transform.affine_inverse() * sk.global_transform
	var bones: Array[Transform3D] = []
	for i in m.skin.get_bind_count():
		var b := m.skin.get_bind_bone(i)
		if b < 0:
			b = sk.find_bone(m.skin.get_bind_name(i))
		bones.append(way * sk.get_bone_global_pose(b) * m.skin.get_bind_pose(i))
	for s in m.mesh.get_surface_count():
		var arr := m.mesh.surface_get_arrays(s)
		var v: PackedVector3Array = arr[0]
		var w: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var n: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var per := n.size() / v.size()
		for i in v.size():
			var p := Vector3.ZERO
			for k in per:
				if w[i * per + k] > 0.0:
					p += bones[n[i * per + k]] * v[i] * w[i * per + k]
			v[i] = p
		var plain := []
		plain.resize(Mesh.ARRAY_MAX)
		plain[0] = v
		plain[Mesh.ARRAY_INDEX] = arr[Mesh.ARRAY_INDEX]
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plain)
	return out
