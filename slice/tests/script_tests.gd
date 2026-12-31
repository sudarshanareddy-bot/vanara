extends RefCounted
## Plays any level by a written list of orders, prints what happened, and takes pictures if there is a screen.
##   godot --headless --fixed-fps 60 -- --slice-tests part=script level=<id> do="at 0,30|rain 0,46|wait 6|say|run 0,1 3"
## With a picture: xvfb-run ... godot --fixed-fps 60 -- --slice-tests part=script ... tag=a size=960x540 do="...|shot top"
##   at x,z          put him there (on the ground)          rain x,z       use his power there
##   wait secs       let the game run                       run x,y secs   hold the stick (right, up on the screen)
##   lead x,z x,z .. the walking rain (step 3 of Varuna) goes along these places, he behind it
##   padlead x,z ..  the same with the sticks of a controller
##   save, goon      writes the journey; the next run (with "keep" after part=script) opens it again
##   jump            press jump (twice: double)             up secs        climb: hold up and jump now and then
##   until <gd>      wait until it is true ("until lv.played != null": a scene has begun)
##   shot name       a picture, shots/script/<tag>_<name>   say            where he is, and what the extras report()
##   free x,y,z x,y,z  a camera of its own: from, at        usual          the game's camera again
##   is <gd>         a check: an expression that must be true; it knows lv, h, w and x (the extras by id)
##   do <gd>         the same, for what it does             nohud          pictures without the signs on the screen
##   press s_interact any button by its name
##   near x,z,r      what plants and stones are drawn there, by the numbers
##   beat            every rakshasa there falls
##   done id         a step is passed over                  talk           whoever speaks is hurried through
## Drawing is off except round a picture; needs --fixed-fps, and must change if a picture needs particles that ran long.

var t: Node
var lv: SliceLevel
var h: SliceHero
var tag := "a"
var own: Camera3D
var draws := false
var _stick_v := Vector2.ZERO


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	var orders := "say"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("do="):
			orders = a.substr(3)
		elif a.begins_with("tag="):
			tag = a.substr(4)
		elif a.begins_with("size="):
			t.get_window().size = Vector2i(int(a.substr(5).get_slice("x", 0)), int(a.substr(5).get_slice("x", 1)))
	draws = DisplayServer.get_name() != "headless"
	DirAccess.make_dir_recursive_absolute("res://shots/script")
	RenderingServer.render_loop_enabled = false
	await t.main._begin("continue" if orders.begins_with("goon") else "start")
	await t._frames(5)
	h.max_hp = 9999.0
	h.hp = 9999.0
	lv.using_pad = true
	for o in orders.split("|"):
		await _do(o.strip_edges())
	t._check(true, "played to the end")
	RenderingServer.render_loop_enabled = true
	t._done()


func _nums(s: String) -> Array:
	return Array(s.split(",")).map(func(q): return float(q))


func _secs(s: float) -> void:
	for i in int(s * 60.0):
		await t.get_tree().process_frame


func _hold(v: Vector2) -> void:
	for q in [["s_left", -v.x], ["s_right", v.x], ["s_up", v.y], ["s_down", -v.y]]:
		if q[1] > 0.1:
			Input.action_press(q[0], q[1])
		else:
			Input.action_release(q[0])


func _do(o: String) -> void:
	var w := o.get_slice(" ", 0)
	var rest := o.substr(w.length() + 1)
	match w:
		"at":
			var p := _nums(rest)
			h.mover.place(lv.ground(p))
			h.position = h.mover.pos
			lv.views.snap()
			lv.snap_camera()
			await t._frames(8)
		"rain":
			var g := lv.gifts as SlicePowers
			g.wait.clear()
			g.aim.fixed = lv.ground(_nums(rest))
			var ok := g.use(h)
			t._check(ok, "the power reaches %s from %s%s" % [rest, h.position.snappedf(0.1), "" if ok else " (" + g.why + ")"])
			g.aim.fixed = Vector3.INF
			await t._frames(2)
		"lead": # x,z x,z ... : the walking rain goes along these places, he behind it
			var g := lv.gifts as SlicePowers
			g.choose_aim()
			Input.action_press("s_attack")
			var spot := lv.ground(_nums(rest.get_slice(" ", 0)))
			for q in rest.split(" "):
				if q.ends_with("s"): # so many seconds he rains on the same place
					await t._frames(int(q.to_float() * 60))
					continue
				var to := lv.ground(_nums(q))
				while Vector2(spot.x - to.x, spot.z - to.z).length() > 0.2:
					spot = spot.move_toward(Vector3(to.x, spot.y, to.z), 4.2 / 60.0)
					spot.y = lv.height_at(spot.x, spot.z)
					g.aim.fixed = spot
					var off := (spot - h.position) * Vector3(1, 0, 1)
					if off.length() > 7.0:
						h.mover.pos += off.normalized() * 5.6 / 60.0
						h.mover.pos.y = lv.height_at(h.mover.pos.x, h.mover.pos.z)
					await t.get_tree().process_frame
			Input.action_release("s_attack")
			await t._frames(3)
			g.aim.fixed = Vector3.INF
		"padlead": # x,z x,z ... : the same with the two sticks of a controller, the button held
			var g := lv.gifts as SlicePowers
			SliceKeys.pad = true
			Input.action_press("s_gift")
			await t._frames(10)
			for q in rest.split(" "):
				var to := lv.ground(_nums(q))
				for i in 900:
					var off := (to - g.pad.at()) * Vector3(1, 0, 1)
					if off.length() < 0.8:
						break
					var way := Vector2(off.dot(lv.views.right()), off.dot(lv.views.ahead())).limit_length(1.0) * 0.55
					for a in [["s_aim_right", way.x], ["s_aim_left", -way.x], ["s_aim_up", way.y], ["s_aim_down", -way.y]]:
						Input.action_press(a[0], maxf(a[1], 0.0))
					var walk := (g.pad.at() - h.position) * Vector3(1, 0, 1)
					_hold(Vector2(walk.dot(lv.views.right()), walk.dot(lv.views.ahead())).limit_length(1.0) if walk.length() > 5.0 else Vector2.ZERO)
					await t.get_tree().process_frame
				print("  pad: spot ", g.pad.at().snapped(Vector3.ONE * 0.1), " for ", q, ", cloud ", g._walk.size() > 0)
			for a in ["s_aim_right", "s_aim_left", "s_aim_up", "s_aim_down", "s_gift"]:
				Input.action_release(a)
			_hold(Vector2.ZERO)
			await t._frames(3)
		"save": # as the game does it; the next run, with the word "keep" and "goon" as its first order, goes on from here
			lv.progress.going = true
			lv.progress.save()
			print("  saved: ", JSON.stringify(lv.progress.run().missions).left(900))
		"goon":
			pass # done in run()
		"near": # near x,z,r: what is drawn there in many copies, by mesh and height
			var c := _nums(rest)
			var seen := {}
			for mi: MultiMeshInstance3D in lv.find_children("*", "MultiMeshInstance3D", true, false):
				for i in mi.multimesh.instance_count:
					var spot_: Vector3 = (mi.global_transform * mi.multimesh.get_instance_transform(i)).origin
					if Vector2(spot_.x - c[0], spot_.z - c[1]).length() < c[2]:
						var key := "%s in %s" % [mi.multimesh.mesh.resource_name if mi.multimesh.mesh.resource_name != "" else str(mi.multimesh.mesh.get_aabb().size), mi.get_parent().name]
						seen[key] = seen.get(key, 0) + 1
			print("  near: ", seen)
		"press": # an action by its name, for a moment
			Input.action_press(rest)
			await t._frames(4)
			Input.action_release(rest)
			await t._frames(2)
		"wait":
			await _secs(float(rest))
		"run":
			var v := _nums(rest.get_slice(" ", 0))
			_hold(Vector2(v[0], v[1]))
			await _secs(float(rest.get_slice(" ", 1)))
			_hold(Vector2.ZERO)
			await t._frames(2)
		"jump":
			Input.action_press("s_jump")
			await t._frames(12)
			Input.action_release("s_jump")
			await t._frames(3)
		"up":
			_hold(Vector2(0, 1))
			await _secs(float(rest))
			_hold(Vector2.ZERO)
			await t._frames(2)
		"shot":
			await _shoot(rest)
		"until": # an expression becomes true (60 seconds at most)
			var e := Expression.new()
			var x := {}
			for q in lv.extras:
				x[q.id] = q
			e.parse(rest, ["lv", "h", "w", "x"])
			for i in 3600:
				if e.execute([lv, h, lv.world, x], self) == true:
					break
				await t.get_tree().process_frame
		"free":
			var a := _nums(rest.get_slice(" ", 0))
			var b := _nums(rest.get_slice(" ", 1))
			if own == null:
				own = Camera3D.new()
				own.fov = 40.0
				own.far = 900.0
				lv.add_child(own)
			own.look_at_from_position(Vector3(a[0], a[1], a[2]), Vector3(b[0], b[1], b[2]))
			own.make_current()
		"do":
			var e := Expression.new()
			var x := {}
			for q in lv.extras:
				x[q.id] = q
			e.parse(rest, ["lv", "h", "w", "x"])
			e.execute([lv, h, lv.world, x], self)
		"nohud":
			t.main.hud.visible = false
		"usual":
			lv.cam.make_current()
		"done":
			for m in lv.missions:
				if m.id == rest and not m.done:
					m._finish()
			await t._frames(3)
		"talk":
			for i in 40:
				if lv.story.talk.is_empty() and i > 1:
					break
				Input.action_press("s_interact")
				await t._frames(3)
				Input.action_release("s_interact")
				await t._frames(3)
		"beat": # all rakshasas who are there fall
			for turn in 30:
				for q in lv.demons.duplicate():
					if is_instance_valid(q) and not q.dead:
						q.take_hit(9999.0, h.position, 1.0)
				await t._frames(10)
				if lv._live_demons() == 0:
					break
		"is":
			var e := Expression.new()
			var x := {}
			for q in lv.extras:
				x[q.id] = q
			if e.parse(rest, ["lv", "h", "w", "x"]) != OK:
				t._check(false, "cannot read: " + rest)
			else:
				var v: Variant = e.execute([lv, h, lv.world, x], self)
				t._check(v is bool and v, "%s (%s)" % [rest, v])
		"say":
			print("    he: %s %s on %s, hp %.0f, task %s, view %s" % [h.position.snappedf(0.1), h.mover.state, h.mover.floor_kind, h.hp, lv._goal(), "-" if lv.views.now.is_empty() else lv.views.now.at])
			for x in lv.extras:
				if x.has_method("report"):
					print("    %s: %s" % [x.id, x.report()])


func _shoot(name: String) -> void:
	if not draws:
		return
	RenderingServer.render_loop_enabled = true
	await t._frames(3)
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/script/%s_%s.jpg" % [tag, name], 0.9)
	RenderingServer.render_loop_enabled = false
