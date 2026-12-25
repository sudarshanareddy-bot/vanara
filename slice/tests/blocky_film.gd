extends Node
## Plays the level of Vanara Blocky Test by itself, through the real buttons, and films it
## with the camera of the game: past the kings and the pond, or the fight with the raiders.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --blocky --slice-blockyfilm part=people|fight|talk|crowns [side [who=hanuman]] [secs=6] [every=1] [level=…]
## `measure` (with --headless too): no pictures; says how much every figure bobs and sinks.

var main: Node
var lv: SliceLevel


func _ready() -> void:
	var opt := {"part": "people", "secs": "6", "every": "1", "wide": "1280"}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			opt[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var measure := "measure" in OS.get_cmdline_user_args()
	get_window().size = Vector2i(int(opt.wide), int(opt.wide) * 9 / 16)
	main = get_parent()
	if opt.part == "menu": # as a player does it: the first page, then its first leaf
		main.show_title()
		for i in 40:
			await get_tree().process_frame
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute("res://shots/blocky")
			get_viewport().get_texture().get_image().save_jpg("res://shots/blocky/menu.jpg", 0.93)
		main.menu._first.pressed.emit()
		for i in 90:
			await get_tree().process_frame
		print("film done menu: ", main.level.plan.id, " ", main.level.mode, " films ", main.film.playing(), " goal: ", main.level.missions.filter(func(m): return not m.done)[0].d.goal)
		return get_tree().quit()
	main.films = false
	await main._begin()
	main.hud.fade.color.a = 0.0
	main.hud.visible = false
	lv = main.level
	var h := lv.hero
	var path := [Vector3(-1.5, 0, 0.5), Vector3(-6.0, 0, 7.0), Vector3(-9.0, 0, 24.0), Vector3(-18, 0, 40)]
	if opt.part == "fight":
		lv.story.said.append_array(["ring", "jam"])
		for m in lv.missions:
			if m.d.id in ["t_ring", "race", "t_jam"]:
				m.done = true
		lv.stand_at(Vector3(-6, 0, 22))
		path = [Vector3(0, 0, 32)]
	else:
		lv.stand_at(Vector3(1.5, 0, -7.0))
	var dir := "res://shots/blocky/" + str(opt.get("dir", opt.part))
	DirAccess.make_dir_recursive_absolute(dir)
	for i in (90 if opt.part == "fight" else 30): # everyone comes in, and the camera settles
		await get_tree().process_frame
	var cost := []
	var last := {}
	var worst := {}
	var n := 0
	if opt.part == "crowns": # stands behind and under great trees, then climbs one: can he always be seen?
		await _crowns(dir)
		return get_tree().quit()
	var own: Camera3D = null
	if "side" in OS.get_cmdline_user_args(): # from close by and low, to judge feet, hands and weapons
		own = Camera3D.new()
		own.fov = 38.0
		add_child(own)
		own.make_current()
	if opt.part == "talk":
		lv.stand_at(Vector3(0.55, 0, 3.0) if "close" in OS.get_cmdline_user_args() else Vector3(-0.2, 0, 1.6))
	for i in int(float(opt.secs) * 24.0):
		if own:
			var on: Node3D = h
			if opt.has("who"): # someone of the band
				var a: Node3D = lv.allies.one(opt.who)
				on = a if a else h
			own.look_at_from_position(on.global_position + Vector3(-3.6, 1.5, 3.6), on.global_position + Vector3(0, 0.95, 0))
		lv.using_pad = true
		if opt.part == "talk":
			var ev := InputEventAction.new()
			ev.action = "s_interact"
			ev.pressed = i % 14 == 6
			if i % 14 in [6, 7]:
				Input.parse_input_event(ev)
			await RenderingServer.frame_post_draw
			if i % int(opt.every) == 0:
				get_viewport().get_texture().get_image().save_jpg("%s/%04d.jpg" % [dir, n], 0.93)
				n += 1
			continue
		var goal: Vector3 = path[0]
		var near := 1e9
		if opt.part == "fight":
			for d in lv.demons:
				if is_instance_valid(d) and not d.dead and d.visible and d.position.distance_to(h.position) < near:
					near = d.position.distance_to(h.position)
					goal = d.position
		var to := (goal - h.position) * Vector3(1, 0, 1)
		if to.length() < 1.2 and near > 1e8:
			if path.size() > 1:
				path.pop_front()
			else:
				to = Vector3.ZERO
		_steer(Vector3.ZERO if to.length() < 1.5 and near < 1e8 else to.normalized() * (0.75 if opt.part == "people" else 1.0))
		_hold("s_attack", near < 2.5 and i % 9 < 4)
		if near > 4.0 and near < 6.0 and i % 40 < 3:
			_hold("s_dodge", InputMap.has_action("s_dodge"))
		elif InputMap.has_action("s_dodge"):
			Input.action_release("s_dodge")
		var t0 := Time.get_ticks_usec()
		if measure:
			await get_tree().process_frame
			cost.append(Time.get_ticks_usec() - t0)
			_steady(last, worst)
			continue
		await RenderingServer.frame_post_draw
		if i % int(opt.every) == 0:
			get_viewport().get_texture().get_image().save_jpg("%s/%04d.jpg" % [dir, n], 0.93)
			n += 1
		if i == 20:
			print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	print("film done hp ", h.hp, " kills ", h.kills, " at ", h.position)
	if measure:
		cost.sort()
		print("ms a frame, middle ", cost[cost.size() / 2] / 1000.0, " worst tenth ", cost[cost.size() * 9 / 10] / 1000.0)
		for k in worst:
			print(k, " ", worst[k])
	get_tree().quit()


## Lowest toe against the ground, and how far the hips jump from one frame to the next beyond their own flow (cm).
func _steady(last: Dictionary, worst: Dictionary) -> void:
	for s: Skeleton3D in lv.find_children("*", "Skeleton3D", true, false):
		var hip := s.find_bone("DEF-hips")
		var l := s.find_bone("DEF-toe.L")
		var r := s.find_bone("DEF-toe.R")
		if hip < 0 or l < 0 or not s.is_visible_in_tree():
			continue
		var who: Node = s
		while who.get_parent() != lv and not who is SliceActor:
			who = who.get_parent()
			if who == null:
				break
		if who == null:
			continue
		var g := s.global_transform
		var y := (g * s.get_bone_global_pose(hip).origin).y
		var toe := INF
		for b in [l, r]:
			var p: Vector3 = g * s.get_bone_global_pose(b).origin
			toe = minf(toe, p.y - lv.world.floor_at(p + Vector3(0, 0.5, 0), 0.0, false).y)
		var k: String = "%s_%d" % [who.get_meta("who", who.get("look") if who is SliceVanara else who.get_class()), who.get_index()]
		var o: Array = last.get(k, [])
		var w: Dictionary = worst.get_or_add(k, {"jump": 0.0, "low": 99.0, "high": -99.0})
		if o.size() == 2:
			w.jump = maxf(w.jump, snappedf(absf(y - 2.0 * o[1] + o[0]) * 100.0, 0.1))
		w.low = minf(w.low, snappedf(toe * 100.0, 0.1))
		w.high = maxf(w.high, snappedf(toe * 100.0, 0.1))
		last[k] = [o[-1], y] if o.size() else [y]


func _hold(a: String, on: bool) -> void:
	if on:
		Input.action_press(a)
	else:
		Input.action_release(a)


func _steer(d: Vector3) -> void:
	var r := d.dot(Vector3(-1, 0, 1).normalized())
	var f := d.dot(Vector3(1, 0, 1).normalized())
	for p in [["s_right", r], ["s_left", -r], ["s_up", f], ["s_down", -f]]:
		if p[1] > 0.05:
			Input.action_press(p[0], minf(p[1], 1.0))
		else:
			Input.action_release(p[0])


func _crowns(dir: String) -> void:
	var h := lv.hero
	var tops: Array = lv._tree_spots.map(func(t): return Vector3(t.x, 0, t.y))
	tops.sort_custom(func(a, b): return a.distance_to(h.position) < b.distance_to(h.position))
	var used := []
	var n := 0
	for t: Vector3 in tops:
		if used.size() >= 4 or used.any(func(u): return u.distance_to(t) < 9.0):
			continue
		used.append(t)
		for off in [Vector3(2.2, 0, 2.2), Vector3(5.5, 0, 5.5)]:
			lv.stand_at(Vector3(t.x, 0, t.z) + off)
			for i in 26:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("%s/%04d.jpg" % [dir, n], 0.93)
			n += 1
	print("film done crowns ", used)
