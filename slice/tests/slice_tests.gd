extends Node
## Automated checks for the dark slice. Plays the level by calling the
## same functions the controls use, and checks every stage can be finished.

var fails := 0
var main: Node


func _ready() -> void:
	main = get_parent()
	await get_tree().process_frame
	var lv: SliceLevel = main.level
	_check(lv.shape_dist(Vector2(0, 28)) < 0, "arena 1 is walkable")
	_check(lv.shape_dist(Vector2(30, 28)) > 0, "far side is blocked")
	var c := lv.clamp_walk(Vector3(40, 0, 28), 0.5)
	_check(lv.shape_dist(Vector2(c.x, c.z)) <= 0.01, "clamp pulls back inside")
	_check(lv.clamp_walk(Vector3(-2, 0, 99), 0.5).z < SliceLevel.WARD_Z, "ward blocks the boss path")
	_check(lv.wildlife.size() >= 2, "wildlife placed")
	for a in lv.wildlife:
		_check(lv.corruption_at(a.home.x, a.home.z) < 0.3, "%s lives in healthy jungle" % a.kind)
	main._begin()
	await _frames(5)
	var h := lv.hero
	_check(h.visible and lv.mode == "play", "play starts")
	await _wildlife(lv)
	h.position = Vector3(0, 0, 18)
	await _frames(5)
	_check(lv.stage == "a1", "arena 1 triggers")
	await get_tree().create_timer(1.8).timeout
	_check(lv._live_demons() == 5, "five rakshasas awake (%d)" % lv._live_demons())
	await _clear_group(lv, "a1")
	await _frames(3)
	_check(lv.stage == "shrine", "arena 1 clears")
	h.position = SliceLevel.SHRINE + Vector3(0, 0, 2.5)
	h.hp = 40
	await _frames(2)
	lv.light_shrine()
	_check(h.hp == h.max_hp and lv.checkpoint.z > 50, "shrine heals and saves")
	h.position = Vector3(2, 0, 66)
	await _frames(5)
	await get_tree().create_timer(1.5).timeout
	await _clear_group(lv, "a2")
	await _frames(5)
	await get_tree().create_timer(1.5).timeout
	await _clear_group(lv, "a2")
	await _frames(5)
	_check(not lv.ward_up and lv.stage == "ward", "ward breaks after spies die (stage %s)" % lv.stage)
	h.position = Vector3(-3, 0, 98)
	await _frames(5)
	_check(lv.stage == "boss" and lv.boss != null, "boss arena triggers")
	await get_tree().create_timer(1.8).timeout
	# real combat: swing at the boss until it summons
	var b := lv.boss
	h.position = b.position + Vector3(0, 0, -2.6)
	h.hp = 9999
	h.max_hp = 9999
	for i in 40:
		if b.summons_done > 0:
			break
		h.facing = 0.0
		lv.hero_strike(h, SliceHero.COMBO[2])
		await _frames(2)
	_check(b.summons_done >= 1, "boss summons its warband")
	b.take_hit(b.hp + 1, h.global_position)
	await get_tree().create_timer(2.0, true, false, true).timeout
	_check(lv.stage == "won", "boss dies and the slice is won")
	Engine.time_scale = 1.0
	# hero death and respawn
	h.max_hp = 100
	h.hp = 1
	h.invuln = 0
	h.dodge_t = 0
	h.take_hit(10, h.global_position + Vector3.FORWARD)
	_check(h.dead, "hero can die")
	lv._respawn()
	_check(not h.dead and h.hp == h.max_hp, "hero respawns")
	print("SLICE TESTS: %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	get_tree().quit(1 if fails else 0)


func _wildlife(lv: SliceLevel) -> void:
	var h := lv.hero
	for a in lv.wildlife:
		a.set_process(false)
	var dog: SliceWildlife = lv.wildlife.filter(func(a): return a.kind == "dhole")[0]
	h.position = dog.position + Vector3(-7, 0, 0)
	_run(dog, 0.5)
	_check(dog.state == "watch", "dhole watches the hero (%s)" % dog.state)
	h.position = dog.position + Vector3(-3, 0, 0)
	_run(dog, 0.2)
	_check(dog.state == "flee", "dhole bolts when he is close (%s)" % dog.state)
	_run(dog, 4.0)
	_check(dog.state == "hidden" and dog._hero_dist(dog.position) > 10.0, "dhole reaches the trees (%s)" % dog.state)
	h.position = dog.home + Vector3(-20, 0, 0)
	_run(dog, 40.0)
	_check(dog.position.distance_to(dog.home) < 5.0, "dhole comes back later (%s)" % dog.state)
	var kite: SliceWildlife = lv.wildlife.filter(func(a): return a.state == "perched")[0]
	h.position = kite.home + Vector3(-3, 0, -3)
	_run(kite, 3.0)
	_check(kite.state == "circle", "kite takes off (%s)" % kite.state)
	var low := INF
	var far := 0.0
	for i in 600:
		_run(kite, 1.0 / 60.0)
		low = minf(low, kite.position.y - lv.height_at(kite.position.x, kite.position.z))
		far = maxf(far, Vector2(kite.position.x - kite.home.x, kite.position.z - kite.home.z).length())
	_check(low > 1.4 and far < 12.0, "kite stays up and near home (low %.1f, far %.1f)" % [low, far])
	h.position = kite.home + Vector3(-30, 0, 0)
	_run(kite, 60.0)
	_check(kite.state == "perched" and kite.position.distance_to(kite.perch) < 0.05, "kite lands on its perch (%s)" % kite.state)
	for a in lv.wildlife:
		a.set_process(true)


func _run(a: SliceWildlife, secs: float) -> void:
	for i in maxi(1, int(secs * 60)):
		a.anim.advance(1.0 / 60.0)
		a.tick(1.0 / 60.0)


func _clear_group(lv: SliceLevel, g: String) -> void:
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and not d.dead and d.group == g:
			if d.state in ["dormant", "emerge"]:
				d.wake()
				d.state = "chase"
			d.take_hit(d.hp + 1, lv.hero.global_position)
			await _frames(1)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _check(ok: bool, what: String) -> void:
	print(("  ok   " if ok else "  FAIL ") + what)
	if not ok:
		fails += 1
