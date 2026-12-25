class_name PolyString
extends Node3D
## The string of a prince's bow. It is straight at rest and goes back to his fingers
## while he draws. It hangs on the bow, tips at TIP above and below the grip.

const TIP := Vector3(0, 0.70, -0.208)

var skel: Skeleton3D
var anim: AnimationPlayer
var _half: Array[MeshInstance3D] = []
var _hand := -1


static func on(bow: Node3D, skel_: Skeleton3D, anim_: AnimationPlayer) -> void:
	var s := PolyString.new()
	s.skel = skel_
	s.anim = anim_
	s._hand = skel_.find_bone("DEF-f_middle.01.R")
	var m := CylinderMesh.new()
	m.top_radius = 0.003
	m.bottom_radius = 0.003
	m.height = 1.0
	m.radial_segments = 5
	m.rings = 0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.92, 0.88, 0.76)
	m.material = mat
	for i in 2:
		var h := MeshInstance3D.new()
		h.mesh = m
		h.set_meta("dressed", true)
		s.add_child(h)
		s._half.append(h)
	bow.add_child(s)


func _process(_dt: float) -> void:
	var mid := Vector3(0, 0, TIP.z)
	if anim and _hand >= 0 and anim.current_animation == "Bow_Draw":
		var t := anim.current_animation_position
		if t > 0.35 and t < 1.08:
			var p := to_local(skel.global_transform * skel.get_bone_global_pose(_hand).origin)
			if p.z < TIP.z and p.z > -1.1 and absf(p.y) < 0.5:
				mid = p
	for i in 2:
		var tip := Vector3(TIP.x, TIP.y * (1.0 if i else -1.0), TIP.z)
		var d := mid - tip
		var y := d.normalized()
		var x := y.cross(Vector3.RIGHT).normalized()
		_half[i].transform = Transform3D(Basis(x, d, x.cross(y)), (tip + mid) * 0.5)
