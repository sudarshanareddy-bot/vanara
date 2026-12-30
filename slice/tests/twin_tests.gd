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
	for c in [["1", "waiting", _first], ["g", "galleries", _galleries], ["2", "changing", _second], ["3", "moment", _third], ["4", "guards", _last]]:
		if court == c[0]:
			await _ahead(c[1])
			await _put(_m(c[1])._at(_m(c[1]).d.entry) if c[0] != "4" else Vector3(0, 0, 100))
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
	await _line(g.out(g.at_(-1.0)), 0.6)
	for i in 200:
		if h.position.y > g.position.y + 4.0:
			break
		_steer(g.out(g.at_(8.0)))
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
