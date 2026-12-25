extends Node
## Pictures of the hours and weathers from the game camera (shots/sky/).
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-sky [skies=day/clear,night/rain] [at=x,z_x,z]
##       [size=960x540] [tag=a] [film=4 every=2] [fight] [turn=night/clear] [flash]
## film: seconds of moving pictures of each instead of one still. fight: some
## rakshasas stand near him. turn: the sky changes to this while it films.
## low: from near the ground, with the sky in the picture.
## flash: a still in the middle of a stroke of lightning.


func _ready() -> void:
	var size := Vector2i(960, 540)
	var spots: Array = [Vector2(1.5, 9)]
	var skies := PackedStringArray(["day/clear", "day/rain", "day/monsoon", "day/mist", "morning/mist", "evening/clear", "dusk/clear", "night/clear", "night/rain"])
	var tag := ""
	var film := 0.0
	var every := 2
	var turn := ""
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("size="):
			size = Vector2i(int(a.substr(5).split("x")[0]), int(a.substr(5).split("x")[1]))
		if a.begins_with("skies="):
			skies = a.substr(6).split(",")
		if a.begins_with("tag="):
			tag = a.substr(4) + "_"
		if a.begins_with("film="):
			film = float(a.substr(5))
		if a.begins_with("every="):
			every = int(a.substr(6))
		if a.begins_with("turn="):
			turn = a.substr(5)
		if a.begins_with("at="):
			spots = Array(a.substr(3).split("_")).map(func(q): return Vector2(float(q.split(",")[0]), float(q.split(",")[1])))
	DirAccess.make_dir_recursive_absolute("res://shots/sky")
	get_window().size = size
	var main := get_parent()
	await main._begin()
	main.hud.visible = false
	main.hud.fade.color.a = 0.0
	var lv: SliceLevel = main.level
	var h := lv.hero
	h.input_enabled = false
	h.max_hp = 1e6
	h.hp = 1e6
	for k in spots.size():
		var p: Vector2 = spots[k]
		h.mover.place(Vector3(p.x, lv.height_at(p.x, p.y), p.y))
		h.position = h.mover.pos
		h.facing = 0.6
		if "fight" in args:
			for i in 3:
				var d := lv._spawn(["grunt", "archer", "scout"][i], h.position + Vector3(3.0 - i * 2.2, 0, 3.4 + i * 0.5), "extra", false)
				d.stand_guard()
				d.facing = PI + 0.5
		for s in skies:
			var q := s.split("/")
			lv.plan.d.sky = {"time": q[0], "weather": q[1], "changes": []}
			lv.weather.show_now(q[0], q[1])
			RenderingServer.render_loop_enabled = false
			for i in 40:
				await get_tree().process_frame
			lv.snap_camera()
			lv.weather._flash = -1.0
			lv.weather._bolt_t = 99.0
			if "flash" in args:
				lv.weather._flash = 0.75 - 0.30
			RenderingServer.render_loop_enabled = true
			var name_ := "%s%s_%d" % [tag, s.replace("/", "_"), k]
			lv.set_process(true)
			if turn != "":
				lv.plan.d.sky = {"time": turn.split("/")[0], "weather": turn.split("/")[1], "changes": []}
			for i in maxi(4, int(film * 24.0)):
				RenderingServer.render_loop_enabled = film == 0.0 or i % every >= every - 2
				await get_tree().process_frame
				if film > 0.0 and i % every == every - 1:
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_jpg("res://shots/sky/%s_%04d.jpg" % [name_, i], 0.92)
			if "low" in args: # from near the ground, to judge the sky itself
				lv.set_process(false)
				lv.cam.look_at_from_position(h.position + Vector3(-3, 1.6, -4), h.position + Vector3(6, 5.0, 8))
				for i in 4:
					await get_tree().process_frame
			if film == 0.0:
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg("res://shots/sky/%s.jpg" % name_, 0.93)
			print("shot ", name_, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()
