class_name SliceRoamer
extends SliceWildlife
## The animals with real skeletons (SliceCreature), living by themselves in a level's "animals":
##   {"kind": "horse", "at": [x, z], "far": 8, "up": metres above ground or below water}
## Land animals wander within "far" of home, stop to graze or look round, and keep out of the
## hero's way. Birds sit for a while, then fly wide rounds, flapping and gliding. Swimmers go
## round in the water. Things that only stand (vulture, cobra, golden guardian) turn to look at him.
## A fight or a ride needs more than this: use SliceCreature itself there.

## walk and flee: metres a second. shy: how near he may come. air, sea: how high it flies, how fast.
const WAYS := {
	"horse": {"walk": 1.5, "flee": 8.0, "shy": 5.0, "wide": 0.7}, "bear": {"walk": 0.85, "flee": 0.0, "shy": 0.0, "wide": 0.7},
	"boar": {"walk": 1.1, "flee": 5.0, "shy": 5.0, "wide": 0.4}, "jackal": {"walk": 1.0, "flee": 4.6, "shy": 7.0, "wide": 0.3},
	"war_elephant": {"walk": 0.65, "flee": 0.0, "shy": 0.0, "wide": 1.1}, "horse_chariot": {"walk": 6.0, "flee": 0.0, "shy": 0.0, "wide": 1.5, "restless": true, "far": 24.0},
	"crocodile": {"walk": 0.6, "flee": 0.0, "shy": 0.0, "wide": 0.6},
	"crab": {"walk": 0.65, "flee": 0.0, "shy": 0.0, "wide": 1.0, "sideways": true},
	"crow": {"air": 5.0, "fast": 6.0, "round": 8.0, "sits": true, "shy": 4.0}, "parrot": {"air": 5.0, "fast": 6.5, "round": 9.0, "sits": true, "shy": 3.5},
	"great_eagle": {"air": 11.0, "fast": 9.0, "round": 16.0}, "garuda": {"air": 16.0, "fast": 12.0, "round": 26.0}, "bee": {"air": 1.4, "fast": 1.6, "round": 1.2},
	"turtle": {"sea": 0.9, "deep": 0.7, "round": 6.0}, "dolphin": {"sea": 5.0, "deep": 0.6, "round": 12.0, "leaps": true}, "humpback": {"sea": 1.6, "deep": 2.4, "round": 26.0},
	"blue_whale": {"sea": 1.8, "deep": 3.5, "round": 40.0}, "gold_fish": {"sea": 0.7, "deep": 0.5, "round": 2.5}, "sea_reptile": {"sea": 3.0, "deep": 1.0, "round": 18.0},
}

var body_: SliceCreature
var way := {}
var far := 7.0
var _wide := 1.0 # how wide its rounds are
var _speed := 0.0
var _side := 1.0
var _climb := 0.0
var _over := -INF
var _roll := 0.0


func setup(lv: Node3D, k: String, at: Vector2, up: float) -> void:
	level = lv
	kind = k
	_rng.seed = hash(at) + hash(k)
	way = WAYS.get(k, {})
	far = way.get("far", 7.0)
	_wide = way.get("round", 1.0)
	home = Vector3(at.x, level.height_at(at.x, at.y) + maxf(up, 0.0), at.y)
	body_ = SliceCreature.make(k)
	add_child(body_)
	model = body_
	facing = _rng.randf() * TAU
	_orbit = _rng.randf() * TAU
	_side = 1.0 if _rng.randf() < 0.5 else -1.0
	position = home
	_t = _rng.randf() * 6.0
	if "sea" in way:
		home.y = SliceCountry.WATER - maxf(up, way.deep)
		_find_water()
		position = home + _ring(_orbit) * _wide
		state = "swim"
	elif "air" in way and not way.get("sits", false):
		home.y += way.air
		position = home + _ring(_orbit) * _wide
		body_.fly(true)
		state = "fly"
	else:
		state = "rest"
		if "walk" in way:
			home = _flat_spot(home)
			position = home
	rotation.y = facing


## The nearest water that is deep enough all round its path; a smaller round if there is none.
func _find_water() -> void:
	var need: float = SliceCountry.WATER - home.y + float(SliceCreature.facts(kind).size[1]) * 0.4
	for k: float in [1.0, 0.6, 0.35, 0.15]:
		_wide = way.round * k
		for i in 90:
			var c := home + _ring(i * 2.4) * sqrt(i) * 5.0
			var wet := true
			for j in 13:
				var p := c + (_ring(j * TAU / 12.0) * _wide if j < 12 else Vector3.ZERO)
				if level.height_at(p.x, p.z) > SliceCountry.WATER - need:
					wet = false
					break
			if wet:
				home = Vector3(c.x, home.y, c.z)
				return


func _sight() -> float:
	var s: Array = SliceCreature.facts(kind).get("size", [1, 1, 1])
	return clampf(maxf(s[0], s[2]) * 28.0, FAR, 150.0)


func come_home() -> void:
	if state == "rest" and "walk" in way:
		position = home + Vector3(cos(facing), 0, sin(facing)) * 14.0
		_goal = home
		state = "go"


static func _ring(a: float) -> Vector3:
	return Vector3(cos(a), 0, sin(a))


func tick(dt: float) -> void:
	_t += dt
	match state:
		"swim", "fly":
			_round(dt)
		"rise", "down":
			_to_seat(dt)
		_:
			if "walk" in way:
				_on_land(dt)
			elif "air" in way:
				if _t > 14.0 or _hero_dist(position) < way.shy or _afraid():
					state = "rise"
					_t = 0.0
					body_.recover()
					body_.fly(true)
			elif _hero_dist(position) < 12.0:
				_turn(level.hero.global_position - position, dt, 0.7)
				rotation.y = facing


func _on_land(dt: float) -> void:
	var scared: bool = way.shy > 0.0 and (_hero_dist(position) < way.shy or _afraid())
	if scared and state != "flee":
		var out: Vector3 = position - level.hero.global_position
		out.y = 0.0
		_goal = _free(position + (out.normalized() if out.length() > 0.1 else Vector3.RIGHT).rotated(Vector3.UP, _rng.randf_range(-0.5, 0.5)) * 13.0)
		state = "flee"
		body_.recover()
	var want := 0.0
	if state in ["go", "flee"]:
		want = way.walk if state == "go" else way.flee
		var to := Vector3(_goal.x - position.x, 0, _goal.z - position.z)
		if to.length() < maxf(0.7, _speed * 0.4) or (state == "go" and _t > 25.0):
			state = "rest"
			_t = 0.0
		else:
			var aim := to.rotated(Vector3.UP, -PI / 2.0 * _side) if way.get("sideways", false) else to
			var off := angle_difference(facing, atan2(aim.x, aim.z))
			facing += clampf(off, -dt * (1.1 + _speed * 0.35), dt * (1.1 + _speed * 0.35))
			want *= clampf(1.25 - absf(off), 0.3, 1.0)
	elif way.get("restless", false) or (_t > 7.0 + fmod(_orbit * 3.0, 6.0) and body_._once.is_empty()):
		var p := _free(home + _ring(_rng.randf() * TAU) * _rng.randf_range(0.4, 1.0) * far)
		_t = 0.0
		if p.distance_to(position) > 1.5:
			_goal = p
			state = "go"
	_speed = move_toward(_speed, want, dt * (6.0 if state == "flee" else 1.4))
	if absf(_speed - body_.speed) > 0.05 or (_speed == 0.0 and body_.speed != 0.0):
		body_.go(_speed)
	var ahead := Vector3(sin(facing), 0, cos(facing))
	if way.get("sideways", false):
		ahead = ahead.rotated(Vector3.UP, PI / 2.0 * _side)
	var next := position + ahead * _speed * dt
	var hit: Dictionary = level.world.collide(Vector3(next.x, level.height_at(next.x, next.z), next.z), way.wide)
	var steep: bool = level.world.grad(next.x, next.z).length() > 0.55 and level.height_at(next.x, next.z) > level.height_at(position.x, position.z)
	# nor does it push its nose into a bank or a rock face
	var nose: Vector3 = next + ahead * float(SliceCreature.facts(kind).size[2]) * 0.6
	steep = steep or level.height_at(nose.x, nose.z) - level.height_at(next.x, next.z) > float(SliceCreature.facts(kind).size[2]) * 0.22
	if _speed > 0.0 and (hit.n != Vector3.ZERO or steep or level.height_at(next.x, next.z) < SliceCountry.WATER - 0.3):
		next = position
		_speed = 0.0
		if state == "flee": # another way out
			_goal = _free(position + _ring(_rng.randf() * TAU) * 8.0)
		elif state == "go" and home.distance_to(position) > 1.5:
			_goal = home
		if ahead.dot(_goal - position) > 0.0: # that way is shut: it stops and looks round
			state = "rest"
			_t = 3.0
	# it stands as the ground lies: front and back feet, and slowly
	var long: float = SliceCreature.facts(kind).size[2] * 0.3
	var f := Vector3(sin(facing), 0, cos(facing)) * long
	var y1: float = level.height_at(next.x + f.x, next.z + f.z)
	var y2: float = level.height_at(next.x - f.x, next.z - f.z)
	next.y = lerpf(position.y, (y1 + y2) * 0.5, clampf(dt * 8.0, 0, 1))
	position = next
	rotation = Vector3(lerp_angle(rotation.x, clampf(-atan2(y1 - y2, long * 2.0), -0.4, 0.4), clampf(dt * 4.0, 0, 1)), facing, 0)


## Open, level ground at this place, or where it stands now.
func _free(p: Vector3) -> Vector3:
	p.y = level.height_at(p.x, p.z)
	if level.world.grad(p.x, p.z).length() > 0.5 or p.y < SliceCountry.WATER - 0.1:
		return position
	return position if level.world.collide(p, way.wide).n != Vector3.ZERO else p


## Wide rounds in the air or the water: it leans into the turn, and drifts up and down a little.
func _round(dt: float) -> void:
	var fast: float = way.get("fast", way.get("sea", 1.0))
	var r: float = _wide * (0.85 + 0.15 * sin(_t * 0.13))
	_orbit += fast / r * dt * _side
	var lift := sin(_t * 0.31) * (1.2 if "air" in way else 0.25) * minf(1.0, fast * 0.2)
	if way.get("leaps", false): # up through the surface in a curve, now and then
		var k := fmod(_t, 9.0) / 1.5
		if k < 1.0:
			lift += sin(k * PI) * 2.3
	var to := home + _ring(_orbit) * r + Vector3(0, lift, 0)
	if "sea" in way:
		to.y = maxf(to.y, level.height_at(to.x, to.z) + 0.3)
	elif way.air > 2.0: # over the hills, not through them, and it sees them coming
		var over := -INF
		for k in [0.0, 0.25, 0.5]:
			var p := home + _ring(_orbit + k * _side) * r
			over = maxf(over, level.height_at(p.x, p.z))
		_over = move_toward(maxf(_over, home.y - 60.0), over + 2.5 + float(SliceCreature.facts(kind).size[1]) * 0.5, dt * fast * 0.7)
		to.y = maxf(to.y, _over)
	_face(to, dt, 0.35 if "air" in way else 0.08)
	if "sea" in way and absf(body_.speed - fast) > 0.05:
		body_.go(fast)
	if way.get("sits", false) and _t > 26.0 and not _afraid():
		state = "down"
		_t = 0.0
		home.y -= way.air


## From its seat into the air, and back down to it.
func _to_seat(dt: float) -> void:
	var up := state == "rise"
	var goal: Vector3 = home + (Vector3(0, way.air, 0) + _ring(_orbit) * way.round if up else Vector3.ZERO)
	var off: Vector3 = goal - position
	var gap: float = off.length()
	var v: float = minf(way.fast, 1.2 + (_t * 4.0 if up else gap * 1.1))
	if gap < 0.12 or (up and gap < 1.0):
		state = "fly" if up else "rest"
		_t = 0.0
		if up:
			home.y += way.air
		else:
			position = home
			body_.fly(false)
			rotation = Vector3(0, facing, 0)
		return
	if up:
		_orbit += way.fast / way.round * dt * _side
	_face(position + off.normalized() * v * dt, dt, 0.25)


func _face(to: Vector3, dt: float, lean: float) -> void:
	var v := to - position
	var flat := Vector2(v.x, v.z).length()
	if flat > 0.0005:
		var was := facing
		facing = lerp_angle(facing, atan2(v.x, v.z), clampf(dt * 5.0, 0, 1))
		_roll = lerpf(_roll, clampf(-angle_difference(was, facing) / maxf(dt, 0.001) * lean, -0.6, 0.6), clampf(dt * 3.0, 0, 1))
		_climb = lerpf(_climb, clampf(atan2(v.y, flat), -0.7, 0.7), clampf(dt * 5.0, 0, 1))
	position = to
	rotation = Vector3(-_climb, facing, _roll)
