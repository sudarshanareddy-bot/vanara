extends "res://slice/tests/walk_tests.gd"
## part=honest level=<id>: can a player finish this level? The robot of walk_tests.gd without its help: he has his own health and really
## fights, falls and gets up at a lamp, nobody sets him down and no step counts as solved. What he cannot do is printed as UNPROVEN and
## passed over, so that one run names every place to look at; the check passes only when there is none.
##   snap=<n> every=<s>: n pictures into shots/play, drawn only for them (needs a screen and --rendering-driver vulkan)
##   from=<step>: begins there (proves nothing about the way there). to=<step>: ends before it. log: where he is every ten seconds.
## Puzzles: slice/tests/robots/<level id>.gd, solve(robot, step) with real buttons.

var play: RefCounted ## tests/play_tests.gd: parries, strikes, steps aside
var unproven := []
var falls := 0
var _stumbled := {} ## with the word stumble: he falls once in every step with a fight, five seconds into it, and must win it afterwards
var _falls_in := 0.0
var _dead := false
var _step_id := ""
var _hard := {} ## foes he gave up: seconds spent on each
var _told := 0.0
var _asleep := {} ## foes placed but not woken: for how long
var _tick_at := 0.0
var _share := {} ## step: [seconds played, seconds of fighting]
var hands: Variant ## this level's own robot, slice/tests/robots/<id>.gd; it is asked first for the steps in its STEPS


var _now: SliceTask


## Somebody or something stands in the middle: what counts is that the step begins.
func _there(p: Vector3) -> bool:
	if _now != null and _now.done and _now.d.area.size() > 2 and _flat(p, _now._at(_now.d.area)) < 0.5: # over already: his foes came to him
		return true
	if _now == null or not _now.d.type in ["scene", "reach"] or _now.d.area.size() < 3 or _flat(p, _now._at(_now.d.area)) > 0.5:
		return false
	return _now.done or _now.get("_scene") != null or _now.d.type == "scene" and _now.area_dist(h.position) < -0.5 and _flat(p, h.position) < 6.0 and _now.entered


## A step. A level's own robot does what it knows, with solve(robot, step); whatever it leaves open is tried in the usual way.
func _do(m: SliceTask) -> void:
	_now = m
	if m is SliceChampion:
		await _boss(m)
		return
	if hands and m.id in hands.STEPS:
		await hands.solve(self, m)
		await t._frames(10)
		if m.done or lv.stage != "roam":
			return
		if m.d.type == "solve":
			for i in 100:
				if m.done:
					return
				await t._frames(3)
			for x in lv.extras:
				if m.id in x.d.opens and not x.on:
					_skip("%s (%s) not solved by its own robot; he is at %s, tip %s" % [x.id, x.d.do, h.position.snappedf(0.1), lv.tip])
					x.recall({"on": true})
					x.on = true
			await t._frames(30)
			return
	await super(m)


## A god's power on this place: waits until it is ready, the power button, then the strike button for so long. The place is the mouse's.
func power(p: Vector3, secs := 0.08) -> void:
	for i in 1200:
		if lv.gifts.wait.get(lv.gifts.now(), 0.0) <= 0.0 and h.mover.grounded():
			break
		await t._frames(3)
	var pad: bool = lv.using_pad
	lv.using_pad = false
	lv.gifts.aim.fixed = p
	_stop()
	await _press("s_gift", 3)
	await t._frames(6)
	Input.action_press("s_attack")
	await t._frames(maxi(3, int(secs * 60.0)))
	Input.action_release("s_attack")
	await t._frames(3)
	lv.gifts.aim.fixed = Vector3.INF
	lv.using_pad = pad


## In a straight line, without the map of ways: along a wall, over a plank. False: something stopped him.
func line(p: Vector3, near := 0.6, secs := 12.0) -> bool:
	var still := 0
	var was := h.position
	for i in int(secs * 30.0):
		if _flat(p, h.position) < near:
			_stop()
			return true
		_steer(p)
		await t._frames(2)
		still = still + 1 if h.position.distance_to(was) < 0.02 else 0
		was = h.position
		if still > 30:
			break
	_stop()
	return false


## Runs at it and leaps twice at the edge.
func leap(to: Vector3, wind := false) -> void:
	for i in 200:
		var way := ((to - h.position) * Vector3(1, 0, 1)).normalized()
		_steer(to)
		if h.mover.grounded() and lv.world.floor_at(h.position + way * 0.7 + Vector3(0, 0.4, 0), 0.0, false).y < h.position.y - 1.2:
			break
		await t._frames(1)
	Input.action_press("s_jump")
	var second := false
	var third := false
	for i in 400:
		_steer(to)
		await t._frames(1)
		if i == 12:
			Input.action_release("s_jump")
		if not second and i > 14 and h.mover.vel.y < 1.0:
			second = true
			Input.action_press("s_jump")
		elif second and h.mover.vel.y < 6.0 and Input.is_action_pressed("s_jump") and i > 40:
			Input.action_release("s_jump")
		if wind and second and not third and h.mover.vel.y < -1.0:
			third = true
			await _press("s_gift", 3)
		if i > 20 and h.mover.grounded():
			break
	Input.action_release("s_jump")
	_stop()
	await t._frames(6)


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	honest = true
	patience = 420.0
	lv.using_pad = true # he strikes where he looks
	seed(int(_arg("seed", "3")))
	play = load("res://slice/tests/play_tests.gd").new()
	play.t = t
	play.lv = lv
	play.h = h
	play.skill = float(_arg("skill", "0.7"))
	var own := "res://slice/tests/robots/%s.gd" % lv.plan.id
	if ResourceLoader.exists(own):
		var q: Variant = load(own).new()
		if "STEPS" in q:
			hands = q
			hands.walker = self
			hands.t = t
			hands.lv = lv
			hands.h = h
			if hands.has_method("ready"):
				hands.ready()
	if _arg("from", "") != "":
		await _from()
		unproven.clear()
	if _arg("snap", "") != "":
		_snap()
	_watch_curtain()
	_signs = load("res://slice/tests/mark_tests.gd").new()
	_signs.watch(t, lv)
	_watch_him()
	var turns := 0
	while turns < 90 and lv.stage in ["roam", "boss"]:
		turns += 1
		if lv.stage == "boss" and lv.champion == null:
			_step_id = "boss"
			await _boss()
			if not "boss" in lv.camps_broken:
				break
			continue
		var m := _next()
		if m == null and lv.plan.boss.has("when") and not "boss" in lv.camps_broken:
			_step_id = "boss"
			await _boss()
			if not "boss" in lv.camps_broken:
				break
			continue
		if m == null:
			break
		if m.id == _arg("to", "-"):
			break
		_step_id = m.id
		_doing = m
		for x in lv.extras:
			if x.has_method("door_to") and not m.goals().is_empty() and x.door_to(m.goals()[0]) != Vector3.INF:
				await _go(x.door_to(m.goals()[0]), 3.0)
				await t._frames(150)
		var began := lv.elapsed
		var fell := falls
		var open := unproven.size()
		await _do(m)
		if falls > fell and not m.done and m.d.type == "solve" and lv.stage == "roam": # its own robot stops when he falls: once more
			await _alive()
			await t._frames(60)
			await _do(m)
		_doing = null
		_stop()
		for a in ["s_interact", "s_attack", "s_gift", "s_jump", "s_crouch"]:
			if InputMap.has_action(a):
				Input.action_release(a)
		for i in 60: # the last blow of a fight is told a moment later
			if m.done or lv.stage != "roam":
				break
			await t._frames(2)
		for i in 600: # the field is his until the last blow has been shown
			if lv.champion == null or not m.done:
				break
			await t._frames(2)
		if not m.done and lv.stage == "roam":
			_skip("not done; he is at %s %s, step at %s, talk %s, input %s, tip %s, foes %s" % [h.position.snappedf(0.1), h.mover.state, m.d.area, lv.story.talk.get("id", "-"), h.input_enabled, lv.tip, m.foes().filter(func(q): return is_instance_valid(q) and not q.dead).map(func(q): return [q.kind, q.position.snappedf(0.1), q.state])])
			m.entered = true
			m._finish()
		print("  %s %-14s %-7s %4.0f s  falls %d  health %.0f%%" % ["ok  " if unproven.size() == open else "OPEN", m.id, m.d.type, lv.elapsed - began, falls - fell, 100.0 * h.hp / h.max_hp])
		await t._frames(20)
		if _arg("quit_after", "") != "" and turns >= int(_arg("quit_after", "1")) and lv.stage == "roam" and _next() != null: # closes the window as a player does; go on with: keep
			await t._frames(60)
			t.main.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			print("  QUIT %s after %s at %s, %d hp, %d falls; unproven: %s" % [lv.plan.id, m.id, h.position.snappedf(0.1), int(h.hp), falls, ", ".join(unproven)])
			OS.kill(OS.get_process_id())
			return
	if not lv.plan.boss.is_empty() and not lv.plan.boss.has("when") and not "boss" in lv.camps_broken and lv.stage != "won" and _arg("to", "") == "":
		_step_id = "boss"
		await _boss()
	for i in 900:
		if lv.stage == "won" or _arg("to", "") != "":
			break
		if not lv.story.talk.is_empty():
			await _press("s_interact")
		await t._frames(2)
	_tell_share()
	t._check(_dark_most < 1.5, "the picture is never left black (longest %.1f s%s)" % [_dark_most, ", " + _dark_at if _dark_most > 0.5 else ""])
	t._check(unproven.is_empty() and (lv.stage == "won" or _arg("to", "") != ""), "HONEST %s: %s in %.0f s, %d falls, stage %s; unproven: %s" % [lv.plan.id, "from start to end" if _arg("from", "") == "" else "in part", lv.elapsed, falls, lv.stage, ", ".join(unproven)])


func _snap() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots/play")
	RenderingServer.render_loop_enabled = false
	for i in int(_arg("snap", "6")):
		await t._frames(int(60.0 * float(_arg("every", "5"))))
		RenderingServer.render_loop_enabled = true # only what is kept is drawn (needs --fixed-fps)
		for k in 4:
			await RenderingServer.frame_post_draw
		t.get_viewport().get_texture().get_image().save_jpg("res://shots/play/%s_%02d.jpg" % [_arg("tag", "s"), i], 0.85)
		RenderingServer.render_loop_enabled = false


func _arg(name_: String, or_else: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(name_ + "="):
			return a.substr(name_.length() + 1)
	return or_else


## Is a fight, a hunt or a camp in hand? Foes who are awake near him, a boss, or a camp that he is stalking.
func _fighting() -> bool:
	if lv.stage == "boss" or lv.champion != null:
		return true
	for f in lv.demons:
		if is_instance_valid(f) and not f.dead and f.state != "dormant" and not f.look.has("friend"):
			if f.position.distance_to(h.position) < (22.0 if f.state == "guard" else 32.0):
				return true
	return false


## "Combat 60%, puzzles 40%" (Reddy, 1 January): the share of the time played, scenes and talks not counted.
func _tell_share() -> void:
	var all := [0.0, 0.0]
	var lines := []
	for k in _share:
		all[0] += _share[k][0]
		all[1] += _share[k][1]
		lines.append("%s %d/%d" % [k, _share[k][1], _share[k][0]])
	print("  COMBAT %s: %d%% of %d s played  (%s)" % [lv.plan.id, 100.0 * all[1] / maxf(1.0, all[0]), all[0], ", ".join(lines)])


## Tells of every leap through space: whether the game did it (a scene, a fall into water) or a robot that cheats is for the reader to judge.
func _watch_him() -> void:
	var was := h.position
	var life := h.max_hp
	while is_instance_valid(lv) and is_instance_valid(h):
		if h.position.distance_to(was) > 2.0 and not lv.in_scene():
			print("    JUMP in %s: %s to %s (%s, input %s)" % [_step_id, was.snappedf(0.1), h.position.snappedf(0.1), h.mover.state, h.input_enabled])
		was = h.position
		if h.max_hp > life * 1.5:
			print("    JUMP in %s: life made %d" % [_step_id, h.max_hp])
		life = h.max_hp
		for x in lv.demons: # placed and never woken: he cannot be seen nor struck
			if is_instance_valid(x) and not x.dead and x.state == "dormant" and x.group != "boss" and not x.has_meta("by_test") and lv.mode == "play":
				_asleep[x] = _asleep.get(x, 0.0) + (lv.elapsed - _tick_at)
				if _asleep[x] > 10.0 and _asleep[x] < 9000.0:
					_asleep[x] = 9999.0
					_skip("a %s of \"%s\" at %s was placed but never wakes" % [x.kind, x.group, x.position.snappedf(0.1)])
		if not lv.in_scene() and lv.story.talk.is_empty():
			var q: Array = _share.get_or_add(_step_id, [0.0, 0.0])
			q[0] += lv.elapsed - _tick_at
			if _fighting():
				q[1] += lv.elapsed - _tick_at
		if "stumble" in OS.get_cmdline_user_args() and not _stumbled.has(_step_id) and not h.dead and h.input_enabled and not lv.in_scene():
			var fights: bool = lv.stage == "boss" and is_instance_valid(lv.boss) and lv.arena.intro_t < 0.0 if _step_id == "boss" else _doing != null and (_doing.on() and _doing._wave >= 1 if _doing is SliceDefend else not play._foes(9.0).filter(func(f): return not f.state in ["idle", "sleep", "patrol", "sit", "dormant"]).is_empty())
			_falls_in += lv.elapsed - _tick_at if fights else 0.0
			if _falls_in > 5.0:
				_falls_in = 0.0
				_stumbled[_step_id] = true
				print("    STUMBLE in %s at %s" % [_step_id, h.position.snappedf(0.1)])
				h.hp = 0.5
				h.invuln = 0.0
				h.take_hit(50.0, h.position + Vector3(0, 0, 1))
		_tick_at = lv.elapsed
		if h.dead and not _dead:
			falls += 1
			_afresh = true
		_dead = h.dead
		if "log" in OS.get_cmdline_user_args() and lv.elapsed > _told + 10.0:
			_told = lv.elapsed
			print("      %.0f %s at %s hp %d %s near %s tip %s" % [lv.elapsed, _step_id, h.position.snappedf(0.1), h.hp, h.mover.state, play._foes(20.0).slice(0, 3).map(func(f): return [f.kind, f.position.round(), f.state, int(f.hp)]), lv.tip])
		await t.get_tree().process_frame


func _skip(what: String) -> void:
	print("    UNPROVEN %s: %s" % [_step_id, what])
	if not _step_id in unproven:
		unproven.append(_step_id)


## Somebody set down is never proof; he walks there if he can.
func _put(p: Vector3) -> void:
	if _flat(p, h.position) > 2.5:
		_skip("set down at %s, was at %s" % [p.snappedf(0.1), h.position.snappedf(0.1)])
	await super(p)


func _alive() -> void:
	while h.dead or not h.input_enabled and not lv.in_scene() and lv.stage == "boss":
		_stop()
		await t._frames(4)
		if lv.stage in ["won", "over", "ending"]:
			return


## On the way: whoever has seen him and can be reached is fought, with his own strength.
func _slay() -> void:
	await _alive()
	for i in 900:
		if lv.in_scene() or not lv.story.talk.is_empty() or lv.stage == "boss":
			return
		var near: Array = play._foes(9.0).filter(func(f): return _hard.get(f, 0.0) < 40.0 and not f.state in ["idle", "sleep", "patrol", "sit"])
		if near.is_empty():
			return
		await _blow(near)


func _blow(near: Array) -> void:
	_afresh = true
	await _alive()
	var from := lv.elapsed
	if await play._defends():
		return
	near = near.filter(func(f): return is_instance_valid(f) and not f.dead)
	if near.is_empty():
		return
	near.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
	var f: SliceDemon = near[0]
	var hp: float = f.hp
	if f.position.distance_to(h.position) - f.radius < 2.0:
		_steer(f.position)
		await t._frames(1)
		_stop()
		await _press("s_heavy" if randf() < 0.2 else "s_attack", 2)
		await t._frames(9)
	else:
		await play._walk(f.position)
	if is_instance_valid(f) and f.hp >= hp:
		_hard[f] = _hard.get(f, 0.0) + lv.elapsed - from
	elif is_instance_valid(f):
		_hard[f] = 0.0


## True while somebody of them stands: one move of the fight.
func _fair(some: Array) -> bool:
	var left := some.filter(func(f): return is_instance_valid(f) and not f.dead)
	if left.is_empty():
		return false
	var tired := left.filter(func(f): return _hard.get(f, 0.0) > 90.0)
	if tired.size() == left.size():
		for f in tired:
			_skip("cannot get the better of a %s at %s (%s, hp %d), he is at %s" % [f.kind, f.position.snappedf(0.1), f.state, f.hp, h.position.snappedf(0.1)])
			if "shield_left" in f:
				f.shield_left = 0
			f.take_hit(99999.0, h.position)
			if not f.dead:
				f.take_hit(99999.0, f.position * 2.0 - h.position)
		await t._frames(5)
		return true
	var fresh := left.filter(func(f): return not f in tired)
	fresh.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
	if absf(fresh[0].position.y - h.position.y) > 2.5 and _hard.get(fresh[0], 0.0) > 12.0 and _flat(fresh[0].position, h.position) < 14.0: # he stands higher: up to him
		var from := lv.elapsed
		await _leap_over(fresh[0].position, [0.0, 0.5, -0.5][randi() % 3])
		_hard[fresh[0]] += lv.elapsed - from
		return true
	await _blow(fresh)
	return true


## In the middle of a puzzle: whoever has come for him is fought first, and then he goes back to where he stood.
func clear_near() -> void:
	var stood := h.position
	var fought := false
	for i in 400:
		var near := lv.demons.filter(func(f): return is_instance_valid(f) and not f.dead and not f.state in ["guard", "dormant"] and f.visible and f.position.distance_to(h.position) < 16.0 and absf(f.position.y - h.position.y) < 4.0)
		if near.is_empty() or not await _fair(near):
			break
		fought = true
	if fought:
		await _go(stood, 1.0)


func _slay_all(some: Array) -> void:
	var until := lv.elapsed + 90.0
	while lv.elapsed < until and lv.stage == "roam" and not lv.in_scene():
		var near := some.filter(func(f): return is_instance_valid(f) and not f.dead and f.position.distance_to(h.position) < 14.0)
		if near.is_empty() or not await _fair(near):
			return


## Is he beaten: the level's own boss, or the sub boss of this step.
func _fallen(m: SliceTask) -> bool:
	return m.done if m else "boss" in lv.camps_broken


func _boss(m: SliceTask = null) -> void:
	var book: Dictionary = (m as SliceChampion).plan_ if m else lv.plan.boss
	var where: Vector3 = lv.ground(book.at)
	_doing = null # the last step is over: else _go and _there take him nowhere after a fall
	_now = null
	if lv.stage != "boss":
		for l in lv.lamps:
			if l.id == book.lamp:
				await _go(l.position + Vector3(0, 0, 1.4), 2.4)
		if lv.stage != "boss":
			await _go(where, 6.0)
		await t._frames(20)
	for i in 400: # a scene or a talk may still be under way
		if lv.stage == "boss":
			break
		while lv.in_scene(): # with from= the level's first scene is still on
			await _his_part()
			await _press("s_interact")
			await t._frames(4)
		if not lv.story.talk.is_empty():
			await _talk_on()
		await t._frames(2)
	if lv.stage != "boss" or not is_instance_valid(lv.boss):
		_skip("the boss does not come")
		return
	var began := lv.elapsed
	var fell := falls
	var limit := lv.elapsed + float(_arg("boss_secs", "1100"))
	var least := INF
	while lv.stage in ["boss", "roam"] and not _fallen(m) and lv.elapsed < limit:
		if lv.stage == "roam": # he fell: back to him
			await _alive()
			await _go(where, 6.0)
			await t._frames(20)
			continue
		var b: SliceBoss = lv.boss if is_instance_valid(lv.boss) else null
		if b == null:
			await t._frames(4)
			continue
		least = minf(least, b.hp)
		if h.dead or not h.input_enabled and not is_instance_valid(lv.played):
			_stop()
			if lv.guide.asks():
				await _press(lv.guide.ask.button)
			await t._frames(4)
			continue
		if lv.arena.intro_t >= 0.0:
			await _press("s_attack")
			continue
		if is_instance_valid(lv.played):
			await t._frames(10)
			await _his_part()
			continue
		if not lv.story.talk.is_empty():
			await _talk_on()
			continue
		if lv.guide.asks():
			await _press(lv.guide.ask.button)
			await t._frames(6)
			continue
		if hands and hands.has_method("boss") and await hands.boss(self, b):
			continue
		if b.state == "stunned":
			await play._walk(b.position)
			if _flat(b.position, h.position) < 2.6:
				_stop()
				await _press("s_interact")
				await t._frames(20)
			continue
		if b is SliceTen and b._stage().get("father", false):
			if b._part_ == "waits" and b._part_t > 2.0 and h.position.distance_to(b.position) > 6.0:
				_stop()
				await _press("s_interact")
			elif b._part_ == "waits" and h.position.distance_to(b.position) <= 6.0:
				_steer(h.position * 2.0 - b.position)
			elif b._part_ == "walks":
				_steer(b.position)
			else:
				_stop()
			await t._frames(3)
			continue
		if b.has_method("has_gone") and b.has_gone() and b.tree:
			await _go(b.tree.position, 4.0)
			_steer(b.tree.position)
			await t._frames(3)
			_stop()
			await _press("s_attack")
			await t._frames(30)
			continue
		await play._turn()
	_stop()
	var won: bool = lv.stage in ["won", "ending", "over"] or _fallen(m)
	if not won:
		_skip("the boss is not beaten: least health %d, stage %d, state %s, he %s" % [least, lv.boss.stage + 1 if is_instance_valid(lv.boss) else 0, lv.boss.state if is_instance_valid(lv.boss) else "-", h.position.snappedf(0.1)])
	print("  %s boss                   %4.0f s  falls %d" % ["ok  " if won else "OPEN", lv.elapsed - began, falls - fell])
