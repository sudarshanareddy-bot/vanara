extends RefCounted
## Checks that the land sickens and heals as it should.
##   godot --headless --fixed-fps 60 -- --slice-tests part=mood


func run(t: Node, lv: SliceLevel) -> void:
	var h := lv.hero
	h.max_hp = 1e6
	h.hp = 1e6
	var stand := func(x: float, z: float) -> void:
		h.mover.place(Vector3(x, lv.height_at(x, z), z))
		h.position = h.mover.pos
	stand.call(0.0, 0.0)
	await t._frames(120)
	var m := lv.mood
	t._check(m.air < 0.05, "calm where he starts (%.2f)" % m.air)
	t._check(m.sites.size() == 4, "the shaders have room for every camp (%d of 4)" % m.sites.size())
	for a in lv.wildlife:
		t._check(m.sick_at(a.home) < 0.5, "%s lives where the land is well (%.0f, %.0f)" % [a.kind, a.home.x, a.home.z])
	for w in lv.plan.ponds:
		t._check(m.sick_at(Vector3(w.x, 0, w.y)) < 0.05, "no shadow on the pond")
	for id in ["a1", "a2"]:
		var c: Vector3 = SlicePlan.v3(lv.plan.camps[id].at)
		t._check(m.sick_at(c) > 0.95, "the land is sick in camp " + id)
	# an animal beside the hunt leaves, and comes back when it is over
	var deer: SliceWildlife = lv.wildlife.filter(func(a): return a.kind == "chital")[0]
	var bird: SliceWildlife = lv.wildlife.filter(func(a): return a.kind == "myna" and a.flock)[0]
	stand.call(deer.home.x + 14.0, deer.home.z)
	await t._frames(60)
	var was := deer.position
	var d := lv._spawn("grunt", deer.position + Vector3(8, 0, 0), "extra")
	d.max_hp = 1e6
	d.hp = 1e6
	await t._frames(60 * 7)
	t._check(m.air > 0.5, "the air turns when they hunt him (%.2f)" % m.air)
	t._check(m.sick_at(d.position) > 0.6, "and the land pales round them")
	t._check(deer.position.distance_to(was) > 4.0 or deer.state in ["flee", "hidden"], "a deer runs from them (%s)" % deer.state)
	d.die(Vector3.FORWARD)
	for x in lv.demons: # whoever else he woke
		if is_instance_valid(x) and not x.dead:
			x.go_home()
	lv.trail.clear()
	stand.call(0.0, 0.0)
	await t._frames(60 * 12)
	if m.air >= 0.1:
		for x in lv.demons:
			if is_instance_valid(x) and not x.dead and x.state != "guard":
				print("    still about: %s %s at %.1v, deer %.1v" % [x.kind, x.state, x.position, deer.position])
	t._check(m.air < 0.1, "and it clears when the hunter is dead (%.2f)" % m.air)
	t._check(bird.state != "gone", "birds are back")
	# a beaten camp
	var n := lv.wildlife.size()
	for x in lv.demons.duplicate():
		if is_instance_valid(x) and x.group == "a1":
			x.die(Vector3.FORWARD)
	await t._frames(60 * 14)
	t._check(m.sick_at(SlicePlan.v3(lv.plan.camps.a1.at)) < 0.01, "a beaten camp heals")
	t._check(m.sick_at(SlicePlan.v3(lv.plan.camps.a2.at)) > 0.95, "the other does not")
	t._check(lv.wildlife.size() == n + lv.plan.camps.a1.returns.size(), "animals come home to it")
	for f in m._fires:
		if Vector2(f.position.x, f.position.z).distance_to(Vector2(0, 28)) < 14.0:
			t._check(not f.visible, "the fire there is out")
	# after a fall nothing is lost
	lv._respawn()
	await t._frames(30)
	t._check(m.sick_at(SlicePlan.v3(lv.plan.camps.a1.at)) < 0.01, "it stays healed after a fall")
	# the elephant walks and carries its block along
	var e: SliceWildlife = lv.wildlife.filter(func(a): return a.kind == "elephant")[0]
	var from := e.position
	for i in 60 * 40:
		e.tick(1.0 / 60.0)
	t._check(e.position.distance_to(from) > 3.0, "the elephant walks (%.1f m)" % e.position.distance_to(from))
	t._check(Vector2(e.position.x, e.position.z).distance_to(e._block.c) < 0.1, "and can still be stood on")
	var fast := Time.get_ticks_usec()
	for i in 200:
		m.tick(0.0)
	t._check(Time.get_ticks_usec() - fast < 200 * 300, "the mood costs little (%d us a frame)" % ((Time.get_ticks_usec() - fast) / 200))
