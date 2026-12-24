extends SceneTree
## Film strips of creatures moving, to judge the animation by eye:
##   xvfb-run -a godot --rendering-driver vulkan -s res://slice/tests/creature_sheet.gd -- only=boar,bear [clip=walk] [frames=8]
## For every clip: a row from the side, and a row from the front. Saved as shots/creatures/<kind>_<clip>.jpg

const W := 1600


func _initialize() -> void:
	_run()


func _arg(n: String, d: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(n + "="):
			return a.substr(n.length() + 1)
	return d


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("res://shots/creatures")
	for k in _arg("only", "").split(",", false):
		await _sheet(k)
	quit()


func _sheet(kind: String) -> void:
	var n := int(_arg("frames", "8"))
	for clip in _clips(kind):
		if _arg("clip", clip) != clip:
			continue
		var world := Node3D.new()
		root.add_child(world)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-50, 30, 0)
		sun.light_energy = 1.3
		world.add_child(sun)
		var we := WorldEnvironment.new()
		we.environment = Environment.new()
		we.environment.background_mode = Environment.BG_COLOR
		we.environment.background_color = Color(0.55, 0.65, 0.55)
		we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		we.environment.ambient_light_color = Color.WHITE
		we.environment.ambient_light_energy = 0.7
		world.add_child(we)
		var poses: Array[Node3D] = []
		var room := AABB()
		for i in n:
			var c := _pose(world, kind, clip, float(i) / n)
			poses.append(c)
		print("length ", clip, " ", snappedf(poses[0].anim.get_animation(clip).length, 0.01))
		await process_frame
		await process_frame
		for c in poses:
			room = _room(c) if c == poses[0] else room.merge(_room(c))
		var side := maxf(room.size.z, maxf(room.size.x, room.size.y)) * 1.08
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.near = 0.01
		cam.far = side * 40.0
		world.add_child(cam)
		var cell := W / n
		root.size = Vector2i(W, cell * 2)
		cam.size = side * 2.0
		var mid := room.get_center()
		# from the side, the nose to the right; from the front below it
		var out := Image.create(W, cell * 2, false, Image.FORMAT_RGB8)
		for v in 2:
			for i in n:
				var x := (i - (n - 1) / 2.0) * side
				poses[i].position = Vector3(0, 0, x) if v == 0 else Vector3(x, 0, 0)
			cam.look_at_from_position(mid + (Vector3(-side * 12.0, side * 1.0, 0) if v == 0 else Vector3(0, side * 1.0, side * 12.0)), mid)
			for i in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			out.blit_rect(img, Rect2i(0, cell / 2, W, cell), Vector2i(0, v * cell))
		out.save_jpg("res://shots/creatures/%s_%s.jpg" % [kind, clip], 0.9)
		print("sheet ", kind, " ", clip, " size ", room.size.snappedf(0.01), " low ", snappedf(room.position.y, 0.01))
		world.free()


## The space it takes up in this pose, read off its bones.
func _room(c: Node3D) -> AABB:
	var r := AABB()
	var first := true
	for s: Skeleton3D in c.find_children("*", "Skeleton3D", true, false):
		for i in s.get_bone_count():
			var p := s.global_transform * s.get_bone_global_pose(i).origin
			r = AABB(p, Vector3.ZERO) if first else r.expand(p)
			first = false
	# the skin can reach well past the bones: at least the size written down for it
	var known: Array = SliceCreature.facts((c as SliceCreature).kind).get("size", [])
	if known.size() == 3 and not first:
		var full := Vector3(known[0], known[1], known[2])
		r = r.merge(AABB(r.get_center() - full / 2.0, full))
	if first:
		for m: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false):
			var b := m.global_transform * m.get_aabb()
			r = b if first else r.merge(b)
			first = false
	return r.grow(r.size.length() * 0.06)


func _clips(kind: String) -> Array:
	return SliceCreature.clips_of(kind)


func _pose(world: Node3D, kind: String, clip: String, k: float) -> Node3D:
	var c := SliceCreature.make(kind)
	world.add_child(c)
	c.pose(clip, k)
	return c
