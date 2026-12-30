extends "res://slice/tests/doors_tests.gd"
## Plays The Falling Water as a person would: rains on the basins in the right order and in wrong ones, holds the
## great basin, and sees whether the river gets down to the search party.
##   tools/check.sh falling:c2_195_falling_water      (EXTRA="leg=2" plays one part: 1 up to the pool, 2 and 3 the wrong
##   orders, 4 the right one and the end; "look" with a screen: pictures of each part)

const LEVEL := "c2_195_falling_water"


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	g = lv.gifts as SlicePowers
	await t.main._begin()
	await t._frames(20)
	t._check(g != null and g.now() == "varuna", "Varuna's is his power")
	var bad := SlicePlanCheck.of(lv).filter(func(q): return q.bad)
	t._check(bad.is_empty(), "the builder finds nothing wrong: %s" % str(bad.map(func(q): return [q.says, q.at])))
	for m in lv.missions:
		if m.id == "word":
			m._finish()
	await _secs(0.3)
	if "look" in OS.get_cmdline_user_args():
		await _look()
		return t._done()
	var last := -99.0
	for p in ["q3", "q2", "b3", "b1", "b4", "c2", "great"]: # the water can only run down
		var y: float = lv.pieces.of(p).at.y
		t._check(y > last - 0.3, "%s lies at %.1f" % [p, y])
		last = y
	for p in lv.pieces.all("basin"):
		var ys := range(8).map(func(i): return lv.height_at(p.at.x + cos(TAU * i / 8.0) * 1.7, p.at.z + sin(TAU * i / 8.0) * 1.7))
		t._check(ys.max() - ys.min() < 0.9, "%s stands level (%.2f)" % [p.id, ys.max() - ys.min()])
	var leg := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("leg="):
			leg = int(a.substr(4))
	if leg in [0, 1]:
		await _below()
	else:
		for m in lv.missions:
			if m.id in ["root", "first"]:
				m._finish()
		lv.pieces.of("b3").cap = 1.0
		lv.pieces.of("b3").goes = true
		await _secs(3.0)
	if leg != 1:
		await _beat("foul")
	# only one order works, even as fast as the power allows
	var wrong := [["c2", "c3", "c1"], ["c1", "c3", "c2"], ["c1", "c2", "c3"], ["c3", "c1", "c2"], ["c3", "c2", "c1"]]
	for i in wrong.size():
		if leg == 0 or leg == 2 and i < 2 or leg == 3 and i >= 2:
			await _pour(wrong[i])
			t._check(not lv.is_done("three"), "the wrong order fails: %s" % str(wrong[i]))
			await _secs(22.0)
	if leg in [0, 3]:
		await _pour(["c2", "c1", "c3"], 0.1, 0.0)
		t._check(not lv.is_done("three"), "clicking all three at once fails")
		await _secs(22.0)
	if leg in [0, 4]:
		await _above()
	t._done()


func _below() -> void:
	# rain on the party itself is lost
	await _at(0, 10)
	await _send(1, 10)
	await _secs(4.0)
	t._check(not lv.pieces.is_on("q3") and lv.pieces.of("q3").full == 0.0, "the cursed ground drinks the rain")
	# 1
	await _at(3, 22)
	await _send(5, 27)
	await _secs(4.0)
	t._check(lv.is_done("root"), "the root grows")
	# 2
	await _at(0, 66.5)
	await _send(-9, 66.5)
	await _secs(20.0)
	t._check(not lv.pieces.is_on("b1") and not lv.is_done("first"), "one basin alone runs dry again")
	await _send(-9, 66.5)
	await _secs(3.0)
	await _send_now(9, 66.5)
	await _secs(9.0)
	t._check(lv.is_done("first") and lv.pieces.is_on("v1"), "both together fill the lower one, and vines grow")


func _above() -> void:
	await _pour(["c2", "c1", "c3"], 2.0)
	t._check(lv.is_done("three") and lv.pieces.is_on("b4"), "the right one works, with two seconds to think each time")
	# 5
	await _at(0, 106)
	for m in lv.missions:
		if m.id == "hold":
			m.begin()
			t._check(m.on(), "the watch at the great basin begins")
	for i in 4:
		t._check(not lv.pieces.is_on("great"), "%d clouds are not enough" % i)
		await _send(0, 109)
		await _send(0, 109) # clicking faster does not help
		await _secs(3.0)
	t._check(lv.pieces.is_on("great") and not lv.pieces.is_on("r1"), "four are, but the river waits until the basin is safe")
	await _beat("hold")
	await _secs(1.0)
	t._check(lv.is_done("fill"), "it is full")
	await _at(0, 48)
	var secs := 0.0
	while not lv.is_done("river") and secs < 60.0:
		await _secs(0.5)
		secs += 0.5
	t._check(lv.is_done("river"), "the river reaches the search party after %.0f s" % secs)
	t._check(["c1", "c2", "c3", "x1", "x3", "b1", "b2", "w1", "w2", "b4", "w4", "w3"].all(lv.pieces.is_on), "and the whole fall runs")
	# the talk, and the end
	await _at(1, 3.5)
	secs = 0.0
	while not lv.is_done("drink") and secs < 60.0:
		await _secs(0.5)
		secs += 0.5
	t._check(lv.is_done("drink"), "they drink")


func _send_now(x: float, z: float) -> void:
	g.aim.fixed = lv.ground([x, z])
	t._check(g.use(h), "the power reaches %.0f, %.0f" % [x, z])


func _pour(order: Array, think := 0.05, fill := 3.6) -> void:
	await _at(0, 91.8)
	for id in order:
		var p: Dictionary = lv.pieces.of(id)
		await _send_now(p.at.x, p.at.z)
		await _secs(fill + think)
	await _secs(4.0)


## Every foe of a step falls as soon as he comes.
func _beat(id: String) -> void:
	var secs := 0.0
	while not lv.is_done(id) and secs < 120.0:
		for d in lv.demons.duplicate():
			if is_instance_valid(d) and not d.dead and not d.state in ["dormant", "emerge"] and Vector2(d.position.x - h.position.x, d.position.z - h.position.z).length() < 40.0:
				d.take_hit(9999.0, h.position)
		if id == "foul":
			await _at(0, 74)
		await _secs(0.5)
		secs += 0.5
	t._check(lv.is_done(id), "%s is won" % id)


func _look() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/look")
	t.get_window().size = Vector2i(640, 360)
	h.input_enabled = false
	for q in [["1", 2, 20, []], ["2", 0, 53, ["b1", "b2"]], ["3", 0, 88, ["c1", "c2"]], ["4", 0, 104, []], ["5", 0, 53, ["great"]], ["6", 0, 84, ["great"]], ["7", 0, 30, ["great"]]]:
		var asked := Array(OS.get_cmdline_user_args()).filter(func(x): return x.begins_with("shot="))
		if not asked.is_empty() and asked[0] != "shot=" + q[0]:
			continue
		RenderingServer.render_loop_enabled = false # only the last frames are drawn; needs --fixed-fps
		await _at(q[1], q[2])
		for id in q[3]:
			lv.pieces.of(id).cap = 1.0
			lv.pieces.of(id).goes = true
			lv.pieces.of(id).full = 0.95
		if q[0] in ["5", "6", "7"]:
			lv.pieces.of("b3").cap = 1.0
			lv.pieces.of("b3").goes = true
			for m in lv.missions:
				if m.id in ["root", "first", "foul", "three", "hold", "fill"]:
					m._finish()
		await t._frames(420 if q[0] == "2" else 780) # until the title has gone and the water runs
		RenderingServer.render_loop_enabled = true
		await t._frames(5)
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/look/falling_%s.jpg" % q[0], 0.9)
	t._check(true, "pictures taken")
