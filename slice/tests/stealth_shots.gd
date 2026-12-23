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
	for p in [Vector3(-13.5, 0, 82.5), Vector3(-18.9, 0, 80.0), Vector3(-26.9, 0, 74.4), Vector3(-30.6, 0, 73.4), Vector3(-37.6, 0, 71.6), Vector3(-36.6, 0, 82.2), Vector3(-33.6, 0, 89.4)]:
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
	await _run_to(Vector3(-33.6, 0, 89.4), 3.0)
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
