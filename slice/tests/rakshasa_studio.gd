extends Node3D
## Plain studio pictures of the rakshasas, to judge them without the jungle.
##   godot --rendering-driver vulkan res://slice/tests/rakshasa_studio.tscn -- [size=1600x700] [game] [name=x] body:right:left:clip:time[:yaw] ...
## "game": from the game's own height and distance. Pictures go to shots/rakshasa/.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/rakshasa")
	var size := Vector2i(1600, 700)
	var as_game := false
	var tag := "line"
	var who := []
	var close := 0.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("size="):
			size = Vector2i(int(a.substr(5).split("x")[0]), int(a.substr(5).split("x")[1]))
		elif a == "game":
			as_game = true
		elif a.begins_with("name="):
			tag = a.substr(5)
		elif a.begins_with("close="):
			close = float(a.substr(6))
		elif ":" in a:
			who.append(a.split(":"))
	get_window().size = size
	var env := WorldEnvironment.new()
	var e := Environment.new()
	env.environment = e
	var sky := Sky.new()
	var ps := ProceduralSkyMaterial.new()
	ps.sky_top_color = Color(0.32, 0.5, 0.78)
	ps.sky_horizon_color = Color(0.75, 0.78, 0.75)
	ps.ground_bottom_color = Color(0.14, 0.18, 0.09)
	ps.ground_horizon_color = Color(0.4, 0.45, 0.35)
	sky.sky_material = ps
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.2, 0.3, 0.14)
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.ambient_light_energy = 0.8
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.glow_enabled = true
	e.glow_intensity = 0.5
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 32, 0)
	sun.light_color = Color(1.0, 0.93, 0.8)
	sun.light_energy = 1.7
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30
	add_child(sun)
	var fl := MeshInstance3D.new()
	fl.mesh = PlaneMesh.new()
	fl.mesh.size = Vector2(80, 80)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.17, 0.25, 0.08)
	gm.roughness = 1.0
	fl.material_override = gm
	add_child(fl)
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var players := []
	var x: float = 0.0
	var tall := 0.0
	for w in who:
		if SliceVanara.LOOKS.has(w[0]): # chapala:::Idle:0.5:20
			var v := SliceVanara.new()
			add_child(v)
			v.setup(w[0])
			v.near(close > 0.0 or not as_game)
			v.anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			v.anim.play(w[3])
			v.anim.seek(float(w[4]), true)
			tall = maxf(tall, 1.6)
			x += 0.0 if players.is_empty() else 0.8
			v.position.x = x
			x += 0.8
			v.rotation_degrees.y = float(w[5]) if w.size() > 5 else 0.0
			players.append(v)
			continue
		var m: Node3D = (load(SliceRakshasa.DIR + w[0] + ".glb") as PackedScene).instantiate()
		add_child(m)
		var sk: Skeleton3D = SliceActor._find(m, "Skeleton3D")
		var h := sk.get_bone_global_rest(sk.find_bone("DEF-head")).origin.y * 1.12
		tall = maxf(tall, h)
		SliceRakshasa.dress(SliceActor._all(m, "MeshInstance3D"), w[0], Color.WHITE)
		if w[1] != "":
			SliceRakshasa.give(sk, w[1], "R", h / 1.9)
		if w[2] != "":
			SliceRakshasa.give(sk, w[2], "L", h / 1.9)
		var ap := AnimationPlayer.new()
		m.add_child(ap)
		ap.add_animation_library("", SliceRakshasa.clips(sk, w[0]))
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		ap.play(w[3])
		ap.seek(float(w[4]), true)
		var half := h * 0.5
		if not players.is_empty():
			x += half
		m.position.x = x
		x += half
		m.rotation_degrees.y = float(w[5]) if w.size() > 5 else 0.0
		players.append(m)
	var mid: float = (players[0].position.x + players[-1].position.x) / 2.0
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	if as_game:
		cam.fov = 40
		var p := deg_to_rad(49.0)
		cam.position = Vector3(mid, 1.1 + sin(p) * 10.5, cos(p) * 10.5)
		cam.look_at(Vector3(mid, 1.1, 0))
	elif close > 0.0:
		cam.fov = 30
		cam.position = Vector3(mid + close * 0.3, tall * 0.98, close)
		cam.look_at(Vector3(mid, tall * 0.9, 0))
	else:
		cam.fov = 28
		var aspect := float(size.x) / size.y
		var wide := maxf(x + 0.6, tall * (1.35 if who.size() > 1 else 1.75) * aspect)
		var dist := wide / aspect / 2.0 / tan(deg_to_rad(14.0))
		cam.position = Vector3(mid, tall * 0.62 + dist * 0.12, dist)
		cam.look_at(Vector3(mid, tall * 0.54, 0))
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/rakshasa/%s.jpg" % tag, 0.92)
	print("shot ", tag)
	get_tree().quit()
