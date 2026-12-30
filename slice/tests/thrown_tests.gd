class_name ThrownTests
extends RefCounted
## part=thrown level=<id>: somebody careless plays: runs along the way on foot, strays off it, stops, jumps about. He may
## never be moved to another place unless he fell or died. Reddy, 30 December: thrown back every five seconds.

const FAR := 1.0 ## metres in one frame; his quickest dash makes 0.35


static func run(t, lv: SliceLevel) -> void:
	var h := lv.hero
	h.max_hp = 99999.0
	h.hp = 99999.0
	seed(7)
	for d in lv.demons: # here only the land and its rules are tried
		d.visible = false
	lv.demons.clear()
	if "shot" in OS.get_cmdline_user_args():
		RenderingServer.render_loop_enabled = false # needs --fixed-fps 60
	var way: Array = lv.plan.d.get("trail", [])
	var at := 0
	var thrown: Array = []
	var was := h.position
	var began := h.position
	var most := 0.0
	var keys := ["s_left", "s_right", "s_up", "s_down"]
	var turn := 0.0
	var stood := h.position.y ## who falls into a pit may be set back to its edge
	for i in 60 * 60:
		if i % 6 == 0:
			for a in keys:
				Input.action_release(a)
			Input.action_release("s_jump")
			if not lv.story.talk.is_empty():
				Input.action_press("s_interact")
			else:
				while at < way.size() and Vector2(way[at][0], way[at][1]).distance_to(Vector2(h.position.x, h.position.z)) < 4.0:
					at += 1
				var goal: Vector3 = lv.ground(way[at]) if at < way.size() else lv.plan.start
				var next: PackedVector3Array = lv.world.way(h.position, goal)
				for q in next:
					goal = q
					if Vector2(q.x - h.position.x, q.z - h.position.z).length() > 1.0:
						break
				if i % 180 == 0:
					turn = randf_range(-1.6, 1.6) if randf() < 0.35 else 0.0
				var dir: Vector3 = ((goal - h.position) * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, turn)
				if i % 600 < 540: # now and then he stands and looks about
					var r := dir.dot(lv.views.right())
					var u := dir.dot(lv.views.ahead())
					Input.action_press("s_right" if r > 0.0 else "s_left", absf(r))
					Input.action_press("s_up" if u > 0.0 else "s_down", absf(u))
				if randf() < 0.05:
					Input.action_press("s_jump")
		await t._frames(1)
		Input.action_release("s_interact")
		var step := Vector2(h.position.x - was.x, h.position.z - was.z).length()
		if h.mover.grounded() and step < FAR:
			stood = h.position.y
		if step > FAR and was.y > stood - 3.0 and not h.dead and not lv.in_scene() and lv.story.talk.is_empty():
			thrown.append("%.0f s: %.1f m, from %s to %s" % [i / 60.0, step, was.round(), h.position.round()])
		if "shot" in OS.get_cmdline_user_args() and h.stone_pace < 0.82 and i % 30 == 0 and h.mover.state == "ground": # what the curse looks like
			RenderingServer.render_loop_enabled = true
			for k in 4:
				await RenderingServer.frame_post_draw
			lv.get_viewport().get_texture().get_image().save_jpg("/tmp/stone.jpg", 0.92)
			return
		was = h.position
		most = maxf(most, h.position.distance_to(began))
	for a in keys + ["s_jump"]:
		Input.action_release(a)
	for q in thrown.slice(0, 6):
		print("    thrown at ", q)
	t._check(thrown.is_empty(), "nobody and nothing puts him somewhere else (%d times in 60 s)" % thrown.size())
	t._check(most > 25.0, "in a minute he gets on (%.0f m from where he began)" % most)
