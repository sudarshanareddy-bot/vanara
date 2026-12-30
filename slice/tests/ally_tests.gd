extends RefCounted
## Checks the companions: joining, following, leaping after him, keeping low,
## fighting, orders, falling and helping up, the places they keep out of.
##   godot --headless --fixed-fps 60 -- --slice-tests part=allies

var t: Node
var lv: SliceLevel
var h: SliceHero


func _wait(sec: float) -> void:
	for i in int(sec * 60):
		await t.get_tree().process_frame


func _until(what: Callable, sec := 8.0) -> bool:
	for i in int(sec * 60):
		if what.call():
			return true
		await t.get_tree().process_frame
	return what.call()


func _press(a: String) -> void:
	Input.action_press(a)
	await _wait(0.05)
	Input.action_release(a)
	await _wait(0.03)


func _go(x: float, z: float) -> void:
	h.position = lv.world.collide(lv.ground([x, z]), 0.5).p
	h.mover.place(h.position)
	h.vel = Vector3.ZERO
	await t._frames(3)


func _foe(at: Vector3, kind := "grunt", hp := 400.0) -> SliceDemon:
	var d := lv._spawn(kind, at, "test", false)
	d.visible = true
	d.state = "chase"
	d.max_hp = hp
	d.hp = hp
	d.cd = 999.0
	return d


func _clear() -> void:
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	h.target = null
	await t._frames(2)


func run(test: Node, level: SliceLevel) -> void:
	t = test
	lv = level
	h = lv.hero
	var al := lv.allies
	h.max_hp = 100000.0
	h.hp = h.max_hp
	await _clear()
	t._check(al.band.is_empty(), "nobody comes along before the first talk")

	# ---- joining out of the talk
	await _go(2.2, 1.6)
	await _until(func(): return lv.story.fig_of("chapala") != null)
	var was: Vector3 = lv.story.fig_of("chapala").position
	lv.story._hear("meet")
	t._check(await _until(func(): return al.has("chapala"), 2.0), "Chapala comes along after it")
	var c := al.one("chapala")
	t._check(c.position.distance_to(was) < 0.7, "from where she stood")
	t._check("ally:chapala" in lv.story.said, "and the journey remembers it")
	t._check(lv.story.fig_of("chapala") == c, "there is only one of her")

	# ---- following on foot
	for q in [[0, 12], [0, 24], [3, 34]]:
		await _go(q[0], q[1])
		t._check(await _until(func(): return not c.leaping() and c.position.distance_to(h.position) < 6.0), "she follows to %s (%.1f m)" % [q, c.position.distance_to(h.position)])
	await _go(0, 28)
	await _until(func(): return c.position.distance_to(h.position) < 5.0)
	await _wait(1.2) # she may have to step out of his way
	var at := c.position
	await _wait(1.0)
	t._check(c.position.distance_to(at) < 1.0, "and stands when he stands")
	t._check(absf(c.position.y - lv.world.floor_at(c.position, 0.6, false).y) < 0.15, "with her feet on the ground")
	c.position = h.position + Vector3(0.7, 0, 0.3)
	t._check(await _until(func(): return ((c.position - h.position) * Vector3(1, 0, 1)).length() > 2.1, 3.0), "she never stays against him (%.1f m)" % c.position.distance_to(h.position))
	# up on a hill: over the rock in one bound
	await _go(27, 43)
	t._check(await _until(func(): return not c.leaping() and c.position.distance_to(h.position) < 7.5, 12.0), "she follows up a hill (%.1f m)" % c.position.distance_to(h.position))
	# far away
	await _go(8, 54)
	t._check(await _until(func(): return not c.leaping() and c.position.distance_to(h.position) < 7.0), "and across half the land")

	# ---- wait here, come
	await _go(0, 24)
	await _until(func(): return not c.leaping() and c.position.distance_to(h.position) < 6.0)
	await _press("s_ally")
	t._check(al.waiting and c.state == "wait", "the button tells her to wait")
	at = c.position
	await _go(0, 10)
	await _wait(2.0)
	t._check(c.position.distance_to(at) < 0.5, "she stays there")
	await _press("s_ally")
	t._check(await _until(func(): return c.position.distance_to(h.position) < 6.0 and not c.leaping()), "and comes when he calls")

	# ---- low and quiet
	await _go(0, 28)
	await _until(func(): return not c.leaping() and c.position.distance_to(h.position) < 6.0)
	var g := lv._spawn("grunt", Vector3(0, 0, 36), "test", false)
	g.stand_guard()
	g.facing = PI
	h.crouching = true
	await _wait(1.5)
	t._check(al.quiet and g.unaware(), "guards take no notice of her")
	t._check(c.state != "fight" and g.hp == g.max_hp, "she strikes nobody who knows nothing")
	h.crouching = false
	await _clear()

	# ---- fighting
	await _go(0, 27)
	await _until(func(): return not c.leaping() and c.position.distance_to(h.position) < 6.0)
	var d := _foe(Vector3(0, 0, 32))
	t._check(await _until(func(): return d.hp < d.max_hp), "she fights whoever hunts him")
	t._check(await _until(func(): return d.prey == c.ward, 25.0), "he turns on her")
	d.cd = 0.0
	h.position += Vector3(0, 0, -6)
	t._check(await _until(func():
		d.cd = minf(d.cd, 0.3)
		return c.ward.hp < c.ward.max_hp, 25.0), "and can hurt her")
	await _clear()
	# the last blow is Angada's
	d = _foe(h.position + Vector3(0, 0, 4), "grunt", 58.0)
	t._check(await _until(func(): return d.state == "stunned" or d.dead, 40.0) and not d.dead, "she leaves him swaying for Angada to finish")
	var left := d.hp
	await _wait(1.0)
	t._check(not is_instance_valid(d) or d.hp >= left or d.state != "stunned", "and lets him be")
	await _clear()

	# ---- called in
	d = _foe(h.position + Vector3(0, 0, 8))
	d.hate(c.ward, 0.0)
	c.call_cd = 0.0
	await _press("s_ally")
	t._check(c.call_cd > 8.0 and not al.waiting, "in a fight the button calls her in")
	t._check(await _until(func(): return d.hp <= d.max_hp - 20.0 and d.state in ["launched", "down", "rising", "recover"], 3.0), "her leap throws him down")
	await _clear()

	# ---- down, and up again
	await _until(func(): return not c.leaping())
	c.ward.hit(9999.0)
	t._check(c.state == "down" and is_instance_valid(c), "she kneels and does not die")
	t._check(not al.fair(null) and al.bodies().is_empty(), "nobody bumps into her")
	await _wait(0.6)
	h.position = c.position + Vector3(1.2, 0, 0)
	h.mover.place(h.position)
	t._check(await _until(func(): return "Help Chapala up" in lv.hud._prompt, 2.0), "he can help her")
	await _press("s_interact")
	t._check(c.state != "down" and c.ward.hp > c.ward.max_hp * 0.5, "she stands again")
	c.ward.hit(9999.0)
	h.position += Vector3(5, 0, 0)
	t._check(await _until(func(): return c.state != "down", 14.0), "or gets up by herself after a while")

	# ---- arrows
	await _until(func(): return not c.leaping())
	c.ward.mend()
	lv.loose_arrow(c.position + Vector3(4, 1.2, 0), c.position + Vector3(0, 1.0, 0), 10.0)
	t._check(await _until(func(): return c.ward.hp < c.ward.max_hp, 1.5), "an arrow in her way strikes her")

	# ---- the gate (the camps are empty here): she goes to the place and tells him
	await _go(-2.2, 97.0)
	t._check(await _until(func(): return "Talk to Chapala" in lv.hud._prompt, 12.0), "she has news at the gate")
	await _press("s_interact")
	t._check(not lv.story.talk.is_empty() and lv.story.fig_of("chapala") == c, "and tells it herself")
	lv.story._finish()

	# ---- the quiet errand is his alone
	var m := lv.missions[0]
	await _go(m.d.entry[0], m.d.entry[1])
	t._check(await _until(func(): return c.state == "apart"), "she keeps out of the Eight Watchers")
	at = c.position
	h.position = lv.ground([m.d.area[0], m.d.area[1]])
	await _wait(1.0)
	t._check(c.position.distance_to(at) < 1.0, "and stays outside")

	# ---- Laghu
	m.recall({"entered": true, "done": true, "free": [0, 1, 2]})
	await _go(-32.6, 50.0)
	t._check(await _until(func(): return "Talk to Chapala" in lv.hud._prompt, 14.0), "both wait on the trail when the scouts are free")
	was = lv.story.fig_of("laghu").position
	await _press("s_interact")
	await t._frames(3)
	lv.story._finish()
	t._check(await _until(func(): return al.has("laghu"), 3.0), "Laghu comes along, too")
	var l := al.one("laghu")
	t._check(l != null and l.position.distance_to(was) < 1.0, "from where he stood")
	await _go(0, 27)
	await _until(func(): return not l.leaping() and not c.leaping() and l.position.distance_to(h.position) < 8.0)
	c.position = h.position + Vector3(-3, 0, -3)
	c._cd = 99.0
	d = _foe(h.position + Vector3(0, 0, 9))
	c.foe = null
	t._check(await _until(func(): return not al.stones.is_empty(), 6.0), "his sling reaches far")
	t._check(await _until(func(): return d.hp < d.max_hp, 3.0), "and hits")
	d.hate(l.ward, 5.0)
	t._check(d.prey != l.ward, "nobody goes for a child")
	l.position = d.position + Vector3(2.0, 0, 0)
	t._check(await _until(func(): return l.position.distance_to(d.position) > 6.0, 5.0), "he keeps well back from them (%.1f m)" % l.position.distance_to(d.position))
	l.call_cd = 0.0
	var before := d.hp
	await _press("s_ally")
	t._check(await _until(func(): return d.hp < before - 15.0, 4.0), "three quick stones when called")
	await _clear()

	# ---- after a fall
	lv.checkpoint = lv.ground([8, 53.5])
	c.ward.hit(9999.0)
	lv._respawn()
	lv._respawn_t = -1.0
	t._check(c.state == "with" and c.ward.hp == c.ward.max_hp and c.position.distance_to(h.position) < 7.0, "after a fall they are whole and beside him")

	# ---- the smoke
	await _go(-3, 110)
	await _until(func(): return not c.leaping() and not l.leaping() and c.position.distance_to(h.position) < 7.0)
	await _go(-4, 114)
	t._check(await _until(func(): return lv.stage == "boss", 4.0), "Vikata wakes")
	t._check(await _until(func(): return lv.world.ring_r > 0.0 and [c, l].all(func(a): return not a.leaping() and Vector2(a.position.x, a.position.z).distance_to(lv.world.ring_c) > lv.world.ring_r), 8.0), "his smoke keeps them out")
	t._check(await _until(func(): return h.input_enabled, 15.0), "his entrance ends")
	var bh := lv.boss.hp
	await _press("s_ally")
	await _wait(2.0)
	t._check(lv.boss.hp == bh and c.state == "apart", "that fight is Angada's own")
	lv.checkpoint = lv.ground([8, 53.5])
	lv._respawn()
	lv._respawn_t = -1.0

	# ---- the others, for later levels
	await _clear()
	al.clear()
	await _go(0, 27)
	for who in ["hanuman", "jambavan"]:
		if not ResourceLoader.exists(SliceVanara.DIR + who + ".glb"):
			continue
		lv.plan.d.allies = [{"who": who, "at": [3, 31]}]
		t._check(await _until(func(): return al.has(who), 3.0), "%s stands and joins when Angada comes" % who)
		var a := al.one(who)
		var some := [_foe(h.position + Vector3(0, 0, 6)), _foe(h.position + Vector3(2.5, 0, 6))]
		await t._frames(3)
		a.call_cd = 0.0
		await _press("s_ally")
		var both: bool = await _until(func(): return some.all(func(x): return x.hp < x.max_hp), 5.0)
		if not both:
			print("  he: ", a.state, " ", a.position, "  they: ", some.map(func(x): return [x.position, x.hp, x.state]))
		t._check(both, "%s: his call reaches more than one" % who)
		if who == "jambavan":
			t._check(some.any(func(x): return x.prey == a.ward), "and draws them to him")
		await _clear()
		al.clear()
		lv.story.said.erase("ally:" + who)
	print("ALLIES done")
