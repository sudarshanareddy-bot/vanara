extends "res://slice/tests/march_tests.gd"
## Puzzles that no other robot plays, solved with the real buttons and the real power, and the step must end by itself:
## part=own file=real_tests level=rw_smoke_captain | rw_harvest_lamp | rw_sages_curse | rw_drowned_fort. Everything before the puzzle counts as done.


func _parts() -> Array:
	h.max_hp = 9999.0
	h.hp = 9999.0
	lv.using_pad = true # he strikes where he looks
	return {"rw_smoke_captain": ["smoke"], "rw_harvest_lamp": ["oil"], "rw_sages_curse": ["well"], "rw_drowned_fort": ["lift"]}.get(lv.plan.id, [])


## Everything before this step is over.
func to_step(id: String) -> void:
	for m in lv.missions:
		if m.id == id:
			break
		if not m.done:
			m.entered = true
			m.done = true
			if m.d.type == "talk" and m.d.get("say", "") != "":
				lv.story.said.append(m.d.say)
	for x in lv.demons:
		if is_instance_valid(x):
			x.queue_free()
	lv.demons.clear()
	await wait(0.3)


func ends(id: String) -> void:
	t._check(await until(func(): return done(id), 8.0), "%s: the step ends by itself" % id)


## The power button, then the strike button held on this place until it is so.
func hold(p: Vector3, ok: Callable, secs: float) -> bool:
	point(p)
	press("s_gift")
	await wait(0.05)
	press("s_gift", false)
	await wait(0.1)
	press("s_attack")
	var yes := await until(ok, secs)
	press("s_attack", false)
	await wait(0.2)
	point(Vector3.INF)
	return yes


## A whirlwind beside this pit, then in and over with the cauldron.
func _tip(pit, i: int, from: Vector3) -> void:
	var p: Vector3 = pit._pits[i].at
	lv.stand_at(from)
	await wait(0.5)
	await hold(p, func(): return false, 1.6)
	t._check(await until(func(): return pit._thins[i] > 0.6, 4.0), "the whirlwind draws up the smoke of pit %d" % i)
	lv.stand_at(p + (from - p).normalized() * 2.2)
	await wait(0.2)
	await tap("s_interact")
	t._check(pit._pits[i].out, "the cauldron %d is tipped" % i)


func _smoke() -> void:
	await to_step("first_pit")
	lv.gifts.grant("vayu", false)
	lv.gifts.grow("vayu", 3)
	await wait(1.0)
	await _tip(extra("pit_a"), 0, lv.ground([0, 103]))
	await ends("first_pit")
	await to_step("two_pits")
	await _tip(extra("pits_b"), 0, lv.ground([-8, 180]))
	await _tip(extra("pits_b"), 1, lv.ground([8, 180]))
	await ends("two_pits")
	await to_step("third_pit")
	var c = extra("pit_c")
	lv.stand_at(lv.ground([-8, 262]))
	await wait(0.5)
	t._check(await hold(lv.ground([-15, 272]), func(): return c._lifted > 0.0, 6.0), "a steady wind on the mill lifts the grate")
	await _tip(c, 0, lv.ground([-8, 262]))
	await ends("third_pit")


func _oil() -> void:
	await to_step("trail")
	for way in extra("oil").d.ways:
		if way.has("end"):
			var q: Array = way.way[-1]
			lv.stand_at(lv.ground(q))
			await wait(0.6)
			print("    at the %s: %s" % [way.end, lv.tip])
			await tap("s_interact")
			await wait(1.0)
			t._check(done("trail") or not way.get("right", false), "the end at the %s" % way.end)
	await ends("trail")


func _well() -> void:
	await to_step("stones")
	var x = extra("well")
	var at := lv.ground(x.d.at)
	lv.stand_at(at + Vector3(0, 0, -2.3))
	await wait(0.5)
	for i in 8:
		if x.left <= 1:
			break
		await tap("s_interact")
		await wait(1.2)
	t._check(x.left == 1, "stone after stone comes out")
	h.facing = 0.0
	for i in 5:
		if x.left == 0:
			break
		h.facing = atan2(at.x - h.position.x, at.z - h.position.z)
		await tap("s_attack")
		await wait(0.8)
	t._check(x.left == 0, "the last one breaks")
	await ends("stones")


## With the stick to this place.
func walk(p: Vector3, secs := 6.0) -> bool:
	for i in int(secs * 60.0):
		var way := (p - h.position) * Vector3(1, 0, 1)
		if way.length() < 0.4:
			break
		way = way.normalized()
		for q in [["s_right", way.dot(lv.views.right())], ["s_left", -way.dot(lv.views.right())], ["s_up", way.dot(lv.views.ahead())], ["s_down", -way.dot(lv.views.ahead())]]:
			if q[1] > 0.38:
				Input.action_press(q[0])
			else:
				Input.action_release(q[0])
		await wait(1.0 / 60.0)
	for a in ["s_right", "s_left", "s_up", "s_down"]:
		Input.action_release(a)
	await wait(0.1)
	return ((p - h.position) * Vector3(1, 0, 1)).length() < 0.6


## The drum stands on the straight line to the lift: round it, onto the platform, lightning into the drum, up and off.
func _lift() -> void:
	await to_step("terrace")
	lv.gifts.grant("indra", false)
	lv.stand_at(lv.ground([-9, 81.5]))
	await wait(1.0)
	for q in [[-4, 81.0], [-4, 86], [-0.1, 86]]:
		t._check(await walk(Vector3(q[0], 0, q[1])), "on foot to %s (he is at %s)" % [q, h.position.snappedf(0.1)])
	t._check(h.position.y > 2.2, "he stands on the lift")
	await blow(lv.ground([-6.5, 83.6]))
	t._check(await until(func(): return h.position.y > 6.5, 6.0), "lightning into the drum lifts him (%.1f m)" % h.position.y)
	t._check(await walk(Vector3(8, 0, 86)) and h.position.y > 6.0, "off onto the terrace (%s)" % h.position.snappedf(0.1))
