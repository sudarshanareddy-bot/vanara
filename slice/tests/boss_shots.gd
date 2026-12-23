extends "res://slice/tests/fight_shots.gd"
## Films Vikata, one power at a time, or lets a robot player fight him.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-boss scene=intro,cleave,slam,step,rush,flood,hunt,finish,play [quick|near|clip] every=3 size=640x360


func _begin(stage := 0) -> SliceVikata:
	_clear()
	lv.arena.told["intro"] = true
	lv.arena.reached = stage
	lv.stage = "roam"
	lv.camps_broken = ["a1", "a2"]
	lv.scouts_freed = true
	h.max_hp = 100.0
	h.hp = 100.0
	h.mover.pos = Vector3(-5, lv.height_at(-5, 100), 100)
	h.mover._go("ground")
	await _at(h.mover.pos)
	lv._start_boss()
	var v := lv.boss as SliceVikata
	v._next = ""
	v.cd = 99.0
	v.position = lv.world.in_ring(Vector3(-4, lv.height_at(-4, 107), 107), 1.2)
	var was := step
	step = 1000
	await _wait(1.2)
	step = was
	return v


func _do(v: SliceVikata, id: String, secs: float) -> void:
	v.begin(id)
	await _wait(secs)


func _intro() -> void:
	_clear()
	await _at(Vector3(-3, 0, 93))
	await _hold(Vector3(0, 0, 1), 6.0)


func _cleave() -> void:
	var v := await _begin()
	h.position = v.position + Vector3(0, 0, -3.2)
	await _do(v, "cleave", 2.8)


func _slam() -> void:
	var v := await _begin()
	h.mover.pos = v.position + Vector3(0, 0, -4.0)
	h.position = h.mover.pos
	v.begin("slam")
	await _wait(0.85)
	await _press("s_dodge", 2, Vector3(-1, 0, -0.6))
	await _wait(0.5)
	for i in 40:
		var to: Vector3 = (v.position - h.position) * Vector3(1, 0, 1)
		if to.length() > 3.2:
			await _frame(to.normalized())
		else:
			await _press("s_attack", 2, to.normalized())


func _step() -> void:
	var v := await _begin()
	await _do(v, "step", 2.4)


func _hunt() -> void:
	var v := await _begin(2)
	await _do(v, "hunt", 7.0)


func _rush() -> void:
	var v := await _begin(1)
	var p: Vector3 = lv.arena.pillars[0].at
	v.position = lv.world.in_ring(p + Vector3(9, 0, -7), 1.3)
	v.position.y = lv.height_at(v.position.x, v.position.z)
	h.mover.pos = p + Vector3(2.4, 0.3, -1.9)
	h.position = h.mover.pos
	lv.snap_camera()
	v.begin("rush")
	await _wait(0.95)
	await _press("s_dodge", 2, Vector3(0.6, 0, 1))
	await _wait(2.4)


func _flood() -> void:
	var v := await _begin(1)
	var p: Vector3 = lv.arena.pillars[1].at
	h.mover.pos = p + Vector3(-2.6, 0.3, 0)
	h.position = h.mover.pos
	v.begin("flood")
	await _wait(0.6)
	await _hold(Vector3(1, 0, 0), 4.0, func(): return h.position.y > p.y + 3.5 and h.mover.grounded())
	for i in 110:
		var to: Vector3 = (v.position - h.position) * Vector3(1, 0, 1)
		if v.state == "under" and v.st_t > 2.0 and to.length() < 5.0:
			await _press("s_jump", 3, to.normalized())
			await _hold(to, 0.12)
			await _press("s_attack", 2, to.normalized())
			break
		await _frame(Vector3.ZERO)
	await _wait(1.4)


func _finish() -> void:
	var v := await _begin(2)
	h.position = v.position + Vector3(0, 0, -2.9)
	v.hp = 5.0
	v.veil = 0.0
	await _press("s_attack", 2)
	await _wait(1.6)
	await _press("s_interact", 2)
	await _wait(3.4)


func _coals() -> void:
	var v := await _begin(0)
	await _do(v, "coals", 2.4)


## One fight after another: seeds=1-6.
func _play() -> void:
	var from_stage := 0
	var seeds := [1, 1]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stage="):
			from_stage = int(a.substr(6))
		if a.begins_with("seeds="):
			seeds = Array(a.substr(6).split("-")).map(func(q): return int(q))
	for i in range(seeds[0], seeds[-1] + 1):
		if i > seeds[0]:
			await _wait(7.5) # the end of the fight before has run its course
			_again()
		lv.arena.reached = from_stage
		lv.arena.told["intro"] = true
		lv.camps_broken = ["a1", "a2"] if "camps" in OS.get_cmdline_user_args() else []
		h.bhakti = h.max_bhakti
		h.salves = h.max_salves
		await _at(Vector3(-2, 0, 92))
		var p = load("res://slice/tests/boss_player.gd").new()
		p.number = i
		await p.run(self)
	await _wait(1.6)


## The level as it was before the fight.
func _again() -> void:
	lv.arena.drop()
	for d in lv.demons.duplicate():
		if is_instance_valid(d) and d.group == "boss":
			d.queue_free()
			lv.demons.erase(d)
	for b in lv.bolts:
		b.node.queue_free()
	lv.bolts.clear()
	lv.boss = null
	lv.boss_started = false
	lv.stage = "roam"
	lv.mode = "play"
	h.input_enabled = true
	get_tree().paused = false
	get_parent().menu.hide()
	Engine.time_scale = 1.0
	h.dead = false
	h.revive(Vector3(-2, 0, 92))
	n = 0
