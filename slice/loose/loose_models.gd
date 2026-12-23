class_name SliceLooseModels
extends RefCounted
## What the loose things look like, their middle at 0. Built here so that an
## artist can swap any of them for a real model.

static func make(kind: String) -> Node3D:
	var root := Node3D.new()
	var g := SliceGoods
	match kind:
		"stone":
			root.add_child(g._rock(0.24, 5, _stone(), Vector3(1.1, 0.85, 1.0)))
		"boulder":
			root.add_child(g._rock(0.56, 9, _stone(), Vector3(1.05, 0.92, 1.0)))
		"log":
			var bark := g.mat("logbark", Color(0.3, 0.2, 0.12), 0.95)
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
		var f := SliceFx.fire(0.24, false)
		f.position.y = 0.26
		root.add_child(f)
