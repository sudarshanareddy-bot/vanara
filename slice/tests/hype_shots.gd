extends "res://slice/tests/fight_shots.gd"
## Films for the hype reel (tools/reel): every scene of the fight and movement films, and a few of its own.
##   godot --fixed-fps 60 -- --blocky old-world --slice-hype level=<id> scene=tidy,land,show god=indra [at=x,z] [dir=45] [secs=4] bare every=1 fps=60 size=1920x1080 out=<name>
## tidy: nothing of the playground's own signs in the picture. land: he runs, seen by the play camera.
## show: a god's power used on three foes, seen from low behind him. view: the place alone, the picture drifting.


func _opt(key: String, other := "") -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(key + "="):
			return a.substr(key.length() + 1)
	return other


func _dirs() -> Array: # [ahead, to his right], from dir= in degrees
	var yaw := deg_to_rad(float(_opt("dir", "45")))
	return [Vector3(sin(yaw), 0, cos(yaw)), Vector3(cos(yaw), 0, -sin(yaw)), yaw]


func _place() -> void:
	if is_instance_valid(lv.played): # a scene that began with the level
		lv.played.stop()
	for m in lv.missions: # and the scenes that are steps of it
		if m is SliceSceneStep:
			m.reset()
			m.done = true
	h.max_hp = 99999.0
	h.hp = 99999.0
	if _opt("at") != "":
		var q := _opt("at").split(",")
		lv.stand_at(lv.ground([float(q[0]), float(q[1])]))
	h.visible = true
	h.input_enabled = true
	lv.snap_camera()
	for i in 40:
		await get_tree().process_frame
	h.visible = true
	lv.cam.make_current()
	lv.snap_camera()


func _tidy() -> void:
	get_parent().hud.visible = false
	for c in lv.get_children():
		if c is SlicePlayground:
			c._row.visible = false
			c.set_process(false)
			c.spots.visible = false


func _land() -> void:
	await _place()
	var w := _dirs()
	h.facing = w[2]
	await _hold(w[0], float(_opt("secs", "4")))


func _view() -> void:
	await _place()
	var w := _dirs()
	var p := h.position
	var back := float(_opt("back", "9"))
	var high := float(_opt("high", "2.2"))
	var eye := func():
		var e: Vector3 = p - w[0] * back + w[1] * (-1.5 + n * 0.012 * 60.0 / fps) + Vector3(0, high, 0)
		RenderingServer.camera_set_transform(lv.cam.get_camera_rid(), Transform3D(Basis(), e).looking_at(p + w[0] * 12.0 + Vector3(0, 2.0, 0), Vector3.UP))
		RenderingServer.camera_set_perspective(lv.cam.get_camera_rid(), 50.0, 0.05, 600.0)
	RenderingServer.frame_pre_draw.connect(eye)
	await _wait(float(_opt("secs", "5")))
	RenderingServer.frame_pre_draw.disconnect(eye)


func _show() -> void:
	await _place()
	var g := _opt("god", "indra")
	var w := _dirs()
	var p := h.position
	_clear()
	for q in [[4.0, -1.4], [5.2, 0.4], [3.6, 1.7]]:
		var at: Vector3 = p + w[0] * q[0] + w[1] * q[1]
		_foe(Vector3(at.x, 0, at.z), 120.0)
	var eye := func():
		var k := minf(n * 60.0 / fps, 400.0)
		var e: Vector3 = h.position - w[0] * (4.6 - k * 0.003) - w[1] * 2.6 + Vector3(0, 2.3, 0)
		RenderingServer.camera_set_transform(lv.cam.get_camera_rid(), Transform3D(Basis(), e).looking_at(h.position + w[0] * 3.0 + Vector3(0, 1.0, 0), Vector3.UP))
		RenderingServer.camera_set_perspective(lv.cam.get_camera_rid(), 52.0, 0.05, 400.0)
	RenderingServer.frame_pre_draw.connect(eye)
	lv.gifts.clear()
	lv.gifts.have = [g]
	lv.gifts.at = 0
	lv.gifts.wait.clear()
	h.facing = w[2]
	await _wait(1.0)
	h.facing = w[2]
	lv.gifts.use(h)
	await _wait(4.6 if g in ["ocean", "varuna"] else 1.8)
	if g in ["agni", "ashvins", "varuna"]:
		await _press("s_attack", 2)
	await _wait(1.4)
	RenderingServer.frame_pre_draw.disconnect(eye)


## One of the level's own scenes, every frame of it: step=<id> [first=<shot>] [last=<shot>].
func _story() -> void:
	var what: Dictionary = (lv.plan.d.epilogue if _opt("step") == "epilogue" else lv._mission(_opt("step")).d).duplicate(true)
	for m in lv.missions:
		m.done = true
		m.entered = true
	lv.stage = "won"
	if what.get("at") == null:
		what.at = [what.area[0], what.area[1]]
	if is_instance_valid(lv.played): # a scene that began with the level
		lv.played.stop()
	var sc := SliceScene.new()
	lv.add_child(sc)
	sc.play(lv, what)
	var first := int(_opt("first", "0"))
	var last := int(_opt("last", "999"))
	var was := step
	for i in what.shots.size():
		step = was if i >= first and i <= last else 100000
		if i > last:
			break
		print("STORY shot %d begins at frame %d" % [i, n])
		while is_instance_valid(sc) and sc._i == i:
			if what.shots[i].has("asks") and sc._t > 1.0:
				await _press(what.shots[i].asks[0], 1)
			else:
				await _frame(Vector3.ZERO)
	step = was
