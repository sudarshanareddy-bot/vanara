extends "res://slice/tests/fight_shots.gd"
## Films The Mango Groves being played, task by task, through the real buttons.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-tasks level=mango_groves scene=views,gather,thief,keeper,lamp,garlands every=4 [quick|clip] [size=960x540]

var _hit_t := 0


func _task(id: String) -> SliceTask:
	for m in lv.missions:
		if m.id == id:
			return m
	return null


func _before(id: String) -> void: # everything it waits for is done
	h.max_hp = 600.0
	h.hp = 600.0
	var m := _task(id)
	while m.d.after != "":
		m = _task(m.d.after)
		m.recall({"done": true, "entered": true})


func _start_at(p: Vector3) -> void:
	h.mover.pos = lv.world.collide(lv.ground([p.x, p.z]), 0.5).p
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	await _at(h.mover.pos)


func _to(p: Vector3) -> void:
	var to := p
	if not lv.world.open_way(h.position, p):
		for q in lv.world.way(h.position, p):
			to = q
			if Vector2(q.x - h.position.x, q.z - h.position.z).length() > 1.0:
				break
	var v := (to - h.position) * Vector3(1, 0, 1)
	await _frame(v.normalized() if v.length() > 0.5 else Vector3.ZERO)


## Fights whoever is near; true while somebody is.
func _fights(far := 9.0) -> bool:
	var foe_: SliceDemon = null
	for q in lv.demons:
		if is_instance_valid(q) and not q.dead and q.position.distance_to(h.position) < far and (foe_ == null or q.position.distance_to(h.position) < foe_.position.distance_to(h.position)):
			foe_ = q
	if foe_ == null:
		return false
	_hit_t -= 1
	if foe_.position.distance_to(h.position) < 2.6:
		if _hit_t <= 0:
			_hit_t = 7
			await _press("s_attack", 1, foe_.position - h.position)
		else:
			await _frame(Vector3.ZERO)
	else:
		await _to(foe_.position)
	return true


func _views() -> void:
	for p in [[0, 0], [0, 25], [-9, 36], [9, 50], [0, 74]]:
		await _start_at(SlicePlan.v3(p))
		var was := step
		step = 1000
		await _wait(1.0)
		step = 1
		n = p[1]
		await _frame(Vector3.ZERO)
		step = was


func _gather() -> void:
	var m := _task("baskets") as SliceMarks
	await _start_at(Vector3(0, 0, 11))
	while not m.done and n < 900:
		var next := range(m._nodes.size()).filter(func(i): return not i in m.got)
		next.sort_custom(func(a, b): return m._nodes[a].position.distance_to(h.position) < m._nodes[b].position.distance_to(h.position))
		await _to(m._nodes[next[0]].position)
	await _wait(4.0)


func _thief() -> void:
	_before("thief")
	var m := _task("thief") as SliceChase
	await _start_at(Vector3(1, 0, 28))
	while not m.done and n < 1400:
		var to: Vector3 = m.runner.position if is_instance_valid(m.runner) else h.position
		_hit_t -= 1
		if m._on and to.distance_to(h.position) < 2.5 and _hit_t <= 0:
			_hit_t = 14
			await _press("s_attack", 1, to - h.position)
		else:
			await _to(to)
	await _wait(3.0)


func _keeper() -> void:
	_before("keeper")
	var m := _task("keeper") as SliceEscort
	await _start_at(m.who.position + Vector3(1.4, 0, -3))
	await _wait(1.0)
	while not m._going:
		await _to(m.who.position + Vector3(1.2, 0, 0))
		if h.position.distance_to(m.who.position) < 2.5:
			await _press("s_interact", 2)
	while not m.done and n < 2600:
		if n % 120 < 3 and "tell" in OS.get_cmdline_user_args():
			print("keeper leg %d hp %d at %v, he %v, foes %s" % [m._leg, m.ward.hp, m.who.position, h.position, m.foes().map(func(q): return "%s %s %.0f %v" % [q.kind, q.state, q.hp, q.position])])
		if not await _fights(20.0):
			if is_instance_valid(m.who) and m.who.position.distance_to(h.position) > 3.5:
				await _to(m.who.position)
			else:
				await _frame(Vector3.ZERO)
	await _wait(3.0)


func _lamp() -> void:
	_before("harvest_lamp")
	var m := _task("harvest_lamp") as SliceDefend
	await _start_at(m.ward.position + Vector3(-1, 0, -6))
	while not m.on() and n < 300:
		await _to(m.ward.position)
		if h.position.distance_to(m.ward.position) < 2.4:
			await _press("s_interact", 2)
	while not m.done and n < 3200:
		if not await _fights(16.0):
			await _to(m.ward.position + Vector3(0, 0, -2.5))
	print("lamp %d%%, hero %d of %d" % [100 * m.ward.hp / m.ward.max_hp, h.hp, h.max_hp])
	await _wait(6.0)


func _garlands() -> void:
	var m := _task("bell_run") as SliceMarks
	await _start_at(m._at(m.d.entry) + Vector3(-1, 0, 0))
	await _wait(0.4)
	await _press("s_interact", 2)
	while m.left > 0.0 and n < 1400:
		await _to(m._nodes[m._next()].position)
	await _wait(3.0)


func _of(kind: String) -> SliceTask:
	for m in lv.missions:
		if m.d.type == kind:
			return m
	return null


## Over the broken bridge with the wind. "bare" on the command line: without it, to see that nobody can.
func _span() -> void:
	var m := _of("span") as SliceSpan
	_before(m.id)
	lv.gifts.grant("vayu", false)
	await _start_at(SlicePlan.v3(m.d.at) - m._ahead * 5.0)
	await _wait(0.6)
	var bare := "bare" in OS.get_cmdline_user_args()
	var falls := 0
	while not m.done and n < 2400 and falls < 3:
		var at := m._metre(h.position)
		var part := -1
		for i in m._parts.size():
			if h.position.y > m._top - 0.4 and at > m._parts[i][0] - 0.5 and at < m._parts[i][1] + 0.6:
				part = i
		if part < 0 or part == m._parts.size() - 1:
			if part >= 0 and lv.gifts.wait.get("vayu", 0.0) <= 0.0 and not m.foes().is_empty():
				await _press("s_gift", 1, m._ahead)
			elif not (part >= 0 and await _fights(20.0)):
				await _frame(m._ahead if at < m._parts[-1][0] + 2.0 else Vector3.ZERO)
			if part < 0 and at > m._parts[0][1]:
				break
			continue
		if at < m._parts[part][1] - 0.7 or lv.gifts.wait.get("vayu", 0.0) > 0.0:
			await _frame(m._ahead if at < m._parts[part][1] - 0.9 else Vector3.ZERO)
			continue
		var from := at
		await _press("s_jump", 2, m._ahead)
		while h.mover.vel.y > 1.0 and not h.mover.grounded():
			await _frame(m._ahead)
		await _press("s_jump", 2, m._ahead)
		while h.mover.vel.y > -2.0 and not h.mover.grounded():
			await _frame(m._ahead)
		if not bare:
			await _press("s_gift", 1, m._ahead)
		var last := 0.0
		while not h.mover.grounded() and n < 2400:
			if h.position.y > m._top:
				last = m._metre(h.position)
			await _frame(m._ahead)
		print("SPAN leap from %.1f: over the way until %.1f (%.1f m), landed at %.1f, %.1f m under it, gap to %.1f" % [from, last, last - m._parts[part][1], m._metre(h.position), m._top - h.position.y, m._parts[part + 1][0]])
		if h.position.y < m._top - 1.0:
			falls += 1
			await _start_at(SlicePlan.v3(m.d.at) - m._ahead * 3.0)
	print("SPAN done %s, frames %d, foes %d" % [m.done, n, m.foes().size()])
	await _wait(1.5)


## Through the standing sea and the waves.
func _surge() -> void:
	var m := _of("surge") as SliceSurge
	_before(m.id)
	lv.gifts.grant("ocean", false)
	await _start_at(SlicePlan.v3(m.d.at) - m._ahead * 4.0)
	await _wait(0.5)
	var bare := "bare" in OS.get_cmdline_user_args()
	var hurt := h.hp
	while not m.done and n < 1800:
		var at := m._metre(h.position)
		var ahead := 99.0
		for w in m._water:
			if w.m > at and (w.open < 0.8 or absf(m._aside(h.position) - w.at) > 1.6):
				ahead = minf(ahead, w.m - at)
		if not bare and ahead < 7.5 and lv.gifts.wait.get("ocean", 0.0) <= 0.0:
			await _press("s_gift", 1, m._ahead)
		else:
			await _frame(m._ahead if ahead > 3.4 or bare else Vector3.ZERO)
	print("SURGE done %s at %.1f of %.1f, frames %d, lost %.0f" % [m.done, m._metre(h.position), m._end(), n, hurt - h.hp])
	await _wait(1.5)


## The healer's lesson: neem, a leaf, the stone, the wounded.
func _remedy() -> void:
	var m := _of("remedy") as SliceRemedy
	_before(m.id)
	await _start_at(m._at(m.d.entry) + Vector3(-1, 0, -1.5))
	await _wait(1.0)
	while not m.done and n < 1500:
		var g := m.goals()
		if g.is_empty():
			break
		var plants: bool = not m._ground_up and not m.missing().is_empty()
		if h.position.distance_to(g[0]) > (1.7 if plants else 1.9) * (1.0 if plants else 0.9):
			await _to(g[0])
			continue
		h.facing = atan2(g[0].x - h.position.x, g[0].z - h.position.z)
		if plants:
			await _press("s_interact", 2)
			await _wait(1.5)
		else:
			Input.action_press("s_interact")
			var had := [m._well.size(), m._ground_up]
			for i in 80:
				await _frame(Vector3.ZERO)
				if had != [m._well.size(), m._ground_up]:
					break
			Input.action_release("s_interact")
			await _wait(0.3)
	await _wait(2.5)
	print("REMEDY done %s, %d frames" % [m.done, n])
