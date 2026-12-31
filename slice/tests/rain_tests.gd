extends "res://slice/tests/lightning_tests.gd"
## Four Months of Rain: part=rain level=rw_four_months [order=mill,weaver,shy]. A robot carries the children in any order, strikes the
## trees right and wrong, and tries the ways that must be shut.

## With the real keys. True if he gets there.
func go(x: float, z: float, secs := 12.0, near := 0.6) -> bool:
	var there := false
	var still := 0.0
	var was := h.position
	for i in int(secs * 60.0):
		var off := Vector3(x - h.position.x, 0, z - h.position.z)
		if off.length() < near:
			there = true
			break
		var a := off.normalized()
		for q in [["s_right", a.dot(lv.views.right())], ["s_left", -a.dot(lv.views.right())], ["s_up", a.dot(lv.views.ahead())], ["s_down", -a.dot(lv.views.ahead())]]:
			if q[1] > 0.05:
				Input.action_press(q[0], q[1])
			else:
				Input.action_release(q[0])
		if not walker:
			h.hp = h.max_hp
		await t._frames(1)
		still = still + 1.0 / 60.0 if h.position.distance_to(was) < 0.02 else 0.0
		was = h.position
		if still > 1.5:
			break
	for q in ["s_right", "s_left", "s_up", "s_down"]:
		Input.action_release(q)
	return there


func tap(a: String) -> void:
	Input.action_press(a)
	await t._frames(2)
	Input.action_release(a)
	await t._frames(2)


func road(points: Array, back := false) -> bool:
	var ps := points.duplicate()
	if back:
		ps.reverse()
	for p in ps:
		if not await go(p[0], p[1]):
			print("    stuck at ", h.position, " on the way to ", p, " ", h.mover.state)
			return false
	return true


func ways(k: Dictionary) -> Array: ## from the high ground to the house
	match k.d.id:
		"mill": return [[56, 54], [49, 47], [45, 39], [45, 62.5], [34.4, 71.6]]
		"weaver": return [[54.6, 63], [53, 70], [55.2, 77], [57.6, 92.5]]
	return [[66, 55], [72, 51.5], [78, 52], [92.5, 52.9]]


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	g = lv.gifts as SlicePowers
	await t.main._begin()
	await t._frames(20)
	for e in lv.demons:
		e.set_physics_process(false)
	for m in lv.missions: # the two scenes before he sets out
		if m.id in ["grass", "blankets"]:
			m.reset()
			m._finish()
	await _secs(0.5)
	var v = ex("children")
	print("heights: ", [[14, 10], [26, 26], [40, 34], [62, 58], [80.4, 76.4], [30, 76], [60, 100], [98, 53], [124, 120], [150, 142]].map(func(p): return snappedf(lv.height_at(p[0], p[1]), 0.1)))
	print("roofs: ", v.kids.map(func(k): return k.roof), " water ", SliceCountry.WATER)
	await stand(lv.ground([0, 0]))
	await _secs(0.3)
	t._check(await road([[6, 4], [11.5, 8.5]]), "up the road")
	await _secs(4.0)
	t._check(ex("alone").on, "the first tree falls by itself")
	t._check(await road([[19, 17.0], [26, 26], [36, 31], [42, 40]]), "and he crosses on it, down into the village")
	var order := "mill,weaver,shy"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("order="):
			order = a.substr(6)
	if order == "trees":
		await trees()
		return
	var step := 0
	for id_ in order.split(","):
		var k: Dictionary = v.home(id_)
		var open_: bool = v.open_way(k)
		print("--- ", id_, " water ", snappedf(SliceCountry.WATER, 0.1), " open ", open_)
		await stand(lv.ground([60, 56]))
		await _secs(0.3)
		var way := ways(k)
		var at_house := false
		if open_:
			at_house = await road(way)
			t._check(at_house, "he walks to the %s house" % id_)
		h.mover.place(k.roof + Vector3(0.3, 0.3, 0))
		await _secs(0.8)
		await tap("s_interact")
		await _secs(1.0)
		t._check(lv.loose.held == k.thing, "he takes the child")
		if open_:
			await go(way[-1][0], way[-1][1], 6.0)
			t._check(await road(way, true), "and carries it back")
			if lv.loose.held == null: # somebody or something has hit him on the way: he takes it up again, as a player would
				var c := lv.loose.place_of(k.thing)
				print("    he has lost the child at ", c)
				await road([[45, 62.5], [c.x, c.z]] if c.x < 45 else [[c.x, c.z]])
				await tap("s_interact")
				await _secs(1.0)
				t._check(lv.loose.held == k.thing, "he takes it up again")
				await road(way.filter(func(p): return Vector2(p[0], p[1]).distance_to(Vector2(56, 54)) < Vector2(c.x, c.z).distance_to(Vector2(56, 54))), true)
		else:
			var a := Vector2(k.d.raft[0], k.d.raft[1])
			await _secs(4.0)
			for i in 4:
				if await go(a.x, a.y, 5.0, 0.8):
					break
				Input.action_press("s_jump")
				await go(a.x, a.y, 0.5, 0.8)
				Input.action_release("s_jump")
			print("    on the raft ", h.position, " raft ", k.raft.position)
			for i in 9:
				await _secs(1.0)
				if OS.get_cmdline_user_args().has("talk"):
					print("      ", h.position, " ", h.mover.state, " held ", lv.loose.held == k.thing, " raft ", k.raft.position, " k ", k.k, " hp ", h.hp)
			t._check(k.get("ashore", false) or k.k > 0.98, "the raft brings them over, %.2f" % k.k)
			if true:
				if lv.loose.held == null: # it has slipped out of his arms on the raft
					var c := lv.loose.place_of(k.thing)
					await go(c.x, c.z, 3.0, 0.9)
					await tap("s_interact")
					await _secs(0.8)
				await road([[53, 70], [54.6, 63]])
		t._check(await go(58, 56, 9.0, 1.5), "up to the fire")
		await _secs(0.4)
		await tap("s_interact")
		await _secs(1.5)
		for again in 4: # hit once more on the way: he goes back for the child, as a player would
			if k.safe or not open_:
				break
			var c := lv.loose.place_of(k.thing)
			var on := func(p): return Vector2(p[0], p[1]).distance_to(Vector2(56, 54)) < Vector2(c.x, c.z).distance_to(Vector2(56, 54))
			var up: Array = way.filter(on)
			print("    he lost the child again at %s, hp %.0f, foes near %s" % [c, h.hp, lv.demons.filter(func(e): return is_instance_valid(e) and not e.dead and e.position.distance_to(c) < 14.0).map(func(e): return e.kind)])
			up.reverse()
			await road(up + [[c.x, c.z]])
			await tap("s_interact")
			await _secs(1.0)
			up.reverse()
			await road(up, true)
			await go(58, 56, 9.0, 1.5)
			await tap("s_interact")
			await _secs(1.5)
		if not k.safe:
			print("    child ", k.thing.state, " ", lv.loose.place_of(k.thing), " he ", h.position, " ", h.mover.state)
		t._check(k.safe, "the child is safe")
		step += 1
		await _secs(5.0)
		t._check(absf(SliceCountry.WATER - v.d.levels[step]) < 0.05, "the water has risen to %.1f" % SliceCountry.WATER)
	t._check(v.on, "all three are up there")


## The islands: the right tree, the wrong tree, and what happens to him who swims.
func trees() -> void:
	var v = ex("children")
	v._set_stage(3)
	SliceCountry.WATER = 4.4
	lv.gifts.grant("indra")
	await _secs(1.0)
	await stand(lv.ground([67, 63]))
	await _secs(0.4)
	Input.action_press("s_jump")
	await go(79, 75, 1.2)
	Input.action_release("s_jump")
	await go(79, 75, 7.0)
	print("    swam to ", h.position, " ", h.mover.state)
	t._check(Vector2(h.position.x - 80.4, h.position.z - 76.4).length() > 6.5, "nobody swims to the first island")
	await _secs(5.0)
	var out := [["t_a", [67.6, 63.6], [80, 76]], ["t_b1", [82.8, 78.4], [96, 91.6]]]
	for q in out:
		await stand(lv.ground(q[1]))
		await _secs(0.4)
		strike(ex(q[0]).position.x, ex(q[0]).position.z)
		await _secs(4.5)
		t._check(ex(q[0]).on, "%s falls" % q[0])
		t._check(await go(q[2][0], q[2][1], 8.0, 1.0), "he runs across, height %.1f" % h.position.y)
		if q[0] == "t_a":
			strike(ex("t_b2").position.x, ex("t_b2").position.z)
			await _secs(4.0)
			t._check(ex("t_b2").on and not ex("t_b1").on, "the wrong one falls into the river and nothing else")
	strike(ex("t_c1").position.x, ex("t_c1").position.z)
	await _secs(3.0)
	t._check(not ex("t_c2").on, "his own tree leans back")
	await stand(lv.ground([99.5, 95.5]))
	await _secs(0.4)
	print("    to the far tree ", h.position.distance_to(ex("t_c2").position))
	strike(ex("t_c2").position.x, ex("t_c2").position.z)
	await _secs(4.5)
	t._check(ex("t_c2").on, "struck across the water it falls to him")
	t._check(await go(112, 108, 9.0, 1.0), "and he is over")
	t._check(await road([[124, 120], [138, 129], [148, 140]]), "up to the cave")
