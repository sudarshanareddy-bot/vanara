extends Node
## Pictures of any level from the play camera, from low behind him, or from far above.
## at=x,z,y: y metres above the ground (a gallery, a roof). cam=x:y:z:tx:ty:tz : from a place of your own, seen from him.
## to=<name>: into a folder of its own. Scenes that begin by themselves are cut short; scenes=1 lets them play.
## done=<step id>: all steps up to this one are over. Needed where a level begins with scenes that fade to black, or the picture stays black.
##   godot --rendering-driver vulkan -- --slice-look level=<id> at=x,z;x,z [cam=usual,low,far] [size=960x540] [turn=45] [back=90]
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
	if o.has("heights"): # heights=x0,z0,x1,z1,step: how high the ground lies there, and nothing else (works headless)
		var q := Array(o.heights.split(",")).map(func(v): return int(v))
		for z in range(q[1], q[3] + 1, q[4]):
			print("z %4d " % z, " ".join(PackedStringArray(range(q[0], q[2] + 1, q[4]).map(func(x): return "%5.1f" % lv.height_at(x, z)))))
		get_tree().quit()
		return
	for m in lv.missions if o.has("done") else []:
		m.entered = true
		m.done = true
		if m.id == o.done:
			break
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
				if i == 3 and cam == "usual":
					lv.views.snap() # the picture of the camera area he stands in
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
			main.hud.visible = o.get("hud", "") != ""
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("res://shots/look%s/%02d_%s.jpg" % [o.to, n, cam.get_slice(":", 0) if not ":" in cam else "own"], 0.88)
			n += 1
	get_tree().quit()
