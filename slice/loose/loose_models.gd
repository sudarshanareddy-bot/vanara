class_name SliceLooseModels
extends RefCounted
## What the loose things look like, their middle at 0. Built here so that an
## artist can swap any of them for a real model.

static func make(kind: String) -> Node3D:
	var root := Node3D.new()
	var g := SliceGoods
	match kind:
		"stone":
			root.add_child(_lump(0.24, 5, Vector3(1.1, 0.85, 1.0)))
		"boulder":
			root.add_child(_lump(0.56, 9, Vector3(1.05, 0.92, 1.0)))
		"log":
			var bark := _bark()
			var l := g._turn(root, [[0.0, -1.2], [0.21, -1.2], [0.23, -1.1], [0.2, -0.4], [0.22, 0.1], [0.19, 0.7], [0.21, 1.2], [0.0, 1.2]], bark, 11)
			l.rotation.z = PI / 2
			for s in [-1.0, 1.0]:
				for q in [[0.2, 0.0, Color(0.78, 0.58, 0.33)], [0.13, 0.004, Color(0.6, 0.41, 0.22)], [0.07, 0.008, Color(0.74, 0.54, 0.3)]]:
					var cut := g._turn(root, [[0.0, 0.0], [q[0], 0.0]], g.mat("logcut%s" % q[0], q[2], 0.85), 11)
					cut.rotation.z = -PI / 2 * s
					cut.position.x = (1.203 + q[1]) * s
			var twig := g._turn(root, [[0.06, 0.0], [0.045, 0.34], [0.0, 0.35]], bark, 7)
			twig.position = Vector3(0.45, 0.1, 0.05)
			twig.rotation = Vector3(0.5, 0, -0.4)
		"pot", "firepot":
			_pot(root, kind == "firepot")
	return root


static func _stone() -> Material:
	var key := "loosestone"
	if not SliceGoods._mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(SliceLevel.ENV + "mossy_rock/mossy_rock_diff_1k.jpg")
		m.albedo_color = Color(0.95, 0.93, 0.88)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 0.9
		m.roughness = 0.95
		SliceGoods._mats[key] = m
	return SliceGoods._mats[key]


static func _bark() -> Material:
	var key := "loosebark"
	if not SliceGoods._mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(SliceLevel.ENV + "dead_tree_trunk/textures/dead_tree_trunk_diff_1k.jpg")
		m.albedo_color = Color(0.92, 0.8, 0.68)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(1.3, 0.7, 1.3)
		m.roughness = 0.95
		SliceGoods._mats[key] = m
	return SliceGoods._mats[key]


## A worn stone: a ball pushed in and out, with a few flat breaks.
static func _lump(r: float, seed_: int, stretch := Vector3.ONE) -> MeshInstance3D:
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 18
	ball.rings = 10
	var a := ball.get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var cuts := []
	for i in 7:
		cuts.append([Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized(), rng.randf_range(0.72, 0.9)])
	var no := FastNoiseLite.new()
	no.seed = seed_
	no.frequency = 0.9
	for i in v.size():
		var p := v[i] * (1.0 + 0.16 * no.get_noise_3dv(v[i]))
		for c in cuts:
			var over: float = p.dot(c[0]) - c[1]
			if over > 0.0:
				p -= c[0] * over * 0.92
		v[i] = p * r * stretch
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_TANGENT] = null
	var st := SurfaceTool.new()
	st.create_from_arrays(a)
	st.set_smooth_group(0)
	st.generate_normals()
	var o := MeshInstance3D.new()
	o.mesh = st.commit()
	o.material_override = _stone()
	return o


static func _pot(root: Node3D, fire: bool) -> void:
	var g := SliceGoods
	var clay := g.mat("clay" if not fire else "sooty", Color(0.66, 0.29, 0.13) if not fire else Color(0.13, 0.09, 0.08), 0.85)
	g._turn(root, [[0.0, -0.27], [0.12, -0.26], [0.23, -0.14], [0.27, 0.0], [0.23, 0.13], [0.13, 0.2], [0.12, 0.23], [0.17, 0.27], [0.16, 0.28], [0.1, 0.23]], clay, 14)
	var band := g.mat("potband" if not fire else "potglow", Color(0.9, 0.82, 0.66) if not fire else Color(1.0, 0.35, 0.06), 0.8)
	if fire:
		band.emission_enabled = true
		band.emission = Color(1.0, 0.3, 0.05)
		band.emission_energy_multiplier = 2.2
	for y in [0.03, 0.075]:
		g._turn(root, [[0.266 - y * 0.35, y - 0.012], [0.275 - y * 0.35, y], [0.266 - y * 0.35, y + 0.012]], band, 14)
	if fire:
		g._turn(root, [[0.0, 0.2], [0.115, 0.2]], band, 10)
		# a small flame that stays with it, however it is thrown
		for q in [[0.075, 0.2, Color(1.0, 0.32, 0.04, 0.75)], [0.045, 0.13, Color(1.0, 0.72, 0.22, 0.95)]]:
			var m := g.mat("potflame%s" % q[0], q[2], 1.0)
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			var f := g._turn(root, [[0.0, 0.2], [q[0], 0.24], [q[0] * 0.75, 0.24 + q[1] * 0.45], [0.0, 0.24 + q[1]]], m, 8)
			f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
