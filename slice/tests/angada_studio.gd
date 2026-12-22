extends Node3D
## Plain studio shots of Angada in clips, to check the rig without the jungle.
##   godot --rendering-driver vulkan res://slice/tests/angada_studio.tscn -- [clip:time:yaw:distance:look_height ...]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/angada")
	get_window().size = Vector2i(700, 800)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.5, 0.54, 0.58)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.8, 0.9)
	env.environment.ambient_light_energy = 0.7
	env.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 25, 0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	add_child(sun)
	var fl := MeshInstance3D.new()
	fl.mesh = PlaneMesh.new()
	fl.mesh.size = Vector2(20, 20)
	add_child(fl)
	var m: Node3D = (load(AngadaLook.MODEL) as PackedScene).instantiate()
	add_child(m)
	SliceLevel.quality = 2
	AngadaLook.dress(m)
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var sk: Skeleton3D = SliceActor._find(m, "Skeleton3D")
	var ap := AnimationPlayer.new()
	m.add_child(ap)
	ap.add_animation_library("", AngadaLook.clips(sk))
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var look := AngadaLook.new()
	sk.add_child(look)
	AngadaLook.arm_him(sk)
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	cam.current = true
	var i := 0
	for a in OS.get_cmdline_user_args():
		var p := a.split(":")
		ap.play(p[0])
		ap.seek(0, true)
		look.speed = 1.0 if p[0] in ["Jog_Fwd", "Sprint"] else 0.0
		for k in 20:
			look.step(0.05)
			ap.seek(float(p[1]), true)
			await get_tree().process_frame
		var y := deg_to_rad(float(p[2]))
		var dist := 5.2 if p.size() < 4 else float(p[3])
		cam.position = Vector3(sin(y) * dist, 1.0 + dist * 0.13, cos(y) * dist)
		cam.look_at(Vector3(0, 1.0 if p.size() < 5 else float(p[4]), 0))
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shots/angada/st_%02d.png" % i)
		i += 1
	get_tree().quit()
