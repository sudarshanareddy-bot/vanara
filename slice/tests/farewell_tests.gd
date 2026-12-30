extends "res://slice/tests/streets_tests.gd"
## Farewell to Vali, played with the real buttons (part=farewell level=rw_farewell):
##   court=flowers | log | fire | lamps | scenes: one part by itself; nothing: all of it. snap: pictures into shots/streets.

const BEFORE := {"flowers": ["morning"], "log": ["morning", "flowers"], "fire": ["morning", "flowers", "sandalwood"], "lamps": ["morning", "flowers", "sandalwood", "laid", "fire"],
	"scenes": ["morning", "flowers", "sandalwood", "laid", "fire", "lamps"]}


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.max_hp = 99999.0
	h.hp = 99999.0
	lv.using_pad = false
	_snaps = "snap" in OS.get_cmdline_user_args()
	t.get_viewport().disable_3d = _snaps
	if _snaps and "scenes" in OS.get_cmdline_user_args():
		t.get_tree().process_frame.connect(_see_scenes)
	DirAccess.make_dir_recursive_absolute("res://shots/streets")
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("court="):
			only = a.trim_prefix("court=")
	for part in BEFORE:
		if only != "" and part != only:
			continue
		for id in BEFORE[part]:
			if not lv.is_done(id):
				_past(id)
		await t._frames(20)
		await call("_" + part)
		print("    %s done at %.0f s" % [part, lv.elapsed])


func _past(id: String) -> void:
	var m := _m(id)
	if m.get("_scene"):
		m._scene.stop()
		m._scene = null
	for x in lv.extras:
		if id in x.d.opens:
			x.recall({"on": true})
	m.entered = true
	m._finish()


func _stand(x: float, z: float) -> void:
	h.position = lv.world.floor_at(Vector3(x, 60.0, z), 0.0, false) .y * Vector3.UP + Vector3(x, 0.05, z)
	h.mover.place(h.position)
	await t._frames(12)


func _flowers() -> void:
	print("    steps: " + " ".join(range(216, 236).map(func(z): return "%d:%.1f" % [z, lv.world.height(-17, z)])))
	print("    solids: ", lv.world.boxes.filter(func(b): return absf(b.c.x + 17.0) < 0.6 and b.c.y > 215.0 and b.c.y < 240.0).map(func(b): return "z%.1f h%.1f y%.2f-%.2f" % [b.c.y, b.h.y, b.y0, b.y1]))
	print("    floor: ", range(220, 232).map(func(z): return "%.2f" % lv.world.floor_at(Vector3(-14.0, 60, z), 0.0, false).y))
	for q in [["yard", 1.6, 0.3], ["roof", 0.0, -0.95], ["hill", -1.3, 0.0]]:
		var x := _x(q[0])
		await _stand(x.position.x + q[1], x.position.z + q[2])
		t._check(absf(h.position.y - x.position.y) < 0.7, "%s: he stands beside the flowers (%.2f, %.2f)" % [q[0], h.position.y, x.position.y])
		await snap("flowers_" + q[0])
		await _press("s_interact")
		t._check(x.on, "%s: he has picked some" % q[0])
		await t._frames(80)
		await snap("words_" + q[0])
	t._check(await _until(func(): return lv.is_done("flowers"), 5.0), "all three are his")
	t._check(lv.allies.one("chapala") != null, "Chapala walks with him")


func _log() -> void:
	var x := _x("log")
	await _stand(x._mine.x + 0.8, x._mine.z)
	await snap("log_lies")
	for i in 5:
		if x.state == 0:
			await _press("s_interact")
			await t._frames(4)
	t._check(x.state == 1, "alone he gets one end up")
	await t._frames(20)
	await snap("alone")
	t._check(await _until(func(): return x.state == 3, 60.0), "Sugriva has come and they have spoken")
	await _go(x._mine + Vector3(0.9, 0, 0), 0.6)
	await snap("take_that_end")
	for i in 5:
		if x.state == 3:
			await _press("s_interact")
			await t._frames(4)
	t._check(await _until(func(): return x._up >= 1.0, 6.0), "it lies on two shoulders")
	for p in [Vector3(4, 0, 200), Vector3(-8, 0, 210), Vector3(-17, 0, 216), Vector3(-26, 0, 218.5), Vector3(-35, 0, 222), Vector3(-42.5, 0, 227.5)]:
		await _haul(p, x)
		if Vector2(h.position.x - p.x, h.position.z - p.z).length() >= 2.0:
			print("    he %s, the other %s, state %d yoke %.2f; other to him %s" % [h.position, x._his, x.state, lv.loose.yoke, lv.world.walk(x._his, x._his + (h.position - x._his).normalized() * 0.1, 0.38)])
			break
		t._check(Vector2(h.position.x - p.x, h.position.z - p.z).length() < 2.0, "with the log to %.0f, %.0f" % [p.x, p.z])
		t._check(absf(Vector2(x._mine.x - x._his.x, x._mine.z - x._his.z).length() - 4.6) < 0.3, "it is as long as before")
		await snap("carry_%d" % int(-p.x))
	await _press("s_interact")
	t._check(await _until(func(): return x.on, 6.0), "it is laid down")
	t._check(lv.loose.yoke == 1.0, "his hands are free")


## Straight on, as a player would hold the stick.
func _haul(p: Vector3, x: SliceExtra) -> void:
	for i in 900:
		if _flat(p, h.position) < 1.2:
			break
		_steer(p)
		await t._frames(2)
		if i % 150 == 149:
			print("      %.1f,%.1f  other %.1f,%.1f  vel %.2f stick %s" % [h.position.x, h.position.z, x._his.x, x._his.z, h.vel.length(), h.input_enabled])
	_stop()


func _fire() -> void:
	var x := _x("pyre")
	var m := _m("laid")
	if not lv.is_done("laid"):
		await _stand(x.position.x + 7.0, x.position.z + 2.0)
		t._check(await _until(func(): return m._scene != null, 10.0), "he lies on the wood")
		await t._frames(60)
		await snap("laid_1")
		t._check(await _until(func(): return lv.is_done("laid"), 60.0), "the pictures end")
	await _go(x._bowl + Vector3(1.0, 0, 0), 0.6)
	await snap("bowl")
	await _press("s_interact")
	t._check(x.stage == 1, "he has the flame")
	await _go(x.position + Vector3(4.0, 0, 0), 0.5)
	for i in range(1, 6): # the wrong way first
		var b := i * 0.2
		await _go(x.position + Vector3(cos(b) * 4.0, 0, sin(b) * 4.0), 0.5)
	t._check(x._lit < 0.05, "with the sun it does not count")
	for i in range(4, -34, -1):
		var a := i * 0.2
		await _go(x.position + Vector3(cos(a) * 4.0, 0, sin(a) * 4.0), 0.5)
		if i in [-7, -20]:
			await snap("round%d" % i)
	t._check(x.stage == 2, "once round him, against the sun (%.2f)" % x._lit)
	await _go(x.position + Vector3(2.2, 0, 0.4), 0.5)
	await _press("s_interact")
	t._check(x.stage == 3, "he lights the wood")
	await t._frames(150)
	await snap("burns")
	t._check(await _until(func(): return lv.is_done("fire"), 20.0), "it burns")


func _lamps() -> void:
	var x := _x("four")
	for i in 4:
		var n: Node3D = x._lies[0]
		await _stand(n.global_position.x, n.global_position.z - 1.0)
		for k in 5:
			if x._busy < 0.0:
				await _press("s_interact")
				await t._frames(2)
		t._check(x._busy >= 0.0, "he kneels at the water")
		await t._frames(60)
		if i == 0 or i == 3:
			await snap("lamp_%d" % i)
		await _until(func(): return x._busy < 0.0, 6.0)
	t._check(x._end >= 0.0, "at the last one he speaks")
	await snap("good_night")
	t._check(await _until(func(): return lv.is_done("lamps"), 12.0), "four lamps are on the river")
	for q in x.afloat:
		t._check(lv.world.height(q[0].global_position.x, q[0].global_position.z) < q[0].global_position.y - 0.05, "a lamp floats on water")


func _scenes() -> void:
	for id in ["four_months", "plate"]:
		var m := _m(id)
		await _stand(-17, 217)
		t._check(await _until(func(): return m._scene != null, 12.0), id + " begins")
		var n := 0
		while not lv.is_done(id) and n < 5500:
			if n % 200 == 100:
				await snap("%s_%d" % [id, n])
			n += 1
			await t._frames(1)
		t._check(lv.is_done(id), id + " ends")
