class_name SideTests
extends RefCounted
## part=side level=test_side: a side goal (slice/side.gd) is offered only at its place, stands small under the main
## goal, gives what it promises, and the level ends without it.


static func run(t, lv: SliceLevel) -> void:
	var h := lv.hero
	var put := func(x: float, z: float) -> void:
		var p := lv.ground([x, z]) + Vector3(0, 0.1, 0)
		h.position = p
		h.mover.place(p)
	var of := func(id: String) -> SliceTask: return lv._mission(id)
	var list := func() -> Array: return lv.objectives.list
	await t._frames(30)
	t._check(list.call().size() == 1 and list.call()[0].id == "done:end", "far from every offer only the main goal is shown (%d)" % list.call().size())
	t._check(not of.call("thieves").offered and not of.call("ledge").offered, "nothing is offered from afar")
	var stone: Node3D = of.call("thieves")._waystone
	t._check(stone != null and absf(stone.position.y - lv.height_at(-8, 12)) < 0.05, "the waystone stands on the ground")
	put.call(-8, 15)
	await t._frames(40)
	var l: Array = list.call()
	t._check(of.call("thieves").offered, "at the waystone the side goal is offered")
	t._check(l.size() == 2 and l[0].id == "done:end" and l[1].id == "done:thieves" and l[1].get("small", false), "it stands small under the main goal")
	put.call(-20, 14)
	await t._frames(90)
	l = list.call()
	t._check(l.size() == 2 and l[0].id == "done:end" and l[1].id == "done:thieves", "in the middle of it the main goal still stands on top (%s)" % str(l.map(func(o): return o.id)))
	t._check(lv.demons.filter(func(d): return is_instance_valid(d) and not d.dead).size() == 3, "three foes, no more")
	h.hp = 20.0
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead:
			d.take_hit(9999.0, h.position)
	await t._frames(240)
	t._check(of.call("thieves").done, "the fight is won")
	t._check(h.hp > h.max_hp - 1.0, "it gave his health back (%.0f of %.0f)" % [h.hp, h.max_hp])
	t._check(not stone.get_node("cloth").visible, "the cloth is gone from the stone")
	var was := h.max_hp
	put.call(-6, 35)
	await t._frames(30)
	t._check(of.call("ledge").offered, "the second one is offered at its stone")
	put.call(-14, 36)
	await t._frames(120)
	t._check(of.call("ledge").done, "the ledge is reached")
	t._check(h.max_hp == was + 10.0, "a petal for good (%.0f to %.0f)" % [was, h.max_hp])
	t._check(lv.bag.has("balm") == 2, "two balms in the satchel (%d)" % lv.bag.has("balm"))
	t._check(list.call().size() == 1, "nothing but the main goal is left")
	of.call("ledge").done = false # a level ends without its side goals
	put.call(0, 56)
	await t._frames(120)
	t._check(of.call("end").done and lv._main_done(), "the level ends with a side goal left undone")


## part=side level=<any level>: every side goal of the level is offered at its stone, played, and pays; none lies
## in the ground of a main step, and none needs more foes at once than the level's largest main fight.
static func run_level(t, lv: SliceLevel) -> void:
	var h := lv.hero
	var put := func(p: Vector3) -> void:
		h.position = p + Vector3(0, 0.1, 0)
		h.mover.place(h.position)
	var sides := lv.missions.filter(func(m): return not m.d.side.is_empty())
	t._check(not sides.is_empty(), "the level has side goals (%d)" % sides.size())
	var most := 0
	for m in lv.missions:
		if m.d.main and m is SliceFight:
			most = maxi(most, m.d.guards.size())
	for m in sides:
		var at := SliceSide.place(m)
		t._check(not m.d.main, "%s: may be left undone" % m.id)
		for o in lv.missions:
			if o.d.main and not o is SliceTalkStep:
				t._check(Vector2(m.d.area[0] - o.d.area[0], m.d.area[1] - o.d.area[1]).length() > m.d.area[2] + minf(o.d.area[2], 16.0) - 0.5, "%s: outside the ground of %s" % [m.id, o.id])
		t._check(absf(lv.height_at(at.x + 0.6, at.z) - lv.height_at(at.x - 0.6, at.z)) < 0.5, "%s: its stone stands on even ground" % m.id)
		t._check(m.d.guards.size() <= maxi(most, 3), "%s: no more foes at once than the largest main fight (%d of %d)" % [m.id, m.d.guards.size(), most])
		m.d.side.when = []
		for tk in lv.story.d.talks: # nobody close by has news that would take the second line
			if not tk.id in lv.story.said:
				lv.story.said.append(tk.id)
		put.call(at + Vector3(1.5, 0, 0))
		await t._frames(40)
		t._check(m.offered, "%s: offered at its stone" % m.id)
		var l: Array = lv.objectives.list
		t._check(l.any(func(o): return o.id == "done:" + m.id and o.get("small", false)) and (l.size() < 2 or l[0].id != "done:" + m.id) or (lv.objectives.busy != null and lv.objectives.busy.d.main), "%s: small, under the main goal (%s)" % [m.id, str(l.map(func(o): return o.id))])
		var hp0 := h.max_hp
		h.hp = h.max_hp * 0.6
		if m is SliceFight:
			put.call(m._at(m.d.entry) + Vector3(3, 0, -3))
			await t._frames(20)
			for d in m.foes():
				d.take_hit(9999.0, h.position)
			await t._frames(240)
		elif m is SliceMarks:
			var long := 0.0
			var from: Vector3 = m._at(m.d.entry)
			for q in m._nodes:
				long += from.distance_to(q.position)
				from = q.position
			if m.d.perched: # from crown to crown: slower than a run, every mark on a perch, the next crown within a leap
				t._check(m.d.secs > long / 4.0 * 1.2 and m.d.secs < long / 4.0 * 2.5, "%s: %.0f m through the crowns in %.0f s is neither a stroll nor impossible" % [m.id, long, m.d.secs])
				var last: Vector3 = m._at(m.d.entry)
				for q in m._nodes:
					t._check(lv.world.perches.any(func(p): return not p.closed and p.top.distance_to(q.position) < 0.3), "%s: the garland at %.0f, %.0f hangs on a perch" % [m.id, q.position.x, q.position.z])
					var flat := Vector2(q.position.x - last.x, q.position.z - last.z).length()
					t._check(flat < (5.0 if last == m._at(m.d.entry) else 11.5), "%s: the crown at %.0f, %.0f is within a leap (%.1f m)" % [m.id, q.position.x, q.position.z, flat])
					last = q.position
			else:
				t._check(m.d.secs > long / 5.6 * 1.2 and m.d.secs < long / 5.6 * 1.8, "%s: %.0f m in %.0f s is a run, not a stroll and not impossible" % [m.id, long, m.d.secs])
				for q in m._nodes:
					t._check(absf(q.position.y - lv.height_at(q.position.x, q.position.z)) < 0.25, "%s: a lamp stands on the ground at %.0f, %.0f" % [m.id, q.position.x, q.position.z])
			put.call(m._at(m.d.entry) + Vector3(1.4, 0, 0)) # beside its bell post
			await t._frames(30)
			Input.action_press("s_interact")
			await t._frames(90)
			Input.action_release("s_interact")
			t._check(m.left > 0.0, "%s: the run begins at the stone (%.1f m from it, tip %s, hands %s, entered %s)" % [m.id, h.position.distance_to(m._at(m.d.entry)), lv.tip, h.input_enabled, m.entered])
			for q in m._nodes:
				put.call(q.position)
				await t._frames(20)
			await t._frames(30)
		elif m is SliceRemedy:
			put.call(m._at(m.d.area) + Vector3(1.2, 0, 0))
			await t._frames(40)
			for g in m.missing():
				t._check(not m._plant_with(g[0]).is_empty(), "%s: %s grows in the level" % [m.id, g[0]])
				lv.bag.take(g[0], g[2])
			await t._frames(10)
			Input.action_press("s_interact")
			await t._frames(200)
			Input.action_release("s_interact")
			t._check(m._ground_up, "%s: the medicine is ground at the stone" % m.id)
			for man in m._men:
				put.call(man.position + Vector3(0.9, 0, 0))
				await t._frames(20)
				Input.action_press("s_interact")
				await t._frames(150)
				Input.action_release("s_interact")
				await t._frames(20)
			await t._frames(300) # he rises from the last of them
		t._check(m.done, "%s: done" % m.id)
		var s: Dictionary = m.d.side
		if s.get("heals", 0.0) >= 1.0:
			t._check(h.hp > hp0 * 0.6 + 20.0, "%s: gave health back (%.0f of %.0f, from %.0f)" % [m.id, h.hp, h.max_hp, hp0 * 0.6]) # a blow may still land while they fall
		if s.get("gives", {}).has("petals"):
			t._check(h.max_hp >= hp0 + 10.0 * s.gives.petals, "%s: gave a petal" % m.id)
		await t._frames(60)
