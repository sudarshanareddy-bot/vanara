class_name SliceLeader
extends Node3D
## Somebody always goes ahead on the way to the next goal, in directed levels and in open ones, so that he is never without a
## sense of where to go. A companion who is with him does it (allies/ally.gd asks for `ahead`); where he is alone it is a
## golden oriole from home (never a green bird: the parrot is Shuka, the spy): it sits beside the way, flies on when he comes near, and comes back for him when he strays.
## In a fight, a scene, a lesson or near the goal nobody leads. Levels: slice/wayside.json ("leads": false turns it off).

const NEAR := 15.0 ## so near to the goal its own sign is enough
const AHEAD := 11.0 ## metres on the way before him where the bird sits; a companion stays at two thirds of it
const ON := 5.0 ## when he comes so near it flies on
const LOST := 21.0 ## and so far off it comes back
const AGAIN := 1.2 ## seconds between two looks at the way
const SIZE := 1.05
const DROP := 4.5 ## metres: ground so far below the way is a gorge, and there it waits in the air
const PACE := 11.0

var lv: SliceLevel
var ahead := Vector3.INF ## where somebody who leads should be now; INF: nobody leads
var _bird: Node3D
var _anim: AnimationPlayer
var _seat := Vector3.INF
var _way := PackedVector3Array()
var _look := 0.0
var _asked := Vector3.INF
var _goal := Vector3.INF
var _still := 0.0
var _hovers := false ## its seat is in the air, over a gorge
var _dust := 0.0


func setup(level: SliceLevel) -> void:
	lv = level
	top_level = true


## May anybody lead just now?
func _leads() -> bool:
	if lv.stage in ["won", "boss", "title"] or lv.in_scene() or not lv.story.talk.is_empty() or lv.at_rest() or lv.hero.hidden() or lv.allies.quiet or lv.views.ties() or lv.hero.mounted:
		return false
	return not lv.demons.any(func(d): return is_instance_valid(d) and not d.dead and not d.state in ["dormant", "guard"] and d.position.distance_to(lv.hero.position) < 26.0)


func _to() -> Vector3:
	for o in lv.objectives.list:
		if not o.get("plain", false) and not o.get("at", []).is_empty():
			var best := Vector3.INF
			for p: Vector3 in o.at:
				if best == Vector3.INF or p.distance_to(lv.hero.position) < best.distance_to(lv.hero.position):
					best = p
			return best
	return Vector3.INF


func tick(dt: float) -> void:
	_look -= dt
	if _look <= 0.0:
		_look = AGAIN
		ahead = _find()
	_fly(dt)


func _find() -> Vector3:
	var at := lv.hero.position
	var to := _to() if _leads() else Vector3.INF
	if to == Vector3.INF or Vector2(to.x - at.x, to.z - at.z).length() < NEAR:
		return Vector3.INF
	if _way.is_empty() or to.distance_to(_goal) > 2.0 or at.distance_to(_asked) > 7.0: # the whole way is looked for only now and then
		_goal = to
		_asked = at
		_way = lv.world.way(at, to)
	var left := AHEAD
	var from := at
	if _way.is_empty(): # no way on foot: it flies straight on, over the water or the gorge
		return at + ((to - at) * Vector3(1, 0, 1)).normalized() * left
	var first := 0
	var least := INF
	for i in _way.size(): # he has gone part of it already
		var far := Vector2(_way[i].x - at.x, _way[i].z - at.z).length()
		if far < least:
			least = far
			first = i
	for i in range(first + 1, _way.size()):
		var step := Vector2(_way[i].x - from.x, _way[i].z - from.z).length()
		if step >= left:
			return from.lerp(_way[i], left / step)
		left -= step
		from = _way[i]
	return from


func _hatch() -> void:
	_bird = (load("res://slice/assets/wildlife/parrot.glb") as PackedScene).instantiate()
	_bird.scale = Vector3.ONE * SIZE
	add_child(_bird)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.95, 0.45, 0.02)
	gold.roughness = 0.8
	gold.emission_enabled = true # seen at night and in a dark wood too
	gold.emission = Color(1.0, 0.42, 0.02)
	gold.emission_energy_multiplier = 0.35
	for m in SliceActor._all(_bird, "MeshInstance3D"):
		m.material_override = gold
	_anim = SliceActor._find(_bird, "AnimationPlayer")
	if _anim:
		for c in _anim.get_animation_list():
			_anim.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	_bird.position = lv.hero.position + Vector3(14, 5, 14)


## A seat a little above the ground beside the way, never under water and never down in a gorge.
func _seat_at(p: Vector3) -> Vector3:
	var on := lv.world.floor_at(Vector3(p.x, lv.hero.position.y + 3.0, p.z), 0.0, false)
	_hovers = on.y < lv.hero.position.y - DROP and lv.hero.mover.grounded()
	if _hovers:
		return Vector3(p.x, lv.hero.position.y + 1.6, p.z)
	return Vector3(p.x, maxf(on.y, SliceWorld.WATER) + (0.05 if on.y > SliceWorld.WATER else 2.6), p.z)


func _fly(dt: float) -> void:
	var alone := not lv.allies.band.any(func(a): return a.leads())
	var on := ahead != Vector3.INF and alone
	if _bird == null:
		if not on:
			return
		_hatch()
	var at := lv.hero.position
	if not on:
		_seat = Vector3.INF
		if _bird.visible: # away, up the picture: never near the camera
			_bird.position += Vector3(7.0, 1.6, 7.0) * dt
			_bird.rotation.y = lerp_angle(_bird.rotation.y, PI / 4, minf(1.0, dt * 8.0))
			_clip("fly")
			_bird.visible = _bird.position.distance_to(at) < 30.0
		return
	if not _bird.visible:
		_bird.visible = true
		_bird.position = at + Vector3(14, 5, 14)
	var gap := INF if _seat == Vector3.INF else Vector2(_seat.x - at.x, _seat.z - at.z).length()
	_still += dt
	if gap < ON or gap > LOST or _still > 4.0 and ahead.distance_to(_seat) > 9.0:
		_seat = _seat_at(ahead)
		_still = 0.0
	var to := _seat - _bird.position
	if to.length() < 0.25:
		_bird.position = _seat
		_clip("fly" if _hovers else "idle")
		_bird.rotation.y = lerp_angle(_bird.rotation.y, atan2(at.x - _seat.x, at.z - _seat.z), minf(1.0, dt * 3.0))
		return
	var flat := Vector2(to.x, to.z).length()
	var aim := to + Vector3(0, minf(2.2, flat * 0.45), 0) # in a low arc
	_bird.position += aim.normalized() * minf(to.length(), PACE * clampf(to.length() / 2.5, 0.35, 1.0) * dt)
	_bird.position.y = maxf(_bird.position.y, lv.height_at(_bird.position.x, _bird.position.z) + minf(0.05 + flat * 0.3, 1.0))
	_bird.rotation.y = lerp_angle(_bird.rotation.y, atan2(to.x, to.z), minf(1.0, dt * 8.0))
	_clip("fly")
	_dust -= dt
	if _dust <= 0.0: # a thin trail of gold behind it, so that the eye finds it
		_dust = 0.07
		SliceBits.of(lv).throw("glow", 1, _bird.position, {"speed": [0.0, 0.3], "fall": 0.4, "life": [0.6, 1.1], "size": [0.05, 0.10], "colours": [Color(2.2, 1.5, 0.45)]})


func _clip(what: String) -> void:
	if _anim == null:
		return
	for c in {"fly": ["flap", "fly", "Fly"], "idle": ["idle", "Idle", "perch"]}[what]:
		for n in _anim.get_animation_list():
			if str(n).to_lower().contains(c.to_lower()):
				if _anim.current_animation != n:
					_anim.play(n, 0.15)
				return
