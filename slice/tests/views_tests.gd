extends "res://slice/tests/pieces_tests.gd"
## Level builder 4 (part=views): the three kinds of camera area, placed in the builder and played with the keys:
## what up and right mean in each, that he stays in the picture, that the mouse aims there, and wings in 2D.


func _lay_all() -> void:
	ed.d.start = [0, 0]
	ed.d.plants = [{"mix": "clear", "all": true, "wide": 5.0, "thick": 100.0, "seed": 1, "way": [[0, 40]]}]
	ed.d.groves = [{"trees": [["k_mango", 0.0]]}]
	for q in [["above", 0, 18, 90.0], ["behind", 0, 40, 0.0], ["side", 0, 62, 0.0]]:
		var v := _new("view:" + q[0], q[1], q[2])
		v.item.yaw = q[3]
	_new("piece:block", -6, 18)
	_new("piece:mirror", 4, 18)
	_new("piece:block", 5, 62)
	_new("foe:warrior", 0, 48)
	ed.done("")
	ed.generate()
	await t._frames(3)
	var bad := ed.check().filter(func(q): return q.bad)
	t._check(bad.is_empty(), "nothing is wrong with the level: %s" % str(bad.map(func(q): return q.says)))


func _walk(key: String, secs := 0.6) -> Vector3:
	var from := lv.hero.position
	Input.action_press(key)
	await _secs(secs)
	Input.action_release(key)
	await t._frames(6)
	return (lv.hero.position - from) * Vector3(1, 0, 1)


func _on_screen() -> Vector2:
	var size := lv.get_viewport().get_visible_rect().size
	return lv.cam.unproject_position(lv.hero.global_position + Vector3(0, 1, 0)) / size


func _play() -> void:
	await main._begin()
	lv.hero.max_hp = 9999.0
	lv.hero.hp = 9999.0
	for d in lv.demons:
		d.process_mode = Node.PROCESS_MODE_DISABLED
	for look in ["above", "behind", "side"]:
		var v: Dictionary = lv.views.list.filter(func(q): return q.look == look)[0]
		await _to(v.at[0], v.at[1])
		await _secs(2.6)
		t._check(is_same(lv.views.now, v), look + ": the area holds the picture")
		var up := await _walk("s_up", 0.4)
		if look == "side":
			t._check(up.length() < 0.7, "side: up does not lead off the line: %s" % up)
		else:
			t._check(up.length() > 1.0 and up.normalized().dot(SliceViews.ahead_of(v)) > 0.95, "%s: up on the keys is up on the screen: %s" % [look, up])
		var right := await _walk("s_right")
		t._check(right.length() > 1.0 and right.normalized().dot(SliceViews.right_of(v)) > 0.95, "%s: right is right: %s" % [look, right])
		var at := _on_screen()
		t._check(at.x > 0.08 and at.x < 0.92 and at.y > 0.08 and at.y < 0.95 and not lv.cam.is_position_behind(lv.hero.global_position), "%s: he is in the picture: %s" % [look, at])
		t._check(lv.cam.global_position.y > lv.height_at(lv.cam.global_position.x, lv.cam.global_position.z) + 1.0, look + ": the camera is not in the earth")
		await _see("view_" + look)
		if look == "above": # at its upper edge he is still seen whole
			var edge := SliceViews.ahead_of(v) * (float(v.half[1]) + 0.8)
			await _to(v.at[0] + edge.x, v.at[1] + edge.z)
			await _secs(0.5)
			var size := lv.get_viewport().get_visible_rect().size
			var head := lv.cam.unproject_position(lv.hero.global_position + Vector3(0, 2.0, 0)) / size
			t._check(is_same(lv.views.now, v) and head.y > 0.02, "above: at the edge of the area he is seen whole: %s" % head)
		if look == "side":
			t._check(lv.views.air < 0.7, "side: the haze is thinned for the far camera: %.2f" % lv.views.air)
	# wings between the sides of a 2D picture
	var side: Dictionary = lv.views.list.filter(func(q): return q.look == "side")[0]
	lv.gifts.at = lv.gifts.have.find("garuda")
	await _tap("s_gift")
	await _secs(0.4)
	Input.action_press("s_jump")
	var gone := await _walk("s_left", 1.2)
	Input.action_release("s_jump")
	t._check(lv.hero.position.y > lv.height_at(lv.hero.position.x, lv.hero.position.z) + 1.0, "he flies in 2D: %.1f m up" % (lv.hero.position.y - lv.height_at(lv.hero.position.x, lv.hero.position.z)))
	t._check(absf((lv.hero.position - Vector3(side.at[0], 0, side.at[1])).dot(SliceViews.ahead_of(side))) < 0.8, "and stays on the line: %s" % gone)
	await _see("view_wings")


func _tap(a: String) -> void:
	Input.action_press(a)
	await t._frames(2)
	Input.action_release(a)
	await t._frames(3)
