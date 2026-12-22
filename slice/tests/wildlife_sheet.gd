extends SceneTree
## Contact sheet of every wildlife clip, to eyeball the models:
##   xvfb-run -a godot --rendering-driver vulkan -s res://slice/tests/wildlife_sheet.gd
## Saves shots/slice/wildlife_<name>.png


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("res://shots/slice")
	root.size = Vector2i(1600, 900)
	for name in ["dhole", "eagle"]:
		var world := Node3D.new()
		root.add_child(world)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-50, 40, 0)
		world.add_child(sun)
		var we := WorldEnvironment.new()
		we.environment = Environment.new()
		we.environment.background_mode = Environment.BG_COLOR
		we.environment.background_color = Color(0.35, 0.45, 0.3)
		we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		we.environment.ambient_light_color = Color.WHITE
		we.environment.ambient_light_energy = 0.6
		world.add_child(we)
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 14.0
		world.add_child(cam)
		cam.look_at_from_position(Vector3(12, 14, 12), Vector3.ZERO)
		var scene: PackedScene = load("res://slice/assets/wildlife/%s.glb" % name)
		var probe := scene.instantiate()
		var clips := (probe.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).get_animation_list()
		probe.free()
		print(name, " ", clips)
		var right := cam.global_basis.x
		var down := Vector3(1, 0, 1).normalized()
		for i in clips.size() * 2:
			var n := scene.instantiate() as Node3D
			world.add_child(n)
			SliceWildlife.paint(n, name)
			n.position = right * (float(i % 6) - 2.5) * 4.2 + down * (float(i / 6) - 1.0) * 5.0
			var ap := n.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
			ap.play(clips[i / 2])
			ap.seek(ap.get_animation(clips[i / 2]).length * (0.05 if i % 2 == 0 else 0.55), true)
			ap.pause()
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://shots/slice/wildlife_%s.png" % name)
		world.free()
	quit()
