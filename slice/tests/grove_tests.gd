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
	for i in (14 if lv.plan.id == "rw_fire_grove" else 2): # fires are drawn by the graphics card: they need a few pictures to rise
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
	if "vista" in OS.get_cmdline_user_args(): # the far fires as the opening scene shows them: nothing is pressed, a picture every other frame
		DirAccess.make_dir_recursive_absolute("res://shots/grove")
		t.get_tree().root.disable_3d = true # in the cloud a frame without the 3D picture takes 35 ms, not 2 s
		await t._frames(640)
		t.get_tree().root.disable_3d = false
		for i in 205:
			await t._frames(2)
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/grove/v%03d.jpg" % i, 0.9)
		return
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
	for i in 8:
		if x.act != x.WAITS:
			break
		await _press("s_jump", 3)
		await t._frames(10)
	t._check(x.act == x.NEARS, "jump takes him into the air")
	if "see" in OS.get_cmdline_user_args(): # one picture of each act, nothing played
		for q in [[x.NEARS, 26.0, 60], [x.BOW, 11.0, 150], [x.WHEELS, 6.0, 230], [x.FALLS, 9.0, 60], [x.LAST, 12.0, 150]]:
			x._go(q[0])
			for i in q[2]:
				x.gap = q[1]
				x._vg = 0.0
				x.off = x.off.lerp(Vector2(1.6, 0.4), 0.2)
				await t._frames(1)
			var c := lv.get_viewport().get_camera_3d()
			print("      ", h.mounted, h.flying, h.mover.state, h.input_enabled, h.dead, x._drop, x.off, " s ", x.s, " ", x._at_(), lv.stage); print("      act %d he %.0v king %.0v seen %s on screen %.0v / %.0v, eye %.0v looks %.2v" % [q[0], h.position, x._king.global_position, x._king.is_visible_in_tree(), c.unproject_position(h.position), c.unproject_position(x._king.global_position), c.global_position, -c.global_basis.z])
			if film > 0:
				await _pic("_see%d" % q[0])
		return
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
	print("      stage %s, scene %s" % [lv.stage, lv.played])
	t._check(lv.stage == "won" and (lv.played == null or lv.played._i >= lv.plan.d.epilogue.shots.size() - 1), "and closes the part")


## The burning rows with the real buttons: first sluice; the second one's stone; the third only when the others are shut.
func _rows(film: int, only: String) -> void:
	if only == "camp":
		await _camp()
		return
	var x := _x("water")
	h.max_hp = 99999.0
	h.hp = 99999.0
	for i in 200:
		if x._grove:
			break
		await t._frames(2)
	for m in lv.missions: # straight to the rows
		if m.id in ["tree", "t_meet", "road"]:
			m.done = true
	lv.story.said.append("meet")
	for q in lv.demons:
		if is_instance_valid(q) and q.position.z < 60.0:
			q.take_hit(99999.0, h.position)
	if lv.played:
		for i in 300:
			if lv.played == null:
				break
			await _press("s_interact", 2)
			await t._frames(4)
	t._check(x._grove != null and x.rows.all(func(r): return r.trees.size() == 4), "each row has its four trees")
	t._check(x.rows.all(func(r): return r.trees.all(func(q): return q.tree.perch == null or q.tree.perch.closed)), "nobody can sit in a burning tree")
	await _put(lv.ground([1, 61]))
	await _secs(3)
	if film > 0:
		await _pic("_rows_before")
	await _sluice(x, 0)
	await _secs(12)
	t._check(x.rows[0].out, "the first sluice puts the first row out")
	if film > 0:
		await _pic("_row1_out")
	t._check(x.rows[0].trees.any(func(q): return q.tree.perch and not q.tree.perch.closed), "and its trees can be sat in again")
	await _sluice(x, 2)
	await _secs(6)
	t._check(not x.rows[2].out and x.rows[2].front < 0.1, "the highest sluice stays dry while a lower one is open")
	await _sluice(x, 1)
	await _secs(9)
	t._check(not x.rows[1].out and x.rows[1].front > 5.0, "the stone holds the water back")
	if film > 0:
		await _pic("_stone")
	for i in 12:
		if x.rows[1].stone < 0.0:
			break
		await _put(x.rows[1].rock.position + Vector3(0, 0.6, 2.0))
		h.facing = PI
		await _press("s_attack", 3)
		await _secs(0.7)
	print("      he %.1v, stone %.1v, hits %d, %s attacking %s hurt %s" % [h.position, x.rows[1].rock.position, x.rows[1].hits, h.mover.state, h.attacking(), h.input_enabled])
	t._check(x.rows[1].stone < 0.0, "his blows break it")
	await _secs(9)
	t._check(x.rows[1].out and not x.rows[2].out, "the second row goes out, the third still burns")
	await _sluice(x, 1)
	await _secs(6)
	t._check(not x.rows[2].out, "one lower sluice shut is not enough")
	await _sluice(x, 0)
	await _secs(14)
	if film > 0:
		await _pic("_row3")
	t._check(x.rows[2].out and x.on, "with both shut the trough fills and the third row goes out")
	await _secs(2)
	t._check(lv._mission("rows").done, "the step is done")


func _secs(s: float) -> void:
	await t._frames(int(s * 60.0))


func _sluice(x: SliceExtra, i: int) -> void:
	var r: Dictionary = x.rows[i]
	var was: bool = r.open
	await _put(lv.ground([x.d.trough - 2.9, r.z]))
	await _press("s_interact", 3)
	t._check(r.open != was, "sluice %d turns" % (i + 1))


## The camp behind the wall: all guards gone, each captive in turn.
func _camp() -> void:
	for m in lv.missions:
		if m.id in ["tree", "t_meet", "road", "rows", "t_wall"]:
			m.done = true
	lv.story.said.append_array(["meet", "wall"])
	await _secs(1)
	var m: SliceMission = lv._mission("watchers")
	await _put(m._at(m.d.entry))
	await _secs(1)
	t._check(m.entered, "the step begins at the gap in the wall")
	if "robot" in OS.get_cmdline_user_args():
		for i in 25:
			_slay_all(m.foes())
			await t._frames(5)
			if m.done:
				break
			await _go(m.goals()[0], 1.2)
			Input.action_press("s_interact")
			await t._frames(60)
			print("      he %.1v goal %.1v foes %d tip %s hold %.2f busy %s attacking %s alarm %s" % [h.position, m.goals()[0] if not m.goals().is_empty() else Vector3.ZERO, m.foes().size(), lv.tip, m._hold, h.input_enabled, h.attacking(), m.alarm])
			Input.action_release("s_interact")
		t._check(m.done, "the robot frees all three")
		return
	_slay_all(m.foes())
	await _secs(1)
	for c in m.captives.duplicate():
		await _put(c.at + Vector3(0.9, 0.2, 0))
		_key("s_interact", true)
		await _secs(1.6)
		print("      captive %.1v he %.1v free %s tip %s state %s foes %d prey %s" % [c.at, h.position, c.free, lv.tip, h.mover.state, m.foes().size(), h._silent_prey()])
		_key("s_interact", false)
		await _secs(0.5)
	t._check(m.done, "all three are free")
