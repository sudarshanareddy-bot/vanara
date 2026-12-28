extends SceneTree
## Draws the little figures that walk on the chapter map, from the game's own bodies:
##   godot --resolution 320x320 -s tools/india_map/figures.gd      (needs a graphics driver)
## Makes slice/assets/ui/maps/figures.png: a sheet of 8 columns, 160 dots each. Rows: warrior,
## archer, brute (walking), Kumbhakarna awake; below them Kumbhakarna asleep, 640 x 320.

const CELL := 160
const WHO := [["r_warrior", "Walk", "khadga", 1.0], ["r_scout", "Jog_Fwd", "spear", 0.92], ["r_brute", "Zombie_Walk_Fwd", "club", 1.1], ["kumbhakarna", "Boss_Roar", "", 1.0]]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.size = Vector2i(CELL * 2, CELL * 2)
	root.add_child(view)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.6, 0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.92, 0.8)
	view.add_child(sun)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.8, 0.82, 0.95)
	e.ambient_light_energy = 0.75
	we.environment = e
	view.add_child(we)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	view.add_child(cam)
	var angada: GDScript = load("res://slice/poly/poly_angada.gd")
	var demon: GDScript = load("res://slice/poly/poly_demon.gd")
	var actor: GDScript = load("res://slice/actor.gd")
	var sheet := Image.create(CELL * 8, CELL * 6, false, Image.FORMAT_RGBA8)
	for r in WHO.size():
		var w: Array = WHO[r]
		var f: Node3D = angada.figure(w[0], w[1])
		view.add_child(f)
		if w[2] != "":
			demon.give(actor._find(f, "Skeleton3D"), w[2], "R")
		f.rotation.y = 0.9 if r < 3 else 0.2
		cam.size = 2.4
		cam.look_at_from_position(Vector3(0, 4.2, 6.0), Vector3(0, 1.12, 0))
		var an: AnimationPlayer = f.get_meta("anim")
		for i in 8:
			an.seek(an.current_animation_length * i / 8.0, true)
			an.pause()
			sheet.blit_rect(await _snap(view), Rect2i(0, 0, CELL, CELL), Vector2i(i * CELL, r * CELL))
		f.free()
	var k: Node3D = angada.figure("kumbhakarna", "Death01") # laid down
	view.add_child(k)
	var lie: AnimationPlayer = k.get_meta("anim")
	view.size = Vector2i(CELL * 8, CELL * 4)
	k.rotation.y = 1.2
	lie.seek(lie.current_animation_length - 0.02, true)
	lie.pause()
	cam.size = 1.95
	cam.look_at_from_position(Vector3(0, 5.0, 4.6), Vector3(0, 0.2, 0))
	sheet.blit_rect(await _snap(view), Rect2i(0, 0, CELL * 4, CELL * 2), Vector2i(0, CELL * 4))
	sheet.save_png("res://slice/assets/ui/maps/figures.png")
	quit()


func _snap(view: SubViewport) -> Image:
	for i in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	var im := view.get_texture().get_image()
	im.convert(Image.FORMAT_RGBA8)
	im.resize(im.get_width() / 2, im.get_height() / 2, Image.INTERPOLATE_LANCZOS)
	return im
