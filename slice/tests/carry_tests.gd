extends RefCounted
## The way back with Laghu (extra carry_home): Angada bears him, walks slowly, can neither strike nor leap; people kneel; at the camp it ends.
##   tools/check.sh carry:rw_last_1       with "shots" (needs a screen): pictures in shots/carry

var t: Node
var lv: SliceLevel
var shots := false


func run(tests: Node, level: SliceLevel) -> void:
	t = tests
	lv = level
	shots = "shots" in OS.get_cmdline_user_args()
	if shots:
		t.get_viewport().disable_3d = false
		RenderingServer.render_loop_enabled = false # needs --fixed-fps
		DirAccess.make_dir_recursive_absolute("res://shots/carry")
	SliceKeys.pad = false
	if lv.mode != "play":
		lv.start_play()
	await t._frames(20)
	for m in lv.missions:
		if m.id != "walk":
			m.reset() # the scene by the fire has begun already
			m.done = true
	for g in ["boss", "gate_fight", "steps"]:
		if not g in lv.camps_broken:
			lv.camps_broken.append(g)
	for e in lv.demons.duplicate():
		e.process_mode = Node.PROCESS_MODE_DISABLED
		e.visible = false
		e.position.y -= 60.0
	lv.demons.clear()
	var x: SliceExtra
	for q in lv.extras:
		if q.id == "home":
			x = q
	var h := lv.hero
	h.position = Vector3(0, lv.height_at(0, 80), 80)
	h.mover.vel = Vector3.ZERO
	await t._frames(30)
	t._check(x._him != null and x._him.bears == x._boy and not h.visible and h.laden, "he bears him, and the player's own body is out of sight")
	if x._him == null:
		print("    ", [lv.in_scene(), lv.stage, lv.story.holds(["done:arm"]), x.on])
		return
	var ways := [[-3, 60], [3, 44], [7, 22], [2, 12], [-1, 13]]
	var i := 0
	var from := h.position
	var secs := 0.0
	var fast := 0.0
	var n := 0
	while i < ways.size() and secs < 160.0 and not x.on:
		var to := Vector3(ways[i][0], 0, ways[i][1]) - h.position
		to.y = 0
		if to.length() < 1.6:
			i += 1
			continue
		_push(to.normalized())
		if n == 200:
			Input.action_press("s_attack")
			Input.action_press("s_jump")
		if n == 206:
			t._check(h.combo_i < 0 and h.mover.grounded(), "with full arms he neither strikes nor leaps")
			Input.action_release("s_attack")
			Input.action_release("s_jump")
		var was := h.position
		await t._frames(1)
		n += 1
		secs += 1.0 / 60.0
		fast = maxf(fast, (h.position - was).length() * 60.0 if n > 60 else 0.0)
		if n in [240, 1100, 2400, 3900]:
			await _shot("%d" % n)
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)
	t._check(x.on and not h.laden and x._him == null, "at the camp it is over, and the closing scene can begin (%.0f s, at most %.1f m/s, at %s)" % [secs, fast, h.position.round()])
	t._check(x._by.filter(func(q): return q.down).size() >= 9, "people by the way knelt: %d of %d" % [x._by.filter(func(q): return q.down).size(), x._by.size()])


func _push(way: Vector3) -> void:
	var v := Vector2(way.x, way.z)
	var b := lv.cam.global_transform.basis
	var r := Vector2(b.x.x, b.x.z).normalized()
	var f := Vector2(-b.z.x, -b.z.z).normalized()
	for q in [["s_right", v.dot(r)], ["s_left", -v.dot(r)], ["s_up", v.dot(f)], ["s_down", -v.dot(f)]]:
		if q[1] > 0.02:
			Input.action_press(q[0], q[1])
		else:
			Input.action_release(q[0])


func _shot(tag: String) -> void:
	if not shots:
		return
	RenderingServer.render_loop_enabled = true
	await t._frames(4)
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/carry/%s.jpg" % tag)
	RenderingServer.render_loop_enabled = false
	await t._frames(1)
