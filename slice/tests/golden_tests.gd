extends RefCounted
## Chapter 6, The Golden Cave: a robot with real key presses solves its puzzles, and tries what a careless player tries.
##   godot --headless --fixed-fps 60 -- --blocky old-world --slice-tests part=golden level=<id> [do=<one check>]
## With a picture (xvfb-run, vulkan) and shot=1 it saves shots/golden/<name>.jpg at each snap, film=1 every 6th frame.

var t: Node
var lv: SliceLevel
var h: SliceHero
var o := {}
var _film := 0
var _n := 0


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	for a in OS.get_cmdline_user_args():
		if "=" in a:
			o[a.get_slice("=", 0)] = a.get_slice("=", 1)
	await t.main._begin()
	h = lv.hero
	await frames(20)
	if o.has("shot") or o.has("film"):
		DirAccess.make_dir_recursive_absolute("res://shots/golden")
		t.main.film.process_mode = Node.PROCESS_MODE_DISABLED
		# between pictures nothing is drawn, only played (else a run takes minutes without a graphics card)
		t.get_viewport().disable_3d = not o.has("film")
	var id: String = "_" + str(lv.plan.d.id).trim_prefix("rw_").trim_prefix("test_")
	if o.has("do"):
		await call("_" + o.do)
	else:
		await call(id)
	stop()
	t._done()


func frames(n: int) -> void:
	for i in n:
		await t._frames(1)
		_film += 1
		if o.has("film") and _film % int(o.get("every", "6")) == 0:
			await _save("f%04d" % _n)
			_n += 1


func snap(what: String) -> void:
	if o.has("shot"):
		t.get_viewport().disable_3d = false
		await frames(3)
		await _save(what)
		t.get_viewport().disable_3d = not o.has("film")


func _save(what: String) -> void:
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/golden/%s.jpg" % what, 0.9)


func extra(what: String) -> SliceExtra:
	for x in lv.extras:
		if x.d.do == what:
			return x
	return null


func stop() -> void:
	for a in ["s_left", "s_right", "s_up", "s_down", "s_jump"]:
		Input.action_release(a)


func press(a: String, long := 3) -> void:
	Input.action_press(a)
	await frames(long)
	Input.action_release(a)
	await frames(2)


func steer(x: float, z: float) -> float:
	var v := Vector3(x - h.position.x, 0, z - h.position.z)
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)
	if v.length() > 0.15:
		var n := v.normalized()
		var right: float = n.dot(lv.views.right())
		var up: float = n.dot(lv.views.ahead())
		Input.action_press("s_right" if right > 0 else "s_left", absf(right))
		Input.action_press("s_up" if up > 0 else "s_down", absf(up))
	return v.length()


## Straight there, as a player holds the stick. True: he arrived.
func go(x: float, z: float, secs := 8.0, near := 0.6, jumping := false) -> bool:
	for i in int(secs * 60):
		if steer(x, z) < near:
			stop()
			return true
		if jumping and h.mover.jumps_left > 0 and (h.mover.state == "ground" or h.mover.state == "air" and h.mover.vel.y < 1.0):
			Input.action_press("s_jump")
			await frames(6)
			Input.action_release("s_jump")
		await frames(1)
	stop()
	return false


func way(points: Array, secs := 8.0) -> bool:
	for p in points:
		if not await go(p[0], p[1], secs):
			print("    stuck at %s on the way to %s" % [h.position, p])
			return false
	return true


func check(ok: bool, what: String) -> void:
	t._check(ok, what)


# ------------------------------------------------------------------ the test ground
func _small_sun() -> void:
	var sun = extra("small_sun")
	var halls = extra("halls")
	await snap("1_dark")
	check(not await go(-12, 1, 6.0, 1.0, true) or false, "without a light nobody gets over, jumping as he may")
	check(halls.fell > 0 and h.position.x > 6.0, "he falls, and stands at the edge again (%s, %d falls)" % [h.position, halls.fell])
	sun.give()
	await go(11, 1)
	await frames(30)
	await snap("2_in_hand")
	await go(7, 1)
	await frames(30)
	await snap("3_first_lotuses")
	await go(1, 1)
	await snap("4_middle")
	check(h.position.y > 5.5, "the lotuses carry him (%.1f)" % h.position.y)
	await press("s_gift")
	await frames(40)
	check(sun.how == "left", "he leaves it")
	await snap("5_left")
	check(await go(-12, 1), "and goes on in its light")
	await snap("6_far_bank")
	await press("s_gift")
	await frames(3)
	await snap("7_flies")
	await frames(60)
	check(sun.how == "hand", "it comes when he calls")
	await go(1, 1)
	await press("s_gift")
	await go(-4.6, 1, 3.0, 0.3)
	await press("s_gift")
	await frames(80)
	check(h.position.y > 5.5, "the lotus under his feet stays open")
	await go(6, 9, 3.0) # off the edge
	await frames(80)
	check(h.position.y > 5.5, "a careless step costs a moment (%s)" % h.position)


# ------------------------------------------------------------------ places written as in tools/levels/rework/kit6.py: u right, v up the picture
func at(u: float, v: float) -> Vector3:
	return lv.ground([(v - u) * sqrt(0.5), (v + u) * sqrt(0.5)])


func to(u: float, v: float, secs := 8.0, near := 0.6) -> bool:
	var p := at(u, v)
	var ok := await go(p.x, p.z, secs, near)
	if not ok:
		var q := h.position
		print("    stuck at u %.1f v %.1f (%.1f high) on the way to %s, %s" % [(q.z - q.x) * sqrt(0.5), (q.z + q.x) * sqrt(0.5), q.y, [u, v], h.mover.state])
	return ok


func put(u: float, v: float) -> void:
	lv.stand_at(at(u, v))
	await frames(5)


## Waits until something is true, so many seconds at most.
func until(what: Callable, secs: float) -> bool:
	for i in int(secs * 60):
		if what.call():
			return true
		await frames(1)
	return false


## What stands where: heights along the way, and pictures from the play camera.
func _tour() -> void:
	var sun = extra("small_sun")
	if sun:
		sun.give()
	for k in lv.extras:
		if k.d.do == "flag" and k.id in ["inside", "sun_up"]:
			k.finish()
	lv.weather.show_now(o.get("sky", "lightless"), "clear")
	await frames(400) # the title is gone
	var n := 0
	for s in str(o.at).split(";"):
		await put(float(s.get_slice(",", 0)), float(s.get_slice(",", 1)))
		if o.has("alone") or s.get_slice_count(",") > 2 and sun:
			sun.how = "hand"
		await frames(50)
		await snap("%st%02d" % [o.get("tag", ""), n])
		n += 1
