extends RefCounted
## A stand-in for a sensible first-time player of the Eight Watchers. It only
## presses the real buttons: keeps out of the fans, takes whoever turns his back,
## calls from the leaves when nothing opens up, cuts the drum when it passes by.
## Seen, it fights one or two, and from more it runs, hides and waits.
##   godot --headless --fixed-fps 24 -- --slice-stealth scene=play every=9999
##     way=breach|south|west  seed=1  secs=300  bold (runs at them)
##     rush (never hides, only fights; may go with clumsy)
##     without=call|take|leaves (what is that tool worth?)
##     clumsy (a beginner: late to see the fans, dodges one blow in four, slow to strike)
## The last line, PLAY, says how it went.

const WAYS := {"breach": Vector3(-39.5, 0, 47.5), "south": Vector3(-38.5, 0, 67.0), "west": Vector3(-65.0, 0, 77.0)}

var s ## the film script, whose buttons it borrows
var h: SliceHero
var lv: SliceLevel
var w: SliceWorld
var m: SliceMission
var grid: AStarGrid2D
var marked := {}
var path: Array[Vector3] = []
var plan_at := 0
var waited := 0
var bold := false
var hot := 0
var lowest := 100.0
var slain := 0
var _fell := {}
var clumsy := false
var rush := false
var without := ""
var _seen_blow = null ## a beginner makes up his mind once for each blow
var tally := {"seen": 0, "taken": 0, "fought": 0, "falls": 0, "calls": 0, "freed": [], "hid": 0}


func _arg(name: String, or_else: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(name + "="):
			return a.substr(name.length() + 1)
	return or_else


func _now() -> float:
	return s.n / 24.0


func _tell(what: String) -> void:
	print("%5.1f s  %s  at %.1v hp %.0f" % [_now(), what, h.position, h.hp])


func _alive(o) -> bool:
	return is_instance_valid(o) and not o.dead and o.visible


## Those who are after him right now.
func _hunters() -> Array:
	return lv.demons.filter(func(o): return _alive(o) and o.group != "boss" and not o.unaware() and o.position.distance_to(h.position) < 20.0)


func _squat(on: bool) -> void:
	if h.crouching != on:
		await s._press("s_crouch", 2)


func _sq(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x) - lv.world.x0, floori(p.z) - lv.world.z0)


func run(from) -> void:
	s = from
	h = s.h
	lv = s.lv
	w = lv.world
	m = (lv.missions[0] as SliceMission)
	grid = w._ways
	rush = "rush" in OS.get_cmdline_user_args()
	bold = rush or "bold" in OS.get_cmdline_user_args()
	clumsy = "clumsy" in OS.get_cmdline_user_args()
	without = _arg("without", "")
	seed(int(_arg("seed", "1")))
	var way := _arg("way", "breach")
	await s._low(WAYS[way])
	var was_seen := false
	while not m.done and _now() < float(_arg("secs", "300")):
		if h.dead:
			tally.falls += 1
			_tell("FALLS")
			while h.dead:
				await s._frame(Vector3.ZERO)
			path.clear()
			waited = 0
			was_seen = false
			_tell("starts again")
			continue
		lowest = minf(lowest, h.hp)
		for d in lv.demons:
			if is_instance_valid(d) and d.dead and not _fell.has(d.get_instance_id()):
				_fell[d.get_instance_id()] = true
				slain += 1
		var after := _hunters()
		if not after.is_empty():
			if not was_seen:
				tally.seen += 1
				_tell("SEEN by %d" % after.size())
			was_seen = true
			if s.n % 240 < 2:
				_tell("... hunted (%s) by %s" % [h.mover.state, after.map(func(o): return "%s %s lost %.1f %.0v" % [o.group, o.state, o.lost, o.position])])
			await _hunted(after)
			continue
		if was_seen:
			was_seen = false
			_tell("shook them off")
		if s.n % 240 < 2:
			_tell("... %s path %d waited %d cliff %s goal %.0v" % [h.mover.state, path.size(), waited, h.crouching, _goal()])
		await _sneak()
	tally.done = m.done
	print("PLAY way=%s seed=%s style=%s done=%s secs=%.0f seen=%d falls=%d taken=%d calls=%d freed_at=%s drum_cut=%s alarm=%s hp=%.0f slain=%d low=%.0f" % [way, _arg("seed", "1"), "-".join(["rush" if rush else ("bold" if bold else "careful")] + (["clumsy"] if clumsy else []) + (["no", without] if without else [])), m.done, _now(), tally.seen, tally.falls, tally.taken, tally.calls, tally.freed, m.drum_cut, m.alarm, h.hp, slain, lowest])


# ------------------------------------------------------------------ hunted
func _hunted(after: Array) -> void:
	path.clear()
	if h.mover.state == "cliff": # up is up on the screen, wherever they stand
		await s._frame(Vector3(1, 0, 1).normalized())
		return
	after.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
	var foe: SliceDemon = after[0]
	if h.hp < 50.0 and h.salves > 0 and h.heal_left <= 0.0:
		await s._press("s_heal", 2)
		return
	for d in after: # a blow is coming: roll aside
		if d.state == "windup" and d.st_t > 0.25 and d.position.distance_to(h.position) < 3.0 and h.dodge_cd <= 0.0:
			if clumsy:
				var blow := [d, roundi((s.n / 24.0 - d.st_t) * 4.0)]
				if _seen_blow == blow:
					continue
				_seen_blow = blow
				if randf() > 0.25:
					continue
			var side: Vector3 = (h.position - d.position).cross(Vector3.UP).normalized()
			await s._press("s_dodge", 2, side)
			return
	var close := after.filter(func(o): return o.position.distance_to(h.position) < 9.0).size()
	# below a cliff or up a tree there is nobody to hit: he runs instead
	var reach := absf(foe.position.y - h.position.y) < 2.0 and h.mover.grounded()
	hot += 0 if reach else 1
	if rush or (after.size() <= 2 or close <= 1 and h.hp > 40.0) and hot < 24 * 3:
		var to := (foe.position - h.position) * Vector3(1, 0, 1)
		if to.length() > 2.0:
			await s._frame(to.normalized())
		else:
			await s._press("s_attack", 2, to.normalized())
			await s._frame(Vector3.ZERO)
			if clumsy:
				await s._wait(0.35)
		return
	hot = 0
	await _flee(after)


## To leaves out of their sight, the further from them the better.
func _flee(after: Array) -> void:
	var den := Vector3.INF
	var best := -INF
	for c in ([] if without == "leaves" else w.covers):
		var p := Vector3(c.x, w.height(c.x, c.y), c.y)
		var mine := p.distance_to(h.position)
		if mine > 24.0 or mine < 5.0 or c.z < 1.0:
			continue
		var theirs := INF
		var eyes := 0
		for d in after:
			theirs = minf(theirs, d.position.distance_to(p))
			eyes += 1 if w.sees(d.eye(), p + Vector3(0, 1.0, 0)) else 0
		var worth := theirs * 1.2 - mine - eyes * 3.0
		if worth > best:
			best = worth
			den = p
	if den == Vector3.INF:
		await s._frame(((h.position - after[0].position) * Vector3(1, 0, 1)).normalized())
		return
	await _squat(false)
	var walk := Array(w.way(h.position, den))
	walk.append(den)
	for p: Vector3 in walk:
		for i in 24 * 4:
			var to := (p - h.position) * Vector3(1, 0, 1)
			if h.dead or to.length() < 0.6:
				break
			await s._frame(to.normalized())
	if h.dead:
		return
	await _squat(true)
	tally.hid += 1
	for i in 24 * 26: # sits still until they have given up
		if h.dead:
			return
		var near: Array = _hunters().filter(func(o): return o.noticing)
		if not near.is_empty():
			return
		if await _strike():
			return
		if i > 48 and not lv.demons.any(func(o): return _alive(o) and o.group == m.id and (o.state in ["search", "suspect"] or not o.unaware())):
			return
		await s._frame(Vector3.ZERO)


# ------------------------------------------------------------------ unseen
## Whoever stands within reach with his back turned.
func _strike() -> bool:
	if without == "take":
		return false
	var prey := h._silent_prey()
	if prey.is_empty() or not h.takedown.is_empty():
		return false
	# not while another would see it happen
	for o in lv.demons:
		if _alive(o) and o != prey.d and o.unaware() and o.position.distance_to(prey.d.position) < 12.0:
			var to: Vector3 = prey.d.position - o.position
			if absf(angle_difference(o.facing, atan2(to.x, to.z))) < deg_to_rad(55.0) and w.sees(o.eye(), prey.d.position + Vector3(0, 1.0, 0)):
				return false
	_tell("takes a %s" % prey.d.kind)
	tally.taken += 1
	await s._press("s_interact", 2)
	await s._wait(1.5)
	return true


func _goal() -> Vector3:
	var best := Vector3.INF
	for c in m.captives:
		if not c.free and c.at.distance_to(h.position) < best.distance_to(h.position):
			best = c.at
	if not m.drum_cut and m.drum.position.distance_to(h.position) < minf(9.0, best.distance_to(h.position)):
		best = m.drum.position
	return best


var _was := Vector3.INF
var _since := 0


func _sneak() -> void:
	if _was.distance_to(h.position) > 1.5:
		_was = h.position
		_since = s.n
	elif s.n - _since > 24 * 6 and waited == 0: # a ledge in his way: over it with a leap
		_since = s.n
		var on := ((_goal() - h.position) * Vector3(1, 0, 1)).normalized()
		await _squat(false)
		for i in 3:
			await s._press("s_jump", 2)
			for k in 16:
				await s._frame(on)
	if not bold:
		await _squat(true)
	if not rush and await _strike():
		return
	var goal := _goal()
	if goal.distance_to(h.position) < 1.75:
		var left := m.left_to_free()
		await s._press("s_interact", 34)
		if m.left_to_free() < left:
			tally.freed.append(roundi(_now()))
			_tell("FREES a scout")
		elif m.drum_cut:
			_tell("cuts the drum")
		return
	if h.position.y > goal.y + 2.5 or h.mover.state != "ground" or h.mover.floor_kind in ["limb", "perch"]:
		# up on a cliff or in a tree: over the edge and down, as a monkey would
		await s._frame(((goal - h.position) * Vector3(1, 0, 1)).normalized())
		return
	if s.n >= plan_at:
		_plan(goal)
	var here := _sq(h.position)
	var risky := false
	for k in range(1, mini(5, path.size())):
		risky = risky or marked.has(_sq(path[k]))
	if risky and not marked.has(here):
		waited += 1
		if waited > 24 * 4:
			waited = 0
			await _lure()
		else:
			await s._frame(Vector3.ZERO)
		return
	waited = maxi(0, waited - 1)
	while path.size() > 1 and Vector2(path[0].x - h.position.x, path[0].z - h.position.z).length() < 0.7:
		path.remove_at(0)
	var to: Vector3 = path[0] if path.size() > 1 else goal # atop a cliff there is no way on foot: straight on, and down
	await s._frame(((to - h.position) * Vector3(1, 0, 1)).normalized())


## Nothing opens up: into the nearest leaves, and calls one over.
func _lure() -> void:
	if without in ["call", "leaves"]:
		plan_at = 0
		await s._wait(1.0)
		return
	if h.hidden():
		_tell("calls from the leaves")
		tally.calls += 1
		await s._press("s_call", 2)
		for i in 24 * 10:
			if h.dead or not _hunters().is_empty() or await _strike():
				return
			await s._frame(Vector3.ZERO)
		return
	var den := Vector3.INF
	for c in w.covers:
		var p := Vector3(c.x, 0, c.y)
		if c.z >= 1.0 and p.distance_to(h.position) < den.distance_to(h.position) and not w.way(h.position, p).is_empty():
			den = p
	if den == Vector3.INF:
		return
	var walk := Array(w.way(h.position, den))
	walk.append(den)
	for p: Vector3 in walk:
		for i in 24 * 4:
			var to := (p - h.position) * Vector3(1, 0, 1)
			if h.dead or not _hunters().is_empty() or to.length() < 0.6:
				break
			await s._frame(to.normalized())
	if h.hidden() and not h.dead and _hunters().is_empty():
		await _lure() # and calls from there


## The way to the goal that crosses the fewest fans, as they lie now.
func _plan(goal: Vector3) -> void:
	plan_at = s.n + (36 if clumsy else 14)
	for c in marked:
		grid.set_point_weight_scale(c, marked[c])
	marked.clear()
	for d in ([] if bold else lv.demons):
		if not _alive(d) or not d.unaware() or d.position.distance_to(h.position) > 18.0:
			continue
		var k: Dictionary = SliceSenses.KINDS[d.kind]
		var r := int(k.low) + 1
		for z in range(-r, r + 1):
			for x in range(-r, r + 1):
				var far := Vector2(x, z).length()
				var off := absf(angle_difference(d.facing, atan2(x, z)))
				if far > k.low + 0.6 or off > deg_to_rad(k.arc * 0.5 + 10.0) and far > 1.2:
					continue
				var q: Vector3 = d.position + Vector3(x, 0, z)
				var c := _sq(q)
				if marked.has(c) or not grid.is_in_boundsv(c) or grid.is_point_solid(c) or w.cover_at(q.x, q.z):
					continue
				q.y = w.height(q.x, q.z) + 0.6
				if w.sees(d.eye(), q):
					marked[c] = grid.get_point_weight_scale(c)
					grid.set_point_weight_scale(c, 25.0)
	path.clear()
	for id in grid.get_id_path(w._way_sq(h.position), w._way_sq(goal)):
		path.append(Vector3(lv.world.x0 + id.x + 0.5, 0, lv.world.z0 + id.y + 0.5))
	if path.size() > 1:
		path.remove_at(0)
