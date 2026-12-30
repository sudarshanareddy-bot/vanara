extends SceneTree
## Seven boulders for the bridge of Rama, seen as the land is seen (land3d.gd): rocks.png, 96 dots each.
##   godot -s tools/india_map/rocks.gd      (needs a graphics driver)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	view.size = Vector2i(192, 192)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.62, -0.95, 0)
	sun.light_color = Color(1.0, 0.86, 0.66)
	sun.light_energy = 2.1
	view.add_child(sun)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.background_mode = Environment.BG_COLOR
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color(0.62, 0.74, 0.92)
	we.environment.ambient_light_energy = 0.55
	view.add_child(we)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	view.add_child(cam)
	var granite := StandardMaterial3D.new()
	granite.albedo_texture = load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg")
	granite.albedo_color = Color(0.66, 0.59, 0.52)
	granite.uv1_triplanar = true
	var sheet := Image.create(96 * 7, 96, false, Image.FORMAT_RGBA8)
	for n in 7:
		var m := MeshInstance3D.new()
		m.mesh = load("res://slice/assets/env/granite/boulder_%d.res" % n)
		m.material_override = granite
		view.add_child(m)
		var box := m.get_aabb()
		cam.size = maxf(box.size.x, box.size.z) * 1.22
		cam.look_at_from_position(box.get_center() + Vector3(0, cos(0.68), sin(0.68)) * 30.0, box.get_center(), Vector3(0, 0, -1))
		for i in 2:
			await process_frame
		await RenderingServer.frame_post_draw
		var im := view.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		im.resize(96, 96, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(im, Rect2i(0, 0, 96, 96), Vector2i(n * 96, 0))
		m.free()
	sheet.save_png("res://slice/assets/ui/maps/rocks.png")
	quit()
