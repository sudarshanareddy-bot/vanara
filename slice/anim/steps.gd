class_name SliceSteps
extends SliceLimbs
## Feet that stand, stand: whoever turns on the spot in a scene, or goes from one posture into another,
## lifts one foot after the other to its new place and does not glide there. The clip says where a foot
## ought to be; it stays where it stood until that is too far away, then it takes a step.
## `hold` is false while he walks, runs, leaps, sits: then the clip alone moves his feet.

const FAR := 0.075 ## metres (of a man's size) a foot may be from its place
const ASKEW := 0.33 ## radians it may be turned away
const SECS := 0.27

var hold := false
var _foot := [{}, {}] ## each {at: where its ball stands, yaw, u: 0..1 of a step or -1, d0, y0}
var _low := [0.0, 0.0]


static func on_feet(sk: Skeleton3D) -> SliceSteps:
	var s := sk.get_node_or_null("Steps") as SliceSteps
	if s == null and sk.find_bone("DEF-toe.L") >= 0 and sk.find_bone("DEF-foot.L") >= 0:
		s = SliceSteps.new()
		s.name = "Steps"
		sk.add_child(s)
		sk.move_child(s, 0)
	return s


## After a cut: he stands as the clip has him.
func forget() -> void:
	_foot = [{}, {}]


func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton()
	if sk == null or not sk.is_visible_in_tree():
		return
	var out := sk.global_transform
	var into := out.affine_inverse()
	var size := out.basis.y.length()
	var up := (into.basis * Vector3.UP).normalized()
	var toe := []
	var ankle := []
	var yaw := []
	for s in ["L", "R"]:
		toe.append(out * sk.get_bone_global_pose(sk.find_bone("DEF-toe." + s)).origin)
		ankle.append(out * sk.get_bone_global_pose(sk.find_bone("DEF-foot." + s)).origin)
		var w: Vector3 = toe[-1] - ankle[-1]
		yaw.append(atan2(w.x, w.z))
	var off := [Vector3.ZERO, Vector3.ZERO]
	var turn := [0.0, 0.0]
	var need := [0.0, 0.0]
	for i in 2:
		var f: Dictionary = _foot[i]
		var y: float = toe[i].y - out.origin.y
		if not hold or y > 0.10 * size: # the clip lifts it itself, or he walks: what is left of the way fades
			if f.has("d"):
				f.d = (f.d as Vector3).move_toward(Vector3.ZERO, dt * 1.6)
				f.y = move_toward(f.y, 0.0, dt * 5.0)
				off[i] = f.d
				turn[i] = f.y
			f.erase("at")
			continue
		if not f.has("at"):
			var left: Vector3 = f.get("d", Vector3.ZERO)
			f.merge({"at": toe[i] + left, "yaw": yaw[i] + float(f.get("y", 0.0)), "u": -1.0}, true)
		var d: Vector3 = f.at - toe[i]
		d.y = 0.0
		var t := wrapf(f.yaw - yaw[i], -PI, PI)
		if d.length() > 0.6 * size: # he has been moved
			f.at = toe[i]
			f.yaw = yaw[i]
			d = Vector3.ZERO
			t = 0.0
		if f.u >= 0.0:
			f.u += dt / SECS
			var k := 1.0 - smoothstep(0.0, 1.0, f.u)
			d = f.d0 * k
			t = f.y0 * k
			d.y = sin(PI * clampf(f.u, 0.0, 1.0)) * clampf(0.02 + (f.d0 as Vector3).length() * 0.25 + absf(f.y0) * 0.04, 0.0, 0.07) * size
			if f.u >= 1.0:
				f.u = -1.0
				d = Vector3.ZERO
				t = 0.0
				f.at = toe[i]
				f.yaw = yaw[i]
		else:
			need[i] = maxf(d.length() / (FAR * size), absf(t) / ASKEW)
		f.d = Vector3(d.x, 0, d.z)
		f.y = t
		off[i] = d
		turn[i] = t
	if hold and _foot[0].get("u", -1.0) < 0.0 and _foot[1].get("u", -1.0) < 0.0 and maxf(need[0], need[1]) > 1.0: # never both at once
		var i := 0 if need[0] >= need[1] else 1
		_foot[i].u = 0.0
		_foot[i].d0 = _foot[i].d
		_foot[i].y0 = _foot[i].y
	for i in 2:
		if (off[i] as Vector3).length() < 0.003 and absf(turn[i]) < 0.01:
			continue
		var side: String = ["L", "R"][i]
		var from_toe: Vector3 = (ankle[i] - toe[i]).rotated(Vector3.UP, turn[i])
		_reach(sk, CHAINS["foot." + side], into * (toe[i] + off[i] + from_toe), 1.0, Vector3.ZERO, true, up)
		var b := sk.find_bone("DEF-foot." + side)
		var now: Vector3 = out * sk.get_bone_global_pose(sk.find_bone("DEF-toe." + side)).origin - out * sk.get_bone_global_pose(b).origin
		var by := wrapf(yaw[i] + turn[i] - atan2(now.x, now.z), -PI, PI)
		if absf(by) > 0.005:
			_turn(sk, b, Quaternion(up, by))
