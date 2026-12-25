class_name SliceSaddle
extends SkeletonModifier3D
## Puts a rider's legs round his horse, whatever his arms are doing.

const SEAT := Vector3(0, 2.14, -0.05) ## where his hips are, from the horse's feet

var on := true
var horse: Node3D


func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or not on:
		return
	var hip := sk.find_bone("DEF-hips")
	if horse and hip >= 0: # whatever the clip does with his hips, he stays in the saddle
		var at := sk.get_bone_global_pose(hip)
		var seat := sk.global_transform.affine_inverse() * (horse.global_transform * SEAT)
		var bob := clampf(at.origin.y - sk.get_bone_global_rest(hip).origin.y, -0.06, 0.05)
		at.origin = Vector3(lerpf(seat.x, at.origin.x, 0.15), seat.y + bob * 0.5, seat.z)
		sk.set_bone_global_pose(hip, at)
	for side in [["L", 1.0], ["R", -1.0]]:
		var out := Basis(Vector3.BACK, 0.62 * side[1])
		for b in [["DEF-thigh.", -0.75], ["DEF-shin.", 0.22], ["DEF-foot.", 0.0]]:
			var i := sk.find_bone(b[0] + side[0])
			if i < 0:
				continue
			var g := sk.get_bone_global_pose(i)
			var lean: Basis = out if b[0] == "DEF-thigh." else Basis(Vector3.BACK, 0.12 * side[1])
			g.basis = lean * Basis(Vector3.RIGHT, b[1]) * sk.get_bone_global_rest(i).basis
			sk.set_bone_global_pose(i, g)
