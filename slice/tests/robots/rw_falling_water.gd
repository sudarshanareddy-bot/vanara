extends "res://slice/tests/march_tests.gd"
## The Falling Water for the honest robot: rain on the bowls in the order the screen tells, up the green vines, then the river led home.

const STEPS := ["up1", "still", "fouled", "up3", "top", "home", "drink"]


func rain(at: Array, secs := 0.08) -> void:
	await walker.power(lv.ground(at), secs)


func lip(id: String) -> Dictionary:
	return extra("fall").lips[id]


func bowl(id: String) -> Dictionary:
	return extra("fall").bowls[id]


## Into the green vines at the foot of this lip, and up until he stands above.
func climb(id: String, high: float) -> bool:
	var l := lip(id)
	await until(func(): return l.get("awake", 1.0) > 0.9, 3.0)
	await walker._go(Vector3(l.foot[0], 0, l.foot[1]), 0.8)
	var to := Vector3(l.over[0], 0, l.over[1] + 3.0)
	for i in 500:
		walker._steer(to)
		await t._frames(2)
		if h.position.y > high - 0.6 and h.mover.grounded():
			break
	walker._stop()
	print("    vines %s: he is at %s" % [id, h.position.snappedf(0.1)])
	return h.position.y > high - 0.8


func solve(w_: Variant, m: SliceTask) -> void:
	match m.id:
		"up1":
			for i in 4:
				await stand(Vector3(0, 0, 34.5))
				await rain([0, 46])
				await until(func(): return lip("la").runs, 8.0)
				await wait(2.5)
				if await climb("la", 9.0):
					break
			await w_._go(Vector3(0, 0, 50), 2.0)
		"still":
			await w_._go(Vector3(2, 0, 50.3), 2.0)
			await until(func(): return m.done, 5.0)
		"fouled":
			for i in 5:
				if h.position.y > 18.0:
					break
				await stand(Vector3(9, 0, 53))
				if not lip("lb2").clear:
					await rain([lip("lb2").sits.x, lip("lb2").sits.z])
					await until(func(): return lip("lb2").clear, 8.0)
				await stand(Vector3(4, 0, 54.5))
				await rain([-1, 64])
				await until(func(): return lip("lb2").runs, 8.0)
				await wait(2.5)
				await climb("lb2", 19.0)
			while not m.done and not m.foes().is_empty() and await w_._fair(m.foes()):
				pass
		"up3":
			for i in 6:
				if h.position.y > 29.0:
					break
				await stand(Vector3(4, 0, 73.0))
				await rain([4, 82.5])
				await until(func(): return lip("lc").runs, 8.0)
				await wait(1.6)
				await climb("lc", 30.0)
			await w_._go(Vector3(-2, 0, 80.5), 1.5)
		"top":
			for i in 5:
				if h.position.y > 39.0:
					break
				await stand(Vector3(4, 0, 91.0))
				if not lip("m").clear:
					await rain([lip("m").sits.x, lip("m").sits.z])
					await until(func(): return lip("m").clear, 8.0)
					if not lip("m").clear:
						print("    plug not cleared: ", lip("m"))
				await stand(Vector3(5, 0, 91.5))
				await rain([10, 100])
				await until(func(): return bowl("r").runs, 8.0)
				await stand(Vector3(-5, 0, 91.5))
				await rain([-10, 100])
				await until(func(): return lip("m").runs, 8.0)
				await wait(1.6)
				await climb("m", 40.0)
			await w_._go(Vector3(0, 0, 106), 2.0)
		"home":
			await river(m)
		"drink":
			for i in 6: # over the edge beside the new waterfall, terrace after terrace
				await w_._go(Vector3(0, 0, 30.5), 2.0)
				if m._scene or m.done:
					break
			await until(func(): return m.done, 90.0)


## Hold the rain before the head of the water and walk with it.
func river(m: SliceTask) -> void:
	var x = extra("river")
	await w_go(Vector3(4, 0, 234))
	var held := false
	var from := lv.elapsed
	var told := 0.0
	while not x.on and lv.elapsed - from < 420.0:
		if not lv.story.talk.is_empty():
			await walker._talk_on()
		var near: Array = walker.play._foes(9.0)
		if h.dead or not near.is_empty():
			if held:
				press("s_attack", false)
				held = false
				point(Vector3.INF)
			await walker._slay()
			if not near.is_empty() and not h.dead:
				await walker._blow(near)
			continue
		var way: String = x.trail[-1]
		var y: Dictionary = x.ways[way]
		var to: Vector3 = x.place(way, minf(x.head + 3.0, y.long))
		if x.head + 6.0 > y.long or y.kind == "earth": # a fork: the rain goes well into the bed of stone, also back out of the cracked earth
			for q in x.ways.values():
				if q.after == (way if y.kind != "earth" else y.after) and q.kind != "earth":
					to = x.place(q.id, 6.0)
		for q in x.d.dams:
			if q.way == way and not q.open and x.head > float(q.at) - 6.0:
				to = q.node.global_position
		for q in x.d.weirs:
			var weir = extra(q.by)
			if q.way == way and not weir.passes() and x.head > float(q.at) - 5.0:
				var b: Array = weir.d.block.at
				to = lv.ground(b)
				if weir.roots > 0.0:
					to = x.place(way, minf(x.head + 2.0, y.long))
		if lv.elapsed > told + 10.0:
			told = lv.elapsed
			print("    river: %s %.0f of %.0f, he %s, to %s, rain %s, held %s, near %d" % [way, x.head, y.long, h.position.snappedf(0.1), to.snappedf(0.1), lv.gifts.rain_at().snappedf(0.1), held, near.size()], " stick %.1v way %.1v vel %.1v in %s act %s steer %.1v" % [h._stick(), lv.views.way(h._stick()), h.mover.vel, h.input_enabled, h.action, lv.views.ahead()])
		point(to)
		if held and not lv.gifts.aim.on and lv.gifts.get("_walk").is_empty():
			held = false
			press("s_attack", false)
		if not held and lv.gifts.wait.get("varuna", 0.0) <= 0.0:
			lv.using_pad = false
			await walker._press("s_gift", 3)
			await wait(0.08)
			press("s_attack")
			held = true
			await wait(0.1)
		var beside: Vector3 = to + (h.position - to).slide(Vector3.UP).normalized() * 5.0
		if walker._flat(h.position, to) > 6.5:
			walker._steer(beside)
		else:
			walker._stop()
		await t._frames(3)
	press("s_attack", false)
	point(Vector3.INF)
	walker._stop()
	await until(func(): return m.done, 8.0)



func w_go(p: Vector3) -> void:
	await walker._go(p, 1.5)
