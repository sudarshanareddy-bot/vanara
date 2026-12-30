extends "res://slice/tests/ranks_tests.gd"
## Checks how a camp behaves towards somebody in the trees (slice/treewatch.gd): part=treewatch.

func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	await t.main._begin()
	await _wait(0.1)
	lv.plan.d.mix = false
	await _looks_up()
	await _rustles()
	await _strolls_off()


## A tree with open ground round it.
func _tree() -> SliceWorld.Perch:
	for p: SliceWorld.Perch in lv.world.perches:
		var high := p.top.y - p.foot.y
		if high > 3.0 and high < 9.0 and p.gives() and p.foot.length() < 90.0:
			var open := 0
			for i in 8:
				var q := p.foot + Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 8.0) * 7.0
				q.y = lv.height_at(q.x, q.z)
				open += int(absf(q.y - p.foot.y) < 1.2 and not lv.world.solid(q + Vector3(0, 1, 0)) and lv.world.sees(q + Vector3(0, 1.6, 0), p.top + Vector3(0, 1, 0)))
			if open >= 6:
				return p
	return null


func _sit(p: SliceWorld.Perch) -> void:
	h.mover.pos = p.top
	h.mover.vel = Vector3.ZERO
	h.mover._go("ground")
	h.mover.floor_kind = "perch"
	h.mover.perch = p
	h.mover.floor_limb = null
	h.position = p.top
	await _wait(0.1)


func _guard(p: SliceWorld.Perch, i: int, far := 7.0, k := "grunt", g := "test") -> SliceDemon:
	for j in 8:
		var q := p.foot + Vector3.FORWARD.rotated(Vector3.UP, (i + j) * TAU / 8.0) * far
		q.y = lv.height_at(q.x, q.z)
		if lv.world.sees(q + Vector3(0, 1.6, 0), p.top + Vector3(0, 1, 0)):
			var d := lv._spawn(k, q, g, false)
			d.stand_guard()
			d.home = q
			d.facing = atan2(p.top.x - q.x, p.top.z - q.z)
			d.looks = [d.facing]
			d._goal_yaw = d.facing
			return d
	return null


func _looks_up() -> void:
	var p := _tree()
	t._check(p != null, "there is a tree to sit in")
	if p == null:
		return
	await _stand()
	await _sit(p)
	t._check(h.in_crown(), "he sits in it")
	var d := _guard(p, 0)
	var most := 0.0
	for i in 60 * 5:
		await t.get_tree().process_frame
		most = maxf(most, d.aware)
	t._check(h.still_t > 4.0 and most == 0.0, "a guard on his round does not look up (%.2f, still %.1f)" % [most, h.still_t])
	lv.treewatch.lookout(d)
	t._check(d.arms.has("torch"), "a lookout carries a torch")
	var soon := await _until_seen(d, p, false)
	d.aware = 0.0
	d._set_state("guard")
	var late := await _until_seen(d, p, true)
	t._check(soon < 5.0 and late > soon * 2.0, "a lookout notices him, sooner if he moves (%.1f s, still %.1f s)" % [soon, late])
	# hunted, sitting still when they have lost him
	d.lookout = false
	d.state = "search"
	d._tour = [d.position]
	h.still_t = 5.0
	t._check(SliceTreeWatch.notices(d, 5.0, 5.0, false) == 0.0, "searching, they pass by him who sits still")
	h.still_t = 0.0
	t._check(SliceTreeWatch.notices(d, 5.0, 5.0, false) > 0.0, "but see him if he moves")


func _until_seen(d: SliceDemon, p: SliceWorld.Perch, still: bool) -> float:
	for i in 60 * 20:
		h.hp = h.max_hp
		d.facing = atan2(p.top.x - d.position.x, p.top.z - d.position.z)
		d._goal_yaw = d.facing
		d.st_t = 0.0
		h.still_t = 5.0 if still else 0.0
		await t.get_tree().process_frame
		if not d.unaware():
			return i / 60.0
	return 20.0


func _rustles() -> void:
	var p := _tree()
	if p == null:
		return
	await _stand()
	var d := _guard(p, 0, 3.0)
	var hops := 0
	for i in 6:
		h.mover.floor_kind = "land"
		lv.treewatch._sat = false
		await _sit(p)
		hops += 1
		if d.state == "suspect":
			break
	t._check(d.state == "suspect" and hops >= 2, "after some landings close to him he comes to look (%d)" % hops)


func _strolls_off() -> void:
	var p := _tree()
	if p == null:
		return
	await _stand(p.foot + Vector3(0, 0, 25))
	var men := []
	for i in 4:
		var d := _guard(p, 0, 7.0 + i * 1.2)
		men.append(d)
	var gone: SliceDemon = null
	var alone := 0.0
	var back := false
	for i in 60 * 75:
		h.hp = h.max_hp
		await t.get_tree().process_frame
		for d in men:
			if not d.stroll.is_empty() and d.stroll.there and gone == null:
				gone = d
				alone = d.position.distance_to(d.home)
		if gone and gone.stroll.is_empty() and gone.state == "guard" and gone.position.distance_to(gone.home) < 1.0:
			back = true
			break
	t._check(gone != null and alone > 3.0, "one strolls off alone under a tree (%.1f m)" % alone)
	t._check(back, "and comes back")
