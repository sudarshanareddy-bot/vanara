extends "res://slice/tests/walk_tests.gd"
## The first parry (ui/parry_lesson.gd) in a new game, with real keys: part=own file=parry_lesson_tests level=rw_fire_grove
## who=kb|pad (answers the large button 0.35 s later) | never (does not press at all) | strikes (only ever strikes)   timing=1 to 10   [pic]


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	var pic := "pic" in OS.get_cmdline_user_args() # one picture of the signs at the large button, shots/first_parry.png (the land stays black)
	var stills := "stills" in OS.get_cmdline_user_args() # two whole pictures of the slowed moment, shots/first_parry_1.jpg and _2.jpg (use who=never)
	RenderingServer.render_loop_enabled = not pic and not stills # only the picture is drawn; needs --fixed-fps
	if stills: # as in look_shots.gd: a cloud computer draws a picture in seconds, not minutes
		lv.apply_quality(1)
		t.get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		lv.env.volumetric_fog_enabled = false
		t.get_tree().root.disable_3d = true
		RenderingServer.directional_shadow_atlas_set_size(1024, true)
	var who := "kb"
	var timing := 5
	for a in OS.get_cmdline_user_args():
		if a.begins_with("who="):
			who = a.substr(4)
		if a.begins_with("timing="):
			timing = int(a.substr(7))
	SliceCoach.learned.clear()
	SliceDifficulty.level = 1
	SliceDifficulty.timing = timing
	var full := h.max_hp
	h.max_hp = 99999.0
	h.hp = 99999.0
	for m in lv.missions: # the boy in the tree and Chapala, as a player goes through them
		if m.id == "lane_post":
			break
		if stills:
			m._finish()
			await t._frames(20)
		else:
			await _do(m)
		if stills and lv.in_scene():
			lv.played.stop()
		print("      ", m.id, " ", m.done)
	var m: SliceTask = lv.missions.filter(func(q): return q.id == "lane_post")[0]
	t._check(not SliceCoach.learned.has("parry"), "nobody has parried before the first fight")
	h.max_hp = full
	h.hp = full
	SliceKeys.pad = who == "pad"
	for i in 900: # on foot, up to them until they see him; without _go: that robot fells everybody on its way
		if lv.hud.coach.first_parry.on:
			break
		var near: SliceDemon = m.foes().filter(func(q): return is_instance_valid(q) and not q.dead)[0]
		_steer(near.position)
		await t._frames(1)
	_stop()
	var c: SliceCoach = lv.hud.coach
	var p := c.first_parry
	var code := SliceKeys.bound("s_parry", who == "pad")
	var asked := -1.0
	var asks := 0
	var least := h.hp
	var others := 0
	var on_t := 0.0
	var leaf := ""
	var named := ""
	var lead := 0.0
	var clock := 0.0
	for i in 60 * 120:
		await t._frames(1)
		var real := 1.0 / 60.0 # a picture lasts as long when time is slowed
		clock += real
		least = minf(least, h.hp)
		if p.on:
			on_t += real
			if c.shown == "parry":
				leaf = c._line
			for d in lv.demons:
				if is_instance_valid(d) and d != p.teacher and d.state == "strike":
					others += 1
		if lv.guide.asks():
			lead += real
			if asked < 0.0:
				asked = clock
				asks += 1
				named = SliceKeys.words("s_parry", SliceKeys.pad)
				print("      asked %d at %.1f s, leaf '%s', button %s, hp %.0f, foes %d" % [asks, clock, leaf, named, h.hp, m.foes().filter(func(q): return is_instance_valid(q) and not q.dead).size()])
			elif not who in ["never", "strikes"] and clock - asked > 0.35:
				for down in [true, false]:
					var ev := SliceKeys.to_event(code)
					ev.pressed = down
					Input.parse_input_event(ev)
					await t._frames(3)
		else:
			asked = -1.0
		if pic and asks == 1 and lead > 0.15:
			RenderingServer.render_loop_enabled = true
			for k in 4:
				await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute("res://shots")
			t.get_viewport().get_texture().get_image().save_png("res://shots/first_parry.png")
			return
		if stills and asks == 1 and lead > 0.05:
			t.get_tree().root.disable_3d = false
			RenderingServer.render_loop_enabled = true
			print("      drawing from %.0f s" % (Time.get_ticks_msec() * 0.001))
			for k in 26:
				await RenderingServer.frame_post_draw
				if k in [11, 25]:
					DirAccess.make_dir_recursive_absolute("res://shots")
					t.get_viewport().get_texture().get_image().save_jpg("res://shots/first_parry_%d.jpg" % (1 if k == 11 else 2), 0.92)
					print("      picture %d at %.0f s" % [k, Time.get_ticks_msec() * 0.001])
			return
		if who == "strikes" and i % 14 < 2:
			Input.action_press("s_attack") if i % 14 == 0 else Input.action_release("s_attack")
		if m.done:
			break
		if SliceCoach.learned.has("parry") or p.over or h.dead:
			break
	t._check(leaf != "" and asks > 0, "the leaf and the large button are shown (%s, %d times)" % [leaf, asks])
	t._check(others <= 1, "he strikes alone (%d frames of others' blows)" % others)
	if who == "strikes":
		t._check(asks >= 1 and p.over, "whoever only strikes is shown it, and gets on too (%d asked, %.0f s, done %s, over %s, hp %.0f)" % [asks, clock, m.done, p.over, h.hp])
	elif who == "never":
		t._check(p.over and p.tries == SliceParryLesson.TRIES and not h.dead, "after %d blows it lets go, and he lives (%.0f of %.0f left)" % [p.tries, least, full])
		t._check(lead / asks > 0.8, "there were %.2f s to press each time" % (lead / asks))
	else:
		t._check(named == ("LB" if who == "pad" else "Z"), "the button is his own (%s)" % named)
		t._check(h.parry.count == 1 and asks == 1, "the first answer to the flash is a parry (%d of %d)" % [h.parry.count, asks])
		for i in 40:
			await t._frames(1)
		t._check(c._good > 0.0 or c.shown != "parry", "the leaf is ticked off")
	for i in 90:
		await t._frames(1)
	t._check(is_equal_approx(Engine.time_scale, 1.0) and not p.on and not lv.guide.asks(), "and the lesson is gone")
	t._check(lv.demons.all(func(d): return not is_instance_valid(d) or d.slower == 0.0), "nobody is slow any more")
	SliceDifficulty.level = 1
