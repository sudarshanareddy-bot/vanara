extends "res://slice/tests/robots/rw_hanumans_leap.gd"
## What the robots of The Lamps of Ayodhya share: they walk and press the real buttons, and with a picture (not --headless,
## "pics" in the arguments) they keep one of what they see: shots/home/<name>.jpg

static var _shut := false


func _begin(walker: Variant) -> void:
	w = walker
	t = w.t
	lv = w.lv
	h = lv.hero
	if "pics" in OS.get_cmdline_user_args() and not _shut: # needs --fixed-fps: nothing is drawn between the pictures
		_shut = true
		RenderingServer.render_loop_enabled = false
		lv.get_viewport().disable_3d = true
		lv.apply_quality(1) # without the costly smoothing: several times sooner where there is no graphics card
		lv.get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		lv.env.volumetric_fog_enabled = false
		RenderingServer.directional_shadow_atlas_set_size(1024, true)


## Every picture of a scene once, late in it; "only=<step>" names the one scene that is wanted.
func watch(walker: Variant, m: SliceTask) -> void:
	_begin(walker)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only=") and not m.id in a.substr(5).split(","):
			return
	var was := -1
	while not m.done:
		var s: SliceScene = m._scene if is_instance_valid(m._scene) else null
		if s and s.on and s._i != was and s._i >= 0 and s._t > float(s.d.shots[s._i].secs) * 0.72:
			was = s._i
			if "where" in OS.get_cmdline_user_args(): # who really stands where, seen from the scene's own middle
				var c := lv.get_viewport().get_camera_3d()
				var eye := s._turn.inverse() * (c.global_position - s._mid)
				var way := s._turn.inverse() * -c.global_basis.z
				print("WHERE %d eye %s looks %s; %s" % [was, eye.snappedf(0.1), way.snappedf(0.01), s.figs.keys().map(func(k): return "%s %s" % [k, (s._turn.inverse() * (s.figs[k].global_position - s._mid)).snappedf(0.1)] if s.figs[k].visible else "")])
			await pic("%s_%02d" % [m.id, was])
		await t._frames(2)


func solve(walker: Variant, m: SliceTask) -> void:
	_begin(walker)
	if has_method(m.id):
		await call(m.id)
	for i in 600:
		if m.done:
			break
		await t._frames(2)


func pic(name: String) -> void:
	if not "pics" in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	lv.get_viewport().disable_3d = false
	RenderingServer.render_loop_enabled = true
	for i in 3:
		await t.get_tree().process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://shots/home")
	var i := lv.get_viewport().get_texture().get_image()
	i.save_jpg("res://shots/home/%s_%s.jpg" % [lv.plan.id, name], 0.85)
	RenderingServer.render_loop_enabled = false
	lv.get_viewport().disable_3d = true
	print("PIC %s at %d s" % [name, Time.get_ticks_msec() / 1000])
	await t._frames(2)


## Waits until the button does what is meant here; false if its words never come.
func offered(words: String, secs := 6.0) -> bool:
	for i in int(secs * 30):
		if words in lv.tip or words in lv.tip_before:
			return true
		await t._frames(2)
	return false
