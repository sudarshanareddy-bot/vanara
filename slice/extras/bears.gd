class_name SliceBears
extends SliceExtra
## Jambavan and his bears on their way. They are heavy: a jump or a wind does not carry them, so they stop before every
## gap until there is something to walk on, and then cross one behind the other. They come along when Angada leads.
##   path: [[x, z], ...]. gaps: {"3": "log_a"}: from point 3 to point 4 only over the extra of that name.
##   many: bears besides Jambavan. sets_out: [facts] from which on they follow.
##   says: {"5": [[who, words, seconds], ...]}: said once the first bear has reached that point; who: "jambavan" or "angada".
##   holds: {"7": "camp or step"}: at point 7 they stand together until that fight is won.
##   end: how they stand at the end of the way ("sit").

const PACE := 2.5
const APART := 1.9

var walkers: Array[Dictionary] = [] ## {v, leg, side, wait, paw}
var _said := {}
var _speech: Array = []
var _speech_t := 0.0
var _idle := 0.0 ## seconds without a step forward: somebody then says something useful
var _hint := 0


func first() -> Dictionary:
	return {"path": [], "gaps": {}, "many": 7, "sets_out": [], "says": {}, "holds": {}, "hints": {}}


func _pt(i: int) -> Vector3:
	var p: Array = d.path[clampi(i, 0, d.path.size() - 1)]
	return Vector3(p[0], lv.height_at(p[0], p[1]), p[1])


func begin() -> void:
	for i in int(d.many) + 1:
		var v := SliceVanara.new()
		v.set_meta("who", "jambavan" if i == 0 else "bear")
		add_child(v)
		v.setup("jambavan", Color.WHITE if i == 0 else Color("c8a080"))
		v.top_level = true
		if i > 0:
			v.scale = Vector3.ONE * (0.92 + 0.13 * fposmod(sin(i * 7.7) * 9.1, 1.0))
		walkers.append({"v": v, "leg": 0, "side": [0.0, 0.9, -0.9, 0.35, -0.6, 0.8, -0.3, 0.55][i % 8], "wait": 0.0, "paw": 0.0, "on": ""})
	_gather(0)


## All of them stand and sit round point i, in no order anybody ordered.
func _gather(i: int) -> void:
	var here := _pt(i)
	var back := (_pt(i) - _pt(i + 1)) * Vector3(1, 0, 1) if i + 1 < d.path.size() else (_pt(i) - _pt(i - 1)) * Vector3(-1, 0, -1)
	back = back.normalized()
	for n in walkers.size():
		var w := walkers[n]
		w.leg = i
		w.on = ""
		var p := here + _slot(n, back)
		p.y = lv.world.floor_at(p + Vector3(0, 1.0, 0), 0.5, false).y
		w.v.position = p
		w.v.facing = atan2(-back.x, -back.z) + 0.5 * sin(n * 3.1)
		w.v.rotation.y = w.v.facing


## Where the n-th waits behind a point.
func _slot(n: int, back: Vector3) -> Vector3:
	var row := (n + 1) / 2
	return back * (0.9 + row * 1.7) + back.cross(Vector3.UP) * ([0.0, 1.0, -1.0][0 if n == 0 else 1 + n % 2] * (0.95 + 0.2 * sin(n * 2.3)))


func setting_out() -> bool:
	return lv.story.holds(d.sets_out)


## The farthest point the first of them has reached, and the one all have reached.
func reached() -> int:
	return walkers.map(func(w): return w.leg).max()


func all_at() -> int:
	return walkers.map(func(w): return w.leg).min()


func _gap(i: int) -> SliceExtra:
	var id_: String = d.gaps.get(str(i), "")
	if id_ != "":
		for x in lv.extras:
			if x.id == id_:
				return x
	return null


func _may(i: int) -> bool:
	if d.holds.has(str(i)) and not lv.story.holds([d.holds[str(i)]]):
		return false
	var g := _gap(i)
	return g == null or (g.open() if g.has_method("open") else g.on)


func danger() -> bool:
	return lv.demons.any(func(e): return is_instance_valid(e) and not e.dead and not e.unaware() and e.state != "dormant" and e.position.distance_to(walkers[0].v.position) < 17.0)


func tick(dt: float) -> void:
	if not lv.story._cast.has("jambavan"): # he can be spoken to like everybody in the story
		lv.story._cast["jambavan"] = {"fig": walkers[0].v, "spot": -1, "called": false, "at": walkers[0].v.position}
	lv.story._cast["jambavan"].at = walkers[0].v.position
	_talks(dt)
	for w in walkers:
		w.v.tick_common(dt)
		w.v.rotation.y = w.v.facing
	var h := lv.hero
	var fight := danger()
	for g in d.gaps.values():
		for x in lv.extras:
			if x.id == g and "load" in x:
				x.load = walkers.filter(func(w): return w.on == g).size()
	if on:
		for w in walkers:
			w.v.play_clip("Idle", 0.3)
		return
	if not setting_out():
		for w in walkers:
			w.v.play_clip("Idle", 0.3)
			w.v.eyes.at = h.position + Vector3(0, 1.5, 0) if w.v.position.distance_to(h.position) < 9.0 else Vector3.INF
		return
	var led: bool = walkers.any(func(w): return w.v.position.distance_to(h.position) < 22.0)
	var moved := false
	for n in walkers.size():
		var w := walkers[n]
		if fight and w.on == "":
			_guard(w, dt)
			continue
		if not led and w.on == "":
			w.v.play_clip("Idle", 0.3)
			continue
		if _walk(n, w, dt):
			moved = true
	if moved or fight:
		_idle = 0.0
	else:
		_idle += dt
	var at := all_at()
	if _idle > 60.0 and d.hints.has(str(at)) and _hint != at + 1:
		_hint = at + 1
		_speech.append_array(d.hints[str(at)])
	for k: String in d.says:
		if not _said.has(k) and reached() >= int(k) and not fight:
			_said[k] = true
			_speech.append_array(d.says[k])
	if at >= d.path.size() - 1:
		finish()


## Shoulder to shoulder, and whoever comes too close gets a paw.
func _guard(w: Dictionary, dt: float) -> void:
	w.paw -= dt
	var foe: SliceDemon = null
	for e in lv.demons:
		if is_instance_valid(e) and not e.dead and e.state != "dormant" and e.position.distance_to(w.v.position) < (3.0 if foe == null else foe.position.distance_to(w.v.position)):
			foe = e
	if foe:
		var to: Vector3 = foe.position - w.v.position
		w.v.facing = lerp_angle(w.v.facing, atan2(to.x, to.z), clampf(dt * 8.0, 0.0, 1.0))
		if w.paw <= 0.0:
			w.paw = randf_range(2.0, 3.0)
			w.v.play_action("Sword_Attack" if w.v.anim.has_animation("Sword_Attack") else "Punch_Cross", 1.0)
			var hit := foe
			get_tree().create_timer(0.35, false).timeout.connect(func() -> void:
				if is_instance_valid(hit) and not hit.dead and hit.position.distance_to(w.v.position) < 3.6:
					hit.take_hit(16.0, w.v.position, 2.0, "", 20.0)
					SliceFx.burst(lv, hit.position + Vector3(0, 1.2, 0), "sparks", Vector3.UP, 0.5))
	w.v.play_clip("Idle", 0.2)


## One step of the n-th. True when he has moved.
func _walk(n: int, w: Dictionary, dt: float) -> bool:
	var v: SliceVanara = w.v
	var i: int = w.leg
	if i >= d.path.size() - 1:
		return _to(v, _pt(i) + _slot(n, _back(i)), dt, 0.25)
	var gap: String = d.gaps.get(str(i), "")
	if gap != "" and w.on == "":
		# he waits his turn: only so many are on it, one behind the other
		var ahead := walkers.filter(func(q): return q != w and (q.on == gap and q.v.position.distance_to(_pt(i)) < APART + 0.4))
		var turn := walkers.filter(func(q): return q.leg == i and q.on == "")
		var near: bool = v.position.distance_to(_pt(i)) < 11.0
		if not _may(i) or not ahead.is_empty() or turn.is_empty() or turn[0] != w or not near:
			return _to(v, _pt(i) + _slot(turn.find(w), _back(i)), dt, 0.3)
		w.on = gap
	elif gap == "" and not _may(i):
		return _to(v, _pt(i) + _slot(n, _back(i)), dt, 0.3)
	if gap == "": # on the open road they keep their distance
		for q in walkers.slice(0, n):
			if q.leg == i and q.v.position.distance_to(v.position) < APART and (q.v.position - v.position).dot(_pt(i + 1) - _pt(i)) > 0.0:
				v.play_clip("Idle", 0.2)
				return false
	var goal := _pt(i + 1)
	if gap != "": # first to the foot of it, then straight over
		var a := _pt(i)
		var b := _pt(i + 1)
		var way := (b - a) * Vector3(1, 0, 1)
		var k := (v.position - a).dot(way) / way.length_squared()
		var line := a.lerp(b, clampf(k, 0.0, 1.0))
		var off := Vector2(v.position.x - line.x, v.position.z - line.z).length()
		if k < 0.02 and off > 0.35:
			goal = a
		else:
			v.position.x = lerpf(v.position.x, line.x, clampf(dt * 6.0, 0.0, 1.0))
			v.position.z = lerpf(v.position.z, line.z, clampf(dt * 6.0, 0.0, 1.0))
	else:
		var way := (goal - _pt(i)) * Vector3(1, 0, 1)
		goal += way.normalized().cross(Vector3.UP) * w.side
	var close := 0.6
	if gap == "" and (i + 1 >= d.path.size() - 1 or d.gaps.has(str(i + 1)) or not _may(i + 1)) and walkers.any(func(q): return q.leg == i + 1):
		close = 11.0 # there is already one who waits: here is good enough
	if ((goal - v.position) * Vector3(1, 0, 1)).length() < close and goal != _pt(i):
		w.leg = i + 1
		w.on = ""
		return true
	return _to(v, goal, dt, 0.1, w.on != "")


func _back(i: int) -> Vector3:
	var a := _pt(mini(i, d.path.size() - 2))
	var b := _pt(mini(i, d.path.size() - 2) + 1)
	return ((a - b) * Vector3(1, 0, 1)).normalized()


func _to(v: SliceVanara, p: Vector3, dt: float, close: float, over := false) -> bool:
	var to := (p - v.position) * Vector3(1, 0, 1)
	if to.length() < close + 0.12:
		v.play_clip("Idle", 0.25)
		return false
	var step := to.normalized() * minf(PACE * dt, to.length())
	var next := v.position + step
	if not over:
		for q in walkers:
			var away: Vector3 = (next - q.v.position) * Vector3(1, 0, 1)
			if q.v != v and q.on == "" and away.length() < 1.1 and away.length() > 0.01:
				next += away.normalized() * (1.1 - away.length()) * minf(dt * 4.0, 1.0)
	var y: float = lv.world.floor_at(Vector3(next.x, v.position.y + 0.9, next.z), 0.6, true).y
	if over and y < v.position.y - 1.0 and "trace" in OS.get_cmdline_user_args():
		print("    SINKS ", v.position, " floor ", y, " deck ", lv.extras.filter(func(x): return "load" in x).map(func(x): return [x.k, x.load, x._box.y1]))
	v.position = Vector3(next.x, lerpf(v.position.y, y, clampf(dt * 12.0, 0.0, 1.0)), next.z)
	v.facing = lerp_angle(v.facing, atan2(to.x, to.z), clampf(dt * 5.0, 0.0, 1.0))
	v.rotation.y = v.facing
	v.play_clip("Walk", 0.25, PACE / 1.6) if v.anim.has_animation("Walk") else v.play_clip("Jog_Fwd", 0.25, PACE / v.stride)
	return true


# ------------------------------------------------------------------ what is said on the way
func say(lines: Array) -> void:
	_speech.append_array(lines)


func _talks(dt: float) -> void:
	_speech_t -= dt
	if _speech.is_empty() or _speech_t > 0.0 or danger() or lv.in_scene():
		return
	var l: Array = _speech.pop_front()
	var who: Node3D = lv.hero if l[0] == "angada" else walkers[0].v
	_speech_t = float(l[2]) + 0.4
	lv.hud.say("Angada" if l[0] == "angada" else "Jambavan", l[1], l[2], who)


# ------------------------------------------------------------------ after a fall, and in the save
func again() -> void:
	_gather(all_at())


func memory() -> Dictionary:
	return {"on": on, "at": all_at(), "said": _said.keys()}


func recall(m: Dictionary) -> void:
	super(m)
	for k in m.get("said", []):
		_said[k] = true
	if not walkers.is_empty():
		_gather(d.path.size() - 1 if on else int(m.get("at", 0)))


func sign_at() -> Vector3:
	return walkers[0].v.position + Vector3(0, 2.6, 0) if not walkers.is_empty() else global_position
