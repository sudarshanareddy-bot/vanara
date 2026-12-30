extends RefCounted
## The robot's way through the puzzles of Hanuman's Leap, with the real buttons. The robot of walk_tests.gd calls solve() for each "solve" step.

const LAST := 100.0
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
		"down": await down()
		"surf": await surf()
		"off": await off()
		"leap": await leap()
	for i in 120:
		if m.done:
			break
		await t._frames(2)


func extra(id: String) -> Variant:
	for x in lv.extras:
		if x.id == id:
			return x
	return null


func ok(yes: bool, what: String) -> bool:
	t._check(yes, what if yes else "%s; he is at %s, %s" % [what, h.position, h.mover.state])
	return yes


## On foot past these places, one after the other; false if he sticks.
func go(points: Array, near := 0.8, secs := 40.0) -> bool:
	for q in points:
		var p := Vector3(q[0], 0, q[1])
		var from: float = lv.elapsed
		while w._flat(p, h.position) > near:
			w._steer(p)
			await t._frames(2)
			if lv.elapsed - from > secs:
				w._stop()
				print("    sticks on his way to %s, at %s, %s" % [q, h.position, h.mover.state])
				return false
	w._stop()
	await t._frames(10)
	return true


func touch() -> void:
	await w._press("s_interact")
	await t._frames(60)


func look(q: Array) -> void:
	h.facing = atan2(q[0] - h.position.x, q[1] - h.position.z)
	await t._frames(2)


func strike(q: Array) -> void:
	for i in 4:
		await look(q)
		await w._press("s_attack")
		await t._frames(40)


## Over a cleft in one bound: a run, a jump at the edge, a second in the air.
func bound(to: Array, twice := true, near := 1.2) -> bool:
	var p := Vector3(to[0], 0, to[1])
	w._steer(p)
	await t._frames(8)
	Input.action_press("s_jump")
	await t._frames(3)
	Input.action_release("s_jump")
	var n := 0
	while n < 240:
		n += 1
		w._steer(p)
		if n == 24 and twice:
			Input.action_press("s_jump")
		if n == 27:
			Input.action_release("s_jump")
		await t._frames(1)
		if h.mover.grounded() and n > 20 or w._flat(p, h.position) < 0.25 and not h.mover.grounded() and h.mover.vel.y < -4.0 and n > 30:
			break
	w._stop()
	while not h.mover.grounded() and n < 400:
		n += 1
		await t._frames(1)
	await t._frames(6)
	return w._flat(p, h.position) < near + 1.5


# ------------------------------------------------------------------ with Sampati down the cliff
func down() -> void:
	var b: Variant = extra("sampati")
	var c: Variant = extra("way_down")
	var bird: Array = b.folk[0].q.at
	await go([[bird[0], bird[1] - 1.2]])
	await touch()
	if not ok(h.bears == b, "Sampati lies in his arms"):
		return
	# with him he cannot jump, strike or go over the edge
	var y := h.position.y
	Input.action_press("s_jump")
	await t._frames(12)
	Input.action_release("s_jump")
	ok(h.position.y < y + 0.3, "with Sampati he cannot jump")
	await go([[-18, 94], [-20, 87], [-14, 84], [-10.5, 83.4]])
	w._steer(Vector3(10, 0, 80))
	await t._frames(150)
	w._stop()
	ok(h.position.x < -3.0, "with Sampati he does not come over the first cleft")
	await go([[-10.5, 83.4]])
	await touch()
	ok(h.bears == null, "Sampati is set down")
	await go([[-7.2, 83.0]], 0.5)
	await strike([-2, 82.0])
	await t._frames(90)
	if not ok(c.lies("first"), "the first stone falls over the cleft"):
		return
	await go([[b.folk[0].f.position.x + 1.1, b.folk[0].f.position.z]])
	await touch()
	ok(h.bears == b, "he lifts Sampati again")
	ok(await go([[-7, 83], [-2, 82], [6, 80.7], [10, 80], [17, 76], [15, 69], [8, 66], [3.5, 65.0]]), "over the first stone, and round to the second cleft")
	await touch()
	await go([[-1.6, 63.8]], 0.4)
	ok(await bound([-10.5, 62.2]), "alone he leaps over the second cleft")
	await go([[-10.7, 62.1]], 0.5)
	await strike([-6, 63.0])
	await t._frames(90)
	if not ok(c.lies("second"), "the second stone falls back over the cleft"):
		return
	await go([[-6, 63], [2.4, 64.8]])
	await touch()
	ok(h.bears == b, "Sampati again, at the second cleft")
	ok(await go([[-2, 63.9], [-9.7, 62.2], [-20, 60], [-29, 57], [-29, 49], [-21, 45]]), "over the second stone")
	# the lowest leg: one stone for two clefts
	var a0 := Vector2(7, 33)
	var a1 := Vector2(-21, 45)
	var on := func(m: float, aside := 0.0) -> Array:
		var u := (a1 - a0).normalized()
		var p := a0 + u * m + Vector2(-u.y, u.x) * aside
		return [p.x, p.y]
	ok(await go([on.call(25.5), on.call(21.5), on.call(16.4)]), "over the third stone")
	await go([on.call(14.0, -2.4)], 0.6, 12.0)
	await touch()
	print("    Sampati waits at %s" % b.folk[0].f.position)
	await go([on.call(17.2)], 0.6)
	await touch()
	await t._frames(260)
	if not ok(c.lies("third"), "he draws the third stone over the last cleft"):
		return
	var f: Vector3 = b.folk[0].f.position
	await go([[f.x + 1.0, f.z - 0.4]], 0.6, 12.0)
	await touch()
	ok(h.bears == b, "Sampati for the last time")
	ok(await go([on.call(11.5), on.call(6.5), on.call(0.5), [12, 25], [14, 14], [21.6, 16.6]]), "down to the beach")
	await t._frames(30)


# ------------------------------------------------------------------ from stone to stone
func surf() -> void:
	var x: Variant = extra("stones")
	await go([[33, 9.2]], 0.8)
	# once he misses: the sea brings him back
	h.position = Vector3(44, 3, 6)
	h.mover.place(h.position)
	x._out = true
	await t._frames(240)
	ok(h.position.distance_to(lv.ground(x.d.back)) < 6.0, "the sea brings him back to the shore")
	for try in 3:
		await go([[33.6, 9.4]], 0.8)
		for s in x.stones:
			if not await bound([s.at.x, s.at.z], true, s.r):
				break
			if absf(h.position.y - s.at.y) > 0.8:
				break
		await t._frames(150)
		if x.on:
			break
		print("    try %d ends at %s" % [try, h.position])
	ok(x.on, "he comes out to the last stone")


# ------------------------------------------------------------------ the hermit and the child
func off() -> void:
	var b: Variant = extra("people")
	var c: Variant = extra("hermitage")
	var u0 := Vector2(-4, 101)
	var u1 := Vector2(24, 113)
	var u := (u1 - u0).normalized()
	var on := func(m: float, aside := 0.0) -> Array:
		var p := u0 + u * m + Vector2(-u.y, u.x) * aside
		return [p.x, p.y]
	await go([[-14, 95], [-4, 101], on.call(2.0)])
	ok(await bound(on.call(12.0)), "alone over the cleft to the hermit's place")
	await go([on.call(18.0), on.call(22.5), on.call(27.5)])
	var child: Dictionary = b.folk[0]
	await go([[child.f.position.x - 1.1, child.f.position.z]], 0.6)
	await touch()
	ok(is_same(b.held, child), "the child is in his arms")
	ok(await go([on.call(27.5), on.call(22.5), on.call(14.0, 2.6)]), "over the stone with the child")
	await touch()
	await go([on.call(18.2)], 0.5)
	await touch()
	await t._frames(260)
	if not ok(c.lies("fourth"), "he draws the stone over the other cleft"):
		return
	for m in [child, b.folk[1]]:
		var f: Vector3 = m.f.position
		await go([[f.x - 1.0, f.z - 0.5]], 0.7, 12.0)
		await touch()
		ok(is_same(b.held, m), "%s is in his arms" % m.q.name)
		ok(await go([on.call(11.0), on.call(6.0), on.call(0.5), [m.q.to[0] + 1.0, m.q.to[1]]]), "%s: down to the ledge" % m.q.name)
		await t._frames(20)
		if not is_same(m, b.folk[1]):
			await go([on.call(0.5), on.call(6.0), on.call(11.5)])


# ------------------------------------------------------------------ over the sea
func leap() -> void:
	var x: Variant = extra("flight")
	for i in 100:
		if x.part() != "wait":
			break
		await t._frames(3)
	var from: float = lv.elapsed
	var seen := {}
	var grew := 0
	var shut := 0
	var missed := false
	while not x.on and lv.elapsed - from < 260.0:
		var part: String = x.part()
		if not seen.has(part):
			seen[part] = lv.elapsed - from
		if part == "sea" and "evening" in OS.get_cmdline_user_args(): # only to look at the end of the flight
			x._to_evening()
		match part:
			"press":
				Input.action_press("s_jump") if x.charge < 1.0 else Input.action_release("s_jump")
			"sea", "more", "evening":
				var up := sin(lv.elapsed * 0.7) > 0.5
				Input.action_press("s_jump") if up else Input.action_release("s_jump")
			"mainaka":
				Input.action_release("s_jump")
				if x._rock and x._rock_x - x.pos.x < 50.0 and not x._touched:
					await w._press("s_interact")
			"surasa":
				if x._t > 7.0 and grew < 3:
					grew += 1
					await w._press("s_attack")
					await t._frames(150)
				elif x._t > 7.0:
					await w._press("s_dodge")
			"inside":
				if x._turned and not missed: # the first time he waits too long
					Input.action_press("s_down")
		await t._frames(2)
	for a in ["s_down", "s_jump"]:
		Input.action_release(a)
	print("    the leap: %s, %.0f s" % [seen, lv.elapsed - from])
	ok(x.on, "Hanuman comes over the sea")
	await t._frames(270) # the closing words over the golden city
	ok(grew == 3 and x._touched, "he greets Mainaka and grows before Surasa")
