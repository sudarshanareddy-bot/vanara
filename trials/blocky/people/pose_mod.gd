class_name PoseMod
extends SkeletonModifier3D
## Turns chosen bones to point a given way on top of the playing clip:
## arms up to carry a rock, a pointing hand, folded hands.
## aims: bone name -> [direction in the body's own space, strength 0..1]

const POSES := {
	"carry": {"DEF-shoulder.L": Vector3(0.75, 0.65, 0), "DEF-shoulder.R": Vector3(-0.75, 0.65, 0),
		"DEF-upper_arm.L": Vector3(0.62, 0.72, 0.18), "DEF-upper_arm.R": Vector3(-0.62, 0.72, 0.18),
		"DEF-forearm.L": Vector3(-0.12, 1, 0.12), "DEF-forearm.R": Vector3(0.12, 1, 0.12),
		"DEF-hand.L": Vector3(-0.55, 0.75, 0), "DEF-hand.R": Vector3(0.55, 0.75, 0)},
	"pray": {"DEF-upper_arm.L": Vector3(0.45, -0.82, 0.3), "DEF-upper_arm.R": Vector3(-0.45, -0.82, 0.3),
		"DEF-forearm.L": Vector3(-0.72, 0.35, 0.62), "DEF-forearm.R": Vector3(0.72, 0.35, 0.62),
		"DEF-hand.L": Vector3(-0.12, 0.95, 0.3), "DEF-hand.R": Vector3(0.12, 0.95, 0.3),
		"DEF-neck": Vector3(0, 0.9, 0.42), "DEF-head": Vector3(0, 0.88, 0.45)},
	"point": {"DEF-upper_arm.R": Vector3(-0.42, 0.02, 0.9), "DEF-forearm.R": Vector3(-0.22, 0.1, 0.97), "DEF-hand.R": Vector3(-0.2, 0.05, 0.97)},
	"bless": {"DEF-upper_arm.R": Vector3(-0.35, -0.7, 0.6), "DEF-forearm.R": Vector3(-0.2, 0.75, 0.62), "DEF-hand.R": Vector3(-0.05, 0.98, 0.12)},
	"bow": {"DEF-upper_arm.L": Vector3(0.45, -0.86, 0.22), "DEF-forearm.L": Vector3(0.3, -0.12, 0.94), "DEF-hand.L": Vector3(0.1, -0.05, 0.99)},
	"staff": {"DEF-upper_arm.R": Vector3(-0.42, -0.78, 0.42), "DEF-forearm.R": Vector3(-0.12, 0.12, 0.98), "DEF-hand.R": Vector3(0, 0, 1)},
	"shoulder": {"DEF-upper_arm.R": Vector3(-0.42, -0.78, 0.30), "DEF-forearm.R": Vector3(0.02, 0.62, 0.78), "DEF-hand.R": Vector3(0.1, 0.75, 0.5)},
	"proud": {"DEF-spine.002": Vector3(0.05, 1, -0.10), "DEF-spine.003": Vector3(0.02, 1, -0.14), "DEF-head": Vector3(-0.03, 1, 0.02)},
	"rest_on": {"DEF-spine.001": Vector3(0, 1, 0.12), "DEF-spine.002": Vector3(0, 1, 0.22), "DEF-spine.003": Vector3(0, 1, 0.30), "DEF-neck": Vector3(0, 1, 0.35), "DEF-head": Vector3(0, 1, 0.16),
		"DEF-upper_arm.L": Vector3(0.28, -0.52, 0.80), "DEF-forearm.L": Vector3(-0.12, -0.42, 0.9), "DEF-hand.L": Vector3(-0.15, -0.32, 0.93),
		"DEF-upper_arm.R": Vector3(-0.28, -0.52, 0.80), "DEF-forearm.R": Vector3(0.12, -0.42, 0.9), "DEF-hand.R": Vector3(0.15, -0.32, 0.93)},
	"hips": {"DEF-upper_arm.L": Vector3(0.8, -0.58, -0.2), "DEF-forearm.L": Vector3(-0.72, -0.62, 0.3), "DEF-hand.L": Vector3(-0.8, -0.3, 0.45)},
}

var poses := {} ## pose name -> strength now
var head_turn := Vector2.ZERO ## looks aside (x) and up or down (y), radians
var goal := {} ## pose name -> strength wanted


func want(pose: String, k := 1.0) -> void:
	goal[pose] = k
	if not poses.has(pose):
		poses[pose] = 0.0


func snap() -> void:
	for p in goal:
		poses[p] = goal[p]


func _process_modification_with_delta(dt: float) -> void:
	var s := get_skeleton()
	for p in goal:
		poses[p] = move_toward(poses[p], goal[p], dt * 5.0)
		var k := smoothstep(0.0, 1.0, poses[p])
		if k <= 0.0:
			continue
		for bone in POSES[p]:
			var i := s.find_bone(bone)
			var g := s.get_bone_global_pose(i)
			var from := g.basis.y.normalized()
			var to: Vector3 = (POSES[p][bone] as Vector3).normalized()
			var q := Quaternion(from, to) if from.dot(to) > -0.999 else Quaternion(Vector3.UP, PI)
			g.basis = Basis(Quaternion.IDENTITY.slerp(q, k)) * g.basis
			s.set_bone_global_pose(i, g)
			if p in ["carry", "pray", "bless", "point", "rest_on"] and bone.begins_with("DEF-hand"):
				_open(s, bone.right(2), to, k, p == "point")

	if head_turn != Vector2.ZERO:
		var h := s.find_bone("DEF-head")
		var hg := s.get_bone_global_pose(h)
		hg.basis = Basis(Vector3.UP, head_turn.x) * Basis(Vector3.RIGHT, head_turn.y) * hg.basis
		s.set_bone_global_pose(h, hg)


## Straightens the fingers along the hand (all but the first curl to point).
func _open(s: Skeleton3D, side: String, to: Vector3, k: float, one: bool) -> void:
	for f in ["f_index"] if one else ["f_index", "f_middle", "f_ring", "f_pinky"]:
		for n in 3:
			var i := s.find_bone("DEF-%s.0%d%s" % [f, n + 1, side])
			var g := s.get_bone_global_pose(i)
			g.basis = Basis(Quaternion.IDENTITY.slerp(Quaternion(g.basis.y.normalized(), to), k)) * g.basis
			s.set_bone_global_pose(i, g)
