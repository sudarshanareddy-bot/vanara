extends SceneTree
## Contact sheet of how every animal moves, to eyeball it: a row is one way of
## moving, from left to right through one step or wing beat.
##   xvfb-run -a godot --rendering-driver vulkan -s res://slice/tests/wildlife_sheet.gd -- only=myna
## Saves shots/slice/wildlife_<name>.jpg

const COLS := 8
## name -> [height of the picture in metres, rows of [what, gait, graze] or [clip]]
const SHEETS := {
	"myna": [1.5, [["wing beat", 1.0, 1.0], ["half", 1.0, 0.4], ["glide", 1.0, 0.0], ["sits", 0.0, 0.0]]],
	"chital": [5.6, [["walk", 1.0, 0.0], ["run", 2.0, 0.0], ["graze", 0.0, 1.0]]],
	"blackbuck": [5.6, [["walk", 1.0, 0.0], ["run", 2.0, 0.0], ["graze", 0.0, 1.0]]],
	"macaque": [3.0, [["walk", 1.0, 0.0], ["run", 2.0, 0.0], ["sit", 0.0, 0.0]]],
	"dhole": [6.0, []], "eagle": [16.0, []], "elephant": [16.0, []],
}


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("res://shots/slice")
	root.size = Vector2i(1600, 900)
	var only := "".join(Array(OS.get_cmdline_user_args()).filter(func(a): return a.begins_with("only="))).trim_prefix("only=")
	for name in SHEETS:
		if only != "" and not name in only.split(","):
			continue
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
		cam.size = SHEETS[name][0]
		world.add_child(cam)
		cam.look_at_from_position(Vector3(12, 7, 12), Vector3.ZERO)
		var scene: PackedScene = load("res://slice/assets/wildlife/%s.glb" % name)
		var rows: Array = SHEETS[name][1]
		if rows.is_empty():
			var probe := scene.instantiate()
			rows = Array((probe.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer).get_animation_list()).filter(func(c): return name != "elephant" or "walk" in c or "dle" in c or "Run" in c).map(func(c): return [c])
			probe.free()
		print(name, " ", rows)
		var wide: float = cam.size * 16.0 / 9.0
		for r in rows.size():
			for i in COLS:
				var n := scene.instantiate() as Node3D
				world.add_child(n)
				n.position = cam.global_basis.x * (i - (COLS - 1) * 0.5) * wide / COLS - cam.global_basis.y * ((r + 0.7) / rows.size() - 0.5) * cam.size
				n.rotation.y = 0.9 if name in ["myna", "eagle"] else 2.2 # birds from the front, the rest from the side
				if r % 2 == 1 and name == "myna" or i % 2 == 1 and name == "eagle":
					n.rotation.y = 2.4
				if rows[r].size() == 1:
					var ap := n.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
					if name == "eagle":
						SliceWildlife.soften(ap)
					if name != "elephant":
						SliceWildlife.paint(n, name)
					ap.play(rows[r][0])
					ap.seek(ap.get_animation(rows[r][0]).length * i / COLS, true)
					ap.pause()
					continue
				var body := n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
				body.material_override = SliceWildlife.puppet(body, name)
				body.set_instance_shader_parameter("phase", TAU * i / COLS)
				body.set_instance_shader_parameter("gait", rows[r][1])
				body.set_instance_shader_parameter("graze", rows[r][2])
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("res://shots/slice/wildlife_%s.jpg" % name, 0.9)
		world.free()
	quit()
