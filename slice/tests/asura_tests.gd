extends "res://slice/tests/march_tests.gd"
## The giant of The Sleeping Asura, asked all three questions by a robot with real rain:
## part=own file=asura_tests level=rw_sleeping_asura [from=0..2]

var b: SliceBoss
var hurt := 0.0


func _parts() -> Array:
	return ["hand"] if "hand" in OS.get_cmdline_user_args() else ["asura"]


## The last of the puzzle: rain fills his palm, the fist closes, Angada goes over it.
func _hand() -> void:
	var x = extra("sleeper")
	x.done_ = {"hollow": true, "roots": true}
	lv.gifts.grow("varuna", 3)
	lv.stand_at(Vector3(0, 0, 90.0))
	await wait(1.0)
	for i in 150:
		if x.fist >= 1.0:
			break
		await rain(true, x._hand.position)
		await wait(0.1)
	await rain(false)
	t._check(x.fist >= 1.0, "rain fills the hand, it closes (hero at z %.1f)" % h.position.z)
	point(Vector3.INF)
	for i in 600:
		var a: Vector3 = lv.views.ahead()
		var go := Vector3(-h.position.x * 0.5, 0, 1).normalized()
		stick(Vector2(go.dot(lv.views.right()), go.dot(a)))
		if h.position.z > 90.9 and h.position.z < 91.6 or h.position.z > 98.6 and h.position.z < 99.0:
			press("s_jump")
		elif h.mover.state == "ground":
			press("s_jump", false)
		await wait(1.0 / 60.0)
		if h.position.z > 103.0:
			break
	press("s_jump", false)
	stick(Vector2.ZERO)
	t._check(h.position.z > 102.0, "over the fist to the other side (z %.1f, y %.1f)" % [h.position.z, h.position.y])


func _keep() -> void: # he shall see the end of it, but we count what it cost him
	if h.hp < h.max_hp:
		hurt += h.max_hp - h.hp
		h.hp = h.max_hp


## The rain, led by the held button to a place.
func rain(on: bool, p := Vector3.INF) -> void:
	if p != Vector3.INF:
		point(p)
	if on and not Input.is_action_pressed("s_attack"):
		press("s_gift")
		await wait(0.05)
		press("s_gift", false)
		await wait(0.05)
		press("s_attack")
	elif not on:
		press("s_attack", false)


func beside(far: float, turn := 0.0) -> Vector3:
	var out := ((h.position - b.position) * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, turn)
	var p := b.position + out * far
	p.y = lv.height_at(p.x, p.z)
	return p


func put(p: Vector3) -> void:
	h.mover.pos = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
	h.position = h.mover.pos


func _asura() -> void:
	for x in lv.extras:
		if x.id == "sleeper":
			x._gone()
			x._lay(true)
	var from := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("from="):
			from = int(a.substr(5))
	lv.gifts.grow("varuna", 3)
	lv.stand_at(Vector3(0, 0, 76))
	lv.arena.reached = from
	t._check(await until(func(): return lv.boss != null, 20.0), "he comes")
	b = lv.boss
	await until(func(): return b.state not in ["dormant", "emerge"], 20.0)
	h.input_enabled = true
	print("  grown ", lv.gifts.grown("varuna"), " state ", b.state, " at ", b.position)
	for part in range(from, 3):
		var ok: bool = await [_print, _roots, _ring][part].call()
		t._check(ok, "stage %d answered (%.0f damage taken)" % [part + 1, hurt])
		hurt = 0.0
		if not ok:
			print("  state ", b.state, " hp ", b.hp / b.max_hp, " stage ", b.stage, " roots ", b.get("_root"), " wet ", b.get("_wet"))
			return
	t._check(await until(func(): return "boss" in lv.camps_broken, 12.0), "he is dead and the level goes on")


## Stage 1: soak the ground, stand on it, step away when his foot comes.
func _print() -> bool:
	var sinks := 0
	var was := ""
	lv.using_pad = true
	for i in 500:
		_keep()
		if b.dead or b.stage > 0:
			print("  sunk %d times, %.0f s" % [sinks, i * 0.1])
			await rain(false)
			return true
		var now: String = b.state
		if now == "rest":
			if was != "rest":
				sinks += 1
				await rain(false)
				print("  sunk, hp ", snappedf(b.hp / b.max_hp, 0.01))
			put(b.target_pos + (b.target_pos - b.position).normalized() * 1.6)
			point(b.target_pos)
			await tap("s_attack", 0.08)
			await wait(0.2)
		else:
			await rain(true, h.position)
			if b.state == "trample" and b.target_pos.distance_to(h.position) < 5.0 and b.st_t > b.wind * 0.6:
				put(b.target_pos + (h.position - b.position).normalized() * 6.0)
			await wait(0.1)
		was = now
	await rain(false)
	return false


func _climb() -> void:
	var g := b as SliceGiant
	for i in 700:
		_keep()
		if g.dead or not is_instance_valid(g):
			return
		if not g.rider:
			if g.state != "rest":
				return
			if g._may_climb(h):
				var it := g._nearest(h.position + Vector3(0, 1.1, 0))
				put(g.hide.spot(it[0][0], it[0][1], it[0][2]) + (h.position - g.position).normalized() * 0.4)
				await tap("s_interact")
		else:
			if g._shake < SliceGiant.WARN:
				press("s_attack", false)
				press("s_interact")
			else:
				press("s_interact", false)
				var there: bool = g.scar().distance_to(h.position + g._up) < SliceGiant.REACH * 0.8
				if there and g._stab < 0.0:
					press("s_attack", g._charge < SliceGiant.DRAWN)
				else:
					press("s_attack", false)
					stick(g.guide())
			await wait(1.0 / 60.0)
			continue
		await wait(0.05)


## The stick on his back: right and up as he sees them.
func stick(d: Vector2) -> void:
	for q in [["s_right", d.x], ["s_left", -d.x], ["s_up", d.y], ["s_down", -d.y]]:
		if q[1] > 0.1:
			Input.action_press(q[0], minf(1.0, q[1]))
		else:
			Input.action_release(q[0])


func _question(ask: Callable, stage: int) -> bool:
	var holds := 0
	for i in 600:
		_keep()
		if b.dead or b.stage > stage:
			await rain(false)
			print("  held %d times" % holds)
			return true
		if b.state == "rest":
			holds += 1
			await rain(false)
			print("  held at %.0f s, hp %.2f" % [i * 0.1, b.hp / b.max_hp])
			await _climb()
			for a in ["s_attack", "s_interact"]:
				press(a, false)
			stick(Vector2.ZERO)
			print("  off him: ", b.state, " hp ", snappedf(b.hp / b.max_hp, 0.01))
			await until(func(): return b.state != "rest" and not b.rider, 12.0)
		else:
			await ask.call(i)
			await wait(0.1)
	await rain(false)
	return false


func _roots() -> bool:
	return await _question(func(i):
		put(beside(9.0, 0.03))
		await rain(true, b.position), 1)


## Once round him in about eleven seconds, as a player runs who keeps the cloud a little ahead.
func _ring() -> bool:
	return await _question(func(i):
		var turn: float = i * 0.075
		var spot := func(k: float, far: float) -> Vector3: return b.position + Vector3(sin(k), 0, cos(k)) * far
		put(spot.call(turn, 7.5))
		await rain(true, spot.call(turn + 0.5, 6.0)), 2)
