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
			t._check(wide < 860.0, "%s: \"%s\" is %d wide" % [id, l.say, wide])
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
	if DisplayServer.get_name() == "headless":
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
