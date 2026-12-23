extends Node
## Films Angada running, climbing, leaping and striking through the real
## buttons, seen by the game camera.
##   godot --rendering-driver vulkan --fixed-fps 24 -- --slice-moves [stills] [scene=tree] [size=1280x720]
## "stills" draws only one frame in twelve, to check quickly.

var lv: SliceLevel
var h: SliceHero
var stills := false
var n := 0
var scene := "tree"


func _ready() -> void:
	var size := Vector2i(1280, 720)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("scene="):
			scene = a.substr(6)
		if a.begins_with("size="):
			var p := a.substr(5).split("x")
			size = Vector2i(int(p[0]), int(p[1]))
		if a == "stills":
			stills = true
	DirAccess.make_dir_recursive_absolute("res://shots/moves/" + scene)
	get_window().size = size
	var main := get_parent()
	if stills:
		main.level.apply_quality(1 if "medium" in OS.get_cmdline_user_args() else 0)
	main._begin()
	main.hud.fade.color.a = 0.0
	main.hud.story_box.visible = false
	lv = main.level
	h = lv.hero
	lv.using_pad = true
	await call("_" + scene)
	print("moves done: ", scene, " ", n, " frames, hp ", h.hp)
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
	await _at(Vector3(38, 0, 60))
	await _hold(Vector3(1, 0, 0), 1.2)
	await _leap(Vector3(1, 0, 0))
	await _hold(Vector3(1, 0, 0), 2.6)
	await _wait(0.5)
	await _hold(Vector3(-1, 0, 0), 7.0)


func _boss() -> void:
	await _at(Vector3(-3, 0, 94))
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
	await _at(Vector3(-4, 0, 99))
	await _wait(1.2)
	print("ring ", lv.ring, " fade ", lv.ring.get_meta("mat").get_shader_parameter("fade") if lv.ring else null, " hero ", h.position, " ring y ", lv.ring.global_position if lv.ring else null)
	await _at(Vector3(-13.5, 0, 99))
	await _wait(0.6)
	await _at(Vector3(4, 0, 118))
	await _wait(0.6)


func _tree_near(p: Vector3) -> SliceWorld.Limb:
	var best: SliceWorld.Limb = null
	for k in lv.world.limbs:
		for l: SliceWorld.Limb in lv.world.limbs[k]:
			if l.prev == null and (best == null or Vector2(l.a.x - p.x, l.a.z - p.z).length() < Vector2(best.a.x - p.x, best.a.z - p.z).length()):
				best = l
	return best


func _run_to(p: Vector3, secs: float) -> void:
	for i in int(secs * 24):
		var to := p - h.position
		to.y = 0
		if to.length() < 0.9:
			return
		await _frame(to.normalized())


func _hold(d: Vector3, secs: float, until := Callable()) -> void:
	d.y = 0
	d = d.normalized()
	for i in int(secs * 24):
		if until.is_valid() and until.call():
			return
		await _frame(d)


func _wait(secs: float) -> void:
	await _hold(Vector3.ZERO, secs)


func _leap(d: Vector3) -> void:
	d.y = 0
	Input.action_press("s_jump")
	await _frame(d.normalized())


func _tap(a: String) -> void:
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
	var draw := not stills or n % 12 == 0
	RenderingServer.render_loop_enabled = draw
	await get_tree().process_frame
	if draw:
		await RenderingServer.frame_post_draw
		if n % 48 == 0:
			print("frame %d: %d k triangles, %d draws" % [n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		get_viewport().get_texture().get_image().save_jpg("res://shots/moves/%s/%04d.jpg" % [scene, n], 0.92)
	if Input.is_action_pressed("s_jump") and h.mover.vel.y < 4.0 and n % 2 == 0:
		Input.action_release("s_jump")
	n += 1
