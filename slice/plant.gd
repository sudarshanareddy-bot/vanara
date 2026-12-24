class_name SlicePlant
extends SliceLimbs
## The feet of someone who fights where he stands: a foot that is down stays where
## it is, however he turns or leans or is carried forward, until it is too far from
## where the clip wants it. Then he lifts it and sets it down there, one foot at a
## time. So nobody turns on the spot like a statue on a wheel.
##   stands: from now on (attacks); off: the clip has the feet to itself (walking, leaps)

const FAR := 0.17 ## metres (for a man of 1.8) a foot may be left behind
const TURN := 0.5 ## radians it may be left turned
const HIGH := 0.09 ## how high the clip has to lift it to do as it likes

var stands := false
var size := 1.0
var level: SliceLevel
var steps := 0 ## how many he has taken (for tests)
var _k := 0.0
var _feet: Array[Dictionary] = []


static func under(skel: Skeleton3D, lv: SliceLevel, how_big: float) -> SlicePlant:
	var p := SlicePlant.new()
	p.name = "Plant"
	p.level = lv
	p.size = how_big
	skel.add_child(p)
	return p


func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton()
	_k = move_toward(_k, 1.0 if stands else 0.0, dt * (9.0 if stands else 6.0))
	if sk == null or _k <= 0.0:
		_feet.clear()
		return
	var body := (sk.get_parent() as Node3D).get_parent_node_3d()
	var yaw := body.global_rotation.y
	var ground := body.global_position.y
	var into := sk.global_transform.affine_inverse()
	var up := (into.basis * Vector3.UP).normalized()
	for i in 2:
		var limb := "foot.L" if i == 0 else "foot.R"
		var bone := sk.find_bone(CHAINS[limb][2])
		var pose := sk.get_bone_global_pose(bone)
		var want := sk.global_transform * pose.origin
		if _feet.size() <= i:
			_feet.append({"at": want, "yaw": yaw, "from": want, "from_yaw": yaw, "t": -1.0, "was": want, "free": false})
		var f: Dictionary = _feet[i]
		var going: Vector3 = (want - f.was) / maxf(dt, 0.001) * Vector3(1, 0, 1)
		f.was = want
		var sole := (want.y - ground) / size - _low(sk, bone)
		if sole > HIGH: # a kick, a stamp, a leap: the clip knows best
			f.free = true
			f.t = -1.0
			f.at = want
			f.yaw = yaw
			continue
		if f.free:
			f.free = false
			f.at = want
			f.yaw = yaw
			if stands:
				_down(want, ground, going, 1.4)
		var other: Dictionary = _feet[1 - i] if _feet.size() > 1 else {"t": -1.0}
		var gap: Vector3 = (want - f.at) * Vector3(1, 0, 1)
		var turned := absf(angle_difference(f.yaw, yaw))
		var much := maxf(gap.length() / (FAR * size), turned / TURN)
		if f.t < 0.0 and stands and (much > 1.0 and other.t < 0.0 or much > 2.4):
			f.t = 0.0
			f.from = f.at
			f.from_yaw = f.yaw
		var at: Vector3 = f.at
		var lift := 0.0
		if f.t >= 0.0:
			f.t += dt / (0.17 + 0.05 * size)
			var t: float = minf(f.t, 1.0)
			var s := t * t * (3.0 - 2.0 * t)
			var goal := want + (going * 0.1).limit_length(0.35 * size)
			at = (f.from as Vector3).lerp(goal, s)
			f.yaw = lerp_angle(f.from_yaw, yaw, s)
			lift = sin(PI * t) * 0.085 * size * clampf(f.from.distance_to(goal) / (0.3 * size), 0.5, 1.6)
			f.at = at
			if t >= 1.0:
				f.t = -1.0
				steps += 1
				_down(at, ground, going, 1.0)
		at.y = want.y + lift
		_reach(sk, CHAINS[limb], into * at, _k, Vector3.ZERO, true, up)
		var twist := angle_difference(yaw, f.yaw) * _k
		if absf(twist) > 0.01:
			_turn(sk, bone, Quaternion(up, twist))


## How high the ankle is when he stands.
func _low(sk: Skeleton3D, bone: int) -> float:
	if _ankle < 0.0:
		var g := (sk.get_parent() as Node3D).global_transform.affine_inverse() * sk.global_transform * sk.get_bone_global_rest(bone).origin
		_ankle = g.y * (sk.get_parent() as Node3D).scale.y / size
	return _ankle


var _ankle := -1.0


func _down(at: Vector3, ground: float, way: Vector3, hard: float) -> void:
	if level == null:
		return
	SliceTread.step(level, Vector3(at.x, ground, at.z), way if way.length() > 0.1 else Vector3.FORWARD, hard * size, 0.0, 0)
	level.audio.play_at("step", at, -8.0 + 2.0 * size, 0.62)
