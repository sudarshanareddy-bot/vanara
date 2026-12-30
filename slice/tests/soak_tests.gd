extends "res://slice/tests/walk_tests.gd"
## A monkey at the buttons: it runs, jumps, climbs, strikes, throws and dodges
## without any plan, in any level, and after every frame looks whether something
## is where nothing can be: inside a wall, under the earth, in the air without a
## reason, two bodies in one place, or Angada held fast although a stick is pushed.
##   godot --headless --fixed-fps 60 -- --slice-tests part=soak level=<id> [secs=120] [seed=1]

var _seen := {} ## fault -> [how often, first words]
var _since := {} ## "who fault" -> seconds it has lasted
var _was := {} ## who -> where he was a frame ago
var _rng := RandomNumberGenerator.new()


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	h = lv.hero
	h.max_hp = 99999.0
	h.hp = 99999.0
	lv.using_pad = true
	var secs := 120.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("secs="):
			secs = float(a.substr(5))
		elif a.begins_with("seed="):
			_rng.seed = int(a.substr(5))
	seed(_rng.seed)
	var places := _places()
	var goal := h.position
	var goal_t := 0.0
	var act_t := 0.0
	var turn := 0.0
	var still_from := h.position
	var still_t := 0.0
	var lost := 0.0
	var pushed := false
	var began := lv.elapsed
	var frames := 0
	while frames < secs * 60.0:
		frames += 1
		goal_t -= 1.0 / 60.0
		act_t -= 1.0 / 60.0
		if not lv.story.talk.is_empty() or lv.hud._in_scene:
			if frames % 20 == 0:
				Input.action_press("s_interact")
			elif frames % 20 == 4:
				Input.action_release("s_interact")
		if goal_t <= 0.0 or _flat(goal, h.position) < 1.5:
			goal = places[_rng.randi() % places.size()]
			for q in 6: # rather something near: there is more to bump into
				var o: Vector3 = places[_rng.randi() % places.size()]
				if _flat(o, h.position) < _flat(goal, h.position) and _flat(o, h.position) > 3.0:
					goal = o
			goal_t = _rng.randf_range(4.0, 12.0)
			turn = 0.0
		if act_t <= 0.0:
			act_t = _rng.randf_range(0.1, 0.9)
			for a in ["s_attack", "s_heavy", "s_jump", "s_dodge", "s_hang", "s_interact", "s_crouch", "s_power"]:
				Input.action_release(a)
			var r := _rng.randf()
			var a := "s_jump" if r < 0.3 else "s_attack" if r < 0.5 else "s_heavy" if r < 0.6 else "s_dodge" if r < 0.72 else "s_interact" if r < 0.8 else "s_hang" if r < 0.85 else "s_crouch" if r < 0.88 else "s_next" if r < 0.92 else ""
			if a != "":
				Input.action_press(a)
			turn = _rng.randf_range(-1.2, 1.2) if _rng.randf() < 0.35 else 0.0
		elif act_t < 0.05:
			Input.action_release("s_next")
		_steer(h.position + ((goal - h.position) * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, turn) * 5.0)
		await t._frames(1)
		if not is_instance_valid(lv) or lv.stage in ["won", "lost"]:
			break
		pushed = h.input_enabled and lv.mode == "play" and h.action_left <= 0.0 and not h.attacking() and lv.story.talk.is_empty() and not lv.hud._in_scene and h.takedown.is_empty()
		_look(1.0 / 60.0)
		# held fast?
		if not pushed or h.position.distance_to(still_from) > 0.6:
			still_from = h.position
			still_t = 0.0
		still_t += 1.0 / 60.0
		if still_t > 4.0:
			_fault("Angada is held fast", "%s at %s, goal %s" % [h.mover.state, h.position, goal])
			still_t = 0.0
			lost += 1.0
			goal_t = 0.0
	_stop()
	for f in _seen:
		print("  FAULT %dx %s: %s" % [_seen[f][0], f, _seen[f][1]])
	print("  %s: %.0f s of play, %d enemies left" % [lv.plan.id, lv.elapsed - began, lv._live_demons()])
	t._check(_seen.is_empty(), "%s: nothing is where nothing can be" % lv.plan.id)


## Where there is something to run into.
func _places() -> Array:
	var out := []
	for d in lv.demons:
		if is_instance_valid(d):
			out.append(d.position)
	for b in lv.world.boxes:
		out.append(Vector3(b.c.x, 0, b.c.y))
	for c in lv.world.covers:
		out.append(Vector3(c.x, 0, c.y))
	for q in lv.world.stones:
		out.append(q.xf.origin)
	for l in lv.world.limbs.values():
		for q in l:
			if q.prev == null and out.size() % 7 == 0:
				out.append(q.a)
	return out


func _fault(what: String, words: String) -> void:
	if not _seen.has(what):
		_seen[what] = [0, words]
	_seen[what][0] += 1
	if _seen[what][0] <= 4:
		print("    %.1f s %s: %s" % [lv.elapsed, what, words])


## A fault counts once it has lasted.
func _lasts(who: Object, what: String, is_so: bool, dt: float, long: float, words: Callable) -> void:
	var k := "%d %s" % [who.get_instance_id(), what]
	if not is_so:
		_since.erase(k)
		return
	var was: float = _since.get(k, 0.0)
	_since[k] = was + dt
	if was < long and was + dt >= long:
		_fault(what, words.call())


## The walls that hold this point.
func _walls(p: Vector3) -> String:
	var out := ""
	for b in lv.world.boxes:
		var q := b.local(p).abs()
		if q.x < b.h.x + 0.4 and q.y < b.h.y + 0.4 and p.y < b.y1 + 1.0 and p.y > b.y0 - 2.0:
			out += " [mid %.1f %.1f half %.1f %.1f from %.1f to %.1f]" % [b.c.x, b.c.y, b.h.x, b.h.y, b.y0, b.y1]
	return out


func _look(dt: float) -> void:
	var w := lv.world
	var p := h.position
	var mid := p + h.basis.y * SliceMover.HIPS # letting go of a bough he turns about his middle
	if not p.is_finite():
		_fault("Angada is nowhere", str(p))
	var id := h.get_instance_id()
	if _was.has(id):
		var far: float = minf(mid.distance_to(_was[id][0]), p.distance_to(_was[id][2]))
		if far > (1.1 if h.mover.state == "ground" and _was[id][1] == "ground" else 0.95) and h.takedown.is_empty():
			_fault("Angada jumps in one frame", "%.2f m, %s to %s, from %s to %s, walls there%s, here%s" % [far, _was[id][1], h.mover.state, _was[id][2], p, _walls(_was[id][2]), _walls(p)])
	_was[id] = [mid, h.mover.state, p]
	var hs := func() -> String: return "%s on %s at %s%s" % [h.mover.state, h.mover.floor_kind, p, _walls(p)]
	_lasts(h, "Angada is inside a wall", h.mover.state != "hoist" and w.in_stone(p + Vector3(0, 0.8, 0)), dt, 0.2, hs)
	_lasts(h, "Angada is under the earth", h.mover.state == "ground" and p.y < w.height(p.x, p.z) - 0.2, dt, 0.2, hs)
	_lasts(h, "Angada stands on air", h.mover.state == "ground" and h.caught == null and p.y > w.floor_at(p, 0.3).y + 0.2, dt, 0.3, hs)
	_lasts(h, "Angada falls without end", h.mover.state == "air" and h.mover.lift <= 0.0, dt, 6.0, hs)
	var n := lv.demons.size()
	for i in n:
		var d = lv.demons[i]
		if not is_instance_valid(d) or d.state in ["dormant", "emerge"]:
			continue
		var q: Vector3 = d.position
		var name_: String = "%s (%s)" % [d.kind, d.state]
		var ds := func() -> String: return "%s at %s%s" % [name_, q, _walls(q)]
		if not q.is_finite():
			_fault("an enemy is nowhere", name_)
			continue
		var di: int = d.get_instance_id()
		if _was.has(di) and q.distance_to(_was[di][0]) > 0.9 and not d.dead and not d.state in ["held", "blink"]:
			_fault("an enemy jumps in one frame", "%.2f m, %s, was %s, at %s" % [q.distance_to(_was[di][0]), name_, _was[di][1], q])
		_was[di] = [q, d.state]
		if d.dead or d.carried or d.seized:
			continue
		_lasts(d, "an enemy is inside a wall", w.in_stone(q + Vector3(0, 0.8, 0)), dt, 0.3, ds)
		var ground := w.height(q.x, q.z)
		_lasts(d, "an enemy is under the earth", q.y < ground - 0.25 and not w.in_hole(q.x, q.z), dt, 0.3, ds)
		_lasts(d, "an enemy stands on air", d.fly == Vector3.ZERO and d.fall == 0.0 and d.state != "leap" and q.y > w.floor_at(q, 0.4, false).y + 0.3, dt, 0.4, ds)
		if d.group != "boss" and h.takedown.is_empty() and absf(q.y - p.y) < 1.0:
			_lasts(d, "Angada stands in an enemy", Vector2(q.x - p.x, q.z - p.z).length() < 0.35, dt, 0.6, ds)
		for j in range(i + 1, n):
			var o = lv.demons[j]
			if is_instance_valid(o) and not o.dead and not o.state in ["dormant", "emerge"] and absf(o.position.y - q.y) < 1.0:
				_lasts(d, "two enemies in one place %d" % 0, Vector2(q.x - o.position.x, q.z - o.position.z).length() < 0.35, dt, 0.8, ds)
	if lv.get("loose") and lv.loose:
		for th in lv.loose.all:
			if th.kind == "body" or not is_instance_valid(th.node) or not th.node.visible:
				continue
			var q: Vector3 = lv.loose.place_of(th)
			var ts := func() -> String: return "%s (%s) at %s" % [th.kind, th.state, q]
			_lasts(th, "a thing is under the earth", q.y < w.height(q.x, q.z) - 0.35, dt, 0.3, ts)
			_lasts(th, "a thing hangs in the air", th.state == "lies" and q.y > w.floor_at(q, 0.3).y + 0.3, dt, 0.5, ts)
			_lasts(th, "a thing flies without end", th.state in ["flies", "rolls"], dt, 15.0, ts)
