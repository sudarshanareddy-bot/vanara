extends Node
## Plays the bridge level of Vanara Blocky Test by itself, through the real buttons, and films it
## with the camera of the game: past the people on the shore, then the fight out of the sea.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --blocky --slice-blockyfilm part=people|fight [secs=6] [every=1] [level=…]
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
	main.films = false
	main._begin()
	main.hud.fade.color.a = 0.0
	main.hud.visible = false
	lv = main.level
	var h := lv.hero
	var path := [Vector3(0.6, 0, 1.2), Vector3(1.0, 0, 9.0)]
	if opt.part == "fight":
		lv.story.said.append("leaf")
		for m in lv.missions:
			if m.d.id in ["t_leaf", "pier1"]:
				m.done = true
		lv.stand_at(Vector3(1.5, 0, 29.0))
		path = [Vector3(3, 0, 38)]
	else:
		lv.stand_at(Vector3(1.5, 0, -9.0))
	var dir := "res://shots/blocky/" + str(opt.part)
	DirAccess.make_dir_recursive_absolute(dir)
	for i in 30: # everyone comes in, and the camera settles
		await get_tree().process_frame
	var cost := []
	var last := {}
	var worst := {}
	var n := 0
	for i in int(float(opt.secs) * 24.0):
		lv.using_pad = true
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
