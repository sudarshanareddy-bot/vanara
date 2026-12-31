extends "res://slice/tests/twin_tests.gd"
## Brother Against Brother, played with the real power and buttons (part=streets level=rw_brothers):
##   court=hall | beam | cart | gate | rock | twin | field: one piece by itself; nothing: all of it in one go.
##   snap: a picture at every turn, into shots/streets (with a screen).

const ORDER := ["hall", "beam", "cart", "gate", "rock", "twin", "field"]
var e: SliceEscort
var _n := 0
var _snaps := false
var _busy := false
var _seen := {}


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.max_hp = 99999.0
	h.hp = 99999.0
	lv.using_pad = false
	t._check("ashvins" in lv.gifts.have, "the twin is his in this level")
	_snaps = "snap" in OS.get_cmdline_user_args()
	t.get_viewport().disable_3d = _snaps
	if _snaps and "scenes" in OS.get_cmdline_user_args():
		t.get_tree().process_frame.connect(_see_scenes)
	DirAccess.make_dir_recursive_absolute("res://shots/streets")
	e = _m("gatehouse") as SliceEscort
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("court="):
			only = a.trim_prefix("court=")
	for part: String in ORDER:
		if only != "" and part != only:
			_skip(part)
			continue
		await t._frames(20)
		await call("_" + part)
		print("    %s done at %.0f s" % [part, lv.elapsed])


func snap(name_: String) -> void:
	if not _snaps:
		return
	while _busy:
		await t._frames(1)
	_busy = true
	t.get_viewport().disable_3d = false
	for i in 4:
		await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/streets/%s_%02d_%s.jpg" % [lv.plan.id, _n, name_], 0.88)
	_n += 1
	await t.get_tree().process_frame # a key pressed right after a drawing would be lost
	t.get_viewport().disable_3d = true # drawn only for a picture: without a graphics card a second a frame
	_busy = false


## With "snap": every picture of every scene once, a good half into it.
func _see_scenes() -> void:
	if _busy:
		return
	for m in lv.missions:
		var s: Variant = m.get("_scene")
		if not is_instance_valid(s) or s._i < 0 or s._i >= s.d.shots.size():
			continue
		var key := "%s_%d_%02d" % [m.d.id, int(m.get("_part")), s._i]
		if not _seen.has(key) and s._t > float(s.d.shots[s._i].secs) * 0.6:
			_seen[key] = true
			snap(key)


## Taken as done, he and she stand where it ends.
func _skip(part: String) -> void:
	var legs := {"beam": 3, "cart": 5, "gate": 7, "rock": 9}
	match part:
		"hall", "twin":
			var m := _m("hall" if part == "hall" else "twin_goes")
			if m._scene:
				m._scene.stop()
				m._scene = null
			m.entered = true
			m._finish()
			if part == "twin":
				_m("silence")._finish()
		"beam", "cart", "gate", "rock":
			if not e._going:
				e.set_out()
			var x := _x({"beam": "beam", "cart": "cart", "gate": "inner_gate", "rock": "rock"}[part])
			x.recall({"on": true})
			e._leg = legs[part]
			e._sent = e.d.waves.filter(func(w): return int(w.at) <= e._leg)
			e.who.position = e._at(e.d.path[e._leg - 1])
			h.position = e.who.position + Vector3(1.5, 0.1, -1.0)
			h.mover.place(h.position)
			if part == "rock":
				e._finish()


func _until(what: Callable, secs: float) -> bool:
	for i in int(secs * 20.0):
		if what.call():
			return true
		await t._frames(3)
	return what.call()


## Struck from behind, so that no shield helps.
func _slay() -> void:
	for f in lv.demons:
		if is_instance_valid(f) and not f.dead and f.position.distance_to(h.position) < 16.0:
			f.take_hit(99999.0, f.position - Vector3(sin(f.rotation.y), 0, cos(f.rotation.y)) * 1.5)


func _fight() -> void:
	for i in 40:
		_slay()
		await t._frames(6)
		if e.foes().is_empty():
			return


func _hall() -> void:
	var m := _m("hall")
	t._check(await _until(func(): return is_instance_valid(m._scene), 10.0), "the gate hall begins by itself")
	await _until(func(): return m._part == 1, 90.0)
	t._check(m._part == 1, "it comes to the button")
	await t._frames(60)
	Input.action_press("s_jump")
	await t._frames(3)
	Input.action_release("s_jump")
	t._check(m._part == 1, "no other key goes past it")
	await t._frames(60)
	Input.action_press("s_interact")
	await t._frames(100)
	await snap("tell_him")
	t._check(await _until(func(): return m._part == 2, 12.0), "held, it breaks off and the hall goes on")
	Input.action_release("s_interact")
	t._check(await _until(func(): return m.done, 90.0), "the hall comes to its end")
	await t._frames(60)
	t._check(h.input_enabled and not h.mounted, "he can move again")
	await snap("street")


func _beam() -> void:
	var x := _x("beam")
	if not e._going:
		await _go(e.who.position, 2.2)
		await snap("mother")
		await _press("s_interact")
		t._check(e._going, "the mother sets out with him")
	await _go(Vector3(0, 0, 36), 1.0)
	t._check(await _until(func(): return e._leg == 2, 30.0) or e._leg == 2, "she comes to the beam")
	await _fight()
	await _until(func(): return e.who.position.z > 36.5, 20.0)
	await _line(x.handle(), 0.5)
	Input.action_press("s_interact")
	await t._frames(100)
	t._check(x.k > 0.95, "he can lift the beam himself")
	await snap("beam_alone")
	await t._frames(120)
	t._check(e.who.position.z < 40.5, "but she does not go in front of him")
	Input.action_release("s_interact")
	await t._frames(60)
	t._check(x.k < 0.05, "it comes down when he lets go")
	await _line(x.handle() + Vector3(3.0, 0, -2.0), 0.8)
	await _send(x.handle())
	await t._frames(80)
	t._check(x.twin_holds() and x.k > 0.95, "the twin holds it (%.2f)" % x.k)
	await _line(Vector3(0, 0, 39.5), 0.6)
	await _line(Vector3(0, 0, 45), 1.0)
	await _until(func(): return e.who.position.z > 41.8, 10.0)
	await snap("beam_twin")
	t._check(await _until(func(): return x.on, 20.0), "with him ahead she passes beneath it")
	print("    she %s leg %d, he %s" % [e.who.position, e._leg, h.position])


func _cart() -> void:
	var x := _x("cart")
	await _go(Vector3(0, 0, 57), 1.0)
	await _fight()
	t._check(await _until(func(): return x.aboard, 25.0), "she climbs onto the cart (leg %d, %s)" % [e._leg, e.who.position])
	await _line(x.handle(0) + Vector3(-1.0, 0, -1.6), 0.8)
	await _send(x.handle(1))
	await _line(x.handle(0), 0.35)
	var before: float = x.gone
	Input.action_press("s_interact")
	await t._frames(300)
	t._check(x.gone > before + 5.0, "both push it (%.1f m)" % x.gone)
	await snap("cart")
	await _until(func(): return x.on or not Input.is_action_pressed("s_interact"), 30.0)
	Input.action_release("s_interact")
	t._check(x.on, "it reaches the other end")
	await t._frames(30)
	await snap("cart_end")


func _gate() -> void:
	var x := _x("inner_gate")
	await _until(func(): return e._leg >= 5, 15.0)
	await _go(Vector3(h.position.x - 3.0 if h.position.x < 0.0 else h.position.x + 3.0, 0, h.position.z - 0.5), 0.6) # round the cart
	await _go(Vector3(3.0 * signf(h.position.x), 0, 89), 0.8)
	await _go(Vector3(1.5, 0, 97), 1.0)
	await _fight()
	t._check(await _until(func(): return e._leg == 6, 25.0), "she stands before the gate (leg %d)" % e._leg)
	await _line(e.who.position + Vector3(2.0, 0, -1.0), 0.7)
	await _send(e.who.position + Vector3(-1.5, 0, 0.3))
	await snap("before_gate")
	await _over(x)
	await _line(x.plate(), 0.4)
	await t._frames(60)
	t._check(x.pressed() and x.k > 0.05, "from the other side it rises")
	await _until(func(): return e.foes().size() > 0, 12.0)
	t._check(e.foes().size() > 0, "they come for her")
	await snap("behind_us")
	await _change()
	t._check(_flat(h.position, e.who.position) < 5.0, "in one moment he stands beside her")
	t._check(x._on_it(lv.gifts.twin.position), "and the twin on the lotus")
	await t._frames(20)
	await snap("changed")
	await _fight()
	t._check(await _until(func(): return x.on, 20.0), "the gate is open (%.2f)" % x.k)
	await _fight()
	await _go(x.out(Vector3(0, 0, 4)), 1.0)
	t._check(await _until(func(): return e._leg >= 7, 15.0), "she runs through")


## Over the wall as he likes: here with a double jump and a climb.
func _over(x: SliceExtra) -> void:
	h.position = x.out(Vector3(4.5, 5.2, 0.2))
	h.mover.place(h.position)
	await t._frames(10)
	await _line(x.out(Vector3(3.0, 0, 4.0)), 1.0)


func _rock() -> void:
	var x := _x("rock")
	t._check(await _until(func(): return e._leg == 8, 25.0) or e._leg == 8, "she waits before the rock")
	await _go(x.post(0) + Vector3(-0.2, 0, -2.6), 0.5)
	h.facing = 0.0
	await _press("s_attack")
	await t._frames(40)
	t._check(not x._broken, "one blow alone does nothing")
	await _send(x.post(1) + Vector3(0.2, 0, -1.7))
	await _go(x.post(0) + Vector3(-0.2, 0, -2.0), 0.4)
	await snap("rock")
	await _press("s_attack")
	await t._frames(25)
	t._check(x._broken, "struck in the same moment both pillars break")
	await t._frames(50)
	await snap("rolls")
	t._check(await _until(func(): return x.on, 10.0), "the rock rolls away")
	await _go(Vector3(0, 0, 139), 1.0)
	for i in 30:
		await _fight()
		if e.done:
			break
		if e.who and is_instance_valid(e.who):
			await _go(Vector3(0, 0, 141), 2.0)
		await t._frames(20)
	if not e.done:
		print("    she %s leg %d of %d, he %s, foes %s" % [e.who.position, e._leg, e.d.path.size(), h.position, lv.demons.filter(func(q): return is_instance_valid(q) and not q.dead).map(func(q): return [q.position, q.state])])
	t._check(e.done, "mother and child are in the house of stone")
	await snap("saved")


func _twin() -> void:
	var m := _m("twin_goes")
	await _go(Vector3(0, 0, 155), 2.0)
	t._check(await _until(func(): return m._scene != null, 12.0), "the twin stays behind")
	for i in 5:
		await _until(func(): return m.done or m._scene != null and m._scene._i == i and m._scene._t > m._scene.d.shots[i].secs * 0.62, 12.0)
		await snap("twin_%d" % i)
	t._check(await _until(func(): return m.done, 40.0), "and goes")
	await t._frames(60)
	t._check(lv.gifts.silent, "the gods are silent now")
	await _go(Vector3(0, 0, 172), 1.5)
	await snap("silence")
	await _go(Vector3(0, 0, 186), 2.0)
	t._check(_m("silence").done, "through the gate, out to the field")


func _field() -> void:
	var m := _m("words")
	if h.position.z < 180.0:
		await _put(Vector3(0, 0, 180))
	await _go(Vector3(0, 0, 190), 1.5)
	t._check(await _until(func(): return m._scene != null, 12.0), "the field: the scenes begin")
	await _until(func(): return m._part == 2, 150.0)
	t._check(m._part == 2, "it comes to the four steps")
	await t._frames(200)
	var f: Node3D = m._scene.figs.angada
	var from := f.global_position
	await t._frames(120)
	t._check(from.distance_to(f.global_position) < 0.02, "nobody walks for the player")
	await snap("steps_wait")
	Input.action_press("s_up")
	await t._frames(70)
	await snap("steps_walk")
	t._check(await _until(func(): return m._part == 3, 12.0), "he brings the garland to Sugriva")
	Input.action_release("s_up")
	await _until(func(): return m.done, 150.0)
	t._check(m.done, "and the level closes")
