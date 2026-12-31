extends "res://slice/tests/boss_tests.gd"
## Checks for the bosses' own moves (slice/boss/arts.gd): part=arts. Each question has its right
## answer tried here, and its wrong one where that matters.

func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	await t.main._begin()
	await _frames(5)
	for q in OS.get_cmdline_user_args():
		if q.begins_with("only="): # only=pits,horse
			for m in q.substr(5).split(","):
				await call("_" + m)
			return
	await _every_move()
	await _pits()
	await _pools()
	await _shadow()
	await _chariot()
	await _horse()
	await _mirror()
	await _crystals()
	await _not_seen()
	await _cracked()
	await _false_ones()
	await _without_a_blow()
	await _giant()
	await _ten()


func _boss(file: String, stage := 0) -> SliceArts:
	lv.plan.boss.file = file
	var v = await _fight(stage)
	v._recent.clear()
	return v as SliceArts


func _at(p: Vector3) -> void:
	p.y = lv.height_at(p.x, p.z)
	_put(p)


func _is(v: SliceArts, want: Array, secs := 6.0) -> bool:
	await _secs(secs, func(): return v.state in want)
	return v.state in want


## No boss gets stuck in any move of his, and only Vikata slams.
func _every_move() -> void:
	for file in ["karkasha", "karkasha2", "asura", "vikarala", "guardian", "seizer", "indrajit", "vajradamshtra", "narantaka", "indrajit2", "mahaparshva", "tenfaced", "shuka"]:
		var v := await _boss(file, 1)
		var hangs := []
		for id: String in v.plan.moves:
			if v.plan.moves[id].kind == "ride" or not v._can(v.plan.moves[id]):
				continue
			v.stop_action()
			v._set_state("chase")
			v._next = ""
			v._owed = 0.0
			v.hidden = false
			v.position = lv.arena.centre
			_at(lv.arena.centre + Vector3(0, 0, -5.0))
			h.hp = 1000.0
			v.begin(id)
			await _frames(3)
			await _secs(16.0, func(): return v.state in ["chase", "exposed"] and v.lift <= 0.01)
			if not v.state in ["chase", "exposed"]:
				hangs.append("%s in %s" % [id, v.state])
			v.cd = 999.0
		t._check(hangs.is_empty(), "%s ends every move he begins %s" % [file, hangs])
		t._check(not v.plan.moves.values().any(func(m): return m.kind == "slam"), "%s does not slam like Vikata" % file)


## Nine faces, nine answers, and the wrong one first; then the tenth, which no blow ends.
func _ten() -> void:
	for i in 9:
		var v := await _boss("tenfaced", i) as SliceTen
		v.cd = 999.0
		v.position = lv.arena.centre
		_at(lv.arena.centre + Vector3(0, 0, -3.0))
		await _secs(0.6)
		h.hp = h.max_hp
		var was := v.hp
		v.take_hit(40.0, v.position + v.forward() * 2.0)
		t._check(was - v.hp < 8.0 and v.broken <= 0.0, "face %d shrugs off a plain blow (%.1f)" % [i + 1, was - v.hp])
		var id: String = v._stage().lends
		t._check(lv.gifts.now() == id, "face %d: %s is there" % [i + 1, id])
		var to := v.position - h.position
		match id:
			"ashvins": v.take_hit(10.0, v.position - v.forward() * 2.0)
			"indra":
				lv.gifts.used.emit("indra", v.position, Vector3.ZERO, 3.0)
				t._check(v.broken <= 0.0, "lightning on dry ground does nothing to bronze")
				v.position = v._spots.filter(func(q): return q.kind == "pool")[0].at
				lv.gifts.used.emit("indra", v.position, Vector3.ZERO, 3.0)
			"surya":
				v.cd = 0.0
				v.begin("ghosts")
				await _secs(0.8)
				t._check(v._copies.size() == 8, "nine of him (%d)" % (v._copies.size() + 1))
				v.on_gift(id, h.position, ((v.position - h.position) * Vector3(1, 0, 1)).normalized(), 40.0)
			"vishvakarma":
				v.begin("rush")
				await _secs(0.3)
				v._crash({"box": null})
			_: v.on_gift(id, h.position, to.normalized(), 8.0)
		await _secs(0.5)
		t._check(v.broken > 0.0 and v.state == "exposed", "face %d: %s opens him (%s)" % [i + 1, id, v.state])
		was = v.hp
		v.take_hit(40.0, v.position + v.forward() * 2.0)
		t._check(was - v.hp > 30.0, "and now a blow counts (%.0f)" % (was - v.hp))
	var v := await _boss("tenfaced", 9) as SliceTen
	_at(v.position - Vector3(0, 0, 8.0))
	await _secs(6.0, func(): return v._part_ == "waits")
	var was := v.hp
	for i in 9:
		v.take_hit(60.0, h.position)
	t._check(v.hp == was and v._twins.size() == 3 and not v.dead, "blows on the tenth face only make more of him (%d)" % (v._twins.size() + 1))
	await _secs(1.8)
	v._lay_down()
	await _secs(10.0, func(): return v._part_ == "walks")
	t._check(v._twins.is_empty() and h.laden, "the mace lies on the ground, the others are gone")
	var full := h.hp
	for d in [5.5, 3.5, 2.4]:
		_at(v.position - Vector3(0, 0, d))
		await _secs(2.2)
	t._check(v._fists == 2 and h.hp == full, "his fists stop before they reach him (%d)" % v._fists)
	await _secs(1.0)
	t._check(v._part_ == "gone" and not h.laden and h.weapon != "fists", "he is gone, and Angada has his hands again")


func _pits() -> void:
	var v := await _boss("asura")
	var trees := v._trees.size()
	_at(lv.arena.centre + Vector3(0, 0, -6.0))
	v.begin("tree")
	await _secs(9.0, func(): return not v._spots.is_empty())
	t._check(v._trees.size() == trees - 1 and v._spots.size() == 1 and v._spots[0].kind == "pit", "the asura tears out a tree and leaves a pit")
	await _is(v, ["chase", "exposed"], 9.0)
	var q: Dictionary = v._spots[0]
	v.cd = 999.0
	v.position = q.at
	await _secs(0.4)
	t._check(v.state == "chase", "a dry pit does not hold him (%s)" % v.state)
	v.position = q.at + (lv.arena.centre - q.at).normalized() * 5.0
	lv.gifts.used.emit("varuna", q.at, Vector3.ZERO, 5.0)
	t._check(q.wet > 0.0, "rain fills it")
	_at(q.at + (q.at - v.position).normalized() * 4.6)
	await _is(v, ["exposed"], 5.0)
	t._check(v.state == "exposed" and v._in_hole, "led over it he sinks in and stands open")
	await _secs(0.4)
	t._check(v.model.position.y < -0.5, "and is seen to stand in it (%.1f)" % v.model.position.y)
	await _is(v, ["chase"], 6.0)
	await _secs(0.5)
	t._check(absf(v.model.position.y) < 0.05, "he climbs out again (%.2f)" % v.model.position.y)


func _pools() -> void:
	var v := await _boss("narantaka")
	_at(lv.arena.centre + Vector3(0, 0, -6.0))
	v.plan.moves["jar"] = {"kind": "hurl", "near": 0, "far": 40.0, "wind": 0.95, "what": "mortar", "shots": 1, "radius": 2.4, "dmg": 19, "every": 6, "leaves": "pool"} # no boss has it now, the art stays
	v.begin("jar")
	await _secs(6.0, func(): return not v._spots.is_empty())
	t._check(v._spots.size() == 1 and v._spots[0].kind == "pool", "a thrown jar leaves water")
	await _is(v, ["chase"])
	v.cd = 999.0
	lv.gifts.used.emit("indra", v._spots[0].at, Vector3.ZERO, 2.2)
	t._check(v.state != "exposed", "lightning beside him does nothing")
	v.position = v._spots[0].at
	lv.gifts.used.emit("indra", v.position, Vector3.ZERO, 2.2)
	t._check(v.state == "exposed", "in the water it finds him")


func _shadow() -> void:
	for lit in [false, true]:
		var v := await _boss("seizer")
		for f in v._fires:
			v._douse(f)
		var f: Dictionary = v._fires[0]
		var out: Vector3 = (f.at - lv.arena.centre).normalized()
		v.position = f.at - out * 5.0
		_at(f.at + out * 2.0)
		if lit:
			lv.gifts.used.emit("agni", f.at, Vector3.ZERO, 2.6)
			t._check(f.left > 0.0, "Agni's fire lights a bowl")
		var far: float = v.position.distance_to(h.position)
		v.begin("seize")
		await _secs(3.4, func(): return v.state == "exposed")
		if lit:
			t._check(v.state == "exposed", "with a fire between them she grasps light and stands open")
		else:
			t._check(v.state != "exposed" and v.position.distance_to(h.position) < far - 1.0, "in the dark she draws him in (%.1f to %.1f)" % [far, v.position.distance_to(h.position)])


func _chariot() -> void:
	var v := await _boss("indrajit")
	_at(lv.arena.centre)
	v.begin("ride")
	await _secs(2.5)
	t._check(is_instance_valid(v.chariot) and v._flat_far(v.position, lv.arena.centre) > lv.arena.ring_r * 0.6, "Indrajit rides round the ring")
	t._check(not lv.bolts.is_empty() or v._volley > 0, "and looses arrows")
	var before := v.hp
	for i in 5:
		v.take_hit(30.0, h.position, 1.0, "", 5.0)
	t._check(v.hp == before and v.chariot != null, "light blows wear the wheel, not him")
	v.take_hit(30.0, h.position, 1.0, "", 16.0)
	await _frames(2)
	t._check(v.chariot == null and v.stage == 1, "then the chariot breaks and he goes on foot")
	await _is(v, ["exposed"], 4.0)
	t._check(v.state == "exposed", "and stands open")
	v = await _boss("indrajit") # stone in the way
	v.begin("ride")
	await _frames(3)
	var p: Dictionary = lv.arena.pillars.filter(func(q): return not q.down)[0]
	var way: Vector3 = ((p.at as Vector3) - lv.arena.centre) * Vector3(1, 0, 1)
	v.position = lv.arena.centre
	v._dir = way.normalized()
	v.move_name = "ride"
	v._set_state("across")
	await _secs(2.0, func(): return v.chariot == null)
	t._check(v.chariot == null, "driven against a pillar it breaks at once")


func _horse() -> void:
	var v := await _boss("narantaka")
	t._check(v.has_node("Horse"), "Narantaka comes on his horse")
	var box = lv.world.add_box(Vector2(lv.arena.centre.x, lv.arena.centre.z), Vector2.ONE, 0.0, lv.arena.centre.y - 1.0, lv.arena.centre.y + 3.0)
	for i in 2:
		v.stop_action()
		v._end_stars()
		v._set_state("chase")
		v.position = lv.arena.centre + Vector3(0, 0, 9.0)
		_at(lv.arena.centre + Vector3(0, 0, -7.0))
		v.begin("lance")
		await _is(v, ["exposed", "turn"], 5.0)
		if i == 0:
			t._check(v.state == "exposed" and v.has_node("Horse"), "a stone in its way makes the horse shy")
	t._check(v.stage == 1 and not v.has_node("Horse"), "the second time it falls")
	lv.world.boxes.erase(box)


func _mirror() -> void:
	var v := await _boss("guardian")
	_at(v.position + v.forward() * 2.5)
	v.begin("still")
	await _secs(0.6)
	var had := h.hp
	h.invuln = 0.0
	var his := v.hp
	v.take_hit(20.0, h.position)
	t._check(h.hp < had and v.hp == his, "whoever strikes the mirror is struck")
	await _is(v, ["chase"])
	v.begin("still")
	await _is(v, ["exposed"], 4.0)
	t._check(v.state == "exposed", "whoever waits finds it open")


func _crystals() -> void:
	var v := await _boss("vajradamshtra")
	v.position = lv.arena.centre
	_at(lv.arena.centre + Vector3(0, 0, -5.0))
	v.begin("grow")
	await _secs(4.0, func(): return v._standing.size() >= 2)
	await _frames(20)
	t._check(v._standing.size() >= 2, "two crystals stay")
	var top: Vector3 = v._standing[0].node.position
	t._check(lv.world.floor_at(top + Vector3(0, 2.6, 0), 0.2, false).y > top.y + 1.5, "and he can stand on them")
	await _is(v, ["chase", "exposed"])
	v._set_state("chase")
	var hp := v.hp
	v.take_hit(100.0, h.position, 1.0, "", 16.0)
	t._check(hp - v.hp < 30.0, "a heavy blow from the front glances off (%.0f)" % (hp - v.hp))
	h.land_lock = 0.2
	for i in 2:
		v.take_hit(40.0, h.position, 1.0, "", 5.0)
	h.land_lock = 0.0
	t._check(v.broken > 0.0, "two dives crack him")


func _not_seen() -> void:
	var v := await _boss("indrajit2")
	v.begin("veil")
	await _secs(1.2)
	t._check(v.unseen() and not v.model.visible, "Indrajit is not to be seen")
	t._check(v.marks.size() == 1, "but the line of his shot is")
	v.take_hit(30.0, h.position)
	t._check(v.state == "exposed" and not v.hidden, "found, he stands open")


func _cracked() -> void:
	var v := await _boss("mahaparshva")
	v.position = lv.arena.centre
	for i in 2:
		_at(lv.arena.centre + Vector3(0, 0, -4.0))
		h.invuln = 9.0
		v.begin("hew")
		await _secs(0.2)
		await _is(v, ["recover", "exposed"], 4.0)
		if i == 0:
			t._check(v.state == "recover" and v._spots.size() == 1 and v._spots[0].kind == "plate", "his axe cracks the ground, and he is not open")
			await _is(v, ["chase"])
			v.position = lv.arena.centre
			v.cd = 999.0
	t._check(v.state == "exposed" and v._in_hole, "a second blow on the same place swallows him (%s)" % v.state)
	h.invuln = 0.0


func _false_ones() -> void:
	var v := await _boss("guardian", 1)
	v.begin("mirror")
	await _secs(1.2)
	var c: SliceDemon = v._copies[0]
	_at(c.position + Vector3(0.8, 0, 0))
	h.invuln = 0.0
	var had := h.hp
	c.take_hit(99.0, h.position)
	await _secs(1.2, func(): return h.hp < had) # (an orb may heal him afterwards)
	t._check(h.hp < had, "a false one flies apart in his face")
	v.take_hit(10.0, h.position)
	t._check(v.state == "exposed", "the real one is found out")


func _without_a_blow() -> void:
	var v := await _boss("shuka", 3)
	await _secs(2.0)
	for i in 40:
		v.take_hit(300.0, h.position)
	t._check(v.state != "stunned" and v.hp > 1.0, "no blow brings Shuka down in his last shape")
	v.cd = 999.0
	v._calm = 0.0
	await _secs(17.0, func(): return v.state in ["stunned", "held"])
	t._check(v.state in ["stunned", "held"], "holding back does")


func _giant() -> void:
	lv.plan.boss.file = "kumbhakarna"
	var g = await _fight(0)
	var steps := []
	g.foot_comes.connect(func(at, left): steps.append([at, left]))
	g.foot_fell.connect(func(_at): g.sink_in("knee", 3.0) if steps.size() == 1 else null)
	_at(lv.arena.centre + Vector3(0, 0, -6.0))
	h.invuln = 99.0
	g.begin("trample")
	await _secs(4.0, func(): return g.state == "rest")
	t._check(not steps.is_empty() and steps[0][1] > 0.8, "a giant tells where his foot will fall")
	t._check(g.state == "rest", "and the level can let him sink there")
	await _secs(0.8)
	t._check(g.model.position.y < -1.0, "to the knee (%.1f)" % g.model.position.y)
	_at(g.target_pos + Vector3(0, 0, -1.5))
	await _frames(3)
	var hp: float = g.hp
	g.take_hit(50.0, h.position)
	t._check(g.hp < hp, "his hand can be struck")
	t._check(g._may_climb(h), "and climbed")
	await _secs(6.0, func(): return g.state == "chase")
	hp = g.hp
	g.take_hit(50.0, h.position)
	t._check(g.state == "chase" and g.hp == hp, "then he is free, and too thick-skinned again")
	h.invuln = 0.0
