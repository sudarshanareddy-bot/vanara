extends "res://slice/tests/rain_tests.gd"
## The Drowned Fort: part=fort level=rw_drowned_fort. Every court with the real keys, and what a hasty player would try.

func court(x: float, z: float) -> void:
	lv.stand_at(lv.ground([x, z]))
	await _secs(0.4)


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	g = lv.gifts as SlicePowers
	await t.main._begin()
	await t._frames(20)
	for e in lv.demons:
		e.set_physics_process(false)
		e.position.y -= 60.0
	t._check(await road([[1.5, -20], [2.5, -12], [4, 0]]), "in through the front")
	strike(0, 9)
	t._check(not ex("fa").on and lit("fa") == [false], "the roof keeps the bolt off")
	strike(-6, 1)
	await _secs(1.6)
	t._check(ex("fa").on and lv.pieces.is_on("ga"), "the channel carries it, the gate opens")
	t._check(await road([[5.5, 10], [4.5, 12.6], [0, 12.8], [0, 18], [3, 21]]), "through the first gate")
	await court(3, 31)
	strike(0, 25)
	t._check(lit("fb") == [true, false], "left glows %s" % str(lit("fb")))
	await court(0, 33.4)
	await tap("s_interact")
	await _secs(3.6)
	strike(0, 25)
	await _secs(1.6)
	t._check(ex("fb").on and lv.pieces.is_on("gb"), "turned by hand, right glows, the gate opens %s" % str(lit("fb")))
	await court(3, 38)
	t._check(await road([[0, 41], [0, 45], [-14.4, 46.6]]), "to the pool and behind the cart")
	for z in [49.0, 51.0, 53.0, 56.0, 60.5]:
		await go(-14.4, z, 4.0)
		print("    cart ", ex("fc").wheels.k.cart.m, " box ", ex("fc").wheels.k.cart.box.c, " he ", h.position, h.mover.state)
	t._check(ex("fc").wheels.k.state == 0, "the cart stands in the gap %s" % h.position)
	await court(-13, 48)
	t._check(await road([[0, 48], [14.5, 50], [15.6, 57]]), "round the pool to the wheel")
	strike(3, 60)
	t._check(lit("fc") == [false, false, false], "all of it runs off into the river")
	await go(14.5, 58.6, 3.0)
	await tap("s_interact")
	await _secs(9.0)
	print("    pool ", ex("fc").basins.pool.level if ex("fc").basins.pool.has("level") else ex("fc").basins.pool.high)
	strike(4, 60)
	await _secs(1.6)
	t._check(ex("fc").on and lv.pieces.is_on("gc"), "the full pool lights all three %s" % str(lit("fc")))
	t._check(await road([[14.5, 70], [6, 75], [0, 76], [0, 80], [-9, 81.5], [-4, 81], [-4, 86]]), "on to the tower court")
	t._check(await go(-0.1, 86), "onto the lift")
	strike(-6.5, 83.6)
	await _secs(3.4)
	t._check(await go(8, 86), "up with it, height %.1f" % h.position.y)
	for m in lv.missions: # the watch on the tower and its key are real_tests.gd's business
		if m.id in ["terrace", "tower_watch", "tower_key", "roof"]: # scenes would take him away
			m.done = true
	lv.gifts.grow("indra", 3)
	await _secs(0.3)
	g.wait.clear()
	mace_up()
	t._check(g.bolt_held.on(), "he catches the bolt on the terrace")
	var spent := g.bolt_held.left
	t._check(await road([[6, 81], [-9, 88], [-12, 91], [-14, 93.4]]), "down with it to the heart")
	await _secs(0.6)
	print("    seconds left ", snappedf(g.bolt_held.left, 0.1), " of ", spent)
	await _secs(1.2)
	t._check(ex("fd").on and lv.pieces.is_on("gd"), "the heart takes it, the gate opens")
	t._check(await road([[-8, 99], [-8, 106]]), "into the gate yard")
	# the iron gate: first right, then left, then the heart
	var fe := ex("fe")
	await court(-3.5, 116)
	await go(14.0, 116, 9.0)
	print("    cart ", fe.wheels.q.cart.m, " he ", h.position)
	t._check(fe.wheels.q.state == 1, "the cart stands on the right")
	await _secs(6.0)
	await court(6, 119)
	strike(7, 112)
	t._check(lit("fe")[0], "the right lock glows %s" % str(lit("fe")))
	g.wait.clear()
	mace_up()
	await go(3, 131, 5.0)
	t._check(not g.bolt_held.on(), "with water in the ford he loses it there")
	await court(6, 118.6)
	var clock := lv.elapsed
	t._check(await road([[15.2, 119], [15.4, 116]]), "round behind the cart")
	await go(-11.8, 116, 14.0)
	print("    cart ", fe.wheels.q.cart.m, " he ", h.position)
	t._check(fe.wheels.q.state == 0, "and pushes it to the left, after %.1f s" % (lv.elapsed - clock))
	await go(-7, 118.4, 4.0)
	await _secs(1.0)
	strike(-6, 112)
	t._check(lit("fe") == [true, true, false], "left and right glow together")
	await _secs(5.0)
	g.wait.clear()
	mace_up()
	t._check(await road([[3, 122], [3, 131], [6, 133.5], [6, 138.0]]) or lv.in_scene(), "over the dry ford to the heart")
	await _secs(1.5)
	t._check(fe.on, "the third lock glows, %.1f s after the first push" % (lv.elapsed - clock))
	await _secs(5.0)
	t._check(ex("iron").on, "and the iron gate breaks")
	await _secs(15.0)
	t._check(ex("iron")._lake.position.y < 0.1, "the river has run off")


## What the button does when it is held down: nothing under a roof or in the water.
func mace_up() -> void:
	if g.roof_over(h.position + Vector3(0, 0.3, 0)) or g._in_water(h.position):
		print("    he cannot catch it here ", h.position)
		return
	g.bolt_held.catch_it(g.col("indra"))
