extends "res://slice/tests/march_tests.gd"
## Puzzles that no other robot plays, solved with the real buttons and the real power, and the step must end by itself:
## part=own file=real_tests level=rw_smoke_captain | rw_harvest_lamp | rw_sages_curse | rw_drowned_fort. Everything before the puzzle counts as done.


func _parts() -> Array:
	h.max_hp = 9999.0
	h.hp = 9999.0
	lv.using_pad = true # he strikes where he looks
	return {"rw_smoke_captain": ["smoke"], "rw_harvest_lamp": ["oil"], "rw_sages_curse": ["well"], "rw_drowned_fort": ["lift", "rest"], "rw_stolen_shadows": ["lookout"], "rw_four_months": ["old_gate"], "rw_waiting_fires_3": ["light"]}.get(lv.plan.id, [])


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


## Through scenes as a player goes: the button now and then, held where it is asked for.
func through(ok: Callable, secs: float) -> bool:
	for i in int(secs / 1.3):
		if ok.call():
			return true
		await tap("s_interact", 1.2)
	return ok.call()


func way(points: Array) -> bool:
	for q in points:
		var there := await walk(Vector3(q[0], 0, q[1]), 9.0)
		if not there and lv.in_scene(): # a scene began on the way
			await through(func(): return not lv.in_scene(), 120.0)
			there = await walk(Vector3(q[0], 0, q[1]), 9.0)
		if not there:
			print("    stuck at %s on the way to %s, %s" % [h.position.snappedf(0.1), q, h.mover.state])
			return false
	return true


## The power on himself: the mace catches the bolt. Waits until the gift is ready again, as a player must.
func catch_bolt() -> bool:
	for i in 30:
		await blow(h.position)
		await wait(0.4)
		if lv.gifts.bolt_held.on():
			return true
		await wait(1.0)
	print("    no bolt in the mace: %s" % lv.gifts.why)
	return false


func glows(water, id: String) -> bool:
	return water.locks.any(func(l): return l.id == id and l.charge > 0.0)


## On from the terrace in one go, nothing set, nobody moved: the watch, the key, the scene, the heart, the three locks, the gate, the end.
## Only the foes fall by the robot's hand.
func _rest() -> void:
	await ends("terrace")
	await beat("tower_watch")
	t._check(await way([[10, 89.2]]), "to the key")
	press("s_interact")
	await until(func(): return done("tower_key"), 4.0)
	press("s_interact", false)
	await ends("tower_key")
	t._check(not lv.pieces.is_on("gd"), "the key alone does not open the lower gate")
	await way([[7, 87]])
	t._check(await through(func(): return done("roof") and not lv.in_scene(), 90.0), "the talk under the bells is over")
	await wait(3.0)
	t._check(await catch_bolt(), "the mace catches the bolt")
	t._check(await way([[6, 81], [-9, 88], [-12, 91], [-14, 93.4]]), "down with it to the heart")
	t._check(await until(func(): return lv.pieces.is_on("gd"), 4.0), "the heart takes it, the gate opens (%.1f s left)" % lv.gifts.bolt_held.left)
	await ends("s_gd")
	await wait(2.0)
	t._check(await way([[-8, 99], [-8, 106], [-5, 109.5], [-3.5, 116]]), "through the gate to the cart")
	var fe := extra("fe")
	await walk(Vector3(14, 0, 116), 12.0)
	t._check(fe.wheels.q.state == 1, "the cart is pushed to the right")
	await wait(6.0)
	t._check(await way([[6, 119]]), "to the ford")
	await blow(lv.ground([7, 112]))
	t._check(await until(func(): return glows(fe, "er1"), 8.0), "the right lock glows")
	t._check(await way([[15.2, 119], [15.4, 116]]), "round behind the cart")
	await walk(Vector3(-11.8, 0, 116), 16.0)
	t._check(fe.wheels.q.state == 0, "the cart is pushed to the left")
	await way([[-7, 118.4]])
	await wait(1.0)
	await blow(lv.ground([-6, 112]))
	t._check(await until(func(): return glows(fe, "el1"), 5.0) and glows(fe, "er1"), "left and right glow together")
	t._check(await catch_bolt(), "the mace catches it again")
	t._check(await way([[3, 122], [3, 131], [6, 133.5], [6, 138.0]]), "over the dry ford to the heart")
	t._check(await until(func(): return fe.on, 4.0), "all three locks glow")
	await ends("s_lock")
	t._check(await through(func(): return done("gate_falls") and done("the_dam"), 200.0), "the gate falls, the dam, the level is over (gate_falls %s, the_dam %s, he %s)" % [done("gate_falls"), done("the_dam"), h.position.snappedf(0.1)])


func _lookout() -> void:
	await to_step("lookout")
	lv.stand_at(lv.ground([2, 50]))
	await wait(1.0)
	t._check(await way([[-8, 50], [-15, 47], [-22, 52], [-24, 60], [-21, 65]]), "up the path to the lookout rock (%s)" % h.position.snappedf(0.1))
	await ends("lookout")


## Onto the old gate: against its foot, up its stone with the jump button, onto its top.
func _old_gate() -> void:
	await to_step("roof")
	await through(func(): return not lv.in_scene() and lv.story.talk.is_empty() and h.input_enabled, 60.0)
	for from in [[56, 54], [58, 60]]:
		lv.stand_at(lv.ground(from))
		await wait(1.0)
		var top := 0.0
		for i in 900:
			if done("roof"):
				break
			var to := (lv.ground([62, 58]) - h.position) * Vector3(1, 0, 1)
			for q in [["s_right", to.normalized().dot(lv.views.right())], ["s_left", -to.normalized().dot(lv.views.right())], ["s_up", to.normalized().dot(lv.views.ahead())], ["s_down", -to.normalized().dot(lv.views.ahead())]]:
				if q[1] > 0.38 and to.length() > 0.5:
					Input.action_press(q[0])
				else:
					Input.action_release(q[0])
			press("s_jump", i % 60 < 20)
			top = maxf(top, h.position.y - lv.height_at(62, 58))
			await wait(1.0 / 60.0)
		press("s_jump", false)
		for a in ["s_right", "s_left", "s_up", "s_down"]:
			Input.action_release(a)
		print("    from %s: highest %.1f m, %s at %s, scene %s talk %s input %s, %s" % [from, top, h.mover.state, h.position.snappedf(0.1), lv.in_scene(), lv.story.talk, h.input_enabled, lv.tip])
		if done("roof"):
			break
	await ends("roof")


## After the scenes at the beginning the picture is there and he can walk.
func _light() -> void:
	t._check(await through(func(): return done("cool") and not lv.in_scene(), 240.0), "the scenes at the beginning are over (before %s, prayer %s, cool %s)" % [done("before"), done("prayer"), done("cool")])
	await wait(4.0)
	t._check(t.main.hud.fade.color.a < 0.02 or not t.main.hud.fade.visible, "no black over the picture (%.2f)" % t.main.hud.fade.color.a)
	var was := h.position
	press("s_up")
	await wait(2.0)
	press("s_up", false)
	t._check(h.position.distance_to(was) > 3.0, "he runs (%.1f m)" % h.position.distance_to(was))
	print("    camera %s of the level %s, he %s, visible %s" % [t.get_viewport().get_camera_3d() == lv.cam, lv.cam.global_position.snappedf(0.1), h.position.snappedf(0.1), h.visible])
