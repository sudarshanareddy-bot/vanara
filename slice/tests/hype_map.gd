extends SceneTree
## The journey over the chapter map for the hype reel: from all of India down to each chapter's place, its name
## and its god's name on the screen, the dark clouds of the south ahead. Every frame is saved.
##   godot --fixed-fps 60 --resolution 1920x1080 -s slice/tests/hype_map.gd -- [fps=60] [every=1] [out=pc] [first=5] [leg=2.5] [last=3.34] [size=1920x1080]
## Saves shots/moves/map_<out>/0000.jpg ... and prints "LEG <chapter> <first frame>".

class Stage extends Node:
	var level := Level.new()
	var notes: Node = null

	func begin_from(_place: String, _level := "") -> void:
		pass


class Level:
	var progress: Object = load("res://slice/progress.gd").new(null)


func _initialize() -> void:
	_run.call_deferred()


func _fly(map: Control, from: Rect2, to: Rect2, k: float) -> Rect2:
	var way := from.get_center().distance_to(to.get_center())
	var up := maxf(0.0, log(maxf(way * 1.15, 0.01) / maxf(from.size.x, to.size.x)))
	var e := k * k * (3.0 - 2.0 * k)
	var w := exp(lerpf(log(from.size.x), log(to.size.x), e) + up * sin(PI * e))
	var c := from.get_center().lerp(to.get_center(), e)
	var s := Vector2(w, w * map.size.y / map.size.x)
	return map._fit(Rect2(c - s * 0.5, s))


func _run() -> void:
	var o := {"fps": "60", "every": "1", "out": "pc", "first": "5", "leg": "2.5", "last": "3.34"}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	if o.has("size"):
		root.size = Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
	var fps := float(o.fps)
	var every := int(o.every)
	var to := "res://shots/moves/map_%s/" % o.out
	DirAccess.make_dir_recursive_absolute(to)
	var save: GDScript = load("res://slice/save.gd")
	save.dir = "user://shots_only/" # never the player's own journey
	save.data = {"levels": {}, "run": {}}
	var stage := Stage.new()
	root.add_child(stage)
	var menu: CanvasLayer = load("res://slice/ui/menu.gd").new()
	menu.main = stage
	root.add_child(menu)
	menu.journey(1)
	var map: Control = menu._root.get_child(1)
	map.bare.emit()
	RenderingServer.render_loop_enabled = false # only kept frames are drawn: needs --fixed-fps
	for i in 30:
		await process_frame
	# the words
	var layer := CanvasLayer.new()
	layer.layer = 90
	root.add_child(layer)
	var big := Label.new()
	var small := Label.new()
	var k: float = map.size.y / 1080.0
	var page := Control.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(page)
	for q in [[big, "res://slice/assets/fonts/Cinzel.ttf", 78, 0.66], [small, "res://slice/assets/fonts/Mukta-SemiBold.ttf", 40, 0.765]]:
		var l: Label = q[0]
		l.add_theme_font_override("font", load(q[1]))
		l.add_theme_font_size_override("font_size", int(q[2] * k))
		l.add_theme_color_override("font_color", Color(1.0, 0.86, 0.5) if l == big else Color(1.0, 0.96, 0.86))
		l.add_theme_color_override("font_outline_color", Color(0.07, 0.04, 0.02, 0.95))
		l.add_theme_constant_override("outline_size", int(14 * k))
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
		l.add_theme_constant_override("shadow_offset_y", int(4 * k))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.anchor_left = 0.0
		l.anchor_right = 1.0
		l.anchor_top = q[3]
		l.anchor_bottom = q[3]
		l.modulate.a = 0.0
		page.add_child(l)
	var all: Array = load("res://slice/chapters.gd").ALL
	var place := func(n: int) -> Rect2:
		var c: Dictionary = all[n - 1]
		var look: Array = c.get("look", c.at)
		var wide: float = c.wide * (0.5 if n <= 4 else 0.8)
		var s := Vector2(wide, wide * map.size.y / map.size.x)
		return map._fit(Rect2(map.geo(look[0], look[1]) - s * 0.5, s))
	map._still()
	for c in menu._root.get_children(): # the map alone: no tabs, no line of keys
		if c != map and c is CanvasItem:
			c.visible = false
	for n in range(1, 11): # every land is fetched once, so that none is blurred in the film
		map.cam = place.call(n)
		RenderingServer.render_loop_enabled = true
		for i in 8:
			await process_frame
			OS.delay_msec(180)
	RenderingServer.render_loop_enabled = false
	var s0 := Vector2(40.0, 40.0 * map.size.y / map.size.x)
	var from: Rect2 = map._fit(Rect2(map.geo(80.0, 21.0) - s0 * 0.5, s0))
	var was := from
	RenderingServer.render_loop_enabled = true
	for n in range(1, 11): # and the way between them, so that no land is fetched while it is filmed
		for i in 24:
			map.cam = _fly(map, was, place.call(n), i / 23.0)
			await process_frame
			OS.delay_msec(60)
		was = place.call(n)
	RenderingServer.render_loop_enabled = false
	var f := 0
	for n in range(1, 11):
		var secs := float(o.first) if n == 1 else float(o.last) if n == 10 else float(o.leg)
		var wait := 1.5 if n == 1 else 0.0 # all of India is seen first
		var move := secs - 1.0 if n > 1 else secs - wait - 0.9 # the rest of the time it rests on the place
		var goal: Rect2 = place.call(n)
		var c: Dictionary = all[n - 1]
		big.text = c.name
		var gift: String = c.get("gift", "")
		small.text = gift.substr(0, 1).to_upper() + gift.substr(1) if gift != "" else str(c.get("place", ""))
		print("LEG %d %d" % [n, f])
		map.chapter = n
		for i in int(round(secs * fps)):
			var t := i / fps
			var r := _fly(map, from, goal, clampf((t - wait) / move, 0.0, 1.0))
			if t < wait: # a slow drift nearer
				var d0 := 1.0 - 0.04 * t / wait
				r = Rect2(from.get_center() - from.size * d0 * 0.5, from.size * d0)
			t -= wait
			if t > move: # a slow drift nearer while it rests
				var d := 1.0 - 0.05 * (t - move) / (secs - move)
				r = Rect2(r.get_center() - r.size * d * 0.5, r.size * d)
			map.cam = r
			var a := clampf((t - move + 0.45) / 0.35, 0.0, 1.0) * clampf((secs - t) / 0.2, 0.0, 1.0)
			big.modulate.a = a
			small.modulate.a = a
			var draw := f % every == 0
			RenderingServer.render_loop_enabled = draw
			await process_frame
			if draw:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg("%s%04d.jpg" % [to, f], 0.93)
			f += 1
		from = goal
	print("MAP done %d" % f)
	quit()
