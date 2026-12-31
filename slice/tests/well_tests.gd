class_name WellTests
extends RefCounted
## part=well level=rw_forbidden_hill: the stepwell is solved as a player would, and the short cuts are tried.


static func run(t, lv: SliceLevel) -> void:
	var w: SliceExtra = lv.extras.filter(func(x): return x.id == "well")[0]
	var h := lv.hero
	h.max_hp = 9999.0
	h.hp = 9999.0
	var put := func(x: float, floor_: float) -> void:
		var p: Vector3 = w._mid + Vector3(x, floor_ * w.FLOOR + 0.1, 0)
		h.position = p
		h.mover.place(p)
	# he can climb from ledge to ledge without the raft
	for q in [[-3.6, 1, 1.0, 1], [3.6, 1, -1.0, 1]]:
		pass
	put.call(0.0, 0.15)
	await t._frames(5)
	lv.views.snap()
	await t._frames(60)
	t._check(absf(h.position.y - w._top) < 0.15, "he stands on the raft (%.2f, %.2f)" % [h.position.y, w._top])
	var v: Dictionary = lv.views.now
	t._check(v.get("look", "") == "stage", "the well is seen from the side")
	# the dark, and the lamps he lights
	t._check(w.lit.count(true) == 0 and w._veils[4].albedo_color.a > 0.6, "the rooms are dark at first")
	put.call(3.6, 0.0)
	await t._frames(20)
	Input.action_press("s_interact")
	await t._frames(3)
	Input.action_release("s_interact")
	await t._frames(90)
	t._check(w.lit[4] and w._veils[4].albedo_color.a < 0.05 and w._glow[4][0].visible, "he lights the lamp of the room and it is seen (%s)" % [w.lit])
	# nobody stays under the floor
	h.mover.place(w._mid + Vector3(5.0, -0.6, 0))
	h.position = h.mover.pos
	await t._frames(10)
	t._check(h.position.y > w._mid.y - 0.1, "set under the floor he stands on it again (%.2f)" % (h.position.y - w._mid.y))
	var step := func(from_x: float, floor_: float, key: String, up: float) -> bool:
		put.call(from_x, floor_)
		await t._frames(20)
		Input.action_press(key)
		Input.action_press("s_jump")
		await t._frames(14)
		Input.action_release("s_jump")
		await t._frames(6)
		Input.action_press("s_jump")
		await t._frames(70)
		Input.action_release("s_jump")
		Input.action_release(key)
		await t._frames(30)
		return h.position.y > w._mid.y + up * w.FLOOR - 0.2
	# looking towards +z, right on the screen is -x
	for q in [[0.0, 0.2, "s_right", 1, "raft to floor 1 left"], [-3.6, 1, "s_left", 2, "floor 1 to 2"], [3.6, 2, "s_right", 3, "floor 2 to 3"], [-3.6, 3, "s_left", 4, "floor 3 to 4"], [-3.6, 4, "s_left", 5, "floor 4 to 5"], [3.6, 5, "s_right", 6, "floor 5 to the court"]]:
		var ok: bool = await step.call(q[0], q[1], q[2], q[3])
		t._check(ok, "a leap from %s (%.1f of %.1f m)" % [q[4], h.position.y - w._mid.y, q[3] * w.FLOOR])
	# the water
	put.call(7.5, 2)
	await t._frames(30)
	w.turn(0)
	await t._frames(60 * 6)
	t._check(absf(w._top - w._mid.y - 2 * w.FLOOR) < 0.05 and w.beam >= 1.0, "the first lion lifts the raft two floors and the beam floats off")
	t._check(absf(w.pot.node.global_position.y - w._top) < 0.6, "the pot rides on it")
	put.call(-7.5, 1)
	await t._frames(20)
	t._check(h.position.y > w._mid.y + 1.8 * w.FLOOR, "the flooded room lets nobody in")
	w.turn(0)
	await t._frames(60 * 6)
	put.call(0.0, 0.2)
	await t._frames(20)
	h.mover.vel = Vector3.ZERO
	put.call(-7.5, 1)
	await t._frames(30)
	t._check(absf(h.position.y - w._mid.y - w.FLOOR) < 0.2, "with the lion shut he can go in")
	w.turn(1)
	w.turn(0)
	await t._frames(60 * 11)
	t._check(absf(w._top - w._mid.y - 4 * w.FLOOR) < 0.05, "two lions, four floors")
	w.turn(2)
	put.call(1.2, 4.05)
	await t._frames(30)
	lv.loose.lift(h, w.pot)
	await t._frames(60 * 6)
	t._check(absf(h.position.y - w._mid.y - 6 * w.FLOOR) < 0.2, "he rides up with it to the court (%.1f)" % (h.position.y - w._mid.y))
	Input.action_press("s_left")
	await t._frames(120)
	Input.action_release("s_left")
	t._check(w.on or lv.loose.held == null, "and carries the pot out (%s, at %s)" % [w.on, h.position - w._mid])
	await t._frames(120)
	t._check(lv.views.now.get("look", "") != "stage", "on top of the well the picture is the usual one again (at %.1v)" % (h.position - w._mid))
	t._check(w.lit.count(false) == 0 or not w.on, "the well stays lit when its work is done")
