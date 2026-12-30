class_name SliceMover
extends RefCounted
## How Angada gets about: running, jumping, climbing anything, swimming.
## Works in small fixed steps so a slow computer moves him the same way.

const SPEED := 5.6
const AIR_SPEED := 6.4
const JUMP := 10.6 ## about 2.1 m up
const DOUBLE := 10.0
var leap := 1.0 ## blessings: his second jump, and how far a tail swing flings him
var swing := 1.0
const CLIMB := 3.6
const LEAP_UP := 10.0 ## speed of a bound up a trunk
const SWIM := 3.8
const HOLD := 0.3 ## how far his middle stays off the bark
const HIPS := 1.0 ## from his soles to his hips
const HANDS := 1.32 ## and from his hips to his hands, stretched out past his head
const ROPE_MIN := 0.42
const ROPE_MAX := 1.35 ## how much tail there is between the branch and his hips
const GIRTH := 0.36 ## and how far when he stands or runs beside it

var world: SliceWorld
var state := "ground" ## ground, air, limb, wall, cliff, hoist, swim
var pos := Vector3.ZERO
var vel := Vector3.ZERO
var across := Vector3(-0.70710678, 0, 0.70710678) ## to the right on the screen; a camera area turns it (views.gd)
var up := Vector3.UP ## which way his body points
var face := Vector3.BACK ## which way his chest points
var floor_kind := "land"
var floor_limb: SliceWorld.Limb
var jumps_left := 1
var air_t := 0.0
var fall_from := 0.0 ## highest point since he left the ground
var climbing := Vector2.ZERO ## sideways, up: how he is moving on a climb
var plunging := false
var diving := false ## dropping onto someone: nothing steers him now
var safe := Vector3.ZERO ## last firm ground
var events: Array = [] ## things the hero shows: [name, value]

## The branch his tail holds: {p, r, axis, limb}. Empty when he does not hang.
var bough := {}
var aim_at := Vector3.INF ## when set, his hands reach for this point as he hangs
var _rope := 1.0 ## from the branch to his hips
var _rope_v := 0.0
var _dir := Vector3.DOWN ## from the branch towards his hips
var _sway := Vector3.ZERO
var _in := 1.0 ## 0..1 while he drops into the hang
var _in_from := Transform3D()
var chest := Vector3.BACK ## which way his chest points while he hangs

var _limb: SliceWorld.Limb
var _t := 0.0
var _n := Vector3.BACK ## outwards from what he is climbing
var _box: SliceWorld.Box
var _eave := false ## he has just swung round the edge of a roof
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


var laden := false ## his arms are full: brushing a tree or a rock he does not climb it (a jump at it still does)
var lift := 0.0 ## seconds a wind or wings carry him (gifts/)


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
	var from := pos
	match state:
		"ground": _ground(h, want, stick, busy)
		"air": _air(h, stick)
		"limb": _on_limb(h, stick, screen)
		"wall": _on_wall(h, stick, screen)
		"cliff": _on_cliff(h, stick, screen)
		"hoist": _on_hoist(h)
		"swim": _swim(h, stick)
		"hang": _hang(h, stick)
		"fly": _fly(h, stick)
	pos = world.in_ring(world.country.held(from, pos), 0.5)
	if state == "hoist":
		pos.y = maxf(pos.y, world.height(pos.x, pos.z) - 0.05)
	if state == "limb": # a bough that dips to a ledge must not take his feet into it
		pos.y = maxf(pos.y, world.height(pos.x, pos.z) - 0.1)
	if not pos.is_finite() or pos.y < SliceWorld.BED - 5.0:
		place(safe)


func _go(s: String) -> void:
	state = s
	diving = false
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
		if rise > SliceWorld.STEEP and laden:
			var hill := g.normalized()
			step -= Vector3(hill.x, 0, hill.y) * maxf(0.0, step.dot(Vector3(hill.x, 0, hill.y)))
			rise = 0.0
		elif rise > SliceWorld.STEEP and not busy:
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
	if hit.n != Vector3.ZERO and not busy and not laden and stick.dot(-hit.n) > 0.2:
		_push_t += h
		if _push_t > 0.14 and _take_hold(hit, stick):
			return
	else:
		_push_t = maxf(0.0, _push_t - h * 2.0)
	var f := world.floor_at(to, 0.6)
	var drop: float = pos.y - f.y
	if drop > 0.4 + step.length() * 1.6 or drop > 0.03 and f.kind == "land" and not world.holes.is_empty() and world.in_hole(to.x, to.z):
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
	if world.sunk(pos):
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


## In the air, off somebody's shoulders.
func slip(v: Vector3) -> void:
	if state == "air":
		pos = world.in_ring(world.collide(pos + v, GIRTH).p, 0.5)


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
				vel = flat * (1.0 + (leap - 1.0) * 0.6) + Vector3.UP * DOUBLE * leap
				fall_from = pos.y
				_no_grab = 0.1
				_buffer = 0.0
				events.append(["double", 0.0])
				return true
		"hang":
			# let go at the top of the swing and he flies on
			var v := _sway * 1.25
			var flat := Vector3(v.x, 0, v.z) + stick * 2.0
			_drop_from_bough()
			_leave(flat.limit_length(10.5) * swing, 7.0 + clampf(_sway.y, -1.0, 4.0), "fling")
			events[-1][1] = flat.length()
			return true
		"swim":
			if world.country.wet(pos.x, pos.z) < 13.0 and not world.country.beyond(pos.x, pos.z):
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
	if state == "fly":
		return _go("air")
	if state == "hang":
		_drop_from_bough()
		_go("air")
		vel = _sway
		return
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
	elif diving:
		vel.y -= 34.0 * h
	else:
		var flat := Vector3(vel.x, 0, vel.z).move_toward(stick * AIR_SPEED, (24.0 if stick.length() > 0.1 else 9.0) * h)
		var g := 27.0
		lift -= h
		if lift > 0.0:
			g = 17.0
		elif vel.y < 0.0:
			g = 34.0
		elif not _jump_held and vel.y > 3.0:
			g = 60.0 # a tap is a hop, a hold is a leap
		vel = Vector3(flat.x, maxf(vel.y - g * h, -30.0), flat.z)
	fall_from = maxf(fall_from, pos.y)
	var from := pos
	var to := pos + vel * h
	if vel.y > 0.0: # his head meets a slab or a ceiling: it stops him, it does not throw him aside
		var roof := world.over_head(Vector3(from.x, to.y, from.z), 1.55)
		if roof and roof.y0 > from.y + 1.0:
			to.y = minf(to.y, maxf(from.y, roof.y0 - 1.56))
			vel.y = 0.0
	var can_grab := _no_grab <= 0.0 and not plunging and not diving
	# trunks and walls
	var hit := world.collide(to, GIRTH)
	if hit.n != Vector3.ZERO:
		var out := Vector3(hit.p.x - to.x, 0, hit.p.z - to.z)
		if out.length() > 0.45: # deep in the wood, let go from a swing: he slides out, and is not thrown
			hit.p = to + out.normalized() * 0.12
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
		var top := Vector3(pos.x, b.y1, pos.z) - _n * 0.75
		var above := world.over_head(top, 1.7, b)
		if above:
			return _past_the_foot(above, stick)
		_haul(top)
		return true
	_start_climb("wall", stick)
	return true


## A tower's foot is too narrow to stand on, the wall goes on above it: he
## reaches over the moulding and takes hold of that wall.
func _past_the_foot(wall: SliceWorld.Box, stick: Vector3) -> bool:
	if wall.y1 - pos.y < 1.25 or wall.y0 - pos.y > 1.6:
		return false
	var q := wall.local(pos).abs() - wall.h
	if maxf(q.x, q.y) > HOLD + 0.6 or not _round_the_eave(wall):
		return false
	_start_climb("wall", stick)
	_eave = true
	return true


func _grab_cliff(stick: Vector3) -> void:
	var g := world.grad(pos.x, pos.z)
	_n = Vector3(-g.x, 0, -g.y).normalized()
	_start_climb("cliff", stick)


func _start_climb(s: String, stick: Vector3) -> void:
	_held = stick.normalized() if stick.length() > 0.3 else Vector3.ZERO
	_held_out = Vector3.ZERO
	_bound = 0.0
	_eave = false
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
	return s if s.dot(across) >= 0.0 else -s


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
			_haul(pick.at(minf(0.5, pick.length * 0.5)) + Vector3.UP * pick.ra)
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
	up = up.lerp(d, clampf(h * 9.0, 0, 1)).normalized() if up.dot(d) > -0.9 else d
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
	var roof := world.over_head(pos, 1.7, _box) if v.y > 0.0 else null
	if roof:
		if not _round_the_eave(roof):
			pos.y -= v.y * CLIMB * h
		return
	if pos.y > _box.y1 - 1.15:
		var top := Vector3(pos.x, _box.y1, pos.z) - _n * (HOLD + 0.45)
		roof = world.over_head(top, 1.7, _box)
		if roof == null:
			_haul(top)
		elif v.y > 0.0 and not _round_the_eave(roof):
			pos.y = _box.y1 - 1.15
		return
	var f := world.floor_at(pos, 0.1)
	if pos.y <= f.y:
		pos.y = f.y
		if v.y < 0.0:
			_stand()
	elif pos.y < _box.y0 - 0.7:
		if _eave: # his hands have the edge, his body follows
			pos.y += 5.0 * h
		elif pos.y < _box.y0 - 0.8:
			let_go(1.0)
	else:
		_eave = false


## A roof stands out over the wall he climbs: he swings out to its edge and goes
## on there. False when the edge is too far for his arms.
func _round_the_eave(roof: SliceWorld.Box) -> bool:
	var q := roof.local(pos)
	var out := Vector2(_n.x, _n.z).rotated(roof.yaw)
	var nl := Vector2(signf(out.x), 0) if absf(out.x) > absf(out.y) else Vector2(0, signf(out.y))
	var far := roof.h.x - q.x * nl.x if nl.x != 0.0 else roof.h.y - q.y * nl.y
	if far > 2.4 or roof.y1 - pos.y > 3.4 and far > 1.2:
		return false
	_box = roof
	_eave = true
	_n = roof.world_dir(nl)
	_held = Vector3.ZERO
	return true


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
	if world.sunk(pos):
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
## Wings: he goes where the stick points; jump climbs, crouch sinks.
func _fly(h: float, stick: Vector3) -> void:
	up = Vector3.UP
	var low := maxf(world.height(pos.x, pos.z), SliceWorld.WATER) + 1.2
	var rise := 7.5 if Input.is_action_pressed("s_jump") else -7.5 if Input.is_action_pressed("s_crouch") or Input.is_action_pressed("s_dodge") else 0.0
	vel = vel.lerp(stick * 12.0 + Vector3(0, rise, 0), clampf(h * 3.0, 0, 1))
	var to := pos + vel * h
	var hit := world.collide(to, GIRTH)
	pos = Vector3(hit.p.x, clampf(to.y, low, low + 26.0) if to.y >= low else lerpf(to.y, low, clampf(h * 8.0, 0, 1)), hit.p.z)


func _swim(h: float, stick: Vector3) -> void:
	up = Vector3.UP
	if _buffer > 0.0 and jump(stick):
		return
	vel = vel.lerp(stick * SWIM + world.country.current(pos.x, pos.z), clampf(h * 5.0, 0, 1))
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


# ------------------------------------------------------------------ the tail
## The branch he can best hook his tail round from here, or {}.
func find_bough(stick := Vector3.ZERO) -> Dictionary:
	var best := {}
	var least := INF
	var seen := {}
	# from the ground he springs up to it, in the air he snatches at what is above
	var low := -2.2
	var high := 0.6
	var wide := 2.0
	if state == "ground" and floor_kind in ["land", "box"]:
		low = 2.6
		high = 4.9
		wide = 1.7
	elif state == "air":
		low = 0.3
		high = 3.6
		wide = 2.6
	elif state == "limb":
		high = 2.4
	elif state != "ground":
		return {}
	var lead := pos + stick * 0.8 + (Vector3(vel.x, 0, vel.z) * 0.12 if state == "air" else Vector3.ZERO)
	for i in [-1, 0, 1]:
		for j in [-1, 0, 1]:
			for l: SliceWorld.Limb in world.near_limbs(pos + Vector3(i, 0, j) * SliceWorld.CELL):
				if seen.has(l):
					continue
				seen[l] = true
				if absf(l.dir.y) > 0.8 or minf(l.ra, l.rb) < 0.035 or l.length < 0.25:
					continue
				var t := 0.12
				while t < l.length:
					var p := l.at(t)
					t += 0.3
					var dy := p.y - pos.y
					var flat := Vector2(p.x - lead.x, p.z - lead.z).length()
					if dy < low or dy > high or flat > wide or l.r(t) > 0.42:
						continue
					var cost := flat + absf(dy) * 0.25
					if cost >= least or not _room_to_hang(p, l.r(t)):
						continue
					least = cost
					best = {"p": p, "r": l.r(t), "axis": l.dir, "limb": l}
	return best


## Is there clear air for a body under this branch?
func _room_to_hang(p: Vector3, r: float) -> bool:
	if p.y - world.floor_at(p + Vector3(0, -1.0, 0), 0.0, false).y < 2.75:
		return false
	for down in [r + 0.75, r + 1.4, r + 2.0]:
		var q := p - Vector3(0, down, 0)
		if world.clear_wood(q, 0.2).distance_to(q) > 0.14 or world.in_stone(q):
			return false
	return true


func hang(stick: Vector3) -> bool:
	var b := find_bough(stick)
	if b.is_empty():
		return false
	var speed := vel if state == "air" else stick * 3.0
	_in_from = Transform3D(Basis(up.cross(face).normalized() if absf(up.dot(face)) < 0.9 else Vector3.RIGHT, up, face).orthonormalized(), pos)
	# he tips over forwards, so afterwards he looks back the way he came
	face = -Vector3(face.x, 0, face.z).normalized() if Vector2(face.x, face.z).length() > 0.1 else Vector3.BACK
	chest = _in_from.basis.z
	bough = b
	_go("hang")
	jumps_left = 1
	_in = 0.0
	aim_at = Vector3.INF
	_dir = Vector3.DOWN
	if speed.length() > 2.0:
		# he comes in on the back of a swing
		_dir = (Vector3.DOWN - Vector3(speed.x, 0, speed.z).normalized() * 0.45).normalized()
	_sway = speed - _dir * speed.dot(_dir)
	_sway = _sway.limit_length(7.0)
	_rope = _rope_for()
	_rope_v = 0.0
	events.append(["hang", 0.0])
	return true


## Low branches: he draws himself up. High ones: he lets out all his tail.
func _rope_for() -> float:
	var p: Vector3 = bough.p
	var ground: float = world.floor_at(p + Vector3(0, -1.0, 0), 0.0, false).y
	return clampf(p.y - ground - 2.95, ROPE_MIN, 1.05)


func _hang(h: float, stick: Vector3) -> void:
	var p: Vector3 = bough.p
	var long := _rope + 0.5
	var pull := Vector3.DOWN * 17.0 + stick * 8.5
	if aim_at != Vector3.INF:
		var to := aim_at - p
		_rope = lerpf(_rope, clampf(to.length() - HANDS, ROPE_MIN * 0.7, ROPE_MAX), clampf(h * 8.0, 0, 1))
		_dir = _dir.slerp(to.normalized(), clampf(h * 9.0, 0, 1)).normalized()
		_sway = Vector3.ZERO
	else:
		# the tail gives when his weight comes on it, and draws him up again
		_rope_v += ((_rope_for() - _rope) * 95.0 - _rope_v * 7.5) * h
		_rope = clampf(_rope + _rope_v * h, ROPE_MIN * 0.6, ROPE_MAX)
		_sway += (pull - _dir * pull.dot(_dir)) * h
		_sway *= exp(-0.55 * h)
		_dir = (_dir + _sway * h / long).normalized()
		if _dir.y > -0.2:
			_dir.y = -0.2
			_dir = _dir.normalized()
			_sway *= 0.5
		_sway -= _dir * _sway.dot(_dir)
		# a trunk or a wall in the way: he bumps off it
		var chest := p + _dir * (_rope + 0.55)
		var free := world.clear_wood(chest, 0.26)
		if world.touched != bough.limb and free.distance_to(chest) > 0.03 or world.solid(chest):
			_sway *= -0.4
			_dir = (_dir + _sway.normalized() * 0.05).normalized()
	if stick.length() > 0.3 and aim_at == Vector3.INF:
		var turn := Vector3(stick.x, 0, stick.z).normalized()
		face = face.slerp(turn, clampf(h * 3.0, 0, 1)).normalized() if face.dot(turn) > -0.95 else (face + face.cross(Vector3.UP) * 0.1).normalized()
	vel = _sway
	var hips := p + Vector3(0, -(bough.r as float), 0) + _dir * _rope
	# head down: "up" for his body is away from the branch
	var body := Basis(_dir.cross(face).normalized(), _dir, face)
	body.z = body.x.cross(body.y).normalized()
	var at := hips - _dir * HIPS
	if _in < 1.0:
		# he tips over head first and slides down his own tail
		_in = minf(1.0, _in + h / 0.46)
		if _in >= 1.0:
			_rope_v = 2.4
			events.append(["taut", 0.0])
		var k := smoothstep(0.0, 1.0, _in)
		var from_hips := _in_from.origin + _in_from.basis.y * HIPS
		# always over forwards, never through a sideways roll
		var side := _in_from.basis.x
		var over := Basis(side, PI * k) * _in_from.basis
		up = over.y.slerp(body.y, smoothstep(0.6, 1.0, k)).normalized() if over.y.dot(body.y) > -0.9 else over.y
		chest = over.z.slerp(body.z, smoothstep(0.6, 1.0, k)).normalized() if over.z.dot(body.z) > -0.9 else over.z
		var mid := from_hips.lerp(hips, k)
		pos = mid - up * HIPS
	else:
		up = _dir
		chest = body.z
		pos = at


func _drop_from_bough() -> void:
	# he turns over in the air: his middle stays where it is
	pos = pos + up * HIPS - Vector3(0, HIPS, 0)
	bough = {}
	aim_at = Vector3.INF
	up = Vector3.UP
	_no_grab = 0.35


## Back up onto the branch he hangs from.
func climb_back() -> void:
	if state != "hang" or _in < 1.0:
		return
	var p: Vector3 = bough.p
	var top := p + Vector3(0, bough.r, 0)
	_n = -face
	pos = pos + up * HIPS - Vector3(0, HIPS, 0)
	up = Vector3.UP
	bough = {}
	aim_at = Vector3.INF
	_held = Vector3.ZERO
	_haul(top)


func leave_perch() -> void:
	_go("air")
	_no_grab = 0.6


## Drops from where he is onto this spot.
func dive_at(p: Vector3) -> void:
	_no_grab = 1.0
	var fall := maxf(pos.y - p.y - 1.4, 0.3)
	var t := (3.0 + sqrt(9.0 + 2.0 * 34.0 * fall)) / 34.0
	vel = Vector3((p.x - pos.x) / t, 3.0, (p.z - pos.z) / t)
	jumps_left = 0
	diving = true
