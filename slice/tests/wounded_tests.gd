extends RefCounted
## The Road of the Wounded played by a robot with the real power: every gap bridged, the loose block, boulders, arrows.
## It stands beside the row, sets a stone, waits until the hindmost is free, sets the next.
##   tools/check.sh wounded:rw_road_wounded     EXTRA="--blocky old-world from=60 to=100" plays only that piece of the road

var t: Node
var lv: SliceLevel
var g: SlicePowers
var road: SliceExtra
var row: Node3D
var secs := 0.0


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	g = lv.gifts
	SliceKeys.pad = false
	if lv.mode != "play":
		lv.start_play()
	for x in lv.extras:
		if x.id == "road":
			road = x
	row = road.row
	await _wait(0.5)
	t._check(row.men.size() == 8, "eight people")
	var from := 0.0
	var to := 999.0
	for w in OS.get_cmdline_user_args():
		if w.begins_with("from="):
			from = float(w.substr(5))
		if w.begins_with("to="):
			to = float(w.substr(3))
	if from > 0.0:
		for q in road.d.grows:
			if from >= q[0]:
				g.grow("vishvakarma", q[1])
		for c in road.chutes:
			if from > c.wall:
				road._open(c)
		row.wake_at(from)
	for q in [[0, _ledges], [40, _gap.bind(46.0, [0, 0, 0, 0, 0, 0], "six stones, five of them his")], [66, _gap.bind(68.0, [0, 0, 0, 1, 2], "five, and up to the far side")],
			[88, _slab], [120, _viaduct], [156, _boulders], [181, _arrows], [211, _last]]:
		if q[0] >= from and q[0] < to:
			await q[1].call()
	if to > 300.0:
		await _until(func(): return road.on, 60.0)
		t._check(road.on, "all of them have come to the end (%.1f)" % row.back())


func _wait(s: float) -> void:
	await t._frames(int(s * 60.0))


## Seconds it took, or -1.
func _until(what: Callable, most: float) -> float:
	var n := 0
	while not what.call():
		await t._frames(1)
		n += 1
		if n > most * 60.0:
			return -1.0
	return n / 60.0


func _stand(s: float, l := -1.6) -> void:
	var p: Vector3 = road.at(s, l)
	p.y = lv.world.floor_at(Vector3(p.x, 60, p.z), 60.0, false).y
	lv.hero.mover.place(p + Vector3(0, 0.05, 0))
	lv.hero.position = lv.hero.mover.pos


## True when it stands there.
func _raise(s: float, high: int, l := 0.0, wall := false, from := INF) -> bool:
	if from < INF:
		_stand(from, (l if absf(l) > 1.0 else 1.2) if wall else -1.6) # behind his own wall
		await t._frames(5)
	var n: int = g.stones().size()
	var before := g.stones()
	g.height = high
	if not g.aim.on:
		g.choose_aim()
	g.aim.fixed = g.aim.on_top(road.at(s, l))
	await t._frames(4)
	var ok: bool = g.aim.ok
	if ok:
		Input.action_press("s_attack")
		await t._frames(30 if wall else 3)
		Input.action_release("s_attack")
		await t._frames(3)
	elif secs >= 0.0:
		print("   not at %.1f: %s" % [s, g.why])
	g.stop_aim()
	g.aim.fixed = Vector3.INF
	return ok and (g.stones().size() > n or g.stones().any(func(m): return not m in before))


## Where he may stand near s: on masonry, or on one of the stones.
func _near(s: float) -> float:
	for k in 60:
		for q in [s - k * 0.3, s + k * 0.3]:
			if road.paved(q) > -INF:
				return q
	return s


func _ledges() -> void:
	await _wait(1.0)
	t._check(row.why == "ledge" and row.front() < 14.0, "they stop before the ledge (%.1f, %s)" % [row.front(), row.why])
	for e in [[14.0, 23.0], [24.0, 31.5], [32.5, 44.0]]:
		await _raise(e[0] - 1.0, 0, 0.0, false, e[0] - 4.0 if e[0] > 14.0 else 11.0)
		var up := await _until(func(): return row.back() > e[0] + 0.2, 60.0)
		t._check(up > 0.0, "all eight are up the ledge at %.0f after %.0f s" % [e[0], up])
		if e[0] == 14.0:
			var m: Dictionary = g.stones()[0]
			await _until(func(): return row.back() > 14.5, 5.0)
			t._check(g.stones().size() == 1 and not row.needs(m), "and the stone is free again")


## A gap from `s`: a stone after the other, each as soon as one behind is free.
func _gap(s: float, high: Array, what: String) -> void:
	var there := await _until(func(): return row.why == "gap" and row.front() > s - 1.0 and row.men.all(func(m): return m.still > 0.3), 60.0)
	t._check(there >= 0.0, "they wait at the gap at %.0f" % s)
	var began := lv.elapsed
	var tries := 0
	var k := 0
	secs = -1.0
	while k < high.size() and tries < 400:
		tries += 1
		if await _raise(s + 1.9 * k + 0.9, high[k], 0.0, false, _near(s + 1.9 * k - 3.0)):
			k += 1
			if k == 5 and high.size() == 6:
				await _until(func(): return row.why == "gap" and row.men.all(func(m): return m.still > 0.2), 20.0)
				var held: int = g.stones().filter(func(m): return row.needs(m)).size()
				t._check(held == 4, "closed up they stand on four stones, so four would not be enough (%d)" % held)
		else:
			await _wait(0.2)
	var over: float = s + 1.9 * high.size()
	var up := await _until(func(): return row.back() > over + 0.2, 60.0)
	t._check(up >= 0.0 and k == high.size(), "%s: all over after %.0f s, %d refused (at %.1f to %.1f, %s; %d of %d stones)" % [what, lv.elapsed - began, tries - k, row.back(), row.front(), row.why, k, high.size()])


func _slab() -> void:
	await _until(func(): return row.why == "gap" and row.front() > 89.0, 60.0)
	_stand(87.0)
	await t._frames(5)
	secs = 0.0
	t._check(not await _raise(94.0, 0, 0.0, false, 87.0), "no stone stands in the torrent")
	await _raise(90.8, 0, 0.0, false, 87.0)
	await _wait(1.5)
	t._check(road.slabs[0].tilt > 0.2 and row.front() < 90.0, "a low stone does not lift it enough (%.2f)" % road.slabs[0].tilt)
	await _raise(90.8, 0, 0.0, false, 87.0) # taken back
	await _wait(1.0)
	await _raise(90.8, 1, 0.0, false, 87.0)
	var up := await _until(func(): return row.front() > 97.6, 20.0)
	t._check(up > 0.0, "the block lies level and carries them (%.2f, %.1f)" % [road.slabs[0].tilt, row.front()])
	await _gap(99.5, [0, 0, 0, 0, 0, 0], "from the block over the next gap")


func _viaduct() -> void:
	await _until(func(): return row.why == "gap" and row.front() > 125.0, 60.0)
	await _pier()


func _pier() -> void:
	secs = -1.0
	var began := lv.elapsed
	var plan := [[126.0, 0], [127.9, 0], [129.8, 0], [131.7, 1], [136.4, 1], [138.3, 0], [140.2, 0], [142.1, 0], [144.0, 1], [145.9, 2]]
	var k := 0
	var tries := 0
	while k < plan.size() and tries < 500:
		tries += 1
		# over the second gap the stones count from the old pier, a metre higher
		if await _raise(plan[k][0] + 0.9, plan[k][1], 0.0, false, _near(plan[k][0] - 3.0)):
			k += 1
		else:
			await _wait(0.2)
	var up := await _until(func(): return row.back() > 148.0, 60.0)
	t._check(up >= 0.0, "over the viaduct after %.0f s, %d refused (%.1f to %.1f, %s, %d stones)" % [lv.elapsed - began, tries - k, row.back(), row.front(), row.why, k])


func _boulders() -> void:
	secs = 0.0
	await _until(func(): return row.why == "boulder", 60.0)
	t._check(row.why == "boulder" and row.front() < 164.0, "they wait for the boulders (%.1f)" % row.front())
	var c: Dictionary = road.chutes[0]
	await _raise(163.5, 0, -1.0, true, 158.0)
	var got := await _until(func(): return c.broken, 8.0)
	if got < 0.0:
		g.clear()
		await _raise(164.5, 0, -1.0, true, 169.0)
		got = await _until(func(): return c.broken, 8.0)
	t._check(got > 0.0, "a boulder that a wall turns breaks their barrier (%.0f s)" % got)
	await _raise(164.0, 0, 2.0, true, 160.0)
	var up := await _until(func(): return row.back() > 166.0, 40.0)
	t._check(up > 0.0, "behind a wall they pass the chute (%.1f, %s)" % [row.back(), row.why])


func _arrows() -> void:
	await _until(func(): return row.why == "arrows", 40.0)
	t._check(row.why == "arrows" and row.front() < 182.0, "they wait before the arrows (%.1f, %s)" % [row.front(), row.why])
	secs = -1.0
	var k := 0
	var tries := 0
	var began := lv.elapsed
	while k < 4 and tries < 300:
		if k >= 2: # whoever takes a wall before they have come past it has to set it again
			await _until(func(): return row.back() > 182.0 + 5.7 * (k - 1), 20.0)
		tries += 1
		if await _raise(182.0 + 5.7 * (k + 0.5), 0, 0.0, true, 182.0 + 5.7 * k - 3.0):
			k += 1
		else:
			await _wait(0.3)
	var up := await _until(func(): return row.back() > 205.0, 60.0)
	t._check(up >= 0.0, "past the arrows behind two walls after %.0f s, %d refused (%.1f to %.1f)" % [lv.elapsed - began, tries - k, row.back(), row.front()])


func _last() -> void:
	await _until(func(): return row.why == "gap" and row.front() > 211.0, 40.0)
	secs = 0.0
	for k in 3:
		await _raise(212.9 + 1.9 * k, 0, 0.0, false, 209.0)
	await _wait(1.0)
	t._check(row.front() < 212.5, "a way alone is not enough, they see the arrows (%.1f %s)" % [row.front(), row.why])
	await _raise(214.8, 0, 0.0, true, 209.0)
	var up := await _until(func(): return row.back() > 218.0, 60.0)
	t._check(up > 0.0, "three for the way and a wall beside it (%.1f, %s)" % [row.back(), row.why])
