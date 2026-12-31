class_name HillTests
extends RefCounted
## part=hill level=rw_forbidden_hill: the burning pass, the gate tower, the altar and the Tree-Feller, as a player meets
## them. EXTRA=only=under|gorge|fire|tower|altar|feller takes one of them.

var t
var lv: SliceLevel
var h: SliceHero


static func run(tests, level: SliceLevel) -> void:
	var me := HillTests.new()
	me.t = tests
	me.lv = level
	me.h = level.hero
	me.h.max_hp = 9999.0
	me.h.hp = 9999.0
	var only := "under gorge fire tower altar feller"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			only = a.substr(5)
	for d in level.demons.duplicate():
		if d.group != "pass" or not "fire" in only:
			d.queue_free()
			level.demons.erase(d)
	for q in ["under", "gorge", "fire", "tower", "altar", "feller"]:
		if q in only:
			await me.call("_" + q)


func _x(id: String) -> SliceExtra:
	return lv.extras.filter(func(x): return x.id == id)[0]


func _put(p: Vector3) -> void:
	h.mover.place(p)
	h.position = p


func _press(a: String, frames := 4) -> void:
	Input.action_press(a)
	await t._frames(frames)
	Input.action_release(a)
	await t._frames(2)


func _until(secs: float, ok: Callable) -> bool:
	for i in int(secs * 60.0):
		if ok.call():
			return true
		await t._frames(1)
	return ok.call()


# ------------------------------------------------------------------ takedowns from above
## Each place where the runner gets his breath back, and each guard of the camp but the lookout, lies right under a tree he can sit in.
func _under() -> void:
	var spots := {}
	for q in lv.plan.d.tasks:
		if q.id == "torch":
			for i in q.rests:
				spots["rest %d" % i] = q.path[i]
		elif q.id == "cutters":
			for i in q.guards.size():
				if not q.guards[i].get("lookout", false): # he stands in the open: the one who has to be fought
					spots["%s %d" % [q.guards[i].kind, i]] = q.guards[i].at
	for k in spots:
		var p: Vector3 = lv.ground([spots[k][0], spots[k][1]])
		var best: SliceWorld.Perch = null
		var spare := -INF
		for q: SliceWorld.Perch in lv.world.near_perches(p, 14.0):
			var flat := Vector2(q.top.x - p.x, q.top.z - p.z).length()
			var left: float = minf(clampf(q.wide, h.UNDER.x, h.UNDER.y), 1.6 + q.top.y - p.y) - flat
			if left > spare and q.top.y - p.y > 1.8:
				spare = left
				best = q
		t._check(spare > 0.4, "%s at %s stands under a tree (%.1f m to spare; crown over %.1f, %.1f, %.1f m up)" % [k, spots[k], spare, best.top.x if best else 0.0, best.top.z if best else 0.0, best.top.y - p.y if best else 0.0])


# ------------------------------------------------------------------ the bones
func _towards(p: Vector3) -> void:
	var dir: Vector3 = ((p - h.position) * Vector3(1, 0, 1)).normalized()
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)
	var r := dir.dot(lv.views.right())
	var u := dir.dot(lv.views.ahead())
	Input.action_press("s_right" if r > 0.0 else "s_left", absf(r))
	Input.action_press("s_up" if u > 0.0 else "s_down", absf(u))


## Whoever falls into the gorge comes up again by two trees; the crossing itself goes from crown to crown.
func _gorge() -> void:
	for m in lv.missions:
		if m.id in ["ambush", "meet", "torch", "cutters", "axe_men"]:
			m.done = true
	var trees: Array = _x("way_out").trees
	_put(lv.ground([trees[0].at.x + 3.5, trees[0].at.z + 1.0]) + Vector3(0, 0.1, 0))
	await t._frames(30)
	t._check(h.position.y < 6.0, "he lies in the gorge (%.1f m up)" % h.position.y)
	for q in trees:
		_towards(q.at)
		await _press("s_jump")
		await _until(3.0, func(): return h.mover.perch == q.perch)
		t._check(h.mover.perch == q.perch, "a leap into the tree at %s (he is %s)" % [q.at.round(), h.position.round()])
		await t._frames(20)
	for i in 40:
		_towards(lv.ground([53, 91]))
		if i == 3:
			await _press("s_jump")
		await t._frames(3)
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)
	await t._frames(60)
	t._check(h.position.y > 13.0 and h.mover.perch == null, "and he stands at the edge again (%s)" % h.position.round())
	# over the gorge from crown to crown: the banyan, then two more, each a little higher, and down on the far edge
	_put(lv.ground([57.8, 96.0]) + Vector3(0, 0.1, 0))
	await t._frames(30)
	var far: Vector3 = lv.ground([67.0, 112.6])
	var last := h.position.y
	for q in [trees[0]] + _x("crossing_trees").trees:
		var from := h.position
		print("    crown at %.1v, top %.1v, wide %.1f; he at %.1v" % [q.at, q.perch.top, q.perch.wide, h.position])
		_towards(q.perch.top)
		await _press("s_jump")
		await _until(3.0, func(): return h.mover.perch == q.perch)
		t._check(h.mover.perch == q.perch, "one leap of %.1f m into the crown at %s (he is %s, %s)" % [Vector2(q.at.x - from.x, q.at.z - from.z).length(), q.at.round(), h.position.round(), h.mover.state])
		t._check(h.position.y > last - 1.0, "it is no lower than the last (%.1f after %.1f)" % [h.position.y, last])
		last = h.position.y
		await t._frames(20)
	for i in 50:
		_towards(far)
		if i == 3 or i == 9: # a leap and a second one in the air, as a player does it
			await _press("s_jump")
		await t._frames(3)
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)
	await t._frames(60)
	t._check(h.position.distance_to(far) < 5.0 and h.mover.perch == null and h.position.y > far.y - 0.5, "from the last crown he comes down on the far edge (%s, edge %s)" % [h.position.round(), far.round()])


# ------------------------------------------------------------------ the fire
func _fire() -> void:
	var f := _x("fire")
	var p: Vector2 = f.point(12.0)
	_put(lv.ground([p.x, p.y]) + Vector3(0, 0.1, 0))
	await t._frames(20)
	t._check(f.going, "the fire starts once he is in the pass")
	var was: float = f.at_
	await t._frames(120)
	t._check(f.at_ > was + 2.0, "it climbs (%.1f to %.1f)" % [was, f.at_])
	t._check(lv.demons.any(func(e): return e.kind in ["spy", "archer"]), "the men with fire stand in the pass (%s)" % str(lv.demons.map(func(e): return e.kind)))
	var lion: Dictionary = f._spouts[0]
	var at2: Vector2 = f.point(lion.s)
	var by: Vector3 = lion.at + (Vector3(at2.x, lion.at.y, at2.y) - lion.at).normalized() * 1.7
	_put(lv.ground([by.x, by.z]) + Vector3(0, 0.1, 0))
	await t._frames(10)
	was = f.at_
	await _press("s_interact")
	t._check(lion.used and f.at_ < was - 3.0, "the lion's water drives it back (%.1f to %.1f)" % [was, f.at_])
	f.held = 0.0
	f.at_ = f.his() + 4.0
	var hp := h.hp
	_put(lv.ground([at2.x, at2.y]) + Vector3(0, 0.1, 0))
	f.at_ = f.his() + 4.0
	await t._frames(50)
	t._check(h.hp < hp, "it burns whoever lets it pass")
	await t._frames(200)
	t._check(f._grove.trees.any(func(q): return q.down >= 0.0), "trees burn down behind it")
	var end: Vector2 = f.point(f._long - 0.5)
	_put(lv.ground([end.x, end.y]) + Vector3(0, 0.1, 0))
	t._check(await _until(2.0, func(): return f.on), "at the top it is over")


# ------------------------------------------------------------------ the tower
## Leaps with real keys from place to place: [screen metres, floor].
func _leap(from: Vector2, to: Vector2) -> bool:
	var w := _x("tower")
	var z: float = w.position.z - w.OUT * 0.5
	_put(Vector3(w.position.x - from.x, w._base + from.y * w.UP + 0.1, z))
	h.mover.vel = Vector3.ZERO
	await t._frames(12)
	var key := "s_right" if to.x > from.x else "s_left"
	Input.action_press(key)
	await _press("s_jump", 14)
	Input.action_press("s_jump")
	var got := false
	for i in 90:
		await t._frames(1)
		var u: float = w.position.x - h.position.x
		if absf(u - to.x) < 0.6 or (u > to.x) == (to.x > from.x):
			Input.action_release(key)
		if h.mover.state == "ground" and i > 20:
			break
	Input.action_release("s_jump")
	Input.action_release(key)
	await t._frames(6)
	got = absf(h.position.y - (w._base + to.y * w.UP)) < 0.5
	return got


func _tower() -> void:
	var w := _x("tower")
	_put(Vector3(w.position.x, w._base + 0.1, w.position.z - 1.0))
	await t._frames(60)
	t._check(lv.views.now.get("look", "") == "stage", "it is seen from the side")
	for q in [[Vector2(-2, 0), Vector2(-6, 1)], [Vector2(-4.4, 1), Vector2(0, 2)], [Vector2(1.4, 2), Vector2(6, 3)], [Vector2(4.4, 3), Vector2(0.5, 4)], [Vector2(0, 4), Vector2(-5, 5)], [Vector2(-4.0, 5), Vector2(-9.2, 5)], [Vector2(-9.4, 5), Vector2(-1.5, 6)]]:
		for l in w.ledges:
			if l.t >= 0.0:
				l.t = 99.0 # whole again: each leap is tried by itself
		_put(Vector3(w.position.x, w._base + 0.1, w.position.z - 1.0))
		await t._frames(4)
		var ok: bool = await _leap(q[0], q[1])
		t._check(ok, "a leap from %s to %s (he is %.1f m up, z %.1f)" % [q[0], q[1], h.position.y - w._base, h.position.z])
	var broken: Dictionary = w.ledges.filter(func(l): return l.kind == "cracked")[0]
	_put(Vector3(w.position.x - broken.u, broken.y + 0.1, w.position.z - 0.9))
	t._check(await _until(4.0, func(): return h.position.y < broken.y - 1.0), "a cracked ledge breaks under him")


# ------------------------------------------------------------------ the altar
func _altar() -> void:
	var a := _x("altar")
	_x("well").on = true
	for m in lv.missions:
		if m.id != "washed" and m.id != "peak":
			m.done = true
	_put(a.position + Vector3(0, 0.1, -2.6))
	lv.views.snap()
	await t._frames(20)
	print("  needs %s: %s, %.1f m off" % [a.d.needs, lv.story.holds(a.d.needs), h.position.distance_to(a.position)])
	await _press("s_interact")
	t._check(a.washing >= 0.0, "E washes the altar")
	t._check(await _until(14.0, func(): return a.on), "the water reaches the roots")
	await t._frames(30)
	t._check(lv.is_done("washed"), "and that step is done")
	t._check(a.carries(a.position + Vector3(0, 0, 4.0)) and not a.carries(a.position + Vector3(5, 0, 5)), "only the channel carries him so far")


# ------------------------------------------------------------------ the Tree-Feller
func _sit(tree: Dictionary) -> void:
	h.mover.place(tree.perch.top)
	h.mover._sit(tree.perch)


func _feller() -> void:
	var g := _x("court_trees")
	var a := _x("altar")
	var c := _x("curse")
	if not a.on:
		a.recall({"on": true})
		for m in lv.missions:
			m.done = m.id != "peak"
	lv.arena.told["intro"] = true
	_put(lv.ground([46, 218.8]) + Vector3(0, 0.6, 0))
	t._check(await _until(3.0, func(): return lv.boss != null), "he comes when the altar is clean")
	var b = lv.boss
	if b == null:
		return
	await t._frames(60)
	h.input_enabled = true
	t._check(g.still_up().size() == 9, "nine trees stand")
	var tree: Dictionary = g.trees[3]
	_sit(tree)
	await t._frames(5)
	t._check(g.his() == tree, "he sits in one of them")
	t._check(await _until(14.0, func(): return b.state == "exposed"), "the axe sticks in the trunk (%s)" % b.state)
	if h.mover.perch == null:
		_sit(tree)
	t._check(await _until(14.0, func(): return tree.down >= 0.0), "the second stroke fells it")
	t._check(h.mover.perch == null, "and he has to leave it")
	_sit(g.trees[0])
	b._set_state("chase")
	b.hp = b.max_hp * 0.71
	b.take_hit(200.0, h.position)
	t._check(await _until(6.0, func(): return g.still_up().size() == 5), "five are left (%d)" % g.still_up().size())
	await _until(5.0, func(): return b.state == "chase")
	b.take_hit(3000.0, h.position)
	t._check(await _until(6.0, func(): return g.still_up().size() == 1), "one is left (%d)" % g.still_up().size())
	await _until(5.0, func(): return b.state == "chase")
	b.take_hit(3000.0, h.position)
	t._check(b.stage == 2 and not b.dead, "he cannot fall before the last tree")
	_sit(g.trees[0])
	t._check(await _until(40.0, func(): return g.trees[0].down >= 0.0), "he fells the last tree")
	t._check(await _until(4.0, func(): return a.spread >= 1.0), "the water runs out over the court")
	_put(lv.ground([42, 224]) + Vector3(0, 0.1, 0))
	await t._frames(150)
	t._check(c.stone <= 0.0 and h.mover.state == "ground", "the ground holds him (%.1f)" % c.stone)
	t._check(b.stage == 3, "the last stage (%d)" % b.stage)
	for i in 3:
		b._met = i
		b._white = false
	b.move_name = "swing"
	b.turned_aside(true, h.position)
	t._check(await _until(3.0, func(): return b.state in ["stunned", "held", "dead"] or b.dead), "three parried blows bring him to his knees (%s)" % b.state)
	await _until(3.0, func(): return b.st_t > 0.7)
	b.take_hit(50.0, h.position)
	t._check(await _until(8.0, func(): return "boss" in lv.camps_broken), "he falls, and the level goes on")
	t._check(lv.stage == "roam" and not c.bites(), "the curse is over")
