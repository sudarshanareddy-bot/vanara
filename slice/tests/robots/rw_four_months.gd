extends "res://slice/tests/rain_tests.gd"
## Four Months of Rain for the honest robot: the three children from their roofs, then over the river on fallen trees.

const STEPS := ["children_done", "across", "path", "the_cave"]


func _secs(s: float) -> void:
	await t._frames(int(s * 60.0))


func bolt(id: String) -> bool:
	for i in 4:
		await walker.power(ex(id).position)
		await _secs(4.5)
		if ex(id).on:
			return true
	print("    tree %s does not fall; he %s, reach %.1f" % [id, h.position.snappedf(0.1), h.position.distance_to(ex(id).position)])
	return false


## Up to the child, by whatever his hands find.
func up_to(p: Vector3) -> bool:
	for i in 14:
		if h.position.distance_to(p) < 2.4:
			return true
		if absf(h.position.y - p.y) < 1.2 and await walker.line(p, 1.0, 4.0):
			return true
		await walker._leap_over(p, [0.0, 0.5, -0.5, 1.0, -1.0][i % 5])
	return false


func child(k: Dictionary, v: SliceExtra) -> void:
	for again in 5:
		if k.safe:
			return
		var open_: bool = v.open_way(k)
		var at: Vector3 = lv.loose.place_of(k.thing)
		var way := ways(k)
		print("    child %s try %d: open %s, at %s, he %s" % [k.d.id, again, open_, at.snappedf(0.1), h.position.snappedf(0.1)])
		if open_:
			await walker._go(Vector3(way[0][0], 0, way[0][1]), 1.5)
			if not await road(way): # a trunk stood in his straight line: round it, as anybody would
				await walker._go(Vector3(way[-1][0], 0, way[-1][1]), 1.5)
		else:
			await walker._go(at, 5.0)
		await up_to(at)
		await tap("s_interact")
		await _secs(1.0)
		if lv.loose.held != k.thing:
			print("    not taken: he %s, child %s, tip %s" % [h.position.snappedf(0.1), at.snappedf(0.1), lv.tip])
			continue
		if open_:
			await go(way[-1][0], way[-1][1], 6.0)
			await road(way, true)
		else:
			var a := Vector2(k.d.raft[0], k.d.raft[1])
			await _secs(1.0)
			for i in 4:
				if await go(a.x, a.y, 5.0, 0.8):
					break
				Input.action_press("s_jump")
				await go(a.x, a.y, 0.5, 0.8)
				Input.action_release("s_jump")
			await _secs(9.0)
			if lv.loose.held == null:
				var c := lv.loose.place_of(k.thing)
				await go(c.x, c.z, 3.0, 0.9)
				await tap("s_interact")
				await _secs(0.8)
			await road([[53, 70], [54.6, 63]])
		if lv.loose.held == null:
			await walker._slay()
			var c := lv.loose.place_of(k.thing)
			await walker._go(c, 1.0)
			await tap("s_interact")
			await _secs(1.0)
		await walker._go(Vector3(58, 0, 56), 1.5)
		await tap("s_interact")
		await _secs(1.5)
		await walker._talk_on()


func solve(w_: Variant, m: SliceTask) -> void:
	var v = ex("children")
	match m.id:
		"children_done":
			for id_ in ["mill", "weaver", "shy"]:
				await child(v.home(id_), v)
				await _secs(5.0)
				print("    %s safe: %s, water %.1f" % [id_, v.home(id_).safe, SliceCountry.WATER])
			for i in 100:
				if m.done:
					break
				await t._frames(6)
		"across":
			for q in [["t_a", [67.6, 63.6], [80, 76]], ["t_b1", [82.8, 78.4], [96, 91.6]], ["t_c2", [99.5, 95.5], [112, 108]]]:
				await w_._go(Vector3(q[1][0], 0, q[1][1]), 0.8)
				await bolt(q[0])
				var from := Vector3(q[1][0], 0, q[1][1])
				var to := Vector3(q[2][0], 0, q[2][1])
				for again in 4: # who slips off the trunk swims back to its foot and begins anew
					await walker.line(from - (to - from).normalized() * 1.5, 0.5, 8.0)
					if await walker.line(to, 1.0, 9.0):
						break
					print("    not over %s: %s %s" % [q[0], h.position.snappedf(0.1), h.mover.state])
					for i in 6:
						if h.mover.state != "swim" and walker._flat(h.position, from) < 3.0:
							break
						await walker._leap_over(from - (to - from).normalized() * 2.0, [0.0, 0.7, -0.7][i % 3])
						print("      back: %s %s" % [h.position.snappedf(0.1), h.mover.state])
			await w_._go(Vector3(113, 0, 109), 2.0)
		"path":
			await road([[124, 120], [138, 129]])
		"the_cave":
			await road([[148, 140]])
			for i in 200:
				if m.done:
					break
				await t._frames(10)
				if m._scene:
					await w_._his_part()
