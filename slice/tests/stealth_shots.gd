extends "res://slice/tests/fight_shots.gd"
## Films sneaking and the Eight Watchers, seen by the game's own camera.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-stealth scene=look,bush,behind,spotted,search,free [near] [quick] [size=960x540] every=4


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
	for p in [Vector3(-13.5, 0, 82.5), Vector3(-18.9, 0, 80.0), Vector3(-26.9, 0, 74.4), Vector3(-30.6, 0, 73.4), Vector3(-37.6, 0, 71.6), Vector3(-36.6, 0, 82.2), Vector3(-31.6, 0, 87.2)]:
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
	await _low(Vector3(-25.8, 0, 79.4))
	var d := _guard(Vector3(-31.0, 0, 73.5), 0.6)
	await _wait(0.8)
	await _press("s_call", 2)
	for i in 170:
		await _frame(Vector3.ZERO)
		if not h._silent_prey().is_empty():
			break
	await _press("s_interact", 2)
	await _wait(1.9)


## Every guard walks to the far side of the camp and back: does he get there?
func _ways() -> void:
	var t := Time.get_ticks_usec()
	lv.world.measure_ways()
	print("measure_ways %.0f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
	var longest := 0
	for a in lv.missions[0].d.hides:
		for b in lv.missions[0].d.hides:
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
	await _low(Vector3(-24.0, 0, 77.5))
	h.crouching = false
	var a := _guard(Vector3(-31.0, 0, 73.0), 0.9)
	var b := _guard(Vector3(-33.0, 0, 77.0), 1.5)
	await _wait(2.6)
	h.max_hp = 400.0
	h.hp = 400.0
	for q in [Vector3(-22.5, 0, 82.0), Vector3(-26.8, 0, 87.8)]:
		await _run_to(q, 2.6)
	h.crouching = true
	await _run_to(Vector3(-31.6, 0, 87.2), 3.0)
	await _wait(7.0)


func _free() -> void:
	_alone()
	var c: Dictionary = lv.missions[0].captives[1]
	await _low(c.at + Vector3(sin(c.node.rotation.y), 0, cos(c.node.rotation.y)) * 1.3)
	await _wait(0.4)
	await _press("s_interact", 30)
	await _wait(3.4)


## Plays the whole task by the real buttons, as a careful player would: keeps
## out of the fans, takes whoever turns his back, frees all three.
## Tells how it went; run it headless to judge the layout.
func _play() -> void:
	var m := lv.missions[0]
	var bold := "bold" in OS.get_cmdline_user_args() # walks upright and straight there
	await _low(Vector3(m.d.entry[0], 0, m.d.entry[1]))
	h.crouching = not bold
	var w := lv.world
	var grid: AStarGrid2D = w._ways
	var marked := {}
	var kills := 0
	var first_seen := -1
	var next_plan := 0
	var path := PackedVector3Array()
	var falls := 0
	var waited := 0
	for i in 24 * 150:
		if n % 48 == 0:
			var close := lv.demons.filter(func(o): return is_instance_valid(o) and not o.dead and o.visible and o.position.distance_to(h.position) < 9.0).map(func(o): return "%s %s %.1f m %.2f" % [o.group, o.state, o.position.distance_to(h.position), o.aware])
			print("%5.1f s  at %.1v hp %.0f %s  %s" % [n / 24.0, h.position, h.hp, "hidden" if h.hidden() else "", close])
		if m.done:
			break
		if h.dead:
			falls += 1
			print("%5.1f s  he falls" % (n / 24.0))
			await _wait(6.0)
			h.crouching = not bold
			continue
		if m.seen and first_seen < 0:
			first_seen = n
			print("%5.1f s  SEEN at %.1v" % [n / 24.0, h.position])
		var goal: Vector3 = Vector3.INF
		for c in m.captives:
			if not c.free and (goal == Vector3.INF or c.at.distance_to(h.position) < goal.distance_to(h.position)):
				goal = c.at
		var prey := h._silent_prey()
		if not prey.is_empty() and h.takedown.is_empty():
			print("%5.1f s  takes %s at %.1v, %d left" % [n / 24.0, prey.d.kind, prey.d.position, lv.demons.filter(func(o): return is_instance_valid(o) and not o.dead and o.group == m.id).size() - 1])
			kills += 1
			await _press("s_interact", 2)
			await _wait(1.6)
			continue
		if goal.distance_to(h.position) < 1.5:
			var was := m.left_to_free()
			await _press("s_interact", 32)
			if m.left_to_free() < was:
				print("%5.1f s  frees a scout" % (n / 24.0))
			continue
		if n >= next_plan:
			next_plan = n + 14
			for c in marked:
				grid.set_point_weight_scale(c, marked[c])
			marked.clear()
			for d in ([] if bold else lv.demons):
				if not is_instance_valid(d) or d.dead or not d.unaware() or d.position.distance_to(h.position) > 26.0:
					continue
				var k: Dictionary = SliceSenses.KINDS[d.kind]
				var r := int(k.low) + 1
				for z in range(-r, r + 1):
					for x in range(-r, r + 1):
						var q: Vector3 = d.position + Vector3(x, 0, z)
						var off := absf(angle_difference(d.facing, atan2(x, z)))
						if Vector2(x, z).length() > k.low + 0.8 or off > deg_to_rad(k.arc * 0.5 + 14.0) and Vector2(x, z).length() > 1.6:
							continue
						q.y = w.height(q.x, q.z) + 0.6
						var c := Vector2i(floori(q.x) - SliceWorld.X0, floori(q.z) - SliceWorld.Z0)
						if grid.is_in_boundsv(c) and not grid.is_point_solid(c) and not marked.has(c) and w.sees(d.eye(), q):
							marked[c] = grid.get_point_weight_scale(c)
							grid.set_point_weight_scale(c, 25.0 if not w.cover_at(q.x, q.z) else 4.0)
			path = PackedVector3Array()
			for id in grid.get_id_path(w._way_sq(h.position), w._way_sq(goal)):
				path.append(Vector3(SliceWorld.X0 + id.x + 0.5, 0, SliceWorld.Z0 + id.y + 0.5))
		var to := goal
		var risky := false
		if path.size() > 1:
			to = path[mini(2, path.size() - 1)]
			for k in mini(5, path.size()):
				var c := Vector2i(floori(path[k].x) - SliceWorld.X0, floori(path[k].z) - SliceWorld.Z0)
				risky = risky or marked.has(c) and k > 0
		# waits in the leaves, or where he is, while somebody looks that way
		if risky and not m.seen and not marked.has(Vector2i(floori(h.position.x) - SliceWorld.X0, floori(h.position.z) - SliceWorld.Z0)):
			waited += 1
			if waited > 24 * 4:
				# nothing opens up: into the nearest leaves, and call one over
				var den := Vector3.INF
				for c in w.covers:
					var p := Vector3(c.x, 0, c.y)
					if p.distance_to(h.position) < den.distance_to(h.position) and w.way(h.position, p).size() > 0:
						den = p
				waited = 0
				if h.hidden():
					print("%5.1f s  calls from the leaves at %.1v" % [n / 24.0, h.position])
					await _press("s_call", 2)
					for q in 24 * 9:
						if h.dead or not h._silent_prey().is_empty() or m.seen:
							break
						await _frame(Vector3.ZERO)
				elif den != Vector3.INF:
					var walk := w.way(h.position, den)
					walk.append(den)
					for p in walk:
						await _run_to(p, 5.0)
			else:
				await _frame(Vector3.ZERO)
		else:
			waited = maxi(0, waited - 2)
			await _frame(((to - h.position) * Vector3(1, 0, 1)).normalized())
	print("PLAY: done %s in %.0f s, seen %s, %d taken, %d falls, hp %.0f, alarm %s" % [m.done, n / 24.0, first_seen >= 0, kills, falls, h.hp, m.alarm])
