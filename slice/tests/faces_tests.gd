extends "res://slice/tests/walk_tests.gd"
## The Stealer of Faces from its first step to its last in one go, as a player of usual skill: his own health, the real buttons,
## never set down, nobody killed by magic. He may fall and wake at a lamp; that is counted. walk:rw_stealer_of_faces runs it.
## [side] he also wins the standard back; [wrong] he kneels to the false Laghu first; [finds] he fetches what lies off the path; [from=, until=<step>] only a part; [log] says what hurts him.

const ROOM := 0.24 ## he presses this long before the blow lands
var n := 0 ## frames, for tests/boss_player.gd
var falls := {}
var hurt := {}
var _was := 100.0
var _judged := {}
var _step := ""
var _stuck := 0.0
var _last := Vector3.ZERO
var _pic := 0.0 ## pic=5: a picture every 5 seconds of play in shots/faces (not headless)
var _pic_t := 0.0
var _pic_n := 0


func whole() -> void:
	h.max_hp = 100.0
	h.hp = 100.0
	seed(int(_word("seed=", "1")))
	_pic = float(_word("pic=", "0"))
	if _pic > 0.0:
		DirAccess.make_dir_recursive_absolute("res://shots/faces")
	_watch_curtain()
	await _from() # from=<step>: only while something is being mended
	_carried = 0
	var until_ := _word("until=", "")
	var times := []
	if "finds" in OS.get_cmdline_user_args():
		await _finds()
	for i in 80:
		if lv.stage == "won":
			break
		var m := _next()
		if "side" in OS.get_cmdline_user_args() and lv.story.holds(["done:order"]) and not lv.story.holds(["done:standard"]):
			m = lv.missions.filter(func(q): return q.id == "standard")[0]
		_step = m.id if m else "boss"
		if m == null and "boss" in lv.camps_broken or until_ != "" and _step == until_:
			break
		var began := lv.elapsed
		if m == null:
			await _duel()
		else:
			await _part(m)
		_stop()
		var good: bool = m.done if m else "boss" in lv.camps_broken
		times.append("%s %d s" % [_step, roundi(lv.elapsed - began)])
		t._check(good, "%s: \"%s\" played with the real buttons (%.0f s, fell %d times, lost %.0f)" % [lv.plan.id, _step, lv.elapsed - began, falls.get(_step, 0), hurt.get(_step, 0.0)])
		if not good:
			print("  he is at %s (%s), hp %.0f, stage %s, talk %s, goal %s, foes %s" % [h.position.snappedf(0.1), h.mover.state, h.hp, lv.stage, lv.story.talk.get("id", "-"), m.d.area if m else "", _foes(60.0).map(func(q): return [q.kind, q.position.snappedf(0.1), q.state])])
			break
	if until_ != "":
		print("  PART falls %s, lost %s; %s" % [falls, hurt, ", ".join(times)])
		return
	for i in 1200:
		if lv.stage == "won":
			break
		await _one(Vector3.ZERO)
	t._check(lv.stage == "won", "%s ends" % lv.plan.id)
	t._check(_carried == 0, "he was never set down")
	t._check(_dark_most < 1.5, "the picture is never left black (longest %.1f s%s)" % [_dark_most, ", " + _dark_at if _dark_most > 0.5 else ""])
	print("  WHOLE %.0f s, falls %s; %s" % [lv.elapsed, falls, ", ".join(times)])


func _word(key: String, or_else: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(key):
			return a.substr(key.length())
	return or_else


func _snap() -> void:
	if lv.elapsed < _pic_t + _pic or lv.in_scene():
		return
	_pic_t = lv.elapsed
	await RenderingServer.frame_post_draw
	t.get_viewport().get_texture().get_image().save_jpg("res://shots/faces/%s_%03d.jpg" % [_step, _pic_n], 0.85)
	_pic_n += 1


func _foes(r: float) -> Array:
	return lv.demons.filter(func(f): return is_instance_valid(f) and not f.dead and f.visible and f != lv.boss and not f.state in ["dormant", "emerge", "flee"] and _flat(f.position, h.position) < r)


## One frame, walking that way; and the book of his wounds and falls.
func _one(dir: Vector3) -> void:
	if dir.length() > 0.05:
		_steer(h.position + dir.normalized() * 4.0)
	else:
		_stop()
	n += 1
	if n % 300 == 0 and "beat" in OS.get_cmdline_user_args(): # does the game itself still go on, and how fast?
		print("    beat %s at %.0f s, wall %.0f s, nodes %d, he %s %s hp %.0f, foes %s, boss %s" % [_step, lv.elapsed, Time.get_ticks_msec() / 1000.0, t.get_tree().get_node_count(), h.position.snappedf(0.1), h.mover.state, h.hp, _foes(40.0).map(func(q): return [q.kind, q.state, q.position.snappedf(0.1)]), [lv.boss.state, lv.boss.move_id, lv.boss.hp] if is_instance_valid(lv.boss) else ""])
	if _pic > 0.0:
		await _snap()
	await t.get_tree().process_frame
	if h.hp < _was - 0.1:
		hurt[_step] = hurt.get(_step, 0.0) + _was - h.hp
		if "log" in OS.get_cmdline_user_args():
			print("    %.1f %s: -%.0f, hp %.0f, near %s" % [lv.elapsed, _step, _was - h.hp, h.hp, _foes(9.0).map(func(q): return "%s %s %s" % [q.kind, q.state, q.move_name])])
	_was = h.hp
	if h.dead:
		falls[_step] = falls.get(_step, 0) + 1
		while h.dead:
			_stop()
			await t.get_tree().process_frame
		_was = h.hp


## The calls of tests/boss_player.gd.
func _frame(dir: Vector3) -> void:
	await _one(dir)


func _wait(secs: float) -> void:
	for i in int(secs * 60.0):
		await _one(Vector3.ZERO)


func _hold(dir: Vector3, secs: float) -> void:
	for i in int(secs * 60.0):
		await _one(dir)


func _press(a: String, long := 3, dir := Vector3.ZERO) -> void:
	Input.action_press(a)
	for i in long:
		await _one(dir)
	Input.action_release(a)
	await _one(dir)


## Towards a place, fighting whoever comes near. False: time is up.
func _walk(p: Vector3, near: float, secs: float, stop := Callable()) -> bool:
	await _one(Vector3.ZERO) # always at least one frame: who calls it again and again must not stop the game
	var until := lv.elapsed + secs
	var way: Array = []
	while _flat(p, h.position) > near:
		if lv.elapsed > until:
			return false
		if stop.is_valid() and stop.call():
			return true
		if lv.in_scene() or not h.input_enabled:
			await _one(Vector3.ZERO)
			continue
		if not _foes(11.0).filter(func(f): return not f.unaware()).is_empty():
			await _fight()
			continue
		if n % 10 == 0 or way.is_empty():
			way = [p] if lv.world.open_way(h.position, p) else lv.world.way(h.position, p)
			if way.is_empty():
				way = [p]
		var to: Vector3 = p
		for q in way:
			to = q
			if _flat(q, h.position) > 1.0:
				break
		await _one((to - h.position) * Vector3(1, 0, 1))
		await _loose()
	return true


## He leaps when something low holds him up, as anybody would.
func _loose() -> void:
	if n % 45 == 0:
		if _flat(_last, h.position) < 0.5:
			await _press("s_jump", 3, h.forward() if h.has_method("forward") else Vector3.FORWARD)
		_last = h.position


## One turn of a fight: turn a blow aside, drink, or go for the nearest.
func _fight() -> void:
	var all := _foes(40.0).filter(func(f): return not f.unaware())
	if all.is_empty():
		all = _foes(40.0)
	if all.is_empty():
		await _one(Vector3.ZERO)
		return
	if h.hp < 45.0 and h.salves > 0 and h.heal_left <= 0.0:
		await _press("s_heal", 2)
		return
	for f in all:
		if f.state != "windup" or _flat(f.position, h.position) > 3.6:
			continue
		var left: float = f._windup() - f.st_t
		var id := "%d %.1f" % [f.get_instance_id(), lv.elapsed + left]
		if left < ROOM and not _judged.has(f.get_instance_id()) or left < ROOM and lv.elapsed > _judged.get(f.get_instance_id(), 0.0):
			_judged[f.get_instance_id()] = lv.elapsed + 0.4
			if randf() < 0.6 and f.parries():
				h._end_attack()
				await _press("s_parry", 2)
				return
			if randf() < 0.6 and h.dodge_cd <= 0.0:
				await _press("s_dodge", 2, (h.position - f.position) * Vector3(1, 0, 1))
				return
	all.sort_custom(func(a, b): return _flat(a.position, h.position) < _flat(b.position, h.position))
	var foe: SliceDemon = all[0]
	var to := (foe.position - h.position) * Vector3(1, 0, 1)
	if to.length() > foe.radius + 1.9:
		var p := foe.position
		if not lv.world.open_way(h.position, p):
			for q in lv.world.way(h.position, p):
				p = q
				if _flat(q, h.position) > 1.0:
					break
		await _one((p - h.position) * Vector3(1, 0, 1))
		await _loose()
	else:
		await _press("s_attack", 2, to)
		for i in 6:
			await _one(Vector3.ZERO)


func _part(m: SliceTask) -> void:
	var until := lv.elapsed + 420.0
	var at := m._at(m.d.area)
	match m.d.type:
		"scene":
			await _walk(at, 1.0, 200.0, func(): return lv.in_scene() or m.done)
			while not m.done and lv.elapsed < until:
				await _one(Vector3.ZERO)
		"reach":
			await _walk(at, minf(m.d.area[2] * 0.6, 3.0), 200.0, func(): return m.done)
			await _wait(0.5)
		"solve":
			if "wrong" in OS.get_cmdline_user_args(): # the false one first
				var q: SliceExtra = lv.extras.filter(func(e): return e.id == "laghu_choice")[0]
				await _walk(lv.ground(q.d["false"]), 1.8, 60.0)
				await _press("s_interact")
				await _wait(3.2)
				t._check(lv.story.holds(["extra:wrong_laghu"]) and m.done, "the wrong Laghu shows himself, and the story goes on")
			for x in lv.extras:
				if x.has_method("robot") and x.id == "laghu_choice":
					await x.robot(self, m)
			while not m.done and lv.elapsed < until:
				await _one(Vector3.ZERO)
		_:
			while not m.done and lv.elapsed < until:
				if not _foes(16.0).is_empty():
					await _fight()
				elif not m.entered or _flat(at, h.position) > 5.0:
					await _walk(at, 4.0, 200.0, func(): return m.done or not _foes(12.0).is_empty())
				elif not _foes(60.0).is_empty():
					await _fight()
				else:
					await _one(Vector3.ZERO)


## To every find of the level on foot, and picks it up.
func _finds() -> void:
	for x in lv.extras:
		if x.d.do != "find":
			continue
		_step = x.id
		var near := await _walk(lv.ground(x.d.at), 1.4, 90.0)
		for i in 60:
			if x.on:
				break
			await _press("s_interact")
			await _wait(0.2)
		t._check(near and x.on, "the find \"%s\" can be reached and taken" % x.id)


## For the riddle's own robot.
func _go(p: Vector3, near := 1.2) -> void:
	await _walk(p, near, 60.0)


func _duel() -> void:
	var until := lv.elapsed + 700.0
	var p = load("res://slice/tests/boss_player.gd").new()
	p.s = self
	p.h = h
	p.lv = lv
	p.k = p.SKILLS.usual
	while not "boss" in lv.camps_broken and lv.elapsed < until and lv.stage != "won":
		var b := lv.boss as SliceBoss
		if lv.stage != "boss" or not is_instance_valid(b) or b.dead:
			if lv.stage != "boss":
				await _walk(lv.plan.boss_at, 5.0, 60.0, func(): return lv.stage == "boss")
			else:
				await _one(Vector3.ZERO)
			continue
		if lv.arena.intro_t >= 0.0:
			await _one(Vector3.ZERO)
			continue
		await p._turn(b)
