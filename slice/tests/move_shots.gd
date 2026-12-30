extends Node
## Films Angada running, climbing, leaping and striking through the real
## buttons, seen by the game camera.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-moves [stills] [scene=tree] [size=1280x720]
## "stills" draws only one frame in twelve, to check quickly.

var lv: SliceLevel
var h: SliceHero
var stills := false
var fps := 24 ## "fps=60" together with --fixed-fps 60
var step := 1 ## draw one frame in so many
var n := 0
var scene := "tree"
var folder := ""
var kind := ""
var probe := false ## "probe": draw nothing, measure how deep his body is in the wood
var _poses: Array[Transform3D] = []
var _body: Array = [] ## [bone, point in bone space, name]
var _worst := {} ## state -> [depth, bone, frame]
var _sums := {}
var _was := Vector3.ZERO
var _was_v := Vector3.ZERO
var _was_n := -9
var _was_state := ""
var _jerks := 0
var _times: Array[float] = []
var _parts := {} ## deepest per state and bone


func _ready() -> void:
	RenderingServer.render_loop_enabled = false # only the pictures that are kept are drawn: needs --fixed-fps
	get_viewport().disable_3d = true
	var size := Vector2i(1280, 720)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("scene="):
			scene = a.substr(6)
		if a.begins_with("size="):
			var p := a.substr(5).split("x")
			size = Vector2i(int(p[0]), int(p[1]))
		if a == "stills":
			stills = true
			step = 5
		if a.begins_with("fps="):
			fps = int(a.substr(4))
		if a.begins_with("every="):
			step = int(a.substr(6))
		if a == "probe":
			probe = true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("kind="):
			kind = "_" + a.substr(5)
	get_window().size = size
	var main := get_parent()
	if stills:
		main.level.apply_quality(1 if "medium" in OS.get_cmdline_user_args() else 0)
	await main._begin()
	main.hud.fade.color.a = 0.0
	main.hud.story_box.visible = false
	if "bare" in OS.get_cmdline_user_args():
		main.hud.visible = false
	lv = main.level
	h = lv.hero
	lv.using_pad = true
	if "alone" in OS.get_cmdline_user_args(): # nothing drawn but this kind of tree
		for m in lv.get_children():
			if m is MultiMeshInstance3D and str(m.get_meta("plant", "")) != folder.trim_prefix(scene + "_"):
				m.visible = false
	if probe:
		_ready_probe()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): # a folder of its own, for several films at a time
			kind += "_" + a.substr(4)
	for one in scene.split(","): # several scenes in one go, each in its own folder
		n = 0
		folder = one + kind
		DirAccess.make_dir_recursive_absolute("res://shots/moves/" + folder)
		await call("_" + one)
		print("moves done: ", one, " ", n, " frames, hp ", h.hp)
	for k in _worst:
		print("probe %-8s worst %.2f m (%s, frame %d)   usual %.2f m   nearest hand or foot %.2f m from bark" % [k, _worst[k][0], _worst[k][1], _worst[k][2], _sums[k][0] / _sums[k][1], _sums[k][2] / _sums[k][1]])
	var deep := _parts.keys().filter(func(k): return _parts[k] > 0.03)
	deep.sort_custom(func(a, b): return _parts[a] > _parts[b])
	for k in deep.slice(0, 40):
		print("probe   ", k, " %.2f" % _parts[k])
	if _times:
		_times.sort()
		print("frame: middle %.1f ms, slowest tenth %.1f ms" % [_times[_times.size() / 2], _times[_times.size() * 9 / 10]])
	get_tree().quit()


func _at(p: Vector3) -> void:
	h.position = p
	await get_tree().process_frame
	lv.snap_camera()


func _tree() -> void:
	# up the nearest tree, along it, and off the top with a double jump
	var l := _tree_near(Vector3(3.6, 0, 8.0))
	await _at(Vector3(0, 0, 2))
	await _run_to(l.a, 1.8)
	await _hold(l.a - h.position, 3.2, func(): return h.mover.floor_kind == "perch" and h.mover.grounded())
	await _wait(0.8)
	await _leap(Vector3(-0.6, 0, 1))
	await _hold(Vector3(-0.6, 0, 1), 0.4)
	await _leap(Vector3(-0.6, 0, 1))
	await _hold(Vector3(-0.6, 0, 1), 1.2)
	await _wait(0.6)


## Up into a tree in one jump, from top to top, down by the tail and up again, and off with a blow.
func _perch() -> void:
	var best: SliceWorld.Perch = null
	var most := -1
	for p: SliceWorld.Perch in lv.world.perches:
		if p.kind in ["dead", "k_palm"] or p.kind.begins_with("k_areca") or absf(p.foot.z - 30.0) > 60.0:
			continue
		var many := lv.world.near_perches(p.top, 9.0).filter(func(q): return q.kind != "dead").size()
		if many > most:
			most = many
			best = p
	print("perch: ", best.kind, " ", best.foot, " with ", most, " near")
	await _at(best.foot + Vector3(-3.6, 0, -3.6))
	await _hold(best.foot - h.position, 0.25)
	await _leap(best.foot - h.position)
	await _until_perched()
	await _wait(0.7)
	var seen := [best]
	for i in 3:
		var to: SliceWorld.Perch = null
		for k in 16: # some way where a tree waits
			var d := Vector3(cos(k * TAU / 16), 0, sin(k * TAU / 16))
			var q := h.mover.perch_ahead(d)
			if q and not q in seen and (to == null or q.top.distance_to(h.position) > to.top.distance_to(h.position)):
				to = q
		if to == null:
			break
		print("perch: on to ", to.kind, " ", to.top.distance_to(h.position), " m")
		seen.append(to)
		await _hold(to.top - h.position, 0.35)
		await _leap(to.top - h.position)
		await _until_perched()
		await _wait(0.35)
	await _tap("s_hang")
	await _wait(1.0)
	await _tap("s_hang")
	await _until_perched()
	await _wait(0.5)
	await _tap("s_attack")
	await _wait(1.0)


## His ordinary ways: a run through bends, stopping dead, turning on his heel, one jump and two, a roll.
func _ways() -> void:
	for d in lv.demons:
		d.process_mode = Node.PROCESS_MODE_DISABLED
		d.visible = false
	await _at(lv.hero.position)
	var clear := h.position
	var best := -1.0
	for i in 40: # the widest open ground near by
		var q: Vector3 = h.position + Vector3((i % 7) * 4.0 - 12.0, 0, (i / 7) * 4.0)
		q.y = lv.height_at(q.x, q.z)
		var room := 9.0
		for p: SliceWorld.Perch in lv.world.near_perches(q, 9.0):
			room = minf(room, Vector2(p.foot.x - q.x, p.foot.z - q.z).length())
		if lv.world.grad(q.x, q.z).length() > 0.3 or lv.world.pond_at(q.x, q.z) > -1.0:
			room = 0.0
		if room > best:
			best = room
			clear = q
	await _at(clear)
	await _wait(0.5)
	for i in int(2.6 * fps): # an eight
		var a := i / (2.6 * fps) * TAU * 2.0
		await _frame(Vector3(cos(a), 0, sin(a) * (1.0 if a < TAU else -1.0)).normalized())
	await _hold(Vector3(-1, 0, 1), 0.7)
	await _wait(0.7)
	await _hold(Vector3(1, 0, -1), 0.6)
	await _hold(Vector3(-1, 0, 1), 0.6)
	await _wait(0.4)
	await _leap(Vector3(1, 0, -1))
	await _hold(Vector3(1, 0, -1), 0.95)
	await _leap(Vector3(-1, 0, 1))
	await _hold(Vector3(-1, 0, 1), 0.33)
	await _leap(Vector3(-1, 0, 1))
	await _hold(Vector3(-1, 0, 1), 1.0)
	await _wait(0.4)
	await get_tree().process_frame
	Input.action_press("s_dodge")
	await _hold(Vector3(1, 0, -1), 0.1)
	Input.action_release("s_dodge")
	await _hold(Vector3(1, 0, -1), 0.7)
	await _wait(0.8)


func _until_perched() -> void:
	for i in int(1.7 * fps):
		await _frame(Vector3.ZERO)
		if h.mover.perch:
			return


## level=playground: up into the trees over the camp, down on one guard, up again, on to the
## next tree, down on the captain, then a blow that throws him out of his seat.
func _drop() -> void:
	h.invuln = 0.0
	var trees := lv.world.near_perches(Vector3(38, 6, 34), 24.0).filter(func(q): return q.kind != "dead")
	var tree := func(p: Vector3) -> SliceWorld.Perch:
		var best: SliceWorld.Perch = null
		for q in trees:
			if best == null or Vector2(q.top.x - p.x, q.top.z - p.z).length() < Vector2(best.top.x - p.x, best.top.z - p.z).length():
				best = q
		return best
	var camp := lv.demons.filter(func(d): return is_instance_valid(d) and d.group == "forest")
	print("drop: ", trees.size(), " trees, ", camp.size(), " guards")
	for d in camp: # two are enough to see how it looks
		if camp.find(d) not in [0, 3]:
			d.queue_free()
			lv.demons.erase(d)
	camp[3].process_mode = Node.PROCESS_MODE_DISABLED
	for one in [camp[0], camp[3]]:
		var p: SliceWorld.Perch = tree.call(one.position)
		var way: Vector3 = (one.position - p.foot) * Vector3(1, 0, 1)
		one.position = p.foot + way.normalized() * 2.5
		one.position.y = lv.world.height(one.position.x, one.position.z)
		one.stand_guard()
		await _at(p.foot - way.normalized() * 3.6)
		await _hold(way, 0.2)
		await _leap(way)
		await _until_perched()
		await _wait(1.2)
		one.process_mode = Node.PROCESS_MODE_INHERIT
		one.aware = 0.0
		one.stand_guard()
		await _wait(0.3)
		print("drop: prey ", h._silent_prey().size(), " tip ", lv.tip)
		await _tap("s_interact")
		await _wait(1.25)
		print("drop: ", h.mover.state, " ", h.action, " home ", h.mover.home() != null, " far ", (h.position - p.foot).length(), " takedown ", h.takedown.size())
		await _leap(Vector3.ZERO)
		await _until_perched()
		print("drop: ", one.state if is_instance_valid(one) else "gone", ", up again: ", h.mover.perch == p, " ", h.mover.state, " ", h.action)
		await _wait(0.8)
	h.invuln = 0.0
	h.take_hit(20.0, h.position + Vector3(6, 0, 0))
	await _wait(2.0)


## level=playground, one whole hunt as the player sees it: up in one jump, down on a guard, up again,
## on to the next tree, hanging by the tail, and the silent takedown of the guard underneath.
func _hunt() -> void:
	h.invuln = 0.0
	var a: SliceWorld.Perch = null
	var b: SliceWorld.Perch = null
	for p: SliceWorld.Perch in lv.world.near_perches(Vector3(38, 6, 34), 24.0):
		h.mover.place(p.top)
		h.mover._sit(p)
		if a or p.kind == "dead" or h.mover.find_bough().is_empty():
			continue
		for k in 16:
			var q := h.mover.perch_ahead(Vector3(cos(k * TAU / 16), 0, sin(k * TAU / 16)))
			if q and q.kind != "dead":
				h.mover.place(q.top)
				h.mover._sit(q)
				if not h.mover.find_bough().is_empty():
					a = p
					b = q
					break
				h.mover.place(p.top)
				h.mover._sit(p)
	print("hunt: ", a.kind if a else "none", " to ", b.kind if b else "none")
	for d in lv.demons:
		d.queue_free()
	lv.demons.clear()
	var way := ((b.foot - a.foot) * Vector3(1, 0, 1)).normalized()
	var one := _guard(a.foot + way * 2.5)
	await _at(a.foot - way * 3.6)
	await _hold(way, 0.2)
	await _leap(way)
	await _until_perched()
	await _wait(1.0)
	print("hunt: over him: ", lv.tip)
	await _tap("s_attack")
	await _wait(1.0)
	print("hunt: ", "down he goes" if one.dead else "MISSED")
	await _leap(Vector3.ZERO)
	await _until_perched()
	await _wait(0.3)
	print("hunt: nobody there: ", lv.tip)
	await _hold(way, 0.2)
	await _leap(way)
	await _until_perched()
	await _wait(0.4)
	await _tap("s_hang")
	await _wait(0.9)
	print("hunt: ", h.mover.state, ": ", lv.tip)
	var at: Vector3 = h.mover.bough.p if h.mover.bough else h.position
	var two := _guard(at + Vector3(0.3, 0, 0.2))
	await _wait(0.6)
	print("hunt: over the second: ", lv.tip)
	await _tap("s_interact")
	await _wait(1.6)
	print("hunt: ", "down he goes" if two.dead else "MISSED", ", ", h.mover.state)


func _guard(at: Vector3) -> SliceDemon:
	at.y = lv.world.height(at.x, at.z)
	var d := lv._spawn("grunt", at, "t", false)
	d.looks = [0.0]
	d.stand_guard()
	return d


## A few pictures from close by, all round him, the leaves away: on his seat, hanging by the
## tail, in the drop and as it lands. arg tree=k_mango
func _seat() -> void:
	var want := "k_mango"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("tree="):
			want = a.substr(5)
	var p: SliceWorld.Perch = lv.world.perches.filter(func(q): return q.kind == want)[0]
	step = 9999
	await _at(p.top)
	h.mover.place(p.top)
	h.mover._sit(p)
	h.facing = 0.6
	await _wait(1.5)
	for i in 5:
		await _round("seat%d" % i, TAU * i / 5.0 + 0.4, 2.6)
	if "sit" in OS.get_cmdline_user_args():
		return
	await _tap("s_hang")
	await _wait(1.6)
	for i in 3:
		await _round("hang%d" % i, TAU * i / 3.0, 3.4)
	h.mover.place(p.top)
	h.mover._sit(p)
	await _wait(0.8)
	var way := Vector3(sin(h.facing), 0, cos(h.facing))
	var at := p.foot + way * 3.4
	at.y = lv.world.height(at.x, at.z)
	var d := lv._spawn("grunt", at, "t", false)
	d.stand_guard()
	await _wait(0.2)
	h._begin_takedown({"d": d, "drop": true})
	for i in 12:
		await _wait(0.05 if i < 9 else 0.15)
		await _round("drop%02d" % i, h.facing + 1.9, 4.2)
	h.mover.place(p.top)
	h.mover._sit(p)
	h.takedown = {}
	h.invuln = 0.0
	await _wait(0.8)
	h.take_hit(20.0, h.position + way * 5.0)
	for i in 5:
		await _wait(0.09)
		await _round("thrown%d" % i, h.facing + 1.4, 4.0)


func _round(name_: String, a: float, far: float) -> void:
	var mid := h.position + Vector3(0, -1.0 if h.mover.state == "hang" else 0.75, 0)
	var cam := Camera3D.new()
	lv.add_child(cam)
	cam.look_at_from_position(mid + Vector3(sin(a) * far, far * 0.28, cos(a) * far), mid)
	cam.fov = 50.0
	var leaves := []
	for m in lv.get_children():
		if m is MultiMeshInstance3D and m.visible and str(m.get_meta("plant", "")) != "":
			for s in m.multimesh.mesh.get_surface_count():
				var mat = m.multimesh.mesh.surface_get_material(s)
				if mat is ShaderMaterial and float(mat.get_shader_parameter("cut")) > 0.0:
					leaves.append([mat, mat.get_shader_parameter("cut")])
					mat.set_shader_parameter("cut", 2.0)
	lv.process_mode = Node.PROCESS_MODE_DISABLED
	cam.make_current()
	RenderingServer.render_loop_enabled = true
	get_viewport().disable_3d = false
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("res://shots/moves/%s/%s.jpg" % [folder, name_], 0.92)
	RenderingServer.render_loop_enabled = false
	get_viewport().disable_3d = true
	for l in leaves:
		l[0].set_shader_parameter("cut", l[1])
	lv.process_mode = Node.PROCESS_MODE_PAUSABLE
	cam.queue_free()
	lv.cam.make_current()


func _ambush() -> void:
	# from the tree beside the first camp, down onto the rakshasas
	var l := _tree_near(Vector3(-8.5, 0, 18.0))
	await _at(l.a + Vector3(-3.0, 0.5, -2.5))
	await _run_to(l.a, 1.0)
	await _hold(l.a - h.position, 3.2, func(): return h.mover.floor_kind == "perch" and h.mover.grounded())
	await _wait(0.6)
	var to := Vector3(-6, 0, 26) - h.position
	await _leap(to)
	await _hold(to, 0.35)
	await _leap(to)
	await _hold(to, 0.25)
	h.facing = atan2(to.x, to.z)
	await _tap("s_attack")
	await _hold(Vector3.ZERO, 1.2)
	for i in 5:
		await _tap("s_attack")
		await _hold(Vector3.ZERO, 0.4)


func _cliff() -> void:
	await _at(Vector3(-10.5, 0, 53.0))
	await _hold(Vector3(-1, 0, 0.25), 6.5)
	await _wait(0.6)
	await _leap(Vector3(1, 0, -0.5))
	await _hold(Vector3(1, 0, -0.5), 2.2)
	await _wait(0.8)


func _ruin() -> void:
	await _at(Vector3(12.5, 0, 55.5))
	var c := Vector3(19, 0, 60)
	await _hold(c - h.position, 6.0)
	await _wait(0.5)
	await _leap(Vector3(-1, 0, -0.4))
	await _hold(Vector3(-1, 0, -0.4), 2.0)
	await _wait(0.6)


func _river() -> void:
	await _at(Vector3(-74, 0, 60))
	await _hold(Vector3(1, 0, 0), 1.2)
	await _leap(Vector3(1, 0, 0))
	await _hold(Vector3(1, 0, 0), 2.6)
	await _wait(0.5)
	await _hold(Vector3(-1, 0, 0), 7.0)


func _boss() -> void:
	await _at(Vector3(-3, 0, 108))
	await _hold(Vector3(0, 0, 1), 1.2)
	await _wait(3.5)
	await _hold(Vector3(-1, 0, 0), 2.0)
	await _wait(1.0)


func _look() -> void:
	await _at(Vector3(0, 0, 4))
	await _wait(0.6)
	await _at(Vector3(-9, 0, 50))
	await _wait(0.6)


func _ring() -> void:
	# at the edge of Vikata's smoke, seen from inside and against the far wall
	await _at(Vector3(-4, 0, 113))
	await _wait(1.2)
	print("ring ", lv.arena.up(), " hero ", h.position)
	await _at(Vector3(-13.5, 0, 113))
	await _wait(0.6)
	await _at(Vector3(4, 0, 132))
	await _wait(0.6)


func _tree_near(p: Vector3) -> SliceWorld.Limb:
	var best: SliceWorld.Limb = null
	for k in lv.world.limbs:
		for l: SliceWorld.Limb in lv.world.limbs[k]:
			if l.prev == null and (best == null or Vector2(l.a.x - p.x, l.a.z - p.z).length() < Vector2(best.a.x - p.x, best.a.z - p.z).length()):
				best = l
	return best


func _run_to(p: Vector3, secs: float) -> void:
	for i in int(secs * fps):
		var to := p - h.position
		to.y = 0
		if to.length() < 0.9:
			return
		await _frame(to.normalized())


func _hold(d: Vector3, secs: float, until := Callable()) -> void:
	d.y = 0
	d = d.normalized()
	for i in int(secs * fps):
		if until.is_valid() and until.call():
			return
		await _frame(d)


func _wait(secs: float) -> void:
	await _hold(Vector3.ZERO, secs)


func _leap(d: Vector3) -> void:
	d.y = 0
	await get_tree().process_frame # after a drawn frame the press would come too late to be noticed
	Input.action_press("s_jump")
	await _frame(d.normalized())


func _tap(a: String) -> void:
	await get_tree().process_frame
	Input.action_press(a)
	await _frame(Vector3.ZERO)
	Input.action_release(a)


func _frame(d: Vector3) -> void:
	lv.using_pad = true
	var r := d.dot(Vector3(-1, 0, 1).normalized())
	var f := d.dot(Vector3(1, 0, 1).normalized())
	for p in [["s_right", r], ["s_left", -r], ["s_up", f], ["s_down", -f]]:
		if p[1] > 0.05:
			Input.action_press(p[0], p[1])
		else:
			Input.action_release(p[0])
	var draw := not probe and step < 999 and n % step == 0
	RenderingServer.render_loop_enabled = draw
	get_viewport().disable_3d = not draw
	await get_tree().process_frame
	if draw:
		if "close" in OS.get_cmdline_user_args():
			lv.cam.fov = 17.0
		if "portrait" in OS.get_cmdline_user_args() and is_instance_valid(lv.boss): # the boss from close by, half from the front
			var b: Node3D = lv.boss
			var tall: float = b.tall()
			var eye := b.position + Vector3(0.3, 0.0, 0.95).rotated(Vector3.UP, b.rotation.y + n * 0.004) * tall * 1.5 + Vector3(0, tall * 0.9, 0)
			lv.cam.look_at_from_position(eye, b.position + Vector3(0, tall * 0.72, 0))
			lv.cam.fov = 45.0
			lv.process_mode = Node.PROCESS_MODE_DISABLED # or its own camera takes over again
		await RenderingServer.frame_post_draw
		if lv.process_mode == Node.PROCESS_MODE_DISABLED:
			lv.process_mode = Node.PROCESS_MODE_PAUSABLE
		if n % 48 == 0:
			print("frame %d: %d k triangles, %d draws" % [n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		get_viewport().get_texture().get_image().save_jpg("res://shots/moves/%s/%s.jpg" % [folder, _name if _name else "%04d" % n], 0.92)
	if "tell" in OS.get_cmdline_user_args(): # what is going on, in words
		var near := ""
		for foe in lv.demons:
			if is_instance_valid(foe) and foe.position.distance_to(h.position) < 6.0:
				near += "  [%s %.0f %s %.1f m]" % [foe.state, foe.hp, foe.action, foe.position.distance_to(h.position)]
		print("%3d %-7s %-12s move=%s hp %.0f%s" % [n, h.mover.state, h.action, h.move_id, h.hp, near])
	if "time" in OS.get_cmdline_user_args(): # with "probe": only how long a frame takes
		_times.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	elif probe:
		_probe()
	if Input.is_action_pressed("s_jump") and h.mover.vel.y < 4.0 and n % 2 == 0:
		Input.action_release("s_jump")
	n += 1


# ------------------------------------------------------------------ the probe
func _ready_probe() -> void:
	var sk := h.skel
	sk.skeleton_updated.connect(func():
		_poses.resize(sk.get_bone_count())
		for i in sk.get_bone_count():
			_poses[i] = sk.get_bone_global_pose(i))
	for m in h.meshes:
		if m.name.begins_with("Fur") or m.skin == null:
			continue
		for s in m.mesh.get_surface_count():
			var a := m.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var per := bones.size() / vs.size()
			for i in range(0, vs.size(), maxi(1, vs.size() / 700)):
				var best := 0
				for k in per:
					if weights[i * per + k] > weights[i * per + best]:
						best = k
				var bind := bones[i * per + best]
				var bone := m.skin.get_bind_bone(bind)
				if bone < 0:
					bone = sk.find_bone(m.skin.get_bind_name(bind))
				var label := sk.get_bone_name(bone)
				if label.begins_with("tail") or label.begins_with("cloth"):
					continue
				_body.append([bone, m.skin.get_bind_pose(bind) * vs[i], label])
	print("probe: ", _body.size(), " points of his body")


var _rays: Array[Vector3] = []
var _outward := {}


func _faces(tree: Dictionary) -> PackedVector3Array:
	if not _outward.has(tree.mesh):
		var f: PackedVector3Array = tree.source.get_faces()
		var out := PackedVector3Array()
		for i in range(0, f.size(), 3):
			out.append(Plane(f[i], f[i + 1], f[i + 2]).normal)
		_outward[tree.mesh] = out
	return _outward[tree.mesh]


## How deep a point lies in the drawn wood itself, asked with rays all round:
## inside, most of them meet bark from behind. Below zero: clear of it.
func _depth(p: Vector3, l: SliceWorld.Limb) -> float:
	if _rays.is_empty():
		for i in 22:
			var y := 1.0 - 2.0 * (i + 0.5) / 22.0
			var a := i * 2.39996
			_rays.append(Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)))
	var inv: Transform3D = l.tree.inv
	var q := inv * p
	var size := inv.basis.get_scale().x
	var behind := 0
	var near := INF
	for d in _rays:
		var hit: Dictionary = l.tree.mesh.intersect_ray(q, d)
		if hit:
			near = minf(near, q.distance_to(hit.position) / size)
			if (_faces(l.tree)[hit.face_index] as Vector3).dot(d) > 0.0:
				behind += 1
	if near == INF:
		return -9.0
	return near if behind >= 14 else -near


## Compares his posed body with the drawn bark of every tree near him.
func _probe() -> void:
	if _poses.is_empty():
		return
	var near := lv.world.near_limbs(h.position)
	var state := h.mover.state
	if state == "ground":
		state += "_" + h.mover.floor_kind
	var jump: Vector3 = h.position + h.basis.y * 0.9 - _was
	if n - _was_n == 1 and (jump - _was_v).length() > 0.16 and state in ["limb", "ground_perch", "ground_limb"] and _was_state == state:
		_jerks += 1
		print("  jerk f%d %s %.2v after %.2v" % [n, state, jump, _was_v])
	_was_v = jump
	_was = h.position + h.basis.y * 0.9
	_was_n = n
	_was_state = state
	var worst := 0.0
	var who := ""
	var grip := 9.0
	for b in _body:
		var p: Vector3 = h.skel.global_transform * (_poses[b[0]] * (b[1] as Vector3))
		for l: SliceWorld.Limb in near:
			if l.tree.is_empty():
				continue
			var t := (p - l.a).dot(l.dir)
			if t < 0.0 or t > l.length:
				continue
			var c := l.at(t)
			var off := p - c
			var far := off.length()
			if far > l.r(t) * 2.5 + 0.4 or far < 0.001:
				continue
			var skin := far + _depth(p, l)
			var part: String = "%s %s" % [state, b[2]]
			_parts[part] = maxf(_parts.get(part, 0.0), skin - far)
			if skin - far > worst:
				worst = skin - far
				who = b[2]
			if b[2].contains("hand") or b[2].contains("foot") or b[2].contains("toe"):
				grip = minf(grip, absf(far - skin))
	if worst > 0.12 and "trace" in OS.get_cmdline_user_args():
		var q: SliceWorld.Limb = h.mover._limb
		print("  f%d %s %s %.2f  t %.2f/%.2f r %.2f skin %.2f pos %.2v axis %.2v up %.2v n %.2v basis.y %.2v" % [n, state, who, worst, h.mover._t if q else 0.0, q.length if q else 0.0, q.r(h.mover._t) if q else 0.0, q.skin(h.mover._t, h.mover._n) if q else 0.0, h.mover.pos, q.at(h.mover._t) if q else Vector3.ZERO, h.mover.up, h.mover._n, h.basis.y])
	if not _worst.has(state) or worst > _worst[state][0]:
		_worst[state] = [worst, who, n]
	if not _sums.has(state):
		_sums[state] = [0.0, 0, 0.0]
	_sums[state][0] += worst
	_sums[state][1] += 1
	_sums[state][2] += minf(grip, 1.0)


## Into, up, on top of and off one tree of each kind.
func _contact() -> void:
	var seen := {}
	var kinds := ["island_tree", "jacaranda", "dead", "island_tree", "jacaranda", "dead"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("kind="):
			kinds = [a.substr(5)]
		if a.begins_with("many="):
			var one := kinds.duplicate()
			kinds = []
			for i in int(a.substr(5)):
				kinds.append_array(one)
	for want in kinds:
		await _one_tree(want, seen)


func _one_tree(want: String, seen: Dictionary) -> void:
	var l: SliceWorld.Limb = null
	for k in lv.world.limbs:
		for q: SliceWorld.Limb in lv.world.limbs[k]:
			if q.prev != null or seen.has(q) or q.tree.is_empty() or q.tree.kind != want:
				continue
			if not want.begins_with("k_") and (lv.corruption_at(q.a.x, q.a.z) > 0.1 and want != "dead" or q.a.z > 80.0):
				continue
			if l == null:
				l = q
	if l == null:
		return
	seen[l] = true
	var d := Vector3(0.9, 0, 0.45).normalized().rotated(Vector3.UP, (seen.size() - 1) * 2.4)
	h.mover.place(l.a - d * 3.0)
	await _at(h.mover.pos)
	print("-- ", want, " at frame ", n)
	await _run_to(l.a, 0.9)
	await _hold(l.a - h.position, 4.5, func(): return h.mover.grounded() and h.mover.floor_kind in ["perch", "limb"])
	await _wait(1.0)
	await _leap(-d)
	await _hold(-d, 0.9)
	await _wait(0.3)
	h.hp = h.max_hp


## Through the low plants where they stand thickest: he walks, stops, runs back,
## stands. Only what his body meets may move.
func _brush() -> void:
	seed(5)
	var low: Array = []
	for k in lv._mm:
		if k.begins_with("k_fern") or k == "k_bush" or k == "k_ixora":
			for e in lv._mm[k]:
				for xf: Transform3D in e.list:
					low.append(Vector2(xf.origin.x, xf.origin.z))
	var best := Vector2.ZERO
	var most := -1
	var way := Vector2(1, -1).normalized() # across the picture
	for i in 900:
		var a := Vector2(lv.plan.start.x, lv.plan.start.z) + Vector2(randf_range(-22, 22), randf_range(-8, 40))
		var n := 0
		for q: Vector2 in low:
			if absf(q.x - a.x) < 9.0 and absf(q.y - a.y) < 9.0 and Geometry2D.get_closest_point_to_segment(q, a, a + way * 7.0).distance_to(q) < 0.8:
				n += 1
		for k in 8:
			var q := a + way * float(k)
			if lv.world.grad(q.x, q.y).length() > 0.5 or lv.world.collide(Vector3(q.x, lv.height_at(q.x, q.y), q.y), 0.5).n != Vector3.ZERO:
				n = -1
		if n > most:
			most = n
			best = a
	print("BRUSH from ", best, " past ", most, " plants")
	for d in lv.demons:
		d.hide()
		d.position.y -= 200.0
	h.mover.pos = Vector3(best.x, lv.height_at(best.x, best.y), best.y)
	await _at(h.mover.pos)
	var was := step
	step = 9999
	await _wait(0.6)
	step = was
	var on := Vector3(way.x, 0, way.y)
	await _hold(on, 1.1)
	await _wait(0.9)
	await _hold(-on, 0.9)
	await _wait(0.8)


## One picture at the place of every task of the level, as he would first see it
## (at=x,z: only there), to look a whole journey over in a few minutes.
func _tour() -> void:
	var spots: Array = [[lv.plan.start.x, lv.plan.start.z]]
	for m in lv.missions:
		spots.append(m.d.entry)
	if not lv.plan.boss.is_empty():
		spots.append([lv.plan.boss_at.x - 9.0, lv.plan.boss_at.z - 9.0])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("at="):
			var p := a.substr(3).split(",")
			spots = [[float(p[0]), float(p[1])]]
	for s: Array in spots:
		var p := lv.world.collide(Vector3(s[0], lv.height_at(s[0], s[1]), s[1]), 0.6).p as Vector3
		h.mover.pos = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
		h.hp = h.max_hp
		step = 9999
		await _at(h.mover.pos)
		await _wait(1.0)
		n = 0
		step = 1
		_name = "%02d" % _tours
		_tours += 1
		await _frame(Vector3.ZERO)


var _tours := 0
var _name := ""
