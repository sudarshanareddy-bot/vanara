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
	if lv.stage != "boss":
		lv._start_boss()
	await _at(h.mover.pos)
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


## Vikata swings twice, Angada turns both aside and strikes while he stands open.
func _parry() -> void:
	seed(3)
	var v := await _begin()
	h.mover.pos = lv.world.in_ring(v.position + v.forward() * 3.0, 1.0)
	h.facing = v.facing + PI
	h.parry = SliceParry.new(h)
	v.begin(_opt("move", "cleave"))
	var asked := -1
	for i in 24 * 7:
		if v.state == "windup" and asked < v.blow_i and v.wind - v.st_t < 0.2:
			asked = v.blow_i
			print("frame %d: parry" % n)
			await _press("s_parry", 1)
		elif v.state == "exposed" and not h.attacking() and v.st_t < 1.9:
			print("frame %d: strike" % n)
			await _press("s_attack", 1, ((v.position - h.position) * Vector3(1, 0, 1)).normalized())
		else:
			await _frame(Vector3.ZERO)
		if v.state == "chase":
			break


func _intro() -> void:
	_clear()
	await _at(Vector3(-3, 0, 107))
	get_parent().hud.story_box.visible = true
	await _hold(Vector3(0, 0, 1), 6.0)


## His ground: as the player sees it at the first step, from the other side, and from above.
func _place() -> void:
	var c: Vector3 = lv.plan.boss_at
	_clear()
	lv.stage = "roam"
	lv.arena.told["intro"] = true
	h.mover.pos = Vector3(c.x - 2.5, lv.height_at(c.x - 2.5, c.z - 5.0), c.z - 5.0)
	h.mover._go("ground")
	await _at(h.mover.pos)
	lv._start_boss()
	lv.boss.position = Vector3(c.x + 1.0, lv.height_at(c.x + 1.0, c.z + 1.0), c.z + 1.0)
	var was := step
	step = 1000
	await _wait(1.4)
	h.mover.pos = Vector3(c.x - 2.5, lv.height_at(c.x - 2.5, c.z - 5.0), c.z - 5.0)
	await _wait(0.6)
	for eye in [null, Vector3(-17, 21, -17), Vector3(-4.0, 1.9, -9.5)]:
		step = 1
		if eye:
			lv.hud.visible = false
			lv.cam.look_at_from_position(c + eye, c + (Vector3(0, 0, 0) if eye.y > 5.0 else Vector3(2, 3.0, 6)))
			lv.process_mode = Node.PROCESS_MODE_DISABLED
		await _frame(Vector3.ZERO)
		lv.process_mode = Node.PROCESS_MODE_PAUSABLE
	step = was


## The entrance of this level's boss, as the player sees it.
func _enter() -> void:
	_clear()
	lv.stage = "roam"
	folder = "enter_" + String(lv.plan.boss.file)
	DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
	if lv.hud._story_tw:
		lv.hud._story_tw.kill()
	lv.hud.story_box.modulate.a = 0.0
	var c: Vector3 = lv.plan.boss_at
	h.mover.pos = Vector3(c.x, lv.height_at(c.x, c.z - 9.0), c.z - 9.0)
	h.mover._go("ground")
	await _at(h.mover.pos)
	get_parent().hud.story_box.visible = true
	if lv.stage != "boss":
		lv.arena.told.erase("intro")
		lv._start_boss()
	while lv.arena.intro_on():
		await _frame(Vector3.ZERO)
	await _wait(1.6)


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
	await _hold(Vector3(1, 0, 0), 4.0, func(): return h.position.y > lv.arena.pillars[1].top - 0.4 and h.mover.state != "hoist")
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
	var mid := lv.world.ring_c
	v.position = Vector3(mid.x, lv.height_at(mid.x, mid.y), mid.y)
	h.mover.pos = v.position + Vector3(0, 0, -1.6 - v.radius)
	h.mover.pos.y = lv.height_at(h.mover.pos.x, h.mover.pos.z)
	h.position = h.mover.pos
	h.facing = 0.0
	v.hp = 0.5
	v.solid_t = 9.0
	if v.plan.get("end", "") != "" or v.stage + 1 < v.plan.stages.size():
		v.stage = v.plan.stages.size() - 1
		v._to_his_knees()
	else:
		await _press("s_attack", 2)
	await _wait(1.6)
	await _press("s_interact", 2)
	await _wait(6.0)


## He turns: a third of his strength is gone, and the fight changes. to=1 or 2
func _turn() -> void:
	var to := int(_opt("to", "1"))
	var v := await _begin(to - 1)
	var mid := lv.world.ring_c
	v.position = Vector3(mid.x, lv.height_at(mid.x, mid.y), mid.y)
	h.mover.pos = v.position + Vector3(-2.0, 0, -2.0 - v.radius)
	h.mover.pos.y = lv.height_at(h.mover.pos.x, h.mover.pos.z)
	h.position = h.mover.pos
	v.hp = v.max_hp * float(v.plan.stages[to].from) + 0.5
	v.solid_t = 9.0
	v.stage = to - 1
	v._turn_stage()
	await _wait(5.0)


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
		await _at(Vector3(-2, 0, 106))
		var p = load("res://slice/tests/boss_player.gd").new()
		p.number = i
		await p.run(self)
	await _wait(1.6)


## A robot player against the boss of any level: level=c2_20_asura scene=fair.
func _fair() -> void:
	var seeds := [1, 1]
	var from_stage := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seeds="):
			seeds = Array(a.substr(6).split("-")).map(func(q): return int(q))
		if a.begins_with("stage="):
			from_stage = int(a.substr(6))
		if a.begins_with("difficulty="): # 0 easy, 1 normal, 2 hard
			SliceDifficulty.level = int(a.substr(11))
	var gate: Vector3 = lv.plan.boss_at + Vector3(0, 0, -7)
	_clear()
	for m in lv.missions: # a scene at the beginning would play into the fight
		if m is SliceSceneStep and not m.done and m.d.get("after", "") != "boss": # those after him may bring other camera areas and limits
			m.reset()
			m.done = true
	for m in lv.missions: # what the level has given him by now
		if m.d.type == "gift":
			lv.gifts.grant(m.d.gives, false)
	for x in lv.extras: # the riddles on the way to him are solved: a pit still burning in his court would fight on his side
		if not x.on and not x.d.opens.is_empty():
			x.recall({"on": true})
			x.on = true
	for i in range(seeds[0], seeds[-1] + 1):
		if i > seeds[0]:
			await _wait(5.0)
			_again(gate)
		lv.stage = "roam"
		lv.arena.reached = from_stage
		lv.arena.told["intro"] = true
		h.bhakti = h.max_bhakti
		h.salves = h.max_salves
		var enter := func():
			await _wait(0.5)
			h.mover.pos = gate
			h.mover._go("ground")
			await _at(gate)
			if is_instance_valid(lv.boss): # the level may have begun by itself: only one of him
				lv.demons.erase(lv.boss)
				lv.boss.queue_free()
				lv.boss = null
			lv.stage = "roam"
			lv._start_boss()
			h.input_enabled = true
		await enter.call()
		var p = load("res://slice/tests/boss_player.gd").new()
		p.number = i
		p.again = enter
		await p.run(self)


## The level as it was before the fight.
func _again(at := Vector3(-2, 0, 106)) -> void:
	for c in lv.finished.get_connections(): # the last victory's end card must not come up in this fight
		lv.finished.disconnect(c.callable)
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
	lv.camps_broken.erase("boss")
	for x in lv.extras:
		x.again()
	lv.mode = "play"
	h.input_enabled = true
	get_tree().paused = false
	get_parent().menu.hide()
	Engine.time_scale = 1.0
	h.dead = false
	h.revive(at)
	h.bare_hands(false)
	n = 0


## Climbs a drum from eight sides, as a player would: headless, prints seconds.
func _climb() -> void:
	var v := await _begin(1)
	var sk: Skeleton3D = v.find_children("*", "Skeleton3D", true, false)[0]
	for c in ["Fixing_Kneeling", "Idle_Hurt", "Sitting_Idle", "Crouch_Idle", "Land_Hero", "PickUp_Table"]:
		v.anim.play(c)
		for i in 7:
			v.anim.seek(v.anim.get_animation(c).length * i / 7.0, true)
			var row := []
			for b in sk.get_bone_count():
				if b < 7 and i == 0 or "ead" in sk.get_bone_name(b) or "pelvis" in sk.get_bone_name(b).to_lower() or "ip" in sk.get_bone_name(b):
					row.append("%s %.2f" % [sk.get_bone_name(b), (sk.global_transform * sk.get_bone_global_pose(b)).origin.y - v.position.y])
			print("POSE %s %.1f/%.1f %s" % [c, v.anim.current_animation_position, v.anim.get_animation(c).length, row])
	for p in lv.arena.pillars:
		for i in 6:
			var d := Vector3(0, 0, -1).rotated(Vector3.UP, TAU * i / 6.0)
			await _at(lv.world.in_ring(p.at + d * 3.0, 0.8))
			await _wait(0.3)
			var n := 0
			while n < 150 and not (h.mover.grounded() and h.position.y > p.top - 0.3):
				var to: Vector3 = (p.at - h.position) * Vector3(1, 0, 1)
				await _frame(to.normalized())
				n += 1
				if i == 1 and n % 4 == 0 and n < 90:
					print("TR %d %s y %.2f off %.2f" % [n, h.mover.state, h.position.y - p.at.y, to.length()])
			print("CLIMB side %d %.2f s height %.1f" % [i, n / 24.0, p.top - p.at.y])


## Kumbhakarna as somebody plays who has never seen him: runs at him from any
## side, a little off, jumps too early, presses E too soon or too late.
##   --slice-boss level=c5_78_kumbha scene=grab every=9999 quick
func _giant_ready(stage := 0) -> SliceGiant:
	_clear()
	var gate: Vector3 = lv.plan.boss_at + Vector3(0, 0, -7)
	lv.stage = "roam"
	lv.arena.reached = stage
	lv.arena.told["intro"] = true
	h.mover.pos = gate
	h.mover._go("ground")
	if not is_instance_valid(lv.boss):
		lv._start_boss()
	h.input_enabled = true
	h.max_hp = 9999.0
	h.hp = 9999.0
	await _at(gate)
	await _wait(1.0)
	return lv.boss as SliceGiant


## The companies of level 37 while he lies down: they run in and pull his ankles tight.
##   --slice-boss level=c5_78_kumbha scene=ropes every=12 quick
func _ropes() -> void:
	var g := await _giant_ready()
	var c: Vector3 = lv.plan.boss_at
	h.mover.pos = Vector3(c.x - 5.0, lv.height_at(c.x - 5.0, c.z - 5.0), c.z - 5.0)
	g.cd = 99.0
	await _wait(0.5)
	g._set_state("rest")
	await _wait(3.4)


func _grab() -> void:
	var g := await _giant_ready()
	for part: String in g._hide().parts: # how big he is
		var d: Dictionary = g.hide.parts[part]
		var m := lerpf(d.lo, d.hi, 0.5)
		print("PART %-9s from %s to %s, thick %.2f" % [part, g.hide.spot(part, d.lo, 0.0) - g.position, g.hide.spot(part, d.hi, 0.0) - g.position, g.hide.spot(part, m, 0.0).distance_to(g.hide.spot(part, m, PI))])
	seed(4)
	for i in 24:
		if g.rider:
			g._off(false)
		g._set_state("chase")
		g.cd = 99.0
		g._wary = 0.0
		var a := TAU * i / 8.0 + randf() * 0.5
		var from: Vector3 = g.position + Vector3(cos(a), 0, sin(a)) * 13.0
		h.mover.pos = Vector3(from.x, lv.height_at(from.x, from.z), from.z)
		h.mover._go("ground")
		h.mover.vel = Vector3.ZERO
		await _frame(Vector3.ZERO)
		var how: String = ["walks up, then E", "jumps against him", "E on the run, now and then"][i % 3]
		var began := n
		var side := randf_range(-2.2, 2.2)
		while not g.rider and n - began < 24 * 12:
			if g.cd < 90.0 or g.state != "chase":
				g.cd = 99.0
			var to := (g.position - h.position) * Vector3(1, 0, 1)
			var aim := (to + to.normalized().cross(Vector3.UP) * side).normalized()
			match i % 3:
				0:
					if to.length() < 4.6 + randf():
						await _wait(randf_range(0.2, 0.8))
						await _press("s_interact", 2)
					else:
						await _frame(aim)
				1:
					if to.length() < 6.0 and randf() < 0.2:
						await _press("s_jump", 4, aim)
					else:
						await _frame(aim)
				2:
					if randf() < 0.05:
						await _press("s_interact", 1, aim)
					else:
						await _frame(aim)
		print("GRAB %2d from %3d deg, %-27s %s after %.1f s on %s" % [i, rad_to_deg(a), how, "holds him" if g.rider else "NOT", (n - began) / 24.0, g.at])


## The climb from the ground to the wound, close by.
func _ascend() -> void:
	var g := await _giant_ready(int(_opt("stage", "1")))
	g.cd = 99.0
	g._wary = 0.0
	var from: Vector3 = g.position + g.basis.orthonormalized() * Vector3(1.5, 0, 6.5)
	h.mover.pos = Vector3(from.x, lv.height_at(from.x, from.z), from.z)
	await _at(h.mover.pos)
	n = 0
	if _opt("beside", "") != "":
		_beside(func(): return Transform3D(h.basis.orthonormalized(), h.position + h.basis.y * 1.0), 4.0)
	var limit := int(float(_opt("secs", "12")) * 24)
	while n < limit:
		g.cd = 99.0
		if not g.rider:
			var it := g._nearest(h.position + Vector3(0, 1.1, 0))
			if it[1] < 2.6:
				await _press("s_interact", 2)
			else:
				await _frame(((g.hide.spot(it[0][0], it[0][1], it[0][2]) - h.position) * Vector3(1, 0, 1)).normalized())
			continue
		if "calm" in OS.get_cmdline_user_args():
			g._shake = 9.0
			g._swat_cd = 9.0
		var st := g.guide()
		if g._shake < 0.7 and not "slip" in OS.get_cmdline_user_args():
			Input.action_press("s_interact")
			st = Vector2.ZERO
		else:
			Input.action_release("s_interact")
			if g.scar().distance_to(h.position + g._up) < SliceGiant.REACH * 0.8:
				st = Vector2.ZERO
				if g._stab < 0.0:
					if g._charge < SliceGiant.DRAWN + 0.1:
						Input.action_press("s_attack")
					else:
						Input.action_release("s_attack")
		if "tell" in OS.get_cmdline_user_args() and n % 12 == 0:
			print("%.1f %s h %s dangle %.2f shake %.1f" % [n / 24.0, g.at, h.position - g.position, g._dangle, g._shake])
		await _frame(Vector3(-1, 0, 1).normalized() * st.x + Vector3(1, 0, 1).normalized() * st.y)


## His arm comes down and lies there.
func _palm() -> void:
	var g := await _giant_ready()
	h.mover.pos = g.position + g.basis.orthonormalized() * Vector3(1.0, 0, 9.0)
	h.position = h.mover.pos
	if _opt("beside", "") != "":
		_beside(func(): return Transform3D(g.basis.orthonormalized(), g.position + Vector3(0, 5, 0) + g.forward() * 3.0), 20.0)
	g.begin("palm")
	await _wait(1.0)
	await _hold(Vector3(1, 0, 0.3), 0.8)
	for i in 12:
		await _wait(0.5)
		print("palm ", g.state, " %.1f down %.2f rider %s" % [g.st_t, g._down, g.rider])


## "beside=<degrees>": the picture is taken from that side of him, close by.
var _eye: Callable

func _beside(who: Callable, far: float, fov := 40.0) -> void:
	if _eye.is_valid():
		RenderingServer.frame_pre_draw.disconnect(_eye)
	_eye = func():
		var x: Transform3D = who.call()
		var a := deg_to_rad(float(_opt("beside", "70")))
		var from: Vector3 = x.origin + (x.basis.z * -cos(a) + x.basis.x * sin(a) + x.basis.y * 0.1) * far
		RenderingServer.camera_set_transform(lv.cam.get_camera_rid(), Transform3D(Basis(), from).looking_at(x.origin, x.basis.y))
		RenderingServer.camera_set_perspective(lv.cam.get_camera_rid(), fov, 0.05, 900.0)
	RenderingServer.frame_pre_draw.connect(_eye)


func _opt(name_: String, or_else: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(name_ + "="):
			return a.substr(name_.length() + 1)
	return or_else


## Each move of a boss once, from the side, for judging him frame by frame:
##   level=blocky_kishkindha scene=moves only=club,slam,rush every=2 far=9 turn=60
func _moves() -> void:
	_clear()
	var gate: Vector3 = lv.plan.boss_at + Vector3(0, 0, -7)
	lv.arena.told["intro"] = true
	lv.stage = "roam"
	h.mover.pos = gate
	h.mover._go("ground")
	if not is_instance_valid(lv.boss):
		lv._start_boss()
	h.max_hp = 99999.0
	h.hp = 99999.0
	await _at(gate)
	var b := lv.boss as SliceBoss
	var ids: Array = b.plan.moves.keys() if _opt("only", "") == "" else Array(_opt("only", "").split(","))
	var was := step
	var side := [deg_to_rad(float(_opt("turn", "60")))]
	var far := float(_opt("far", "3.4")) * b.tall()
	step = 100000
	await _wait(1.6)
	var eye := func():
		var c: Vector3 = b.global_position + Vector3(0, b.tall() * 0.5, 0)
		var from: Vector3 = c + Vector3(sin(side[0]), 0.16, cos(side[0])) * far
		RenderingServer.camera_set_transform(lv.cam.get_camera_rid(), Transform3D(Basis(), from).looking_at(c, Vector3.UP))
		RenderingServer.camera_set_perspective(lv.cam.get_camera_rid(), 34.0, 0.05, 900.0)
	RenderingServer.frame_pre_draw.connect(eye)
	for id: String in ids:
		b.stop_action()
		b.anim.speed_scale = 1.0
		b._clear_marks()
		b._next = ""
		b.cd = 99.0
		b.lift = 0.0
		b.position = lv.arena.centre
		h.mover.pos = lv.arena.centre + Vector3(0, 0, -float(_opt("gap", "5.5")))
		b.facing = PI
		b.visible = true
		b._set_state("chase")
		await _wait(0.4)
		folder = "%s_%s" % [_opt("boss", "b"), id]
		DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
		n = 0
		step = was
		if id == "shove":
			b._throw_off()
		elif id == "reel":
			b.open_up(2.6, "crash")
		else:
			b.begin(id)
		await _wait(float(_opt("secs", "3.4")))
		step = 100000
	if "stages" in OS.get_cmdline_user_args(): # and how he goes over from one part of the fight to the next
		while b.stage + 1 < b.plan.stages.size():
			b.stop_action()
			b._set_state("chase")
			folder = "%s_stage%d" % [_opt("boss", "b"), b.stage + 1]
			DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
			n = 0
			step = was
			b.cd = 99.0
			b._turn_stage()
			await _wait(float(_opt("secs", "3.4")))
			step = 100000
			await _wait(0.5)
	RenderingServer.frame_pre_draw.disconnect(eye)


## The Ten-Faced Guard, face after face: what he does, the god's gift by its real button, and how he stands open.
##   level=rw_last_2 scene=ten_faces only=1,2,10 every=12 size=480x270
func _ten_faces() -> void:
	_clear()
	lv.arena.told["intro"] = true
	h.max_hp = 99999.0
	for f in _opt("only", "1,2,3,4,5,6,7,8,9,10").split(","):
		var i := int(f) - 1
		var was := step
		step = 100000
		if is_instance_valid(lv.boss):
			lv.demons.erase(lv.boss)
			lv.boss.free()
		lv.boss = null
		lv.stage = "roam"
		lv.arena.reached = i
		h.hp = 99999.0
		h.mover.pos = lv.arena.centre + Vector3(0, 0, -6.0)
		h.mover._go("ground")
		lv._start_boss()
		var v := lv.boss as SliceTen
		v._next = ""
		v.cd = 99.0
		if "close" in OS.get_cmdline_user_args(): # from the side, near enough to judge bodies and arms
			var eye := func():
				if not is_instance_valid(v):
					return
				var c: Vector3 = v.global_position.lerp(h.global_position, 0.3) + Vector3(0, 1.9, 0)
				RenderingServer.camera_set_transform(lv.cam.get_camera_rid(), Transform3D(Basis(), c + Vector3(-5.2, 0.8, -5.6)).looking_at(c, Vector3.UP))
				RenderingServer.camera_set_perspective(lv.cam.get_camera_rid(), 42.0, 0.05, 900.0)
			RenderingServer.frame_pre_draw.connect(eye)
			v.tree_exiting.connect(func(): RenderingServer.frame_pre_draw.disconnect(eye))
			lv.hud.visible = false
		await _wait(1.4)
		v.position = lv.arena.centre
		if "close" in OS.get_cmdline_user_args():
			h.mover.pos = v.position + Vector3(0, 0, -3.4)
		var to := func() -> Vector3: return ((v.position - h.position) * Vector3(1, 0, 1))
		h.facing = 0.0
		folder = "face_%02d" % (i + 1)
		DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
		n = 0
		step = was
		if i == 9:
			await _wait(4.0)
			await _press("s_attack", 1, to.call().normalized())
			await _wait(1.0)
			for k in 3:
				await _press("s_attack", 1, to.call().normalized())
				await _wait(0.6)
			await _press("s_interact", 1)
			await _wait(9.6)
			for k in 24 * 6:
				if v == null or not is_instance_valid(v) or v._part_ == "gone":
					break
				await _frame(to.call().normalized())
			continue
		v.begin(String(v._stage().moves.keys()[0]))
		await _wait(2.6)
		if i == 1:
			v.position = v._spots.filter(func(q): return q.kind == "pool")[0].at
			h.mover.pos = v.position + Vector3(0, 0, -5.0)
			await _wait(0.4)
		if i == 8:
			await _press("s_gift", 3, to.call().normalized())
			await _wait(0.4)
			v.begin("rush")
		else:
			await _press("s_gift", 3, to.call().normalized())
		await _wait(2.6)
