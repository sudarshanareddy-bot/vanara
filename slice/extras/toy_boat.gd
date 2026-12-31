class_name SliceToyBoat
extends SliceExtra
## A small thing the boy left behind: a toy boat of bark, on the dry bed. He may take it along; "extra:<id>" is true then,
## and whoever knows that fact may set it on water (river_stairs.gd "boat").

var _n: Node3D


func first() -> Dictionary:
	return {"says": "", "who": ""}


static func craft() -> Node3D:
	var n := Node3D.new()
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.42, 0.27, 0.15)
	bark.roughness = 0.95
	bark.cull_mode = BaseMaterial3D.CULL_DISABLED
	var hull := MeshInstance3D.new()
	hull.mesh = SliceProps._hull(0.78, 0.30, 0.13)
	hull.material_override = bark
	hull.set_meta("dressed", true)
	n.add_child(hull)
	var mast := MeshInstance3D.new()
	var rod := CylinderMesh.new()
	rod.top_radius = 0.010
	rod.bottom_radius = 0.016
	rod.height = 0.52
	rod.radial_segments = 6
	mast.mesh = rod
	mast.material_override = bark
	mast.position = Vector3(0, 0.30, 0.04)
	mast.set_meta("dressed", true)
	n.add_child(mast)
	# its sail: one dry leaf, bellied a little
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		for v in [[i, 0], [i, 1], [i + 1, 0], [i + 1, 0], [i, 1], [i + 1, 1]]:
			var k: float = v[0] / 6.0
			var w := sin(k * PI) * 0.17 * (1.0 - 0.3 * k)
			st.add_vertex(Vector3((v[1] * 2.0 - 1.0) * w, 0.16 + k * 0.40, 0.055 + sin(k * PI) * 0.06))
	st.generate_normals()
	var sail := MeshInstance3D.new()
	sail.mesh = st.commit()
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = Color(0.72, 0.47, 0.20)
	leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
	sail.material_override = leaf
	sail.set_meta("dressed", true)
	n.add_child(sail)
	return n


func begin() -> void:
	_n = craft()
	lv.add_child(_n)
	_n.position = lv.ground(d.at) + Vector3(0, 0.02, 0)
	_n.rotation = Vector3(0.0, 0.8, 0.22)


func tick(_dt: float) -> void:
	if on or not lv.hero.mover.grounded() or lv.hero.position.distance_to(_n.position) > 1.9 or lv.tip != "":
		return
	lv.tip = "[s_interact]  Take the little boat"
	if Input.is_action_just_pressed("s_interact"):
		_n.visible = false
		lv.audio.play("click", -4.0)
		if d.says != "":
			lv.hud.toast(d.says)
		finish()


func recall(m: Dictionary) -> void:
	super(m)
	_n.visible = not on
