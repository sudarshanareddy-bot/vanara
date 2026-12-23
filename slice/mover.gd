class_name SliceMover
extends RefCounted
## How Angada gets about: running, jumping, climbing anything, swimming.
## Works in small fixed steps so a slow computer moves him the same way.

const SPEED := 5.6
const AIR_SPEED := 6.4
const JUMP := 10.6 ## about 2.1 m up
const DOUBLE := 10.0
const CLIMB := 3.6
const LEAP_UP := 10.0 ## speed of a bound up a trunk
const SWIM := 3.8
const HOLD := 0.3 ## how far his middle stays off the bark
const GIRTH := 0.36 ## and how far when he stands or runs beside it

var world: SliceWorld
var state := "ground" ## ground, air, limb, wall, cliff, hoist, swim
var pos := Vector3.ZERO
var vel := Vector3.ZERO
var up := Vector3.UP ## which way his body points
var face := Vector3.BACK ## which way his chest points
var floor_kind := "land"
var floor_limb: SliceWorld.Limb
var jumps_left := 1
var air_t := 0.0
var fall_from := 0.0 ## highest point since he left the ground
var climbing := Vector2.ZERO ## sideways, up: how he is moving on a climb
var plunging := false
var safe := Vector3.ZERO ## last firm ground
var events: Array = [] ## things the hero shows: [name, value]

var _limb: SliceWorld.Limb
var _t := 0.0
var _n := Vector3.BACK ## outwards from what he is climbing
var _box: SliceWorld.Box
var _held := Vector3.ZERO ## the direction held when he took hold: it means "up"
var _held_out := Vector3.ZERO ## after hauling himself up it still means "onwards"
var _onward_t := 0.0 ## but only for a moment, then a direction is a direction again
var _push_t := 0.0
var _no_grab := 0.0
var _coyote := 0.0
var _buffer := 0.0
var _bound := 0.0
var _hoist: Array = []
var _hoist_t := 0.0
var _jump_held := false


func place(p: Vector3) -> void:
	pos = p
	pos.y = world.floor_at(p + Vector3(0, 0.5, 0), 0.5).y
	safe = pos
	vel = Vector3.ZERO
	up = Vector3.UP
	_go("ground")


func on_climb() -> bool:
	return state in ["limb", "wall", "cliff"]


## How thick the wood is that he holds.
func girth() -> float:
	return _limb.r(_t) if _limb else 0.0


func grounded() -> bool:
	return state == "ground"


## want: ground speed he should move at. stick: the raw direction held.
## screen: the same stick as x = right, y = up on the screen.
func tick(dt: float, want: Vector3, stick: Vector3, screen: Vector2, busy: bool, jump_held := false) -> void:
	_jump_held = jump_held
	var left := minf(dt, 0.12)
	while left > 0.00001:
		var h := minf(left, 1.0 / 60.0)
		left -= h
		_step(h, want, stick, screen, busy)


func _step(h: float, want: Vector3, stick: Vector3, screen: Vector2, busy: bool) -> void:
	_no_grab = maxf(0.0, _no_grab - h)
	_coyote = maxf(0.0, _coyote - h)
	_buffer = maxf(0.0, _buffer - h)
	if _held != Vector3.ZERO and (stick.length() < 0.3 or stick.normalized().dot(_held) < 0.7):
		_held = Vector3.ZERO
	if _held_out != Vector3.ZERO:
		_onward_t -= h
		if _onward_t <= 0.0 or stick.length() < 0.3 or stick.normalized().dot(_held_out) < 0.7:
			_held_out = Vector3.ZERO
		else:
			var turn := Quaternion(_held_out, face) if _held_out.dot(face) > -0.99 else Quaternion(Vector3.UP, PI)
			want = turn * want
			stick = turn * stick
	match state:
		"ground": _ground(h, want, stick, busy)
		"air": _air(h, stick)
		"limb": _on_limb(h, stick, screen)
		"wall": _on_wall(h, stick, screen)
		"cliff": _on_cliff(h, stick, screen)
		"hoist": _on_hoist(h)
		"swim": _swim(h, stick)
	pos = world.in_ring(pos, 0.5)
	if not pos.is_finite() or pos.y < SliceWorld.BED - 5.0:
		place(safe)


func _go(s: String) -> void:
	state = s
	_push_t = 0.0
	if s == "ground":
		jumps_left = 1
		plunging = false
		vel = Vector3.ZERO
	elif s == "air":
		air_t = 0.0
		fall_from = pos.y
	elif s != "hoist":
		jumps_left = 1
		plunging = false
		vel = Vector3.ZERO


# ------------------------------------------------------------------ ground
func _ground(h: float, want: Vector3, stick: Vector3, busy: bool) -> void:
	up = Vector3.UP
	if _buffer > 0.0 and not busy:
		jump(stick)
		return
	var step := want * h
	if floor_kind == "land" and want.length() > 0.1:
		var g := world.grad(pos.x, pos.z)
		var rise := g.dot(Vector2(want.x, want.z).normalized())
		if rise > SliceWorld.STEEP and not busy:
			_grab_cliff(stick)
			return
		if rise > 0.0:
			step /= sqrt(1.0 + rise * rise)
	var to := pos + step
	if floor_kind in ["limb", "perch"] and want.length() < 0.1:
		# settle over the middle of the branch so his feet are on wood
		var l := floor_limb
		var c := l.b if floor_kind == "perch" else l.at(clampf((pos - l.a).dot(l.dir), 0, l.length))
		to.x = lerpf(pos.x, c.x, 10.0 * h)
		to.z = lerpf(pos.z, c.z, 10.0 * h)
	# deep in a wall of rock while rolling or striking: stay on this side of it
	if busy and world.height(to.x, to.z) > pos.y + 0.6:
		to = pos
	var hit := world.collide(to, GIRTH, floor_kind in ["land", "box"])
	to = hit.p
	if floor_kind in ["land", "box"]:
		# his head leads when he runs: it must not enter a leaning trunk
		for lift in [1.35, 0.8]:
			var ball: Vector3 = to + Vector3(0, lift, 0) + stick * (0.34 if lift > 1.0 else 0.15)
			var push := world.clear_wood(ball, 0.24) - ball
			push.y = 0.0
			if push.length() > 0.003:
				to += push * 1.3
				if hit.n == Vector3.ZERO and world.touched.steep():
					hit.n = push.normalized()
					hit.limb = world.touched
	if hit.n != Vector3.ZERO and not busy and stick.dot(-hit.n) > 0.2:
		_push_t += h
		if _push_t > 0.14 and _take_hold(hit, stick):
			return
	else:
		_push_t = maxf(0.0, _push_t - h * 2.0)
	var f := world.floor_at(to, 0.6)
	var drop: float = pos.y - f.y
	if drop > 0.4 + step.length() * 1.6:
		pos = to
		vel = want
		_go("air")
		_coyote = 0.12
		return
	pos = Vector3(to.x, f.y, to.z)
	floor_kind = f.kind
	floor_limb = f.limb
	if f.kind == "land" and world.grad(pos.x, pos.z).length() < 0.8 and pos.y > SliceWorld.WATER:
		safe = pos
	if pos.y < SliceWorld.WATER - 1.0:
		_go("swim")


## A nudge from a blow or the crowd. Never moves him while he is off the ground.
func shove(v: Vector3) -> void:
	if state != "ground" or v.length() < 0.0001:
		return
	var to := pos + v
	if world.height(to.x, to.z) > pos.y + 0.6:
		return
	to = world.in_ring(world.collide(to, GIRTH, floor_kind in ["land", "box"]).p, 0.5)
	var f := world.floor_at(to, 0.6)
	if pos.y - f.y < 0.6:
		pos = Vector3(to.x, f.y, to.z)


# ------------------------------------------------------------------ jumping
func press_jump() -> void:
	_buffer = 0.13


## Returns true when a jump, double jump or leap from a climb began.
func jump(stick: Vector3) -> bool:
	match state:
		"ground":
			_leave(stick * AIR_SPEED, JUMP, "jump")
			return true
		"air":
			if plunging:
				return false
			if _coyote > 0.0:
				_leave(stick * AIR_SPEED, JUMP, "jump")
				return true
			if jumps_left > 0:
				jumps_left -= 1
				var flat := stick * AIR_SPEED if stick.length() > 0.2 else Vector3(vel.x, 0, vel.z)
				vel = flat + Vector3.UP * DOUBLE
				fall_from = pos.y
				_no_grab = 0.1
				_buffer = 0.0
				events.append(["double", 0.0])
				return true
		"swim":
			if world.rim(pos.x, pos.z) < 13.0:
				_leave(stick * SWIM, 8.0, "jump")
				return true
		"limb", "wall", "cliff":
			var away := stick.length() > 0.3 and _held == Vector3.ZERO and stick.normalized().dot(_n) > -0.35
			if away:
				_no_grab = 0.25
				_leave(stick.normalized() * AIR_SPEED * 1.1, JUMP * 0.92, "leap")
				_no_grab = 0.25
			else:
				_bound = 0.22
				_buffer = 0.0
				events.append(["bound", 0.0])
			return true
	return false


func _leave(flat: Vector3, vy: float, what: String) -> void:
	_go("air")
	vel = Vector3(flat.x, vy, flat.z)
	up = Vector3.UP
	_coyote = 0.0
	_buffer = 0.0
	_no_grab = maxf(_no_grab, 0.08)
	events.append([what, 0.0])


## Lets go of a climb, or starts a strike from it.
func let_go(push := 2.0, vy := 0.0) -> void:
	if not on_climb():
		return
	var n := _n
	_go("air")
	vel = n * push + Vector3.UP * vy
	up = Vector3.UP
	_no_grab = 0.4


func plunge(aim: Vector3) -> bool:
	if state != "air" or plunging:
		return false
	plunging = true
	air_t = 0.0
	fall_from = pos.y
	var flat := Vector3(aim.x - pos.x, 0, aim.z - pos.z)
	vel = flat.limit_length(6.0) * 1.8 + Vector3.UP * 4.0
	return true


func _air(h: float, stick: Vector3) -> void:
	air_t += h
	if _buffer > 0.0 and jump(stick):
		return
	if plunging:
		if air_t > 0.16:
			vel.y = -26.0
	else:
		var flat := Vector3(vel.x, 0, vel.z).move_toward(stick * AIR_SPEED, (24.0 if stick.length() > 0.1 else 9.0) * h)
		var g := 27.0
		if vel.y < 0.0:
			g = 34.0
		elif not _jump_held and vel.y > 3.0:
			g = 60.0 # a tap is a hop, a hold is a leap
		vel = Vector3(flat.x, maxf(vel.y - g * h, -30.0), flat.z)
	fall_from = maxf(fall_from, pos.y)
	var from := pos
	var to := pos + vel * h
	var can_grab := _no_grab <= 0.0 and not plunging
	# trunks and walls
	var hit := world.collide(to, GIRTH)
	if hit.n != Vector3.ZERO:
		to = Vector3(hit.p.x, to.y, hit.p.z)
		if can_grab and (stick.dot(-hit.n) > 0.25 or vel.dot(-hit.n) > 2.5) and _take_hold(hit, stick, to):
			return
		var into := vel.dot(hit.n)
		if into < 0.0:
			vel -= hit.n * into
	# rock faces
	var ground := world.height(to.x, to.z)
	if ground > to.y and ground - to.y > 0.05:
		var g := world.grad(to.x, to.z)
		if g.length() > SliceWorld.STEEP:
			var lo := 0.0
			var hi := 1.0
			for i in 8:
				var m := (lo + hi) * 0.5
				var q := from.lerp(to, m)
				if world.height(q.x, q.z) > q.y:
					hi = m
				else:
					lo = m
			to = from.lerp(to, lo)
			pos = to
			if can_grab:
				pos.y = world.height(pos.x, pos.z)
				_grab_cliff(stick)
			else:
				# slide off the face until he can hold on again
				var out := Vector3(-g.x, 0, -g.y).normalized()
				vel = Vector3(out.x * 3.0, vel.y, out.z * 3.0)
				pos += out * 0.08
				pos.y = maxf(pos.y, world.height(pos.x, pos.z))
			return
		if vel.y > 0.0:
			to.y = ground
	if to.y <= SliceWorld.WATER - 1.0 and world.over_river(to.x, to.z):
		pos = Vector3(to.x, SliceWorld.WATER - 1.0, to.z)
		events.append(["splash", -vel.y])
		_go("swim")
		return
	if vel.y <= 0.0:
		var f := world.floor_at(Vector3(to.x, from.y, to.z), 0.12)
		if to.y <= f.y:
			pos = Vector3(to.x, f.y, to.z)
			floor_kind = f.kind
			floor_limb = f.limb
			var height_fallen := fall_from - pos.y
			var was := plunging
			_go("ground")
			events.append(["slam" if was else "land", height_fallen])
			return
	pos = to


# ------------------------------------------------------------------ climbing
func _take_hold(hit: Dictionary, stick: Vector3, at := Vector3.INF) -> bool:
	if at != Vector3.INF:
		pos = at
	else:
		pos = Vector3(hit.p.x, pos.y, hit.p.z)
	if hit.limb:
		_limb = hit.limb
		while _limb.prev and pos.y < _limb.a.y - 0.2:
			_limb = _limb.prev
		_t = clampf((pos.y - _limb.a.y) / maxf(_limb.dir.y, 0.1), 0.0, _limb.length)
		_n = hit.n
		_start_climb("limb", stick)
		return true
	var b: SliceWorld.Box = hit.box
	if b == null:
		return false
	_box = b
	_n = hit.n
	if b.y1 - pos.y < 1.25:
		_haul(Vector3(pos.x, b.y1, pos.z) - _n * 0.75)
		return true
	_start_climb("wall", stick)
	return true


func _grab_cliff(stick: Vector3) -> void:
	var g := world.grad(pos.x, pos.z)
	_n = Vector3(-g.x, 0, -g.y).normalized()
	_start_climb("cliff", stick)


func _start_climb(s: String, stick: Vector3) -> void:
	_held = stick.normalized() if stick.length() > 0.3 else Vector3.ZERO
	_held_out = Vector3.ZERO
	_bound = 0.0
	_go(s)
	events.append(["grab", 0.0])


## Turns the stick into sideways and up. The way he was running when he took
## hold keeps meaning "up" until the stick moves; after that it is plain
## screen directions: up is up.
func _climb_input(h: float, stick: Vector3, screen: Vector2) -> Vector2:
	if _buffer > 0.0:
		jump(stick)
	var v := screen
	if _held != Vector3.ZERO:
		v = Vector2(0, minf(stick.length(), 1.0))
	elif absf(v.x) < 0.25:
		v.x = 0.0
	if _bound > 0.0:
		_bound -= h
		v = Vector2(v.x * 0.3, LEAP_UP / CLIMB)
	climbing = v
	return v


## Sideways along a surface, as the player sees it on the screen.
func _side(n: Vector3) -> Vector3:
	var s := Vector3.UP.cross(n).normalized()
	var right := Vector3(-1, 0, 1).normalized()
	return s if s.dot(right) >= 0.0 else -s


## Where the climb goes on: thick branches first, then the way the player leans.
func _next_limb(from: SliceWorld.Limb, stick: Vector3) -> SliceWorld.Limb:
	var pick: SliceWorld.Limb = null
	var best := -INF
	for l in from.nexts:
		var s := l.rb * 2.0 + l.dir.dot(from.dir) + (l.dir.dot(stick) if _held == Vector3.ZERO else 0.0) * 0.8
		if s > best:
			best = s
			pick = l
	return pick


## The bark in front of him, so far above his feet.
func _bark_at(above: float, stick: Vector3) -> Vector3:
	var l := _limb
	var t := _t + above
	while t > l.length and not l.nexts.is_empty():
		var n := _next_limb(l, stick)
		if not n.steep():
			break
		t -= l.length
		l = n
	var out := (_n - l.dir * _n.dot(l.dir)).normalized()
	return l.at(t) + out * l.skin(t, out)


func _on_limb(h: float, stick: Vector3, screen: Vector2) -> void:
	var v := _climb_input(h, stick, screen)
	if state != "limb":
		return
	# round the trunk; with nothing pressed he eases round to where we see him,
	# and on a leaning branch to its upper side
	var turn := 0.0
	if absf(v.x) > 0.1:
		turn = v.x * 3.0 * h * (1.0 if Vector3.UP.cross(_n).dot(_side(_n)) > 0.0 else -1.0)
	else:
		var lean := Vector3(-_limb.dir.x, 0, -_limb.dir.z)
		var best := Vector3(-0.7071, 0, -0.7071) * 0.35 + lean * 1.5
		var a := Vector3(_n.x, 0, _n.z).signed_angle_to(best, Vector3.UP)
		turn = clampf(a, -1.0, 1.0) * 3.5 * h
	_n = _n.rotated(Vector3.UP, turn)
	_t += v.y * CLIMB * h
	while _t > _limb.length:
		if _limb.nexts.is_empty():
			break
		var over := _t - _limb.length
		var pick := _next_limb(_limb, stick)
		if not pick.steep():
			pos = pick.at(minf(0.5, pick.length * 0.5)) + Vector3.UP * pick.ra
			_haul(pos)
			return
		_limb = pick
		_t = over
	if _limb.nexts.is_empty() and _t > _limb.length - 1.0 and v.y > 0.0:
		_haul(_limb.b)
		return
	while _t < 0.0:
		if _limb.prev == null:
			_t = 0.0
			break
		_limb = _limb.prev
		_t += _limb.length
	# his body lies along the bark from shins to chest, clear of any bulge
	var low := _bark_at(0.15, stick)
	var mid := _bark_at(0.75, stick)
	var high := _bark_at(1.35, stick)
	var d := (high - low).normalized()
	var out := (_n - d * _n.dot(d)).normalized()
	var bulge := maxf(0.0, (mid - low.lerp(high, 0.5)).dot(out))
	var want := low - d * 0.15 + out * (HOLD + bulge)
	var was := pos
	pos = pos.lerp(want, clampf(h * 18.0, 0, 1))
	up = up.slerp(d, clampf(h * 9.0, 0, 1)).normalized() if up.dot(d) > -0.9 else d
	d = up
	# where trunks fork or bend, the rest of him must clear them as well
	for again in 2:
		for lift in [1.5, 1.2, 0.85, 0.5, 0.2]:
			var ball: Vector3 = pos + d * lift
			pos += world.clear_wood(ball, 0.32 if lift > 1.0 else 0.28) - ball
	# a fork may ask for a sudden change of place: he swings there, never jumps
	pos = was.move_toward(pos, (12.0 if _bound > 0.0 else 4.6) * h)
	face = -out
	var g := world.height(pos.x, pos.z)
	if pos.y < g + 0.05:
		pos.y = g
		if v.y < 0.0:
			_stand()
	elif v.y < 0.0 and _limb.prev == null and _t <= 0.0:
		_stand()


func _on_wall(h: float, stick: Vector3, screen: Vector2) -> void:
	var v := _climb_input(h, stick, screen)
	if state != "wall":
		return
	var side := _side(_n)
	pos += (side * v.x + Vector3.UP * v.y) * CLIMB * h
	# round the corner when he reaches the end of this face
	var q := _box.local(pos)
	var nl := Vector2(roundf(Vector2(_n.x, _n.z).rotated(_box.yaw).x), roundf(Vector2(_n.x, _n.z).rotated(_box.yaw).y))
	var on_x := absf(nl.x) > 0.5
	var u := q.y if on_x else q.x
	var lim := _box.h.y if on_x else _box.h.x
	if absf(u) > lim + 0.1:
		nl = Vector2(0, signf(u)) if on_x else Vector2(signf(u), 0)
		on_x = not on_x
		_n = _box.world_dir(nl)
		_held = Vector3.ZERO
	if on_x:
		q = Vector2(nl.x * (_box.h.x + HOLD), clampf(q.y, -_box.h.y, _box.h.y))
	else:
		q = Vector2(clampf(q.x, -_box.h.x, _box.h.x), nl.y * (_box.h.y + HOLD))
	pos = pos.lerp(_box.world(q, pos.y), clampf(h * 18.0, 0, 1))
	up = Vector3.UP
	face = -_n
	if pos.y > _box.y1 - 1.15:
		_haul(Vector3(pos.x, _box.y1, pos.z) - _n * (HOLD + 0.45))
		return
	var f := world.floor_at(pos, 0.1)
	if pos.y <= f.y:
		pos.y = f.y
		if v.y < 0.0:
			_stand()
	elif pos.y < _box.y0 - 0.8:
		let_go(1.0)


func _on_cliff(h: float, stick: Vector3, screen: Vector2) -> void:
	var v := _climb_input(h, stick, screen)
	if state != "cliff":
		return
	var g := world.grad(pos.x, pos.z)
	var steep := g.length()
	if steep < SliceWorld.STEEP * 0.75:
		if v.y >= 0.0:
			face = -_n
			_held_out = stick.normalized() if stick.length() > 0.3 else Vector3.ZERO
			_onward_t = 0.4
		_stand()
		return
	var n := Vector3(-g.x, 0, -g.y) / steep
	_n = _n.slerp(n, clampf(h * 10.0, 0, 1)).normalized() if _n.dot(n) > -0.9 else n
	var flat := (-n * v.y / sqrt(1.0 + steep * steep) + _side(n) * v.x) * CLIMB * h
	pos += flat
	pos.y = world.height(pos.x, pos.z)
	up = (Vector3(-n.x, 0, -n.z) + Vector3.UP * steep).normalized()
	face = -(n * steep + Vector3.UP).normalized()
	if pos.y < SliceWorld.WATER - 1.0:
		_go("swim")


func _stand() -> void:
	_go("ground")
	var f := world.floor_at(pos, 0.5)
	if pos.y - f.y > 0.5:
		_go("air")
		_no_grab = 0.2
	else:
		pos.y = f.y
		floor_kind = f.kind
		floor_limb = f.limb


## Pulls himself up onto a ledge or the end of a branch.
func _haul(to: Vector3) -> void:
	_hoist = [pos, to]
	_hoist_t = 0.0
	face = -Vector3(_n.x, 0, _n.z).normalized()
	_held_out = _held
	_onward_t = 0.7
	_held = Vector3.ZERO
	_go("hoist")
	events.append(["hoist", 0.0])


func _on_hoist(h: float) -> void:
	_hoist_t += h / 0.3
	var k := clampf(_hoist_t, 0, 1)
	var a: Vector3 = _hoist[0]
	var b: Vector3 = _hoist[1]
	var flat := a.lerp(b, smoothstep(0.5, 1.0, k))
	pos = Vector3(flat.x, lerpf(a.y, b.y + 0.12, smoothstep(0.0, 0.6, k)) - 0.12 * smoothstep(0.7, 1.0, k), flat.z)
	# over a rounded edge the ground can be higher than either end
	pos.y = maxf(pos.y, world.height(pos.x, pos.z) - 0.05)
	up = up.slerp(Vector3.UP, clampf(h * 12.0, 0, 1)) if up.dot(Vector3.UP) < 0.999 else Vector3.UP
	if k >= 1.0:
		pos = b
		_stand()


# ------------------------------------------------------------------ the river
func _swim(h: float, stick: Vector3) -> void:
	up = Vector3.UP
	if _buffer > 0.0 and jump(stick):
		return
	var e := world.rim(pos.x, pos.z)
	var out := Vector3(world.rim(pos.x + 1, pos.z) - e, 0, world.rim(pos.x, pos.z + 1) - e).normalized()
	var flow := out.cross(Vector3.UP) * 0.7
	# the main stream is stronger than any swimmer and throws him back
	flow -= out * clampf((e - 16.0) * 1.1, 0.0, 8.0)
	vel = vel.lerp(stick * SWIM + flow, clampf(h * 5.0, 0, 1))
	vel.y = 0.0
	var to := pos + vel * h
	pos = Vector3(to.x, lerpf(pos.y, SliceWorld.WATER - 1.0, clampf(h * 8.0, 0, 1)), to.z)
	var ground := world.height(pos.x, pos.z)
	if ground > pos.y:
		pos.y = ground
		if world.grad(pos.x, pos.z).length() > SliceWorld.STEEP:
			if stick.length() > 0.2:
				_grab_cliff(stick)
			else:
				pos -= vel * h * 1.5
				pos.y = SliceWorld.WATER - 1.0
		elif ground > SliceWorld.WATER - 0.9:
			_stand()
