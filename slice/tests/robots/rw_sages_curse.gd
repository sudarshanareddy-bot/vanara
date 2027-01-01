extends RefCounted
## The robot's way through the well and the river stair of The Sage's Curse, with the real buttons. The robot of walk_tests.gd calls solve() for each "solve" step.

var w: Variant
var t: Node
var lv: SliceLevel
var h: SliceHero


func solve(walker: Variant, m: SliceTask) -> void:
	w = walker
	t = w.t
	lv = w.lv
	h = lv.hero
	match m.id:
		"stones": await well(extra("well"), m)
		"old_ones": await stair(extra("stairs"), m)
	for i in 120:
		if m.done:
			break
		await t._frames(2)


func extra(id: String) -> Variant:
	return lv.extras.filter(func(x): return x.id == id)[0]


func well(x: Variant, m: SliceTask) -> void:
	var at := lv.ground(x.d.at)
	await w._go(at, 2.4)
	for i in 40:
		if x.on or m.done:
			break
		h.facing = atan2(at.x - h.position.x, at.z - h.position.z)
		await w._press("s_interact" if x.left > 1 else "s_attack")
		await t._frames(50)
	t._check(x.on, "the well is cleared by hand (left %d, he is at %s)" % [x.left, h.position])


func rain(l: Dictionary) -> void:
	await w.clear_near()
	for i in 200: # until the power is ready again
		if lv.gifts.wait.get("varuna", 0.0) <= 0.0:
			break
		await t._frames(3)
	h.facing = atan2(l.mid.x - h.position.x, l.mid.z - h.position.z)
	SliceKeys.pad = true # the quick press of a gamepad: it goes to the nearest lock before him
	await w._press("s_gift", 2)
	await t._frames(3)
	if l.wet <= 0.0: # held, the spot moved with the stick
		await aimed(l)
	SliceKeys.pad = false
	await t._frames(20)
	if l.wet <= 0.0:
		print("    the rain missed %s: he is at %s, level %.2f" % [l.id, h.position, l.level])


func aimed(l: Dictionary) -> void:
	Input.action_press("s_gift")
	await t._frames(30)
	for i in 60:
		var v: Vector3 = (l.mid - lv.gifts.pad.at()) * Vector3(1, 0, 1)
		var r := v.dot(lv.views.right())
		var a := v.dot(lv.views.ahead())
		for q in [["s_aim_right", r], ["s_aim_left", -r], ["s_aim_up", a], ["s_aim_down", -a]]:
			if q[1] > 0.3:
				Input.action_press(q[0], clampf(q[1] * 0.4, 0.4, 1.0))
			else:
				Input.action_release(q[0])
		if v.length() < 1.2:
			break
		await t._frames(2)
	for q in ["s_aim_right", "s_aim_left", "s_aim_up", "s_aim_down"]:
		Input.action_release(q)
	Input.action_release("s_gift")
	await t._frames(3)


func on_foot(x: float, z: float) -> bool:
	var p := Vector3(x, h.position.y, z)
	for i in 400:
		if Vector2(p.x - h.position.x, p.z - h.position.z).length() < 0.6:
			w._stop()
			return true
		w._steer(p)
		await t._frames(2)
	w._stop()
	print("    stuck on the way to %s: he is at %s" % [p, h.position])
	return false


func leap(x: float, z: float, high: float) -> bool:
	var p := Vector3(x, 0, z)
	await w._press("s_jump", 14)
	var twice := false
	for i in 90:
		w._steer(p)
		if not twice and i == 6:
			twice = true
			await w._press("s_jump", 12)
		await t._frames(2)
		if h.mover.grounded() and h.position.y > high - 0.3:
			break
	w._stop()
	await t._frames(15)
	return h.position.y > high - 0.3


## Up past a lock: over the slipped blocks, or on the leaves where there are none.
func up(s: Variant, l: Dictionary) -> bool:
	var x: float = s.d.at[0]
	for turn in 5:
		if h.position.y > l.floor + 4.0:
			return true
		if l.ledges.is_empty():
			await on_foot(x + 1.5, l.z - 1.0)
			await on_foot(x, l.mid.z)
			await rain(l)
			for i in 200:
				if h.position.y > l.floor + 4.5:
					break
				await t._frames(3)
			await on_foot(x, l.z + s.D + 1.0)
			await on_foot(x, l.z + s.D + 3.0)
		else:
			var side: float = x + float(l.ledges[0]) * (s.W * 0.5 + s.THICK + 1.7)
			for q in s.locks: # fallen into one: out by its doors
				if s._inside(q, h.position) and h.position.y < q.floor + 3.0:
					await on_foot(x, q.z - 2.0)
			await on_foot(h.position.x, l.z - 2.2)
			await on_foot(side, l.z - 2.2)
			if await leap(side, l.z - 0.4, l.floor + 2.6):
				await leap(side, l.z + 4.0, l.floor + 5.0)
	print("    he could not get up at %s, he is at %s" % [l.id, h.position])
	return false


func stair(s: Variant, m: SliceTask) -> void:
	var x: float = s.d.at[0]
	var began := lv.elapsed
	t._check(lv.gifts.now() == "varuna", "the rain is his")
	while not s.on and lv.elapsed < began + 600.0:
		var k: int = s.riders.map(func(r): return r.k).min()
		var l: Dictionary = s.locks[k]
		var chain := [l] # what must run over, from below to above
		while chain[-1].above != "":
			chain.append(s.locks.filter(func(q): return q.id == chain[-1].above)[0])
		if not await up(s, l):
			break
		# trunks first
		var jam := chain.filter(func(q): return s._jammed(q.i))
		if not jam.is_empty():
			await to(s, jam[0])
			await rain(jam[0])
			await t._frames(300)
			continue
		var there: Array = s.riders.filter(func(r): return r.k == k)
		if not there.all(func(r): return r.in):
			await to(s, l) # out of the way, and wait for them
			await t._frames(20)
			continue
		await t._frames(60)
		chain.reverse()
		for q in chain:
			await to(s, q)
			await rain(q)
			for i in 100:
				if q.level >= 0.99:
					break
				await t._frames(3)
		print("    %.0f s: %s" % [lv.elapsed - began, s.report()])
		await t._frames(240)
	t._check(s.on, "the old ones are up the river stair, by rain alone, in %.0f s (%s)" % [lv.elapsed - began, s.report()])


## Stands on the terrace behind a lock, from where he reaches it.
func to(s: Variant, l: Dictionary) -> void:
	for q in s.locks:
		if q.i <= l.i and h.position.y < q.floor + 4.0:
			if not await up(s, q):
				return
	var side := 0.0 if l.i == s.locks.size() - 1 else 1.0
	await on_foot(s.d.at[0] + side, l.z + s.D + 1.6)
