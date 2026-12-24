extends SceneTree
## Contact sheets of the still models in slice/assets/things, to judge size, direction and colour by eye:
##   xvfb-run -a godot --rendering-driver vulkan -s res://slice/tests/thing_sheet.gd -- [only=tent,raft]
## Each picture: seen from the front and a little above, front = towards us. The red post is as tall
## as Angada (1.9 m). Saved as shots/things/<name>.jpg

const DIR := "res://slice/assets/things/"
const SIZE := 480


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("res://shots/things")
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5)
	var names := Array(only.split(",", false))
	if names.is_empty():
		for f in DirAccess.get_files_at(DIR):
			if f.ends_with(".glb"):
				names.append(f.get_basename())
	root.size = Vector2i(SIZE, SIZE)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 35, 0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	root.add_child(we)
	var cam := Camera3D.new()
	cam.fov = 35
	root.add_child(cam)
	for n: String in names:
		var hold := Node3D.new()
		root.add_child(hold)
		var m: Node3D = (load(DIR + n + ".glb") as PackedScene).instantiate()
		hold.add_child(m)
		var room := AABB()
		for v: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			var b := v.global_transform * v.get_aabb()
			room = b if room.size == Vector3.ZERO else room.merge(b)
		var man := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.12, 1.9, 0.12)
		box.material = StandardMaterial3D.new()
		box.material.albedo_color = Color.RED
		man.mesh = box
		man.position = Vector3(room.end.x + 0.2, 0.95, 0)
		hold.add_child(man)
		var ground := MeshInstance3D.new()
		var pl := PlaneMesh.new()
		pl.size = Vector2.ONE * room.size.length() * 6.0
		ground.mesh = pl
		pl.material = StandardMaterial3D.new()
		pl.material.albedo_color = Color(0.32, 0.4, 0.26)
		hold.add_child(ground)
		var r := room.size.length() / 2.0
		cam.far = r * 20.0
		cam.near = r * 0.02
		cam.look_at_from_position(room.get_center() + Vector3(0.45, 0.4, 1.0).normalized() * r * 3.6, room.get_center())
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		img.save_jpg("res://shots/things/%s.jpg" % n, 0.9)
		print(n, " ", room.size.snappedf(0.01), " low ", snappedf(room.position.y, 0.01))
		hold.free()
	quit()
