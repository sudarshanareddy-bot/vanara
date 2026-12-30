extends "res://slice/tests/pieces_tests.gd"
## Level builder 4 (part=sea): the sea on a chosen side, water that a lever lets rise, rocks that fall once a step is
## done, and story steps from the builder played: a talk, a post struck, an arm of the sea dug by its own step.


func _lay_all() -> void:
	ed.d.start = [0, 0]
	ed.d.plants = [{"mix": "clear", "all": true, "wide": 5.0, "thick": 100.0, "seed": 1, "way": [[0, 40]]}]
	ed.d.groves = [{"trees": [["k_mango", 0.0]]}]
	ed.take("sea:beach")
	ed.d.land_look.side = "x"
	var lever := _new("piece:lever", 5, 0)
	var tide := _new("tide", 0, 5)
	tide.item.level = -3.4
	tide.item.secs = 1.0
	for p in tide.props:
		if p.type == "choice":
			p.take.call("piece:" + String(lever.item.id))
	_new("step:talk", 0, 12)
	_new("step:strike", -20, 25)
	_new("step:surge", 0, 45)
	_new("hazard:rocks", -20, 60).item.when = ["done:step1"]
	_new("garland", 10, 10)
	_new("prop:chariot", -10, 5)
	var edge := func(k: float) -> float: return ed.d.land.middle[0] + k * (ed.d.land.half[0] + 9.0)
	ed.d.stacks.append([edge.call(1.0), 60.0, 2.5, 3.0])
	_new("building:lanka_house_a", -30, 5)
	ed.done("")
	ed.generate()
	await t._frames(3)
	var w := ed.lv.world
	t._check(ed.lv.sea != null and w.height(edge.call(1.0), 40) < -4.0 and w.height(edge.call(-1.0), 40) > -1.0, "the sea lies on the side that was chosen: %.1f, %.1f" % [w.height(edge.call(1.0), 40), w.height(edge.call(-1.0), 40)])
	t._check(w.height(0, 57) < -3.0 and w.height(0, 47) > -1.0, "the step digs its arm of the sea: %.1f" % w.height(0, 57))
	var bad := ed.check().filter(func(q): return q.bad)
	t._check(bad.is_empty(), "nothing is wrong with the level: %s" % str(bad.map(func(q): return q.says)))
	ed.d.gift = "vayu"
	t._check(ed.check().any(func(q): return q.bad and "needs" in q.says), "a step whose power is not there is noticed")
	ed.d.gift = ""


func _play() -> void:
	await main._begin()
	await _secs(0.5)
	t._check(absf(SliceCountry.WATER + 1.9) < 0.05, "the sea stands as high as it should: %.2f" % SliceCountry.WATER)
	lv.pieces.pull(lv.pieces.all("lever")[0])
	await _secs(1.6)
	t._check(absf(SliceCountry.WATER + 3.4) < 0.05, "a lever lets the water fall: %.2f" % SliceCountry.WATER)
	lv.pieces.pull(lv.pieces.all("lever")[0])
	await _secs(1.6)
	t._check(absf(SliceCountry.WATER + 1.9) < 0.05, "and rise again: %.2f" % SliceCountry.WATER)
	await _to(0, 12)
	await _secs(12.0)
	t._check(lv.is_done("step1"), "the talk is heard to its end")
	var posts: SliceTask = lv.missions.filter(func(m): return m.id == "step2")[0]
	t._check(posts.d.by == "blow" and posts.d.marks.size() == 3, "the posts wait for blows")
	for m in posts.d.marks:
		await _to(m[0], m[1] - 1.2)
		for i in 2:
			lv.hero.facing = 0.0
			posts.struck(lv.hero, SliceMoves.M.values()[0])
			await _secs(0.5)
	t._check(posts.done, "struck, they break, and the step is done: %d" % posts.got.size())
	await _to(-20, 60)
	await _secs(2.8)
	t._check(not lv.events._falling.is_empty() or not lv.events._next.is_empty(), "rocks fall where they should, after the talk")
