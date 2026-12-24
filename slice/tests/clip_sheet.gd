extends Node3D
## Lays a clip out as a strip of pictures, to choose and time moves quickly.
##   godot --rendering-driver vulkan res://slice/tests/clip_sheet.tscn -- Spear_Thrust[:yaw[:weapon[:from:to]]] ...
## Each strip: sixteen moments of the clip, saved as shots/clips/<clip>_<yaw>.jpg

const TILE := Vector2i(250, 290)
const SHOTS := 16


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/clips")
	get_window().size = TILE
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.5, 0.54, 0.58)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.8, 0.9)
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 25, 0)
	add_child(sun)
	var fl := MeshInstance3D.new()
	fl.mesh = PlaneMesh.new()
	fl.mesh.size = Vector2(20, 20)
	add_child(fl)
	var m: Node3D = (load(AngadaLook.MODEL) as PackedScene).instantiate()
	add_child(m)
	SliceLevel.quality = 0
	AngadaLook.dress(m)
	var sk: Skeleton3D = SliceActor._find(m, "Skeleton3D")
	var ap := AnimationPlayer.new()
	m.add_child(ap)
	ap.add_animation_library("", AngadaLook.clips(sk))
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var look := AngadaLook.new()
	sk.add_child(look)
	var arms: Node = null
	if ResourceLoader.exists("res://slice/arsenal.gd"):
		arms = load("res://slice/arsenal.gd").new()
		add_child(arms)
		arms.setup(sk)
	else:
		AngadaLook.arm_him(sk)
	var cam := Camera3D.new()
	cam.fov = 24
	add_child(cam)
	cam.current = true
	for a in OS.get_cmdline_user_args():
		var p := a.split(":")
		if not ap.has_animation(p[0]):
			print("no clip ", p[0])
			continue
		var yaw := deg_to_rad(float(p[1]) if p.size() > 1 else 40.0)
		if arms and p.size() > 2:
			arms.draw(p[2])
		var length := ap.get_animation(p[0]).length
		var t0 := float(p[3]) if p.size() > 3 else 0.0
		var t1 := float(p[4]) if p.size() > 4 else length
		var sheet := Image.create(TILE.x * 8, TILE.y * SHOTS / 8, false, Image.FORMAT_RGB8)
		cam.position = Vector3(sin(yaw) * 6.6, 1.9, cos(yaw) * 6.6)
		cam.look_at(Vector3(0, 1.15, 0))
		ap.play(p[0])
		for i in SHOTS:
			look.step(0.05)
			ap.seek(lerpf(t0, t1, i / float(SHOTS - 1)), true)
			await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(img, Rect2i(Vector2i.ZERO, TILE), Vector2i((i % 8) * TILE.x, (i / 8) * TILE.y))
		sheet.save_jpg("res://shots/clips/%s_%s.jpg" % [p[0], p[1] if p.size() > 1 else "40"], 0.85)
		print("%s  %.2f s, impact %.2f" % [p[0], length, AnimLib.hit_times.get(p[0], -1.0)])
	get_tree().quit()
