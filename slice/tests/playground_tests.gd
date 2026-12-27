extends RefCounted
## The powers playground (level=playground part=playground): are all ten gifts there, may each
## be used at once again, does what lasts go on, and do the bands and the used things come back?

func run(t: Node, lv: SliceLevel) -> void:
	var g := lv.gifts
	var h := lv.hero
	await t._frames(3)
	t._check(g.have.size() == 10, "all ten gifts are his")
	t._check(not lv.progress.going, "the playground keeps nothing of the journey")
	Engine.time_scale = 4.0
	if "half=look" in OS.get_cmdline_user_args():
		await _look(t, lv)
	elif "half=things" in OS.get_cmdline_user_args():
		await _things(t, lv)
	else:
		await _powers(t, lv)
	Engine.time_scale = 1.0


func _powers(t: Node, lv: SliceLevel) -> void:
	var g := lv.gifts
	var h := lv.hero
	for id in SlicePlayground.ORDER:
		lv.playground.choose(SlicePlayground.ORDER.find(id))
		t._check(g.now() == id, "the number chooses " + id)
		h.mover.place(lv.ground([0, 20]) + Vector3(0, 0.2, 0))
		h.position = h.mover.pos
		await t._frames(4)
		var both := g.use(h)
		await t._frames(3)
		both = g.use(h) and both
		t._check(both, id + " answers twice in a row")
		await t._frames(10)
	g.clear()
	g.burns = 9.0
	g.at = SlicePlayground.ORDER.find("vishvakarma")
	g.use(h)
	g.at = SlicePlayground.ORDER.find("ashvins")
	g.use(h)
	var until := lv.elapsed + 32.0
	while lv.elapsed < until:
		await t._frames(5)
	t._check(g.burns > 8.0, "the weapon still burns after 30 seconds")
	t._check(is_instance_valid(g.twin) and g.twin != null, "the twin still stands after 30 seconds")
	t._check(g._made.any(func(m): return not m.ice), "the stone still stands after 30 seconds")
	lv.playground.afresh()
	await t._frames(3)
	t._check(g.burns == 0.0 and g.twin == null and g._made.is_empty(), "starting afresh puts every power out")


func _things(t: Node, lv: SliceLevel) -> void:
	var h := lv.hero
	var until := 0.0
	for camp in lv.plan.camps:
		t._check(lv._group_left(camp) == lv.plan.camps[camp].guards.size(), camp + ": the whole band is there")
	for d in lv.demons.duplicate():
		if d.group == "meadow":
			d.take_hit(9999.0, h.position, 1.0, "", 0.0)
	await t._frames(3)
	t._check(lv._group_left("meadow") == 0, "the band in the meadow is beaten")
	until = lv.elapsed + 8.0
	while lv.elapsed < until:
		await t._frames(5)
	t._check(lv._group_left("meadow") == 9, "it comes back")
	for one in [["pg_thorns", "agni"], ["pg_banners", "surya"], ["pg_pools", "varuna"], ["pg_altars", "surya"]]:
		var m: SliceMarks = lv._mission(one[0])
		m.entered = true
		for q in m.d.marks:
			var p: Vector3 = lv.ground(q)
			m.gifted(one[1], p - Vector3(0, 0, 1.5), Vector3.BACK, 4.0)
		m._finish()
		until = lv.elapsed + 8.0
		while lv.elapsed < until:
			await t._frames(5)
		var now: SliceMarks = lv._mission(one[0])
		t._check(now != m and not now.done and now.got.is_empty(), one[0] + " is whole again")
	# can he walk from land to land? the ways must not be too steep
	for s in lv.plan.trail:
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		for i in int(a.distance_to(b)) + 1:
			var p := a.move_toward(b, i)
			if lv.world.grad(p.x, p.y).length() > SliceWorld.STEEP:
				t._check(false, "the way is too steep at %.0f, %.0f" % [p.x, p.y])
				break

## With a screen: every land with a power at work in it (shots/playground).
func _look(t: Node, lv: SliceLevel) -> void:
	Engine.time_scale = 1.0
	DirAccess.make_dir_recursive_absolute("res://shots/playground")
	t.get_window().size = Vector2i(1280, 720)
	var spots := [["meadow", 0, 36, "indra"], ["forest", 38, 32, "agni"], ["beach", -38, 34, "ocean"], ["inlet", -28, 63, "varuna"], ["gorge", 38, 70, "vayu"],
		["hall", 1, 74, "surya"], ["scorched", -30, 110, "kubera"], ["cave", 0, 116, "ashvins"], ["city", 38, 116, "vishvakarma"], ["start", 0, 4, "garuda"]]
	for s in spots:
		lv.gifts.clear()
		lv.hero.mover.place(lv.ground([s[1], s[2]]) + Vector3(0, 0.2, 0))
		lv.hero.position = lv.hero.mover.pos
		lv.snap_camera()
		for i in 50:
			await t.get_tree().process_frame
		lv.gifts.at = SlicePlayground.ORDER.find(s[3])
		lv.gifts.use(lv.hero)
		await t.get_tree().create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/playground/%s.jpg" % s[0], 0.9)
		print("%s: %d frames a second" % [s[0], Engine.get_frames_per_second()])
	t._check(true, "pictures taken")

