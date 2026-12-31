extends RefCounted
## Checks for the boss kit and Vikata: part=boss, or side by side with half=1 and half=2.
## Every rule in slice/boss/boss.gd's heading has a check here.

var t: Node
var lv: SliceLevel
var h: SliceHero


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	h = lv.hero
	await t.main._begin()
	await _frames(5)
	for d in lv.demons.duplicate():
		d.queue_free()
	lv.demons.clear()
	if not "half=2" in OS.get_cmdline_user_args():
		await _the_file()
		await _entrance()
		await _announced()
		await _varied()
		await _smoke_and_flesh()
		await _open_in_time()
		await _parried()
	if not "half=1" in OS.get_cmdline_user_args():
		await _strained()
		await _stages()
		await _fall_and_return()
		await _pillars()
		await _the_flood()
		await _the_end()


func _frames(n: int) -> void:
	for i in n:
		await t.get_tree().process_frame


func _secs(s: float, until := Callable()) -> void:
	await _frames(1)
	for i in int(s * 60.0):
		if until.is_valid() and until.call():
			return
		await _frames(1)


func _fight(stage := 0) -> SliceVikata:
	if is_instance_valid(lv.boss):
		lv.boss.queue_free()
	for d in lv.demons:
		if is_instance_valid(d):
			d.queue_free()
	lv.demons.clear()
	lv.boss = null
	await _frames(2)
	Engine.time_scale = 1.0
	lv.stage = "roam"
	lv.camps_broken.assign(["a1", "a2"])
	lv.scouts_freed = true
	lv.arena.reached = stage
	lv.arena.told["intro"] = true
	h.max_hp = 1000.0
	h.hp = 1000.0
	_put(Vector3(-2, 0, 112))
	lv._start_boss()
	var v := lv.boss as SliceVikata
	await _secs(3.0, func(): return v.state == "chase")
	v._next = ""
	v.summons_done = stage
	v.cd = 999.0
	return v


func _put(p: Vector3) -> void:
	p.y = lv.height_at(p.x, p.z)
	h.mover.pos = p
	h.position = p
	h.mover._go("ground")


## Leans the stick this way over the land.
func _push(to: Vector3) -> void:
	var d := (to * Vector3(1, 0, 1)).normalized()
	var r := d.dot(Vector3(-1, 0, 1).normalized())
	var f := d.dot(Vector3(1, 0, 1).normalized())
	for p in [["s_right", r], ["s_left", -r], ["s_up", f], ["s_down", -f]]:
		if p[1] > 0.05:
			Input.action_press(p[0], p[1])
		else:
			Input.action_release(p[0])


## Every number the kit reads is there, for every boss in the folder.
func _the_file() -> void:
	for f in DirAccess.get_files_at("res://slice/boss"):
		if not f.ends_with(".json") or f in ["entrances.json", "grounds.json"]:
			continue
		var p := SliceBoss.read(f.get_basename())
		var bad := []
		for s in p.stages:
			var ids: Array = s.moves.keys()
			if s.has("opener"):
				ids.append(s.opener)
			for id in ids:
				if not p.moves.has(id):
					bad.append("no move " + id)
		for id in p.moves:
			var m: Dictionary = p.moves[id]
			var winds: Array = m.blows.map(func(b): return b.wind) if m.has("blows") else ([m.wind] if m.has("wind") else [])
			for w in winds:
				if w / p.stages[-1].get("quick", 1.0) < 0.45:
					bad.append("%s warns only %.2f s" % [id, w])
		t._check(bad.is_empty(), "%s: every stage's moves exist and warn long enough %s" % [f, bad])


func _entrance() -> void:
	_put(Vector3(-3, 0, 112))
	await _frames(4)
	t._check(lv.stage == "boss" and lv.arena.intro_on(), "he makes an entrance")
	t._check(not h.input_enabled, "Angada watches it")
	lv.arena.skip_intro()
	await _secs(1.5, func(): return not lv.arena.intro_on())
	await _frames(2)
	t._check(h.input_enabled, "the entrance can be skipped")
	await _secs(3.0, func(): return lv.boss.state == "chase")
	t._check(lv.boss.visible, "and he stands there")


## The same swing twice running opens with two different blows, and both warn as long.
func _varied() -> void:
	var v := await _fight()
	var opened := []
	for i in 3:
		_put(v.position + Vector3(0, 0, -3.0))
		h.hp = 1000.0
		v.begin("cleave")
		opened.append(v._chain[0].clip)
		await _frames(3)
		t._check(v.marks.size() == 1, "%s is marked on the ground" % opened[-1])
		v.stop_action()
		v._set_state("chase")
		v.cd = 999.0
	t._check(opened[0] != opened[1] and opened[1] != opened[2], "a swing he repeats opens otherwise: %s" % [opened])


func _announced() -> void:
	var v := await _fight()
	for id in ["cleave", "slam", "rush"]:
		_put(v.position + Vector3(0, 0, -3.0))
		h.hp = 1000.0
		h.invuln = 0.0
		v.begin(id)
		await _frames(3)
		t._check(v.marks.size() > 0 and v.marks.all(func(m): return is_instance_valid(m)), id + " is marked on the ground")
		var turned := []
		var last := 0.0
		var secs := 0.0
		while v.state in ["windup", "raise", "paw"] and secs < 4.0:
			if v._glint and v.st_t > v.wind - SliceBoss.LOCK + 0.04:
				turned.append(absf(angle_difference(last, v.facing)))
				_put(v.position + Vector3(3.0, 0, 0))
			last = v.facing
			secs += 1.0 / 60.0
			await _frames(1)
		t._check(secs > 0.4 and (turned.is_empty() or turned.max() < 0.02), "%s: %.2f s of warning, then he stops turning" % [id, secs])
		await _secs(6.0, func(): return v.state == "chase")
		v.cd = 999.0


func _smoke_and_flesh() -> void:
	var v := await _fight()
	_put(v.position + Vector3(0, 0, -2.6))
	var was := v.hp
	v.take_hit(100.0, h.position)
	var in_smoke := was - v.hp
	v.open_up(3.0, "stuck")
	await _secs(0.6)
	was = v.hp
	v.take_hit(100.0, h.position)
	var open := was - v.hp
	t._check(in_smoke < 60.0 and open > 100.0, "smoke lets blows through (%.0f), flesh feels them (%.0f)" % [in_smoke, open])


func _open_in_time() -> void:
	var v := await _fight()
	var worst := 0
	var openings := 0
	var was := ""
	v.cd = 0.3
	for i in 60 * 60:
		h.hp = 1000.0
		if v.state != was:
			was = v.state
			if was == "exposed":
				openings += 1
		worst = maxi(worst, v.since)
		var off: Vector3 = (h.position - v.position) * Vector3(1, 0, 1)
		if off.length() > 6.0:
			_put(lv.world.in_ring(v.position + off.normalized() * 4.0, 1.0))
		await _frames(1)
	t._check(openings >= 4, "within a minute he is open often enough (%d times)" % openings)
	t._check(worst <= int(v.plan.open_by) + 2, "never more than a few moves without an opening (%d)" % worst)


func _strained() -> void:
	var v := await _fight()
	for i in 12:
		if v.state == "exposed":
			break
		v.take_hit(1.0, h.position, 2.0, "", 20.0)
		await _frames(2)
	t._check(v.state == "exposed", "heavy blows break his footing")


func _stages() -> void:
	var v := await _fight()
	for n in [1, 2]:
		v.take_hit(99999.0, h.position)
		t._check(v.stage == n and not v.dead and v.hp > 0.0, "one great blow cannot skip stage %d" % (n + 1))
		await _secs(4.0, func(): return v.state == "chase")
		t._check(lv.arena.reached == n, "stage %d is remembered" % (n + 1))


func _fall_and_return() -> void:
	h.invuln = 0.0
	h.dodge_t = 0.0
	h.take_hit(99999.0, h.position + Vector3.FORWARD)
	lv._respawn()
	lv._respawn_t = -1.0
	await _frames(3)
	t._check(lv.stage == "roam" and lv.world.ring_r == 0.0, "the smoke opens when Angada falls")
	h.mover.pos = Vector3(-3, lv.height_at(-3, 112), 112)
	await _frames(5)
	var v := lv.boss as SliceVikata
	t._check(lv.stage == "boss" and v and v.stage == 2, "he returns to the stage he had reached")
	t._check(v.quick < v.plan.stages[2].quick, "and is warned a little longer")
	t._check(h.input_enabled and not lv.arena.intro_on(), "without the entrance again")


func _pillars() -> void:
	var v := await _fight(1)
	var p: Dictionary = lv.arena.pillars[0]
	var boxes: int = lv.world.boxes.size()
	for n in 2:
		var side: Vector3 = lv.plan.boss_at - p.at
		side = (side * Vector3(1, 0, 1)).normalized()
		v.position = p.at + side * 7.0
		v.position.y = lv.height_at(v.position.x, v.position.z)
		_put(p.at - side * 2.4)
		h.hp = 1000.0
		v.begin("rush")
		await _secs(6.0, func(): return v.state in ["exposed", "recover"])
		t._check(v.state == "exposed", "a charge into stone leaves him dazed (%s)" % v.state)
		await _secs(6.0, func(): return v.state == "chase")
		v.cd = 999.0
	t._check(p.down and lv.world.boxes.size() < boxes, "the second charge brings the pillar down")


func _the_flood() -> void:
	var v := await _fight(1)
	var slow := []
	for p in lv.arena.pillars:
		if p.down:
			continue
		for i in 4:
			var n := 0
			_put(lv.world.in_ring(p.at + Vector3(0, 0, -2.6).rotated(Vector3.UP, TAU * i / 4.0), 1.0))
			while n < 180 and not (h.mover.grounded() and h.position.y > p.top - 0.3):
				_push(p.at - h.position)
				n += 1
				await _frames(1)
			if n >= 150:
				slow.append([i, n])
	_push(Vector3.ZERO)
	t._check(slow.is_empty(), "every stone can be climbed from every side %s" % [slow])
	h.hp = 1000.0
	_put(lv.arena.pillars[3].at + Vector3(-3, 0, 0))
	v.begin("flood")
	await _secs(8.0, func(): return v.state == "under" and v.st_t > 1.5)
	t._check(v.state == "under" and h.hp < 1000.0, "standing in the flood of smoke hurts")
	var top: float = lv.arena.pillars[3].top
	h.mover.pos = Vector3(lv.arena.pillars[3].at.x, top + 0.1, lv.arena.pillars[3].at.z)
	await _frames(20)
	var was := h.hp
	await _secs(1.5)
	t._check(h.hp == was and h.position.y > top - 0.4, "on top of a pillar he is safe")
	await _secs(8.0, func(): return v.state == "chase")
	_put(lv.plan.boss_at)
	await _secs(8.0, func(): return v.state == "exposed")
	t._check(v.state == "exposed", "when the smoke is spent, so is he (%s)" % v.state)


## Every blow of a swing turned aside, pressed as his weapon flashes, on the easiest, usual and tightest timing: he stands open. One missed: he goes on.
func _parried() -> void:
	for q in [[5, false], [5, true], [1, false], [10, false]]:
		SliceDifficulty.timing = q[0]
		var miss: bool = q[1]
		var v := await _fight(0)
		h.hp = h.max_hp
		h.parry = SliceParry.new(h)
		v.begin("cleave" if v.plan.moves.has("cleave") else v.plan.moves.keys().filter(func(q): return v.plan.moves[q].kind == "swing")[0])
		var blows: int = v._chain.size()
		var asked := -1
		var flashed := 0
		for i in 600:
			await _frames(1)
			_put(v.position + v.forward() * 2.6)
			if v.state == "windup" and asked < v.blow_i and v._white:
				asked = v.blow_i
				flashed += int(v._white)
				if not (miss and v.blow_i == 0):
					h.parry.press()
				print("  timing %d: blow %d flashes %.2f s before it lands" % [q[0], v.blow_i, v.wind - v.st_t])
			if v.state in ["exposed", "recover", "chase"]:
				break
		t._check(flashed == blows, "timing %d: each of his %d blows flashes white (%d)" % [q[0], blows, flashed])
		if miss:
			t._check(v.state != "exposed" and h.parry.count == blows - 1, "one blow not parried, and he does not open up (%s, %d)" % [v.state, h.parry.count])
		else:
			t._check(v.state == "exposed" and h.hp == h.max_hp and h.parry.count == blows, "every blow of the swing parried, he stands open (%s, %d of %d)" % [v.state, h.parry.count, blows])
	SliceDifficulty.level = 1


func _the_end() -> void:
	var v := await _fight(2)
	v.take_hit(99999.0, h.position)
	t._check(not v.dead and v.state == "stunned", "beaten, he goes down on his knees")
	await _secs(5.0, func(): return v.st_t > 0.8)
	t._check(lv.stage == "boss", "and waits for the last blow")
	v.take_hit(1.0, h.position)
	await _secs(3.0)
	t._check(lv.stage == "won" and lv.world.ring_r == 0.0, "the smoke lifts and the slice is won")
	Engine.time_scale = 1.0
