extends "res://slice/tests/walk_tests.gd"
## Fire in the Sacred Grove, played with the real buttons: part=grove level=rw_fire_grove_1 (Jatayu's hunt) or
## level=rw_fire_grove only=rows. "film=<frames>": a picture every so many frames, in shots/grove. "idle": he does nothing in the hunt.

var _pics := 0


func _x(id: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == id:
			return x
	return null


func _pic(what := "") -> void:
	_small(false)
	for i in 2:
		await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/grove/%03d%s.jpg" % [_pics, what], 0.88)
	_pics += 1
	_small(true)


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.max_hp = 99999.0
	h.hp = 99999.0
	lv.using_pad = false
	var film := 0
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("film="):
			film = int(a.get_slice("=", 1))
		if a.begins_with("only="):
			only = a.get_slice("=", 1)
	if film > 0:
		DirAccess.make_dir_recursive_absolute("res://shots/grove")
		_small(true)
	if lv.plan.id == "rw_fire_grove_1":
		await _hunt(film, "idle" in OS.get_cmdline_user_args())
	else:
		await _rows(film, only)


func _hunt(film: int, idle: bool) -> void:
	var x := _x("hunt")
	for i in 400: # the opening scene, one picture after the other
		if x.lv.story.holds(["done:wakes"]) and lv.played == null:
			break
		if lv.played:
			await _press("s_interact", 2)
		await t._frames(6)
	t._check(lv.story.holds(["done:wakes"]), "the opening scene ends")
	if film > 0:
		await _pic("_rock")
	await _press("s_jump", 3)
	t._check(x.act == x.NEARS, "jump takes him into the air")
	var was: int = x.act
	var times := {}
	var hits := 0
	var thrown := 0.0
	var lowest := 0.0
	for i in 60 * 100:
		if x.on:
			break
		if x.act != was:
			print("      act %d after %.0f s, thrown %d times" % [was, lv.elapsed - float(times.get(was, 0.0)), hits])
			was = x.act
			times[was] = lv.elapsed
			hits = 0
		if x._thrown > thrown + 0.1:
			hits += 1
		thrown = x._thrown
		lowest = minf(lowest, x.off.y)
		if i % 480 == 0:
			print("      %d gap %.1f off %.1v sway %.1v" % [x.act, x.gap, x.off, x._sway])
		if not idle:
			var up := 0
			var side := 0.0
			var fwd := 0
			var to: Vector2 = x._sway - x.off
			match x.act:
				x.NEARS, x.LAST: up = 1 if x.off.y < 1.0 else 0
				x.BOW:
					fwd = 1
					up = 1 if to.y > 0.5 else -1 if to.y < -2.0 else 0
					side = to.x
					if x._glint > 0.0 or not x.arrows.is_empty(): # out of the arrow's way
						up = 1 if x._aim.y < 3.0 else -1
						fwd = 0
				x.WHEELS:
					fwd = 0 if x.gap < 9.5 and (x.sword > 0.0 or x._next < 1.2) else 1
					if x.gap < 8.5 and x.sword > 0.0:
						fwd = -1
					up = 1 if to.y > 1.5 else -1 if to.y < -0.4 else 0
					side = to.x
			_key("s_jump", up > 0)
			_key("s_crouch", up < 0)
			_key("s_up", fwd > 0)
			_key("s_down", fwd < 0)
			_key("s_left", side > 1.0)
			_key("s_right", side < -1.0)
			if x.can_strike():
				await _press("s_attack", 2)
		if film > 0 and i % film == 0:
			await _pic("_%d" % x.act)
		await t._frames(1)
	for k in ["s_jump", "s_crouch", "s_up", "s_down", "s_left", "s_right"]:
		_key(k, false)
	print("      last act %.0f s, lowest %.1f" % [lv.elapsed - float(times.get(was, 0.0)), lowest])
	if idle:
		t._check(not x.on and h.hp > 0.0, "whoever does nothing is neither killed nor finished")
		return
	t._check(x.on, "the hunt comes to its end")
	for i in 900:
		if lv.played:
			break
		await t._frames(1)
	if lv.played == null:
		print("      stage ", lv.stage, " tasks ", lv.missions.map(func(m): return [m.id, m.done, m.entered]), " asked ", lv.pieces.asked("chase") if lv.pieces else null)
	t._check(lv.played != null, "the scene of his fall begins")
	for i in 400:
		if lv.played == null:
			break
		await _press("s_interact", 2)
		await t._frames(6)
	t._check(lv.played == null and lv.stage == "won", "and closes the part")


func _rows(film: int, only: String) -> void:
	pass
