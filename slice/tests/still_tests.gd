extends RefCounted
## Checks that the land rests behind the home screen and in a pause (ui/still.gd), and is drawn again in play.
## Needs a real picture: godot --fixed-fps 60 --resolution 640x360 -- --blocky old-world --slice-tests part=still still
## On the PC, how many pictures a second (with the word "old" in place of "still": as it was before):
##   godot --resolution 3440x1369 -- --blocky old-world --slice-tests part=still still speed grade=2 level=<id>


func run(t: Node, lv: SliceLevel) -> void:
	if "speed" in OS.get_cmdline_user_args():
		await _speed(t, lv)
		return
	var main: Node = t.main
	var vp: Viewport = main.get_viewport()
	main.show_title()
	await t._frames(3)
	t._check(vp.disable_3d and main.still.resting == "covered", "the home screen draws no land")
	main.menu.settings(main.menu.title)
	await t._frames(3)
	t._check(vp.disable_3d, "nor do the pages that belong to it")
	RenderingServer.render_loop_enabled = false # nobody looks at the loading page; needs --fixed-fps
	await main.begin_from("start")
	await t._frames(3)
	while lv.mode != "play": # the land is made ready behind the loading page
		await t._frames(1)
	RenderingServer.render_loop_enabled = true
	await t._frames(3)
	t._check(lv.mode == "play" and not vp.disable_3d, "in play it is drawn")
	main.toggle_pause()
	var before := vp.get_texture().get_image()
	await t._frames(6)
	t._check(vp.disable_3d and main.still.resting == "still" and main.still._pic.texture != null, "in a pause one picture of it is shown")
	if "shots" in OS.get_cmdline_user_args():
		vp.get_texture().get_image().save_jpg("/tmp/still_pause.jpg")
		main.still._pic.texture.get_image().save_jpg("/tmp/still_land.jpg")
		before.save_jpg("/tmp/still_before.jpg")
	main.change("camera", main.settings.camera)
	await t._frames(1)
	t._check(not vp.disable_3d, "a change is seen at once")
	for i in 90:
		await t._frames(1)
	t._check(vp.disable_3d, "and it rests again")
	main.toggle_pause()
	await t._frames(4)
	t._check(not vp.disable_3d and not main.still._pic.visible and not main.paused, "back in play it is drawn again")


func _speed(t: Node, lv: SliceLevel) -> void:
	var main: Node = t.main
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	main.show_title()
	await _count(t, "home screen")
	await main.begin_from("start")
	while lv.mode != "play":
		await t._frames(1)
	await t.get_tree().create_timer(3.0).timeout
	await _count(t, "level")
	main.toggle_pause()
	await _count(t, "pause")


func _count(t: Node, what: String) -> void:
	await t.get_tree().create_timer(2.0).timeout
	var from := Time.get_ticks_usec()
	var n := 0
	while Time.get_ticks_usec() - from < 5000000:
		await t.get_tree().process_frame
		n += 1
	var vp: Viewport = t.get_viewport()
	print("SPEED %s: %.0f a second, land drawn at %d%%, window %s, graphics %d" % [what, n / 5.0, int(vp.scaling_3d_scale * 100), t.get_window().size, SliceLevel.quality])
