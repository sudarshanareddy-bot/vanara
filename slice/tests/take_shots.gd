extends Node
## Short looks at a level from the real play camera: walk or stand somewhere, use the power, save a picture. Between two
## pictures nothing is drawn, so it is quick without a graphics card.
##   xvfb-run -a godot --rendering-driver vulkan --fixed-fps 30 -- --slice-take level=<id> "do=at 0,17; strike 0,14; shot; turn b w; wait 3; low 45; shot" size=960x540
## Words: at x,z | border <n> (where the land beside trail piece n closes) | up x,z (on the roof there) | boss | walk x,z | wait secs | swing <n> [yaw] | begin <step> | state | count | strike x,z | catch | turn <extra> <wheel> | done <step id> | sky <hour>/<weather>
##        | scene <step> [first shot] [last shot] | plays <step> [every | 2,5,] | recall <extra> <part,part> | asis
##        | grow <god> <step> | bag <what> <n> | news <card> | usual | low <yaw> [back up] | eye x,y,z tx,ty,tz [fov] | bare | shot [name] | film <secs>   Saved in shots/take.

var lv: SliceLevel
var h: SliceHero
var own := Camera3D.new()
var cam := ""
var n := 0
var into := "take" ## folder under shots (dir=): two runs at once need two


func _ready() -> void:
	var o := {"do": "shot", "size": "960x540", "dir": "take"}
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	DirAccess.make_dir_recursive_absolute("res://shots/" + o.dir)
	into = o.dir
	get_window().size = Vector2i(int(o.size.get_slice("x", 0)), int(o.size.get_slice("x", 1)))
	RenderingServer.render_loop_enabled = false # needs --fixed-fps
	var main := get_parent()
	main._begin()
	main.film.process_mode = Node.PROCESS_MODE_DISABLED
	lv = main.level
	h = lv.hero
	own.fov = 45.0
	own.far = 900.0
	add_child(own)
	lv.apply_quality(1)
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	lv.env.volumetric_fog_enabled = false
	get_tree().root.disable_3d = true
	print("TAKE begins at %.1f s" % (Time.get_ticks_msec() / 1000.0))
	await _wait(0.5)
	for line in o.do.split(";"):
		var w: PackedStringArray = line.strip_edges().split(" ", false)
		if w.is_empty():
			continue
		await _one(w)
	print("TAKE done %d" % n)
	get_tree().quit()


func _xz(s: String) -> Vector2:
	return Vector2(float(s.get_slice(",", 0)), float(s.get_slice(",", 1)))


func _one(w: PackedStringArray) -> void:
	var g := lv.gifts as SlicePowers
	match w[0]:
		"at":
			if is_instance_valid(lv.played): # a scene that began with the level
				lv.played.stop()
			var p := _xz(w[1])
			lv.stand_at(lv.ground([p.x, p.y]))
			lv.snap_camera()
			await _wait(1.2)
		"border": # border <n>: where the land beside the n-th piece of the trail closes, to the upper left of it
			if is_instance_valid(lv.played):
				lv.played.stop()
			var t: Array = lv.plan.d.trail[int(w[1])]
			var q := Vector2((t[0] + t[2]) / 2.0, (t[1] + t[3]) / 2.0)
			while lv.world.country.way.past(q.x, q.y) < -1.0:
				q.x += 1.0
			lv.stand_at(lv.ground([q.x, q.y]))
			lv.snap_camera()
			await _wait(1.2)
		"up": # on top of what stands there: a roof, a wall
			var p := _xz(w[1])
			h.mover.place(Vector3(p.x, float(lv.world.floor_at(Vector3(p.x, 60.0, p.y), 0.0, false).y) + 0.05, p.y))
			lv.snap_camera()
			await _wait(1.0)
		"boss": # the level's boss comes now, and nothing hurts Angada
			lv.arena.told["intro"] = true
			lv.stage = "roam"
			lv._start_boss()
			h.max_hp = 99999.0
			h.hp = 99999.0
			await _wait(0.5)
		"walk":
			var p := _xz(w[1])
			for i in 900:
				var off := Vector3(p.x - h.position.x, 0, p.y - h.position.z)
				if off.length() < 0.5:
					break
				var a := off.normalized()
				for q in [["s_right", a.dot(lv.views.right())], ["s_left", -a.dot(lv.views.right())], ["s_up", a.dot(lv.views.ahead())], ["s_down", -a.dot(lv.views.ahead())]]:
					if q[1] > 0.05:
						Input.action_press(q[0], q[1])
					else:
						Input.action_release(q[0])
				await get_tree().process_frame
			for q in ["s_right", "s_left", "s_up", "s_down"]:
				Input.action_release(q)
		"swing": # swing <n>: so many real blows, and how many of the crowd fell
			for i in int(w[1]):
				if w.size() > 2:
					h.facing = deg_to_rad(float(w[2]))
				Input.action_press("s_attack")
				await _wait(0.1)
				Input.action_release("s_attack")
				await _wait(0.35)
			for x in lv.extras:
				if x is SliceHost:
					print("TAKE crowd felled %d" % x.felled)
		"begin": # begin <step>: a "defend" starts
			lv._mission(w[1]).begin()
		"count": # how much the card draws in this picture, and how long the army takes to be worked out
			RenderingServer.force_draw()
			RenderingServer.force_draw()
			print("TAKE count: %.2f million triangles, %d drawings" % [Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
		"state": # which steps are done, and whether he can move
			print("TAKE state: open %s, he can move %s" % [lv.missions.filter(func(m): return not m.done).map(func(m): return m.id), h.input_enabled])
		"wait":
			await _wait(float(w[1]))
		"strike", "catch":
			g.wait.clear()
			var p := _xz(w[1]) if w.size() > 1 else Vector2(h.position.x, h.position.z)
			g.aim.fixed = g.aim.on_top(Vector3(p.x, h.position.y, p.y))
			g.use(h)
			g.aim.fixed = Vector3.INF
			await _wait(0.07)
		"aim":
			var p := _xz(w[1])
			g.aim.fixed = g.aim.on_top(Vector3(p.x, h.position.y, p.y))
			g.choose_aim()
			await _wait(0.4)
		"turn":
			for x in lv.extras:
				if x.id == w[1]:
					x.turn(w[2])
		"done":
			for m in lv.missions:
				if m.id == w[1]:
					if m is SliceSceneStep: # stops it, if it has begun
						m.reset()
					m._finish()
			await _wait(0.3)
		"bag": # bag <what> <how many>: as if he had just picked it up
			lv.bag.take(w[1], int(w[2]))
		"news": # a new story to read waits
			lv.story._news.append(w[1])
		"grow":
			g.grow(w[1], int(w[2]))
		"sky":
			lv.weather.hold = [w[1].get_slice("/", 0), w[1].get_slice("/", 1), 0.1]
			await _wait(1.0)
		"recall": # recall <extra> <part,part>: an extra as it is once these parts of it are done
			for x in lv.extras:
				if x.id == w[1]:
					var parts := {}
					for q in w[2].split(","):
						parts[q] = true
					x.recall({"done": parts})
			await _wait(0.5)
		"asis": # whatever camera the game shows
			cam = "scene"
		"usual":
			cam = ""
		"low":
			cam = "low"
			var yaw := deg_to_rad(float(w[1]))
			var to := Vector3(sin(yaw), 0, cos(yaw))
			var back := float(w[2]) if w.size() > 2 else 7.0
			var up := float(w[3]) if w.size() > 3 else 3.2
			own.look_at_from_position(h.position - to * back + Vector3(0, up, 0), h.position + to * 8.0 + Vector3(0, 2.0, 0))
		"bare": # nothing written on the picture
			lv.hud.visible = false
		"eye": # eye x,y,z tx,ty,tz [fov]: from there to there, heights over the land
			cam = "low"
			var a := w[1].split_floats(",")
			var b := w[2].split_floats(",")
			own.fov = float(w[3]) if w.size() > 3 else 50.0
			own.look_at_from_position(Vector3(a[0], lv.height_at(a[0], a[2]) + a[1], a[2]), Vector3(b[0], lv.height_at(b[0], b[2]) + b[1], b[2]))
		"plays": # plays <step> [every | 2,5,7,]: pictures of the scene of a step (all its scene files), or of the epilogue; what comes after it is not done yet
			var base: Dictionary = lv.plan.d.epilogue.duplicate(true) if w[1] == "epilogue" else lv._mission(w[1]).d.duplicate(true)
			for m in lv.missions: # stop a scene that began with the level, before anything counts as done
				if m is SliceSceneStep and not m.done:
					m.reset()
					m.entered = true
			lv.stage = "won"
			await _wait(0.2)
			var every := int(w[2]) if w.size() > 2 else 1
			var before := true
			for m in lv.missions:
				before = before and m.d.id != w[1]
				m.done = before
				m.entered = true
				if not before and m is SliceSceneStep: # it is played from here
					m._scene = SliceScene.new()
			lv.stage = "won"
			if is_instance_valid(lv.played):
				lv.played.stop()
			if base.get("at") == null:
				base.at = [base.area[0], base.area[1]]
			cam = "scene"
			for f in (base.plays if not base.get("plays", []).is_empty() else [""]):
				var what: Dictionary = base.duplicate(true)
				if f != "":
					var of: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://slice/stories/scenes/%s.json" % f))
					what.merge({"cast": of.cast, "shots": of.shots}, true)
					if of.has("set"):
						what["set"] = of["set"]
				var sc := SliceScene.new()
				lv.add_child(sc)
				sc.play(lv, what)
				for i in what.shots.size():
					var secs: float = what.shots[i].secs
					if secs > 30.0:
						await _wait(2.0)
					else:
						await _wait(secs * 0.62)
					if str(i) in w[2].split(",") if w.size() > 2 and "," in w[2] else i % every == 0:
						await _shot("%s_%02d" % [f if f != "" else w[1], i], 3)
					if secs > 30.0:
						break
					while is_instance_valid(sc) and sc._i == i:
						if what.shots[i].has("asks") and sc._t > 1.0:
							Input.action_press(what.shots[i].asks[0])
							await get_tree().process_frame
							Input.action_release(what.shots[i].asks[0])
						await get_tree().process_frame
				if is_instance_valid(sc):
					sc.stop()
				await _wait(0.3)
		"scene": # scene <step> [first] [last]: a picture from the middle of each of its shots
			var what: Dictionary = lv._mission(w[1]).d.duplicate(true)
			for m in lv.missions:
				m.done = true
				m.entered = true
			lv.stage = "won"
			if what.get("at") == null:
				what.at = [what.area[0], what.area[1]]
			if is_instance_valid(lv.played): # a scene that began with the level
				lv.played.stop()
			var sc := SliceScene.new()
			lv.add_child(sc)
			sc.play(lv, what)
			cam = "scene"
			for i in what.shots.size():
				var secs: float = what.shots[i].secs
				await _wait(secs * 0.62)
				if i >= (int(w[2]) if w.size() > 2 else 0) and i <= (int(w[3]) if w.size() > 3 else 999):
					await _shot("%02d" % i, 3)
				while is_instance_valid(sc) and sc._i == i:
					if what.shots[i].has("asks") and sc._t > 1.0:
						Input.action_press(what.shots[i].asks[0])
						await get_tree().process_frame
						Input.action_release(what.shots[i].asks[0])
					await get_tree().process_frame
		"shot":
			await _shot(w[1] if w.size() > 1 else "")
		"film":
			for i in int(float(w[1]) * 30.0 / 3.0):
				await _shot("f", 1)
				await get_tree().process_frame
				await get_tree().process_frame


func _wait(secs: float) -> void:
	get_tree().root.disable_3d = true
	for i in int(secs * 30.0):
		h.hp = h.max_hp
		await get_tree().process_frame


func _shot(name_: String, frames := 3) -> void:
	if cam == "scene":
		pass
	elif cam == "low":
		own.make_current()
	else:
		lv.cam.make_current()
	get_tree().root.disable_3d = false
	RenderingServer.render_loop_enabled = true
	for i in frames:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/%s/%02d%s.jpg" % [into, n, "_" + name_ if name_ != "" else ""], 0.9)
	RenderingServer.render_loop_enabled = false
	n += 1
	print("TAKE %d at %.1f s" % [n, Time.get_ticks_msec() / 1000.0])
