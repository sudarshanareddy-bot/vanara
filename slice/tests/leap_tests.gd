extends RefCounted
## part=leap level=rw_hanumans_leap: is there a way round the clefts for one who carries somebody? Every place he can come to
## on foot (SliceMover.sure) is searched, first without the slabs and then with them. The robot with the buttons is walk:<id>.
## film=down,surf,off,leap every=200: these steps alone, played by the robot, with pictures in shots/leap (start with --fixed-fps 60).

const STEP := 0.5
var lv: SliceLevel


func run(t: Node, level: SliceLevel) -> void:
	lv = level
	for a in OS.get_cmdline_user_args():
		if a.begins_with("film="):
			await film(t, a.substr(5).split(","))
			return
	await t.main._begin()
	await t._frames(10)
	var way: Variant
	var home: Variant
	for x in lv.extras:
		if x.id == "way_down": way = x
		if x.id == "hermitage": home = x
	var top := lv.ground([-14, 94.0])
	var beach := Vector2(22, 17)
	var stages := [["no stone lies", [], Vector2(10, 80)], ["only the first lies", ["first"], Vector2(-20, 60)], ["the third still lies over the upper cleft", ["first", "second"], Vector2(7, 33)]]
	for s in stages if not "home" in OS.get_cmdline_user_args() else []: # "home": only the hermit's path
		_lie(way, s[1])
		var seen := flood(top)
		t._check(not near(seen, s[2]) and not near(seen, beach), "%s: with Sampati nobody comes past the next cleft (%d places)" % [s[0], seen.size()])
	_lie(way, ["first", "second"])
	t._check(near(flood(top), Vector2(-10, 40)), "with two stones he comes between the last two clefts")
	_lie(way, ["first", "second", "third"])
	t._check(near(flood(lv.ground([-7, 39])), beach), "when the third has been drawn, the way down is open")
	var ledge := Vector2(-14, 95)
	var hut := lv.ground([10, 107])
	_lie(home, [])
	trace(flood(hut), ledge)
	t._check(not near(flood(hut), ledge), "the hermit cannot be carried down without the stone")
	_lie(home, ["fourth"])
	t._check(near(flood(hut), ledge), "with the stone he can")
	trace(flood(lv.ground([24.5, 113.5])), Vector2(10, 107))
	t._check(not near(flood(lv.ground([24.5, 113.5])), Vector2(10, 107)), "and from the child's side the stone is missed then")
	t._done()


func _lie(x: Variant, lie: Array) -> void:
	for id in x.slabs:
		x.slabs[id].k = 1.0 if id in lie else 0.0
		x.slabs[id].to = x.slabs[id].k
		x._lay(x.slabs[id])


func near(seen: Dictionary, p: Vector2) -> bool:
	for k: Vector2i in seen:
		if (Vector2(k) * STEP).distance_to(p) < 1.6:
			return true
	return false


var came := {} ## how the last flood came to each place


## The way of the last flood to this place: read it when a check fails.
func trace(seen: Dictionary, p: Vector2) -> void:
	for k: Vector2i in seen:
		if (Vector2(k) * STEP).distance_to(p) < 1.6:
			var line := ""
			var i := 0
			while came.has(k):
				if i % 5 == 0:
					line = "%.1f,%.1f,%.1f  " % [k.x * STEP, seen[k], k.y * STEP] + line
				i += 1
				k = came[k]
			print("    came this way (x, height, z): ", line)
			return


func flood(from: Vector3) -> Dictionary:
	var seen := {}
	came = {}
	var first := Vector2i(roundi(from.x / STEP), roundi(from.z / STEP))
	seen[first] = from.y
	var all := [first]
	while not all.is_empty():
		var c: Vector2i = all.pop_front()
		var a := Vector3(c.x * STEP, seen[c], c.y * STEP)
		for q in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
			var n: Vector2i = c + q
			if seen.has(n) or n.x < -88 or n.x > 64 or n.y < -90 or n.y > 370: # the land, without the open sea
				continue
			var b := Vector3(n.x * STEP, a.y, n.y * STEP)
			if not SliceMover.sure(lv.world, a, b):
				continue
			if lv.world.collide(b, 0.3).n != Vector3.ZERO:
				continue
			seen[n] = lv.world.floor_at(b, SliceWorld.STEP_UP, false).y
			came[n] = c
			all.append(n)
	return seen


# ------------------------------------------------------------------ pictures of the puzzles, as they are played
func film(t: Node, steps: Array) -> void:
	RenderingServer.render_loop_enabled = false
	DirAccess.make_dir_recursive_absolute("res://shots/leap")
	await t.main._begin()
	var every := 200
	for a in OS.get_cmdline_user_args():
		if a.begins_with("every="):
			every = int(a.substr(6))
	var walker: Variant = load("res://slice/tests/walk_tests.gd").new()
	walker.t = t
	walker.lv = lv
	walker.h = lv.hero
	lv.using_pad = true
	lv.hero.max_hp = 99999.0
	lv.hero.hp = 99999.0
	for m in lv.missions:
		if m is SliceSceneStep:
			m.d.area = [9999, 9999, 1]
			if is_instance_valid(m._scene):
				m._scene.stop()
	await t._frames(5)
	for id in steps:
		var step: SliceTask = null
		for m in lv.missions:
			m.done = step == null and m.id != id
			if m.id == id:
				step = m
		var spot := lv.ground([step.d.entry[0], step.d.entry[1]])
		lv.hero.position = spot
		lv.hero.mover.place(spot)
		lv.snap_camera()
		await t._frames(20)
		print("FILM ", id, " as ", lv.hero.me.who, " at ", lv.hero.position)
		var going := [true]
		_reel(t, id, every, going)
		await load("res://slice/tests/robots/%s.gd" % lv.plan.id).new().solve(walker, step)
		going[0] = false
		await t._frames(every)
	t._done()


func _reel(t: Node, id: String, every: int, going: Array) -> void:
	var n := 0
	t.get_viewport().disable_3d = true
	while going[0]:
		await t._frames(every)
		print("picture ", n, " after ", Time.get_ticks_msec() / 1000, " s")
		t.get_viewport().disable_3d = false
		RenderingServer.render_loop_enabled = true
		for i in 2:
			await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/leap/%s_%03d.jpg" % [id, n], 0.88)
		RenderingServer.render_loop_enabled = false
		t.get_viewport().disable_3d = true
		n += 1
