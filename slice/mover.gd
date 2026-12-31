class_name SliceMover
extends RefCounted
## How Angada gets about: running, jumping, climbing rock and masonry, leaping from tree to tree, swimming.
## No tree is climbed: one jump brings him to its top (vault).
## Works in small fixed steps so a slow computer moves him the same way.

const SPEED := 5.6
const AIR_SPEED := 6.4
const JUMP := 10.6 ## about 2.1 m up
const DOUBLE := 10.0
var leap := 1.0 ## blessings: his second jump, and how far a tail swing flings him
var swing := 1.0
const CLIMB := 3.6
const LEAP_UP := 10.0 ## speed of a bound up a wall
const SWIM := 3.8
const HOLD := 0.3 ## how far his middle stays off the bark
const HIPS := 1.0 ## from his soles to his hips
const HANDS := 1.32 ## and from his hips to his hands, stretched out past his head
const ROPE_MIN := 0.42
const ROPE_MAX := 1.35 ## how much tail there is between the branch and his hips
const GIRTH := 0.36 ## and how far when he stands or runs beside it

var world: SliceWorld
var state := "ground" ## ground, air, vault, wall, cliff, hoist, swim, hang, fly
var perch: SliceWorld.Perch ## what he sits on, or null
var slick := false ## bare rock that breaks off in his hand: he cannot even hold on (tied is set too)
var holds := Callable() ## level.rock_holds: while he climbs something that lives on loose rock he does not go past its edge
var slipped := 0.0 ## seconds since it last did so, counted down from 0.3
var no_double := false ## this place gives him one jump only (limits.gd),
var no_climb := false ## no wall and no cliff is climbed here (limits.gd "climb"; hero.gd makes `tied` of it)
var no_haul := false ## and here he does not pull himself up on an edge either ("ledges"): a puzzle's floors are not reached from outside
var no_trees := false ## or no leap into a tree
var refused := "" ## the move he has just tried in vain: double, trees, climb
var tied := false ## a camera area holds the picture: no cliff and no wall is climbed, only ledges and perches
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
	var f := world.floor_at(p + Vector3(0, 0.5, 0), 0.5)
	pos.y = f.y
	safe = pos
	vel = Vector3.ZERO
	up = Vector3.UP
	_go("ground")
	floor_kind = f.kind
	floor_limb = f.limb
	perch = f.get("perch")


func on_climb() -> bool:
	return state in ["wall", "cliff"]


var laden := false ## his arms are full: brushing a tree or a rock he does not climb it (a jump at it still does)
var careful := false ## he carries somebody who must not fall: no step down a ledge, no steep ground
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


# ------------------------------------------------------------------ perches
const LEAP_AT := 5.0 ## so near its trunk he leaps into a tree
const LEAP_ON := 12.0 ## and so far from one perch to the next
var bound_for: SliceWorld.Perch ## while he flies there
var asking := false ## only asks whether there is a tree
var _arc := {} ## that flight: from, to, up (seconds), all (seconds), v (speed up), g
var _arc_t := 0.0
var _through := false ## he has let himself fall out of a tree: no bough catches him before the ground
var far_leap := false ## that flight is a long one, from one crown to another


## The perch a jump that way would bring him to, or null.
func perch_ahead(stick: Vector3) -> SliceWorld.Perch:
	if no_trees and not asking or state == "vault" or on_climb() or state in ["swim", "hang", "hoist", "fly"] or laden or plunging or diving:
		return null
	if perch == null and floor_limb and floor_limb.perch and state == "ground" and floor_kind in ["limb", "perch"]:
		return floor_limb.perch # on a bough among the leaves: out at the top
	var way := Vector3(stick.x, 0, stick.z)
	var held := way.length() > 0.2
	way = way.normalized() if held else Vector3(face.x, 0, face.z).normalized()
	var best: SliceWorld.Perch = null
	var least := INF
	for p: SliceWorld.Perch in world.near_perches(pos, LEAP_ON):
		if p == perch or not p.gives():
			continue
		var to := ((p.top if perch else p.foot) - pos) * Vector3(1, 0, 1)
		var far := to.length()
		var cost := 0.0
		if perch: # from one to the next: whichever lies best that way
			var off := way.angle_to(to)
			if far < 1.5 or far > LEAP_ON or off > 0.85 or p.top.y - pos.y > 9.0:
				continue
			cost = far * 0.5 + off * 9.0
		else: # up from the ground: the trunk he runs at
			var ahead := to.dot(way)
			var beside := absf(to.cross(way).y)
			if ahead < 0.0 or far > (LEAP_AT if held else 3.0) or beside > 0.7 + far * 0.22 or p.top.y - pos.y < 1.5 or p.top.y - pos.y > 24.0:
				continue
			cost = far + beside * 1.5
		if cost < least and _clear_to(p):
			least = cost
			best = p
	# the tree he has just dropped out of takes him back, wherever he looks; only a stick
	# held towards another tree brings him there
	if home() and (best == null or not held):
		return _home
	return best


var _home: SliceWorld.Perch ## the tree he dropped out of on somebody
var _home_t := 0.0
const HOME_FOR := 4.0 ## seconds


func way_home(p: SliceWorld.Perch) -> void:
	_home = p
	_home_t = HOME_FOR


## The tree he can go straight back up into after a drop, if there is one.
func home() -> SliceWorld.Perch:
	if _home == null or _home_t <= 0.0 or perch or state != "ground" or not _home.gives():
		return null
	return _home if ((_home.top - pos) * Vector3(1, 0, 1)).length() < 10.0 and _clear_to(_home) else null


func _arc_to(p: SliceWorld.Perch) -> Dictionary:
	var from := pos
	var over := (1.5 + 0.07 * Vector2(p.top.x - from.x, p.top.z - from.z).length()) if perch else 1.3
	var peak := maxf(from.y, p.top.y) + over
	var g_up := 34.0 if perch else 52.0
	var v := sqrt(2.0 * g_up * (peak - from.y))
	var rise := v / g_up
	var fall := sqrt(2.0 * (peak - p.top.y) / 34.0)
	return {"from": from, "to": p.top, "up": rise, "all": rise + fall, "v": v, "g": g_up, "peak": peak, "late": 1.0 if perch else 1.7}


static func _on_arc(a: Dictionary, t: float) -> Vector3:
	var k := clampf(t / float(a.all), 0.0, 1.0)
	var flat: Vector3 = (a.from as Vector3).lerp(a.to, pow(k, a.late))
	var y: float = a.from.y + a.v * t - 0.5 * a.g * t * t if t < a.up else a.peak - 17.0 * (t - a.up) * (t - a.up)
	return Vector3(flat.x, y, flat.z)


## No rock and no wall on the way there.
func _clear_to(p: SliceWorld.Perch) -> bool:
	var a := _arc_to(p)
	for i in range(1, 9):
		var q := _on_arc(a, a.all * i / 9.0) + Vector3(0, 0.9, 0)
		if world.height(q.x, q.z) > q.y or world.in_stone(q):
			return false
	return world.in_ring(p.top, 0.5).distance_to(p.top) < 0.1


func vault(p: SliceWorld.Perch) -> void:
	_arc = _arc_to(p)
	_arc_t = 0.0
	far_leap = perch != null and Vector2(p.top.x - pos.x, p.top.z - pos.z).length() > 5.0
	var out := (p.top - pos) * Vector3(1, 0, 1)
	if out.length() > 0.3:
		face = out.normalized()
	else:
		face = Vector3(face.x, 0, face.z).normalized()
	chest = face
	bough = {}
	aim_at = Vector3.INF
	_go("vault")
	bound_for = p
	_buffer = 0.0
	events.append(["vault", _arc.all])


## How much of the flight to a perch lies behind him, 0 to 1.
func flown() -> float:
	return _arc_t / float(_arc.all) if state == "vault" else 0.0


func _vault(h: float) -> void:
	_arc_t += h
	var was := pos
	pos = _on_arc(_arc, _arc_t)
	vel = (pos - was) / h
	# laid forward in the air like a leaping monkey, upright again before his feet arrive
	var k: float = _arc_t / _arc.all
	var turn := Quaternion(Vector3.UP.cross(face).normalized(), 0.75 * smoothstep(0.04, 0.26, k) * (1.0 - smoothstep(0.42, 0.82, k)) if far_leap else 0.0)
	up = turn * Vector3.UP
	chest = turn * face
	if k >= 1.0:
		var p := bound_for
		pos = p.top
		up = Vector3.UP
		_sit(p)


func _sit(p: SliceWorld.Perch) -> void:
	_go("ground")
	floor_kind = "perch"
	floor_limb = p.limb
	perch = p
	events.append(["perch", 0.0])


func _step(h: float, want: Vector3, stick: Vector3, screen: Vector2, busy: bool) -> void:
	_no_grab = maxf(0.0, _no_grab - h)
	_home_t = maxf(0.0, _home_t - h)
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
		"wall": _on_wall(h, stick, screen)
		"cliff": _on_cliff(h, stick, screen)
		"hoist": _on_hoist(h)
		"swim": _swim(h, stick)
		"hang": _hang(h, stick)
		"fly": _fly(h, stick)
		"vault": _vault(h)
	if state == "vault":
		return
	pos = world.in_ring(world.country.held(from, pos), 0.5)
	if state == "hoist":
		pos.y = maxf(pos.y, world.height(pos.x, pos.z) - 0.05)
	if not pos.is_finite() or pos.y < SliceWorld.BED - 5.0:
		place(safe)


func _go(s: String) -> void:
	state = s
	diving = false
	perch = null
	bound_for = null
	if s != "air":
		_through = false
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
	if perch: # he sits; the stick only says where to next
		pos = pos.lerp(perch.top, minf(12.0 * h, 1.0))
		return
	var step := want * h
	if floor_kind == "land" and want.length() > 0.1:
		var g := world.grad(pos.x, pos.z)
		var rise := g.dot(Vector2(want.x, want.z).normalized())
		if rise > SliceWorld.STEEP and (laden or tied):
			if slick:
				slipped = 0.3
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
	if hit.n != Vector3.ZERO and hit.limb == null and not busy and not laden and stick.dot(-hit.n) > 0.2:
		_push_t += h
		if _push_t > 0.14 and _take_hold(hit, stick):
			return
	else:
		_push_t = maxf(0.0, _push_t - h * 2.0)
	var f := world.floor_at(to, 0.6)
	if careful and step.length() > 0.0001 and not _safe_step(pos, to): # along the edge, never over it
		var across_ := Vector3(-step.z, 0, step.x).normalized()
		var found := false
		for s in [across_, -across_]:
			var by: Vector3 = pos + s * step.length() * 0.6 + step * 0.15
			if step.dot(stick) > 0.0 and _safe_step(pos, by):
				to = by
				found = true
				break
		if not found:
			to = pos
		f = world.floor_at(to, 0.6)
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
	perch = f.get("perch")
	if f.kind == "land" and world.grad(pos.x, pos.z).length() < 0.8 and pos.y > SliceWorld.WATER:
		safe = pos
	if world.sunk(pos):
		_go("swim")


const SURE_SLOPE := 0.85 ## how steep the ground may be under one who carries somebody


## Can he set his foot there with somebody in his arms? Neither a ledge down nor a steep slope lies before him.
func _safe_step(from: Vector3, to: Vector3) -> bool:
	return sure(world, from, to)


static func sure(w: SliceWorld, from: Vector3, to: Vector3) -> bool:
	var way := ((to - from) * Vector3(1, 0, 1)).normalized()
	var on := w.floor_at(Vector3(to.x, from.y, to.z), SliceWorld.STEP_UP, false)
	if absf(on.y - from.y) > 0.5:
		return false
	for far in [0.35, 0.7]:
		var p: Vector3 = to + way * far
		var y: float = w.floor_at(Vector3(p.x, on.y, p.z), 0.7, false).y
		if on.y - y > 0.35 + far * SURE_SLOPE:
			return false
	return on.kind == "box" or w.grad(to.x, to.z).length() < 1.15 or w.grad(from.x, from.z).length() > 1.15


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
	if no_trees:
		asking = true
		if perch_ahead(stick):
			refused = "trees"
		asking = false
	var tree := perch_ahead(stick)
	if tree:
		vault(tree)
		return true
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
			if jumps_left > 0 and no_double:
				refused = "double"
				_buffer = 0.0
				return false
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
		"wall", "cliff":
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
	var fall := maxf(pos.y - aim.y, 0.0) / 26.0 + 0.2 # from high up he comes down further away
	vel = flat.limit_length(maxf(6.0, minf(fall * 17.0, 10.0))) / maxf(fall, 0.555) + Vector3.UP * 4.0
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
		var seat: SliceWorld.Perch = hit.limb.perch if hit.limb else hit.box.seat if hit.box else null
		if can_grab and not no_trees and not laden and seat and seat.gives() and stick.dot(-hit.n) > 0.25 and _clear_to(seat):
			pos = to
			vault(seat) # a leap at a trunk ends in its crown
			return
		if can_grab and hit.limb == null and (stick.dot(-hit.n) > 0.25 or vel.dot(-hit.n) > 2.5) and _take_hold(hit, stick, to):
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
			if can_grab and not tied and (not _through or stick != Vector3.ZERO): # letting go beside a cliff, he slides down it to the ground
				pos.y = world.height(pos.x, pos.z)
				_grab_cliff(stick)
			else:
				# slide off the face until he can hold on again
				if tied and stick != Vector3.ZERO:
					refused = "climb"
				if slick and stick != Vector3.ZERO:
					slipped = 0.3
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
		var f := world.floor_at(Vector3(to.x, from.y, to.z), 0.12, not plunging and not _through) # a dive goes through the leaves
		if to.y <= f.y:
			pos = Vector3(to.x, f.y, to.z)
			floor_kind = f.kind
			floor_limb = f.limb
			var seat: SliceWorld.Perch = f.get("perch")
			var height_fallen := fall_from - pos.y
			var was := plunging
			_go("ground")
			if seat and not was:
				_sit(seat)
				return
			events.append(["slam" if was else "land", height_fallen])
			return
	pos = to


# ------------------------------------------------------------------ climbing
func _take_hold(hit: Dictionary, stick: Vector3, at := Vector3.INF) -> bool:
	if at != Vector3.INF:
		pos = at
	else:
		pos = Vector3(hit.p.x, pos.y, hit.p.z)
	var b: SliceWorld.Box = hit.box
	if b == null or b.seat or b.pushed and state == "ground":
		return false
	_box = b
	_n = hit.n
	if b.y1 - pos.y < 1.25:
		if no_haul:
			refused = "climb"
			return false
		var top := Vector3(pos.x, b.y1, pos.z) - _n * 0.75
		var above := world.over_head(top, 1.7, b)
		if above:
			return _past_the_foot(above, stick)
		_haul(top)
		return true
	if tied:
		refused = "climb"
		return false
	_start_climb("wall", stick)
	return true


## A tower's foot is too narrow to stand on, the wall goes on above it: he
## reaches over the moulding and takes hold of that wall.
func _past_the_foot(wall: SliceWorld.Box, stick: Vector3) -> bool:
	if wall.seat or wall.y1 - pos.y < 1.25 or wall.y0 - pos.y > 1.6:
		return false
	if tied: # where no wall is climbed, this one is not either
		refused = "climb"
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


func _on_wall(h: float, stick: Vector3, screen: Vector2) -> void:
	var v := _climb_input(h, stick, screen)
	if state != "wall":
		return
	if slick:
		slipped = 0.3
		return let_go(3.0)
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
	if slick:
		slipped = 0.3
		refused = "climb"
		return let_go(3.0)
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
	if v.x != 0.0 and holds.is_valid() and holds.call(pos + flat * 3.0) < 0:
		flat = -n * v.y / sqrt(1.0 + steep * steep) * CLIMB * h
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
		perch = f.get("perch")


## Pulls himself up onto a ledge.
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
	return _best_bough(_hang_places(stick))


## Every place on a limb within his reach: [the least it can cost, point, radius, limb].
func _hang_places(stick: Vector3) -> Array:
	var tries := []
	var seen := {}
	if perch: # down through the leaves, to the lowest bough that bears him and has air beneath it
		for l: SliceWorld.Limb in perch.limbs:
			if absf(l.dir.y) > 0.8 or minf(l.ra, l.rb) < 0.035 or l.length < 0.25:
				continue
			for k in [0.3, 0.6, 0.9]:
				var p := l.at(l.length * k)
				var r := l.r(l.length * k)
				var out := (p - perch.top) * Vector3(1, 0, 1)
				if r < 0.42:
					tries.append([p.y - perch.foot.y - out.dot(stick) * 0.8, p, r, l])
		return tries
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
	elif state != "ground":
		return []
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
					tries.append([flat + absf(dy) * 0.25, p, l.r(t), l])
	return tries


## Feeling for clear air is dear (a great crown has 370 places), so the likeliest are tried
## first, and it ends where no other can be better.
func _best_bough(tries: Array) -> Dictionary:
	tries.sort_custom(func(a, b): return a[0] < b[0])
	var best := {}
	var least := INF
	for q in tries:
		if q[0] >= least:
			break
		var cost: float = q[0] + _crowded(q[1], q[2])
		if cost < least and _room_to_hang(q[1], q[2]):
			least = cost
			best = {"p": q[1], "r": q[2], "axis": q[3].dir, "limb": q[3]}
	return best


var _hint_of: Object ## the perch or limb the hint was last asked for
var _hint_left := [] ## places there not felt for yet
var _hint := false


## May he hang by his tail from where he sits or stands? For the hint, which asks in every
## picture: a few places are felt for each time, until one will do. (Feeling for all of them
## each time took 0.1 s a picture in a great tree: fights fell to 9 pictures a second.)
func can_hang() -> bool:
	var seat: Object = perch if perch else floor_limb
	if seat != _hint_of:
		_hint_of = seat
		_hint = false
		_hint_left = _hang_places(Vector3.ZERO)
		_hint_left.sort_custom(func(a, b): return a[0] > b[0])
	for i in 6:
		if _hint or _hint_left.is_empty():
			break
		var q: Array = _hint_left.pop_back()
		_hint = _room_to_hang(q[1], q[2])
	return _hint


## Is there clear air for a body under this branch?
func _room_to_hang(p: Vector3, r: float) -> bool:
	if p.y - world.floor_at(p + Vector3(0, -1.0, 0), 0.0, false).y < 2.75:
		return false
	for down in [r + 0.75, r + 1.4, r + 2.0]:
		var q := p - Vector3(0, down, 0)
		if world.clear_wood(q, 0.2).distance_to(q) > 0.14 or world.in_stone(q):
			return false
	return true


## How gladly he hangs elsewhere: by a thick limb the hook of his tail lies on top of it, and
## close to a trunk his legs and his cloth go into the bark.
func _crowded(p: Vector3, r: float) -> float:
	var worse := maxf(r - 0.12, 0.0) * 14.0
	for down in [r + 0.3, r + 0.8, r + 1.5]:
		var q := p - Vector3(0, down, 0)
		var off := world.clear_wood(q, 0.55) - q
		worse += Vector2(off.x, off.z).length() * 16.0
	return worse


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


## Back up into the tree he hangs from. One that is broken or burning takes nobody: he lets go.
func climb_back() -> void:
	if state != "hang" or _in < 1.0:
		return
	if bough.limb.perch and bough.limb.perch.gives():
		var to: SliceWorld.Perch = bough.limb.perch
		pos = pos + up * HIPS - Vector3(0, HIPS, 0)
		up = Vector3.UP
		return vault(to)
	let_go()


func leave_perch() -> void:
	_go("air")
	_through = true
	jumps_left = 1
	_no_grab = 0.6


## Drops from where he is onto this spot.
## While he drops on somebody who walks: so that he comes down on him and not where he stood.
func steer_dive(p: Vector3) -> void:
	var fall := maxf(pos.y - p.y - 1.0, 0.1)
	var t := (vel.y + sqrt(vel.y * vel.y + 2.0 * 34.0 * fall)) / 34.0
	var want := Vector3((p.x - pos.x) / maxf(t, 0.06), 0, (p.z - pos.z) / maxf(t, 0.06)).limit_length(13.0)
	vel = Vector3(want.x, vel.y, want.z)


func dive_at(p: Vector3) -> void:
	_no_grab = 1.0
	var fall := maxf(pos.y - p.y - 1.4, 0.3)
	var t := (3.0 + sqrt(9.0 + 2.0 * 34.0 * fall)) / 34.0
	vel = Vector3((p.x - pos.x) / t, 3.0, (p.z - pos.z) / t)
	jumps_left = 0
	diving = true
