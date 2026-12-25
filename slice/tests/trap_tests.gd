extends "res://slice/tests/fight_tests.gd"
## Checks lifting, carrying, throwing, bodies, and every trap, through the
## real buttons.   godot --headless --fixed-fps 60 -- --slice-tests part=traps

const X := -8.0 ## away from who waits to talk at the start
const HERE := Vector3(X, 0, 3)


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	lv.using_pad = true
	_placed()
	_clear_demons()
	for th in lv.loose.all.duplicate():
		th.node.queue_free()
	lv.loose.all.clear()
	for tr in lv.traps.all.duplicate():
		tr.queue_free()
	lv.traps.all.clear()
	# all of it, or some: only=lift,pit
	var some: Array = ["lift", "throws", "body", "pit", "snare", "log", "darts", "fire", "rocks", "own", "saved", "full_arms"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("only="):
			some = a.substr(5).split(",")
	for q in some:
		await call("_" + q)


func _clear_demons() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()


## What the level itself places stands where it can work.
func _placed() -> void:
	for th in lv.loose.all:
		var p := th.home
		t._check(lv.world.collide(p, 0.25).n == Vector3.ZERO and lv.world.grad(p.x, p.z).length() < 1.0 and p.y > SliceWorld.WATER, "%s at (%.1f, %.1f) lies free" % [th.kind, p.x, p.z])
	for tr in lv.traps.all:
		var c := lv.world.collide(tr.at, 0.5) if tr.d.kind != "darts" else {"n": Vector3.ZERO}
		t._check(c.n == Vector3.ZERO, "%s at (%.1f, %.1f) stands free" % [tr.id, tr.at.x, tr.at.z])
		if tr.d.kind == "log":
			var long := Vector2(tr.end.x - tr.top.x, tr.end.z - tr.top.z).length()
			tr.release()
			for i in 900:
				tr.tick(1.0 / 60.0)
			t._check(tr.gone >= long - 0.5, "%s rolls all the way (%.1f of %.1f)" % [tr.id, tr.gone, long])
			tr.reset()


func _at(at := HERE, face := 0.0) -> void:
	h.revive(lv.ground([at.x, at.z]))
	h.crouch(false)
	h.facing = face
	h.invuln = 0.0
	await _wait(0.1)


func _calm(at: Vector3, face := 0.0) -> SliceDemon:
	var d := _more(at, 60.0)
	d.state = "guard"
	d.home = at
	d.facing = face
	d._goal_yaw = face
	return d


## With a log in his arms he brushes a tree and does not climb it; with empty hands he does.
func _full_arms() -> void:
	var right := Vector3(-1, 0, 1).normalized()
	for cell in lv.world.limbs.values():
		for l in cell:
			var from: Vector3 = l.a - right * 1.5
			from.y = lv.height_at(from.x, from.z)
			if not l.steep() or l.prev or absf(l.a.y - from.y) > 0.8 or lv.world.collide(from, 0.5).n != Vector3.ZERO or from.y < SliceWorld.WATER + 0.3:
				continue
			for full in [false, true]:
				h.mover.place(from)
				h.position = from
				await _wait(0.2)
				var th: SliceLoose.Thing = null
				if full:
					th = lv.loose.lay("log", from + right * 0.4)
					await _press("s_interact")
					await _wait(0.9)
				Input.action_press("s_right")
				var climbed := false
				for i in 60:
					await _wait(0.02)
					climbed = climbed or h.mover.on_climb()
				Input.action_release("s_right")
				if not full and not climbed: # no good trunk to try it on
					break
				if full:
					t._check(lv.loose.held == th and not climbed, "with a log in his arms he does not climb the tree he brushes")
					await _press("s_interact")
					await _wait(0.3)
					lv.loose.all.erase(th)
					th.node.queue_free()
					return
	t._check(false, "a trunk to try it on")


func _lift() -> void:
	for kind in ["stone", "pot", "firepot", "log", "boulder"]:
		await _at()
		var th := lv.loose.lay(kind, lv.ground([X, 4.0]))
		await _wait(0.1)
		t._check("Lift" in lv.tip, "a hint to lift the %s" % kind)
		await _press("s_interact")
		await _wait(1.0)
		t._check(lv.loose.held == th and th.node.global_position.y > h.position.y + 1.5, "the %s is over his head" % kind)
		t._check(not lv.hud == null and "Throw" in lv.tip, "a hint to throw it")
		var from := h.position
		Input.action_press("s_right")
		await _wait(0.6)
		Input.action_release("s_right")
		var far := h.position.distance_to(from)
		t._check(far > 1.0 and far < 5.2, "he walks with the %s (%.1f m)" % [kind, far])
		await _press("s_interact")
		await _wait(0.3)
		t._check(lv.loose.held == null and th.node.global_position.y < h.position.y + 0.8, "and sets it down again")
		lv.loose.all.erase(th)
		th.node.queue_free()
	await _at()
	var s := lv.loose.lay("log", lv.ground([X, 4.0]))
	await _press("s_interact")
	await _wait(0.9)
	h.take_hit(5.0, h.position + Vector3(1, 0, 0))
	await _wait(0.1)
	t._check(lv.loose.held == null, "a blow makes him drop it")
	lv.loose.all.erase(s)
	s.node.queue_free()


func _throws() -> void:
	for kind in ["stone", "boulder", "log", "pot", "firepot"]:
		await _at()
		var th := lv.loose.lay(kind, lv.ground([X, 3.8]))
		var d := _foe(lv.ground([X, 10.0]), 400.0)
		var d2 := _more(lv.ground([X + 1.0, 10.3]), 400.0)
		d.net_him() # they hold still
		d2.net_him()
		await _press("s_interact")
		await _wait(1.0)
		h.facing = 0.0
		await _press("s_attack")
		await _wait(0.25)
		t._check(lv.loose.held == null, "the %s leaves his hands" % kind)
		await _wait(1.6)
		t._check(d.hp < 400.0, "the thrown %s strikes him (%d)" % [kind, 400 - d.hp])
		if kind in ["boulder", "log", "firepot"]:
			t._check(d2.hp < 400.0, "and the one beside him (%d)" % (400 - d2.hp))
		await _wait(2.4 if kind == "log" else 0.0)
		t._check(th.state == ("gone" if th.d.get("breaks", false) else "lies") or not is_instance_valid(th.node), "then the %s %s" % [kind, th.state])
		await _wait(0.7)
		if kind == "firepot":
			t._check(lv.loose.fires.size() == 1, "the ground burns")
			h.revive(d.position)
			h.invuln = 0.0
			await _wait(0.8)
			t._check(h.hp < h.max_hp, "and burns him too")
			await _wait(4.0)
			t._check(lv.loose.fires.is_empty(), "until it burns out")
		if th in lv.loose.all:
			lv.loose.all.erase(th)
			th.node.queue_free()
	# at somebody who runs across
	var hits := 0
	for side in [-1.0, 1.0]:
		await _at()
		lv.loose.lay("stone", lv.ground([X, 3.8]))
		var d := _foe(lv.ground([X - side * 3.0, 9.5]), 400.0)
		d.net_him()
		await _press("s_interact")
		await _wait(0.6)
		h.facing = atan2(d.position.x - h.position.x, d.position.z - h.position.z)
		for i in 75:
			d.position.x += side * 3.5 / 60.0
			if i == 20:
				Input.action_press("s_attack")
			if i == 23:
				Input.action_release("s_attack")
			await _wait(1.0 / 60.0)
		hits += int(d.hp < 400.0)
	t._check(hits == 2, "a stone meets one who runs across (%d of 2)" % hits)
	_clear_demons()
	lv.loose.clear()
	# noise
	await _at()
	_clear_demons()
	var g := _calm(lv.ground([X + 6.0, 16.0]), 0.0)
	lv.loose.lay("stone", lv.ground([X, 3.8]))
	await _press("s_interact")
	await _wait(0.6)
	h.facing = 0.0
	await _press("s_attack")
	await _wait(1.6)
	t._check(g.state == "suspect", "a thrown stone draws a guard (%s)" % g.state)
	lv.loose.all.clear()


func _body() -> void:
	await _at()
	_clear_demons()
	var d := _calm(lv.ground([X, 4.2]), 0.0)
	h.crouch(true)
	await _wait(0.1)
	await _press("s_interact")
	await _wait(3.5)
	print("  .. ", is_instance_valid(d), " ", d.state if is_instance_valid(d) else "", " ", d.lies if is_instance_valid(d) else 0, " ", h.takedown)
	t._check(is_instance_valid(d) and d.dead and d.lies > 30.0, "taken in silence, he lies there")
	if not is_instance_valid(d):
		return
	h.position = d.position + Vector3(0, 0, -1.0)
	h.facing = 0.0
	await _wait(0.2)
	t._check("Lift" in lv.tip, "a hint to lift him: " + lv.tip)
	await _press("s_interact")
	await _wait(1.0)
	t._check(d.carried and d.position.y > h.position.y + 1.2, "he carries the body")
	Input.action_press("s_right")
	await _wait(0.5)
	Input.action_release("s_right")
	await _press("s_interact")
	await _wait(0.3)
	t._check(not d.carried and absf(d.position.y - h.position.y) < 0.5, "and lays it down")
	var th: SliceLoose.Thing = lv.loose.all.filter(func(q): return q.who == d)[0]
	for i in 12: # a body laid in the bushes is hidden: this one must lie in the open
		if lv.world.cover_at(d.position.x, d.position.z):
			d.position = lv.ground([d.position.x + 0.5, d.position.z])
	t._check(not lv.world.cover_at(d.position.x, d.position.z), "he lies in the open")
	var o := _calm(d.position + Vector3(0, 0, 6.0), PI)
	h.revive(lv.ground([X - 12.0, -6]))
	await _wait(0.6)
	t._check(o in th.seen_by and o.state == "suspect", "another guard finds him")
	d.lies = 0.05
	await _wait(3.2)
	t._check(not is_instance_valid(d) and lv.loose.all.all(func(q): return q.who == null), "in the end he burns to ash")
	_clear_demons()


func _pit() -> void:
	lv.world._sink([0.5, 14.5])
	var tr := lv.traps.add({"kind": "pit", "at": [0.5, 14.5]}, "pit1")
	lv.traps.settle()
	await _at(Vector3(0.5, 0, 10.5))
	h.hp = h.max_hp
	Input.action_press("s_up")
	Input.action_press("s_right")
	await _wait(0.75)
	Input.action_release("s_up")
	Input.action_release("s_right")
	await _wait(1.0)
	t._check(tr.state == "sprung" and h.hp < h.max_hp, "he falls in the pit (%s, %d health, y %.1f)" % [tr.state, h.hp, h.position.y - tr.at.y])
	h.jump(Vector3(0, 0, -1))
	await _wait(0.4)
	h.jump(Vector3(0, 0, -1))
	await _wait(1.0)
	t._check(h.position.y > tr.at.y - 0.5, "and jumps out again (%.1f)" % (h.position.y - tr.at.y))
	lv.traps.clear()
	t._check(tr.state == "set" and tr.cover != null, "covered again after a fall")
	# jumps over
	await _at(Vector3(0.5, 0, 11.5))
	Input.action_press("s_up")
	Input.action_press("s_right")
	await _press("s_jump")
	await _wait(0.35)
	await _press("s_jump")
	await _wait(0.5)
	Input.action_release("s_up")
	Input.action_release("s_right")
	await _wait(0.6)
	t._check(tr.state == "set" and h.position.z > 16.0, "he can jump over it (%.1f)" % h.position.z)
	# a hunter runs in
	var d := _more(lv.ground([0.5, 11.0]), 60.0)
	d.facing = 0.0
	h.revive(lv.ground([0.5, 20.0]))
	await _wait(2.5)
	t._check(tr.state == "sprung" and (not is_instance_valid(d) or d.dead), "a rakshasa who runs after him falls in and dies")
	_clear_demons()
	# knocked into the open pit
	d = _foe(lv.ground([0.5, 12.6]), 60.0)
	d.take_hit(1.0, d.position + Vector3(0, 0, -1), 2.0, "down")
	await _wait(1.6)
	t._check(not is_instance_valid(d) or d.dead, "one knocked into the open pit dies")
	# a calm one goes round it
	lv.traps.clear()
	_clear_demons()
	d = _calm(lv.ground([0.5, 11.0]), 0.0)
	d.beat = [lv.ground([0.5, 18.5]), lv.ground([0.5, 11.0])]
	h.revive(lv.ground([-14, 0]))
	await _wait(9.0)
	t._check(tr.state == "set" and is_instance_valid(d) and d.position.z > 15.0, "a guard on his beat walks round it (%.1f)" % d.position.z)
	_clear_demons()
	await _at(Vector3(0.5, 0, 12.5))
	t._check("leaves off" in lv.tip, "a hint at the edge: " + lv.tip)
	Input.action_press("s_interact")
	await _wait(0.3)
	t._check(lv.hud.held() > 0.0, "a circle fills while he works")
	Input.action_release("s_interact")
	await _wait(0.15)
	t._check(lv.hud.held() == 0.0 and tr.state != "safe", "he lets go: the circle is gone")
	await _press("s_interact", 1.1)
	t._check(tr.state == "safe", "and he uncovers it")
	await _wait(0.15)
	t._check(lv.hud.held() == 0.0, "it is done: the circle is gone")
	h.revive(lv.ground([0, 3]))


func _snare() -> void:
	var tr := lv.traps.add({"kind": "snare", "at": [-4, 6]}, "snare1")
	await _at(Vector3(-4, 0, 6))
	await _wait(0.5)
	t._check(h.caught == tr and h.position.y > tr.at.y + 0.8, "the snare has him")
	t._check("bite" in lv.tip, "a hint how to get free")
	for i in 7:
		await _press("s_interact")
	await _wait(0.2)
	t._check(h.caught == null and h.mover.grounded() and h.position.y < tr.at.y + 0.3, "he bites himself free")
	t._check(lv.hud.held() == 0.0, "and no circle stays on him")
	lv.traps.clear()
	h.revive(lv.ground([-4, 1])) # from the other side: here nothing makes him go round
	var d := _foe(lv.ground([-4, 8.6]), 80.0)
	await _wait(1.8)
	t._check(d.seized and d.state == "held", "a hunter hangs in it (%s)" % d.state)
	var was := d.hp
	h.revive(d.position + Vector3(0, -1.0, -1.6))
	h.facing = 0.0
	await _press("s_attack")
	await _wait(0.6)
	t._check(d.hp < was, "and can be struck there")
	d.hp = 80.0
	d.dead = false
	await _wait(7.0)
	t._check(not d.seized and d.position.y < tr.at.y + 0.4, "until it tears")
	_clear_demons()
	lv.traps.clear()
	await _at(Vector3(-4, 0, 4.7))
	h.crouch(true)
	await _wait(0.2)
	await _press("s_interact", 1.1)
	t._check(tr.state == "safe", "he can untie it")


func _log() -> void:
	var line := {"kind": "log", "at": [2, 8], "wire": [[-2, 9], [2, 9]], "from": [0, 2], "to": [0, 20]}
	var tr := lv.traps.add(line, "log1")
	await _at(Vector3(0, 0, 8.0))
	h.crouch(true)
	Input.action_press("s_up")
	Input.action_press("s_right")
	await _wait(0.8)
	t._check(tr.state == "set" and h.position.z > 9.3, "crouching he steps over the line (%.1f)" % h.position.z)
	Input.action_release("s_up")
	Input.action_release("s_right")
	await _at(Vector3(0, 0, 8.0))
	h.hp = h.max_hp
	Input.action_press("s_up")
	Input.action_press("s_right")
	await _wait(0.3)
	Input.action_release("s_up")
	Input.action_release("s_right")
	t._check(tr.state == "sprung", "running he trips it")
	var d := _more(lv.ground([1.0, 14.0]), 100.0)
	d.net_him()
	await _wait(3.0)
	t._check(h.hp < h.max_hp, "the log hits him (%d)" % h.hp)
	t._check(d.hp < 100.0 or d.dead, "and the rakshasa behind him")
	t._check(lv.loose.all.any(func(q): return q.kind == "log"), "a piece of it is left to throw")
	_clear_demons()
	lv.traps.clear()
	await _at(Vector3(0, 0, 0.8))
	await _press("s_attack")
	await _wait(0.5)
	t._check(tr.state == "sprung", "a blow lets it go")
	lv.traps.all.erase(tr)
	tr.queue_free()
	lv.loose.all.clear()


func _darts() -> void:
	var tr := lv.traps.add({"kind": "darts", "at": [6, 6], "plate": [0, 6]}, "darts1")
	await _at(Vector3(0, 0, 6))
	h.hp = h.max_hp
	await _wait(1.5)
	t._check(h.hp < h.max_hp and h.poison > 0.0, "darts strike and poison him (%d, %d)" % [h.hp, h.poison])
	h.salves = 1
	h.use_salve()
	t._check(h.poison == 0.0, "a salve ends the poison")
	await _at(Vector3(0, 0, 6))
	h.hp = h.max_hp
	await _wait(0.1)
	h.revive(lv.ground([0, 9]))
	h.invuln = 0.0
	await _wait(1.2)
	t._check(h.hp >= h.max_hp, "who is gone in time is not hit")
	await _at(Vector3(5.0, 0, 6.0), PI / 2)
	for i in 3:
		await _press("s_attack")
		await _wait(0.5)
	t._check(tr.state == "safe", "two blows break the face")


func _fire() -> void:
	var tr := lv.traps.add({"kind": "fire", "at": [-3, 8], "to": [3, 8]}, "fire1")
	await _at(Vector3(0, 0, 8))
	h.hp = h.max_hp
	tr._c = 0.0
	await _wait(0.6)
	t._check(h.hp < h.max_hp, "the fire burns him")
	h.revive(lv.ground([0, 8]))
	h.invuln = 0.0
	tr._c = 2.5
	h.hp = h.max_hp
	await _wait(1.0)
	t._check(h.hp >= h.max_hp, "in the pause it does not")
	var d := _foe(lv.ground([1, 8]), 100.0)
	d.net_him()
	tr._c = 0.0
	await _wait(1.2)
	t._check(d.hp < 100.0, "rakshasas burn too")
	_clear_demons()
	await _at(tr.jar.global_position + Vector3(0, 0, -1.2))
	await _press("s_attack")
	await _wait(0.5)
	t._check(tr.state == "safe", "break the jar and it is out")
	await _wait(3.0)


func _rocks() -> void:
	var tr := lv.traps.add({"kind": "rocks", "at": [-8, 12], "peg": [-8, 5]}, "rocks1")
	var d := _foe(lv.ground([-8, 12]), 200.0)
	d.net_him()
	await _at(Vector3(-8, 0, 4))
	t._check("Cut the rope" in lv.tip, "a hint at the peg: " + lv.tip)
	await _press("s_interact", 0.6)
	await _wait(1.0)
	t._check(tr.state == "sprung" and d.hp < 140.0, "the rocks crush him (%d)" % d.hp)
	lv.traps.clear()
	h.weapon = "bow"
	lv.traps.hit_by(lv.ground([-8, 12]) + Vector3(0, 4.0, 0), 0.12, "arrow")
	t._check(tr.state == "sprung", "an arrow in the bundle brings it down as well")
	h.weapon = "gada"
	_clear_demons()
	lv.traps.all.erase(tr)
	tr.queue_free()
	lv.loose.all.clear()


func _own() -> void:
	var bag := lv.bag
	for g in ["rope", "bamboo", "stone", "leaf"]:
		bag.d.goods[g] = 12
	bag.d.cures.mango = 6
	for id in SliceBag.TRAPS:
		t._check(bag.make(id) and bag.has(id) == 1, "he makes a %s" % SliceBag.recipe(id).name)
		t._check(FileAccess.file_exists("res://slice/ui/icons/%s.svg" % id), "it has a picture")
	var x := -8.0
	for id in SliceBag.TRAPS:
		await _at(Vector3(x, 0, 4))
		x += 4.0
		bag.d.trap = id
		await _press("s_trap")
		await _wait(1.0)
		t._check(bag.has(id) == 0 and lv.traps.all.any(func(tr): return tr.mine and tr.d.made == id), "he sets it with one press: " + id)
		t._check(lv.hud.held() == 0.0, "and the circle is gone")
	var own := lv.traps.all.filter(func(tr): return tr.mine)
	h.revive(lv.ground([-14, -8]))
	for tr in own:
		if tr.d.made in ["vine_snare", "bamboo_spikes", "rockfall"]:
			var d := _foe(lv.ground([tr.at.x, tr.at.z - 3.0]), 100.0)
			d.state = "suspect"
			d.known = tr.at + Vector3(0, 0, 4)
			d.st_t = 1.0
			d.speed = 3.0
			await _wait(4.5)
			t._check(not is_instance_valid(d) or d.dead or d.hp < 100.0 or d.seized, "a rakshasa meets the %s" % tr.title())
	_clear_demons()
	var bait: SliceTrap = own.filter(func(tr): return tr.d.made == "mango_bait")[0]
	var g := _calm(bait.at + Vector3(0, 0, 9.0), 0.0)
	await _wait(8.5)
	t._check(g.state == "eat", "a guard comes to eat the mangoes (%s)" % g.state)
	_clear_demons()
	await _wait(0.3)
	h.revive(bait.at + Vector3(0, 0, -1.0))
	await _wait(0.2)
	await _press("s_interact", 1.1)
	t._check(bag.has("mango_bait") == 1, "he takes what is left up again")


func _saved() -> void:
	var wet := _foe(lv.ground([-86, 65]), 100.0)
	await _wait(0.4)
	t._check(not is_instance_valid(wet) or wet.dead, "a rakshasa in the river drowns")
	var before: int = lv.traps.memory().size()
	for q in ["snare", "log"]:
		lv.traps.add({"kind": q, "at": [0, 9], "from": [0, 12], "to": [0, 20], "wire": [[-1, 9], [1, 9]]}, q + "9").disarmed()
	var a := lv.traps.memory()
	t._check("snare9" in a and "log9" in a and a.size() == before + 2, "traps made safe are remembered: %s" % [a])
