extends "res://slice/tests/doors_tests.gd"
## Indra's three steps on their small test ground: part=lightning level=test_lightning. Every court right, wrong, and with a
## player who does everything at the wrong moment.

func ex(id: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == id:
			return x
	return null


func strike(x: float, z: float) -> void:
	g.wait.clear()
	g.aim.fixed = g.aim.on_top(Vector3(x, h.position.y, z))
	g.use(h)
	g.aim.fixed = Vector3.INF


func lit(id: String) -> Array:
	return ex(id).locks.map(func(l): return l.charge > 0.0)


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	g = lv.gifts as SlicePowers
	await t.main._begin()
	await t._frames(20)
	for d in lv.demons:
		d.set_physics_process(false)
	# 1: under the roof the sky cannot reach it, the water can
	lv.stand_at(lv.ground([4, 16]))
	await _secs(0.3)
	strike(0, 21)
	t._check(lit("a") == [false], "the roof keeps the bolt from the pillar")
	strike(-5, 14)
	t._check(lit("a") == [true], "the channel carries it there")
	await _secs(0.5)
	t._check(ex("a").on and lv.pieces.is_on("ga"), "and the gate opens")
	# 2: left, turn, right
	lv.stand_at(lv.ground([24, 19.5]))
	await _secs(0.3)
	strike(24, 10)
	t._check(lit("b") == [true, false], "left has water: left glows %s" % str(lit("b")))
	ex("b").turn("w")
	strike(24, 10)
	t._check(not lit("b")[1], "the water has not come yet")
	await _secs(3.4)
	strike(24, 10)
	t._check(lit("b") == [true, true], "now both glow %s" % str(lit("b")))
	await _secs(0.4)
	t._check(ex("b").on, "the second court is done")
	# 3: the drain
	lv.stand_at(lv.ground([65, 17]))
	await _secs(0.3)
	strike(56, 17)
	t._check(lit("c") == [false, false, false] and ex("c").lost == 1, "with the drain open it runs off to the river")
	ex("c").turn("d")
	await _secs(9.0)
	t._check(ex("c").basins.pool.high > 0.8, "the basin fills (%.2f)" % ex("c").basins.pool.high)
	h.invuln = 0.0
	lv.stand_at(lv.ground([56, 19]))
	await _secs(0.4)
	var was: float = h.hp
	strike(58, 17)
	t._check(h.hp < was and h.hp > 0.0, "he who stands in it is struck too (%.0f to %.0f)" % [was, h.hp])
	await _secs(0.5)
	t._check(ex("c").on, "and all three glow all the same")
	# 4: carried
	lv.stand_at(lv.ground([90, 8]))
	await _secs(1.2)
	strike(h.position.x, h.position.z)
	t._check(g.bolt_held.on(), "he catches it")
	await _walk(90, 14)
	await _secs(0.3)
	t._check(not g.bolt_held.on(), "the ford takes it away")
	ex("e").turn("x")
	await _secs(2.6)
	lv.stand_at(lv.ground([90, 8]))
	await _secs(1.0)
	strike(h.position.x, h.position.z)
	await _walk(90, 19.4)
	await _secs(0.4)
	t._check(ex("e").on, "through the dry ford he brings it to the heart (%s, left %.1f)" % [h.position, g.bolt_held.left])
	strike(h.position.x, h.position.z)
	t._check(not g.bolt_held.on(), "under a roof he catches nothing")
	t._done()

