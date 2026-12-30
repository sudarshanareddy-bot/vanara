extends "res://slice/tests/walk_tests.gd"
## part=pace level=<id>: what happens, second by second? The walking robot goes the way at Angada's real pace, fights with the
## real buttons and writes down what there is to do, to fear or to find. What it cannot judge gets a time from the level's file:
## "takes": seconds on a step or on "boss" (else 60 for a puzzle, 120 for a boss); talks count as long as they are read.
## Rules (docs/MAKING-LEVELS.md, "Pace"): danger or a goal one can see within 30 s; nothing empty for over 20 s; something new
## at least every 120 s; no talk over 90 s.

const EMPTY := 20.0
const FIRST := 30.0
const FRESH := 120.0
const TALK := 90.0
var _line: Array = [] ## [seconds, what]: "" is walking with nothing going on
var _extra := 0.0 ## seconds added for what the robot skips
var _mute := false


func run(from: Node, level: SliceLevel) -> void:
	lv = level
	h = lv.hero
	_watch_()
	await super(from, level)
	_mute = true
	_report()


func _now() -> float:
	return lv.elapsed + _extra


func _watch_() -> void:
	while is_instance_valid(lv) and not _mute:
		_note(_going_on())
		await lv.get_tree().create_timer(0.25, false, true).timeout


func _note(what: String) -> void:
	if not _mute and (_line.is_empty() or _line[-1][1] != what):
		_line.append([_now(), what])


## What is there for him at this moment?
func _going_on() -> String:
	if not lv.story.talk.is_empty() or lv.in_scene():
		return _line[-1][1] if not _line.is_empty() and _line[-1][1].begins_with("talk") else "talk"
	if lv.stage == "boss":
		return "boss"
	for x: SliceExtra in lv.extras:
		if x.offers() != "":
			return x.offers()
	var calm := ""
	for f in lv.demons:
		if is_instance_valid(f) and not f.dead and f.visible:
			var far: float = f.position.distance_to(h.position)
			if f.state == "flee" and far < 40.0:
				return "chase " + f.group
			if not f.unaware() and far < 18.0:
				return "fight " + f.group
			if far < 24.0 and f.unaware():
				calm = "foes near " + f.group
	if calm != "":
		return calm
	for x: SliceExtra in lv.extras:
		if x.d.do == "find" and not x.on and x.position.distance_to(h.position) < 14.0:
			return "find " + x.id
	return ""


## Something the robot passes over takes a player so long.
func _takes(what: String, secs: float) -> void:
	_note(what)
	_extra += secs
	_line.append([_now(), _going_on()])


func _wants(id: String, usual: float) -> float:
	for q in lv.plan.d.get("tasks", []):
		if q.id == id:
			return float(q.get("takes", usual))
	return usual


func _talk_on() -> void:
	if lv.story.talk.is_empty():
		return
	var words := 0
	for l in lv.story.talk.get("lines", []):
		words += str(l[1]).split(" ").size() + 2
	_takes("talk " + str(lv.story.talk.get("id", "")), words / 2.7)
	await super()


func _fair(some: Array) -> bool:
	var foe: SliceDemon = null
	for f in some:
		if is_instance_valid(f) and not f.dead and (foe == null or f.position.distance_to(h.position) < foe.position.distance_to(h.position)):
			foe = f
	if foe == null:
		return false
	var p := foe.position
	if _flat(p, h.position) > 3.0 and not lv.world.open_way(h.position, p):
		for q in lv.world.way(h.position, p):
			p = q
			if _flat(q, h.position) > 1.0:
				break
	h.hp = h.max_hp
	_steer(p)
	if foe.position.distance_to(h.position) < 2.4:
		await _press("s_attack")
	await t._frames(2)
	return true


func _go(p: Vector3, near := 1.2) -> void:
	var best := INF
	var still := 0
	for q in _road(p): # he keeps to the trodden way
		await _go(q, 2.5)
	while _flat(p, h.position) > near:
		h.hp = h.max_hp # a lamp gives him his own health back, and he fights without care
		var foes: Array = lv.demons.filter(func(f): return is_instance_valid(f) and not f.dead and f.visible and f != lv.boss and f.state != "flee" and not f.unaware() and f.position.distance_to(h.position) < 14.0 and absf(f.position.y - h.position.y) < 4.0)
		var until := lv.elapsed + 45.0
		while not foes.is_empty() and lv.elapsed < until and await _fair(foes):
			best = INF
		if lv.elapsed >= until:
			_slay_all(foes)
		var to := p
		if not lv.world.open_way(h.position, p):
			for q in lv.world.way(h.position, p):
				to = q
				if _flat(q, h.position) > 1.0:
					break
		_steer(to)
		await _talk_on()
		await t._frames(3)
		var far := _flat(p, h.position)
		if far < best - 0.3:
			best = far
			still = 0
		else:
			still += 1
		if still > 60:
			_takes("leaps and climbs", h.position.distance_to(p) / 3.5)
			_carried += 1
			print("    leaps from %s to %s (%s on %s, pace %.2f)" % [h.position.round(), p.round(), h.mover.state, h.mover.floor_kind, h.stone_pace])
			await _put(p)
			break
	_stop()


## The corners of the trodden way between here and there.
func _road(p: Vector3) -> Array:
	var way: Array = lv.plan.d.get("trail", [])
	if way.is_empty() or _flat(p, h.position) < 16.0:
		return []
	var at := func(q: Vector3) -> int:
		var best := 0
		for i in way.size():
			if Vector2(way[i][2] - q.x, way[i][3] - q.z).length() < Vector2(way[best][2] - q.x, way[best][3] - q.z).length():
				best = i
		return best
	var a: int = at.call(h.position)
	var b: int = at.call(p)
	return range(a, b).map(func(i): return lv.ground([way[i][2], way[i][3]]))


## Whoever is out of breath under a tree: he takes the nearest crowns to him and drops.
func _hunt(m: SliceTask) -> void:
	await _go(m._at(m.d.at), 8.0)
	var until := lv.elapsed + 90.0
	while not m.done and lv.elapsed < until:
		await t._frames(3)
		var r: SliceDemon = m.runner
		if not is_instance_valid(r) or r.dead or not h.takedown.is_empty():
			continue
		if not h._silent_prey().is_empty() and h.mover.perch:
			await _press("s_interact")
			continue
		_steer(r.position)
		if h.mover.state in ["ground"] and h.mover.perch_ahead(((r.position - h.position) * Vector3(1, 0, 1)).normalized()) and not (h.mover.perch and _flat(h.position, r.position) < 6.0):
			await _press("s_jump")
	_stop()
	t._check(m.done, "the runner is brought down from a tree")


func _do(m: SliceTask) -> void:
	if m.d.type == "chase" and not m.d.rests.is_empty():
		await _hunt(m)
		return
	if m.d.type in ["solve", "gift"]:
		await _go(m._at(m.d.entry if m.d.entry != null else m.d.area), 2.0)
		_takes("puzzle " + m.id, _wants(m.id, 60.0))
	elif m.d.type == "talk" and m.d.say != "":
		var words := 0
		for q in lv.story.d.talks.filter(func(q): return q.id == m.d.say):
			for l in q.lines:
				words += str(l[1]).split(" ").size() + 2
		_takes("talk " + m.d.say, words / 2.7)
	elif _wants(m.id, 0.0) > 0.0:
		_takes("step " + m.id, _wants(m.id, 0.0))
	await super(m)


func _boss() -> void:
	await _go(lv.plan.boss_at, 14.0)
	_note("boss")
	var began := _now()
	_mute = true
	await super()
	_mute = false
	_extra += began + float(lv.plan.d.get("boss", {}).get("takes", 120.0)) - _now()


func _report() -> void:
	_line.append([_now(), "end"])
	var parts: Array = [] # short flickers belong to what is round them
	for i in _line.size() - 1:
		var secs: float = _line[i + 1][0] - _line[i][0]
		if secs < 1.0 and not parts.is_empty():
			parts[-1][1] += secs
		elif not parts.is_empty() and parts[-1][2] == _line[i][1]:
			parts[-1][1] += secs
		elif secs > 0.0:
			parts.append([_line[i][0], secs, _line[i][1]])
	var seen := {}
	var first_ := -1.0
	var last := 0.0
	var gap := [0.0, 0.0]
	var empty := []
	var walks := 0.0
	var long_talk := 0.0
	print("  the time line of %s:" % lv.plan.id)
	for p in parts:
		var what: String = p[2] if p[2] != "" else "walking, nothing going on"
		print("    %3d:%02d %4.0f s  %s%s" % [int(p[0]) / 60, int(p[0]) % 60, p[1], what, "" if p[2] == "" or seen.has(p[2]) else "  (new)"])
		if p[2] == "":
			walks += p[1]
			if p[1] > EMPTY:
				empty.append("%d:%02d, %.0f s" % [int(p[0]) / 60, int(p[0]) % 60, p[1]])
			continue
		if p[2].begins_with("talk"):
			long_talk = maxf(long_talk, p[1])
		elif first_ < 0.0:
			first_ = p[0]
		if not seen.has(p[2]):
			seen[p[2]] = true
			if p[0] - last > gap[0]:
				gap = [p[0] - last, last]
			last = p[0]
	print("  %d minutes, %.0f s of them empty walking, %d different things" % [int(_now() / 60.0), walks, seen.size()])
	t._check(first_ >= 0.0 and first_ <= FIRST, "danger or something to do within %.0f s (%.0f s)" % [FIRST, first_])
	t._check(empty.is_empty(), "nothing is empty for over %.0f s (%s)" % [EMPTY, "; ".join(empty) if not empty.is_empty() else "none"])
	t._check(gap[0] <= FRESH, "something new every %.0f s (longest wait %.0f s, from %d:%02d)" % [FRESH, gap[0], int(gap[1]) / 60, int(gap[1]) % 60])
	t._check(long_talk <= TALK, "no talk over %.0f s (%.0f s)" % [TALK, long_talk])
