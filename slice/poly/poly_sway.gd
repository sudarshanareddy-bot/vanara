class_name PolySway
extends SkeletonModifier3D
## Cheap cloth: the front fall and the back fall of a dhoti and the tail are chains of bones
## on springs. The legs push the cloth, a run or a leap streams it back, a turn swings it, and
## it settles when he stands. For everyone but Angada, whose own are in angada_look.gd.
## Costs about a fiftieth of a millisecond a figure; far away or unseen, nothing.

const NEAR := 26.0

var _f := [] ## [bone, rest rotation, side axis, forward axis] of the front cloth
var _b := []
var _t := [] ## the tail
var _legs := []
var _hips := -1
var clear := 0.0 ## a great belly carries the cloth in front of the legs: so far a thigh may rise before it touches
var aside := 0.0 ## the front cloth is thrown to one side (+ his left), radians
var _thrown := 0.0
var _hips_rest := Basis()
var _was := Vector3.INF
var _yaw := 0.0
var _front := Vector2() ## how far out, and how fast
var _back := Vector2()
var _side := Vector2()
var _flow := 0.0
var _turn := 0.0
var _rise := 0.0
var _clock := 0.0
var _seen: VisibleOnScreenNotifier3D


static func give(skel: Skeleton3D) -> PolySway:
	var m := PolySway.new()
	m.name = "PolySway"
	skel.add_child(m)
	return m


func _ready() -> void:
	var sk := get_skeleton()
	for i in 3:
		_f.append(_chain(sk, "cloth_f.0%d" % (i + 1)))
		_b.append(_chain(sk, "cloth_b.0%d" % (i + 1)))
	for i in 10:
		_t.append(_chain(sk, "tail.%02d" % (i + 1)))
	for s in ["L", "R"]:
		_legs.append([sk.find_bone("DEF-thigh." + s), sk.find_bone("DEF-shin." + s)])
	if not _f[0].is_empty():
		_hips = sk.get_bone_parent(_f[0][0])
		_hips_rest = sk.get_bone_global_rest(_hips).basis.inverse()
	_clock = randf() * 9.0
	_seen = VisibleOnScreenNotifier3D.new()
	_seen.aabb = AABB(Vector3(-1.5, 0, -1.5), Vector3(3, 2.4, 3))
	sk.add_child.call_deferred(_seen)


func _chain(sk: Skeleton3D, bone: String) -> Array:
	var i := sk.find_bone(bone)
	if i < 0:
		return []
	var g := sk.get_bone_global_rest(i).basis.orthonormalized().inverse()
	return [i, sk.get_bone_rest(i).basis.get_rotation_quaternion(), (g * Vector3.RIGHT).normalized(), (g * Vector3.BACK).normalized(), (g * Vector3.UP).normalized()]


func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	active = _seen.is_on_screen() and cam != null and cam.global_position.distance_squared_to(_seen.global_position) < pow(NEAR * maxf(SliceLevel.own_dist, 1.0), 2.0)
	if not active:
		_was = Vector3.INF


static func _spring(s: Vector2, want: float, k: float, damp: float, dt: float) -> Vector2:
	s.y += ((want - s.x) * k - s.y * damp) * dt
	s.x += s.y * dt
	return s


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	var xf := sk.global_transform
	var dt := clampf(delta, 0.0, 0.05)
	if dt <= 0.0:
		return
	var yaw := atan2(xf.basis.z.x, xf.basis.z.z)
	var fresh := _was == Vector3.INF # the picture has only just come to him
	if fresh:
		_flow = 0.0
		_rise = 0.0
		_turn = 0.0
		_was = xf.origin
		_yaw = yaw
	var size := maxf(xf.basis.y.length(), 0.01)
	var v := (xf.origin - _was) / dt / size
	_was = xf.origin
	if v.length() > 25.0: # set down somewhere else
		v = Vector3.ZERO
	var ahead := v.dot(xf.basis.z.normalized())
	_flow = lerpf(_flow, clampf(ahead / 6.0, -0.6, 1.2), dt * 6.0)
	_rise = lerpf(_rise, clampf(v.y / 6.0, -1.0, 1.0), dt * 8.0)
	_turn = lerpf(_turn, clampf(angle_difference(_yaw, yaw) / dt * 0.12, -0.6, 0.6), dt * 7.0)
	_yaw = yaw
	_clock += dt * (1.0 + 1.4 * absf(_flow))
	var l := _pitch(sk, 0)
	var r := _pitch(sk, 1)
	var want_f := maxf(maxf(l, r) - clear, 0.0) * 0.8 - minf(_flow, 0.0) * 0.4 - _rise * 0.35
	var want_b := minf(minf(l, r), 0.0) * 0.8 - 0.32 * maxf(_flow, 0.0) + _rise * 0.35
	var curl := 0.35 # hanging, its lower end turns back to the plumb line
	if _hips >= 0 and (xf.basis.orthonormalized() * sk.get_bone_global_pose(_hips).basis * _hips_rest).y.normalized().y < 0.7: # he lies: it falls on his legs
		want_f = minf(maxf(l, r), 0.0) * 1.15 - 0.8
		curl = -0.22 # and lying, it bends down over them
	if fresh: # his cloth has long settled: it does not start from where it was last seen
		_front = Vector2(want_f, 0.0)
		_back = Vector2(want_b, 0.0)
		_side = Vector2()
	for i in 2: # two small steps, so that the springs stay calm at a low frame rate
		_front = _spring(_front, want_f, 240.0, 19.0, dt * 0.5)
		_back = _spring(_back, want_b, 160.0, 14.0, dt * 0.5)
		_side = _spring(_side, -_turn, 90.0, 9.0, dt * 0.5)
	var f := maxf(_front.x, want_f * 0.85) + 0.012 * sin(_clock * 1.7)
	var b := minf(_back.x, want_b * 0.85) - 0.012 * sin(_clock * 1.4)
	_thrown = lerpf(_thrown, aside, 1.0 - exp(-dt * 5.0))
	_lay(sk, _f[0], -f - absf(_thrown) * 0.25, _side.x * 0.5 + _thrown)
	_lay(sk, _f[1], f * curl + _front.y * 0.02, _side.x * 0.35)
	_lay(sk, _f[2], f * curl + _front.y * 0.03, _side.x * 0.35)
	_lay(sk, _b[0], -b, _side.x * 0.5)
	_lay(sk, _b[1], b * 0.2 + _back.y * 0.02, _side.x * 0.35)
	_lay(sk, _b[2], b * 0.2 + _back.y * 0.03, _side.x * 0.35)
	for i in _t.size():
		var t: Array = _t[i]
		if t.is_empty():
			continue
		var up := absf(_flow) * (0.42 if i == 0 else (0.10 if i < 5 else -0.05)) - _rise * 0.06 + cos(_clock * 1.1 - i * 0.5) * 0.02
		var wave := sin(_clock * 1.6 - i * 0.55) * (0.035 + 0.05 * absf(_flow)) * (0.4 + i / 9.0) + _side.x * 0.10
		sk.set_bone_pose_rotation(t[0], t[1] * Quaternion(t[4], wave) * Quaternion(t[2], up))


## A bone turned about the figure's side (forward and back) and its front (to the sides).
func _lay(sk: Skeleton3D, c: Array, nod: float, lean: float) -> void:
	if not c.is_empty():
		sk.set_bone_pose_rotation(c[0], c[1] * Quaternion(c[2], clampf(nod, -1.6, 1.6)) * Quaternion(c[3], lean))


## How far forward (+) or back (-) a thigh points, as seen from his hips: the cloth hangs
## on them, so it lies along the legs of one who lies on his back.
func _pitch(sk: Skeleton3D, side: int) -> float:
	var d := sk.get_bone_global_pose(_legs[side][1]).origin - sk.get_bone_global_pose(_legs[side][0]).origin
	if _hips >= 0:
		d = (sk.get_bone_global_pose(_hips).basis * _hips_rest).inverse() * d
	return atan2(d.z, maxf(-d.y, 0.05))
