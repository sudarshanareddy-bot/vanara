extends SliceExtra
## Somebody of the story's cast climbs a living wall before Angada's eyes: "who", "wall" (id of the living_wall), "lip" (up the
## vines of this one), "when" facts, "to" [x, z] where he goes at the top. "extra:<id>" is true once he is up there: give him a
## second place in the cast at `to` with that fact and "walks": true.

const RUNS := 4.0
const CLIMBS := 3.0

var _way := PackedVector3Array()
var _climb := [0, 0] ## from this point of the way to that one he climbs
var _at := -1
var _out := Vector3.ZERO


func first() -> Dictionary:
	return {"who": "laghu", "wall": "fall", "lip": "", "when": [], "to": [0, 0]}


func tick(dt: float) -> void:
	if on or not lv.story.talk.is_empty():
		return
	var c: Dictionary = lv.story._cast.get(d.who, {})
	if c.is_empty() or not is_instance_valid(c.fig):
		return
	var f: SliceVanara = c.fig
	if _at < 0:
		if f.leaping() or not lv.story.holds(d.when):
			return
		_plan(f)
		c.led = true
	var to: Vector3 = _way[_at]
	var climbs: bool = _at > _climb[0] and _at <= _climb[1]
	var step := (to - f.position).limit_length((CLIMBS if climbs else RUNS) * dt)
	f.position += step
	if not climbs:
		f.position.y = maxf(f.position.y, lv.height_at(f.position.x, f.position.z))
	var look := -_out if climbs else step
	if Vector2(look.x, look.z).length() > 0.001:
		f.rotation.y = lerp_angle(f.rotation.y, atan2(look.x, look.z), clampf(dt * 9.0, 0.0, 1.0))
	f.play_clip("Climb_Wall" if climbs and f.anim.has_animation("Climb_Wall") else "Climb" if climbs else "Jog_Fwd", 0.2, 1.0)
	if f.position.distance_to(to) < 0.05:
		_at += 1
		if _at >= _way.size():
			c.led = false
			f.play_clip("Idle", 0.25)
			finish()


func _plan(f: SliceVanara) -> void:
	var wall: SliceExtra = lv.extras.filter(func(x): return x.id == d.wall)[0]
	var fall: Object = wall.lips[d.lip].fall
	_out = fall._out
	var up := fall.way.duplicate() as PackedVector3Array
	up.reverse()
	_way = PackedVector3Array([])
	var l: Dictionary = wall.lips[d.lip]
	var on := 0.0
	for p in up: # beside the water, on the rock
		var at: Vector3 = p + l.side * 1.35
		var rock := SliceVines.stands_out(l.skin, Vector3(l.top.x, 0, l.top.z) + l.side * 1.35, _out, at.y)
		on = rock if rock > -INF else on
		_way.append(Vector3(l.top.x, at.y, l.top.z) + l.side * 1.35 + _out * (on + 0.28))
	_climb = [0, _way.size() - 1]
	var foot := _way[0] + _out * 0.5
	foot.y = lv.height_at(foot.x, foot.z)
	_way.insert(0, foot)
	_climb = [1, _way.size() - 1]
	_way.append(lv.ground([_way[-1].x - _out.x * 1.6, _way[-1].z - _out.z * 1.6]))
	_way.append(lv.ground(d.to))
	_at = 0
	f.stop_action()


func recall(m: Dictionary) -> void:
	super(m)
