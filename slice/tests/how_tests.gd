class_name HowTests
extends RefCounted
## part=how level=<id>: the lists of slice/how.json for this level. Every sum in them can be worked out, every step exists,
## every line fits beside the picture and no part is longer than six lines.
## "pic=<step>:<line>,..." (without --headless): a picture of the screen with that line lit, shots/how/<level>_<step>_<line>.jpg.


static func run(t, lv: SliceLevel) -> void:
	RenderingServer.render_loop_enabled = false # needs --fixed-fps; drawn only just before a picture
	await t._frames(30)
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://slice/how.json"))
	var mine: Dictionary = all.get(lv.plan.d.id, {})
	for id in mine:
		var m: SliceTask = lv._mission(id)
		t._check(m != null, "the step %s is there" % id)
		if m == null:
			continue
		var parts := {}
		for l: Dictionary in mine[id]:
			if not l.has("if"):
				parts[l.get("part", 0)] = parts.get(l.get("part", 0), 0) + 1
			var wide := SliceUi.line_width(l.say, lv.hud.font_body, 23)
			t._check(wide < 1100.0, "%s: \"%s\" is %d wide" % [id, l.say, wide])
			for k in ["is", "if"]:
				if l.has(k):
					t._check(m.asked(l[k]) is bool, "%s: %s = %s" % [id, l[k], m.asked(l[k])])
			if l.has("when"):
				lv.story.holds(l.when)
			if l.has("spot"):
				var p: Variant = m.asked(l.spot[0]) if l.spot[0] is String else m._at(l.spot[0])
				t._check(p is Vector3 and p != Vector3.INF, "%s: the ring stands at %s" % [id, p])
			if l.has("ask") and l.ask.size() > 3:
				t._check(m.asked(l.ask[3]) is bool, "%s: %s" % [id, l.ask[3]])
		t._check(parts.values().max() <= 6, "%s: no more than six lines at a time (%s)" % [id, parts.values()])
	for id in mine:
		for l: Dictionary in mine[id]:
			var rows := SliceHud.rows_of(l.say, lv.hud.font_body, 23, SliceHud.GOALS)
			t._check(rows.size() <= 4 and Array(rows).all(func(r): return SliceUi.line_width(r, lv.hud.font_body, 23) <= SliceHud.GOALS), "%s: \"%s\" stands in %d rows" % [id, l.say, rows.size()])
	if DisplayServer.get_name() == "headless":
		await _only_his_own(t, lv)
		_clear_of_him(t, lv)
		return
	DirAccess.make_dir_recursive_absolute("res://shots/how")
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("pic="):
			continue
		for q in a.substr(4).split(","):
			var m: SliceTask = lv._mission(q.get_slice(":", 0))
			var n := int(q.get_slice(":", 1))
			for o in lv.missions: # all before it are done
				if o == m:
					break
				if o.d.main and not o.done:
					o.done = true
			var e: Array = m.d.entry
			lv.stand_at(lv.ground([e[0], e[1]]))
			lv.demons.map(func(x): if is_instance_valid(x): x.queue_free())
			lv.demons.clear()
			await t._frames(420) # until the title of the level is gone
			m._how = n
			await t._frames(20)
			RenderingServer.render_loop_enabled = true
			await t._frames(5)
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/how/%s_%s_%d.jpg" % [lv.plan.d.id, m.id, n], 0.9)
			RenderingServer.render_loop_enabled = false


## Under a goal stands only what its own step says, never the goal of another one that waits somewhere else.
static func _only_his_own(t, lv: SliceLevel) -> void:
	var wrong := {}
	for m in lv.missions:
		if not m.d.main or m is SliceSceneStep or m is SliceTalkStep or m.done:
			continue
		for o in lv.missions: # all before it are done
			if o == m:
				break
			o.done = true
		lv.stand_at(lv.ground([m.d.entry[0], m.d.entry[1]]))
		for i in 12:
			await t._frames(1)
			for q in lv.objectives.list:
				for o in lv.missions:
					if "done:" + o.id != q.id and o.d.goal != "" and o.d.goal != q.goal and o.d.goal in q.state:
						wrong["%s says %s" % [q.goal, q.state]] = true
	t._check(wrong.is_empty(), "under each goal only its own words (%s)" % [wrong.keys()])


## The goals give way when he stands where they would be, and come back.
static func _clear_of_him(t, lv: SliceLevel) -> void:
	var hud := lv.hud
	var was := lv.cam.global_transform
	var list := lv.objectives.list
	lv.objectives.list = []
	var p := lv.hero.global_position + Vector3(0, 1, 0)
	for side in [1.0, -1.0, 0.0]: # he is at the right, at the left, in the middle
		lv.cam.global_position = p + Vector3(0, 0, 12)
		lv.cam.look_at(p)
		var wide: float = hud._on_screen(p + Vector3.RIGHT).x - hud._on_screen(p).x
		var goal: Vector2 = Vector2(0.5 + 0.38 * side, 0.36) * hud.board.size
		lv.cam.global_position -= Vector3(goal.x - hud._on_screen(p).x, goal.y - hud._on_screen(p).y, 0) / wide
		for i in 200:
			hud._seat_goals(1.0 / 60.0)
		t._check(hud._goal_left == (side > 0.0) and hud._goal_k >= 1.0, "he is at %s: the goals stand at the %s" % [hud._on_screen(p).round(), "left" if hud._goal_left else "right"])
	lv.cam.global_transform = was
	lv.objectives.list = list
