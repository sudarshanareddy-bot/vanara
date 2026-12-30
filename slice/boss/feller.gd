extends SliceArts
## The Tree-Feller: what do you do when he cuts down the forest you stand in? He goes to the tree Angada sits in and
## fells it; his axe sticks for a moment, and that is the time to dive. Nine trees, five, one, then the ground.
## In his file: "trees": id of the grove (extras/grove.gd), "altar": id of the altar whose water the last tree holds back,
## "leave": [trees that stand at each stage]. Kind of move "fell": wind, stuck, strokes. The last tree is the first of the
## grove's list. In the last stage "met" parried blows end him.

var _to_fell := {}
var _grove: SliceExtra
var _altar: SliceExtra
var _queue: Array = [] ## [seconds, tree]
var _met := 0
var _since := 0.0


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super(p, a, from_stage)
	for x in level.extras:
		if x.id == p.trees:
			_grove = x
		if x.id == p.altar:
			_altar = x
	for t in _surplus(from_stage):
		_grove.fell(t, t.at - _grove.trees[0].at, true)
	if from_stage >= 3 and _altar:
		_altar.free_water(true)


func _last_tree() -> Dictionary:
	return _grove.trees[0]


## What has to go so that only as many stand as this stage allows. The one he sits in stays.
func _surplus(n: int) -> Array:
	var many := int(plan.leave[n])
	var up: Array = _grove.standing()
	if many == 0:
		return up
	var out := []
	var his_: Dictionary = _grove.his()
	for t in up:
		if up.size() - out.size() > many and t != _last_tree() and t != his_:
			out.append(t)
	if up.size() - out.size() > many and not his_.is_empty() and his_ != _last_tree():
		out.append(his_)
	return out


func _every_frame(dt: float) -> void:
	super(dt)
	_since += dt
	for q in _queue.duplicate():
		q[0] -= dt
		if q[0] <= 0.0:
			_queue.erase(q)
			_grove.fell(q[1], q[1].at - _last_tree().at)
	if stage == 2 and _next == "" and _since > 16.0:
		_next = "last"


func _turn_stage() -> void:
	if stage == 2 and _last_tree().down < 0.0: # not before the last tree is down
		_next = "last"
		if state != "exposed" and not state in ["to_tree", "chop", "stuck"]:
			_set_state("chase")
			cd = 0.0
		return
	super()
	_since = 0.0
	_met = 0
	var i := 0
	for t in _surplus(stage):
		_queue.append([0.7 + i * 0.28, t])
		i += 1


func _choose(dist: float) -> String:
	if stage < 3:
		var t: Dictionary = _grove.his()
		if not t.is_empty():
			if t == _last_tree():
				return "last" if stage == 2 else "trunk"
			if _clock_t > ready_at.get("fell", 0.0):
				return "fell"
	return super(dist)


func _can(m: Dictionary) -> bool:
	return m.kind != "fell" and super(m)


# ------------------------------------------------------------------ to the tree, and the axe into it
func _go_fell() -> void:
	_to_fell = _grove.his() if move_id != "last" else _last_tree()
	if _to_fell.is_empty() or _to_fell.down >= 0.0:
		_over(0.1)
		return
	move_name = "fell"
	_set_state("to_tree")


func _on_to_tree(dt: float, _to: Vector3, _dist: float) -> void:
	var to: Vector3 = (_to_fell.at - position) * Vector3(1, 0, 1)
	var now: Dictionary = _grove.his()
	if move_id != "last" and not now.is_empty() and now != _to_fell and now != _last_tree() and to.length() > 4.5:
		_to_fell = now # he has leapt on: after him
	if _to_fell.down >= 0.0 or st_t > 7.0:
		_over(0.1)
		return
	turn_towards(to, dt, 8.0)
	if to.length() > _to_fell.r + 2.3:
		position += _towards(_to_fell.at) * speed * 1.7 * quick * dt
		play_clip("run", 0.2, 1.0)
	else:
		wind = move.wind / quick
		_glint = false
		_set_state("chop")
		_attack_clip("Boss_Cleave")


func _on_chop(dt: float, _to: Vector3, _dist: float) -> void:
	var to: Vector3 = (_to_fell.at - position) * Vector3(1, 0, 1)
	if not _warn(dt, to, 9.0):
		return
	level.kick(0.35)
	level.audio.play_at("slam", _to_fell.at, 0.0, 0.8)
	var down: bool = _grove.bite(_to_fell, position, int(move.strokes))
	if down and _to_fell == _last_tree():
		if _altar:
			_altar.free_water()
		level.slow_motion(0.8, 0.35)
		_flare(0.0)
		hp = minf(hp, max_hp * plan.stages[3].from)
		_turn_stage()
	elif down:
		_over(1.0)
	else:
		_once("stuck", "His axe sticks in the trunk! Dive")
		open_up(move.stuck, "stuck")
		if move_id == "last":
			_next = "last"


# ------------------------------------------------------------------ on his own feet
func turned_aside(clean: bool, from: Vector3) -> void:
	super(clean, from)
	if stage == 3:
		_met += 1
		if _met >= int(plan.get("met", 3)):
			hp = 0.0
			_to_his_knees()


## As long as trees stand, a picture of him from close by would only show bark.
func _portrait(dt: float, low := 0.32) -> void:
	if stage >= 3:
		super(dt, low)
