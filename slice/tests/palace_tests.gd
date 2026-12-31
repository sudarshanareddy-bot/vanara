extends "res://slice/tests/rain_tests.gd"
## A Stranger in the Palace: part=palace level=rw_stranger. A robot follows the three guests from tree to tree, brings light to the clay,
## names the wrong one and the right one, and goes after the spy over the roofs.

func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	g = lv.gifts as SlicePowers
	await t.main._begin()
	await t._frames(20)
	if OS.get_cmdline_user_args().has("roofs"): # only the second half
		await _scene("nose")
		ex("guests").finish()
		await _secs(2.5)
		await _scene("unmask")
		await _over(ex("chase"))
		await _after(ex("chase"))
		return
	for e in lv.demons:
		e.set_physics_process(false)
		e.position.y -= 60.0
	var guests: SliceExtra = ex("guests")
	await _scene("nose")
	await _secs(0.5)
	# a clumsy one walks up to him
	var cook: Dictionary = guests.guests[0]
	await stand(lv.ground([12.5, 0.5]))
	await _secs(4.0)
	t._check(cook.state == "home", "while Angada stands before him the cook stays at his stove (%s)" % cook.state)
	for one in guests.guests:
		await _follow(one, guests)
	t._check(guests.watched() == 3 and not guests.proved(), "all three watched, but nothing is proved yet")
	for one in guests.guests:
		await _until(func(): return one.state == "home", 60.0)
		await _talk_to(one, guests)
	t._check(guests.guests.all(func(q): return q.heard) and not guests.proved(), "all three heard, still the clay is dark")
	# the lamp
	var clay: SliceExtra = ex("clay")
	await stand(lv.ground([7.0, 38.6]))
	await _secs(0.3)
	strike(clay.lamp().global_position.x, clay.lamp().global_position.z)
	await _secs(0.5)
	t._check(clay.lamp().lit > 0.0 and not clay.on, "lit in the wrong place it proves nothing")
	await go(-10.0, 38.6, 25.0)
	t._check(clay.cart.state == 0, "pushed along to the clay (at %.1f m)" % clay.cart.m)
	await _secs(12.5)
	strike(clay.lamp().global_position.x, clay.lamp().global_position.z)
	await _secs(0.6)
	t._check(clay.on, "its light falls on the clay")
	t._check(guests.proved(), "now he can be named")
	await _talk_to(cook, guests)
	t._check(not guests.on and not lv.pieces.is_on("stairs"), "the cook is not the spy, and nothing opens")
	await _until(func(): return guests.guests[2].state == "home", 60.0)
	await _talk_to(guests.guests[2], guests)
	t._check(guests.on, "the potter is")
	await _secs(2.5)
	t._check(lv.pieces.is_on("stairs"), "the way to the roofs is open")
	await _scene("unmask")
	await _over(ex("chase"))
	await _after(ex("chase"))


## The scene is not watched: its step is done.
func _scene(id: String) -> void:
	await _secs(0.5)
	for m in lv.missions:
		if m.id == id and not m.done:
			m.reset() # stops it, if it has begun
			m._finish()
	await _secs(0.5)


func _until(f: Callable, secs: float) -> bool:
	for i in int(secs * 60.0):
		if f.call():
			return true
		h.hp = h.max_hp
		await t._frames(1)
	return false


func _talk_to(one: Dictionary, guests: SliceExtra) -> void:
	var a := deg_to_rad(float(one.d.face))
	var at: Vector3 = one.way[0] + Vector3(sin(a), 0, cos(a)) * 1.8
	await stand(at)
	await _secs(0.4)
	await tap("s_interact")
	t._check(guests.on or not guests._lines.is_empty(), "%s answers (from %s, he %s at %s; %s)" % [one.d.name, h.position, one.state, one.node.global_position, h.mover.state])
	await _until(func(): return guests._lines.is_empty(), 30.0)


## From the crown nearest to him, and on to the next one when he walks on.
func _follow(one: Dictionary, guests: SliceExtra) -> void:
	var n: Node3D = one.node
	var hops := 0
	var far := 0.0
	for i in int(75.0 * 6.0):
		if one.seen:
			break
		var best: SliceWorld.Perch = h.mover.perch
		for p: SliceWorld.Perch in lv.world.perches:
			if p.top.y - n.global_position.y < 2.8:
				continue
			if best == null or p.top.distance_to(n.global_position) < best.top.distance_to(n.global_position) - 2.0:
				best = p
		if best != h.mover.perch:
			if h.mover.perch:
				hops += 1
				far = maxf(far, Vector2(best.top.x - h.position.x, best.top.z - h.position.z).length())
			h.mover.place(best.top)
			h.mover._sit(best)
		h.hp = h.max_hp
		await t._frames(10)
	t._check(one.seen, "%s shows what he hides (%d hops, the longest %.1f m; %s %d)" % [one.d.name, hops, far, one.state, one.i])


## Runs and leaps as the spy does.
func _over(chase: SliceExtra) -> void:
	var way: Array = chase.d.way
	for i in range(0, 15):
		var q: Array = way[i]
		if i == 0:
			await stand(lv.ground([0, 55]))
			await _secs(0.3)
		if q.size() > 2:
			await go(h.position.x - (q[0] - h.position.x) * 0.3, h.position.z - (q[1] - h.position.z) * 0.3, 2.0, 0.4) # a few steps back, for the run
			_leap(Vector3(q[0], 0, q[1]))
		if not await go(q[0], q[1], 14.0, 1.2):
			t._check(false, "over the roofs: stuck at %s on the way to point %d %s" % [h.position, i, q])
			return
	t._check(h.position.y > 6.0, "over the roofs to the terrace (%.1f m high)" % h.position.y)
	t._check(not chase.on and chase.leg >= 12, "he keeps his lead and waits there (%d)" % chase.leg)
	t._check(not lv.pieces.is_on("bells"), "the way down is shut until they are beaten")


## The men on the terrace fall, the spy runs on, and the step ends by itself when he has no way out.
func _after(chase: SliceExtra) -> void:
	var fight: SliceTask = lv._mission("over_the_wall")
	for e in lv.demons:
		if is_instance_valid(e):
			e.set_physics_process(true)
	for i in 60:
		if fight.done:
			break
		for f in fight.foes():
			if is_instance_valid(f) and not f.dead:
				f.take_hit(99999.0, f.position * 2.0 - h.position)
		await _secs(0.5)
	t._check(fight.done, "the terrace is won")
	var way: Array = chase.d.way
	for i in range(15, way.size() - 1):
		var q: Array = way[i]
		if q.size() > 2:
			await go(h.position.x - (q[0] - h.position.x) * 0.3, h.position.z - (q[1] - h.position.z) * 0.3, 2.0, 0.4)
			_leap(Vector3(q[0], 0, q[1]))
		if not await go(q[0], q[1], 14.0, 1.2):
			print("    stuck at %s on the way to point %d %s" % [h.position, i, q])
	await go(way[-1][0], way[-1][1], 14.0, 4.0)
	await _until(func(): return chase.on, 6.0)
	await _secs(1.0)
	t._check(chase.on and lv._mission("roofs").done, "he has no way out, and the step ends by itself (leg %d of %d, he %s, spy %s)" % [chase.leg, way.size(), h.position.snappedf(0.1), chase.runner.global_position.snappedf(0.1)])


func _leap(to: Vector3) -> void: # off at the edge
	for i in 200:
		var way := ((to - h.position) * Vector3(1, 0, 1)).normalized()
		if h.mover.grounded() and lv.world.floor_at(h.position + way * 0.7 + Vector3(0, 0.4, 0), 0.0, false).y < h.position.y - 1.5:
			break
		await t._frames(1)
	await tap("s_jump")
	await _secs(0.34)
	await tap("s_jump")
