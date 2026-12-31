extends RefCounted
## Checks of chapter 4's own mechanics on the bare field: part=own file=wind_tests level=rw_test_wind [film]
## With "film" (and a display) it saves pictures to shots/wind/ instead of only checking.

var t: Node
var lv: SliceLevel
var h: SliceHero
var w: SliceWind
var _film := false
var _n := -1 ## number of the next picture, -1: none yet
var _at := 0
var _every := 15
var _for := ""


var walker: Variant ## tests/honest_tests.gd plays with these hands: then nobody is set down, he walks there


## Beside the thing: set there, or on his own feet when the honest robot plays.
func stand(p: Vector3) -> void:
	if walker:
		await walker._go(p, 0.6)
	else:
		lv.stand_at(p)


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	w = SliceWind.of(lv)
	_film = "film" in OS.get_cmdline_user_args()
	h.max_hp = 9999.0
	h.hp = 9999.0
	if _film:
		DirAccess.make_dir_recursive_absolute("res://shots/wind")
	if _film:
		RenderingServer.render_loop_enabled = false
		t.main.hud.visible = "hud" in OS.get_cmdline_user_args()
		await wait(8.0)
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("every="):
			_every = int(a.substr(6))
		if a.begins_with("only="):
			only = a.substr(5)
	for part: String in _parts():
		if only == "" or part in only.split(","):
			_for = part
			_n = 0
			await call("_" + part)


func _parts() -> Array:
	return ["gust", "lift", "logs", "steady", "whirl"]


func wait(secs: float) -> void:
	for i in maxi(1, int(secs * 60.0)):
		_at += 1
		if _film and _n >= 0:
			# without a graphics card drawing is slow: only the last frames before a picture are drawn (needs --fixed-fps)
			RenderingServer.render_loop_enabled = _at % _every >= _every - 3 or _at % _every == 0
		await t._frames(1)
		if _film and _n >= 0 and _at % _every == 0:
			await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/wind/%s_%03d.jpg" % [_for, _n], 0.85)
			_n += 1


func press(a: String, down := true) -> void:
	if down:
		Input.action_press(a)
	else:
		Input.action_release(a)


func point(p: Vector3) -> void:
	(lv.gifts as SlicePowers).aim.fixed = p


## The way a hand does it: the power button, then the strike button for so long.
func blow(p: Vector3, secs := 0.08) -> void:
	point(p)
	press("s_gift")
	await wait(0.05)
	press("s_gift", false)
	await wait(0.1)
	press("s_attack")
	await wait(secs)
	press("s_attack", false)
	await wait(0.05)


func _gust() -> void:
	await stand(Vector3(0, 0, 4))
	await wait(0.3)
	await blow(Vector3(0, 0, 12))
	t._check(w.steady == 0.0, "step 1: a press is only a gust")
	await blow(Vector3(0, 0, 12), 1.2)
	t._check(w.steady == 0.0 and w.whirls.is_empty(), "step 1: holding the button is no more than a gust")
	await wait(0.6)


func _lift() -> void:
	await stand(Vector3(0, 0, 4))
	await wait(0.3)
	point(Vector3.INF)
	var from := h.position
	var far := 0.0
	var high := 0.0
	press("s_jump")
	for i in 240:
		if i == 28:
			press("s_jump", false)
		if i == 32:
			press("s_jump")
		if i == 62:
			press("s_gift")
		if i == 65:
			press("s_gift", false)
		h.mover.vel.x = 0.0
		h.mover.vel.z = SliceMover.AIR_SPEED
		await wait(1.0 / 60.0)
		high = maxf(high, h.position.y - from.y)
		far = h.position.z - from.z
		if i > 10 and h.mover.grounded():
			break
	press("s_jump", false)
	t._check(far > 13.0, "the wind carries him over 13 m (%.1f m far, %.1f high)" % [far, high])


func extra(id: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == id:
			return x
	return null


func until(ok: Callable, secs: float) -> bool:
	for i in int(secs * 10.0):
		if ok.call():
			return true
		await wait(0.1)
	return ok.call()


func _logs() -> void:
	var a := extra("log_a")
	var b := extra("bridge_b")
	var c := extra("log_c")
	var bears: SliceBears = extra("bears")
	await stand(Vector3(3, 0, 27) - Vector3(0, 0, 6))
	await until(func(): return bears.reached() >= 1, 15.0)
	await wait(1.5)
	t._check(bears.reached() == 1, "the bears stop before the gap (%d)" % bears.reached())
	await stand(Vector3(0, 0, 18))
	await wait(0.2)
	await blow(Vector3(9, 0, 18))
	await wait(2.5)
	t._check(not a.on, "a wind from the side leaves the pine standing")
	if _film:
		await stand(Vector3(3, 0, 18))
	await blow(Vector3(0, 0, 26))
	t._check(await until(func(): return a.on, 6.0), "from behind it falls across (lean %.2f of %.2f)" % [a._lean, a._bent])
	await stand(Vector3(4, 0, 27)) # they follow only somebody who stays near
	t._check(await until(func(): return bears.all_at() >= 3, 75.0), "all of them come over the trunk (%s)" % [bears.walkers.map(func(q): return [q.leg, q.v.position.round()])])
	await stand(Vector3(3, 0, 45))
	await wait(1.0)
	await blow(Vector3(6, 0, 50))
	t._check(await until(func(): return b.on, 4.0), "the wheel lets the bridge down (turn %.2f, k %.2f)" % [extra("wheel_b").turn, b.k])
	await wait(9.0)
	var some := bears.walkers.filter(func(q): return q.leg >= 4).size()
	t._check(some >= 2 and some < 7, "one gust brings a few over (%d)" % some)
	t._check(not b.on or b.load > 0, "then it rises")
	await stand(Vector3(3, 0, 45))
	for i in 6:
		if bears.all_at() >= 5:
			break
		await blow(Vector3(6, 0, 50))
		await wait(1.2)
		if "trace" in OS.get_cmdline_user_args():
			print("    TRACE turn %.2f left %.2f k %.2f load %d hero %s wait %s bears %s" % [extra("wheel_b").turn, extra("wheel_b")._left, b.k, b.load, h.position, lv.gifts.wait, bears.walkers.map(func(q): return [q.leg, q.on, q.v.position.round()])])
		await wait(5.8)
	t._check(await until(func(): return bears.all_at() >= 5, 50.0), "a few more, and all are over (%s)" % [bears.walkers.map(func(q): return q.leg)])
	await stand(Vector3(3, 0, 76))
	await wait(0.5)
	await blow(Vector3(7, 0, 80))
	await wait(9.0)
	t._check(not c.on, "raised and not turned, the trunk sinks again (up %.2f turn %.2f)" % [c._up, c._turn])
	await wait(4.0)
	await blow(Vector3(7, 0, 80))
	await wait(1.0)
	await blow(Vector3(0, 0, 88))
	t._check(await until(func(): return c.on, 6.0), "raised and blown round, it lies across (up %.2f turn %.2f)" % [c._up, c._turn])
	t._check(await until(func(): return bears.on, 40.0), "the bears are at the end of their way (%s)" % [bears.walkers.map(func(q): return q.leg)])
	await stand(Vector3(0, 0, 80))


func _steady() -> void:
	lv.gifts.grow("vayu", 2)
	await stand(Vector3(0, 0, 4))
	await wait(0.3)
	var foe: SliceDemon = lv._spawn("grunt", Vector3(0, 0, 10), "")
	point(Vector3(0, 0, 14))
	press("s_gift")
	await wait(0.05)
	press("s_gift", false)
	await wait(0.4)
	press("s_attack")
	await wait(1.5)
	t._check(w.steady > 0.9 and w.at(Vector3(0, 0, 14)).z > 0.9, "step 2: held, it blows on (%.1f, %s, %s from %s)" % [w.steady, w.at(Vector3(0, 0, 14)), w.dir, w.from])
	t._check(w.at(Vector3(0, 0, -4)).length() == 0.0, "not behind him")
	point(Vector3(8, 0, 8))
	await wait(1.2)
	t._check(w.dir.x > 0.6, "and turns to where he points")
	press("s_attack", false)
	await wait(0.8)
	t._check(w.steady < 0.05 and w.whirls.is_empty() and not lv.gifts.aiming(), "let go, it is over")
	t._check(foe == null or not foe.dead, "nobody was needed for this")


func _whirl() -> void:
	lv.gifts.grow("vayu", 3)
	await stand(Vector3(0, 0, 4))
	await wait(0.3)
	await blow(Vector3(0, 0, 10), 0.08)
	await wait(0.5)
	t._check(w.whirls.is_empty(), "step 3: a short press is still a gust")
	await blow(Vector3(0, 0, 10), 1.0)
	await wait(0.2)
	t._check(w.whirls.size() == 1 and w.whirls[0].at.distance_to(Vector3(0, w.whirls[0].at.y, 10)) < 1.0, "it stays where he let go (%s)" % [w.whirls.map(func(q): return q.at)])
	await wait(3.0)
	await blow(Vector3(5, 0, 8), 0.8)
	await blow(Vector3(-5, 0, 8), 0.8)
	await wait(1.6)
	t._check(w.whirls.size() == 2, "never more than two (%d)" % w.whirls.size())
	await wait(11.0 if not _film else 1.0)
	t._check(_film or w.whirls.is_empty(), "and they die away")
