class_name SwingMod
extends SkeletonModifier3D
## Procedural attack, hunch and flinch layer on top of the Mixamo clips.
## The free stand-in models only ship idle, walk and run, so every attack
## pose is made here by aiming the arm bones at a direction in model space
## (the model faces +Z, its right hand side is -X).

## Attack curves: name -> [windup dir, strike dir, follow-through dir, spine yaw at windup, at strike]
const MOVES := {
	"sweep_r": [Vector3(-1.0, 0.45, -0.35), Vector3(0.15, 0.05, 1.0), Vector3(0.95, -0.2, 0.3), -0.7, 0.6],
	"sweep_l": [Vector3(0.6, 0.5, -0.2), Vector3(-0.15, 0.0, 1.0), Vector3(-1.0, -0.15, 0.35), 0.6, -0.7],
	"slam": [Vector3(-0.15, 1.0, -0.45), Vector3(-0.05, -0.35, 1.0), Vector3(-0.05, -0.85, 0.6), -0.2, 0.15],
	"claw": [Vector3(-0.9, 0.7, -0.3), Vector3(0.1, -0.2, 1.0), Vector3(0.8, -0.6, 0.4), -0.5, 0.5],
	"cast": [Vector3(-0.3, 0.9, 0.2), Vector3(-0.1, 0.25, 1.0), Vector3(-0.1, 0.2, 1.0), 0.0, 0.0],
}

var move := ""
var phase := -1.0 ## 0..1 while attacking, -1 when idle
var windup_end := 0.35
var strike_end := 0.55
var hunch := 0.0 ## forward lean of the spine, radians
var flinch := 0.0 ## 0..1, decays; leans back
var left_arm := false ## use the left arm (claws)
var kneel := 0.0
var to_sk := Basis() ## character space -> skeleton space (set by the owner)

var _b := {}


func _ready() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	for n in ["Hips", "Spine", "Spine1", "Spine2", "RightArm", "RightForeArm", "RightHand", "LeftArm", "LeftForeArm", "LeftHand", "Head"]:
		_b[n] = sk.find_bone("mixamorig_" + n)


func attack(m: String, wu := 0.35, st := 0.55) -> void:
	move = m
	phase = 0.0
	windup_end = wu
	strike_end = st


func _target_dir(t: float) -> Array:
	var c: Array = MOVES[move]
	var a: Vector3 = c[0].normalized()
	var b: Vector3 = c[1].normalized()
	var f: Vector3 = c[2].normalized()
	var w := 1.0
	var d: Vector3
	var yaw: float
	if t < windup_end:
		var k := _ease_out(t / windup_end)
		d = a
		yaw = lerpf(0.0, c[3], k)
		w = k
	elif t < strike_end:
		var k := _ease_in((t - windup_end) / (strike_end - windup_end))
		d = a.slerp(b, clampf(k * 1.6, 0, 1)) if k < 0.62 else b.slerp(f, (k - 0.62) / 0.38)
		yaw = lerpf(c[3], c[4], k)
	else:
		var k := (t - strike_end) / (1.0 - strike_end)
		d = f
		yaw = c[4]
		w = 1.0 - _ease_in(k)
	if left_arm:
		d.x = -d.x
		yaw = -yaw
	return [d, yaw, w]


func _ease_out(x: float) -> float:
	return 1.0 - pow(1.0 - clampf(x, 0, 1), 3)


func _ease_in(x: float) -> float:
	return pow(clampf(x, 0, 1), 2)


func _rot_bone(sk: Skeleton3D, i: int, q: Quaternion) -> void:
	if i < 0:
		return
	var g := sk.get_bone_global_pose(i)
	g.basis = Basis(q) * g.basis
	sk.set_bone_global_pose(i, g)


func _aim(sk: Skeleton3D, bone: int, child: int, dir: Vector3, w: float) -> void:
	if bone < 0 or child < 0 or w <= 0.001:
		return
	var o := sk.get_bone_global_pose(bone).origin
	var c := sk.get_bone_global_pose(child).origin
	var cur := (c - o).normalized()
	if cur.length() < 0.5:
		return
	var q := Quaternion(cur, dir.normalized())
	_rot_bone(sk, bone, Quaternion.IDENTITY.slerp(q, w))


func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or _b.is_empty():
		return
	var lean := hunch - flinch * 0.5 + kneel * 0.5
	if absf(lean) > 0.001:
		_rot_bone(sk, _b.Spine, Quaternion((to_sk * Vector3.RIGHT).normalized(), lean * 0.5))
		_rot_bone(sk, _b.Spine1, Quaternion((to_sk * Vector3.RIGHT).normalized(), lean * 0.5))
	if phase < 0.0 or move == "":
		return
	var r := _target_dir(phase)
	var d: Vector3 = (to_sk * r[0]).normalized()
	var yaw: float = r[1]
	var w: float = r[2]
	_rot_bone(sk, _b.Spine, Quaternion((to_sk * Vector3.UP).normalized(), yaw * 0.5 * w))
	_rot_bone(sk, _b.Spine2, Quaternion((to_sk * Vector3.UP).normalized(), yaw * 0.5 * w))
	if move == "slam":
		var k := clampf((phase - windup_end) / (strike_end - windup_end), 0, 1) * w
		_rot_bone(sk, _b.Spine1, Quaternion((to_sk * Vector3.RIGHT).normalized(), 0.45 * k))
	var arm: int = _b.LeftArm if left_arm else _b.RightArm
	var fore: int = _b.LeftForeArm if left_arm else _b.RightForeArm
	var hand: int = _b.LeftHand if left_arm else _b.RightHand
	_aim(sk, arm, fore, d, w)
	_aim(sk, fore, hand, d, w)
	if move == "slam" or move == "cast":
		# both hands on the weapon / both hands cast
		var oa: int = _b.RightArm if left_arm else _b.LeftArm
		var of: int = _b.RightForeArm if left_arm else _b.LeftForeArm
		var oh: int = _b.RightHand if left_arm else _b.LeftHand
		var d2 := (d + to_sk * Vector3(-0.35 if left_arm else 0.35, 0, 0)).normalized()
		_aim(sk, oa, of, d2, w * 0.9)
		_aim(sk, of, oh, d2, w * 0.9)
