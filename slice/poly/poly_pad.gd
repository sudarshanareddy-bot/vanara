class_name PolyPad
extends SkeletonModifier3D
## The gold on Angada's shoulders. A shoulder piece hangs between the shoulder and the arm:
## it follows the arm half the way and never far, so that it never turns its hollow side to the eye when
## he raises or folds his arms. Each has a joint of its own, "pad.L" and "pad.R".

const FOLLOWS := 0.5 ## of the way the arm has swung (its roll counts for nothing)
const MOST := 0.6 ## radians; farther, and it would stand off his shoulder like a plate

var _of := [] ## [pad, shoulder, arm, rest of each]
var _look := 0.0


## The joint, made here if this skeleton has none yet.
static func joint(skel: Skeleton3D, bone: String) -> int:
	var i := skel.find_bone(bone)
	if i >= 0:
		return i
	var side := bone.right(2)
	var up := skel.find_bone("DEF-shoulder" + side)
	var arm := skel.get_bone_global_rest(skel.find_bone("DEF-upper_arm" + side))
	i = skel.add_bone(bone)
	skel.set_bone_parent(i, up)
	skel.set_bone_rest(i, skel.get_bone_global_rest(up).affine_inverse() * Transform3D(Basis(), arm.origin))
	skel.reset_bone_pose(i)
	if skel.get_node_or_null("PolyPad") == null:
		var m := PolyPad.new()
		m.name = "PolyPad"
		skel.add_child(m)
	return i


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if _of.is_empty():
		for s in [".L", ".R"]:
			var b := [sk.find_bone("pad" + s), sk.find_bone("DEF-shoulder" + s), sk.find_bone("DEF-upper_arm" + s)]
			if b[0] >= 0:
				_of.append(b + [sk.get_bone_global_rest(b[1]).basis.orthonormalized().inverse(), sk.get_bone_global_rest(b[2]).basis.orthonormalized().inverse()])
	for b in _of:
		var arm := sk.get_bone_global_pose(b[2])
		var up: Basis = sk.get_bone_global_pose(b[1]).basis.orthonormalized() * b[3]
		var turned: Basis = arm.basis.orthonormalized() * b[4]
		sk.set_bone_global_pose(b[0], Transform3D(up * swing(up.inverse() * turned, sk.get_bone_global_rest(b[2]).basis.y.normalized()), arm.origin))
	_look -= delta
	if _look <= 0.0: # what moves his arms comes first
		_look = 0.5
		for i in range(get_index() + 1, sk.get_child_count()):
			if sk.get_child(i) is SkeletonModifier3D:
				sk.move_child.call_deferred(self, -1)
				break


## How the piece turns when the arm, which lies along `along` at rest, has turned by `turn`.
static func swing(turn: Basis, along: Vector3) -> Basis:
	var to := (turn * along).normalized()
	var axis := along.cross(to)
	if axis.length() < 0.001:
		return Basis()
	return Basis(axis.normalized(), minf(along.angle_to(to) * FOLLOWS, MOST))
