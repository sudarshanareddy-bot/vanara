extends SliceExtra
## A log for two bearers. Alone he only gets one end off the ground; then somebody comes and takes the other end. They lift it
## together, and it goes only as fast as both walk: the other keeps his end, and on a bend he has to walk round.
##   {"do": "long_log", "id", "at", "yaw", "to": [x, z], "other": {who, look, tint, name}, "from": where he waits [x, z],
##    "lines": [[who, words, seconds], ...] said before he may take it, "before": facts}

const HALF := 2.3 ## metres from the middle to each bearer
const PACE := 0.36
const HIGH := 1.47 ## where a shoulder is

var state := 0 ## 0 it lies, 1 tried alone, 2 they talk, 3 he may take the end, 4 on their shoulders
var _log: Node3D
var _him: SliceVanara
var _t := 0.0
var _said := 0
var _mine := Vector3.ZERO ## the end he has, on the ground
var _his := Vector3.ZERO
var _up := 0.0 ## 0 on the ground, 1 on the shoulders
var _down := false


func first() -> Dictionary:
	return {"yaw": 0.0, "to": [0, 0], "other": {"who": "sugriva_exile", "look": "king", "name": "Sugriva", "tint": "ffffff"}, "from": [0, 0], "lines": [], "before": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < HALF + 1.4 or Vector2(x - d.to[0], z - d.to[1]).length() < 2.0


func begin() -> void:
	var way := Vector3(sin(deg_to_rad(d.yaw)), 0, cos(deg_to_rad(d.yaw)))
	_mine = lv.ground(d.at) + way * HALF
	_his = lv.ground(d.at) - way * HALF
	_log = Node3D.new()
	_log.top_level = true
	add_child(_log)
	var m := SliceMason.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var rings := []
	for i in 13: # a trunk is never a tube: thicker at the root, a little crooked
		var k := i / 12.0
		rings.append([lerpf(0.185, 0.145, k) * rng.randf_range(0.95, 1.05), k * 5.6])
	m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, -2.8))
	m.turned("wood", Vector3.ZERO, [[0.0, 0.0]] + rings + [[0.0, 5.6]], 14)
	for q in [[-0.012, 0.0, rings[0][0]], [5.6, 5.612, rings[-1][0]]]: # freshly cut: the pale wood shows at both ends
		m.turned("pale", Vector3.ZERO, [[0.0, q[0]], [q[2] * 0.9, q[0]], [q[2] * 0.9, q[1]], [0.0, q[1]]], 14)
	m.at = Transform3D()
	for q in [[-1.3, 0.9, 0.16], [0.7, -0.7, 0.13], [1.9, 2.4, 0.12]]: # stumps of boughs
		var out := Vector3(cos(q[1]), sin(q[1]), 0.35).normalized()
		m.bar("deep", Vector3(0, 0, q[0]), Vector3(0, 0, q[0]) + out * (0.16 + q[2]), 0.05)
	m.put(_log)
	_him = SliceVanara.new()
	add_child(_him)
	_him.top_level = true
	_him.set_meta("who", d.other.who)
	_him.setup(d.other.look, Color(d.other.get("tint", "ffffff")))
	_him.near(true)
	_him.position = lv.ground(d.from)
	_him.visible = false
	_lie()


func _lie() -> void:
	var a := lv.ground([_his.x, _his.z])
	var b := lv.ground([_mine.x, _mine.z])
	var h := lerpf(0.17, HIGH, _up)
	var tried := sin(clampf(_t / 1.8, 0.0, 1.0) * PI) * 0.75 if state == 1 else 0.0
	var side := (b - a).normalized().cross(Vector3.UP) * 0.24 * _up # beside the head, on the shoulder
	_log.global_position = (a + b) * 0.5 + Vector3(0, h + tried * 0.5, 0) + side
	var way := b + Vector3(0, tried, 0) - a
	_log.global_basis = Basis.looking_at(way.normalized(), Vector3.UP, true)


func tick(dt: float) -> void:
	if on:
		return
	var h := lv.hero
	_him.visible = lv.story.holds(d.before)
	if not _him.visible:
		return
	_t += dt
	match state:
		0:
			_him.play_clip("Idle", 0.3)
			_look(h.position, dt)
			if _near_end(h.position) and h.mover.grounded() and lv.loose.held == null:
				lv.tip = "[s_interact]  Lift the log"
				if Input.is_action_just_pressed("s_interact") and h.input_enabled:
					if h.position.distance_to(_his) < h.position.distance_to(_mine):
						var q := _mine
						_mine = _his
						_his = q
					state = 1
					_t = 0.0
					h.facing = atan2(_mine.x - h.position.x, _mine.z - h.position.z)
					h.play_action("Rope_Pull", 0.8, 0.12)
					lv.loose.yoke = 0.05
		1:
			_lie()
			if _t >= 1.8:
				lv.audio.play_at("slam", _mine, -8.0, 0.8)
				SliceFx.burst(lv, _mine, "dust", Vector3.UP, 0.6)
				lv.loose.yoke = 1.0
				state = 2
				_t = 0.0
				_said = 0
		2:
			var there := _goes(_him, _his + (_his - _mine).normalized() * 0.35, 2.6, dt)
			if there:
				_look(h.position, dt)
				_him.play_clip("Talk_1" if _said > 0 and _said <= d.lines.size() and d.lines[_said - 1][0] == d.other.name else "Idle", 0.35)
			if _t > 0.0 and _said < d.lines.size() and (there or _said > 0):
				var l: Array = d.lines[_said]
				_t = -float(l[2])
				_said += 1
				lv.hud.say(l[0], l[1], l[2], _him if l[0] == d.other.name else h)
			elif _t > 0.0 and _said >= d.lines.size() and there:
				state = 3
		3:
			_look(_mine, dt)
			_him.play_clip("Idle", 0.35)
			if h.position.distance_to(_mine) < 1.7 and h.mover.grounded() and lv.loose.held == null: # not with a stone over his head
				lv.tip = "[s_interact]  Lift it together"
				if Input.is_action_just_pressed("s_interact") and h.input_enabled:
					state = 4
					_t = 0.0
					lv.loose.yoke = 0.05
					h.play_action("PickUp_Table", 0.8, 0.12)
					_him.play_action("PickUp_Table", 0.8, 0.12)
			else:
				lv.tip = "Take your end of the log"
		4:
			_carry(dt)


func _near_end(p: Vector3) -> bool:
	return minf(p.distance_to(_mine), p.distance_to(_his)) < 1.6


func _look(at: Vector3, dt: float) -> void:
	var to := at - _him.position
	_him.facing = lerp_angle(_him.facing, atan2(to.x, to.z), clampf(dt * 5.0, 0.0, 1.0))
	_him.rotation.y = _him.facing


## He walks there. True when he has come.
func _goes(who: SliceVanara, to: Vector3, pace: float, dt: float) -> bool:
	var way := (to - who.position) * Vector3(1, 0, 1)
	if way.length() < 0.25:
		return true
	var p: Vector3 = lv.world.walk(who.position, who.position + way.normalized() * minf(pace * dt, way.length()), 0.35).p
	who.position = lv.ground([p.x, p.z])
	who.facing = lerp_angle(who.facing, atan2(way.x, way.z), clampf(dt * 7.0, 0.0, 1.0))
	who.rotation.y = who.facing
	who.play_clip("Walk", 0.25, pace / who.stride)
	return false


func _carry(dt: float) -> void:
	var h := lv.hero
	var goal := lv.ground(d.to)
	if _down: # they lower it
		_up = move_toward(_up, 0.0, dt / 1.3)
		_hands(h)
		_lie()
		if _up <= 0.0:
			lv.audio.play_at("slam", goal, -10.0, 0.9)
			_let_go()
			finish()
		return
	if _up < 1.0:
		_mine = _mine.lerp(h.position, clampf(dt * 4.0, 0.0, 1.0))
		_up = move_toward(_up, 1.0, dt / 1.4)
		if _up >= 1.0:
			lv.loose.yoke = PACE
	else:
		_mine = h.position
		var way := (_mine - _his) * Vector3(1, 0, 1)
		var was := _his
		var to := _mine - way.normalized() * HALF * 2.0
		var p: Vector3 = lv.world.walk(_his, _his + ((to - _his) * Vector3(1, 0, 1)).limit_length(2.9 * dt), 0.38).p
		_his = lv.ground([p.x, p.z])
		way = (_mine - _his) * Vector3(1, 0, 1)
		var off := way.length() - HALF * 2.0
		if absf(off) > 0.02: # the wood does not stretch: whoever is held back holds the other
			var q: Vector3 = lv.world.walk(h.position, h.position - way.normalized() * off, 0.4).p
			h.position = Vector3(q.x, h.position.y, q.z)
			h.mover.place(h.position)
			_mine = h.position
		var went := Vector2(_his.x - was.x, _his.z - was.z).length() / maxf(dt, 0.0001)
		_him.play_clip("Load_Walk" if went > 0.25 else "Load", 0.3, clampf(went / 1.15, 0.5, 2.0) if went > 0.25 else 1.0)
	_him.position = _his
	var along := (_mine - _his) * Vector3(1, 0, 1)
	_him.facing = lerp_angle(_him.facing, atan2(along.x, along.z), clampf(dt * 8.0, 0.0, 1.0))
	_him.rotation.y = _him.facing
	_make_room(dt)
	_lie()
	_hands(h)
	if _up >= 1.0 and Vector2(((_mine + _his) * 0.5 - goal).x, ((_mine + _his) * 0.5 - goal).z).length() < 3.0:
		lv.tip = "[s_interact]  Lay it down"
		if Input.is_action_just_pressed("s_interact"):
			_down = true
			lv.loose.yoke = 0.05


## Whoever walks along with them keeps clear of the log: it hangs as high as a head.
func _make_room(dt: float) -> void:
	var a := Vector2(_his.x, _his.z)
	var b := Vector2(_mine.x, _mine.z)
	var way := (b - a).normalized()
	for q in lv.allies.band:
		var p := Vector2(q.position.x, q.position.z)
		var near_ := Geometry2D.get_closest_point_to_segment(p, a - way * 0.8, b + way * 0.8)
		var off := p - near_
		if off.length() >= 1.1 or q.leaping():
			continue
		var out := off.normalized() if off.length() > 0.05 else way.orthogonal()
		var to: Vector3 = lv.world.walk(q.position, q.position + Vector3(out.x, 0, out.y) * minf(3.0 * dt, 1.1 - off.length()), 0.35).p
		q.position = Vector3(to.x, q.position.y, to.z)


func _hands(h: SliceHero) -> void:
	var way := (_log.global_basis.z * Vector3(1, 0, 1)).normalized()
	h.look.reach_to(_log.global_position + way * (HALF - 0.05) - Vector3(0, 0.1, 0) + h.forward() * 0.22, _up, 0.16)


func _let_go() -> void:
	lv.loose.yoke = 1.0
	lv.hero.look.reach_to(Vector3.ZERO, 0.0)


func sign_at() -> Vector3:
	return (lv.ground(d.to) if state == 4 else _mine) + Vector3(0, 1.6, 0)


func again() -> void: # he fell into the water, or began from a lamp
	if not on and state == 4:
		_let_go()
		state = 3
		_up = 0.0
		_lie()


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		_him.visible = false
		_log.visible = false
