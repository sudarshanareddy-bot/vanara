extends "res://slice/tests/real_tests.gd"
## The Drowned Fort for the honest robot: lightning along the water, court by court, on his own feet.

const STEPS := ["s_ga", "s_gb", "s_gc", "terrace", "s_gd", "s_lock"]


func bolt(x: float, z: float) -> void:
	await walker.power(lv.ground([x, z]))


func to(x: float, z: float) -> void:
	await walker._go(Vector3(x, 0, z), 0.6)


func solve(_w: Variant, m: SliceTask) -> void:
	await call("_" + m.id + "_")
	await until(func(): return m.done, 6.0)


func _s_ga_() -> void:
	await to(4, 0)
	await bolt(-6, 1)
	await until(func(): return lv.pieces.is_on("ga"), 5.0)


func _s_gb_() -> void:
	var fb := extra("fb")
	await to(3, 31)
	await bolt(0, 25)
	for i in 3:
		if fb.on:
			break
		await to(0, 33.4)
		await tap("s_interact", 0.06)
		await wait(3.6)
		await bolt(0, 25)
		await wait(1.6)


func _s_gc_() -> void:
	var fc := extra("fc")
	await to(3, 38)
	await way([[0, 41], [0, 45], [-14.4, 46.6]])
	for z in [49.0, 51.0, 53.0, 56.0, 60.5]:
		await walk(Vector3(-14.4, 0, z), 4.0)
	print("    the cart stands at %d" % fc.wheels.k.state)
	await to(-13, 48)
	await way([[0, 48], [14.5, 50], [15.6, 57], [14.5, 58.6]])
	await tap("s_interact", 0.06)
	await wait(9.0)
	await bolt(4, 60)
	await until(func(): return fc.on, 5.0)


func _terrace_() -> void:
	for i in 3:
		await to(-9, 81.5)
		await way([[-4, 81.0], [-4, 86], [-0.1, 86]])
		await bolt(-6.5, 83.6)
		if await until(func(): return h.position.y > 6.5, 6.0):
			break
	await walk(Vector3(8, 0, 86))
	await walk(Vector3(9, 0, 90))


func _s_gd_() -> void:
	for i in 3:
		if h.position.y < 6.0:
			await _terrace_()
		await way([[7, 87]])
		if await catch_bolt() and await way([[6, 81], [-9, 88], [-12, 91], [-14, 93.4]]) and await until(func(): return lv.pieces.is_on("gd"), 4.0):
			break


func _s_lock_() -> void:
	var fe := extra("fe")
	for i in 3:
		if h.position.z < 104.0:
			await until(func(): return lv.pieces.is_on("gd"), 8.0)
			await wait(2.0)
			await way([[-12, 91], [-8, 99]])
		await way([[-8, 106]])
		await way([[-5, 109.5], [-5, 118]])
		for k in 400: # first the guards of the yard
			var foes: Array = lv.demons.filter(func(e): return is_instance_valid(e) and not e.dead and e.position.z > 104.0 and e.position.z < 134.0)
			if foes.is_empty():
				break
			var near: Array = foes.filter(func(e): return walker._flat(e.position, h.position) < 12.0)
			if near.is_empty():
				await walker._go(foes[0].position, 6.0)
			else:
				await walker._blow(near)
		await until(func(): return h.hp > h.max_hp * 0.7, 30.0)
		await way([[-5, 109.5]])
		await way([[-5, 109.5], [-3.5, 116]])
		await walk(Vector3(14, 0, 116), 12.0)
		await wait(6.0)
		await way([[6, 119]])
		await bolt(7, 112)
		var lit := await until(func(): return glows(fe, "er1"), 8.0)
		var from_ := lv.elapsed
		print("    right lock %s, cart at %d, he %s, gift %s" % [lit, fe.wheels.q.state, h.position.snappedf(0.1), lv.gifts.wait])
		await way([[15.2, 119], [15.4, 116]])
		await walk(Vector3(-11.8, 0, 116), 16.0)
		await way([[-7, 118.4]])
		await wait(1.0)
		print("    behind the left lock after %.1f s, cart %d, gift %s, he %s" % [lv.elapsed - from_, fe.wheels.q.state, lv.gifts.wait, h.position.snappedf(0.1)])
		await bolt(-6, 112)
		await until(func(): return glows(fe, "el1"), 5.0)
		var clock := lv.elapsed
		var yes := await catch_bolt()
		print("    locks %s, bolt in the mace %s after %.1f s, gift waits %s" % [fe.locks.map(func(l): return [l.id, snappedf(l.charge, 0.1)]), yes, lv.elapsed - clock, lv.gifts.wait])
		await way([[3, 122], [3, 131], [6, 133.5], [6, 138.0]])
		if await until(func(): return fe.on, 4.0):
			break
		print("    the heart does not take it: he is at %s" % h.position.snappedf(0.1))
