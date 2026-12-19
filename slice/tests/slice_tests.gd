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
	main._begin()
	await _frames(5)
	var h := lv.hero
	_check(h.visible and lv.mode == "play", "play starts")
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
