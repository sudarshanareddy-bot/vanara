extends "res://slice/tests/walk_tests.gd"
## The Hall of Two Doors, solved with the real power and the real buttons (part=twin level=rw_two_doors), and what must
## not work: running instead of the twin, a gong alone, a wheel from outside.


func _x(id: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == id:
			return x
	return null


func _m(id: String) -> SliceTask:
	return lv._mission(id)


## The shrine whose room p lies in, or null.
func _room(p: Vector3) -> SliceExtra:
	for x in lv.extras:
		if x.has_method("out") and x.d.get("kind", "") == "shrine" and _flat(x.position, p) < 2.3:
			return x
	return null


## In and out of a shrine only by its front; the robot's own map takes the small rooms for solid stone.
func _go(p: Vector3, near := 1.2) -> void:
	var from := _room(h.position)
	var into := _room(p)
	if from and from != into:
		for i in 90: # shut in: the bars give way after a moment
			if from.on:
				break
			await t._frames(3)
		await _line(from.out(Vector3(0, 0, 4.4)), 0.7)
	if into and into == _room(into.out(Vector3(0, 0, 1))) and _flat(h.position, into.position) < 4.0 and absf((h.position - into.position).normalized().dot(into.out(Vector3(0, 0, 1)) - into.position)) > 0.95:
		await _line(p, near) # he stands before its door already
	elif into and from != into:
		await _round(into.out(Vector3(0, 0, 4.4)), 0.7)
		await _line(p, near)
	elif into:
		await _line(p, near)
	else:
		await _round(p, near)


## Round the shrines that stand between him and p.
func _round(p: Vector3, near: float) -> void:
	for turn in 4:
		var a := Vector2(h.position.x, h.position.z)
		var b := Vector2(p.x, p.z)
		var hit: SliceExtra = null
		var by := Vector2.ZERO
		for x in lv.extras:
			if x.d.get("kind", "") != "shrine" or absf(x.position.y - h.position.y) > 3.0:
				continue
			var c := Vector2(x.position.x, x.position.z)
			var n := Geometry2D.get_closest_point_to_segment(c, a, b)
			if n.distance_to(c) < 3.3 and n.distance_to(a) > 0.6 and n.distance_to(b) > 0.6 and (hit == null or c.distance_to(a) < Vector2(hit.position.x, hit.position.z).distance_to(a)):
				hit = x
				by = c + (n - c).normalized() * 4.3 if n.distance_to(c) > 0.05 else c + (b - a).orthogonal().normalized() * 4.3
		if hit == null:
			break
		await _line(Vector3(by.x, h.position.y, by.y), 0.8)
	if h.position.y > p.y - 2.0 and _flat(h.position, p) < 45.0:
		await _line(p, near)
	else:
		await super._go(p, near)


func _line(p: Vector3, near: float) -> void:
	var best := INF
	var still := 0
	while _flat(p, h.position) > near and still < 25:
		_steer(p)
		await t._frames(3)
		var far := _flat(p, h.position)
		still = 0 if far < best - 0.1 else still + 1
		best = minf(best, far)
	_stop()
	if still >= 25:
		for b in lv.world.near_boxes(h.position):
			var q: Vector2 = b.local(h.position)
			if absf(q.x) < b.h.x + 0.7 and absf(q.y) < b.h.y + 0.7:
				print("    box %s half %s y %.1f-%.1f" % [b.c, b.h, b.y0, b.y1])
		print("    views %s turn %.2f stage %s enabled %s vel %s" % [lv.views.now.get("look"), lv.views.turn, lv.stage, h.input_enabled, h.mover.vel])
		print("    stuck on a straight line to %s at %s (%s)" % [p, h.position, h.mover.state])


## The twin is sent to p from where he stands.
func _send(p: Vector3) -> void:
	if is_instance_valid(lv.gifts.twin):
		lv.gifts._drop_twin()
	lv.gifts.wait.clear()
	(lv.gifts as SlicePowers).aim.id = "ashvins"
	lv.gifts.aim.on = false
	var to := p - h.position
	t._check(to.length() <= SlicePowers.REACH.ashvins + 0.6, "the place he is sent to lies within reach (%.1f m)" % to.length())
	lv.gifts.aim.ok = true
	lv.gifts.aim.fixed = p
	lv.gifts.aim.dir = to.normalized()
	lv.gifts.aim.spot = p
	lv.gifts._cast(h)
	if lv.gifts._twin_goal.distance_to(p) > 0.7:
		print("    aimed at %s, goes to %s" % [p, lv.gifts._twin_goal])
	for i in 60:
		await t._frames(3)
		if _flat(lv.gifts.twin.position, p) < 0.6:
			break
	lv.gifts.aim.fixed = Vector3.INF
	print("    sent to %s, stands at %s, goal %s foe %s, he %s" % [p, lv.gifts.twin.position, lv.gifts._twin_goal, lv.gifts._twin_foe, h.position])


func _change() -> void:
	lv.gifts.wait.clear()
	await _press("s_gift", 2)
	await t._frames(4)


func _turn(id: String) -> void:
	var x := _x(id)
	await _go(x.out(Vector3(0, 0, 1.3)), 0.5)
	if h.position.distance_to(x.position) > 1.9:
		print("    before the wheel %s at %s; twin %s" % [id, h.position, lv.gifts.twin.position if is_instance_valid(lv.gifts.twin) else "gone"])
	await _press("s_interact")
	if not x.on:
		print("    the wheel %s stands still: he at %.2f m, input %s, tip %s, stage %s, story %s, pressed %s" % [id, h.position.distance_to(x.position), h.input_enabled, lv.tip, lv.stage, lv.in_scene(), Input.is_action_pressed("s_interact")])
	await t._frames(3)


## Everything before the step `id` is taken as done, so that each court can be tried by itself (part=twin court=2).
func _ahead(id: String) -> void:
	if not "ashvins" in lv.gifts.have:
		lv.gifts.have.append("ashvins")
	for m in lv.missions:
		if m.id == id:
			break
		for x in lv.extras:
			if m.id in x.d.get("opens", []):
				x.finish()
		if not m.done:
			for d in m.foes():
				d.queue_free()
			m._finish()
	await t._frames(90)


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.max_hp = 99999.0
	h.hp = 99999.0
	lv.using_pad = false
	var court := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("court="):
			court = a.trim_prefix("court=")
	if court == "":
		for id in ["t_closed", "watch", "altar"]:
			await _do(_m(id))
		Input.action_release("s_interact")
		t._check("ashvins" in lv.gifts.have, "the altar lends him the twin")
	if court == "b":
		await _barred()
		return
	if court == "by":
		await _by()
		return
	if court == "stuck":
		await _stuck()
		return
	if court == "news":
		await _news()
		return
	if court == "film":
		await _arrival()
		return
	if court == "turn":
		await _own_turn()
		return
	for c in [["1", "waiting", _first], ["g", "galleries", _galleries], ["2", "changing", _second], ["3", "moment", _third], ["4", "guards", _last]]:
		if court == c[0]:
			await _ahead(c[1])
			await _put(_m(c[1])._at(_m(c[1]).d.entry) if c[0] != "4" else Vector3(0, 0, 100))
		elif court == "": # the fights and the key between the courts
			await _ahead(c[1])
		if court in ["", c[0]]:
			await c[2].call()
	print("    set down %d times" % _carried)


func _first() -> void:
	await _go(_x("a1").position, 0.5)
	t._check(_x("a1").on, "the plate gives way beneath him")
	await t._frames(60)
	t._check(_x("as1").on, "and the bars sink")
	await _go(_x("a1").position + Vector3(2.4, 0, 0), 0.6)
	await t._frames(90)
	t._check(not _x("as1").on, "they rise again when he leaves it")
	await _send(_x("a1").position)
	await t._frames(50)
	t._check(_x("as1").on, "the twin holds the plate")
	t._check(lv.gifts.label() == "Call him back", "the screen says what the button does now: %s" % lv.gifts.label())
	var gr := _x("grows")
	gr._stuck = 61.0
	await t._frames(5)
	t._check(gr._said == 1, "after a minute without progress he gets a hint")
	await _change()
	t._check(not is_instance_valid(lv.gifts.twin), "at his first step he comes back when he is called again")
	await _send(_x("a1").position)
	await t._frames(50)
	await _turn("aw1")
	t._check(_x("aw1").on, "the first wheel is turned")
	await _go(_x("a2").position, 0.5)
	await t._frames(50)
	await _send(_x("a3").position)
	t._check(_x("a3").on, "from the plate he sends him into the shrine, onto the plate there")
	await _turn("aw2")
	t._check(_x("aw2").on and _m("waiting").done, "the second wheel is turned: the first court is done")
	await t._frames(30)
	t._check(lv.gifts.grown("ashvins") == 2, "the twin has learned to change places")


## Along the galleries: over the fallen drums he jumps.
func _along(x: SliceExtra, u: float, storey: int) -> void:
	for i in 500:
		var now: float = x.u_of(h.position)
		if absf(now - u) < 0.35 and absf(h.position.y - x.position.y - [4.2, 8.2][storey]) < 0.6:
			break
		_steer(x.out(x.at_(u, 0)))
		if h.mover.state == "ground" and now > 13.2 and now < 18.6 and absf(u - now) > 1.0 and (storey == 1 or now < 16.2 or u < now):
			await _press("s_jump", 14)
		await t._frames(2)
	_stop()
	await t._frames(10)
	t._check(absf(x.u_of(h.position) - u) < 1.2, "he comes to %.0f m on storey %d (is at %s)" % [u, storey, h.position - x.position])


## The foot of the galleries' stair: what the first bars stand round.
func _stair() -> Vector3:
	var g := _x("gallery")
	var q: Vector3 = g.out(g.at_(3.0, 0.0, 2.5))
	return lv.ground([q.x, q.z])


func _galleries() -> void:
	var g := _x("gallery")
	if h.position.x > 14.0: # from the first court: back to the road, then as the marker leads, to the foot of the broad steps
		await _go(lv.ground([1.0, 42.0]), 1.0)
	await _go(_m("galleries")._at(_m("galleries").d.entry), 0.8)
	for i in 300: # up the broad steps to the head of the stair, then along
		if h.position.y > g.position.y + 4.0:
			break
		_steer(g.out(g.at_(8.0 if g.u_of(h.position) > 4.4 and absf(h.position.x - g.position.x) < 1.0 else 5.0)))
		await t._frames(2)
	_stop()
	t._check(h.position.y > g.position.y + 4.0, "up the stair")
	t._check(lv.views.now.get("look") == "stage", "the picture turns to the side")
	await t._frames(120)
	print("    camera %s looks %s, he is at %s, views %s" % [lv.cam.global_position, -lv.cam.global_basis.z, h.position, lv.views.now])
	await _send(_x("pl1").position)
	await t._frames(40)
	await _along(g, 24.5, 1)
	await _change()
	t._check(_x("pu1").on, "the twin stands above, Angada below")
	await _along(g, 27.0, 0)
	await _change()
	t._check(_x("pl2").on, "and changed again")
	await _along(g, 32.3, 1)
	await _press("s_interact")
	await t._frames(5)
	t._check(_x("gw").on and _m("galleries").done, "the wheel at the end is turned")


func _second() -> void:
	# running is too slow
	await _go(_x("bt1").out(Vector3(0, 0, 1.3)), 0.5)
	await _press("s_interact")
	var began := lv.elapsed
	for i in 400:
		if h.position.distance_to(_x("bs1").out(Vector3(0, 0, 1.0))) < 1.0 or lv.elapsed - began > 6.0:
			break
		_steer(_x("bs1").out(Vector3(0, 0, 3.4 if h.position.distance_to(_x("bs1").position) > 4.2 else 1.0)))
		await t._frames(2)
	_stop()
	t._check(h.position.distance_to(_x("bs1").position) > 2.0, "whoever only runs stands before closed bars (%.1f s)" % (lv.elapsed - began))
	await t._frames(60)
	await _go(_x("bs1").out(Vector3(0, 0, 4.5)), 0.6)
	await _send(_x("bs1").out(Vector3(0, 0, 3.4)))
	await _turn("bt1")
	await _change()
	await _go(_x("bs1").out(Vector3(0, 0, 1.0)), 0.6)
	await _turn("bw1")
	t._check(_x("bw1").on, "he waits there, they change, the wheel is turned")
	await t._frames(200)
	var c := _x("cart")
	await _go(c.handle(0), 0.5)
	Input.action_press("s_interact")
	await t._frames(60)
	Input.action_release("s_interact")
	t._check(c.gone == 0.0, "one alone does not move the cart")
	await _send(c.handle(1))
	Input.action_press("s_interact")
	await t._frames(300)
	Input.action_release("s_interact")
	t._check(c.on, "two push it to its end (%.1f of %.1f m)" % [c.gone, c.long])
	await _go(_x("bs2").out(Vector3(0, 0, 4.5)), 0.6)
	await _send(_x("bs2").out(Vector3(0, 0, 3.4)))
	await _climb_ledge()
	await _turn("bt2")
	await _change()
	await _go(_x("bs2").out(Vector3(0, 0, 1.0)), 0.6)
	await _turn("bu")
	t._check(_x("bs3").on or _x("bu").on, "the wheel inside opens the shrine on the ledge")
	await _change()
	t._check(h.position.y > _x("bs2").position.y + 2.0, "and he is up there again in one breath")
	await _go(_x("bs3").out(Vector3(0, 0, 1.0)), 0.6)
	await _turn("bw2")
	t._check(_m("changing").done, "the second court is done")
	await t._frames(30)
	t._check(lv.gifts.grown("ashvins") == 3, "the twin strikes when he strikes")


## With the twin before the shrine he cannot push the cart as well: it is moved first.
func _climb_ledge() -> void:
	var c := _x("cart")
	await _go(Vector3(c.position.x, 0, c.position.z) + c.way * (c.long + 0.0) + Vector3(-0.7, 0, -0.7) * 4.0, 0.6)
	for i in 160: # onto the cart, and from it onto the ledge
		var to: Vector3 = c.position + c.way * c.long if h.position.y < c.position.y + 2.3 else _x("bs3").out(Vector3(0, 0, 3.6))
		if h.position.y > c.position.y + 4.5 and _flat(h.position, to) < 0.8:
			break
		_steer(to)
		if h.mover.state == "ground" and h.position.y < c.position.y + 4.5 and _flat(h.position, to) < (3.6 if h.position.y < c.position.y + 2.3 else 99.0):
			await _press("s_jump", 14)
		await t._frames(2)
	_stop()
	t._check(h.position.y > c.position.y + 4.5, "over the cart up on the ledge (at %s)" % h.position)


func _third() -> void:
	await _go(_x("g1").out(Vector3(0, 0, 1.4)), 0.5)
	await _press("s_attack")
	await t._frames(60)
	t._check(not _x("g1").on, "one gong alone is not enough")
	await _go(_x("g1").out(Vector3(0, 0, 3.0)), 0.6) # back from the gong first: the straight line to the lift runs through its post, and the blow may have carried him between post and disc
	await _go(lv.pieces.of("lift").at, 0.4)
	await _send(_x("cp").position)
	await t._frames(170)
	t._check(h.position.y > _x("cb").position.y + 3.9, "the pillar carries him up while the twin stands on the plate")
	await _line(_x("g2").out(Vector3(0, 0, 1.5)), 0.5)
	await _strike("g2")
	t._check(_x("g1").on and _x("g2").on, "both sound in the same moment")
	await _via(_x("cs").out(Vector3(0, 0, 3.4)), _x("ct").out(Vector3(0, 0, 1.3)))
	await _turn("ct")
	await _change()
	await _go(_x("cs").out(Vector3(0, 0, 1.3)), 0.5)
	await _strike("g4")
	t._check(_x("g3").on and _x("g4").on and _m("moment").done, "hold, change, strike: the third court is done")


func _last() -> void:
	await _do(_m("guards"))
	await t._frames(60) # their leader comes at once; he is beaten by the honest robot (part=honest), here it is about the two at the door
	for d in h.level.demons.duplicate():
		if is_instance_valid(d) and not d.dead:
			d.take_hit(d.hp * 30.0 + 1, h.position)
	await t._frames(60)
	for d in h.level.demons.duplicate():
		if is_instance_valid(d):
			print("    still there: %s %s %s %s" % [d.kind, d.group, d.state, d.hp])
			d.queue_free()
	h.level.demons.clear()
	if _m("robber"):
		_m("robber").done = true
	await _go(_x("great").out(Vector3(-1.75, 0, 2.2)), 0.5)
	Input.action_press("s_interact")
	await t._frames(150)
	Input.action_release("s_interact")
	t._check(not _x("great").on, "one alone does not move the door")
	await _send(_x("great").out(Vector3(1.75, 0, 1.4)))
	Input.action_press("s_interact")
	await t._frames(200)
	Input.action_release("s_interact")
	t._check(_m("door").done, "two open it")
	await _do(_m("t_found"))
	t._check(_m("t_found").done, "Laghu and Chapala are found")
	for i in 600:
		if lv.stage == "won":
			break
		await t._frames(2)
	t._check(lv.stage == "won", "the level ends")


## He leaves the twin at p and goes to q.
func _via(p: Vector3, q: Vector3) -> void:
	await _go(p + (q - p).normalized() * 3.0, 0.8)
	await _send(p)
	await _go(q, 0.6)


func _strike(gong: String) -> void:
	var g := _x(gong).position
	h.facing = atan2(g.x - h.position.x, g.z - h.position.z)
	await _press("s_attack")
	await t._frames(50)


## A film of the way in (court=film, with a picture): up the road, over the paving to the lit steps, up into the side view.
func _arrival() -> void:
	await _ahead("galleries")
	await t._frames(460) # the bars sink
	await _put(lv.ground([0.0, 35.0]))
	lv.snap_camera()
	await t._frames(90)
	var g := _x("gallery")
	_every = 5
	_rolling = true
	_reel()
	await _line(lv.ground([0.5, 43.0]), 0.8)
	var foot := _m("galleries")._at(_m("galleries").d.entry)
	await _line(foot, 0.7)
	for i in 300: # up the broad steps to the head of the stair, then along
		if h.position.y > g.position.y + 4.0:
			break
		_steer(g.out(g.at_(8.0 if g.u_of(h.position) > 4.4 and absf(h.position.x - g.position.x) < 1.0 else 5.0)))
		await t._frames(2)
	_stop()
	await t._frames(150)
	await _send(_x("pl1").position)
	await t._frames(60)
	await _along(g, 12.0, 0)
	await t._frames(40)
	_rolling = false
	await t._frames(12)


## The player's own turn of the picture (court=turn): the right stick turns it at most 30 degrees, gently, the keys go
## with it, it drifts back, and it is off while a power is aimed, in the side view and with the setting off.
func _own_turn() -> void:
	await _ahead("galleries")
	await _put(lv.ground([0.0, 30.0]))
	lv.using_pad = true
	await t._frames(60)
	var gz: SliceGaze = lv.gaze
	var before: Vector3 = -lv.cam.global_basis.z
	var fastest := 0.0
	Input.action_press("s_aim_right", 1.0)
	for i in 120:
		var was := gz.turn
		await t._frames(1)
		fastest = maxf(fastest, absf(rad_to_deg(gz.turn - was)) * 60.0)
	var now: Vector3 = -lv.cam.global_basis.z
	var turned := rad_to_deg(Vector2(before.x, before.z).angle_to(Vector2(now.x, now.z)))
	t._check(absf(absf(turned) - 30.0) < 1.5, "the right stick turns the picture 30 degrees and no more (%.1f)" % turned)
	t._check(now.cross(before).y > 0.0, "stick to the right: he looks to the right (%.2f)" % now.cross(before).y)
	t._check(fastest < 75.0, "gently: %.0f degrees a second at its fastest" % fastest)
	t._check(lv.views.ahead().dot(Vector3(now.x, 0, now.z).normalized()) > 0.999, "the keys go with the picture: up is still up")
	var mid := lv.cam.unproject_position(h.global_position + Vector3(0, 1, 0)) / Vector2(t.get_viewport().get_visible_rect().size)
	t._check(absf(mid.x - 0.5) < 0.12, "Angada stays in the middle of the picture (%.2f)" % mid.x)
	Input.action_press("s_gift")
	await t._frames(50)
	t._check(absf(rad_to_deg(gz.turn)) < 12.0, "while the god's gift is aimed the stick is the gift's: the picture goes back (%.1f)" % rad_to_deg(gz.turn))
	Input.action_release("s_gift")
	await t._frames(30)
	lv.gifts.aim.fixed = Vector3.INF
	Input.action_release("s_aim_right")
	await t._frames(200)
	t._check(absf(gz.turn) < 0.001, "let go, it drifts back to the usual picture (%.2f degrees left)" % rad_to_deg(gz.turn))
	SliceGaze.on = false
	Input.action_press("s_aim_left", 1.0)
	await t._frames(60)
	t._check(gz.turn == 0.0, "switched off in the settings, the stick does not turn it")
	SliceGaze.on = true
	Input.action_release("s_aim_left")
	# in the side view of the galleries it stays as it is
	var g := _x("gallery")
	var q: Vector3 = g.out(g.at_(8.0, g.LOW))
	h.position = q
	h.mover.place(q)
	lv.views._by_hand = true
	await t._frames(200)
	t._check(lv.views.now.get("look") == "stage", "in the galleries the picture is the side view (%s)" % lv.views.now.get("look", "-"))
	Input.action_press("s_aim_right", 1.0)
	await t._frames(60)
	t._check(gz.turn == 0.0, "and there the stick does not turn it")
	Input.action_release("s_aim_right")
	lv.using_pad = false


## Can the galleries be passed by (court=by)? The real Angada, without the twin, runs and jumps at them from all
## round: from the slope behind, from the way out, from the road. He may not get past the first leaves, nor to the wheel.
## And set down behind the last leaves, as if he had dropped in from the roof, he still does not reach the wheel.
func _by() -> void:
	await _ahead("galleries")
	var g := _x("gallery")
	var wheel: Vector3 = _x("gw").position
	var top: Vector3 = g.out(g.at_(38.4, g.HIGH))
	var from: Array = []
	for a in 12:
		from.append(lv.ground([g.position.x + sin(a * TAU / 12) * 27.0, g.position.z + cos(a * TAU / 12) * 27.0]))
	for u in [4.0, 12.0, 20.0, 28.0, 36.0]: # close behind its back wall, and before its front
		for z in [-7.5, 5.0]:
			var q: Vector3 = g.out(g.at_(u, 0, z))
			from.append(lv.ground([q.x, q.z]))
	for u in [41.5, 43.0]: # under its way out
		var q: Vector3 = g.out(g.at_(u, 0, 0))
		from.append(lv.ground([q.x, q.z]))
	var past := 0
	var roof := 0
	var best := 0.0
	for q: Vector3 in from:
		for aim: Vector3 in [wheel, top]:
			await _put(q)
			var high := 0.0
			for i in 260:
				_steer(aim)
				if i % 14 in [0, 4]:
					Input.action_press("s_jump")
				else:
					Input.action_release("s_jump")
				if i % 50 == 25:
					Input.action_press("s_dodge")
				else:
					Input.action_release("s_dodge")
				await t._frames(2)
				var u: float = g.u_of(h.position)
				var up: float = h.position.y - g.position.y
				var inside: bool = absf((h.position - g.position).rotated(Vector3.UP, -g.yaw).z) < 2.0
				high = maxf(high, up)
				if OS.has_environment("BY_LOG") and i % 6 == 0 and from.find(q) == 15 and i > 50 and i < 130:
					print("      %d %s %s off %s tied %s holds %s view %s" % [i, h.position, h.mover.state, lv.limits.off, h.mover.tied, lv.rock_holds(h.mover.pos), lv.views.now.get("look", "-")])
				if inside and h.mover.grounded() and up > g.LOW - 0.3 and up < g.ROOF and u > 21.6 and u < 39.2:
					past += 1
					print("    PAST the leaves from %s: at %.1f m, %.1f up" % [q, u, up])
					break
				if up > g.ROOF and h.mover.grounded() and absf(u - 20.0) < 20.0 and inside:
					roof += 1
					print("    on the roof from %s (at %.1f m)" % [q, u])
					break
			best = maxf(best, high)
			_stop()
			Input.action_release("s_jump")
			Input.action_release("s_dodge")
	t._check(past == 0, "from %d places round the galleries nobody gets past their leaves without the twin (%d did; highest %.1f m)" % [from.size(), past, best])
	t._check(roof == 0, "and nobody gets onto their roof (%d did)" % roof)
	t._check(not _x("gw").on, "the wheel is not turned")
	# dropped in behind the last leaves
	_stop()
	h.position = top
	h.mover.place(top)
	await t._frames(20)
	t._check(absf(h.position.y - top.y) < 0.6, "he stands on the upper floor behind the last leaves (%s)" % h.position)
	for i in 200:
		_steer(wheel)
		if i % 20 == 0:
			Input.action_press("s_interact")
		else:
			Input.action_release("s_interact")
		await t._frames(2)
	_stop()
	Input.action_release("s_interact")
	t._check(not _x("gw").on and g.u_of(h.position) > 35.5, "set down behind the last leaves he does not come to the wheel: they give way to nobody from behind (he is at %.1f m)" % g.u_of(h.position))


## Somebody who goes to a later court first (court=b): its bars keep him out from every side, running and jumping,
## the screen says why, the twin is not sent through, and when its turn comes the bars sink and the way is free.
func _barred() -> void:
	await _ahead("waiting")
	for c in [["barsC", "moment", "changing"], ["barsB", "changing", "galleries"], ["barsG", "galleries", "waiting"]]:
		var x := _x(c[0])
		var m := _m(c[1])
		var mid := m._at(m.d.area) if c[0] != "barsG" else _stair()
		var before := x.position + (x.position - mid).normalized() * 8.0
		before = lv.ground([before.x, before.z])
		var from: Array = [before]
		if c[0] != "barsG":
			for a in 8:
				from.append(lv.ground([mid.x + sin(a * TAU / 8) * 30.0, mid.z + cos(a * TAU / 8) * 30.0]))
		var held := true
		for q: Vector3 in from:
			await _put(q)
			for i in 70:
				_steer(mid)
				if i % 12 in [0, 3]:
					Input.action_press("s_jump")
				else:
					Input.action_release("s_jump")
				var was := h.position
				await t._frames(3)
				if held and x.crossed(q, h.position) and not x.crossed(q, was):
					print("    through: %s -> %s, %s, vel %s" % [was, h.position, h.mover.state, h.mover.vel])
					break
			Input.action_release("s_jump")
			_stop()
			if x.crossed(q, h.position):
				held = false
				print("    from %s he came to %s" % [q, h.position])
		t._check(held, "%s: running and jumping from %d sides, he stays outside" % [c[0], from.size()])
		await _put(before)
		lv.hud._toast_line = ""
		x._told = false
		await _line(x.position, 2.5)
		await t._frames(10)
		t._check(lv.hud._toast_line == x.d.why, "%s: the screen says why it is shut: %s" % [c[0], lv.hud._toast_line])
		var inside := x.position + (mid - x.position).normalized() * 4.0
		(lv.gifts as SlicePowers).aim.id = "ashvins"
		lv.gifts.aim.fixed = inside
		lv.gifts._plan_ashvins(h)
		t._check(not lv.gifts.aim.ok, "%s: the twin is not sent through the bars (%s)" % [c[0], lv.gifts.why])
		lv.gifts.aim.fixed = Vector3.INF
	for c in [["barsG", "galleries"], ["barsB", "changing"], ["barsC", "moment"]]:
		var x := _x(c[0])
		var m := _m(c[1])
		var mid := m._at(m.d.area) if c[0] != "barsG" else _stair()
		await _put(lv.ground([0.0, 60.0]))
		await _ahead(c[1])
		await t._frames(420)
		t._check(x.on and not x._move.visible, "%s: its turn has come, the bars are gone" % c[0])
		var before := x.position + (x.position - mid).normalized() * 6.0
		await _put(lv.ground([before.x, before.z]))
		var inside := x.position + (mid - x.position).normalized() * 4.0
		await _line(inside, 1.2)
		t._check(_flat(h.position, inside) < 1.5, "%s: he walks in through the gate" % c[0])


## Nobody gets stuck (court=stuck): set down in tight places round the galleries and the bars, before and after the
## galleries are passed, he walks at least 14 m away in some direction. Reddy stood shut in at (-19, 74) in First Feel 4.
func _stuck() -> void:
	var shut := 0
	var n := 0
	for state in ["galleries", "changing"]:
		await _ahead(state)
		await t._frames(460) # the bars of the next court sink
		var g := _x("gallery")
		var from: Array = []
		for u in range(-6, 49, 4):
			for z in [-9.0, -6.0, -3.6, 3.6, 6.0]:
				var q: Vector3 = g.out(g.at_(float(u), 0, z))
				from.append(lv.ground([q.x, q.z]))
		for q in [[19, 74], [-19, 74], [17, 89], [17, 46], [8, 89], [5.6, 47], [15.5, 47]]:
			from.append(lv.ground(q))
		for id in ["barsG", "barsB", "barsC"]: # both sides of every run of bars
			for r in _x(id).d.runs:
				var a := Vector2(r[0], r[1])
				var b := Vector2(r[2], r[3])
				var side := (b - a).orthogonal().normalized() * 1.9
				for k in [0.08, 0.5, 0.92]:
					for sgn in [-1.0, 1.0]:
						var c: Vector2 = a.lerp(b, k) + side * sgn
						from.append(lv.ground([c.x, c.y]))
		for q: Vector3 in from:
			n += 1
			var best := 0.0
			for a in 8:
				await _put(q)
				await t._frames(6)
				var start := h.position
				var dir := Vector3(sin(a * TAU / 8), 0, cos(a * TAU / 8))
				for i in 220:
					_steer(start + dir * 40.0)
					if i % 14 == 0:
						Input.action_press("s_jump")
					else:
						Input.action_release("s_jump")
					await t._frames(2)
					best = maxf(best, _flat(h.position, start))
					if best >= 14.0:
						break
				_stop()
				Input.action_release("s_jump")
				if best >= 14.0:
					break
			if best < 14.0:
				shut += 1
				print("    SHUT IN at %s (%s done): he gets only %.1f m away" % [q, state, best])
	t._check(shut == 0, "set down in %d tight places round the galleries and the bars he always walks free (%d shut in)" % [n, shut])


## A power grows (court=news): the card names the button and the new deed, the strip of moves keeps clear of the god's
## sign, and the card and the ring go when he has done it once.
func _news() -> void:
	await t._frames(90)
	_shots = "shots" in OS.get_cmdline_user_args()
	if _shots: # a film of it: `court=news shots` with a picture
		DirAccess.make_dir_recursive_absolute("res://shots/walk")
		await _put(_m("waiting")._at(_m("waiting").d.entry))
		lv.snap_camera()
		await t._frames(60)
		_every = 6
		_rolling = true
		_reel()
	await _ahead("galleries") # the first court is solved: the twin's second step
	await t._frames(30)
	var news: SliceGiftNews = lv.gifts.news
	t._check(lv.gifts.grown("ashvins") == 2 and news != null and news.waits("ashvins"), "the twin learns to change places, and a card waits to say so")
	await t._frames(90)
	t._check(news.up() and news.alpha > 0.9, "the card is up: the button and what it does now")
	if _shots:
		await t._frames(150)
	await _send(h.position + Vector3(4, 0, 4))
	await t._frames(90 if _shots else 30)
	t._check(news.waits("ashvins"), "sending the twin is not the new deed: the ring stays")
	await _change()
	await t._frames(120)
	t._check(not news.waits("ashvins") and not news.up(), "he changes places once: card and ring are gone")
