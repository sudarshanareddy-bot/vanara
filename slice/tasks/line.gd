class_name SliceBattleLine
extends SliceTask
## The step "line": two armies push against each other along a line, from
## `from` (his own side) to `to` (theirs). Every rakshasa he brings down there
## pushes the front on; time and their numbers push it back. pushed all the
## way: won. Driven back to the start: a breath, then again.
## kinds: who comes, in turn. most: how many at a time. need: how many must fall.

var front := 0.35
var _on := false
var _ours: Array = []
var _theirs: Array = []
var _flags: Array[Node3D] = []
var _foes: Array = []
var _n := 0
var _fallen := 0 ## of theirs, falls and rallies of his own not counted
var _next_t := 0.0
var _cry := 4.0
var _shown := 0.35
var _far := 1.0 ## the side of the line that lies away from the camera


func first() -> Dictionary:
	return {"goal": "Push the line forward", "from": [0, 0], "to": [0, 30], "wide": 12.0, "kinds": ["warrior", "warrior", "scout"], "most": 4, "need": 12, "begin": 0.35,
		"lost": "The line is driven back. Rally, and push again!", "cries": ["Hold the line!", "Push them back!", "For Rama!"]}


func _place(k: float, side := 0.0, ahead := 0.0) -> Vector3:
	var a := Vector2(d.from[0], d.from[1])
	var b := Vector2(d.to[0], d.to[1])
	var dir := (b - a).normalized()
	var p := a.lerp(b, k) + Vector2(-dir.y, dir.x) * side + dir * ahead
	return _ground(p.x, p.y)


func goals() -> Array:
	if done or waits():
		return []
	return [_place(front)] if entered else [_at(d.entry)]


func start() -> void:
	super()
	_on = false
	front = d.begin
	_clear()


func _clear() -> void:
	for f in _ours + _theirs + _flags:
		if is_instance_valid(f):
			f.queue_free()
	_ours.clear()
	_theirs.clear()
	_flags.clear()


## How hard they still push: their numbers run out, so whoever goes on fighting always comes through in the end.
func _press() -> float:
	return clampf(1.0 - _fallen / (float(d.need) * 1.5), 0.0, 1.0)


## A few figures on each side, always fighting; the real ones come for him.
func _draw_up() -> void:
	_clear()
	const TINTS := ["ffffff", "e8c8a0", "c8d0d8", "ffd8b0", "d0b090"]
	for i in 6:
		var v := SliceVanara.new()
		v.set_meta("who", PolyGame.of_crowd("runner", "", [3, 0, 1, 3, 2, 4][i]))
		add_child(v)
		v.setup("runner", Color(TINTS[i % 5]))
		v.set_meta("side", (i - 2.5) * float(d.wide) / 5.0 + (2.0 if i > 2 else -2.0))
		_ours.append(v)
		var r := SliceVanguard.make(["warrior", "scout"][i % 2])
		add_child(r)
		r.set_meta("side", v.get_meta("side") + 0.5)
		_theirs.append(r)
	for i in 2:
		var b := SliceProps.make("banner" if i == 0 else "black_banner")
		add_child(b)
		b.scale = Vector3.ONE * 1.3
		_flags.append(b)
	_shown = front
	_stand(0.0)


func _stand(dt: float) -> void:
	_shown = lerpf(_shown, front, clampf(dt * 1.5, 0, 1)) if dt > 0.0 else front
	var dir := _place(1.0) - _place(0.0)
	var yaw := atan2(dir.x, dir.z)
	for i in _ours.size():
		var side: float = _ours[i].get_meta("side")
		var beat := sin(lv.elapsed * 1.3 + i * 2.1) * 0.5
		for one in [[_ours[i], -0.95 + beat, yaw], [_theirs[i], 0.95 + beat, yaw + PI]]:
			var n: SliceActor = one[0]
			n.position = _place(_shown, side, one[1])
			n.rotation.y = one[2]
			if n.action == "":
				n.play_action(["Sword_Regular_A", "Melee_Hook", "Zombie_Scratch", "Hit_Chest"][randi() % 4], randf_range(0.8, 1.1), 0.15)
	if dt <= 0.0: # both standards on the far side of the line: one on the camera's side hides him
		_far = 1.0 if _place(_shown, 5.0).distance_to(lv.cam.global_position) > _place(_shown, -5.0).distance_to(lv.cam.global_position) else -1.0
	_flags[0].position = _place(_shown, (d.wide * 0.5 + 1.5) * _far, -3.0)
	_flags[1].position = _place(_shown, (d.wide * 0.5 + 1.5) * _far, 3.5)


func tick(dt: float) -> bool:
	if done:
		return false
	var h := lv.hero
	var far := h.position.distance_to(_place(front))
	if not entered:
		if area_dist(h.position) > 0.0 and h.position.distance_to(_at(d.entry)) > 6.0:
			if d.main:
				lv.hud.objective(d.goal)
			return d.main
		_enter()
	if _ours.is_empty():
		_draw_up()
		_on = true
		_next_t = 1.0
		lv.audio.play("wardrum", -5.0)
	_stand(dt)
	for f in _foes.duplicate():
		if not is_instance_valid(f) or f.dead:
			_foes.erase(f)
			_fallen += 1
			front += 1.0 / float(d.need) * (1.0 - float(d.begin))
			lv.audio.tone("bell", -14.0, 0.8 + front * 0.5)
	front -= dt * 0.004 * _press() * (1.0 + _foes.size() * 0.5) * (2.0 if far > 25.0 else 1.0)
	_next_t -= dt
	if _next_t <= 0.0 and _foes.size() < int(d.most) and front < 1.0:
		_next_t = 1.6
		var p := _place(minf(front + 0.12, 1.0), randf_range(-0.5, 0.5) * d.wide, 5.0)
		_foes.append_array(_send_wave([[d.kinds[_n % d.kinds.size()], p.x, p.z]]))
		_n += 1
	_cry -= dt
	if _cry <= 0.0:
		_cry = randf_range(9.0, 15.0)
		lv.hud.say("The vanaras", d.cries[randi() % d.cries.size()], 2.2)
	if front >= 1.0:
		front = 1.0
		_finish()
		return false
	if front <= 0.02:
		lv.hud.toast(d.lost)
		front = d.begin
		_send_away(_foes)
		_foes.clear()
		_next_t = 4.0
	lv.hud.objective("%s    Ground won %d%%" % [d.goal, int(100.0 * clampf((front - 0.02) / 0.98, 0, 1))])
	return true


func _finish() -> void:
	super()
	_send_away(_foes)
	_foes.clear()
	for r in _theirs:
		SliceFx.burst(lv, r.position + Vector3(0, 1, 0), "ash", Vector3.UP, 1.0)
		r.queue_free()
	_theirs.clear()
	for v: SliceVanara in _ours:
		var up := v.position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
		v.leap(_ground(up.x, up.z), randf() * 0.6, 0.9)
		get_tree().create_timer(9.0).timeout.connect(func():
			if is_instance_valid(v):
				v.leap(v.position + Vector3(0, 9, 14), 0.0, 1.4, v.queue_free))
	_ours.clear()


func reset() -> void:
	super()
	if not done:
		_send_away(_foes)
		_foes.clear()
		front = maxf(front - 0.1 * _press(), d.begin)
		_next_t = 3.0


func memory() -> Dictionary:
	var m := super()
	m.front = front
	m.fallen = _fallen
	return m


func recall(s: Dictionary) -> void:
	super(s)
	_fallen = int(s.get("fallen", 0))
	front = clampf(float(s.get("front", d.begin)), d.begin, 0.95)


func at_once() -> int:
	return 3
