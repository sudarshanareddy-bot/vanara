class_name SliceViews
extends Node
## Camera areas ("views" in a level's file): while Angada is inside one, the picture is the one chosen for it: from the
## side and still, with him kept on one line (2D); from above, like a map; or low behind him. The keys follow the
## picture. Level.gd asks lean() every frame, and right() and ahead() for what the keys mean.
## {"at": [x, z], "half": [half as wide, half as deep, both as the picture shows them], "yaw": degrees the camera looks,
##  "look", "shows": metres across the picture (0: all of the area), "tilt": degrees down, "high": metres above the
##  ground of the middle of the picture, "secs": how long the change takes, "line": he keeps to one line, "follow", "cut"}

const FOV := 30.0
const WIDE := 0.9527 ## metres across the picture for each metre of distance, at FOV and 16 : 9
const FIRST := {"at": [0, 0], "half": [15.0, 5.0], "yaw": 45.0, "look": "side", "shows": 0.0, "tilt": 8.0, "high": 5.0, "secs": 1.2, "line": true, "follow": false, "cut": true}
const LOOKS := {
	"side": {"says": "From the side, 2D", "tilt": 8.0, "high": 5.0, "line": true, "follow": false, "cut": true, "shows": 0.0},
	"above": {"says": "From above, like a map", "tilt": 76.0, "high": 0.0, "line": false, "follow": false, "cut": true, "shows": 0.0},
	"behind": {"says": "Low behind him", "tilt": 18.0, "high": 2.0, "line": false, "follow": true, "cut": false, "shows": 16.0},
}
const EDGE := 1.0 ## so far past its edge an area still holds him: nobody flickers on the line
const ROOF := 5.0 ## what is higher than this above the ground is cut away in a picture from above

var lv: SliceLevel
var list: Array = []
var now := {} ## the area he is in
var turn := 0.0 ## how far the keys are turned from the usual picture, in radians
var _k := 0.0
var _shown := {} ## the area whose picture is on the screen, also while it fades
var _eye := Transform3D()
var _near := 0.5
var _mid := Vector3.INF
var _want := 0.0
var _pressed := Vector2.ZERO
var _since := 0.0


func setup(level: SliceLevel) -> void:
	lv = level
	list = lv.plan.d.views.map(func(v): return SlicePlan.filled(v, FIRST))


static func ahead_of(v: Dictionary) -> Vector3:
	var a := deg_to_rad(float(v.yaw))
	return Vector3(sin(a), 0, cos(a))


static func right_of(v: Dictionary) -> Vector3:
	return ahead_of(v).cross(Vector3.UP)


## What "right" and "up" on the screen mean in the land.
func right() -> Vector3:
	return Vector3(-0.70710678, 0, 0.70710678).rotated(Vector3.UP, turn)


func ahead() -> Vector3:
	return Vector3(0.70710678, 0, 0.70710678).rotated(Vector3.UP, turn)


static func inside(v: Dictionary, p: Vector3, more := 0.0) -> bool:
	var off := Vector3(p.x - v.at[0], 0, p.z - v.at[1])
	return absf(off.dot(right_of(v))) < float(v.half[0]) + more and absf(off.dot(ahead_of(v))) < float(v.half[1]) + more


## Is he kept on a line just now?
func on_line() -> bool:
	return not now.is_empty() and now.line


## Where the keys send him: on a line only to the left and right, and softly back to it.
func way(stick: Vector2) -> Vector3:
	if not on_line():
		return (right() * stick.x + ahead() * stick.y).limit_length(1.0)
	var off := (lv.hero.position - Vector3(now.at[0], 0, now.at[1])).dot(ahead_of(now))
	var back := clampf(-off * 0.8, -0.8, 0.8) if absf(off) > 0.12 and (stick.length() > 0.1 or absf(off) > 0.5) else 0.0
	return (right_of(now) * (stick.x if turn == _want else (right() * stick.x).dot(right_of(now))) + ahead_of(now) * back).limit_length(1.0)


func _pick() -> Dictionary:
	if lv.arena.up() or lv.in_scene():
		return {}
	var p := lv.hero.position
	if not now.is_empty() and inside(now, p, EDGE):
		return now
	for v in list:
		if inside(v, p):
			return v
	return {}


## The keys change their meaning when he lets go of them or pushes another way, never under his thumb.
func _keys(dt: float) -> void:
	var aim := wrapf(deg_to_rad(float(now.yaw)) - PI / 4.0, -PI, PI) if not now.is_empty() else 0.0
	if aim != _want:
		_want = aim
		_since = 0.0
		_pressed = lv.hero._stick()
	_since += dt
	if turn != _want:
		var s := lv.hero._stick()
		if s.length() < 0.2 or _pressed.length() < 0.2 or absf(s.angle_to(_pressed)) > 0.7 or _since > 2.5:
			turn = _want


## Where the camera stands for this area. `on`: where he is; it matters only when the picture follows him.
static func picture(level: SliceLevel, v: Dictionary, on := Vector3.INF) -> Dictionary:
	var a := deg_to_rad(clampf(v.tilt, 0.0, 88.0))
	var shows: float = v.shows if v.shows > 0.0 else v.half[0] * 2.0
	var far := shows / WIDE
	var mid := level.ground(v.at) if not v.follow or on == Vector3.INF else on
	mid.y += v.high
	var way := ahead_of(v)
	if v.follow and v.line and on != Vector3.INF: # it runs along the line with him, and does not sway
		mid -= way * (on - Vector3(v.at[0], 0, v.at[1])).dot(way)
	var eye := mid - way * cos(a) * far + Vector3(0, sin(a) * far, 0)
	var near := maxf(0.5, far - float(v.half[1]) * cos(a) - ROOF * sin(a) - 0.5) if v.cut else 0.5
	if not v.cut: # it may not stand in the earth
		eye.y = maxf(eye.y, level.height_at(eye.x, eye.z) + 1.5)
	return {"eye": Transform3D(Basis(), eye).looking_at(mid, Vector3.UP if a < 1.5 else way), "near": near, "mid": mid}


## Called at the end of the usual camera's work: takes the picture over, or gives it back.
func lean(cam: Camera3D, dt: float) -> void:
	if list.is_empty():
		return
	var real := dt / maxf(Engine.time_scale, 0.1)
	now = _pick()
	_keys(real)
	if not now.is_empty():
		var fresh := _k <= 0.0
		if not is_same(_shown, now):
			_shown = now
			_mid = Vector3.INF
		var on := lv.hero.global_position
		if now.follow:
			_mid = on if _mid == Vector3.INF else _mid.lerp(on, clampf(real * 5.0, 0.0, 1.0))
			on = _mid
		var p := picture(lv, now, on)
		_eye = p.eye if fresh or now.follow and _k >= 1.0 else _eye.interpolate_with(p.eye, 1.0 - exp(-real * 5.0 / maxf(now.secs, 0.1)))
		_near = p.near
	elif _k <= 0.0:
		return
	var was := _k
	_k = move_toward(_k, 0.0 if now.is_empty() else 1.0, real / maxf(float(_shown.secs), 0.05))
	if _k <= 0.0:
		_shown = {}
		cam.fov = 40.0
		cam.near = 0.5
		return
	var k := smoothstep(0.0, 1.0, _k)
	cam.global_transform = cam.global_transform.interpolate_with(_eye, k)
	cam.global_position += lv._kick * k * 0.5
	cam.fov = lerpf(40.0, FOV, k)
	cam.near = lerpf(0.5, _near, smoothstep(0.8, 1.0, _k)) if _k >= was else 0.5
	RenderingServer.global_shader_parameter_set("hero_room", 1.9)


## At once, without a flight: after a fall, or when he is put somewhere.
func snap() -> void:
	now = {}
	_k = 0.0
	turn = 0.0
	_want = 0.0
	if lv.cam:
		lv.cam.near = 0.5
		lv.cam.fov = 40.0
	if list.is_empty():
		return
	now = _pick()
	if not now.is_empty():
		_k = 0.999
		_shown = now
		_mid = lv.hero.global_position
		_eye = picture(lv, now, _mid).eye
		_keys(0.0)
		turn = _want


## What the mouse points at in a picture from the side: on the wall of air he moves along. INF: the usual way will do.
func pointed(o: Vector3, d: Vector3) -> Vector3:
	if now.is_empty() or float(now.tilt) > 25.0 or not now.line:
		return Vector3.INF
	var hit: Variant = Plane(ahead_of(now), lv.hero.global_position).intersects_ray(o, d)
	return hit if hit != null else Vector3.INF
