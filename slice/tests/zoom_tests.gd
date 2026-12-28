extends RefCounted
## The player's own camera distance (part=zoom): near, usual and far at the same angle, he stays in the picture,
## a boss fight, the slider and what it keeps. With a screen and "look": a picture and the speed of each, in shots/zoom.

var t: Node
var lv: SliceLevel


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	await t.main._begin()
	await t._frames(30)
	var look := "look" in OS.get_cmdline_user_args()
	var spots := [lv.hero.position]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			for q in a.substr(3).split("_"):
				spots.append(lv.ground([float(q.get_slice(",", 0)), float(q.get_slice(",", 1))]))
	var angle := -1.0
	for one in [["usual", 0.5, 1.0], ["near", 0.0, SliceLevel.CAM_NEAR], ["far", 1.0, SliceLevel.CAM_FAR]]:
		t.main.change("camera", one[1])
		t._check(is_equal_approx(SliceLevel.own_dist, one[2]), "%s: the slider gives %.2f" % [one[0], SliceLevel.own_dist])
		t._check(absf(lv.cam.global_position.distance_to(lv._cam_focus) - SliceLevel.CAM_DIST * one[2]) < 0.1, "%s: seen at once, behind the menu too" % one[0])
		await t._frames(150)
		t._check(absf(lv.cam_dist - lv.usual_dist()) < 5.0, "%s: it stays there: %.1f m" % [one[0], lv.cam_dist])
		if angle < 0.0:
			angle = lv.cam_pitch
		t._check(absf(lv.cam_pitch - angle) < 1.5, "%s: the same angle: %.1f" % [one[0], lv.cam_pitch])
		t._check(lv.cam.is_position_in_frustum(lv.hero.global_position) and lv.in_picture(lv.hero.global_position), "%s: he is in the picture" % one[0])
		var edge := 0.0 # the farthest ground the picture shows, against how far plants are drawn
		for x in [0.0, 1.0]:
			var ray := lv.cam.project_ray_normal(lv.get_viewport().get_visible_rect().size * Vector2(x, 0.0))
			edge = maxf(edge, (lv.cam.global_position.y - lv.hero.position.y) / maxf(-ray.y, 0.05))
		print("%s: the picture reaches %.0f m, plants are drawn to %.0f m, grass to %.0f m" % [one[0], edge, 42.0 * SliceLevel.reach(0.7, SliceLevel.quality), 40.0 * SliceLevel.reach(0.65, SliceLevel.quality)])
		if look:
			await _look(one[0], spots)
	SliceLevel.set_own_dist(0.0)
	var kept: float = t.main.settings.camera
	t._check(kept == 1.0, "the choice is among the settings that are kept")
	SliceLevel.set_own_dist(0.5)
	t._done()


func _look(what: String, spots: Array) -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/zoom")
	var vsync := DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for i in spots.size():
		lv.hero.mover.place(spots[i] + Vector3(0, 0.1, 0))
		lv.hero.position = lv.hero.mover.pos
		lv.snap_camera()
		await t.get_tree().create_timer(2.0).timeout
		var t0 := Time.get_ticks_usec()
		var n := 0
		while Time.get_ticks_usec() - t0 < 2e6:
			await t.get_tree().process_frame
			n += 1
		print("SPEED %s spot %d: %.0f pictures a second" % [what, i, n * 1e6 / (Time.get_ticks_usec() - t0)])
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/zoom/%s_%d.jpg" % [what, i], 0.9)
	DisplayServer.window_set_vsync_mode(vsync)
