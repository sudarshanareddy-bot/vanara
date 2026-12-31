extends "res://slice/tests/palace_tests.gd"
## A Stranger in the Palace for the honest robot: follows the three guests out of their sight, hears them, lights the lamp by the clay,
## names the potter, and chases him over the roofs.

const STEPS := ["riddle", "roofs", "over_the_wall"]


func bolt(p: Vector3) -> void:
	await walker.power(p)
	await _secs(0.4)


func _secs(s: float) -> void: # his health is his own
	await t._frames(int(s * 60.0))


func _until(f: Callable, secs: float) -> bool:
	for i in int(secs * 20.0):
		if f.call():
			return true
		await t._frames(3)
	return f.call()


## Thirteen metres behind him, as long as it takes.
func _follow(one: Dictionary, guests: SliceExtra) -> void:
	var n: Node3D = one.node
	var began := lv.elapsed
	while not one.seen and lv.elapsed - began < 120.0:
		var off: Vector3 = (h.position - n.global_position) * Vector3(1, 0, 1)
		if off.length() > 16.0:
			walker._steer(n.global_position) if lv.world.open_way(h.position, n.global_position) else await walker._go(n.global_position, 14.0)
		elif off.length() < 11.0:
			walker._steer(h.position + off)
		else:
			walker._stop()
		await t._frames(6)
	walker._stop()
	print("    %s seen: %s after %.0f s (%s)" % [one.d.name, one.seen, lv.elapsed - began, one.state])


func _talk_to(one: Dictionary, guests: SliceExtra) -> void:
	for i in 6:
		await walker._go(one.node.global_position, 1.9)
		await tap("s_interact")
		await _secs(0.3)
		if guests.on or not guests._lines.is_empty():
			break
	await _until(func(): return guests._lines.is_empty(), 30.0)


func solve(w_: Variant, m: SliceTask) -> void:
	var guests: SliceExtra = ex("guests")
	match m.id:
		"riddle":
			for one in guests.guests:
				await _follow(one, guests)
			for one in guests.guests:
				await _until(func(): return one.state == "home", 60.0)
				await _talk_to(one, guests)
			var clay: SliceExtra = ex("clay")
			await w_._go(lv.ground([7.0, 38.6]), 0.6)
			for i in 4:
				await w_.line(Vector3(-10.0 if clay.cart.state != 0 or i > 0 else 7.0, 0, 38.6), 0.6, 25.0)
				await _until(func(): return clay.cart.state == 0, 4.0)
				await w_.line(Vector3(-3.0, 0, 38.6), 0.6, 5.0) # a step back: too near, and he would catch the bolt himself
				await bolt(clay.lamp().global_position)
				print("    lamp lit %.1f, on the clay %s, cart at %.1f state %s, he %s" % [clay.lamp().lit, clay.on, clay.cart.m, clay.cart.state, h.position.snappedf(0.1)])
				if clay.on:
					break
				await _secs(8.0)
				await w_._go(lv.ground([7.0, 38.6]), 0.8)
			var spy: Dictionary = guests.guests[2]
			for i in 3:
				await _until(func(): return spy.state == "home", 60.0)
				await _talk_to(spy, guests)
				if guests.on:
					break
			await _until(func(): return m.done, 8.0)
		"roofs":
			await w_._go(lv.ground([0, 55]), 1.0)
			var way: Array = ex("chase").d.way
			for i in range(0, 15):
				var q: Array = way[i]
				if q.size() > 2:
					await go(h.position.x - (q[0] - h.position.x) * 0.3, h.position.z - (q[1] - h.position.z) * 0.3, 2.0, 0.4)
					_leap(Vector3(q[0], 0, q[1]))
				if not await go(q[0], q[1], 14.0, 1.2):
					print("    roofs: stuck at %s on the way to point %d %s" % [h.position, i, q])
			var fight: SliceTask = lv._mission("over_the_wall")
			while not fight.done and await w_._fair(fight.foes()):
				pass
			await _secs(1.0)
			for i in range(15, way.size()):
				var q: Array = way[i]
				if ex("chase").on:
					break
				if q.size() > 2:
					await go(h.position.x - (q[0] - h.position.x) * 0.3, h.position.z - (q[1] - h.position.z) * 0.3, 2.0, 0.4)
					_leap(Vector3(q[0], 0, q[1]))
				if not await go(q[0], q[1], 14.0, 1.2 if i < way.size() - 1 else 4.0):
					print("    roofs: stuck at %s on the way to point %d %s" % [h.position, i, q])
			await _until(func(): return m.done, 8.0)
