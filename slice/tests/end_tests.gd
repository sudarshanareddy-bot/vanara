class_name EndTests
extends RefCounted
## part=end level=<id>: the level's closing scene on its real place. It plays to its end, the title comes and the level is over.
## With "shots": a picture from the middle of every shot, to shots/end/<level>_<shot>.jpg ("late": near the end of each shot instead; only=0,6: these shots alone).


static func run(t, lv: SliceLevel) -> void:
	var a := OS.get_cmdline_user_args()
	var shots := "shots" in a
	var done := [false]
	lv.finished.connect(func(_r): done[0] = true)
	var e: Dictionary = lv.plan.d.epilogue
	t._check(not e.is_empty(), "the level has a closing scene")
	if e.is_empty():
		return
	lv.stand_at(Vector3(e.at[0], 0, e.at[1] - 4.0))
	await t._frames(20)
	lv._level_done()
	await t._frames(3)
	var s: SliceScene = lv.played
	t._check(is_instance_valid(s) and s.on, "the closing scene begins")
	DirAccess.make_dir_recursive_absolute("res://shots/end")
	var seen := -1
	var only: Array = [] # only=0,6,21: pictures of these shots alone
	for q in a:
		if q.begins_with("only="):
			only = Array(q.trim_prefix("only=").split(",")).map(func(v): return int(v))
	var n := 0
	while is_instance_valid(s) and s.on and n < 60 * 400:
		if shots and s._i != seen and s._i < s.d.shots.size() and (only.is_empty() or s._i in only) and s._t > float(s.d.shots[s._i].secs) * (0.86 if "late" in a else 0.5):
			seen = s._i
			t.get_viewport().disable_3d = false
			for i in 3:
				await t.get_tree().process_frame
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/end/%s_%02d.jpg" % [lv.plan.id, s._i], 0.85)
			t.get_viewport().disable_3d = true
		await t.get_tree().process_frame
		n += 1
	t._check(not is_instance_valid(s) or not s.on, "the scene comes to its end (%d shots, %.0f s)" % [e.shots.size(), n / 60.0])
	for i in 60 * 12:
		if done[0]:
			break
		await t.get_tree().process_frame
	t._check(done[0], "the title comes and the level is over")
	t._check(lv.hero.visible, "Angada is seen again when it is over")
