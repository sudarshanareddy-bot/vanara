class_name PolyString
extends Node3D
## The string of a prince's bow, tied at tip above and below the grip. It is straight at rest and
## goes back to his fingers while he draws (PolyArcher, which `on` gives to him who holds the bow).

var tip := PolyArms.bow_tip()

var _half: Array[MeshInstance3D] = []


static func on(bow: Node3D, skel_: Skeleton3D, anim_: AnimationPlayer) -> void:
	var s := PolyString.new()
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
	s.lay(Vector3.INF)
	PolyArcher.give(skel_, bow, anim_, s.lay, s.tip)


## Lays it through this place of the bow's own space; INF: straight from tip to tip.
func lay(mid: Vector3) -> void:
	if mid == Vector3.INF:
		mid = Vector3(0, 0, tip.z)
	for i in 2:
		var end := Vector3(tip.x, tip.y * (1.0 if i else -1.0), tip.z)
		var d := mid - end
		var y := d.normalized()
		var x := y.cross(Vector3.RIGHT).normalized()
		_half[i].transform = Transform3D(Basis(x, d, x.cross(y)), (end + mid) * 0.5)
