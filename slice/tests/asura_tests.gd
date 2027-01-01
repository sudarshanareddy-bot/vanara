extends "res://slice/tests/march_tests.gd"
## The giant of The Sleeping Asura, asked all three questions by a robot with real rain:
## part=own file=asura_tests level=rw_sleeping_asura [from=0..2]

var b: SliceBoss
var hurt := 0.0


func _parts() -> Array:
	for p in ["hand", "whole", "pics"]:
		if p in OS.get_cmdline_user_args():
			return [p]
	return ["asura"]


## The level as a player goes through it, from the first step to the last picture. Only the long ways on foot are cut short.
func _whole() -> void:
	await whole()


func whole() -> void:
	w = SliceWind.of(lv)
	h.max_hp = 99999.0
	h.hp = h.max_hp
	lv.using_pad = true
	var x = extra("sleeper")
	await wait(4.0)
	beside_(0, 20)
	await beat("trackers")
	beside_(0, 36)
	await until(func(): return lv.demons.any(func(e): return is_instance_valid(e) and e.group == "feeders"), 8.0)
	await beat("feeders")
	await scene("tracks", Vector3(0, 0, 53.5))
	# the hollow: rain while he breathes out, then onto the leaf
	beside_(-4.5, 71.6)
	await until(func(): return x.breath < 0.05 and fposmod(x.clock, x.ROUND) > x.IN + x.FULL + x.OUT, 12.0)
	await rain(true, x._place(x.NICHE.x, x.NICHE.y, 0))
	await wait(0.4)
	await rain(false)
	point(Vector3.INF)
	await until(func(): return x.water > 0.6, 4.0)
	await walk_to(Vector3(-4.5, 0, 73.5), 3.0, true)
	stick(Vector2.ZERO)
	await until(func(): return x.breath > 0.98, 14.0)
	print("  on the leaf: y %.1f %s" % [h.position.y, x.report()])
	await walk_to(Vector3(-4.5, 0, 79.0), 4.0, true)
	t._check(done("shoulder_step"), "the leaf has carried him up")
	# the roots: rain, climb, hang still while he holds his breath
	beside_(4.5, 80.5)
	await rain(true, x._place(x.VINES, 14.5, 0))
	await wait(0.5)
	await rain(false)
	point(Vector3.INF)
	await until(func(): return x.life > 0.9, 5.0)
	for i in 2400:
		if done("flank_step"):
			break
		var still_: bool = x._held > 0.0
		var go := Vector3(clampf(4.5 - h.position.x, -0.5, 0.5), 0, 1.0)
		stick(Vector2.ZERO if still_ else Vector2(go.dot(lv.views.right()), go.dot(lv.views.ahead())))
		await wait(1.0 / 60.0)
	stick(Vector2.ZERO)
	t._check(done("flank_step"), "the roots carry him, hanging still twice (at %s)" % h.position.snappedf(0.1))
	await _hand()
	await scene("wakes", Vector3(0, 0, 103.6))
	t._check(await until(func(): return lv.boss != null, 20.0), "he comes")
	b = lv.boss
	await until(func(): return b.state not in ["dormant", "emerge"], 25.0)
	h.input_enabled = true
	for part in 3:
		t._check(await [_print, _roots, _ring][part].call(), "stage %d answered" % (part + 1))
	await scene("one_blow", Vector3.INF)
	var w = extra("last_walk")
	t._check(h.bears == w and w._borne != null, "he has Laghu in his arms")
	var from := h.position
	var began := lv.elapsed
	await walk_to(Vector3(0, 0, 62), 60.0)
	await walk_to(Vector3(0, 0, 29), 60.0)
	print("  carried him from %s to %s in %.0f s, %d of 4 lines said" % [from.snappedf(0.1), h.position.snappedf(0.1), lv.elapsed - began, w._said])
	t._check(w._said == 4, "all is said on the way")
	await walk_to(Vector3(0, 0, 25), 20.0)
	await scene("give_him", Vector3.INF)
	t._check(h.bears == null, "his arms are empty")
	await scene("night", Vector3.INF)
	t._check(await until(func(): return lv.stage == "won", 15.0), "the level ends")


func beside_(x: float, z: float) -> void:
	lv.stand_at(Vector3(x, lv.height_at(x, z), z))


## By the stick, as the picture stands.
func walk_to(p: Vector3, secs: float, hops := false) -> bool:
	for i in int(secs * 60.0):
		var v := (p - h.position) * Vector3(1, 0, 1)
		if v.length() < 0.5:
			break
		v = v.normalized()
		stick(Vector2(v.dot(lv.views.right()), v.dot(lv.views.ahead())))
		if hops:
			press("s_jump", i % 50 < 10)
		await wait(1.0 / 60.0)
	press("s_jump", false)
	stick(Vector2.ZERO)
	return ((p - h.position) * Vector3(1, 0, 1)).length() < 0.6


## Pictures of the real thing, a sheet's worth: pics [after]: each picture of a scene once, and what lies between them. Needs --fixed-fps
## and a picture (xvfb-run); only what is kept is drawn. shots/asura/.
var _shots_n := 0


func _snap(name_: String) -> void:
	if "dry" in OS.get_cmdline_user_args(): # no picture, only whether one could be seen
		_shots_n += 1
		return print("  %s %d black %.1f at %s" % [name_, _shots_n, t.main.hud.fade.color.a, h.position.snappedf(0.1)])
	var ms := Time.get_ticks_msec()
	t.get_viewport().disable_3d = false
	t.main.hud.visible = true
	for i in (45 if name_ == "night" and _shots_n % 9 == 0 else 3): # a fire needs some frames until it burns
		await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/asura/%s_%02d.jpg" % [name_, _shots_n], 0.88)
	t.get_viewport().disable_3d = true
	t.main.hud.visible = false
	_shots_n += 1
	print("  picture %s %d in %.1f s, black %.1f, shot way %d" % [name_, _shots_n, (Time.get_ticks_msec() - ms) / 1000.0, t.main.hud.fade.color.a, lv._shot_way])


func _watch_scene(id: String, at: Vector3) -> void:
	if at != Vector3.INF:
		beside_(at.x, at.z)
	if not await until(func(): return lv.in_scene(), 20.0):
		return print("  he waits in vain for ", id)
	var was := -1
	while not done(id) or lv.in_scene():
		var s: SliceScene = lv.played if is_instance_valid(lv.played) else null
		if s and s.on and s._i != was and s._t > minf(1.9, float(s.d.shots[s._i].secs) * 0.6):
			was = s._i
			if "only" in OS.get_cmdline_user_args() and not was in [0, 1, 3, 6, 9]:
				continue
			await _snap(id)
		await wait(0.05)


func _pics() -> void:
	t.get_viewport().scaling_3d_scale = 0.45
	DirAccess.make_dir_recursive_absolute("res://shots/asura")
	t.get_viewport().disable_3d = true
	h.max_hp = 99999.0
	h.hp = h.max_hp
	h.died.connect(func(_w): print("  HE DIED at %s, stage %s, hp %s" % [h.position, lv.stage, h.max_hp]))
	var x = extra("sleeper")
	if not "after" in OS.get_cmdline_user_args():
		await wait(6.0)
		await _snap("a")
		beside_(0, 33)
		await wait(2.5)
		await _snap("a")
		await beat("feeders")
		beside_(0, 50)
		await wait(1.5)
		await _snap("a")
		await _watch_scene("tracks", Vector3(0, 0, 54))
		for p in [[-3, 68], [-4.5, 71.6], [2, 80], [4.5, 80.5], [0, 90]]:
			beside_(p[0], p[1])
			await wait(2.5)
			await _snap("b")
		x.done_ = {"hollow": true, "roots": true, "hand": true}
		for id in ["shoulder_step", "flank_step"]:
			task(id)._finish()
		await _watch_scene("wakes", Vector3(0, 0, 103.6))
		return
	for m in lv.missions:
		if m.id == "one_blow":
			break
		for e in m.foes():
			if is_instance_valid(e):
				e.die(Vector3.UP)
		m._finish()
	x._gone()
	x._lay(true)
	beside_(0, 78)
	await until(func(): return lv.boss != null, 20.0)
	b = lv.boss
	for i in 3:
		for k in 26:
			_keep()
			await wait(0.1)
		await _snap("c")
	await until(func(): return b.state not in ["dormant", "emerge"], 20.0)
	for s in 3:
		if s > 0:
			b._turn_stage()
		for i in 70:
			_keep()
			await wait(0.1)
		await _snap("d%d" % (s + 1))
	b._to_his_knees()
	await wait(2.0)
	await _snap("e")
	press("s_attack", false)
	await _watch_scene("one_blow", Vector3.INF)
	for z in [80, 62, 40]:
		beside_(0, z)
		await wait(2.5)
		stick(Vector2(0, 1))
		await wait(1.2)
		await _snap("f")
	await walk_to(Vector3(0, 0, 25), 20.0)
	await _watch_scene("give_him", Vector3.INF)
	await _watch_scene("night", Vector3.INF)
	await wait(4.0)
	await _snap("g")


## A step that is played: it has to begin by itself, and to end. He presses what the picture asks for.
func scene(id: String, at: Vector3) -> void:
	if at != Vector3.INF:
		beside_(at.x, at.z)
	var began := lv.elapsed
	var on_ := await until(func(): return lv.in_scene() or done(id), 25.0)
	var n := 0
	for i in (3000 if on_ else 1):
		if done(id) and not lv.in_scene():
			break
		n += 1
		if i % 5 == 0:
			press("s_attack")
		await wait(0.05)
		press("s_attack", false)
	if not done(id):
		print("  he stands at %s, boss %s, stage %s, waits %s" % [h.position.snappedf(0.1), lv.boss, lv.stage, task(id).waits()])
	print("  scene %s over at %.1f s" % [id, lv.elapsed])
	t._check(on_ and done(id), "scene %s begins and ends (%.0f s)" % [id, lv.elapsed - began])
	await wait(0.3)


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
	for i in 9000: # how long he climbs depends on how often the giant shakes himself: 20 to 50 seconds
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
			if g._shake < SliceGiant.WARN or g._swat > 1.0: # he shakes himself, or his hand comes down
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
			if i % 240 == 239:
				print("  he %d at %s scar %.1f guide %s shake %.1f charge %.1f stab %.1f flight %.1f dangle %.1f swat %.1f" % [i, g.at, g.scar().distance_to(h.position + g._up), g.guide(), g._shake, g._charge, g._stab, g._flight, g._dangle, g._swat])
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
