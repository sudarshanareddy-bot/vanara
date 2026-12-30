extends Node
## How fast the game draws on one graphics setting, always from the same places, and what each thing costs.
##   godot -- --blocky old-world --slice-speed level=playground grade=0 [size=3440x1440] [parts] [out=/tmp] [at=x,z,yaw_x,z,yaw]
## beside=hanuman_old,hanuman [many=1,6]: what a body costs when it stands beside Angada, once and six times.
## "parts": one thing after another is switched off, to see what it costs. No --fixed-fps, and no other game open.

var o := {"size": "3440x1440", "out": "/tmp", "at": ""}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var main := get_parent()
	main.films = false
	await main._begin()
	main.hud.fade.color.a = 0.0
	main.hud.visible = false
	var lv: SliceLevel = main.level
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	get_window().mode = Window.MODE_WINDOWED
	get_window().borderless = true
	get_window().size = Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
	get_window().position = Vector2i.ZERO
	var rid := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	lv.hero.input_enabled = false
	var places := [[lv.hero.position.x, lv.hero.position.z, 0.0]]
	if o.at != "":
		places = Array(String(o.at).split("_")).map(func(q): return Array(q.split_floats(",")))
	for i in places.size():
		var p: Array = places[i]
		lv.hero.mover.place(lv.ground([p[0], p[1]]) + Vector3(0, 0.1, 0))
		lv.hero.position = lv.hero.mover.pos
		lv.hero.facing = deg_to_rad(p[2])
		lv.snap_camera()
		await get_tree().create_timer(2.0).timeout
		await _measure("grade %d place %d" % [SliceLevel.quality, i], rid)
		get_viewport().get_texture().get_image().save_jpg("%s/speed_%d_%d.jpg" % [o.out, SliceLevel.quality, i], 0.9)
		if o.has("beside"):
			await _beside(lv, rid, i)
		if "parts" in OS.get_cmdline_user_args() and i == 0:
			await _parts(lv, rid)
	get_tree().quit()


func _measure(what: String, rid: RID, secs := 2.0) -> void:
	for i in 8:
		await get_tree().process_frame
	var t0 := Time.get_ticks_usec()
	var n := 0
	var card := 0.0
	var cpu := 0.0
	while Time.get_ticks_usec() - t0 < secs * 1e6:
		await get_tree().process_frame
		n += 1
		card += RenderingServer.viewport_get_measured_render_time_gpu(rid)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
	print("SPEED %-28s %5.1f pictures a second, card %5.2f ms, cpu for drawing %5.2f ms, %d draw calls, %.2f M triangles" % [what, n * 1e6 / (Time.get_ticks_usec() - t0), card / n, cpu / n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6])


## Twice round, so that a slow moment of the computer does not speak for one body.
func _beside(lv: SliceLevel, rid: RID, place: int) -> void:
	for turn in 2:
		await _measure("nobody", rid)
		for who in o.beside.split(","):
			for many in o.get("many", "1,6").split(","):
				var them: Array[Node3D] = []
				for k in int(many):
					var f := PolyAngada.figure(who, "Idle", [], true)
					lv.add_child(f)
					var a := TAU * (k + 0.5) / 6.0
					var at: Vector3 = lv.hero.position + Vector3(cos(a), 0, sin(a)) * 1.8
					f.position = lv.ground([at.x, at.z])
					them.append(f)
				await get_tree().create_timer(0.5).timeout
				await _measure("%s x%s" % [who, many], rid)
				if turn == 0:
					get_viewport().get_texture().get_image().save_jpg("%s/beside_%d_%s_%s.jpg" % [o.out, place, who, many], 0.9)
				for f in them:
					f.queue_free()
				await get_tree().process_frame


func _parts(lv: SliceLevel, rid: RID) -> void:
	var env: Environment = lv.env
	var sun: DirectionalLight3D = lv.get_node("Sun")
	var vp := get_viewport()
	var plants := lv.get_children().filter(func(m): return m.has_meta("shades"))
	var tries := {
		"no shadows": [func(): sun.shadow_enabled = false, func(): sun.shadow_enabled = true],
		"no mist": [func(): env.volumetric_fog_enabled = false, func(): env.volumetric_fog_enabled = true],
		"no glow": [func(): env.glow_enabled = false, func(): env.glow_enabled = true],
		"no contact shade": [func(): env.ssao_enabled = false, func(): env.ssao_enabled = SliceLevel.quality > 1],
		"no smooth edges": [func(): vp.msaa_3d = Viewport.MSAA_DISABLED, func(): vp.msaa_3d = Viewport.MSAA_2X],
		"no grass": [func(): lv.meadow.hide(), func(): lv.meadow.show()],
		"no plants": [func(): plants.map(func(m): m.hide()), func(): plants.map(func(m): m.show())],
		"drawn at 0.6": [func(): vp.scaling_3d_scale = 0.6, func(): vp.scaling_3d_scale = 1.0],
	}
	for k in tries:
		tries[k][0].call()
		await _measure(k, rid, 1.2)
		tries[k][1].call()
