extends "res://slice/tests/fight_shots.gd"
## Films sneaking and the Eight Watchers, seen by the game's own camera.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-stealth scene=look,bush,behind,spotted,search,free,play [near] [quick] [size=960x540] every=4


func _ready() -> void:
	super()


func _alone() -> void:
	_clear()
	lv.trail.clear()


func _guard(at: Vector3, yaw: float, kind_ := "grunt") -> SliceDemon:
	var d := lv._spawn(kind_, at, "film", false)
	d.looks = [yaw]
	d.stand_guard()
	return d


func _low(at: Vector3) -> void:
	h.mover.pos = Vector3(at.x, lv.height_at(at.x, at.z), at.z)
	h.mover._go("ground")
	h.mover.floor_kind = "land"
	await _at(h.mover.pos)
	h.crouching = true
	h.dead = false


## The camp as he first meets it, from several hiding places.
func _look() -> void:
	for p in [Vector3(-38.5, 0, 66.5), Vector3(-43.9, 0, 64.0), Vector3(-51.9, 0, 58.4), Vector3(-55.6, 0, 57.4), Vector3(-62.6, 0, 55.6), Vector3(-61.6, 0, 66.2), Vector3(-58.6, 0, 73.4)]:
		await _low(p)
		var was := step
		step = 1000
		await _wait(0.9)
		step = 1
		await _frame(Vector3.ZERO)
		step = was


## From the leaves: a call, a guard comes, gone.
func _bush() -> void:
	_alone()
	await _low(Vector3(-50.8, 0, 63.4))
	var d := _guard(Vector3(-56.0, 0, 57.5), 0.6)
	await _wait(0.8)
	await _press("s_call", 2)
	for i in 170:
		await _frame(Vector3.ZERO)
		if not h._silent_prey().is_empty():
			break
	await _press("s_interact", 2)
	await _wait(1.9)


## The way in that the rule grew for a camp (step=0: the first with guards):
## from the path into the first clump, upright; he crouches there, and creeps on
## from clump to clump until he is behind the first guard.
func _duck() -> void:
	var c: Dictionary = lv.plan.camps.values()[0] if not lv.plan.camps.is_empty() else {}
	var all: Array = c.guards if c else lv.missions.filter(func(m): return m.d.get("guards", []))[int(_o("step", "0"))].d.guards
	var one: Dictionary = all[int(_o("guard", "0"))]
	var g: Array = one.at if one.has("at") else one.beat[0]
	var post := Vector2(g[0], g[1])
	var spots: Array = lv.world.covers.filter(func(q: Vector3) -> bool: return q.z > 0.9 and Vector2(q.x, q.y).distance_to(post) < 24.0)
	var last := Vector2.INF
	var door := post
	for q: Vector3 in spots:
		if Vector2(q.x, q.y).distance_to(post) < last.distance_to(post):
			last = Vector2(q.x, q.y)
	var at := last
	var way: Array[Vector2] = [last]
	for i in 5: # back along the clumps, away from him
		var next := Vector2.INF
		for q: Vector3 in spots:
			var p := Vector2(q.x, q.y)
			if p.distance_to(at) < 4.6 and p.distance_to(post) > at.distance_to(post) + 1.0 and p.distance_to(post) > (0.0 if next == Vector2.INF else next.distance_to(post)):
				next = p
		if next == Vector2.INF:
			break
		way.push_front(next)
		at = next
		door = next
	var out := (door - post).normalized()
	h.mover.pos = Vector3(door.x + out.x * 4.0, 0, door.y + out.y * 4.0)
	h.mover.pos.y = lv.height_at(h.mover.pos.x, h.mover.pos.z)
	h.position = h.mover.pos
	await get_tree().process_frame
	lv.snap_camera()
	print("DUCK way of %d clumps, %d by the rule" % [way.size(), lv.thickets])
	for k in way.size():
		for i in 24 * 6:
			var to := Vector3(way[k].x, 0, way[k].y) - h.position
			to.y = 0
			if to.length() < 0.4:
				break
			await _frame(to.normalized())
		if k == 0:
			await _wait(0.4)
			print("DUCK in the leaves upright: crouching %s hidden %s" % [h.crouching, h.hidden()])
			await _press("s_crouch", 2)
		await _wait(0.5)
		print("DUCK clump %d: crouching %s hidden %s, sees him: %s" % [k, h.crouching, h.hidden(), lv.demons.any(func(d): return is_instance_valid(d) and d.state == "chase")])


func _o(what: String, else_: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(what + "="):
			return a.substr(what.length() + 1)
	return else_


## Every guard walks to the far side of the camp and back: does he get there?
func _ways() -> void:
	var t := Time.get_ticks_usec()
	lv.world.measure_ways()
	print("measure_ways %.0f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	var longest := 0
	for a in (lv.missions[0] as SliceMission).d.hides:
		for b in (lv.missions[0] as SliceMission).d.hides:
			t = Time.get_ticks_usec()
			var w := lv.world.way(Vector3(a[0], 0, a[1]), Vector3(b[0], 0, b[1]))
			longest = maxi(longest, Time.get_ticks_usec() - t)
			if w.is_empty() and a != b:
				print("no way ", a, b)
	print("slowest way %.1f ms" % (longest / 1000.0))
	await get_tree().process_frame


func _behind() -> void:
	_alone()
	var d := _guard(Vector3(0, 0, 8), 0.6)
	await _low(Vector3(-2.0, 0, 3.4))
	await _wait(0.4)
	for i in 60:
		if not h._silent_prey().is_empty():
			break
		await _frame(((d.position - h.position) * Vector3(1, 0, 1)).normalized())
	look_at_side = h.forward().cross(Vector3.UP) + Vector3(0, 0.25, 0)
	await _press("s_interact", 2)
	await _wait(1.8)


## Seen, chased, into the leaves, lost, looked for.
func _spotted() -> void:
	_alone()
	await _low(Vector3(-49.0, 0, 61.5))
	h.crouching = false
	var a := _guard(Vector3(-56.0, 0, 57.0), 0.9)
	var b := _guard(Vector3(-58.0, 0, 61.0), 1.5)
	await _wait(2.6)
	h.max_hp = 400.0
	h.hp = 400.0
	for q in [Vector3(-47.5, 0, 66.0), Vector3(-51.8, 0, 71.8)]:
		await _run_to(q, 2.6)
	h.crouching = true
	await _run_to(Vector3(-58.6, 0, 73.4), 3.0)
	await _wait(7.0)


func _free() -> void:
	_alone()
	var c: Dictionary = (lv.missions[0] as SliceMission).captives[1]
	await _low(c.at + Vector3(sin(c.node.rotation.y), 0, cos(c.node.rotation.y)) * 1.3)
	await _wait(0.4)
	await _press("s_interact", 30)
	await _wait(3.4)


## Plays the whole task by the real buttons (see stealth_player.gd).
func _play() -> void:
	await load("res://slice/tests/stealth_player.gd").new().run(self)
