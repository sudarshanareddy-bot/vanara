extends Node
## Pictures of any level from the play camera, from low behind him, or from far above.
## at=x,z,y: y metres above the ground (a gallery, a roof). cam=x:y:z:tx:ty:tz : from a place of your own, seen from him.
## to=<name>: into a folder of its own. Scenes that begin by themselves are cut short; scenes=1 lets them play.
##   godot --rendering-driver vulkan -- --slice-look level=<id> at=x,z;x,z [cam=usual,low,far] [size=960x540] [turn=45] [back=90] [done=step,step]
## Saved as shots/look/<n>_<cam>.jpg

func _ready() -> void:
	var o := {"at": "0,0", "cam": "usual", "size": "960x540", "turn": "45", "back": "90", "wait": "40", "to": ""}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	if o.to != "":
		o.to = "/" + o.to
	DirAccess.make_dir_recursive_absolute("res://shots/look" + o.get("to", ""))
	get_window().size = Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
	RenderingServer.render_loop_enabled = false
	var main := get_parent()
	main._begin()
	main.film.process_mode = Node.PROCESS_MODE_DISABLED
	var lv: SliceLevel = main.level
	for m in lv.missions: # done=a,b: these steps are over, and the hour is the one that follows them
		if m.id in o.get("done", "").split(",", false):
			m.done = true
	if o.has("done"):
		var due: Array = lv.weather.due()
		lv.weather.show_now(due[0], due[1])
	if o.has("heights"): # heights=x0,z0,x1,z1,step: how high the ground lies there, and nothing else (works headless)
		var q := Array(o.heights.split(",")).map(func(v): return int(v))
		for z in range(q[1], q[3] + 1, q[4]):
			print("z %4d " % z, " ".join(PackedStringArray(range(q[0], q[2] + 1, q[4]).map(func(x): return "%5.1f" % lv.height_at(x, z)))))
		get_tree().quit()
		return
	if o.has("quick"): # quick=1: Medium without its costly smoothing, for looking at a place without a graphics card
		lv.apply_quality(1)
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		lv.env.volumetric_fog_enabled = false
		RenderingServer.directional_shadow_atlas_set_size(1024, true)
	print("LOOK loaded after %.0f s" % (Time.get_ticks_msec() * 0.001))
	var own := Camera3D.new()
	own.fov = 45.0
	own.far = 1300.0
	add_child(own)
	if o.has("boss"): # boss=1: the fight with the boss of this level has begun
		lv.arena.told["intro"] = true
		lv.hero.mover.put(lv.ground([float(o.at.get_slice(",", 0)), float(o.at.get_slice(",", 1))])) if lv.hero.mover.has_method("put") else lv.hero.set("position", lv.ground([float(o.at.get_slice(",", 0)), float(o.at.get_slice(",", 1))]))
		lv._start_boss()
		lv.plan.d.sky = {"time": o.get("hour", "sunrise"), "weather": "clear", "changes": []}
		lv.weather.show_now(o.get("hour", "sunrise"), "clear")
	var n := 0
	for spot in o.at.split(";"):
		var at := lv.ground([float(spot.get_slice(",", 0)), float(spot.get_slice(",", 1))])
		if spot.get_slice_count(",") > 2:
			at.y += float(spot.get_slice(",", 2))
		for cam in o.cam.split(","):
			if cam == "usual":
				lv.cam.make_current()
			get_tree().root.disable_3d = true # in the cloud a frame without the 3D picture takes 35 ms, not 2 s
			RenderingServer.render_loop_enabled = false # only the last pictures are drawn: many times quicker without a card
			for i in int(o.wait):
				if lv.in_scene() and not o.has("scenes"): # a scene that begins by itself would take the picture (scenes=1: let it)
					lv.played.stop()
					lv.cam.make_current()
				if i == int(o.wait) - 4:
					RenderingServer.render_loop_enabled = true
					get_tree().root.disable_3d = false
				lv.hero.mover.put(at) if lv.hero.mover.has_method("put") else lv.hero.set("position", at)
				if i == int(o.wait) - 6:
					for x in lv.extras: # lamps that take their time to catch
						if x.has_method("settle"):
							x.settle()
							if "tell" in OS.get_cmdline_user_args() and x.has_method("tell"):
								print("LOOK ", x.tell())
				if i == 3 and cam == "usual":
					lv.views.snap() # the picture of the camera area he stands in
				if i == 3 and o.has("twin") and lv.gifts is SlicePowers: # twin=1: the twin stands beside him, grown to his second step
					if not "ashvins" in lv.gifts.have:
						lv.gifts.have.append("ashvins")
					lv.gifts.at = lv.gifts.have.find("ashvins")
					lv.gifts.grow("ashvins", 2, true, {})
					lv.gifts.aim.fixed = at + Vector3(3, 0, 2)
					lv.gifts.use(lv.hero)
				if cam != "usual":
					var yaw := deg_to_rad(float(o.turn))
					var to := Vector3(sin(yaw), 0, cos(yaw))
					if ":" in cam:
						var q: PackedFloat64Array = cam.split_floats(":")
						own.look_at_from_position(at + Vector3(q[0], q[1], q[2]), at + Vector3(q[3], q[4], q[5]))
					elif cam == "low":
						own.look_at_from_position(at - to * 7.0 + Vector3(0, 3.2, 0), at + to * 8.0 + Vector3(0, 2.6, 0))
					else:
						own.look_at_from_position(at - to * float(o.back) + Vector3(0, float(o.back) * 0.55, 0), at)
					own.make_current()
				await get_tree().process_frame
			if o.has("boss"):
				print("LOOK he %.1v %s, boss %.1v, open at %.1v, camera %.1v" % [lv.hero.position, lv.hero.mover.state, lv.boss.position, lv._open_at, lv.cam.position])
			print("LOOK %s %s: %.0f s, %d triangles, %d draws" % [spot, cam, Time.get_ticks_msec() * 0.001, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
			main.hud.visible = o.get("hud", "") != ""
			for r: ColorRect in get_tree().root.find_children("*", "ColorRect", true, false): # the picture may still be opening from black
				if r.color.v < 0.05 and r.size.x > 400.0 and r.material == null:
					r.visible = false
			if DisplayServer.get_name() == "headless":
				continue
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/look%s/%02d_%s.jpg" % [o.to, n, cam.get_slice(":", 0) if not ":" in cam else "own"], 0.88)
			n += 1
			if o.has("tries"): # tries=<file>: [{"sky": "morning clear", "sun": 1.2, ...}, ...]: the same picture under other numbers of SliceWeather.look
				lv.process_mode = Node.PROCESS_MODE_DISABLED # the hour would go back to what the level wants
				for t: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(o.tries)):
					SliceWeather.look.merge(t, true)
					lv.env.tonemap_exposure = SliceWeather.look.exposure if SliceWeather.look.on else 1.4
					var hour: PackedStringArray = str(t.get("sky", lv.weather.time + " " + lv.weather.weather)).split(" ")
					lv.weather.show_now(hour[0], hour[1])
					for i in 4:
						await get_tree().process_frame
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_jpg("res://shots/look%s/%02d_try.jpg" % [o.to, n], 0.9)
					n += 1
			if o.has("then") and spot == o.at.get_slice(";", o.at.get_slice_count(";") - 1): # then=<step> film=seconds,seconds,...: that step is done now, and pictures are taken so long after it (cam=usual)
				for foe in lv.demons.duplicate():
					lv.demons.erase(foe)
					foe.queue_free()
				for m in lv.missions:
					if m.id == o.then:
						m.done = true
				var secs := 0.0
				for w in o.get("film", "1,3,5,8").split_floats(","):
					while secs < w:
						RenderingServer.render_loop_enabled = secs + 0.25 > w
						get_tree().root.disable_3d = secs + 0.25 <= w
						await get_tree().process_frame
						secs += get_process_delta_time()
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_jpg("res://shots/look%s/%02d_then.jpg" % [o.to, n], 0.88)
					n += 1
	get_tree().quit()
