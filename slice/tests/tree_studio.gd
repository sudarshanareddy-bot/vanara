extends Node3D
## The trees of the jungle side by side on a lawn, to judge leaves and wind in half a minute, without building a level.
##   godot --rendering-driver vulkan --fixed-fps 24 res://slice/tests/tree_studio.tscn -- [kinds=k_mango,k_peepal] [cam=play|under|perch|close] [frames=1] [wind=1.0] [fight] [land] [from=20] [size=640x360] [tag=now]
## fight: the leaves between the camera and the first tree's foot open, as over a fight. land: he drops onto the first tree.
## Pictures: shots/trees/<tag>_%03d.jpg ; prints how many triangles and draw calls one picture took.

const EYES := {"play": [Vector3(0, 13.5, 17), Vector3(0, 3.5, 0)], "under": [Vector3(0, 1.8, 13), Vector3(0, 4.6, 0)], "perch": [Vector3(-9, 12, 9), Vector3(0, 7, 0)], "foot": [Vector3(0, 3.0, 10), Vector3(0, 2.6, 0)], "close": [Vector3(0, 7, 9), Vector3(0, 5.5, 0)]}


func _ready() -> void:
	RenderingServer.render_loop_enabled = false # needs --fixed-fps
	var o := {"kinds": "k_mango,k_banyan,k_peepal", "cam": "play", "frames": "1", "wind": "1.0", "size": "640x360", "tag": "now", "from": "20", "gap": "9.5", "tall": "9"}
	for a in OS.get_cmdline_user_args():
		o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	get_window().size = Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
	DirAccess.make_dir_recursive_absolute("res://shots/trees")
	for g in [["hero_chest", Vector3(0, -1000, 0), RenderingServer.GLOBAL_VAR_TYPE_VEC3], ["hero_room", 1.0, RenderingServer.GLOBAL_VAR_TYPE_FLOAT], ["crown_at", Vector4(), RenderingServer.GLOBAL_VAR_TYPE_VEC4], ["crown_give", Vector4(), RenderingServer.GLOBAL_VAR_TYPE_VEC4]]:
		RenderingServer.global_shader_parameter_add(g[0], g[2], g[1])
	SliceMood.declare()
	RenderingServer.global_shader_parameter_set("weather", Vector4(0, 0, float(o.wind), 0))
	_light()
	var lv := SliceLevel.new() # only for how it loads and tints plants
	lv.plan = SlicePlan.open("playground")
	var kinds: PackedStringArray = o.kinds.split(",")
	for n in kinds.size():
		var at := Vector3((n - (kinds.size() - 1) * 0.5) * float(o.gap), 0, 0)
		lv._mm_load(kinds[n])
		var e: Dictionary = lv._mm[kinds[n]][0]
		var tree := Node3D.new()
		tree.scale = Vector3.ONE * (float(o.tall) if kinds[n] in SliceLevel.TREES else 1.6) / e.h
		tree.position = at
		tree.rotation.y = n * 1.3
		add_child(tree)
		for part in e.parts:
			var mi := MeshInstance3D.new()
			mi.mesh = lv._see_through(part[0], kinds[n], lv._limbs(e.parts))
			mi.transform = part[1]
			tree.add_child(mi)
	var first := Vector3(-(kinds.size() - 1) * 0.5 * float(o.gap), 0, 0)
	var eye: Array = EYES[o.cam]
	var shift := first if o.cam in ["perch", "close", "foot"] or o.has("fight") else Vector3.ZERO
	var cam := Camera3D.new()
	cam.fov = 45
	add_child(cam)
	cam.look_at_from_position(eye[0] + shift, eye[1] + shift)
	cam.make_current()
	if o.has("fight"): # he stands behind the first tree
		RenderingServer.global_shader_parameter_set("fight_ring", Vector4(first.x, 0, first.z - 3.0, 1.2))
		RenderingServer.global_shader_parameter_set("hero_chest", first + Vector3(0, 1.1, -3.0))
	if o.has("behind"): # he stands close behind the first tree, and there is no fight
		RenderingServer.global_shader_parameter_set("hero_chest", first + Vector3(0, 1.1, -float(o.behind)))
	RenderingServer.render_loop_enabled = true
	var give := Vector3.ZERO
	var speed := Vector3.ZERO
	for i in int(o.from) + int(o.frames):
		if o.has("land"):
			if i == int(o.from) + 12:
				speed = Vector3(1.4, -5.0, 1.4)
			for k in 4: # the spring of canopy.gd
				speed += ((Vector3(0, -0.16, 0) - give) * 70.0 - speed * 5.0) / 96.0
				give += speed / 96.0
			RenderingServer.global_shader_parameter_set("crown_at", Vector4(first.x, 7.0, first.z, 3.5))
			RenderingServer.global_shader_parameter_set("crown_give", Vector4(give.x, give.y, give.z, 1.0))
		await get_tree().process_frame
		if i >= int(o.from):
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/trees/%s_%03d.jpg" % [o.tag, i - int(o.from)], 0.92)
	print("TREES %s: %d triangles, %d draw calls" % [o.tag, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	lv.free()
	get_tree().quit()


func _light() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.7, 0.85)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.72, 0.8)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_energy = 1.7
	sun.light_color = Color(1.0, 0.95, 0.84)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)
	var lawn := MeshInstance3D.new()
	lawn.mesh = PlaneMesh.new()
	lawn.mesh.size = Vector2(120, 120)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.3, 0.11)
	lawn.material_override = m
	add_child(lawn)
