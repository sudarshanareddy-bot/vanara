class_name SliceLookMod
extends SkeletonModifier3D
## Turns neck and head towards a place, on top of whatever clip is playing, and
## nods a little while its owner speaks.

var at := Vector3.INF ## a place in the world, INF: looks where the clip looks
var speaks := false
var pace := 99.0 ## how fast the look may wander, radians a second; a scene gives a calm one ("gaze")
var low := 0.5 ## how far down he may look; in a talk only a little, or crown and hair hide his face
var _k := 0.0
var _side := 0.0 ## towards which shoulder he looks
var _fast := 0.0 ## how fast the look wanders now: a head gathers way too
var _now := false
var _dir := Vector3.FORWARD
var _t := 0.0

const SHARE := {"DEF-spine.003": 0.15, "DEF-neck": 0.35, "DEF-head": 0.6}


## After a cut: he looks there already.
func snap() -> void:
	_now = true


func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	var dt := minf(get_process_delta_time(), 0.05)
	_t += dt
	var head := sk.find_bone("DEF-head")
	var from := sk.global_transform * sk.get_bone_global_pose(head).origin
	var chest := sk.global_transform.basis.orthonormalized() * (sk.get_bone_global_pose(sk.find_bone("DEF-spine.003")).basis.get_rotation_quaternion() * sk.get_bone_global_rest(sk.find_bone("DEF-spine.003")).basis.get_rotation_quaternion().inverse() * Vector3.BACK)
	var front := chest * Vector3(1, 0, 1)
	var want := 0.0
	if at != Vector3.INF and front.length() > 0.2:
		var to := (at - from).normalized()
		if front.normalized().angle_to((to * Vector3(1, 0, 1)).normalized()) < (1.75 if _k <= 0.0 else 1.95):
			want = 1.0
			if _k > 0.01:
				var far := maxf(_dir.angle_to(to), 0.0001)
				_fast = minf(minf(far * 6.0, pace), _fast + (pace * 5.0 if pace < 50.0 else 9999.0) * dt)
				_dir = _dir.slerp(to, clampf(_fast * dt / far, 0, 1)).normalized()
			else:
				_dir = to
				_fast = 0.0
			if _now:
				_dir = to
	_k = want if _now else move_toward(_k, want, dt * 2.5)
	var fresh := _now
	_now = false
	var k := smoothstep(0.0, 1.0, _k)
	var turn := Quaternion.IDENTITY
	if _k > 0.0:
		var f := front.normalized()
		var side := f.signed_angle_to((_dir * Vector3(1, 0, 1)).normalized(), Vector3.UP)
		if absf(side) > 1.95 and _side != 0.0: # behind him: the head does not whip from one shoulder to the other
			side = absf(side) * signf(_side)
		side = clampf(side, -1.15, 1.15)
		_side = side if fresh or _k < 0.05 or pace > 50.0 else move_toward(_side, side, 5.0 * dt)
		side = _side
		var up := asin(clampf(_dir.y, -1, 1))
		up = maxf(up, -low) if up < 0.0 else minf(up * 0.6, 0.3) # up to somebody taller the eyes go most of the way: a head thrown back folds the throat into a ring
		var right := Vector3.UP.cross(f).normalized()
		# the clip may hang his head ("Idle" does): whoever looks somebody in the face lifts it first
		var face := sk.global_transform.basis.orthonormalized() * (sk.get_bone_global_pose(head).basis.get_rotation_quaternion() * sk.get_bone_global_rest(head).basis.get_rotation_quaternion().inverse() * Vector3.BACK)
		var hangs := clampf(-asin(clampf(face.y, -1, 1)), -0.35, 0.6) # and a chin that is up already comes down
		turn = Quaternion(Vector3.UP, side * k) * Quaternion(right, -(up + hangs) * k)
	if speaks: # small, uneven, as people nod
		var right2 := Vector3.UP.cross(front.normalized()).normalized()
		turn = Quaternion(right2, sin(_t * 5.3) * 0.045 * (0.6 + 0.4 * sin(_t * 1.7))) * Quaternion(Vector3.UP, sin(_t * 2.3) * 0.05) * turn
	if turn == Quaternion.IDENTITY:
		return
	var g := sk.global_transform.basis.orthonormalized().get_rotation_quaternion()
	var local := g.inverse() * turn * g
	for b in SHARE:
		var i := sk.find_bone(b)
		if i < 0:
			continue
		var pose := sk.get_bone_global_pose(i)
		pose.basis = Basis(Quaternion.IDENTITY.slerp(local, SHARE[b] / 1.1)) * pose.basis
		sk.set_bone_global_pose(i, pose)
