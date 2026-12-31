extends "res://slice/tests/robots/rw_hanumans_leap.gd"
## What the robots of The Lamps of Ayodhya share: they walk and press the real buttons, and with a picture (not --headless,
## "pics" in the arguments) they keep one of what they see: shots/home/<name>.jpg

static var _shut := false


func solve(walker: Variant, m: SliceTask) -> void:
	w = walker
	t = w.t
	lv = w.lv
	h = lv.hero
	if "pics" in OS.get_cmdline_user_args() and not _shut: # needs --fixed-fps: nothing is drawn between the pictures
		_shut = true
		RenderingServer.render_loop_enabled = false
	if has_method(m.id):
		await call(m.id)
	for i in 600:
		if m.done:
			break
		await t._frames(2)


func pic(name: String) -> void:
	if not "pics" in OS.get_cmdline_user_args() or DisplayServer.get_name() == "headless":
		return
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await t.get_tree().process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://shots/home")
	var i := lv.get_viewport().get_texture().get_image()
	i.save_jpg("res://shots/home/%s_%s.jpg" % [lv.plan.id, name], 0.85)
	RenderingServer.render_loop_enabled = false
	await t._frames(2)


## Waits until the button does what is meant here; false if its words never come.
func offered(words: String, secs := 6.0) -> bool:
	for i in int(secs * 30):
		if words in lv.tip or words in lv.tip_before:
			return true
		await t._frames(2)
	return false
