extends RefCounted
## part=play level=<id>: a robot plays a whole level in one go with the real buttons only. Nobody is set down anywhere, no step is
## marked as done, his health is his own. He goes where the sign points, fights whoever is near, parries what flashes white (skill=0.55:
## how often), drinks nothing, gets up at a lamp when he falls. Prints a line for each step: seconds, falls, least health.
##   pics=12: a picture every so many seconds, into shots/play (needs a screen: xvfb-run and --rendering-driver vulkan, and the word "shots").
##   via=-31,138@ways: walks there first when that step begins (another way, a side fight, a find).
##   from=<step>: begins there.  secs=1500: when he gives up.  log: where he is every ten seconds.

var t
var h: SliceHero
var lv: SliceLevel
var skill := 0.55
var _seen := {}
var _parried := 0
var _falls := 0
var _least := 1.0
var _was := Vector3.ZERO
var _stuck := 0.0
var _round := 0.0
var _side := 1.0
var _next_blow := 0.0
var _dodge_at := 0.0


func _arg(name_: String, or_else: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(name_ + "="):
			return a.substr(name_.length() + 1)
	return or_else


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	lv.using_pad = true # he strikes where he looks, not where the mouse lies
	seed(int(_arg("seed", "3")))
	skill = float(_arg("skill", "0.55"))
	var limit := float(_arg("secs", "1500"))
	var first_ := _arg("from", "")
	if first_ != "":
		for m in lv.missions:
			if m.id == first_:
				await t._frames(5)
				h.position = lv.ground(m.d.entry) + Vector3(0, 0.2, 0)
				break
			for x in lv.extras:
				if m.id in x.d.get("opens", []):
					x.on = true
					x.solved()
			m.call("_finish")
			await t._frames(2)
		if lv.missions.any(func(m): return m.id == first_ and float(m.d.get("top", 0.0)) > 0.0):
			while is_instance_valid(lv.played) or not h.input_enabled: # a scene that had begun at the start would carry him off again
				await t._frames(10)
			for m in lv.missions:
				if m.id == first_:
					h.position = Vector3(m.d.entry[0], m.d.top + 0.2, m.d.entry[1])
					h.mover.place(h.position)
		if first_ == "boss":
			h.position = lv.ground([lv.plan.boss_at.x, lv.plan.boss_at.z + 16.0]) + Vector3(0, 0.2, 0)
	var every := float(_arg("pics", "0"))
	var next_pic := lv.elapsed + 2.0
	var n_pic := 0
	if every > 0.0:
		DirAccess.make_dir_recursive_absolute("res://shots/play")
		t.get_viewport().disable_3d = true
		_clock = 0.0
	var now := ""
	var began := lv.elapsed
	var told := 0.0
	var dead := false
	while lv.elapsed < limit and not lv.stage in ["won", "over", "ending"]:
		var step := _step()
		if every > 0.0 and _clock > next_pic:
			next_pic = _clock + every
			t.get_viewport().disable_3d = false
			for i in 3:
				await RenderingServer.frame_post_draw
			t.get_viewport().get_texture().get_image().save_jpg("res://shots/play/%s_%03d_%s.jpg" % [_arg("tag", "p"), n_pic, step.replace(" ", "_")], 0.85)
			t.get_viewport().disable_3d = true
			n_pic += 1
		if step != now:
			if now != "":
				print("  %-12s %5.0f s  falls %d  least health %d%%  parried %d" % [now, lv.elapsed - began, _falls, 100 * _least, _parried])
			now = step
			began = lv.elapsed
			_falls = 0
			_least = 1.0
			_parried = 0
		if h.dead and not dead:
			_falls += 1
		dead = h.dead
		if not h.dead:
			_least = minf(_least, h.hp / h.max_hp)
		if "log" in OS.get_cmdline_user_args() and lv.elapsed > told + 10.0:
			told = lv.elapsed
			print("      %.0f %s at %s hp %d foes %d %s %s" % [lv.elapsed, step, h.position.round(), h.hp, _foes(20.0).size(), h.mover.state, lv.tip])
			print("        goal %s way %s open %s, next foe %s, %s" % [_goal().round(), lv.world.way(h.position, _goal()).slice(0, 3), lv.world.open_way(h.position, _goal()), _foes(60.0).slice(0, 2).map(func(f): return [f.position.round(), f.state]), "input" if h.input_enabled else "no input: played %s talk %s stage %s" % [str(lv.played.d.get("id", "")) + " shot %d of %d t %.1f %s" % [lv.played._i, lv.played.d.shots.size(), lv.played._t, str(lv.played.d.shots[mini(lv.played._i, lv.played.d.shots.size() - 1)]).left(500)] if is_instance_valid(lv.played) else "-", str(lv.story.talk).left(200), lv.stage]])
		if lv.elapsed - began > 240.0:
			break
		await _turn()
	_stop()
	print("  %-12s %5.0f s  falls %d  least health %d%%" % [now, lv.elapsed - began, _falls, 100 * _least])
	print("  beside the way: ", lv.missions.filter(func(m): return not m.d.main).map(func(m): return "%s %s" % [m.id, "done" if m.done else "open"]), lv.extras.filter(func(x): return x.d.get("do", "") == "find").map(func(x): return "%s %s" % [x.id, "found" if x.on else "not found"]))
	var left := lv.missions.filter(func(m): return m.d.main and not m.done).map(func(m): return m.id)
	t._check(left.is_empty(), "%s: played whole with real buttons in %.0f s (left: %s)" % [lv.plan.id, lv.elapsed, ", ".join(left)])


func _step() -> String:
	if lv.stage == "boss":
		return "boss %d" % ((lv.boss as SliceBoss).stage + 1) if is_instance_valid(lv.boss) else "boss"
	for m in lv.missions:
		if m.d.main and not m.done and not m.waits():
			return m.id
	return "way to boss"


func _foes(r: float) -> Array:
	var out := lv.demons.filter(func(f): return is_instance_valid(f) and not f.dead and f.visible and not f.look.has("friend") and f.position.distance_to(h.position) < r and absf(f.position.y - h.position.y) < 3.0)
	out.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
	return out


func _stop() -> void:
	for a in ["s_left", "s_right", "s_up", "s_down"]:
		Input.action_release(a)


func _press(a: String, long := 3) -> void:
	Input.action_press(a)
	await t._frames(long)
	Input.action_release(a)
	await t._frames(1)


func _steer(p: Vector3) -> void:
	var v := (p - h.position) * Vector3(1, 0, 1)
	_stop()
	if v.length() < 0.25:
		return
	var dir := v.normalized()
	var r := dir.dot(lv.views.right())
	var u := dir.dot(lv.views.ahead())
	Input.action_press("s_right" if r > 0 else "s_left", absf(r))
	Input.action_press("s_up" if u > 0 else "s_down", absf(u))


var _been := false ## he has been where via= sent him
var _clock := 0.0 ## seconds, scenes too

## One decision, as a player makes it.
func _turn() -> void:
	_clock += 0.1
	if is_instance_valid(lv.played) or not lv.story.talk.is_empty() or h.dead or not h.input_enabled:
		_stop()
		await t._frames(6)
		if not lv.story.talk.is_empty():
			await _press("s_interact")
		elif is_instance_valid(lv.played) and lv.played.get("_i") is int and lv.played._i >= 0 and lv.played._i < lv.played.d.shots.size():
			var shot: Dictionary = lv.played.d.shots[lv.played._i]
			if shot.has("waits") or shot.has("asks") or shot.has("ask"): # the picture stays until he does it himself
				await _press("s_interact", 90)
		return
	if await _defends():
		return
	for x in lv.extras: # a wave is coming over the bridge: he stands still
		if x.id == "ride_x" and x._up and not x._wave.is_empty() and x._wave.t > 0.6:
			_stop()
			await t._frames(6)
			return
	var near := _foes(13.0)
	var boss: SliceBoss = lv.boss if lv.stage == "boss" and is_instance_valid(lv.boss) else null
	if boss:
		near = [boss]
		if not boss._sea.is_empty() if "_sea" in boss else false:
			var far: float = h.position.z - boss._sea.z
			if far > 0.0 and far < 2.6 and h.mover.grounded():
				_stop()
				await _press("s_jump", 3)
				return
		if "guard" in boss and not boss.guard.is_empty() and boss.broken <= 0.0 and boss.position.distance_to(h.position) > 5.0 and lv.gifts.wait.get("ocean", 0.0) <= 0.0 and randf() < 0.05:
			_steer(boss.position)
			await t._frames(6)
			await _press("s_gift", 2)
			await t._frames(8)
			if "aim" in lv.gifts and lv.gifts.aim.on:
				await _press("s_attack", 2)
			return
	if not near.is_empty():
		var f: SliceDemon = near[0]
		var gap: float = f.position.distance_to(h.position) - f.radius
		if gap < 2.0:
			_steer(f.position)
			await t._frames(1)
			_stop()
			if lv.elapsed > _next_blow:
				_next_blow = lv.elapsed + 0.22
				await _press("s_heavy" if randf() < 0.2 else "s_attack", 2)
			else:
				await t._frames(3)
		else:
			await _walk(f.position)
		return
	if await _takes():
		return
	await _walk(_goal())


## A key or another thing that has to be taken up: he stands beside it and holds the button.
func _takes() -> bool:
	if lv.stage != "roam":
		return false
	if lv.tip.begins_with("[s_interact]  Talk to"):
		await _press("s_interact")
		return true
	for m in lv.missions:
		if m.d.main and not m.done and not m.waits():
			if not m is SliceMarks or m.d.hold <= 0.0 or m.d.by != "" or m.goals().is_empty():
				return false
			var p: Vector3 = m.goals()[0]
			if Vector2(p.x - h.position.x, p.z - h.position.z).length() > 1.5:
				return false
			_stop()
			await _press("s_interact", int((m.d.hold + 0.3) * 60.0))
			return true
	return false


## White flash: parry. Everything else that is about to land: aside.
func _defends() -> bool:
	for q in lv.bolts:
		if not q.has("back") and not _seen.has(q.node) and q.get("fx") == "dust":
			var to: Vector3 = h.position + Vector3(0, 1, 0) - (q.node as Node3D).global_position
			if to.length() < q.speed * 0.16 + 0.5:
				_seen[q.node] = true
				if randf() < skill:
					await _press("s_parry", 2)
					_parried += 1
					return true
	for f in _foes(8.0):
		if not f.state in ["windup", "raise", "paw"]:
			continue
		var wind: float = f.wind if f is SliceBoss else f._windup()
		var id := "%d/%s/%.2f" % [f.get_instance_id(), f.state, lv.elapsed - f.st_t]
		if _seen.has(id) or _seen.has("%d/%s/%.2f" % [f.get_instance_id(), f.state, lv.elapsed - f.st_t - 0.01]) or _seen.has("%d/%s/%.2f" % [f.get_instance_id(), f.state, lv.elapsed - f.st_t + 0.01]):
			continue
		if wind - f.st_t < 0.16:
			_seen[id] = true
			if randf() < skill and f.parries():
				_parried += 1
				await _press("s_parry", 2)
				return true
			if randf() < skill and lv.elapsed > _dodge_at:
				_dodge_at = lv.elapsed + 0.8
				_steer(h.position + (h.position - f.position).rotated(Vector3.UP, 1.1))
				await _press("s_dodge", 2)
				return true
	return false


## Where the screen's sign points now.
func _goal() -> Vector3:
	var via: PackedStringArray = _arg("via", "").split("@")
	if via.size() == 2 and not _been and _step() == via[1]:
		var q := via[0].split(",")
		var at: Vector3 = lv.ground([float(q[0]), float(q[1])])
		_been = Vector2(at.x - h.position.x, at.z - h.position.z).length() < 2.5 and _foes(14.0).is_empty()
		if not _been:
			return at
	if lv.stage == "roam":
		for m in lv.missions:
			if m.d.main and not m.done and not m.waits():
				for x in lv.extras:
					if m.id in x.d.get("opens", []) and x.has_method("sign_at"):
						var near_nala: bool = x.id == "stones_x"
						var p: Vector3 = x.sign_at()
						return p + Vector3(1.1, 0, -0.4) if near_nala else p
				if m is SliceFight: # he sees them stand there
					var some: Array = m.foes()
					if not some.is_empty():
						some.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
						return some[0].position
				var g: Array = m.goals()
				if not g.is_empty():
					return g[0]
				return lv.ground([m.d.area[0], m.d.area[1]])
		return lv.plan.boss_at
	return h.position


func _walk(p: Vector3) -> void:
	var to := p
	if not lv.world.open_way(h.position, p):
		for q in lv.world.way(h.position, p):
			to = q
			if Vector2(q.x - h.position.x, q.z - h.position.z).length() > 1.0:
				break
	if _round > 0.0: # something is in his way: he goes round it for a moment
		_round -= 0.1
		to = h.position + ((to - h.position) * Vector3(1, 0, 1)).rotated(Vector3.UP, 1.1 * _side)
	_steer(to)
	await t._frames(6)
	if Vector2(p.x - h.position.x, p.z - h.position.z).length() < 1.4:
		return
	_stuck = _stuck + 0.1 if h.position.distance_to(_was) < 0.12 else 0.0
	_was = h.position
	if _stuck > 1.2:
		_stuck = 0.0
		_side = -_side
		_round = 0.8
		await _press("s_jump", 3)
