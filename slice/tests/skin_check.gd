extends SceneTree
## Compares every point of the new Angada on our bones with the same point of his own file, in the same moment of a clip.
## godot --headless -s res://slice/tests/skin_check.gd


static func points(mi: MeshInstance3D, pose: Callable) -> Array:
	var out := []
	for k in mi.mesh.get_surface_count():
		var a := mi.mesh.surface_get_arrays(k)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var b: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var per := b.size() / v.size()
		for i in v.size():
			var p := Vector3.ZERO
			var sum := 0.0
			for q in per:
				var ww := w[i * per + q]
				if ww > 0.0:
					p += (pose.call(b[i * per + q]) as Transform3D) * v[i] * ww
					sum += ww
			out.append([p, k, b[i * per], sum])
	return out


func _init() -> void:
	await process_frame
	var model := (load(AngadaLook.MODEL) as PackedScene).instantiate() as Node3D
	var skel: Skeleton3D = SliceActor._find(model, "Skeleton3D")
	root.add_child(model)
	var anim := AnimationPlayer.new()
	model.add_child(anim)
	anim.add_animation_library("", AngadaLook.clips(skel))
	var out := PolyAngada.body(skel, "res://slice/poly/cast/angada.json")
	SliceTrialAngada.dress(skel, anim, skel.get_meta("trial"))
	var scene := (load(SliceTrialAngada.FILE) as PackedScene).instantiate()
	root.add_child(scene)
	var their: Skeleton3D = SliceActor._find(scene, "Skeleton3D")
	var player: AnimationPlayer = SliceActor._find(scene, "AnimationPlayer")
	var whole: Transform3D = (skel.get_meta("trial") as Dictionary).whole
	var mm: MeshInstance3D = null
	for m: MeshInstance3D in SliceActor._all(scene, "MeshInstance3D"):
		if m.skin:
			mm = m
	for clip in ["rest", "Idle", "Meditate_Breathe"]:
		if clip == "rest":
			skel.reset_bone_poses(); their.reset_bone_poses()
		else:
			var a := anim.get_animation(clip)
			for i in a.get_track_count():
				var b := skel.find_bone(str(a.track_get_path(i)).get_slice(":", 1))
				if a.track_get_type(i) == Animation.TYPE_ROTATION_3D: skel.set_bone_pose_rotation(b, a.rotation_track_interpolate(i, 0.0))
				else: skel.set_bone_pose_position(b, a.position_track_interpolate(i, 0.0) * skel.motion_scale)
			SliceTrialAngada._pose(their, player.get_animation(clip), 0.0)
		var mine := points(out, func(j: int) -> Transform3D: return skel.get_bone_global_pose(skel.find_bone(out.skin.get_bind_name(j))) * out.skin.get_bind_pose(j))
		var his := points(mm, func(j: int) -> Transform3D:
			var q := their.find_bone(mm.skin.get_bind_name(j)) if mm.skin.get_bind_name(j) != &"" else mm.skin.get_bind_bone(j)
			return whole * their.get_bone_global_pose(q) * mm.skin.get_bind_pose(j))
		var apart: Vector3 = skel.get_bone_global_pose(skel.find_bone("DEF-hips")).origin - whole * their.get_bone_global_pose((skel.get_meta("trial") as Dictionary).have["DEF-hips"]).origin
		var far := {}
		var most := {}
		for i in mine.size():
			var d: float = (mine[i][0] as Vector3).distance_to(his[i][0] + apart)
			var n := String(out.skin.get_bind_name(mine[i][2]))
			most[n] = maxf(most.get(n, 0.0), d)
			if d > 0.02:
				far[n] = far.get(n, 0) + 1
		print(clip, ": ", mine.size(), " points, more than 2 cm off: ", far)
		var names := most.keys()
		names.sort_custom(func(x, y): return most[x] > most[y])
		print("   most: ", ", ".join(names.slice(0, 12).map(func(n): return "%s %.3f" % [n, most[n]])))
		print("   weights that do not add up: ", mine.filter(func(x): return absf(x[3] - 1.0) > 0.02).size(), " / ", his.filter(func(x): return absf(x[3] - 1.0) > 0.02).size())
	quit()
