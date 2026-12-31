class_name CityTests
extends RefCounted
## part=city level=rw_home_4: the quiet things one can do in Ayodhya, each done with the key as a player would.


static func run(t, lv: SliceLevel) -> void:
	var lamps: SliceExtra = lv.extras.filter(func(x): return x.has_method("nearest"))[0]
	var life: SliceExtra = lv.extras.filter(func(x): return x.has_method("standing") and x.d.has("people"))[0]
	var h := lv.hero
	var done := func(ids: Array) -> void:
		for m in lv.missions:
			if m.id in ids:
				m.done = true
	var put := func(p: Vector3) -> void:
		p.y = lv.world.floor_at(p + Vector3(0, 1.0, 0), 0.0, false).y + 0.05
		h.position = p
		h.mover.place(p)
	var press := func() -> void:
		Input.action_press("s_interact")
		await t._frames(2)
		Input.action_release("s_interact")
	done.call(["sandals"])
	await t._frames(30)
	t._check(lamps.burns(), "after the meadow the lamps burn")
	# a lamp
	var i: int = lamps.nearest(Vector3(0, 0.3, -12))
	var at: Vector3 = lamps.place(i)
	put.call(at + Vector3(-signf(at.x) * 0.9, 0, 0))
	await t._frames(20)
	t._check(lv.tip.contains("Light the lamp"), "at a dark lamp he is told the key (%s)" % lv.tip)
	await press.call()
	t._check(lamps.is_lit(i), "one press lights it")
	await t._frames(200)
	t._check(h.input_enabled and h.action == "", "and he is free again")
	# those who offer something
	for kind in ["sweet", "tail", "dance"]:
		var p: Dictionary = life._all.filter(func(q): return q.d.get("does", "") == kind)[0]
		var s: Vector3 = p.at
		put.call(s + (Vector3(-s.x, 0, 0).normalized() * 1.3))
		await t._frames(40)
		t._check(p.node != null and lv.tip.contains("s_interact"), "%s: she is there and he is asked (%s)" % [kind, lv.tip])
		await press.call()
		t._check(p.met and not h.input_enabled, "%s: he does it (%s)" % [kind, h.action])
		if kind == "tail":
			await t._frames(60)
			var off: float = p.node.global_position.distance_to(h.position)
			t._check(off < 1.0 and off > 0.4, "the child stands behind him, %.2f m" % off)
		var n := 0
		while not h.input_enabled and n < 1200:
			n += 1
			await t._frames(1)
		t._check(h.input_enabled, "%s: over after %.1f s" % [kind, n / 60.0])
		await t._frames(200)
	# children who carry the light on
	var kids: Array = life._all.filter(func(q): return q.d.has("lights"))
	if not kids.is_empty():
		var lit := func() -> int: return range(lamps._low.size()).filter(func(q): return lamps.is_lit(q)).size()
		var had: int = lit.call()
		put.call(kids[0].at + Vector3(1.5, 0, 0))
		await t._frames(1500)
		t._check(lit.call() > had, "the children light lamps too (%d, then %d)" % [had, lit.call()])
	# the river, and the night
	done.call(["street"])
	var r: Dictionary = life.d.rest
	put.call(Vector3(r.at[0], 3.0, r.at[1]))
	await t._frames(40)
	t._check(lv.tip.contains(r.tip), "by the water he may sit down (%s)" % lv.tip)
	await press.call()
	await t._frames(150)
	t._check(h.action.contains("Sit"), "he sits (%s; %s)" % [h.action, h.anim.current_animation])
	await t._frames(620)
	t._check(life.on and life._dark == null, "the night has gone by, the next scene begins (%s %s %s, scene %s)" % [life.on, h.input_enabled, life._dark, is_instance_valid(lv.played) and lv.played.on])
	t._check(not lamps.burns(), "and it is morning")
